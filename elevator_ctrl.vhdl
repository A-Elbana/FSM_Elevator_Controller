library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity fsm is
    generic(num_of_floors : integer := 10);
    port(
        clk           : in  std_logic;
        sw0           : in  std_logic;
        sw1           : in  std_logic;
        sw2           : in  std_logic;
        sw3           : in  std_logic;
        confirm_input : in  std_logic;
        RESET_N       : in  std_logic;
        mv_up         : out std_logic;
        mv_dn         : out std_logic;
        door_open     : out std_logic;
        HEX0          : out STD_LOGIC_VECTOR(6 downto 0);
        HEX3          : out STD_LOGIC_VECTOR(6 downto 0);
        HEX4          : out STD_LOGIC_VECTOR(6 downto 0)
    );
end entity fsm;

architecture RTL of fsm is
    component BCD7Seg
        port(
            a   : in  STD_LOGIC_VECTOR(3 downto 0);
            HEX : out STD_LOGIC_VECTOR(6 downto 0)
        );
    end component BCD7Seg;

    type     elv_state_type                                     is (STOP, UP, DOWN);
    subtype  floor                                              is integer range 0 to num_of_floors - 1;
    signal   state_reg, state_next                              : elv_state_type                               := STOP;
    signal   state_prev                                         : elv_state_type                               := UP;
    signal   requested_floor                                    : floor                                        := 0;
    signal   curr_floor                                         : floor                                        := 0;
    signal   clk_enable                                         : std_logic                                    := '0';
    signal   requests                                           : std_logic_vector(num_of_floors - 1 downto 0) := (others => '0');
    signal   request_floor_vector, curr_floor_vector, sw_vector : std_logic_vector(3 downto 0);
    constant CLK_FREQ                                           : integer                                      := 2;
    -- [DEBUG] CLK_FREQ is only 2 when debugging but is reverted back to 50e6 when testing on the De1-SoC.

begin

    --state register
    state_set : process(clk, RESET_N) is
    begin
        if RESET_N = '0' then
            state_reg <= STOP;
        elsif rising_edge(clk) then
            if clk_enable = '1' then
                state_reg <= state_next;
                case state_reg is
                    when STOP =>
                        null;
                    when UP =>
                        curr_floor <= curr_floor + 1;
                        state_prev <= UP;
                    when DOWN =>
                        curr_floor <= curr_floor - 1;
                        state_prev <= DOWN;
                end case;
            end if;
        end if;
    end process state_set;

    -- request resolver
    request_resolver : process(clk, RESET_N) is
        variable requests_var : std_logic_vector(num_of_floors - 1 downto 0) := (others => '0');
        variable next_request : integer range 0 to num_of_floors - 1;
        variable input_bns    : std_logic_vector(3 downto 0)                 := "0000";
        variable min_dist     : integer range 0 to num_of_floors             := num_of_floors;
        variable dist         : integer range 0 to num_of_floors;

    begin
        if RESET_N = '0' then
            requests_var    := (others => '0');
            requested_floor <= curr_floor;

        elsif rising_edge(clk) then
            if confirm_input = '0' then
                input_bns                                     := sw3 & sw2 & sw1 & sw0;
                requests_var(to_integer(unsigned(input_bns))) := '1';

            end if;

            requests_var(curr_floor) := '0';

            if confirm_input = '0' or state_reg = STOP then
                next_request := curr_floor;

                -- if the elevator was moving up, find a higher floor to preserve direction.
                if state_prev = UP then
                    for i in num_of_floors - 1 downto 0 loop
                        if i >= (curr_floor + 1) then
                            if requests_var(i) = '1' then
                                next_request := i;
                            end if;
                        end if;

                    end loop;
                end if;

                -- if the elevator was moving down, find a lower floor to preserve direction.
                if state_prev = DOWN then
                    for i in 0 to num_of_floors - 1 loop
                        if i <= (curr_floor - 1) then
                            if requests_var(i) = '1' then
                                next_request := i;
                            end if;
                        end if;
                    end loop;
                end if;

                -- if the elevator has no more floors in the same direction as before, find the closest floor.
                if next_request = curr_floor then
                    min_dist := num_of_floors;
                    for i in 0 to num_of_floors - 1 loop
                        if requests_var(i) = '1' then
                            if curr_floor > i then
                                dist := curr_floor - i;
                            else
                                dist := i - curr_floor;
                            end if;

                            if dist < min_dist then
                                min_dist     := dist;
                                next_request := i;
                            end if;
                        end if;
                    end loop;
                end if;
                requested_floor <= next_request;
            end if;

        end if;
        requests <= requests_var;
    end process request_resolver;

    timer : process(clk) is
        variable counter : integer range 0 to (2 * CLK_FREQ);
    begin
        if rising_edge(clk) then
            if counter = ((2 * CLK_FREQ) - 1) then
                clk_enable <= '1';
                counter    := 0;
            else
                clk_enable <= '0';
                counter    := counter + 1;
            end if;

        end if;
    end process timer;

    -- output & next_state logic
    unit_control : process(requested_floor, curr_floor, state_reg) is
    begin
        mv_up     <= '0';
        mv_dn     <= '0';
        door_open <= '0';
        case state_reg is
            when STOP =>
                door_open <= '1';
                if requested_floor > curr_floor then
                    state_next <= UP;
                elsif requested_floor < curr_floor then
                    state_next <= DOWN;
                else
                    state_next <= STOP;
                end if;
            when UP =>
                mv_up <= '1';
                if requested_floor = (curr_floor + 1) or curr_floor = num_of_floors - 1 then
                    state_next <= STOP;
                end if;

            when DOWN =>
                mv_dn <= '1';
                if requested_floor = (curr_floor - 1) or curr_floor = 0 then
                    state_next <= STOP;
                end if;
        end case;

    end process unit_control;
    sw_vector <= sw3 & sw2 & sw1 & sw0;

    curr_floor_vector    <= std_logic_vector(to_unsigned(curr_floor, integer(ceil(log2(real(num_of_floors))))));
    -- [DEBUG] curr_floor_vector used to show the current input on 7Seg.
    request_floor_vector <= std_logic_vector(to_unsigned(requested_floor, integer(ceil(log2(real(num_of_floors))))));
    -- [DEBUG] request_floor_vector used to show the current destination floor on 7Seg.
    BCD7Seg_inst : BCD7Seg
        port map(
            a   => curr_floor_vector,
            HEX => HEX0
        );
    BCD7Seg_inst_input : BCD7Seg
        port map(
            a   => sw_vector,
            HEX => HEX3                 -- [DEBUG] 7Seg to show the current input.
        );
    BCD7Seg_inst_requested : BCD7Seg
        port map(
            a   => request_floor_vector,
            HEX => HEX4                 -- [DEBUG] 7Seg to show the current destination floor.
        );
end architecture RTL;
