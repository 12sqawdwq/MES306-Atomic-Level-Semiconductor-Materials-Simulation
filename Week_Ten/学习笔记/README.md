# MES306TC · 第十周图文学习笔记

课程：**Atomic-Level Materials Simulation（原子级材料模拟）** · 教师：Kenan Song

原始资料：1 份 PDF（[Lecture_Thirty_Seven.pdf](../Lecture_Thirty_Seven.pdf)，共 **21 页**）；另有 [`Codes/`](../Codes/) 目录中教师提供的 4 组 OpenMX DFT 算例（`Case_Study_1` 至 `Case_Study_4`，均含 `Correct_setting` 与 `Incorrect_setting` 对照）。以下 6 份 Markdown 均采用「课件截图 → 中文解释 → 原理深入 → Ref」结构。

> **截图是原讲义整页渲染，不是重新制作的幻灯片。** 原图中的笔误保留，正文与勘误单独解释正确写法。所有页码均为含封面的 PDF 物理页码。中文解释为整理，原理深入含补充推导与本笔记作者对仓库输出数据的数值核验，不能把二者都当作教师原话。凡标注〔补充〕的内容都不是课件原文。

## 1. 怎样使用这套笔记？

### 课件截图

![Lecture Thirty-Seven 第2页：四个DFT参数设置案例研究提纲](课件截图/Lecture_Thirty_Seven/page-02.png)

*本周的主线：通过 OpenMX 的四个对照算例，理解“为什么参数设置错了，DFT 要么不收敛，要么收敛到错误的物理图像”。*

### 中文解释

第十周从具体理论推导转向**第一性原理（DFT）计算的工程实践与参数诊断**。讲义通过金属（Tc）、共价半导体（Si）、极性宽禁带半导体（GaN）和二维范德华层状体系（双层石墨烯）四类典型材料，展示自洽场（SCF）混合算法、电子温度展宽、局域轨道基组、交换关联泛函以及色散修正对收敛性与物理结论的决定性影响。

| 顺序 | 文件 | 内容 |
|---|---|---|
| 0 | 本页 README | 阅读方法、学习检查表、算例总览与参考资料 |
| 1 | [01_DFT参数设置与四类典型案例.md](01_DFT参数设置与四类典型案例.md) | 第 37 讲：Charge Sloshing、变分收敛、LDA vs GGA、vdW 修正 |
| 2 | [02_公式与术语速查.md](02_公式与术语速查.md) | SCF 混合、变分原理、XC 泛函、DFT-D3 公式与 OpenMX 关键词 |
| 3 | [03_复习题与参考答案.md](03_复习题与参考答案.md) | 12 道自编图文练习：原图、题意、解析、来源 |
| 4 | [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md) | 原图拼写笔误、赝势绝对总能对比陷阱、数据网格细节核验 |
| 5 | [05_算例与代码导读.md](05_算例与代码导读.md) | `Case_Study_1..4` 输入 `.dat`、脚本 `run.sh` 与输出数据逐项解析 |

### 原理深入

本周四个案例对应 DFT 计算中从“算得动”到“算得准”的四道关卡：

```text
第一关：SCF 能不能收敛？（Case Study 1: 金属 Tc）
  Simple 混合 (Weight=0.9) + 低温 (10 K) → 电荷振荡 (Charge Sloshing) 发散
  Pulay/RMM-DIISK (History=5, Weight=0.15) + 300 K 展宽 → 14 步平稳收敛

第二关：基组够不够完备？（Case Study 2: 体相 Si）
  最小基组 Si7.0-s1p1 → 变分空间受限，总能偏高 (-32.5729 Ha)
  极化双ζ基组 Si7.0-s2p2d1 → 变分能量下降 0.2650 Ha (-32.8379 Ha)

第三关：化学键与晶格常数准不准？（Case Study 3: 纤锌矿 GaN）
  LDA (CA19) → 典型过结合 (overbinding)，平衡体积偏小
  GGA-PBE (PBE19) → 引入密度梯度修正，缓解过结合，改善晶格预测

第四关：层间非共价作用抓得住吗？（Case Study 4: 双层石墨烯）
  纯 GGA-PBE (scf.vdw off) → 缺乏长程 -C6/R^6 色散关联
  DFT-D3 (BJ 阻尼 + IntDirection 1 1 0) → 恢复层间结合能 (~-28.3 meV/atom) 与平衡间距
```

阅读每个模块建议做四件事：

1. **看截图**：对照 `Incorrect settings` 与 `Correct settings` 的参数差异；
2. **读中文解释**：明确该参数控制哪一层物理或数值近似；
3. **读原理深入**：理解数值现象（如电荷振荡、BSSE、过结合）背后的物理机制；
4. **查 Ref 与代码**：结合 [05 算例导读](05_算例与代码导读.md) 核对真实输入输出文件。

### Ref

- **原课件**：[Lecture_Thirty_Seven.pdf](../Lecture_Thirty_Seven.pdf)（共 21 页）。原 PDF 未修改。
- **算例代码**：[Codes 目录](../Codes/)（含 `Case_Study_1` 至 `Case_Study_4`）。
- **来源记录**：[截图来源索引](课件截图/来源索引.json)，记录源 PDF 的 SHA-256、总页数及截图页码。

## 2. 学习顺序与完成标准

### 课件截图

![Lecture Thirty-Seven 第4页：金属Tc的正确与错误SCF混合设置对照](课件截图/Lecture_Thirty_Seven/page-04.png)

### 中文解释

建议顺序：`01`（讲义主线）→ `05`（对照 `Case_Study_1..4` 实际输入与输出）→ `02`（公式与 OpenMX 参数速查）→ `03`（复习题自测）→ `04`（核对勘误与易错点）。

自学时间仅供参考：`01` 约 60 分钟，`05` 约 50 分钟，`02` 约 30 分钟，`03` 与 `04` 合计约 45 分钟。

### 原理深入

“学会”的标准是能独立回答并操作以下检查项：

- [ ] 解释金属体系中 **Charge Sloshing** 的物理成因（长波长电荷密度涨落导致 Hartree 势剧烈反馈），说明为何需要 Pulay/RMM-DIISK 混合、较小的 `Mixing.Weight` 以及适当的 `ElectronicTemperature`。
- [ ] 从**变分原理**解释为何基组从 `Si7.0-s1p1` 升级为 `Si7.0-s2p2d1` 后总能必然下降，并能读出 OpenMX 输出中的 `Utot.` 与 `NormRD=`。
- [ ] 解释 **LDA 过结合**与 **GGA-PBE 梯度修正**对平衡体积 $V_0$ 和体弹模量的影响，并能指出直接对比不同赝势（`CA19` vs `PBE19`）绝对总能时的陷阱。
- [ ] 说明标准半局域泛函（LDA/GGA）为何无法描述范德华力（$R^{-6}$ 长程电子关联），并能正确配置 OpenMX 的 DFT-D3 参数（特别是二维体系的 `DFTD.IntDirection 1 1 0`）。
- [ ] 使用 `grep` 与 `awk` 从 OpenMX `.out` 文件中提取 `NormRD=` 与 `Utot.`。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 4 页](../Lecture_Thirty_Seven.pdf#page=4)。
- **配套练习**：[12 道复习题](03_复习题与参考答案.md)。题目为学习整理自编，不是官方作业。

## 3. 如何核对数据与使用 Ref？

### 课件截图

![Lecture Thirty-Seven 第13页：GaN的LDA与GGA-PBE能量-体积对比](课件截图/Lecture_Thirty_Seven/page-13.png)

*示例：截图忠实保留原讲义呈现方式。第 13 页直接用 `<` 比较了 LDA 与 GGA 的绝对总能，但两者使用了不同的赝势文件，直接比绝对总能并不物理，详见 04 勘误。*

### 中文解释

Ref 区分三种来源：

- **原课件**：本地 PDF 页码（如 `Lecture_Thirty_Seven.pdf#page=13`）。
- **仓库算例**：指向 `Codes/Case_Study_1..4/` 中的 `.dat`、`.sh`、`.out` 与 `.vasp` 文件。
- **延伸参考**：OpenMX 官方手册约定与常见 DFT 教材概念（标注 `〔补充〕`）。

### 原理深入

本周数值核验的核心方法：

- **量纲与单位**：OpenMX 输出的 `Utot.` 单位为 **Hartree（a.u.）**，$1\ \text{Ha} \approx 27.2114\ \text{eV}$；`Atoms.UnitVectors` 为 Å；`DFTD.Unit AU` 表示截断半径使用 **Bohr**（$1\ \text{Bohr} \approx 0.529177\ \text{\AA}$）。
- **收敛判据**：对比 `scf.criterion` 与最终步 `NormRD=`，确认 SCF 是否真正收敛（如 Case 1 错误设置跑满 100 步仍为 `0.2397`，未收敛）。
- **曲线极值**：对离散体积/间距扫描数据，不仅看网格最低点，还可通过二次拟合检验真实极小值位置。

截图覆盖讲义除封面与结束页外的 **19 页**（`page-02.png` 至 `page-20.png`），保存在 `课件截图/Lecture_Thirty_Seven/`。复制或分享笔记时请连同 `课件截图/` 一起保留。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 13 页](../Lecture_Thirty_Seven.pdf#page=13)。
- **核对记录**：[讲义勘误与易错点](04_讲义勘误与易错点.md)。它是学习记录，不是教师官方勘误。

#### 延伸参考资料

<a id="ref-openmx"></a>
**[OpenMX]** T. Ozaki et al., *OpenMX (Open source package for Material eXplorer) User's Manual* (Ver. 3.9/4.0)。检索主题：`scf.Mixing.Type`、`rmm-diisk`、PAO 基组命名（如 `Si7.0-s2p2d1`）、`Scf.Xc.Type`、`scf.dftD` 与 `DFTD.IntDirection`。

<a id="ref-martin"></a>
**[Martin]** Richard M. Martin, *Electronic Structure: Basic Theory and Practical Methods*, Cambridge University Press, 2004/2020。检索主题：Kohn–Sham 自洽循环、Charge Sloshing 与 Pulay 混合、LDA 与 GGA 泛函。

<a id="ref-grimme"></a>
**[Grimme-D3]** S. Grimme, J. Antony, S. Ehrlich, H. Krieg, *A consistent and accurate ab initio parametrization of density functional dispersion correction (DFT-D) for the 94 elements H-Pu*, J. Chem. Phys. **132**, 154104 (2010)；及 Becke–Johnson 阻尼 *J. Comput. Chem.* **32**, 1456 (2011)。
