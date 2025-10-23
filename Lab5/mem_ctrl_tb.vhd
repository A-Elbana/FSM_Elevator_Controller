library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mem_ctrl_tb is   
end  mem_ctrl_tb;
architecture behav of mem_ctrl_tb is
--module declaration 
component mem_ctrl is
   port(
      clk, reset: in std_logic;
      mem, rw, burst: in std_logic;
      oe, we, we_me: out std_logic
   );
end component ;
--internal signals
signal  clk:  std_logic := '0';
signal  reset:  std_logic;
signal  mem, rw, burst:  std_logic;
signal oe, we, we_me:  std_logic;
--clock period
constant PERIOD: time := 20 ns;
begin
--unit under test instance
uut: mem_ctrl 
	port map(
    clk		=> clk,
    reset	=> reset,
    mem		=> mem,
    rw		=> rw,
    burst	=> burst,
    oe		=> oe,
    we		=> we,
    we_me 	=> we_me
    );
	
--clock
 clk <= not clk after PERIOD/2;
-- stimulus process
 process begin
	-- initial values for the inputs
	reset  <= '1';
	mem    <= '0';
	burst  <= '0';
	rw     <= '0';
    -- deassert reset
	wait for (1*PERIOD);
    reset    <= '0';
    -- write 
    wait for (1*PERIOD);
	mem    <= '1';
	rw     <= '0';
    -- read
    wait for (1*PERIOD);
	mem    <= '1';
	rw     <= '1';
    -- burst read
    wait for (3*PERIOD);
	mem    <= '1';
	rw     <= '1';
	burst  <= '1';
    -- no op 
    wait for (2*PERIOD);
	mem    <= '0';
	burst  <= '0';
	rw     <= '0';
    wait;
end process;
end behav;             
                                       