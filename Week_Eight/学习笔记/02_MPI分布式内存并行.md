# 02 · MPI 分布式内存并行（Fortran）

来源：[Lecture_Thirty.pdf](../Lecture_Thirty.pdf)，28 页。

[返回目录](README.md)

## 1. 分布式内存架构、SPMD 模式与 Fortran 接口〔pp. 2–6〕

### 课件截图

![Lecture Thirty 第2页：本讲四部分提纲](课件截图/Lecture_Thirty/page-02.png)

![Lecture Thirty 第3页：核心目标与适用集群环境](课件截图/Lecture_Thirty/page-03.png)

![Lecture Thirty 第4页：分布式内存硬件架构](课件截图/Lecture_Thirty/page-04.png)

![Lecture Thirty 第5页：MPI 定义、SPMD 与 Fortran 接口](课件截图/Lecture_Thirty/page-05.png)

![Lecture Thirty 第6页：MPI 编译与运行命令](课件截图/Lecture_Thirty/page-06.png)

### 中文解释

当计算规模超过单台机器的内存或核数上限时，需要把任务扩展到多节点 HPC 集群或超级计算机上，这就是 **MPI（Message Passing Interface，消息传递接口）** 的用武之地。

1. **硬件模型与内存隔离**：集群由独立计算节点通过高速网络（InfiniBand、Slingshot 等）互联；每个节点拥有各自私有的 RAM 与 CPU。节点 1 上的进程 A **无法直接读写**节点 2 上进程 B 的内存，一切数据共享必须通过**显式网络消息传递**完成。
2. **SPMD（单程序多数据，Single Program, Multiple Data）**：所有进程运行同一份可执行程序，但各自根据唯一的进程编号（`rank`）处理不同的数据子集。
3. **Fortran 接口演进**：
   - `USE MPI_F08`：现代 Fortran 2008 标准，提供严格的类型检查与衍生类型（如 `TYPE(MPI_Comm)`、`TYPE(MPI_Status)`），**讲义推荐**；
   - `USE MPI`：传统 Fortran 90 接口（`Codes/` 中为了兼容集群旧模块也广泛使用）；
   - `INCLUDE 'mpif.h'`：已废弃的头文件写法，新代码应避免。
4. **编译与运行**：使用包装编译器 `mpifort -O3 main.f90 -o exec_mpi`（OpenMPI）或 `mpiifort -O3 main.f90 -o exec_mpi`（Intel MPI）；本地运行 `mpirun -np 4 ./exec_mpi` 或 `mpiexec -n 4 ./exec_mpi`；Slurm 集群上通过 `srun ./exec_mpi` 启动。

### 原理深入

〔补充〕`USE MPI_F08` 与 `USE MPI` 的一个重要代码差异在于句柄类型：`MPI_F08` 中通信域 `comm` 和状态 `status` 都是衍生类型（`TYPE(MPI_Comm)`、`TYPE(MPI_Status)`），而 `USE MPI` 中它们是整数或整型数组（`INTEGER :: comm`、`INTEGER :: status(MPI_STATUS_SIZE)`）。混用时要留意模块声明一致。

### Ref

- **原课件**：[Lecture Thirty，PDF 第 2–6 页](../Lecture_Thirty.pdf#page=2)。
- **延伸**：[MPI-SPEC](README.md#ref-mpi-spec)；[GROPP](README.md#ref-gropp)。

## 2. MPI 生命周期、通信域、Rank 与数据类型映射〔pp. 7–10〕

### 课件截图

![Lecture Thirty 第7页：MPI 初始化与结束生命周期](课件截图/Lecture_Thirty/page-07.png)

![Lecture Thirty 第8页：通信域、Rank 与 Size](课件截图/Lecture_Thirty/page-08.png)

![Lecture Thirty 第9页：Fortran 2008 MPI 最小模板代码](课件截图/Lecture_Thirty/page-09.png)

![Lecture Thirty 第10页：Fortran 与 MPI 数据类型映射表](课件截图/Lecture_Thirty/page-10.png)

### 中文解释

1. **生命周期**：每个 MPI 程序必须严格以 `CALL MPI_Init(ierror)` 开始（在调用任何其他 MPI 例程之前），以 `CALL MPI_Finalize(ierror)` 结束（清理所有 MPI 状态与资源）。`ierror` 返回 `MPI_SUCCESS`（值为 `0`）表示成功。
2. **三个核心概念**：
   - **通信域（Communicator）**：定义一组可以互相通信的进程；默认全局通信域 `MPI_COMM_WORLD` 包含 `mpirun` 启动的所有进程。
   - **进程编号（`rank`）**：通过 `MPI_Comm_rank(comm, rank, ierror)` 获取，范围为 `0` 到 `num_procs - 1`。
   - **进程总数（`num_procs`）**：通过 `MPI_Comm_size(comm, num_procs, ierror)` 获取。
3. **数据类型映射**：因为 MPI 底层用 C/系统库实现且支持异构节点，发送数据时必须显式指定对应的 MPI 类型：

| Fortran 数据类型 | 对应 MPI 类型 |
|---|---|
| `INTEGER` | `MPI_INTEGER` |
| `REAL(4)` / `REAL` | `MPI_REAL` |
| `REAL(8)` / `DOUBLE PRECISION` | `MPI_DOUBLE_PRECISION` |
| `COMPLEX(8)` | `MPI_DOUBLE_COMPLEX` |
| `LOGICAL` | `MPI_LOGICAL` |
| `CHARACTER` | `MPI_CHARACTER` |

### 原理深入

如果误将 `REAL(8)` 数组传给 `MPI_REAL`，MPI 只会按 4 字节而非 8 字节读取/打包，导致数据截断或内存越界。使用 `USE MPI_F08` 时，某些接口还能在编译期捕获部分参数类型错误。

### Ref

- **原课件**：[Lecture Thirty，PDF 第 7–10 页](../Lecture_Thirty.pdf#page=7)。

## 3. 点对点通信：阻塞与非阻塞（死锁规避）〔pp. 11–15〕

### 课件截图

![Lecture Thirty 第11页：点对点通信匹配原则与消息信封](课件截图/Lecture_Thirty/page-11.png)

![Lecture Thirty 第12页：阻塞发送 MPI_SEND](课件截图/Lecture_Thirty/page-12.png)

![Lecture Thirty 第13页：阻塞接收 MPI_RECV](课件截图/Lecture_Thirty/page-13.png)

![Lecture Thirty 第14页：点对点通信示例与死锁陷阱](课件截图/Lecture_Thirty/page-14.png)

![Lecture Thirty 第15页：非阻塞通信 MPI_ISEND / MPI_IRECV 与 MPI_WAIT](课件截图/Lecture_Thirty/page-15.png)

### 中文解释

点对点通信（Point-to-Point）是一个发送进程与一个接收进程之间的直接数据交换，遵循**匹配原则**：A 的发送必须与 B 的接收在通信域、源/目标 `rank` 与消息标签 `tag` 上匹配。

1. **阻塞通信**：
   - `CALL MPI_SEND(buf, count, datatype, dest, tag, comm, ierror)`：直到发送缓冲区 `buf` 可以安全修改/复用时才返回。
   - `CALL MPI_RECV(buf, count, datatype, source, tag, comm, status, ierror)`：暂停执行，直到完整消息到达 `buf`。接收端可用 `MPI_ANY_SOURCE` 和 `MPI_ANY_TAG` 通配接收。
2. **死锁陷阱（Deadlock）**：如果 Rank 0 和 Rank 1 **都先调用 `MPI_RECV`** 等待对方发送，两个进程就会无限期相互等待，程序彻底卡死。同样，如果消息较大超过系统缓冲区，双方都先调用阻塞 `MPI_SEND` 再 `MPI_RECV` 也可能发生死锁。
3. **非阻塞通信**：
   - `CALL MPI_ISEND(buf, count, datatype, dest, tag, comm, request, ierror)`
   - `CALL MPI_IRECV(buf, count, datatype, source, tag, comm, request, ierror)`
   - 同步等待：`CALL MPI_WAIT(request, status, ierror)`
   - 非阻塞调用立即提交通信请求并返回 `request` 句柄，允许在网络传输的同时执行计算（通信–计算重叠），最后通过 `MPI_WAIT` 确保缓冲区读写完成，彻底避免互等死锁。

### 原理深入

〔补充〕在调用 `MPI_ISEND` 之后、`MPI_WAIT` 之前，**绝对不能修改发送缓冲区 `buf`**；在 `MPI_IRECV` 之后、`MPI_WAIT` 之前，**绝对不能读取接收缓冲区 `buf`**。只有 `MPI_WAIT` 返回后，数据才保证安全就绪。

### Ref

- **原课件**：[Lecture Thirty，PDF 第 11–15 页](../Lecture_Thirty.pdf#page=11)。
- **延伸**：[GROPP：死锁与非阻塞通信](README.md#ref-gropp)。

## 4. 集合通信：广播、分发、收集、归约与路障〔pp. 16–22〕

### 课件截图

![Lecture Thirty 第16页：集合通信黄金法则与四大类别](课件截图/Lecture_Thirty/page-16.png)

![Lecture Thirty 第17页：广播 MPI_BCAST](课件截图/Lecture_Thirty/page-17.png)

![Lecture Thirty 第18页：分发 MPI_SCATTER 与收集 MPI_GATHER](课件截图/Lecture_Thirty/page-18.png)

![Lecture Thirty 第19页：全局归约 MPI_REDUCE](课件截图/Lecture_Thirty/page-19.png)

![Lecture Thirty 第20页：全归约 MPI_ALLREDUCE](课件截图/Lecture_Thirty/page-20.png)

![Lecture Thirty 第21页：全局路障同步 MPI_BARRIER](课件截图/Lecture_Thirty/page-21.png)

### 中文解释

集合通信（Collective Communications）要求**通信域内所有活跃进程同时调用同一例程**——这是黄金法则；如果把集合通信放进 `IF (rank == 0)` 等条件分支里让部分进程跳过，整个程序就会挂起（Hang）。

1. **一对多广播 `MPI_Bcast(buffer, count, datatype, root, comm, ierror)`**：把 `root` 进程的数据完整复制一份给所有其他进程（常用于把 Rank 0 读取的晶格参数、输入配置广播给全员）。
2. **分发与收集 `MPI_SCATTER` / `MPI_GATHER`**：
   - `MPI_SCATTER` 将 `root` 上的大数组切块分发给各进程；`MPI_GATHER` 将各进程的子块按 `rank` 顺序拼回 `root`。
   - **极易出错点**：`sendcount` 和 `recvcount` 指的是**发给/收自单个进程的元素个数**，而**不是**全局数组的总长度！
3. **归约 `MPI_REDUCE` 与 `MPI_ALLREDUCE`**：
   - `MPI_REDUCE(sendbuf, recvbuf, count, datatype, op, root, comm, ierror)`：汇总所有进程的局部结果并执行运算 `op`（如 `MPI_SUM`、`MPI_PROD`、`MPI_MAX`、`MPI_MIN`、`MPI_MAXLOC`、`MPI_MINLOC`），最终结果只存放在 `root` 上。
   - `MPI_ALLREDUCE(sendbuf, recvbuf, count, datatype, op, comm, ierror)`：等价于 `MPI_REDUCE` + `MPI_BCAST`，让**所有进程**都拿到归约后的全局结果，底层通过树形通信优化，比手动分两步更快。
4. **路障同步 `MPI_BARRIER(comm, ierror)`**：阻塞直到所有进程都到达此点，常用于跨节点精确计时前同步（`Codes/` 中即在 `SYSTEM_CLOCK` 前后使用）或文件目录创建同步；但过度使用会造成严重延迟瓶颈。

*(注：原讲义第 21 页与第 22 页内容完全重复，见 [06 勘误](06_讲义勘误与易错点.md)。)*

### 原理深入

为什么 `MPI_ALLREDUCE` 比 `MPI_REDUCE` + `MPI_BCAST` 更高效？在 $P$ 个进程上，基于蝶形（Butterfly）或递归倍增（Recursive Doubling）算法的全归约可以在 $O(\log_2 P)$ 步通信内同时把结果送到所有节点，避免在 `root` 节点形成单点网络带宽瓶颈。

### Ref

- **原课件**：[Lecture Thirty，PDF 第 16–22 页](../Lecture_Thirty.pdf#page=16)。
- **勘误**：[06 第 2 节](06_讲义勘误与易错点.md)。

## 5. 域分解策略与实战代码走读〔pp. 23–27〕

### 课件截图

![Lecture Thirty 第23页：1D 交错划分与块状划分策略](课件截图/Lecture_Thirty/page-23.png)

![Lecture Thirty 第24页：MPI 并行数值积分 π 代码走读](课件截图/Lecture_Thirty/page-24.png)

![Lecture Thirty 第25页：Scatter/Gather 向量处理实验要求](课件截图/Lecture_Thirty/page-25.png)

![Lecture Thirty 第26页：Scatter/Gather 参考实现](课件截图/Lecture_Thirty/page-26.png)

![Lecture Thirty 第27页：MPI 常见陷阱与命令总结](课件截图/Lecture_Thirty/page-27.png)

### 中文解释

1. **两种 1D 域分解策略（第 23 页）**：
   - **交错划分（Interleaved / Cyclic）**：`DO i = rank + 1, N, num_procs`。写法极简，天然均衡负载（即使不同 `i` 计算量有规律变化也不易倾斜），`Codes/` 中的 $k$ 点循环均采用此法。
   - **块状划分（Block）**：每进程分配连续区间 `[i_start, i_end]`，其中 `chunk_size = N / num_procs`，最后一个进程（`rank == num_procs - 1`）显式把 `i_end` 设为 `N` 以吸收余数。连续分块更利于缓存局部性。
2. **数值积分代码（第 24 页）**：用中点矩形法计算 $\pi = \int_0^1 \frac{4}{1+x^2}\,dx$（$N=10^6$），各进程交错累加 `local_integral`，通过 `MPI_ALLREDUCE` 求和，最后由 `rank == 0` 打印结果。
3. **Scatter/Gather 实验（第 25–26 页）**：Rank 0 初始化 $N=100000$ 的全局数组，用 `MPI_SCATTER` 分发 `local_N = N / num_procs` 个元素给各进程，各自计算 `sqrt(local_arr)` 后用 `MPI_GATHER` 收回 Rank 0。

### 原理深入

第 26 页代码中有两处需要注意：
1. 末尾 `CEALLOCATE(local_arr)` 是拼写笔误，应为 `DEALLOCATE(local_arr)`。
2. `local_N = N / num_procs` 隐含假设 `num_procs` 能整除 `N`；若不能整除，末尾元素会被静默丢弃，生产代码中需使用变长分发 `MPI_SCATTERV` / `MPI_GATHERV` 或在启动时校验整除性。详见 [06 勘误](06_讲义勘误与易错点.md)。

### Ref

- **原课件**：[Lecture Thirty，PDF 第 23–27 页](../Lecture_Thirty.pdf#page=23)。
- **勘误**：[06 第 2 节](06_讲义勘误与易错点.md)。
