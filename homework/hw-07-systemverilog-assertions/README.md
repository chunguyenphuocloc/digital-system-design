# Homework 07: SystemVerilog Assertions (SVA)

## Objective
Write and verify SystemVerilog Assertions (SVA) across 12 exercise suites covering immediate assertions, concurrent properties, overlapping (`|->`) and non-overlapping (`|=>`) implication, cycle delays (`##`) and repetition operators, sampled value functions (`$past`, `$rose`, `$fell`, `$stable`), `disable iff` reset handling, sequence operators, local variables in properties, external `bind` FIFO protocol checkers, valid/ready handshake verification, `cover`/`assume` control, and 6 standalone practice properties (`P1`–`P6`).

## Directory Structure (`src/` & `results/`)
- `src/01_immediate_assertions/` through `src/11_cover_assume_control/`
- `src/F1_practice_P1_to_P6/` (`p1_busy_until_done.sv`, `p2_ack_needs_past_req.sv`, `p3_ready_after_reset.sv`, `p4_illegal_state.sv`, `p5_wr_addr0_irq.sv`, `p6_alu_valid_no_x.sv`)
- `results/logs/` — `35` recorded simulation logs.
- `results/figures/` — `3` SVA protocol/timing figures.

## Representative Diagrams (`results/figures/`)

| Handshake Implication | `disable iff` Reset Handling | Fairness & Cover/Assume |
|---|---|---|
| ![Handshake](results/figures/fig_sva_ex02_handshake.png) | ![Disable Iff](results/figures/fig_sva_ex06_disable_iff.png) | ![Fairness](results/figures/fig_sva_ex11_afair.png) |
