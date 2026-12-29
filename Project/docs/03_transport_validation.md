# M2 transport validation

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

Course references: [Week 6 KG](../../Week_Six/Codes/TIGHTBINDINGFORGRAPHENE.f90), [Week 7 NEGF](../../Week_Seven/Codes/TIGHTBINDINGFORGRAPHENE.f90) and [Week 8 parallel examples](../../Week_Eight/Codes/). The fixed-spectrum assumption follows the course examples. The project uses explicit A/B matrices, a normalized KG sum, López Sancho decimation and an optional LAPACK inverse. The build compiles only six project sources. A text comparison with the course examples found no long identical blocks; this cannot establish authorship. The student should confirm other sources and disclose assistance, including AI-assisted implementation and editing, under the applicable course rules.
