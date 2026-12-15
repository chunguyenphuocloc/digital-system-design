# Homework 09: Comprehensive Digital Design Suite & DE10-Standard Digital Combination Lock

## Objective
Design, simulate, and synthesize an 8-part Verilog digital design suite (`Part C` through `Part K`) culminating in a hardware **Digital Combination Lock FSM** implemented and verified on the **Terasic DE10-Standard (Cyclone V `5CSXFC6D6F31C6`)** FPGA board.

## Directory Structure (`src/` & `results/`)
- `src/partC/` — `bcd_ge5.v` & `tb_bcd_ge5.v` (BCD $\ge 5$ detector)
- `src/partD/` — `cmp4_sub.v`, `mux8to1.v` & testbenches
- `src/partE/` — `mod60_cnt.v` & `tb_mod60_cnt.v` (Modulo-60 counter)
- `src/partF/` — `seq1010_fsm.v`, `traffic_fsm.v` & testbenches
- `src/partH/` — `buggy_fixed.v` (RTL debugging exercise)
- `src/partI/` — `dec2to4_en.v`, `dec2to4_en.tv`, `bcd_cnt_buggy.v` & testbenches
- `src/partJ/` — `gcd6.v` & `tb_gcd6.v` (6-bit GCD datapath/FSM)
- `src/partK/` & `src/fpga_partK/` — DE10-Standard Digital Combination Lock (`combo_lock.v`, `debounce.v`, `hex7seg_lock.v`, `top_de10_standard_lock.v`, `tb_combo_lock.v`, `hw9_partK_de10.qpf`, `.qsf`, `de10_standard.sdc`)
- `results/quartus-summaries/` & `results/quartus_partK.json`, `results/sim_results_hw9.json` — Fitter summary for `top_de10_standard_lock`: **`80 / 41,910 (< 1%)` ALMs, `93` registers, `65 / 499 (13%)` pins** on Cyclone V `5CSXFC6D6F31C6`.
- `results/figures/` — `8` diagrams and timing waveforms.
- `results/board-photos/` — `5` hardware verification photos on Terasic DE10-Standard (`2.png`, `20.png`, `202.png`, `open.png`, `erro.png`).

## Representative Diagrams & Waveforms (`results/figures/`)

| Part K Combination Lock Architecture | Combination Lock Waveform |
|---|---|
| ![Architecture](results/figures/fig_j3_k_arch.png) | ![Waveform](results/figures/wave_k_combo_lock.png) |

## Hardware Verification Photos on Terasic DE10-Standard (`results/board-photos/`)

| Digit 1 (`2.png`) | Digit 2 (`20.png`) | Digit 3 (`202.png`) | Unlocked (`open.png`) | Wrong Code (`erro.png`) |
|---|---|---|---|---|
| ![2](results/board-photos/2.png) | ![20](results/board-photos/20.png) | ![202](results/board-photos/202.png) | ![open](results/board-photos/open.png) | ![erro](results/board-photos/erro.png) |
