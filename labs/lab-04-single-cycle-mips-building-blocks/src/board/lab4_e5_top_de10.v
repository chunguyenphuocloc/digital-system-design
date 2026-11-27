`timescale 1ns/1ps
// lab4_e5_top_de10: Experiment 5 - Instruction Fetch on DE10-Standard
//   KEY[0] = step pulse (when SW[0] = 0)
//   SW[0] = 1: auto run (1 step per second); SW[0] = 0: manual step
//   SW[9] = 1: HEX3-0 shows instr[31:16]; SW[9] = 0: instr[15:0]
//   KEY[1] = reset (PC = 0, active low)
//   HEX5-4 = PC[7:0] byte address
//   HEX3-0 = fetched instruction word half
//   LEDR[7:0] = PC[7:0]   LEDR[8] = step blink   LEDR[9] = SW[9]
module lab4_e5_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        step, tick, en;
  wire [31:0] pc, instr;
  reg         blink = 1'b0;

  key_pulse kp (
      .clk(CLOCK_50),
      .rst_n(KEY[1]),
      .key_n(KEY[0]),
      .pulse(step),
      .pressed()
  );

  tick_gen #(50_000_000) tg (
      .clk(CLOCK_50),
      .rst_n(KEY[1]),
      .tick(tick)
  );

  assign en = SW[0] ? tick : step;

  fetch #(.FILE("lab4_prog.dat")) fu (
      .clk(CLOCK_50),
      .reset(~KEY[1]),
      .en(en),
      .pc(pc),
      .instr(instr)
  );

  always @(posedge CLOCK_50) begin
    if (en) blink <= ~blink;
  end

  wire [15:0] show = SW[9] ? instr[31:16] : instr[15:0];

  assign LEDR = {SW[9], blink, pc[7:0]};

  hex7seg h5 (.hex(pc[7:4]),     .seg(HEX5)); // PC byte address high
  hex7seg h4 (.hex(pc[3:0]),     .seg(HEX4)); // PC byte address low
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
