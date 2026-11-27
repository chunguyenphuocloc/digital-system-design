// =============================================================================
//  DE2 Top-Level — Example 32: 8-bit logical left barrel shifter (0..3 bits)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex32 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] di  = SW[7:0];
  wire [1:0] sel = SW[9:8];
  wire [7:0] s_g, s_d, s_b;
  lshift_8bit_gate     u_g (.di(di), .sel(sel), .so(s_g));
  lshift_8bit_dataflow u_d (.di(di), .sel(sel), .so(s_d));
  lshift_8bit_behav    u_b (.di(di), .sel(sel), .so(s_b));
  wire agree = (s_g == s_d) && (s_d == s_b);
  assign LEDR = {10'b0, s_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({6'b0, sel, di, 8'b0, s_b}), .on(8'b0111_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
