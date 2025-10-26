library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity elevator_ctrl is
    generic(num_of_floors : integer := 10);
    port(
        clk           : in  std_logic;
        bn0           : in  std_logic;
        bn1           : in  std_logic;
        bn2           : in  std_logic;
        bn3           : in  std_logic;
        confirm_input : in  std_logic;
        RESET_N       : in  std_logic;
        mv_up         : out std_logic;
        mv_dn         : out std_logic;
        door_open     : out std_logic;
        HEX           : out STD_LOGIC_VECTOR(6 downto 0)
    );
end entity elevator_ctrl;

architecture RTL of elevator_ctrl is
    component BCD7Seg
        port(
            a   : in  STD_LOGIC_VECTOR(3 downto 0);
            HEX : out STD_LOGIC_VECTOR(6 downto 0)
        );
    end component BCD7Seg;

    type     elv_state_type              is (stop, moving_up, moving_down);
    subtype  floor                       is integer range 0 to num_of_floors - 1;
    signal   state_reg, state_next       : elv_state_type;
    signal   requested_floor, curr_floor : floor     := 0; -- curr_floor will be used for the seven-segment
    signal   clk_enable                  : std_logic := '0';
    signal   requests                    : std_logic_vector(num_of_floors - 1 downto 0);
    signal   curr_floor_vector           : std_logic_vector(integer(ceil(log2(real(num_of_floors)))) - 1 downto 0);
    constant CLK_FREQ                  : integer   := 10;

begin

    --state register
    state_set : process(clk, RESET_N) is
    begin
        if RESET_N = '1' then
            state_reg <= stop;
        elsif rising_edge(clk) then
            if clk_enable = '1' then
                state_reg <= state_next;
            end if;
        end if;
    end process state_set;

    -- request resolver
    request_resolver : process(confirm_input, state_reg, RESET_N) is
        variable requests_var : std_logic_vector(num_of_floors - 1 downto 0);
        variable min_dist     : integer range 0 to num_of_floors := num_of_floors;
        variable dist         : integer range 0 to num_of_floors;
        variable next_request : integer range 0 to num_of_floors - 1;
        variable input_bns : std_logic_vector(integer(ceil(log2(real(num_of_floors)))) - 1 downto 0) := "0000";

    begin
        if rising_edge(confirm_input) then
            input_bns := bn3 & bn2 & bn1 & bn0;
        end if;
        
        if RESET_N'event then
            if RESET_N = '1' then
                requests_var    := (others => '0');
                requests        <= requests_var;
                requested_floor <= 0;
            end if;
        end if;

        requests_var := requests;

        if state_reg'event then
            requests_var(curr_floor) := '0';
            requests                 <= requests_var;
        end if;

        if rising_edge(confirm_input) then
            requests_var(to_integer(unresolved_unsigned(input_bns))) := '1';
            requests                                                <= requests_var;
        end if;

        if rising_edge(confirm_input) or state_reg'event then

            if state_reg = moving_up then
                if curr_floor < num_of_floors - 1 then
                    for i in curr_floor + 1 to num_of_floors - 1 loop
                        if requests_var(i) = '1' then
                            requested_floor <= i;
                            exit;
                        end if;
                    end loop;
                end if;

            elsif state_reg = moving_down then
                if curr_floor > 0 then
                    for i in curr_floor - 1 downto 0 loop
                        if requests_var(i) = '1' then
                            requested_floor <= i;
                            exit;
                        end if;
                    end loop;
                end if;
            else
                next_request := requested_floor;
                min_dist     := num_of_floors;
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

                requested_floor <= next_request;
            end if;

        end if;
    end process request_resolver;

    timer : process(clk) is
        variable counter : integer range 0 to (2 * CLK_FREQ) - 1;
    begin
        if rising_edge(clk) then
            if counter = (2 * CLK_FREQ) - 1 then
                clk_enable <= '1';
                counter    := 0;
            else
                clk_enable <= '0';
                counter    := counter + 1;
            end if;

        end if;
    end process timer;

    curr_floor_process : process(clk) is
    begin
        if rising_edge(clk) then
            if clk_enable = '1' then
                case state_reg is
                    when stop =>
                        null;
                    when moving_up =>
                        curr_floor <= curr_floor + 1;
                    when moving_down =>
                        curr_floor <= curr_floor - 1;
                end case;
            end if;
        end if;
    end process curr_floor_process;

    -- output & next_state logic
    unit_control : process(requested_floor, curr_floor, state_reg) is
    begin
        mv_up     <= '0';
        mv_dn     <= '0';
        door_open <= '0';
        case state_reg is
            when stop =>
                door_open <= '1';
                if requested_floor > curr_floor then
                    state_next <= moving_up;
                elsif requested_floor < curr_floor then
                    state_next <= moving_down;
                else
                    state_next <= stop;
                end if;
            when moving_up =>
                mv_up <= '1';
                if requested_floor = curr_floor + 1 then
                    state_next <= stop;
                end if;

            when moving_down =>
                mv_dn <= '1';
                if requested_floor = curr_floor - 1 then
                    state_next <= stop;
                end if;
        end case;

    end process unit_control;

    curr_floor_vector <= std_logic_vector(to_unsigned(curr_floor, integer(ceil(log2(real(num_of_floors))))));
    BCD7Seg_inst : BCD7Seg
        port map(
            a   => curr_floor_vector,
            HEX => HEX
        );

end architecture RTL;
