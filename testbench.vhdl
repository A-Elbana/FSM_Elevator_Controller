library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity test_bench is
    generic(num_of_floors : integer := 10);
end test_bench;

architecture Test of test_bench is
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
    signal clk                    : std_logic := '0';
    signal confirm_input, RESET_N : std_logic;
    signal buttons                : std_logic_vector(3 downto 0);

    signal   mv_up, mv_dn, door_open : std_logic;
    signal   HEX                     : STD_LOGIC_VECTOR(6 downto 0);
    constant CLK_PERIOD              : time := 100 ps;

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
        RESET_N       <= '1';
        confirm_input <= '0';
        wait for CLK_PERIOD;
        RESET_N       <= '0';
        buttons       <= "0110";
        confirm_input <= '1';
        wait for CLK_PERIOD;

        confirm_input <= '0';
        buttons       <= "0100";

        wait for CLK_PERIOD;

        confirm_input <= '1';

        wait for CLK_PERIOD;
        confirm_input <= '0';
        buttons       <= "1000";
        wait for CLK_PERIOD;

        confirm_input <= '1';

        wait for CLK_PERIOD;
        confirm_input <= '0';
        buttons       <= "0101";
        wait for CLK_PERIOD;
        confirm_input <= '1';
        wait for 15 * CLK_PERIOD;
        confirm_input <= '0';
        buttons       <= "0010";
        wait for CLK_PERIOD;
        confirm_input <= '1';
        wait for 4 * 15 * CLK_PERIOD;
        confirm_input <= '0';
        buttons       <= "0000";
        wait for CLK_PERIOD;
        confirm_input <= '1';
        wait;
    end process test;

end architecture Test;
