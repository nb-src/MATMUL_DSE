library ieee;
use ieee.std_logic_1164.all;

entity adder19 is
  port (
    a, b : in  std_logic_vector(18 downto 0);
    r    : out std_logic_vector(18 downto 0)
  );
end entity;

architecture rtl of adder19 is
  signal c : std_logic_vector(19 downto 0);
begin
  c(0) <= '0';

  gen : for i in 0 to 18 generate
    fa : entity work.full_adder
      port map (
        a1 => a(i),
        a2 => b(i),
        ci => c(i),
        r  => r(i),
        co => c(i+1)
      );
  end generate;
end architecture;
