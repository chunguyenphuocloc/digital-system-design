# Exercise F08: (F08_handshake_sender)

Exercise F08: The Sender of a 4-Phase req/ack Handshake	54

Exercise F08: The Sender of a 4-Phase req/ack Handshake (F08_handshake_sender)

1. Step 1 (Understand & 4-Phase Timing Table): Goal: Design a 3-state 4-phase req/ack handshake sender (hs_sender.v) with states IDLE, REQ, WAIT0, registered outputs req and data, and combinational status busy, and verify it against a random-delay receiver with continuous protocol assertions in tb_hs.v.

Table F08.1: Step 1 Four-Phase req/ack Handshake Protocol Timing and State Table (Steps 1, 3 & 4)

| Phase / Clock | Idle | Phase 1 (Start) | Phase 1 Hold | Phase 2 (Rx Ack) | Phase 3 (Drop Req) | Phase 4 (Drop Ack) |
| --- | --- | --- | --- | --- | --- | --- |
| start | 0 | 1 | 0 | 0 | 0 | 0 |
| ack (from Rx) | 0 | 0 | 0 | 1 | 1 | 0 |
| Sender state | IDLE (00) | IDLE -> REQ | REQ (01) | REQ -> WAIT0 | WAIT0 (10) | WAIT0 -> IDLE |
| req (registered) | 0 | 1 (asserted) | 1 (held) | 0 (deasserted) | 0 | 0 |
| data[7:0] | 0x00 | din latched | stable | stable | stable | stable |
| busy | 0 | 1 | 1 | 1 | 1 | 0 (ready) |

Figure F08.1: State Diagram of the 4-Phase Handshake Sender (Left) and 4-Phase Protocol Sequence (Right)

Step 5 — Exercise F08 Verilog HDL and Protocol-Checking Testbench:

Step 5 — Exercise F08 Verilog HDL and Protocol-Checking Testbench: (Continued)

Step 5 — Exercise F08 Verilog HDL and Protocol-Checking Testbench: (Continued)

Step 5 — Exercise F08 Verilog HDL and Protocol-Checking Testbench: (Continued)

Step 5 — Exercise F08 Verilog HDL and Protocol-Checking Testbench: (Continued)

Step 6 — Exercise F08 Icarus Verilog Simulation Output Log:

2. Exercise F08 Questions & Answers:
Q1: Why is the state WAIT0 needed?
Answer: When the sender sees ack = 1 in state REQ and lowers req <= 0, a slow receiver (or a receiver running on a slower clock domain) may keep ack = 1 for several sender clock cycles before noticing that req has dropped. If the sender transitioned directly from REQ to IDLE upon seeing ack = 1, a subsequent start = 1 would immediately raise req <= 1 while ack is still 1 from the previous transfer, causing the sender to mistake the old ack = 1 for an acknowledgment of the new word! State WAIT0 holds the sender busy with req = 0 until the receiver completes Phase 4 by lowering ack = 0.
Q2: Why are req and data written in the same clocked always block as the state (registered outputs)?
Answer: Because req and data often cross module or clock-domain boundaries to trigger synchronization flip-flops in the receiver, any combinational decoding glitch on req (which can occur when multi-bit state flip-flops transition) could be latched by the receiver as a false request before data is stable. Driving req and data directly from dedicated flip-flops in the clocked always @(posedge clk) block guarantees 100% glitch-free signals and ensures data is latched simultaneously with the rising edge of req.
Q3: What is the advantage of the 4-phase protocol when sender and receiver have different clocks?
Answer: The 4-phase return-to-zero handshake is completely delay-insensitive (self-timed): each phase waits for explicit level confirmation from the other side (req=1 -> ack=1 -> req=0 -> ack=0). Therefore, it works reliably across arbitrary clock-frequency ratios between sender and receiver (whether the receiver is 10x faster or 100x slower than the sender) without ever dropping or duplicating a data word.
