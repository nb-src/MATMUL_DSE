library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- One non-pipelined MAC. All control signals are active high.
-- a and b are two's-complement INT8. acc is a signed 19-bit bit pattern.
entity mac is
  port (
    clk, rst, en, first : in  std_logic;
    a, b                : in  std_logic_vector(7 downto 0);
    acc                 : out std_logic_vector(18 downto 0)
  );
end entity;

architecture rtl of mac is
  signal product : std_logic_vector(15 downto 0);
  signal term, base, total, q : std_logic_vector(18 downto 0);
begin
  -- Nick's combinational multiplier returns its result on port r.
  mul_u : entity work.mult16 port map (a => a, b => b, r => product);
  term <= std_logic_vector(resize(signed(product), 19));
  base <= (others => '0') when first = '1' else q;

  sum_u : entity work.adder19 port map (a => base, b => term, r => total);

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q <= (others => '0');
      elsif en = '1' then
        q <= total;
      end if;
    end if;
  end process;
  acc <= q;
end architecture;
