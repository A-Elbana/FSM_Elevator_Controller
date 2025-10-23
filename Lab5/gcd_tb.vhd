library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gcd_tb is   
end  gcd_tb;

architecture behav of gcd_tb is
--module declaration 
component gcd is
	port(
     clk	: in std_logic;
     rst	: in std_logic;
     ld		: in std_logic;
     m		: in std_logic_vector(9 downto 0);
     n		: in std_logic_vector(9 downto 0);
     q		: out std_logic_vector(9 downto 0);
     done	: out std_logic
     );
end component;


--internal signals
signal clk: std_logic := '0';
signal rst: std_logic;
signal ld: std_logic;
signal m, n, q: std_logic_vector(9 downto 0) ; 

signal done: std_logic;

--clock period
constant PERIOD: time := 20 ns;


begin
--unit under test instance

UUT: gcd 
	port map(
    clk	=> clk,
    rst	=> rst,
    ld	=> ld,
    m	=> m,
    n	=> n,
    q	=> q,
    done=> done
    );
	
--clock
 clk <= not clk after PERIOD/2;

-- stimulus process
 process begin
	rst     <= '1';
    ld      <= '0';
    m <= (others => '0');
    n <= (others => '0');  
    -- deassert reset
	wait for (3*PERIOD);
    rst    <= '0';	
    -- load value 
    wait for (2*PERIOD);
	ld     <= '1'; 
    m <= std_logic_vector(to_unsigned(34, 10));
    n <= std_logic_vector(to_unsigned(8, 10));
    -- load value 
    wait for (1*PERIOD);
	ld     <= '0'; 
    m <= std_logic_vector(to_unsigned(0, 10));
    n <= std_logic_vector(to_unsigned(0, 10));	
    -- load andother value 
    wait for (12*PERIOD);
	ld     <= '1'; 
    m <= std_logic_vector(to_unsigned(25, 10));
    n <= std_logic_vector(to_unsigned(15, 10));
    -- load value 
    wait for (1*PERIOD);
	ld     <= '0'; 
    m <= std_logic_vector(to_unsigned(0, 10));
    n <= std_logic_vector(to_unsigned(0, 10));	
    wait;
end process;

--monitor process
process (ld, done)
	variable m_tmp: std_logic_vector(9 downto 0);
	variable n_tmp: std_logic_vector(9 downto 0);
	variable error_status: boolean:= true;	
begin
	if (ld = '1') then 
		m_tmp := m;
		n_tmp := n;
	end if;
	if (done = '1' and m_tmp = std_logic_vector(to_unsigned(34, 10))) then 
		if (q =  std_logic_vector(to_unsigned(2, 10))) then 
			error_status := true;
		else
			error_status := false;
		end if;
	end if;
	if (done = '1' and m_tmp = std_logic_vector(to_unsigned(25, 10))) then 
		if (q =  std_logic_vector(to_unsigned(5, 10))) then 
			error_status := true;
		else
			error_status := false;
		end if;
	end if;	
	assert error_status
		report ("Test Failed")
		severity ERROR;		
end process;
end behav;             
                                       