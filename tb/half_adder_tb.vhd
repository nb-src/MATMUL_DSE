library ieee;
use ieee.std_logic_1164.all;

entity half_adder_tb is
end entity;

architecture sim of half_adder_tb is
  signal a1, a2, r, c : std_logic;
begin
  dut : entity work.half_adder
    port map (a1 => a1, a2 => a2, r => r, c => c);

  process
  begin
    a1 <= '0'; a2 <= '0'; 
    wait for 1 ns;
    assert r = '0' report "0+0 failed, r set" severity failure;
    assert c = '0' report "0+0 failed, c set" severity failure;

    a2 <= '1';
    wait for 1 ns;
    assert r = '1' report "0+1 failed, r unset" severity failure;
    assert c = '0' report "0+1 failed, c set" severity failure;

    a1 <= '1'; a2 <= '0';
    wait for 1 ns;
    assert r = '1' report "1+0 failed, r unset" severity failure;
    assert c = '0' report "1+0 failed, c set" severity failure;

    a2 <= '1';
    wait for 1 ns;
    assert r = '0' report "1+1 failed, r set" severity failure;
    assert c = '1' report "1+1 failed, c unset" severity failure;

    report "all tests passed";
    wait;
  end process;
end architecture;
