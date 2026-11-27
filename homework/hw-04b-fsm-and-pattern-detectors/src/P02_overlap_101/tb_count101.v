`timescale 1ns/1ps
// Self-checking testbench for count101 on stream 1010101101011010 (16 bits, left bit first)
module tb_count101;
  reg        clk, reset, din;
  wire       zo, zn;
  wire [7:0] cnt_o, cnt_n;

  count101 dut (
      .clk(clk), .reset(reset), .din(din),
      .zo(zo), .zn(zn), .cnt_o(cnt_o), .cnt_n(cnt_n)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  reg [0:15] stream = 16'b1_0_1_0_1_0_1_1_0_1_0_1_1_0_1_0;
  reg [0:15] exp_zo = 16'b0_0_1_0_1_0_1_0_0_1_0_1_0_0_1_0; // wait: let's check index 14!
  integer i, errors;

  // Let's trace 1010101101011010 carefully in software reference model:
  reg [1:0] ref_so, ref_sn;
  reg       r_zo, r_zn;
  integer   r_cnt_o, r_cnt_n;

  initial begin
    errors = 0;
    reset = 1; din = 0; ref_so = 0; ref_sn = 0; r_cnt_o = 0; r_cnt_n = 0;
    @(posedge clk); #1;
    reset = 0;

    $display("clk | din | st_o zo | st_n zn | cnt_o(after) cnt_n(after)");
    $display("----+-----+---------+---------+--------------------------");
    for (i = 0; i < 16; i = i + 1) begin
      din = stream[i];
      #1;
      r_zo = (ref_so == 2'd2) && (din == 1'b1);
      r_zn = (ref_sn == 2'd2) && (din == 1'b1);
      if (zo !== r_zo || zn !== r_zn) begin
        $display("ERROR clk %0d: zo=%b(exp %b) zn=%b(exp %b)", i, zo, r_zo, zn, r_zn);
        errors = errors + 1;
      end
      if (r_zo) r_cnt_o = r_cnt_o + 1;
      if (r_zn) r_cnt_n = r_cnt_n + 1;
      ref_so = (ref_so == 0) ? (din ? 1 : 0) :
               (ref_so == 1) ? (din ? 1 : 2) : (din ? 1 : 0);
      ref_sn = (ref_sn == 0) ? (din ? 1 : 0) :
               (ref_sn == 1) ? (din ? 1 : 2) : 0;
      @(posedge clk); #1;
      $display(" %2d |  %b  |  %0d    %b |  %0d    %b |      %2d           %2d",
               i, din, dut.state_o, r_zo, dut.state_n, r_zn, cnt_o, cnt_n);
      if (cnt_o !== r_cnt_o[7:0] || cnt_n !== r_cnt_n[7:0]) begin
        $display("ERROR counter clk %0d: cnt_o=%0d(exp %0d) cnt_n=%0d(exp %0d)",
                 i, cnt_o, r_cnt_o, cnt_n, r_cnt_n);
        errors = errors + 1;
      end
    end

    $display("Final counts for 1010101101011010: Overlapping cnt_o = %0d, Non-overlapping cnt_n = %0d",
             cnt_o, cnt_n);
    if (cnt_o != 6 || cnt_n != 4) errors = errors + 1;

    if (errors == 0)
      $display("P02 tb_count101: 16-bit stream verified (cnt_o=6, cnt_n=4), 0 errors -> *** PASS ***");
    else
      $display("P02 tb_count101: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
