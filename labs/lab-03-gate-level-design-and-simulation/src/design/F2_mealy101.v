// F2 - Mealy sequence detector for "101" (overlapping): only three states
`timescale 1ns/1ps
//      A = 00 (start), B = 01 (saw 1), C = 10 (saw 10); in C an input 1 gives z = 1 and goes to B
//      D1 = q0 x'      D0 = x      z = q1 x   (z depends on the INPUT: it appears one clock earlier than Moore)
//      uses dff_gl (D4)
module mealy101_gl (input x, clk, clrn, output z, output [1:0] q);
  wire xn, d1;
  wire [1:0] qn;

  not (xn, x);
  and (d1, q[0], xn);

  dff_gl ff0 (.d(x),  .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
  dff_gl ff1 (.d(d1), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));

  and (z, q[1], x);
endmodule
