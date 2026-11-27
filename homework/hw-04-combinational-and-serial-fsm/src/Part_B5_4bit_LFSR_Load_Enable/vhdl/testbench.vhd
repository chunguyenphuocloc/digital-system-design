-- DSD Homework 4 - B5 testbench (Student: Chu Nguyen Phuoc Loc)
-- 100 MHz clock, reference model in the testbench, outputs checked on the falling edge.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst, load, en : std_logic := '0';
  signal d : std_logic_vector(3 downto 0) := "0000";
  signal q_str, q_df, q_beh : std_logic_vector(3 downto 0);
  signal ref_q : std_logic_vector(3 downto 0);
begin
  u1: entity work.lfsr4(structural) port map (clk, rst, load, en, d, q_str);
  u2: entity work.lfsr4(dataflow)   port map (clk, rst, load, en, d, q_df);
  u3: entity work.lfsr4(behavioral) port map (clk, rst, load, en, d, q_beh);

  clk <= not clk after 5 ns;                    -- 100 MHz

  -- reference model
  refm: process (clk, rst)
  begin
    if rst = '1' then
      ref_q <= "0001";
    elsif rising_edge(clk) then
      if load = '1' then
        ref_q <= d;
      elsif en = '1' then
        ref_q <= ref_q(2 downto 0) & (ref_q(3) xor ref_q(2));
      end if;
    end if;
  end process;

  stim: process
    variable err  : natural := 0;
    variable save : std_logic_vector(3 downto 0);

    -- wait for the falling edge and compare all three models with the reference
    procedure tick is
    begin
      wait until falling_edge(clk);
      if not (q_str = ref_q and q_df = ref_q and q_beh = ref_q) then
        write(output, "FAIL: str=" & to_string(q_str) & " df=" & to_string(q_df)
              & " beh=" & to_string(q_beh) & " ref=" & to_string(ref_q) & LF);
        err := err + 1;
      end if;
    end procedure;

    procedure expect_q(v : std_logic_vector(3 downto 0); what : string) is
    begin
      if q_str /= v or q_df /= v or q_beh /= v then
        write(output, "FAIL " & what & ": expected " & to_string(v) & ", got str=" & to_string(q_str)
              & " df=" & to_string(q_df) & " beh=" & to_string(q_beh) & LF);
        err := err + 1;
      else
        write(output, "PASS " & what & ": q = " & to_string(v) & LF);
      end if;
    end procedure;
  begin
    write(output, "HW4 B5 -" & LF);
    wait for 1 ns;
    rst <= '1';                                  -- asynchronous reset
    wait for 11 ns;
    rst <= '0';
    tick;
    expect_q("0001", "after reset");

    -- 15 shifts: LFSR sequence, must return to 0001
    write(output, "clock  q(str)  q(df)  q(beh)  fb" & LF);
    en <= '1';
    write(output, "  0    " & to_string(q_str) & "   " & to_string(q_df) & "   " & to_string(q_beh)
          & "    " & to_string(q_str(3) xor q_str(2)) & LF);
    for i in 1 to 15 loop
      tick;
      write(output, " " & integer'image(i) & "    " & to_string(q_str) & "   " & to_string(q_df)
            & "   " & to_string(q_beh) & "    " & to_string(q_str(3) xor q_str(2)) & LF);
    end loop;
    expect_q("0001", "after exactly 15 shifts");

    -- hold with en = 0
    en <= '0'; save := q_str;
    tick; tick;
    expect_q(save, "hold (en=0) for 2 clocks");

    -- load 1010 and shift
    d <= "1010"; load <= '1';
    tick;
    load <= '0';
    expect_q("1010", "load 1010");
    en <= '1';
    for i in 1 to 4 loop
      tick;
      write(output, "shift after load " & integer'image(i) & ": q = " & to_string(q_str) & LF);
    end loop;

    -- lock-up state 0000
    d <= "0000"; load <= '1';
    tick;
    load <= '0'; en <= '1';
    tick; tick; tick;
    expect_q("0000", "lock-up: 0000 stays 0000 while shifting");

    -- load has priority over en
    d <= "0110"; load <= '1'; en <= '1';
    tick;
    load <= '0'; en <= '0';
    expect_q("0110", "load has priority over en");

    -- asynchronous reset between clock edges
    wait for 2 ns;
    rst <= '1';
    wait for 1 ns;
    expect_q("0001", "asynchronous reset between clock edges");
    wait for 1 ns;
    rst <= '0';
    tick;

    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
