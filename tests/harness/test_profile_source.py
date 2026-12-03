"""Tests du profileur .claude/skills/explore-source/profile_source.py (défi 2, item #7).

Usage : .venv/Scripts/python.exe tests/harness/test_profile_source.py
Chaque cas vient d'un exemple « étant donné… alors… » de l'item #7 (amélioration du harnais).
"""
import subprocess
import sys
import tempfile
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2]
PROFILER = PROJ / ".claude" / "skills" / "explore-source" / "profile_source.py"
US = PROJ / "data" / "landing" / "dist_us"


def profile(target: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(PROFILER), str(target)], capture_output=True, text=True, encoding="utf-8")
    return r.returncode, r.stdout + r.stderr


def case_ctl_json() -> list[str]:
    """Étant donné SELLOUT_01_2025.ctl, alors le profil dit JSON et liste bottles = 3086, amount = 92956.85."""
    code, out = profile(US / "SELLOUT_01_2025.ctl")
    errs = []
    if code != 0:
        errs.append(f"code de sortie {code}")
    for attendu in ("JSON", "`bottles` = `3086`", "`amount` = `92956.85`"):
        if attendu not in out:
            errs.append(f"« {attendu} » absent")
    if "Séparateur" in out:
        errs.append("le .ctl est encore profilé comme un CSV")
    return errs


def case_paires_dossier() -> list[str]:
    """Étant donné dist_us/, alors le résumé signale les paires .csv / .ctl ; un fichier orphelin est signalé."""
    errs = []
    code, out = profile(US)
    if code != 0:
        errs.append(f"dist_us : code de sortie {code}")
    if "Paires `.csv` / `.ctl` : 18 complète(s)" not in out:
        errs.append("dist_us : 18 paires complètes non signalées")
    if "sans compagnon" in out:
        errs.append("dist_us : orphelin signalé à tort")
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        (d / "SELLOUT_01_2025.csv").write_text("a,b\n1,2\n", encoding="utf-8")
        (d / "SELLOUT_01_2025.ctl").write_text('{"bottles": 1}', encoding="utf-8")
        (d / "SELLOUT_02_2025.csv").write_text("a,b\n1,2\n", encoding="utf-8")
        (d / "SELLOUT_03_2025.ctl").write_text('{"bottles": 1}', encoding="utf-8")
        code, out = profile(d)
        if code != 0:
            errs.append(f"orphelins : code de sortie {code}")
        for attendu in ("Paires `.csv` / `.ctl` : 1 complète(s)", "`SELLOUT_02_2025.csv` sans compagnon `.ctl`",
                        "`SELLOUT_03_2025.ctl` sans compagnon `.csv`"):
            if attendu not in out:
                errs.append(f"orphelins : « {attendu} » absent")
    return errs


def case_ctl_invalide() -> list[str]:
    """Étant donné un .ctl qui n'est pas du JSON valide, alors le profil le dit, sans planter."""
    with tempfile.TemporaryDirectory() as tmp:
        f = Path(tmp) / "SELLOUT_09_2025.ctl"
        f.write_text('{"bottles": 3086, "amount": ', encoding="utf-8")
        code, out = profile(f)
    errs = []
    if code != 0:
        errs.append(f"code de sortie {code}")
    if "JSON invalide" not in out:
        errs.append("« JSON invalide » absent")
    if "Traceback" in out:
        errs.append("le profileur a planté")
    return errs


def main() -> int:
    cases = [case_ctl_json, case_paires_dossier, case_ctl_invalide]
    failed = 0
    for case in cases:
        errs = case()
        status = "OK " if not errs else "ÉCHEC"
        print(f"{status} {case.__name__} : {case.__doc__}")
        for e in errs:
            print(f"      - {e}")
        failed += bool(errs)
    print(f"\n{len(cases) - failed}/{len(cases)} cas verts")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
