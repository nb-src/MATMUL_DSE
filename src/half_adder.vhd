library ieee;
use ieee.std_logic_1164.all;

entity half_adder is
  port (a1, a2 : in std_logic;
        c, r         : out std_logic);
end entity;

architecture rtl of half_adder is
begin
  c <= a1 AND a2;
  r <= a1 XOR a2;
end architecture;
