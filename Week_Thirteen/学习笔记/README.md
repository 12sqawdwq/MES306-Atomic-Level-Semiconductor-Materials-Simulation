# MES306TC · 第十三周图文学习笔记

课程：**Atomic-Level Materials Simulation（原子级材料模拟）** · 教师：Kenan Song

原始资料：1 份 PDF（[Lecture_Notes_for_Week_Thirteen.pdf](../Lecture_Notes_for_Week_Thirteen.pdf)），共 **16 页**。以下 5 份 Markdown 均采用「课件截图 → 中文解释 → 原理深入 → Ref」结构。

> **截图是原讲义整页渲染，不是重新制作的幻灯片。** 原图中的笔误与排版瑕疵保留，正文及勘误表单独解释正确写法。所有页码均为含封面的 PDF 物理页码。中文解释为整理，原理深入含补充推导与量纲/符号核验，不能把二者都当作教师原话。凡标注〔补充〕的内容都不是课件原文。

## 1. 怎样使用这套笔记？

### 课件截图

![Lecture Notes for Week Thirteen 第2页：本讲三部分提纲](课件截图/Lecture_Notes_for_Week_Thirteen/page-02.png)

*本周主线：第 I 部分建立单层石墨烯/Co 异质结原子模型与能带；第 II 部分从 OpenMX 提取紧束缚哈密顿量与交叠矩阵并计算自旋/轨道织构；第 III 部分用 Kubo–Greenwood 与 Kubo–Bastin 公式计算电荷电导率、自旋轨道力矩（SOT）与轨道力矩（OT），揭示轻质基底中的巨轨道力矩及其存储器应用。*

### 中文解释

第十三周是课程的**自旋电子学与量子输运前沿应用**专题，展示了一套完整的从第一性原理（OpenMX）出发、提取紧束缚模型并计算**自旋轨道力矩（SOT）**与**轨道力矩（OT）**的原子级模拟工作流。

| 顺序 | 文件 | 内容 |
|---|---|---|
| 0 | 本页 README | 阅读方法、计算工作流、学习检查表与参考文献 |
| 1 | [01_自旋轨道力矩与轨道力矩计算.md](01_自旋轨道力矩与轨道力矩计算.md) | 第 13 周全部内容：Graphene/Co 结构、$H/S$ 提取、自旋/轨道织构、Kubo–Greenwood/Bastin 公式与巨轨道力矩结果 |
| 2 | [02_公式与术语速查.md](02_公式与术语速查.md) | 算符矩阵、Kubo–Greenwood、Kubo–Bastin、力矩效率与中英文术语 |
| 3 | [03_复习题与参考答案.md](03_复习题与参考答案.md) | 8 道自编练习：原图、题意、解析、来源 |
| 4 | [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md) | 原图证据、问题、正确写法、核验理由（含公式符号、负号与图像拼写） |

### 原理深入

全周可以压缩为一条从原子结构到器件性能指标的计算链：

```text
第一性原理计算（OpenMX，PAO 局域基组）
  ↓ 优化层间距 d ≈ 2.11 Å，得到电子结构与能带
提取实空间矩阵 H(R)、S(R)
  ↓ 傅里叶变换 H(k), S(k) → 求解广义本征值问题，与 OpenMX 原能带比对验证
计算 k 空间期望值
  ↓ <S> = <φ|σ_i|φ>（自旋织构），<L> = <φ|L_i|φ>（轨道织构）
Kubo–Greenwood 公式 → 电荷电导率 σ_xx
Kubo–Bastin 对称化分解 → 费米面项 τ^Field（类场矩）+ 费米海项 τ^Damping（类阻尼矩）
  ↓ 替换算符 ŝ → L̂ 得到轨道力矩（OT）
力矩效率 ξ^(SOT/OT) = (SOT/OT) / σ_xx
  ↓ 结果对比：SOT 较小（~0.09 / ~0.003），而费米海 OT 高达 ~1.5（巨轨道力矩）
无重金属（Pt/Ta）Graphene/Co 磁随机存储器（MRAM）原型
```

**本周最核心的物理洞察**：石墨烯（C）与钴（Co）都是相对轻的元素，自旋轨道耦合（SOC）较弱，因此传统自旋轨道力矩（SOT）效率不高；但界面对称性破缺与轨道杂化产生了强烈的**轨道织构**和费米海带间跃迁，使得**类阻尼轨道力矩效率 $\xi_{\text{DL}}^{\text{OT}}$ 高达 $\sim 1.5$**，比 SOT 高出两个数量级以上。

阅读每个模块建议做四件事：

1. **看截图**：确认矩阵形式、能量坐标单位（$\text{a.u.}$ vs $\text{eV}$）与纵轴数量级；
2. **读中文解释**：回答“这一步在整条计算链中解决什么问题？”；
3. **读原理深入**：回答“算符满足什么代数关系？费米面项与费米海项有何区别？讲义公式有哪些符号或正负号需要注意？”；
4. **查 Ref**：对照原 PDF 页码与延伸文献。

### Ref

- **原课件**：[Lecture_Notes_for_Week_Thirteen.pdf](../Lecture_Notes_for_Week_Thirteen.pdf)。原 PDF 未修改。
- **来源记录**：[截图来源索引](课件截图/来源索引.json)，记录源 PDF 的 SHA-256、总页数（16 页）及截图页码（第 2–15 页）。

## 2. 学习顺序与完成标准

### 课件截图

![Lecture Notes for Week Thirteen 第15页：课程结论与物理机制总结](课件截图/Lecture_Notes_for_Week_Thirteen/page-15.png)

### 中文解释

建议顺序：`01`（按第 1 节到第 7 节通读）→ `04`（对照勘误与易错点理解公式细节）→ `02`（记忆核心公式与术语）→ `03`（闭卷完成 8 道复习题）。

自学时间仅供参考：`01` 约 60 分钟，`04` 约 25 分钟，`02` 约 20 分钟，`03` 约 40 分钟。

### 原理深入

“学会”的标准是能亲手完成以下检查项：

- [ ] 说明 Graphene/Co 体系中层间距 $d \approx 2.11\ \text{\AA}$ 优化曲线的物理意义，以及能带图中 C $p_z$ 与 Co $d$ 轨道的分布区间。
- [ ] 解释从 OpenMX 提取实空间 $H(\mathbf{R})$ 与交叠矩阵 $S(\mathbf{R})$ 后，为何必须做 `Examination` vs `OpenMX` 能带比对。
- [ ] 写出 $2\times 2$ 自旋泡利矩阵 $\hat{S}_x, \hat{S}_y, \hat{S}_z$ 与 $3\times 3$ 实 $p$ 轨道角动量矩阵 $\hat{L}_x, \hat{L}_y, \hat{L}_z$，并验证对易关系 $[\hat{L}_x, \hat{L}_y] = i\hat{L}_z$。
- [ ] 说明 Kubo–Greenwood 公式中 $G^R - G^A = -2\pi i\delta(E-H)$ 的含义，并解释为何第 8 页电导率图出现负值。
- [ ] 区分 Kubo–Bastin 分解中的**费米面项（类场矩 $\tau^{\text{Field}}$）**与**费米海项（类阻尼矩 $\tau^{\text{Damping}}$）**，以及如何从 SOT 过渡到 OT。
- [ ] 对比第 10–13 页四组计算结果的量级，解释为什么轻质基底 Graphene/Co 能产生“巨轨道力矩”。

| 日期 | 已完成模块 | 能否独立推导 | 疑问与下一步 |
|---|---|---|---|
|  |  |  |  |
|  |  |  |  |

### Ref

- **原课件**：[Lecture_Notes_for_Week_Thirteen.pdf，PDF 第 15 页](../Lecture_Notes_for_Week_Thirteen.pdf#page=15)。
- **配套练习**：[8 道复习题](03_复习题与参考答案.md)。题目为学习整理自编，不是官方作业。

## 3. 如何核对公式与使用 Ref？

### 课件截图

![Lecture Notes for Week Thirteen 第9页：Kubo-Bastin 对称化分解公式](课件截图/Lecture_Notes_for_Week_Thirteen/page-09.png)

*示例：截图忠实保留原讲义排版。第 9 页引用了 Bonbien 与 Manchon (2020) 的 Kubo–Bastin 对称化分解公式，但其中能量积分项被写在了求和号外部，正确写法与量纲/符号核验见 [04 勘误](04_讲义勘误与易错点.md)。*

### 中文解释

本套笔记的 Ref 区分三种来源：

- **原课件**：本地 PDF 页码（`#page=` 跳转是否生效取决于阅读器，但页码已写明）。
- **推导依据 / 配套笔记**：指向本目录内的勘误核验、速查或例题。
- **延伸文献**：讲义明确引用的论文及轨道力矩领域的核心参考工作。

### 原理深入

本周常用的核验手段：

- **矩阵代数检验**：$\hat{S}_i$ 满足 $[\sigma_x, \sigma_y] = 2i\sigma_z$；$\hat{L}_i$ 满足 $[\hat{L}_x, \hat{L}_y] = i\hat{L}_z$ 且本征值为 $\{-1, 0, +1\}$。
- **符号与正定性检验**：电荷电导率 $\sigma_{xx}$ 物理上必须 $\ge 0$；若数值为负，应立刻检查公式中 $(G^R - G^A)^2 = -4\pi^2\delta^2$ 的虚数平方符号。
- **单位换算检验**：原子单位制下 $1\text{ a.u. (Hartree)} \approx 27.211\text{ eV}$，第 8–13 页横轴宽度 $\Delta E \approx 0.18\text{ a.u.} \approx 4.9\text{ eV}$，与第 15 页横轴 $E - E_F \in [-4.5, 0]\text{ eV}$ 一致。

截图覆盖原讲义除封面（第 1 页）与结束页（第 16 页）外的 **14 页**，保存在 `课件截图/Lecture_Notes_for_Week_Thirteen/page-NN.png`。复制或分享笔记时请连同 `课件截图/` 一起保留。

### Ref

- **原课件**：[Lecture_Notes_for_Week_Thirteen.pdf，PDF 第 9 页](../Lecture_Notes_for_Week_Thirteen.pdf#page=9)。
- **核对记录**：[讲义勘误与易错点](04_讲义勘误与易错点.md)。它是学习记录，不是教师官方勘误。

#### 讲义引用与延伸文献

<a id="ref-bm20"></a>
**[BM20]** Varga Bonbien & Aurélien Manchon, “Symmetrized decomposition of the Kubo-Bastin formula,” *Phys. Rev. B* **102**, 085113 (2020)。讲义第 9 页明确引用，给出类场矩（费米面项）与类阻尼矩（费米海项）的对称化格林函数表达式。

<a id="ref-go18"></a>
**[GO18]** Dongwook Go, Daegeun Jo, Changyoung Kim & Hyun-Woo Lee, “Intrinsic Spin and Orbital Hall Effects from Orbital Texture,” *Phys. Rev. Lett.* **121**, 086602 (2018)。〔补充〕轨道织构与轨道霍尔效应（OHE）的奠基性理论文献，解释无需强 SOC 即可由晶体场与轨道杂化产生轨道流。

<a id="ref-go20"></a>
**[GO20]** Dongwook Go & Hyun-Woo Lee, “Orbital torque: Torque generation by orbital current injection,” *Phys. Rev. Research* **2**, 013177 (2020)。〔补充〕系统阐述轨道力矩（OT）机制与轨道-自旋转化过程。

<a id="ref-manchon19"></a>
**[MANCHON19]** Aurélien Manchon, Jairo Železný, Ioan Mihai Miron, Tomas Jungwirth, Jairo Sinova, André Thiaville, Kevin Garello & Pietro Gambardella, “Current-induced spin-orbit torques in ferromagnetic and antiferromagnetic systems,” *Rev. Mod. Phys.* **91**, 035004 (2019)。〔补充〕自旋轨道力矩（SOT）物理机制与实验/理论计算综述。
