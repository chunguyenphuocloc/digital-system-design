`timescale 1ns/1ps
// lab4_e3_top_de10: Experiment 3 - PC = PC + 4 on DE10-Standard
//   KEY[0] = one step (when SW[0] = 0)
//   SW[0] = 1: auto run (1 step per second); SW[0] = 0: manual step via KEY[0]
//   KEY[1] = reset (PC = 0, active low)
//   HEX5-3 = PC[11:0]   HEX2-0 = PCplus4[11:0]
//   LEDR[7:0] = PC[7:0] LEDR[8] = toggle LEDR[9] = auto-run indicator
module lab4_e3_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        step, tick, en;
  wire [31:0] pc, pcplus4;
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

  pc_inc pcu (
      .clk(CLOCK_50),
      .reset(~KEY[1]),
      .en(en),
      .pc(pc),
      .pcplus4(pcplus4)
  );

  always @(posedge CLOCK_50) begin
    if (en) blink <= ~blink;
  end

  assign LEDR = {SW[0], blink, pc[7:0]};

  // Left 3 digits: current PC[11:0]
  hex7seg h5 (.hex(pc[11:8]), .seg(HEX5));
  hex7seg h4 (.hex(pc[7:4]),  .seg(HEX4));
  hex7seg h3 (.hex(pc[3:0]),  .seg(HEX3));

  // Right 3 digits: next PCplus4[11:0]
  hex7seg h2 (.hex(pcplus4[11:8]), .seg(HEX2));
  hex7seg h1 (.hex(pcplus4[7:4]),  .seg(HEX1));
  hex7seg h0 (.hex(pcplus4[3:0]),  .seg(HEX0));
endmodule
