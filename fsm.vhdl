
library ieee;
use ieee.std_logic_1164.all;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity elevator_ctrl is
    port(
        clk       : in  std_logic;
        bn0       : in  std_logic;
        bn1       : in  std_logic;
        bn2       : in  std_logic;
        bn3       : in  std_logic;
        RESET_N   : in  std_logic;
        mv_up     : out std_logic;
        mv_dn     : out std_logic;
        door_open : out std_logic
    );
end entity elevator_ctrl;

architecture RTL of elevator_ctrl is
    type   elv_state_type        is (idle_close, idle_open, moving_up, moving_down);
    signal state_reg, state_next : elv_state_type;
begin
    --state register
    state_set : process(clk, RESET_N) is
    begin
        if RESET_N = '1' then
            state_reg <= idle_close;
        elsif rising_edge(clk) then
            state_reg <= state_next;
        end if;
    end process state_set;

    --output & next_state logic
    Logic : process(bn0, bn1, bn2, bn3) is
    begin
        mv_up     <= '0';
        mv_dn     <= '0';
        door_open <= '0';
    end process Logic;

end architecture RTL;
