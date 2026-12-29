# MES306TC Assessment Project · 调控石墨烯输运性质

本项目对应课程终期考核文件 `Project for the Assessment.pdf`，使用原创 **Fortran 90/2008** 代码计算本征与开隙石墨烯的 **Kubo–Greenwood 电导率**、**NEGF 电导率**、**NEGF 透射系数 $T(E)$** 及**有限偏压 $I\text{–}V$ 特性曲线**，并撰写对比分析报告。

[Assessment checklist](docs/02_assessment_checklist.md) · [Report PDF](report/report.pdf)

## 目录结构

```text
Project/
├── README.md                 本页：项目总览与目录说明
├── docs/
│   ├── 00_技术栈与环境选型.md Milestone 0：编译器、数学库、并行与报告工具链验证记录
│   └── 01_物理模型与参数基准.md 紧束缚几何、开隙约定、Kubo–Greenwood/NEGF 公式与单位基准
├── code/                     原创 Fortran 计算源码与编译/HPC 脚本
├── data/                     计算输出数据（本征与开隙）
├── figures/                  绘图脚本生成的 PDF/PNG 图表
├── report/                   LaTeX 报告源码（report.tex）与最终 PDF
├── tools/                    环境自检、统一样式（plot_style.py）与数据校验脚本
├── reference/                教师示例输出数据（仅用于数量级与趋势对照，不提交）
└── submission/               最终打包提交物归档
```

## 进度追踪

M0 and M1 produced the original toolchain, eight datasets, four figures and a draft report. These are baseline results, not a verified submission. The baseline labels the 0.48 V sample as 0.50 V and uses one transmission spectrum for every bias.

| Phase | Scope |
|---|---|
| [M2](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/milestone/3) | Validate transport, convergence and reproducibility (#12–#16) |
| [M3](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/milestone/4) | Regenerate figures and revise the report (#17–#18) |
| [M4](https://github.com/12sqawdwq/MES306-Atomic-Level-Semiconductor-Materials-Simulation/milestone/5) | Review against the rubric and check the package (#19–#20) |

## Reproduce the environment

Use an Amp orb for day-to-day work. From the repository root run `bash Project/code/run_hpc.sh --local` to build, calculate and validate both cases without a scheduler. [Orb setup](../.agents/setup) provides the compiler, system LAPACK, Python plotting environment and pdfLaTeX. Each run prints its own `Project/runs/cloud-*` directory. Read `summary.md` there first.

Use GitHub `main` for source and milestone tracking. On Arch, run these commands from the repository root. The last two steps regenerate tracked outputs, so use a working copy to preserve the baseline.

```bash
uv venv .venv
uv pip install numpy matplotlib
.venv/bin/python Project/tools/compare_kg_negf.py
MPLBACKEND=Agg .venv/bin/python Project/tools/make_figures.py
(cd Project/report && pdflatex -halt-on-error report.tex && pdflatex -halt-on-error report.tex)
```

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

Submit from `Project/code` with `sbatch run_hpc.sh`. The job requests one 16-thread task on `cpu8358` for up to 15 minutes. `26cores` is the course account's QoS, not the requested CPU count. Override `--partition` and `--qos` at submission if your allocation differs.

The job builds with LAPACK in a new `Project/runs/<job-id>/code` directory, then runs `input_pristine.nml` and `input_gap1.0.nml` sequentially. Their relative output paths now point to the job's own `data` directory. Do not run the original inputs directly from `Project/code` unless you intend to replace the baseline.

After the eight baseline tables pass, the same job runs 12 additional sweeps in `refined/`. For each material it varies one grid at a time: KG from 500 × 500 to 750 × 750 and 1000 × 1000, transverse sampling from 100 to 200 and 400, and NEGF energy sampling from 401 to 801 and 1601. Broadening stays fixed. The numerical checks cover the supplied inputs, including their four-layer geometry and symmetric bias grid.

Read `summary.md` beside `run.log`. A failed build, comparison or consistency check returns nonzero. `REVIEW` is a separate precision warning: at least one coarser value differs from the finest by more than 1%. This screening threshold is not a grading rule. Inspect the absolute changes near zero before choosing report precision. Plotting and LaTeX remain separate from the cluster job.

Inspect `Project/code/hpc_<job-id>.log` and `Project/runs/<job-id>/comparison.csv`. The comparison requires Python 3.6+ (standard library only). To repeat it from `Project/code`, replace `JOB_ID` below with the numeric job ID:

```bash
python3 ../tools/compare_baseline.py ../runs/JOB_ID/data
```

Each CSV row covers one column. `different` counts numerical differences, ignoring formatting. Energy and voltage grids and zero reference values must match exactly. For other measurements, `outside_tolerance` counts differences larger than one unit in the last digit printed in `Project/data`. Missing files, invalid tables, non-finite numbers and out-of-tolerance differences fail the job. Compare the actual voltage grid, not the solver's approximate 0.50 V summary. Reproduction checks agreement with the saved results, not convergence or the validity of the bias model.
