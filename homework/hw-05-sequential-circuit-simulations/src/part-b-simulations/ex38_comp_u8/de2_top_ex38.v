// =============================================================================
//  DE2 Top-Level — Example 38: 8-bit unsigned magnitude comparator (a >= b)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex38 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] a = SW[7:0], b = SW[15:8];
  wire c_g, c_d, c_b;
  comp_u8_gate     u_g (.a(a), .b(b), .cmp(c_g));
  comp_u8_dataflow u_d (.a(a), .b(b), .cmp(c_d));
  comp_u8_behav    u_b (.a(a), .b(b), .cmp(c_b));
  wire agree = (c_g == c_d) && (c_d == c_b);
  assign LEDR = {17'b0, c_b};
  assign LEDG = {1'b0, agree, 4'b0, c_b, c_d, c_g};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({a, b, 15'b0, c_b}), .on(8'b1111_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
