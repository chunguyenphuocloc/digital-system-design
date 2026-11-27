// E10 - 3-bit Gray-code counter: 000 001 011 010 110 111 101 100 000 ... (one bit changes per clock)
`timescale 1ns/1ps
//       D2 = q1 q0' + q2 q0      D1 = q2' q0 + q1 q0'      D0 = q2 q1 + q2' q1' = (q2 ^ q1)'
//       uses dff_gl (D4)
module gray_cnt3_gl (input clk, clrn, output [2:0] q);
  wire [2:0] qn, d;
  wire a1, a2, b1, b2;

  // D2 = q1 q0' + q2 q0
  and (a1, q[1], qn[0]);
  and (a2, q[2], q[0]);
  or  (d[2], a1, a2);

  // D1 = q2' q0 + q1 q0'
  and (b1, qn[2], q[0]);
  and (b2, q[1], qn[0]);
  or  (d[1], b1, b2);

  // D0 = (q2 ^ q1)'
  xnor (d[0], q[2], q[1]);

  dff_gl ff0 (.d(d[0]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
  dff_gl ff1 (.d(d[1]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl ff2 (.d(d[2]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
endmodule
