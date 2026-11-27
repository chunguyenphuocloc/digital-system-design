`timescale 1ns/1ps
// lab4_e8_top_de10: Experiment 8 - ALU on DE10-Standard
//   SW[9:7] = alucontrol[2:0] (010: ADD, 110: SUB, 000: AND, 001: OR, 111: SLT)
//   SW[6:4] = operand a (3-bit signed, sign extended to 32 bits)
//   SW[3:0] = operand b (4-bit signed, sign extended to 32 bits)
//   HEX5 = operand a (digit)   HEX4 = operand b (digit)
//   HEX3-0 = alu result[15:0]
//   LEDR[9:7] = alucontrol     LEDR[0] = zero flag   LEDR[1] = negative (result[31])
module lab4_e8_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire [31:0] a = {{29{SW[6]}}, SW[6:4]};
  wire [31:0] b = {{28{SW[3]}}, SW[3:0]};
  wire [31:0] result;
  wire        zero;

  alu alu (
      .a(a),
      .b(b),
      .alucontrol(SW[9:7]),
      .result(result),
      .zero(zero)
  );

  assign LEDR = {SW[9:7], 5'b0, result[31], zero};

  hex7seg h5 (.hex({1'b0, SW[6:4]}), .seg(HEX5)); // Operand a
  hex7seg h4 (.hex(SW[3:0]),         .seg(HEX4)); // Operand b
  hex7seg h3 (.hex(result[15:12]),   .seg(HEX3));
  hex7seg h2 (.hex(result[11:8]),    .seg(HEX2));
  hex7seg h1 (.hex(result[7:4]),     .seg(HEX1));
  hex7seg h0 (.hex(result[3:0]),     .seg(HEX0));
endmodule
