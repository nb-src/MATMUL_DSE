library ieee;
use ieee.std_logic_1164.all;

-- Row-major packing. Element 0 occupies the least significant bits.
-- A is 2x8, B is 8x2 (already transposed for Q*K^T), C is 2x2.
entity matmul_datapath is
  generic (LANES : positive := 1);
  port (
    clk, rst, load, en, first, save : in std_logic;
    k : in natural range 0 to 7;
    batch : in natural range 0 to 3;
    a_in, b_in : in std_logic_vector(127 downto 0);
    c_out : out std_logic_vector(75 downto 0)
  );
end entity;

architecture rtl of matmul_datapath is
  subtype byte_t is std_logic_vector(7 downto 0);
  type inputs_t is array (0 to 15) of byte_t;
  type sums_t is array (0 to LANES-1) of std_logic_vector(18 downto 0);
  signal a, b : inputs_t;
  signal sums : sums_t;
begin
  -- Snapshot both matrices. No external reads are needed during compute.
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '0' and load = '1' then
        for i in 0 to 15 loop
          a(i) <= a_in(8*i+7 downto 8*i);
          b(i) <= b_in(8*i+7 downto 8*i);
        end loop;
      end if;
    end if;
  end process;

  -- Each physical MAC owns one complete dot product per batch.
  lanes_g : for lane in 0 to LANES-1 generate
    signal x, y : byte_t;
  begin
    -- Fixed row/column for each (batch,lane). Repeated operands fan out.
    process(all)
    begin
      x <= (others => '0');
      y <= (others => '0');
      for g in 0 to 4/LANES-1 loop
        if batch = g then
          x <= a(8*((g*LANES+lane)/2) + k);
          y <= b(2*k + ((g*LANES+lane) mod 2));
        end if;
      end loop;
    end process;
    mac_u : entity work.mac
      port map (clk => clk, rst => rst, en => en, first => first,
                a => x, b => y, acc => sums(lane));
  end generate;

  -- Results may change during busy. Sample all four together on done.
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        c_out <= (others => '0');
      elsif save = '1' then
        for i in 0 to 3 loop
          if batch = i/LANES then
            c_out(19*i+18 downto 19*i) <= sums(i mod LANES);
          end if;
        end loop;
      end if;
    end if;
  end process;
end architecture;
