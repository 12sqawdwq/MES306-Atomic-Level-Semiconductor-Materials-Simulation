# MES306TC Assessment Project · 调控石墨烯输运性质

The Fortran solver compares pristine and gapped graphene using Kubo–Greenwood conductivity, NEGF transmission, effective sheet conductivity and finite-bias current.

[Assessment checklist](docs/02_assessment_checklist.md) · [Report PDF](report/MES306TCcw2-ZiyuZhao-2362409.pdf)

## Get the report's results

Run these from `Project/code` with GNU Fortran. Each case is one input file.

```bash
bash build.sh
./tb_transport examples/iv_exact_gapped.nml
```

Each run prints the output files it wrote and one key value. They appear in `Project/code` under the `out_prefix` of the input. Every item of the marking scheme has an input for pristine and for gapped graphene:

| Marking item | Source | Inputs in `examples/` | Output and column | Report |
|---|---|---|---|---|
| KG conductivity | [`tb_kubo.f90`](code/tb_kubo.f90) | `conductivity_kg_pristine`, `conductivity_kg_gapped` | `*_kubo.dat`, column 4: σ in e²/h | Fig. 2a |
| NEGF conductivity | [`tb_negf.f90`](code/tb_negf.f90) | `conductivity_negf_pristine`, `conductivity_negf_gapped` | `*_channel.dat`, column 3: GL/W in e²/h | Fig. 2b |
| NEGF transmission, zero bias | [`tb_negf.f90`](code/tb_negf.f90) | same as above | `*_channel.dat`, column 2: T(E) | Fig. 2b, Eq. 6 |
| NEGF transmission, 2 V bias | [`tb_exact.f90`](code/tb_exact.f90) | `iv_exact_pristine`, `iv_exact_gapped` | `*_exact_trans.dat`, column 2: T(E,V) | Fig. 3 |
| I–V | [`tb_exact.f90`](code/tb_exact.f90) | same as above | `*_exact_iv.dat`, columns 4 and 5: ramp and fixed current in µA | Fig. 4, Table 1 |
| Tunable gap | [`tb_model.f90`](code/tb_model.f90) | `gap_delta` in any input, in eV | | Eq. 1 |

Four more inputs support the report. `doped_leads` gives GL/W near 4/π and a Fano factor near 1/3. `iv_matrix_pristine` and `iv_matrix_gapped` repeat the I–V with the general matrix solver. `check_negf` tests the recursive Green function against inversion of the whole device matrix; it prints its result and writes no file.

Two more tasks support the figures. `examples/bands.nml` writes the bands and the density of states (Fig. 9). `examples/resolved.nml` writes T(ky) over the full transverse zone (Fig. 12) at energy `negf_emin` and bias `negf_bias`. The [working record](report/laboratory.tex) in the report explains the code and two errors found during the project. The [figure and table index](docs/04_coherent_limit_review.md#figure-and-table-index) links every figure to its data.

The header of `main.f90` lists all task modes and their files. The program stops with an error if an input is invalid or if the energy grid does not cover the bias window and band edges. It warns if the KG mesh cannot resolve `kg_eta` or if the energy step is too large for kT or for the interband window. A single-bias task given only sweep limits stops with an error. Tasks at a single bias read `negf_bias`, which is zero by default; sweeps read `negf_vmin` and `negf_vmax`. The `negf` task and the inputs `input_pristine.nml` and `input_gap1.0.nml` are finite-broadening **controls**, not the report's results.

To rebuild the figures and the PDF from the saved tables, run from `Project` with Gnuplot and pdfLaTeX:

```bash
for n in $(seq 1 17); do gnuplot -c tools/study.gp "$n"; done
cd report && for i in 1 2 3; do pdflatex -halt-on-error -jobname=MES306TCcw2-ZiyuZhao-2362409 report.tex; done
```

To compute every table and check the numbers quoted in the report, run this from the repository root. It needs only GNU Fortran and takes about 20 minutes on four cores:

```bash
bash Project/code/run_all.sh
```

It writes to `Project/runs/study` and stops with an error if a quoted number is not reproduced. [`tb_study.f90`](code/tb_study.f90) defines the study and [`tb_claims.f90`](code/tb_claims.f90) the quoted numbers. When a number in the report changes, change it there too. `./tb_transport claims.nml` checks the stored tables without recomputing them.

The full test adds the control runs and an [independent Python check](tools/check_study.py). It needs NumPy and LAPACK:

```bash
PATH="$PWD/.venv/bin:$PATH" bash Project/code/run_hpc.sh --local
```

`bash Project/tools/make_package.sh` builds the submission archive from the committed files. [Its README](submission/README.md) replaces this one in the archive. `bash Project/tools/publish_code.sh` copies the code, tables and tests to the [code repository](https://github.com/12sqawdwq/MES306-Graphene-Transport-Code). Edit the code only here.

## 目录结构

```text
Project/
├── README.md                 本页：项目总览与目录说明
├── docs/
│   ├── 00_技术栈与环境选型.md Milestone 0：编译器、数学库、并行与报告工具链验证记录
│   └── 01_物理模型与参数基准.md 紧束缚几何、开隙约定、Kubo–Greenwood/NEGF 公式与单位基准
├── code/                     Fortran solver and build/HPC scripts
├── data/                     计算输出数据（本征与开隙）
├── figures/                  绘图脚本生成的 PDF/PNG 图表
├── report/                   LaTeX 报告源码（report.tex）与最终 PDF
├── tools/                    环境自检、统一样式（plot_style.py）与数据校验脚本
├── reference/                教师示例输出数据（仅用于数量级与趋势对照，不提交）
└── submission/               最终打包提交物归档
```

## 进度追踪

The [report](report/MES306TCcw2-ZiyuZhao-2362409.pdf) uses the tables in [`data/study`](data/study/). The [review notes](docs/04_coherent_limit_review.md) list the earlier claims it withdraws. The tables in `data/` and [`data/m2/`](data/m2/) are finite-broadening controls, described in the [M2 notes](docs/03_transport_validation.md). See [the checklist](docs/02_assessment_checklist.md) for outstanding submission checks.

| Phase | Scope |
|---|---|
| [M2](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/milestone/3) | Validate transport, convergence and reproducibility (#12–#16) |
| [M3](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/milestone/4) | Regenerate figures and revise the report (#17–#18) |
| [M4](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/milestone/5) | Review against the rubric and check the package (#19–#20) |

## Reproduce the environment

Use an Amp orb for day-to-day work. [Orb setup](../.agents/setup) provides the compiler, system LAPACK, Python plotting environment and pdfLaTeX. Each run prints its own `Project/runs/local-*` directory. Read `summary.md` there first.

Use GitHub `main` for source and milestone tracking. On Arch, run these commands from the repository root. They redraw the earlier control figures, so use a working copy.

```bash
uv venv .venv
uv pip install numpy matplotlib
.venv/bin/python Project/tools/compare_kg_negf.py
MPLBACKEND=Agg .venv/bin/python Project/tools/make_figures.py
```

Add `qt` to a `study.gp` command to open that figure in a desktop window (`gnuplot-qt` on Debian). `transport.gp` and `make_figures.py` draw the earlier control figures.

On the university cluster, use a clean copy of `Project` from the same commit. From `Project/code`, build with GNU Fortran, OpenMP and the Netlib LAPACK module specified in `build.sh`. This single-thread check does not run the production sweeps or replace the reference data.

```bash
(
set -e
USE_LAPACK=1 bash build.sh
check=$(mktemp)
trap 'rm -f "$check"' EXIT
for input in input_pristine.nml input_gap1.0.nml; do
  sed "s/'all'/'check_model'/" "$input" > "$check"
  OMP_NUM_THREADS=1 ./tb_transport "$check"
done
)
```

Expect gaps of 0 and 1 eV, respectively. On the cluster, reserve full runs for compute nodes.

## Run the same validation in one Slurm job

Load a Python with NumPy first (`module load anaconda3/2022.10`), then submit from `Project/code` with `sbatch run_hpc.sh`. The job requests one 16-thread task on `cpu8358` for up to one hour. `26cores` is the course account's QoS, not the requested CPU count. Override `--partition` and `--qos` at submission if your allocation differs.

The job builds with LAPACK in a new `Project/runs/<job-id>/code` directory, then runs `input_pristine.nml` and `input_gap1.0.nml` sequentially. Their relative output paths now point to the job's own `data` directory. Do not run the original inputs directly from `Project/code` unless you intend to replace the baseline.

After verifying the eight original tables, the job tests the KG mesh, transverse sampling and energy spacing separately. It also checks a 0.4 eV gap, the off-grid current, the zero-bias limit and sensitivity to NEGF broadening. It saves every generated namelist and its output in `refined/`. Use the supplied four-layer geometry for these checks.

For each material, `*_selected_bias_iv.dat` gives voltage and the ramp and fixed currents in µA. `*_selected_bias_trans.dat` gives voltage, energy, T(E,V) and T(E,0). Both models use the same grid. The `dense` and `fine` variants double the transverse sampling and halve the energy step separately. To repeat just one comparison, run `./tb_transport ../refined/pristine_selected.nml` in the run's `code/` directory. This replaces only that run's selected pristine outputs.

The job then runs the study behind the report. It stops at the start if `python3` has no NumPy. Its tables go to `study/`; `check_study.py` compares them with closed forms, with a second solver and with `data/study`.

Read `summary.md` beside `run.log`. A failed build, comparison or consistency check returns nonzero. `REVIEW` is a separate precision warning: at least one coarser value differs from the finest by more than 1%. This screening threshold is not a grading rule. Inspect the absolute changes near zero before choosing report precision. Plotting and LaTeX remain separate from the cluster job.

Inspect `Project/code/hpc_<job-id>.log` and `Project/runs/<job-id>/comparison.csv`. The baseline comparison requires Python 3.6+ (standard library only). To repeat it from `Project/code`, replace `JOB_ID` below with the numeric job ID:

```bash
python3 ../tools/compare_baseline.py ../runs/JOB_ID/data
```

Each CSV row covers one column. `different` counts numerical differences, ignoring formatting. Energy and voltage grids and zero reference values must match exactly. For other measurements, `outside_tolerance` counts differences larger than one unit in the last digit printed in `Project/data`. Missing files, invalid tables, non-finite numbers and out-of-tolerance differences fail the job. Reproduction checks agreement with the saved results, not convergence or the validity of the bias model.
