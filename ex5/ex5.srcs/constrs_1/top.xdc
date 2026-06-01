## ============================================================
## Clock: 50MHz on U18 (Bank 34, 3.3V)
## ============================================================
set_property PACKAGE_PIN U18 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 20.000 -name sys_clk -waveform {0 10} [get_ports clk]

## ============================================================
## Reset: PL_KEY2 on N16 (Bank 35, active low, 3.3V)
## ============================================================
set_property PACKAGE_PIN N16 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

## ============================================================
## DIP Switches via J10 connector (Bank 34, 3.3V)
## sw[7:4] = A[3:0], sw[3:0] = B[3:0]
## ============================================================
set_property PACKAGE_PIN W18 [get_ports {sw[7]}]
set_property PACKAGE_PIN P14 [get_ports {sw[6]}]
set_property PACKAGE_PIN Y16 [get_ports {sw[5]}]
set_property PACKAGE_PIN V15 [get_ports {sw[4]}]
set_property PACKAGE_PIN W14 [get_ports {sw[3]}]
set_property PACKAGE_PIN N17 [get_ports {sw[2]}]
set_property PACKAGE_PIN U14 [get_ports {sw[1]}]
set_property PACKAGE_PIN P15 [get_ports {sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports -filter {name =~ sw*}]

## ============================================================
## PL_KEY1 on N15 (Bank 35, Sel increment, active low, 3.3V)
## ============================================================
set_property PACKAGE_PIN N15 [get_ports key1]
set_property IOSTANDARD LVCMOS33 [get_ports key1]

## ============================================================
## 7-Segment Display via J11 connector (Bank 35, 3.3V)
## Digit select (active low): dig[0]=leftmost...dig[7]=rightmost
## ============================================================
set_property PACKAGE_PIN F17 [get_ports {dig[0]}]
set_property PACKAGE_PIN F20 [get_ports {dig[1]}]
set_property PACKAGE_PIN G20 [get_ports {dig[2]}]
set_property PACKAGE_PIN H18 [get_ports {dig[3]}]
set_property PACKAGE_PIN L20 [get_ports {dig[4]}]
set_property PACKAGE_PIN M20 [get_ports {dig[5]}]
set_property PACKAGE_PIN K18 [get_ports {dig[6]}]
set_property PACKAGE_PIN J19 [get_ports {dig[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports -filter {name =~ dig*}]

## ============================================================
## Segment lines: seg={dp,g,f,e,d,c,b,a}, active high, 3.3V
## ============================================================
set_property PACKAGE_PIN F16 [get_ports {seg[0]}]
set_property PACKAGE_PIN F19 [get_ports {seg[1]}]
set_property PACKAGE_PIN G19 [get_ports {seg[2]}]
set_property PACKAGE_PIN J18 [get_ports {seg[3]}]
set_property PACKAGE_PIN L19 [get_ports {seg[4]}]
set_property PACKAGE_PIN M19 [get_ports {seg[5]}]
set_property PACKAGE_PIN K17 [get_ports {seg[6]}]
set_property PACKAGE_PIN K19 [get_ports {seg[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports -filter {name =~ seg*}]
