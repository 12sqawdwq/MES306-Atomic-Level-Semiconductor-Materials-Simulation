# MES306TC assessment checklist

Fix the 0.50 V current first. Then settle the bias model before regenerating figures or rewriting the report.

The official brief (`Project for the Assessment.pdf`, kept locally) lists deliverables on page 1 and five equally weighted items on page 2. The checks below are proposed ways to demonstrate correctness, not additional grading rules. Apply each calculation check to both pristine and 1.0 eV gapped graphene.

## 1. Resolve two issues before the final run

- [ ] **I–V (20%).** The 101-point sweep from −2 to 2 V skips 0.50 V. [The current summary](../code/tb_negf.f90#L228) labels a nearest sample as 0.50 V. Evaluate the requested bias exactly, even when it falls between samples. Check the existing fixed-spectrum model against independent integration at 300 K: approximately 1.14986 µA pristine and 0.00063472 µA gapped. Verify zero current at zero bias. Update the abstract, table and discussion together.
- [ ] **Transmission (20%).** [The solver](../code/tb_negf.f90#L187-L188) reuses one spectrum for all biases. Page 1 asks for finite-bias transmission but prescribes no potential profile. Confirm whether fixed transmission is acceptable. Unless confirmed, model and document the voltage drop and lead shifts, compare spectra at 0, 0.5 and 1.5 V, and integrate each spectrum at its own bias. Check that zero bias recovers the original spectrum. Keep the fixed-spectrum values above as a comparison, not targets for a changed model.

## 2. Make each result reproducible

- [ ] **Kubo–Greenwood conductivity (20%).** Verify the K-point gaps at 0 and 1.0 eV and one intermediate setting. Compare pristine zero-energy conductivity with 4/π in units of e²/h. Refine the 500 × 500 mesh at fixed broadening and record the change at neutrality and near the band edge.
- [ ] **NEGF conductivity (20%).** Recompute conductance from transmission using 2e²/h, then multiply by device length divided by width for effective sheet conductivity. Check spin counting, units and transverse normalization. Refine the transverse mesh and energy step separately; report changes in transmission and current, including absolute differences near zero.
- [ ] Build from a clean copy with `bash build.sh` in `Project/code`, then run `./tb_transport input_pristine.nml` and `./tb_transport input_gap1.0.nml`. Record compiler, settings and convergence results. Check all eight data files for finite values and correct axes. Review originality, comments and units; keep the numerical solvers in Fortran and use Python only for post-processing.

## 3. Turn the evidence into the individual report (20%)

- [ ] Regenerate all four figures. Compare both materials on labeled axes and trace every quoted value to a data row or explicit calculation. Recheck the current KG maxima at |E| = 3.375 and 3.450 eV. Explain why velocity weighting means conductivity need not peak at the density-of-states singularity.
- [ ] Explain periodic bulk response versus open-device transport, length scaling, broadening and the chosen bias approximation. Quantify one difference using the results. Cite experimental evidence for a real gap-opening mechanism and compare its achievable gap with the simulated 1.0 eV.
- [ ] Rebuild and inspect the [report](../report/report.pdf). Verify the platform deadline, naming and upload rules separately. Test the submission from a clean directory with original source, both inputs, build instructions and the individual report. Keep the lecturer's brief and example data outside the submission.
