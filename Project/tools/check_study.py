"""Test study tables against closed forms and against the tables behind the report.

Usage: python3 check_study.py NEW_DIRECTORY
"""
from pathlib import Path
import sys

import numpy as np

NEW = Path(sys.argv[1])
REFERENCE = Path(__file__).resolve().parents[1] / "data" / "study"


def load(name):
    return np.loadtxt(str(NEW / name))


def check(label, error, limit):
    print(f"- {label}: {error:.2g} (limit {limit:g})")
    if not error <= limit:
        raise SystemExit(f"FAIL: {label}")


print("\n## Coherent-limit study\n")
kg = load("kg_neutrality.dat")
check("KG at neutrality vs Dirac closed form, relative", np.max(np.abs(kg[:, 2] / kg[:, 3] - 1)), 0.02)
for case in ("pristine", "gapped"):
    t = load(f"trans_{case}.dat")
    check(f"{case} T(E) vs exact mode count, absolute", np.max(np.abs(t[:, 3] - t[:, 4])), 1e-3)
    iv = load(f"iv_{case}.dat")[1:]
    check(f"{case} fixed-profile current vs exact modes, relative", np.max(np.abs(iv[:, 2] / iv[:, 3] - 1)), 0.06)
contacts = load("contacts.dat")
long_channels = contacts[(contacts[:, 0] == 0) & (contacts[:, 2] == 128)]
check("pristine GL/W vs 4/pi at 128 cells, relative", np.max(np.abs(long_channels[:, 5] * np.pi / 4 - 1)), 0.03)
check("pristine Fano factor vs 1/3 at 128 cells", np.max(np.abs(long_channels[:, 6] - 1 / 3)), 0.005)
zener = load("zener.dat")
long_pristine = zener[(zener[:, 0] == 0) & (zener[:, 1] == 0) & (zener[:, 2] == 32)]
check("pristine T(0,V) vs Landau-Zener at 32 cells, relative",
      np.max(np.abs(long_pristine[:, 5] / long_pristine[:, 7] - 1)), 0.01)
check("pristine polarity symmetry, relative",
      np.max(np.abs(zener[zener[:, 0] == 0][:, 5] / zener[zener[:, 0] == 0][:, 6] - 1)), 1e-9)

def compare(reference, produced):
    for path in sorted(reference.glob("*.dat")):
        if not (produced / path.name).exists():
            raise SystemExit(f"FAIL: {path.name} is missing")
        old, new = np.loadtxt(str(path)), np.loadtxt(str(produced / path.name))
        if old.shape != new.shape:
            raise SystemExit(f"FAIL: {path.name} has shape {new.shape}, expected {old.shape}")
        # Values below 1e-13 come from residual broadening and round-off.
        if not np.allclose(new, old, rtol=1e-5, atol=1e-13):
            raise SystemExit(f"FAIL: {path.name} differs from {reference.name}")
    print(f"- All tables match data/{reference.name}.")


if NEW.resolve() != REFERENCE:
    compare(REFERENCE, NEW)
# run_hpc.sh leaves the finite-broadening controls next to the study tables.
refined = NEW.resolve().parent / "refined"
if refined.is_dir():
    compare(REFERENCE.parent / "m2", refined)
print("\nStudy checks passed.")
