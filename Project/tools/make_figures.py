"""Render the four report figures from the selected M2 Fortran tables."""
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

from plot_style import apply_style

apply_style()
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data' / 'm2'
FIGS = ROOT / 'figures'
FIGS.mkdir(exist_ok=True)
CASES = ('pristine', 'gap1.0')
MATERIALS = ('Pristine', 'Gapped (1 eV)')
BLUE, RED, GREEN = '#125999', '#B64514', '#007868'
ENERGY = r'Energy relative to neutrality (eV)'


def panels(titles, ylabel, xlabel=ENERGY):
    fig, axes = plt.subplots(1, 2, figsize=(7.2, 3.15))
    fig.subplots_adjust(left=.105, right=.975, bottom=.18, top=.78, wspace=.31)
    for letter, ax, title in zip('ab', axes, titles):
        ax.set_title(f'({letter})  {title}', loc='left', weight='bold', pad=7)
        ax.set_xlabel(xlabel)
        ax.margins(x=0)
    axes[0].set_ylabel(ylabel)
    return fig, axes


def export(fig, name):
    lines, labels = fig.axes[0].get_legend_handles_labels()
    fig.legend(lines, labels, loc='upper center', ncol=len(lines), frameon=False,
               handlelength=2.6, columnspacing=1.5, handletextpad=.6)
    for ext in ('pdf', 'png'):
        fig.savefig(FIGS / f'{name}.{ext}')
    plt.close(fig)


kg = [np.loadtxt(DATA / f'{case}_KG750_kubo.dat') for case in CASES]
fig, axes = panels(('Full spectrum', 'Near neutrality'), r'KG sheet conductivity ($e^2/h$)')
for ax in axes:
    ax.axvspan(-.5, .5, color='#F6E8DB', zorder=-1)
    for data, label, color, style in zip(kg, MATERIALS, (BLUE, RED), ('-', '--')):
        ax.plot(data[:, 0], data[:, 3], style, color=color, label=label)
axes[0].set(ylim=(0, 75), xticks=[-5, -2.5, 0, 2.5, 5])
axes[1].set(xlim=(-1, 1), yscale='log', ylim=(.008, 30))
export(fig, 'fig1_kubo_conductivity')

fig, axes = panels(MATERIALS, r'Transmission $T(E,V)$')
for ax, case in zip(axes, CASES):
    data = np.loadtxt(DATA / f'{case}_selected_bias_trans.dat')
    for v, color, style in [(0, BLUE, '-'), (.5, GREEN, '--'), (1.5, RED, '-.')]:
        rows = data[data[:, 0] == v]
        ax.plot(rows[:, 1], rows[:, 2], style, color=color, label=f'{v:g} V')
    ax.set(yscale='log', ylim=(7e-6, 1), yticks=[1e-5, 1e-4, 1e-3, 1e-2, .1, 1])
export(fig, 'fig2_negf_transmission')

fig, axes = panels(('Signed current', 'Positive bias, log scale'), 'Current (µA)', 'Bias (V)')
for case, material, color in zip(CASES, ('Pristine', 'Gapped'), (BLUE, RED)):
    iv = np.loadtxt(DATA / f'{case}_selected_bias_iv.dat')
    for ax, rows in zip(axes, (iv, iv[iv[:, 0] > 0])):
        for col, model, style in [(1, 'ramp', '-o'), (2, 'fixed', '--s')]:
            ax.plot(rows[:, 0], rows[:, col], style, color=color, ms=3.6,
                    mfc=color if col == 1 else 'white', label=f'{material}, {model}')
axes[0].set(xlim=(-2.08, 2.08), ylim=(-19, 19), xticks=range(-2, 3))
axes[1].set(xlim=(.2, 2.05), yscale='log', ylim=(1e-4, 30), xticks=[.25, .5, 1, 1.5, 2])
export(fig, 'fig3_negf_iv')

fig, axes = panels(MATERIALS, r'Sheet conductivity ($e^2/h$)')
for ax, case, data in zip(axes, CASES, kg):
    cond = np.loadtxt(DATA / f'{case}_ky800_negf_cond.dat')
    ax.plot(data[:, 0], data[:, 3], color=BLUE, label='KG, periodic sheet')
    ax.plot(cond[:, 0], cond[:, 5], '--', color=RED, label=r'NEGF, effective $GL/W$')
    ax.set(yscale='log', ylim=(1e-4, 130), xticks=[-5, -2.5, 0, 2.5, 5],
           yticks=[1e-4, .001, .01, .1, 1, 10, 100])
export(fig, 'fig4_kg_vs_negf')
