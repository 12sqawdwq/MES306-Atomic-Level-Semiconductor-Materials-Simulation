# 03 · 自洽场（SCF）收敛、混合算法与泛函失效

来源：[Lecture_Thirty_Five.pdf](../Lecture_Thirty_Five.pdf)，28 页。

[返回目录](README.md)

## 1. 双循环 SCF 架构与电荷振荡（Charge Sloshing）〔pp. 2–6〕

### 课件截图

![Lecture Thirty_Five 第2页：本讲三部分提纲](课件截图/Lecture_Thirty_Five/page-02.png)

![Lecture Thirty_Five 第3页：内层电子自洽与外层结构弛豫双循环](课件截图/Lecture_Thirty_Five/page-03.png)

![Lecture Thirty_Five 第4页：内循环由试探密度构造有效势](课件截图/Lecture_Thirty_Five/page-04.png)

![Lecture Thirty_Five 第5页：对角化 KS 方程并按占据数重构输出密度](课件截图/Lecture_Thirty_Five/page-05.png)

![Lecture Thirty_Five 第6页：直接迭代不稳定性与电荷晃荡（Charge Sloshing）](课件截图/Lecture_Thirty_Five/page-06.png)

### 中文解释

真实材料模拟代码按照**两层嵌套循环**运行：
1. **内循环（电子自洽循环 SCF）**：在固定的原子核坐标 $\mathbf{R}_m$ 下，反复迭代电子密度 $\rho^{(n+1)} \leftarrow \mathcal{F}[V_{\text{eff}}[\rho^{(n)}]]$ 直到自洽：
   - 由输入密度 $\rho_{\text{in}}^{(n)}$ 计算 Hartree 势与 $V_{xc}$，组装 $V_{\text{eff}}[\rho_{\text{in}}^{(n)}]$；
   - 对角化 $H_{\text{KS}}\Psi_i = \varepsilon_i\Psi_i$，按 Fermi–Dirac 占据数 $f_i$ 重构输出密度 $\rho_{\text{out}}(\mathbf{r}) = \sum_i f_i |\Psi_i(\mathbf{r})|^2$。
2. **外循环（几何结构弛豫）**：内循环收敛后，计算原子核所受的 Hellmann–Feynman 力 $\mathbf{F}_I$，更新原子位置 $\mathbf{R}_{m+1} \leftarrow \mathbf{R}_m + \Delta\mathbf{R}$，然后重新进入内循环。

然而，如果天真地把上一步的输出密度直接作为下一步的输入密度（$\rho_{\text{in}}^{(n+1)} = \rho_{\text{out}}^{(n)}$），在金属、长超胞或极化率大的体系中往往会发生**数值发散**，称为**电荷晃荡（Charge Sloshing）**：

$$
\delta\rho^{(n+1)}(\mathbf{r}) \approx \int \chi(\mathbf{r},\mathbf{r}')\,\delta V_{\text{eff}}^{(n)}(\mathbf{r}')\,d\mathbf{r}',
\qquad \|\rho_{\text{out}}^{(n)} - \rho_{\text{in}}^{(n)}\|_\infty \to \infty.
$$

物理原因在于：微小的前端电荷微扰 $\delta\rho$ 通过长程 Hartree 库仑势（在倒空间中正比于 $4\pi e^2/q^2$，当 $q\to 0$ 长波极限时发散！）被剧烈放大，导致电荷在超胞两端来回剧烈振荡而无法收敛。

### 原理深入

- **〔补充〕长波发散的数学直觉**：在倒空间中，介电响应矩阵的特征值近似为 $1 - \frac{4\pi e^2}{q^2}\chi_0(q)$。对于大超胞（最小非零波矢 $q_{\min} = 2\pi/L$ 很小），$1/q^2 \propto L^2$ 变得极大，直接迭代映射的 Lipschitz 常数远大于 1，必然振荡发散。这也是为什么**超胞越长、金属态密度越高，SCF 越难收敛**。

### Ref

- **原课件**：[Lecture_Thirty_Five，PDF 第 2–6 页](../Lecture_Thirty_Five.pdf#page=2)。

---

## 2. 数学混合算法（Mixing Schemes）与外循环几何弛豫〔pp. 7–11, 24–25, 27〕

### 课件截图

![Lecture Thirty_Five 第7页：线性混合算法](课件截图/Lecture_Thirty_Five/page-07.png)

![Lecture Thirty_Five 第8页：拟牛顿多割线法与逆 Jacobian 矩阵](课件截图/Lecture_Thirty_Five/page-08.png)

![Lecture Thirty_Five 第9页：Broyden 混合的秩一更新公式](课件截图/Lecture_Thirty_Five/page-09.png)

![Lecture Thirty_Five 第10页：外循环 Hellmann-Feynman 力与 BFGS 弛豫](课件截图/Lecture_Thirty_Five/page-10.png)

![Lecture Thirty_Five 第24页：金属体系费米面不连续与热展宽（Smearing）](课件截图/Lecture_Thirty_Five/page-24.png)

![Lecture Thirty_Five 第25页：Pulay（DIIS）历史残差最小化](课件截图/Lecture_Thirty_Five/page-25.png)

![Lecture Thirty_Five 第27页：完整集成的 SCF 与结构优化全局收敛判据](课件截图/Lecture_Thirty_Five/page-27.png)

### 中文解释

为了压制电荷晃荡并加速收敛，实际计算中按“从简到繁”采用三类**密度混合（Mixing）**策略（定义残差 $R_n = \rho_{\text{out}}^{(n)} - \rho_{\text{in}}^{(n)}$）：

1. **线性混合（Linear Mixing）**：把新输出和旧输入按固定小步长 $\alpha \ll 1$ 混合：
   $$
   \rho_{\text{in}}^{(n+1)} = \alpha \rho_{\text{out}}^{(n)} + (1-\alpha)\rho_{\text{in}}^{(n)} = \rho_{\text{in}}^{(n)} + \alpha R_n.
   $$
   优点是实现简单；缺点是 $\alpha$ 必须很小才能稳住长波模式，导致整体收敛极慢。
2. **拟牛顿 / Broyden 混合**：把自洽 $R(\rho)=0$ 看作多维求根问题。若已知 Jacobian 矩阵 $J_{ij} = \partial R_i / \partial \rho_j$，牛顿步为 $\rho_{\text{in}}^{(n+1)} = \rho_{\text{in}}^{(n)} - J^{-1}R_n$。Broyden 方法利用历史步的密度差 $\Delta\rho_n$ 与残差差 $\Delta R_n$，通过**秩一更新（rank-one update）**动态逼近 $J^{-1}$：
   $$
   J_n^{-1} = J_{n-1}^{-1} + \frac{\big(\Delta\rho_n - J_{n-1}^{-1}\Delta R_n\big)\Delta R_n^\dagger}{\|\Delta R_n\|_2^2}.
   $$
3. **Pulay 混合（DIIS，迭代子空间直接求逆）**：取过去 $M$ 步的线性组合，在约束 $\sum_{k=1}^M c_k = 1$ 下最小化残差的范数：
   $$
   \min_{c_k} \left\|\sum_{k=1}^M c_k R_{n-M+k}\right\|^2 \implies \rho_{\text{in}}^{(n+1)} = \sum_{k=1}^M c_k \rho_{\text{in}}^{(n-M+k)} + \alpha \sum_{k=1}^M c_k R_{n-M+k}.
   $$

**金属体系的额外困难（第 24 页）**：金属在 Fermi 能级 $E_F$ 处占据数从 $1$ 跳变到 $0$，迭代中能级在 $E_F$ 附近微小上下浮动就会导致占据数剧烈跳变。解决办法是引入**展宽参数（Smearing $\sigma$）**（如 Fermi–Dirac 或 Methfessel–Paxton 展宽），把阶跃函数平滑化，并在总能中扣除对应的电子熵项 $E_{\text{entropy}} = -2k_B T \sum_i [f_i\ln f_i + (1-f_i)\ln(1-f_i)]$。

**外循环几何弛豫（第 10、27 页）**：内循环满足能量与密度双重收敛判据（$|E_{\text{tot}}^{(n)} - E_{\text{tot}}^{(n-1)}| < \delta$ 且 $\|\rho_{\text{out}}^{(n)} - \rho_{\text{in}}^{(n)}\|_2 < \delta_\rho$）后，计算 **Hellmann–Feynman 力**：

$$
\mathbf{F}_I = -\frac{\partial E_{\text{total}}}{\partial \mathbf{R}_I} = -\langle \Psi | \frac{\partial \hat{H}_{\text{KS}}}{\partial \mathbf{R}_I} | \Psi \rangle,
$$

再通过 **BFGS** 拟牛顿法（近似逆 Hessian 矩阵 $H_{\text{BFGS}}^{-1}$）更新坐标 $\mathbf{R}_I^{(m+1)} = \mathbf{R}_I^{(m)} + H_{\text{BFGS}}^{-1}\mathbf{F}_I^{(m)}$，直到所有原子最大受力 $\max_I \|\mathbf{F}_I^{(m)}\|_\infty < \delta_F$。

### 原理深入

- **〔补充〕Pulay 基组力（Pulay Force）警告**：严格来说，Hellmann–Feynman 定理只在基组不随核位置 $\mathbf{R}_I$ 移动时（如平面波基组）直接成立。对于随原子核一起移动的局域原子轨道（PAO / LCAO），求导 $\frac{\partial E}{\partial \mathbf{R}_I}$ 还必须额外加上基函数导数贡献的 **Pulay 力**，否则力与能量梯度不自洽。

### Ref

- **原课件**：[Lecture_Thirty_Five，PDF 第 7–11、24–25、27 页](../Lecture_Thirty_Five.pdf#page=7)。

---

## 3. 泛函的系统性失效 I：自相互作用误差与带隙低估〔pp. 12–18〕

### 课件截图

![Lecture Thirty_Five 第12页：自相互作用误差（SIE）与导数不连续性缺失](课件截图/Lecture_Thirty_Five/page-12.png)

![Lecture Thirty_Five 第13页：半导体的实验带隙与 KS 带隙之差](课件截图/Lecture_Thirty_Five/page-13.png)

![Lecture Thirty_Five 第14页：杂化泛函 PBE0](课件截图/Lecture_Thirty_Five/page-14.png)

![Lecture Thirty_Five 第16页：范围分离杂化泛函 HSE06](课件截图/Lecture_Thirty_Five/page-16.png)

![Lecture Thirty_Five 第18页：多体微扰理论 GW 近似](课件截图/Lecture_Thirty_Five/page-18.png)

*注：第 12 页顶部标题误标为 `II.`（应为 `III.`），且右侧示意图将 LDA/GGA 的 $E(q)$ 曲线画成了向上凸（concave），但标注文字写的是 `Convex (upward bowing)`（实际上真实 LDA/GGA 是向下凹/convex）；第 16 页 HSE06 公式右侧长程项误写为 $E_x^{\text{HF,LR}}(\omega)$，正确应为 $E_x^{\text{PBE,LR}}(\omega)$（见 [07 勘误](07_讲义勘误与易错点.md)）。*

### 中文解释

标准局域/半局域泛函（LDA/GGA）在计算半导体能带时，会系统性地将带隙**低估 $30\%\sim 50\%$**（例如把 Si 的 $1.12\ \text{eV}$ 算成 $\sim 0.6\ \text{eV}$，甚至把某些窄带隙半导体算成金属）。这源于两个紧密相关的理论缺陷：

1. **自相互作用误差（Self-Interaction Error, SIE）**：
   对于单电子体系（密度 $\rho_i$），经典 Hartree 排斥能与交换关联能之和应当精确为零；但 LDA/GGA 无法完全抵消单电子与自身的静电排斥：
   $$
   E_{\text{SIE}} = \frac{e^2}{2}\iint \frac{\rho_i(\mathbf{r})\rho_i(\mathbf{r}')}{|\mathbf{r}-\mathbf{r}'|}\,d\mathbf{r}d\mathbf{r}' + E_{xc}[\rho_i, 0] \neq 0.
   $$
   为了减小这种虚假的自排斥能，电子倾向于过度**离域（over-delocalization）**。
2. **导数不连续性缺失（Derivative Discontinuity $\Delta_{xc}$）**：
   在精确多体理论中，总能量 $E(N)$ 在整数电子数之间是分段线性的，在整数 $N$ 处斜率发生跳变（即导数不连续性 $\Delta_{xc}$）。因此实验基本带隙（电离能减电子亲和能 $I - A$）与 Kohn–Sham 本征值带隙之间相差一个 $\Delta_{xc}$：
   $$
   E_g^{\text{expt}} = I - A = \Delta_{\text{QP}} + \Delta_{xc}, \qquad E_g^{\text{DFT}} = \varepsilon_{\text{LUMO}}^{\text{KS}} - \varepsilon_{\text{HOMO}}^{\text{KS}}.
   $$
   LDA/GGA 的 $E(N)$ 曲线在整数之间光滑连续，完全丢失了 $\Delta_{xc}$。

**三种主流修正方案**：
1. **全局杂化泛函（如 PBE0）**：混入固定比例（$\alpha \approx 0.25$）的精确非局域 Hartree–Fock 交换（HF 无自相互作用，与 LDA/GGA 误差方向相反）：
   $$
   E_{xc}^{\text{PBE0}} = \alpha E_x^{\text{HF}} + (1-\alpha)E_x^{\text{PBE}} + E_c^{\text{PBE}}.
   $$
2. **范围分离杂化泛函（如 HSE06）**：利用误差函数将 $1/r$ 拆为短程（SR）和长程（LR）两部分：
   $$
   \frac{1}{r} = \frac{\text{erfc}(\omega r)}{r} + \frac{\text{erf}(\omega r)}{r}
   \implies E_{xc}^{\text{HSE}} = a E_x^{\text{HF,SR}}(\omega) + (1-a)E_x^{\text{PBE,SR}}(\omega) + E_x^{\text{PBE,LR}}(\omega) + E_c^{\text{PBE}}.
   $$
   只在短程混入昂贵的 HF 交换，长程保留纯 PBE（利用固体中的电子屏蔽效应），大幅降低了周期性固体计算量，同时给出了非常准确的半导体带隙。
3. **多体微扰理论（$GW$ 近似）**：抛弃静态局部 $V_{xc}$，改用单粒子格林函数 $G$ 与动态屏蔽库仑相互作用 $W$ 构造非局域、依赖能量的**自能算符 $\Sigma(\mathbf{r},\mathbf{r}';E)$**，直接求解准粒子能量 $E_i^{\text{QP}}$：
   $$
   \Sigma(\mathbf{r},\mathbf{r}';E) = \frac{i}{2\pi}\int e^{-i\omega\eta} G(\mathbf{r},\mathbf{r}';E-\omega) W(\mathbf{r},\mathbf{r}';\omega)\,d\omega,
   \qquad \big[\hat{T} + V_{\text{ext}} + V_H + \Sigma(E_i^{\text{QP}})\big]\Psi_i = E_i^{\text{QP}}\Psi_i.
   $$

### 原理深入

- **〔补充〕注意第 13 页记法**：严格地说，准粒子带隙 $\Delta_{\text{QP}} = E_g^{\text{expt}} = I - A$ 已经包含了 $\Delta_{xc}$，即 $\Delta_{\text{QP}} = E_g^{\text{KS}} + \Delta_{xc}$（见 [07 勘误](07_讲义勘误与易错点.md)）。
- **〔补充〕计算代价排序**：LDA/GGA $\ll$ HSE06（通常慢 $10\sim 100$ 倍）$<$ $GW$（通常再慢一个数量级以上）。因此器件级大体系常先用 PBE 做结构弛豫，再用 HSE06 或剪刀算符（scissor operator）修正带隙。

### Ref

- **原课件**：[Lecture_Thirty_Five，PDF 第 12–18 页](../Lecture_Thirty_Five.pdf#page=12)。
- **勘误**：[07 第 3 节](07_讲义勘误与易错点.md)。

---

## 4. 泛函的系统性失效 II：范德华色散缺失与低维屏蔽失效〔pp. 20–23, 26〕

### 课件截图

![Lecture Thirty_Five 第20页：LDA/GGA 缺失长程 R^(-6) 色散吸引](课件截图/Lecture_Thirty_Five/page-20.png)

![Lecture Thirty_Five 第22页：半经验色散修正 DFT-D3](课件截图/Lecture_Thirty_Five/page-22.png)

![Lecture Thirty_Five 第23页：非局域范德华密度泛函 vdW-DF](课件截图/Lecture_Thirty_Five/page-23.png)

![Lecture Thirty_Five 第26页：低维体系中的去屏蔽与介电坍缩](课件截图/Lecture_Thirty_Five/page-26.png)

### 中文解释

1. **范德华（van der Waals）色散力缺失**：
   层状材料（石墨烯、$\text{MoS}_2$ 等二维半导体）的层间结合、分子物理吸附依赖瞬时诱导偶极矩之间的长程动态关联，其吸引势随距离按幂律衰减：$E_{\text{attr}}(R) \propto -C_6 / R^6$。
   然而 LDA/GGA 只依赖局域密度 $\rho(\mathbf{r})$ 和梯度 $\nabla\rho(\mathbf{r})$。当两个片段电子云不再重叠时，它们的交换关联能呈**指数衰减**（$E_{xc}^{\text{LDA/GGA}} \propto e^{-\beta R}$），几乎完全感受不到层间吸引，导致算出的层间距严重偏大甚至不结合。
   两类主流补救方法：
   - **半经验对势修正（DFT-D3, Grimme）**：在总能量上直接叠加成对的 $R^{-6}, R^{-8}$ 吸引项，并乘以阻尼函数 $f_{\text{damp}}(R_{IJ})$ 防止在近距离共价键区重复计算：
     $$
     E_{\text{disp}}^{\text{D3}} = -\sum_{I<J}\sum_{n=6,8} s_n \frac{C_n^{IJ}}{R_{IJ}^n} f_{\text{damp}}(R_{IJ}).
     $$
   - **真正非局域色散泛函（vdW-DF）**：完全从电子密度出发，通过一个普适非局域关联核 $\Phi(\mathbf{r},\mathbf{r}')$ 做双空间积分：
     $$
     E_c^{\text{nl}} = \frac{1}{2}\iint \rho(\mathbf{r})\,\Phi(\mathbf{r},\mathbf{r}')\,\rho(\mathbf{r}')\,d\mathbf{r}d\mathbf{r}'.
     $$

2. **低维体系中的屏蔽失效（第 26 页）**：
   在二维单层或一维纳米线中，电力线会穿出材料进入周围真空区，导致长波极限（$q\to 0$）下的介电屏蔽能力急剧下降（$\epsilon^{-1}(q; z, z')$ 接近 1）。传统体相局域/半局域泛函无法正确描述这种跨越真空的非局域去屏蔽效应，使得二维材料的激子束缚能和准粒子带隙重整化对环境介电常数极为敏感。

### 原理深入

- **〔补充〕对二维器件模拟的直接启示**：做二维异质结（如石墨烯/hBN、$\text{MoS}_2/\text{WSe}_2$）接触界面与层间输运时，**必须开启 vdW 修正（如 DFT-D3 或 vdW-DF）**，否则层间距和层间耦合跃迁积分 $t_\perp$ 都会失真，直接影响后续 NEGF 计算出的垂直隧穿电流。

### Ref

- **原课件**：[Lecture_Thirty_Five，PDF 第 20–23、26 页](../Lecture_Thirty_Five.pdf#page=20)。
