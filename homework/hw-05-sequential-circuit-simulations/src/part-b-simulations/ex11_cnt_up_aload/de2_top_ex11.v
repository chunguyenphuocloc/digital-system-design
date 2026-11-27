// =============================================================================
//  DE2 Top-Level — Example 11: 8-bit up counter with asynchronous parallel load
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex11 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire aload = ~KEY[1];
  wire [7:0] d = SW[7:0];
  wire [7:0] q;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  cnt_up_aload_behav dut (.clk(clk), .aload(aload), .d(d), .q(q));
  assign LEDR = {10'b0, q};
  assign LEDG = {clk, 7'b0, aload};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({8'b0, d, 8'b0, q}), .on(8'b0011_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
