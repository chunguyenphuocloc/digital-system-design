`timescale 1ns/1ps
// Exhaustive self-checking testbench for mult4: tests all 16x16 = 256 products
// and measures exact number of clocks from start to done.
module tb_mult4;
  reg        clk, reset, start;
  reg  [3:0] a, b;
  wire [7:0] p;
  wire       done;

  mult4 dut (.clk(clk), .reset(reset), .start(start), .a(a), .b(b), .p(p), .done(done));

  initial clk = 0;
  always #5 clk = ~clk;

  integer ia, ib, cycles, errors;

  initial begin
    errors = 0;
    reset = 1; start = 0; a = 0; b = 0;
    @(posedge clk); #1;
    reset = 0;

    for (ia = 0; ia < 16; ia = ia + 1) begin
      for (ib = 0; ib < 16; ib = ib + 1) begin
        a = ia[3:0]; b = ib[3:0]; start = 1'b1;
        cycles = 0;
        @(posedge clk); #1; // IDLE -> ADD (load occurs on this edge)
        start = 1'b0;
        cycles = 1;
        while (!done && cycles < 20) begin
          @(posedge clk); #1;
          cycles = cycles + 1;
        end
        if (p !== (ia * ib)) begin
          $display("ERROR: %0d * %0d = %0d (exp %0d)", ia, ib, p, ia * ib);
          errors = errors + 1;
        end
        if (cycles != 9) begin
          $display("ERROR cycle count: got %0d, expected 9", cycles);
          errors = errors + 1;
        end
        if ((ia == 13 && ib == 11) || (ia == 15 && ib == 15) || (ia == 0 && ib == 7))
          $display("  Sample check: %2d * %2d = %3d (0x%02h) | clocks from start to done = %0d",
                   ia, ib, p, p, cycles);
        @(posedge clk); #1; // DONE -> IDLE
      end
    end

    if (errors == 0)
      $display("F06 tb_mult4: All 256 products verified (9 clocks each), 0 errors -> *** PASS ***");
    else
      $display("F06 tb_mult4: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
