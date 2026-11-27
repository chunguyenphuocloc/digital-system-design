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

-- DSD Homework 4 - B3: BCD to Excess-3 converter (inputs 10..15 are don't care)
-- Student: Chu Nguyen Phuoc Loc
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bcd2xs3 is                       -- x = b + 3 for b = 0..9
  port (b : in  std_logic_vector(3 downto 0);
        x : out std_logic_vector(3 downto 0));
end entity bcd2xs3;

architecture structural of bcd2xs3 is
  signal b2_n, b1_n, b0_n : std_logic;
  signal a21, a20, u1, u2, u3, v1, v2 : std_logic;
begin
  i2: entity work.inv  port map (b(2), b2_n);
  i1: entity work.inv  port map (b(1), b1_n);
  i0: entity work.inv  port map (b(0), b0_n);
  g1: entity work.and2 port map (b(2), b(1), a21);
  g2: entity work.and2 port map (b(2), b(0), a20);
  g3: entity work.or3  port map (b(3), a21, a20, x(3));
  g4: entity work.and2 port map (b2_n, b(1), u1);
  g5: entity work.and2 port map (b2_n, b(0), u2);
  g6: entity work.and3 port map (b(2), b1_n, b0_n, u3);
  g7: entity work.or3  port map (u1, u2, u3, x(2));
  g8: entity work.and2 port map (b(1), b(0), v1);
  g9: entity work.and2 port map (b1_n, b0_n, v2);
  g10: entity work.or2 port map (v1, v2, x(1));
  x(0) <= b0_n;                         -- plain wire (the b0' rail itself)
end architecture structural;

architecture dataflow of bcd2xs3 is
begin
  x(3) <= b(3) or (b(2) and b(1)) or (b(2) and b(0));
  x(2) <= ((not b(2)) and b(1)) or ((not b(2)) and b(0))
          or (b(2) and (not b(1)) and (not b(0)));
  x(1) <= (b(1) and b(0)) or ((not b(1)) and (not b(0)));
  x(0) <= not b(0);
end architecture dataflow;

architecture behavioral of bcd2xs3 is
begin
  process (all)
  begin
    if unsigned(b) <= 9 then
      x <= std_logic_vector(unsigned(b) + 3);
    else
      x <= (others => '-');             -- don't care
    end if;
  end process;
end architecture behavioral;
