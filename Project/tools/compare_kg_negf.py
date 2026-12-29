"""Compare Kubo-Greenwood and NEGF conductivity results for pristine and gapped graphene."""
from pathlib import Path
import numpy as np

DATA = Path(__file__).resolve().parent.parent / "data" / "m2"

for case in ["pristine", "gap1.0"]:
    kg = np.loadtxt(DATA / f"{case}_KG750_kubo.dat")
    negf = np.loadtxt(DATA / f"{case}_ky800_negf_cond.dat")

    mid_kg = np.argmin(np.abs(kg[:, 0]))
    mid_ne = np.argmin(np.abs(negf[:, 0]))

    peak = np.argmax(kg[:, 3])
    print(f"=== {case}: KG peak at |E| = {abs(kg[peak, 0]):.3f} eV ===")
    print(f"  Kubo-Greenwood: sigma(0) = {kg[mid_kg, 3]:.6f} e^2/h ({kg[mid_kg, 1]:.4e} S), "
          f"max = {kg[:, 3].max():.4f} e^2/h ({kg[:, 1].max():.4e} S)")
    print(f"  NEGF          : G(0) = {negf[mid_ne, 3]:.6f} G0, "
          f"sigma_eff(0) = {negf[mid_ne, 5]:.6f} e^2/h ({negf[mid_ne, 4]:.4e} S), "
          f"max sigma_eff = {negf[:, 5].max():.4f} e^2/h ({negf[:, 4].max():.4e} S)")
