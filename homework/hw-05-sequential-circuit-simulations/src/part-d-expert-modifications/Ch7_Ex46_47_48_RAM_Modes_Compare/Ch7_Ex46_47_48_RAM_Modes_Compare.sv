`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 7 (Ex. 46+47+48): Read-First vs Write-First vs No-Change RAM Comparison
module ram_3modes (input clk, input en, input we, input [4:0] addr, input [3:0] di,
                   output reg [3:0] dout_rf, output reg [3:0] dout_wf, output reg [3:0] dout_nc);
  reg [3:0] mem_rf [0:31], mem_wf [0:31], mem_nc [0:31];
  integer k;
  initial begin
    dout_rf = 4'h0; dout_wf = 4'h0; dout_nc = 4'h0;
    for (k = 0; k < 32; k = k + 1) begin mem_rf[k]=0; mem_wf[k]=0; mem_nc[k]=0; end
  end
  always @(posedge clk) if (en) begin
    if (we) mem_rf[addr] <= di;
    dout_rf <= mem_rf[addr]; // Read-First: old mem[addr]
  end
  always @(posedge clk) if (en) begin
    if (we) begin mem_wf[addr] <= di; dout_wf <= di; end // Write-First: new di
    else dout_wf <= mem_wf[addr];
  end
  always @(posedge clk) if (en) begin
    if (we) mem_nc[addr] <= di; // No-Change: dout_nc holds previous value
    else dout_nc <= mem_nc[addr];
  end
endmodule

module tb;
  reg clk, en, we; reg [4:0] addr; reg [3:0] di;
  wire [3:0] dout_rf, dout_wf, dout_nc;
  integer errors = 0;
  ram_3modes dut (.clk(clk), .en(en), .we(we), .addr(addr), .di(di),
                  .dout_rf(dout_rf), .dout_wf(dout_wf), .dout_nc(dout_nc));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch7 Ex46+47+48: RF vs WF vs NC RAM Modes (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    en = 1; we = 1; addr = 5'd5; di = 4'hA; @(posedge clk); #1;
    $display("Step 1 (Preload RAM[5]=A)  | RF=%h WF=%h NC=%h", dout_rf, dout_wf, dout_nc);
    en = 1; we = 0; addr = 5'd5; di = 4'h0; @(posedge clk); #1;
    $display("Step 2 (Read RAM[5]=A)     | RF=%h WF=%h NC=%h", dout_rf, dout_wf, dout_nc);
    en = 1; we = 1; addr = 5'd0; di = 4'h7; @(posedge clk); #1;
    en = 1; we = 0; addr = 5'd0; di = 4'h0; @(posedge clk); #1;
    $display("Step 3 (Read RAM[0]=7)     | RF=%h WF=%h NC=%h (NC now holds 7)", dout_rf, dout_wf, dout_nc);
    en = 1; we = 1; addr = 5'd5; di = 4'h3; @(posedge clk); #1;
    $display("Step 4 (Write RAM[5]<=3)   | RF=%h(old A) WF=%h(new 3) NC=%h(held 7)", dout_rf, dout_wf, dout_nc);
    if (dout_rf !== 4'hA || dout_wf !== 4'h3 || dout_nc !== 4'h7) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch7_Ex46_47_48: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
