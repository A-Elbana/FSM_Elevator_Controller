library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BCD7Seg is
    Port(
        a   : in  STD_LOGIC_VECTOR(3 downto 0);
        HEX : out STD_LOGIC_VECTOR(6 downto 0)
    );
end BCD7Seg;

architecture Behavioral of BCD7Seg is
begin

    HEX(0) <= not (a(3) or a(1) or (a(2) and a(0)) or ((not a(2)) and (not a(0))));
    HEX(1) <= not ((not a(2)) or ((not a(1)) and (not a(0))) or (a(1) and a(0)));
    HEX(2) <= not (a(2) or (not a(1)) or a(0));
    HEX(3) <= not (((not a(2)) and (not a(0))) or (a(1) and (not a(0))) or (a(2) and (not a(1)) and a(0)) or ((not a(2)) and a(1)) or a(3));
    HEX(4) <= not (((not a(2)) and (not a(0))) or (a(1) and (not a(0))));
    HEX(5) <= not (a(3) or ((not a(1)) and (not a(0))) or (a(2) and (not a(1))) or (a(2) and (not a(0))));
    HEX(6) <= not (a(3) or (a(2) and (not a(1))) or ((not a(2)) and a(1)) or (a(1) and (not a(0))));

end Behavioral;
