"""Run independent refinements in a job's code directory after baseline validation."""
import csv
import math
from pathlib import Path
import re
import subprocess


def refine(case, variant, **changes):
    prefix = f"../refined/{case}_{variant}"
    text = Path(f"input_{case}.nml").read_text()
    for key, value in dict(changes, out_prefix=prefix).items():
        text, count = re.subn(rf"(?m)^\s*{key}\s*=.*$", f"  {key} = {value!r}", text)
        if count != 1:
            raise ValueError(f"Expected one {key} in input_{case}.nml")
    config = Path(prefix + ".nml")
    config.write_text(text)
    with Path(prefix + ".log").open("w") as log:
        subprocess.run(["./tb_transport", str(config)], stdout=log, check=True)
    return prefix


def table(prefix, quantity, size, width):
    path = Path(f"{prefix}_{quantity}.dat")
    rows = [list(map(float, line.split())) for line in path.read_text().splitlines()[1:]]
    limit = 2 if quantity == "negf_iv" else 5
    if len(rows) != size:
        raise ValueError(f"{path}: expected {size} rows")
    for i, row in enumerate(rows):
        if len(row) != width or not all(map(math.isfinite, row)):
            raise ValueError(f"{path}: malformed row {i}")
        if abs(row[0] - limit * (2 * i / (size - 1) - 1)) > 5e-7:
            raise ValueError(f"{path}: unexpected grid at row {i}")
    return {row[0]: row[1:] for row in rows}


def kg(prefix):
    sigma = table(prefix, "kubo", 401, 5)
    if any(min(values) < 0 for values in sigma.values()):
        raise ValueError(f"{prefix}: negative KG conductivity")
    return [sigma[0][2], sigma[0.5][2]]


def negf(prefix, ne=401):
    trans = table(prefix, "negf_trans", ne, 2)
    cond = table(prefix, "negf_cond", ne, 6)
    iv = table(prefix, "negf_iv", 101, 3)
    quantum = 2 * 1.602176634e-19**2 / 6.62607015e-34
    aspect = 4 * math.sqrt(3)  # Four principal layers in the assessment inputs.
    for energy, (t,) in trans.items():
        expected = (t, quantum * t, t, quantum * t * aspect, 2 * t * aspect)
        if t < 0 or not all(math.isclose(a, b, rel_tol=1e-6) for a, b in zip(cond[energy], expected)):
            raise ValueError(f"{prefix}: inconsistent conductance at {energy} eV")
    for voltage, (amps, microamps) in iv.items():
        if not math.isclose(amps * 1e6, microamps, rel_tol=1e-6) or iv[-voltage][1] != -microamps:
            raise ValueError(f"{prefix}: inconsistent symmetric-bias current at {voltage} V")
    return [trans[0][0], trans[0.5][0], iv[0.48][1], iv[1.52][1]]


Path("../refined").mkdir()
with open("../comparison.csv") as stream:
    comparison = list(csv.DictReader(stream))
if not comparison or any(int(row["outside_tolerance"]) for row in comparison):
    raise ValueError("Baseline comparison did not pass")
print("# Transport validation\n")
print(f"Baseline: {sum(int(r['rows']) for r in comparison)} numbers checked, "
      f"{sum(int(r['different']) for r in comparison)} different, none outside print tolerance.\n")
print("KG grid per axis: 500 / 750 / 1000. Transverse ky: 100 / 200 / 400. Energy points: 401 / 801 / 1601.\n")
print("| Case | Grid | Observable | Original | Finer | Finest | Final absolute change | Within 1% of finest? |")
print("|---|---|---|---:|---:|---:|---:|---|")
reviews = 0
for case in ("pristine", "gap1.0"):
    base = f"../data/{case}"
    kg_values = kg(base)
    if case == "pristine" and not math.isclose(kg_values[0], 4 / math.pi, rel_tol=0.01):
        raise ValueError("Neutral pristine KG conductivity differs from 4/pi by over 1%")
    transport = negf(base)
    for grid, key, sizes in [("KG", "kg_nkx", (750, 1000)), ("ky", "negf_nky", (200, 400)),
                             ("energy", "negf_ne", (801, 1601))]:
        is_kg = grid == "KG"
        levels = [kg_values if is_kg else transport]
        for size in sizes:
            params = dict(kg_nkx=size, kg_nky=size) if is_kg else {key: size}
            prefix = refine(case, f"{grid}{size}", task_mode="kubo" if is_kg else "negf", **params)
            levels.append(kg(prefix) if is_kg else negf(prefix, size if grid == "energy" else 401))
        labels = ["σxx(0) in e²/h", "σxx(0.5 eV) in e²/h"] if is_kg else [
            "T(0)", "T(0.5 eV)", "I(0.48 V) in µA", "I(1.52 V) in µA"]
        for label, (a, b, c) in zip(labels, zip(*levels)):
            stable = max(abs(a-c), abs(b-c)) <= 0.01 * abs(c)
            reviews += not stable
            status = "Yes" if stable else "REVIEW"
            print(f"| {case} | {grid} | {label} | {a:.7g} | {b:.7g} | {c:.7g} | {abs(c-b):.4g} | {status} |")
print("\nBaseline and consistency checks passed. The grid screen compares both coarser levels "
      "with the finest; it does not prove convergence.")
print(f"\nGrid checks requiring review: {reviews}.")
