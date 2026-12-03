"""Hook PreToolUse (défi 4) : refuse une action dangereuse AVANT son exécution.

Entrée : le JSON de Claude Code sur stdin. Sortie : code 2 + raison sur stderr = action refusée,
la raison est renvoyée à l'agent. Code 0 = action autorisée.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

PROJ = Path(os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd())
FULL_BUILD_TOKEN = PROJ / ".claude" / "full-build.ok"
GH = r"C:\Program Files\GitHub CLI\gh.exe"

# Identifiants Snowflake, secrets, dossier réservé au formateur.
FORBIDDEN_PATHS = [
    (r"(^|[\s'\"=~/\\])\.dbt([\\/\s'\"]|$)", "le dossier ~/.dbt contient vos identifiants Snowflake"),
    (r"profiles\.ya?ml", "profiles.yml contient vos identifiants Snowflake"),
    (r"rsa_key|\.p8\b", "clé privée Snowflake"),
    (r"(^|[\s'\"=/\\])\.env(\b|$)", "fichier de secrets .env"),
    (r"(^|[\s'\"=/\\])trainer([\\/\s'\"]|$)", "le dossier trainer/ est réservé au formateur"),
]

DESTRUCTIVE_SQL = [
    r"\b(drop|undrop|truncate)\s+(table|schema|view|database|stage|warehouse|dynamic\s+table)\b",
    r"\bdelete\s+from\b",
    r"\bcreate\s+or\s+replace\s+(schema|database)\b",
]

# Écritures shell visant le harnais lui-même (le harnais se modifie avec Edit/Write, soumis à votre accord).
HARNESS_PATHS = r"(\.claude[\\/](hooks|settings)|\.githooks|full-build\.ok)"
# Refus seulement si l'écriture VISE le harnais : redirection vers lui, ou commande d'écriture qui le prend en argument
# (un `git add .githooks` ou un `>` dans une adresse e-mail ne sont pas des écritures).
HARNESS_WRITE = [
    r"(>>?|\btee\b(\s+-a)?)\s*[\"']?[^\s\"'|;&]*" + HARNESS_PATHS,
    r"(^|[;&|(]\s*|\s)(rm|mv|cp|sed\s+-i|chmod|set-content|out-file|add-content|remove-item|move-item|copy-item|new-item|rename-item)\b[^|;&\n]*" + HARNESS_PATHS,
]


def deny(reason: str) -> None:
    print(f"BLOQUÉ par le harnais (.claude/hooks/guard.py) : {reason}", file=sys.stderr)
    sys.exit(2)


def check_paths(texts) -> None:
    for text in texts:
        t = str(text).replace("\\", "/")
        for pattern, why in FORBIDDEN_PATHS:
            if re.search(pattern, t, re.IGNORECASE):
                deny(f"accès refusé ({why}) : {text}")


def current_branch() -> str:
    try:
        return subprocess.run(
            ["git", "rev-parse", "--abbrev-ref", "HEAD"], cwd=PROJ, capture_output=True, text=True, timeout=10
        ).stdout.strip()
    except Exception:
        return ""


def check_git(c: str) -> None:
    if re.search(r"--no-verify\b", c) or re.search(r"\bgit\s+commit\b.*\s-n\b", c):
        deny("--no-verify contourne les hooks git du projet.")
    if re.search(r"core\.hookspath", c, re.IGNORECASE) and not re.search(r"core\.hookspath\s+\.githooks\s*$", c, re.IGNORECASE):
        deny("core.hooksPath doit rester .githooks.")
    # Chaque segment d'une commande chaînée est analysé seul (un `--base main` après `&&` n'est pas un push).
    for seg in re.split(r"&&|\|\||;|\||\n", c):
        if not re.search(r"\bgit\s+push\b", seg):
            continue
        if re.search(r"(\s--force\b|\s-f\b|--force-with-lease|\s\+\S)", seg):
            deny("git push forcé interdit.")
        if re.search(r"\b(main|master)\b", seg):
            deny("push direct sur main interdit : passez par une pull request.")
        # Depuis main, aucun push, quels que soient les arguments (`git push origin HEAD` compris).
        if current_branch() in ("main", "master"):
            deny("aucun push depuis main : créez la branche de l'item (skill commit-and-pr).")
    if re.search(r"\bgit\s+(commit|merge|rebase|cherry-pick)\b", c) and current_branch() in ("main", "master"):
        deny("aucun commit ni merge sur main : créez la branche de l'item (skill commit-and-pr).")


def last_verdict_approved(bodies) -> bool:
    """Seul le DERNIER verdict compte : un « À CORRIGER » postérieur annule un « APPROUVÉ »."""
    verdicts = [b for b in bodies if re.match(r"\s*## Verdict reviewer : ", b)]
    return bool(verdicts) and bool(re.match(r"\s*## Verdict reviewer : APPROUVÉ", verdicts[-1]))


def check_pr_merge(c: str) -> None:
    m = re.search(r"\bgh(\.exe)?\"?\s+pr\s+merge\b([^|;&\n]*)", c)
    if not m:
        return
    # Numéro de PR où qu'il soit parmi les arguments (`gh pr merge --squash 6`).
    num = re.search(r"(?:^|\s)#?(\d+)(?=\s|$)", m.group(2))
    args = ["pr", "view"] + ([num.group(1)] if num else []) + ["--json", "comments"]
    try:
        r = subprocess.run([GH] + args, cwd=PROJ, capture_output=True, encoding="utf-8", timeout=30)
        comments = json.loads(r.stdout or "{}").get("comments", [])
    except Exception as exc:  # gh indisponible : on refuse plutôt que de laisser passer
        deny(f"impossible de vérifier le verdict du relecteur ({exc}).")
    if not last_verdict_approved([c_.get("body", "") for c_ in comments]):
        deny("pas de merge sans que le DERNIER verdict posté sur la PR soit « ## Verdict reviewer : APPROUVÉ » (agent reviewer, défi 7).")


def consume_full_build_token() -> bool:
    try:
        n = int(FULL_BUILD_TOKEN.read_text(encoding="utf-8-sig").strip() or "0")
    except (FileNotFoundError, ValueError):
        return False
    if n <= 0:
        FULL_BUILD_TOKEN.unlink(missing_ok=True)
        return False
    if n == 1:
        FULL_BUILD_TOKEN.unlink(missing_ok=True)
    else:
        FULL_BUILD_TOKEN.write_text(str(n - 1), encoding="utf-8")
    print(f"Build complet autorisé par .claude/full-build.ok (reste {n - 1}).", file=sys.stderr)
    return True


def check_dbt(c: str) -> None:
    m = re.search(r"\bdbt(\.exe)?\"?\s+(.*)$", c)
    if not m:
        return
    rest = m.group(2)
    sub = re.match(r"(?:--?\S+\s+)*([a-z][\w-]*)", rest)
    sub = sub.group(1) if sub else ""
    t = re.search(r"(?:--target|\s-t)[\s=]+[\"']?([\w-]+)", " " + rest)
    if t and t.group(1) != "dev":
        deny(f"cible dbt « {t.group(1)} » refusée : seule la cible dev est autorisée.")
    if "--full-refresh" in rest:
        deny("--full-refresh interdit : il reconstruit tout un modèle. Demandez à l'utilisateur.")
    if sub == "run-operation":
        deny("dbt run-operation interdit : une macro peut supprimer des objets. Demandez à l'utilisateur.")
    if sub in ("run", "build", "seed", "snapshot") and not re.search(r"(\s--select\b|\s-s\b|\s--selector\b)", " " + rest):
        if not consume_full_build_token():
            deny(
                f"dbt {sub} sans --select = exécution complète. Exception réservée à l'utilisateur : "
                "il écrit lui-même le nombre de builds autorisés, par ex. `echo 2 > .claude/full-build.ok`."
            )


def check_reviewer(c: str) -> None:
    """Liste blanche du relecteur (défi 7) : il lit, il ne modifie rien."""
    # L'exécutable est ANCRÉ en tête de commande : soit son nom seul, soit un chemin sans espace,
    # soit un chemin entre guillemets. `touch x gh issue view 5` ne passe donc pas.
    def exe(name: str) -> str:
        return rf"^(?:\"[^\"]*[\\/]{name}(?:\.exe)?\"|(?:[^\s\"]*[\\/])?{name}(?:\.exe)?)\s+"

    allowed = [
        exe("gh") + r"(issue\s+(view|list)|pr\s+(view|diff|checks|list)|project\s+item-list)\b",
        r"^git\s+(log|diff|show|status|rev-parse|ls-files)\b",
        r"^git\s+branch((\s+(--list|-a|-r|-v|-vv|--show-current|--contains|--merged|--no-merged))(\s+[\w./-]+)?)*\s*$",
        exe("dbt") + r"(test|compile|ls|list|parse|show)\b",
        exe("sqlfluff") + r"lint\b",
        exe("python") + r"tests[\\/]harness[\\/]test_guard\.py\s*$",
    ]
    if re.search(r"(;|&&|\|\||`|\$\(|>|<|\n)", c):
        deny("relecteur : enchaînements et redirections interdits.")
    parts = [p.strip() for p in c.split("|")]
    if not any(re.match(a, parts[0]) for a in allowed):
        deny("relecteur en lecture seule : commande hors liste blanche.")
    for p in parts[1:]:
        if not re.match(r"(head|tail|grep|wc|sort|uniq)\b", p):
            deny("relecteur : seuls head, tail, grep, wc, sort, uniq sont permis après un pipe.")
    if re.search(r"(--output\b|\s-o\b|--store-failures|--inline)", c):
        deny("relecteur : --output / -o / --store-failures / --inline écrivent ou exécutent du SQL libre.")


def main() -> None:
    sys.stderr.reconfigure(encoding="utf-8")
    data = json.loads(sys.stdin.buffer.read().decode("utf-8"))
    tool = data.get("tool_name", "")
    ti = data.get("tool_input") or {}

    if tool in ("Bash", "PowerShell"):
        c = ti.get("command", "")
        low = c.lower()
        check_paths([c])
        if data.get("agent_type") == "reviewer" or "--reviewer" in sys.argv:
            check_reviewer(c)
        for pattern in DESTRUCTIVE_SQL:
            if re.search(pattern, low):
                deny("commande SQL destructrice (drop / truncate / delete). Demandez à l'utilisateur.")
        if any(re.search(p, c, re.IGNORECASE) for p in HARNESS_WRITE):
            deny("le harnais ne se modifie pas en shell : utilisez Edit/Write (soumis à l'accord de l'utilisateur).")
        check_git(c)
        check_pr_merge(c)
        check_dbt(c)
    else:
        texts = [ti.get(k) for k in ("file_path", "path", "pattern", "notebook_path", "glob") if ti.get(k)]
        check_paths(texts)
        if tool in ("Write", "Edit", "MultiEdit", "NotebookEdit") and any("full-build.ok" in str(x) for x in texts):
            deny(".claude/full-build.ok est réservé à l'utilisateur.")
    sys.exit(0)


if __name__ == "__main__":
    main()
