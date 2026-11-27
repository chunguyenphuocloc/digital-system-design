# Exercise F07: (F07_blink_modes)

Exercise F07: A Button That Changes the LED Mode	48

Exercise F07: A Button That Changes the LED Mode (F07_blink_modes)

1. Step 1 (Understand & Timing Table): Goal: Design a 4-mode LED controller (blink_modes.v) stepping through OFF -> SLOW -> FAST -> ON -> OFF on each one-clock button pulse btn, using a 4-state Moore FSM for mode selection and a parameterized datapath counter (SLOW_T, FAST_T) for blink timing.

Table F07.1: State Transition, Datapath Timer Configuration, and Output Table for blink_modes (Steps 1, 3 & 4)

| Mode State | State Code | btn = 0 | btn = 1 | Timer Half-Period | LED Output Behavior |
| --- | --- | --- | --- | --- | --- |
| M_OFF | 2'b00 | M_OFF | M_SLOW | Counter held at 0 | led = 0 continuously |
| M_SLOW | 2'b01 | M_SLOW | M_FAST | SLOW_T clocks (8 in sim, 25M on board) | led toggles every SLOW_T clocks |
| M_FAST | 2'b10 | M_FAST | M_ON | FAST_T clocks (2 in sim, 5M on board) | led toggles every FAST_T clocks |
| M_ON | 2'b11 | M_ON | M_OFF | Counter held at 0 | led = 1 continuously |

Figure F07.1: 4-State LED Mode Controller FSM (Left) and Programmable Half-Period Timer Datapath (Right)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper:

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 5 — Exercise F07 Verilog HDL, Self-Checking Testbench, and DE10-Standard Top Wrapper: (Continued)

Step 6 — Exercise F07 Icarus Verilog Simulation Output Log:

Hardware Verification on DE10-Standard Board: Hardware Verification on Terasic DE10-Standard (Cyclone V SoC 5CSXFC6D6F31C6): The design was synthesized with SLOW_T = 25,000,000 (1 Hz blink at 50 MHz) and FAST_T = 5,000,000 (5 Hz blink at 50 MHz) and programmed onto the physical DE10-Standard board (hw4b_f07_de10.sof). Pressing KEY[0] (debounced via btn_step) steps the mode FSM through 00 (M_OFF: HEX = 00 0000, LEDR[0] = 0) -> 01 (M_SLOW: HEX = 01 0001/0000 toggling at 1 Hz) -> 02 (M_FAST: HEX = 02 0001/0000 toggling at 5 Hz) -> 03 (M_ON: HEX = 03 0001, LEDR[0] = 1). Figure F07.2 below shows the DE10-Standard board after pressing KEY[0] three times to reach Mode 03 (M_ON): HEX5..HEX4 display '03' (state = 2'b11 = M_ON), HEX3..HEX0 display '0001' (led = 1), LEDR[9:8] = 2'b11 are illuminated, and LEDR[0] (led output) is steadily ON.

Figure F07.2: DE10-Standard Hardware Verification of Exercise F07 (Mode 03 = ON Showing HEX = 03 0001, LEDR[9:8] = 11, and LEDR[0] = 1)

2. Exercise F07 Questions & Answers:
Q1: Why must the blink timing be a counter and not states of the FSM?
Answer: On a 50 MHz FPGA board, a 1 Hz blink requires waiting 25,000,000 clock cycles per half-period. Implementing that delay as explicit FSM states ('one state per clock') would require 25,000,000 states in the case statement—which is unwriteable and unsynthesizable—whereas partitioning the timing into a binary datapath counter requires only log2(25,000,000) = 25 flip-flops and a single comparator while keeping the FSM at just 4 clean mode states (2 flip-flops).
Q2: Which value of FAST_T gives 5 blinks per second at 50 MHz?
Answer: A blink frequency of 5 Hz corresponds to a full blink period of T = 1 / 5 s = 0.2 s (10,000,000 clocks at 50 MHz). Because FAST_T defines the half-period (the number of clocks between each toggle of led, where 2 toggles = 1 full blink), FAST_T = 50,000,000 / (2 x 5) = 5,000,000 clocks.
Q3: What would happen without btn_step (a raw button held for 0.2 s)?
Answer: At 50 MHz, holding a raw active-high button for 0.2 seconds keeps btn = 1 across 0.2 x 50,000,000 = 10,000,000 consecutive rising clock edges (plus mechanical contact bounce). Without the edge-detector/debouncer btn_step converting the press into a single 1-clock pulse, the FSM would cycle through OFF -> SLOW -> FAST -> ON -> OFF ten million times during a single finger press and stop in a random mode upon release.
