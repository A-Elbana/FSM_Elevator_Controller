library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gcd is
	port(
     clk	: in std_logic;
     rst	: in std_logic;
     ld		: in std_logic;
     m		: in std_logic_vector(9 downto 0);
     n		: in std_logic_vector(9 downto 0);
     q		: out std_logic_vector(9 downto 0);
     done	: out std_logic
     );
end gcd;

architecture rtl of gcd is
type GCD_STATE is (swait, srun);
signal state_reg, state_next : GCD_STATE;	 
signal m_r, n_r: signed(9 downto 0);

begin
process(clk,rst)
	begin
	if (rst= '1') then 
        done    <= '0';
        state_reg   <= swait;
        m_r     <= (others  => '0');
        n_r     <= (others  => '0');
        q     	<= (others  => '0');
		elsif (rising_edge(clk)) then
			state_reg   <= swait;
			done   		<= '0';  
			q       	<= (others => '0');
		case state_reg is
			when swait =>
				if (ld = '1') then
					m_r 		<= signed(m);
					n_r 		<= signed(n);
					state_reg 	<= srun;
				else
					state_reg <= swait;
				end if;
			when srun =>
				state_reg <= srun; 
				if (m_r > n_r) then 
					m_r <= (m_r - n_r);
				elsif (n_r > m_r ) then 
					n_r <= (n_r - m_r);
				elsif (n_r = m_r) then
					q  <=  std_logic_vector(m_r);
					done <= '1';
					state_reg <= swait;
				end if;
		end case ;  
	end if;
end process;

end rtl;
        
    