# Exercise F09: (F09_car_park)

Exercise F09: Car-Park Gate — Count Cars with Two Light Beams	62

Exercise F09: Car-Park Gate — Count Cars with Two Light Beams (F09_car_park)

1. Step 1 (Understand & Timing Table): Goal: Design a 7-state directional sensor FSM and saturating counter (car_park.v) decoding two light beams a (outside) and b (inside) to count entering cars (00 -> 10 -> 11 -> 01 -> 00) and exiting cars (00 -> 01 -> 11 -> 10 -> 00) while rejecting cars that turn back at any point.

Table F09.1: Step 1 Sensor Beam Sequences for Complete Entry, Complete Exit, and Rejected Turn-Backs

| Event Sequence | Step 0 | Step 1 | Step 2 | Step 3 | Step 4 | Step 5 | Net Effect on Counter |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Complete Entry | ab=00 (IDLE) | ab=10 (IN_10) | ab=11 (IN_11) | ab=01 (IN_01) | ab=00 (IDLE) | - | enter=1 on Step 4 -> count+1 |
| Complete Exit | ab=00 (IDLE) | ab=01 (OUT_01) | ab=11 (OUT_11) | ab=10 (OUT_10) | ab=00 (IDLE) | - | leave=1 on Step 4 -> count-1 |
| Entry Turn-Back | ab=00 (IDLE) | ab=10 (IN_10) | ab=11 (IN_11) | ab=10 (IN_10) | ab=00 (IDLE) | - | enter=0, leave=0 -> count+0 |
| Deep Turn-Back | ab=00 (IDLE) | ab=10 (IN_10) | ab=11 (IN_11) | ab=01 (IN_01) | ab=11 (IN_11) | ab=10->00 | enter=0, leave=0 -> count+0 |

Figure F09.1: 7-State Bidirectional Car-Park Gate FSM State Diagram Showing Entry Path, Exit Path, and Turn-Back Arrows

Table F09.2: Complete State Transition and Mealy Output Table for car_park (Steps 3 & 4)

| Current State | Code | Next (ab=00) | Next (ab=10) | Next (ab=11) | Next (ab=01) | Mealy (enter, leave) |
| --- | --- | --- | --- | --- | --- | --- |
| IDLE | 3'd0 | IDLE (hold) | IN_10 (start in) | IDLE (fault) | OUT_01 (start out) | 0, 0 |
| IN_10 | 3'd1 | IDLE (back out) | IN_10 (hold) | IN_11 (advance) | IDLE (fault) | 0, 0 |
| IN_11 | 3'd2 | IDLE (fault) | IN_10 (reverse) | IN_11 (hold) | IN_01 (advance) | 0, 0 |
| IN_01 | 3'd3 | IDLE (COMPLETE!) | IDLE (fault) | IN_11 (reverse) | IN_01 (hold) | ab==00 ? (1,0) : (0,0) |
| OUT_01 | 3'd4 | IDLE (back in) | IDLE (fault) | OUT_11 (advance) | OUT_01 (hold) | 0, 0 |
| OUT_11 | 3'd5 | IDLE (fault) | OUT_10 (advance) | OUT_11 (hold) | OUT_01 (reverse) | 0, 0 |
| OUT_10 | 3'd6 | IDLE (COMPLETE!) | OUT_10 (hold) | OUT_11 (reverse) | IDLE (fault) | ab==00 ? (0,1) : (0,0) |

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F09 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise F09 Icarus Verilog Simulation Output Log:

2. Exercise F09 Questions & Answers:
Q1: Why do the states remember the direction (IN... / OUT...) and not only the beam values?
Answer: The instant beam pattern ab alone is ambiguous: for example, ab = 01 occurs both when an entering car is at the final stage of entering (after 00 -> 10 -> 11 -> 01) and when an exiting car has just broken the inside beam (00 -> 01). When ab subsequently returns to 00, the FSM must know whether the car arrived at 01 via the entering sequence (IN_01 -> pulse enter = 1) or merely backed away from the inside beam without exiting (OUT_01 -> pulse nothing). Separate IN_* and OUT_* states encode the historical direction of travel.
Q2: Which arrows handle a car that turns back?
Answer: Six reverse-step arrows handle turn-backs at any depth: on the entering branch, IN_01 --(ab=11)--> IN_11, IN_11 --(ab=10)--> IN_10, and IN_10 --(ab=00)--> IDLE (with enter = 0); on the exiting branch, OUT_10 --(ab=11)--> OUT_11, OUT_11 --(ab=01)--> OUT_01, and OUT_01 --(ab=00)--> IDLE (with leave = 0).
Q3: Why are enter and leave Mealy pulses on the last arrow?
Answer: Producing enter = (state == IN_01) && (ab == 2'b00) and leave = (state == OUT_10) && (ab == 2'b00) as Mealy outputs on the final transition back to IDLE guarantees that the pulse is asserted for exactly one clock cycle as the car clears the second beam and returns directly to IDLE, without needing two extra dedicated Moore states (ENTER_DONE and LEAVE_DONE) that would waste a clock cycle while ab is already 00.
