// =============================================================================
//  DE2 Top-Level — Example 52: Single-port Block RAM 32x4 with enable
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex52 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk;
  wire [4:0] addr = SW[4:0];
  wire [3:0] di   = SW[11:8];
  wire en = SW[16], we = SW[17];
  wire [3:0] dout;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  ram_sync_en_behav dut (.clk(clk), .en(en), .we(we), .addr(addr), .di(di), .dout(dout));
  assign LEDR = {14'b0, dout};
  assign LEDG = {clk, 6'b0, en, we};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({3'b0, addr, 4'h0, di, 12'h000, dout}), .on(8'b1101_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
