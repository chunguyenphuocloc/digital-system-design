`timescale 1ns/1ps
// DSD Homework 4 - B3: BCD to Excess-3 converter (inputs 10..15 are don't care)
// Student: Chu Nguyen Phuoc Loc
// x3 = b3 + b2b1 + b2b0 ; x2 = b2'b1 + b2'b0 + b2b1'b0' ; x1 = b1b0 + b1'b0' ; x0 = b0'

// ---------------- Structural ----------------
module bcd2xs3_str (input wire [3:0] b, output wire [3:0] x);
  wire b2_n, b1_n, b0_n;
  wire a21, a20, u1, u2, u3, v1, v2;
  not  g_b2 (b2_n, b[2]);
  not  g_b1 (b1_n, b[1]);
  not  g_b0 (b0_n, b[0]);
  // x3 = b3 + b2 b1 + b2 b0
  and  g_a21 (a21, b[2], b[1]);
  and  g_a20 (a20, b[2], b[0]);
  or   g_x3  (x[3], b[3], a21, a20);
  // x2 = b2' b1 + b2' b0 + b2 b1' b0'
  and  g_u1 (u1, b2_n, b[1]);
  and  g_u2 (u2, b2_n, b[0]);
  and  g_u3 (u3, b[2], b1_n, b0_n);
  or   g_x2 (x[2], u1, u2, u3);
  // x1 = b1 b0 + b1' b0' (two AND2 + OR2 as drawn in Figure 6)
  and  g_v1 (v1, b[1], b[0]);
  and  g_v2 (v2, b1_n, b0_n);
  or   g_x1 (x[1], v1, v2);
  // x0 = b0'
  buf  g_x0 (x[0], b0_n);
endmodule

// ---------------- Dataflow: minimised equations ----------------
module bcd2xs3_df (input wire [3:0] b, output wire [3:0] x);
  assign x[3] = b[3] | (b[2] & b[1]) | (b[2] & b[0]);
  assign x[2] = (~b[2] & b[1]) | (~b[2] & b[0]) | (b[2] & ~b[1] & ~b[0]);
  assign x[1] = (b[1] & b[0]) | (~b[1] & ~b[0]);
  assign x[0] = ~b[0];
endmodule

// ---------------- Behavioral: x = b + 3, don't care outside 0..9 ----------------
module bcd2xs3_beh (input wire [3:0] b, output reg [3:0] x);
  always @(*) begin
    if (b <= 4'd9)
      x = b + 4'd3;
    else
      x = 4'bxxxx;                      // don't care
  end
endmodule
