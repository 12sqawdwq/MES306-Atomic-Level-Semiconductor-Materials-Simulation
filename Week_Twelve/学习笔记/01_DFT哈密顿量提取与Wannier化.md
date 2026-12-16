# 01 · DFT 哈密顿量提取与 Wannier 化

来源：[Lecture_Forty_Five.pdf](../Lecture_Forty_Five.pdf)，20 页。

[返回目录](README.md)

## 1. 为什么需要从 DFT 软件中提取哈密顿量？〔pp. 3–4〕

### 课件截图

![Lecture Forty-Five 第3页：DFT 软件功能有限，需要提取哈密顿量](课件截图/Lecture_Forty_Five/page-03.png)

![Lecture Forty-Five 第4页：DFT 哈密顿量与简单紧束缚哈密顿量对比](课件截图/Lecture_Forty_Five/page-04.png)

### 中文解释

第 3 页指出，主流 DFT 软件（按基组可分为三类：原子轨道基如 OpenMX、SIESTA；平面波基如 VASP、Quantum ESPRESSO；全电子/无赝势如 WIEN2k）通常只内置能带、态密度（DOS）、声子谱、基础 NEGF 等常规功能，而对许多前沿研究关心的物理量——如自旋轨道力矩（Spin-Orbit Torque, SOT）、Kubo–Greenwood 电导、自旋退相干（spin-dephasing）、Wilson Loop 拓扑不变量等——往往没有直接实现。解决方案就是**从 DFT 中提取哈密顿量矩阵，再用自己的后处理程序计算目标性质**。

第 4 页解释了为什么不直接手写经验紧束缚（TB）模型，而要从 DFT 提取：
1. **多轨道真实性**：简单 TB 常假设每个原子只有 1–2 个轨道，而 DFT 哈密顿量包含多轨道（$s, p, d, f$），更贴近真实电子结构；
2. **晶体对称性**：简单 TB 通常缺乏针对特定复杂晶格的普适参数，DFT 哈密顿量天然满足体系的真实对称性；
3. **外场与应变响应**：简单 TB 难以可靠地描述外加电场、拉伸、压缩等外部微扰，而 DFT 哈密顿量在自洽计算中已将这些效应包含在内。

### 原理深入

〔补充〕从计算物理工作流的角度看，DFT 提取的哈密顿量起到了**“保真度传递”**的作用：
- **经验 Slater–Koster 紧束缚**参数少、计算快，但参数可移植性差，一旦引入缺陷、掺杂（如 SiC 中用 Bi 取代 Si）、界面重构或外加偏压/应变，重新拟合参数非常困难；
- **DFT 哈密顿量**直接来自自洽收敛后的 Kohn–Sham 有效势 $V_{\text{eff}}(\mathbf{r})$，完整保留了电荷转移、化学键合、自旋轨道耦合（SOC）以及应变/外场引起的势场畸变。

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 3 页](../Lecture_Forty_Five.pdf#page=3)、[第 4 页](../Lecture_Forty_Five.pdf#page=4)。

## 2. 从 OpenMX 直接提取哈密顿量：非正交基与三重索引〔pp. 5–7〕

### 课件截图

![Lecture Forty-Five 第5页：OpenMX 非正交基与晶胞/原子/轨道三重索引](课件截图/Lecture_Forty_Five/page-05.png)

![Lecture Forty-Five 第6页：无 SOC 时哈密顿量矩阵格式](课件截图/Lecture_Forty_Five/page-06.png)

![Lecture Forty-Five 第7页：含 SOC 时哈密顿量自旋分块格式](课件截图/Lecture_Forty_Five/page-07.png)

### 中文解释

OpenMX 采用局域原子轨道（Pseudo-Atomic Orbitals, PAO）作为基组。与平面波或 Wannier 基不同，**不同原子上的原子轨道是非正交的**，即重叠积分 $\langle \Phi_i | \Phi_j \rangle \neq 0$。因此，从 OpenMX 提取信息时，必须**同时提取 Kohn–Sham 哈密顿量矩阵 $H_{\text{KS}}$ 和重叠矩阵 $S_{ij} = \langle \Phi_i | \Phi_j \rangle$**。

为了定位每一个矩阵元，第 5 页给出三重索引：
1. **晶胞索引 $(r_1, r_2, r_3)$**：中心原胞记为 $(0, 0, 0)$，相邻原胞如 $(-1, -1, 0)$、$(0, 1, 0)$ 等；
2. **原子索引**：原胞内的第 $1, 2, 3, \dots, n$ 个原子；
3. **轨道索引**：每个原子上的基函数按 $s$、$p(p_x, p_y, p_z)$、$d(d_{xy}, d_{xz}, d_{yz}, d_{z^2}, d_{x^2-y^2})$、$f\dots$ 依次排列。

第 6–7 页展示了矩阵的物理含义与自旋结构：
- **无 SOC 情形（Non-SOC）**：不区分自旋（`spin=0`），矩阵维度为 $N_{\text{orb}} \times N_{\text{orb}}$。例如第 2 个原子的 $d$ 轨道行与第 $n$ 个原子的 $p$ 轨道列交叉处的元素，表示两者之间的跃迁/相互作用（复数，含实部与虚部）。
- **含 SOC 情形（SOC）**：必须区分自旋，整体成为 $2\times 2$ 自旋分块矩阵（维度 $2N_{\text{orb}} \times 2N_{\text{orb}}$）：左上块 $\uparrow\uparrow$、右上块 $\uparrow\downarrow$、左下块 $\downarrow\uparrow$、右下块 $\downarrow\downarrow$，每个自旋块内部仍按“原子 → 轨道”排布。

### 原理深入

由于基函数非正交，Kohn–Sham 方程在倒空间表现为一个**广义本征值问题（Generalized Eigenvalue Problem）**：

$$
H(\mathbf{k})\,\mathbf{c}_{n\mathbf{k}} = E_{n\mathbf{k}}\,S(\mathbf{k})\,\mathbf{c}_{n\mathbf{k}},
$$

其中 $S(\mathbf{k})$ 是正定厄米矩阵。这与正交紧束缚模型中的标准本征值问题 $H(\mathbf{k})\mathbf{c} = E\mathbf{c}$ 有本质区别。在代码实现中（见 [05_算例与代码导读.md](05_算例与代码导读.md)），无 SOC 时 `EXAMINATION.f90` 调用 LAPACK 的广义厄米本征值求解器 `ZHEGV`（而非标准求解器 `ZHEEV`）。

〔补充〕若要在后续量子输运（NEGF）中直接使用非正交基的 $H$ 和 $S$，推迟格林函数必须写作 $G^R(E) = [(E + i\eta)S - H - \Sigma_L - \Sigma_R]^{-1}$，这比正交基更复杂，也是后面需要 Wannier 化的原因之一。

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 5–7 页](../Lecture_Forty_Five.pdf#page=5)。
- **勘误**：第 5 页“a atomic-basis”应为“an atomic-basis”；第 6 页“None Spin Orbit Coupling”应为“Non-Spin-Orbit Coupling”（见 [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md)）。

## 3. `HS.out` 文件结构与 Bloch 哈密顿量重构〔pp. 8–11〕

### 课件截图

![Lecture Forty-Five 第8页：OpenMX 提取文件 HS.out 格式解析](课件截图/Lecture_Forty_Five/page-08.png)

![Lecture Forty-Five 第9页：由实空间跃迁重构 k 空间 Kohn-Sham 哈密顿量](课件截图/Lecture_Forty_Five/page-09.png)

![Lecture Forty-Five 第10页：无 SOC 本征 SiC 能带对比](课件截图/Lecture_Forty_Five/page-10.png)

![Lecture Forty-Five 第11页：含 SOC Bi 掺杂 SiC 能带对比](课件截图/Lecture_Forty_Five/page-11.png)

### 中文解释

第 8 页展示的是 OpenMX 工具 `analysis_example` 从 `.scfout` 读取并输出的 `HS.out` 文本文件：
- 头部为系统基本信息及支持的分析功能（`jx`、`polB`、`kSpin`、`Z2FH`、`calB`）；
- `atomnum=8` 给出原胞总原子数；
- 下一行 `13 13 13 13 13 13 13 13` 给出每个原子的轨道数（本征 SiC 中 C 和 Si 均采用 `s2p2d1` 基组，即 $2\times 1 + 2\times 3 + 1\times 5 = 13$ 轨道）；
- 再下一行 `122 122 122 122 146 146 146 146` 给出每个原子在截断半径内相互作用的近邻原子数（包含自身）；
- 接着是 `Real Term (Hks) in Kohn-Sham Hamiltonian`、`spin=0`、以及每个近邻块的头行 `global and local index=... l, m, n=...`，其中 $(l, m, n)$ 即晶胞索引 $(r_1, r_2, r_3)$，下方紧跟一个 $13\times 13$ 的实空间跃迁矩阵块。

第 9 页说明如何将实空间块组装成特定 $\mathbf{k}$ 点的 $H(\mathbf{k})$：对每个晶胞位移 $\mathbf{R} = r_1\mathbf{a}_1 + r_2\mathbf{a}_2 + r_3\mathbf{a}_3$，将其对应的实空间矩阵块乘以 Bloch 相位因子后累加到对应原子-轨道子块中。

第 10–11 页展示了两个验证算例：
- **本征 SiC（无 SOC）**：提取后求解能带（红线）与 OpenMX 直接输出的能带（黑线）完全重合；
- **Bi 替代一个 Si 原子的 SiC（含 SOC）**：由于重元素 Bi 引入强自旋轨道耦合，能带发生明显劈裂，提取后组装 $2\times 2$ 自旋分块矩阵求解的能带同样与 OpenMX 原生结果完全一致。

### 原理深入

> [!IMPORTANT]
> **第 9 页核心公式存在明显笔误**：课件将指数上的相位因子写成叉乘 $(i \times \vec{k} \times \vec{R})$ 并给出了三阶行列式。**正确公式必须是点乘（内积）**：
> $$H_{\mu\nu}(\mathbf{k}) = \sum_{\mathbf{R}} H_{\mu\nu}(\mathbf{R})\,e^{i\,\mathbf{k}\cdot\mathbf{R}} = \sum_{\mathbf{R}} H_{\mu\nu}(\mathbf{R})\,\exp\!\big[i(k_x R_x + k_y R_y + k_z R_z)\big],$$
> 其中 $\mathbf{R} = r_1\mathbf{a}_1 + r_2\mathbf{a}_2 + r_3\mathbf{a}_3$。相位必须是标量才能作为 $\exp(\cdot)$ 的指数；对应的 `EXAMINATION.f90` 第 273 行实际写的是 `EXP(di*(ka(ki,1)*tr1(1)+ka(ki,2)*tr1(2)+ka(ki,3)*tr1(3)))`，即正确的内积。详见 [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md)。

〔补充〕在非共线 SOC 算例（`Si_substituted_Bi`）中，`HS.out` 的 `spin=0, 1, 2, 3` 并非简单对应四个自旋块，而是 OpenMX 的自旋密度/哈密顿量分量约定：`spin=0` 为 $\text{Re}(H^{\uparrow\uparrow})$，`spin=1` 为 $\text{Re}(H^{\downarrow\downarrow})$，`spin=2` 与 `spin=3` 分别进入非对角块 $\uparrow\downarrow$ 的实部和虚部，再结合虚部段 `Imaginary Term (iHks)`（`spin=0, 1, 2`）共同拼出厄米矩阵（详见 [05_算例与代码导读.md](05_算例与代码导读.md)）。

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 8–11 页](../Lecture_Forty_Five.pdf#page=8)。
- **代码对照**：[`Pristine_SiC/Band_Structure/EXAMINATION.f90`](../Codes/Pristine_SiC/Band_Structure/EXAMINATION.f90)、[`Si_substituted_Bi/Band_Structure/EXAMINATION.f90`](../Codes/Si_substituted_Bi/Band_Structure/EXAMINATION.f90)。

## 4. 大体系瓶颈：为什么直接提取会导致内存与计算爆炸？〔pp. 12–13〕

### 课件截图

![Lecture Forty-Five 第12页：3×3×3 SiC 超胞的矩阵规模与内存估算](课件截图/Lecture_Forty_Five/page-12.png)

![Lecture Forty-Five 第13页：Wannier 化动机与标准 Wannier 函数定义](课件截图/Lecture_Forty_Five/page-13.png)

### 中文解释

第 12 页用一个具体例子说明直接提取 DFT 哈密顿量的局限：考虑一个 $3\times 3\times 3$ 的 SiC 超胞（原胞含 4 个 C 和 4 个 Si），共 $108$ 个 C 和 $108$ 个 Si。采用 `s2p2d1` 基组时，每个原子有 $2\times 1 + 2\times 3 + 1\times 5 = 13$ 个轨道，因此超胞总轨道数为 $(108+108)\times 13 = 2808$，哈密顿量是一个 $2808\times 2808$ 的复数矩阵。在 200 个 $k$ 点上计算能带时，内存占用巨大、对角化极慢，极易触发“out of RAM”。

第 13 页引出解决思路：**在关心的特定能量窗口（如费米能级附近）内，构造维度更小、物理等价的有效紧束缚哈密顿量**。最大局域化 Wannier 函数（Maximally Localized Wannier Function, MLWF）正是为此而生：它将 DFT 得到的非局域 Bloch 波函数 $|\Psi_{n\mathbf{k}}\rangle$ 变换为一组在实空间呈**指数局域化**的正交基 $|R_n\rangle$（即 $|\mathbf{R}n\rangle$）：

$$
|\mathbf{R}n\rangle = \frac{V}{(2\pi)^3}\int_{\text{BZ}} d\mathbf{k}\, e^{-i\mathbf{k}\cdot\mathbf{R}}|\Psi_{n\mathbf{k}}\rangle.
$$

### 原理深入

> [!WARNING]
> **第 12 页内存计算少算了复数的虚部因子 2**：课件写 $2808\times 2808\times 8 = 63,078,912\text{ Bytes}\approx 60.15\text{ MB}$（200 个 $k$ 点约 $11.75\text{ GB}$）。但双精度复数（`COMPLEX(KIND=dp)`）由实部和虚部两个 8 字节浮点数组成，**每个矩阵元占 16 Bytes**。因此单个 $k$ 点的 $H(\mathbf{k})$ 实际占 $2808^2\times 16 \approx 120.31\text{ MB}$，200 个 $k$ 点若同时存储则达 $23.50\text{ GB}$；若再计入非正交基所需的重叠矩阵 $S(\mathbf{k})$，总内存将翻倍至约 $47\text{ GB}$。

〔补充〕矩阵对角化（`ZHEEV`/`ZHEGV`）的计算复杂度为 $\mathcal{O}(N^3)$。将维度从 $N=2808$ 降维到例如每个原子仅保留 4 个 $sp^3$ 轨道（$N=864$，或针对缺陷态仅选几十个 Wannier 轨道），矩阵尺寸缩小约 $3.25$ 倍时，单次对角化耗时可缩减至原来的 $(1/3.25)^3 \approx 1/34$；若结合 NEGF 的层间迭代，矩阵缩减带来的加速比更为可观。

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 12–13 页](../Lecture_Forty_Five.pdf#page=12)。
- **勘误**：[04 第 2 节](04_讲义勘误与易错点.md)。

## 5. MLWF 数学框架：规范变换、展宽泛函与实空间 TB 矩阵〔pp. 14–17〕

### 课件截图

![Lecture Forty-Five 第14页：规范自由度与 U(N) 酉变换](课件截图/Lecture_Forty_Five/page-14.png)

![Lecture Forty-Five 第15页：展宽泛函 Ω 与规范不变项 Ω_I](课件截图/Lecture_Forty_Five/page-15.png)

![Lecture Forty-Five 第16页：规范相关项 Ω_D 与倒空间重叠矩阵 M](课件截图/Lecture_Forty_Five/page-16.png)

![Lecture Forty-Five 第17页：投影至实空间 TB 哈密顿量并对接 NEGF](课件截图/Lecture_Forty_Five/page-17.png)

### 中文解释

第 14–17 页完整梳理了 Marzari–Vanderbilt 最大局域化 Wannier 函数（MLWF）的数学步骤：
1. **消除规范任意性（p. 14）**：Bloch 态存在任意相位自由度 $|\Psi_{n\mathbf{k}}\rangle \to e^{i\theta(\mathbf{k})}|\Psi_{n\mathbf{k}}\rangle$，随意选相位会导致实空间 Wannier 函数拖着幂律衰减的长尾（非局域）。为此在 $N$ 条能带组成的子空间内引入随 $\mathbf{k}$ 变化的 $U(N)$ 酉矩阵 $U_{mn}^{(\mathbf{k})}$ 对能带进行混合：
   $$|\mathbf{R}n\rangle = \frac{V}{(2\pi)^3}\int_{\text{BZ}} d\mathbf{k}\,e^{-i\mathbf{k}\cdot\mathbf{R}}\sum_{m=1}^{N} U_{mn}^{(\mathbf{k})}|\Psi_{m\mathbf{k}}\rangle.$$
2. **局域化判据——空间展宽泛函 $\Omega$（pp. 15–16）**：定义为各 Wannier 函数位置算符的二阶中心矩之和：
   $$\Omega = \sum_{n=1}^{N}\left[\langle \mathbf{0}n|r^2|\mathbf{0}n\rangle - |\langle \mathbf{0}n|\mathbf{r}|\mathbf{0}n\rangle|^2\right] = \Omega_I + \Omega_D.$$
   - $\Omega_I$（规范不变展宽）：只取决于所选的 Bloch 子空间，在任意酉变换 $U^{(\mathbf{k})}$ 下保持不变；
   - $\Omega_D$（规范相关展宽）：度量不同 Wannier 态之间的空间非对角重叠。MLWF 的核心就是通过变分/梯度下降法调节 $U^{(\mathbf{k})}$ 使 $\Omega_D$ 极小化。
3. **倒空间数值实现（p. 16）**：周期性边界条件下位置算符 $\mathbf{r}$ 不便直接求矩阵元，数值上通过计算相邻 $\mathbf{k}$ 点（相差 $\mathbf{b}$）的周期部分重叠矩阵 $M_{mn}^{(\mathbf{k},\mathbf{b})} = \langle u_{m\mathbf{k}}|u_{n,\mathbf{k}+\mathbf{b}}\rangle$ 来离散化计算 Wannier 中心 $\mathbf{r}_n$ 与展宽 $\Omega$。
4. **实空间 TB 哈密顿量与 NEGF 对接（p. 17）**：优化得到 $U^{(\mathbf{k})}$ 后，将单粒子哈密顿量投影到 Wannier 基下：
   $$H_{mn}(\mathbf{R}) = \langle \mathbf{0}m|\hat{H}|\mathbf{R}n\rangle = \frac{1}{N_k}\sum_{\mathbf{k}} e^{-i\mathbf{k}\cdot\mathbf{R}}\left(U^{(\mathbf{k})\dagger}H(\mathbf{k})U^{(\mathbf{k})}\right)_{mn}.$$
   由于基组呈指数局域化，$H_{mn}(\mathbf{R})$ 随 $|\mathbf{R}|$ 迅速衰减至零，仅需保留少数近邻即可构造高精度紧束缚矩阵，直接提取 $(H_{00}, H_{01})$ 输入 Sancho–Rubio 表面格林函数与 NEGF 输运程序。

### 原理深入

〔补充〕关于 **$\Omega_I$ 与 $\Omega_D$ 的分解**，在原胞求和记号下：
- $\Omega_I = \sum_{n=1}^N \left[\langle \mathbf{0}n|r^2|\mathbf{0}n\rangle - \sum_{\mathbf{R},m}|\langle \mathbf{R}m|\mathbf{r}|\mathbf{0}n\rangle|^2\right]$ 实际上等于投影算符 $\hat{P} = \sum_{n\mathbf{k}}|\Psi_{n\mathbf{k}}\rangle\langle\Psi_{n\mathbf{k}}|$ 在实空间的局域化度量 $\mathrm{Tr}_c[\hat{P} r_\alpha (1-\hat{P}) r_\alpha]$，它刻画了所选能带子空间本身的“量子度量（quantum metric）”下界——若能带与其它能带拓扑纠缠或存在狄拉克锥/强杂化，单靠 $U^{(\mathbf{k})}$ 无法减小 $\Omega_I$，必须先通过能量窗进行**退纠缠（disentanglement）**。
- $\Omega_D = \sum_{n=1}^N \sum_{(\mathbf{R},m)\neq(\mathbf{0},n)} |\langle \mathbf{R}m|\mathbf{r}|\mathbf{0}n\rangle|^2$ 则是纯非对角项，最小化 $\Omega_D$ 等价于让 Wannier 中心尽量集中、不同 Wannier 态之间的位置算符矩阵元尽量对角化。

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 14–17 页](../Lecture_Forty_Five.pdf#page=14)。
- **原始文献**：[MV97](README.md#ref-supp)、[SMV01](README.md#ref-supp)。

## 6. OpenMX CWF 输出格式与 SiC Wannier 化验证〔pp. 18–19〕

### 课件截图

![Lecture Forty-Five 第18页：<Seedname>.CWF.Dis_vs_H 文件格式](课件截图/Lecture_Forty_Five/page-18.png)

![Lecture Forty-Five 第19页：本征 SiC 的 Wannier 化能带对比](课件截图/Lecture_Forty_Five/page-19.png)

### 中文解释

第 18 页展示了 OpenMX 4.0 内置的最近邻 Wannier 函数（Closest Wannier Function, CWF）方法生成的实空间哈密顿量文件 `<Seedname>.CWF.Dis_vs_H`。文件每一行包含 10 列：
- `spin`：自旋索引（无 SOC 时为 `0`）；
- `GA, GB`：原子索引（1 到 8）；
- `l1, l2, l3`：晶胞位移索引 $(r_1, r_2, r_3)$，用于计算 $\mathbf{R} = r_1\mathbf{a}_1 + r_2\mathbf{a}_2 + r_3\mathbf{a}_3$；
- `i, j`：每个原子上的 Wannier 轨道索引（在本例中每原子选 4 个引导轨道，索引为 `0, 1, 2, 3`）；
- `distance (Ang.)`：两轨道中心之间的实空间距离（Å）；
- `Hopping integral (eV)`：实空间跃迁积分（单位 eV）。

第 19 页对比了本征 SiC 的 OpenMX 原生能带（左）、Wannier 化重现能带（中）以及两者叠加（右）。可以看到，仅用 $32\times 32$ 的 CWF 矩阵（原本为 $104\times 104$），在所选能量窗内便高度吻合地重现了低能价带与导带底附近的所有色散特征。

### 原理深入

> [!CAUTION]
> **第 18–19 页需注意两处关键细节**：
> 1. **第 18 页**再次将 Bloch 相位因子写成了叉乘 $(i \times \vec{k} \times \vec{R})$，实际在 `CWFEXTRACTION.f90` 第 132–133 行中使用的是正确的**点乘** `kpoint(1,i)*cwfdat2(3,j) + kpoint(2,i)*cwfdat2(4,j) + kpoint(3,i)*cwfdat2(5,j)`。
> 2. **第 19 页**三张图的纵轴标签写的是 `E (eV)`，范围 `-0.8` 到 `0.8`，但本征 SiC 的真实能隙约 1.4 eV（见第 10 页，导带底约 $+0.7$ eV，价带顶约 $-0.7$ eV）。核对 `Codes/Wannierization/CWFEXTRACTION.f90` 第 146 行与 `comparison/openmx_structure.dat` 可知，程序把 eV 除以了 `27.211386246`，因此**第 19 页纵轴实际绘制的数值单位是 Hartree（a.u.）**，而非 eV！详见 [04_讲义勘误与易错点.md](04_讲义勘误与易错点.md) 与 [05_算例与代码导读.md](05_算例与代码导读.md)。

### Ref

- **原课件**：[Lecture Forty-Five，PDF 第 18–19 页](../Lecture_Forty_Five.pdf#page=18)。
- **代码对照**：[`Wannierization/CWFEXTRACTION.f90`](../Codes/Wannierization/CWFEXTRACTION.f90)、[`Wannierization/SiC.dat`](../Codes/Wannierization/SiC.dat)。
