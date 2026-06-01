# ============================================================================
# Setup Vivado project: add sources, simulation files, constraints
# Usage: vivado -mode batch -source scripts/setup.tcl
# ============================================================================

set proj_dir "D:/course/DigitalDesign1/Experiment/0531ex5/ex5"
set src_dir  "$proj_dir/ex5.srcs"

puts "Opening project: $proj_dir/ex5.xpr"
open_project $proj_dir/ex5.xpr

# Set source management to manual
set_property source_mgmt_mode None [current_project]

# Add design sources
puts "Adding design sources..."
add_files -norecurse [glob $src_dir/sources_1/new/*.v]

# Set top module
set_property top top [current_fileset]

# Add simulation files
puts "Adding simulation files..."
add_files -norecurse -fileset sim_1 [glob $src_dir/sim_1/*.v]
set_property top tb_top [get_filesets sim_1]

# Add constraints
puts "Adding constraints..."
add_files -norecurse -fileset constrs_1 [glob $src_dir/constrs_1/*.xdc]

# Update compile order
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "Project setup complete!"
puts "Sources: [get_files -filter {FILE_TYPE == Verilog}]"
puts "Sim:     [get_files -of [get_filesets sim_1]]"
puts "Constrs: [get_files -of [get_filesets constrs_1]]"

close_project
puts "Done!"
