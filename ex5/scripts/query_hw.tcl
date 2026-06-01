# ============================================================================
# Query hardware devices connected to the system
# ============================================================================

puts "=== Connecting to hardware server ==="
open_hw_manager
connect_hw_server -allow_non_jtag

puts "Hardware targets:"
puts [get_hw_targets]

# Open the first target
current_hw_target [get_hw_targets *]
open_hw_target

puts "Devices on target:"
puts [get_hw_devices]
puts ""

# Get device properties
set devices [get_hw_devices *]
puts "Number of devices found: [llength $devices]"
foreach dev $devices {
    puts "  Device: $dev"
    puts "  NAME:  [get_property NAME $dev]"
    puts "  PART:  [get_property PART $dev]"
}

puts ""
puts "=== Done ==="

disconnect_hw_server localhost:3121
close_hw_manager
