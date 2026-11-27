// =============================================================================
//  DE2 Top-Level — Example 45: Resource sharing: MUX + single 8-bit adder
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex45 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] a = {4'b0, SW[3:0]};
  wire [7:0] b = {4'b0, SW[7:4]};
  wire [7:0] c = {4'b0, SW[11:8]};
  wire oper = SW[16];
  wire [7:0] r_g, r_d, r_b;
  res_sharing_gate     u_g (.a(a), .b(b), .c(c), .oper(oper), .res(r_g));
  res_sharing_dataflow u_d (.a(a), .b(b), .c(c), .oper(oper), .res(r_d));
  res_sharing_behav    u_b (.a(a), .b(b), .c(c), .oper(oper), .res(r_b));
  wire agree = (r_g == r_d) && (r_d == r_b);
  assign LEDR = {10'b0, r_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({4'b0, SW[3:0], 4'b0, SW[7:4], 4'b0, SW[11:8], r_b}), .on(8'b0101_0111), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
