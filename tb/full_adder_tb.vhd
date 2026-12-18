library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_adder_tb is
end entity;

architecture sim of full_adder_tb is
  signal inputs  : std_logic_vector(2 downto 0);
  signal r, co : std_logic;
begin
  dut : entity work.full_adder
    port map (a1 => inputs(2), a2 => inputs(1), ci => inputs(0), r => r, co => co);

  process
  begin
    for i in 0 to 7 loop
      inputs <= std_logic_vector(to_unsigned(i, 3));
      wait for 1 ns;
      assert r = (inputs(2) XOR inputs(1) XOR inputs(0)) report "r is incorrect" severity failure;
      assert co = ((inputs(2) AND inputs(1)) OR (inputs(2) AND inputs(0)) OR (inputs(1) and inputs(0))) report "co is incorrect" severity failure;
    end loop;

    report "all tests passed";
    wait;
  end process;
end architecture;
