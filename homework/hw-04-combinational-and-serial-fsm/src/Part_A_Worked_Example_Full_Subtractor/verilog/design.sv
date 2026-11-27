// Student: Chu Nguyen Phuoc Loc
`timescale 1ns/1ps
// W0 - 1-bit full subtractor:  A - B - Bin  ->  Diff, Bout
//   Diff = A ^ B ^ Bin
//   Bout = A'B + (A ^ B)' Bin
 
// ---- structural: gate primitives (two half subtractors + OR) ----
module full_sub_str (input wire a, b, bin, output wire diff, bout);
  wire d1, na, nd1, b1, b2;
  xor g1 (d1, a, b);          // half subtractor 1: difference
  not g2 (na, a);
  and g3 (b1, na, b);         // half subtractor 1: borrow
  xor g4 (diff, d1, bin);     // half subtractor 2: difference
  not g5 (nd1, d1);
  and g6 (b2, nd1, bin);      // half subtractor 2: borrow
  or  g7 (bout, b1, b2);      // either stage borrows
endmodule
 
// ---- dataflow: continuous assignments ----
module full_sub_df (input wire a, b, bin, output wire diff, bout);
  assign diff = a ^ b ^ bin;
  assign bout = (~a & b) | (~(a ^ b) & bin);
endmodule
 
// ---- behavioral: always block with a case on the inputs ----
module full_sub_beh (input wire a, b, bin, output reg diff, bout);
  always @(*) begin
    case ({a, b, bin})
      3'b000: {bout, diff} = 2'b00;
      3'b001: {bout, diff} = 2'b11;
      3'b010: {bout, diff} = 2'b11;
      3'b011: {bout, diff} = 2'b10;
      3'b100: {bout, diff} = 2'b01;
      3'b101: {bout, diff} = 2'b00;
      3'b110: {bout, diff} = 2'b00;
      default: {bout, diff} = 2'b11;     // 3'b111
    endcase
  end
endmodule
