"""Profile un fichier source (ou tous les fichiers d'un dossier) sans le charger en mémoire.

Usage : .venv/Scripts/python.exe .claude/skills/explore-source/profile_source.py <fichier|dossier> [--rows N]

Sortie en Markdown : encodage, BOM, fins de ligne, séparateur, en-tête, nombre de lignes,
largeur des lignes, motifs de dates et de nombres par colonne, lignes suspectes, doublons,
et pour un dossier : versions d'un même mois, fichiers compagnons et paires .csv / .ctl.
Les .ctl / .json sont lus comme du JSON (clés et valeurs, ou « JSON invalide »).
"""
import argparse
import csv
import hashlib
import io
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

HEAD_BYTES = 64 * 1024
CANDIDATE_SEPS = [",", ";", "|", "\t"]

PATTERNS = [
    ("date YYYY-MM-DD", r"\d{4}-\d{2}-\d{2}"),
    ("date YYYY-MM-DD hh:mm", r"\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2})?.*"),
    ("date DD/MM/YYYY ou MM/DD/YYYY", r"\d{1,2}/\d{1,2}/\d{4}"),
    ("date DD.MM.YYYY", r"\d{1,2}\.\d{1,2}\.\d{4}"),
    ("date YYYYMMDD", r"(19|20)\d{6}"),
    ("mois YYYY-MM / YYYYMM", r"(19|20)\d{2}-?(0[1-9]|1[0-2])"),
    ("entier", r"[+-]?\d+"),
    ("décimal point", r"[+-]?\d+\.\d+"),
    ("décimal virgule", r"[+-]?\d+,\d+"),
    ("nombre milliers espace/point + virgule", r"[+-]?\d{1,3}([ .  ]\d{3})+(,\d+)?"),
    ("nombre milliers virgule + point", r"[+-]?\d{1,3}(,\d{3})+(\.\d+)?"),
    ("négatif entre parenthèses", r"\(\d[\d.,\s]*\)"),
    ("montant avec symbole", r"[€$£]\s?[\d.,\s]+|[\d.,\s]+\s?[€$£]"),
    ("vide", r""),
]
SUSPECT_WORDS = re.compile(r"\b(total|sous-total|subtotal|sum|somme|trailer|footer|eof|fin|grand total|report|généré|generated)\b", re.I)


def detect_encoding(raw: bytes):
    if raw.startswith(b"\xef\xbb\xbf"):
        return "utf-8-sig", "BOM UTF-8"
    if raw.startswith((b"\xff\xfe", b"\xfe\xff")):
        return "utf-16", "BOM UTF-16"
    try:
        raw.decode("utf-8")
        return "utf-8", "aucun"
    except UnicodeDecodeError as exc:
        # tête tronquée au milieu d'un caractère multi-octets
        if exc.start >= len(raw) - 3:
            return "utf-8", "aucun"
    try:
        raw.decode("cp1252")
        return "cp1252", "aucun (non UTF-8 : cp1252/latin-1 probable)"
    except UnicodeDecodeError:
        return "latin-1", "aucun (non UTF-8)"


def classify(value: str) -> str:
    v = value.strip()
    for name, pat in PATTERNS:
        if re.fullmatch(pat, v):
            return name
    return "texte"


JSON_SUFFIXES = {".ctl", ".json"}


def profile_json(path: Path) -> str:
    """Fichier de contrôle JSON (ex. `.ctl` US) : clés et valeurs, ou l'erreur de lecture."""
    out = [f"## `{path.as_posix()}`", ""]
    raw = path.read_bytes()[:HEAD_BYTES]
    enc, bom = detect_encoding(raw)
    text = raw.decode(enc, errors="replace")
    out.append(f"- Taille : {path.stat().st_size:,} octets ; encodage : {enc} ; BOM : {bom}")
    try:
        data = json.loads(text)
    except json.JSONDecodeError as exc:
        out += [f"- Format : **JSON invalide** ({exc.msg}, ligne {exc.lineno}, colonne {exc.colno})",
                "", "Contenu brut (début) :", "```", text[:300], "```", ""]
        return "\n".join(out)
    out.append("- Format : JSON")
    if isinstance(data, dict):
        out.append("- Clés et valeurs :")
        out += [f"  - `{k}` = `{json.dumps(v, ensure_ascii=False)}` ({type(v).__name__})" for k, v in data.items()]
    else:
        out.append(f"- Racine de type {type(data).__name__} : `{text[:160]}`")
    out.append("")
    return "\n".join(out)


def profile_file(path: Path, max_rows: int) -> str:
    if path.suffix.lower() in JSON_SUFFIXES:
        return profile_json(path)
    out = [f"## `{path.as_posix()}`", ""]
    size = path.stat().st_size
    with path.open("rb") as fh:
        head = fh.read(HEAD_BYTES)
    enc, bom = detect_encoding(head)
    crlf = head.count(b"\r\n")
    lf = head.count(b"\n") - crlf
    text_head = head.decode(enc, errors="replace")
    sample_lines = text_head.splitlines()[:50]
    try:
        sep = csv.Sniffer().sniff("\n".join(sample_lines[:20]), delimiters="".join(CANDIDATE_SEPS)).delimiter
    except csv.Error:
        counts = {s: sum(l.count(s) for l in sample_lines[:20]) for s in CANDIDATE_SEPS}
        sep = max(counts, key=counts.get)
    try:
        has_header = csv.Sniffer().has_header("\n".join(sample_lines[:20]))
    except csv.Error:
        has_header = None

    # Passe en flux : nombre de lignes, largeurs, doublons, lignes suspectes, motifs sur les max_rows premières lignes.
    n_lines = 0
    widths = Counter()
    hashes = Counter()
    suspects = []
    blank = 0
    header = None
    col_patterns = defaultdict(Counter)
    col_examples = defaultdict(list)
    tail = []
    with path.open("r", encoding=enc, errors="replace", newline="") as fh:
        reader = csv.reader(fh, delimiter=sep)
        for i, row in enumerate(reader):
            n_lines += 1
            if not any(c.strip() for c in row):
                blank += 1
                continue
            if i == 0:
                header = row
                if has_header:
                    continue
            widths[len(row)] += 1
            hashes[hashlib.md5(sep.join(row).encode("utf-8")).hexdigest()] += 1
            joined = sep.join(row)
            if SUSPECT_WORDS.search(joined) and len(suspects) < 10:
                suspects.append((i + 1, joined[:160]))
            if i <= max_rows:
                for j, val in enumerate(row):
                    col_patterns[j][classify(val)] += 1
                    if len(col_examples[j]) < 3 and val.strip() and val not in col_examples[j]:
                        col_examples[j].append(val)
            tail.append((i + 1, joined[:160]))
            tail = tail[-3:]

    main_width = widths.most_common(1)[0][0] if widths else 0
    out += [
        f"- Taille : {size:,} octets ; lignes physiques : {n_lines:,} (dont vides : {blank})",
        f"- Encodage : {enc} ; BOM : {bom} ; fins de ligne : {'CRLF' if crlf >= lf else 'LF'}",
        f"- Séparateur : `{sep!r}` ; en-tête détecté : {has_header}",
        f"- Largeur des lignes (nb de champs → nb de lignes) : {dict(widths.most_common())}",
    ]
    odd = sum(v for k, v in widths.items() if k != main_width)
    if odd:
        out.append(f"- **{odd} ligne(s) d'une largeur différente de {main_width}** : en-têtes multiples, totaux ou pied de fichier probables")
    dup = sum(c - 1 for c in hashes.values() if c > 1)
    if dup:
        out.append(f"- **Doublons exacts : {dup} ligne(s)**")
    if suspects:
        out.append("- **Lignes suspectes (mots-clés total/trailer…)** :")
        out += [f"  - l.{n} : `{t}`" for n, t in suspects]
    out += ["", "Premières lignes brutes :", "```"] + sample_lines[:4] + ["```", "Dernières lignes :", "```"]
    out += [t for _, t in tail] + ["```", ""]

    if header:
        out += [f"| # | Colonne | Motifs (sur ≤ {max_rows} lignes) | Exemples |", "| :- | :- | :- | :- |"]
        for j in range(max(len(header), max(col_patterns.keys(), default=-1) + 1)):
            name = header[j] if j < len(header) else f"(col {j})"
            pats = ", ".join(f"{k} ×{v}" for k, v in col_patterns[j].most_common(3))
            ex = " · ".join(f"`{e}`" for e in col_examples[j])
            out.append(f"| {j} | `{name}` | {pats} | {ex} |")
    out.append("")
    return "\n".join(out)


def profile_folder(folder: Path) -> str:
    files = sorted(p for p in folder.iterdir() if p.is_file())
    out = [f"# Dossier `{folder.as_posix()}` : {len(files)} fichier(s)", ""]
    by_ext = Counter(p.suffix for p in files)
    flag = "**" if len(by_ext) > 1 else ""
    out.append(f"- {flag}Extensions{' (fichiers compagnons ?)' if flag else ''}{flag} : {dict(by_ext)}")
    stems = defaultdict(list)
    for p in files:
        key = re.sub(r"[_-]v\d+$", "", p.stem)
        stems[key].append(p.name)
    versions = {k: v for k, v in stems.items() if len(v) > 1 and any(re.search(r"[_-]v\d+$", Path(x).stem) for x in v)}
    if versions:
        out.append(f"- **Plusieurs versions d'un même fichier** : {versions}")
    # Paires .csv / .ctl : même nom de base, un fichier de données et son fichier de contrôle.
    csvs = {p.stem for p in files if p.suffix.lower() == ".csv"}
    ctls = {p.stem for p in files if p.suffix.lower() == ".ctl"}
    if ctls:
        out.append(f"- Paires `.csv` / `.ctl` : {len(csvs & ctls)} complète(s)")
        out += [f"  - **`{s}.csv` sans compagnon `.ctl`**" for s in sorted(csvs - ctls)]
        out += [f"  - **`{s}.ctl` sans compagnon `.csv`**" for s in sorted(ctls - csvs)]
    prefixes = Counter(re.split(r"[_\-\d]", p.stem)[0] for p in files)
    if len(prefixes) > 1:
        out.append(f"- **Familles de fichiers (fichiers compagnons ?)** : {dict(prefixes)}")
    out.append("")
    return "\n".join(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("target")
    ap.add_argument("--rows", type=int, default=2000)
    args = ap.parse_args()
    target = Path(args.target)
    sys.stdout.reconfigure(encoding="utf-8")
    if target.is_dir():
        print(profile_folder(target))
        for p in sorted(target.iterdir()):
            if p.is_file():
                print(profile_file(p, args.rows))
    else:
        print(profile_file(target, args.rows))


if __name__ == "__main__":
    main()
