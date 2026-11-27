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

-- DSD Homework 4 - B1: 4-bit prime-number detector
-- Student: Chu Nguyen Phuoc Loc
-- p = n3'n2'n1 + n3'n1n0 + n2'n1n0 + n2n1'n0   (primes 2,3,5,7,11,13) - equation of Figure 4
library ieee;
use ieee.std_logic_1164.all;
entity prime4 is                        -- p = 1 for 2, 3, 5, 7, 11, 13
  port (n : in  std_logic_vector(3 downto 0);
        p : out std_logic);
end entity prime4;

architecture structural of prime4 is
  signal n3_n, n2_n, n1_n : std_logic;
  signal t1, t2, t3, t4   : std_logic;
begin
  i3: entity work.inv  port map (n(3), n3_n);
  i2: entity work.inv  port map (n(2), n2_n);
  i1: entity work.inv  port map (n(1), n1_n);
  a1: entity work.and3 port map (n3_n, n2_n, n(1), t1);   -- 2, 3
  a2: entity work.and3 port map (n3_n, n(1), n(0), t2);   -- 3, 7
  a3: entity work.and3 port map (n2_n, n(1), n(0), t3);   -- 3, 11
  a4: entity work.and3 port map (n(2), n1_n, n(0), t4);   -- 5, 13
  o1: entity work.or4  port map (t1, t2, t3, t4, p);
end architecture structural;

architecture dataflow of prime4 is
begin
  p <= ((not n(3)) and (not n(2)) and n(1))
    or ((not n(3)) and n(1) and n(0))
    or ((not n(2)) and n(1) and n(0))
    or (n(2) and (not n(1)) and n(0));
end architecture dataflow;

architecture behavioral of prime4 is
begin
  process (all)
  begin
    case n is
      when "0010" | "0011" | "0101" | "0111" | "1011" | "1101" => p <= '1';
      when others => p <= '0';
    end case;
  end process;
end architecture behavioral;
