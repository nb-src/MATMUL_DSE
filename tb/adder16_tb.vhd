library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;

entity adder16_tb is
end entity;

architecture sim of adder16_tb is
  signal a,b  : std_logic_vector(15 downto 0);
  signal r : std_logic_vector(15 downto 0);
begin
  dut : entity work.adder16
    port map (a => a, b => b, r => r);

  process
  begin
    for i in 0 to 255 loop
      for j in 0 to 255 loop
      -- * 257 copies the 8 bit value in to both halves of the 16 bit signal (8 shift left, and then the number once more for the lower 8 bits)
      a <= STD_LOGIC_VECTOR(to_unsigned(i * 257,16)); 
      b <= STD_LOGIC_VECTOR(to_unsigned(j * 257,16));
      wait for 1 ns;
      assert r = std_logic_vector(unsigned(a) + unsigned(b)) report "r is incorrect" severity failure;
    end loop;
  end loop;

    report "all tests passed";
    wait;
  end process;
end architecture;
