library ieee;
use ieee.std_logic_1164.all;

entity matmul is
  generic (LANES : positive := 1);
  port (
    clk, rst, start : in std_logic;
    a_in, b_in : in std_logic_vector(127 downto 0);
    busy, done : out std_logic;
    c_out : out std_logic_vector(75 downto 0)
  );
end entity;

architecture rtl of matmul is
  signal load, en, first, save : std_logic;
  signal k : natural range 0 to 7;
  signal batch : natural range 0 to 3;
begin
  ctrl : entity work.matmul_ctrl
    generic map (LANES => LANES)
    port map (clk => clk, rst => rst, start => start, busy => busy,
              done => done, load => load, en => en, first => first,
              save => save, k => k, batch => batch);

  data_path : entity work.matmul_datapath
    generic map (LANES => LANES)
    port map (clk => clk, rst => rst, load => load, en => en,
              first => first, save => save, k => k, batch => batch,
              a_in => a_in, b_in => b_in, c_out => c_out);
end architecture;
