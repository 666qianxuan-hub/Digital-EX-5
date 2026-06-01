# ============================================================================
# FPGA 实验通用仿真脚本
#
# 用法:
#   vivado -mode batch -source run_sim.tcl -tclargs <project.xpr> [run_time]
#
# 参数:
#   project.xpr  - Vivado 工程文件路径（必填）
#   run_time     - 仿真时长，默认 all，可选如 "500us"
#
# 示例:
#   vivado -mode batch -source script_pattern/run_sim.tcl -tclargs ex5/ex5.xpr
#   vivado -mode batch -source script_pattern/run_sim.tcl -tclargs ex5/ex5.xpr 500us
#
# 仿真结果:
#   <工程>.sim/sim_1/behav/xsim/simulate.log
# ============================================================================

if {[llength $argv] < 1} {
    puts "ERROR: Usage: vivado -mode batch -source run_sim.tcl -tclargs <project.xpr> \[run_time\]"
    exit 1
}

set proj_path [lindex $argv 0]
set run_time  "all"
if {[llength $argv] >= 2} { set run_time [lindex $argv 1] }

if {![file exists $proj_path]} {
    puts "ERROR: Project not found: $proj_path"
    exit 1
}

# 仿真目录与日志
set proj_dir [file dirname $proj_path]
set proj_name [file rootname [file tail $proj_path]]
set sim_dir "$proj_dir/$proj_name.sim/sim_1/behav/xsim"
set sim_log "$sim_dir/simulate.log"

puts "=========================================="
puts " Behavioral Simulation"
puts " Project   : $proj_path"
puts " Run       : $run_time"
puts " Sim Dir   : $sim_dir"
puts "=========================================="

# Step 1: 打开工程，生成编译脚本（不执行，Vivado batch spawn 有 PATH 问题）
open_project $proj_path
update_compile_order -fileset sim_1
file mkdir $sim_dir
launch_simulation -scripts_only

# Step 2: 手动跑三步
# Vivado batch mode 的 C spawn 在子进程 PATH 传递上有问题，
# 所以用 Tcl exec 手动跑 compile.bat / elaborate.bat / xsim
cd $sim_dir

# Step 2: 直接调 exe（用正斜杠，xsim 是 cygwin 程序不吃反斜杠）
set TOOLS "D:/AMD_xilinx/2025.2/Vivado/bin/unwrapped/win64.o"
set sim_dir_fwd $sim_dir
set bat_path [file nativename "$sim_dir/_go.bat"]
set fp [open $bat_path w]
puts $fp "@echo off"
puts $fp "\"$TOOLS/xvlog.exe\" --incr --relax -prj \"$sim_dir_fwd/tb_top_vlog.prj\" -log \"$sim_dir_fwd/xvlog.log\""
puts $fp "if errorlevel 1 exit /b 1"
puts $fp "\"$TOOLS/xelab.exe\" --incr --debug typical --relax --mt 2 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip --snapshot $proj_name -log \"$sim_dir_fwd/elaborate.log\" xil_defaultlib.tb_top xil_defaultlib.glbl"
puts $fp "if errorlevel 1 exit /b 1"
puts $fp "echo run $run_time > \"$sim_dir_fwd/tb_top.tcl\""
puts $fp "echo quit >> \"$sim_dir_fwd/tb_top.tcl\""
puts $fp "\"$TOOLS/xsim.exe\" $proj_name -tclbatch \"$sim_dir_fwd/tb_top.tcl\" -log \"$sim_dir_fwd/simulate.log\""
close $fp

puts "--- Compile & Elaborate & Simulate ---"
set sim_result [catch {exec cmd /c $bat_path} sim_output]
if {$sim_output ne ""} { puts $sim_output }

# Step 4: 显示结果
puts ""
puts "=========================================="
puts " Simulation Complete"
puts "=========================================="

if {[file exists $sim_log]} {
    set fp [open $sim_log r]
    set log [read $fp]
    close $fp
    puts ""
    puts "=== Simulation Log ==="
    puts $log
} else {
    puts "WARNING: simulate.log not found"
    # 尝试从 xsim 目录找
    set alt_log [glob -nocomplain "$sim_dir/*.log"]
    if {[llength $alt_log] > 0} {
        puts "Found logs: $alt_log"
    }
}

exit
