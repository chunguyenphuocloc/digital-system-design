// C9 - BCD to 7-segment decoder for the DE2-115 HEX displays (segments are ACTIVE LOW: 0 = on)
`timescale 1ns/1ps
//      inputs A B C D (A = MSB), valid codes 0 - 9 (10 - 15 are don't-cares)
//      active-high minimized equations (book Example 3.10 derives segment a):
//      a = A + C + BD + B'D'        b = B' + C'D' + CD          c = B + C' + D
//      d = A + B'D' + B'C + CD' + BC'D                          e = B'D' + CD'
//      f = A + C'D' + BC' + BD'     g = A + B'C + BC' + CD'
//      hex[0] = segment a ... hex[6] = segment g ; hex[i] = NOT(segment)
module seg7_gl (input [3:0] bcd, output [6:0] hex);
  wire A, B, C, D;
  wire An, Bn, Cn, Dn;
  wire sa, sb, sc, sd, se, sf, sg;
  wire a1, a2, b1, b2, d1, d2, d3, d4, e1, e2, f1, f2, f3, g1, g2, g3;

  buf (A, bcd[3]); buf (B, bcd[2]); buf (C, bcd[1]); buf (D, bcd[0]);
  not (An, A); not (Bn, B); not (Cn, C); not (Dn, D);

  // a = A + C + BD + B'D'
  and (a1, B, D);
  and (a2, Bn, Dn);
  or  (sa, A, C, a1, a2);
  not (hex[0], sa);

  // b = B' + C'D' + CD
  and (b1, Cn, Dn);
  and (b2, C, D);
  or  (sb, Bn, b1, b2);
  not (hex[1], sb);

  // c = B + C' + D
  or  (sc, B, Cn, D);
  not (hex[2], sc);

  // d = A + B'D' + B'C + CD' + BC'D
  and (d1, Bn, Dn);
  and (d2, Bn, C);
  and (d3, C, Dn);
  and (d4, B, Cn, D);
  or  (sd, A, d1, d2, d3, d4);
  not (hex[3], sd);

  // e = B'D' + CD'
  and (e1, Bn, Dn);
  and (e2, C, Dn);
  or  (se, e1, e2);
  not (hex[4], se);

  // f = A + C'D' + BC' + BD'
  and (f1, Cn, Dn);
  and (f2, B, Cn);
  and (f3, B, Dn);
  or  (sf, A, f1, f2, f3);
  not (hex[5], sf);

  // g = A + B'C + BC' + CD'
  and (g1, Bn, C);
  and (g2, B, Cn);
  and (g3, C, Dn);
  or  (sg, A, g1, g2, g3);
  not (hex[6], sg);
endmodule
