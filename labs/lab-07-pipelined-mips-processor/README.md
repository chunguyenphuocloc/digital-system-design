# Lab 07: Terasic DE10-Standard FPGA Implementation for the Pipelined MIPS Processor

## Important Authorship & Scope Notice

> **Course-Provided Processor Core Excluded:** The 5-stage Pipelined MIPS processor core (`DSD_Lab_Pipelined_MIPS_code/src/`, `steps/`, `tb/`, `fpga/`, `prog/`, `logs/`, `sim/`) was **provided by the course, is not included in this repository, and is not my work**. Because the base course RTL (`src/` and `fpga/` helper modules such as `cpu_board.v`, `lab_demos.v`, `debounce.v`, `hex7seg.v`) is excluded, the Quartus projects in this directory **cannot be synthesized from this repository alone**.
>
> **What Is Included Here (`41` files):** This directory contains **only my own work** porting the Pipelined MIPS hardware experiments (`Ex 1`–`Ex 4` and full CPU `Ex 13`) onto the **Terasic DE10-Standard (Cyclone V SoC `5CSXFC6D6F31C6`)** FPGA board:
> - **DE10-Standard Board Wrappers & Quartus Projects (`src/fpga_de10/`):** [`top_de10_standard.v`](src/fpga_de10/top_de10_standard.v) (mapping `HEX3..0` to selected value, `HEX4` to `{ForwardAE, ForwardBE}`, `HEX5` to `sel`, and `LEDR[3:0]` to hazard/forwarding flags `StallD`, `FlushE`, `FlushD`, `ForwardAD|ForwardBD`), [`top_de10_standard_lab.v`](src/fpga_de10/top_de10_standard_lab.v), [`de10_standard.sdc`](src/fpga_de10/de10_standard.sdc), and 5 Quartus project/constraint sets (`lab7_ex1_de10`–`lab7_ex4_de10`, `lab7_ex13_de10`).
> - **Synthesis & Simulation Metrics (`results/`):** 15 Quartus summary files (`results/quartus-summaries/*.{fit,map,sta}.summary`), [`quartus_results_lab7.json`](results/quartus_results_lab7.json), and [`sim_results_lab7.json`](results/sim_results_lab7.json).
> - **Hardware Verification Photos (`results/board-photos/`):** 6 photographs recorded on the physical Terasic DE10-Standard board (`ex1.png`–`ex4.png`, `ex13(3).png`, `ex13(4).png`).

## DE10-Standard Synthesis Resource Utilization (`results/quartus-summaries/`)

Exact metrics recorded by Intel Quartus Prime Lite on Cyclone V `5CSXFC6D6F31C6` (`41,910` total ALMs, `499` total pins):

| Project | Top-Level Entity | Logic Utilization (ALMs) | Total Registers | Total Pins |
|---|---|---:|---:|---:|
| `lab7_ex1_de10` | `top_de10_standard_lab` (`LAB=1`) | `38 / 41,910` (`< 1%`) | `65` | `65 / 499` (`13%`) |
| `lab7_ex2_de10` | `top_de10_standard_lab` (`LAB=2`) | `17 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab7_ex3_de10` | `top_de10_standard_lab` (`LAB=3`) | `49 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab7_ex4_de10` | `top_de10_standard_lab` (`LAB=4`) | `13 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab7_ex13_de10` | `top_de10_standard` (Full Pipelined CPU) | `1,242 / 41,910` (`3%`) | `2,027` | `65 / 499` (`13%`) |

## Hardware Verification Photos on Terasic DE10-Standard (`results/board-photos/`)

| Ex 1 (`003C`) | Ex 2 (`550A`) | Ex 3 (`0001`) |
|---|---|---|
| ![Ex 1](results/board-photos/ex1.png) | ![Ex 2](results/board-photos/ex2.png) | ![Ex 3](results/board-photos/ex3.png) |

| Ex 4 (`5020`) | Ex 13 (`09001C`) | Ex 13 (`50008A`) |
|---|---|---|
| ![Ex 4](results/board-photos/ex4.png) | ![Ex 13 step 3](results/board-photos/ex13%283%29.png) | ![Ex 13 step 4](results/board-photos/ex13%284%29.png) |
