# MES306TC · 第十一周图文学习笔记

课程：**Atomic-Level Materials Simulation（原子级材料模拟）** · 教师：Kenan Song

原始资料：1 份 PDF（[Lecture_Forty_One.pdf](../Lecture_Forty_One.pdf)，共 **16 页**）；另有 `Codes/SiC/` 中教师提供的 OpenMX 3C-SiC 本征与掺杂（$\text{N}$、$\text{P}$、$\text{Al}$、$\text{B}$、$\text{Ge}$）第一性原理计算输入、输出数据、Slurm 脚本与能带后处理程序 `bandstructure.f90`。以下 6 份 Markdown 均采用「课件截图 → 中文解释 → 原理深入 → Ref」结构。

> **截图是原讲义整页渲染，不是重新制作的幻灯片。** 原图中的拼写与排版笔误均忠实保留，正文与勘误笔记单独说明正确写法。所有页码均为含封面的 PDF 物理页码。中文解释为整理，原理深入含补充物理分析与基于仓库数据的数值核验，凡标注〔补充〕的内容均不是课件原文。

## 1. 怎样使用这套笔记？

### 课件截图

![Lecture Forty-One 第2页：半导体能带结构调控四部分提纲](课件截图/Lecture_Forty_One/page-02.png)

*本周主线：以立方碳化硅（3C-SiC）为宿主材料，通过第一性原理 DFT（OpenMX / GGA-PBE）对比本征半导体、$n$ 型施主掺杂、$p$ 型受主掺杂与等电子窄带隙调控四种能带工程策略。*

### 中文解释

| 顺序 | 文件 | 内容 |
|---|---|---|
| 0 | 本页 README | 阅读方法、核心知识链、自检清单与参考资料 |
| 1 | [01_SiC能带调控与掺杂机制.md](01_SiC能带调控与掺杂机制.md) | 第 41 讲：本征 SiC 结构与设置、$n$ 型（N/P）、$p$ 型（Al/B）、等电子（Ge）窄带隙调控 |
| 2 | [02_公式与术语速查.md](02_公式与术语速查.md) | 掺杂类型对照表、OpenMX 关键参数、能量单位换算与中英文术语 |
| 3 | [03_复习题与参考答案.md](03_复习题与参考答案.md) | 8 道自编练习：结合原图与代码数据的思考与计算题 |
| 4 | [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md) | 讲义拼写/排版笔误、输入文件细节、能带折叠与 PBE 带隙低估等易错点 |
| 5 | [05_算例与代码导读.md](05_算例与代码导读.md) | `Codes/SiC/` 下 `run.sh`、`SiC.dat`、`bandstructure.f90` 逐段解析与带隙复算 |

### 原理深入

本周内容可以压缩为一条“**结构—掺杂—电子结构**”调控链：

```text
3C-SiC 8 原子常规立方晶胞（a = 4.348 Å，GGA-PBE，7×7×7 k 网格）
  ├── 本征 SiC（C 4e⁻ + Si 4e⁻）
  │     → 费米能级 E_F 位于带隙中央，PBE 计算带隙 1.36 eV（标准半导体）
  ├── n 型施主掺杂（C↔N 或 Si↔P，引入 5 价电子元素，向宿主提供电子）
  │     → E_F 上移进入导带/缺陷带，呈现简并 n 型导电特征
  ├── p 型受主掺杂（Si↔Al 或 Si↔B，引入 3 价电子元素，从宿主抽取电子）
  │     → E_F 下移进入价带/缺陷带，形成空穴主导的简并 p 型特征
  └── 等电子窄带隙调控（C↔Ge，同为 4 价电子，不引入额外载流子）
        → Ge 4p 轨道能量高于 Si 3p，下拉导带底，带隙缩窄至 0.06 eV
```

阅读每个模块建议做四件事：

1. **看截图**：对照能带图中的虚线位置、带隙数值（eV）与黄色阴影标注的缺陷带（Defects Band）；
2. **读中文解释**：明确每种替位掺杂的原子位置、价电子数变化与费米能级移动方向；
3. **读原理深入**：理解能带折叠、12.5% 高浓度掺杂导致的简并态、轨道杂化与 DFT-PBE 带隙低估；
4. **查 Ref 与代码**：结合 `05_算例与代码导读.md` 对照 `SiC.dat` 与 `bandstructure.f90` 复核数值。

### Ref

- **原课件**：[Lecture_Forty_One.pdf](../Lecture_Forty_One.pdf)（共 16 页）。原 PDF 未修改。
- **代码与算例**：[Codes/SiC 目录](../Codes/SiC/)。
- **来源记录**：[截图来源索引](课件截图/来源索引.json)，记录源 PDF 的 SHA-256、总页数及渲染的 14 页截图。

## 2. 学习自检清单与延伸资料

### 课件截图

![Lecture Forty-One 第5页：本征 3C-SiC 的态密度与能带结构](课件截图/Lecture_Forty_One/page-05.png)

### 中文解释

建议学习顺序：`01`（讲义主线）→ `05`（对照 `SiC.dat` 与 `bandstructure.f90`）→ `02`（速查复习）→ `04`（排查勘误与概念陷阱）→ `03`（完成自测题）。

### 原理深入

完成本周学习后，应能独立回答或完成以下检查项：

- [ ] 写出 8 原子常规立方晶胞中 4 个 Si 与 4 个 C 的分数坐标，并说明为何该晶胞的能带图在 $\Gamma$ 点呈现 $1.36\ \text{eV}$ 带隙〔补充：与原胞间接带隙的折叠关系〕。
- [ ] 说明 $n$ 型（N 替 C、P 替 Si）与 $p$ 型（Al 替 Si、B 替 Si）掺杂的价电子差（$\Delta Z = +1$ 或 $-1$）如何决定费米能级 $E_F$ 的移动方向。
- [ ] 解释为何本讲算例中掺杂后的费米能级直接穿过“缺陷带（Defects Band）”，而不是像轻掺杂半导体那样仅在带隙中产生孤立浅能级。
- [ ] 阐明 Ge 替位 C 属于**等电子掺杂（isoelectronic doping）**的原因，以及 Ge $4p$ 与 Si $3p$ 轨道能量相对高低如何导致带隙从 $1.36\ \text{eV}$ 缩窄至 $0.06\ \text{eV}$。
- [ ] 读懂 OpenMX 输入文件 `SiC.dat` 中的基组定义、SCF 混合参数、DOS 与能带路径设置，并指出 `bandstructure.f90` 输出能量单位与最终绘图单位（Hartree vs eV）的差异。

#### 延伸参考书目（〔补充〕）

- **OpenMX 官方文档**：OpenMX (Open source package for Material eXplorer) User's Manual，检索主题：PAO 基组（如 `C6.0-s2p2d1`）、SCF 混合器（`rmm-diish`）、`Band.kpath` 与 `.Band` 文件格式。
- **半导体物理与能带工程**：S. M. Sze & K. K. Ng, *Physics of Semiconductor Devices*；C. Kittel, *Introduction to Solid State Physics*（检索主题：闪锌矿结构、施主/受主能级、简并半导体）。
- **第一性原理计算**：R. M. Martin, *Electronic Structure: Basic Theory and Practical Methods*（检索主题：Kohn–Sham 带隙低估、超胞能带折叠）。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 5 页](../Lecture_Forty_One.pdf#page=5)。
- **配套练习**：[8 道复习题与参考答案](03_复习题与参考答案.md)（学习整理自编，非官方作业）。
