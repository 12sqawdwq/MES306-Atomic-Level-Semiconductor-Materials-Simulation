# M2 transport validation

> These results use η = 25 meV. The [coherent-limit review](04_coherent_limit_review.md) shows that the gapped low-bias currents and in-gap transmission below are dominated by that choice. Use them as controls, not as physical on/off ratios.

In the current [report](../report/report.pdf), Fig. 15 and Table 13 isolate the effect of broadening. Fig. 18 and Table 14 compare independent grid refinements with the real-energy solver. Fig. 19 shows the two current peaks that the old energy window missed. Appendix G records the original and corrected runs and the result of a clean rerun.

Opening a 1 eV gap reduces low-bias current in both models. At +1.50 V the assumed voltage profile changes the gapped current by 68%. The difference is much larger than the grid changes below. Neither model solves electrostatics self-consistently.

## Keep the original control separate from the matched comparison

The eight files in `Project/data` use the original 100 transverse points and 401 energies from −5 to 5 eV. The 101 bias points skip 0.50 V. Direct quadrature at that voltage gives 1.149862 µA (pristine) and 0.000634719 µA (gapped). The old 1.065016 µA value is for 0.48 V. Use these digits only to identify the original calculation.

The [matched comparison](../data/m2/) uses 800 transverse points, 321 energies from −2 to 2 eV and 17 biases from −2 to 2 V at 300 K. Even at 2 V each integration boundary lies at least 1 eV beyond the nearer chemical potential. The fixed model changes only the occupations. The ramp shifts both electrode bands and chemical potentials by ±V/2 in eV. The four central layers shift by 3V/8, V/8, −V/8 and −3V/8. Each voltage uses its own transmission in the Landauer integral. Both calculations use η = 0.025 eV and report current per transverse repeat of 2.46 Å.

| Material | Bias | Fixed (µA) | Ramp (µA) |
|---|---:|---:|---:|
| Pristine | +0.50 V | 1.17 | 1.14 |
| Pristine | +1.50 V | 9.73 | 7.09 |
| Gapped | +0.50 V | 0.000635 | 0.00206 |
| Gapped | +1.50 V | 2.74 | 0.872 |
| Gapped | −1.50 V | −2.74 | −0.548 |

At zero bias both spectra agree and both currents vanish. Reversing bias alone need not reverse the gapped ramp current exactly: reflecting this strip exchanges A and B. Reversing both bias and staggered potential restores equal magnitude and opposite sign. Do not infer intrinsic rectification from this layer profile.

## What the precision checks support

- The K-point gap follows the imposed splitting at 0, 0.4 and 1 eV. With KG broadening 0.05 eV, the 500, 750 and 1000 meshes give pristine σxx(0) = 1.273589, 1.273940 and 1.273935 e²/h. Use 750 × 750 for follow-up KG plots: the final change is 0.000005 at neutrality and 0.000003 at 0.5 eV. The gapped values stay at 0.012841 and 0.685530 to printed precision. The 4/π comparison is a low-energy reference, not a fit.
- NEGF averages transmission over the transverse grid before counting spin once in G = (2e²/h)T. Multiplying by L/W = 4√3 gives a geometry-dependent sheet estimate, not the bulk KG response. On the original axes, moving from 800 to 1600 points changes pristine T(0) from 0.007636153 to 0.007638131 and I(0.48 V) from 1.088190 to 1.088194 µA. Retain the three original coarse-grid warnings for traceability.
- On the matched grids, check seven voltages from −1.5 to 1.5 V in 0.5 V steps. Doubling transverse sampling changes T at 0 and 0.5 eV by at most 0.00000198 and current by less than 0.000001 µA. Halving the 0.0125 eV energy step changes current by at most 0.000000142 µA. Use three significant digits for these comparisons. These checks do not bound every point of the spectrum.
- Broadening is a separate sensitivity. For 9600 transverse points, reducing η from 0.025 to 0.005 to 0.001 eV changes pristine T(0) from 0.007638 to 0.001952 to 0.000432. The gapped values fall from 1.14 × 10⁻⁵ to 4.56 × 10⁻⁷ to 1.83 × 10⁻⁸. Keep 0.025 eV for comparison with the course example. Do not interpret residual in-gap transmission as a measured leakage current or a zero-broadening limit.

## Reproduction and attribution

Run [the single-job workflow](../README.md#run-the-same-validation-in-one-slurm-job). GNU Fortran 12.2 with OpenMP reproduced 11,032 baseline values exactly, both with LAPACK (four threads) and with the internal inverse (two threads). No lecturer output files enter the calculation. The [validation tables](../data/m2/summary.md) include the settings and precision checks. A separate check used the alternating-bond chain's retarded surface root and tridiagonal determinant at −0.725, 0, 0.5 and 1.125 eV for both materials and all 17 selected voltages. The largest absolute transmission difference across 136 checks was below 10⁻¹⁵.

## Source review for issue #16

The [build script](../code/build.sh) compiles six project sources. A clean run with only those sources, the script, both namelists and an empty output directory produced all eight baseline tables. The saved tables enter the comparison only after the solver exits. This check covers the original control; the report's ramp curves require the separate `bias` runs above.

| Component | Reference or shared assumption | Implementation in this project |
|---|---|---|
| Tunable gap | The [parameter notes](01_物理模型与参数基准.md) attribute the lattice and hopping conventions to CW1. The brief leaves the gap size open. | [The model](../code/tb_model.f90) applies opposite half-splittings to A and B in both the two-site Bloch matrix and the four-site lead layer. The namelists select 0 and 1 eV. |
| KG conductivity | [Week 6](../../Week_Six/Codes/TIGHTBINDINGFORGRAPHENE.f90#L127-L233) evaluates velocity matrix elements and spectral weights. | [The KG sum](../code/tb_kubo.f90) uses analytic derivatives, two Lorentzians and the spin-inclusive factor 4π² divided by the number of k points and the cell area, in units of e²/h. |
| NEGF transmission | [Week 7](../../Week_Seven/Codes/TIGHTBINDINGFORGRAPHENE.f90#L120-L214) iterates the electrode self-energy. | [The lead solver](../code/tb_negf.f90) uses [López Sancho decimation](https://doi.org/10.1088/0305-4608/15/4/009) and stops on failure. The transmission trace uses the end-to-end Green function block and averages over transverse points. |
| NEGF conductivity | [Week 7](../../Week_Seven/Codes/TIGHTBINDINGFORGRAPHENE.f90#L640-L646) reports Landauer conductance in S. | [The output routine](../code/tb_negf.f90) counts spin once in G and reports GL/W separately as a device-dependent sheet estimate. |
| Current | [Week 7](../../Week_Seven/Codes/TIGHTBINDINGFORGRAPHENE.f90#L617-L684) computes the spectrum before looping over voltage. The control retains this approximation and trapezoidal integration. | [Bias mode](../code/tb_negf.f90) recomputes the spectrum with shifted electrodes and layers at each voltage. Both profiles use the same [integrator](../code/tb_negf.f90), with energies in eV and output converted from A to µA. |
| Parallelism and matrix inversion | [Week 8](../../Week_Eight/Codes/Kubo_Greenwood/OpenMP_version/OpenMP_TIGHTBINDINGFORGRAPHENE.f90#L351-L365) illustrates OpenMP work sharing. | KG reduces conductivity arrays over the k mesh. NEGF distributes energies. [Matrix inversion](../code/tb_linalg.f90) uses either the internal routine or LAPACK `ZGETRF` and `ZGETRI` at build time. |

**Scope of the comparison.** Across the six project and 15 weekly `.f90` files, the longest contiguous match after removing text from `!` onward, blank lines, whitespace and case differences was four lines: two `end if` and two `end do` statements. This comparison excludes OpenMP directives and cannot detect rewritten code or establish independent authorship. The CW1 files referenced in [issue #2](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/issues/2) were unavailable for comparison.

**Assistance record for student review.** Amp assisted with the [Slurm workflow](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/commit/d2a33ab), [finite-bias Fortran changes and numerical checks](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/commit/9a86266), and [plotting, interpretation and drafting the English report](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/commit/265b967). Amp also designed, implemented and wrote up the [coherent-limit study](04_coherent_limit_review.md) and the current report text, including the broadening-free solver and the onset law. AI reviewers from several providers criticised the report, and Amp made the resulting revisions. These are documented contributions, not a complete history of earlier work. The two-page brief requires original code and an individual report but gives no AI permission or disclosure procedure. Before submission, confirm any CW1 code reuse, other sources or contributors, and the module's rules on permitted assistance and disclosure. Acknowledgement alone does not establish permission.

For 2026/27, [XJTLU Academic Integrity Policy](https://www.xjtlu.edu.cn/wp-content/uploads/2026/11/ACADEMIC-INTEGRITY-POLICY-2025.pdf) §§3.7 and 4.2 distinguish the permitted scope of AI use from the submission declaration. Check the MES306TC Module Handbook or assessment instructions for the applicable limits and submission form.
