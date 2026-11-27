# Lab 01: Combinational Logic Circuits, Multiplexers, and Hierarchical Adders

## Objective
Design and verify combinational logic circuits in Verilog across gate-level (`_GL`), structural (`_STRU`), dataflow (`_DF`), and behavioral (`_BH`) modeling styles, including basic logic gates, Lab 1 exercises (`lab1_ex1`–`lab1_ex7`), 2-to-1, 4-to-1, and 16-to-1 multiplexers, half adders, full adders, and a 4-bit ripple-carry adder.

## Tools
- **HDL:** Verilog-2001
- **Simulator:** Icarus Verilog (`iverilog` / `vvp`)

## Source Files (`src/` — `36` Verilog `.v` files)
- **Basic Logic Gates & Lab 1 Exercises (`11` files):**
  - `allgate_GL.v`, `allgate_DF.v`, `allgate_BH.v`, `tb_allgate.v`
  - `lab1_ex1.v`, `lab1_ex2.v`, `lab1_ex3.v`, `lab1_ex4.v`, `lab1_ex5.v`, `lab1_ex6.v`, `lab1_ex7.v`
- **Multiplexers (`11` files):**
  - 2-to-1 MUX: `mux21_GL.v`, `mux21_DF.v`, `mux21_BH.v`, `tb_mux2to1.v`
  - 4-to-1 MUX: `mux41_STRU.v`, `mux41_DF.v`, `mux41_BH.v`, `mux41_component.v`, `tb_mux4to1.v`
  - 16-to-1 MUX: `mux16to1_STRU.v`, `tb_mux16to1.v`
- **Adders (`14` files):**
  - Half Adder: `half_adder_GL.v`, `half_adder_DF.v`, `half_adder_BH.v`, `tb_half_adder.v`
  - Full Adder: `full_adder_STRU.v`, `full_adder_DF.v`, `full_adder_BH.v`, `full_adder_BH_ifelse.v`, `full_adder_BH_case.v`, `tb_full_adder.v`
  - 4-Bit Ripple-Carry Adder: `four_bit_adder_STRU.v`, `four_bit_adder_DF.v`, `four_bit_adder_BH.v`, `tb_four_bit_adder.v`

## How to Run Simulations
```bash
cd src
iverilog -o sim_gates.vvp allgate_GL.v allgate_DF.v allgate_BH.v tb_allgate.v && vvp -N sim_gates.vvp
iverilog -o sim_ha.vvp half_adder_GL.v half_adder_DF.v half_adder_BH.v tb_half_adder.v && vvp -N sim_ha.vvp
iverilog -o sim_fa.vvp full_adder_STRU.v full_adder_DF.v full_adder_BH.v full_adder_BH_ifelse.v full_adder_BH_case.v half_adder_GL.v tb_full_adder.v && vvp -N sim_fa.vvp
iverilog -o sim_add4.vvp four_bit_adder_STRU.v four_bit_adder_DF.v four_bit_adder_BH.v full_adder_DF.v tb_four_bit_adder.v && vvp -N sim_add4.vvp
iverilog -o sim_mux2.vvp mux21_GL.v mux21_DF.v mux21_BH.v tb_mux2to1.v && vvp -N sim_mux2.vvp
iverilog -o sim_mux4.vvp mux41_STRU.v mux41_DF.v mux41_BH.v mux21_DF.v tb_mux4to1.v && vvp -N sim_mux4.vvp
iverilog -o sim_mux16.vvp mux16to1_STRU.v mux41_component.v tb_mux16to1.v && vvp -N sim_mux16.vvp
```

## Verification Results
All **7/7** testbench suites (`tb_allgate`, `tb_half_adder`, `tb_full_adder`, `tb_four_bit_adder`, `tb_mux2to1`, `tb_mux4to1`, `tb_mux16to1`) compiled and passed with zero errors in Icarus Verilog.
