// =============================================================================
//  DE2 Top-Level — Example 59: 4-state Moore FSM with single clocked process
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex59 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk, outp;
  wire reset = ~KEY[1];
  wire [1:0] state;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
  fsm_1proc_behav_dbg dut (.clk(clk), .reset(reset), .x1(SW[0]), .outp(outp), .state_dbg(state));
  assign LEDR = {16'b0, state};
  assign LEDG = {clk, 7'b0, outp};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({28'b0, 2'b00, state} + 32'd1), .on(8'b0000_0001), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
