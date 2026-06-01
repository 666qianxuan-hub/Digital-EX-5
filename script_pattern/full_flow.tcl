# ============================================================================
# FPGA 实验一条龙脚本：综合 → 实施 → 比特流
#
# 用法:
#   vivado -mode batch -source full_flow.tcl -tclargs <project.xpr> [jobs] [output_dir]
#
# 示例:
#   vivado -mode batch -source script_pattern/full_flow.tcl -tclargs ex5/ex5.xpr 4
#
# 任一阶段失败则中止。
# ============================================================================

if {[llength $argv] < 1} {
    puts "ERROR: Usage: vivado -mode batch -source full_flow.tcl -tclargs <project.xpr> \[jobs\] \[output_dir\]"
    exit 1
}

set proj_path  [lindex $argv 0]
set jobs 4
set output_dir ""
if {[llength $argv] >= 2} { set jobs       [lindex $argv 1] }
if {[llength $argv] >= 3} { set output_dir [lindex $argv 2] }

if {![file exists $proj_path]} {
    puts "ERROR: Project not found: $proj_path"
    exit 1
}

if {$output_dir eq ""} {
    set output_dir "[file dirname $proj_path]/output/bitstream"
}

set script_dir "[file dirname [info script]]"

# ---- 1. Synthesis ----
puts ""
puts "############################################################################"
puts "#  STAGE 1/3: SYNTHESIS"
puts "############################################################################"

set synth_cmd [list source "$script_dir/run_synth.tcl"]
set synth_cmd [concat $synth_cmd $argv]

open_project $proj_path
update_compile_order -fileset sources_1
if {[get_runs synth_1] ne ""} { reset_run synth_1 }
launch_runs synth_1 -jobs $jobs
wait_on_run synth_1
puts "SYNTHESIS: PASSED"

# ---- 2. Implementation ----
puts ""
puts "############################################################################"
puts "#  STAGE 2/3: IMPLEMENTATION"
puts "############################################################################"

if {[get_runs impl_1] ne ""} { reset_run impl_1 }
launch_runs impl_1 -jobs $jobs
wait_on_run impl_1

open_run impl_1
puts "--- Timing Summary ---"
report_timing_summary
puts "IMPLEMENTATION: PASSED"

# ---- 3. Bitstream ----
puts ""
puts "############################################################################"
puts "#  STAGE 3/3: BITSTREAM"
puts "############################################################################"

file mkdir $output_dir
set bit_path "$output_dir/top.bit"
write_bitstream -force $bit_path

puts ""
puts "================================================================="
puts " FULL FLOW COMPLETE"
puts " Bitstream: $bit_path"
puts "================================================================="
