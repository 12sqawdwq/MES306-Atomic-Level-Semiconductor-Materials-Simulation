# 01 · DFT 参数设置与四类典型案例研究

来源：[Lecture_Thirty_Seven.pdf](../Lecture_Thirty_Seven.pdf)，21 页。

[返回目录](README.md)

## 1. 课程提纲与 DFT 参数敏感性总览〔p. 2〕

### 课件截图

![Lecture Thirty-Seven 第2页：四个案例研究提纲](课件截图/Lecture_Thirty_Seven/page-02.png)

### 中文解释

本讲围绕第一性原理软件 **OpenMX** 的参数配置展开，通过四组“错误设置 vs 正确设置”的对照实验，系统剖析 DFT 计算中最常见的四类数值与物理陷阱：

1. **Case Study One — 电荷振荡（Charge Sloshing）的结构动力学**：金属/窄带隙体系中，不当的密度混合方式与过低的电子温度导致内层 SCF 循环数值发散。
2. **Case Study Two — 变分收敛曲线（Variational Convergence Curve）**：基组完备性不足如何使总能与残差密度停留在高于真实基态的亚稳平台。
3. **Case Study Three — 交换关联泛函评估（XC Functional Assessment）**：从 LDA 切换到 GGA-PBE 如何系统性地改变化学键长与平衡体积。
4. **Case Study Four — 层间范德华力（Van der Waals Force）**：半局域泛函对长程色散相互作用（$R^{-6}$）的“盲区”，以及 DFT-D3 修正对二维层状体系平衡层间距的恢复。

### 原理深入

〔补充〕在 Kohn–Sham DFT 计算中，总能和电子结构不仅取决于物理体系本身，还高度依赖两类近似：
- **数值算法参数**：决定迭代能否收敛到 Kohn–Sham 方程的不动点（如 SCF 混合算法、混合权重、电子展宽温度、能量截断与 $k$ 点网格）。
- **物理模型近似**：决定不动点本身是否忠实反映真实物理（如局域基组完备性、交换关联泛函 $E_{\text{xc}}$ 的近似层级、长程色散修正）。

四个案例恰好覆盖了“数值收敛性”到“物理保真度”的完整链条。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 2 页](../Lecture_Thirty_Seven.pdf#page=2)。
- **算例代码**：[Codes 目录](../Codes/)。

## 2. 案例一：金属 Tc 体系的电荷振荡与 SCF 收敛〔pp. 3–6〕

### 课件截图

![Lecture Thirty-Seven 第3页：体相Tc晶体结构](课件截图/Lecture_Thirty_Seven/page-03.png)

![Lecture Thirty-Seven 第4页：SCF混合参数与电子温度对照](课件截图/Lecture_Thirty_Seven/page-04.png)

![Lecture Thirty-Seven 第5页：残差密度范数NormRD提取与收敛曲线对比](课件截图/Lecture_Thirty_Seven/page-05.png)

![Lecture Thirty-Seven 第6页：密度混合方案与权重对收敛的总结](课件截图/Lecture_Thirty_Seven/page-06.png)

### 中文解释

- **研究体系（第 3 页）**：体相金属锝（Tc，六方密排 hcp 结构，原胞含 2 个 Tc 原子，晶格矢量 $a=b=2.735\ \text{\AA}$，$\gamma=120^\circ$，$c=4.388\ \text{\AA}$）。
- **参数对照（第 4 页）**：
  - **错误设置**：`scf.Mixing.Type Simple`（简单线性混合）、`scf.Mixing.History 1`（无历史记忆）、`scf.Mixing.Weight 0.9`（步长过大）、`scf.ElectronicTemperature 10.0`（电子温度过低，费米面过于尖锐）。
  - **正确设置**：`scf.Mixing.Type rmm-diisk`（Pulay / RMM-DIISK 迭代子空间混合）、`scf.Mixing.History 5`、`scf.Mixing.Weight 0.15`、`scf.ElectronicTemperature 300.0`（室温费米展宽）。
- **结果提取与现象（第 5–6 页）**：用 `grep "NormRD=" bulk_Tc.out | awk '{print $2, $4}' > residual_normrd.dat` 提取每步残差密度范数。错误设置下 `NormRD` 在 0.15 到 2.65 之间剧烈振荡，跑满 100 步仍不收敛；正确设置下仅用 **14 步** 即单调衰减至 $3.45\times 10^{-7}$（小于收敛判据 `1.0e-6`）。

### 原理深入

〔补充〕**为什么金属体系特别容易发生 Charge Sloshing？**

1. **长波长静电反馈发散**：在三维周期性体系中，电子密度微扰 $\delta\rho(\mathbf{G})$ 引起的 Hartree 势变化在倒空间满足泊松方程：
   $$
   \delta V_H(\mathbf{G}) = \frac{4\pi e^2}{G^2}\,\delta\rho(\mathbf{G}).
   $$
   当波矢 $G \to 0$（长波长电荷转移，如晶胞两端电荷来回晃动）时，$1/G^2$ 发散！在绝缘体中，由于存在带隙，极化率 $\chi(\mathbf{G}\to 0) \propto G^2$，恰好抵消 $1/G^2$；但在**金属**中，费米面处有大量连续可占据态，静态极化率 $\chi(\mathbf{G}\to 0) \to -N(E_F)$ 为有限常数，导致介电响应函数包含 $(1 + \frac{k_{\text{TF}}^2}{G^2})$ 项。若使用简单线性混合 $\rho_{\text{in}}^{(n+1)} = (1-\alpha)\rho_{\text{in}}^{(n)} + \alpha\rho_{\text{out}}^{(n)}$ 且步长 $\alpha=0.9$ 过大，长波长模的放大因子绝对值远大于 1，电荷就会像水在盆中晃动一样剧烈振荡（Charge Sloshing）。
2. **Pulay / RMM-DIISK 混合的作用**：保留最近 `History=5` 步的输入密度与残差向量 $R^{(i)} = \rho_{\text{out}}^{(i)} - \rho_{\text{in}}^{(i)}$，通过最小化残差线性组合的范数 $\left\|\sum_i c_i R^{(i)}\right\|_2$（满足 $\sum_i c_i = 1$）来自动寻找最优更新方向，等效于构造近似的逆雅可比矩阵，从而抑制长波长发散模。
3. **电子温度展宽（Electronic Smearing）**：`scf.ElectronicTemperature 10.0` K 时 $k_BT \approx 0.86\ \text{meV}$，费米–狄拉克分布接近阶跃函数。SCF 迭代中费米面附近能级的微小上下移动会导致占据数在 0 和 1 之间“数字跳变”，进一步加剧密度振荡；提高到 `300.0` K（$k_BT \approx 25.85\ \text{meV}$）使占据数平滑过渡，大幅改善 SCF 稳定性。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 3–6 页](../Lecture_Thirty_Seven.pdf#page=3)。
- **算例文件**：[`Codes/Case_Study_1/`](../Codes/Case_Study_1/)，详细对比见 [05 第 1 节](05_算例与代码导读.md)。
- **延伸**：[Martin：SCF 混合与 Charge Sloshing](README.md#ref-martin)。

## 3. 案例二：体相 Si 的变分收敛曲线与基组完备性〔pp. 7–10〕

### 课件截图

![Lecture Thirty-Seven 第7页：体相Si晶体结构](课件截图/Lecture_Thirty_Seven/page-07.png)

![Lecture Thirty-Seven 第8页：基组Si7.0-s1p1与Si7.0-s2p2d1对照](课件截图/Lecture_Thirty_Seven/page-08.png)

![Lecture Thirty-Seven 第9页：总能Utot与末步NormRD数值对比](课件截图/Lecture_Thirty_Seven/page-09.png)

![Lecture Thirty-Seven 第10页：基组完备性对达到真实基态的总结](课件截图/Lecture_Thirty_Seven/page-10.png)

### 中文解释

- **研究体系（第 7 页）**：金刚石结构体相硅（Si，常规立方晶胞含 8 个 Si 原子，晶格常数 $a=5.4307\ \text{\AA}$）。
- **参数对照（第 8 页）**：其余 SCF 参数（`GGA-PBE`、`energycutoff 250.0`、`Kgrid 6 6 6`、`rmm-diisk`）完全一致，仅改变局域原子轨道（PAO）基组：
  - **错误/粗糙设置**：`Si7.0-s1p1`（单 $\zeta$ 极小基组，每个 Si 原子仅 1 个 $s$ 径向函数和 1 组 $p$ 径向函数，共 $1+3=4$ 条轨道）。
  - **正确/标准设置**：`Si7.0-s2p2d1`（双 $\zeta$ 加极化基组 DZP，2 组 $s$、2 组 $p$、1 组 $d$，共 $2+6+5=13$ 条轨道；截断半径均为 `7.0` Bohr）。
- **结果对比（第 9–10 页）**：
  - 两者均在第 12 步达到 `scf.criterion 1.0e-7` 收敛，但：
    - `Si7.0-s1p1`：总能 `Utot. = -32.572901908961` Ha，末步 `NormRD = 1.22364e-7`? （注：OpenMX 第 12 步 `1.22e-7` 略高于 `1e-7` 但满足其内部总能/密度收敛停止条件，或见第 5 篇输出解析）。
    - `Si7.0-s2p2d1`：总能 `Utot. = -32.83788349664` Ha，末步 `NormRD = 1.3825e-8`。
  - 扩大基组后，总能显著降低了约 `0.2650 Ha`（约 `7.21 eV` / 8 原子，即 `~0.90 eV/atom`）。

### 原理深入

〔补充〕**为什么基组越大，总能一定越低？**

根据量子力学的**瑞利–里兹变分原理（Rayleigh–Ritz Variational Principle）**：对于基态哈密顿量 $\hat{H}$，任何试探波函数 $\psi_{\text{trial}}$ 给出的能量期望值永远不低于真实基态能量 $E_0$：
$$
E[\psi_{\text{trial}}] = \frac{\langle \psi_{\text{trial}} | \hat{H} | \psi_{\text{trial}} \rangle}{\langle \psi_{\text{trial}} | \psi_{\text{trial}} \rangle} \ge E_0.
$$
当基组从 $\mathcal{B}_1$（`s1p1`）扩充为 $\mathcal{B}_2$（`s2p2d1`，且 $\mathcal{B}_1 \subset \mathcal{B}_2$）时，变分搜索空间变大，原本受限于极小基组的波函数可以进一步弛豫：
- **双 $\zeta$（`s2p2`）**：允许价电子径向波函数在成键区收缩、在间隙区舒展，描述化学键环境的电荷重新分布；
- **极化轨道（`d1`）**：Si 的 $sp^3$ 四面体共价键具有高度方向性，加入 $d$ 轨道极化函数能更准确地描述键角方向的电子云畸变。

因此，虽然单看 `Si7.0-s1p1` 的 SCF 曲线似乎也“收敛”了，但那只是**受限子空间内的假收敛**，必须通过基组收敛性测试才能确认接近真实的 Kohn–Sham 基态。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 7–10 页](../Lecture_Thirty_Seven.pdf#page=7)。
- **算例文件**：[`Codes/Case_Study_2/`](../Codes/Case_Study_2/)，详细输出见 [05 第 2 节](05_算例与代码导读.md)。

## 4. 案例三：GaN 交换关联泛函评估：LDA vs GGA-PBE〔pp. 11–15〕

### 课件截图

![Lecture Thirty-Seven 第11页：纤锌矿GaN晶体结构](课件截图/Lecture_Thirty_Seven/page-11.png)

![Lecture Thirty-Seven 第12页：LDA与GGA-PBE设置对照](课件截图/Lecture_Thirty_Seven/page-12.png)

![Lecture Thirty-Seven 第13页：不同体积下总能数据对比](课件截图/Lecture_Thirty_Seven/page-13.png)

![Lecture Thirty-Seven 第14页：GaN的E-V曲线对比图](课件截图/Lecture_Thirty_Seven/page-14.png)

![Lecture Thirty-Seven 第15页：LDA过结合与GGA梯度修正总结](课件截图/Lecture_Thirty_Seven/page-15.png)

### 中文解释

- **研究体系（第 11 页）**：纤锌矿（wurtzite）氮化镓（GaN，4 原子六方原胞，实验晶格常数附近 $a=3.19\ \text{\AA}$，$c=5.19\ \text{\AA}$，原胞体积 $V \approx 45.738\ \text{\AA}^3$）。
- **参数对照（第 12 页）**：对晶格进行 `0.96, 0.98, 1.00, 1.02, 1.04` 五组比例缩放，比较两种交换关联泛函：
  - **Incorrect setting**：`Scf.Xc.Type LDA`（配合 `Ga_CA19`、`N_CA19` 赝势）。
  - **Correct setting**：`Scf.Xc.Type GGA-PBE`（配合 `Ga_PBE19`、`N_PBE19` 赝势）。
- **数据与物理结论（第 13–15 页）**：
  - LDA 的典型缺陷是**过结合（overbinding）**：低估交换能并高估成键区的电子关联吸引，导致预测的化学键长偏短、平衡体积偏小、体弹模量偏高。
  - GGA-PBE 在能量密度中引入电荷密度的梯度 $|\nabla n(\mathbf{r})|$ 修正，能够区分均匀电子气与非均匀化学键区，显著缓解 LDA 的过结合误差，使平衡体积向实验值右移。

### 原理深入

〔补充〕理解本案例需注意两点关键物理与数值细节：

1. **为什么 LDA 会过结合，而 GGA 能改善？**
   - **LDA** 假设空间每一点的交换关联能密度等于同密度均匀电子气的值：$E_{\text{xc}}^{\text{LDA}}[n] = \int n(\mathbf{r})\,\varepsilon_{\text{xc}}^{\text{unif}}(n(\mathbf{r}))\,d^3r$。在原子间隙或键区，密度梯度很大，LDA 对交换空穴（exchange hole）的球对称平均往往高估了键合稳定化能，因此把原子“拉得太近”。
   - **GGA-PBE** 引入约化密度梯度 $s = |\nabla n| / (2 k_F n)$，写成 $E_{\text{xc}}^{\text{GGA}}[n] = \int n(\mathbf{r})\,\varepsilon_{\text{xc}}^{\text{unif}}(n)\,F_{\text{xc}}(n, s)\,d^3r$。在化学键边缘与低密度区，$s$ 较大，增强因子 $F_{\text{xc}}$ 削弱了不物理的过结合，从而给出更准确的晶格常数（误差通常在 $1\%$ 以内）。
2. **关于第 13–14 页绝对总能对比的核验提醒**：第 13 页左右两列直接用 `<` 对比了 LDA（`-173.962 Ha`）与 GGA（`-173.324 Ha`）的绝对总能。实际上，这两组计算使用了不同的赝势（`CA19` vs `PBE19`），赝势核区参考能量不同会导致约 `0.64 Ha` 的常数偏移；真正反映“过结合”的是 $E(V)$ 曲线的**极小值体积 $V_0$**（对 `E-V_Data.dat` 做二次拟合可得 $V_{0,\text{LDA}} \approx 45.53\ \text{\AA}^3 < V_{0,\text{GGA}} \approx 45.61\ \text{\AA}^3$），详见 [04 勘误与易错点](04_讲义勘误与易错点.md)。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 11–15 页](../Lecture_Thirty_Seven.pdf#page=11)。
- **算例文件**：[`Codes/Case_Study_3/`](../Codes/Case_Study_3/)，详细拟合与对比见 [05 第 3 节](05_算例与代码导读.md)。

## 5. 案例四：双层石墨烯层间范德华力与 DFT-D3 修正〔pp. 16–20〕

### 课件截图

![Lecture Thirty-Seven 第16页：双层石墨烯结构与真空层设置](课件截图/Lecture_Thirty_Seven/page-16.png)

![Lecture Thirty-Seven 第17页：关闭vdW与开启DFT-D3参数对照](课件截图/Lecture_Thirty_Seven/page-17.png)

![Lecture Thirty-Seven 第18页：不同层间距下的总能数值表](课件截图/Lecture_Thirty_Seven/page-18.png)

![Lecture Thirty-Seven 第19页：有/无vdW修正的能量-间距曲线](课件截图/Lecture_Thirty_Seven/page-19.png)

![Lecture Thirty-Seven 第20页：非共价层状体系必须加vdW修正的物理原因](课件截图/Lecture_Thirty_Seven/page-20.png)

### 中文解释

- **研究体系（第 16 页）**：AB 堆垛双层石墨烯（Bilayer Graphene，4 个 C 原子，$a=2.46\ \text{\AA}$，$c$ 方向加 `25.0 Å` 真空层，层间距 $d$ 从 `2.8 Å` 扫描到 `5.0 Å`）。
- **参数对照（第 17 页）**：
  - **Incorrect setting**：`scf.vdw off`（仅使用纯 `GGA-PBE`）。
  - **Correct setting**：开启 Grimme DFT-D3 色散修正并采用 Becke–Johnson（BJ）阻尼：
    - `scf.dftD on`、`version.dftD 3`、`DFTD3.damp bj`
    - `DFTD.Unit AU`、`DFTD.rcut_dftD 100.0`（两体截断约 $52.9\ \text{\AA}$）、`DFTD.cncut_dftD 40`（配位数截断约 $21.2\ \text{\AA}$）
    - `DFTD.IntDirection 1 1 0`（仅在 $a, b$ 面内周期方向计算色散，$c$ 方向真空不周期求和，避免跨真空层的虚假吸附）。
- **结果与物理机制（第 18–20 页）**：
  - 标准半局域泛函（如 GGA-PBE）只依赖局域密度 $n(\mathbf{r})$ 及其梯度 $\nabla n(\mathbf{r})$，当两层石墨烯相距 $>3\ \text{\AA}$ 且电子云几乎不重叠时，半局域泛函“看不见”由瞬时偶极–诱导偶极涨落产生的**长程伦敦色散力（$-C_6/R^6$）**。
  - 加入 DFT-D3 后，总能写成 $E_{\text{total}} = E_{\text{DFT}} + E_{\text{disp}}$，在 $d=3.4\ \text{\AA}$ 处贡献了 `UvdW. = -0.009635 Ha`（`-262.2 meV`）的额外稳定化能，使层间结合能达到物理的 $\approx -28.3\ \text{meV/atom}$（讲义给出经验范围 $\approx -20\text{ to }-30\ \text{meV/atom}$），平衡间距落在实验值 $3.35\text{–}3.4\ \text{\AA}$ 附近。

### 原理深入

〔补充〕为什么在二维平板/双层模型中 `DFTD.IntDirection 1 1 0` 如此关键？
- 在周期性边界条件（PBC）下，超胞在 $z$ 方向虽然加了 $25\ \text{\AA}$ 真空层，但 DFT-D3 的两体截断半径 `DFTD.rcut_dftD 100.0 Bohr` 约为 **$52.9\ \text{\AA}$**，远大于 $25\ \text{\AA}$！
- 如果不关闭 $c$ 方向的周期求和（即设为 `1 1 1`），程序会把本超胞上层石墨烯与**下一个周期镜像超胞的下层石墨烯**也算作色散吸引对，相当于算成了受拉伸的体相石墨而非孤立双层石墨烯。设置 `1 1 0` 正是为了截断 $c$ 方向的周期镜像色散相互作用。

### Ref

- **原课件**：[Lecture Thirty-Seven，PDF 第 16–20 页](../Lecture_Thirty_Seven.pdf#page=16)。
- **算例文件**：[`Codes/Case_Study_4/`](../Codes/Case_Study_4/)，详细数据与曲线解析见 [05 第 4 节](05_算例与代码导读.md)。
- **延伸**：[Grimme-D3](README.md#ref-grimme)、[OpenMX 手册](README.md#ref-openmx)。
