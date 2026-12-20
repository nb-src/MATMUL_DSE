library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mac_tb is
end entity;

architecture sim of mac_tb is
  signal clk, rst, en, first : std_logic := '0';
  signal a, b : std_logic_vector(7 downto 0) := (others => '0');
  signal acc : std_logic_vector(18 downto 0);
begin
  dut : entity work.mac
    port map (clk => clk, rst => rst, en => en, first => first,
              a => a, b => b, acc => acc);
  process
    variable cycle : natural := 0;
    type trace_t is array(1 to 8) of integer;
    constant trace : trace_t := (1, 3, 6, 10, 15, 21, 28, 36);
    function begin_dot(k : positive) return std_logic is
    begin
      if k = 1 then return '1'; else return '0'; end if;
    end function;

    procedure tick(x, y : integer; reset_i, enable_i, first_i : std_logic;
                   expected : integer) is
    begin
      cycle := cycle + 1;
      a <= std_logic_vector(to_signed(x, 8));
      b <= std_logic_vector(to_signed(y, 8));
      rst <= reset_i;
      en <= enable_i;
      first <= first_i;
      wait for 5 ns;
      clk <= '1';
      wait for 1 ns; -- allow the register and output to settle
      if acc /= std_logic_vector(to_signed(expected, 19)) then
        report "FAIL mac: cycle=" & integer'image(cycle)
               & " expected=" & integer'image(expected)
               & " got bits 0x" & to_hstring(acc) severity failure;
        wait;
      end if;
      report "cycle=" & integer'image(cycle)
             & " acc=" & integer'image(to_integer(signed(acc)));
      wait for 4 ns;
      clk <= '0';
    end procedure;
  begin
    -- Arguments: a, b, rst, en, first, expected accumulator after this edge.
    tick(0, 0, '1', '0', '0', 0);
    tick(3, 4, '0', '1', '1', 12);
    tick(-2, 7, '0', '1', '0', -2);
    tick(99, 99, '0', '0', '1', -2);  -- disabled: even first is ignored
    tick(-1, -5, '0', '1', '0', 3);
    tick(2, 3, '1', '1', '1', 0);    -- synchronous reset wins
    for k in 1 to 8 loop
      tick(k, 1, '0', '1', begin_dot(k), trace(k));
    end loop;
    -- Back-to-back dots. The next first term replaces the previous sum.
    for k in 1 to 8 loop
      tick(-128, -128, '0', '1', begin_dot(k), 16384*k);
    end loop;
    for k in 1 to 8 loop
      tick(-128, 127, '0', '1', begin_dot(k), -16256*k);
    end loop;
    tick(0, 0, '0', '1', '1', 0);
    report "PASS mac: " & integer'image(cycle) & " cycles";
    wait;
  end process;
end architecture;
