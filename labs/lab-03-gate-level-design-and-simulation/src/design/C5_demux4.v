// C5 - 1:4 demultiplexer: the input d is routed to output y[s]; the other outputs are 0
`timescale 1ns/1ps
module demux4_gl (input d, input [1:0] s, output [3:0] y);
  wire s0n, s1n;
  not (s0n, s[0]);
  not (s1n, s[1]);
  and (y[0], d, s1n, s0n);
  and (y[1], d, s1n, s[0]);
  and (y[2], d, s[1], s0n);
  and (y[3], d, s[1], s[0]);
endmodule
