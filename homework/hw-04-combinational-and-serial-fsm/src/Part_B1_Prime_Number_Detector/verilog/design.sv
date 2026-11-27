`timescale 1ns/1ps
// DSD Homework 4 - B1: 4-bit prime-number detector
// Student: Chu Nguyen Phuoc Loc
// p = n3'n2'n1 + n3'n1n0 + n2'n1n0 + n2n1'n0   (primes 2,3,5,7,11,13) - equation of Figure 4

// ---------------- Structural: gate primitives only ----------------
module prime4_str (input wire [3:0] n, output wire p);
  wire n3_n, n2_n, n1_n;
  wire t1, t2, t3, t4;
  not g_n3 (n3_n, n[3]);
  not g_n2 (n2_n, n[2]);
  not g_n1 (n1_n, n[1]);
  and g_t1 (t1, n3_n, n2_n, n[1]);      // n3' n2' n1   -> 2, 3
  and g_t2 (t2, n3_n, n[1], n[0]);      // n3' n1  n0   -> 3, 7
  and g_t3 (t3, n2_n, n[1], n[0]);      // n2' n1  n0   -> 3, 11
  and g_t4 (t4, n[2], n1_n, n[0]);      // n2  n1' n0   -> 5, 13
  or  g_p  (p, t1, t2, t3, t4);
endmodule

// ---------------- Dataflow: assign ----------------
module prime4_df (input wire [3:0] n, output wire p);
  assign p = (~n[3] & ~n[2] &  n[1])
           | (~n[3] &  n[1] &  n[0])
           | (~n[2] &  n[1] &  n[0])
           | ( n[2] & ~n[1] &  n[0]);
endmodule

// ---------------- Behavioral: case with a list of values ----------------
module prime4_beh (input wire [3:0] n, output reg p);
  always @(*) begin
    case (n)
      4'd2, 4'd3, 4'd5, 4'd7, 4'd11, 4'd13: p = 1'b1;
      default:                              p = 1'b0;
    endcase
  end
endmodule
