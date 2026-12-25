library ieee;
use ieee.std_logic_1164.all;

-- One transaction computes all four outputs. start is sampled only in idle.
entity matmul_ctrl is
  generic (LANES : positive := 1);
  port (
    clk, rst, start : in std_logic;
    busy, done, load, en, first, save : out std_logic;
    k : out natural range 0 to 7;
    batch : out natural range 0 to 3
  );
end entity;

architecture rtl of matmul_ctrl is
  type state_t is (idle, compute, store_result);
  signal state : state_t;
  signal step : natural range 0 to 7;
  signal group_id : natural range 0 to 3;
begin
  assert LANES = 1 or LANES = 2 or LANES = 4
    report "LANES must be 1, 2 or 4" severity failure;
  busy  <= '0' when state = idle else '1';
  load  <= '1' when state = idle and start = '1' else '0';
  en    <= '1' when state = compute else '0';
  first <= '1' when state = compute and step = 0 else '0';
  save  <= '1' when state = store_result else '0';
  k     <= step;
  batch <= group_id;

  process(clk)
  begin
    if rising_edge(clk) then
      done <= '0';
      if rst = '1' then
        state <= idle;
        step <= 0;
        group_id <= 0;
      else
        case state is
          when idle =>
            if start = '1' then
              step <= 0;
              group_id <= 0;
              state <= compute;
            end if;
          when compute =>
            if step = 7 then
              state <= store_result;
            else
              step <= step + 1;
            end if;
          when store_result =>
            -- The MAC registered the eighth term on the previous edge.
            if group_id = 4 / LANES - 1 then
              state <= idle;
              done <= '1';
            else
              group_id <= group_id + 1;
              step <= 0;
              state <= compute;
            end if;
        end case;
      end if;
    end if;
  end process;
end architecture;
