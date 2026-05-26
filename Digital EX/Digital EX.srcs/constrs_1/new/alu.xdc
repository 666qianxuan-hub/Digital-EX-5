# ALU 数码管版本实验约束文件 XDC

# =========================================================================
# 系统时钟与复位
# =========================================================================
set_property PACKAGE_PIN U18 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

set_property PACKAGE_PIN N15 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

# =========================================================================
# 输入设备 1：拨码开关扩展板 (插在 J10 扩展口)
# 作用：提供操作数 A[3:0] 和 B[3:0]
# =========================================================================
set_property IOSTANDARD LVCMOS33 [get_ports {sw_A[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw_B[*]}]

# 操作数 A[3:0] -> 映射至 J10 上的 SW7 ~ SW4
set_property PACKAGE_PIN W18 [get_ports {sw_A[3]}]  
set_property PACKAGE_PIN P14 [get_ports {sw_A[2]}]  
set_property PACKAGE_PIN Y16 [get_ports {sw_A[1]}]  
set_property PACKAGE_PIN V15 [get_ports {sw_A[0]}]  

# 操作数 B[3:0] -> 映射至 J10 上的 SW3 ~ SW0
set_property PACKAGE_PIN W14 [get_ports {sw_B[3]}]  
set_property PACKAGE_PIN N17 [get_ports {sw_B[2]}]  
set_property PACKAGE_PIN U14 [get_ports {sw_B[1]}]  
set_property PACKAGE_PIN P15 [get_ports {sw_B[0]}]  

# =========================================================================
# 输入设备 2：黑金开发板核心板 PL 按键
# 作用：提供运算功能选择 pl_key[2:0] 替代Sel (KEY4, KEY3, KEY2)
# =========================================================================
set_property IOSTANDARD LVCMOS33 [get_ports {pl_key[*]}]
set_property PACKAGE_PIN N16 [get_ports {pl_key[2]}] 
set_property PACKAGE_PIN T17 [get_ports {pl_key[1]}] 
set_property PACKAGE_PIN R17 [get_ports {pl_key[0]}] 

# =========================================================================
# 输出设备：矩阵键盘数码管扩展板 (插在 J11 扩展口) 
# 作用：显示 操作数和 ALU结果 
# =========================================================================
set_property IOSTANDARD LVCMOS33 [get_ports {seg_sel[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg_data[*]}]

# 数码管位选: dig8~dig1
set_property PACKAGE_PIN J19 [get_ports {seg_sel[7]}]
set_property PACKAGE_PIN K18 [get_ports {seg_sel[6]}]
set_property PACKAGE_PIN M20 [get_ports {seg_sel[5]}]
set_property PACKAGE_PIN L20 [get_ports {seg_sel[4]}]
set_property PACKAGE_PIN H18 [get_ports {seg_sel[3]}]
set_property PACKAGE_PIN G20 [get_ports {seg_sel[2]}]
set_property PACKAGE_PIN F20 [get_ports {seg_sel[1]}]
set_property PACKAGE_PIN F17 [get_ports {seg_sel[0]}]

# 数码管段选: {dp, g, f, e, d, c, b, a}
set_property PACKAGE_PIN K19 [get_ports {seg_data[7]}]
set_property PACKAGE_PIN K17 [get_ports {seg_data[6]}]
set_property PACKAGE_PIN M19 [get_ports {seg_data[5]}]
set_property PACKAGE_PIN L19 [get_ports {seg_data[4]}]
set_property PACKAGE_PIN J18 [get_ports {seg_data[3]}]
set_property PACKAGE_PIN G19 [get_ports {seg_data[2]}]
set_property PACKAGE_PIN F19 [get_ports {seg_data[1]}]
set_property PACKAGE_PIN F16 [get_ports {seg_data[0]}]

# =========================================================================
# 矩阵键盘 LED 指示灯 (插在 J11) - 用于显示 Sel 模式
# =========================================================================
set_property IOSTANDARD LVCMOS33 [get_ports {led_mode[*]}]
# led1 ~ led3 用于指示 Sel[0] ~ Sel[2]
set_property PACKAGE_PIN G15 [get_ports {led_mode[0]}]
set_property PACKAGE_PIN H17 [get_ports {led_mode[1]}]
set_property PACKAGE_PIN G18 [get_ports {led_mode[2]}]

