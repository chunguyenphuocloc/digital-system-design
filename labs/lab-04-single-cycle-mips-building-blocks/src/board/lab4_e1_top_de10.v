`timescale 1ns/1ps
// lab4_e1_top_de10: Experiment 1 - PC register (flopenr) on DE10-Standard
//   SW[7:0] = value to load    SW[8] = shift 8 bits    SW[9] = view upper 16 bits
//   KEY[0] = load enable pulse KEY[1] = reset (active low)
//   HEX5-0 = register output   LEDR = SW
module lab4_e1_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        load, held;
  wire [31:0] q;
  wire [31:0] d_in = SW[8] ? {16'b0, SW[7:0], 8'b0} : {24'b0, SW[7:0]};

  key_pulse kp (
      .clk(CLOCK_50),
      .rst_n(1'b1),
      .key_n(KEY[0]),
      .pulse(load),
      .pressed(held)
  );

  flopenr #(32) pcreg (
      .clk(CLOCK_50),
      .reset(~KEY[1]),
      .en(load),
      .d(d_in),
      .q(q)
  );

  assign LEDR = SW;

  // View select: SW[9] == 0: lower 24 bits q[23:0]
  //              SW[9] == 1: upper 16 bits q[31:16] on HEX3-0, HEX5-4 = {q[31:24]}
  wire [23:0] show = SW[9] ? {q[31:24], q[31:16]} : q[23:0];

  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));
  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
