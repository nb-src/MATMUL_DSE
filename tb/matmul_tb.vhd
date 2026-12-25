library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.matrix_cases.all;

entity matmul_tb is
  generic (LANES : positive := 1);
end entity;

architecture sim of matmul_tb is
  signal clk, rst, start, busy, done : std_logic := '0';
  signal a_in, b_in : std_logic_vector(127 downto 0) := (others => '0');
  signal c_out : std_logic_vector(75 downto 0);
  constant latency : positive := 9 * (4 / LANES);
begin
  dut : entity work.matmul
    generic map (LANES => LANES)
    port map (clk => clk, rst => rst, start => start, busy => busy,
              done => done, a_in => a_in, b_in => b_in, c_out => c_out);

  stimulus : process
    variable previous_start : time := 0 ns;
    variable t0 : time;
    variable actual, wanted : std_logic_vector(18 downto 0);
    procedure tick is
    begin
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;
      clk <= '0';
    end procedure;
  begin
    rst <= '1';
    tick;
    assert busy = '0' and done = '0' and c_out = (c_out'range => '0')
      report "FAIL initial reset" severity failure;
    rst <= '0';
    a_in <= vectors(2).a;
    b_in <= vectors(2).b;
    start <= '1';
    tick;
    start <= '0';
    tick;
    tick;
    assert busy = '1' report "FAIL no active transaction" severity failure;
    rst <= '1';
    start <= '1';
    tick;
    assert busy = '0' and done = '0' and c_out = (c_out'range => '0')
      report "FAIL reset during compute" severity failure;
    rst <= '0';

    for n in vectors'range loop
      a_in <= vectors(n).a;
      b_in <= vectors(n).b;
      start <= '1';
      tick;
      t0 := now;
      if n > 1 then
        assert t0-previous_start = (latency+1)*10 ns
          report "FAIL start interval" severity failure;
      end if;
      previous_start := t0;
      assert busy = '1' and done = '0'
        report "FAIL request not accepted" severity failure;
      -- Inputs are latched. New data and a start pulse while busy must be ignored.
      a_in <= (others => '1');
      b_in <= (others => '0');
      for cycle in 1 to latency loop
        if cycle = 3 then start <= '1'; else start <= '0'; end if;
        tick;
        if cycle < latency then
          assert done = '0' and busy = '1'
            report "FAIL early finish at cycle " & integer'image(cycle) severity failure;
        end if;
      end loop;
      assert done = '1' and busy = '0'
        report "FAIL missing or late done" severity failure;
      for i in 0 to 3 loop
        actual := c_out(19*i+18 downto 19*i);
        wanted := vectors(n).expected(19*i+18 downto 19*i);
        assert actual = wanted
          report "FAIL case " & integer'image(n) & " element " & integer'image(i)
            & " expected " & integer'image(to_integer(signed(wanted)))
            & " got bits 0x" & to_hstring(actual) severity failure;
      end loop;
      report "case " & integer'image(n) & " latency cycles "
        & integer'image((now-t0)/(10 ns));
    end loop;
    tick;
    assert done = '0' and busy = '0' and c_out = vectors(vectors'high).expected
      report "FAIL done width or idle hold" severity failure;
    report "PASS matmul LANES=" & integer'image(LANES) &
           " cases=" & integer'image(vectors'length) &
           " latency=" & integer'image(latency) & " II=" & integer'image(latency+1);
    wait;
  end process;
end architecture;
