`timescale 1ns/1ps
// lab4_e2_top_de10: Experiment 2 - 32-bit Adder on DE10-Standard
//   a = SW[7:4] (4-bit signed, sign extended to 32 bits)
//   b = SW[3:0] (4-bit signed, sign extended to 32 bits)
//   SW[9] = 0: HEX3-0 = sum[15:0]; SW[9] = 1: HEX3-0 = sum[31:16]
//   HEX5 = a[3:0]   HEX4 = b[3:0]   HEX3-0 = sum y
//   LEDR[7:0] = SW[7:0]   LEDR[8] = zero   LEDR[9] = negative (y[31])
module lab4_e2_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire [31:0] a = {{28{SW[7]}}, SW[7:4]};
  wire [31:0] b = {{28{SW[3]}}, SW[3:0]};
  wire [31:0] y;

  adder add (.a(a), .b(b), .y(y));

  wire [15:0] sum_show = SW[9] ? y[31:16] : y[15:0];

  assign LEDR = {y[31], (y == 32'b0), SW[7:0]};

  hex7seg h5 (.hex(SW[7:4]),        .seg(HEX5)); // Operand a
  hex7seg h4 (.hex(SW[3:0]),        .seg(HEX4)); // Operand b
  hex7seg h3 (.hex(sum_show[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(sum_show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(sum_show[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(sum_show[3:0]),   .seg(HEX0));
endmodule
