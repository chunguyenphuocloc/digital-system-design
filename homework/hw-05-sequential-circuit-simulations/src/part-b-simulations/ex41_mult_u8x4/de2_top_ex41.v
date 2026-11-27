// =============================================================================
//  DE2 Top-Level — Example 41: Combinational unsigned 8x4 multiplier (template alias of Ex. 39)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex41 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] a = SW[7:0];
  wire [3:0] b = SW[11:8];
  wire [11:0] r_g, r_d, r_b;
  mult_u8x4_gate     u_g (.a(a), .b(b), .res(r_g));
  mult_u8x4_dataflow u_d (.a(a), .b(b), .res(r_d));
  mult_u8x4_behav    u_b (.a(a), .b(b), .res(r_b));
  wire agree = (r_g == r_d) && (r_d == r_b);
  assign LEDR = {6'b0, r_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({a, 4'b0, b, 4'b0, r_b}), .on(8'b1101_0111), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
