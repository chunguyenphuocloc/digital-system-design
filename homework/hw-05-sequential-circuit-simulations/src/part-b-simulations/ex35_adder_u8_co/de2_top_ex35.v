// =============================================================================
//  DE2 Top-Level — Example 35: 8-bit unsigned adder with carry-out
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex35 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] a = SW[7:0], b = SW[15:8];
  wire [7:0] s_g, s_d, s_b;
  wire c_g, c_d, c_b;
  adder_u8_co_gate     u_g (.a(a), .b(b), .sum(s_g), .co(c_g));
  adder_u8_co_dataflow u_d (.a(a), .b(b), .sum(s_d), .co(c_d));
  adder_u8_co_behav    u_b (.a(a), .b(b), .sum(s_b), .co(c_b));
  wire agree = (s_g == s_d) && (s_d == s_b) && (c_g == c_d) && (c_d == c_b);
  assign LEDR = {9'b0, c_b, s_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({a, b, 3'b0, c_b, s_b}), .on(8'b1111_0111), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
