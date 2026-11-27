// B8 - 4-bit magnitude comparator (extension of book Example 3.4, Equation 3.2)
`timescale 1ns/1ps
//      e_i = (a_i ^ b_i)'  (bit i equal)
//      lt = a3'b3 + e3 a2'b2 + e3 e2 a1'b1 + e3 e2 e1 a0'b0
//      eq = e3 e2 e1 e0
//      gt = a3 b3' + e3 a2 b2' + e3 e2 a1 b1' + e3 e2 e1 a0 b0'
module cmp4_gl (input [3:0] a, b, output lt, eq, gt);
  wire [3:0] e, an, bn;
  wire l3, l2, l1, l0, g3, g2, g1, g0;

  xnor (e[0], a[0], b[0]);
  xnor (e[1], a[1], b[1]);
  xnor (e[2], a[2], b[2]);
  xnor (e[3], a[3], b[3]);

  not (an[0], a[0]); not (an[1], a[1]); not (an[2], a[2]); not (an[3], a[3]);
  not (bn[0], b[0]); not (bn[1], b[1]); not (bn[2], b[2]); not (bn[3], b[3]);

  and (l3, an[3], b[3]);
  and (l2, e[3], an[2], b[2]);
  and (l1, e[3], e[2], an[1], b[1]);
  and (l0, e[3], e[2], e[1], an[0], b[0]);
  or  (lt, l3, l2, l1, l0);

  and (eq, e[3], e[2], e[1], e[0]);

  and (g3, a[3], bn[3]);
  and (g2, e[3], a[2], bn[2]);
  and (g1, e[3], e[2], a[1], bn[1]);
  and (g0, e[3], e[2], e[1], a[0], bn[0]);
  or  (gt, g3, g2, g1, g0);
endmodule
