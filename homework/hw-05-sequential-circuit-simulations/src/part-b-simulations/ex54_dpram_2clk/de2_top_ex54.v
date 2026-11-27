// =============================================================================
//  DE2 Top-Level — Example 54: Dual-port RAM 32x4 (two independent clocks)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module de2_top_ex54 #(parameter AUTO_CLOCK = 0,
                      parameter integer DIV = 25_000_000,
                      parameter [31:0] STUDENT_ID = 32'hEEEE2468)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clka, clkb;
  wire [4:0] addra = SW[4:0], addrb = SW[9:5];
  wire [3:0] dia = SW[13:10];
  wire enb = SW[16], wea = SW[17];
  wire [3:0] doa, dob;
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clka (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clka));
  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clkb (.CLOCK_50(CLOCK_50), .key0_n(KEY[1]), .clk(clkb));
  dpram_2clk_behav dut (.clka(clka), .clkb(clkb), .wea(wea), .enb(enb),
                        .addra(addra), .addrb(addrb), .dia(dia), .doa(doa), .dob(dob));
  assign LEDR = {10'b0, dob, doa};
  assign LEDG = {clka, clkb, 5'b0, enb, wea};
  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp
    (.val({3'b0, addra, 3'b0, addrb, 4'b0, dia, dob, doa}), .on(8'b1111_0111), .show_id(~KEY[3]),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
