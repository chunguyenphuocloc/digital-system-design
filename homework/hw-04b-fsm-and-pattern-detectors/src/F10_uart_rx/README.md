# Exercise F10: (F10_uart_rx)

Exercise F10: Mini-Project — UART 8N1 Receiver	73

PART B. Sequence & Pattern Detectors Design & Verification (P01–P05)	82

Exercise F10: Mini-Project — UART 8N1 Receiver (F10_uart_rx)

1. Step 1 (Understand & Frame Timing Table): Goal: Design a complete 8N1 UART receiver (uart_rx.v) with parameter CPB (clocks per bit), 4 states (IDLE, START, DATA, STOP), mid-bit sampling, start-bit glitch rejection (rejecting low pulses shorter than CPB/2), framing error detection (ferr = 1 if stop bit is 0), and verify it with 22 good bytes, a 2-clock glitch, and a corrupt stop-bit frame.

Table F10.1: Step 1 UART 8N1 Frame Reception Phases, Mid-Bit Sampling Schedule, and State Actions (Steps 1, 3 & 4)

| UART Phase | Idle Line | Start Bit (0) | Data Bits D0..D7 (LSB First) | Stop Bit (1 or 0) | Completion Pulse |
| --- | --- | --- | --- | --- | --- |
| FSM State | IDLE (00) | START (01) | DATA (10) | STOP (11) | STOP -> IDLE |
| Timer cnt | cnt = 0 | 0 .. CPB/2 - 1 | 0 .. CPB - 1 (8 times) | 0 .. CPB - 1 | cnt resets to 0 |
| Action at Peak | Wait for rx==0 | If rx==1 abort to IDLE; at CPB/2-1 enter DATA | At cnt==CPB-1 sample shreg[bit_idx]<=rx, bit_idx++ | At cnt==CPB-1 check stop bit rx | rx==1: valid<=1, dout<=shreg; rx==0: ferr<=1 |

Figure F10.1: State Diagram of the UART 8N1 Receiver FSM with Half-Bit Start Verification and Mid-Bit Data/Stop Sampling

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench:

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench: (Continued)

Step 5 — Exercise F10 Verilog HDL and Self-Checking Testbench: (Continued)

Step 6 — Exercise F10 Icarus Verilog Simulation Output Log:

2. Exercise F10 Questions & Answers:
Q1: Why sample in the middle of each bit?
Answer: Asynchronous serial links have no shared clock wire between transmitter and receiver; the receiver reconstructs bit timing from the falling edge of the start bit. Sampling at the center of each bit interval (0.5, 1.5, 2.5, ..., 9.5 bit periods after the start edge) maximizes the timing margin (+/-0.5 bit period, or +/-50% of a bit) against signal rise/fall transition jitter, edge quantization error, and baud-rate clock frequency mismatch between sender and receiver.
Q2: Which CPB do you need for 115,200 baud with a 50 MHz clock?
Answer: Dividing the 50 MHz system clock by the baud rate gives CPB = round(50,000,000 / 115,200) = round(434.0278) = 434 clocks per bit (which yields an actual baud rate of 50,000,000 / 434 = 115,207.4 baud, an error of only 0.0064%).
Q3: How does the receiver reject the 2-clock glitch?
Answer: When rx drops to 0 in IDLE, the FSM enters START and increments cnt from 0 toward CPB/2 - 1. Throughout state START, the next-state logic checks if (rx == 1'b1) next_state = IDLE;. Because the 2-clock glitch returns rx to 1 after only 2 clocks (well before cnt reaches CPB/2 - 1 = 7 for CPB = 16), the FSM immediately aborts START, resets cnt <= 0, and returns to IDLE without entering DATA.
Q4: Evaluate: what happens if the sender's clock is 5% faster than the receiver's?
Answer: In an 8N1 frame (10 bits total: 1 start + 8 data + 1 stop), the receiver samples the stop bit at 9.5 receiver bit periods after the start-bit falling edge. If the sender's clock is 5% faster, each sender bit lasts only 0.95 receiver bit periods, so After 9.5 receiver bit times, the sender is already at 9.5 / 0.95 = 10.0 sender bit times—right at the end of the stop bit (or already inside the next start bit!), exceeding the maximum safe +/-0.5-bit margin (+/-0.5 / 9.5 = +/-5.26% theoretical limit, or ~4.5% practical limit with sampling quantization) and causing framing errors (ferr = 1) or corrupted MSB data.

PART B. SEQUENCE & PATTERN DETECTORS DESIGN & VERIFICATION (P01–P05)
