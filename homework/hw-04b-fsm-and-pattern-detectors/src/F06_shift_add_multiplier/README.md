# Exercise F06: (F06_shift_add_multiplier)

Exercise F06: Controller + Datapath — 4x4 Shift-and-Add Multiplier	40

Exercise F06: Controller + Datapath — 4x4 Shift-and-Add Multiplier (F06_shift_add_multiplier)

1. Step 1 (Understand & Timing Trace): Goal: Partition a 4x4 unsigned shift-and-add multiplier (mult4.v) into a 4-state FSM controller (IDLE -> ADD -> SHIFT -> ... -> DONE) and a datapath (registers ra[7:0], rb[3:0], acc[7:0], cnt[1:0]), and verify all 256 possible products (0x0 to 15x15) in tb_mult4.v.

Table F06.1: Step 1 Cycle-by-Cycle Execution Trace of mult4 Computing 13 x 11 = 143 (9 Clocks from start to done)

| Clock Cycle | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| State | IDLE | ADD (i=0) | SHIFT (i=0) | ADD (i=1) | SHIFT (i=1) | ADD (i=2) | SHIFT (i=2) | ADD (i=3) | SHIFT (i=3) | DONE |
| Ctrl Signals | load=1 | add=1(b0=1) | shift=1 | add=1(b0=1) | shift=1 | add=0(b0=0) | shift=1 | add=1(b0=1) | shift=1,last=1 | done=1 |
| ra[7:0] | 0x00 | 0x0D (13) | 0x0D -> 1A | 0x1A (26) | 0x1A -> 34 | 0x34 (52) | 0x34 -> 68 | 0x68 (104) | 0x68 -> D0 | 0xD0 |
| rb[3:0] | 0x0 | 4'b1011 | 1011->0101 | 4'b0101 | 0101->0010 | 4'b0010 | 0010->0001 | 4'b0001 | 0001->0000 | 4'b0000 |
| acc / p[7:0] | 0 | 0+13 = 13 | 13 | 13+26 = 39 | 39 | 39+0 = 39 | 39 | 39+104 = 143 | 143 | 143 (0x8F) |

Figure F06.1: Controller FSM State Diagram (Left) and Control/Datapath Partitioning Block Diagram (Right) for mult4

Table F06.2: Controller State Transition and Output Table for the 4x4 Shift-and-Add Multiplier (Steps 3 & 4)

| Current State | Code | Condition -> Next State | load (Mealy) | add (Mealy) | shift (Moore) | done (Moore) |
| --- | --- | --- | --- | --- | --- | --- |
| IDLE | 2'b00 | start=0 -> IDLE; start=1 -> ADD | start | 0 | 0 | 0 |
| ADD | 2'b01 | always -> SHIFT | 0 | b0 (rb[0]) | 0 | 0 |
| SHIFT | 2'b10 | last=0 -> ADD; last=1 (cnt==3) -> DONE | 0 | 0 | 1 | 0 |
| DONE | 2'b11 | always -> IDLE | 0 | 0 | 0 | 1 |

Step 5 — Exercise F06 Verilog HDL and Exhaustive 256-Product Testbench:

Step 5 — Exercise F06 Verilog HDL and Exhaustive 256-Product Testbench: (Continued)

Step 5 — Exercise F06 Verilog HDL and Exhaustive 256-Product Testbench: (Continued)

Step 5 — Exercise F06 Verilog HDL and Exhaustive 256-Product Testbench: (Continued)

Step 5 — Exercise F06 Verilog HDL and Exhaustive 256-Product Testbench: (Continued)

Step 5 — Exercise F06 Verilog HDL and Exhaustive 256-Product Testbench: (Continued)

Step 6 — Exercise F06 Icarus Verilog Simulation Output Log:

2. Exercise F06 Questions & Answers:
Q1: Which signals go from the controller to the datapath, and which go back?
Answer: Three control signals go from the controller to the datapath: load (initializes ra <= {4'b0, a}, rb <= b, acc <= 0, cnt <= 0), add (accumulates acc <= acc + ra when b0 == 1), and shift (shifts ra <= ra << 1, rb <= rb >> 1, and increments cnt <= cnt + 1). Two status signals go back from the datapath to the controller: b0 = rb[0] (the current LSB of the multiplier, deciding whether add is asserted in ADD) and last = (cnt == 2'd3) (indicating the 4th bit has been processed so SHIFT transitions to DONE).
Q2: How many clocks from start to done, and where does each one come from?
Answer: It takes exactly 9 clock cycles from the cycle where start = 1 is sampled in IDLE until the machine enters DONE (with done = 1): 1 clock edge for IDLE -> ADD (latching the operands via load), plus 4 iterations x 2 clocks/iteration (1 clock in ADD + 1 clock in SHIFT = 8 clocks), reaching DONE on the 9th rising clock edge.
Q3: How would you make the multiplier faster (one clock per bit)?
Answer: Because Verilog non-blocking assignments (<=) read the old register values on the right-hand side and update all registers simultaneously at the clock edge, we can merge the ADD and SHIFT states into a single RUN state that performs both operations on the same clock edge: if (rb[0]) acc <= acc + ra; ra <= ra << 1; rb <= rb >> 1; cnt <= cnt + 1;. That reduces the loop from 8 clocks (4 x 2) to 4 clocks (1 clock per bit, 5 clocks total from start to DONE).
