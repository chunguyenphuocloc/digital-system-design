// E5 - 4-bit synchronous counter with enable and terminal count tc = 1 when q = 1111 & en
`timescale 1ns/1ps
//      T0 = en, T1 = en q0, T2 = T1 q1, T3 = T2 q2 ; uses tff_gl (D5)
module sync_cnt4_gl (input en, clk, clrn, output [3:0] q, output tc);
  wire [3:0] qn;
  wire t1, t2, t3;
  tff_gl ff0 (.t(en), .clk(clk), .clrn(clrn), .q(q[0]), .qn(qn[0]));
  and g1 (t1, en, q[0]);
  tff_gl ff1 (.t(t1), .clk(clk), .clrn(clrn), .q(q[1]), .qn(qn[1]));
  and g2 (t2, t1, q[1]);
  tff_gl ff2 (.t(t2), .clk(clk), .clrn(clrn), .q(q[2]), .qn(qn[2]));
  and g3 (t3, t2, q[2]);
  tff_gl ff3 (.t(t3), .clk(clk), .clrn(clrn), .q(q[3]), .qn(qn[3]));
  and g_tc (tc, t3, q[3]);
endmodule
