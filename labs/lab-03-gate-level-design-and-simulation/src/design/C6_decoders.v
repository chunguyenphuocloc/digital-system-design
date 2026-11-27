// C6 - Decoders with enable: 2:4, 3:8 (book Example 3.3, Table 2.7) and 4:16 built from two 3:8
`timescale 1ns/1ps
module dec2to4_gl (input [1:0] a, input en, output [3:0] y);
  wire a0n, a1n;
  not (a0n, a[0]);
  not (a1n, a[1]);
  and (y[0], en, a1n, a0n);
  and (y[1], en, a1n, a[0]);
  and (y[2], en, a[1], a0n);
  and (y[3], en, a[1], a[0]);
endmodule

module dec3to8_gl (input [2:0] a, input en, output [7:0] y);
  wire [2:0] an;
  not (an[0], a[0]);
  not (an[1], a[1]);
  not (an[2], a[2]);
  and (y[0], en, an[2], an[1], an[0]);
  and (y[1], en, an[2], an[1], a[0]);
  and (y[2], en, an[2], a[1],  an[0]);
  and (y[3], en, an[2], a[1],  a[0]);
  and (y[4], en, a[2],  an[1], an[0]);
  and (y[5], en, a[2],  an[1], a[0]);
  and (y[6], en, a[2],  a[1],  an[0]);
  and (y[7], en, a[2],  a[1],  a[0]);
endmodule

module dec4to16_gl (input [3:0] a, input en, output [15:0] y);
  wire a3n, en_lo, en_hi;
  not (a3n, a[3]);
  and (en_lo, en, a3n);
  and (en_hi, en, a[3]);
  dec3to8_gl dlo (.a(a[2:0]), .en(en_lo), .y(y[7:0]));
  dec3to8_gl dhi (.a(a[2:0]), .en(en_hi), .y(y[15:8]));
endmodule
