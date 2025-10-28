vcom testbench.vhdl
vsim -gui work.test_bench(Test)
radix hexadecimal
add wave -position insertpoint  \
sim:/test_bench/clk \
sim:/test_bench/RESET_N \
sim:/test_bench/mv_up \
sim:/test_bench/mv_dn \
sim:/test_bench/door_open \
sim:/test_bench/buttons \
sim:/test_bench/confirm_input \
sim:/test_bench/fsm_inst/requested_floor \
sim:/test_bench/fsm_inst/curr_floor \
sim:/test_bench/fsm_inst/clk_enable \
sim:/test_bench/fsm_inst/requests
run 50 ns
wave zoom range 0ns 12ns