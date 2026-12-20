library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder19_tb is
end entity;

architecture sim of adder19_tb is
  signal a, b, r : std_logic_vector(18 downto 0);
begin
  dut : entity work.adder19 port map (a => a, b => b, r => r);

  process
    variable checks : natural := 0;
    -- The signed expectation below is always the low 19 bits of the sum.
    procedure check(x, y, expected : integer) is
    begin
      a <= std_logic_vector(to_signed(x, 19));
      b <= std_logic_vector(to_signed(y, 19));
      wait for 1 ns;
      if r /= std_logic_vector(to_signed(expected, 19)) then
        report "FAIL adder19: " & integer'image(x) & " + " & integer'image(y)
               & " expected " & integer'image(expected)
               & ", got bits 0x" & to_hstring(r) severity failure;
        wait;
      end if;
      checks := checks + 1;
    end procedure;
  begin
    check(0, 0, 0);
    check(3, 5, 8);
    check(-7, 3, -4);
    check(-9, -6, -15);
    check(-1, 1, 0);
    check(65535, 1, 65536);     -- carry beyond 16 bits
    check(114688, 16384, 131072);
    check(-113792, -16256, -130048);
    check(262142, 1, 262143);
    check(-262143, -1, -262144);
    -- Intentional wrap at the two signed limits, no saturation.
    check(262143, 1, -262144);
    check(-262144, -1, 262143);
    -- Carry into each non-sign bit, in both operand orders.
    for i in 1 to 17 loop
      check(2**i - 1, 1, 2**i);
      check(1, 2**i - 1, 2**i);
    end loop;
    report "PASS adder19: " & integer'image(checks) & " checks";
    wait;
  end process;
end architecture;
