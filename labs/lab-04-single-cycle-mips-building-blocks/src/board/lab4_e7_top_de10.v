`timescale 1ns/1ps
// lab4_e7_top_de10: Experiment 7 - Register File on DE10-Standard
//   SW[4:0] = Register address ra1 / wa3 (0 to 31, selects $0 to $31)
//   SW[8:5] = 4-bit write data value (extended to 32 bits)
//   KEY[0] = write pulse: R[SW[4:0]] <= {28'b0, SW[8:5]}
//   KEY[2] = preset pulse: R[SW[4:0]] <= 32'h000000A5
//   HEX5-4 = Register address SW[4:0]
//   HEX3-0 = Read data rd1[15:0] (from register SW[4:0])
//   LEDR[4:0] = SW[4:0]   LEDR[8:5] = SW[8:5]   LEDR[9] = ~KEY[0]
module lab4_e7_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        wr, preset;
  wire [31:0] rd1, rd2;

  key_pulse kp0 (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(wr),     .pressed());
  key_pulse kp2 (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(preset), .pressed());

  wire [31:0] write_data = preset ? 32'h000000A5 : {28'b0, SW[8:5]};

  regfile rf (
      .clk(CLOCK_50),
      .we3(wr | preset),
      .ra1(SW[4:0]),
      .ra2(5'd0),
      .wa3(SW[4:0]),
      .wd3(write_data),
      .rd1(rd1),
      .rd2(rd2),
      .ra3(5'd0),
      .rd3()
  );

  assign LEDR = {~KEY[0], SW[8:5], SW[4:0]};

  hex7seg h5 (.hex({3'b000, SW[4]}), .seg(HEX5)); // Reg address high
  hex7seg h4 (.hex(SW[3:0]),         .seg(HEX4)); // Reg address low
  hex7seg h3 (.hex(rd1[15:12]),      .seg(HEX3));
  hex7seg h2 (.hex(rd1[11:8]),       .seg(HEX2));
  hex7seg h1 (.hex(rd1[7:4]),        .seg(HEX1));
  hex7seg h0 (.hex(rd1[3:0]),        .seg(HEX0));
endmodule
