# Lab 08: Terasic DE10-Standard FPGA Implementation for the Pipelined RISC-V Processor

## Important Authorship & Scope Notice

> **Course-Provided Processor Core Excluded:** The 5-stage Pipelined RISC-V processor core (`code/src/`, `code/ext/`, `code/steps/`, `code/tb/`, `code/fpga/`, `code/tests/`, `code/tools/`) was **provided by the course, is not included in this repository, and is not my work**. Because the base course RTL is excluded, the Quartus projects in this directory **cannot be synthesized from this repository alone**.
>
> **What Is Included Here:** This directory contains **only my own work** porting the Pipelined RISC-V lab experiments (`Ex 0`–`Ex 5` and full CPU `Ex 17`) onto the **Terasic DE10-Standard (Cyclone V SoC `5CSXFC6D6F31C6`)** FPGA board:
> - **DE10-Standard Board Wrappers & Quartus Projects (`src/fpga_de10/`):** [`top_de10_standard.v`](src/fpga_de10/top_de10_standard.v), [`top_de10_standard_lab.v`](src/fpga_de10/top_de10_standard_lab.v), [`de10_standard.sdc`](src/fpga_de10/de10_standard.sdc), and 6 Quartus project sets (`lab8_ex0_de10`, `lab8_ex1_de10`, `lab8_ex2_de10`, `lab8_ex3_de10`, `lab8_ex5_de10`, `lab8_ex17_de10`).
> - **Synthesis & Simulation Metrics (`results/`):** 18 Quartus summary files (`results/quartus-summaries/*.{fit,map,sta}.summary`), [`quartus_results_lab8.json`](results/quartus_results_lab8.json), and [`sim_results_lab8.json`](results/sim_results_lab8.json).
> - **Simulation Waveforms (`results/waveforms/`):** 11 pipeline simulation waveform plots (`wave_lab1_flops.png` through `wave_lab18_t5_call.png`).
> - **Hardware Verification Photos (`results/board-photos/`):** 8 photographs recorded on the physical Terasic DE10-Standard board.

## DE10-Standard Synthesis Resource Utilization (`results/quartus-summaries/`)

| Project | Top-Level Entity | Logic Utilization (ALMs) | Total Registers | Block Memory Bits | Total Pins |
|---|---|---:|---:|---:|---:|
| `lab8_ex0_de10` | `top_de10_standard_lab` (`LAB=0`) | `9 / 41,910` (`< 1%`) | `0` | `0` (`0%`) | `65 / 499` (`13%`) |
| `lab8_ex1_de10` | `top_de10_standard_lab` (`LAB=1`) | `44 / 41,910` (`< 1%`) | `62` | `0` (`0%`) | `65 / 499` (`13%`) |
| `lab8_ex2_de10` | `top_de10_standard_lab` (`LAB=2`) | `23 / 41,910` (`< 1%`) | `0` | `0` (`0%`) | `65 / 499` (`13%`) |
| `lab8_ex3_de10` | `top_de10_standard_lab` (`LAB=3`) | `50 / 41,910` (`< 1%`) | `0` | `0` (`0%`) | `65 / 499` (`13%`) |
| `lab8_ex5_de10` | `top_de10_standard_lab` (`LAB=5`) | `15 / 41,910` (`< 1%`) | `0` | `0` (`0%`) | `65 / 499` (`13%`) |
| `lab8_ex17_de10` | `top_de10_standard` (Full Pipelined RISC-V) | `1,527 / 41,910` (`4%`) | `2,649` | `4,186` (`< 1%`) | `65 / 499` (`13%`) |

## Representative Simulation Waveforms (`results/waveforms/`)

| Forwarding Stage (`wave_lab13_step7_forward.png`) | Full `riscvtest` (`wave_lab15_riscvtest.png`) |
|---|---|
| ![Forwarding](results/waveforms/wave_lab13_step7_forward.png) | ![RISC-V Test](results/waveforms/wave_lab15_riscvtest.png) |

## Hardware Verification Photos on Terasic DE10-Standard (`results/board-photos/`)

| Ex 0 | Ex 1 (Step 1) | Ex 1 (Step 3) | Ex 2 |
|---|---|---|---|
| ![Ex 0](results/board-photos/ex0.png) | ![Ex 1 Step 1](results/board-photos/ex1%20step%201.png) | ![Ex 1 Step 3](results/board-photos/ex1%20step%203.png) | ![Ex 2](results/board-photos/ex2%20.png) |

| Ex 3 | Ex 5 | Ex 17 (1) | Ex 17 (2) |
|---|---|---|---|
| ![Ex 3](results/board-photos/ex3.png) | ![Ex 5](results/board-photos/ex5.png) | ![Ex 17 1](results/board-photos/ex17%20%281%29.png) | ![Ex 17 2](results/board-photos/ex%2017%20%282%29.png) |
