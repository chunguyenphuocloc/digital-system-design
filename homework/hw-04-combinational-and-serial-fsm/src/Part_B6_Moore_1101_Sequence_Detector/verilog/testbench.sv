`timescale 1ns/1ps
// DSD Homework 4 - B6 testbench (Student: Chu Nguyen Phuoc Loc)
// 24-bit stream 1101 1011 0101 1101 1100 1101 ; reference: 4-bit history register.
module tb;
  reg  clk = 1'b0, rst, x;
  wire z_str, z_df, z_beh;
  reg  [3:0] history;
  reg  z_exp;
  reg  [23:0] stream = 24'b1101_1011_0101_1101_1100_1101;
  integer i, errors = 0, detections = 0;

  det1101_str u1 (clk, rst, x, z_str);
  det1101_df  u2 (clk, rst, x, z_df);
  det1101_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;                          // 100 MHz

  always @(posedge clk or posedge rst) begin     // reference history
    if (rst) history <= 4'b0000;
    else     history <= {history[2:0], x};
  end

  always @(negedge clk) begin                    // check on the falling edge
    if (rst !== 1'b1) begin
      z_exp = (history == 4'b1101);
      if (z_str === z_exp && z_df === z_exp && z_beh === z_exp) begin
        $display("t=%4t x=%b history=%b | z(str df beh)=%b%b%b exp=%b PASS",
                 $time, x, history, z_str, z_df, z_beh, z_exp);
        if (z_exp) detections = detections + 1;
      end else begin
        $display("t=%4t x=%b history=%b | z(str df beh)=%b%b%b exp=%b FAIL",
                 $time, x, history, z_str, z_df, z_beh, z_exp);
        errors = errors + 1;
      end
    end
  end

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 B6 -");
    rst = 0; x = 0;
    #1 rst = 1;
    #11 rst = 0;
    for (i = 23; i >= 0; i = i - 1) begin        // apply one bit per clock, MSB first
      x = stream[i];
      @(negedge clk);
    end
    x = 0;
    @(negedge clk);
    $display("detections = %0d (expected 5)", detections);
    if (detections != 5) errors = errors + 1;
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
