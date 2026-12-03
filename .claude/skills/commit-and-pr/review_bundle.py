"""Prépare le dossier de preuves du relecteur : .review/pr-<n>/ (ignoré par git).

Usage : .venv/Scripts/python.exe .claude/skills/commit-and-pr/review_bundle.py <n° PR> [--dbt-select "<sélecteur>"]

Le relecteur n'a que Read / Grep / Glob : tout ce qu'il doit voir d'exécuté passe par ce script,
qui enregistre chaque commande, son code de sortie et sa sortie complète. Aucune sortie n'est résumée.
"""
import argparse
import datetime as dt
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

PROJ = Path(__file__).resolve().parents[3]
GH = r"C:\Program Files\GitHub CLI\gh.exe"
REPO = "lyeschalaldtr/lch-coding-agent-training-v2"
BIN = PROJ / ".venv" / "Scripts"


def run(args, timeout=900, merge_stderr=True):
    """merge_stderr=False pour les sorties lues par le script (JSON, sha) : un avertissement sur stderr les casserait."""
    r = subprocess.run(args, cwd=PROJ, capture_output=True, encoding="utf-8", errors="replace", timeout=timeout)
    if not merge_stderr:
        return r.returncode, r.stdout.strip()
    return r.returncode, (r.stdout + ("\n" + r.stderr if r.stderr.strip() else "")).strip()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("pr", type=int)
    ap.add_argument("--dbt-select", help="sélecteur dbt des modèles de l'item (dbt build --select …)")
    a = ap.parse_args()

    out = PROJ / ".review" / f"pr-{a.pr}"
    shutil.rmtree(out, ignore_errors=True)
    (out / "checks").mkdir(parents=True)

    code, raw = run([GH, "pr", "view", str(a.pr), "-R", REPO, "--json", "title,body,headRefName,headRefOid,baseRefName,url"], merge_stderr=False)
    if code:
        print(run([GH, "pr", "view", str(a.pr), "-R", REPO])[1])
        return 1
    pr = json.loads(raw)
    _, head = run(["git", "rev-parse", "HEAD"], merge_stderr=False)
    _, branch = run(["git", "rev-parse", "--abbrev-ref", "HEAD"], merge_stderr=False)
    if head != pr["headRefOid"]:
        print(f"Le working tree ({branch} @ {head[:7]}) n'est pas au commit de la PR ({pr['headRefName']} @ {pr['headRefOid'][:7]}) : "
              "faites `git switch` / `git pull` d'abord, le relecteur lit le code du working tree.")
        return 1
    (out / "pr.md").write_text(f"# PR #{a.pr} — {pr['title']}\n\n{pr['url']}\n\nBranche : {pr['headRefName']} @ {pr['headRefOid']}\n\n{pr['body']}\n", encoding="utf-8")

    m = re.search(r"(?i)\b(?:closes|fixes|resolves)\s+#(\d+)", pr["body"])
    if m:
        _, item = run([GH, "issue", "view", m.group(1), "-R", REPO])
        (out / "item.md").write_text(item + "\n", encoding="utf-8")
    else:
        (out / "item.md").write_text("AUCUN « Closes #<n> » dans le corps de la PR.\n", encoding="utf-8")

    _, diff = run([GH, "pr", "diff", str(a.pr), "-R", REPO])
    (out / "diff.patch").write_text(diff + "\n", encoding="utf-8")
    _, log = run(["git", "log", "--reverse", "--format=%h %ad %s", "--date=iso", f"origin/{pr['baseRefName']}..HEAD"])
    (out / "commits.txt").write_text(log + "\n", encoding="utf-8")

    checks = [
        ("sqlfluff_lint", [str(BIN / "sqlfluff"), "lint", "models", "--disable-progress-bar"]),
        ("dbt_parse", [str(BIN / "dbt"), "parse", "--no-use-colors"]),
        ("harness_test_guard", [str(BIN / "python"), "tests/harness/test_guard.py"]),
    ]
    if a.dbt_select:
        checks.append(("dbt_build", [str(BIN / "dbt"), "build", "--no-use-colors", "--select", a.dbt_select]))
    functional = PROJ / "tests" / "functional"
    for f in sorted(functional.glob("test_*.py")):
        checks.append((f"functional_{f.stem}", [str(BIN / "python"), str(f.relative_to(PROJ))]))

    lines = []
    for name, cmd in checks:
        code, txt = run(cmd)
        shown = " ".join(Path(c).name if i == 0 else c for i, c in enumerate(cmd))
        (out / "checks" / f"{name}.txt").write_text(f"$ {shown}\n# code de sortie : {code}\n\n{txt}\n", encoding="utf-8")
        lines.append(f"| `{name}` | `{shown}` | {code} |")

    (out / "README.md").write_text(
        f"# Dossier de preuves — PR #{a.pr}\n\n"
        f"- Généré le {dt.datetime.now().isoformat(timespec='seconds')} par `review_bundle.py`\n"
        f"- Commit relu : `{head}` (branche `{branch}`)\n\n"
        "| Contrôle | Commande | Code de sortie |\n| :--- | :--- | :--- |\n" + "\n".join(lines) + "\n",
        encoding="utf-8",
    )
    print(f"Dossier de preuves : {out.relative_to(PROJ).as_posix()}")
    print("\n".join(lines))
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
