library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;

entity mult16_tb is
end entity;

architecture sim of mult16_tb is
  signal a,b  : std_logic_vector(7 downto 0);
  signal r : std_logic_vector(15 downto 0);
begin
  dut : entity work.mult16
    port map (a => a, b => b, r => r);

  process
  begin
    for i in 0 to 255 loop
      for j in 0 to 255 loop
      a <= STD_LOGIC_VECTOR(to_unsigned(i,8)); 
      b <= STD_LOGIC_VECTOR(to_unsigned(j,8)); -- numbers going in are unsigned (0-255), but interpreted as signed, spanning all values
      wait for 1 ns;
      assert r = std_logic_vector(signed(a) * signed(b)) report "r is incorrect" severity failure;
    end loop;
  end loop;

    report "all tests passed";
    wait;
  end process;
end architecture;

