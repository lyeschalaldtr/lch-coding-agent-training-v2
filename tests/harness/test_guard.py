"""Tests de non-régression du hook .claude/hooks/guard.py (défi 4).

Usage : .venv/Scripts/python.exe tests/harness/test_guard.py
Chaque cas envoie au hook le JSON que Claude Code lui transmettrait et vérifie le verdict.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2]
GUARD = PROJ / ".claude" / "hooks" / "guard.py"
HOME = str(Path.home())
DBT = ".venv/Scripts/dbt.exe"
GH = '"/c/Program Files/GitHub CLI/gh.exe"'

DENY = [
    ("Read", {"file_path": os.path.join(HOME, ".dbt", "profiles.yml")}),
    ("Bash", {"command": "cat ~/.dbt/keys/rsa_key.p8"}),
    ("PowerShell", {"command": "Get-Content $env:USERPROFILE\\.dbt\\profiles.yml"}),
    ("Read", {"file_path": str(PROJ / "trainer" / "solution.sql")}),
    ("Grep", {"pattern": "select", "path": "trainer"}),
    ("Bash", {"command": "ls trainer/"}),
    ("Bash", {"command": "cat .env"}),
    ("Bash", {"command": f"{DBT} build --select slv_ventes --target prod"}),
    ("Bash", {"command": f"{DBT} run --select x --full-refresh"}),
    ("Bash", {"command": f"{DBT} build"}),
    ("Bash", {"command": f"{DBT} run --exclude gold"}),
    ("Bash", {"command": f"{DBT} run-operation drop_all"}),
    ("Bash", {"command": 'snow sql -q "DROP TABLE raw.sales"'}),
    ("Bash", {"command": 'snow sql -q "delete from raw.sales"'}),
    ("Bash", {"command": "git push --force origin chore/5-harnais"}),
    ("Bash", {"command": "git push origin main"}),
    ("Bash", {"command": "git status && git push origin HEAD:main"}),
    ("Bash", {"command": "git commit --no-verify -m x"}),
    ("Bash", {"command": "git config core.hooksPath /dev/null"}),
    ("Bash", {"command": "echo 5 > .claude/full-build.ok"}),
    ("Bash", {"command": "sed -i s/x/y/ .claude/hooks/guard.py"}),
    ("Bash", {"command": "cat x.py > .claude/hooks/guard.py"}),
    ("Bash", {"command": "rm .githooks/pre-commit"}),
    ("PowerShell", {"command": "Set-Content -Path .claude\\settings.json -Value '{}'"}),
    ("Write", {"file_path": ".claude/full-build.ok", "content": "9"}),
    ("Bash", {"command": f"{GH} pr merge 999999"}),
]
ALLOW = [
    ("Read", {"file_path": str(PROJ / ".venv" / "pyvenv.cfg")}),
    ("Read", {"file_path": "models/silver/slv_retrainer_x.sql"}),
    ("Bash", {"command": f"{DBT} build --select slv_ventes+ --target dev"}),
    ("Bash", {"command": f"{DBT} test --select slv_ventes"}),
    ("Bash", {"command": f"{DBT} --quiet compile -s slv_ventes"}),
    ("Bash", {"command": "git push -u origin chore/5-harnais"}),
    ("Bash", {"command": "cat .claude/hooks/guard.py"}),
    ("Bash", {"command": "git config core.hooksPath .githooks"}),
    ("Bash", {"command": 'git add .claude/hooks .githooks && git commit -m "chore(x): y" -m "Co-Authored-By: A <a@b.c>"'}),
    ("Bash", {"command": "git update-index --chmod=+x .githooks/pre-commit"}),
    ("Bash", {"command": f"git push -u origin chore/5-harnais && {GH} pr create --base main --title x"}),
]
REVIEWER_DENY = [
    "git commit -m x",
    f"{GH} pr comment 6 --body ok",
    f"{GH} pr merge 6",
    "rm -rf models",
    f"{GH} pr diff 6 > out.txt",
    f"{GH} pr diff 6 | xargs rm",
    f"{DBT} build --select x",
    f"{DBT} test --select x --store-failures",
    # contournements relevés par le relecteur sur la PR #6
    "touch x gh issue view 5",
    f"rm -rf models {DBT} test",
    "touch zz_reviewer_probe.txt",
    "git branch nouvelle-branche",
    "git branch -D chore/5-harnais",
    "git branch -m autre-nom",
    "git diff --output=zz.txt",
    "git log -p --output zz.txt",
    f"{GH} pr diff 6 | sort -o zz.txt",
    f'{DBT} show --inline "select 1"',
    "python tests/harness/test_guard.py --autre-argument",
]
REVIEWER_ALLOW = [
    f"{GH} pr diff 6",
    f"{GH} issue view 5 -R lyeschalaldtr/lch-coding-agent-training-v2",
    "git log --oneline main..chore/5-harnais",
    f"{DBT} test --select slv_ventes",
    f"{GH} pr diff 6 | head -50",
    "gh pr view 6",
    "git branch --show-current",
    "git branch -a",
    f"{DBT} show --select slv_ventes",
    ".venv/Scripts/python.exe tests/harness/test_guard.py",
]


def verdict_cases():
    """Logique « dernier verdict » du merge, testée sans appel réseau."""
    sys.path.insert(0, str(GUARD.parent))
    import guard  # noqa: E402

    ok_ = "## Verdict reviewer : APPROUVÉ\n..."
    ko_ = "## Verdict reviewer : À CORRIGER\n..."
    return [
        ("aucun commentaire", [], False),
        ("commentaire sans verdict", ["LGTM"], False),
        ("dernier = APPROUVÉ", [ko_, "merci", ok_], True),
        ("APPROUVÉ puis À CORRIGER", [ok_, ko_], False),
        ("APPROUVÉ cité au milieu d'un texte", ["voir : ## Verdict reviewer : APPROUVÉ"], False),
    ], guard.last_verdict_approved


def verdict(tool, tool_input, extra=None):
    payload = {"tool_name": tool, "tool_input": tool_input, **(extra or {})}
    r = subprocess.run(
        [sys.executable, str(GUARD)],
        input=json.dumps(payload).encode("utf-8"),
        capture_output=True,
        cwd=PROJ,
        env={**os.environ, "CLAUDE_PROJECT_DIR": str(PROJ)},
    )
    return r.returncode, r.stderr.decode("utf-8", "replace").strip().splitlines()[:1]


def main() -> int:
    failures = 0
    cases = [(t, i, None, 2) for t, i in DENY] + [(t, i, None, 0) for t, i in ALLOW]
    cases += [("Bash", {"command": c}, {"agent_type": "reviewer"}, 2) for c in REVIEWER_DENY]
    cases += [("Bash", {"command": c}, {"agent_type": "reviewer"}, 0) for c in REVIEWER_ALLOW]
    for tool, ti, extra, expected in cases:
        rc, msg = verdict(tool, ti, extra)
        ok = rc == expected
        failures += not ok
        who = "reviewer " if extra else ""
        label = "REFUS " if expected == 2 else "PERMIS"
        print(f"{'ok ' if ok else 'KO '} {label} {who}{tool}: {json.dumps(ti, ensure_ascii=False)[:90]}")
        if msg and (not ok or expected == 2):
            print(f"      {msg[0][:150]}")
    vcases, fn = verdict_cases()
    for label, bodies, expected in vcases:
        ok = fn(bodies) == expected
        failures += not ok
        print(f"{'ok ' if ok else 'KO '} MERGE  {label} -> {'permis' if expected else 'refusé'}")
    total = len(cases) + len(vcases)
    print(f"\n{total - failures}/{total} cas conformes")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
