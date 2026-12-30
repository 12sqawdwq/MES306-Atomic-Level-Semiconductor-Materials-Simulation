# MES306TC assessment checklist

For the current report, use the [figure and table index](04_coherent_limit_review.md#laboratory-record-and-figure-plan). Table 1 compares six gaps at matched settings. Appendices C–G trace the calculations to the inputs, Fortran code, terminal output and validation tests. The checklist below records the earlier [M2 controls](03_transport_validation.md), including their finite-broadening currents.

The official brief (`Project for the Assessment.pdf`, kept locally) lists deliverables on page 1 and five equally weighted items on page 2. The checks below are proposed ways to demonstrate correctness, not additional grading rules. Apply each calculation check to both pristine and 1.0 eV gapped graphene.

## 1. Resolve two issues before the final run

- [x] **I–V (20%).** Evaluate 0.50 V directly and check against independent integration at 300 K: approximately 1.14986 µA pristine and 0.00063472 µA gapped on the original grid. Verify zero current at zero bias. Update the abstract, table and discussion together.
- [x] **Transmission (20%).** Keep the fixed control. In [bias mode](../code/tb_negf.f90), shift both leads and the four central layers, compare spectra at 0, 0.5 and 1.5 V, and integrate each spectrum at its own bias. Verify that the two models coincide at equilibrium.

## 2. Make each result reproducible

- [x] **Kubo–Greenwood conductivity (20%).** Verify the K-point gaps at 0 and 1.0 eV and one intermediate setting. Compare pristine zero-energy conductivity with 4/π in units of e²/h. Refine the 500 × 500 mesh at fixed broadening and record the change at neutrality and near the band edge.
- [x] **NEGF conductivity (20%).** Recompute conductance from transmission using 2e²/h, then multiply by device length divided by width for effective sheet conductivity. Check spin counting, units and transverse normalization. Refine the transverse mesh and energy step separately; report changes in transmission and current, including absolute differences near zero.
- [x] Build from a clean copy with `bash build.sh` in `Project/code`, then run `./tb_transport input_pristine.nml` and `./tb_transport input_gap1.0.nml`. Record compiler, settings and convergence results. Check all eight data files for finite values and correct axes.
- [x] Compare the six Fortran sources with the weekly examples and record [method references, implementation differences and known assistance](03_transport_validation.md#source-review-for-issue-16).
- [ ] Student: confirm whether CW1 code or other material was reused and identify any additional contributors or tools.
- [ ] Student: check the module's rules for AI-assisted code and report writing. Resolve any restrictions and complete the required disclosure before submission.

## 3. Turn the evidence into the individual report (20%)

- [x] Regenerate four figures from the selected M2 tables. Check all 5,234 plotted points and independently integrate 68 currents. The 750 × 750 KG maxima occur at |E| = 3.375 and 3.425 eV. The 3.450 eV gapped peak belongs to the coarser mesh. Page 1 explains velocity weighting.
- [x] Compare periodic KG and open-device NEGF, length scaling, broadening and voltage profiles. Page 3 separates the +1.50 V gapped current by summing quadrature weights at |E| < 0.50 eV and at all remaining points, including the edges. Page 5 compares the imposed gap with two graphene/hBN experiments.
- [x] Rebuild and inspect the [five-page report](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/blob/265b967/Project/report/report.pdf), including the four figures, two tables and nine references.

## 4. M4 mock assessment: 89/100 for technical work

> This review scored the earlier report and missed that its main ratios depend on the broadening. See the [adversarial review](04_coherent_limit_review.md). The current report has not been rescored.

The brief assigns 20 marks to each item. The deductions below are reviewer judgments, not published grading bands or a predicted grade. This review covers the [five-page report](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/blob/265b967/Project/report/report.pdf) and the solver at [the M3 revision](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/commit/265b967). It assumes the work is eligible for assessment and leaves #16 and the submission test in #20 open. All paired values below give pristine graphene first and the 1 eV gap second.

| Criterion | Mock mark | Evidence for both materials | Reason for withholding marks |
|---|---:|---|---|
| KG conductivity | 19/20 | [KG sum](../code/tb_kubo.f90), [pristine](../data/m2/pristine_KG750_kubo.dat) and [gapped](../data/m2/gap1.0_KG750_kubo.dat) tables, pp. 1 and 4. Neutral values are 1.27394 and 0.012841 e²/h. The report explains why the conductivity and density-of-states peaks differ. | The [built-in derivative check](../code/tb_model.f90) covers x only, although the solver reports both directions. |
| NEGF conductivity | 17/20 | [Conductance conversion](../code/tb_negf.f90), [pristine](../data/m2/pristine_ky800_negf_cond.dat) and [gapped](../data/m2/gap1.0_ky800_negf_cond.dat) tables, p. 4. The effective values are 0.10581 and 0.0001573 e²/h. The code counts spin once and distinguishes G from GL/W. | Two accepted geometry settings have no effect. The length discussion is qualitative and only one length is shown. |
| NEGF transmission | 18/20 | [Lead and device Green functions](../code/tb_negf.f90), [pristine](../data/m2/pristine_selected_bias_trans.dat) and [gapped](../data/m2/gap1.0_selected_bias_trans.dat) spectra, pp. 2 and 4. Both profiles coincide at equilibrium. The shifted lead gaps explain the split minima. | The broadening sweep tests equilibrium only. The report does not establish how sensitive the finite-bias in-gap peak is to broadening. |
| I–V | 18/20 | [Landauer integration and bias loop](../code/tb_negf.f90), [pristine](../data/m2/pristine_selected_bias_iv.dat) and [gapped](../data/m2/gap1.0_selected_bias_iv.dat) tables, p. 3. The ramp gives 1.14 and 0.00206 µA at +0.50 V. Splitting the integral explains the high-bias current loss. | The two default inputs reproduce the coarse control only. The 0.25 V spacing resolves the broad trend but cannot locate a sharp turn-on voltage. |
| Individual report | 17/20 | Pages 1–3 derive both methods and compare the two profiles. Page 4 quantifies the geometry and broadening effects. Page 5 compares the simulated gap with 14 and 17 meV experiments and explains why the current ratios cannot be transferred directly. | Window controls reduce the space for axis labels. The report does not show how to reproduce the selected runs or specify the energies and voltages behind its 136 independent transmission checks. |

### Verification and priorities

The six KG and bias tables matched the saved four-thread cloud run byte for byte. A clean GNU Fortran 12.2 LAPACK build reproduced both 800-point transverse conductivity tables. A separate check used centred finite differences of the closed-form hopping (step 0.00001 Å⁻¹) and two-band velocity projections instead of the solver's eigenvectors. At zero, 0.5 eV and each positive KG peak, the largest difference across both axes and materials was below 0.00000043 e²/h. All 802 conductance rows agreed with their transmission and geometry factors to relative tolerance 0.000001. Reintegrating the saved spectra at 300 K reproduced all 68 currents within 0.0000000001 µA. This last check tests quadrature and units, not the voltage profile itself.

**Before packaging:** include the [full workflow](../README.md#run-the-same-validation-in-one-slurm-job) and its dependencies or equivalent report-specific inputs. Map `KG750`, `ky800` and `selected` to the figures. `task_mode='all'` does not run `bias`. Verify the extracted package against the eight report tables, not just the original control. No numerical blocker was found for the reported geometry.

**Before claiming adjustable geometry:** changing `negf_ny_cell` or `negf_nx_lead` separately from 1 to 2 in a pristine NEGF run left transmission, conductance and current files byte-identical. The [configuration](../code/tb_params.f90) stores both but the [four-site cell](../code/tb_model.f90) is fixed. Reject unsupported values explicitly. The supplied inputs both use 1.

**Optional improvements:** check both velocity derivatives in the solver, repeat the gapped +1.50 V calculation at smaller broadening with a converged grid, and sample more biases around +1 V. These are additional tests, not requirements in the brief.

## 5. Check the submission package

- [ ] Verify the platform deadline, naming and upload rules separately. Test the submission from a clean directory with original source, both inputs, build instructions and the individual report. Keep the lecturer's brief and example data outside the submission.
