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


def table(prefix, quantity, size, width, limit=None):
    path = Path(f"{prefix}_{quantity}.dat")
    rows = [list(map(float, line.split())) for line in path.read_text().splitlines()[1:]]
    if limit is None:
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


def bias_sweep(case, variant, nky, ne, nv, vmax, **changes):
    prefix = refine(case, variant, task_mode="bias", negf_nky=nky, negf_ne=ne,
                    negf_emin=-2, negf_emax=2, negf_nv=nv, negf_vmin=-vmax, negf_vmax=vmax, **changes)
    currents = table(prefix, "bias_iv", nv, 3, vmax)
    spectra = Path(prefix + "_bias_trans.dat").read_text().splitlines()[1:]
    if len(spectra) != ne * nv or currents[0] != [0, 0]:
        raise ValueError(f"{prefix}: incomplete spectra or nonzero equilibrium current")
    results = {}
    equilibrium = {}
    for i, (v, (ramp, fixed)) in enumerate(currents.items()):
        spectrum = {}
        for j, line in enumerate(spectra[i*ne:(i+1)*ne]):
            voltage, energy, t, control = map(float, line.split())
            # One interlayer bond channel per ky in the four-site strip.
            if (voltage != v or not math.isclose(energy, -2 + 4*j/(ne-1), abs_tol=1e-12)
                    or not 0 <= t <= 1 or not 0 <= control <= 1 or (v == 0 and t != control)
                    or control != equilibrium.setdefault(energy, control)):
                raise ValueError(f"{prefix}: invalid transmission at {v} V, {energy} eV")
            spectrum[energy] = (t, control)
        if v and (v*ramp <= 0 or v*fixed <= 0 or math.isclose(fixed, ramp)
                  or all(t == control for t, control in spectrum.values())):
            raise ValueError(f"{prefix}: check bias-dependent current at {v} V")
        results[v] = [*spectrum[0], *spectrum[0.5], ramp, fixed]
    return results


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

refine("pristine", "intermediate", task_mode="check_model", gap_delta=0.4)
print("\nK-point gap checks passed for 0, 0.4 and 1 eV.")
for case, reference in [("pristine", 1.1498623), ("gap1.0", 0.000634719)]:
    original = refine(case, "control", task_mode="negf")
    log = Path(original + ".log").read_text()
    exact = float(log.split("Fixed I(0.50 V) in uA:")[1].split()[0])
    if not math.isclose(exact, reference, rel_tol=1e-6):
        raise ValueError(f"{case}: fixed-spectrum 0.50 V reference mismatch")
    print(f"\n## {case}: original fixed spectrum at 0.50 V: {exact:.7g} µA")
    print("\nOriginal energy and bias axes with finer transverse sampling:\n")
    controls = {}
    for nky in (800, 1600):
        controls[nky] = negf(refine(case, f"ky{nky}", task_mode="negf", negf_nky=nky))
        t0, edge, low, high = controls[nky]
        print(f"- {nky} ky: T(0) = {t0}, T(0.5 eV) = {edge}, I(0.48 V) = {low} µA, I(1.52 V) = {high} µA.")
    print("\nMatched grids, η = 0.025 eV. Each pair is ramp / fixed. Currents in µA.")
    print("\n| ky | energies | V | T(0) | T(0.5 eV) | I |")
    print("|---:|---:|---:|---:|---:|---:|")
    selected = bias_sweep(case, "selected", 800, 321, 17, 2)
    differences = []
    for nky, ne, variant in [(800, 321, "selected"), (1600, 321, "dense"), (800, 641, "fine")]:
        samples = selected if variant == "selected" else bias_sweep(case, variant, nky, ne, 7, 1.5)
        for actual, expected in zip(samples[0][0:4:2], controls[nky][:2]):
            if not math.isclose(actual, expected, rel_tol=1e-6):
                raise ValueError(f"{case}: zero-bias transmission differs from the separate control")
        for v in (0, 0.5, 1.5):
            values = samples[v]
            pairs = " | ".join(f"{a:.6g} / {b:.6g}" for a, b in zip(values[::2], values[1::2]))
            print(f"| {nky} | {ne} | {v} | {pairs} |")
        if variant != "selected":
            errors = [[abs(x-y) for x, y in zip(selected[v], samples[v])] for v in samples]
            dt = max(max(row[:4]) for row in errors)
            di = max(max(row[4:]) for row in errors)
            differences.append(f"- {variant}: max |ΔT| = {dt:.3g}, max |ΔI| = {di:.3g} µA.")
    print("\n" + "\n".join(differences))
    # Mirroring the strip exchanges A and B as well as the contacts.
    mirror = selected if case == "pristine" else bias_sweep(case, "mirror", 800, 321, 7, 1.5, gap_delta=-1.0)
    for v, values in mirror.items():
        if not math.isclose(values[4], -selected[-v][4], rel_tol=1e-8, abs_tol=1e-12):
            raise ValueError(f"{case}: reflected device failed current reversal at {v} V")
    print("- Reflected device: current reverses when the contacts and sublattices are exchanged.")
    print("\nZero-bias broadening sensitivity (9600 ky, three energy probes only):\n")
    for eta in (0.025, 0.005, 0.001):
        probe = refine(case, f"eta{eta}", task_mode="probe", negf_nky=9600, negf_ne=3,
                       negf_emin=-0.5, negf_emax=0.5, negf_eta=eta)
        t = table(probe, "negf_trans", 3, 2, 0.5)
        if any(not 0 <= value <= 1 for value, in t.values()):
            raise ValueError(f"{probe}: invalid transmission")
        print(f"- η = {eta} eV: T(0) = {t[0][0]}, T(0.5 eV) = {t[0.5][0]}")
