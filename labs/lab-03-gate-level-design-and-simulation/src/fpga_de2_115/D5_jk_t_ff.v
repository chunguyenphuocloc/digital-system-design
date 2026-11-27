// D5 - JK flip-flop and T flip-flop built from dff_gl (D4) plus gates
`timescale 1ns/1ps
//      JK: Q+ = J Q' + K' Q (book Equation 2.17)     T: Q+ = T ^ Q
module jkff_gl (input j, k, clk, clrn, output q, qn);
  wire kn, t1, t2, d;
  not g1 (kn, k);
  and g2 (t1, j, qn);
  and g3 (t2, kn, q);
  or  g4 (d, t1, t2);
  dff_gl dff (.d(d), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q), .qn(qn));
endmodule

module tff_gl (input t, clk, clrn, output q, qn);
  wire d;
  xor g1 (d, t, q);
  dff_gl dff (.d(d), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q), .qn(qn));
endmodule
