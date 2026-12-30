# MES306TC project: conductivity, transmission and I–V of gapped graphene

The report is `report/MES306TCcw2-ZiyuZhao-2362409.pdf`; its Appendix E lists the Fortran program. The source files are in `code/`. Commands in the report and here start from the folder that contains `Project/`.

## Build and run

This needs GNU Fortran.

```bash
cd Project/code
bash build.sh
./tb_transport examples/iv_exact_gapped.nml
```

Each input in `code/examples` is one case. The program prints a key value and the files it wrote, which appear in the current directory.

| Marking item | Source | Inputs (pristine and gapped) | Output and column | Report |
|---|---|---|---|---|
| KG conductivity | `tb_kubo.f90` | `conductivity_kg_*` | `*_kubo.dat`, column 4: σ in e²/h | Fig. 2a |
| NEGF conductivity | `tb_negf.f90` | `conductivity_negf_*` | `*_channel.dat`, column 3: GL/W in e²/h | Fig. 2b |
| Transmission, zero bias | `tb_negf.f90` | `conductivity_negf_*` | `*_channel.dat`, column 2: T(E) | Fig. 2b |
| Transmission, 2 V bias | `tb_exact.f90` | `iv_exact_*` | `*_exact_trans.dat`, column 2: T(E,V) | Fig. 3 |
| I–V | `tb_exact.f90` | `iv_exact_*` | `*_exact_iv.dat`, columns 4 and 5: ramp and fixed current in µA | Fig. 4, Table 1 |
| Tunable gap | `tb_model.f90` | `gap_delta` in any input, in eV | | Eq. 1 |

Other inputs: `bands` (Fig. 9), `resolved` (Fig. 12), `doped_leads` (Fig. 7), `iv_matrix_*` (the I–V with the matrix solver) and `check_negf` (test of the recursion). `main.f90` lists all tasks. `input_pristine.nml` and `input_gap1.0.nml` are coarse controls with 25 meV broadening, not the source of the report's results.

## Compute every result

```bash
bash Project/code/run_all.sh
```

This needs only GNU Fortran and takes about 20 minutes on four cores. It builds the program, writes every table behind the report to `Project/runs/study`, recomputes the numbers quoted in the report from them and prints both values side by side. A number that differs stops the run with an error. On the university cluster, submit the same script from `Project/code` with `sbatch run_all.sh`.

To check the quoted numbers against the stored tables in a second, run `./tb_transport claims.nml` in `Project/code` after building.

## Independent test with Python

This also needs LAPACK and Python 3.6 or later with NumPy. It repeats the calculation above and the control runs, and a separate script compares all tables with the stored ones and with closed forms. Results go to a new folder in `Project/runs`; read `summary.md` there.

```bash
bash Project/code/run_hpc.sh --local          # about 20 minutes on four cores
```

On the university cluster the system Python has no NumPy, so load a module that has it before submitting:

```bash
module load anaconda3/2022.10
cd Project/code && sbatch run_hpc.sh          # about 4 minutes on 16 cores
```

## Contents

| Folder | Contents |
|---|---|
| `code/` | Fortran source, build and run scripts, inputs |
| `data/study/` | Tables behind the report |
| `data/`, `data/m2/` | Control tables with finite broadening |
| `figures/study/` | Figures, drawn by `tools/study.gp` with Gnuplot. File numbers follow the script: `fig3` to `fig8` are Figs. 5, 6, 7, 3, 8 and 4 of the report |
| `report/` | Report and its LaTeX source |
| `tools/` | Python tests and the Gnuplot script for the figures |
