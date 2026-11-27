-- DSD Homework 4 - B3 testbench (Student: Chu Nguyen Phuoc Loc)
-- Check only the 10 valid digits; print outputs for 10..15 as don't care.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal b : std_logic_vector(3 downto 0);
  signal x_str, x_df, x_beh : std_logic_vector(3 downto 0);
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.bcd2xs3(structural) port map (b, x_str);
  u2: entity work.bcd2xs3(dataflow)   port map (b, x_df);
  u3: entity work.bcd2xs3(behavioral) port map (b, x_beh);

  stim: process
    variable e   : std_logic_vector(3 downto 0);
    variable ok  : boolean;
    variable err : natural := 0;
  begin
    write(output, "HW4 B3 -" & LF);
    write(output, " b   b3b2b1b0 | x(str df beh)" & LF);
    for i in 0 to 15 loop
      b <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      if i <= 9 then
        e := std_logic_vector(to_unsigned(i + 3, 4));
        ok := x_str = e and x_df = e and x_beh = e;
        write(output, integer'image(i) & "  " & to_string(b) & "  |  " & to_string(x_str) & " "
              & to_string(x_df) & " " & to_string(x_beh) & "  exp " & to_string(e) & "  " & pf(ok) & LF);
        if not ok then err := err + 1; end if;
      else
        write(output, integer'image(i) & "  " & to_string(b) & "  |  " & to_string(x_str) & " "
              & to_string(x_df) & " " & to_string(x_beh) & "  don't care (not checked)" & LF);
      end if;
    end loop;
    write(output, "checked 10 valid BCD digits" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
