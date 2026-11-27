`timescale 1ns/1ps
// DSD Homework 4 - B4: one-digit BCD adder (hierarchy)
// Student: Chu Nguyen Phuoc Loc
// z = a + b + cin ; c = k + z3 z2 + z3 z1 ; s = z + 0110 when c ; cout = c

// ---------------- 1-bit full adder from gates ----------------
module fa_gate (input wire a, b, ci, output wire s, co);
  wire p, g, pc;
  xor g_p  (p, a, b);
  xor g_s  (s, p, ci);
  and g_g  (g, a, b);
  and g_pc (pc, p, ci);
  or  g_co (co, g, pc);
endmodule

// ---------------- 4-bit ripple-carry adder: four fa_gate ----------------
module rca4 (input wire [3:0] a, b, input wire ci, output wire [3:0] s, output wire co);
  wire c1, c2, c3;
  fa_gate f0 (a[0], b[0], ci, s[0], c1);
  fa_gate f1 (a[1], b[1], c1, s[1], c2);
  fa_gate f2 (a[2], b[2], c2, s[2], c3);
  fa_gate f3 (a[3], b[3], c3, s[3], co);
endmodule

// ---------------- Structural BCD adder (Figure 7) ----------------
module bcdadd_str (input wire [3:0] a, b, input wire cin,
                   output wire [3:0] s, output wire cout);
  wire [3:0] z;
  wire k, t1, t2, c, unused;
  rca4 add1 (a, b, cin, z, k);                       // binary sum z, carry k
  and  g_t1 (t1, z[3], z[2]);
  and  g_t2 (t2, z[3], z[1]);
  or   g_c  (c, k, t1, t2);                          // correction condition
  rca4 add2 (z, {1'b0, c, c, 1'b0}, 1'b0, s, unused); // z + 0110 when c = 1
  buf  g_co (cout, c);
endmodule

// ---------------- Dataflow ----------------
module bcdadd_df (input wire [3:0] a, b, input wire cin,
                  output wire [3:0] s, output wire cout);
  wire [4:0] z;
  wire c;
  assign z    = {1'b0, a} + {1'b0, b} + cin;
  assign c    = z[4] | (z[3] & z[2]) | (z[3] & z[1]);
  assign s    = z[3:0] + (c ? 4'd6 : 4'd0);
  assign cout = c;
endmodule

// ---------------- Behavioral ----------------
module bcdadd_beh (input wire [3:0] a, b, input wire cin,
                   output reg [3:0] s, output reg cout);
  reg [4:0] z;
  always @(*) begin
    z = {1'b0, a} + {1'b0, b} + cin;
    if (z > 5'd9) begin
      s    = z[3:0] + 4'd6;
      cout = 1'b1;
    end else begin
      s    = z[3:0];
      cout = 1'b0;
    end
  end
endmodule
