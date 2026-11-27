# Lab 02: Arithmetic Units, 7-Segment Display Decoders, Sequential Counters, and PWM

## Objective
Design and verify combinational and synchronous sequential building blocks targeting the Terasic DE2-115 board in **Verilog** and **VHDL**, including a hex-to-7-segment decoder, a 4-bit ALU with status flags (`Z, C, V, N`), latches vs. flip-flops, a `MM:SS` BCD stopwatch, a Knight Rider bidirectional shift register and 8-bit LFSR, a mixed-language Verilog/VHDL stopwatch, and an 8-bit PWM LED dimmer (`lab2_bonus.v`).

> **Re-Simulation Note:** Per portfolio privacy rules, the default 4-digit hex display parameter `STUDENT_ID` in `src/lab2_ex1.v`, `src/lab2_ex4.v`, `src/lab2_ex6.v`, `src/lab2_bonus.v`, and `src/tb_lab2.v` was replaced with the dummy placeholder `16'h2468` (`ID = 2468`) and re-simulated in Icarus Verilog and GHDL.

## Tools
- **HDLs:** Verilog-2001 & VHDL-2008
- **Simulators:** Icarus Verilog (`iverilog -g2012`), GHDL (`ghdl --std=08`)

## Source Files (`src/` — `12` files)
- [`src/lab2_ex1.v`](src/lab2_ex1.v) — Experiment 1: Active-low `hex7seg` decoder and 8-digit display (`HEX7`..`HEX0`).
- [`src/lab2_ex2.v`](src/lab2_ex2.v) — Experiment 2: 4-bit ALU (`alu4`: `ADD`, `SUB`, `AND`, `OR`, `XOR`, `NOT`, `SHL`, `SHR`) with `Z`, `C`, `V`, `N` status flags.
- [`src/lab2_ex3.v`](src/lab2_ex3.v) — Experiment 3: Level-sensitive `d_latch` vs. `dff_async` (async reset), `dff_sync` (sync reset), and parameterized `reg_en`.
- [`src/lab2_ex4.v`](src/lab2_ex4.v) — Experiment 4: Clock-enable `tick_gen` and `bcd_counter` chaining for a `MM:SS` decimal stopwatch.
- [`src/lab2_ex5.v`](src/lab2_ex5.v) — Experiment 5: 18-LED `knight_rider` bidirectional scanner and 8-bit `lfsr8` pseudo-random generator.
- [`src/lab2_ex6.v`](src/lab2_ex6.v) — Experiment 6: Mixed-language design instantiating VHDL `bcd_counter_vhd` inside a Verilog top level.
- [`src/lab2_bonus.v`](src/lab2_bonus.v) — Bonus Exercise: 8-bit PWM LED dimmer ($f_{	ext{PWM}} = 50	ext{ MHz} / 256 = 195.3	ext{ kHz}$) displaying duty cycle on `HEX1..HEX0` and placeholder `STUDENT_ID` (`16'h2468`) on `HEX7..HEX4`.
- [`src/bcd_counter_vhd.vhd`](src/bcd_counter_vhd.vhd) — Parameterized synchronous BCD counter entity in VHDL.
- [`src/tb_lab2.v`](src/tb_lab2.v) — Self-checking Verilog testbench verifying `lab2_ex1`–`lab2_ex5` and `lab2_bonus`.
- [`src/tb_bcd_vhd.vhd`](src/tb_bcd_vhd.vhd) — Self-checking VHDL testbench verifying `bcd_counter_vhd`.
- [`src/lab2.sdc`](src/lab2.sdc) & [`src/run_sim.txt`](src/run_sim.txt) — 50 MHz Synopsys Design Constraints and simulation command notes.

## How to Run Simulations

### Verilog Testbench (`tb_lab2.v`)
```bash
cd src
iverilog -g2012 -s tb_lab2 -o sim_lab2.vvp lab2_ex1.v lab2_ex2.v lab2_ex3.v lab2_ex4.v lab2_ex5.v lab2_bonus.v tb_lab2.v
vvp -N sim_lab2.vvp
```

### VHDL Testbench (`tb_bcd_vhd.vhd`)
```bash
cd src
ghdl -a --std=08 bcd_counter_vhd.vhd tb_bcd_vhd.vhd
ghdl -r --std=08 tb
```

## Verification Results
- **Verilog Suite (`tb_lab2`):** **PASSED** (`0` errors across all tested modules with placeholder ID `2468`).
- **VHDL Suite (`tb_bcd_vhd`):** **PASSED** (`0` errors).
