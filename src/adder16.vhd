library ieee;
use ieee.std_logic_1164.all;

entity adder16 is
  port (
    a, b : in  std_logic_vector(15 downto 0);
    r    : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of adder16 is
  signal c : std_logic_vector(16 downto 0);
begin
  c(0) <= '0';

  gen : for i in 0 to 15 generate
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
