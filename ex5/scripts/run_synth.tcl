open_project "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.xpr"
update_compile_order -fileset sources_1
reset_run synth_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
puts "SYNTHESIS COMPLETE"
