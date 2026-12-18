library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
  port (
    a1, a2, ci : in std_logic;
    r, co : out std_logic
  );
end entity;

architecture rtl of full_adder is
  signal r1 : std_logic;
  signal c1 : STD_LOGIC;
  signal c2 : STD_LOGIC;
begin

  ha1 : entity work.half_adder
    port map (
      a1 => a1,
      a2 => a2,
      c  => c1,
      r  => r1
    );

  ha2 : entity work.half_adder
    port map (
      a1 => r1,
      a2 => ci,
      c  => c2,
      r  => r
    );

  co <= c1 OR c2;
end architecture;
