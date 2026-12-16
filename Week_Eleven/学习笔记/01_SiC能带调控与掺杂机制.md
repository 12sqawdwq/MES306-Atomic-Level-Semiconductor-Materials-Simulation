# 01 · 3C-SiC 能带结构调控与掺杂机制

来源：[Lecture_Forty_One.pdf](../Lecture_Forty_One.pdf)，16 页。

[返回目录](README.md)

## 1. 本讲提纲与能带调控思路〔p. 2〕

### 课件截图

![Lecture Forty-One 第2页：半导体能带调控四部分提纲](课件截图/Lecture_Forty_One/page-02.png)

### 中文解释

第 41 讲围绕“**调控半导体的能带结构（Tuning the band structure of Semiconductor）**”展开，以立方碳化硅（3C-SiC）为模型体系，依次讨论四类电子结构：

1. **本征 SiC 半导体（Pristine SiC Semiconductor）**：作为参考基准，确定晶格结构、计算参数与本征带隙；
2. **$n$ 型调控（$n$-type Tuning of SiC）**：通过施主替位掺杂（$\text{C}\leftrightarrow\text{N}$、$\text{Si}\leftrightarrow\text{P}$）向体系提供额外电子；
3. **$p$ 型调控（$p$-type Tuning of SiC）**：通过受主替位掺杂（$\text{Si}\leftrightarrow\text{Al}$、$\text{Si}\leftrightarrow\text{B}$）从体系抽取电子（产生空穴）；
4. **窄带隙转变（Narrow-Gap Transition of SiC）**：通过等电子替位掺杂（$\text{C}\leftrightarrow\text{Ge}$）在不改变总价电子数的情况下显著缩窄带隙。

### 原理深入

〔补充〕从器件物理角度看，能带调控的核心目标是改变两个量：**载流子类型与浓度**（由费米能级 $E_F$ 相对导带底 CBM / 价带顶 VBM 的位置决定）以及**带隙宽度 $E_g$**（由价带顶与导带底的轨道成分及杂化强度决定）。前两类掺杂（$n$ 型、$p$ 型）主要通过改变价电子总数移动 $E_F$，而等电子掺杂则通过改变成键/反键轨道的原子能级位置直接重塑带边能量。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 2 页](../Lecture_Forty_One.pdf#page=2)。

---

## 2. 本征 3C-SiC 晶体结构与 OpenMX 计算设置〔pp. 3–4〕

### 课件截图

![Lecture Forty-One 第3页：SiC 体相晶胞结构与分数坐标](课件截图/Lecture_Forty_One/page-03.png)

![Lecture Forty-One 第4页：OpenMX SCF、DOS 与能带计算参数设置](课件截图/Lecture_Forty_One/page-04.png)

*第 4 页右下角 `Gamma UBand.kpath>` 为排版缺少换行，实际输入文件中 `Gamma U` 与 `Band.kpath>` 分处两行，见 [04 勘误](04_讲义勘误与易错点.md)。*

### 中文解释

**晶体结构（第 3 页）**：
采用立方闪锌矿结构（zinc-blende，3C-SiC）的 **8 原子常规立方晶胞**，正交晶格矢量为对角矩阵，晶格常数 $a = 4.3480000496\ \text{\AA}$：

- **4 个 C 原子**（分数坐标）：$(0.25, 0.25, 0.25)$、$(0.75, 0.75, 0.25)$、$(0.75, 0.25, 0.75)$、$(0.25, 0.75, 0.75)$；
- **4 个 Si 原子**（分数坐标）：$(0.0, 0.0, 0.0)$、$(0.0, 0.5, 0.5)$、$(0.5, 0.0, 0.5)$、$(0.5, 0.5, 0.0)$。

**DFT 计算设置（第 4 页，基于 OpenMX）**：
- **交换关联泛函**：`GGA-PBE`；
- **平面波截断能等效参数（实空间网格截断）**：`150.0 Ry`，电子温度 `300.0 K`；
- **自洽迭代（SCF）**：`EigenvalueSolver Band`，倒空间网格 `7 7 7`，收敛判据 `1.0e-6 Hartree`，最多 `100` 步，电荷密度混合采用 `rmm-diish`；
- **态密度（DOS）**：开启输出，能量窗口 `[-10.0, 10.0] eV`，采用更密的 `21 21 21` $k$ 网格；
- **能带色散（Band）**：沿 3 段高对称路径每段取 100 个 $k$ 点（共 300 点）：
  $$W(0.5, 0.25, 0.75) \longrightarrow X(0.5, 0.0, 0.5) \longrightarrow \Gamma(0.0, 0.0, 0.0) \longrightarrow U(0.625, 0.25, 0.625).$$

### 原理深入

1. **〔补充〕8 原子常规立方晶胞 vs 2 原子原胞**：Si 占据面心立方（FCC）格点，C 占据其中一半的四面体间隙（相当于 FCC 沿体对角线平移 $(1/4, 1/4, 1/4)$）。使用 8 原子常规立方晶胞（而非 2 原子原胞）的好处是**后续只需替换 8 个原子中的 1 个，即可直接构造 $12.5\%$ 浓度的有序掺杂超胞**，保持立方晶格矢量不变。
2. **〔补充〕DOS 与 SCF 的 $k$ 网格差异**：SCF 自洽电荷密度对 $k$ 点收敛要求相对温和，取 `7×7×7`；而态密度 $N(E)$ 涉及布里渊区费米面/带边附近的精细积分，因此加密到 `21×21×21` 以消除锯齿噪声。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 3–4 页](../Lecture_Forty_One.pdf#page=3)。
- **对应输入**：[`Codes/SiC/Pristine_GGA/SiC.dat`](../Codes/SiC/Pristine_GGA/SiC.dat)。

---

## 3. 本征 3C-SiC 的能带结构与态密度〔p. 5〕

### 课件截图

![Lecture Forty-One 第5页：本征 3C-SiC 的态密度与能带结构](课件截图/Lecture_Forty_One/page-05.png)

### 中文解释

第 5 页展示了本征 3C-SiC 的态密度（左图，横轴为 DOS，单位 $\text{States/eV}$）与能带结构（右图，纵轴为 $E - E_F$，单位 $\text{eV}$）。

- 费米能级 $E_F$（纵轴 $0\ \text{eV}$ 处）恰好位于价带顶与导带底之间的带隙中央，说明本征 SiC 为典型的**标准半导体**；
- 在能带图与 DOS 图中，$-0.69\ \text{eV}$ 到 $+0.67\ \text{eV}$ 之间态密度为零，图上标出的带隙为 **$1.36\ \text{eV}$**，价带顶与导带底均出现在 $\Gamma$ 点。

### 原理深入

1. **〔补充〕为什么原胞间接带隙的 3C-SiC 在这里看起来像“直接带隙”？**
   真实的 3C-SiC 原胞（2 原子）是**间接带隙半导体**，价带顶在 $\Gamma$，导带底在 $X$ 点。但本算例使用的是 **8 原子常规立方晶胞**（体积是原胞的 4 倍），倒易空间布里渊区体积缩小为原来的 $1/4$，原胞布里渊区的 $X$ 点恰好被**能带折叠（band folding）**到了常规晶胞的 $\Gamma$ 点！因此右图中 $\Gamma$ 点处出现了导带极小值，带隙数值 $1.362\ \text{eV}$（由 `Pristine_GGA/bandstructure.dat` 第 16、17 条带复算得到，见 [05 节 5](05_算例与代码导读.md)）。
2. **〔补充〕GGA-PBE 对带隙的系统性低估**：3C-SiC 的实验带隙约为 $2.39\ \text{eV}$，而 GGA-PBE 计算结果为 $1.36\ \text{eV}$（低估约 $1.0\ \text{eV}$）。这是半局域密度泛函缺乏导数不连续性的普遍现象，不影响下文比较不同掺杂对能带移动和带隙变化的**定性趋势**。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 5 页](../Lecture_Forty_One.pdf#page=5)。
- **数据文件**：[`Pristine_GGA/bandstructure.dat`](../Codes/SiC/Pristine_GGA/bandstructure.dat)、[`Pristine_GGA/SiC_TotalDOS.dat`](../Codes/SiC/Pristine_GGA/SiC_TotalDOS.dat)。

---

## 4. $n$ 型掺杂调控：$\text{C}\leftrightarrow\text{N}$ 与 $\text{Si}\leftrightarrow\text{P}$〔pp. 6–9〕

### 课件截图

![Lecture Forty-One 第6页：n 型掺杂方案一 C 替换为 N](课件截图/Lecture_Forty_One/page-06.png)

![Lecture Forty-One 第7页：C 替换为 N 的能带结构](课件截图/Lecture_Forty_One/page-07.png)

![Lecture Forty-One 第8页：n 型掺杂方案二 Si 替换为 P](课件截图/Lecture_Forty_One/page-08.png)

![Lecture Forty-One 第9页：Si 替换为 P 的能带结构](课件截图/Lecture_Forty_One/page-09.png)

### 中文解释

将 SiC 调控为 **$n$ 型半导体**的核心机制是**向宿主体系提供额外电子（donate electrons）**（原图误拼为 *denote*，见 [04 勘误](04_讲义勘误与易错点.md)）。讲义给出了两种第 V 主族（5 个价电子）替位方案：

1. **方案一：$\text{C}\leftrightarrow\text{N}$（第 6–7 页）**
   - C 最外层有 4 个价电子，N 有 5 个价电子；用 1 个 N 原子替换位于 $(0.25, 0.25, 0.25)$ 的 C 原子，晶胞增加 1 个价电子。
   - 能带图（第 7 页）中，费米能级 $E_F$（$0\ \text{eV}$）显著上移并落入黄色阴影标注的**缺陷带（Defects Band）**内部；原价带顶与缺陷带底之间保留了 **$1.17\ \text{eV}$** 的带隙。
2. **方案二：$\text{Si}\leftrightarrow\text{P}$（第 8–9 页）**
   - Si 最外层有 4 个价电子，P 有 5 个价电子；用 1 个 P 原子替换位于 $(0.0, 0.0, 0.0)$ 的 Si 原子，同样增加 1 个价电子。
   - 能带图（第 9 页）中，$E_F$ 同样位于缺陷带内部，价带顶与缺陷带底之间的带隙为 **$1.44\ \text{eV}$**。

### 原理深入

1. **〔补充〕为何出现宽的“缺陷带”而非孤立施主能级？**
   在 8 原子晶胞中替换 1 个原子，掺杂浓度高达 $1/8 = 12.5\%$（约 $1.2\times 10^{22}\ \text{cm}^{-3}$），杂质原子之间的波函数强烈交叠，使得原本分立的施主能级展宽为一条跨越数 eV 的**缺陷带**，并与宿主导带底混合。多余的 1 个电子填充该缺陷带底部，导致 $E_F$ 穿过能带，体系实际上处于**重掺杂简并 $n$ 型半导体**状态。
2. **〔补充〕N 替 C 与 P 替 Si 的差异**：由仓库数据复算可知（见 [05 节 5](05_算例与代码导读.md)），N 替 C 时共有 3 条能带（第 17–19 带）穿过 $E_F$，价带顶到缺陷带底间距为 $1.168\ \text{eV}$；P 替 Si 时有 4 条能带（第 17–20 带）穿过 $E_F$，对应间距为 $1.440\ \text{eV}$。两者都遵循“化学价匹配（N 替 C、P 替 Si，同为第二/第三周期近邻替位）”的原则以减小局域键长畸变。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 6–9 页](../Lecture_Forty_One.pdf#page=6)。
- **输入与数据**：[`n_type/C_substituted_N/`](../Codes/SiC/n_type/C_substituted_N/)、[`n_type/Si_substituted_P/`](../Codes/SiC/n_type/Si_substituted_P/)。

---

## 5. $p$ 型掺杂调控：$\text{Si}\leftrightarrow\text{Al}$ 与 $\text{Si}\leftrightarrow\text{B}$〔pp. 10–13〕

### 课件截图

![Lecture Forty-One 第10页：p 型掺杂方案一 Si 替换为 Al](课件截图/Lecture_Forty_One/page-10.png)

![Lecture Forty-One 第11页：Si 替换为 Al 的能带结构](课件截图/Lecture_Forty_One/page-11.png)

![Lecture Forty-One 第12页：p 型掺杂方案二 Si 替换为 B](课件截图/Lecture_Forty_One/page-12.png)

![Lecture Forty-One 第13页：Si 替换为 B 的能带结构](课件截图/Lecture_Forty_One/page-13.png)

### 中文解释

将 SiC 调控为 **$p$ 型半导体**的核心机制是**从宿主体系抽取电子（deplete electrons）**，即引入缺电子的空穴。讲义给出了两种第 III 主族（3 个价电子）替位方案：

1. **方案一：$\text{Si}\leftrightarrow\text{Al}$（第 10–11 页）**
   - Si 最外层有 4 个价电子，Al 有 3 个价电子；用 1 个 Al 原子替换位于 $(0.0, 0.0, 0.0)$ 的 Si 原子，晶胞减少 1 个价电子。
   - 能带图（第 11 页）中，费米能级 $E_F$ 下移并切过黄色阴影标注的**缺陷带**（位于原价带顶附近），缺陷带顶与导带底之间的带隙为 **$1.45\ \text{eV}$**。
2. **方案二：$\text{Si}\leftrightarrow\text{B}$（第 12–13 页）**
   - Si 有 4 个价电子，B 有 3 个价电子；用 1 个 B 原子替换 $(0.0, 0.0, 0.0)$ 的 Si 原子。
   - 能带图（第 13 页）中，$E_F$ 同样穿过价带顶附近的缺陷带，缺陷带顶与导带底之间的带隙增大到 **$2.09\ \text{eV}$**。

### 原理深入

1. **〔补充〕简并 $p$ 型特征**：与 $n$ 型情况对称，12.5% 高浓度 Al 或 B 掺杂导致受主态展宽并与宿主价带顶混合。晶胞总价电子数少 1 个，使得最高价带（第 14–16 带）出现未占据的空穴态，因此 $E_F$ 落入价带顶以下约 $0.56\text{–}0.71\ \text{eV}$ 处（见 [05 节 5](05_算例与代码导读.md)），呈现简并 $p$ 型导电行为。
2. **〔补充〕为何 B 替 Si 的导带–价带间距（$2.08\text{–}2.09\ \text{eV}$）明显大于 Al 替 Si（$1.45\ \text{eV}$）？**
   B 属于第二周期元素，原子半径远小于第三周期的 Si，且 $2s/2p$ 轨道空间更局域、电负性更强；在固定晶格常数 $4.348\ \text{\AA}$ 下，B–C 相互作用改变导带底 Si $3p$ 反键态能量，使导带底上移更明显（相对 $E_F$ 位于 $+2.788\ \text{eV}$，而 Al 体系导带底位于 $+2.012\ \text{eV}$）。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 10–13 页](../Lecture_Forty_One.pdf#page=10)。
- **输入与数据**：[`p_type/Si_substituted_Al/`](../Codes/SiC/p_type/Si_substituted_Al/)、[`p_type/Si_substituted_B/`](../Codes/SiC/p_type/Si_substituted_B/)。

---

## 6. 等电子掺杂与窄带隙转变：$\text{C}\leftrightarrow\text{Ge}$〔pp. 14–15〕

### 课件截图

![Lecture Forty-One 第14页：等电子掺杂 C 替换为 Ge 的结构与机制](课件截图/Lecture_Forty_One/page-14.png)

![Lecture Forty-One 第15页：Ge 掺杂后 SiC 带隙缩窄至 0.06 eV](课件截图/Lecture_Forty_One/page-15.png)

### 中文解释

第 14–15 页介绍了一种**不改变载流子浓度、专门调节带隙宽度**的策略——**等电子掺杂（isoelectronic doping）**：

- **结构与电子计数**：Ge 与 C、Si 同属第 IV 主族（4 个价电子）。当 Ge 替换 $(0.25, 0.25, 0.25)$ 位置的 C 原子时，仍能与周围 4 个 Si 原子形成 4 个共价键，**不会像 P 或 Al 掺杂那样产生多余电子或空穴**。
- **带隙缩窄机制（第 14 页原文）**：本征 SiC 为宽禁带半导体，其导带底（CBM）主要由 **Si $3p$ 轨道**决定；引入 Ge 后，**Ge $4p$ 轨道能量高于 Si $3p$ 轨道**，导致导带底能量逐渐下移，从而使带隙显著减小。
- **结果（第 15 页）**：能带图中 $E_F$ 依然处于带隙内部（无缺陷带穿过 $E_F$），但 $\Gamma$ 点处的带隙从本征的 $1.36\ \text{eV}$ 急剧缩窄至 **$0.06\ \text{eV}$**（`Gap Narrowed Down`），实现向窄带隙半导体的转变。

### 原理深入

1. **〔补充〕理解“Ge $4p$ 能量高于 Si $3p$ 却下拉导带底”的杂化图像**：
   讲义第 14 页从原子轨道能量出发给出定性解释。在共价四面体晶体中，导带底对应**反键态（antibonding）**，而 Ge–Si 键长远大于 C–Si 键长（固定晶格下 Ge 处于强烈压应力状态），轨道间成键–反键劈裂减弱，同时 Ge 的较低电负性与扩展的 $4p$ 轨道改变了导带反键态的能级位置，综合效应使 $\Gamma$ 点导带底显著下移至 $+0.017\ \text{eV}$、价带顶上移至 $-0.039\ \text{eV}$，净带隙缩窄至 $0.056\ \text{eV}$（约 $0.06\ \text{eV}$）。
2. **〔补充〕与 $n$/$p$ 型掺杂的本质区别**：在 `C_substituted_Ge` 中，第 16 条带完全占满、第 17 条带完全空置，没有任何能带穿过 $E_F=0$。因此材料**仍然是半导体**，只是从宽禁带转变成了极窄禁带半导体（可用于红外探测或带隙工程对比演示）。

### Ref

- **原课件**：[Lecture Forty-One，PDF 第 14–15 页](../Lecture_Forty_One.pdf#page=14)。
- **输入与数据**：[`C_substituted_Ge/`](../Codes/SiC/C_substituted_Ge/)。
