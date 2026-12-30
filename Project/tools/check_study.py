"""Test study tables against closed forms, a second solver and the report's tables.

Usage: python3 check_study.py DIRECTORY
Any missing table, changed value or failed test ends with a nonzero exit status.
"""
from pathlib import Path
import sys

import numpy as np

NEW = Path(sys.argv[1]).resolve()
DATA = Path(__file__).resolve().parents[1] / "data"
CASES = ("pristine", "gapped")
TABLES = ["kg_neutrality", "contacts", "zener", "onset", "onset_held", "iv_matrix", "iv_subgap", "length",
          "broadening_1500mV"]
TABLES += [f"{kind}_{case}" for kind in ("trans", "spectra", "iv") for case in CASES]
TABLES += [f"iv_{case}_25meV" for case in CASES]
TABLES += [f"kg_{case}_{eta}meV" for case in CASES for eta in ("100", "50", "25", "12.5")]
G0 = 77.48091729863648  # 2e^2/h in uA/V


def fail(message):
    raise SystemExit(f"FAIL: {message}")


def load(name, folder=NEW):
    path = folder / f"{name}.dat"
    if not path.exists():
        fail(f"{path} is missing")
    table = np.loadtxt(str(path))
    if not np.all(np.isfinite(table)):
        fail(f"{path} has non-finite values")
    return table


def check(label, error, limit):
    print(f"- {label}: {np.max(error):.2g} (limit {limit:g})")
    if not np.max(error) <= limit:
        fail(label)


def ratio(a, b):
    return np.abs(a / b - 1)


def compare(names, reference, produced, floor):
    for name in names:
        old, new = load(name, reference), load(name, produced)
        if old.shape != new.shape:
            fail(f"{name} has shape {new.shape}, expected {old.shape}")
        if not np.allclose(new, old, rtol=1e-5, atol=floor.get(name, 0)):
            fail(f"{name} differs from data/{reference.name}")
    print(f"- {len(names)} tables match data/{reference.name}.")


print("\n## Study behind the report\n")
new = {name: load(name) for name in TABLES}
kg = new["kg_neutrality"]
check("KG at neutrality vs Dirac closed form", ratio(kg[:, 2], kg[:, 3]), 0.02)
for case, gap in zip(CASES, (0, 1)):
    t = new[f"trans_{case}"]
    check(f"{case} matrix T(E) vs exact mode count, absolute", np.abs(t[:, 3] - t[:, 4]), 1e-3)
    iv = new[f"iv_{case}"]
    matrix = new["iv_matrix"]
    for v in (1.5, 2.0):
        row = iv[np.isclose(iv[:, 0], v)][0]
        rows = matrix[(matrix[:, 0] == gap) & (matrix[:, 3] == v)]
        check(f"{case} ramp current at {v} V, matrix vs broadening-free solver", ratio(rows[:, 4], row[3]), 2e-3)
        # Integrate the stored spectrum separately from both solvers.
        spectrum = new[f"spectra_{case}"]
        e, values = spectrum[:, 0], spectrum[:, {1.5: 4, 2.0: 5}[v]]
        kt = 8.617333262e-5 * 300
        y = values * (1 / (1 + np.exp((e - v / 2) / kt)) - 1 / (1 + np.exp((e + v / 2) / kt)))
        check(f"{case} ramp current at {v} V vs its spectrum",
              ratio(G0 * np.sum((y[1:] + y[:-1]) * np.diff(e)) / 2, row[3]), 5e-3)
contacts = new["contacts"]
long = contacts[(contacts[:, 0] == 0) & (contacts[:, 2] == 128)]
check("pristine GL/W at 128 cells vs 4/pi", ratio(long[:, 5], 4 / np.pi), 0.03)
check("pristine Fano factor at 128 cells vs 1/3, absolute", np.abs(long[:, 6] - 1 / 3), 0.005)
small = contacts[(contacts[:, 0] > 0) & (contacts[:, 0] <= 0.4) & (contacts[:, 2] >= 8)]
check("small-gap GL/W vs finite-contact Dirac formula", ratio(small[:, 5], small[:, 8]), 0.04)
zener = new["zener"]
long = zener[(zener[:, 0] == 0) & (zener[:, 1] == 0) & (zener[:, 2] == 32)]
check("pristine T(0,V) at 32 cells vs Landau-Zener", ratio(long[:, 5], long[:, 7]), 0.01)
onset = new["onset"]
near = onset[onset[:, 1] < 1.1e-5]
check("interband current vs 5/2 law at delta = 10 ueV", ratio(near[:, 3], near[:, 7]), 1e-4)
held = new["onset_held"]
check("held-channel table, stored vs recomputed ratios",
      np.abs(held[:, 5:7] - held[:, 2:4] / held[:, 4:5]), 1e-6)
if not np.all((held[:, 6] > 0) & (held[:, 6] < 1) & (held[:, 6] < held[:, 5])):
    fail("a held channel should carry less than the live one and the 5/2 law")

# Transmission through closed channels is residual broadening and round-off.
if NEW != DATA / "study":
    compare(TABLES, DATA / "study", NEW, {"trans_gapped": 1e-13, "trans_pristine": 1e-13, "length": 1e-13,
                                          "broadening_1500mV": 1e-13, "iv_matrix": 1e-13})
refined = NEW.parent / "refined"
if refined.is_dir():
    names = [path.stem for path in sorted((DATA / "m2").glob("*.dat"))]
    if len(names) != 8:
        fail("data/m2 should hold eight tables")
    compare(names, DATA / "m2", refined, dict.fromkeys(names, 1e-13))
print("\nStudy checks passed.")
