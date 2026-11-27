# Exercise P04: (P04_regex_1_00plus_1)

Exercise P04: Pattern with Repetition — 1, Two or More 0s, Then 1	103

Exercise P04: Pattern with Repetition — 1, Two or More 0s, Then 1 (P04_regex_1_00plus_1)

1. Step 1 (Understand & 16-Bit Trace Table): Goal: Design a 4-state overlapping Mealy FSM (det_1_00p_1.v) that detects the variable-length regular expression 100+1 (a '1', followed by at least two '0's, closed by a '1', where the closing '1' also opens the next pattern), trace the 16-bit input 1001000110100001, and verify over 2,000 random bits.

Table P04.1: Step 1 Cycle-by-Cycle Trace of det_1_00p_1 on Input 1001000110100001 (Matches at Clocks 3, 7, 15)

| clk | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| din | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 1 |
| state (pre) | IDLE | S_1 | S_10 | S_100P | S_1 | S_10 | S_100P | S_100P | S_1 | S_1 | S_10 | S_1 | S_10 | S_100P | S_100P | S_100P |
| zero_cnt | 0 | 0 | 1 | 2 | 0 | 1 | 2 | 3 | 0 | 0 | 1 (<2!) | 0 | 1 | 2 | 3 | 4 |
| Mealy z | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |

Figure P04.1: State Diagram of the 4-State Overlapping Mealy FSM for Variable-Length Pattern 100+1

Table P04.2: State Transition and Output Table for Variable-Length Detector det_1_00p_1 (Steps 3 & 4)

| Current State | Code | Remembers | Next State (din = 0) | Next State (din = 1) | Mealy Output z |
| --- | --- | --- | --- | --- | --- |
| S_IDLE | 2'd0 | No '1' seen yet | S_IDLE (z = 0) | S_1 (z = 0) | 0 |
| S_1 | 2'd1 | Seen opening '1' | S_10 (z = 0) | S_1 (z = 0) | 0 |
| S_10 | 2'd2 | Seen '10' (only one 0) | S_100P (z = 0) | S_1 (z = 0, rejected) | 0 |
| S_100P | 2'd3 | Seen '100...0' (>=2 zeros) | S_100P (z = 0, SELF-LOOP) | S_1 (z = 1, MATCH & overlap) | din==1 ? 1 : 0 |

Step 5 — Exercise P04 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise P04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P04 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise P04 Icarus Verilog Simulation Output Log:

2. Exercise P04 Questions & Answers:
Q1: Which arrow is the 'loop' that accepts any number of 0s?
Answer: The self-loop arrow on state S_100P for input din = 0 (S_100P --(0/0)--> S_100P) is the repetition loop: once at least two 0s have been seen after a 1 (reaching S_100P), any number of additional 0s (3, 4, 100, ...) keeps the FSM in S_100P ready to output z = 1 as soon as the closing 1 arrives.
Q2: In which clocks is z = 1 for the trace input, and why not at clock 10?
Answer: As verified in Table P04.1 and the simulation log, z = 1 at clocks 3 (closing 1001 in bits 0..3), 7 (closing 10001 in bits 3..7, overlapping on bit 3), and 15 (closing 100001 in bits 10..15, overlapping on bit 10). At clock 10, din = 1 arrives when the machine is in state S_10 (not S_100P) because only a single 0 (at clock 9) occurred after the 1 at clock 8 (forming '101' instead of '100+1'); therefore z = 0 at clock 10, and that 1 at clock 10 instead becomes the opening 1 of the final pattern 100001!
Q3: Change the machine to detect exactly two 0s (only 1001). Which arrow changes?
Answer: To detect only 1001 (rejecting 3 or more 0s), the self-loop on state S_100P for input din = 0 changes from S_100P to S_IDLE (S_100P: next_state = din ? S_1 : S_IDLE;), because a third consecutive 0 ('1000') invalidates 1001 and cannot be the start of a new 1001 until another 1 arrives.
