"""Generate publication-quality figures for MES306TC Assessment Project."""
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
from plot_style import apply_style

apply_style()

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
FIGS = ROOT / "figures"
FIGS.mkdir(parents=True, exist_ok=True)

kg_p = np.loadtxt(DATA / "pristine_kubo.dat")
kg_g = np.loadtxt(DATA / "gap1.0_kubo.dat")
tr_p = np.loadtxt(DATA / "pristine_negf_trans.dat")
tr_g = np.loadtxt(DATA / "gap1.0_negf_trans.dat")
co_p = np.loadtxt(DATA / "pristine_negf_cond.dat")
co_g = np.loadtxt(DATA / "gap1.0_negf_cond.dat")
iv_p = np.loadtxt(DATA / "pristine_negf_iv.dat")
iv_g = np.loadtxt(DATA / "gap1.0_negf_iv.dat")

# 1. Kubo-Greenwood Conductivity
fig, ax = plt.subplots(figsize=(6.2, 4.0))
ax.plot(kg_p[:, 0], kg_p[:, 3], color="#1f77b4", label=r"Pristine ($\Delta = 0.0$ eV)")
ax.plot(kg_g[:, 0], kg_g[:, 3], color="#d62728", linestyle="--", label=r"Gapped ($\Delta = 1.0$ eV)")
ax.axvspan(-0.5, 0.5, color="#d62728", alpha=0.08, label=r"Band gap $[-0.5, +0.5]$ eV")
ax.set_xlabel(r"Energy $E - E_F$ (eV)")
ax.set_ylabel(r"Conductivity $\sigma_{\mathrm{KG}}$ ($e^2/h$)")
ax.set_title("Kubo-Greenwood Conductivity: Pristine vs. Gapped Graphene")
ax.set_xlim(-5.0, 5.0)
ax.legend(frameon=False, loc="upper center")
fig.savefig(FIGS / "fig1_kubo_conductivity.png")
fig.savefig(FIGS / "fig1_kubo_conductivity.pdf")
plt.close(fig)

# 2. NEGF Transmission Coefficient
fig, ax = plt.subplots(figsize=(6.2, 4.0))
ax.plot(tr_p[:, 0], tr_p[:, 1], color="#1f77b4", label=r"Pristine ($\Delta = 0.0$ eV)")
ax.plot(tr_g[:, 0], tr_g[:, 1], color="#d62728", linestyle="--", label=r"Gapped ($\Delta = 1.0$ eV)")
ax.axvspan(-0.5, 0.5, color="#d62728", alpha=0.08, label=r"Band gap $[-0.5, +0.5]$ eV")
ax.set_xlabel(r"Energy $E - E_F$ (eV)")
ax.set_ylabel(r"Transmission Coefficient $T(E)$")
ax.set_title("NEGF Transmission Spectrum: Pristine vs. Gapped Graphene")
ax.set_xlim(-5.0, 5.0)
ax.legend(frameon=False, loc="upper center")
fig.savefig(FIGS / "fig2_negf_transmission.png")
fig.savefig(FIGS / "fig2_negf_transmission.pdf")
plt.close(fig)

# 3. NEGF I-V Curve
fig, ax = plt.subplots(figsize=(6.2, 4.0))
ax.plot(iv_p[:, 0], iv_p[:, 2], color="#1f77b4", label=r"Pristine ($\Delta = 0.0$ eV)")
ax.plot(iv_g[:, 0], iv_g[:, 2], color="#d62728", linestyle="--", label=r"Gapped ($\Delta = 1.0$ eV)")
ax.axvspan(-1.0, 1.0, color="#d62728", alpha=0.08, label=r"Cutoff window $|V| < E_g/e = 1.0$ V")
ax.set_xlabel(r"Bias Voltage $V$ (V)")
ax.set_ylabel(r"Current $I$ ($\mu$A)")
ax.set_title(r"NEGF $I$--$V$ Characteristics ($T = 300$ K)")
ax.set_xlim(-2.0, 2.0)
ax.legend(frameon=False, loc="upper left")
fig.savefig(FIGS / "fig3_negf_iv.png")
fig.savefig(FIGS / "fig3_negf_iv.pdf")
plt.close(fig)

# 4. Comparison: Kubo-Greenwood vs NEGF Effective Conductivity
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.6, 3.8), sharex=True)
ax1.plot(kg_p[:, 0], kg_p[:, 3], color="#1f77b4", label=r"$\sigma_{\mathrm{KG}}$ (Pristine)")
ax1.plot(co_p[:, 0], co_p[:, 5], color="#2ca02c", linestyle="-.", label=r"$\sigma_{\mathrm{NEGF,eff}}$ (Pristine)")
ax1.set_title("Pristine Graphene")
ax1.set_xlabel(r"Energy $E - E_F$ (eV)")
ax1.set_ylabel(r"Conductivity ($e^2/h$)")
ax1.set_xlim(-3.0, 3.0)
ax1.legend(frameon=False)

ax2.plot(kg_g[:, 0], kg_g[:, 3], color="#d62728", label=r"$\sigma_{\mathrm{KG}}$ (Gapped)")
ax2.plot(co_g[:, 0], co_g[:, 5], color="#ff7f0e", linestyle="-.", label=r"$\sigma_{\mathrm{NEGF,eff}}$ (Gapped)")
ax2.set_title(r"Gapped Graphene ($\Delta = 1.0$ eV)")
ax2.set_xlabel(r"Energy $E - E_F$ (eV)")
ax2.set_xlim(-3.0, 3.0)
ax2.legend(frameon=False)

fig.suptitle("Kubo-Greenwood vs. NEGF Effective Conductivity Comparison", y=1.02)
fig.savefig(FIGS / "fig4_kg_vs_negf.png")
fig.savefig(FIGS / "fig4_kg_vs_negf.pdf")
plt.close(fig)

print("Generated 4 figures (PNG + PDF) in", FIGS)
