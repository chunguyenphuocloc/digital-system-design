# Exercise P03: (P03_shiftreg_detector)

Exercise P03: A Pattern Detector Without a State Diagram	98

Exercise P03: A Pattern Detector Without a State Diagram (P03_shiftreg_detector)

1. Step 1 (Architecture & Timing Startup Table): Goal: Build a programmable N-bit pattern detector (det_sr.v) using an (N-1)-bit shift register window, a saturating startup counter, and an N-bit comparator ({window, din} == pattern), prove that it produces the exact same output bit-for-bit as det0110_mealy over 3,000 random bits, and evaluate the hardware trade-offs between shift-register and FSM detectors.

Table P03.1: Step 1 Shift-Register Window Startup Gating and Comparison Trace for pattern = 4'b0110

| Clock Cycle | 0 (after rst) | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| din | 0 | 1 | 1 | 0 | 1 | 1 | 0 |
| window[2:0] (last 3 bits) | 3'bxxx (000) | 3'bxx0 | 3'bx01 | 3'b011 | 3'b110 | 3'b101 | 3'b011 |
| valid_cnt (saturates at 3) | 0 (<3: inhibit) | 1 (<3: inhibit) | 2 (<3: inhibit) | 3 (ready!) | 3 (ready!) | 3 (ready!) | 3 (ready!) |
| {window, din} == 4'b0110 | False | False | False | True (0110) | False (1101) | False (1011) | True (0110) |
| Output z | 0 | 0 | 0 | 1 | 0 | 0 | 1 |

Figure P03.1: Block Diagram of the Programmable Shift-Register Pattern Detector (det_sr, N = 4)

Step 5 — Exercise P03 Verilog HDL and 3000-Bit Comparison Testbench:

Step 5 — Exercise P03 Verilog HDL and 3000-Bit Comparison Testbench: (Continued)

Step 5 — Exercise P03 Verilog HDL and 3000-Bit Comparison Testbench: (Continued)

Step 6 — Exercise P03 Icarus Verilog Simulation Output Log:

2. Exercise P03 Questions & Answers:
Q1: How many flip-flops does each solution need for N = 4? For N = 32?
Answer: For a Mealy FSM detecting a fixed N-bit pattern, there are N states (remembrance of 0, 1, ..., N-1 matched prefix bits), which with binary encoding requires ceil(log2(N)) flip-flops: for N = 4, log2(4) = 2 flip-flops; for N = 32, log2(32) = 5 flip-flops. By contrast, the shift-register detector (det_sr) stores the last N - 1 raw bits in window[N-2:0] plus a ceil(log2(N))-bit startup counter: for N = 4, it needs 3 + 2 = 5 flip-flops; for N = 32, it needs 31 + 5 = 36 flip-flops.
Q2: Why is about 187 the expected number of matches in 3000 random bits?
Answer: In an independent uniform random bit stream (P(0) = P(1) = 0.5), any contiguous 4-bit window has probability (1/2)^4 = 1/16 = 0.0625 of equaling a specific 4-bit pattern (whether 0110, 1001, or 1111). Over 3,000 clocks (which contain 3,000 - 3 = 2,997 valid 4-bit windows), by linearity of expectation the expected number of matches is 2,997 / 16 = 187.3125 (~187 matches). In our simulation, 0110 matched 177 times, 1001 matched 199 times, and 1111 matched 192 times—all right around the theoretical expectation of 187.3.
Q3: Evaluate: when is the shift register better, and when the FSM?
Answer: The shift-register detector is superior when the target pattern must be runtime-programmable (passed as an input bus pattern[N-1:0] without resynthesizing the hardware) or when designing rapidly without manually deriving state transition tables for complex bit sequences. The FSM detector is superior when the pattern is fixed at compile time and long (N = 32 uses 5 FFs instead of 36 FFs), when non-overlapping behavior is required, or when the pattern has variable length/repetition (such as regex 100+1 in P04, which a fixed-length shift register cannot detect at all).
