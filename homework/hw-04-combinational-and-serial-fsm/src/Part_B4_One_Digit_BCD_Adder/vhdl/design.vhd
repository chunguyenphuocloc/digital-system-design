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

-- DSD Homework 4 - B4: one-digit BCD adder (hierarchy)
-- Student: Chu Nguyen Phuoc Loc
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- ================= 1-bit full adder from gates =================
entity fa_gate is
  port (a, b, ci : in std_logic; s, co : out std_logic);
end entity fa_gate;

architecture structural of fa_gate is
  signal p, g, pc : std_logic;
begin
  x1: entity work.xor2 port map (a, b, p);
  x2: entity work.xor2 port map (p, ci, s);
  a1: entity work.and2 port map (a, b, g);
  a2: entity work.and2 port map (p, ci, pc);
  o1: entity work.or2  port map (g, pc, co);
end architecture structural;

-- ================= 4-bit ripple-carry adder =================
library ieee;
use ieee.std_logic_1164.all;
entity rca4 is
  port (a, b : in std_logic_vector(3 downto 0);
        ci   : in std_logic;
        s    : out std_logic_vector(3 downto 0);
        co   : out std_logic);
end entity rca4;

architecture structural of rca4 is
  signal cy : std_logic_vector(4 downto 0);
begin
  cy(0) <= ci;
  gen: for i in 0 to 3 generate
    fa: entity work.fa_gate port map (a(i), b(i), cy(i), s(i), cy(i + 1));
  end generate;
  co <= cy(4);
end architecture structural;

-- ================= BCD adder =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bcdadd is                        -- a + b + cin -> BCD digit s, decimal carry cout
  port (a, b : in  std_logic_vector(3 downto 0);
        cin  : in  std_logic;
        s    : out std_logic_vector(3 downto 0);
        cout : out std_logic);
end entity bcdadd;

architecture structural of bcdadd is
  signal z, corr : std_logic_vector(3 downto 0);
  signal k, t1, t2, c, gnd, unused : std_logic;
begin
  gnd  <= '0';
  corr <= gnd & c & c & gnd;                          -- 0110 when c = 1
  add1: entity work.rca4 port map (a, b, cin, z, k);
  g1:   entity work.and2 port map (z(3), z(2), t1);
  g2:   entity work.and2 port map (z(3), z(1), t2);
  g3:   entity work.or3  port map (k, t1, t2, c);
  add2: entity work.rca4 port map (z, corr, gnd, s, unused);
  cout <= c;
end architecture structural;

architecture dataflow of bcdadd is
  signal z : unsigned(4 downto 0);
  signal c : std_logic;
begin
  z    <= ('0' & unsigned(a)) + ('0' & unsigned(b)) + unsigned'("0000" & cin);
  c    <= z(4) or (z(3) and z(2)) or (z(3) and z(1));
  s    <= std_logic_vector(z(3 downto 0) + 6) when c = '1' else std_logic_vector(z(3 downto 0));
  cout <= c;
end architecture dataflow;

architecture behavioral of bcdadd is
begin
  process (all)
    variable z : integer range 0 to 19;
  begin
    z := to_integer(unsigned(a)) + to_integer(unsigned(b));
    if cin = '1' then z := z + 1; end if;
    if z > 9 then
      s    <= std_logic_vector(to_unsigned((z + 6) mod 16, 4));
      cout <= '1';
    else
      s    <= std_logic_vector(to_unsigned(z, 4));
      cout <= '0';
    end if;
  end process;
end architecture behavioral;
