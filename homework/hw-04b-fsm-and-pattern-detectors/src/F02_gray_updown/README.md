# Exercise F02: (F02_gray_updown)

Exercise F02: 2-Bit Gray-Code Up/Down Counter as an FSM	11

Exercise F02: 2-Bit Gray-Code Up/Down Counter as an FSM (F02_gray_updown)

1. Step 1 (Understand & Timing Example): Goal: Design a 2-bit Gray-code up/down counter (gray2.v) with enable en and direction up as a three-block Moore FSM where the state encoding is chosen identically to the Gray sequence (00 -> 01 -> 11 -> 10 -> 00) so that assign q = state; requires zero output logic gates.

Table F02.1: Step 1 Timing Example for 2-Bit Gray-Code Up/Down Counter (4 Steps Up, 1 Hold, 4 Steps Down)

| Clock Cycle | 0 (rst) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| en | 0 | 1 | 1 | 1 | 1 | 0 | 1 | 1 | 1 | 1 |
| up | 1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| state / q[1:0] | 00 | 01 | 11 | 10 | 00 | 00 (hold) | 10 | 11 | 01 | 00 |
| Hamming dist. | - | 1 bit | 1 bit | 1 bit | 1 bit | 0 bits | 1 bit | 1 bit | 1 bit | 1 bit |

Figure F02.1: State Diagram of the 2-Bit Gray-Code Up/Down Counter Moore FSM (Direct Gray State Encoding)

Table F02.2: State Transition and Output Table for 2-Bit Gray-Code Up/Down Counter (Steps 3 & 4)

| Current State | localparam Code | Next (en=0, up=X) | Next (en=1, up=1: UP) | Next (en=1, up=0: DOWN) | Output q[1:0] |
| --- | --- | --- | --- | --- | --- |
| G0 | 2'b00 | G0 (2'b00) | G1 (2'b01) | G3 (2'b10) | 2'b00 |
| G1 | 2'b01 | G1 (2'b01) | G2 (2'b11) | G0 (2'b00) | 2'b01 |
| G2 | 2'b11 | G2 (2'b11) | G3 (2'b10) | G1 (2'b01) | 2'b11 |
| G3 | 2'b10 | G3 (2'b10) | G0 (2'b00) | G2 (2'b11) | 2'b10 |

Step 5 — Exercise F02 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise F02 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F02 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F02 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise F02 Icarus Verilog Simulation Output Log:

2. Exercise F02 Questions & Answers:
Q1: Why is it useful that q is the state register itself?
Answer: Driving the output directly from the state flip-flops (assign q = state;) has two major hardware advantages: (1) it eliminates output-decoding LUTs and propagation delay after the flip-flops (minimizing clock-to-output delay t_co), and (2) because the flip-flops themselves hold the Gray code and only one flip-flop changes per clock edge, the outputs q[1:0] are 100% glitch-free (no combinational decoding hazards when passing to asynchronous or cross-clock-domain circuits).
Q2: What would change if you encoded the states as 00, 01, 10, 11 (binary)?
Answer: With binary state encoding (S0=00, S1=01, S2=10, S3=11), the output block would need an explicit XOR gate assign q = {state[1], state[1] ^ state[0]}; (binary-to-Gray converter). Furthermore, when the binary state transitions from S1 (01) to S2 (10) or S3 (11) to S0 (00), both state flip-flops toggle simultaneously; any slight skew between state[1] and state[0] arriving at the XOR gate produces a transient combinational glitch on q[0], defeating the glitch-free property of a Gray counter.
