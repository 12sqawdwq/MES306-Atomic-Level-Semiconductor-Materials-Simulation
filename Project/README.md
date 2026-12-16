# MES306TC Assessment Project · 调控石墨烯输运性质

本项目对应课程终期考核文件 [Project for the Assessment.pdf](../../Project%20for%20the%20Assessment.pdf)，使用原创 **Fortran 90/2008** 代码计算本征与开隙石墨烯的 **Kubo–Greenwood 电导率**、**NEGF 电导率**、**NEGF 透射系数 $T(E)$** 及**有限偏压 $I\text{–}V$ 特性曲线**，并撰写对比分析报告。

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

- **Milestone 0**：环境与技术栈选择（已完成）
- **Milestone 1**：Assessment Project 编码、计算、绘图与报告（Issues #1–#7）
