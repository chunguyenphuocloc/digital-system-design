`timescale 1ns/1ns
// =============================================================================
//  STUDENT IDENTIFICATION (mandatory — DSD Homework 5 Section 2.1)
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45
// =============================================================================

module tb;
reg clk, we;
  reg [4:0] addr;
  reg [3:0] di;
  wire [3:0] do_gate, do_df, do_bh;
  integer errors, k, seed;

  ram_false_sync_gate     u_gate (.clk(clk), .we(we), .addr(addr), .di(di), .dout(do_gate));
  ram_false_sync_dataflow u_df   (.clk(clk), .we(we), .addr(addr), .di(di), .dout(do_df));
  ram_false_sync_behav    u_bh   (.clk(clk), .we(we), .addr(addr), .di(di), .dout(do_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((do_gate !== do_df) || (do_df !== do_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, do_gate, do_df, do_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | we=%b addr=%02h di=%h | dout_gate=%h dout_df=%h dout_bh=%h | %s",
                 $time, we, addr, di, do_gate, do_df, do_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 50 | Single-port RAM 32x4 (False Sync Read)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs           | gate / dataflow / behavioral   | check");

    we = 1; addr = 5'h02; di = 4'h9; @(posedge clk); check("WR2");
    we = 1; addr = 5'h03; di = 4'hE; @(posedge clk); check("WR3");
    we = 0; addr = 5'h02; #5; check("ASYNCRD2");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      addr = k[4:0];
      di   = $random(seed);
      we   = (k < 4);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 50: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 50: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
