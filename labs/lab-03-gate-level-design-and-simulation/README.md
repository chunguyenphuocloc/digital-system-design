# Lab 03: Gate-Level Structural Design Suite (`A1`–`G2`) and DE2-115 FPGA Wrapper

## Objective
Implement **54 digital logic modules** (`A1` through `G2`) using structural gate-level Verilog primitives (`and`, `or`, `not`, `nand`, `nor`, `xor`, `xnor`, `bufif0`, `bufif1`) across seven parts, together with a top-level hardware synthesis wrapper for the **Terasic DE2-115** FPGA board.

## Authorship & Verification Notice
- All 54 design modules in [`src/design/`](src/design/) were verified against the **course testbench suite (`58/58` testbenches PASSED, `0` errors)** using Icarus Verilog.
- Per course authorship rules, the unmodified course testbench files (`tb_*.v`), `compile_lists.txt`, and `run.sh` (which requires that testbench suite) are **not included** in this repository.

## Module Catalog (`src/design/` — `54` files)

| Part | Category | Exact Files in `src/design/` |
|---|---|---|
| **Part A** (`8` files) | Combinational Gate Networks | `A1_gates3.v`, `A2_nand_universal.v`, `A3_nor_universal.v`, `A4_range_detect.v`, `A5_pos_nor.v`, `A6_majority.v`, `A7_parity.v`, `A8_tristate.v` |
| **Part B** (`12` files) | Structural Adders, Subtractors, Multipliers & Comparators | `B1_ha_nand.v`, `B2_fa_from_ha.v`, `B3_fa_nand9.v`, `B4_subtractors.v`, `B5_rca.v`, `B6_addsub4.v`, `B7_cla4.v`, `B8_comparator.v`, `B9_mult2x2.v`, `B10_mult4x4.v`, `B11_bcd_adder.v`, `B12_inc_neg.v` |
| **Part C** (`12` files) | Multiplexers, Decoders, Encoders, Shifters & 4-Bit ALU | `C1_mux2.v`, `C2_mux4.v`, `C3_mux8_16.v`, `C4_mux_function.v`, `C5_demux4.v`, `C6_decoders.v`, `C7_fa_decoder.v`, `C8_encoders.v`, `C9_seg7.v`, `C10_gray.v`, `C11_shifter.v`, `C12_alu4.v` |
| **Part D** (`5` files) | Gate-Level Latches & Flip-Flops | `D1_sr_latch.v`, `D2_gated_latch.v`, `D3_dff_ms.v`, `D4_dff_6nand.v`, `D5_jk_t_ff.v` |
| **Part E** (`11` files) | Structural Registers, Shift Registers, Counters & LFSR | `E1_reg4.v`, `E2_shift_sipo.v`, `E3_univ_shift.v`, `E4_ripple_cnt.v`, `E5_sync_cnt.v`, `E6_down_cnt_jk.v`, `E7_bcd_cnt.v`, `E8_ring_johnson.v`, `E9_seq_counter.v`, `E10_gray_cnt.v`, `E11_lfsr4.v` |
| **Part F** (`3` files) | Gate-Level Finite State Machines & Serial Adder | `F1_moore101.v`, `F2_mealy101.v`, `F3_serial_adder.v` |
| **Part G** (`3` files) | Circuit Debugging & 4-Bit Accumulator | `G1_lab1_buggy.v`, `G1_lab1_fixed.v`, `G2_accumulator.v` |

## FPGA Hardware Synthesis (`src/fpga_de2_115/` — `14` files)
Contains [`src/fpga_de2_115/lab3_top.v`](src/fpga_de2_115/lab3_top.v), [`lab3_top.qpf`](src/fpga_de2_115/lab3_top.qpf), [`lab3_top.qsf`](src/fpga_de2_115/lab3_top.qsf), and the 11 required gate-level component files (`B2_fa_from_ha.v`, `B6_addsub4.v`, `C1_mux2.v`, `C2_mux4.v`, `C9_seg7.v`, `C12_alu4.v`, `D4_dff_6nand.v`, `D5_jk_t_ff.v`, `E1_reg4.v`, `E7_bcd_cnt.v`, `G2_accumulator.v`) targeting the Terasic DE2-115 (`EP4CE115F29C7`).
