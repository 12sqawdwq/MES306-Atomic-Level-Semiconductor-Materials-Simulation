# MES306TC assessment checklist

Use the [M2 validation record](03_transport_validation.md) to distinguish the original control and the matched-grid model comparison when preparing the figures and report.

The official brief (`Project for the Assessment.pdf`, kept locally) lists deliverables on page 1 and five equally weighted items on page 2. The checks below are proposed ways to demonstrate correctness, not additional grading rules. Apply each calculation check to both pristine and 1.0 eV gapped graphene.

## 1. Resolve two issues before the final run

- [x] **I–V (20%).** Evaluate 0.50 V directly and check against independent integration at 300 K: approximately 1.14986 µA pristine and 0.00063472 µA gapped on the original grid. Verify zero current at zero bias. Update the abstract, table and discussion together.
- [x] **Transmission (20%).** Keep the fixed control. In [bias mode](../code/tb_negf.f90), shift both leads and the four central layers, compare spectra at 0, 0.5 and 1.5 V, and integrate each spectrum at its own bias. Verify that the two models coincide at equilibrium.

## 2. Make each result reproducible

- [x] **Kubo–Greenwood conductivity (20%).** Verify the K-point gaps at 0 and 1.0 eV and one intermediate setting. Compare pristine zero-energy conductivity with 4/π in units of e²/h. Refine the 500 × 500 mesh at fixed broadening and record the change at neutrality and near the band edge.
- [x] **NEGF conductivity (20%).** Recompute conductance from transmission using 2e²/h, then multiply by device length divided by width for effective sheet conductivity. Check spin counting, units and transverse normalization. Refine the transverse mesh and energy step separately; report changes in transmission and current, including absolute differences near zero.
- [x] Build from a clean copy with `bash build.sh` in `Project/code`, then run `./tb_transport input_pristine.nml` and `./tb_transport input_gap1.0.nml`. Record compiler, settings and convergence results. Check all eight data files for finite values and correct axes.
- [ ] Confirm the source history and any required assistance disclosures with the student before submission.

## 3. Turn the evidence into the individual report (20%)

- [ ] Regenerate all four figures. Compare both materials on labeled axes and trace every quoted value to a data row or explicit calculation. Recheck the current KG maxima at |E| = 3.375 and 3.450 eV. Explain why velocity weighting means conductivity need not peak at the density-of-states singularity.
- [ ] Explain periodic bulk response versus open-device transport, length scaling, broadening and the chosen bias approximation. Quantify one difference using the results. Cite experimental evidence for a real gap-opening mechanism and compare its achievable gap with the simulated 1.0 eV.
- [ ] Rebuild and inspect the [report](../report/report.pdf). Verify the platform deadline, naming and upload rules separately. Test the submission from a clean directory with original source, both inputs, build instructions and the individual report. Keep the lecturer's brief and example data outside the submission.
