# Stop current simulation
quit -sim
# Create work library
vlib work
# Compile game modules
vlog ../snakegame.v
# Compile VGA modules
vlog ../vga_address_translator.v
vlog ../vga_controller.v
vlog ../vga_pll.v
vlog ../vga_adapter.v
# Compile testbench
vlog testbench.v
# Start simulation
vsim work.testbench -Lf 220model -Lf altera_mf_ver -Lf verilog
# Load waveform configuration
do wave.do
# Run simulation
run 2000 ns
