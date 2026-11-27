// D2 - Gated (clocked) SR latch and gated D latch (level sensitive: transparent while en = 1)
`timescale 1ns/1ps
//      uses sr_latch_nand (D1)
module gated_sr_latch (input s, r, en, output q, qn);
  wire sn, rn;
  nand #1 g1 (sn, s, en);
  nand #1 g2 (rn, r, en);
  sr_latch_nand latch (.sn(sn), .rn(rn), .q(q), .qn(qn));
endmodule

module d_latch_gl (input d, en, output q, qn);
  wire dn;
  not g1 (dn, d);
  gated_sr_latch sr (.s(d), .r(dn), .en(en), .q(q), .qn(qn));
endmodule
