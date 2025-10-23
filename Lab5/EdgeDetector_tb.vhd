library ieee;
    use ieee.STD_LOGIC_1164.all;
    
Entity EdgeDetector_tb is
END EdgeDetector_tb ;


Architecture behav  of EdgeDetector_tb IS
-- Component Declaration   
   Component EdgeDetector is
    PORT(
        strobe   	: IN  STD_LOGIC ;
        clock 		: IN  STD_LOGIC ;
        reset 		: IN  STD_LOGIC ;
        rise_edge  	: OUT STD_LOGIC ;
        fall_edge  	: OUT STD_LOGIC ;
        both_edge 	: OUT STD_LOGIC
        );
   END Component ;
   -- Input Signals
   Signal clock   	: STD_LOGIC := '0' ;
   Signal strobe    : STD_LOGIC := '0' ;
   Signal reset   	: STD_LOGIC := '1' ;
   -- Output Signals
   Signal rise_edge : STD_LOGIC ;
   Signal fall_edge : STD_LOGIC ;
   Signal both_edge	: STD_LOGIC ;
   
   --Constant for clock period
   constant PERIOD : time := 10 ns;
   
begin
-- Instantiate the component under test
uut: EdgeDetector 
	port map (
        strobe    	=> strobe   ,
        clock 	 	=> clock 	,
        reset 	 	=> reset 	,
        rise_edge 	=> rise_edge,
        fall_edge 	=> fall_edge,
        both_edge 	=> both_edge
        );


-- clock Generation process
 clock <= not clock after PERIOD/2;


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
      wait for 5*PERIOD;
      -- Introduce Falling Edge 
      strobe <= '0'; 
      wait;
End Process TestBench; 

END behav;