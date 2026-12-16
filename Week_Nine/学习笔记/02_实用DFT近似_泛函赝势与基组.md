# 02 · 实用 DFT 近似：交换关联泛函、赝势与基组

来源：[Lecture_Thirty_Four.pdf](../Lecture_Thirty_Four.pdf)，22 页。

[返回目录](README.md)

## 1. 实用 DFT 的三大工程妥协与局域密度近似（LDA）〔pp. 2–6〕

### 课件截图

![Lecture Thirty_Four 第2页：本讲三部分提纲](课件截图/Lecture_Thirty_Four/page-02.png)

![Lecture Thirty_Four 第3页：从精确 KS 方程到三大数值近似支柱](课件截图/Lecture_Thirty_Four/page-03.png)

![Lecture Thirty_Four 第4页：局域密度近似（LDA）的体素映射图像](课件截图/Lecture_Thirty_Four/page-04.png)

![Lecture Thirty_Four 第5页：Dirac 交换泛函与 ρ^(4/3) 标度](课件截图/Lecture_Thirty_Four/page-05.png)

![Lecture Thirty_Four 第6页：LDA 的系统性偏差（晶格过紧、体模量偏大）](课件截图/Lecture_Thirty_Four/page-06.png)

### 中文解释

要把连续的 Kohn–Sham 方程搬上计算机，必须做三项工程妥协：
1. **交换关联泛函近似**（$E_{xc}[\rho]$）；
2. **芯电子过滤**（赝势，Pseudopotentials）；
3. **连续算符离散化**（基组，Basis Sets）。

最基础的泛函近似是**局域密度近似（LDA）**：把真实材料中非均匀的电子云切成无数个极小体素，假设每个体素 $d\mathbf{r}$ 处的交换关联能密度，就等于密度同样为 $\rho(\mathbf{r})$ 的**均匀电子气（HEG）**的值：

$$
E_{xc}^{\text{LDA}}[\rho] = \int \rho(\mathbf{r})\,\varepsilon_{xc}^{\text{HEG}}\big(\rho(\mathbf{r})\big)\,d\mathbf{r}
= \int \rho(\mathbf{r})\Big[\varepsilon_x^{\text{HEG}}(\rho) + \varepsilon_c^{\text{HEG}}(\rho)\Big]\,d\mathbf{r}.
$$

其中均匀电子气的交换能密度有精确解析式（**Dirac 交换泛函**）：

$$
\varepsilon_x^{\text{HEG}}(\rho) = -\frac{3e^2}{4\pi}\big[3\pi^2\rho(\mathbf{r})\big]^{1/3}
\implies E_x^{\text{LDA}}[\rho] = -C_x \int \rho(\mathbf{r})^{4/3}\,d\mathbf{r}.
$$

关联能密度 $\varepsilon_c^{\text{HEG}}(\rho)$ 没有简单解析式，通常由 Ceperley–Alder 量子蒙特卡洛（QMC）数值结果参数化拟合（如 PZ81、VWN）。

LDA 在计算固体时表现出非常规律的系统偏差（“过结合”倾向）：
- **低估晶格常数**：$\Delta a_0 = a_0^{\text{LDA}} - a_0^{\text{exp}} < 0$（通常偏小 $1\%\sim 3\%$）；
- **高估体弹性模量**：$\Delta B_0 = B_0^{\text{LDA}} - B_0^{\text{exp}} > 0$（晶体偏“硬”）；
- **系统低估半导体和绝缘体带隙**（原因将在第 35 讲深入剖析）。

### 原理深入

- **〔补充〕为什么 LDA 对非均匀体系居然还不错**：虽然真实晶体和分子的密度并不均匀，但 LDA 精确满足**交换关联空穴的求和规则**（空穴总积分电荷为 $-1$）以及球平均空穴的约束；误差主要来自对非球对称部分和长程梯度的忽略。
- **〔补充〕第 5 页单位制提示**：$\varepsilon_x^{\text{HEG}} = -\frac{3}{4\pi}(3\pi^2\rho)^{1/3}$（原子单位）或带高斯/静电常数因子 $e^2$；积分后 $C_x = \frac{3}{4}(3/\pi)^{1/3} \approx 0.7386$（原子单位）。

### Ref

- **原课件**：[Lecture_Thirty_Four，PDF 第 2–6 页](../Lecture_Thirty_Four.pdf#page=2)。

---

## 2. 广义梯度近似（GGA）、PBE 与 Jacob 天梯〔pp. 7–10〕

### 课件截图

![Lecture Thirty_Four 第7页：广义梯度近似（GGA）引入密度梯度](课件截图/Lecture_Thirty_Four/page-07.png)

![Lecture Thirty_Four 第8页：无量纲约化密度梯度 s(r)](课件截图/Lecture_Thirty_Four/page-08.png)

![Lecture Thirty_Four 第9页：非经验参数化的 PBE 增强因子](课件截图/Lecture_Thirty_Four/page-09.png)

![Lecture Thirty_Four 第10页：密度泛函设计的 Jacob 天梯](课件截图/Lecture_Thirty_Four/page-10.png)

### 中文解释

真实化学键与表面区域的电子密度变化剧烈，只看局域密度 $\rho(\mathbf{r})$ 不够，于是自然引入密度的一阶空间梯度 $\nabla\rho(\mathbf{r})$，即**广义梯度近似（GGA）**：

$$
E_{xc}^{\text{GGA}}[\rho] = \int \rho(\mathbf{r})\,\varepsilon_x^{\text{HEG}}(\rho)\,F_{xc}\big(\rho(\mathbf{r}), \nabla\rho(\mathbf{r})\big)\,d\mathbf{r}.
$$

为了使梯度效应与密度标度无关，定义**无量纲约化密度梯度** $s(\mathbf{r})$（用局部 Fermi 波矢 $k_F = (3\pi^2\rho)^{1/3}$ 归一化）：

$$
s(\mathbf{r}) = \frac{|\nabla\rho(\mathbf{r})|}{2 k_F(\mathbf{r})\,\rho(\mathbf{r})} = \frac{|\nabla\rho(\mathbf{r})|}{2(3\pi^2)^{1/3}\,\rho(\mathbf{r})^{4/3}}.
$$

体相均匀区域 $s$ 较小，而原子芯区外侧、化学键边缘与表面真空区 $s$ 较大。

材料模拟中最常用的 **PBE（Perdew–Burke–Ernzerhof）泛函** 不依赖实验数据拟合，而是通过精确物理极限条件确定增强因子参数：

$$
F_x^{\text{PBE}}(s) = 1 + \kappa - \frac{\kappa}{1 + \mu s^2 / \kappa}.
$$

Perdew 进一步把泛函按所依赖的物理量从低到高排成 **Jacob 天梯（Jacob's Ladder）**：
1. **LDA**：只用 $\rho$；
2. **GGA**：$\rho, \nabla\rho$；
3. **Meta-GGA**：加入动能密度 $\tau(\mathbf{r}) = \frac{\hbar^2}{2m_e}\sum_{i=1}^{\text{occ}} |\nabla\Psi_i(\mathbf{r})|^2$（或 $\nabla^2\rho$）；
4. **Hybrid（杂化泛函）**：混入一定比例的精确非局域 Hartree–Fock 交换；
5. **RPA / 双杂化等**：进一步引入未占据虚拟轨道。

### 原理深入

- **〔补充〕PBE 为什么叫“非经验”**：$\mu \approx 0.21951$ 由恢复均匀电子气线性响应保证，$\kappa = 0.804$ 由 Lieb–Oxford 下界保证，没有拟合分子或晶体的实验结合能。
- **〔补充〕GGA 相对于 LDA 的改善**：GGA 显著修正了结合能和吸附能（LDA 过结合太严重），但往往会稍微**高估**晶格常数（$1\%\sim 2\%$），即“过软”；且标准 GGA 依然无法解决带隙低估和范德华色散缺失。

### Ref

- **原课件**：[Lecture_Thirty_Four，PDF 第 7–10 页](../Lecture_Thirty_Four.pdf#page=7)。

---

## 3. 赝势（Pseudopotentials）：为什么要过滤芯电子？〔pp. 11–14〕

### 课件截图

![Lecture Thirty_Four 第11页：芯电子正交性导致的近核剧烈振荡](课件截图/Lecture_Thirty_Four/page-11.png)

![Lecture Thirty_Four 第12页：冻结芯与赝势思想](课件截图/Lecture_Thirty_Four/page-12.png)

![Lecture Thirty_Four 第13页：模守恒赝势（NCPP）的积分约束](课件截图/Lecture_Thirty_Four/page-13.png)

![Lecture Thirty_Four 第14页：超软赝势（USPP）与增广电荷](课件截图/Lecture_Thirty_Four/page-14.png)

### 中文解释

决定化学成键、能带和输运性质的几乎全是外层**价电子**；内层**芯电子**紧紧束缚在原子核周围，在固体环境中几乎不变（**冻结芯近似**）。但直接把芯电子留下来会带来灾难性的数值代价：
由于价电子波函数必须与所有芯电子波函数**正交**（$\langle \Psi_{\text{valence}} | \Psi_{\text{core}} \rangle = 0$），价电子波函数在靠近原子核的区域会出现大量剧烈的径向节点振荡。要用平面波或网格描述这些高频振荡，需要极高的截断能或极密的网格。

**赝势（PP）** 的核心思想是：在截断半径 $r_c$ 以内，用光滑无节点的**赝波函数** $\phi_i^{\text{PP}}(\mathbf{r})$ 和光滑的**赝势** $V_{\text{PP}}(\mathbf{r})$ 替代真实的强库仑势与核内振荡；而在 $r > r_c$ 的成键区域，要求赝波函数与真实全电子波函数**完全重合**（散射性质一致）：

$$
\hat{H}_{\text{PP}}\phi_i^{\text{PP}}(\mathbf{r}) = \epsilon_i \phi_i^{\text{PP}}(\mathbf{r}), \qquad \phi_i^{\text{PP}}(\mathbf{r}) = \Psi_i(\mathbf{r}) \quad (r > r_c).
$$

课程对比了两类经典赝势：
1. **模守恒赝势（NCPP）**：要求 $r_c$ 内的总积分电荷与全电子一致：
   $$
   \int_0^{r_c} |\phi_l^{\text{PP}}(r)|^2 r^2 dr = \int_0^{r_c} |\Psi_l(r)|^2 r^2 dr.
   $$
   这保证了良好的**可迁移性（transferability）**，但对 $2p$（如 O, C）和 $3d$ 过渡金属仍需较高截断能。
2. **超软赝势（USPP, Vanderbilt）**：放宽模守恒约束（允许 $\int_0^{r_c} |\phi_l^{\text{USPP}}|^2 r^2 dr < \int_0^{r_c} |\Psi_l|^2 r^2 dr$），让波函数更加光滑、大幅降低截断能；代价是电子密度公式必须补上一项局域**增广电荷（augmentation charge）**：
   $$
   \rho(\mathbf{r}) = \sum_i |\phi_i(\mathbf{r})|^2 + \sum_{i,j} Q_{ij}(\mathbf{r})\,\langle \phi_i | \hat{\beta}_j \rangle \cdots
   $$
   同时本征方程变为广义本征值问题（带非单位重叠矩阵 $S$）。

### 原理深入

- **〔补充〕为什么模守恒保证可迁移性**：对数导数 $\frac{d}{d\varepsilon}\left[\frac{r\phi'}{\phi}\right]_{r_c}$ 正比于球内积分电荷；因此模守恒等价于当化学环境改变、能级 $\varepsilon$ 发生微移时，赝势在 $r_c$ 处的散射相移随能量的变化率与全电子原子完全一致。
- **〔补充〕PAW（投影缀加波）**：现代平面波代码（如 VASP）最常用的是 Blöchl 提出的 PAW 方法，可视为 USPP 与全电子线性缀加波的结合，既保持低截断能又可重构全电子近核波函数。

### Ref

- **原课件**：[Lecture_Thirty_Four，PDF 第 11–14 页](../Lecture_Thirty_Four.pdf#page=11)。

---

## 4. 基组离散化：平面波（PW）与局域原子轨道（PAO）及 NEGF 接口〔pp. 15–21〕

### 课件截图

![Lecture Thirty_Four 第15页：用基组展开把微分方程化为矩阵代数](课件截图/Lecture_Thirty_Four/page-15.png)

![Lecture Thirty_Four 第16页：空间截断半径与 O(N) 稀疏矩阵机制](课件截图/Lecture_Thirty_Four/page-16.png)

![Lecture Thirty_Four 第17页：解码 OpenMX 基组记号 C6.0-s2p2d1](课件截图/Lecture_Thirty_Four/page-17.png)

![Lecture Thirty_Four 第18页：平面波（PW）与赝原子轨道（PAO）对比](课件截图/Lecture_Thirty_Four/page-18.png)

![Lecture Thirty_Four 第19页：为什么局域基组对 NEGF 量子输运至关重要](课件截图/Lecture_Thirty_Four/page-19.png)

![Lecture Thirty_Four 第20页：能量截断与基组大小的交叉收敛](课件截图/Lecture_Thirty_Four/page-20.png)

![Lecture Thirty_Four 第21页：实用第一性原理参数选择流程](课件截图/Lecture_Thirty_Four/page-21.png)

*注：第 15 页公式左侧多出了 $\rho(\mathbf{r})$；第 17 页图注把 `s2p2d1` 标为“2 s orbital electrons / 1 d orbital electron”，实际含义是**径向基函数重数（Zeta）**而非电子数（见 [07 勘误](07_讲义勘误与易错点.md)）。*

### 中文解释

将单粒子波函数按一组完备或准完备基函数 $\{\chi_\mu(\mathbf{r})\}$ 线性展开：

$$
\Psi_i(\mathbf{r}) = \sum_{\mu=1}^M c_{i\mu}\chi_\mu(\mathbf{r})
\implies \sum_{\mu}\big(H_{\nu\mu} - \varepsilon_i S_{\nu\mu}\big) c_{i\mu} = 0,
$$

其中 $H_{\nu\mu} = \langle \chi_\nu | \hat{H}_{\text{KS}} | \chi_\mu \rangle$、$S_{\nu\mu} = \langle \chi_\nu | \chi_\mu \rangle$，连续微分方程就此转化为线性代数中的广义本征值问题。

实际计算主要有两大基组流派：

| 对比维度 | 平面波（Plane Waves, PW） | 赝原子轨道（PAO，如 OpenMX） |
|---|---|---|
| 空间延展性 | 非局域，铺满整个周期性超胞（包括真空层） | 局域，在截断半径 $R_{\text{cut}}$ 外严格为零 |
| 收敛方式 | 单一参数 $E_{\text{cut}}$，单调系统收敛 | 多参数：需同时优化 Zeta 重数、极化轨道与截断半径 |
| 基组规模 | 极庞大（每原子 $10^4\sim 10^5$ 个平面波） | 极紧凑（每原子 $10^1\sim 10^2$ 个局域轨道） |
| 计算标度 | 标准为 $O(N^3)$（受 FFT 与稠密矩阵对角化限制） | 矩阵稀疏（原子间距 $> 2R_{\text{cut}}$ 时 $H_{\mu\nu}=0$），可实现 $O(N)$ 线性标度 |
| **NEGF 输运兼容性** | **不兼容开放边界**（强制周期性会把左右电极连在一起） | **天然兼容**：可按实空间坐标直接分块为左引线 $H_L$、中心区 $H_C$、右引线 $H_R$ |

**OpenMX 基组记号解码**：以 `C6.0-s2p2d1` 为例：
- `C`：碳元素；
- `6.0`：局域轨道截断半径 $R_{\text{cut}} = 6.0\ \text{Bohr}$；
- `s2p2d1`：每个角动量通道使用的**径向基函数个数**——2 个 $s$ 径向函数（Double-Zeta）、2 个 $p$ 径向函数（各含 $p_x, p_y, p_z$）、1 个 $d$ 极化径向函数（含 5 个 $d$ 轨道）。总轨道数为 $2\times 1 + 2\times 3 + 1\times 5 = 13$ 个/原子。

第 20 页还提醒了**交叉收敛（Cross-Convergence）**陷阱：即使使用 PAO 基组，实空间数值积分网格（对应能量截断 `scf.energycutoff`）与基组大小之间也会相互耦合，不能只调一个而忽略另一个。

### 原理深入

- **〔补充〕为什么平面波做不了直接分块 NEGF**：在 Week 7 我们看到，NEGF 要求把哈密顿量按实空间分区写为三对角块矩阵，且要求左引线与右引线之间没有直接跃迁（$H_{LR}=0$）。平面波基函数 $\frac{1}{\sqrt{\Omega}}e^{i\mathbf{G}\cdot\mathbf{r}}$ 遍布整个超胞，无法局域化到某几个原子层，也无法在半无限开放边界下直接写自能 $\Sigma_{L,R}$。因此做 DFT+NEGF 输运（如 OpenMX, TranSIESTA, QuantumATK）几乎统一采用局域原子轨道基组（或将平面波投影到局域 Wannier 函数）。

### Ref

- **原课件**：[Lecture_Thirty_Four，PDF 第 15–21 页](../Lecture_Thirty_Four.pdf#page=15)。
- **勘误**：[07 第 2 节](07_讲义勘误与易错点.md)。
