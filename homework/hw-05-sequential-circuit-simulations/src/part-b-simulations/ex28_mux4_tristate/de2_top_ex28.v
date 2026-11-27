// =============================================================================
//  DE2 Top-Level — Example 28: 4-to-1 multiplexer using 4 tri-state buffers
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex28 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire a = SW[0], b = SW[1], c = SW[2], d = SW[3];
  wire [1:0] s = SW[5:4];
  wire o_gate, o_df, o_bh;
  mux4_tristate_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux4_tristate_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux4_tristate_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));
  wire o_sel = (SW[17:16] == 2'b00) ? o_gate :
               (SW[17:16] == 2'b01) ? o_df   : o_bh;
  wire agree = (o_gate == o_df) && (o_df == o_bh);
  assign LEDR = {17'b0, o_sel};
  assign LEDG = {1'b0, agree, 4'b0, o_bh, o_df, o_gate};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({11'b0, 3'b0, SW[17:16], 14'b0, s}), .on(8'b0001_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
