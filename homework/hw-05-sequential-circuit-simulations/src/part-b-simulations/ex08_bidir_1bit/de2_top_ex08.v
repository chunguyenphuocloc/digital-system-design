// =============================================================================
//  DE2 Top-Level — Example 08: 1-bit bidirectional buffer
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex08 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire i = SW[0], t = SW[1], io_ext = SW[2];
  wire o_g, o_d, o_b, io_g, io_d, io_b;
  bidir_1bit_gate     u_g (.i(i), .t(t), .io_ext(io_ext), .o(o_g), .io(io_g));
  bidir_1bit_dataflow u_d (.i(i), .t(t), .io_ext(io_ext), .o(o_d), .io(io_d));
  bidir_1bit_behav    u_b (.i(i), .t(t), .io_ext(io_ext), .o(o_b), .io(io_b));
  wire agree = (o_g == o_d) && (o_d == o_b);
  assign LEDR = {16'b0, o_b, io_b};
  assign LEDG = {1'b0, agree, 4'b0, o_b, o_d, o_g};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({24'b0, 3'b0, o_b, 3'b0, io_b}), .on(8'b0000_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
