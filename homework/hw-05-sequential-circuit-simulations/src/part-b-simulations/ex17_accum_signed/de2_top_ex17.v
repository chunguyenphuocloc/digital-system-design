// =============================================================================
//  DE2 Top-Level — Example 17: 8-bit signed accumulator with 4-bit signed input
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex17 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire clr = ~KEY[1];
  wire signed [3:0] d = SW[3:0];
  wire signed [7:0] q;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  accum_signed_behav dut (.clk(clk), .clr(clr), .d(d), .q(q));
  assign LEDR = {10'b0, q};
  assign LEDG = {clk, q[7], 6'b0, clr};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({12'b0, d, 8'b0, q}), .on(8'b0001_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
