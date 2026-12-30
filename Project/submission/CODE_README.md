# Conductivity, transmission and I–V of gapped graphene: source code

Fortran code for the MES306TC project. It computes the Kubo–Greenwood (KG) and NEGF conductivity, the NEGF transmission and the I–V curve of pristine and gapped graphene. The [main repository](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation) holds the report. This repository is generated from it by `Project/tools/publish_code.sh`; make changes there.

## Build and run

```bash
cd code
bash build.sh                                  # GNU Fortran
./tb_transport examples/iv_exact_gapped.nml    # I-V of gapped graphene
```

| Quantity | Source | Inputs in `code/examples` (pristine and gapped) | Output and column |
|---|---|---|---|
| KG conductivity | `tb_kubo.f90` | `conductivity_kg_*` | `*_kubo.dat`, column 4: σ in e²/h |
| NEGF conductivity | `tb_negf.f90` | `conductivity_negf_*` | `*_channel.dat`, column 3: GL/W in e²/h |
| Transmission, zero bias | `tb_negf.f90` | `conductivity_negf_*` | `*_channel.dat`, column 2: T(E) |
| Transmission, 2 V bias | `tb_exact.f90` | `iv_exact_*` | `*_exact_trans.dat`, column 2: T(E,V) |
| I–V | `tb_exact.f90` | `iv_exact_*` | `*_exact_iv.dat`, columns 4 and 5: ramp and fixed current in µA |
| Tunable gap | `tb_model.f90` | `gap_delta` in any input, in eV | |

## Compute every result of the report

```bash
bash code/run_all.sh
```

This needs only GNU Fortran and takes about 20 minutes on four cores, or 4 minutes on 16. It writes every table to `runs/study`, recomputes the numbers quoted in the report from them and prints both values side by side. A number that differs stops the run with an error. On a Slurm cluster, adapt the `#SBATCH` lines and submit from `code/` with `sbatch run_all.sh`.

To check the quoted numbers against the stored tables in a second, run `./tb_transport claims.nml` in `code/` after building.

GNU Fortran comes with `apt install gfortran` (Debian, Ubuntu, WSL), `brew install gcc` (macOS) or `dnf install gcc-gfortran` (Fedora).

## Independent test with Python

This needs LAPACK and Python 3.6 or later with NumPy. It repeats the calculation above and the control runs in a new folder in `runs/`, and a separate script compares all tables with `data/` and with closed forms.

```bash
bash code/run_hpc.sh --local                   # about 20 minutes on four cores
```

On the university cluster, run `module load anaconda3/2022.10`, then `sbatch run_hpc.sh` from `code/`.

## Figures

To draw the figures with Gnuplot:

```bash
mkdir -p figures/study
for n in $(seq 1 17); do gnuplot -c tools/study.gp $n; done
```
