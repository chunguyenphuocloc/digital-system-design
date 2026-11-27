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
reg clk, en;
  reg [4:0] addr;
  wire [3:0] d_gate, d_df, d_bh;
  integer errors, k, seed;

  rom_sync_gate     u_gate (.clk(clk), .en(en), .addr(addr), .data(d_gate));
  rom_sync_dataflow u_df   (.clk(clk), .en(en), .addr(addr), .data(d_df));
  rom_sync_behav    u_bh   (.clk(clk), .en(en), .addr(addr), .data(d_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((d_gate !== d_df) || (d_df !== d_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, d_gate, d_df, d_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | en=%b addr=%02h | data_gate=%h data_df=%h data_bh=%h | %s",
                 $time, en, addr, d_gate, d_df, d_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 58 | 32x4 Synchronous ROM");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs      | gate / dataflow / behavioral   | check");

    en = 1;
    for (k = 0; k < 6; k = k + 1) begin
      addr = k[4:0]; @(posedge clk); check("ROM");
    end

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      addr = $random(seed);
      en   = 1'b1;
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 58: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 58: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
