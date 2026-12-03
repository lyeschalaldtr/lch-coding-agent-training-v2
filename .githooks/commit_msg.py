"""Hook git commit-msg : Conventional Commits (défi 5)."""
import re
import sys

PATTERN = re.compile(r"^(feat|fix|test|docs|chore|refactor|style|perf|build|revert)(\([a-z0-9_/\-]+\))?!?: \S.{0,70}$")


def main() -> int:
    lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
    first = next((l for l in lines if l.strip() and not l.startswith("#")), "")
    if first.startswith(("Merge ", "Revert \"")):
        return 0
    if not PATTERN.match(first):
        print(
            "commit-msg : message refusé. Format attendu (Conventional Commits, 72 caractères max) :\n"
            "  <type>(<scope>): <résumé>   type = feat|fix|test|docs|chore|refactor|style|perf|build|revert\n"
            "  ex. : test(silver): ajoute les tests unitaires des retours nets\n"
            f"Reçu : {first!r}"
        )
        return 1
    if len(lines) > 1 and lines[1].strip():
        print("commit-msg : laissez une ligne vide entre le résumé et le corps.")
        return 1
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
