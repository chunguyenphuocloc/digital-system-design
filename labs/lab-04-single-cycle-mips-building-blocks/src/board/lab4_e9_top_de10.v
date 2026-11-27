`timescale 1ns/1ps
// lab4_e9_top_de10: Experiment 9 - Data Memory on DE10-Standard
//   SW[5:0] = word number (0 to 63, byte address = SW[5:0] * 4)
//   SW[7:6] = 2-bit write data (extended to 32 bits)
//   SW[8] = write enable toggle
//   KEY[0] = write pulse
//   HEX5-4 = word address SW[5:0]
//   HEX3-0 = read data rd[15:0]
//   LEDR[5:0] = SW[5:0]   LEDR[8] = write enable SW[8]   LEDR[9] = ~KEY[0]
module lab4_e9_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        wr;
  wire [31:0] rd;

  key_pulse kp (
      .clk(CLOCK_50),
      .rst_n(1'b1),
      .key_n(KEY[0]),
      .pulse(wr),
      .pressed()
  );

  dmem dm (
      .clk(CLOCK_50),
      .we(wr & SW[8]),
      .a({24'b0, SW[5:0], 2'b00}),
      .wd({30'b0, SW[7:6]}),
      .rd(rd),
      .a2(6'd0),
      .rd2()
  );

  assign LEDR = {~KEY[0], SW[8], SW[7:6], SW[5:0]};

  hex7seg h5 (.hex({2'b00, SW[5:4]}), .seg(HEX5)); // Address high digit
  hex7seg h4 (.hex(SW[3:0]),          .seg(HEX4)); // Address low digit
  hex7seg h3 (.hex(rd[15:12]),        .seg(HEX3));
  hex7seg h2 (.hex(rd[11:8]),         .seg(HEX2));
  hex7seg h1 (.hex(rd[7:4]),          .seg(HEX1));
  hex7seg h0 (.hex(rd[3:0]),          .seg(HEX0));
endmodule
