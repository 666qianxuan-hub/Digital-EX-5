@echo off
"D:/AMD_xilinx/2025.2/Vivado/bin/unwrapped/win64.o/xvlog.exe" --incr --relax -prj "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/tb_top_vlog.prj" -log "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/xvlog.log"
if errorlevel 1 exit /b 1
"D:/AMD_xilinx/2025.2/Vivado/bin/unwrapped/win64.o/xelab.exe" --incr --debug typical --relax --mt 2 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip --snapshot ex5 -log "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/elaborate.log" xil_defaultlib.tb_top xil_defaultlib.glbl
if errorlevel 1 exit /b 1
echo run all > "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/tb_top.tcl"
echo quit >> "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/tb_top.tcl"
"D:/AMD_xilinx/2025.2/Vivado/bin/unwrapped/win64.o/xsim.exe" ex5 -tclbatch "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/tb_top.tcl" -log "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.sim/sim_1/behav/xsim/simulate.log"
