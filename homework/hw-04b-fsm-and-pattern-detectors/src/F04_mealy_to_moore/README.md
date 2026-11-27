# Exercise F04: (F04_mealy_to_moore)

Exercise F04: From Mealy to Moore — Previous-Bit Equality	23

Exercise F04: From Mealy to Moore — Previous-Bit Equality (F04_mealy_to_moore)

1. Step 1 (Understand & Timing Table): Goal: Design a 3-state Mealy machine (eq_mealy.v) that asserts z = 1 when the current input bit din equals the previous input bit (with z = 0 on the very first bit after reset), convert it systematically into a 5-state Moore machine (eq_moore.v) by splitting states L0 and L1 according to incoming arrow outputs, and compare their cycle-by-cycle timing.

Table F04.1: Step 1 Timing Comparison of 3-State Mealy (eq_mealy) and 5-State Moore (eq_moore) on 0 0 1 1 1 0 0 1 0 1 1 0

| Clock Cycle | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| din | 0 | 0 | 1 | 1 | 1 | 0 | 0 | 1 | 0 | 1 | 1 | 0 |
| Mealy state (pre) | START | L0 | L0 | L1 | L1 | L1 | L0 | L0 | L1 | L0 | L1 | L1 |
| Mealy z (in clk) | 0 | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 0 | 1 | 0 |
| Moore state (post) | L0_NEQ | L0_EQ | L1_NEQ | L1_EQ | L1_EQ | L0_NEQ | L0_EQ | L1_NEQ | L0_NEQ | L1_NEQ | L1_EQ | L0_NEQ |
| Moore z (post) | 0 | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 0 | 1 | 0 |

Figure F04.1: State Diagrams of the 3-State Mealy Machine (Left) and Equivalent 5-State Moore Machine (Right)

Table F04.2: Combined State Transition and Output Tables for eq_mealy (3 States) and eq_moore (5 States)

| Machine | Current State | Code | Next (din = 0) | Next (din = 1) | Output z |
| --- | --- | --- | --- | --- | --- |
| Mealy (3-st) | START | 2'd0 | L0 (z = 0) | L1 (z = 0) | din=0 -> 0; din=1 -> 0 |
| Mealy (3-st) | L0 (last=0) | 2'd1 | L0 (z = 1) | L1 (z = 0) | din=0 -> 1; din=1 -> 0 |
| Mealy (3-st) | L1 (last=1) | 2'd2 | L0 (z = 0) | L1 (z = 1) | din=0 -> 0; din=1 -> 1 |
| Moore (5-st) | START | 3'd0 | L0_NEQ (3'd1) | L1_NEQ (3'd3) | 0 (Moore) |
| Moore (5-st) | L0_NEQ | 3'd1 | L0_EQ  (3'd2) | L1_NEQ (3'd3) | 0 (Moore) |
| Moore (5-st) | L0_EQ | 3'd2 | L0_EQ  (3'd2) | L1_NEQ (3'd3) | 1 (Moore) |
| Moore (5-st) | L1_NEQ | 3'd3 | L0_NEQ (3'd1) | L1_EQ  (3'd4) | 0 (Moore) |
| Moore (5-st) | L1_EQ | 3'd4 | L0_NEQ (3'd1) | L1_EQ  (3'd4) | 1 (Moore) |

Step 5 — Exercise F04 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise F04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise F04 Icarus Verilog Simulation Output Log:

2. Exercise F04 Questions & Answers:
Q1: How many states does the Moore machine have, and why?
Answer: The Moore machine has 5 states. In the 3-state Mealy machine, START has no incoming transitions (only reset with z = 0, so it stays 1 state), whereas L0 is entered both by arrows with z = 0 (from START on 0 and from L1 on 0) and by an arrow with z = 1 (self-loop from L0 on 0), so L0 must split into 2 Moore states (L0_NEQ with z = 0 and L0_EQ with z = 1). Similarly, L1 is entered by arrows with z = 0 and z = 1, so L1 splits into 2 Moore states (L1_NEQ with z = 0 and L1_EQ with z = 1), yielding 1 + 2 + 2 = 5 states.
Q2: Read the trace: in which clock does each machine say 'equal' for the input 0 0 1 1 1 0 ...?
Answer: For the input bits at clocks 0, 1, 2, 3, 4, 5 (din = 0, 0, 1, 1, 1, 0): the equal pairs occur when din[1]=0 matches din[0]=0, din[3]=1 matches din[2]=1, and din[4]=1 matches din[3]=1. The Mealy machine asserts z = 1 immediately during clock cycles 1, 3, and 4 as soon as din is applied. The Moore machine transitions into L0_EQ / L1_EQ on the rising clock edges at the end of clocks 1, 3, and 4 (remaining high for one clock cycle after each edge).
Q3: Give one reason to prefer each version.
Answer: Prefer the Mealy machine when minimum state flip-flops (2 FFs for 3 states vs. 3 FFs for 5 states) and zero-cycle reaction latency within the current clock cycle are required. Prefer the Moore machine when the output z drives downstream synchronous or edge-sensitive logic and must be purely synchronous to the clock without combinational feedthrough glitches from noisy or late-arriving changes on din.
