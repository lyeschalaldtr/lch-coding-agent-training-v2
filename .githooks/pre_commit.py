"""Hook git pre-commit : contrôles rapides, sans connexion Snowflake.

- refuse les secrets et le dossier trainer/ ;
- SQLFluff sur les .sql indexés ;
- dbt parse si le projet dbt change.
Les tests unitaires ne tournent PAS ici : un commit de test unitaire est rouge par définition (TDD).
"""
import re
import subprocess
import sys
from pathlib import Path

BIN = Path(".venv") / "Scripts"
SELECT_STAR = re.compile(r"\bselect\s+(distinct\s+)?(\w+\.)?\*|,\s*(\w+\.)?\*(\s|,|$)", re.IGNORECASE)
SECRETS = re.compile(r"(^|/)(\.env|profiles\.ya?ml)$|\.p8$|rsa_key|(^|/)trainer/|full-build\.ok$")


def staged():
    out = subprocess.run(["git", "diff", "--cached", "--name-only", "--diff-filter=ACMR"], capture_output=True, text=True).stdout
    return [f for f in out.splitlines() if f]


def main() -> int:
    files = staged()
    bad = [f for f in files if SECRETS.search(f)]
    if bad:
        print("pre-commit : fichiers interdits dans un commit (secrets ou trainer/) :\n  " + "\n  ".join(bad))
        return 1

    sql = [f for f in files if f.endswith(".sql") and f.split("/")[0] in ("models", "macros", "snapshots", "tests")]
    if sql:
        stars = [
            f"{f}:{n}"
            for f in sql
            for n, line in enumerate(Path(f).read_text(encoding="utf-8", errors="replace").splitlines(), 1)
            if SELECT_STAR.search(line.split("--")[0])
        ]
        if stars:
            print("pre-commit : pas de `select *` (convention) :\n  " + "\n  ".join(stars))
            return 1
        r = subprocess.run([str(BIN / "sqlfluff"), "lint", "--disable-progress-bar", *sql])
        if r.returncode != 0:
            print("pre-commit : SQLFluff a trouvé des erreurs.")
            return 1

    dbt_files = [f for f in files if f == "dbt_project.yml" or f.split("/")[0] in ("models", "macros", "snapshots", "tests", "seeds")]
    if dbt_files:
        r = subprocess.run([str(BIN / "dbt"), "parse", "--quiet", "--no-use-colors"])
        if r.returncode != 0:
            print("pre-commit : dbt parse échoue.")
            return 1
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
