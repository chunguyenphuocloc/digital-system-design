-- DSD Homework 4 - B1 testbench (Student: Chu Nguyen Phuoc Loc)
-- All 16 inputs; expected p by trial division (NOT from the equation).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal n : std_logic_vector(3 downto 0);
  signal p_str, p_df, p_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.prime4(structural) port map (n, p_str);
  u2: entity work.prime4(dataflow)   port map (n, p_df);
  u3: entity work.prime4(behavioral) port map (n, p_beh);

  stim: process
    variable e_p  : std_logic;
    variable ok   : boolean;
    variable err  : natural := 0;
    variable prime : boolean;
  begin
    write(output, "HW4 B1 -" & LF);
    write(output, " n  n3n2n1n0 | p(str df beh) exp" & LF);
    for i in 0 to 15 loop
      n <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      prime := (i >= 2);
      for d in 2 to 15 loop                 -- trial division
        if d < i and (i mod d) = 0 then prime := false; end if;
      end loop;
      if prime then e_p := '1'; else e_p := '0'; end if;
      ok := p_str = e_p and p_df = e_p and p_beh = e_p;
      write(output, integer'image(i) & "  " & to_string(n) & "  |  " & to_string(p_str)
            & to_string(p_df) & to_string(p_beh) & "  " & to_string(e_p) & "  " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 16 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
