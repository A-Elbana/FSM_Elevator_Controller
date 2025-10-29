library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity elevator_ctrl_tb is
    generic(num_of_floors : integer := 10);
end elevator_ctrl_tb;

architecture Test of elevator_ctrl_tb is
    component fsm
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
    end component fsm;
    signal clk                    : std_logic := '1';
    signal confirm_input, RESET_N : std_logic;
    signal buttons                : std_logic_vector(3 downto 0);

    signal   mv_up, mv_dn, door_open : std_logic;
    signal   HEX                     : STD_LOGIC_VECTOR(6 downto 0);
    constant CLK_PERIOD              : time := 100 ps;
    -- [DEBUG] CLK_PERIOD is only 100 ps to allow us to use the run 100 ps as one lock cycle in Modelsim.
begin

    fsm_inst : component fsm
        generic map(
            num_of_floors => num_of_floors
        )
        port map(
            clk           => clk,
            sw0           => buttons(0),
            sw1           => buttons(1),
            sw3           => buttons(3),
            sw2           => buttons(2),
            confirm_input => confirm_input,
            RESET_N       => RESET_N,
            mv_up         => mv_up,
            mv_dn         => mv_dn,
            door_open     => door_open,
            HEX0          => Hex,
            HEX3          => open,
            HEX4          => open
        );

    clk <= not clk after CLK_PERIOD / 2;

    test : process is
    begin
        -- [Note]
        -- We have a do file that compiles, simulates, adds necessary waves,
        -- and runs the simulation for this testbench.


        RESET_N       <= '0';           -- active-low reset
        confirm_input <= '1';           -- set confirm high (default button state)
        wait for CLK_PERIOD;
        RESET_N       <= '1';           -- release reset
        buttons       <= "0110";        -- call the 6th floor
        confirm_input <= '0';           -- confirm input
        wait for CLK_PERIOD;
        confirm_input <= '1';
        buttons       <= "0100";        -- call the 4th floor
        wait for CLK_PERIOD;
        confirm_input <= '0';           -- confirm input
        wait for CLK_PERIOD;
        confirm_input <= '1';
        buttons       <= "1000";        -- call the 8th floor
        wait for CLK_PERIOD;
        confirm_input <= '0';           -- confirm input
        wait for CLK_PERIOD;
        confirm_input <= '1';
        buttons       <= "0101";        -- call the 5th floor
        wait for CLK_PERIOD;
        confirm_input <= '0';           -- confirm input
        wait for 14 * CLK_PERIOD;       -- wait until the elevator reaches the 4th floor
        confirm_input <= '1';
        buttons       <= "0010";        -- call the 2nd floor (This should display the controller's ability to preserve direction while going up)
        wait for CLK_PERIOD;
        confirm_input <= '0';           -- confirm input
        wait for 4 * CLK_PERIOD;
        confirm_input <= '1';
        buttons       <= "0000";        -- call the 0th floor
        wait for CLK_PERIOD;
        confirm_input <= '0';           -- confirm input
        wait for 52 * CLK_PERIOD;       -- wait until the elevator reaches the 2nd floor
        confirm_input <= '1';
        buttons       <= "0100";        -- call the 4th floor (This should display the controller's ability to preserve direction while going down)
        wait for CLK_PERIOD;
        confirm_input <= '0';           -- confirm input
        wait;
    end process test;

end architecture Test;
