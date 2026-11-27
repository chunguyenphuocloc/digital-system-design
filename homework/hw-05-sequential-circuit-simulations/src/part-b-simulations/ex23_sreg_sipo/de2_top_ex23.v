// =============================================================================
//  DE2 Top-Level — Example 23: 8-bit serial-in parallel-out (SIPO) shift register
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex23 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire si = SW[0];
  wire [7:0] po;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  sreg_sipo_behav dut (.clk(clk), .si(si), .po(po));
  assign LEDR = {10'b0, po};
  assign LEDG = {clk, 8'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({24'b0, po}), .on(8'b0000_0011), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
