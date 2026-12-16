# 03 · 嵌套循环与 Hybrid MPI+OpenMP 混合并行

来源：[Lecture_Thirty_One.pdf](../Lecture_Thirty_One.pdf)，22 页。

[返回目录](README.md)

## 1. 多维嵌套循环的挑战与 OpenMP 优化：`COLLAPSE` 与 `OMP_NESTED`〔pp. 2–8〕

### 课件截图

![Lecture Thirty-One 第2页：本讲三部分提纲](课件截图/Lecture_Thirty_One/page-02.png)

![Lecture Thirty-One 第4页：HPC 中的三维嵌套循环挑战](课件截图/Lecture_Thirty_One/page-04.png)

![Lecture Thirty-One 第5页：OpenMP 外层循环并行标准策略](课件截图/Lecture_Thirty_One/page-05.png)

![Lecture Thirty-One 第6页：COLLAPSE 子句原理](课件截图/Lecture_Thirty_One/page-06.png)

![Lecture Thirty-One 第7页：COLLAPSE(2) 代码示例与规则](课件截图/Lecture_Thirty_One/page-07.png)

![Lecture Thirty-One 第8页：OpenMP 嵌套并行 OMP_NESTED](课件截图/Lecture_Thirty_One/page-08.png)

### 中文解释

在物理模拟（如 $k$ 空间网格、3D 空间网格、矩阵运算）中，超过 90% 的运行时间花在多层嵌套循环上。对于三维数组 `grid(i, j, k)`（`k` 在最外层、`i` 在最内层），OpenMP 有三种策略：

1. **标准策略——并行最外层循环（第 5 页）**：只并行化最外层 `k` 循环，把所有内层循环变量（`j, i`）显式声明为 `PRIVATE`，从而保持最内层 `i` 沿着 Fortran 列主序的 Stride-1 连续访存。
2. **`COLLAPSE(N)` 展平子句（第 6–7 页）**：
   - **痛点**：如果外层循环次数小于线程数（例如 `Nz = 4`，但有 64 个线程），就会有 60 个线程处于“饥饿”空闲状态。
   - **解法**：`!$OMP PARALLEL DO COLLAPSE(2)` 将外两层 `k` 和 `j` 展平成一个大小为 $N_z \times N_y$ 的虚拟一维迭代空间，让所有线程充分吃饱。
   - **限制**：被展平的循环必须**紧密嵌套**（外层 `DO` 与内层 `DO` 之间不能有任何其他语句），且循环边界必须可静态/进入前确定。
3. **嵌套并行 `OMP_NESTED` / `OMP_MAX_ACTIVE_LEVELS`（第 8 页）**：允许在已激活的并行区内再派生子线程团队。但每次进入内层并行区都有高昂的线程创建/同步开销，**除非内层之间存在无法展平的逻辑（如先做矩阵对角化再并行能量点，见 [07 代码导读](07_代码导读.md)），否则应优先使用 `COLLAPSE`**。

### 原理深入

注意第 5 页文字把内层循环变量写成了 `Inner loops (j, k)`（实际 `k` 是外层、`i, j` 是内层，且 `i, j, k` 都应是私有）。另外，在 `COLLAPSE(2)` 中，通常只折叠最外两层 `k, j`，而保留最内层 `i` 给单线程顺序执行，这样既能扩大并行度，又能保证每个线程内部依然享受完整的 Stride-1 缓存行预取与 SIMD 向量化。

### Ref

- **原课件**：[Lecture Thirty-One，PDF 第 2–8 页](../Lecture_Thirty_One.pdf#page=2)。
- **延伸**：[OMP-SPEC：`collapse` 子句规则](README.md#ref-omp-spec)。

## 2. 分布式 MPI 多维域分解：1D 切片与 2D 笛卡尔拓扑〔pp. 9–13〕

### 课件截图

![Lecture Thirty-One 第9页：MPI 1D 切片分解公式](课件截图/Lecture_Thirty_One/page-09.png)

![Lecture Thirty-One 第10页：MPI 1D 嵌套循环代码实现](课件截图/Lecture_Thirty_One/page-10.png)

![Lecture Thirty-One 第11页：2D 网格分解与虚拟拓扑概念](课件截图/Lecture_Thirty_One/page-11.png)

![Lecture Thirty-One 第12页：MPI_DIMS_CREATE 与 MPI_CART_CREATE 代码](课件截图/Lecture_Thirty_One/page-12.png)

![Lecture Thirty-One 第13页：MPI 2D 域分解嵌套循环执行](课件截图/Lecture_Thirty_One/page-13.png)

### 中文解释

在 MPI 中内存不共享，必须把多维网格切分到不同进程：

1. **1D 切片分解（第 9–10 页）**：将最外层 `k` 维按块切给各进程，每个进程只需分配本地切片 `ALLOCATE(local_grid(Nx, Ny, k_start:k_end))`，大幅降低单节点内存占用。最后一个进程通过 `IF (rank == num_procs - 1) k_end = Nz` 处理余数。
2. **2D 笛卡尔拓扑分解（第 11–13 页）**：当进程数超过最外层维数（`num_procs > Nz`）时，1D 切片会出现空闲进程，此时需同时切分 `k` 和 `j` 两维（仍保留最内层 `i` 不切分以维持内存连续）：
   - `CALL MPI_DIMS_CREATE(num_procs, 2, dims, ierror)`：自动将 `num_procs` 分解为尽量接近正方形的二维进程网格 `dims(1) × dims(2)`（`dims` 需先初始化为 `[0, 0]`）；
   - `CALL MPI_CART_CREATE(MPI_COMM_WORLD, 2, dims, periods, .true., cart_comm, ierror)`：创建二维笛卡尔通信域 `cart_comm`（`periods` 控制周期性边界，`.true.` 允许 MPI 重新编号 `rank` 以优化物理拓扑）；
   - `CALL MPI_CART_COORDS(cart_comm, rank, 2, coords, ierror)`：查询当前进程的二维坐标 `(coords(1), coords(2))`（从 `0` 开始），分别用于计算 `k` 和 `j` 的局部起止边界。

### 原理深入

〔补充〕在实际编写 2D 分解边界（第 13 页）时，如果 `Nz` 不能被 `dims(1)` 整除或 `Ny` 不能被 `dims(2)` 整除，简单的 `Nz / dims(1)` 会漏掉尾部格点。稳健的做法是对 `coords(1) == dims(1) - 1` 与 `coords(2) == dims(2) - 1` 分别做余数修正（或均匀分配余数 `MOD(Nz, dims(1))`）。此外，第 10 页代码末尾缺少 `DEALLOCATE(local_grid)`，实际工程中应补全释放。

### Ref

- **原课件**：[Lecture Thirty-One，PDF 第 9–13 页](../Lecture_Thirty_One.pdf#page=9)。
- **延伸**：[MPI-SPEC：`MPI_Cart_create`](README.md#ref-mpi-spec)。

## 3. Hybrid MPI+OpenMP 混合并行架构与实现〔pp. 14–21〕

### 课件截图

![Lecture Thirty-One 第14页：为什么需要 Hybrid MPI+OpenMP](课件截图/Lecture_Thirty_One/page-14.png)

![Lecture Thirty-One 第15页：MPI_INIT_THREAD 线程支持级别](课件截图/Lecture_Thirty_One/page-15.png)

![Lecture Thirty-One 第16页：Hybrid 嵌套循环映射模式](课件截图/Lecture_Thirty_One/page-16.png)

![Lecture Thirty-One 第17页：Hybrid MPI+OpenMP 完整代码模板](课件截图/Lecture_Thirty_One/page-17.png)

![Lecture Thirty-One 第18页：Hybrid 编译与 Slurm 作业脚本](课件截图/Lecture_Thirty_One/page-18.png)

![Lecture Thirty-One 第19页：3D 矩阵变换 Hybrid 实验要求](课件截图/Lecture_Thirty_One/page-19.png)

![Lecture Thirty-One 第20页：3D 矩阵变换 Hybrid 参考核心代码](课件截图/Lecture_Thirty_One/page-20.png)

![Lecture Thirty-One 第21页：嵌套循环策略选择矩阵与最佳实践](课件截图/Lecture_Thirty_One/page-21.png)

### 中文解释

1. **为什么需要 Hybrid MPI+OpenMP？（第 14 页）**：
   - 现代超算节点通常包含多个 NUMA 插槽，每个插槽有 32–128 核。
   - **纯 MPI** 在大核数节点上会产生过多进程，导致通信开销剧增且每进程都要维护冗余的通信缓冲区（Halo Buffers）耗尽内存；
   - **纯 OpenMP** 无法跨越节点边界，且跨 NUMA 插槽访问内存延迟高、扩展性差。
   - **Hybrid 范式**：**MPI 负责节点间/NUMA 域间（切分最外层循环），OpenMP 负责节点内/NUMA 域内（并行中层与内层循环）**。
2. **线程安全初始化 `MPI_INIT_THREAD(required, provided, ierror)`（第 15 页）**：
   - `MPI_THREAD_SINGLE`：纯 MPI，无多线程；
   - `MPI_THREAD_FUNNELED`：**最常用**，仅由 OpenMP 主线程（在并行区外）调用 MPI 例程；
   - `MPI_THREAD_SERIALIZED`：多线程均可调用 MPI，但同一时刻只能有一个线程调用；
   - `MPI_THREAD_MULTIPLE`：任意线程可随时并发调用 MPI（开销最大）。
3. **代码模式与 Slurm 配置（第 16–20 页）**：
   - 外层 `k` 按 MPI `rank` 切分；内层对 `k_start:k_end, j, i` 使用 `!$OMP PARALLEL DO ... COLLAPSE(2) REDUCTION(+:local_sum)`；最后在并行区外由主线程调用 `MPI_ALLREDUCE` 汇总 `local_sum` 到 `global_sum`。
   - 编译：`mpifort -fopenmp -O3 hybrid_nested.f90 -o exec_hybrid`（同时启用 MPI 包装器与 OpenMP 编译选项）。
   - Slurm 脚本（第 18 页）：`--nodes=2 --ntasks-per-node=2 --cpus-per-task=16`，并设置 `export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK` 与 `export OMP_PROC_BIND=true`。
4. **策略选择矩阵（第 21 页）**：
   - 小网格 / 单节点 → OpenMP + `COLLAPSE(N)`；
   - 大网格 / 多节点 → MPI 笛卡尔域分解（`MPI_CART_CREATE`）；
   - 超大规模 / 多路 NUMA 节点 → Hybrid MPI+OpenMP（MPI 管外层，OpenMP + `COLLAPSE` 管内层，且使 `OMP_NUM_THREADS` 匹配单个 NUMA 域的物理核数以避免跨插槽调度）。

### 原理深入

〔补充〕在 `Codes/Kubo_Greenwood/Hybrid_Parallelised_version/run.sh` 中，教师正是采用了 `--nodes=2 --ntasks-per-node=2 --cpus-per-task=3` 的配置（共 4 个 MPI 进程，每个进程 3 个 OpenMP 线程，合计 12 核），这比“每节点起 6 个纯 MPI 进程”减少了进程间通信与副本内存，实测耗时仅 `2.58 s`。

### Ref

- **原课件**：[Lecture Thirty-One，PDF 第 14–21 页](../Lecture_Thirty_One.pdf#page=14)。
- **代码对照**：[07 第 4 节：Hybrid Kubo–Greenwood 解析](07_代码导读.md)。
- **延伸**：[HAGER：Hybrid MPI+OpenMP 性能建模](README.md#ref-hager)。
