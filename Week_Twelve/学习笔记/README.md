# MES306TC · 第十二周图文学习笔记

课程：**Atomic-Level Materials Simulation（原子级材料模拟）** · 教师：Kenan Song

原始资料：1 份 PDF（[Lecture_Forty_Five.pdf](../Lecture_Forty_Five.pdf)），共 **20 页**；另有 `Codes/` 中教师提供的 OpenMX 算例与 Fortran 后处理代码（`Pristine_SiC`、`Si_substituted_Bi`、`Wannierization`）。以下 6 份 Markdown 均采用「课件截图 → 中文解释 → 原理深入 → Ref」结构。

> **截图是原讲义整页渲染，不是重新制作的幻灯片。** 原图中的笔误保留，正文单独解释正确写法。所有页码均为含封面的 PDF 物理页码。中文解释为整理，原理深入含补充推导与代码核验，不能把二者都当作教师原话。凡标注〔补充〕的内容都不是课件原文。

## 1. 怎样使用这套笔记？

### 课件截图

![Lecture Forty-Five 第2页：本讲三部分提纲](课件截图/Lecture_Forty_Five/page-02.png)

*本周的主线：先说明为何需要从 DFT 提取真实哈密顿量，再演示如何从 OpenMX 直接读取 $H_{\text{KS}}$ 与 $S$ 重构能带，最后用 Wannier 化（MLWF / CWF）将大体系哈密顿量压缩为紧束缚尺度以对接量子输运。*

### 中文解释

第十二周聚焦**从第一性原理（DFT）到紧束缚/量子输运的桥梁——哈密顿量提取与降维**：前面几周我们学习了 DFT 自洽计算与基于紧束缚模型的 NEGF 输运，本周解决“如何把 DFT 算出的真实多轨道电子结构，转化为可用于任意后续物性计算（如输运、自旋织构、拓扑不变量）的实空间哈密顿量矩阵”。

| 顺序 | 文件 | 内容 |
|---|---|---|
| 0 | 本页 README | 阅读方法、学习检查表、全讲主线与参考书目 |
| 1 | [01_DFT哈密顿量提取与Wannier化.md](01_DFT哈密顿量提取与Wannier化.md) | 第 45 讲完整解析：DFT 提取动机、OpenMX 直接提取、MLWF/CWF Wannier 化 |
| 2 | [02_公式与术语速查.md](02_公式与术语速查.md) | Bloch 重构、广义本征值、SOC 分块、MLWF 展宽泛函与单位换算速查 |
| 3 | [03_复习题与参考答案.md](03_复习题与参考答案.md) | 10 道自编图文练习：原图、题意、解析、来源 |
| 4 | [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md) | 原图证据、问题、正确写法与核验理由（含叉乘笔误、内存与单位核验） |
| 5 | [05_算例与代码导读.md](05_算例与代码导读.md) | `Pristine_SiC`、`Si_substituted_Bi`、`Wannierization` 三组算例与 Fortran 代码逐段解析 |

### 原理深入

全周可以压缩为一条“从 DFT 到下游物性计算”的工作流：

```text
第一性原理计算（OpenMX，局域原子基）
  ├── 路径 A：直接提取实空间 H_KS(R) 与重叠矩阵 S(R)（analysis_example → HS.out）
  │     ├── 无 SOC（spin=0）：维度 N_orb × N_orb，解广义本征值 H(k)ψ = E S(k)ψ（ZHEGV）
  │     └── 含 SOC（spin=0..3 + iH_KS）：维度 2N_orb × 2N_orb，组装四象限自旋块
  │     └── 瓶颈：大超胞维度极大（如 2808×2808），内存与求解开销高
  │
  └── 路径 B：Wannier 化 / 最近邻 Wannier 函数（MLWF / CWF）
        ├── 在目标能量窗（disentangling.Erange）内用引导轨道（Guiding AOs）投影
        ├── 最小化空间展宽 Ω = Ω_I + Ω_D，得到正交局域基 |Rn⟩
        ├── 输出指数衰减的实空间紧束缚矩阵 H_mn(R)（<Seedname>.CWF.Dis_vs_H）
        └── 维度大幅缩减（SiC：104 → 32），解标准本征值 H(k)ψ = Eψ（ZHEEV），直接对接 NEGF（H_00, H_01）
```

阅读每个模块建议做四件事：

1. **看截图**：对照图中的矩阵分块、文件字段箭头与公式记号；
2. **读中文解释**：回答“这一步在解决什么工程或物理问题？”；
3. **读原理深入**：回答“数学上为何成立？单位制和下标约定是什么？讲义公式与代码实现是否有差异？”；
4. **读代码与算例**：结合 [05_算例与代码导读.md](05_算例与代码导读.md) 核对输入文件字段与 Fortran 矩阵组装循环。

### Ref

- **原课件**：[Lecture_Forty_Five.pdf](../Lecture_Forty_Five.pdf)（共 20 页）。原 PDF 未修改。
- **代码与算例**：[Codes 目录](../Codes/)。
- **来源记录**：[截图来源索引](课件截图/来源索引.json)。

## 2. 学习顺序与完成标准

### 课件截图

![Lecture Forty-Five 第5页：OpenMX 直接提取的三重索引](课件截图/Lecture_Forty_Five/page-05.png)

### 中文解释

建议顺序：先通读 [01_DFT哈密顿量提取与Wannier化.md](01_DFT哈密顿量提取与Wannier化.md) 建立全局框架，再对照 [05_算例与代码导读.md](05_算例与代码导读.md) 查看 `HS.out`、`CWF.Dis_vs_H` 与 Fortran 源码，随后用 [02_公式与术语速查.md](02_公式与术语速查.md) 与 [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md) 巩固细节，最后完成 [03_复习题与参考答案.md](03_复习题与参考答案.md) 中的 10 道自测题。

### 原理深入

“学会”的标准是能独立完成以下核验与推导：

- [ ] 说明为何既不能只依赖 DFT 软件内置功能，也不能仅靠经验单轨道紧束缚模型。
- [ ] 解释原子轨道基非正交（$\langle \Phi_i | \Phi_j \rangle \ne 0$）为何导致能带求解必须使用广义本征值方程 $H(\mathbf{k})\psi = E S(\mathbf{k})\psi$（`ZHEGV`）。
- [ ] 根据晶胞索引 $(r_1, r_2, r_3)$、原子索引和轨道索引，写出从实空间块 $H(\mathbf{R})$ 重构倒空间 $H(\mathbf{k})$ 的正确 Bloch 相位求和公式（内积 $\mathbf{k}\cdot\mathbf{R}$，而非课件中的叉乘）。
- [ ] 说明非共线 SOC 体系中 `HS.out` 的 `spin=0, 1, 2, 3` 实部与 `spin=0, 1, 2` 虚部如何填入 $2N_{\text{orb}}\times 2N_{\text{orb}}$ 的四象限自旋矩阵。
- [ ] 估算超胞直接提取哈密顿量的内存占用，并指出为何需要 Wannier 化降维。
- [ ] 区分 MLWF 总展宽 $\Omega = \Omega_I + \Omega_D$ 中规范不变部分 $\Omega_I$ 与规范相关部分 $\Omega_D$ 的物理意义。
- [ ] 说明 `CWFEXTRACTION.f90` 与 `EXAMINATION.f90` 在基组正交性、矩阵维度与单位制上的关键区别。

| 日期 | 已完成模块 | 能否独立推导/核验 | 疑问与下一步 |
|---|---|---|---|
|  |  |  |  |
|  |  |  |  |

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 5 页](../Lecture_Forty_Five.pdf#page=5)。
- **配套练习**：[10 道复习题](03_复习题与参考答案.md)（学习整理自编，非官方作业）。

#### 延伸参考书目与方法文献〔补充〕

- **[MV97]** N. Marzari & D. Vanderbilt, “Maximally localized generalized Wannier functions for composite energy bands,” *Phys. Rev. B* **56**, 12847 (1997).（MLWF 展宽泛函 $\Omega_I + \Omega_D$ 与倒空间重叠矩阵 $M_{mn}^{(\mathbf{k},\mathbf{b})}$ 原始文献）
- **[SMV01]** I. Souza, N. Marzari & D. Vanderbilt, “Maximally localized Wannier functions for entangled energy bands,” *Phys. Rev. B* **65**, 035109 (2001).（纠缠能带退纠缠 disentanglement 方法，对应 OpenMX CWF 中的能量窗设置）
- **[MMY12]** N. Marzari, A. A. Mostofi, J. R. Yates, I. Souza & D. Vanderbilt, “Maximally localized Wannier functions: Theory and applications,” *Rev. Mod. Phys.* **84**, 1419 (2012).（MLWF 综述）
- **[OZAKI]** OpenMX 官方文档与 CWF（Closest Wannier Function）模块说明（对应 `CWF.Calc`、`CWF.Dis.vs.H` 与 `analysis_example.c`）。
