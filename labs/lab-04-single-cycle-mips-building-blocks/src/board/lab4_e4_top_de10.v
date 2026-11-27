`timescale 1ns/1ps
// lab4_e4_top_de10: Experiment 4 - Instruction Memory on DE10-Standard
//   SW[5:0] = word number (0 to 63)
//   SW[9] = view upper 16 bits (1) or lower 16 bits (0)
//   HEX5-4 = word address SW[5:0]
//   HEX3-0 = instruction word half (16 bits)
//   LEDR[5:0] = SW[5:0]   LEDR[9] = SW[9]
module lab4_e4_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire [31:0] instr;

  imem #(.FILE("lab4_prog.dat")) im (
      .a(SW[5:0]),
      .rd(instr)
  );

  wire [15:0] show = SW[9] ? instr[31:16] : instr[15:0];

  assign LEDR = {SW[9], 3'b0, SW[5:0]};

  hex7seg h5 (.hex({2'b00, SW[5:4]}), .seg(HEX5)); // Address high digit
  hex7seg h4 (.hex(SW[3:0]),          .seg(HEX4)); // Address low digit
  hex7seg h3 (.hex(show[15:12]),      .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),       .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),        .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),        .seg(HEX0));
endmodule
