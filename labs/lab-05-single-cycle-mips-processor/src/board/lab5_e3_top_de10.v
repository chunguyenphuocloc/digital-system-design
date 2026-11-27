`timescale 1ns/1ps
// ============================================================================
//  lab5_e3_top_de10: Experiment 3 - The Datapath Step-by-Step
//  on Terasic DE10-Standard (Cyclone V SoC 5CSXFC6D6F31C6)
//  - KEY[0]  : STEP (execute 1 instruction when SW[9] = 0)
//  - KEY[1]  : RESET (PC = 0)
//  - SW[9]   : RUN (1 = auto-run at 50 Hz; 0 = single-step via KEY[0])
//  - SW[7:6] : Program Select (taken at reset or dynamically):
//              00: Step D prog_d_branch.dat (loop 1+..+10 = 55 = 0x0037 in mem[0])
//              01: Step C prog_c_mem.dat    (lw/sw test -> mem[108] = 132 = 0x0084)
//              10: Step B prog_b_alu.dat    (R-type/addi -> $s2 = R[18] = 87 = 0x0057)
//  - HEX5..4 : Current PC[7:0] byte address
//  - HEX3..0 : Target verification result (mem[0]=0037, mem[108]=0084, or $s2=0057)
//  - LEDR[8:0]: {pcsrc, zero, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite}
//  - LEDR[9] : Halted / Program completed indicator
// ============================================================================
module lab5_e3_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire clk = CLOCK_50;

  reg [1:0] rsync;
  always @(posedge clk or negedge KEY[1])
    if (!KEY[1]) rsync <= 2'b11;
    else         rsync <= {rsync[0], 1'b0};
  wire reset = rsync[1];

  wire step, tick_fast;
  key_pulse kp0 (.clk(clk), .rst_n(1'b1), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(.N(1_000_000)) tf (.clk(clk), .rst_n(~reset), .tick(tick_fast));
  wire en = ~reset & (SW[9] ? tick_fast : step);

  wire [31:0] pc, instr_b, instr_c, instr_d, dataadr, writedata, readdata, regval, memval;
  wire        memwrite;
  wire [8:0]  ctrl;
  wire [2:0]  alucontrol;

  imem #(.FILE("prog_d_branch.dat")) im_d (.a(pc[7:2]), .rd(instr_d));
  imem #(.FILE("prog_c_mem.dat"))    im_c (.a(pc[7:2]), .rd(instr_c));
  imem #(.FILE("prog_b_alu.dat"))    im_b (.a(pc[7:2]), .rd(instr_b));

  wire [31:0] instr = (SW[7:6] == 2'b01) ? instr_c :
                      (SW[7:6] == 2'b10) ? instr_b : instr_d;

  wire [4:0] target_ra  = (SW[7:6] == 2'b10) ? 5'd18 : SW[4:0];
  wire [5:0] target_ma2 = (SW[7:6] == 2'b01) ? 6'd27 : 6'd0;

  mips cpu (
      .clk(clk), .reset(reset), .en(en),
      .pc(pc), .instr(instr), .memwrite(memwrite),
      .aluout(dataadr), .writedata(writedata), .readdata(readdata),
      .dbg_ra(target_ra), .dbg_rd(regval),
      .dbg_ctrl(ctrl), .dbg_alucontrol(alucontrol)
  );

  dmem dm (
      .clk(clk), .we(memwrite & en),
      .a(dataadr), .wd(writedata), .rd(readdata),
      .a2(target_ma2), .rd2(memval)
  );

  wire halted = (instr[31:26] == 6'b000010) && ({pc[31:28], instr[25:0], 2'b00} == pc);
  wire [15:0] res_show = (SW[7:6] == 2'b10) ? regval[15:0] : memval[15:0];

  assign LEDR = {halted, ctrl};

  hex7seg h5 (.hex(pc[7:4]),        .seg(HEX5));
  hex7seg h4 (.hex(pc[3:0]),        .seg(HEX4));
  hex7seg h3 (.hex(res_show[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(res_show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(res_show[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(res_show[3:0]),   .seg(HEX0));
endmodule
