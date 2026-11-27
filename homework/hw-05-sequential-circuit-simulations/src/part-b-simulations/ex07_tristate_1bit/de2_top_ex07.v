// =============================================================================
//  DE2 Top-Level — Example 07: 1-bit tri-state buffer (bufif0)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex07 #(parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire i = SW[0];
  wire t = SW[1];
  wire o_pad = (~t) ? i : 1'b0;
  wire is_z  = (t == 1'b1);
  wire [3:0] hex_d = is_z ? 4'hF : {3'b0, i};
  assign LEDR = {17'b0, o_pad};
  assign LEDG = {8'b0, is_z};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({28'b0, hex_d}), .on(8'b0000_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
