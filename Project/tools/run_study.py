"""Run the calculations behind the report and write every table it uses.

Usage, from Project/code after `bash build.sh`:
    python3 ../tools/run_study.py [output directory, default ../runs/study]
The namelist of every solver run is kept in OUTPUT/inputs.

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
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else "../runs/study").resolve()
TMP = Path(tempfile.mkdtemp())
TEMPLATE = Path("input_pristine.nml").read_text()
runs = 0


def fortran(suffix, **settings):
    """Run one namelist and return its output table."""
    global runs
    runs += 1
    text = TEMPLATE
    for key, value in dict(settings, out_prefix=str(TMP / "run")).items():
        value = value.item() if isinstance(value, np.generic) else value
        text, found = re.subn(rf"(?m)^\s*{key}\s*=.*$", f"  {key} = {value!r}", text)
        if not found:
            text = text.replace("\n/", f"\n  {key} = {value!r}\n/")
    (TMP / "run.nml").write_text(text)
    (OUT / "inputs" / f"{runs:04d}_{settings['task_mode']}.nml").write_text(text)
    subprocess.run(["./tb_transport", str(TMP / "run.nml")], check=True, stdout=subprocess.DEVNULL)
    return np.loadtxt(TMP / f"run_{suffix}.dat")


def save(name, header, rows):
    np.savetxt(OUT / name, np.array(rows, dtype=float), fmt="%.8g", header=header)
    print("wrote", name, flush=True)


def trapezoid(y, x):
    return float(np.sum((y[1:] + y[:-1]) * np.diff(x)) / 2)


def kg_dirac(energy, mass, eta):
    """Bubble conductivity (e^2/h) of a massive Dirac cone with constant broadening."""
    if np.ndim(energy) == 0 and energy == 0:
        return 4 / np.pi * eta**2 / (eta**2 + mass**2)
    e = np.maximum(np.abs(energy), 1e-6)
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


def finite_contacts(length, mass, doping):
    """Neutral Dirac channel between leads of the same mass doped by a finite energy."""
    x = np.sin(np.linspace(0, np.pi / 2, 400001))[:-1]
    q = x * math.sqrt(doping**2 - mass**2)
    kappa = np.sqrt(mass**2 + q**2) / HV
    t = 1 / (1 + doping**2 / (doping**2 - mass**2 - q**2) * np.sinh(kappa * length)**2)
    return 4 * length / (np.pi * HV) * trapezoid(t, q)


(OUT / "inputs").mkdir(parents=True, exist_ok=True)

# Band energies in fractional reciprocal coordinates. Removing the phase of
# the first bond leaves displacements +a1 and -a2 for the other two bonds.
def band(x, y, gap):
    return np.hypot(T_HOP * abs(1 + np.exp(2j*np.pi*x) + np.exp(-2j*np.pi*y)), gap / 2)


corners = np.array([[0, 0], [0.5, 0], [1/3, 1/3], [0, 0]])  # Gamma, M, K, Gamma
xy = np.vstack([np.linspace(a, b, 120, endpoint=False) for a, b in zip(corners, corners[1:])] + [corners[-1:]])
# b1 and b2 enclose 60 degrees; plot against true distance in units of |b1|.
dx, dy = np.diff(xy, axis=0).T
distance = np.r_[0, np.cumsum(np.sqrt(dx**2 + dy**2 + dx*dy))]
save("bands.dat", "s/|b1| k1 k2 positive_energy(eV): gap0 gap0.4 gap1", np.column_stack(
    [distance, xy, *(band(*xy.T, g) for g in (0, 0.4, 1))]))
axis = (np.arange(4800) + 0.5) / 4800
edges = np.linspace(-8.2, 8.2, 329)
counts = np.zeros((3, len(edges) - 1))
for block in np.array_split(axis, 48):
    kinetic = band(block[:, None], axis[None, :], 0)
    for i, gap in enumerate((0, 0.4, 1)):
        e = np.hypot(kinetic, gap / 2)
        counts[i] += np.histogram(e, edges)[0] + np.histogram(-e, edges)[0]
cols = 2 * counts / (len(axis)**2 * np.diff(edges))  # two spins per state
save("dos.dat", "bin_center(eV) DOS(states/eV/primitive_cell): gap0 gap0.4 gap1", np.column_stack(
    [(edges[:-1] + edges[1:]) / 2, *cols]))

cols = []
for gap in (0, 0.4, 1):
    s = fortran('resolved', task_mode='resolved', gap_delta=gap, negf_eta=COHERENT, negf_emin=0.0,
                negf_ne=1, negf_nky=1200, negf_ramp='atom', negf_vmax=1.5)
    cols.append(s[:, 1])
save('resolved.dat', 'ky*a/(2*pi) T(E=0,V=1.5): gap0 gap0.4 gap1', np.column_stack([s[:, 0], *cols]))

rows = []
for gap in (0, 0.1, 0.4, 1):
    for temp in (100, 150, 200, 250, 300, 350):
        iv = fortran('exact_iv', task_mode='exact', gap_delta=gap, temp_k=temp, negf_ramp='atom',
                     negf_nv=3, negf_vmin=0.5, negf_vmax=1.5, negf_ne=2)
        rows.extend([gap, temp, *row[:5]] for row in iv)
save('thermal.dat', 'gap(eV) temperature(K) V inter intra ramp fixed (currents in uA)', rows)

# A matched comparison at fixed Fermi energy (conductivity) and bias (T and I).
rows = []
for gap in (0, 0.1, 0.2, 0.4, 0.7, 1):
    kg = fortran('kubo', task_mode='kubo', gap_delta=gap, kg_nkx=750, kg_nky=750,
                 kg_ne=1, kg_emin=1.0, kg_eta=0.05)
    channel = fortran('channel', task_mode='channel', gap_delta=gap, negf_ne=1, negf_emin=1.0,
                      negf_eta=COHERENT, negf_nky=8000, negf_vmax=0.0)
    iv = fortran('exact_iv', task_mode='exact', gap_delta=gap, negf_nv=1, negf_vmin=1.5,
                 negf_vmax=1.5, negf_ramp='atom', negf_ne=3, negf_emin=-0.01, negf_emax=0.01)
    spectrum = np.loadtxt(TMP / 'run_exact_trans.dat')
    rows.append([gap, kg[3], channel[2], spectrum[1, 1], iv[3], iv[4]])
save('gap_sweep.dat', 'gap(eV) KG(1eV) GL/W(1eV) T(0,1.5V) I_ramp(1.5V,uA) I_fixed(1.5V,uA)', rows)

# 0. Recursive Green function against inversion of the whole device matrix.
CHECK = Path(__file__).resolve().parents[1] / "code/examples/check_negf.nml"
for gap in CASES.values():
    text = re.sub(r"(?m)^\s*gap_delta.*$", f"  gap_delta = {gap}", CHECK.read_text())
    (TMP / "run.nml").write_text(text)
    subprocess.run(["./tb_transport", str(TMP / "run.nml")], check=True)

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
            rows.append([gap, shift, cells, cells * CELL, u, s[2], s[3], pseudodiffusive(u),
                         finite_contacts(cells * CELL, gap / 2, -shift)])
save("contacts.dat", "gap(eV) lead_shift(eV) cells L(A) u=mL/hv GL/W(e2/h) Fano Dirac_GL/W finite_contact_GL/W", rows)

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

# 5. Uniform device without broadening: spectra and currents for the atom-resolved ramp.
def exact(gap, cells=4, nv=1, vmin=0.0, vmax=0.0, ne=2, ramp="atom"):
    iv = fortran("exact_iv", task_mode="exact", gap_delta=gap, negf_nx_dev=cells, negf_ramp=ramp, negf_nv=nv,
                 negf_vmin=vmin, negf_vmax=vmax, negf_ne=ne, negf_emin=-2.0, negf_emax=2.0)
    return np.atleast_2d(iv), np.loadtxt(TMP / "run_exact_trans.dat")


IV_HEADER = "V I_interband(uA) I_intraband(uA) I_ramp(uA) I_fixed(uA) onset_law(uA)"
for case, gap in CASES.items():
    spectra = [exact(gap, vmax=v, ne=801)[1] for v in (0.0, 0.5, 1.0, 1.5, 2.0)]
    save(f"spectra_{case}.dat", "E(eV) T(0V) T(0.5V) T(1V) T(1.5V) T(2V)",
         np.column_stack([spectra[0][:, 0], *(t[:, 1] for t in spectra)]))
    save(f"iv_{case}.dat", IV_HEADER, exact(gap, nv=161, vmin=-2.0, vmax=2.0)[0])
rows = []
for cells in (4, 8, 16, 32, 64):
    for sign in (1, -1):
        for delta in sorted([*np.logspace(-5, -0.5, 28), 0.0125]):
            rows.append([cells, delta, *exact(1.0, cells, vmin=sign * (1 + delta), vmax=sign * (1 + delta))[0][0]])
save("onset.dat", "cells delta(eV) " + IV_HEADER, rows)
# The same current with the channel potential held at its threshold value.
rows = []
for cells in (4, 8, 16, 32, 64):
    for sign in (1, -1):
        v = sign * (1 + 0.0065)
        live, held = (exact(1.0, cells, vmin=v, vmax=v, ramp=ramp)[0][0] for ramp in ("atom", "held"))
        rows.append([cells, v, live[1], held[1], live[5], live[1] / live[5], held[1] / held[5]])
save("onset_held.dat", "cells V I_interband(uA) I_held(uA) onset_law(uA) ratio held_ratio", rows)


# 6. The same device with the matrix solver, which needs broadening.
def bias(gap, nky=2000, ne=401, nv=5, vmin=0.0, vmax=2.0, eta=COHERENT, ramp="atom"):
    iv = fortran("bias_iv", task_mode="bias", gap_delta=gap, negf_eta=eta, negf_ramp=ramp, negf_nky=nky,
                 negf_ne=ne, negf_emin=-2.0, negf_emax=2.0, negf_nv=nv, negf_vmin=vmin, negf_vmax=vmax)
    return iv, np.loadtxt(TMP / "run_bias_trans.dat").reshape(nv, ne, 4)


rows = []
for gap in CASES.values():
    for nky, ne in ((2000, 401), (4000, 401), (2000, 801)):
        rows += [[gap, nky, ne, *row] for row in bias(gap, nky=nky, ne=ne)[0]]
save("iv_matrix.dat", "gap(eV) nky ne V I_ramp(uA) I_fixed(uA)", rows)
for case, gap in CASES.items():
    save(f"iv_{case}_25meV.dat", "V I_ramp(uA) I_fixed(uA)", bias(gap, nky=800, ne=321, nv=9, eta=0.025)[0])
rows = []
for eta in (1e-4, 1e-5, 1e-6, 1e-7, 1e-9):
    rows.append([eta, 0.75, bias(1.0, nv=1, vmin=0.75, vmax=0.75, eta=eta)[0][1]])
save("iv_subgap.dat", "eta(eV) V I_ramp(uA)", rows)

# A valid wide spectrum lets the checker replay the old truncated integral without disabling the guard.
iv = fortran('bias_iv', task_mode='bias', gap_delta=1.0, negf_eta=COHERENT, negf_ramp='atom',
             negf_nky=800, negf_ne=2001, negf_emin=-1.0, negf_emax=1.0, negf_nv=1, negf_vmin=0.1, negf_vmax=0.1)
spectrum = np.loadtxt(TMP / 'run_bias_trans.dat')
save('window.dat', 'V E(eV) T(E,V) T(E,0) full_ramp(uA) full_fixed(uA)',
     np.column_stack((spectrum, np.broadcast_to(iv[1:], (len(spectrum), 2)))))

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
