# Adversarial review: what the earlier report measured

The solver was correct, but the earlier report read the numerical broadening η as physics. Its headline ratios change by orders of magnitude when η is removed. The [current report](../report/MES306TCcw2-ZiyuZhao-2362409.pdf) replaces them with results that hold as η → 0 and tests the main ones against closed forms.

## Claims withdrawn

| Earlier claim | Problem | Replacement |
|---|---|---|
| The gap reduces neutral KG conductivity 99-fold | The ratio is 1 + (Δ/2η)² = 101 for the chosen η = 50 meV. It is 1572 at 12.5 meV. | State the law, not one ratio |
| Maximum KG conductivity is 68.58 e²/h | It scales as 1/η: 34 to 274 e²/h between 100 and 12.5 meV | Report the collapse of ησ/E |
| NEGF conductance at neutrality falls 673-fold | Both values vanish as η → 0. A uniform sheet has no mode at the Dirac point. | Compare with the exact mode count |
| KG exceeds effective NEGF conductivity 12-fold | The leads had no carriers at neutrality | With doped leads both give about 4/π e²/h, in two different limits |
| At +0.50 V the gap reduces current 1848-fold (fixed) or 553-fold (ramp) | Almost all the gapped current came from absorption and in-gap lead states at η = 25 meV | Coherent currents in the report, checked against the mode count |
| The +1.50 V in-gap peak reflects "available modes" | No mechanism was given | Zener tunnelling, tested against Landau–Zener |
| Unequal current at ±V follows from reflection symmetry | Its sign depends on how the potential is resolved within a cell. A potential constant over each cell adds a spurious mass whose sign follows the cell boundary; the linear ramp has no such term. | Shown with two ramps; no diode claim |

The `data/` and `data/m2/` tables remain as finite-broadening controls. The current solver reproduces the original tables digit for digit and the `m2` tables to a relative 2 × 10⁻¹⁴.

## Code changes

- The device Green function is built recursively. Cost grows linearly with length, and all 11,032 control values are unchanged.
- `negf_lead_shift` dopes both leads. `negf_ramp` selects a per-cell (`'layer'`, the control) or atom-resolved (`'atom'`) potential. `task_mode = 'channel'` writes T, GL/W and the Fano factor at bias `negf_bias`.
- `negf_nx_lead` and `negf_ny_cell` values other than 1 now stop the run before any output is written (#21).
- `tb_exact.f90` solves the uniform device without broadening (`task_mode = 'exact'`). `examples/` holds commented inputs for the report's cases, for both materials.
- Invalid or non-finite settings stop the run. So does an energy grid that does not cover the bias window and band edges, which would return a wrong current.
- `task_mode = 'check_negf'` compares the recursion with inversion of the whole device matrix. `negf_ramp = 'held'` freezes the channel potential at threshold in the `exact` task.
- The self-check covers both velocity derivatives (#26). A deliberate 1% error in the y derivative makes it fail.

## Reproduce

`run_hpc.sh` runs the controls, then [`run_all.sh`](../code/run_all.sh) and [`check_study.py`](../tools/check_study.py). The study tables are in [`data/study`](../data/study/). The [README](../README.md#get-the-reports-results) gives the commands.

The full workflow needs Python 3 with NumPy, GNU Fortran and LAPACK. Tables must match the saved ones to a relative 10⁻⁵. An absolute floor of 10⁻¹³ applies only to tables that hold transmission through closed channels. Removing a table, changing one current by 0.1%, inserting a NaN or shifting one voltage each makes `check_study.py` exit with an error.

| Report figure | Tables in `data/study` | Settings (see `tb_study.f90`) |
|---|---|---|
| 1 | none | Schematic |
| 2 | `kg_*_50meV`, `trans_*` | 750² mesh; uniform four-cell device, 8000 transverse points |
| 3, 4 | `spectra_*`, `iv_*` | Atom-resolved ramp without broadening; 25 meV symbols from the matrix solver |
| 5 | `gap_sweep` | Six gaps, conductivities at 1 eV and transport at 1.5 V, divided by pristine values |
| 6 | `kg_neutrality`, `trans_gapped` | 3000² mesh below η = 50 meV |
| 7 | `contacts` | Doped leads, 4 to 128 cells, η = 1 µeV |
| 8 | `zener`, `onset` | Matrix solver at η = 1 µeV; solver without broadening |

## Figure and table index

File stems refer to [`data/study`](../data/study/). Appendix C of the [report](../report/MES306TCcw2-ZiyuZhao-2362409.pdf) holds the supporting results and Appendix D the working record. The PDF files in `figures/study` keep the numbers of `study.gp`: `fig3` to `fig8` are Figs. 5, 6, 7, 3, 8 and 4 of the report. Other numbers agree.

| Item | Question | Marking item | Evidence |
|---|---|---|---|
| Fig. 1 | Which sites and contacts move under bias? | Methods | Lattice schematic |
| Fig. 2 | How does the gap change each conductivity? | KG and NEGF conductivity | `kg_*_50meV`, `trans_*` |
| Fig. 3 | Where do the biased leads share propagating modes? | Transmission | `spectra_*` |
| Fig. 4 | How much does moving the bands change the current? | I–V | `iv_*` |
| Fig. 5 | Which observable falls fastest relative to pristine graphene? | All four calculations | `gap_sweep` |
| Fig. 6 | What survives as the width vanishes? | KG and transmission | `kg_neutrality`, `trans_gapped` |
| Fig. 7 | When do doped leads reproduce the neutral KG value? | NEGF conductivity | `contacts` |
| Fig. 8 | When do the field and threshold laws apply? | Transmission and I–V | `zener`, `onset` |
| Fig. 9 | How do saddle points and valley curvature affect the DOS? | KG mechanism | `bands`, `dos` |
| Fig. 10 | Does rescaling by the width collapse the KG curves? | KG conductivity | `kg_*meV` |
| Fig. 11 | Which quantity is independent of length? | NEGF conductivity | `length` |
| Fig. 12 | Which transverse modes reach the drain? | Transmission | `resolved` |
| Fig. 13 | How does shot noise distinguish the conducting modes? | NEGF conductivity | `contacts` |
| Fig. 14 | How does temperature redistribute current? | I–V | `thermal` |
| Fig. 15 | What changes with the potential profile? | Transmission and I–V | `zener`, `onset_held` |
| Fig. 16 | Is the leakage a broadening effect? | I–V | `iv_subgap`, `broadening_1500mV` |
| Fig. 17 | Which current peaks did the narrow window exclude? | I–V | `window` |
| Table 1 | How large are the fixed and ramp currents? | I–V | `iv_pristine`, `iv_gapped` |
| Table 2 | Do all four observables fall at the same rate across six gaps? | All four calculations | `gap_sweep` |
| Table 3 | What sets the conductivity scale in each method? | Discussion | Eqs. 3, 6–8 |
| Table 4 | What do measured gaps imply for a device? | Discussion | Cited measurements and Eqs. 8, 10 |
| Table 5 | Which independent checks test the solvers? | Methods and code | `check_negf`, `check_study.py` |
| Table 6 | Which intervals enter the ramp integral? | I–V | Lead edges in `tb_exact.f90` |
| Table 7 | Can a stable integral hide a changed spectrum? | Transmission and I–V | `broadening_1500mV` |
| Table 8 | How large is the grid error at 1.5 V? | I–V | `iv_matrix`, `iv_pristine`, `iv_gapped` |

The Fortran task `bands` evaluates the lattice energies along Γ–M–K–Γ and counts both bands and spins on a 4800 × 4798 midpoint mesh. The task `resolved` samples 1200 transverse momenta at zero energy and 1.5 V; their mean must agree with the solver without broadening within 10⁻⁶ for gaps of 0, 0.4 and 1 eV. `conductance_300K.dat` holds the zero-bias conductivity of the uniform device at 300 K, from the fixed-profile current at 0.1 mV and from the averaged mode count.

`window.dat` reproduces the missing current of Fig. 17 without the old code: its central 641 rows give the current of the ±0.32 eV grid, which commit 3441414 accepted, and all 2001 rows give the full current.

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

**Onset near eV = Δ (#25).** A solver without broadening now replaces the finite-η sweep, whose 10 meV energy grid made the current at 1.0125 V 30% too large. [`onset.dat`](../data/study/onset.dat) covers both polarities and 4 to 64 cells from 10 µeV to 0.3 eV above threshold. The interband current follows (eV − Δ)^(5/2) with a derived prefactor. The current is continuous; there is no jump. [`onset_held.dat`](../data/study/onset_held.dat) repeats the current 6.5 meV above threshold with the channel potential held at its threshold value.

**Self-checks (#21, #26).** Setting `negf_nx_lead` or `negf_ny_cell` to 2 exits with status 1 and leaves existing output untouched. At gaps of 0, 0.4 and 1 eV the x and y derivative errors are 1.4 × 10⁻¹⁰ and 5.9 × 10⁻¹⁰ eV Å.

**Report (#27).** The body uses vector figures drawn by Gnuplot instead of window screenshots, for legibility at A4 size. The 136-point check of the earlier report is recorded in the [M2 notes](03_transport_validation.md#reproduction-and-attribution). The current report uses closed-form tests instead and no longer cites it.

## Still open

Electrostatics are imposed, not self-consistent. KG has no vertex corrections. The updated workflow has not run on the university cluster. Source and assistance questions remain in #16.
