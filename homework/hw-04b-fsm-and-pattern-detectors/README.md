# Homework 04B: Finite State Machines (`F01`–`F10`) and Pattern Detectors (`P01`–`P05`)

## Objective
Design, verify, and document **15 Finite State Machine (FSM) and pattern detector exercises** (`F01`–`F10` and `P01`–`P05`) in Verilog-2001 across Moore, Mealy, binary-encoded, and one-hot state encodings, including an oversampled 8N1 UART receiver (`F10`), an ASCII `"DSD"` stream detector (`P05`), and a Terasic DE10-Standard FPGA board wrapper for `F07` (`hw4b_f07_top_de10.v`).

## Exercise Catalog & Verification Status (`16 / 16 Testbenches PASSED`)

| ID | Exercise Directory | Verilog Design & Testbench Files | Diagram File | Simulation Result |
|---|---|---|---|---|
| **F01** | [`src/F01_trace_detector110/`](src/F01_trace_detector110/) | `detector110.v`, `tb_trace.v`, `tb_lecture.v` | [`F01_state_diagram.png`](src/F01_trace_detector110/F01_state_diagram.png) | **PASS** (`2/2` testbenches) |
| **F02** | [`src/F02_gray_updown/`](src/F02_gray_updown/) | `gray2.v`, `tb_gray2.v` | [`F02_state_diagram.png`](src/F02_gray_updown/F02_state_diagram.png) | **PASS** |
| **F03** | [`src/F03_product_fsm/`](src/F03_product_fsm/) | `odd1_even0.v`, `tb_odd1_even0.v` | [`F03_state_diagram.png`](src/F03_product_fsm/F03_state_diagram.png) | **PASS** |
| **F04** | [`src/F04_mealy_to_moore/`](src/F04_mealy_to_moore/) | `eq_mealy.v`, `eq_moore.v`, `tb_eq.v` | [`F04_state_diagram.png`](src/F04_mealy_to_moore/F04_state_diagram.png) | **PASS** |
| **F05** | [`src/F05_encoding_washer/`](src/F05_encoding_washer/) | `washer_bin.v`, `washer_onehot.v`, `tb_washer.v` | [`F05_state_diagram.png`](src/F05_encoding_washer/F05_state_diagram.png) | **PASS** |
| **F06** | [`src/F06_shift_add_multiplier/`](src/F06_shift_add_multiplier/) | `mult4.v`, `tb_mult4.v` | [`F06_state_diagram.png`](src/F06_shift_add_multiplier/F06_state_diagram.png) | **PASS** |
| **F07** | [`src/F07_blink_modes/`](src/F07_blink_modes/) | `blink_modes.v`, `hw4b_f07_top_de10.v`, `tb_blink.v` | [`F07_state_diagram.png`](src/F07_blink_modes/F07_state_diagram.png) | **PASS** + DE10 photo |
| **F08** | [`src/F08_handshake_sender/`](src/F08_handshake_sender/) | `hs_sender.v`, `tb_hs.v` | [`F08_state_diagram.png`](src/F08_handshake_sender/F08_state_diagram.png) | **PASS** |
| **F09** | [`src/F09_car_park/`](src/F09_car_park/) | `car_park.v`, `tb_car_park.v` | [`F09_state_diagram.png`](src/F09_car_park/F09_state_diagram.png) | **PASS** |
| **F10** | [`src/F10_uart_rx/`](src/F10_uart_rx/) | `uart_rx.v`, `tb_uart_rx.v` | [`F10_state_diagram.png`](src/F10_uart_rx/F10_state_diagram.png) | **PASS** |
| **P01** | [`src/P01_detect_0110/`](src/P01_detect_0110/) | `det0110_mealy.v`, `det0110_moore.v`, `tb_0110.v` | [`P01_state_diagram.png`](src/P01_detect_0110/P01_state_diagram.png) | **PASS** |
| **P02** | [`src/P02_overlap_101/`](src/P02_overlap_101/) | `count101.v`, `tb_count101.v` | [`P02_state_diagram.png`](src/P02_overlap_101/P02_state_diagram.png) | **PASS** |
| **P03** | [`src/P03_shiftreg_detector/`](src/P03_shiftreg_detector/) | `det_sr.v`, `det0110_mealy.v`, `tb_det_sr.v` | [`P03_block_diagram.png`](src/P03_shiftreg_detector/P03_block_diagram.png) | **PASS** |
| **P04** | [`src/P04_regex_1_00plus_1/`](src/P04_regex_1_00plus_1/) | `det_1_00p_1.v`, `tb_regex.v` | [`P04_state_diagram.png`](src/P04_regex_1_00plus_1/P04_state_diagram.png) | **PASS** |
| **P05** | [`src/P05_keyword_DSD/`](src/P05_keyword_DSD/) | `det_dsd.v`, `tb_dsd.v` | [`P05_state_diagram.png`](src/P05_keyword_DSD/P05_state_diagram.png) | **PASS** |

## Representative State Diagrams & Hardware Verification

| F05: Washing Machine Controller FSM | F10: UART 8N1 Receiver FSM | DE10-Standard Hardware Verification (`030001`) |
|---|---|---|
| ![F05 Diagram](src/F05_encoding_washer/F05_state_diagram.png) | ![F10 Diagram](src/F10_uart_rx/F10_state_diagram.png) | ![DE10 Hardware Photo](results/HW4B3001.png) |

## How to Run Simulations
Compile any exercise and its testbench with Icarus Verilog:
```bash
iverilog -g2012 -o sim.vvp src/F10_uart_rx/uart_rx.v src/F10_uart_rx/tb_uart_rx.v
vvp -N sim.vvp
```
