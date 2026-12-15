# Homework 08: Universal Verification Methodology (UVM)

## Objective
Build and verify 6 progressive **UVM (IEEE 1800.2)** SystemVerilog verification environments covering UVM reporting and objections (`01_hello_uvm`), transaction modeling (`02_sequence_item`), UVM Factory type/instance overrides (`03_factory_override`), UVM execution phases and component hierarchy (`04_phases_hierarchy`), `uvm_config_db` and TLM analysis ports (`05_config_db_tlm`), and a complete UVM agent/driver/monitor/scoreboard testbench for an ALU (`06_alu_uvm_env`).

## Directory Structure (`src/` & `results/`)
- `src/01_hello_uvm/tb.sv`
- `src/02_sequence_item/tb.sv`
- `src/03_factory_override/tb.sv`
- `src/04_phases_hierarchy/tb.sv`
- `src/05_config_db_tlm/tb.sv`
- `src/06_alu_uvm_env/` (`alu.sv`, `alu_if.sv`, `alu_pkg.sv`, `alu_ext_pkg.sv`, `tb_top.sv`)
- `results/logs/` — `39` recorded UVM simulation logs.
- `results/figures/` — UVM testbench topology diagram.

## ALU UVM Testbench Topology (`results/figures/fig_uvm_ex06_topology.png`)

![UVM Topology](results/figures/fig_uvm_ex06_topology.png)
