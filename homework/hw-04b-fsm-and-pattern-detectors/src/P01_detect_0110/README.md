# Exercise P01: (P01_detect_0110)

Exercise P01: The 0110 Detector, Moore and Mealy, Overlapping	82

Exercise P01: The 0110 Detector, Moore and Mealy, Overlapping (P01_detect_0110)

1. Step 1 (Understand & Homework Table 4 Timing Table): Goal: Design an overlapping 0110 pattern detector as both a 5-state Moore machine (det0110_moore.v) and a 4-state Mealy machine (det0110_mealy.v), complete Homework Table 4 for the 13-bit stream 0 1 1 0 1 1 0 0 1 1 0 1 0, and verify both against a 4-bit shift-register golden model over 2,000 random bits.

Table P01.1: Completed Timing Table (Homework Table 4) for Overlapping 0110 Moore and Mealy Detectors

| clock | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| din | 0 | 1 | 1 | 0 | 1 | 1 | 0 | 0 | 1 | 1 | 0 | 1 | 0 |
| Mealy state (pre) | IDLE | S_0 | S_01 | S_011 | S_0 | S_01 | S_011 | S_0 | S_0 | S_01 | S_011 | S_0 | S_01 |
| Mealy z | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 |
| Moore z (pre-edge) | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 |
| Moore z (post-edge) | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 |

Figure P01.1: State Diagrams of the Overlapping 0110 Pattern Detector: 5-State Moore (Top) and 4-State Mealy (Bottom)

Table P01.2: State Transition and Output Tables for det0110_moore (5 States) and det0110_mealy (4 States)

| Machine | Current State | Code | Remembers | Next (din = 0) | Next (din = 1) | Output z |
| --- | --- | --- | --- | --- | --- | --- |
| Moore (5-st) | S_IDLE | 3'd0 | No prefix | S_0 | S_IDLE | 0 |
| Moore (5-st) | S_0 | 3'd1 | ...0 | S_0 | S_01 | 0 |
| Moore (5-st) | S_01 | 3'd2 | ...01 | S_0 | S_011 | 0 |
| Moore (5-st) | S_011 | 3'd3 | ...011 | S_0110 (Match) | S_IDLE | 0 |
| Moore (5-st) | S_0110 | 3'd4 | ...0110 | S_0 (overlap) | S_01 (overlap) | 1 |
| Mealy (4-st) | S_IDLE | 2'd0 | No prefix | S_0 (z=0) | S_IDLE (z=0) | 0 |
| Mealy (4-st) | S_0 | 2'd1 | ...0 | S_0 (z=0) | S_01 (z=0) | 0 |
| Mealy (4-st) | S_01 | 2'd2 | ...01 | S_0 (z=0) | S_011 (z=0) | 0 |
| Mealy (4-st) | S_011 | 2'd3 | ...011 | S_0 (z=1 MATCH!) | S_IDLE (z=0) | din==0 ? 1 : 0 |

Step 5 — Exercise P01 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise P01 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P01 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P01 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P01 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise P01 Icarus Verilog Simulation Output Log:

2. Exercise P01 Questions & Answers:
Q1: Where does each machine go after a match, and why?
Answer: Because the last bit '0' of a matched '0110' can also serve as the opening '0' of a new overlapping '0110' (as in 0110110), the Mealy machine transitions on its match arrow (S_011 with din = 0, z = 1) directly to state S_0 (remembering that one '0' has already been seen). In the Moore machine, the match is reported inside state S_0110 (which itself already remembers '...0110', ending in '0'); from S_0110, if the next input is din = 1, the last two bits are '01' so it transitions to S_01, and if din = 0, the last bit is '0' so it transitions to S_0.
Q2: In which clocks does each machine report a match for the input above?
Answer: For din = 0 1 1 0 1 1 0 0 1 1 0 1 0 (clocks 0..12), the pattern 0110 finishes at bit indices 3, 6 (overlapping with bit 3), and 10. Therefore, the Mealy machine asserts z = 1 during clocks 3, 6, and 10. The Moore machine enters state S_0110 on the rising clock edges of clocks 3, 6, and 10, so its output z = 1 is observed during clocks 4, 7, and 11 (one clock cycle after each Mealy pulse).
Q3: Change the Mealy machine to NON-overlapping. Which arrow changes?
Answer: Only a single arrow changes in det0110_mealy: the match transition from state S_011 on input din = 0 (which outputs z = 1) changes its destination from S_0 to S_IDLE (S_011: next_state = din ? S_IDLE : S_IDLE;), discarding the closing '0' so that the next match must begin with a fresh '0'.
