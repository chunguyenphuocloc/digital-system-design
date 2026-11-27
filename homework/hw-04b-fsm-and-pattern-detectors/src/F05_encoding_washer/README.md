# Exercise F05: (F05_encoding_washer)

Exercise F05: Binary vs. One-Hot — Washing-Machine Controller	30

Exercise F05: Binary vs. One-Hot — Washing-Machine Controller (F05_encoding_washer)

1. Step 1 (Understand & Timing Table): Goal: Implement the 5-state washing-machine controller in both 3-bit binary encoding (washer_bin.v) and 5-bit one-hot encoding (washer_onehot.v), verify cycle-by-cycle equivalence over 1,011 cycles in tb_washer.v, and compare flip-flop and 4-input LUT synthesis costs.

Table F05.1: Step 1 Timing Trace of a Complete Washing-Machine Cycle (IDLE -> FILL -> WASH -> DRAIN -> SPIN -> IDLE)

| Cycle | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Inputs | start=0 | start=1 | full=0 | full=1 | tdone=0 | tdone=1 | empty=0 | empty=1 | tdone=0 | tdone=1 |
| State | IDLE | IDLE->FILL | FILL | FILL->WASH | WASH | WASH->DRAIN | DRAIN | DRAIN->SPIN | SPIN | SPIN->IDLE |
| valve_in | 0 | 0 | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| motor | 0 | 0 | 0 | 0 | 1 | 1 | 0 | 0 | 1 | 1 |
| valve_out | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 |
| spin | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 1 |
| tstart (Mealy) | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 |

Figure F05.1: State Diagram of the 5-State Washing-Machine Controller (Showing Moore Outputs and Mealy tstart Pulses)

Table F05.2: State Transition, Encoding, and Output Table for washer_bin and washer_onehot (Steps 3 & 4)

| State | Binary Code | One-Hot Code | Hold Condition | Advance Condition -> Next | Moore Outputs (vin,mot,vout,spin) | Mealy tstart |
| --- | --- | --- | --- | --- | --- | --- |
| IDLE | 3'b000 | 5'b00001 | start=0 -> IDLE | start=1 -> FILL | 0, 0, 0, 0 | 0 |
| FILL | 3'b001 | 5'b00010 | full=0  -> FILL | full=1  -> WASH | 1, 0, 0, 0 | full (1 on exit) |
| WASH | 3'b010 | 5'b00100 | tdone=0 -> WASH | tdone=1 -> DRAIN | 0, 1, 0, 0 | 0 |
| DRAIN | 3'b011 | 5'b01000 | empty=0 -> DRAIN | empty=1 -> SPIN | 0, 0, 1, 0 | empty (1 on exit) |
| SPIN | 3'b100 | 5'b10000 | tdone=0 -> SPIN | tdone=1 -> IDLE | 0, 1, 1, 1 | 0 |

Step 5 — Exercise F05 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise F05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F05 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise F05 Icarus Verilog Simulation Output Log:

Table F05.3: Synthesis Resource Comparison Between Binary (washer_bin) and One-Hot (washer_onehot) Encodings

| Encoding Version | State Flip-Flops (FFs) | 4-Input LUTs (User-Encoded / Yosys -lut 4) | 4-Input LUTs (Quartus Auto FSM) | Output Logic Complexity |
| --- | --- | --- | --- | --- |
| washer_bin (Binary) | 3 FFs (state[2:0]) | 9 LUT4s (3 next-state + 5 outputs + 1 helper) | 13 LEs (auto re-encoded to 5 FFs) | Each output decodes all 3 state bits |
| washer_onehot (One-Hot) | 5 FFs (state[4:0]) | 8 LUT4s (5 next-state + 3 output gates) | 15 LEs (includes illegal-state default) | valve_in & spin use 0 LUTs (direct wires!) |

2. Exercise F05 Questions & Answers:
Q1: Fill in: flip-flops and 4-input LUTs for each encoding. Which one is smaller here?
Answer: As summarized in Table F05.3, under strict user encoding (Yosys synth -lut 4 / user-encoded synthesis), washer_bin uses 3 Flip-Flops and 9 4-input LUTs, whereas washer_onehot uses 5 Flip-Flops and 8 4-input LUTs (or 15 LEs in Quartus when the full 5-bit default safe-recovery decoder is included). In terms of registers, binary is smaller (3 FFs vs. 5 FFs); in terms of pure combinational LUT logic and critical-path depth, one-hot is smaller and faster (8 LUT4s vs. 9 LUT4s) because two outputs (valve_in = state[1], spin = state[4]) are direct wires requiring 0 LUTs.
Q2: Why are the outputs of the one-hot version so simple?
Answer: In a one-hot FSM, each state has its own dedicated flip-flop bit state[i] that is 1 if and only if the machine is currently in state i. Consequently, any Moore output active in a single state (like valve_in in FILL or spin in SPIN) is just a direct wire from that state's flip-flop with zero gates, and any output active in k states (like motor = state[2] | state[4]) is simply a k-input OR gate instead of a full multi-bit comparator.
Q3: What happens if a one-hot FSM ever has two bits set (e.g. after a glitch), and how can you protect it?
Answer: If an SEU or timing glitch sets two state bits simultaneously (e.g., 5'b00110), a naive one-hot implementation that writes parallel bit equations (next_state[i] = ...) without checking mutual exclusion can propagate multiple '1' tokens around the state ring indefinitely, activating conflicting outputs (e.g., filling and draining at once). Writing the next-state logic as a full case (state) statement over the 5-bit vector with default: next_state = IDLE; ensures that any illegal multi-bit or all-zero state pattern is immediately detected and forced back to IDLE on the very next clock edge.
Q4: Is tstart a Moore or a Mealy output?
Answer: tstart is a Mealy output because it is asserted specifically on the transition arrows FILL -> WASH (when state == FILL && full == 1) and DRAIN -> SPIN (when state == DRAIN && empty == 1). Its expression assign tstart = ((state == FILL) && full) || ((state == DRAIN) && empty); depends directly on both the current state and the external inputs full and empty.
