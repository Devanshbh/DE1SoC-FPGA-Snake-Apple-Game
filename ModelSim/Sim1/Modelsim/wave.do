onerror {resume}
quietly WaveActivateNextPane {} 0

# Inputs
add wave -noupdate -label CLOCK_50 -radix binary /testbench/CLOCK_50
add wave -noupdate -label KEY -radix binary /testbench/KEY
add wave -noupdate -label draw_EN -radix binary /testbench/draw_EN
add wave -noupdate -label starting_point_x -radix unsigned /testbench/starting_point_x
add wave -noupdate -label starting_point_y -radix unsigned /testbench/starting_point_y
add wave -noupdate -label color -radix binary /testbench/color

# Internal DUT Signals
add wave -noupdate -divider FSM
add wave -noupdate -label draw_x_value_Q -radix binary /testbench/U1/draw_x_value_Q
add wave -noupdate -label prev_draw_state_Y_D -radix binary /testbench/U1/prev_draw_state_Y_D
add wave -noupdate -label current_x -radix unsigned /testbench/U1/current_x
add wave -noupdate -label current_y -radix unsigned /testbench/U1/current_y

# Outputs
add wave -noupdate -divider OUTPUTS
add wave -noupdate -label pixel_x -radix unsigned /testbench/pixel_x
add wave -noupdate -label pixel_y -radix unsigned /testbench/pixel_y
add wave -noupdate -label pixel_color -radix binary /testbench/pixel_color
add wave -noupdate -label pixel_write -radix binary /testbench/pixel_write
add wave -noupdate -label draw_done -radix binary /testbench/draw_done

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
WaveRestoreZoom {0 ps} {1000 ns}
