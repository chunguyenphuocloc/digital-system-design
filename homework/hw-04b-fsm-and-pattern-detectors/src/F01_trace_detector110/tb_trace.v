`timescale 1ns/1ps
// Self-checking trace testbench for Table 3 of F01:
// Input bits: 0 1 1 0 1 1 1 0 0 1 1 0 1 0 (clocks 0..13)
module tb_trace;
  reg clk, reset, a;
  wire w;
  Detector110 dut (.a(a), .clk(clk), .reset(reset), .w(w));

  initial clk = 0;
  always #5 clk = ~clk;

  reg [0:13] seq_a       = 14'b0_1_1_0_1_1_1_0_0_1_1_0_1_0;
  // State during clock k (before posedge of clock k) and after posedge of clock k
  reg [1:0] exp_pre [0:13];
  reg [1:0] exp_post[0:13];
  reg       exp_w_pre [0:13];
  reg       exp_w_post[0:13];
  integer i, errors;

  initial begin
    // Pre-edge state in cycle k (reset released before clock 0 -> cycle 0 starts in s0)
    exp_pre[0]=2'd0;  exp_pre[1]=2'd0;  exp_pre[2]=2'd1;  exp_pre[3]=2'd2;
    exp_pre[4]=2'd3;  exp_pre[5]=2'd1;  exp_pre[6]=2'd2;  exp_pre[7]=2'd2;
    exp_pre[8]=2'd3;  exp_pre[9]=2'd0;  exp_pre[10]=2'd1; exp_pre[11]=2'd2;
    exp_pre[12]=2'd3; exp_pre[13]=2'd1;

    // Post-edge state after latching a[k] at clock k rising edge
    exp_post[0]=2'd0;  exp_post[1]=2'd1;  exp_post[2]=2'd2;  exp_post[3]=2'd3;
    exp_post[4]=2'd1;  exp_post[5]=2'd2;  exp_post[6]=2'd2;  exp_post[7]=2'd3;
    exp_post[8]=2'd0;  exp_post[9]=2'd1;  exp_post[10]=2'd2; exp_post[11]=2'd3;
    exp_post[12]=2'd1; exp_post[13]=2'd0;

    for (i = 0; i < 14; i = i + 1) begin
      exp_w_pre[i]  = (exp_pre[i]  == 2'd3);
      exp_w_post[i] = (exp_post[i] == 2'd3);
    end

    errors = 0;
    reset = 1; a = 0;
    @(posedge clk); #1;
    reset = 0; // released before clock 0

    $display("clk | a | state(pre) w(pre) | state(post) w(post)");
    $display("----+---+-------------------+--------------------");
    for (i = 0; i < 14; i = i + 1) begin
      a = seq_a[i];
      #1; // check pre-edge state during cycle i
      if (dut.current !== exp_pre[i] || w !== exp_w_pre[i]) begin
        $display("ERROR pre  clk %0d: state=s%0d w=%b (exp s%0d w=%b)",
                 i, dut.current, w, exp_pre[i], exp_w_pre[i]);
        errors = errors + 1;
      end
      @(posedge clk); #1; // check post-edge state after cycle i edge
      $display(" %2d | %b |     s%0d       %b    |     s%0d        %b",
               i, a, exp_pre[i], exp_w_pre[i], dut.current, w);
      if (dut.current !== exp_post[i] || w !== exp_w_post[i]) begin
        $display("ERROR post clk %0d: state=s%0d w=%b (exp s%0d w=%b)",
                 i, dut.current, w, exp_post[i], exp_w_post[i]);
        errors = errors + 1;
      end
    end

    if (errors == 0)
      $display("F01 tb_trace: 14 cycles verified, 0 errors -> *** PASS ***");
    else
      $display("F01 tb_trace: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
