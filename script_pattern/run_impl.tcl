# ============================================================================
# FPGA 实验通用实施脚本 (Place & Route)
#
# 用法:
#   vivado -mode batch -source run_impl.tcl -tclargs <project.xpr> [jobs]
#
# 示例:
#   vivado -mode batch -source script_pattern/run_impl.tcl -tclargs ex5/ex5.xpr 8
# ============================================================================

if {[llength $argv] < 1} {
    puts "ERROR: Usage: vivado -mode batch -source run_impl.tcl -tclargs <project.xpr> \[jobs\]"
    exit 1
}

set proj_path [lindex $argv 0]
set jobs 4
if {[llength $argv] >= 2} { set jobs [lindex $argv 1] }

if {![file exists $proj_path]} {
    puts "ERROR: Project not found: $proj_path"
    exit 1
}

puts "=========================================="
puts " Implementation (Place & Route)"
puts " Project : $proj_path"
puts " Jobs    : $jobs"
puts "=========================================="

open_project $proj_path

if {[get_runs impl_1] ne ""} { reset_run impl_1 }

launch_runs impl_1 -jobs $jobs
wait_on_run impl_1

puts ""
puts "=========================================="
puts " Implementation Complete"
puts "=========================================="

# 时序摘要
open_run impl_1
puts ""
puts "--- Timing Summary ---"
report_timing_summary

puts ""
puts "--- Utilization ---"
report_utilization
