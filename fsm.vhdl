library ieee;
use ieee.std_logic_1164.all;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity elevator_ctrl is
    generic(num_of_floors : integer := 10);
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
    type    elv_state_type is (stop, moving_up, moving_down);
    subtype floor          is integer range 0 to num_of_floors - 1;

    signal state_reg, state_next       : elv_state_type;
    signal requested_floor, curr_floor : floor; -- curr_floor will be used for the seven-segment

begin
    --state register
    state_set : process(clk, RESET_N) is
    begin
        if RESET_N = '1' then
            state_reg <= stop;
        elsif rising_edge(clk) then
            state_reg <= state_next;
        end if;
    end process state_set;

    -- request handler
    request_handler : process(bn0, bn1, bn2, bn3) is
        variable new_req : integer range 0 to num_of_floors - 1;
    begin
        new_req := to_integer((0 => bn0, 1 => bn1, 2 => bn2, 3 => bn3)); -- decode requested floor

        if (new_req > requested_floor and new_req < curr_floor) or (new_req < requested_floor and new_req > curr_floor) then
            -- if the new request is between the curr_req and the curr_floor, set it as the curr_req.
            requested_floor <= new_req;
        end if;

    end process request_handler;

    timer : process(clk) is
        variable counter : std_logic;
    begin
        if rising_edge(clk) then
            if counter = '0' then
                if state_reg = moving_up then
                    curr_floor <= curr_floor + 1;
                elsif state_reg = moving_down then
                    curr_floor <= curr_floor - 1;
                end if;
                counter := not counter;
            end if;
        end if;
        

    end process timer;

    --output & next_state logic
    unit_control : process(bn0, bn1, bn2, bn3) is
    begin
        mv_up     <= '0';
        mv_dn     <= '0';
        door_open <= '0';

    end process unit_control;

end architecture RTL;
