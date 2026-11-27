# Lab 04: Terasic DE10-Standard FPGA Board Integration for MIPS Datapath Subcircuits (`E1`–`E10`)

## Important Authorship & Scope Notice

> **Course-Provided Datapath & Processor RTL Excluded:** The Single-Cycle MIPS datapath building-block RTL modules (`rtl/`), simulation testbenches (`tb/`), memory initialization files (`prog/`), and default DE2-115 board templates (`lab4_board.v`, `lab4_e*_top.v`, `lab4.sdc`) were **provided by the course, are not included in this repository, and are not my work**. Because `rtl/` and `prog/` are excluded, the board wrappers in this directory **cannot be synthesized in Quartus from this repository alone**.
>
> **What Is Included Here (`26` files):** This directory contains **only my own work** porting the ten Lab 4 hardware experiments (`E1`–`E10`) onto the **Terasic DE10-Standard (Cyclone V SoC `5CSXFC6D6F31C6`)** FPGA board:
> - `11` DE10-Standard board Verilog files in `src/board/`: [`lab4_board_de10.v`](src/board/lab4_board_de10.v) (`hex7seg_de10`, `tick_gen`, `key_pulse`) and 10 experiment top-level wrappers ([`lab4_e1_top_de10.v`](src/board/lab4_e1_top_de10.v) through [`lab4_e10_top_de10.v`](src/board/lab4_e10_top_de10.v))
> - `2` Intel Quartus Prime project and constraint files in `src/quartus_de10/`: [`lab4_de10.qpf`](src/quartus_de10/lab4_de10.qpf) and [`lab4_de10.qsf`](src/quartus_de10/lab4_de10.qsf)
> - `3` Quartus compilation summary reports in `results/quartus-summaries/`: [`lab4_de10.fit.summary`](results/quartus-summaries/lab4_de10.fit.summary), [`lab4_de10.map.summary`](results/quartus-summaries/lab4_de10.map.summary), and [`lab4_de10.sta.summary`](results/quartus-summaries/lab4_de10.sta.summary)
> - `10` hardware verification photographs recorded on the physical DE10-Standard board (`results/board-photos/1.png`–`10.png`)

## DE10-Standard Experiment Wrappers (`src/board/`)

| Experiment | DE10-Standard Top Wrapper | Functionality & DE10-Standard Pin Mapping (`SW[9:0]`, `KEY[3:0]`, `HEX5..0`, `LEDR[9:0]`) |
|---|---|---|
| **Exp 1** | [`src/board/lab4_e1_top_de10.v`](src/board/lab4_e1_top_de10.v) | 32-bit PC Register (`flopenr`): `SW[7:0]` load value, `KEY[0]` load pulse, `KEY[1]` reset, `HEX5..0` output |
| **Exp 2** | [`src/board/lab4_e2_top_de10.v`](src/board/lab4_e2_top_de10.v) | 32-bit Adder: `SW[7:4]` signed operand `a`, `SW[3:0]` signed operand `b`, `HEX3..0` sum, `LEDR[9:8]` neg/zero |
| **Exp 3** | [`src/board/lab4_e3_top_de10.v`](src/board/lab4_e3_top_de10.v) | `PC = PC + 4` Next-PC logic: `KEY[0]` manual step, `SW[0]` 1 Hz auto-run, `HEX5..3` `PC`, `HEX2..0` `PC+4` |
| **Exp 4** | [`src/board/lab4_e4_top_de10.v`](src/board/lab4_e4_top_de10.v) | Instruction Memory (`imem`): `SW[5:0]` word index (`0..63`), `SW[9]` upper/lower 16-bit half-word selector |
| **Exp 5** | [`src/board/lab4_e5_top_de10.v`](src/board/lab4_e5_top_de10.v) | Instruction Fetch (`PC + imem`): steps through instruction memory and displays `PC[7:0]` & fetched machine word |
| **Exp 6** | [`src/board/lab4_e6_top_de10.v`](src/board/lab4_e6_top_de10.v) | Sign Extension (`signext`), Shift-Left-2 (`sl2`), and 2-to-1 Multiplexer (`mux2`) |
| **Exp 7** | [`src/board/lab4_e7_top_de10.v`](src/board/lab4_e7_top_de10.v) | 32x32 Register File (`regfile`): `SW[4:0]` register address, `SW[8:5]` write data, `KEY[0]` write, `KEY[2]` preset |
| **Exp 8** | [`src/board/lab4_e8_top_de10.v`](src/board/lab4_e8_top_de10.v) | 32-bit ALU: `SW[9:7]` `alucontrol[2:0]` (`ADD`, `SUB`, `AND`, `OR`, `SLT`), `HEX3..0` result, `LEDR[0]` zero flag |
| **Exp 9** | [`src/board/lab4_e9_top_de10.v`](src/board/lab4_e9_top_de10.v) | Data Memory (`dmem`): `SW[5:0]` word index, `SW[7:6]` write data, `SW[8]` write enable, `KEY[0]` write pulse |
| **Exp 10** | [`src/board/lab4_e10_top_de10.v`](src/board/lab4_e10_top_de10.v) | Integrated Register File + ALU Datapath (`R[rd] = R[rs] op R[rt]`): Fitter summary in [`results/quartus-summaries/lab4_de10.fit.summary`](results/quartus-summaries/lab4_de10.fit.summary) reports `160 / 41,910 (< 1%)` ALMs, `171` registers, and `67 / 499 (13%)` pins on Cyclone V `5CSXFC6D6F31C6` |

## Hardware Verification Photos on Terasic DE10-Standard (`results/board-photos/`)

| Exp 1 (`1.png`) | Exp 2 (`2.png`) | Exp 3 (`3.png`) | Exp 4 (`4.png`) | Exp 5 (`5.png`) |
|---|---|---|---|---|
| ![Board Photo 1](results/board-photos/1.png) | ![Board Photo 2](results/board-photos/2.png) | ![Board Photo 3](results/board-photos/3.png) | ![Board Photo 4](results/board-photos/4.png) | ![Board Photo 5](results/board-photos/5.png) |

| Exp 6 (`6.png`) | Exp 7 (`7.png`) | Exp 8 (`8.png`) | Exp 9 (`9.png`) | Exp 10 (`10.png`) |
|---|---|---|---|---|
| ![Board Photo 6](results/board-photos/6.png) | ![Board Photo 7](results/board-photos/7.png) | ![Board Photo 8](results/board-photos/8.png) | ![Board Photo 9](results/board-photos/9.png) | ![Board Photo 10](results/board-photos/10.png) |
