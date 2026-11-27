`timescale 1ns/1ps
// ============================================================================
//  lab5_e4_top_de10: Experiment 4 - The Complete Processor (memfile.dat)
//  on Terasic DE10-Standard (Cyclone V SoC 5CSXFC6D6F31C6)
//  - KEY[0]  : STEP one instruction (when SW[9] = 0)
//  - KEY[1]  : RESET (PC = 0, PASS = 0)
//  - SW[9]   : RUN (1 = run memfile.dat automatically until PASS at PC = 0x44)
//  - SW[8]   : 0 = HEX5-4 shows 0x54 (addr 84) & HEX3-0 shows mem[84] (0007) on PASS;
//              1 = HEX5-4 shows PC[7:0] & HEX3-0 shows R[SW[4:0]][15:0]
//  - LEDR[0] : PASS LED (lights up when 7 is written to address 84 = 0x54)
//  - LEDR[9:1]: Control signals {pcsrc, zero, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite}
// ============================================================================
module lab5_e4_top_de10 (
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

  reg pass = 1'b0;
  wire step, tick_fast;
  key_pulse kp0 (.clk(clk), .rst_n(1'b1), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(.N(1_000_000)) tf (.clk(clk), .rst_n(~reset), .tick(tick_fast));

  // Stop auto-run once memfile writes 7 to address 84 (pass == 1)
  wire en = ~reset & (SW[9] ? (tick_fast & ~pass) : step);

  wire [31:0] pc, instr, dataadr, writedata, readdata, regval, mem84;
  wire        memwrite;
  wire [8:0]  ctrl;
  wire [2:0]  alucontrol;

  mips cpu (
      .clk(clk), .reset(reset), .en(en),
      .pc(pc), .instr(instr), .memwrite(memwrite),
      .aluout(dataadr), .writedata(writedata), .readdata(readdata),
      .dbg_ra(SW[4:0]), .dbg_rd(regval),
      .dbg_ctrl(ctrl), .dbg_alucontrol(alucontrol)
  );

  imem #(.FILE("memfile.dat")) im (.a(pc[7:2]), .rd(instr));

  dmem dm (
      .clk(clk), .we(memwrite & en),
      .a(dataadr), .wd(writedata), .rd(readdata),
      .a2(6'd21), .rd2(mem84) // Word 21 = byte address 84 (0x54)
  );

  always @(posedge clk) begin
    if (reset) pass <= 1'b0;
    else if (en && memwrite && dataadr == 32'd84 && writedata == 32'd7)
      pass <= 1'b1;
  end

  wire [7:0]  left_byte  = (!SW[8] && pass) ? 8'h54 : pc[7:0];
  wire [15:0] right_word = SW[8] ? regval[15:0] :
                           (pass ? mem84[15:0] : instr[15:0]);

  assign LEDR = {ctrl, pass};

  hex7seg h5 (.hex(left_byte[7:4]),    .seg(HEX5));
  hex7seg h4 (.hex(left_byte[3:0]),    .seg(HEX4));
  hex7seg h3 (.hex(right_word[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(right_word[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(right_word[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(right_word[3:0]),   .seg(HEX0));
endmodule
