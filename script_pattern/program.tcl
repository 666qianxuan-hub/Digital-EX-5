# ============================================================================
# FPGA 实验通用烧录脚本
#
# 用法:
#   vivado -mode batch -source program.tcl -tclargs <bitstream_path> [device]
#
# 参数:
#   bitstream_path - .bit 文件路径（必填）
#   device         - 器件名，默认 xc7z020_1（可选）
#
# 示例:
#   vivado -mode batch -source script_pattern/program.tcl -tclargs output/bitstream/top.bit
#   vivado -mode batch -source script_pattern/program.tcl -tclargs top.bit xc7z020_1
# ============================================================================

if {[llength $argv] < 1} {
    puts "ERROR: Usage: vivado -mode batch -source program.tcl -tclargs <bitstream_path> \[device\]"
    exit 1
}

set bit_path [lindex $argv 0]
set device   "xc7z020_1"
if {[llength $argv] >= 2} { set device [lindex $argv 1] }

if {![file exists $bit_path]} {
    puts "ERROR: Bitstream not found: $bit_path"
    exit 1
}

puts "=========================================="
puts " Device Programming"
puts " Bitstream : $bit_path"
puts " Device    : $device"
puts "=========================================="

open_hw_manager
connect_hw_server
open_hw_target
current_hw_device [get_hw_devices $device]
refresh_hw_device -update_hw_probes false [lindex [get_hw_devices $device] 0]
set_property PROBES.FILE {} [get_hw_devices $device]
set_property PROGRAM.FILE $bit_path [get_hw_devices $device]
program_hw_devices [get_hw_devices $device]
refresh_hw_device [lindex [get_hw_devices $device] 0]

puts ""
puts "=========================================="
puts " Programming Complete"
puts "=========================================="
