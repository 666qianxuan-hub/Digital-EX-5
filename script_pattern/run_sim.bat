@echo off
REM ============================================================================
REM FPGA 实验仿真包装脚本 (Windows)
REM 自动设置 xvlog/xelab/xsim 的 PATH，然后调用 Vivado 跑仿真
REM
REM 用法:
REM   run_sim.bat <project.xpr> [run_time]
REM
REM 示例:
REM   run_sim.bat ex5\ex5.xpr 1ms
REM ============================================================================
setlocal

REM 修改为你的 Vivado 安装路径
set VIVADO_DIR=D:\AMD_xilinx\2025.2\Vivado

call "%VIVADO_DIR%\settings64.bat"
set "PATH=%VIVADO_DIR%\bin\unwrapped\win64.o;%PATH%"

set SCRIPT_DIR=%~dp0
"%VIVADO_DIR%\bin\vivado.bat" -mode batch -source "%SCRIPT_DIR%run_sim.tcl" -tclargs %*

endlocal
