-- gates_hw4.vhd : gate and flip-flop library for the structural architectures
-- (VHDL has no built-in gate primitives like Verilog's and/or/xor)
library ieee; use ieee.std_logic_1164.all;
entity inv is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of inv is begin y <= not a; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity and2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of and2 is begin y <= a and b; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity and3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of and3 is begin y <= a and b and c; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity or2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of or2 is begin y <= a or b; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity or3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of or3 is begin y <= a or b or c; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity or4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of or4 is begin y <= a or b or c or d; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity nand4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of nand4 is begin y <= not (a and b and c and d); end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity xor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xor2 is begin y <= a xor b; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity xnor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xnor2 is begin y <= a xnor b; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity mux21 is port (a, b, s : in std_logic; y : out std_logic); end entity;  -- s=0 -> a, s=1 -> b
architecture rtl of mux21 is begin y <= b when s = '1' else a; end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity dffr is                               -- D flip-flop, async reset to 0
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffr is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '0'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;
 
library ieee; use ieee.std_logic_1164.all;
entity dffs is                               -- D flip-flop, async set to 1
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffs is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '1'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

-- DSD Homework 4 - Bonus: Mealy serial two's complementer (LSB first)
-- Student: Chu Nguyen Phuoc Loc
-- z = x XOR q ; q_next = q OR x ; q = 0 in state A, q = 1 in state B ; rst -> A
library ieee;
use ieee.std_logic_1164.all;
entity tc is
  port (clk, rst, x : in  std_logic;
        z           : out std_logic);
end entity tc;

architecture structural of tc is
  signal q, d : std_logic;
begin
  gz: entity work.xor2 port map (x, q, z);              -- Mealy output
  gd: entity work.or2  port map (x, q, d);              -- q_next = q + x
  f0: entity work.dffr port map (d, clk, rst, q);
end architecture structural;

architecture dataflow of tc is
  signal q, d : std_logic;
begin
  d <= x or q;
  z <= x xor q;
  reg: process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then q <= d;
    end if;
  end process;
end architecture dataflow;

architecture behavioral of tc is
  type state_t is (A, B);
  signal state : state_t;
begin
  sreg: process (clk, rst)
  begin
    if rst = '1' then
      state <= A;
    elsif rising_edge(clk) then
      if state = A and x = '1' then
        state <= B;                     -- first 1 seen -> invert from now on
      end if;
    end if;
  end process;

  outp: process (all)
  begin
    if state = A then z <= x;           -- copy
    else              z <= not x;       -- invert
    end if;
  end process;
end architecture behavioral;
