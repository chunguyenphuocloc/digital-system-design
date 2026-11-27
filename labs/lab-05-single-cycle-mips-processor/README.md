# Lab 05: Terasic DE10-Standard FPGA Implementation & Build Automation for Single-Cycle MIPS Experiments (`E1`–`E6`)

## Important Authorship & Scope Notice

> **Course-Provided Processor Core Excluded:** The Single-Cycle MIPS processor core (`rtl/`), Experiment 6 extended core (`exp6/`), testbenches (`tb/`), machine-code memory images (`prog/`), Yosys scripts (`synth/`), and default DE2-115 board wrappers (`lab8_board.v`, `lab8_top.v`, `lab8.sdc`) were **provided by the course, are not included in this repository, and are not my work**. Because `rtl/`, `exp6/`, and `prog/` are excluded, the board wrappers in this directory **cannot be synthesized in Quartus from this repository alone**.
>
> **What Is Included Here (`20` files):** This directory contains **only my own work** porting, automating, synthesizing, and testing the six Lab 5 hardware experiments (`E1`–`E6`) on the **Terasic DE10-Standard (Cyclone V SoC `5CSXFC6D6F31C6`)** FPGA board:
> - `6` DE10-Standard top-level board wrappers in `src/board/`: [`lab5_e1_top_de10.v`](src/board/lab5_e1_top_de10.v) through [`lab5_e6_top_de10.v`](src/board/lab5_e6_top_de10.v)
> - `2` build and JTAG programming automation scripts in `src/`: [`compile_all_6_lab5_de10.py`](src/compile_all_6_lab5_de10.py) and [`NAP_KIT_LAB5_DE10.bat`](src/NAP_KIT_LAB5_DE10.bat)
> - `2` Quartus Prime DE10-Standard project files in `src/quartus_de10/`: [`lab5_de10.qpf`](src/quartus_de10/lab5_de10.qpf) and [`lab5_de10.qsf`](src/quartus_de10/lab5_de10.qsf)
> - `4` synthesis metric and summary files in `results/`: [`quartus_metrics_lab5_de10.json`](results/quartus_metrics_lab5_de10.json), [`results/quartus-summaries/lab5_de10.fit.summary`](results/quartus-summaries/lab5_de10.fit.summary), [`lab5_de10.map.summary`](results/quartus-summaries/lab5_de10.map.summary), and [`lab5_de10.sta.summary`](results/quartus-summaries/lab5_de10.sta.summary)
> - `6` hardware verification photos on the physical Terasic DE10-Standard board (`results/board-photos/1.png`–`6.png`, with top background cropped on `3.png`–`5.png`)

## DE10-Standard Synthesis Resource Utilization ([`results/quartus_metrics_lab5_de10.json`](results/quartus_metrics_lab5_de10.json))

Exact metrics recorded by Quartus Prime (`25.1std.0 Lite Edition`) on Cyclone V `5CSXFC6D6F31C6` (`41,910` total ALMs, `499` total pins):

| Experiment | DE10-Standard Top Wrapper | Description | Logic Utilization (ALMs) | Total Registers | Total Pins | $F_{\max}$ (Slow 1100mV 85C) |
|---|---|---|---:|---:|---:|---:|
| **Exp 1** | [`src/board/lab5_e1_top_de10.v`](src/board/lab5_e1_top_de10.v) | 32-Bit ALU 16-Vector Self-Test (`alu.tv`) | `89 / 41,910` (`< 1%`) | `0` | `67 / 499` (`13%`) | Combinational |
| **Exp 2** | [`src/board/lab5_e2_top_de10.v`](src/board/lab5_e2_top_de10.v) | Main & ALU Control Decoder (`11` opcodes) | `15 / 41,910` (`< 1%`) | `0` | `67 / 499` (`13%`) | Combinational |
| **Exp 3** | [`src/board/lab5_e3_top_de10.v`](src/board/lab5_e3_top_de10.v) | Datapath Step-by-Step (`prog_b`, `prog_c`, `prog_d`) | `1,966 / 41,910` (`5%`) | `3,126` | `67 / 499` (`13%`) | `57.54 MHz` |
| **Exp 4** | [`src/board/lab5_e4_top_de10.v`](src/board/lab5_e4_top_de10.v) | Complete Processor (`memfile.dat` -> `mem[84] = 7`) | `1,334 / 41,910` (`3%`) | `2,283` | `67 / 499` (`13%`) | `67.29 MHz` |
| **Exp 5** | [`src/board/lab5_e5_top_de10.v`](src/board/lab5_e5_top_de10.v) | Processor running Fibonacci (`fib.dat` & `memfile.dat`) | `1,851 / 41,910` (`4%`) | `2,830` | `67 / 499` (`13%`) | `59.26 MHz` |
| **Exp 6** | [`src/board/lab5_e6_top_de10.v`](src/board/lab5_e6_top_de10.v) | Extended Processor (`bne` & `ori` on `test_ext.dat`) | `2,230 / 41,910` (`5%`) | `3,131` | `67 / 499` (`13%`) | `57.91 MHz` |

## Hardware Verification Photos on Terasic DE10-Standard (`results/board-photos/`)

| Exp 1 (`E70001`) | Exp 2 (`620015`) | Exp 3 (`042002`) |
|---|---|---|
| ![Exp 1 Photo](results/board-photos/1.png) | ![Exp 2 Photo](results/board-photos/2.png) | ![Exp 3 Photo](results/board-photos/3.png) |

| Exp 4 (`290102`) | Exp 5 (`500007`) | Exp 6 (`15000F`) |
|---|---|---|
| ![Exp 4 Photo](results/board-photos/4.png) | ![Exp 5 Photo](results/board-photos/5.png) | ![Exp 6 Photo](results/board-photos/6.png) |
