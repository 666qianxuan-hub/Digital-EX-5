open_project "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/ex5.xpr"
update_compile_order -fileset sources_1

# Synthesis
reset_run synth_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
puts "=== SYNTH DONE ==="

# Implementation
reset_run impl_1
launch_runs impl_1 -jobs 4
wait_on_run impl_1
puts "=== IMPL DONE ==="

# Bitstream
open_run impl_1
set output_dir "D:/course/DigitalDesign1/Experiment/0531ex5/ex5/output/bitstream"
file mkdir $output_dir
write_bitstream -force "$output_dir/top.bit"
puts "=== BITSTREAM DONE ==="
