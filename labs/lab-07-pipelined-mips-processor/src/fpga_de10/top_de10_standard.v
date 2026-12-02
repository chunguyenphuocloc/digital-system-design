// top_de10_standard: Lab 7 Ex 13 (Pipelined MIPS CPU) on Terasic DE10-Standard (5CSXFC6D6F31C6)
//   KEY[0] = reset, KEY[1] = step (active low), SW[9] = run, SW[8] = upper/lower 16 bits,
//   SW[7:5] = sel, SW[4:0] = addr
//   HEX3..HEX0 = value, HEX4 = {ForwardAE, ForwardBE}, HEX5 = sel
//   LEDR[0] = StallD, LEDR[1] = FlushE, LEDR[2] = FlushD, LEDR[3] = ForwardAD|ForwardBD,
//   LEDR[7] = CPU clock, LEDR[8] = MemWrite, LEDR[9] = done
//   Student: Chu Nguyen Phuoc Loc
module top_de10_standard (input        CLOCK_50,
                          input  [1:0] KEY,
                          input  [9:0] SW,
                          output [9:0] LEDR,
                          output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire [31:0] value;
  wire [7:0]  hz;
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0],
                                        value, hz, mw, done, cclk);
  wire [15:0] half = SW[8] ? value[31:16] : value[15:0];
  hex7seg h0 (half[3:0],          HEX0);
  hex7seg h1 (half[7:4],          HEX1);
  hex7seg h2 (half[11:8],         HEX2);
  hex7seg h3 (half[15:12],        HEX3);
  hex7seg h4 ({hz[4:3], hz[6:5]}, HEX4);
  hex7seg h5 ({1'b0, SW[7:5]},    HEX5);
  assign LEDR = {done, mw, cclk, 3'b0, hz[7], hz[2:0]};
endmodule
