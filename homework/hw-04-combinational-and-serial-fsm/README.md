# Homework 04: Combinational Logic & Serial FSM Design in SystemVerilog and VHDL

## Objective
Implement and cross-verify eight digital design exercises (`Part_A`, `Part_B1`–`Part_B6`, and `Bonus`) in both **SystemVerilog (IEEE 1800-2012)** and **VHDL (IEEE 1076-2008)**.

## Directory Structure (`src/` — `52` files across `8` directories)

Each exercise directory contains both a `verilog/` subfolder (`design.sv`, `testbench.sv`, `log.txt`) and a `vhdl/` subfolder (`design.vhd`, `testbench.vhd`, `log.txt`):

| Exercise Directory | Circuit Implemented | SystemVerilog (`iverilog -g2012`) | VHDL (`ghdl --std=08`) |
|---|---|---|---|
| [`src/Part_A_Worked_Example_Full_Subtractor/`](src/Part_A_Worked_Example_Full_Subtractor/) | 1-bit Full Subtractor (`design.sv`/`.vhd` + intentional bug demonstration `design_broken.sv`/`.vhd`) | **PASS** | **PASS** |
| [`src/Part_B1_Prime_Number_Detector/`](src/Part_B1_Prime_Number_Detector/) | 4-bit Prime Number Detector (`N in {2,3,5,7,11,13}`) | **PASS** | **PASS** |
| [`src/Part_B2_Decoder_74HC138/`](src/Part_B2_Decoder_74HC138/) | 74HC138 3-to-8 Active-Low Decoder with 3 Enable Pins (`G1`, `G2A_n`, `G2B_n`) | **PASS** | **PASS** |
| [`src/Part_B3_BCD_to_Excess3_Converter/`](src/Part_B3_BCD_to_Excess3_Converter/) | 4-bit BCD to Excess-3 Code Converter with invalid-BCD detection | **PASS** | **PASS** |
| [`src/Part_B4_One_Digit_BCD_Adder/`](src/Part_B4_One_Digit_BCD_Adder/) | Single-digit Decimal BCD Adder with `+6` (`4'b0110`) correction | **PASS** | **PASS** |
| [`src/Part_B5_4bit_LFSR_Load_Enable/`](src/Part_B5_4bit_LFSR_Load_Enable/) | 4-bit Linear Feedback Shift Register (LFSR) with synchronous parallel load and enable | **PASS** | **PASS** |
| [`src/Part_B6_Moore_1101_Sequence_Detector/`](src/Part_B6_Moore_1101_Sequence_Detector/) | Overlapping `"1101"` Bit-Sequence Detector (5-State Moore FSM) | **PASS** | **PASS** |
| [`src/Bonus_Mealy_Serial_Twos_Complementer/`](src/Bonus_Mealy_Serial_Twos_Complementer/) | Bit-Serial Mealy Two's Complementer FSM (LSB-first arbitrary-length stream) | **PASS** | **PASS** |

## How to Run Simulations

### SystemVerilog (Icarus Verilog)
```bash
iverilog -g2012 -o sim.vvp src/Bonus_Mealy_Serial_Twos_Complementer/verilog/design.sv src/Bonus_Mealy_Serial_Twos_Complementer/verilog/testbench.sv
vvp -N sim.vvp
```

### VHDL (GHDL)
```bash
ghdl -a --std=08 src/Bonus_Mealy_Serial_Twos_Complementer/vhdl/design.vhd src/Bonus_Mealy_Serial_Twos_Complementer/vhdl/testbench.vhd
ghdl -r --std=08 testbench
```

## Verification Summary
- **SystemVerilog Suite:** **8 / 8 PASSED** (`0` errors; clean simulation logs regenerated in `verilog/log.txt`).
- **VHDL Suite:** **8 / 8 PASSED** (`0` errors; clean simulation logs regenerated in `vhdl/log.txt`).
