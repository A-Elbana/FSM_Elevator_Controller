library ieee;
    use ieee.STD_LOGIC_1164.all;
    
Entity edge_tb is
END edge_tb ;


Architecture behav  of edge_tb IS
-- Component Declaration   
component edge_detector1 is
   port(
      clk, reset: in std_logic;
      strobe: in std_logic;
      p1: out std_logic
   );
end component;

component edge_detector2 is
   port(
      clk, reset: in std_logic;
      strobe: in std_logic;
      p2: out std_logic
   );
end component;

   -- Input Signals
   Signal clk   	: STD_LOGIC := '0' ;
   Signal strobe    : STD_LOGIC := '0' ;
   Signal reset   	: STD_LOGIC := '1' ;
   -- Output Signals
   Signal p1 : STD_LOGIC ;
   Signal p2 : STD_LOGIC ;
   
   --Constant for clk period
   constant PERIOD : time := 10 ns;
   
begin
-- Instantiate the component under test
uut1: edge_detector1 
	port map (
        strobe    	=> strobe   ,
        clk 	 	=> clk 	,
        reset 	 	=> reset 	,
		p1 			=> p1
        );
uut2: edge_detector2 
	port map (
        strobe    	=> strobe   ,
        clk 	 	=> clk 	,
        reset 	 	=> reset 	,
		p2 			=> p2
        );


-- clk Generation process
 clk <= not clk after PERIOD/2;


-- TestBench Process 

TestBench : Process is
   Begin
      -- wait for reset
      wait for 2*PERIOD;
      -- Deassert the Reset 
      reset <= '0'; 
      wait for PERIOD;
      -- Introduce Rising Edge
      strobe <= '1';
	  wait for 500 ps;
      strobe <= '0';
	  wait for 500 ps;
      strobe <= '1';
	  wait for 500 ps;
      strobe <= '0';
	  wait for 500 ps;
      strobe <= '1';
      wait for 5*PERIOD;
      -- Introduce Falling Edge 
      strobe <= '0'; 
      wait;
End Process TestBench; 

END behav;