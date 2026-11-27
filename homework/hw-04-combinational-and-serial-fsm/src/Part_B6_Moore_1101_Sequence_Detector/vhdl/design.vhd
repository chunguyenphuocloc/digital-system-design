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

-- DSD Homework 4 - B6: Moore "1101" sequence detector (overlapping)
-- Student: Chu Nguyen Phuoc Loc
library ieee;
use ieee.std_logic_1164.all;
entity det1101 is                       -- z = 1 for one clock after ...1101 was received
  port (clk, rst, x : in  std_logic;
        z           : out std_logic);
end entity det1101;

-- one-hot, 5 flip-flops:
-- n0 = x'(s0+s1+s3+s4)  n1 = x s0  n2 = x(s1+s2+s4)  n3 = x' s2  n4 = x s3  z = s4
architecture structural of det1101 is
  signal s, n : std_logic_vector(4 downto 0);
  signal x_n, o0, o2 : std_logic;
begin
  gx:  entity work.inv  port map (x, x_n);
  go0: entity work.or4  port map (s(0), s(1), s(3), s(4), o0);
  gn0: entity work.and2 port map (x_n, o0, n(0));
  gn1: entity work.and2 port map (x, s(0), n(1));
  go2: entity work.or3  port map (s(1), s(2), s(4), o2);
  gn2: entity work.and2 port map (x, o2, n(2));
  gn3: entity work.and2 port map (x_n, s(2), n(3));
  gn4: entity work.and2 port map (x, s(3), n(4));
  f0:  entity work.dffs port map (n(0), clk, rst, s(0));   -- S0 is the reset state
  f1:  entity work.dffr port map (n(1), clk, rst, s(1));
  f2:  entity work.dffr port map (n(2), clk, rst, s(2));
  f3:  entity work.dffr port map (n(3), clk, rst, s(3));
  f4:  entity work.dffr port map (n(4), clk, rst, s(4));
  z <= s(4);                                               -- Moore output
end architecture structural;

-- binary code S0 = 000 ... S4 = 100
architecture dataflow of det1101 is
  signal cs, ns : std_logic_vector(2 downto 0);
begin
  ns <= "001" when cs = "000" and x = '1' else
        "000" when cs = "000" else
        "010" when cs = "001" and x = '1' else
        "000" when cs = "001" else
        "010" when cs = "010" and x = '1' else
        "011" when cs = "010" else
        "100" when cs = "011" and x = '1' else
        "000" when cs = "011" else
        "010" when cs = "100" and x = '1' else
        "000";
  z <= '1' when cs = "100" else '0';
  reg: process (clk, rst)
  begin
    if rst = '1' then cs <= "000";
    elsif rising_edge(clk) then cs <= ns;
    end if;
  end process;
end architecture dataflow;

architecture behavioral of det1101 is
  type state_t is (S0, S1, S2, S3, S4);
  signal state, nstate : state_t;
begin
  sreg: process (clk, rst)                -- state register
  begin
    if rst = '1' then state <= S0;
    elsif rising_edge(clk) then state <= nstate;
    end if;
  end process;

  nxt: process (all)                      -- next state + Moore output
  begin
    nstate <= S0;
    z      <= '0';
    case state is
      when S0 => if x = '1' then nstate <= S1; else nstate <= S0; end if;
      when S1 => if x = '1' then nstate <= S2; else nstate <= S0; end if;
      when S2 => if x = '1' then nstate <= S2; else nstate <= S3; end if;
      when S3 => if x = '1' then nstate <= S4; else nstate <= S0; end if;
      when S4 => z <= '1';
                 if x = '1' then nstate <= S2; else nstate <= S0; end if;
    end case;
  end process;
end architecture behavioral;
