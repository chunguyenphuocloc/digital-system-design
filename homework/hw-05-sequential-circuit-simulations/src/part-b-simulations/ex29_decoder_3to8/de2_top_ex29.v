// =============================================================================
//  DE2 Top-Level — Example 29: 3-to-8 active-LOW decoder
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex29 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [2:0] s = SW[2:0];
  wire [7:0] r_g, r_d, r_b;
  decoder_3to8_gate     u_g (.s(s), .res(r_g));
  decoder_3to8_dataflow u_d (.s(s), .res(r_d));
  decoder_3to8_behav    u_b (.s(s), .res(r_b));
  wire agree = (r_g == r_d) && (r_d == r_b);
  assign LEDR = {2'b0, ~r_b, r_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({13'b0, s, 8'b0, r_b}), .on(8'b0001_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
