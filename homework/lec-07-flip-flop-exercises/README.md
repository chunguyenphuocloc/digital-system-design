# Lecture 07 Exercises: D Flip-Flops and 4-Bit Registers in SystemVerilog

## Objective
Design and verify three synchronous sequential flip-flop and register exercises in SystemVerilog (`ex01_flop_ss`, `ex02_flop_ce`, `ex03_reg4_aset_ce`), demonstrating synchronous set, clock enable (`ce`), and asynchronous set (`aset`) priority behavior. *(The instructor's reference VHDL directory and lecture slides are excluded.)*

## Exercises & Verification Status (`3 / 3 PASSED`)

| Exercise | Module | Description | Simulation Status |
|---|---|---|---|
| [`ex01_flop_ss/`](ex01_flop_ss/) | `flop_ss` | Positive-edge D flip-flop with synchronous set (`ss`) | **PASS** (`5` passed, `0` errors) |
| [`ex02_flop_ce/`](ex02_flop_ce/) | `flop_ce` | Positive-edge D flip-flop with synchronous reset and clock enable (`ce`) | **PASS** (`6` passed, `0` errors) |
| [`ex03_reg4_aset_ce/`](ex03_reg4_aset_ce/) | `reg4_aset_ce` | 4-bit register with asynchronous set (`aset` -> `4'b1111`) and clock enable (`ce`) | **PASS** (`6` passed, `0` errors) |

## How to Run
```bash
iverilog -g2012 -o sim1.vvp ex01_flop_ss/design.sv ex01_flop_ss/testbench.sv && vvp -N sim1.vvp
iverilog -g2012 -o sim2.vvp ex02_flop_ce/design.sv ex02_flop_ce/testbench.sv && vvp -N sim2.vvp
iverilog -g2012 -o sim3.vvp ex03_reg4_aset_ce/design.sv ex03_reg4_aset_ce/testbench.sv && vvp -N sim3.vvp
```
