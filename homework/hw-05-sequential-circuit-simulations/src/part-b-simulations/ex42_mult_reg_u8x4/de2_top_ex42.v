// =============================================================================
//  DE2 Top-Level — Example 42: Registered unsigned 8x4 multiplier (template alias of Ex. 40)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex42 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire [7:0] a = SW[7:0];
  wire [3:0] b = SW[11:8];
  wire [11:0] res;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  mult_reg_u8x4_behav dut (.clk(clk), .a(a), .b(b), .res(res));
  assign LEDR = {6'b0, res};
  assign LEDG = {clk, 8'b0};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({a, 4'b0, b, 4'b0, res}), .on(8'b1101_0111), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
