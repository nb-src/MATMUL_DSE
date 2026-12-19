library ieee;
use ieee.std_logic_1164.all;

entity mult16 is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    r    : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of mult16 is
  type rows_t is array (0 to 7) of std_logic_vector(15 downto 0);
  signal rows : rows_t;
  -- adder tree: 4 + 2 + 1 adder
  type add_rows_in_1 is array (0 to 3) of std_logic_vector(15 downto 0);
  type add_rows_in_2 is array (0 to 1) of std_logic_vector(15 downto 0);
  signal l1 : add_rows_in_1;
  signal l2 : add_rows_in_2;
begin
  rows_g : for j in 0 to 7 generate
    cols_g : for i in 0 to 7 generate

      pick : if ((i = 7) XOR (j = 7)) generate
        rows(j)(i+j) <= a(i) NAND b(j);
      else generate
        rows(j)(i+j) <= a(i) AND b(j);
      end generate;
    end generate;

    right_g : for k in 0 to j - 1 generate
      rows(j)(k) <= '0';
    end generate;

    left_g : for k in 8+j to 15 generate
      pick : if ((j = 0) AND ((k = 8) or (k = 15))) generate
        -- constant 1
        rows(j)(k) <= '1';
      else generate
        rows(j)(k) <= '0';
      end generate;

    end generate;
  end generate;

    l1_g : for i in 0 to 3 generate
        add : entity work.adder16
          port map  (a => rows(2*i), b => rows(2*i + 1), r => l1(i));
    end generate;

    l2_g : for i in 0 to 1 generate
        add : entity work.adder16
          port map  (a => l1(2*i), b => l1(2*i + 1), r => l2(i));
    end generate;

    add : entity work.adder16
      port map (a => l2(0), b => l2(1), r => r);
end architecture;
