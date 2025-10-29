vcom elevator_ctrl_tb.vhdl
vsim -gui work.elevator_ctrl_tb(Test)
radix hexadecimal
add wave -position insertpoint  \
sim:/elevator_ctrl_tb/clk \
sim:/elevator_ctrl_tb/RESET_N \
sim:/elevator_ctrl_tb/mv_up \
sim:/elevator_ctrl_tb/mv_dn \
sim:/elevator_ctrl_tb/door_open \
sim:/elevator_ctrl_tb/buttons \
sim:/elevator_ctrl_tb/confirm_input \
sim:/elevator_ctrl_tb/fsm_inst/requested_floor \
sim:/elevator_ctrl_tb/fsm_inst/curr_floor \
sim:/elevator_ctrl_tb/fsm_inst/clk_enable \
sim:/elevator_ctrl_tb/fsm_inst/requests
run 15 ns
wave zoom range 0ns 12ns