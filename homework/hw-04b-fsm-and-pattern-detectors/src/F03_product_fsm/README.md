# Exercise F03: (F03_product_fsm)

Exercise F03: Product Machine — Odd 1s and Even 0s	17

Exercise F03: Product Machine — Odd 1s and Even 0s (F03_product_fsm)

1. Step 1 (Understand & Timing Example): Goal: Construct a 4-state Moore product machine (odd1_even0.v) from two orthogonal 2-state parity machines (1s parity and 0s parity) that asserts z = 1 whenever the cumulative number of 1s received is odd AND the cumulative number of 0s received is even.

Table F03.1: Step 1 Timing Example for the Odd-1s and Even-0s Product Moore Machine

| Clock Cycle | Reset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| din | - | 1 | 0 | 0 | 1 | 1 | 0 | 1 | 0 |
| (cnt1, cnt0) | (0,0) | (1,0) | (1,1) | (1,2) | (2,2) | (3,2) | (3,3) | (4,3) | (4,4) |
| State [p1,p0] | E1_E0 (00) | O1_E0 (10) | O1_O0 (11) | O1_E0 (10) | E1_E0 (00) | O1_E0 (10) | O1_O0 (11) | E1_O0 (01) | E1_E0 (00) |
| Moore z | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 0 | 0 |

Figure F03.1: Component 2-State Parity Machines (Left) and 4-State Cartesian Product Moore Machine (Right)

Table F03.2: State Transition and Output Table for the 4-State Product Machine (Steps 3 & 4)

| Current State | Code [p1,p0] | Meaning (Parity of 1s, Parity of 0s) | Next (din = 0) | Next (din = 1) | Output z |
| --- | --- | --- | --- | --- | --- |
| S_E1_E0 | 2'b00 | Even number of 1s, Even number of 0s (Reset) | S_E1_O0 (01) | S_O1_E0 (10) | 0 |
| S_E1_O0 | 2'b01 | Even number of 1s, Odd number of 0s | S_E1_E0 (00) | S_O1_O0 (11) | 0 |
| S_O1_E0 | 2'b10 | Odd number of 1s, Even number of 0s (Match) | S_O1_O0 (11) | S_E1_E0 (00) | 1 |
| S_O1_O0 | 2'b11 | Odd number of 1s, Odd number of 0s | S_O1_E0 (10) | S_E1_O0 (01) | 0 |

Step 5 — Exercise F03 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise F03 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F03 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise F03 Icarus Verilog Simulation Output Log:

2. Exercise F03 Questions & Answers:
Q1: Why are 4 states enough for an input of any length?
Answer: Determining whether the future count of 1s is odd and the future count of 0s is even does not require remembering the exact integer counts (cnt1, cnt0), which grow without bound; it only requires remembering their residues modulo 2: (cnt1 mod 2) in {0, 1} and (cnt0 mod 2) in {0, 1}. Because there are only 2 x 2 = 4 equivalence classes of (cnt1 mod 2, cnt0 mod 2), 4 states suffice for an input stream of arbitrary (even infinite) length.
Q2: How many states would you need for 'number of 1s divisible by 3 and number of 0s even'?
Answer: Tracking 'number of 1s divisible by 3' requires 3 states for the remainder of 1s modulo 3 (cnt1 mod 3 in {0, 1, 2}), while tracking 'number of 0s even' requires 2 states for the remainder of 0s modulo 2 (cnt0 mod 2 in {0, 1}). The Cartesian product machine therefore requires 3 x 2 = 6 states.
Q3: Which arrows does a 0 input never use?
Answer: When din = 0 arrives, the count of 0s increments by 1 (toggling p0 between E0 and O0) while the count of 1s remains unchanged (p1 stays fixed). Therefore, a 0 input only uses the 4 horizontal arrows (E1_E0 <-> E1_O0 and O1_E0 <-> O1_O0) and never uses any of the 4 vertical arrows that change the 1s parity (E1_E0 <-> O1_E0 or E1_O0 <-> O1_O0).
