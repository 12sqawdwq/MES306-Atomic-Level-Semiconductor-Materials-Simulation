# Transport validation

Baseline: 11032 numbers checked, 0 different, none outside print tolerance.

KG grid per axis: 500 / 750 / 1000. Transverse ky: 100 / 200 / 400. Energy points: 401 / 801 / 1601.

| Case | Grid | Observable | Original | Finer | Finest | Final absolute change | Within 1% of finest? |
|---|---|---|---:|---:|---:|---:|---|
| pristine | KG | σxx(0) in e²/h | 1.273589 | 1.27394 | 1.273935 | 5e-06 | Yes |
| pristine | KG | σxx(0.5 eV) in e²/h | 10.09897 | 10.0979 | 10.0979 | 3e-06 | Yes |
| pristine | ky | T(0) | 0.003881189 | 0.006348349 | 0.00749744 | 0.001149 | REVIEW |
| pristine | ky | T(0.5 eV) | 0.1117782 | 0.1112935 | 0.1103226 | 0.0009709 | REVIEW |
| pristine | ky | I(0.48 V) in µA | 1.065016 | 1.085398 | 1.088047 | 0.002649 | REVIEW |
| pristine | ky | I(1.52 V) in µA | 9.96759 | 9.987667 | 9.990431 | 0.002764 | Yes |
| pristine | energy | T(0) | 0.003881189 | 0.003881189 | 0.003881189 | 0 | Yes |
| pristine | energy | T(0.5 eV) | 0.1117782 | 0.1117782 | 0.1117782 | 0 | Yes |
| pristine | energy | I(0.48 V) in µA | 1.065016 | 1.064794 | 1.064794 | 0 | Yes |
| pristine | energy | I(1.52 V) in µA | 9.96759 | 9.967493 | 9.967492 | 1e-06 | Yes |
| gap1.0 | KG | σxx(0) in e²/h | 0.012841 | 0.012841 | 0.012841 | 0 | Yes |
| gap1.0 | KG | σxx(0.5 eV) in e²/h | 0.68553 | 0.68553 | 0.68553 | 0 | Yes |
| gap1.0 | ky | T(0) | 1.135155e-05 | 1.135155e-05 | 1.135155e-05 | 0 | Yes |
| gap1.0 | ky | T(0.5 eV) | 0.008393588 | 0.008340584 | 0.00834081 | 2.26e-07 | Yes |
| gap1.0 | ky | I(0.48 V) in µA | 0.0005884037 | 0.0005884066 | 0.0005884077 | 1.1e-09 | Yes |
| gap1.0 | ky | I(1.52 V) in µA | 2.918082 | 2.918703 | 2.918699 | 4e-06 | Yes |
| gap1.0 | energy | T(0) | 1.135155e-05 | 1.135155e-05 | 1.135155e-05 | 0 | Yes |
| gap1.0 | energy | T(0.5 eV) | 0.008393588 | 0.008393588 | 0.008393588 | 0 | Yes |
| gap1.0 | energy | I(0.48 V) in µA | 0.0005884037 | 0.0005884074 | 0.0005884074 | 0 | Yes |
| gap1.0 | energy | I(1.52 V) in µA | 2.918082 | 2.918141 | 2.918141 | 0 | Yes |

Baseline and consistency checks passed. The grid screen compares both coarser levels with the finest; it does not prove convergence.

Grid checks requiring review: 3.

K-point gap checks passed for 0, 0.4 and 1 eV.

## pristine: original fixed spectrum at 0.50 V: 1.149862 µA

Original energy and bias axes with finer transverse sampling:

- 800 ky: T(0) = 0.007636153, T(0.5 eV) = 0.1103525, I(0.48 V) = 1.08819 µA, I(1.52 V) = 9.99057 µA.
- 1600 ky: T(0) = 0.007638131, T(0.5 eV) = 0.1103522, I(0.48 V) = 1.088194 µA, I(1.52 V) = 9.990574 µA.

Matched grids, η = 0.025 eV. Each pair is ramp / fixed. Currents in µA.

| ky | energies | V | T(0) | T(0.5 eV) | I |
|---:|---:|---:|---:|---:|---:|
| 800 | 321 | 0 | 0.00763615 / 0.00763615 | 0.110353 / 0.110353 | 0 / 0 |
| 800 | 321 | 0.5 | 0.0376792 / 0.00763615 | 0.063818 / 0.110353 | 1.13818 / 1.17267 |
| 800 | 321 | 1.5 | 0.0872498 / 0.00763615 | 0.04996 / 0.110353 | 7.08831 / 9.73193 |
| 1600 | 321 | 0 | 0.00763813 / 0.00763813 | 0.110352 / 0.110352 | 0 / 0 |
| 1600 | 321 | 0.5 | 0.0376792 / 0.00763813 | 0.0638179 / 0.110352 | 1.13818 / 1.17268 |
| 1600 | 321 | 1.5 | 0.0872498 / 0.00763813 | 0.04996 / 0.110352 | 7.08831 / 9.73193 |
| 800 | 641 | 0 | 0.00763615 / 0.00763615 | 0.110353 / 0.110353 | 0 / 0 |
| 800 | 641 | 0.5 | 0.0376792 / 0.00763615 | 0.063818 / 0.110353 | 1.13818 / 1.17267 |
| 800 | 641 | 1.5 | 0.0872498 / 0.00763615 | 0.04996 / 0.110353 | 7.08831 / 9.73193 |

- dense: max |ΔT| = 1.98e-06, max |ΔI| = 9.78e-07 µA.
- fine: max |ΔT| = 0, max |ΔI| = 1.8e-09 µA.
- Reflected device: current reverses when the contacts and sublattices are exchanged.

Zero-bias broadening sensitivity (9600 ky, three energy probes only):

- η = 0.025 eV: T(0) = 0.007638131, T(0.5 eV) = 0.1103522
- η = 0.005 eV: T(0) = 0.001951525, T(0.5 eV) = 0.1305874
- η = 0.001 eV: T(0) = 0.0004318983, T(0.5 eV) = 0.1353917

## gap1.0: original fixed spectrum at 0.50 V: 0.000634719 µA

Original energy and bias axes with finer transverse sampling:

- 800 ky: T(0) = 1.135155e-05, T(0.5 eV) = 0.00834081, I(0.48 V) = 0.0005884077 µA, I(1.52 V) = 2.918543 µA.
- 1600 ky: T(0) = 1.135155e-05, T(0.5 eV) = 0.00834081, I(0.48 V) = 0.0005884077 µA, I(1.52 V) = 2.918543 µA.

Matched grids, η = 0.025 eV. Each pair is ramp / fixed. Currents in µA.

| ky | energies | V | T(0) | T(0.5 eV) | I |
|---:|---:|---:|---:|---:|---:|
| 800 | 321 | 0 | 1.13516e-05 / 1.13516e-05 | 0.00834081 / 0.00834081 | 0 / 0 |
| 800 | 321 | 0.5 | 2.09572e-05 / 1.13516e-05 | 0.00255575 / 0.00834081 | 0.0020594 / 0.000634725 |
| 800 | 321 | 1.5 | 0.0244364 / 1.13516e-05 | 0.00215871 / 0.00834081 | 0.871756 / 2.73878 |
| 1600 | 321 | 0 | 1.13516e-05 / 1.13516e-05 | 0.00834081 / 0.00834081 | 0 / 0 |
| 1600 | 321 | 0.5 | 2.09572e-05 / 1.13516e-05 | 0.00255575 / 0.00834081 | 0.0020594 / 0.000634725 |
| 1600 | 321 | 1.5 | 0.0244364 / 1.13516e-05 | 0.00215871 / 0.00834081 | 0.871756 / 2.73878 |
| 800 | 641 | 0 | 1.13516e-05 / 1.13516e-05 | 0.00834081 / 0.00834081 | 0 / 0 |
| 800 | 641 | 0.5 | 2.09572e-05 / 1.13516e-05 | 0.00255575 / 0.00834081 | 0.0020594 / 0.000634725 |
| 800 | 641 | 1.5 | 0.0244364 / 1.13516e-05 | 0.00215871 / 0.00834081 | 0.871756 / 2.73878 |

- dense: max |ΔT| = 6.11e-11, max |ΔI| = 8.02e-08 µA.
- fine: max |ΔT| = 0, max |ΔI| = 1.42e-07 µA.
- Reflected device: current reverses when the contacts and sublattices are exchanged.

Zero-bias broadening sensitivity (9600 ky, three energy probes only):

- η = 0.025 eV: T(0) = 1.135155e-05, T(0.5 eV) = 0.00834081
- η = 0.005 eV: T(0) = 4.563816e-07, T(0.5 eV) = 0.005659977
- η = 0.001 eV: T(0) = 1.825899e-08, T(0.5 eV) = 0.003082665
