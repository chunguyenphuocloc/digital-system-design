// =============================================================================
//  DE2 Top-Level — Example 06: 1-bit level-sensitive D latch
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex06 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire d = SW[0];
  wire g = SW[1];
  wire q;
  latch_1bit_behav dut (.g(g), .d(d), .q(q));
  assign LEDR = {17'b0, q};
  assign LEDG = {8'b0, g};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({31'b0, q}), .on(8'b0000_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
