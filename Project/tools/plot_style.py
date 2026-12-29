"""Shared matplotlib style for MES306TC Assessment Project figures."""
import matplotlib.pyplot as plt


def apply_style() -> None:
    plt.rcParams.update({
        "figure.dpi": 150,
        "savefig.dpi": 300,
        "font.family": "DejaVu Sans",
        "pdf.fonttype": 42,
        "axes.spines.right": False,
        "axes.spines.top": False,
        "axes.edgecolor": "#657483",
        "axes.axisbelow": True,
        "font.size": 10,
        "axes.labelsize": 10,
        "axes.titlesize": 10,
        "legend.fontsize": 9,
        "xtick.labelsize": 9,
        "ytick.labelsize": 9,
        "axes.grid": True,
        "grid.alpha": 0.3,
        "grid.linestyle": ":",
        "lines.linewidth": 1.6,
        "savefig.bbox": "tight",
    })


if __name__ == "__main__":
    import numpy as np
    from pathlib import Path

    apply_style()
    x = np.linspace(-2.0, 2.0, 200)
    fig, ax = plt.subplots(figsize=(4.5, 3.0))
    ax.plot(x, np.abs(x), label="Gapless")
    ax.plot(x, np.where(np.abs(x) < 0.5, 0.0, np.sqrt(np.maximum(x**2 - 0.25, 0.0))), label="Gapped")
    ax.set_xlabel("Energy $E - E_F$ (eV)")
    ax.set_ylabel("Transmission $T(E)$")
    ax.legend(frameon=False)
    out = Path(__file__).resolve().parent / "env_check" / "test_plot.png"
    fig.savefig(out)
    plt.close(fig)
    print(f"PASS: saved {out} ({out.stat().st_size} bytes)")
