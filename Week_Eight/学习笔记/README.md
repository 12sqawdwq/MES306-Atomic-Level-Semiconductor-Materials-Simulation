# MES306TC · 第八周图文学习笔记

课程：**Atomic-Level Materials Simulation（原子级材料模拟）** · 教师：Kenan Song

原始资料：3 份 PDF（Lecture Twenty-Nine–Thirty-One），共 **76 页**；另有 `Codes/` 中教师提供的石墨烯 Kubo–Greenwood（Serial、OpenMP、MPI、Hybrid 四版本）与相干 NEGF（MPI 版本）并行示例代码、Slurm 脚本及实测耗时数据。以下 8 份 Markdown 均采用「课件截图 → 中文解释 → 原理深入 → Ref」结构。

> **截图是原讲义整页渲染，不是重新制作的幻灯片。** 原图中的拼写与代码笔误保留，正文单独解释正确写法。所有页码均为含封面的 PDF 物理页码。中文解释为整理，原理深入含补充说明与代码实证分析，不能把二者都当作教师原话。凡标注〔补充〕的内容都不是课件原文。

## 1. 怎样使用这套笔记？

### 课件截图

![Lecture Twenty-Nine 第2页：OpenMP 共享内存并行提纲](课件截图/Lecture_Twenty_Nine/page-02.png)

![Lecture Thirty 第2页：MPI 分布式内存并行提纲](课件截图/Lecture_Thirty/page-02.png)

![Lecture Thirty-One 第2页：嵌套循环与 Hybrid MPI+OpenMP 提纲](课件截图/Lecture_Thirty_One/page-02.png)

*本周主线：第 29 讲用 OpenMP 榨干单节点多核（共享内存），第 30 讲用 MPI 跨越节点边界（分布式内存），第 31 讲把两者结合用于多维嵌套循环，并在 `Codes/` 中落到石墨烯电子输运的实际并行程序上。*

### 中文解释

第八周从前几周的“物理模型与串行算法”转向**高性能计算（HPC）并行编程**。在紧束缚、Kubo–Greenwood 电导率与 NEGF 量子输运计算中，90% 以上的机时消耗在 $k$ 空间网格、能量网格或实空间超胞的多层嵌套循环上。本周解决的核心问题是：如何用 Fortran 安全、高效地把这些独立或可规约的计算任务分配到多个 CPU 核心与多个计算节点上。

| 顺序 | 文件 | 内容 |
|---|---|---|
| 0 | 本页 README | 阅读方法、学习检查表与延伸参考书目 |
| 1 | [01_OpenMP共享内存并行.md](01_OpenMP共享内存并行.md) | 第 29 讲：Fork-Join 模型、循环并行、数据作用域、归约、调度与列主序优化 |
| 2 | [02_MPI分布式内存并行.md](02_MPI分布式内存并行.md) | 第 30 讲：分布式内存、SPMD、点对点通信（阻塞/非阻塞）、集合通信与域分解 |
| 3 | [03_嵌套循环与Hybrid混合并行.md](03_嵌套循环与Hybrid混合并行.md) | 第 31 讲：外层并行、`COLLAPSE`、笛卡尔拓扑 `MPI_CART_CREATE` 与混合 MPI+OpenMP |
| 4 | [04_公式与术语速查.md](04_公式与术语速查.md) | OpenMP/MPI 编译运行命令、常用指令/API、Slurm 参数与中英文术语速查 |
| 5 | [05_复习题与参考答案.md](05_复习题与参考答案.md) | 12 道自编图文练习：原图、题意、解析、来源 |
| 6 | [06_讲义勘误与易错点.md](06_讲义勘误与易错点.md) | 原图证据、问题、正确写法与核验理由 |
| 7 | [07_代码导读.md](07_代码导读.md) | `Codes/` 下 Kubo–Greenwood（4 版本）与 NEGF（MPI）代码、Slurm 脚本与耗时对比 |

### 原理深入

全周并行架构的选择可以用一张决策链概括：

```text
计算任务（多维嵌套循环：如 k 点 × 能量点 × 矩阵/格点）
  ├─ 单节点、中小规模网格 ──→ OpenMP（共享内存）
  │    ├─ 外层循环独立 ──→ !$OMP PARALLEL DO DEFAULT(NONE) SHARED(...) PRIVATE(...)
  │    ├─ 外层循环次数 < 线程数 ──→ COLLAPSE(N) 展平嵌套层
  │    └─ 需要全局累加/极值 ──→ REDUCTION(+:sum) 或线程私有累加 + CRITICAL
  ├─ 多节点、大内存需求 ──→ MPI（分布式内存，SPMD）
  │    ├─ 1D 切片/交错分配 ──→ rank 划分最外层循环 + MPI_ALLREDUCE / MPI_REDUCE
  │    └─ 2D 网格（进程数 > 外层维数）──→ MPI_DIMS_CREATE + MPI_CART_CREATE / MPI_COMM_SPLIT
  └─ 多节点 + 多路 NUMA 大核数节点 ──→ Hybrid MPI+OpenMP
       └─ MPI 跨节点分外层（进程间隔离），OpenMP 节点内分内层（线程共享内存）
          注意：MPI_INIT_THREAD(MPI_THREAD_FUNNELED, ...)，线程数匹配 NUMA 域核数
```

无论采用哪种模式，Fortran 程序有两条贯穿全周的黄金准则：
1. **列主序连续访存（Stride-1）**：最内层循环必须沿着数组第一维（行索引）推进，且尽量并行化最外层循环。
2. **显式作用域与无死锁通信**：OpenMP 强制使用 `DEFAULT(NONE)` 避免数据竞争；MPI 点对点匹配发送与接收顺序（或使用非阻塞 `MPI_ISEND`/`MPI_IRECV` + `MPI_WAIT`），集合通信必须由通信域内所有进程共同调用。

### Ref

- **原课件**：[Lecture_Twenty_Nine.pdf](../Lecture_Twenty_Nine.pdf) · [Lecture_Thirty.pdf](../Lecture_Thirty.pdf) · [Lecture_Thirty_One.pdf](../Lecture_Thirty_One.pdf)。原 PDF 未修改。
- **代码**：[Codes 目录](../Codes/)。
- **截图来源**：`课件截图/Lecture_Twenty_Nine/`、`课件截图/Lecture_Thirty/`、`课件截图/Lecture_Thirty_One/`。

## 2. 学习顺序与完成标准

### 课件截图

![Lecture Thirty-One 第21页：嵌套循环并行策略选择矩阵](课件截图/Lecture_Thirty_One/page-21.png)

### 中文解释

建议学习顺序：**01（OpenMP）→ 02（MPI）→ 03（嵌套循环与 Hybrid）→ 07（代码导读，对照 4 个 Kubo–Greenwood 版本与 NEGF MPI 版本）→ 04（速查）→ 05（复习题）→ 06（勘误）**。

自学时间仅供参考：01 约 60 分钟，02 约 70 分钟，03 约 50 分钟，07 代码导读约 60 分钟，复习题约 50 分钟。

### 原理深入

“学会”的标准是能独立完成以下检查项：

- [ ] 说出 UMA 与 NUMA 架构的区别，以及共享内存下数据竞争（Data Race）的成因。
- [ ] 使用 `DEFAULT(NONE)`、`SHARED`、`PRIVATE`、`FIRSTPRIVATE`、`LASTPRIVATE`、`REDUCTION` 正确改写含累加的 Fortran 循环。
- [ ] 解释 Fortran 列主序（Column-Major）下为何应并行最外层循环、保持最内层索引在第一维。
- [ ] 写出 MPI 最小模板（`MPI_INIT`、`MPI_COMM_RANK`、`MPI_COMM_SIZE`、`MPI_FINALIZE`），并能区分 `MPI_SEND`/`MPI_RECV` 死锁与 `MPI_ISEND`/`MPI_IRECV` + `MPI_WAIT` 解法。
- [ ] 区分 `MPI_BCAST`、`MPI_SCATTER`、`MPI_GATHER`、`MPI_REDUCE`、`MPI_ALLREDUCE` 的语义与参数含义（特别是 `SCATTER`/`GATHER` 中的每进程元素数）。
- [ ] 根据循环维度与进程/线程数，在 `COLLAPSE(N)`、`MPI_CART_CREATE` 与 `Hybrid MPI+OpenMP`（`MPI_INIT_THREAD`）之间做出正确选择。
- [ ] 在 `Codes/` 中读懂嵌套 OpenMP、`MPI_COMM_SPLIT` 二维进程网格以及 Hybrid `MPI+OpenMP` 的实现差异，并能解释实测耗时变化。

### Ref

- **原课件**：[Lecture Thirty-One，PDF 第 21 页](../Lecture_Thirty_One.pdf#page=21)。
- **配套练习**：[12 道复习题](05_复习题与参考答案.md)（学习整理自编，非官方作业）。

## 3. 延伸参考书目与标准文档

### 课件截图

![Lecture Thirty 第5页：MPI 标准与 Fortran 接口演进](课件截图/Lecture_Thirty/page-05.png)

### 中文解释

本节列出本模块核心参考标准与经典 HPC 教材，供深入排查语法细节、内存模型与性能调优时检索。

### 原理深入

〔补充〕推荐以下权威资料（均为公开标准或经典教材，检索主题对应本周核心概念）：

- <a id="ref-omp-spec"></a>**[OMP-SPEC]** OpenMP Architecture Review Board, *OpenMP Application Programming Interface* (v4.5 / v5.x)。检索主题：`parallel do`、`default(none)`、`collapse`、`reduction`、`schedule`、`OMP_MAX_ACTIVE_LEVELS`、`OMP_PROC_BIND`。
- <a id="ref-mpi-spec"></a>**[MPI-SPEC]** Message Passing Interface Forum, *MPI: A Message-Passing Interface Standard* (v3.1 / v4.0)。检索主题：`mpi_f08`、点对点通信语义、集合通信、`MPI_Cart_create`、`MPI_Comm_split`、`MPI_Init_thread`。
- <a id="ref-chapman"></a>**[CHAPMAN]** Barbara Chapman, Gabriele Jost & Ruud van der Pas, *Using OpenMP: Portable Shared Memory Parallel Programming*, MIT Press, 2007。检索主题：Fork-Join 模型、数据作用域、False Sharing、NUMA 亲和性。
- <a id="ref-gropp"></a>**[GROPP]** William Gropp, Ewing Lusk & Anthony Skjellum, *Using MPI: Portable Parallel Programming with the Message-Passing Interface*, 3rd ed., MIT Press, 2014。检索主题：SPMD、死锁规避、非阻塞通信、衍生数据类型与通信域划分。
- <a id="ref-hager"></a>**[HAGER]** Georg Hager & Gerhard Wellein, *Introduction to High Performance Computing for Scientists and Engineers*, CRC Press, 2010。检索主题：缓存局部性、Stride-1 访存、NUMA 效应与 Hybrid MPI+OpenMP 性能建模。

### Ref

- **原课件**：[Lecture Thirty，PDF 第 5 页](../Lecture_Thirty.pdf#page=5)。
- **勘误记录**：[06_讲义勘误与易错点.md](06_讲义勘误与易错点.md)（学习核对记录，非官方勘误）。
