# Run behavioral simulation
set proj_dir "D:/course/DigitalDesign1/Experiment/0531ex5/ex5"
open_project $proj_dir/ex5.xpr
update_compile_order -fileset sim_1
launch_simulation
run 500us
close_sim
puts "SIMULATION DONE"
