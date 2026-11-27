`timescale 1ns/1ps
// ============================================================================
//  lab5_e5_top_de10: Experiment 5 - The Processor on DE10-Standard (fib.dat & memfile.dat)
//  - KEY[0]  : STEP one instruction (when SW[9] = 0)
//  - KEY[1]  : RESET (PC = 0, count = 0)
//  - SW[9]   : RUN (1 = auto-run at 50 Hz; freezes count when halted at j end)
//  - SW[8]   : Program Select (0 = fib.dat [default], 1 = memfile.dat)
//  - SW[7:5] : Display Mode:
//              000: Data Memory Word SW[4:0] (HEX5-4 = word index, HEX3-0 = mem[word])
//                   -> Word 10 (01010) = 0A 0037 (55); Word 15 (01111) = 0F 0262 (610)
//              001: Register R[SW[4:0]] (HEX5-4 = reg index, HEX3-0 = R[reg])
//                   -> $s0 = R[16] (10000) = 10 03DB (987)
//              010: Instruction Count (HEX5-4 = PC[7:0], HEX3-0 = count = 0077 = 119)
//              011: Current Instruction (HEX5-4 = PC[7:0], HEX3-0 = instr[15:0])
//  - LEDR[9] : Halted indicator (lights when processor reaches end: j end)
//  - LEDR[8:0]: {pcsrc, zero, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite}
// ============================================================================
module lab5_e5_top_de10 (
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

  wire [31:0] pc, instr, instr_fib, instr_mem, dataadr, writedata, readdata, regval, memval;
  wire        memwrite;
  wire [8:0]  ctrl;
  wire [2:0]  alucontrol;

  wire halted = (instr[31:26] == 6'b000010) && ({pc[31:28], instr[25:0], 2'b00} == pc);

  wire step, tick_fast;
  key_pulse kp0 (.clk(clk), .rst_n(1'b1), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(.N(1_000_000)) tf (.clk(clk), .rst_n(~reset), .tick(tick_fast));
  wire en = ~reset & (SW[9] ? (tick_fast & ~halted) : step);

  imem #(.FILE("fib.dat"))     im0 (.a(pc[7:2]), .rd(instr_fib));
  imem #(.FILE("memfile.dat")) im1 (.a(pc[7:2]), .rd(instr_mem));
  assign instr = SW[8] ? instr_mem : instr_fib;

  mips cpu (
      .clk(clk), .reset(reset), .en(en),
      .pc(pc), .instr(instr), .memwrite(memwrite),
      .aluout(dataadr), .writedata(writedata), .readdata(readdata),
      .dbg_ra(SW[4:0]), .dbg_rd(regval),
      .dbg_ctrl(ctrl), .dbg_alucontrol(alucontrol)
  );

  dmem dm (
      .clk(clk), .we(memwrite & en),
      .a(dataadr), .wd(writedata), .rd(readdata),
      .a2({1'b0, SW[4:0]}), .rd2(memval)
  );

  reg [15:0] count;
  always @(posedge clk) begin
    if (reset) count <= 16'd0;
    else if (en) count <= count + 16'd1;
  end

  reg [7:0]  left_byte;
  reg [15:0] right_word;
  always @(*) begin
    case (SW[7:5])
      3'b000: begin left_byte = {3'b0, SW[4:0]}; right_word = memval[15:0]; end
      3'b001: begin left_byte = {3'b0, SW[4:0]}; right_word = regval[15:0]; end
      3'b010: begin left_byte = pc[7:0];         right_word = count;        end
      default:begin left_byte = pc[7:0];         right_word = instr[15:0];  end
    endcase
  end

  assign LEDR = {halted, ctrl};

  hex7seg h5 (.hex(left_byte[7:4]),    .seg(HEX5));
  hex7seg h4 (.hex(left_byte[3:0]),    .seg(HEX4));
  hex7seg h3 (.hex(right_word[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(right_word[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(right_word[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(right_word[3:0]),   .seg(HEX0));
endmodule
