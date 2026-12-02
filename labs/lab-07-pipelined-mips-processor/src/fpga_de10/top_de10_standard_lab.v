// top_de10_standard_lab: Lab 7 (Ex 1-4) on Terasic DE10-Standard (5CSXFC6D6F31C6)
//   Student: Chu Nguyen Phuoc Loc
module top_de10_standard_lab #(parameter LAB = 1)
                              (input        CLOCK_50,
                               input  [1:0] KEY,
                               input  [9:0] SW,
                               output [9:0] LEDR,
                               output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire        rst, step;
  wire [15:0] hex;
  debounce #(19)   d1   (CLOCK_50, ~KEY[0], rst);
  debounce #(19)   d2   (CLOCK_50, ~KEY[1], step);
  lab_demos #(LAB) demo (CLOCK_50, rst, step, SW, LEDR, hex);
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'b1111111;
  assign HEX5 = 7'b1111111;
endmodule
