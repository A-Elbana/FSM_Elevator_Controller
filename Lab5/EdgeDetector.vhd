library ieee;
    use ieee.STD_LOGIC_1164.all;
    
Entity EdgeDetector is
    PORT(
        strobe   : IN  STD_LOGIC ;
        clock : IN  STD_LOGIC ;
        reset : IN  STD_LOGIC ;
        rise_edge  : OUT STD_LOGIC ;
        fall_edge  : OUT STD_LOGIC ;
        both_edge : OUT STD_LOGIC
        );
END EdgeDetector ;
    
Architecture rtl  of EdgeDetector IS
    signal strobe_d, strobe_dd : STD_LOGIC;
begin
 process(clock, reset)
 begin
    if reset='1' then        -- Asynchronous reset.
       strobe_d <= '0';    
       strobe_dd <= '0';
    elsif rising_edge(clock) then
       strobe_d <= strobe;
       strobe_dd <= strobe_d;    
   end if;
 end process;
 rise_edge <=  strobe_d and not strobe_dd;
 fall_edge <= not strobe_d and  strobe_dd;
 both_edge <=  strobe_d xor  strobe_dd;
END rtl;