`timescale 1ns/1ps
// lab4_e6_top_de10: Experiment 6 - Sign extension, Shift left 2, Mux2 on DE10-Standard
//   SW[7:0] = 8-bit signed immediate (sign-extended to 32 bits)
//   SW[8] = mux select: 0 -> SignImm, 1 -> SignImm << 2
//   SW[9] = view upper 16 bits (1) or lower 16 bits (0)
//   HEX5-4 = SW[7:0] original immediate
//   HEX3-0 = multiplexer output y
//   LEDR[7:0] = SW[7:0]   LEDR[8] = SW[8] (mux sel)   LEDR[9] = y[31] (sign bit)
module lab4_e6_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire [31:0] signimm, signimmsh, y;

  signext se (
      .a({{8{SW[7]}}, SW[7:0]}),
      .y(signimm)
  );

  sl2 sh (
      .a(signimm),
      .y(signimmsh)
  );

  mux2 #(32) mux (
      .d0(signimm),
      .d1(signimmsh),
      .s(SW[8]),
      .y(y)
  );

  wire [15:0] show = SW[9] ? y[31:16] : y[15:0];

  assign LEDR = {y[31], SW[8], SW[7:0]};

  hex7seg h5 (.hex(SW[7:4]),     .seg(HEX5)); // SW high nibble
  hex7seg h4 (.hex(SW[3:0]),     .seg(HEX4)); // SW low nibble
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
