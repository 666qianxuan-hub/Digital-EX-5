# FPGA Development Agent Guide

## 目录

1. [核心原则](#核心原则)
2. [流程说明](#流程说明)
3. [模块化设计思想](#模块化设计思想)
4. [以人为本的设计思想](#以人为本的设计思想)
5. [工程管理思想](#工程管理思想)
6. [Tcl 仿真脚本](#tcl-仿真脚本)
7. [Git 管理规范](#git-管理规范)
8. [常见问题与解决方案](#常见问题与解决方案)
9. [Vivado 环境配置](#vivado-环境配置)

---

## 核心原则

### 1. 仿真优先原则

仿真阶段是所有后续工作的前提。仿真必须 100% 通过（所有用例全部通过）才能进入综合阶段。

**仿真"满分"的定义**：
- 通过 testbench，并且没有任何问题
- 不是"跑完就OK"，而是"全部用例通过"

**用例设计策略**：
- 测试用例数量 < 128 个：遍历所有可能的输入组合
- 测试用例数量 ≥ 128 个：随机选取最有代表性的测试用例
- 核心目标：保证上板后功能符合预期

### 2. 迭代循环原则

遇到错误时，进入迭代循环。

**迭代规则**：
- 每次迭代最多 5 次
- 每次迭代需要：分析错误 → 修改代码 → 重新仿真
- 如果 5 次迭代后仍未通过，汇报当前状态并请求人工介入

### 3. 阶段化流程原则

按顺序执行，但允许回退。

**标准流程**：仿真 → 综合 → 实施 → 比特流 → 烧录

**回退规则**：
- 如果后续阶段失败，需要分析原因
- 如果需要修改代码，回退到仿真阶段重新开始
- 如果只需修改约束，可以继续当前阶段

### 4. 状态追踪原则

使用 Git 管理代码，记录每次修改。

**Git Commit 规则**：
- 每次重要修改后进行 commit
- Commit message 作为日志记录
- 详细描述修改内容和原因

### 5. 烧录失败处理原则

**可以停止的情况（外部客观原因）**：
- USB 连接失败
- 开发板未上电
- JTAG 线松动
- 驱动程序问题
- **判断标准**：不是代码/设计的问题

**需要继续迭代的情况（软件/代码问题）**：
- 比特流生成失败
- 器件型号不匹配
- 约束问题导致烧录失败
- **判断标准**：是代码/设计的问题

---

## 流程说明

### 阶段 1：项目准备

1. 阅读参考资料（PDF 文件）
2. 提取引脚信息和硬件约束
3. 创建 Vivado 项目
4. 创建设计源文件、仿真文件、约束文件
5. 使用 `git init` 初始化仓库
6. 首次 commit 记录项目初始化

### 阶段 2：仿真阶段

**重要性**：仿真阶段是所有工作的前提，必须 100% 通过才能进入后续阶段。

1. 根据设计需求编写 testbench
2. 在 testbench 中添加 `$display` 函数输出测试信息
3. 使用 Tcl 脚本运行仿真并抓取输出
4. 解析仿真输出，检查所有测试用例结果
5. 如果有任何一个用例失败：
   - 分析失败原因
   - 修改设计代码或 testbench
   - 重新运行仿真
   - 记录修改内容并 commit
6. 只有所有用例全部通过才能进入下一阶段

**仿真通过的标准**：
- 所有测试用例返回"通过"状态
- 没有任何错误信息
- 功能行为符合预期

### 阶段 3：综合阶段

1. 运行综合（使用 `run_synthesis`）
2. 检查综合结果和报告
3. 如果综合失败：
   - 分析错误信息
   - 修改设计代码或约束
   - 回到仿真阶段重新验证
   - 记录修改内容并 commit
4. 如果综合成功，进入实施阶段

### 阶段 4：实施阶段

1. 运行实施（使用 `run_implementation`）
2. 检查时序和 DRC 结果
3. 如果实施失败：
   - 分析错误信息
   - 判断是设计问题还是约束问题
   - 如果是设计问题，回到仿真阶段
   - 如果是约束问题，修改约束并重新实施
   - 记录修改内容并 commit
4. 如果实施成功，生成比特流

### 阶段 5：比特流生成

1. 生成比特流文件（使用 `generate_bitstream`）
2. 确认比特流文件生成成功
3. 记录成功状态并 commit

### 阶段 6：烧录阶段（可选）

1. 打开硬件管理器
2. 连接硬件服务器
3. 列出并选择目标设备
4. 烧录比特流
5. 如果烧录成功，确认开发板功能正常
6. 如果烧录失败：
   - 判断是外部原因还是软件问题
   - 如果是外部原因，停止并报告
   - 如果是软件问题，继续迭代

---

## 模块化设计思想

### 核心概念：高内聚低耦合

**高内聚（High Cohesion）**：
- 每个模块只做一件事，且做好一件事
- 模块内部元素紧密相关
- 避免"大而全"的模块

**低耦合（Low Coupling）**：
- 模块之间通过接口通信，不直接依赖实现细节
- 更换一个模块不影响其他模块
- 便于独立测试和维护

### 模块分类

#### 1. 核心模块（Core）
纯粹的算法/逻辑实现，不涉及任何硬件接口。

```
core/
├── alu/              # 算术逻辑单元
│   ├── alu_74382.v
│   └── alu_74382_tb.v
├── adder/            # 加法器
├── multiplier/       # 乘法器
├── encoder/         # 编码器
└── decoder/         # 译码器
```

#### 2. 驱动模块（Driver）
封装硬件外设的访问逻辑。

```
driver/
├── led_driver/          # LED驱动
│   ├── led_driver.v
│   └── led_driver_tb.v
├── switch_reader/       # 拨码开关读取
│   ├── switch_reader.v
│   └── switch_reader_tb.v
├── button_reader/       # 按键读取（消抖）
│   ├── button_reader.v
│   └── button_reader_tb.v
├── button_debouncer/   # 按键消抖
├── button_counter/     # 按键计数器
├── key_matrix/          # 矩阵键盘
├── seg_display/         # 数码管显示
└── uart/                # 串口通信
```

#### 3. 顶层模块（Top）
例化所有子模块，连接信号，不包含业务逻辑。

```
top/
├── project_top.v        # 项目顶层
└── project_top.xdc      # 约束文件
```

### 设计原则

| 原则 | 说明 | 示例 |
|------|------|------|
| 原子化 | 每个模块只负责一个功能 | ALU只做运算，不管点灯 |
| 单一职责 | 模块只有一个改变的原因 | LED驱动只管LED显示 |
| 接口清晰 | 输入输出定义明确 | `input [3:0] data_in` |
| 可替换性 | 模块可被同类模块替换 | 不同ALU可互换 |
| 独立仿真 | 每个模块有独立testbench | 先验证ALU，再验证LED驱动 |

---

## 以人为本的设计思想

### 核心理念

**与人交互的部分：从人类角度考虑**
**核心运算的部分：从逻辑正确性考虑**

```
┌─────────────────────────────────────────────────────────┐
│                    系统分层设计                          │
├─────────────────────────────────────────────────────────┤
│  用户界面层  │  人类习惯的操作和显示                     │
│  (Driver)   │  LED亮=1 | 数码管亮段显示数字 | 单击递增  │
├─────────────────────────────────────────────────────────┤
│  核心算法层  │  纯逻辑运算，不考虑人类习惯               │
│  (Core)     │  ALU | 加法器 | 乘法器                    │
└─────────────────────────────────────────────────────────┘
```

### 设计原则

| 原则 | 说明 | 反人类示例 | 以人为本示例 |
|------|------|-----------|-------------|
| LED显示 | 亮=1，更直观 | LED灭=1 | LED亮=1 |
| 数码管显示 | 亮段组成数字 | 灭段组成数字 | 亮段组成数字 |
| 连续按键 | 按住才能保持 | 一直按住key表示Sel | 单击递增，松开保持 |
| 状态显示 | 明显易读 | 全灭表示0 | 全亮表示最大值 |

### 高有效 vs 低有效（非常重要！）

**必须仔细阅读开发板手册，确定每个外设的有效电平：**

| 外设类型 | 常见有效电平 | 说明 | 示例 |
|---------|-------------|------|------|
| 按钮/按键 | 低有效 | 按下=0，松开=1 | 开发板按钮通常如此 |
| LED | 高有效 | 输出1=亮 | 多数开发板 |
| 数码管段选 | 高有效 | 输出1=段亮 | 扩展板SEG_A等 |
| 数码管位选 | 低有效 | 输出0=该位亮 | 扩展板DIG1等 |

**常见陷阱**：
- 按钮按下时电平变化方向
- LED输出高电平还是低电平点亮
- 数码管共阴还是共阳（决定段码逻辑）

**扩展板手册摘录（黑金7020拓展板用户手册）**：
- 数码管为共阴极：段选高电平点亮
- dig1-8 位选低电平有效

### 人性化交互设计

#### 1. 按键交互
```
反人类：一直按住三个键表示 Sel=000
以人为本：单击一次 Sel+1，循环 0→7→0
```

#### 2. 状态反馈
```
反人类：数码管全灭表示0
以人为本：数码管显示实际的数字"0"
```

#### 3. 一致性原则
```
反人类：部分LED高有效，部分低有效
以人为本：所有LED统一的高有效=亮
```

---

## 工程管理思想

### 思想A：最大化并行 Jobs

在 Vivado 综合和实施时，使用最多的 CPU 核心数加速编译。

```tcl
# 综合时使用最多jobs
launch_runs synth_1 -jobs 4
wait_on_run synth_1

# 实施时使用最多jobs
launch_runs impl_1 -jobs 4
wait_on_run impl_1
```

**为什么重要**：
- 多核CPU充分利用
- 编译时间可减少50%以上
- Windows系统通常用 `-jobs 4`

### 思想B：工程整洁 - 不随地大小便

**问题**：Vivado运行产生的临时文件（.tcl、.log、.jou）不要散落在项目根目录或上级目录。

**原则**：所有产出文件必须放在专门目录

```
D:\course\DigitalDesign1\Experiment\0531ex5\
├── agent.md                    # 项目说明文档
├── ex5\                        # Vivado工程文件夹
│   ├── ex5.xpr                 # 工程文件
│   ├── ex5.srcs\               # 源码和约束
│   ├── scripts\                # 脚本目录（整洁！）
│   │   ├── run_sim.tcl
│   │   ├── full_flow.tcl
│   │   └── program.tcl
│   └── output\                 # 产出文件目录（整洁！）
│       ├── sim_logs\
│       ├── bitstream\
│       └── reports\
└── 其他pdf文档
```

**Tcl脚本存放规则**：
- 所有脚本放在 `<project>/scripts/` 目录
- 不在项目根目录或上级目录创建任何.tcl文件

**日志文件处理**：
- 使用 `2>&1 | Tee-Object -FilePath` 重定向到专门目录
- 或者在Tcl脚本内部 `open` 到指定文件

**Vivado输出文件规则**：
- 比特流：放在 `output/bitstream/` 目录
- 仿真日志：放在 `output/sim_logs/` 目录
- 综合报告：放在 `output/reports/` 目录

### Tcl脚本模板（整洁版）

```tcl
# ============================================================================
# 整洁版Tcl脚本模板
# 所有产出文件自动放到output/目录
# ============================================================================

set proj_dir "D:/project/ex5"
set output_dir "$proj_dir/output"
set scripts_dir "$proj_dir/scripts"

file mkdir $output_dir/sim_logs
file mkdir $output_dir/bitstream
file mkdir $output_dir/reports

puts "Opening project..."
open_project $proj_dir/ex5.xpr

puts "Running synthesis..."
launch_runs synth_1 -jobs 4
wait_on_run synth_1

puts "Running implementation..."
launch_runs impl_1 -jobs 4
wait_on_run impl_1

puts "Generating bitstream..."
open_run impl_1
write_bitstream -force $output_dir/bitstream/project_top.bit

puts "All output saved to: $output_dir"
puts "Done!"
```

### 一条龙脚本（综合→实现→比特流→烧录）

已提供脚本：
- `ex5/scripts/full_flow_program.tcl`

运行方法（PowerShell）：
```powershell
Start-Process "D:/AMD_xilinx/2025.2/Vivado/bin/vivado.bat" -ArgumentList "-mode batch -source D:/course/DigitalDesign1/Experiment/0531ex5/ex5/scripts/full_flow_program.tcl"
```

### 扩展板接口固定约定

- 拨码开关接 J10
- 数码管/矩阵键盘模块接 J11

---

## Tcl 仿真脚本

### 通用仿真脚本模板

```tcl
# ============================================================================
# 通用Vivado仿真脚本
# 用法: vivado -mode batch -source run_sim_template.tcl -tclargs <项目路径> <testbench文件路径> <top_module名>
# 示例: vivado -mode batch -source run_sim_template.tcl -tclargs "D:/project/test.xpr" "D:/project/tb.v" "tb_top"
# ============================================================================

# 获取命令行参数
if {[llength $argv] < 3} {
    puts "Usage: vivado -mode batch -source run_sim_template.tcl -tclargs <project.xpr> <testbench.v> <top_module>"
    exit 1
}

set proj_path [lindex $argv 0]
set tb_path [lindex $argv 1]
set tb_top [lindex $argv 2]

puts "=========================================="
puts "Vivado Simulation Script"
puts "=========================================="
puts "Project:     $proj_path"
puts "Testbench:   $tb_path"
puts "Top Module:  $tb_top"
puts "=========================================="

# 1. 打开项目
puts "\n[1/6] Opening project..."
if {![file exists $proj_path]} {
    puts "ERROR: Project not found: $proj_path"
    exit 1
}
open_project $proj_path
puts "Project opened successfully"

# 2. 设置源码管理模式
puts "\n[2/6] Setting source management mode..."
set_property source_mgmt_mode None [current_project]
puts "Mode set to None (Manual)"

# 3. 添加Testbench到仿真文件集
puts "\n[3/6] Adding testbench to sim_1..."
if {![file exists $tb_path]} {
    puts "ERROR: Testbench file not found: $tb_path"
    exit 1
}
add_files -norecurse -fileset sim_1 $tb_path
puts "Testbench added"

# 4. 更新编译顺序
puts "\n[4/6] Updating compile order..."
update_compile_order -fileset sim_1
puts "Compile order updated"

# 5. 设置仿真顶层
puts "\n[5/6] Setting simulation top..."
set_property top $tb_top [get_filesets sim_1]
puts "Top module set to: $tb_top"

# 6. 运行仿真
puts "\n[6/6] Running simulation..."
puts "------------------------------------------"
launch_simulation
run 10us
puts "------------------------------------------"
puts "Simulation completed"

# 7. 关闭仿真
close_sim
puts "\nDone!"
```

---

## Git 管理规范

### 初始化

```bash
# 在项目根目录初始化 Git 仓库
git init

# 创建初始 commit
git add .
git commit -m "Initial project setup"
```

### Commit 规则

**每次重要修改后进行 commit**，包括：
- 仿真通过后的代码版本
- 综合/实施失败后的修改
- 任何功能性的代码变更

**Commit Message 格式**：

```
<type>: <description>

<detailed_description>

- What changed
- Why it changed
- How it was tested
```

**Type 类型**：
- `feat:core`: 核心模块开发
- `feat:driver`: 驱动模块开发
- `feat:ui`: 用户界面/人机交互优化
- `fix`: Bug 修复
- `sim`: 仿真相关修改
- `docs`: 文档更新

**示例 Commit Messages**：

```
feat:ui: Human-centered button counter for Sel input

- Changed from holding 3 keys to single-click increment
- Added debounce logic to prevent multi-trigger
- Counter wraps 0→7→0 for 3-bit Sel
- All 8 counter states verified in simulation
```

---

## 常见问题与解决方案

### 1. 仿真阶段问题

#### 问题：Testbench文件未添加到仿真文件集

**现象**：
```
ERROR: [XSIM 43-3225] Cannot find design unit xil_defaultlib.XXX_tb
```

**解决**：

```tcl
set_property source_mgmt_mode None [current_project]
add_files -norecurse -fileset sim_1 <testbench_path>
set_property top <tb_top> [get_filesets sim_1]
update_compile_order -fileset sim_1
```



### Vivado路径配置

Vivado通常安装在：`D:\AMD_xilinx\...\Vivado`

### 启动Vivado并打开项目

```powershell
Start-Process "D:\AMD_xilinx\2025.2\Vivado\bin\vivado.bat" -ArgumentList "<project_path>"
```

---

## 总结

1. **仿真优先**：仿真 100% 通过是进入后续阶段的前提
2. **迭代循环**：最多 5 次迭代，记录每次修改
3. **阶段化流程**：按顺序执行，允许回退
4. **Git 管理**：使用 commit message 作为日志记录
5. **文件注册**：创建文件 ≠ 添加到项目，必须使用 add_files
6. **模块化设计**：高内聚低耦合，原子化分离
7. **以人为本**：人机交互从人类角度设计，核心算法从逻辑正确性设计
8. **电平有效**：仔细阅读手册，确认高有效/低有效
9. **并行 Jobs**：综合和实施使用最多 CPU 核心
10. **工程整洁**：所有产出文件放专门目录，不随地大小便

---

**文档版本**：1.4
**最后更新**：2026-05-31
**更新内容**：
- 添加"工程管理思想"章节
- 添加"最大化并行Jobs"说明
- 添加"工程整洁-不随地大小便"原则
- 添加整洁版Tcl脚本模板
