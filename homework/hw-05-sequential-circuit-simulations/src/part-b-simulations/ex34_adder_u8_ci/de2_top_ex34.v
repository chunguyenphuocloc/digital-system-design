// =============================================================================
//  DE2 Top-Level — Example 34: 8-bit unsigned adder with carry-in
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex34 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] a = SW[7:0], b = SW[15:8];
  wire ci = SW[16];
  wire [7:0] s_g, s_d, s_b;
  adder_u8_ci_gate     u_g (.a(a), .b(b), .ci(ci), .sum(s_g));
  adder_u8_ci_dataflow u_d (.a(a), .b(b), .ci(ci), .sum(s_d));
  adder_u8_ci_behav    u_b (.a(a), .b(b), .ci(ci), .sum(s_b));
  wire agree = (s_g == s_d) && (s_d == s_b);
  assign LEDR = {10'b0, s_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({a, b, 8'b0, s_b}), .on(8'b1111_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
