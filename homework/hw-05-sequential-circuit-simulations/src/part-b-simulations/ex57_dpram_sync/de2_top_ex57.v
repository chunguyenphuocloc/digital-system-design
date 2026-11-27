// =============================================================================
//  DE2 Top-Level — Example 57: Dual-port RAM 32x4 (synchronous read via read_a/read_dpra)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex57 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire [4:0] a = SW[4:0], dpra = SW[9:5];
  wire [3:0] di = SW[13:10];
  wire we = SW[17];
  wire [3:0] spo, dpo;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  dpram_sync_behav dut (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di), .spo(spo), .dpo(dpo));
  assign LEDR = {10'b0, dpo, spo};
  assign LEDG = {clk, 7'b0, we};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({3'b0, a, 3'b0, dpra, 4'b0, di, dpo, spo}), .on(8'b1111_0111), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
