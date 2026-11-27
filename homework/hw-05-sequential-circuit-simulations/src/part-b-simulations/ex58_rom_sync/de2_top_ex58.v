// =============================================================================
//  DE2 Top-Level — Example 58: 32x4 synchronous ROM
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex58 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire [4:0] addr = SW[4:0];
  wire en = SW[16];
  wire [3:0] data;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  rom_sync_behav dut (.clk(clk), .en(en), .addr(addr), .data(data));
  assign LEDR = {14'b0, data};
  assign LEDG = {clk, 7'b0, en};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({3'b0, addr, 20'b0, data}), .on(8'b1100_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
