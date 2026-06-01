# script_pattern — FPGA 实验通用 Tcl 脚本使用指南

## 前置：一次性环境配置（重要）

Vivado 的 `launch_simulation` 在 batch mode 下 spawn 子进程（xvlog/xelab/xsim）时 PATH 不正确，会导致 `compile.bat` 报 "Spawn failed: 系统找不到指定的文件"。

**已修复：** 在 Vivado 全局初始化脚本头部注入了环境变量：

```
文件: D:/AMD_xilinx/2025.2/Vivado/scripts/Vivado_init.tcl
位置: 文件最开头 "===== xsim PATH fix =====" 块
```

该块内容：

```tcl
catch {set ::env(PATH) "D:/AMD_xilinx/2025.2/Vivado/bin/unwrapped/win64.o;D:/AMD_xilinx/2025.2/Vivado/bin;D:/AMD_xilinx/2025.2/Vivado/lib/win64.o;$::env(PATH)"}
catch {set ::env(RDI_BINROOT) "D:/AMD_xilinx/2025.2/Vivado/bin"}
catch {set ::env(RDI_APPROOT) "D:/AMD_xilinx/2025.2/Vivado"}
catch {set ::env(RDI_DATADIR) "D:/AMD_xilinx/2025.2/Vivado/data"}
```

**换电脑或重装 Vivado 后**，需要重新修改 `Vivado_init.tcl`，把路径改成新安装位置。

---

## 快速开始

```powershell
# 仿真
vivado -mode batch -source script_pattern\run_sim.tcl -tclargs 工程.xpr

# 一条龙（综合→实施→比特流）
vivado -mode batch -source script_pattern\full_flow.tcl -tclargs 工程.xpr 4
```

---

## 脚本清单

| 脚本 | 用途 | 必填参数 |
|------|------|----------|
| `run_sim.tcl` | 仿真（xvlog→xelab→xsim 三步，抓全 $display 输出） | `<工程.xpr>` |
| `run_sim.bat` | 仿真 Windows 快捷入口（已废弃，环境配好后不需要） | `<工程.xpr>` |
| `run_synth.tcl` | 综合 | `<工程.xpr>` |
| `run_impl.tcl` | 实施 + WNS/TNS 时序报告 + 资源利用率 | `<工程.xpr>` |
| `gen_bitstream.tcl` | 生成 .bit | `<工程.xpr>` |
| `program.tcl` | 烧录到 FPGA | `<bitstream路径>` |
| `full_flow.tcl` | 综合→实施→比特流 一条龙 | `<工程.xpr>` |

---

## 详细用法

### 1. 仿真 — `run_sim.tcl`

**工作原理：**
Vivado batch mode 的 `launch_simulation` 在 spawn 子进程时有 PATH 问题，所以本脚本手动走三步：
1. `launch_simulation -scripts_only` → 生成 `compile.bat`、`elaborate.bat`、`simulate.bat`
2. Tcl `exec cmd /c compile.bat` → xvlog 编译
3. Tcl `exec cmd /c elaborate.bat` → xelab 精化
4. 覆盖 `tb_top.tcl` 中的 `run` 命令为自定义时长
5. Tcl `exec cmd /c simulate.bat` → xsim 仿真
6. 读取并打印 `simulate.log`（含所有 `$display`/`$write` 输出 + PASS/FAIL 结果）

```powershell
# 默认跑完全部 $stop
vivado -mode batch -source script_pattern\run_sim.tcl -tclargs ex5.xpr

# 指定时长
vivado -mode batch -source script_pattern\run_sim.tcl -tclargs ex5.xpr 500us
```

**参数：**
- `工程.xpr`（必填）
- `仿真时长`（可选，默认 `all`，跑完 `$stop`/`$finish`）

**输出示例：**
```
=== Simulation Log ===
========================================
ALU Experiment 5 Simulation
========================================
--- ALU Operations ---
PASS: Add 5+3= 8
PASS: Sub 7-3= 4
...
========================================
  ALL TESTS PASSED!  
========================================
```

**注意：** testbench 末尾请用 `$stop`（不要 `$finish`），否则 log 可能不完整。如果 xsim 在 `$stop` 后不退出，把 testbench 中 `$stop` 改成 `$finish`。

---

### 2. 综合 — `run_synth.tcl`

```powershell
vivado -mode batch -source script_pattern\run_synth.tcl -tclargs ex5.xpr 4
```

**参数：**
- `工程.xpr`（必填）
- `并行线程数`（可选，默认 `4`）

---

### 3. 实施 — `run_impl.tcl`

```powershell
vivado -mode batch -source script_pattern\run_impl.tcl -tclargs ex5.xpr 4
```

**参数：**
- `工程.xpr`（必填）
- `并行线程数`（可选，默认 `4`）

输出含 WNS/TNS 时序摘要和资源利用率。

---

### 4. 比特流 — `gen_bitstream.tcl`

```powershell
vivado -mode batch -source script_pattern\gen_bitstream.tcl -tclargs ex5.xpr

# 指定输出目录
vivado -mode batch -source script_pattern\gen_bitstream.tcl -tclargs ex5.xpr D:\my_output
```

**参数：**
- `工程.xpr`（必填）
- `输出目录`（可选，默认 `<工程目录>/output/bitstream`）

比特流文件名固定为 `top.bit`。

---

### 5. 烧录 — `program.tcl`

```powershell
vivado -mode batch -source script_pattern\program.tcl -tclargs output/bitstream/top.bit

# 指定器件名
vivado -mode batch -source script_pattern\program.tcl -tclargs top.bit xc7z020_1
```

**参数：**
- `bitstream路径`（必填）
- `器件名`（可选，默认 `xc7z020_1`，即 Zynq-7020）

---

### 6. 一条龙 — `full_flow.tcl`

```powershell
vivado -mode batch -source script_pattern\full_flow.tcl -tclargs ex5.xpr 4
```

**参数：**
- `工程.xpr`（必填）
- `并行线程数`（可选，默认 `4`）
- `输出目录`（可选，默认 `<工程目录>/output/bitstream`）

任一阶段失败则中止。

---

## 迁移到新工程

1. 复制 `script_pattern/` 到新工程根目录
2. 修改 `Vivado_init.tcl` 中 `xsim PATH fix` 块的路径（仅换电脑/重装 Vivado 时需要）
3. 如果器件不是 `xc7z020`，烧录时手动指定器件名

---

## Agent 提示

```
所有 FPGA 流程脚本在 script_pattern/ 目录下。
Vivado 路径: D:/AMD_xilinx/2025.2/Vivado
器件: xc7z020clg400-1

仿真:
  vivado -mode batch -source script_pattern/run_sim.tcl -tclargs <工程.xpr> [run_time]
  原理: scripts_only 生成脚本 → exec 手动跑 compile.bat/elaborate.bat/simulate.bat
  输出: simulate.log 含 $display/$write 全部内容 + PASS/FAIL 行
  注意: 前置需要 Vivado_init.tcl 中有 xsim PATH fix，否则报 Spawn failed

综合:
  vivado -mode batch -source script_pattern/run_synth.tcl -tclargs <工程.xpr> [jobs]

实施:
  vivado -mode batch -source script_pattern/run_impl.tcl -tclargs <工程.xpr> [jobs]

比特流:
  vivado -mode batch -source script_pattern/gen_bitstream.tcl -tclargs <工程.xpr> [output_dir]

烧录:
  vivado -mode batch -source script_pattern/program.tcl -tclargs <bitstream路径> [器件名]

一条龙:
  vivado -mode batch -source script_pattern/full_flow.tcl -tclargs <工程.xpr> [jobs] [output_dir]
```
