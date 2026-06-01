# ============================================================================
# FPGA 实验通用比特流生成脚本
#
# 用法:
#   vivado -mode batch -source gen_bitstream.tcl -tclargs <project.xpr> [output_dir]
#
# 参数:
#   project.xpr - Vivado 工程文件路径（必填）
#   output_dir  - .bit 输出目录，默认 <project_dir>/output/bitstream（可选）
#
# 示例:
#   vivado -mode batch -source script_pattern/gen_bitstream.tcl -tclargs ex5/ex5.xpr
#   vivado -mode batch -source script_pattern/gen_bitstream.tcl -tclargs ex5/ex5.xpr D:/my_output
# ============================================================================

if {[llength $argv] < 1} {
    puts "ERROR: Usage: vivado -mode batch -source gen_bitstream.tcl -tclargs <project.xpr> \[output_dir\]"
    exit 1
}

set proj_path  [lindex $argv 0]
set output_dir ""
if {[llength $argv] >= 2} { set output_dir [lindex $argv 1] }

if {![file exists $proj_path]} {
    puts "ERROR: Project not found: $proj_path"
    exit 1
}

# 默认输出到工程目录下的 output/bitstream
if {$output_dir eq ""} {
    set output_dir "[file dirname $proj_path]/output/bitstream"
}

puts "=========================================="
puts " Bitstream Generation"
puts " Project : $proj_path"
puts " Output  : $output_dir"
puts "=========================================="

open_project $proj_path
open_run impl_1

file mkdir $output_dir
set bit_path "$output_dir/top.bit"
write_bitstream -force $bit_path

puts ""
puts "=========================================="
puts " Bitstream Ready"
puts "   $bit_path"
puts "=========================================="
