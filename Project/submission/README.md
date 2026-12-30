# MES306TC project: conductivity, transmission and I–V of gapped graphene

The report is `report/report.pdf`; its Appendix E lists the code. The source files are in `code/` and `tools/`. Commands in the report and here start from the folder that contains `Project/`.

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
| Transmission, 2 V bias | `tb_exact.f90` | `iv_exact_*` | `*_exact_trans.dat`, column 2: T(E,V) | Fig. 6 |
| I–V | `tb_exact.f90` | `iv_exact_*` | `*_exact_iv.dat`, columns 4 and 5: ramp and fixed current in µA | Fig. 8, Table 2 |
| Tunable gap | `tb_model.f90` | `gap_delta` in any input, in eV | | Eq. 1 |

Other inputs: `bands` (Fig. 9), `resolved` (Fig. 12), `doped_leads` (Fig. 5), `iv_matrix_*` (the I–V with the matrix solver) and `check_negf` (test of the recursion). `main.f90` lists all tasks. `input_pristine.nml` and `input_gap1.0.nml` are coarse controls with 25 meV broadening, not the source of the report's results.

## Repeat every calculation

This also needs LAPACK and Python 3.6 or later with NumPy. It rebuilds the code, computes every table and compares it with the stored one. Results go to a new folder in `Project/runs`; read `summary.md` there.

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
| `code/` | Fortran source, build and cluster scripts, inputs |
| `data/study/` | Tables behind the report |
| `data/`, `data/m2/` | Control tables with finite broadening |
| `figures/study/` | Figures, drawn by `tools/study.gp` with Gnuplot |
| `report/` | Report and its LaTeX source |
| `tools/` | Scripts that run the cases, test the tables and draw the figures |
