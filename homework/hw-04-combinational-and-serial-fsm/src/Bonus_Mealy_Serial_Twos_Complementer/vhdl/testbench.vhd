-- DSD Homework 4 - Bonus testbench (Student: Chu Nguyen Phuoc Loc)
-- 8 numbers LSB first; expected (256 - n) mod 256; z sampled 1 ns after x changes.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst, x : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  type num_arr is array (0 to 7) of integer;
  constant nums : num_arr := (16#01#, 16#05#, 16#14#, 16#80#, 16#00#, 16#FF#, 16#6C#, 16#37#);
  function pf(ok : boolean) return string is
  begin
    if ok then return "  PASS"; else return "  FAIL"; end if;
  end function;
begin
  u1: entity work.tc(structural) port map (clk, rst, x, z_str);
  u2: entity work.tc(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.tc(behavioral) port map (clk, rst, x, z_beh);

  clk <= not clk after 5 ns;                    -- 100 MHz

  stim: process
    variable n, e : unsigned(7 downto 0);
    variable o_str, o_df, o_beh : std_logic_vector(7 downto 0);
    variable ok : boolean;
    variable err : natural := 0;
  begin
    write(output, "HW4 Bonus -" & LF);
    for k in 0 to 7 loop
      n := to_unsigned(nums(k), 8);
      wait until falling_edge(clk);
      rst <= '1'; x <= '0';                      -- pulse rst before each number
      wait for 1 ns;
      rst <= '0';
      for i in 0 to 7 loop
        x <= n(i);                               -- LSB first
        wait for 1 ns;                           -- sample 1 ns after x changed
        o_str(i) := z_str; o_df(i) := z_df; o_beh(i) := z_beh;
        wait until falling_edge(clk);
      end loop;
      e := to_unsigned(0, 8) - n;                -- (256 - n) mod 256
      ok := unsigned(o_str) = e and unsigned(o_df) = e and unsigned(o_beh) = e;
      write(output, "n=" & to_hstring(n) & "  -n expected=" & to_hstring(e)
            & "  str=" & to_hstring(o_str) & " df=" & to_hstring(o_df) & " beh=" & to_hstring(o_beh)
            & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 numbers" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
