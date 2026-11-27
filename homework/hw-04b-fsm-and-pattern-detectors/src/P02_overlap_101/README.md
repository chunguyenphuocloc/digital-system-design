# Exercise P02: (P02_overlap_101)

Exercise P02: Overlapping or Not — Counting 101 Patterns	90

Exercise P02: Overlapping or Not — Counting 101 Patterns (P02_overlap_101)

1. Step 1 (Understand & Hand-Prediction Timing Table): Goal: Build both an overlapping Mealy 101 detector (zo, cnt_o) and a non-overlapping Mealy 101 detector (zn, cnt_n) inside one module (count101.v), predict both counts by hand for the 16-bit stream 1010101101011010, and verify by simulation.

Table P02.1: Step 1 Hand-Prediction and Cycle-by-Cycle Trace of 1010101101011010 (cnt_o = 6, cnt_n = 4)

| clk | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| din | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 1 | 1 | 0 | 1 | 0 |
| st_o | S0 | S1 | S10 | S1 | S10 | S1 | S10 | S1 | S1 | S10 | S1 | S10 | S1 | S1 | S10 | S1 |
| zo | 0 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 1 | 0 |
| cnt_o | 0 | 0 | 1 | 1 | 2 | 2 | 3 | 3 | 3 | 4 | 4 | 5 | 5 | 5 | 6 | 6 |
| st_n | S0 | S1 | S10 | S0 | S0 | S1 | S10 | S0 | S1 | S10 | S0 | S0 | S1 | S1 | S10 | S0 |
| zn | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 1 | 0 |
| cnt_n | 0 | 0 | 1 | 1 | 1 | 1 | 2 | 2 | 2 | 3 | 3 | 3 | 3 | 3 | 4 | 4 |

Figure P02.1: Comparison of Overlapping (Left: S_10 --1/1--> S_1) vs. Non-Overlapping (Right: S_10 --1/1--> S_IDLE) 101 Mealy Detectors

Table P02.2: State Transition Table Highlighting the Single Arrow Difference Between Overlapping and Non-Overlapping 101 FSMs

| Current State | Code | Remembers | Overlapping Next (din=0 / din=1) | Non-Overlapping Next (din=0 / din=1) | Mealy Output (zo / zn) |
| --- | --- | --- | --- | --- | --- |
| S_IDLE | 2'd0 | Nothing | din=0: S_IDLE | din=1: S_1 | din=0: S_IDLE | din=1: S_1 | 0 |
| S_1 | 2'd1 | ...1 | din=0: S_10   | din=1: S_1 | din=0: S_10   | din=1: S_1 | 0 |
| S_10 | 2'd2 | ...10 | din=0: S_IDLE | din=1: S_1 (OVERLAP) | din=0: S_IDLE | din=1: S_IDLE (RESET) | din==1 ? 1 : 0 |

Step 5 — Exercise P02 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise P02 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P02 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P02 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise P02 Icarus Verilog Simulation Output Log:

2. Exercise P02 Questions & Answers:
Q1: What are the two counts, and where are the extra overlapping matches?
Answer: For the 16-bit stream 1010101101011010 (clocks 0..15), the overlapping detector counts cnt_o = 6 matches (at clocks 2, 4, 6, 9, 11, and 14), whereas the non-overlapping detector counts cnt_n = 4 matches (at clocks 2, 6, 9, and 14). The 2 extra overlapping matches occur at clock 4 (bits[2..4] = 101, reusing the closing '1' at clock 2 of bits[0..2] = 101) and at clock 11 (bits[9..11] = 101, reusing the closing '1' at clock 9 of bits[7..9] = 101).
Q2: Which single arrow is different between the two machines?
Answer: Only the match arrow leaving state S_10 on input din = 1 differs: in the overlapping machine it goes to S_1 (S_10 --(1/1)--> S_1, remembering the closing '1' as a new prefix), whereas in the non-overlapping machine it goes to S_IDLE (S_10 --(1/1)--> S_IDLE, consuming all three bits).
Q3: Which kind does a UART 'start-of-frame' detector need, and which kind a bit-stuffing detector? (Hint: may a bit belong to two patterns?)
Answer: A UART frame detector (or packet preamble/frame-delimiter detector where payloads are disjoint frames) requires a NON-overlapping operation once a frame starts because the start bit and payload bits belong exclusively to one frame until the stop bit finishes. Conversely, a bit-stuffing / HDLC / USB flag detector scanning a raw bit stream for a forbidden run pattern (or overlapping flag sequence) must use an OVERLAPPING detector so that any bit suffix of one pattern that starts another pattern is never missed.
