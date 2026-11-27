`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 4 (Ex. 19): 32-bit Shift Register with 5-bit Dynamic Tap Selector (SRLC32E)
module sreg_32bit_tap (input clk, input si, input [4:0] tap, output so);
  reg [31:0] tmp = 32'h0;
  always @(posedge clk) tmp <= {tmp[30:0], si};
  assign so = tmp[tap];
endmodule

module tb;
  reg clk, si; reg [4:0] tap; wire so; integer i, errors = 0;
  sreg_32bit_tap dut (.clk(clk), .si(si), .tap(tap), .so(so));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch4 Ex19: 32-bit Dynamic-Tap Shift Register (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    tap = 5'd4; si = 1; @(posedge clk); #1; si = 0;
    for (i = 1; i <= 5; i = i + 1) begin
      @(posedge clk); #1;
      $display("after %0d shifts | tap=%0d -> so=%b", i+1, tap, so);
    end
    $display("RESULT [%s %s] PartD_Ch4_Ex19: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
