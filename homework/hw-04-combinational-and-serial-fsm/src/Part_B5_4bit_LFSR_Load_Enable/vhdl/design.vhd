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

-- DSD Homework 4 - B5: 4-bit LFSR with load and enable
-- Student: Chu Nguyen Phuoc Loc
library ieee;
use ieee.std_logic_1164.all;
entity lfsr4 is                         -- rst: q = 0001; load > en > hold
  port (clk, rst, load, en : in  std_logic;
        d                  : in  std_logic_vector(3 downto 0);
        q                  : out std_logic_vector(3 downto 0));
end entity lfsr4;

architecture structural of lfsr4 is
  signal qs, sh, m, dn : std_logic_vector(3 downto 0);
  signal fb : std_logic;
begin
  gfb: entity work.xor2 port map (qs(3), qs(2), fb);
  sh(0) <= fb;                           -- shift-in values (plain wires)
  sh(3 downto 1) <= qs(2 downto 0);
  bits: for i in 0 to 3 generate
    -- level 1: en ? shift : hold      level 2: load ? d : level 1
    m1: entity work.mux21 port map (qs(i), sh(i), en,   m(i));
    m2: entity work.mux21 port map (m(i),  d(i),  load, dn(i));
  end generate;
  f0: entity work.dffs port map (dn(0), clk, rst, qs(0));        -- q0 resets to 1
  ff: for i in 1 to 3 generate
    fi: entity work.dffr port map (dn(i), clk, rst, qs(i));
  end generate;
  q <= qs;
end architecture structural;

architecture dataflow of lfsr4 is
  signal q_reg, q_next : std_logic_vector(3 downto 0);
  signal fb : std_logic;
begin
  fb     <= q_reg(3) xor q_reg(2);
  q_next <= d when load = '1' else
            q_reg(2 downto 0) & fb when en = '1' else
            q_reg;
  reg: process (clk, rst)
  begin
    if rst = '1' then q_reg <= "0001";
    elsif rising_edge(clk) then q_reg <= q_next;
    end if;
  end process;
  q <= q_reg;
end architecture dataflow;

architecture behavioral of lfsr4 is
  signal q_int : std_logic_vector(3 downto 0);
begin
  process (clk, rst)
  begin
    if rst = '1' then
      q_int <= "0001";
    elsif rising_edge(clk) then
      if load = '1' then
        q_int <= d;
      elsif en = '1' then
        q_int <= q_int(2 downto 0) & (q_int(3) xor q_int(2));
      end if;
    end if;
  end process;
  q <= q_int;
end architecture behavioral;
