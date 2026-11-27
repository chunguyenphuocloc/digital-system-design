`timescale 1ns/1ps
// DSD Homework 4 - B5 testbench (Student: Chu Nguyen Phuoc Loc)
// 100 MHz clock, reference model in the testbench, outputs checked on the falling edge.
module tb;
  reg        clk = 1'b0;
  reg        rst, load, en;
  reg  [3:0] d;
  wire [3:0] q_str, q_df, q_beh;
  reg  [3:0] ref_q, save;
  integer    errors = 0, i;

  lfsr4_str u1 (clk, rst, load, en, d, q_str);
  lfsr4_df  u2 (clk, rst, load, en, d, q_df);
  lfsr4_beh u3 (clk, rst, load, en, d, q_beh);

  always #5 clk = ~clk;                         // 100 MHz

  // reference model
  always @(posedge clk or posedge rst) begin
    if (rst)       ref_q <= 4'b0001;
    else if (load) ref_q <= d;
    else if (en)   ref_q <= {ref_q[2:0], ref_q[3] ^ ref_q[2]};
  end

  // checker on the falling edge
  always @(negedge clk) begin
    if (rst !== 1'b1 && !(q_str === ref_q && q_df === ref_q && q_beh === ref_q)) begin
      $display("FAIL t=%0t: str=%b df=%b beh=%b ref=%b", $time, q_str, q_df, q_beh, ref_q);
      errors = errors + 1;
    end
  end

  task expect_q(input [3:0] v, input [8*60-1:0] what);
    begin
      if (q_str !== v || q_df !== v || q_beh !== v) begin
        $display("FAIL %0s: expected %b, got str=%b df=%b beh=%b", what, v, q_str, q_df, q_beh);
        errors = errors + 1;
      end else
        $display("PASS %0s: q = %b", what, v);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 B5 -");
    rst = 0; load = 0; en = 0; d = 4'b0000;
    #1 rst = 1;                                  // asynchronous reset
    #11 rst = 0;
    @(negedge clk);
    expect_q(4'b0001, "after reset");

    // 15 shifts: LFSR sequence, must return to 0001
    $display("clock  q(str)  q(df)  q(beh)  fb");
    en = 1;
    $display("  0    %b   %b   %b    %b", q_str, q_df, q_beh, q_str[3] ^ q_str[2]);
    for (i = 1; i <= 15; i = i + 1) begin
      @(negedge clk);
      $display(" %2d    %b   %b   %b    %b", i, q_str, q_df, q_beh, q_str[3] ^ q_str[2]);
    end
    expect_q(4'b0001, "after exactly 15 shifts");

    // hold with en = 0
    en = 0; save = q_str;
    @(negedge clk); @(negedge clk);
    expect_q(save, "hold (en=0) for 2 clocks");

    // load 1010 and shift
    d = 4'b1010; load = 1;
    @(negedge clk);
    load = 0;
    expect_q(4'b1010, "load 1010");
    en = 1;
    for (i = 1; i <= 4; i = i + 1) begin
      @(negedge clk);
      $display("shift after load %0d: q = %b", i, q_str);
    end

    // lock-up state 0000
    d = 4'b0000; load = 1;
    @(negedge clk);
    load = 0; en = 1;
    repeat (3) @(negedge clk);
    expect_q(4'b0000, "lock-up: 0000 stays 0000 while shifting");

    // load has priority over en
    d = 4'b0110; load = 1; en = 1;
    @(negedge clk);
    load = 0; en = 0;
    expect_q(4'b0110, "load has priority over en");

    // asynchronous reset between clock edges
    #2 rst = 1;
    #1 expect_q(4'b0001, "asynchronous reset between clock edges");
    #1 rst = 0;
    @(negedge clk);

    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
