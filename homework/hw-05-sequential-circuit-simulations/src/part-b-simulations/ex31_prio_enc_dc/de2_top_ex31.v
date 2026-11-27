// =============================================================================
//  DE2 Top-Level — Example 31: 8-to-3 priority encoder (casez don't-care)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex31 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [7:0] sel = SW[7:0];
  wire [2:0] c_g, c_d, c_b;
  prio_enc_dc_gate     u_g (.sel(sel), .code(c_g));
  prio_enc_dc_dataflow u_d (.sel(sel), .code(c_d));
  prio_enc_dc_behav    u_b (.sel(sel), .code(c_b));
  wire agree = (c_g == c_d) && (c_d == c_b);
  assign LEDR = {15'b0, c_b};
  assign LEDG = {1'b0, agree, 7'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({29'b0, c_b}), .on(8'b0000_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
