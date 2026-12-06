-- ============================================================================
--  DSD Lab 3 - Experiment 2 (VHDL exercise) : Moore "1011" detector in VHDL
--  Same ports as the Verilog seq1011_moore - replace it in lab3_ex2 to build a
--  mixed-language design.  Uses an enumerated state type.
--  Dang Chi Thanh - EEEEIU23023
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity seq1011_moore_vhd is
  port (clk   : in  std_logic;
        rst_n : in  std_logic;
        en    : in  std_logic;
        x     : in  std_logic;
        z     : out std_logic;
        state : out std_logic_vector(2 downto 0));
end entity seq1011_moore_vhd;

architecture rtl of seq1011_moore_vhd is
  type state_t is (S0, S1, S2, S3, S4);
  signal st, nx : state_t;
begin
  -- (1) state register
  process (clk, rst_n)
  begin
    if rst_n = '0' then
      st <= S0;
    elsif rising_edge(clk) then
      if en = '1' then
        st <= nx;
      end if;
    end if;
  end process;

  -- (2) next-state logic
  process (st, x)
  begin
    case st is
      when S0 => if x = '1' then nx <= S1; else nx <= S0; end if;
      when S1 => if x = '1' then nx <= S1; else nx <= S2; end if;
      when S2 => if x = '1' then nx <= S3; else nx <= S0; end if;
      when S3 => if x = '1' then nx <= S4; else nx <= S2; end if;
      when S4 => if x = '1' then nx <= S1; else nx <= S2; end if;  -- overlapping
      when others => nx <= S0;
    end case;
  end process;

  -- (3) outputs
  z     <= '1' when st = S4 else '0';
  state <= std_logic_vector(to_unsigned(state_t'pos(st), 3));

end architecture rtl;
