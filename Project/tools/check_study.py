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
TABLES = ["kg_neutrality", "contacts", "zener", "onset", "onset_held", "iv_matrix", "iv_subgap", "window", "length",
          "broadening_1500mV", "bands", "dos", "resolved", "thermal", "gap_sweep", "conductance_300K",
          "kg_coarse_mesh", "grid_control", "onset_determinants", "material_scales", "method_scales"]
TABLES += [f"{kind}_{case}" for kind in ("trans", "spectra", "iv") for case in CASES]
TABLES += [f"iv_{case}_25meV" for case in CASES]
TABLES += [f"kg_{case}_{eta}meV" for case in CASES for eta in ("100", "50", "25", "12.5")]
G0 = 77.48091729863648  # 2e^2/h in uA/V
KT = 8.617333262e-5 * 300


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
bands = new['bands']
check('bands at Gamma, M and K (eV)', abs(bands[[0, 120, 240], 3:] -
      np.hypot(np.array([8.1, 2.7, 0])[:, None], [0, 0.2, 0.5])), 1e-6)
dos = new['dos']
check('integrated DOS per cell including spin', abs(np.sum(dos[:, 1:], axis=0) * 0.05 - 4), 1e-6)
low = dos[(dos[:, 0] > 0) & (dos[:, 0] < 0.3)]
cell_area = np.sqrt(3) * 2.46**2 / 2
hv = np.sqrt(3) * 2.46 * 2.7 / 2
check('pristine low-energy DOS vs Dirac cone', ratio(low[:, 1], 2 * cell_area * low[:, 0] / (np.pi * hv**2)), 0.01)
for column, gap in ((2, 0.4), (3, 1)):
    check('DOS inside gap', dos[abs(dos[:, 0]) < gap/2, column], 0)
resolved = new['resolved']
if np.any((resolved[:, 1:] < -1e-12) | (resolved[:, 1:] > 1+1e-8)):
    fail('mode transmission outside the single-channel range')
check('full-zone momentum grid', abs(resolved[:, 0] - np.arange(1200)/1200), 1e-8)
check('opposite transverse momenta', abs(resolved[1:, 1:] - resolved[:0:-1, 1:]), 1e-7)
sweep = new['gap_sweep']
check('gap settings', abs(sweep[:, 0] - [0, 0.1, 0.2, 0.4, 0.7, 1]), 0)
check('mean of resolved modes vs real-energy spectrum',
      abs(np.mean(resolved[:, 1:], axis=0) - sweep[[0, 3, 5], 3]), 1e-6)
if np.any(np.diff(sweep[:, 1:], axis=0) >= 0):
    fail('expected decreasing in-band conductivities, midgap T and currents across the selected gaps')
for case, row in zip(CASES, sweep[[0, -1]]):
    kg = new[f'kg_{case}_50meV']
    t = new[f'trans_{case}']
    s = new[f'spectra_{case}']
    iv = new[f'iv_{case}']
    ref = [kg[kg[:, 0] == 1, 1].item(), 8 * np.sqrt(3) * t[t[:, 0] == 1, 3].item(),
           s[s[:, 0] == 0, 4].item(), *iv[iv[:, 0] == 1.5, 3:5][0]]
    check(f'{case} gap sweep vs original spectra and currents', ratio(row[1:], ref), 1e-6)
warm = new['conductance_300K']
check('300 K conductivity of the uniform device vs averaged mode count', ratio(warm[:, 2], warm[:, 3]), 1e-3)
thermal = new['thermal']
check('thermal current components sum to ramp current', ratio(thermal[:, 3]+thermal[:, 4], thermal[:, 5]), 1e-7)
if np.any(thermal[thermal[:, 2] <= thermal[:, 0], 3] != 0):
    fail('interband current at or below threshold')
for case, gap in zip(CASES, (0, 1)):
    t = thermal[(thermal[:, 0] == gap) & (thermal[:, 1] == 300)]
    iv = new['iv_' + case]
    check('300 K sweep vs original bias points', abs(t[:, 3:] - iv[np.isin(iv[:, 0], t[:, 2]), 1:5]), 1e-7)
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
        y = values * (1 / (1 + np.exp((e - v / 2) / KT)) - 1 / (1 + np.exp((e + v / 2) / KT)))
        check(f"{case} ramp current at {v} V vs its spectrum",
              ratio(G0 * np.sum((y[1:] + y[:-1]) * np.diff(e)) / 2, row[3]), 5e-3)
window = new['window']
check('energy grid for window test', abs(window[:, 1] - np.linspace(-1, 1, 2001)), 1e-12)
check('bias for window test', abs(window[:, 0] - 0.1), 0)
for reach in (0.32, 1.0):
    sample = window[abs(window[:, 1]) <= reach]
    e = sample[:, 1]
    weight = 1 / (1 + np.exp((e - .05) / KT)) - 1 / (1 + np.exp((e + .05) / KT))
    y = sample[:, 2:4] * weight[:, None]
    current = G0 * .001 * np.sum(y[1:] + y[:-1], axis=0) / 2
    # The narrow reference is the output from the pre-guard Fortran build (3441414).
    expected = [1.51139e-13, 1.46938e-13] if reach == .32 else window[:, 4:6]
    check(f'window replay at ±{reach} eV', ratio(current, expected), 1e-5)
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
