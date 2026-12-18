vlib work
vcom -2008 ../src/half_adder.vhd
vcom -2008 ../tb/half_adder_tb.vhd
vcom -2008 ../rtl/half_adder.vhd ../rtl/full_adder.vhd ../tb/full_adder_tb.vhd
vsim -voptargs=+acc work.half_adder_tb work.full_adder_tb
add wave -r /*
run -all
quit -f
