# Homework 05: Sequential Circuits, Memory Blocks, Pipelining & FSM Simulation Suite (`61` Part B + `21` Part D Exercises)

## Authorship, Attribution & Re-Simulation Notice

1. **Attribution to Course & Instructor Material:**
   - **Original Circuit Examples (`ex01`–`ex61` in `design.sv`):** The 61 reference sequential, combinational, arithmetic, memory, and FSM behavioral circuit specifications come from the **course lectures and synthesis guide (Chapters 1–8)**, expanded here into three side-by-side modeling styles (`*_gate`, `*_dataflow`, `*_behav`).
   - **Primitive Cell Library (`dsd_cells.v` header inside `design.sv`):** Adapted from the course starter cell library file.
   - **Self-Checking Testbenches (`testbench.sv`):** Follow the instructor's `ex01` personalized testbench template (`HW5_starter_files/ex01_personalised/testbench.sv`).
   - **Excluded Starter Files & FPGA Synthesis Limitation:** The course helper library **`de2_lib.v`** (`hex7seg`, `de2_hex8`, `clock_source`) and unmodified starter files (`de2_top_ex09.v`, `de2_top_ex26.v`, `de2_top_ex46.v`, `de2_top_ex60.v`, `ex01_personalised/*`) are **not included** in this repository. Consequently, the 57 Altera DE2 FPGA top-level wrapper files (`de2_top_ex*.v`, which instantiate `clock_source` and `de2_hex8` from `de2_lib.v`) **cannot be synthesized in Quartus from this repository alone**.
2. **Re-Simulation with Placeholder Student ID (`ID_NUM = 12345`, `ID_SEED = 45`, `32'hEEEE2468`):**
   - All personalized ID macros across Part B and Part D were replaced with dummy placeholder values (`ID_NUM = 12345`, `ID_SEED = 45`, `32'hEEEE2468`) and re-simulated using Icarus Verilog (`iverilog -g2012` / `vvp`):
     - **Part B:** **61 / 61 exercises PASSED (`0` failures)**. All 61 `expected_log.txt` files and all **61 timing waveform plots (`waveform_ex01.png`–`waveform_ex61.png`)** were regenerated from the new simulation runs. Intermediate `dump.vcd` files are excluded (and ignored via `*.vcd` in `.gitignore`).
     - **Part D:** **21 / 21 expert modification tasks PASSED (`0` failures)**, regenerating all 21 `simulation_log.txt` outputs.
   - **Part A Written Analysis:** Available in [`docs/Part_A_Complete_Answers_Ch1_to_Ch8.md`](docs/Part_A_Complete_Answers_Ch1_to_Ch8.md).

## Representative Regenerated Timing Waveforms

### 1. `ex01_dff_pos` — Positive-Edge D Flip-Flop with Synchronous Set
![Waveform ex01_dff_pos](src/part-b-simulations/ex01_dff_pos/waveform_ex01.png)

### 2. `ex09_cnt_up_aclr` — 8-Bit Up-Counter with Asynchronous Clear
![Waveform ex09_cnt_up_aclr](src/part-b-simulations/ex09_cnt_up_aclr/waveform_ex09.png)

### 3. `ex26_mux4_if` — 4-to-1 Multiplexer (`if-else`)
![Waveform ex26_mux4_if](src/part-b-simulations/ex26_mux4_if/waveform_ex26.png)

### 4. `ex43_mult_pipe_u8x4` — 3-Stage Pipelined Unsigned 8x4 Multiplier
![Waveform ex43_mult_pipe_u8x4](src/part-b-simulations/ex43_mult_pipe_u8x4/waveform_ex43.png)

### 5. `ex46_ram_rf` — Single-Port Read-First Synchronously Clocked RAM
![Waveform ex46_ram_rf](src/part-b-simulations/ex46_ram_rf/waveform_ex46.png)

### 6. `ex60_fsm_2proc` — Two-Process Moore Finite State Machine
![Waveform ex60_fsm_2proc](src/part-b-simulations/ex60_fsm_2proc/waveform_ex60.png)

---

## Part B: 61 Sequential, Combinational, Arithmetic, Memory & FSM Simulations (`61 / 61 PASSED`)

| Exercise | Directory | Re-Simulation Status (`ID_NUM=12345, ID_SEED=45`) |
|---|---|---|
| `ex01_dff_pos` | [`src/part-b-simulations/ex01_dff_pos/`](src/part-b-simulations/ex01_dff_pos/) | **PASS** |
| `ex02_dff_neg` | [`src/part-b-simulations/ex02_dff_neg/`](src/part-b-simulations/ex02_dff_neg/) | **PASS** |
| `ex03_dff_areset` | [`src/part-b-simulations/ex03_dff_areset/`](src/part-b-simulations/ex03_dff_areset/) | **PASS** |
| `ex04_dff_aset` | [`src/part-b-simulations/ex04_dff_aset/`](src/part-b-simulations/ex04_dff_aset/) | **PASS** |
| `ex05_reg8_ce` | [`src/part-b-simulations/ex05_reg8_ce/`](src/part-b-simulations/ex05_reg8_ce/) | **PASS** |
| `ex06_latch_1bit` | [`src/part-b-simulations/ex06_latch_1bit/`](src/part-b-simulations/ex06_latch_1bit/) | **PASS** |
| `ex07_tristate_1bit` | [`src/part-b-simulations/ex07_tristate_1bit/`](src/part-b-simulations/ex07_tristate_1bit/) | **PASS** |
| `ex08_bidir_1bit` | [`src/part-b-simulations/ex08_bidir_1bit/`](src/part-b-simulations/ex08_bidir_1bit/) | **PASS** |
| `ex09_cnt_up_aclr` | [`src/part-b-simulations/ex09_cnt_up_aclr/`](src/part-b-simulations/ex09_cnt_up_aclr/) | **PASS** |
| `ex10_cnt_down_sset` | [`src/part-b-simulations/ex10_cnt_down_sset/`](src/part-b-simulations/ex10_cnt_down_sset/) | **PASS** |
| `ex11_cnt_up_aload` | [`src/part-b-simulations/ex11_cnt_up_aload/`](src/part-b-simulations/ex11_cnt_up_aload/) | **PASS** |
| `ex12_cnt_up_sload` | [`src/part-b-simulations/ex12_cnt_up_sload/`](src/part-b-simulations/ex12_cnt_up_sload/) | **PASS** |
| `ex13_cnt_up_ce_aclr` | [`src/part-b-simulations/ex13_cnt_up_ce_aclr/`](src/part-b-simulations/ex13_cnt_up_ce_aclr/) | **PASS** |
| `ex14_cnt_updown` | [`src/part-b-simulations/ex14_cnt_updown/`](src/part-b-simulations/ex14_cnt_updown/) | **PASS** |
| `ex15_cnt_signed` | [`src/part-b-simulations/ex15_cnt_signed/`](src/part-b-simulations/ex15_cnt_signed/) | **PASS** |
| `ex16_cnt_int` | [`src/part-b-simulations/ex16_cnt_int/`](src/part-b-simulations/ex16_cnt_int/) | **PASS** |
| `ex17_accum_signed` | [`src/part-b-simulations/ex17_accum_signed/`](src/part-b-simulations/ex17_accum_signed/) | **PASS** |
| `ex18_sreg_8bit` | [`src/part-b-simulations/ex18_sreg_8bit/`](src/part-b-simulations/ex18_sreg_8bit/) | **PASS** |
| `ex19_sreg_32bit` | [`src/part-b-simulations/ex19_sreg_32bit/`](src/part-b-simulations/ex19_sreg_32bit/) | **PASS** |
| `ex20_sreg_ce` | [`src/part-b-simulations/ex20_sreg_ce/`](src/part-b-simulations/ex20_sreg_ce/) | **PASS** |
| `ex21_sreg_apreset` | [`src/part-b-simulations/ex21_sreg_apreset/`](src/part-b-simulations/ex21_sreg_apreset/) | **PASS** |
| `ex22_sreg_sset` | [`src/part-b-simulations/ex22_sreg_sset/`](src/part-b-simulations/ex22_sreg_sset/) | **PASS** |
| `ex23_sreg_sipo` | [`src/part-b-simulations/ex23_sreg_sipo/`](src/part-b-simulations/ex23_sreg_sipo/) | **PASS** |
| `ex24_sreg_piso` | [`src/part-b-simulations/ex24_sreg_piso/`](src/part-b-simulations/ex24_sreg_piso/) | **PASS** |
| `ex25_sreg_rotating` | [`src/part-b-simulations/ex25_sreg_rotating/`](src/part-b-simulations/ex25_sreg_rotating/) | **PASS** |
| `ex26_mux4_if` | [`src/part-b-simulations/ex26_mux4_if/`](src/part-b-simulations/ex26_mux4_if/) | **PASS** |
| `ex27_mux4_case` | [`src/part-b-simulations/ex27_mux4_case/`](src/part-b-simulations/ex27_mux4_case/) | **PASS** |
| `ex28_mux4_tristate` | [`src/part-b-simulations/ex28_mux4_tristate/`](src/part-b-simulations/ex28_mux4_tristate/) | **PASS** |
| `ex29_decoder_3to8` | [`src/part-b-simulations/ex29_decoder_3to8/`](src/part-b-simulations/ex29_decoder_3to8/) | **PASS** |
| `ex30_prio_enc_if` | [`src/part-b-simulations/ex30_prio_enc_if/`](src/part-b-simulations/ex30_prio_enc_if/) | **PASS** |
| `ex31_prio_enc_dc` | [`src/part-b-simulations/ex31_prio_enc_dc/`](src/part-b-simulations/ex31_prio_enc_dc/) | **PASS** |
| `ex32_lshift_8bit` | [`src/part-b-simulations/ex32_lshift_8bit/`](src/part-b-simulations/ex32_lshift_8bit/) | **PASS** |
| `ex33_adder_u8` | [`src/part-b-simulations/ex33_adder_u8/`](src/part-b-simulations/ex33_adder_u8/) | **PASS** |
| `ex34_adder_u8_ci` | [`src/part-b-simulations/ex34_adder_u8_ci/`](src/part-b-simulations/ex34_adder_u8_ci/) | **PASS** |
| `ex35_adder_u8_co` | [`src/part-b-simulations/ex35_adder_u8_co/`](src/part-b-simulations/ex35_adder_u8_co/) | **PASS** |
| `ex36_adder_u8_cico` | [`src/part-b-simulations/ex36_adder_u8_cico/`](src/part-b-simulations/ex36_adder_u8_cico/) | **PASS** |
| `ex37_adder_s8_cico` | [`src/part-b-simulations/ex37_adder_s8_cico/`](src/part-b-simulations/ex37_adder_s8_cico/) | **PASS** |
| `ex38_comp_u8` | [`src/part-b-simulations/ex38_comp_u8/`](src/part-b-simulations/ex38_comp_u8/) | **PASS** |
| `ex39_mult_u8x4` | [`src/part-b-simulations/ex39_mult_u8x4/`](src/part-b-simulations/ex39_mult_u8x4/) | **PASS** |
| `ex40_mult_reg_u8x4` | [`src/part-b-simulations/ex40_mult_reg_u8x4/`](src/part-b-simulations/ex40_mult_reg_u8x4/) | **PASS** |
| `ex41_mult_u8x4` | [`src/part-b-simulations/ex41_mult_u8x4/`](src/part-b-simulations/ex41_mult_u8x4/) | **PASS** |
| `ex42_mult_reg_u8x4` | [`src/part-b-simulations/ex42_mult_reg_u8x4/`](src/part-b-simulations/ex42_mult_reg_u8x4/) | **PASS** |
| `ex43_mult_pipe_u8x4` | [`src/part-b-simulations/ex43_mult_pipe_u8x4/`](src/part-b-simulations/ex43_mult_pipe_u8x4/) | **PASS** |
| `ex44_mult_seq_u8x4` | [`src/part-b-simulations/ex44_mult_seq_u8x4/`](src/part-b-simulations/ex44_mult_seq_u8x4/) | **PASS** |
| `ex45_res_sharing` | [`src/part-b-simulations/ex45_res_sharing/`](src/part-b-simulations/ex45_res_sharing/) | **PASS** |
| `ex46_ram_rf` | [`src/part-b-simulations/ex46_ram_rf/`](src/part-b-simulations/ex46_ram_rf/) | **PASS** |
| `ex47_ram_wf` | [`src/part-b-simulations/ex47_ram_wf/`](src/part-b-simulations/ex47_ram_wf/) | **PASS** |
| `ex48_ram_nc` | [`src/part-b-simulations/ex48_ram_nc/`](src/part-b-simulations/ex48_ram_nc/) | **PASS** |
| `ex49_ram_async` | [`src/part-b-simulations/ex49_ram_async/`](src/part-b-simulations/ex49_ram_async/) | **PASS** |
| `ex50_ram_false_sync` | [`src/part-b-simulations/ex50_ram_false_sync/`](src/part-b-simulations/ex50_ram_false_sync/) | **PASS** |
| `ex51_ram_sync_read` | [`src/part-b-simulations/ex51_ram_sync_read/`](src/part-b-simulations/ex51_ram_sync_read/) | **PASS** |
| `ex52_ram_sync_en` | [`src/part-b-simulations/ex52_ram_sync_en/`](src/part-b-simulations/ex52_ram_sync_en/) | **PASS** |
| `ex53_dpram_oneclk` | [`src/part-b-simulations/ex53_dpram_oneclk/`](src/part-b-simulations/ex53_dpram_oneclk/) | **PASS** |
| `ex54_dpram_2clk` | [`src/part-b-simulations/ex54_dpram_2clk/`](src/part-b-simulations/ex54_dpram_2clk/) | **PASS** |
| `ex55_dpram_async` | [`src/part-b-simulations/ex55_dpram_async/`](src/part-b-simulations/ex55_dpram_async/) | **PASS** |
| `ex56_dpram_false` | [`src/part-b-simulations/ex56_dpram_false/`](src/part-b-simulations/ex56_dpram_false/) | **PASS** |
| `ex57_dpram_sync` | [`src/part-b-simulations/ex57_dpram_sync/`](src/part-b-simulations/ex57_dpram_sync/) | **PASS** |
| `ex58_rom_sync` | [`src/part-b-simulations/ex58_rom_sync/`](src/part-b-simulations/ex58_rom_sync/) | **PASS** |
| `ex59_fsm_1proc` | [`src/part-b-simulations/ex59_fsm_1proc/`](src/part-b-simulations/ex59_fsm_1proc/) | **PASS** |
| `ex60_fsm_2proc` | [`src/part-b-simulations/ex60_fsm_2proc/`](src/part-b-simulations/ex60_fsm_2proc/) | **PASS** |
| `ex61_fsm_3proc` | [`src/part-b-simulations/ex61_fsm_3proc/`](src/part-b-simulations/ex61_fsm_3proc/) | **PASS** |

---

## Part D: 21 Expert RTL Modification Tasks (`21 / 21 PASSED`)

| Modification Task | Directory | Re-Simulation Status (`ID_NUM=12345, ID_SEED=45`) |
|---|---|---|
| `Ch1_Ex01_Sync_Reset_DFF` | [`src/part-d-expert-modifications/Ch1_Ex01_Sync_Reset_DFF/`](src/part-d-expert-modifications/Ch1_Ex01_Sync_Reset_DFF/) | **PASS** |
| `Ch1_Ex03_04_Combined_Async_Clr_Pre` | [`src/part-d-expert-modifications/Ch1_Ex03_04_Combined_Async_Clr_Pre/`](src/part-d-expert-modifications/Ch1_Ex03_04_Combined_Async_Clr_Pre/) | **PASS** |
| `Ch1_Ex05_Reg8_Sync_Clr_CE` | [`src/part-d-expert-modifications/Ch1_Ex05_Reg8_Sync_Clr_CE/`](src/part-d-expert-modifications/Ch1_Ex05_Reg8_Sync_Clr_CE/) | **PASS** |
| `Ch1_Ex06_Fix_Unintended_Latch` | [`src/part-d-expert-modifications/Ch1_Ex06_Fix_Unintended_Latch/`](src/part-d-expert-modifications/Ch1_Ex06_Fix_Unintended_Latch/) | **PASS** |
| `Ch2_Ex07_8Bit_TriState_Bus` | [`src/part-d-expert-modifications/Ch2_Ex07_8Bit_TriState_Bus/`](src/part-d-expert-modifications/Ch2_Ex07_8Bit_TriState_Bus/) | **PASS** |
| `Ch2_Ex08_Two_Master_Shared_Bus` | [`src/part-d-expert-modifications/Ch2_Ex08_Two_Master_Shared_Bus/`](src/part-d-expert-modifications/Ch2_Ex08_Two_Master_Shared_Bus/) | **PASS** |
| `Ch3_Ex09_Modulo10_BCD_Counter` | [`src/part-d-expert-modifications/Ch3_Ex09_Modulo10_BCD_Counter/`](src/part-d-expert-modifications/Ch3_Ex09_Modulo10_BCD_Counter/) | **PASS** |
| `Ch3_Ex14_Saturating_UpDown_Counter` | [`src/part-d-expert-modifications/Ch3_Ex14_Saturating_UpDown_Counter/`](src/part-d-expert-modifications/Ch3_Ex14_Saturating_UpDown_Counter/) | **PASS** |
| `Ch3_Ex17_Signed_Accum_Overflow` | [`src/part-d-expert-modifications/Ch3_Ex17_Signed_Accum_Overflow/`](src/part-d-expert-modifications/Ch3_Ex17_Signed_Accum_Overflow/) | **PASS** |
| `Ch4_Ex19_Variable_Tap_SRL32` | [`src/part-d-expert-modifications/Ch4_Ex19_Variable_Tap_SRL32/`](src/part-d-expert-modifications/Ch4_Ex19_Variable_Tap_SRL32/) | **PASS** |
| `Ch4_Ex23_24_Serial_Loopback` | [`src/part-d-expert-modifications/Ch4_Ex23_24_Serial_Loopback/`](src/part-d-expert-modifications/Ch4_Ex23_24_Serial_Loopback/) | **PASS** |
| `Ch4_Ex25_LFSR8_MaxLength` | [`src/part-d-expert-modifications/Ch4_Ex25_LFSR8_MaxLength/`](src/part-d-expert-modifications/Ch4_Ex25_LFSR8_MaxLength/) | **PASS** |
| `Ch5_Ex26_Mux16_From_5xMux4` | [`src/part-d-expert-modifications/Ch5_Ex26_Mux16_From_5xMux4/`](src/part-d-expert-modifications/Ch5_Ex26_Mux16_From_5xMux4/) | **PASS** |
| `Ch5_Ex30_Prio_Enc_With_Valid` | [`src/part-d-expert-modifications/Ch5_Ex30_Prio_Enc_With_Valid/`](src/part-d-expert-modifications/Ch5_Ex30_Prio_Enc_With_Valid/) | **PASS** |
| `Ch5_Ex32_Universal_Barrel_Shifter` | [`src/part-d-expert-modifications/Ch5_Ex32_Universal_Barrel_Shifter/`](src/part-d-expert-modifications/Ch5_Ex32_Universal_Barrel_Shifter/) | **PASS** |
| `Ch6_Ex36_AddSub_Overflow` | [`src/part-d-expert-modifications/Ch6_Ex36_AddSub_Overflow/`](src/part-d-expert-modifications/Ch6_Ex36_AddSub_Overflow/) | **PASS** |
| `Ch6_Ex39_40_43_Multiplier_Latency` | [`src/part-d-expert-modifications/Ch6_Ex39_40_43_Multiplier_Latency/`](src/part-d-expert-modifications/Ch6_Ex39_40_43_Multiplier_Latency/) | **PASS** |
| `Ch7_Ex46_47_48_RAM_Modes_Compare` | [`src/part-d-expert-modifications/Ch7_Ex46_47_48_RAM_Modes_Compare/`](src/part-d-expert-modifications/Ch7_Ex46_47_48_RAM_Modes_Compare/) | **PASS** |
| `Ch7_Ex58_Student_ID_ROM` | [`src/part-d-expert-modifications/Ch7_Ex58_Student_ID_ROM/`](src/part-d-expert-modifications/Ch7_Ex58_Student_ID_ROM/) | **PASS** |
| `Ch8_Ex60_Gray_And_OneHot_FSM` | [`src/part-d-expert-modifications/Ch8_Ex60_Gray_And_OneHot_FSM/`](src/part-d-expert-modifications/Ch8_Ex60_Gray_And_OneHot_FSM/) | **PASS** |
| `Ch8_Ex61_Mealy_Extension` | [`src/part-d-expert-modifications/Ch8_Ex61_Mealy_Extension/`](src/part-d-expert-modifications/Ch8_Ex61_Mealy_Extension/) | **PASS** |

## How to Re-Run Any Simulation
```bash
cd src/part-b-simulations/ex01_dff_pos
iverilog -g2012 -o sim.vvp design.sv testbench.sv
vvp -N sim.vvp
```
