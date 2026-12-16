# 04 · 从 DFT 到紧束缚（TB）与 NEGF 量子输运接口

来源：[Lecture_Thirty_Six.pdf](../Lecture_Thirty_Six.pdf)，23 页。

[返回目录](README.md)

## 1. 从连续 Kohn–Sham 哈密顿量到多中心积分截断〔pp. 2–6〕

### 课件截图

![Lecture Thirty_Six 第2页：本讲三部分提纲](课件截图/Lecture_Thirty_Six/page-02.png)

![Lecture Thirty_Six 第3页：将 DFT 投影到紧束缚（TB）矩阵](课件截图/Lecture_Thirty_Six/page-03.png)

![Lecture Thirty_Six 第4页：周期晶体的连续 Bloch 波函数空间](课件截图/Lecture_Thirty_Six/page-04.png)

![Lecture Thirty_Six 第5页：总自洽有效势的多中心分解](课件截图/Lecture_Thirty_Six/page-05.png)

![Lecture Thirty_Six 第6页：三中心积分的指数衰减与两中心截断](课件截图/Lecture_Thirty_Six/page-06.png)

### 中文解释

Week 7 的 NEGF 输运需要紧束缚（TB）哈密顿量矩阵，而本讲架起了**第一性原理 DFT 与紧束缚模型之间的桥梁**：如何把自洽收敛后的连续 Kohn–Sham 哈密顿量 $\hat{H}_{\text{KS}}$，无损或可控地投影为离散的紧束缚矩阵 $H_{\mu\nu}(\mathbf{R})$？

在周期晶体中，DFT 的原始本征态是延展的 **Bloch 波函数**：

$$
\Psi_{n\mathbf{k}}(\mathbf{r}) = e^{i\mathbf{k}\cdot\mathbf{r}} u_{n\mathbf{k}}(\mathbf{r}), \qquad u_{n\mathbf{k}}(\mathbf{r}+\mathbf{R}) = u_{n\mathbf{k}}(\mathbf{r}).
$$

如果我们有一组局域在各格点 $\mathbf{R}$ 上的原子轨道基函数 $|\chi_\nu \mathbf{R}\rangle$，就可以把 $\hat{H}_{\text{KS}}$ 直接投影到这组局域基上：

$$
H_{\mu\nu}(\mathbf{R}) = \langle \chi_\mu \mathbf{0} | \hat{H}_{\text{KS}} | \chi_\nu \mathbf{R} \rangle.
$$

为了分析矩阵元的结构，把自洽有效势拆解为各格点球对称原子势之和加上晶体非局域修正：

$$
V_{\text{eff}}(\mathbf{r}) \approx \sum_i v_{\text{atomic}}(\mathbf{r} - \mathbf{R}_i) + \Delta V_{\text{crystal}}(\mathbf{r}).
$$

代入 $\langle \chi_\mu(\mathbf{r}-\mathbf{R}_A) | V_{\text{eff}}(\mathbf{r}) | \chi_\nu(\mathbf{r}-\mathbf{R}_B) \rangle$ 后，会出现两类积分：
- **两中心积分**：势场中心与其中一侧轨道重合（$C=A$ 或 $C=B$）；
- **三中心积分**：势场位于第三个原子 $C$ 上，同时耦合 $A$ 与 $B$ 处的轨道尾：
  $$
  t_{3\text{-centre}} = \int \chi_\mu^*(\mathbf{r}-\mathbf{R}_A)\,v_{\text{atomic}}(\mathbf{r}-\mathbf{R}_C)\,\chi_\nu(\mathbf{r}-\mathbf{R}_B)\,d\mathbf{r} \sim \mathcal{O}\big(e^{-\alpha |\mathbf{R}_A - \mathbf{R}_B|}\big).
  $$
随着原子间距增大，轨道重叠呈**指数衰减**，因此在工程允许误差内可以把三中心项截断，简化为**两中心近似（Two-Center Approximation）**。

### 原理深入

- **〔补充〕两种“DFT $\to$ TB”路线的区别**：
  1. **直接局域基投影**（如 OpenMX / SIESTA）：DFT 本身就在 PAO 局域基组下求解，因此 SCF 收敛后直接输出实空间矩阵 $H_{i\mu, j\nu}(\mathbf{R})$ 与 $S_{i\mu, j\nu}(\mathbf{R})$，无需额外投影；
  2. **最大局域化 Wannier 函数（MLWF / Wannier90）**：当 DFT 使用平面波（如 VASP / Quantum ESPRESSO）求解时，再通过幺正变换把选定能量窗口内的 Bloch 态投影为正交局域 Wannier 函数，得到紧束缚哈密顿量。

### Ref

- **原课件**：[Lecture_Thirty_Six，PDF 第 2–6 页](../Lecture_Thirty_Six.pdf#page=2)。

---

## 2. 参数提取、Löwdin 正交化与 Slater–Koster 形式〔pp. 7–14〕

### 课件截图

![Lecture Thirty_Six 第7页：紧束缚拟设与实空间矩阵元匹配](课件截图/Lecture_Thirty_Six/page-07.png)

![Lecture Thirty_Six 第8页：从 Kohn-Sham 势严格导出在位能 ε_i](课件截图/Lecture_Thirty_Six/page-08.png)

![Lecture Thirty_Six 第9页：从非对角耦合导出跃迁积分 t_ij](课件截图/Lecture_Thirty_Six/page-09.png)

![Lecture Thirty_Six 第10页：非正交基下的重叠矩阵 S_μν](课件截图/Lecture_Thirty_Six/page-10.png)

![Lecture Thirty_Six 第11页：Löwdin 对称正交化力学](课件截图/Lecture_Thirty_Six/page-11.png)

![Lecture Thirty_Six 第12页：两中心近似与 Slater-Koster 方向余弦分解](课件截图/Lecture_Thirty_Six/page-12.png)

![Lecture Thirty_Six 第13页：跃迁积分随原子间距的指数衰减](课件截图/Lecture_Thirty_Six/page-13.png)

![Lecture Thirty_Six 第14页：Bloch 求和重构倒空间久期行列式](课件截图/Lecture_Thirty_Six/page-14.png)

### 中文解释

紧束缚模型把连续算符替换为离散矩阵元：

$$
H_{\text{TB}}(\mathbf{k}) = \sum_{\mathbf{R}} e^{i\mathbf{k}\cdot\mathbf{R}} H_{\mathbf{0}\mathbf{R}}, \qquad \big(H_{\mathbf{0}\mathbf{R}}\big)_{\mu\nu} = t_{\mu\nu}(\mathbf{R}).
$$

1. **在位能（On-site energy, $\epsilon_\mu$）**与**跃迁积分（Hopping integral, $t_{\mu\nu}$）**：
   $$
   \epsilon_\mu = \langle \chi_\mu \mathbf{0} | \hat{H}_{\text{KS}} | \chi_\mu \mathbf{0} \rangle = \int \chi_\mu^*(\mathbf{r})\left[-\frac{\hbar^2}{2m_e}\nabla^2 + V_{\text{eff}}(\mathbf{r})\right]\chi_\mu(\mathbf{r})\,d\mathbf{r},
   $$
   $$
   t_{\mu\nu}(\mathbf{R}) = \langle \chi_\mu \mathbf{0} | \hat{H}_{\text{KS}} | \chi_\nu \mathbf{R} \rangle = \int \chi_\mu^*(\mathbf{r})\,\hat{H}_{\text{KS}}\,\chi_\nu(\mathbf{r}-\mathbf{R})\,d\mathbf{r}.
   $$
   注意 $\epsilon_\mu$ 不仅包含孤立原子的动能与核势，还吸收了周围晶体环境的 Hartree 与 $V_{xc}$ 晶场效应。

2. **非正交重叠矩阵 $S_{\mu\nu}$ 与 Löwdin 正交化**：
   不同原子上的数值局域轨道彼此存在空间交叠，因此重叠矩阵非对角元不为零：
   $$
   S_{\mu\nu}(\mathbf{R}) = \langle \chi_\mu \mathbf{0} | \chi_\nu \mathbf{R} \rangle \neq \delta_{\mu\nu}\delta_{\mathbf{0}\mathbf{R}}.
   $$
   为了把广义本征值问题 $\det[H(\mathbf{k}) - E(\mathbf{k})S(\mathbf{k})] = 0$ 化为标准正交紧束缚形式，可采用 **Löwdin 对称正交化**：
   $$
   |\bar{\chi}_\mu \mathbf{0}\rangle = \sum_{\nu,\mathbf{R}} \big(S^{-1/2}\big)_{\mu\nu}(\mathbf{R})\,|\chi_\nu \mathbf{R}\rangle
   \implies \langle \bar{\chi}_\mu \mathbf{0} | \bar{\chi}_\nu \mathbf{R} \rangle = \delta_{\mu\nu}\delta_{\mathbf{0}\mathbf{R}}.
   $$
   变换后新哈密顿量为 $\bar{H} = S^{-1/2} H S^{-1/2}$，既正交又最大程度保留了原原子轨道的对称性。

3. **Slater–Koster 参数化与径向衰减**：
   在两中心近似下，任意空间取向的两原子间的跃迁积分，都可以拆成与键轴取向无关的纯键积分（$V_\sigma, V_\pi, V_\delta$）与方向余弦 $(l,m,n)$ 的线性组合（例如 $t_{pd}(\mathbf{R}) = l n V_{pd\sigma}(R) + l(1-2n^2) V_{pd\pi}(R)$），从而把几何应变（方向与距离变化）与电子耦合解耦。径向强度随键长 $R$ 按指数规律衰减：
   $$
   V_{ll'm}(R) = V_{ll'm}^0 \exp\!\left[-\eta\left(\frac{R}{R_0}-1\right)\right].
   $$

### 原理深入

- **〔补充〕Löwdin 正交化的代价**：如果原基组 $H$ 是严格局域截断的稀疏矩阵，求 $S^{-1/2}$ 会引入长程拖尾，使 $\bar{H} = S^{-1/2} H S^{-1/2}$ 变得不那么稀疏。因此在 OpenMX + NEGF 中，通常**不做全局正交化**，而是直接把非正交的 $(H_C, S_C)$ 一起送入广义格林函数公式 $[E S_C - H_C - \Sigma_L - \Sigma_R]^{-1}$（见第 22 页）。

### Ref

- **原课件**：[Lecture_Thirty_Six，PDF 第 7–14 页](../Lecture_Thirty_Six.pdf#page=7)。

---

## 3. 石墨烯案例、OpenMX 提取与真实器件边界〔pp. 15–22〕

### 课件截图

![Lecture Thirty_Six 第15页：石墨烯最小 p_z 两带紧束缚模型](课件截图/Lecture_Thirty_Six/page-15.png)

![Lecture Thirty_Six 第16页：紧束缚与 DFT 能带色散的定量对比与有效边界](课件截图/Lecture_Thirty_Six/page-16.png)

![Lecture Thirty_Six 第17页：OpenMX .HS 实空间哈密顿量文件结构](课件截图/Lecture_Thirty_Six/page-17.png)

![Lecture Thirty_Six 第18页：自旋轨道耦合（SOC）的 2M×2M 矩阵扩展](课件截图/Lecture_Thirty_Six/page-18.png)

![Lecture Thirty_Six 第19页：投影态密度（PDOS）确定轨道截断窗口](课件截图/Lecture_Thirty_Six/page-19.png)

![Lecture Thirty_Six 第20页：非局域赝势（V_NL）对跃迁积分的贡献](课件截图/Lecture_Thirty_Six/page-20.png)

![Lecture Thirty_Six 第21页：外偏压下静态投影紧束缚模型的电荷重分布失效](课件截图/Lecture_Thirty_Six/page-21.png)

![Lecture Thirty_Six 第22页：构建 OpenMX → NEGF 量子输运接口](课件截图/Lecture_Thirty_Six/page-22.png)

*注：第 22 页公式右括号后多出了一个笔误字母 `r`，正确应为 $G^R(E) = [E S_C - H_C^{\text{DFT}\to\text{TB}} - \Sigma_L(E) - \Sigma_R(E)]^{-1}$（见 [07 勘误](07_讲义勘误与易错点.md)）。*

### 中文解释

1. **石墨烯 $p_z$ 紧束缚验证（pp. 15–16）**：
   只保留碳原子的面外 $p_z$ 轨道与最近邻跃迁 $t_0 \approx -2.7\ \text{eV}$，即可得到 $2\times 2$ 矩阵与解析色散：
   $$
   H_{\text{graphene}}(\mathbf{k}) = \begin{pmatrix} \epsilon_0 & t_0 f(\mathbf{k}) \\ t_0 f^*(\mathbf{k}) & \epsilon_0 \end{pmatrix}, \qquad f(\mathbf{k}) = \sum_{j=1}^3 e^{i\mathbf{k}\cdot\boldsymbol{\delta}_j},
   $$
   $$
   E(\mathbf{k}) = \pm t_0 \sqrt{3 + 2\cos(\sqrt{3}k_x a) + 4\cos\!\left(\frac{\sqrt{3}}{2}k_x a\right)\cos\!\left(\frac{3}{2}k_y a\right)}
   $$
   （以 $\epsilon_0=0$ 为能量零点；$a$ 为晶格常数，或按最近邻键长写作 $\sqrt{3}a_{CC}$）。它在 Fermi 能级（Dirac 点 $K$ 附近）与 DFT 能带完美吻合，但在深能区因忽略 $\sigma$ 键和次近邻耦合而出现明显偏离——这划定了最小 TB 模型的**物理有效边界**。

2. **OpenMX `.HS` 文件与工程细节（pp. 17–20）**：
   - OpenMX 将实空间哈密顿量按原子对距离 $|\mathbf{R}_i - \mathbf{R}_j + \mathbf{R}_n| \le R_{\text{cut}}$ 打包存储在 `.HS`（或 `.scfout`）文件中，直接提供 $H_{i\mu, j\nu}(\mathbf{R}_n)$ 与 $S_{i\mu, j\nu}(\mathbf{R}_n)$；
   - 含重元素时需引入相对论**自旋轨道耦合（SOC）** $\hat{H}_{\text{soc}} = \frac{\hbar}{4m_e^2 c^2}(\nabla V \times \mathbf{P})\cdot\boldsymbol{\sigma}$，矩阵维度翻倍为 $2M\times 2M$，出现复数非对角自旋翻转项；
   - 通过**投影态密度（PDOS）** $D_{i\mu}(E)$ 可以定量判断目标能量窗口内哪些轨道（如 $s, p, d$）主导导电，从而安全裁剪矩阵规模；
   - 投影时不可遗漏**非局域赝势（$V_{\text{NL}}$）**的角动量投影贡献，否则会低估子带劈裂。

3. **外偏压下的关键局限与 NEGF 闭环（pp. 21–22）**：
   **静态投影 TB 的最大物理局限**：它的矩阵元是从**零偏压平衡态 DFT** 中冻结提取的。一旦器件加上强外偏压或栅极电场，沟道内发生电荷重分布（$\Delta\rho(\mathbf{r}) \neq 0$），有效势变为：
   $$
   V_{\text{eff}}(\mathbf{r}) = V_{\text{eff}}^0(\mathbf{r}) + \delta V_{\text{external}}(\mathbf{r}) + \int \frac{\Delta\rho(\mathbf{r}')}{|\mathbf{r}-\mathbf{r}'|}\,d\mathbf{r}'.
   $$
   静态 TB 无法自动更新第三项静电屏蔽势，因此在大偏压真实器件中必须**耦合 Poisson 方程做自洽（SCF-NEGF）**。
   最终，把提取出的中心区矩阵 $(H_C^{\text{DFT}\to\text{TB}}, S_C)$ 与左右引线自能 $\Sigma_L, \Sigma_R$ 组装进 Week 7 的推迟格林函数：
   $$
   G^R(E) = \big[E S_C - H_C^{\text{DFT}\to\text{TB}} - \Sigma_L(E) - \Sigma_R(E)\big]^{-1},
   $$
   就完成了从**第一性原理原子模拟（Week 9）到量子输运器件（Week 7）**的完整闭环。

### 原理深入

- **〔补充〕非正交基下的 NEGF 透射公式**：在非正交基 $S_C \neq I$ 下，Fisher–Lee 透射公式依然保持形式不变：$T(E) = \mathrm{Tr}[\Gamma_L(E) G^R(E) \Gamma_R(E) G^A(E)]$，其中 $G^A = (G^R)^\dagger$，$\Gamma_\alpha = i[\Sigma_\alpha^R - (\Sigma_\alpha^R)^\dagger]$；只是在计算引线自能 $\Sigma_\alpha = (E S_{C\alpha} - H_{C\alpha}) g_\alpha (E S_{\alpha C} - H_{\alpha C})$ 时，耦合矩阵也要替换为 $E S_{C\alpha} - H_{C\alpha}$。

### Ref

- **原课件**：[Lecture_Thirty_Six，PDF 第 15–22 页](../Lecture_Thirty_Six.pdf#page=15)。
- **勘误**：[07 第 4 节](07_讲义勘误与易错点.md)。
