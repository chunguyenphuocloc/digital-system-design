# Homework 01: Basic Logic Gate Primitives and Truth-Table Verification

## Objective
Model and verify the eight fundamental digital logic gates in Verilog (`AND`, `OR`, `NOT`, `Buffer`, `NAND`, `NOR`, `XOR`, and `XNOR`) across all input combinations.

## Source Files (`src/` — `8` Verilog files)
- [`src/1_AND_gate.v`](src/1_AND_gate.v)
- [`src/2_OR_gate.v`](src/2_OR_gate.v)
- [`src/3_NOT_gate.v`](src/3_NOT_gate.v)
- [`src/4_Buffer_gate.v`](src/4_Buffer_gate.v)
- [`src/5_NAND_gate.v`](src/5_NAND_gate.v)
- [`src/6_NOR_gate.v`](src/6_NOR_gate.v)
- [`src/7_XOR_gate.v`](src/7_XOR_gate.v)
- [`src/8_XNOR_gate.v`](src/8_XNOR_gate.v)

## How to Run
```bash
cd src
for f in *.v; do iverilog -o sim.vvp "$f" && vvp -N sim.vvp; done
```

## Verification Results
All **8/8** logic gate modules compiled and simulated cleanly in Icarus Verilog (`0` errors).
