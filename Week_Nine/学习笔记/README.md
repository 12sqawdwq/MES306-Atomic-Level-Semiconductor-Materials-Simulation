# MES306TC · 第九周图文学习笔记

课程：**Atomic-Level Materials Simulation（原子级材料模拟）** · 教师：Kenan Song

原始资料：4 份 PDF（Lecture Thirty-Three–Thirty-Six），共 **94 页**；本周无 `Codes/` 目录。以下 8 份 Markdown 均采用「课件截图 → 中文解释 → 原理深入 → Ref」结构。

> **截图是原讲义整页渲染，不是重新制作的幻灯片。** 原图中的笔误保留，正文与勘误页单独解释正确写法。所有页码均为含封面的 PDF 物理页码。中文解释为整理，原理深入含补充推导与核验说明，不能把二者都当作教师原话。凡标注〔补充〕的内容都不是课件原文。

## 1. 怎样使用这套笔记？

### 课件截图

![Lecture Thirty-Three 第20页：从多体物理到可求解代码的逻辑路线图](课件截图/Lecture_Thirty-Three/page-20.png)

*本周的主线：第 33 讲从多体波函数转向电子密度并建立 Kohn–Sham 框架，第 34 讲引入实用近似（泛函、赝势与局域基组），第 35 讲解决 SCF 收敛与泛函系统失效，第 36 讲将收敛后的 DFT 投影为紧束缚矩阵并接入 NEGF 量子输运。*

### 中文解释

第九周完成了从**第一性原理电子结构计算（DFT）**到**器件级量子输运（NEGF）**的完整串联：先回答如何把不可求解的 $3N$ 维多体问题化为可计算的 Kohn–Sham 单粒子方程，再剖析实际计算中必须面对的近似妥协、自洽收敛难题与泛函失效边界，最后演示如何将 OpenMX 等局域基 DFT 哈密顿量无损投影并接入非平衡格林函数求解器。

| 顺序 | 文件 | 内容 |
|---|---|---|
| 0 | 本页 README | 阅读方法、学习检查表与参考书目 |
| 1 | [01_从多体问题到密度泛函理论.md](01_从多体问题到密度泛函理论.md) | 第 33 讲：维度灾难、HK 双定理、Kohn–Sham 拟设与 $E_{xc}$ 内涵 |
| 2 | [02_实用DFT近似_泛函赝势与基组.md](02_实用DFT近似_泛函赝势与基组.md) | 第 34 讲：LDA/GGA/PBE、NCPP/USPP 赝势、PW vs PAO 与 OpenMX 基组 |
| 3 | [03_SCF收敛_混合算法与泛函失效.md](03_SCF收敛_混合算法与泛函失效.md) | 第 35 讲：双循环 SCF、电荷晃荡与混合算法、带隙低估与色散缺失修正 |
| 4 | [04_从DFT到紧束缚与NEGF接口.md](04_从DFT到紧束缚与NEGF接口.md) | 第 36 讲：多中心截断、Löwdin 正交化、Slater–Koster、OpenMX `.HS` 与 NEGF 接口 |
| 5 | [05_公式与术语速查.md](05_公式与术语速查.md) | 第九周核心公式（已按勘误修正）、近似层级表与中英文术语 |
| 6 | [06_复习题与参考答案.md](06_复习题与参考答案.md) | 15 道自编图文练习：原图、题意、解析、来源 |
| 7 | [07_讲义勘误与易错点.md](07_讲义勘误与易错点.md) | 原图证据、问题、正确写法与核验理由 |

### 原理深入

全周可以压缩为一条从多体物理到量子器件的计算链：

```text
真实多体哈密顿量 (3N 维波函数，指数级存储壁垒)
  ↓ Hohenberg–Kohn 双定理（3 维电子密度 ρ(r) 唯一决定基态）
Kohn–Sham 拟设：无相互作用参考体系 + 隔离未知量进 E_xc[ρ]
  ↓ 三大工程近似（第 34 讲）
泛函近似 (LDA/PBE) + 赝势滤芯 (NCPP/USPP) + 基组离散化 (PAO: C6.0-s2p2d1)
  ↓ 双循环自洽求解（第 35 讲）
内循环 SCF (Pulay/Broyden 抑制电荷晃荡) → 外循环 BFGS 几何弛豫
  ↓ 针对系统性失效的修正
带隙低估 → HSE06 / GW；色散缺失 → DFT-D3 / vdW-DF；低维去屏蔽
  ↓ 实空间投影与接口（第 36 讲）
OpenMX .HS 实空间矩阵 (H_C, S_C) → 非正交 / Löwdin 正交化
  ↓ 接入 Week 7 输运框架（大偏压需耦合 Poisson 自洽）
G^R(E) = [E S_C − H_C − Σ_L(E) − Σ_R(E)]^{-1} → T(E) → I–V
```

阅读每个模块建议做四件事：

1. **看截图**：确认公式、符号约定与示意图中标注；
2. **读中文解释**：回答“这页在解决什么物理或数值问题？”；
3. **读原理深入**：回答“为什么成立？近似边界在哪里？讲义公式是否有笔误？”；
4. **查 Ref**：回到 PDF 原页；通过 15 道复习题检验掌握程度。

### Ref

- **原课件**：[Lecture_Thirty-Three.pdf](../Lecture_Thirty-Three.pdf) · [Lecture_Thirty_Four.pdf](../Lecture_Thirty_Four.pdf) · [Lecture_Thirty_Five.pdf](../Lecture_Thirty_Five.pdf) · [Lecture_Thirty_Six.pdf](../Lecture_Thirty_Six.pdf)。原 PDF 未修改。
- **来源记录**：[截图来源索引](课件截图/来源索引.json)，记录源 PDF 的信息与截图页码。

---

## 2. 学习顺序与完成标准

### 课件截图

![Lecture Thirty-Six 第22页：OpenMX 到 NEGF 量子输运接口](课件截图/Lecture_Thirty_Six/page-22.png)

### 中文解释

建议顺序：01（DFT 理论根基）→ 02（泛函/赝势/基组）→ 03（SCF 与泛函失效）→ 04（DFT 到 TB 与 NEGF 接口）→ 05（公式速查）→ 06（15 道复习题）→ 07（勘误核对）。

### 原理深入

“学会”的标准是能独立完成：

- [ ] 解释 $3N$ 维多体波函数的存储壁垒，写出 $\rho(\mathbf{r})$ 的积分定义与 HK 第一定理反证逻辑。
- [ ] 写出 $E_{\text{KS}}[\rho]$ 的四项分解，说明 $E_{xc}[\rho]$ 中包含动能差与交换/关联空穴。
- [ ] 对比 LDA、PBE、Meta-GGA、HSE06 与 $GW$ 的变量依赖、带隙/晶格趋势与代价。
- [ ] 解释 NCPP 与 USPP 的区别，能计算任意 OpenMX 基组字符串（如 `C6.0-s2p2d1`）的轨道总数。
- [ ] 说明为什么做 NEGF 必须使用局域基组（PAO/Wannier）而非平面波。
- [ ] 解释电荷晃荡的物理原因，写出线性混合、Broyden 秩一更新与 Pulay（DIIS）的核心思想。
- [ ] 区分自相互作用误差（SIE）与导数不连续性 $\Delta_{xc}$，写出 HSE06 与 DFT-D3 的正确形式。
- [ ] 写出 Löwdin 对称正交化变换，并说明静态投影 TB 在大偏压器件中为何必须耦合 Poisson 自洽。

### Ref

- **原课件**：[Lecture_Thirty-Six，PDF 第 22 页](../Lecture_Thirty_Six.pdf#page=22)。
- **配套练习**：[15 道复习题](06_复习题与参考答案.md)。题目为学习整理自编，不是官方作业。

---

## 3. 延伸参考书目

<a id="ref-martin"></a>
**[MARTIN]** Richard M. Martin, *Electronic Structure: Basic Theory and Practical Methods*, 2nd ed., Cambridge University Press, 2020。检索主题：Hohenberg–Kohn 定理、Kohn–Sham 方程、赝势、PAO 与局域轨道方法。

<a id="ref-sholl"></a>
**[SHOLL]** David S. Sholl & Janice A. Steckel, *Density Functional Theory: A Practical Introduction*, Wiley, 2009。检索主题：平面波截断、$k$ 点采样、SCF 收敛与结构弛豫入门。

<a id="ref-parr"></a>
**[PARR]** Robert G. Parr & Weitao Yang, *Density-Functional Theory of Atoms and Molecules*, Oxford University Press, 1989。检索主题：泛函导数、交换关联空穴、导数不连续性与自相互作用误差。

<a id="ref-openmx"></a>
**[OPENMX]** T. Ozaki, “Variationally optimized atomic orbitals for large-scale electronic structures,” *Phys. Rev. B* **67**, 155108 (2003)。检索主题：OpenMX 赝原子轨道（PAO）基组构造与 $O(N)$ 稀疏矩阵。
