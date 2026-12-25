
onerror {resume}
quietly WaveActivateNextPane {} 0

# Inputs
add wave -noupdate -label CLOCK_50 -radix binary /testbench/CLOCK_50
add wave -noupdate -label KEY -radix binary /testbench/KEY
add wave -noupdate -label generate_food_EN -radix binary /testbench/generate_food_EN

# LFSR Internal Signals
add wave -noupdate -divider LFSR
add wave -noupdate -label output_temp_x -radix unsigned /testbench/U1/output_temp_x
add wave -noupdate -label output_temp_y -radix unsigned /testbench/U1/output_temp_y

# Final Outputs
add wave -noupdate -divider OUTPUTS
add wave -noupdate -label output_x -radix unsigned /testbench/output_x
add wave -noupdate -label output_y -radix unsigned /testbench/output_y

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {10000 ps} 0}
quietly wave cursor active 1

configure wave -namecolwidth 180
configure wave -valuecolwidth 80
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns

update
WaveRestoreZoom {0 ps} {600 ns}
