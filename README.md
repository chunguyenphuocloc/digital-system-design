# Digital System Design & Laboratory (`EE074IU`)

Verilog, SystemVerilog, and VHDL hardware descriptions, self-checking simulation testbenches, FSM synthesis implementations, and Intel Quartus Prime FPGA board wrappers (Terasic **DE10-Standard** Cyclone V and **DE2-115** Cyclone IV) completed for the **Digital System Design (`EE074IU`)** course *(course in progress)*.

## Related Standalone Hardware Project Repository

- **AMBA AHB-Lite to APB4 Bridge Subsystem (Midterm Project Topic 10):** [`https://github.com/chunguyenphuocloc/ahb-apb-bridge`](https://github.com/chunguyenphuocloc/ahb-apb-bridge)

## Repository Contents

### 1. Laboratory Assignments (`labs/`)

| Lab | Topic | Included Files & Target Hardware | Verification Status | Directory |
|---|---|---|---|---|
| **Lab 01** | Combinational Logic Circuits, Multiplexers & Hierarchical Adders | `36` Verilog-2001 files (`29` design modules across `_GL`, `_DF`, `_BH`, `_STRU` + `7` `tb_*.v` testbenches) | **7/7** self-checking testbenches **PASS** (`iverilog`/`vvp`) | [`labs/lab-01-combinational-logic-circuits/`](labs/lab-01-combinational-logic-circuits/) |
| **Lab 02** | Arithmetic Units, 7-Segment Decoders, Sequential Counters & PWM | `8` Verilog files (`lab2_ex1..6.v`, `lab2_bonus.v`, `tb_lab2.v`), `2` VHDL files (`bcd_counter_vhd.vhd`, `tb_bcd_vhd.vhd`), `lab2.sdc`, `run_sim.txt` | Verilog `tb_lab2` **PASS** (`0` errors) & VHDL `tb_bcd_vhd` **PASS** *(re-simulated with placeholder ID `16'h2468`)* | [`labs/lab-02-arithmetic-display-sequential-blocks/`](labs/lab-02-arithmetic-display-sequential-blocks/) |
| **Lab 03** | Gate-Level Structural Design Suite (`A1`–`G2`) & DE2-115 Wrapper | `54` structural gate-level `.v` modules (`src/design/`) + `14` DE2-115 Quartus files (`src/fpga_de2_115/`) | **58/58** exercises **PASS** against course testbench suite *(testbenches `tb_*.v` & `run.sh` not included)* | [`labs/lab-03-gate-level-design-and-simulation/`](labs/lab-03-gate-level-design-and-simulation/) |
| **Lab 04** | DE10-Standard FPGA Board Integration for MIPS Datapath Subcircuits (`E1`–`E10`) | `11` DE10-Standard board Verilog files (`lab4_board_de10.v`, `lab4_e1_top_de10.v`..`lab4_e10_top_de10.v`), `2` Quartus files (`lab4_de10.qpf`/`.qsf`), `3` synthesis summaries, `10` board photos *(Course MIPS RTL excluded — not my work)* | Synthesized & verified on DE10-Standard hardware (`10` board photos; cannot be synthesized from this repo alone without course `rtl/`) | [`labs/lab-04-single-cycle-mips-building-blocks/`](labs/lab-04-single-cycle-mips-building-blocks/) |
| **Lab 05** | DE10-Standard FPGA Implementation & Automation for Single-Cycle MIPS (`E1`–`E6`) | `6` DE10-Standard top wrappers (`lab5_e1_top_de10.v`..`lab5_e6_top_de10.v`), `2` automation scripts (`.py`, `.bat`), `2` Quartus files (`lab5_de10.qpf`/`.qsf`), `3` summaries, `quartus_metrics_lab5_de10.json`, `6` board photos *(Course MIPS core excluded — not my work)* | All 6 experiments synthesized & verified on DE10-Standard (`6` board photos; cannot be synthesized from this repo alone without course `rtl/` & `exp6/`) | [`labs/lab-05-single-cycle-mips-processor/`](labs/lab-05-single-cycle-mips-processor/) |

### 2. Homework & Lecture Exercises (`homework/`)

| Assignment | Topic | Included Files & Scope | Verification Status | Directory |
|---|---|---|---|---|
| **Homework 01** | Basic Logic Gate Primitives & Truth-Table Testbenches | `8` Verilog files (`1_AND_gate.v`..`8_XNOR_gate.v`) | **8/8** simulations **PASS** (`iverilog`/`vvp`) | [`homework/hw-01-basic-logic-gates/`](homework/hw-01-basic-logic-gates/) |
| **Homework 02** | Combinational Circuit Analysis & Karnaugh Maps | Report only, source code not included | — | — |
| **Homework 03** | Verilog Three Modeling Styles | Report only, source code not included | — | — |
| **Homework 04** | Combinational Logic & Serial FSM Design in SystemVerilog and VHDL | `52` files across 8 exercises (`Part_A`, `Part_B1`–`B6`, `Bonus`) in both SystemVerilog (`17` `.sv` + `9` logs) and VHDL (`17` `.vhd` + `9` logs) | **8/8** SystemVerilog & **8/8** VHDL testbenches **PASS** | [`homework/hw-04-combinational-and-serial-fsm/`](homework/hw-04-combinational-and-serial-fsm/) |
| **Homework 04B** | Finite State Machines (`F01`–`F10`) & Pattern Detectors (`P01`–`P05`) | `84` files across 15 exercises (`20` design `.v` + `16` `tb_*.v` + `15` sub-READMEs + `15` diagrams + `17` logs + `1` DE10 board photo `HW4B3001.png`) | **16/16** testbenches **PASS** + DE10-Standard photo | [`homework/hw-04b-fsm-and-pattern-detectors/`](homework/hw-04b-fsm-and-pattern-detectors/) |
| **Homework 05** | 61 Sequential & Memory Circuit Simulations + 21 Expert Modifications | `344` files: Part A doc (`1`), Part B (`61` `design.sv`, `61` `testbench.sv`, `57` `de2_top_ex*.v`, `61` `expected_log.txt`, `61` `waveform_ex*.png`), Part D (`21` `.sv`, `21` `simulation_log.txt`). *(`de2_lib.v`, starter files, and `dump.vcd` excluded)* | **61/61** Part B **PASS** & **21/21** Part D **PASS** *(re-simulated with placeholder ID `12345`)* | [`homework/hw-05-sequential-circuit-simulations/`](homework/hw-05-sequential-circuit-simulations/) |
| **Lecture 07** | Flip-Flop & Register Exercises with Sync Set and Clock Enable | `9` files across 3 exercises (`ex01_flop_ss`, `ex02_flop_ce`, `ex03_reg4_aset_ce`, each with `design.sv`, `testbench.sv`, `README.md`) | **3/3** testbenches **PASS** (`0` errors) | [`homework/lec-07-flip-flop-exercises/`](homework/lec-07-flip-flop-exercises/) |

## Authorship & Course Starter Code Policy

- **Unmodified course starter packs, vendor pin tables, and instructor testbenches/solutions are excluded** from this repository.
- **Lab 03:** The course testbench suite (`tb_*.v`) and runner (`run.sh`) are excluded.
- **Lab 04 & Lab 05:** The course-provided Single-Cycle MIPS processor core (`rtl/`, `exp6/`, `tb/`, `prog/`) and default DE2-115 board templates are excluded (the processor core was provided by the course and is not my work). Only my custom Terasic DE10-Standard board wrappers, Quartus project files, build automation scripts, synthesis resource summaries, and hardware board photos are included.
- **Homework 05:** Original examples (`ex01`–`ex61`) come from course lectures, testbenches follow the instructor's `ex01` template, and the embedded primitive cell library (`dsd_cells.v`) is adapted from the course starter file. Unmodified starter files (`de2_lib.v`, `de2_top_ex09.v`, `de2_top_ex26.v`, `de2_top_ex46.v`, `de2_top_ex60.v`, `ex01_personalised/*`) and `dump.vcd` files are excluded, so the 57 `de2_top_ex*.v` FPGA wrappers cannot be synthesized in Quartus from this repository alone.
