# Lab 06: Terasic DE10-Standard FPGA Implementation & `bne` Instruction Extension for the Multi-Cycle MIPS Processor

## Important Authorship & Scope Notice

> **Course-Provided Processor Core Excluded:** The base Multi-Cycle MIPS processor core (`DSD_Lab_MultiCycle_code/src/`, `tb/`, `fpga/`, `bug/`, `prog/`, `logs/`), default DE2-115 board templates (`top_de2_115*.v`, `de2_115.*`), and course manual figures (`manual_imgs/`) were **provided by the course, are not included in this repository, and are not my work**. Because the base course RTL (`src/` and `fpga/` helper modules such as `cpu_board.v`, `lab_demos.v`, `debounce.v`, `hex7seg.v`) is excluded, the Quartus projects and `bne` extension files in this directory **cannot be synthesized or simulated from this repository alone**.
>
> **What Is Included Here (`88` files):** This directory contains **only my own work** porting the Multi-Cycle MIPS lab experiments onto the **Terasic DE10-Standard (Cyclone V SoC `5CSXFC6D6F31C6`)** FPGA board, implementing the Exercise 12 `bne` instruction extension (adapted from the course `maindec.v`, `controller.v`, `mips_dbg.v`, `mips_monitor.v`, and `asm.py`), running fault-injection/custom assembly experiments, and verifying on physical hardware:
> - **DE10-Standard Board Wrappers & Quartus Projects (`src/fpga_de10/`):** [`top_de10_standard.v`](src/fpga_de10/top_de10_standard.v), [`top_de10_standard_lab.v`](src/fpga_de10/top_de10_standard_lab.v), [`de10_standard.sdc`](src/fpga_de10/de10_standard.sdc), and 9 Quartus project/constraint sets (`lab6_ex0_de10`–`lab6_ex5_de10`, `lab6_ex9_de10`, `lab6_ex11_de10`, `lab6_ex12_de10`).
> - **Exercise 12 `bne` Extension (`src/ex12_bne/`):** [`controller_bne.v`](src/ex12_bne/controller_bne.v) (`pcen = pcwrite | (branch & zero) | (bne & ~zero)`), [`maindec_bne.v`](src/ex12_bne/maindec_bne.v) (Moore FSM extended with state `S12` for `bne`), [`mips_dbg_bne.v`](src/ex12_bne/mips_dbg_bne.v), [`mips_monitor_bne.v`](src/ex12_bne/mips_monitor_bne.v), [`asm_bne.py`](src/ex12_bne/asm_bne.py), [`bne_test.asm`](src/ex12_bne/bne_test.asm), [`bne_fpga.asm`](src/ex12_bne/bne_fpga.asm), [`tb_maindec_bne.v`](src/ex12_bne/tb_maindec_bne.v), [`tb_top_bne.v`](src/ex12_bne/tb_top_bne.v), and 3 mutation tests (`mut1_polarity/`, `mut2_pcsrc/`, `mut3_monitor/`).
> - **Fault-Injection & Custom Assembly Experiments (`src/extra/`):** [`ex10_custom/custom10.asm`](src/extra/ex10_custom/custom10.asm), [`ex1_mux4_bug/mux4_bug.v`](src/extra/ex1_mux4_bug/mux4_bug.v), [`ex3_alu_ovf/alu_m7.v`](src/extra/ex3_alu_ovf/alu_m7.v) + [`alu.tv`](src/extra/ex3_alu_ovf/alu.tv), and [`ex9_maindec_bug/maindec_ex9bug.v`](src/extra/ex9_maindec_bug/maindec_ex9bug.v).
> - **Synthesis & Simulation Metrics (`results/`):** 27 Quartus summary files (`results/quartus-summaries/*.{fit,map,sta}.summary`), [`quartus_results.json`](results/quartus_results.json), [`sim_results_core.json`](results/sim_results_core.json), [`sim_results_ex12.json`](results/sim_results_ex12.json), and [`sim_results_extra.json`](results/sim_results_extra.json).
> - **Hardware Verification Photos (`results/board-photos/`):** 10 photographs recorded on the physical Terasic DE10-Standard board (`ex0.png`–`ex5.png`, `ex9.png`, `ex11(3).png`, `ex11(4).png`, `ex12.png`).

## DE10-Standard Synthesis Resource Utilization (`results/quartus-summaries/`)

Exact metrics recorded by Intel Quartus Prime Lite on Cyclone V `5CSXFC6D6F31C6` (`41,910` total ALMs, `499` total pins):

| Project | Top-Level Entity | Logic Utilization (ALMs) | Total Registers | Total Pins |
|---|---|---:|---:|---:|
| `lab6_ex0_de10` | `top_de10_standard_lab` (`LAB=0`) | `9 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab6_ex1_de10` | `top_de10_standard_lab` (`LAB=1`) | `4 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab6_ex2_de10` | `top_de10_standard_lab` (`LAB=2`) | `38 / 41,910` (`< 1%`) | `65` | `65 / 499` (`13%`) |
| `lab6_ex3_de10` | `top_de10_standard_lab` (`LAB=3`) | `50 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab6_ex4_de10` | `top_de10_standard_lab` (`LAB=4`) | `101 / 41,910` (`< 1%`) | `187` | `65 / 499` (`13%`) |
| `lab6_ex5_de10` | `top_de10_standard_lab` (`LAB=5`) | `35 / 41,910` (`< 1%`) | `0` | `65 / 499` (`13%`) |
| `lab6_ex9_de10` | `top_de10_standard_lab` (`LAB=9`) | `49 / 41,910` (`< 1%`) | `49` | `65 / 499` (`13%`) |
| `lab6_ex11_de10` | `top_de10_standard` (Full Multi-Cycle CPU) | `2,192 / 41,910` (`5%`) | `3,628` | `65 / 499` (`13%`) |
| `lab6_ex12_de10` | `top_de10_standard` (Extended CPU + `bne`) | `2,195 / 41,910` (`5%`) | `3,629` | `65 / 499` (`13%`) |

## Hardware Verification Photos on Terasic DE10-Standard (`results/board-photos/`)

| Ex 0 (`02A5`) | Ex 1 (`0002`) | Ex 2 (`0056`) | Ex 3 (`0000`) | Ex 4 (`0015`) |
|---|---|---|---|---|
| ![Ex 0](results/board-photos/ex0.png) | ![Ex 1](results/board-photos/ex1.png) | ![Ex 2](results/board-photos/ex2.png) | ![Ex 3](results/board-photos/ex3.png) | ![Ex 4](results/board-photos/ex4.png) |

| Ex 5 (`2002`) | Ex 9 (`3100`) | Ex 11 (`00005`) | Ex 11 (`00007`) | Ex 12 `bne` (`60007`) |
|---|---|---|---|---|
| ![Ex 5](results/board-photos/ex5.png) | ![Ex 9](results/board-photos/ex9.png) | ![Ex 11 step 3](results/board-photos/ex11%283%29.png) | ![Ex 11 step 4](results/board-photos/ex11%284%29.png) | ![Ex 12 bne](results/board-photos/ex12.png) |
