# Exercise P05: (P05_keyword_DSD)

Exercise P05: Find the Keyword "DSD" in a Character Stream	109

Exercise P05: Find the Keyword "DSD" in a Character Stream (P05_keyword_DSD)

1. Step 1 (Understand & 20-Character Stream Trace Table): Goal: Design a 3-state ASCII byte-stream detector (det_dsd.v) with states IDLE, GOT_D, GOT_DS gated by clock-enable valid that pulses match = 1 for one clock cycle immediately after the closing 'D' of every overlapping "DSD" occurrence, and test it on "xDSDSDzDDSDqDSSDSDDS" and 2,000 random bytes.

Table P05.1: Step 1 Character-by-Character Trace of "xDSDSDzDDSDqDSSDSDDS" (4 Matches at Indices 3, 5, 10, 17)

| Char Index | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ch (ASCII) | x | D | S | D | S | D | z | D | D | S | D | q | D | S | S | D | S | D | D | S |
| State (post) | ID | GD | GDS | GD | GDS | GD | ID | GD | GD | GDS | GD | ID | GD | GDS | ID | GD | GDS | GD | GD | GDS |
| match (post) | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 |

Figure P05.1: State Diagram of the 3-State Keyword "DSD" Detector FSM Gated by valid

Table P05.2: State Transition and Registered Match Output Table for det_dsd (Steps 3 & 4)

| Current State | Code | valid = 0 | valid=1, ch=='D' | valid=1, ch=='S' | valid=1, ch!=D,S | Registered match (next clk) |
| --- | --- | --- | --- | --- | --- | --- |
| IDLE | 2'd0 | IDLE (hold) | GOT_D | IDLE | IDLE | 0 |
| GOT_D | 2'd1 | GOT_D (hold) | GOT_D (stay!) | GOT_DS | IDLE | 0 |
| GOT_DS | 2'd2 | GOT_DS (hold) | GOT_D (OVERLAP!) | IDLE | IDLE | (valid && ch=='D') ? 1 : 0 |

Step 5 — Exercise P05 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise P05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise P05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise P05 Icarus Verilog Simulation Output Log:

2. Exercise P05 Questions & Answers:
Q1: How many matches are in the test text, and where?
Answer: There are 4 matches in the 20-character string "xDSDSDzDDSDqDSSDSDDS" (0-indexed characters 0..19): (1) Match #1 at index 3 (substring chars[1..3] = "DSD"); (2) Match #2 at index 5 (overlapping substring chars[3..5] = "DSD" inside "DSDSD"); (3) Match #3 at index 10 (substring chars[8..10] = "DSD" inside "DDSD"); and (4) Match #4 at index 17 (substring chars[15..17] = "DSD" inside "DSSDSDDS").
Q2: Why does GOT_D go to GOT_D (not IDLE) on another 'D'?
Answer: State GOT_D represents 'the most recent valid character was D'. If another 'D' arrives immediately (as in "DDSD" at indices 7..10 of the test string), that second 'D' is itself a valid first letter of "DSD". If GOT_D went to IDLE on 'D', the substring "DDSD" would wrongly reset to IDLE on the second 'D' and fail to detect Match #3 at index 10!
Q3: Why does the FSM move only when valid = 1?
Answer: When connected behind a UART receiver (such as uart_rx from Exercise F10 running at 50 MHz with 115,200 baud), a new byte arrives only once every 4340 clock cycles, signaled by valid = 1 for a single clock period while valid = 0 during the 4339 idle clocks in between. If the FSM did not hold its state when valid = 0, it would sample the static ch[7:0] bus on every 50 MHz clock edge—interpreting a single transmitted 'D' as thousands of consecutive 'D's and failing to see 'D' followed 4340 clocks later by 'S' and 'D'.
