-- DSD Homework 4 - B4 testbench (Student: Chu Nguyen Phuoc Loc)
-- 10 x 10 x 2 = 200 valid inputs; expected with / and mod on integers.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal cin  : std_logic;
  signal s_str, s_df, s_beh : std_logic_vector(3 downto 0);
  signal co_str, co_df, co_beh : std_logic;
begin
  u1: entity work.bcdadd(structural) port map (a, b, cin, s_str, co_str);
  u2: entity work.bcdadd(dataflow)   port map (a, b, cin, s_df,  co_df);
  u3: entity work.bcdadd(behavioral) port map (a, b, cin, s_beh, co_beh);

  stim: process
    variable t, e_s, e_c, cnt : integer := 0;
    variable v_cs : std_logic_vector(3 downto 0);
    variable ec   : std_logic;
    variable ok   : boolean;
    variable err  : natural := 0;
  begin
    write(output, "HW4 B4 -" & LF);
    write(output, " a b cin | cout s (str df beh) | expected" & LF);
    for ia in 0 to 9 loop
      for ib in 0 to 9 loop
        for ic in 0 to 1 loop
          a <= std_logic_vector(to_unsigned(ia, 4));
          b <= std_logic_vector(to_unsigned(ib, 4));
          if ic = 1 then cin <= '1'; else cin <= '0'; end if;
          wait for 10 ns;
          t   := ia + ib + ic;
          e_c := t / 10;
          e_s := t mod 10;
          v_cs := std_logic_vector(to_unsigned(e_s, 4));
          if e_c = 1 then ec := '1'; else ec := '0'; end if;
          cnt := cnt + 1;
          ok := co_str = ec and co_df = ec and co_beh = ec
                and s_str = v_cs and s_df = v_cs and s_beh = v_cs;
          if ok then
            if ia = ib then                       -- sample: a = b
              write(output, " " & integer'image(ia) & " " & integer'image(ib) & "  "
                    & integer'image(ic) & "  | " & to_string(co_str) & " " & to_string(s_str) & " "
                    & to_string(s_df) & " " & to_string(s_beh) & " | "
                    & integer'image(e_c) & integer'image(e_s) & "  PASS" & LF);
            end if;
          else
            write(output, " " & integer'image(ia) & " " & integer'image(ib) & "  "
                  & integer'image(ic) & "  | s=" & to_string(co_str) & to_string(s_str)
                  & " d=" & to_string(co_df) & to_string(s_df)
                  & " b=" & to_string(co_beh) & to_string(s_beh)
                  & " | " & integer'image(e_c) & integer'image(e_s) & "  FAIL" & LF);
            err := err + 1;
          end if;
        end loop;
      end loop;
    end loop;
    write(output, "checked " & integer'image(cnt) & " input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
