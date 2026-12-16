# 01 · OpenMP 共享内存并行（Fortran）

来源：[Lecture_Twenty_Nine.pdf](../Lecture_Twenty_Nine.pdf)，26 页。

[返回目录](README.md)

## 1. 共享内存硬件架构：UMA 与 NUMA〔pp. 2–3〕

### 课件截图

![Lecture Twenty-Nine 第2页：本讲四部分提纲](课件截图/Lecture_Twenty_Nine/page-02.png)

![Lecture Twenty-Nine 第3页：共享内存计算架构 UMA 与 NUMA](课件截图/Lecture_Twenty_Nine/page-03.png)

### 中文解释

本讲围绕 Fortran 中的 **OpenMP（Open Multi-Processing）** 展开，分为四部分：基础与环境配置、循环并行与数据作用域、归约与性能调优、矩阵计算实战与避坑指南。

在硬件层面，多个 CPU 核心共享同一块物理主内存（RAM），所有线程都可以直接读写任意内存地址。根据访问延迟是否一致，分为两种架构：
- **UMA（一致内存访问，Uniform Memory Access）**：所有核心访问内存的延迟相同。
- **NUMA（非一致内存访问，Non-Uniform Memory Access）**：内存绑定在各自的 CPU 插槽（Socket）上，访问远端插槽内存的延迟更高。

共享内存让线程间数据交换极快，但也带来了**数据竞争（Data Race）**的严重风险——如果多个线程在没有同步的情况下同时写同一地址，结果就会出错。

### 原理深入

〔补充〕在现代双路或多路服务器（如超算节点）上，单节点内往往就是 NUMA 架构。OpenMP 线程如果跨 Socket 迁移或频繁访问远端 Socket 内存，性能会急剧下降。因此后续在运行脚本中常配合 `OMP_PROC_BIND=true`（或 `spread,close`）与 `OMP_PLACES=cores` 将线程绑定到物理核心，并遵循 **First-Touch 原则**（由计算它的线程负责初始化数组内存）。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 2 页](../Lecture_Twenty_Nine.pdf#page=2)、[第 3 页](../Lecture_Twenty_Nine.pdf#page=3)。
- **延伸**：[HAGER：NUMA 效应与存储层次](README.md#ref-hager)。

## 2. OpenMP 三大组件与 Fork-Join 执行模型〔pp. 4–5〕

### 课件截图

![Lecture Twenty-Nine 第4页：OpenMP 定义与三大核心组件](课件截图/Lecture_Twenty_Nine/page-04.png)

![Lecture Twenty-Nine 第5页：Fork-Join 执行模型](课件截图/Lecture_Twenty_Nine/page-05.png)

### 中文解释

OpenMP 是面向共享内存并行的标准化 API，由三部分组成：
1. **环境变量（Environment Variables）**：在系统外部控制运行行为（如 `OMP_NUM_THREADS`）。
2. **编译器指令（Compiler Directives）**：特殊的 Fortran 注释行（哨兵前缀 `!$OMP`），触发编译器生成并行代码。
3. **运行时库函数（Runtime Library APIs）**：通过 `USE OMP_LIB` 调用的函数/子程序，在运行期动态查询或控制线程。

程序采用 **Fork-Join（分叉–汇合）** 模型执行：
- 初始时只有**主线程（Master Thread，Thread 0）**串行运行；
- **Fork**：遇到 `!$OMP PARALLEL` 时，主线程创建或唤醒一组工作线程（Worker Team）；
- **Parallel Execution**：团队内每个线程同时执行并行块内的指令；
- **Join**：到达 `!$OMP END PARALLEL` 时，所有工作线程同步汇合，控制权交回主线程。

### 原理深入

Fork-Join 意味着线程团队的创建/唤醒与同步存在固定开销。如果把并行区放在循环内部（每次迭代都 Fork-Join 一次），线程调度开销会彻底淹没计算收益。正确的做法是尽量扩大并行区范围，或只并行化最外层循环。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 4 页](../Lecture_Twenty_Nine.pdf#page=4)、[第 5 页](../Lecture_Twenty_Nine.pdf#page=5)。
- **延伸**：[OMP-SPEC](README.md#ref-omp-spec)；[CHAPMAN](README.md#ref-chapman)。

## 3. Fortran 指令语法、编译参数与运行时 API〔pp. 6–9〕

### 课件截图

![Lecture Twenty-Nine 第6页：OpenMP Fortran 哨兵指令语法](课件截图/Lecture_Twenty_Nine/page-06.png)

![Lecture Twenty-Nine 第7页：编译命令与环境变量](课件截图/Lecture_Twenty_Nine/page-07.png)

![Lecture Twenty-Nine 第8页：omp_lib 常用运行时 API](课件截图/Lecture_Twenty_Nine/page-08.png)

![Lecture Twenty-Nine 第9页：基础 PARALLEL 并行区示例](课件截图/Lecture_Twenty_Nine/page-09.png)

### 中文解释

1. **哨兵语法**：自由格式 Fortran 中以 `!$OMP DIRECTIVE_NAME [CLAUSE...]` 开头，对应结束语句 `!$OMP END DIRECTIVE_NAME`。关键特性是**向后兼容**：如果不加 OpenMP 编译选项，编译器会把 `!$` 当作普通注释，自动编译出纯串行程序。
2. **编译与环境控制**：
   - GNU 编译器：`gfortran -fopenmp -O3 main.f90 -o exec_omp`
   - Intel 编译器：`ifx -qopenmp -O3 main.f90 -o exec_omp`
   - 终端环境变量：`export OMP_NUM_THREADS=16`（线程数）、`export OMP_PROC_BIND=true`（绑核）、`export OMP_STACKSIZE=64M`（增大线程栈空间，防止大私有数组爆栈）。
3. **常用 API（`USE OMP_LIB`）**：
   - `omp_get_max_threads()`：返回配置的最大线程数；
   - `omp_get_thread_num()`：返回当前线程 ID（`0` 到 `N-1`）；
   - `omp_get_wtime()`：返回双精度挂钟时间（秒），用于精确测速。
4. **基础 `PARALLEL` 示例**：第 9 页中，4 个线程同时执行 `print *, 'Thread', tid, 'is active.'`，输出顺序是不确定的。注意 `tid` 必须设为 `PRIVATE(tid)`，否则 4 个线程会互相覆盖同一个 `tid`。

### 原理深入

〔补充〕`OMP_STACKSIZE` 在科学计算中非常重要：OpenMP 线程的 `PRIVATE` 局部数组默认分配在线程栈上（系统默认栈通常只有几 MB），一旦私有数组较大就会触发段错误（Segmentation Fault）。增大 `OMP_STACKSIZE` 或改用堆上 `ALLOCATABLE` 数组（如 `Week_Eight/Codes/Kubo_Greenwood/OpenMP_version` 中的做法）可以避免这一问题。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 6–9 页](../Lecture_Twenty_Nine.pdf#page=6)。

## 4. 循环并行化与数据竞争〔pp. 10–12〕

### 课件截图

![Lecture Twenty-Nine 第10页：DO 循环并行与简写指令](课件截图/Lecture_Twenty_Nine/page-10.png)

![Lecture Twenty-Nine 第11页：并行循环的合法形式与禁用语句](课件截图/Lecture_Twenty_Nine/page-11.png)

![Lecture Twenty-Nine 第12页：数据竞争条件示例](课件截图/Lecture_Twenty_Nine/page-12.png)

### 中文解释

单独的 `!$OMP PARALLEL` 会让每个线程重复执行整段代码；要让线程**分担**循环迭代，必须使用 `!$OMP DO`（或合并简写 `!$OMP PARALLEL DO` ... `!$OMP END PARALLEL DO`）。

**并行循环的规范要求**：
- 必须是标准 `DO` 循环（进入循环前迭代次数必须可确定）；
- **禁止**在循环内使用 `EXIT`（提前跳出）、`RETURN`（提前返回子程序）或普通 `STOP`（除非直接终止整个程序）。

**数据竞争（Data Race）**：两个或多个线程在没有锁同步的情况下并发读写同一内存地址，且至少有一次是写操作。第 12 页的 `count = count + 1` 中，`count` 默认是 `SHARED` 的，多线程同时“读–改–写”会导致更新丢失，每次运行结果都不可预测。

### 原理深入

为什么 `count = count + 1` 会丢数？因为该语句在 CPU 底层包含三步：从内存加载 `count` 到寄存器、寄存器加 1、写回内存。两个线程可能同时读到旧值 `10`，各自加 1 后都写回 `11`，两次累加最终只增加了 1。解决方法要么使用 `REDUCTION(+:count)`，要么用原子操作/临界区（但后者会串行化写操作）。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 10–12 页](../Lecture_Twenty_Nine.pdf#page=10)。

## 5. 数据作用域管理：`SHARED`、`PRIVATE`、`FIRSTPRIVATE`、`LASTPRIVATE` 与 `DEFAULT(NONE)`〔pp. 13–15〕

### 课件截图

![Lecture Twenty-Nine 第13页：SHARED 与 PRIVATE 子句](课件截图/Lecture_Twenty_Nine/page-13.png)

![Lecture Twenty-Nine 第14页：FIRSTPRIVATE 与 LASTPRIVATE 子句](课件截图/Lecture_Twenty_Nine/page-14.png)

![Lecture Twenty-Nine 第15页：DEFAULT(NONE) 安全作用域最佳实践](课件截图/Lecture_Twenty_Nine/page-15.png)

### 中文解释

OpenMP 用作用域子句精确控制每个变量在线程间是共享还是私有：

| 子句 | 含义 | 进入并行区时 | 退出并行区时 |
|---|---|---|---|
| `SHARED(v)` | 所有线程共享同一内存地址（并行区外已声明变量的默认状态） | 保持原值 | 保留最后写入的值 |
| `PRIVATE(v)` | 每个线程在各自栈上创建独立副本 | **未初始化**（不可直接读取原值） | 不影响外部同名变量 |
| `FIRSTPRIVATE(v)` | 线程私有副本 | **用进入前的外部值初始化** | 不影响外部同名变量 |
| `LASTPRIVATE(v)` | 线程私有副本 | 未初始化（除非同时标 `FIRSTPRIVATE`） | **将串行最后一次迭代的值写回外部变量** |

自动规则：`!$OMP DO` 所管辖的循环控制变量（如最外层的 `i`）自动设为 `PRIVATE`，但**内层嵌套循环的索引变量（如 `j, k`）不会自动私有**，必须显式写入 `PRIVATE`！

**最佳实践**：始终加上 `DEFAULT(NONE)`，强制编译器检查并报错任何未显式声明作用域的变量，从编译期杜绝隐式 `SHARED` 引发的数据竞争。

### 原理深入

`PRIVATE` 变量进入并行区时是**未定义/未初始化**的，这是初学者最常踩的坑之一。如果循环内需要先读取进入并行区前算好的偏移量 `offset`，必须用 `FIRSTPRIVATE(offset)`；如果循环结束后还要用到“最后一次迭代”算出的 `final_val`，必须用 `LASTPRIVATE(final_val)`。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 13–15 页](../Lecture_Twenty_Nine.pdf#page=13)。

## 6. 归约操作 `REDUCTION` 与循环调度 `SCHEDULE`〔pp. 16–19〕

### 课件截图

![Lecture Twenty-Nine 第16页：REDUCTION 子句基础](课件截图/Lecture_Twenty_Nine/page-16.png)

![Lecture Twenty-Nine 第17页：REDUCTION 内部机制示意图](课件截图/Lecture_Twenty_Nine/page-17.png)

![Lecture Twenty-Nine 第18页：Fortran 支持的 REDUCTION 运算符](课件截图/Lecture_Twenty_Nine/page-18.png)

![Lecture Twenty-Nine 第19页：WORK SHARING 调度策略 SCHEDULE](课件截图/Lecture_Twenty_Nine/page-19.png)

### 中文解释

1. **`REDUCTION(op : var_list)`**：安全地跨线程聚合求和、求积、最值或逻辑运算，避免数据竞争。
   - **内部机制**（第 17 页）：OpenMP 为每个线程分配一个私有副本并初始化为该运算的**单位元**（`+` 为 `0`，`*` 为 `1`，`max` 为最小可表示数，`min` 为最大可表示数，`.and.` 为 `.TRUE.`）；各线程独立累加；在 Join 阶段由 OpenMP 自动完成线程安全的合并并更新原变量。
2. **工作调度策略 `SCHEDULE(type [, chunk_size])`**：
   - `STATIC`（默认）：编译/进入时静态均匀分块，开销最小，适合每次迭代计算量均匀的循环；
   - `DYNAMIC`：运行时按“先到先得”动态派发大小为 `chunk` 的任务块，适合每次迭代负载不均的循环（如条件分支、稀疏矩阵）；
   - `GUIDED`：动态派发，但块大小随剩余任务呈指数递减，兼顾低调度开销与尾部负载均衡。

### 原理深入

〔补充〕`REDUCTION` 在合并浮点累加时，由于各线程累加顺序与串行不同，受 IEEE 754 浮点加法非结合律影响，并行结果与串行结果可能在 $10^{-15}$ 量级（双精度末位）存在微小差异，这属于正常数值现象，并非数据竞争。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 16–19 页](../Lecture_Twenty_Nine.pdf#page=16)。

## 7. Fortran 列主序存储、嵌套循环与实战〔pp. 20–25〕

### 课件截图

![Lecture Twenty-Nine 第20页：Fortran 列主序与缓存性能黄金法则](课件截图/Lecture_Twenty_Nine/page-20.png)

![Lecture Twenty-Nine 第21页：正确的嵌套循环并行顺序](课件截图/Lecture_Twenty_Nine/page-21.png)

![Lecture Twenty-Nine 第22页：矩阵迹并行计算代码走读](课件截图/Lecture_Twenty_Nine/page-22.png)

![Lecture Twenty-Nine 第23页：2D k 空间数值积分实验要求](课件截图/Lecture_Twenty_Nine/page-23.png)

![Lecture Twenty-Nine 第24页：2D k 空间积分参考实现](课件截图/Lecture_Twenty_Nine/page-24.png)

![Lecture Twenty-Nine 第25页：常见陷阱与命令总结](课件截图/Lecture_Twenty_Nine/page-25.png)

### 中文解释

1. **列主序（Column-Major）与步长-1（Stride-1）访存**：
   - Fortran 二维数组 `A(row, column)` 按列连续存放：`A(1,1)` 紧挨着 `A(2,1)`，而不是 `A(1,2)`。
   - **黄金法则**：**并行最外层循环（列索引 `j`），保持最内层循环沿着第一维（行索引 `i`）连续访存**。
   - 第 21 页反面教材把 `!$OMP PARALLEL DO` 放在了内层循环里，导致并行区被创建/销毁 `N` 次（极大线程开销），同时按 `A(j, i)` 访问破坏了缓存行连续性（且索引也写反了，见 [06 勘误](06_讲义勘误与易错点.md)）。
2. **代码走读与实验**：
   - 第 22 页：对 `5000 × 5000` 矩阵求迹 `trace_sum`，外层 `j` 循环并行，`i, j` 设为 `PRIVATE`，`reduction(+:trace_sum)`，用 `omp_get_wtime()` 计时。
   - 第 23–24 页：对 `2000 × 2000` 的二维 $k$ 空间网格做数值积分 $\iint \sin(k_x)\cos(k_y)\,dk_x\,dk_y$，外层 `iky` 并行，`ikx, iky, kx, ky` 设为 `PRIVATE`，`reduction(+:integral)` 汇总。

### 原理深入

为什么 Stride-1 访存这么关键？现代 CPU 从内存读取数据时以**缓存行（Cache Line，通常 64 字节 = 8 个双精度浮点数）**为单位搬运。当内层循环按 `A(i, j)` 遍历 `i` 时，一次内存读取就能把接下来连续 8 个元素装进 L1 缓存，命中率极高；反之若跳跃访问，每次只用缓存行里的 1 个数，内存带宽利用率暴跌 8 倍。

第 24 页代码有两处小笔误（`NTEGER` 漏了 `I`，以及未检查拼写），实际编写时需补全 `INTEGER`；另见 [06 勘误](06_讲义勘误与易错点.md)。

### Ref

- **原课件**：[Lecture Twenty-Nine，PDF 第 20–25 页](../Lecture_Twenty_Nine.pdf#page=20)。
- **勘误**：[06 第 1 节](06_讲义勘误与易错点.md)。
- **延伸**：[HAGER：缓存局部性与 Stride-1 访存](README.md#ref-hager)。
