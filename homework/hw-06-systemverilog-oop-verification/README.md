# Homework 06: SystemVerilog OOP & Layered Verification Testbenches

## Objective
Implement and verify 12 SystemVerilog verification exercises covering 2-state vs. 4-state data types, dynamic arrays and queues, interfaces and clocking blocks, Object-Oriented Programming (classes, inheritance, polymorphism, static/parameterized classes), constrained randomization, threads/IPC (`fork-join`, mailboxes, semaphores), functional coverage (`covergroup`), and complete layered testbench environments for an ALU and a synchronous FIFO.

## Directory Structure (`src/` & `results/`)
- `src/01_data_types/`, `src/01b_four_state_x/`, `src/02_arrays_queues/`, `src/03_procedural/`, `src/04_interface_clocking/`
- `src/05_class_basics/`, `src/06_inheritance_polymorphism/`, `src/07_static_param_classes/`
- `src/08_randomization/`, `src/09_threads_ipc/`, `src/10_functional_coverage/`
- `src/11_layered_tb_alu/` (`alu.sv`, `alu_if.sv`, `alu_pkg.sv`, `tb_top.sv`)
- `src/12_layered_tb_fifo/` (`fifo.sv`, `fifo_if.sv`, `fifo_pkg.sv`, `tb_top.sv`)
- `results/logs/` — `30` recorded simulation logs (`E01`–`E12`).
- `results/figures/` — `3` architecture/coverage figures.

## Representative Diagrams (`results/figures/`)

| Clocking & Interface Timing | Class Handles & Inheritance | Functional Coverage |
|---|---|---|
| ![Ex 04 Timing](results/figures/fig_ex04_timing.png) | ![Ex 05 Handles](results/figures/fig_ex05_handles.png) | ![Ex 10 Coverage](results/figures/fig_ex10_coverage.png) |
