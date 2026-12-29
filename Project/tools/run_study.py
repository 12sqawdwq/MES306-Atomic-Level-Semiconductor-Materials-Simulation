"""Run the coherent-limit study and write every table used by the report.

Usage, from Project/code after `bash build.sh`:
    python3 ../tools/run_study.py [output directory, default ../data/study]

Fortran does all transport calculations. Python writes namelists, collects
tables and evaluates the closed-form results that test them.
"""
import math
from pathlib import Path
import re
import subprocess
import sys
import tempfile

import numpy as np

A = 2.46                              # lattice constant and strip width, angstrom
T_HOP = 2.7                           # eV
HV = math.sqrt(3) / 2 * A * T_HOP     # hbar*v, eV angstrom
CELL = math.sqrt(3) * A               # four-atom cell length, angstrom
KT = 8.617333262e-5 * 300             # eV
G0 = 77.48091729863648                # 2e^2/h, uA/V
COHERENT = 1e-6                       # eV
CASES = {"pristine": 0.0, "gapped": 1.0}
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else "../data/study").resolve()
TMP = Path(tempfile.mkdtemp())
TEMPLATE = Path("input_pristine.nml").read_text()


def fortran(suffix, **settings):
    """Run one namelist and return its output table."""
    text = TEMPLATE
    for key, value in dict(settings, out_prefix=str(TMP / "run")).items():
        text, found = re.subn(rf"(?m)^\s*{key}\s*=.*$", f"  {key} = {value!r}", text)
        if not found:
            text = text.replace("\n/", f"\n  {key} = {value!r}\n/")
    (TMP / "run.nml").write_text(text)
    subprocess.run(["./tb_transport", str(TMP / "run.nml")], check=True, stdout=subprocess.DEVNULL)
    return np.loadtxt(TMP / f"run_{suffix}.dat")


def save(name, header, rows):
    np.savetxt(OUT / name, np.array(rows, dtype=float), fmt="%.8g", header=header)
    print("wrote", name, flush=True)


def trapezoid(y, x):
    return float(np.sum((y[1:] + y[:-1]) * np.diff(x)) / 2)


def kg_dirac(energy, mass, eta):
    """Bubble conductivity (e^2/h) of a massive Dirac cone with constant broadening."""
    e = np.maximum(np.abs(energy), 1e-9)
    angle = np.pi / 2 + np.arctan((e**2 - eta**2 - mass**2) / (2 * e * eta))
    return 2 / np.pi * (1 + (e**2 + eta**2 - mass**2) / (2 * e * eta) * angle)


def modes(energy, mass):
    """Exact open-channel count per repeat of the uniform lattice as eta -> 0."""
    x = np.sqrt(np.maximum(np.asarray(energy)**2 - mass**2, 0)) / T_HOP
    low = np.arccos((1 - np.minimum(x, 1)) / 2) - np.arccos((1 + np.minimum(x, 1)) / 2)
    return 2 / np.pi * np.where(x < 1, low, np.arccos(np.clip((x - 1) / 2, -1, 1)))


def zener(field, mass):
    """Landau-Zener transmission per repeat (both valleys); field in eV/angstrom."""
    return A / np.pi * np.sqrt(field / HV) * np.exp(-np.pi * mass**2 / (HV * field))


def pseudodiffusive(u):
    """Dirac sheet GL/W (e^2/h) at neutrality between highly doped contacts, u = mL/hv."""
    x = np.linspace(0, 40, 400001)
    return 4 / np.pi * trapezoid(np.cosh(np.sqrt(x**2 + u**2))**-2.0, x)


def window(v):
    return lambda e: 1 / (1 + np.exp((e - v / 2) / KT)) - 1 / (1 + np.exp((e + v / 2) / KT))


OUT.mkdir(parents=True, exist_ok=True)

# 1. Kubo-Greenwood: how sigma depends on broadening.
rows = []
for eta in (0.1, 0.05, 0.025, 0.0125):
    for case, gap in CASES.items():
        mesh = 750 if eta >= 0.05 else 3000
        s = fortran("kubo", task_mode="kubo", gap_delta=gap, kg_eta=eta, kg_nkx=mesh, kg_nky=mesh)
        save(f"kg_{case}_{eta * 1e3:g}meV.dat", "E(eV) sigma_xx(e2/h) Dirac_closed_form",
             np.column_stack([s[:, 0], s[:, 3], kg_dirac(s[:, 0], gap / 2, eta)]))
        rows.append([gap, eta, s[200, 3], kg_dirac(0, gap / 2, eta)])
save("kg_neutrality.dat", "gap(eV) eta(eV) sigma_xx(0) Dirac_closed_form", rows)

# 2. Uniform device at equilibrium: broadening versus the exact mode count.
for case, gap in CASES.items():
    columns = []
    for eta in (0.025, 0.001, COHERENT):
        s = fortran("channel", task_mode="channel", gap_delta=gap, negf_eta=eta, negf_vmax=0.0,
                    negf_nky=8000, negf_ne=301, negf_emin=-3.0, negf_emax=3.0)
        columns.append(s[:, 1])
    save(f"trans_{case}.dat", "E(eV) T(25meV) T(1meV) T(1ueV) exact_modes",
         np.column_stack([s[:, 0], *columns, modes(s[:, 0], gap / 2)]))

# 3. Highly doped contacts at neutrality: conductivity and shot noise versus length.
neutral = dict(negf_ne=3, negf_emin=-0.01, negf_emax=0.01, negf_eta=COHERENT)
rows = []
for gap in (0.0, 0.1, 0.2, 0.4, 1.0):
    for shift in ((-0.5, -1.0, -1.5) if gap == 0 else (-1.0,)):
        for cells in (4, 8, 16, 32, 64, 128):
            s = fortran("channel", task_mode="channel", gap_delta=gap, negf_nx_dev=cells, negf_vmax=0.0,
                        negf_lead_shift=shift, negf_nky=8000, **neutral)[1]
            u = gap / 2 * cells * CELL / HV
            rows.append([gap, shift, cells, cells * CELL, u, s[2], s[3], pseudodiffusive(u)])
save("contacts.dat", "gap(eV) lead_shift(eV) cells L(A) u=mL/hv GL/W(e2/h) Fano Dirac_GL/W", rows)

# 4. Midgap transmission under bias against Landau-Zener, for two potential profiles.
rows = []
for gap in (0.0, 0.4, 1.0):
    for ramp in ("atom", "layer"):
        for cells in (4, 8, 16, 32):
            for v in (1.2, 1.4, 1.6, 1.8, 2.0):
                t = [fortran("channel", task_mode="channel", gap_delta=gap, negf_nx_dev=cells,
                             negf_vmax=sign * v, negf_ramp=ramp, negf_nky=8000, **neutral)[1, 1]
                     for sign in (1, -1)]
                field = v / (cells * CELL)
                rows.append([gap, ramp == "layer", cells, v, field, *t, zener(field, gap / 2)])
save("zener.dat", "gap(eV) layer_ramp cells V F(eV/A) T(0,+V) T(0,-V) Landau_Zener", rows)

# 5. Coherent current-voltage curves with an atom-resolved linear potential.
def bias(gap, nky=2000, ne=401, nv=41, vmin=0.0, vmax=2.0, eta=COHERENT, ramp="atom"):
    iv = fortran("bias_iv", task_mode="bias", gap_delta=gap, negf_eta=eta, negf_ramp=ramp, negf_nky=nky,
                 negf_ne=ne, negf_emin=-2.0, negf_emax=2.0, negf_nv=nv, negf_vmin=vmin, negf_vmax=vmax)
    return iv, np.loadtxt(TMP / "run_bias_trans.dat").reshape(nv, ne, 4)


e = np.linspace(-3, 3, 60001)
checks = []
for case, gap in CASES.items():
    iv, spectra = bias(gap)
    exact = [G0 * trapezoid(modes(e, gap / 2) * window(v)(e), e) for v in iv[:, 0]]
    save(f"iv_{case}.dat", "V I_ramp(uA) I_fixed(uA) I_fixed_exact(uA)", np.column_stack([iv, exact]))
    save(f"spectra_{case}.dat", "E(eV) T(0V) T(0.5V) T(1V) T(1.5V) T(2V)",
         np.column_stack([spectra[0, :, 1], *(spectra[k, :, 2] for k in (0, 10, 20, 30, 40))]))
    for label, change in enumerate((dict(nky=4000), dict(ne=801))):
        fine = bias(gap, nv=5, **change)[0]
        for a, b in zip(iv[::10][1:], fine[1:]):
            checks.append([gap, label, a[0], a[1], b[1], a[2], b[2]])
save("iv_convergence.dat", "gap change(0:2x_ky,1:2x_E) V ramp ramp_refined fixed fixed_refined", checks)

reverse = bias(1.0, nv=9, vmin=-2.0, vmax=0.0)[0][::-1]
save("iv_gapped_reverse.dat", "V I_ramp(uA) I_fixed(uA)", reverse)

# 6. Below eV = gap the ramp has no window with open modes in both leads.
rows = []
for eta in (1e-4, 1e-5, 1e-6, 1e-7, 1e-9):
    for v in (0.25, 0.75):
        rows.append([eta, v, bias(1.0, nv=1, vmin=v, vmax=v, eta=eta)[0][1]])
save("iv_subgap.dat", "eta(eV) V I_ramp(uA)", rows)

# 7. Uniform device: geometric scaling of GL/W versus attenuation by broadening.
rows = []
for gap in CASES.values():
    for eta in (0.025, COHERENT):
        for cells in (2, 4, 8, 16):
            s = fortran("channel", task_mode="channel", gap_delta=gap, negf_nx_dev=cells, negf_eta=eta, negf_vmax=0.0,
                        negf_nky=8000, negf_ne=3, negf_emin=-1.0, negf_emax=1.0)
            for energy, t, sheet, _ in s[1:]:
                rows.append([gap, eta, cells, cells * CELL, energy, t, G0 * t, sheet, modes(energy, gap / 2)])
save("length.dat", "gap(eV) eta(eV) cells L(A) E(eV) T G(uA/V) GL/W(e2/h) exact_modes", rows)

# 8. Broadening and grid sensitivity at 1.5 V for the per-cell ramp of the control.
rows = []
for gap in CASES.values():
    for eta, nky, ne in ((0.025, 2000, 401), (0.005, 2000, 401), (0.001, 2000, 401), (COHERENT, 2000, 401),
                         (0.001, 4000, 401), (0.001, 2000, 801)):
        iv, spectrum = bias(gap, nky=nky, ne=ne, nv=1, vmin=1.5, vmax=1.5, eta=eta, ramp="layer")
        at = {round(row[1], 6): row for row in spectrum[0]}
        rows.append([gap, eta, nky, ne, at[0.0][2], at[0.0][3], at[0.75][2], at[0.75][3], iv[1], iv[2]])
save("broadening_1500mV.dat", "gap eta nky ne ramp_T(0) fixed_T(0) ramp_T(0.75) fixed_T(0.75) I_ramp(uA) I_fixed(uA)", rows)

# 9. Both polarities near eV = gap, then a finer step across the onset.
rows = []
for gap in CASES.values():
    for nv, low, high in ((11, 0.75, 1.25), (11, -1.25, -0.75), (9, 1.0, 1.1), (9, -1.1, -1.0)):
        rows += [[gap, *row] for row in bias(gap, nv=nv, vmin=low, vmax=high)[0]]
save("iv_onset.dat", "gap(eV) V I_ramp(uA) I_fixed(uA)", rows)
