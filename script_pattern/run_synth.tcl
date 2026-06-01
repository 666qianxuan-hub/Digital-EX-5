# ============================================================================
# FPGA 实验通用综合脚本
#
# 用法:
#   vivado -mode batch -source run_synth.tcl -tclargs <project.xpr> [jobs]
#
# 参数:
#   project.xpr  - Vivado 工程文件路径（必填）
#   jobs         - 并行线程数，默认 4（可选）
#
# 示例:
#   vivado -mode batch -source script_pattern/run_synth.tcl -tclargs ex5/ex5.xpr 8
# ============================================================================

if {[llength $argv] < 1} {
    puts "ERROR: Usage: vivado -mode batch -source run_synth.tcl -tclargs <project.xpr> \[jobs\]"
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
puts " Synthesis"
puts " Project : $proj_path"
puts " Jobs    : $jobs"
puts "=========================================="

open_project $proj_path
update_compile_order -fileset sources_1

# 如果 synth_1 已存在就 reset
if {[get_runs synth_1] ne ""} { reset_run synth_1 }

puts "Running synthesis..."
launch_runs synth_1 -jobs $jobs
wait_on_run synth_1

puts ""
puts "=========================================="
puts " Synthesis Complete"
puts "=========================================="

# 检查关键告警
set log_file "[file dirname $proj_path]/[file rootname [file tail $proj_path]].runs/synth_1/runme.log"
if {[file exists $log_file]} {
    set fp [open $log_file r]
    set content [read $fp]
    close $fp
    set warns 0
    set crits 0
    foreach line [split $content "\n"] {
        if {[string match "*CRITICAL WARNING*" $line]} { incr crits }
        if {[string match "*WARNING*" $line] && ![string match "*Board 49-26*" $line] && ![string match "*board_part*" $line]} { incr warns }
    }
    puts "$crits Critical Warnings, ~$warns Warnings (excl. board noise)"
} else {
    puts "(No synthesis log found at $log_file)"
}
