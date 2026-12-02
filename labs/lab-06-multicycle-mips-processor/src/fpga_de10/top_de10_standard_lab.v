// top_de10_standard_lab: Terasic DE10-Standard (Cyclone V 5CSXFC6D6F31C6) top level
//   for Lab Exercises 0-5 and 9 (board-independent lab_demos.v)
//   Student: Chu Nguyen Phuoc Loc
module top_de10_standard_lab #(parameter LAB = 0)
                              (input        CLOCK_50,
                               input  [1:0] KEY,
                               input  [9:0] SW,
                               output [9:0] LEDR,
                               output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire        btn_reset, btn_step;
  wire [15:0] hex;
  debounce #(19)   dbr  (CLOCK_50, ~KEY[0], btn_reset);
  debounce #(19)   dbs  (CLOCK_50, ~KEY[1], btn_step);
  lab_demos #(LAB) demo (CLOCK_50, btn_reset, btn_step, SW[9:0], LEDR[9:0], hex);
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'h7F;
  assign HEX5 = 7'h7F;
endmodule
