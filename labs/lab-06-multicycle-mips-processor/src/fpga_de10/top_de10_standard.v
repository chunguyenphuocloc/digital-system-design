// top_de10_standard: Terasic DE10-Standard (Cyclone V 5CSXFC6D6F31C6) top level for Lab Exercise 11
//   KEY[0] = reset, KEY[1] = step (active low), SW[9] = run, SW[8] = upper/lower 16 bits,
//   SW[7:5] = sel, SW[4:0] = addr; HEX3..HEX0 = selected 16-bit half, HEX4 = FSM state, HEX5 = off
//   LEDR[3:0] = state, LEDR[7] = cpu_clk, LEDR[8] = memwrite, LEDR[9] = done
//   Student: Chu Nguyen Phuoc Loc
module top_de10_standard (input        CLOCK_50,
                          input  [1:0] KEY,
                          input  [9:0] SW,
                          output [9:0] LEDR,
                          output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire [31:0] value;
  wire [15:0] half;
  wire [3:0]  state;
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9],
                                        SW[7:5], SW[4:0],
                                        value, state, mw, done, cclk);
  assign half = SW[8] ? value[31:16] : value[15:0];
  hex7seg h0 (half[3:0],   HEX0);
  hex7seg h1 (half[7:4],   HEX1);
  hex7seg h2 (half[11:8],  HEX2);
  hex7seg h3 (half[15:12], HEX3);
  hex7seg h4 (state,       HEX4);
  assign HEX5 = 7'h7F;
  assign LEDR = {done, mw, cclk, 3'b0, state};
endmodule
