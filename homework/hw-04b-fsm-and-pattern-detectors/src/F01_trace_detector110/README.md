# Exercise F01: (F01_trace_detector110)

Exercise F01: Read and Trace the 110 Detector	4

Exercise F01: Read and Trace the 110 Detector (F01_trace_detector110)

1. Step 1 (Understand & Timing Table): Goal: Read the Lecture 4B (slide 44) Moore FSM Detector110 written in Verilog, construct its state diagram and state transition table, trace its cycle-by-cycle state and output w for the 14-bit input stream 0 1 1 0 1 1 1 0 0 1 1 0 1 0 (Table 3), verify the trace with tb_trace.v and tb_lecture.v, and answer all four conceptual questions.

Table F01.1: Completed Timing Trace Table (Homework Table 3) Showing Both Pre-Edge and Post-Edge State/Output for Detector110

| clock | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| a | 0 | 1 | 1 | 0 | 1 | 1 | 1 | 0 | 0 | 1 | 1 | 0 | 1 | 0 |
| state (pre) | s0 | s0 | s1 | s2 | s3 | s1 | s2 | s2 | s3 | s0 | s1 | s2 | s3 | s1 |
| w (pre) | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 |
| state (post) | s0 | s1 | s2 | s3 | s1 | s2 | s2 | s3 | s0 | s1 | s2 | s3 | s1 | s0 |
| w (post) | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 |

Figure F01.1: State Diagram of Detector110 (4-State Overlapping 110 Moore Machine from Lecture 4B Slide 44)

Table F01.2: State Transition and Output Table for Detector110 (Steps 3 & 4)

| Current State | Encoding | Meaning (What It Remembers) | Next State (a = 0) | Next State (a = 1) | Moore Output w |
| --- | --- | --- | --- | --- | --- |
| s0 | 2'b00 | No prefix of 110 matched (seen ...0 or reset) | s0 (2'b00) | s1 (2'b01) | 0 |
| s1 | 2'b01 | Seen first '1' of 110 (...1) | s0 (2'b00) | s2 (2'b10) | 0 |
| s2 | 2'b10 | Seen two or more consecutive '1's (...11) | s3 (2'b11) | s2 (2'b10) | 0 |
| s3 | 2'b11 | Complete pattern 110 matched (...110) | s0 (2'b00) | s1 (2'b01) | 1 |

Step 5 — Exercise F01 Verilog HDL and Self-Checking Testbenches:

Step 5 — Exercise F01 Verilog HDL and Self-Checking Testbenches: (Continued)

Step 5 — Exercise F01 Verilog HDL and Self-Checking Testbenches: (Continued)

Step 5 — Exercise F01 Verilog HDL and Self-Checking Testbenches: (Continued)

Step 5 — Exercise F01 Verilog HDL and Self-Checking Testbenches: (Continued)

Step 6 — Exercise F01 Icarus Verilog Simulation Output Logs:

2. Exercise F01 Questions & Answers:
Q1: Is Detector110 a Moore or a Mealy machine? How do you see it in the code?
Answer: Detector110 is a Moore machine because its output equation assign w = (current == s3) ? 1 : 0; depends exclusively on the state register current and has no direct combinational path from the input signal a.
Q2: Why does state s2 stay in s2 when a = 1? Which input pattern would be missed if s2 went to s0 instead?
Answer: State s2 represents 'at least two consecutive 1s have just arrived (...11)'. If another a = 1 arrives, the last two bits received are still '11', which remains a valid two-bit prefix for 110. If s2 transitioned to s0 on a = 1, any sequence with three or more consecutive 1s before a 0—such as 1110 (which occurs at clocks 4..7 in Table 3: a = 1, 1, 1, 0)—would wrongly reset to s0 on the third 1 and miss the 110 match at clock 7.
Q3: Can two 110 patterns overlap? Where does s3 go, and why is that enough?
Answer: Two 110 patterns cannot share any bits with each other because the pattern ends with '0' whereas it starts with '11' (no suffix of 110 of length 1 or 2 equals a non-empty prefix of 110). However, the bit immediately following 110 can be the first '1' of the next 110 (e.g., 110110). Therefore, from s3, if the next bit is a = 1, transitioning to s1 (which remembers '...1') and if a = 0 transitioning to s0 (which remembers '...0') captures 100% of possible subsequent matches.
Q4: The reset branch is written current = s0; while the other branches use <=. Does it change the simulation here? Why is it still a bad habit?
Answer: In this single-always-block module where no other clocked always block reads current on @(posedge clk), using blocking assignment current = s0; on reset happens to simulate identically to current <= s0;. Nevertheless, mixing blocking (=) and non-blocking (<=) assignments to the same sequential register is a dangerous Verilog anti-pattern: if any other sequential always @(posedge clk) block reads current, a blocking assignment creates a simulator race condition where the reader may see the new reset value s0 one cycle early depending on event scheduling order.
