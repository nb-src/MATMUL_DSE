vlib work
vcom -2008 ../src/half_adder.vhd
vcom -2008 ../tb/half_adder_tb.vhd
vcom -2008 ../src/half_adder.vhd ../src/full_adder.vhd ../tb/full_adder_tb.vhd
vcom -2008 ../src/half_adder.vhd ../src/full_adder.vhd ../src/adder16.vhd ../tb/adder16_tb.vhd
vcom -2008 ../src/half_adder.vhd ../src/full_adder.vhd ../src/adder16.vhd ../src/mult16.vhd ../tb/mult16_tb.vhd
vsim -voptargs=+acc work.half_adder_tb work.full_adder_tb work.adder16_tb  work.mult16_tb
add wave -r /*
run -all
quit -f
