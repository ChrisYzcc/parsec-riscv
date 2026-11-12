# 本地构建与整理记录（2026-11-12）

在 Ubuntu 24.04、GCC/G++ 13.3.0、riscv64-linux-gnu GCC/G++ 13.3.0
和 QEMU user 8.2.2 环境中验证。`all` 的范围是 README 列出的 12 个程序，
不包含实验性的 raytrace。

## 构建结果

- `./build.sh -p all -j 8`：12/12 成功，退出码 0。
- `./build.sh -p all -r -j 8`：12/12 成功，退出码 0。
- `readelf` 检查两种平台的全部 24 个主程序：架构正确，均不含动态解释器。
- blackscholes、bodytrack 的 OpenMP 版本：本机和 RV64 均构建成功，双线程运行成功。
- blackscholes 的 checkpoint/profiling：两种平台均构建成功，本机运行成功。
  RV64 的这两种模式包含 NEMU 自定义指令，只验证编译，未在真实 NEMU 环境运行。
- raytrace：本机和 RV64 均尝试过配置，缺少 OpenGL/GLU/GLUT 依赖，未完成构建。

完整构建日志保留在本地忽略目录 `build-logs/verified-all-native.log` 和
`build-logs/verified-all-rv64.log`。旧环境的首次构建日志也在该目录：本机最初
只有 9/12 成功，RV64 在缺少发布版依赖库时也只有 9/12 成功。

## 运行与打包验证

12 个程序均使用内置 `test` 输入运行：本机直接执行，RV64 通过 QEMU 执行。
除 swaptions 使用单线程外，其余使用双线程；swaptions 另做了 `simdev` 双线程运行。
运行状态记录在 `build-logs/verified-smoke-native.json` 和
`build-logs/verified-smoke-rv64.json`，对应日志同样以 `verified-smoke-` 开头。

RV64 运行验证使用 `./gen_rv_pack.sh -i test` 生成的包，并从仓库外的工作目录
启动，以检查脚本路径和解引用后的输入包。打包只携带主程序及已有的 OpenMP
版本，省去 ferret、vips 安装时附带的辅助工具。

这些是构建和运行冒烟检查，没有验证完整规模输入的数值正确性或性能。
swaptions 的 `test`/`simdev` 会打印 `StdError: nan`：现有算法按固定块累计样本，
这些小规模输入的试验次数与块大小不匹配。本次保留原输入参数和数值算法。

另外验证了编译器失败时构建返回非零、无效参数被拒绝、打包失败时保留已有包，
并检查了所有入口 shell 脚本的语法和 `git diff --check`。

## 整理内容

- 为构建/运行脚本补齐解释器和错误处理，统一生成文件位置，支持 `-j`。
- 修复 canneal 线程入口漏返回导致的非法指令，以及 blackscholes 的 OpenMP 目标和静态库链接顺序。
- 修正 bodytrack/vips 的静态链接；恢复 vips 的发布版构建流程并隔离交叉编译依赖。
- 修正 hooks 的静态库构建和安装路径；x264 缺少 yasm 时使用 C 实现。
- 22 个输入 tar 无损压缩，相同内容使用相对符号链接；逐个与 Git 原版解压内容校验一致。
  输入从 208.74 MiB 降至 51.77 MiB。
- 删除 12 个 VIPS 文档编译中间文件及可重新生成的 `blackscholes.m4.cpp`。
- 补齐构建产物、日志、大输入、下载库和运行包的忽略规则；保留源代码、许可证和发行文档。
- Autotools：保留 `configure.ac`/`Makefile.am` 构建源；bodytrack 的生成文件只写入构建目录。
  VIPS 的预生成 `configure`、`Makefile.in`、`config.h.in` 等仍保留，相关文件约 1.87 MiB；
  其旧 gtk-doc 宏在当前工具链下不能直接重新生成，删除前需先修复生成流程。

版本内容从约 233 MiB 降至约 75 MiB，减少约 68%。这是待提交文件内容的比较，
不包含 `.git`、依赖、编译产物和运行输出。旧文件仍在 Git 历史中，未改写历史。

## 在这台机器复现

系统已提供编译器和大部分工具；缺少的 GSL/JPEG 开发库、gettext 和 QEMU
通过下载 Ubuntu 软件包并解压到本地的方式补齐，没有安装或修改系统软件包。
本地依赖保留在忽略目录 `build-deps/host/`，可使用：

```sh
. ./build-deps/env.sh

# RV64：发布版依赖已下载并校验，保留于 parsec_rv_libs/
./build.sh -p all -r -j 8

# 本机：为本地解压的开发库指定搜索目录
PORTABILITY_FLAGS="-I$PARSEC_HOST_DEPS/include -I$PARSEC_HOST_DEPS/include/x86_64-linux-gnu" \
LDFLAGS="-L$PARSEC_HOST_DEPS/lib/x86_64-linux-gnu" \
./build.sh -p all -j 8

RUNNER=qemu-riscv64 ./run.sh -p blackscholes -r -n 2
```

在其他机器上使用 README 中的系统依赖安装步骤即可；`build-deps/` 和
`build-logs/` 不纳入版本管理。大规模仿真输入的下载脚本已补上校验和错误处理，
本次没有重新下载约 450 MiB 的 sim 输入归档。
