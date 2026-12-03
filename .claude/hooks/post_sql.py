"""Hook PostToolUse (défi 1) : après chaque modification sous models/, lint SQLFluff + compilation dbt.

Code 2 + erreurs sur stderr = l'agent reçoit l'erreur et doit corriger.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

PROJ = Path(os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd())
BIN = PROJ / ".venv" / "Scripts"
# SQLFluff (AM04) ne signale pas `select * from <cte>` : contrôle explicite de la convention.
SELECT_STAR = re.compile(r"\bselect\s+(distinct\s+)?(\w+\.)?\*|,\s*(\w+\.)?\*(\s|,|$)", re.IGNORECASE)


def run(args):
    r = subprocess.run(args, cwd=PROJ, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=110)
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> None:
    sys.stderr.reconfigure(encoding="utf-8")
    data = json.loads(sys.stdin.buffer.read().decode("utf-8"))
    fp = (data.get("tool_input") or {}).get("file_path")
    if not fp:
        sys.exit(0)
    path = Path(fp).resolve()
    try:
        rel = path.relative_to(PROJ.resolve())
    except ValueError:
        sys.exit(0)
    if not rel.parts or rel.parts[0] not in ("models", "macros", "snapshots", "tests"):
        sys.exit(0)

    errors = []
    if path.suffix == ".sql":
        for n, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if SELECT_STAR.search(line.split("--")[0]):
                errors.append(f"Convention ({rel}:{n}) : pas de `select *`, listez les colonnes explicitement.")
        code, out = run([str(BIN / "sqlfluff"), "lint", str(rel), "--disable-progress-bar"])
        if code != 0:
            errors.append(f"SQLFluff ({rel}) :\n{out}")
        if rel.parts[0] == "models":
            code, out = run([str(BIN / "dbt"), "compile", "--quiet", "--no-use-colors", "--select", path.stem])
            if code != 0:
                errors.append(f"dbt compile --select {path.stem} :\n{out}")
    elif path.suffix in (".yml", ".yaml"):
        code, out = run([str(BIN / "dbt"), "parse", "--quiet", "--no-use-colors"])
        if code != 0:
            errors.append(f"dbt parse :\n{out}")

    if errors:
        print("Le hook post-modification a trouvé des erreurs, corrigez-les avant de continuer :\n\n" + "\n\n".join(errors), file=sys.stderr)
        sys.exit(2)
    sys.exit(0)


if __name__ == "__main__":
    main()
