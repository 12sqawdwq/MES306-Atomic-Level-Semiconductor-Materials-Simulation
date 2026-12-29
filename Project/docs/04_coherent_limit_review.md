# Adversarial review: what the earlier report measured

The solver was correct, but the earlier report read the numerical broadening η as physics. Its headline ratios change by orders of magnitude when η is removed. The [current report](../report/report.pdf) replaces them with results that hold as η → 0 and match closed forms without fitted parameters.

## Claims withdrawn

| Earlier claim | Problem | Replacement |
|---|---|---|
| The gap reduces neutral KG conductivity 99-fold | The ratio is 1 + (Δ/2η)² = 101 for the chosen η = 50 meV. It is 1572 at 12.5 meV. | State the law, not one ratio |
| Maximum KG conductivity is 68.58 e²/h | It scales as 1/η: 34 to 274 e²/h between 100 and 12.5 meV | Report the collapse of ησ/E |
| NEGF conductance at neutrality falls 673-fold | Both values vanish as η → 0. A uniform sheet has no mode at the Dirac point. | Compare with the exact mode count |
| KG exceeds effective NEGF conductivity 12-fold | The leads had no carriers at neutrality | With doped contacts both give about 4/π e²/h |
| At +0.50 V the gap reduces current 1848-fold (fixed) or 553-fold (ramp) | Almost all the gapped current came from absorption and in-gap lead states at η = 25 meV | Coherent currents in the report, checked against the mode count |
| The +1.50 V in-gap peak reflects "available modes" | No mechanism was given | Zener tunnelling, tested against Landau–Zener |
| Unequal current at ±V follows from reflection symmetry | Its sign depends on the potential assigned within a four-atom cell | Shown with two ramps; no diode claim |

The `data/` and `data/m2/` tables remain as finite-broadening controls. The current solver reproduces the original tables digit for digit and the `m2` tables to a relative 2 × 10⁻¹⁴.

## Code changes

- The device Green function is built recursively. Cost grows linearly with length, and all 11,032 control values are unchanged.
- `negf_lead_shift` dopes both leads. `negf_ramp` selects a per-cell (`'layer'`, the control) or atom-resolved (`'atom'`) potential. `task_mode = 'channel'` writes T, GL/W and the Fano factor at bias `negf_vmax`.
- `negf_nx_lead` and `negf_ny_cell` values other than 1 now stop the run before any output is written (#21).
- The self-check covers both velocity derivatives (#26). A deliberate 1% error in the y derivative makes it fail.

## Reproduce

`run_hpc.sh` runs the controls, then [`run_study.py`](../tools/run_study.py) and [`check_study.py`](../tools/check_study.py). The study tables are in [`data/study`](../data/study/). Draw a figure from `Project/` with `gnuplot -c tools/study.gp 1`, or add `qt` to open it in a Gnuplot window.

The full workflow needs Python 3 with NumPy, GNU Fortran and LAPACK. Tables must match the saved ones to a relative 10⁻⁵ (absolute floor 10⁻¹³). Removing a table, changing one current by 0.1%, inserting a NaN or shifting one voltage each makes `check_study.py` exit with an error.

| Report figure | Tables in `data/study` | Settings (section of `run_study.py`) |
|---|---|---|
| 1 | `kg_*` | 750² mesh for η ≥ 50 meV, 3000² below (1) |
| 2 | `trans_*` | Uniform four-cell device, 8000 transverse points (2) |
| 3 | `contacts` | Doped contacts, 4 to 128 cells, η = 1 µeV (3) |
| 4 | `spectra_gapped`, `zener` | Atom-resolved ramp, η = 1 µeV (4, 5) |
| 5 | `iv_*`; squares from `data/m2/gap1.0_selected_bias_iv` | 2000 transverse points, 401 energies, 300 K (5) |

## Follow-up checks

**Device length (#23).** Uniform device at E = 1 eV, inside the bands. GL/W is in e²/h.

| Cells | L (nm) | Pristine T, 25 meV | Pristine T, 1 µeV | GL/W, 1 µeV | Gapped T, 25 meV | Gapped T, 1 µeV | GL/W, 1 µeV |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0.85 | 0.2472 | 0.2767 | 1.92 | 0.2098 | 0.2385 | 1.65 |
| 4 | 1.70 | 0.2220 | 0.2767 | 3.83 | 0.1856 | 0.2385 | 3.30 |
| 8 | 3.41 | 0.1808 | 0.2767 | 7.67 | 0.1471 | 0.2385 | 6.61 |
| 16 | 6.82 | 0.1228 | 0.2767 | 15.3 | 0.0948 | 0.2385 | 13.2 |

Coherent T is independent of length and equals the exact mode count (0.2767 and 0.2386), so GL/W is purely geometric. All decay of T with length at 25 meV is absorption. [`length.dat`](../data/study/length.dat) also gives G and the values at neutrality, which vanish as η → 0.

**Broadening at +1.50 V (#24).** Per-cell ramp, as in the control. Currents in µA.

| Material | η | T(0), ramp | T(0.75 eV), ramp | Ramp current | Fixed current | Reduction |
|---|---:|---:|---:|---:|---:|---:|
| Pristine | 25 meV | 0.0872 | 0.0261 | 7.09 | 9.73 | 27% |
| Pristine | 1 meV | 0.1012 | 0.0027 | 7.55 | 11.86 | 36% |
| Pristine | 1 µeV | 0.1018 | 0.000003 | 7.56 | 11.97 | 37% |
| Gapped | 25 meV | 0.0244 | 0.0031 | 0.872 | 2.74 | 68% |
| Gapped | 1 meV | 0.0289 | 0.00014 | 0.747 | 3.78 | 80% |
| Gapped | 1 µeV | 0.0291 | 0.0000001 | 0.740 | 3.83 | 81% |

The central peak and the current reduction persist and grow. At 1 meV, doubling the transverse or energy grid changes every current by less than 0.07%, far below the change with η. Fixed T(0) of the pristine sheet is the exception: 2000 points do not resolve its narrow peak at 1 meV. It carries negligible current.

**Onset near eV = Δ (#25).** [`iv_onset.dat`](../data/study/iv_onset.dat) samples both polarities every 0.05 V from 0.75 to 1.25 V and every 0.0125 V from 1.0 to 1.1 V. Both grids agree wherever they overlap. We define the onset as the bias where the current reaches 10⁻⁴ µA. The gapped ramp crosses it between 1.0000 and 1.0125 V for both polarities. The fixed profile crosses it between 0.60 and 0.65 V because thermal activation, one decade per 119 mV, rounds its threshold. The 17-point control at 25 meV already exceeds 10⁻⁴ µA at 0.25 V in both profiles, so it cannot locate the onset.

**Self-checks (#21, #26).** Setting `negf_nx_lead` or `negf_ny_cell` to 2 exits with status 1 and leaves existing output untouched. At gaps of 0, 0.4 and 1 eV the x and y derivative errors are 1.4 × 10⁻¹⁰ and 5.9 × 10⁻¹⁰ eV Å.

**Report (#27).** The body uses vector figures drawn by Gnuplot instead of window screenshots, for legibility at A4 size. The 136-point check of the earlier report is recorded in the [M2 notes](03_transport_validation.md#reproduction-and-attribution). The current report uses closed-form tests instead and no longer cites it.

## Still open

Electrostatics are imposed, not self-consistent. KG has no vertex corrections. The updated workflow has not run on the university cluster. Source and assistance questions remain in #16.
