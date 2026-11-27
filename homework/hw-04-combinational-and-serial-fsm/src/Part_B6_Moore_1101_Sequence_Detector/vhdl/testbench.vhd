-- DSD Homework 4 - B6 testbench (Student: Chu Nguyen Phuoc Loc)
-- 24-bit stream 1101 1011 0101 1101 1100 1101 ; reference: 4-bit history register.
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst, x : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  signal history : std_logic_vector(3 downto 0);
  constant stream : std_logic_vector(23 downto 0) := "110110110101110111001101";
begin
  u1: entity work.det1101(structural) port map (clk, rst, x, z_str);
  u2: entity work.det1101(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.det1101(behavioral) port map (clk, rst, x, z_beh);

  clk <= not clk after 5 ns;                    -- 100 MHz

  hist: process (clk, rst)                       -- reference history
  begin
    if rst = '1' then history <= "0000";
    elsif rising_edge(clk) then history <= history(2 downto 0) & x;
    end if;
  end process;

  stim: process
    variable err : natural := 0;
    variable det : natural := 0;
    variable z_exp : std_logic;
    variable ok : boolean;

    procedure tick is
    begin
      wait until falling_edge(clk);
      if history = "1101" then z_exp := '1'; else z_exp := '0'; end if;
      ok := z_str = z_exp and z_df = z_exp and z_beh = z_exp;
      if ok then
        write(output, "x=" & to_string(x) & " history=" & to_string(history) & " | z(str df beh)="
              & to_string(z_str) & to_string(z_df) & to_string(z_beh) & " exp=" & to_string(z_exp) & " PASS" & LF);
        if z_exp = '1' then det := det + 1; end if;
      else
        write(output, "x=" & to_string(x) & " history=" & to_string(history) & " | z(str df beh)="
              & to_string(z_str) & to_string(z_df) & to_string(z_beh) & " exp=" & to_string(z_exp) & " FAIL" & LF);
        err := err + 1;
      end if;
    end procedure;
  begin
    write(output, "HW4 B6 -" & LF);
    wait for 1 ns;
    rst <= '1';
    wait for 11 ns;
    rst <= '0';
    for i in 23 downto 0 loop                    -- one bit per clock, MSB first
      x <= stream(i);
      tick;
    end loop;
    x <= '0';
    tick;
    write(output, "detections = " & integer'image(det) & " (expected 5)" & LF);
    if det /= 5 then err := err + 1; end if;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
