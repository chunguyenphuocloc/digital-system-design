`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 1 (Ex. 5): 8-bit Register with Synchronous Clear Priority over CE
module reg8_sclr_ce (input [7:0] d, input clk, input clr, input ce, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) begin
    if (clr)     q <= 8'h00;
    else if (ce) q <= d;
  end
endmodule

module tb;
  reg [7:0] d; reg clk, clr, ce; wire [7:0] q; integer errors = 0;
  reg8_sclr_ce dut (.d(d), .clk(clk), .clr(clr), .ce(ce), .q(q));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch1 Ex05: reg8 with Sync Clr > CE (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    clr = 0; ce = 1; d = 8'h29; @(posedge clk); #1;
    $display("t=%0t | clr=%b ce=%b d=%h -> q=%h", $time, clr, ce, d, q);
    clr = 0; ce = 0; d = 8'hFF; @(posedge clk); #1;
    $display("t=%0t | clr=%b ce=%b d=%h -> q=%h (hold)", $time, clr, ce, d, q);
    clr = 1; ce = 1; d = 8'hFF; @(posedge clk); #1;
    $display("t=%0t | clr=%b ce=%b d=%h -> q=%h (clr priority over ce)", $time, clr, ce, d, q);
    if (q !== 8'h00) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch1_Ex05: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
