`timescale 1ns/1ps
// Self-checking testbench for gray2: compares against binary reference b ^ (b >> 1)
// and verifies Hamming distance == 1 on every active step.
module tb_gray2;
  reg        clk, reset, en, up;
  wire [1:0] q;
  gray2 dut (.clk(clk), .reset(reset), .en(en), .up(up), .q(q));

  initial clk = 0;
  always #5 clk = ~clk;

  reg [1:0] b_ref, prev_q, exp_gray;
  reg [1:0] diff;
  integer i, errors, seed;

  task step_and_check(input en_i, input up_i);
    begin
      en = en_i; up = up_i;
      prev_q = q;
      @(posedge clk); #1;
      if (en_i) begin
        b_ref = up_i ? (b_ref + 2'd1) : (b_ref - 2'd1);
      end
      exp_gray = b_ref ^ (b_ref >> 1);
      diff = q ^ prev_q;
      if (q !== exp_gray) begin
        $display("ERROR: en=%b up=%b -> q=%b, expected %b", en_i, up_i, q, exp_gray);
        errors = errors + 1;
      end
      if (en_i && (diff != 2'b01 && diff != 2'b10)) begin
        $display("ERROR Hamming distance != 1: prev=%b curr=%b", prev_q, q);
        errors = errors + 1;
      end
      if (!en_i && (q !== prev_q)) begin
        $display("ERROR Hold failed when en=0: prev=%b curr=%b", prev_q, q);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    errors = 0; seed = 42;
    reset = 1; en = 0; up = 1; b_ref = 2'd0;
    @(posedge clk); #1;
    reset = 0;
    $display("Directed test: 6 steps UP, 2 steps HOLD, 6 steps DOWN");
    for (i = 0; i < 6; i = i + 1) begin
      step_and_check(1'b1, 1'b1);
      $display("  UP   step %0d: q = %b (ref = %b)", i, q, exp_gray);
    end
    for (i = 0; i < 2; i = i + 1) begin
      step_and_check(1'b0, 1'b1);
      $display("  HOLD step %0d: q = %b (ref = %b)", i, q, exp_gray);
    end
    for (i = 0; i < 6; i = i + 1) begin
      step_and_check(1'b1, 1'b0);
      $display("  DOWN step %0d: q = %b (ref = %b)", i, q, exp_gray);
    end
    // 200 random steps
    for (i = 0; i < 200; i = i + 1) begin
      step_and_check($random(seed) & 1, $random(seed) & 1);
    end
    if (errors == 0)
      $display("F02 tb_gray2: 214 steps checked (all arrows + Hamming=1), 0 errors -> *** PASS ***");
    else
      $display("F02 tb_gray2: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
