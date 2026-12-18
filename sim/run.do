vlib work
vcom -2008 ../src/half_adder.vhd
vcom -2008 ../tb/half_adder_tb.vhd
vsim -voptargs=+acc work.half_adder_tb
add wave -r /*
run -all
