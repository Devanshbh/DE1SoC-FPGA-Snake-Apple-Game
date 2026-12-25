#stop any currently running simulation
quit -sim
# creating a default "work" library
vlib work;
#compile the verilog source code in the parent folder
vlog ../snakegame.v
#compile the Verilog code in the testbench.v file
vlog testbench.v
# start the Simulator, including some libraries that may be needed
vsim work.testbench -Lf 220model -Lf altera_mf_ver -Lf verilog
# show waveforms specified in wave.do
do wave.do
# advance the simulation the desired amount of time
run 1000 ns
