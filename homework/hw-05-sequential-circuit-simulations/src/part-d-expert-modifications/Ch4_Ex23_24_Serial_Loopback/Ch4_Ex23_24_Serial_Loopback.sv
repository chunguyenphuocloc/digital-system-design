`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 4 (Ex. 23+24): PISO-to-SIPO 8-bit Serial Loopback Link
module sreg_piso (input clk, input aload, input [7:0] d, output so);
  reg [7:0] tmp = 8'h00;
  always @(posedge clk or posedge aload)
    if (aload) tmp <= d;
    else       tmp <= {tmp[6:0], 1'b0};
  assign so = tmp[7];
endmodule

module sreg_sipo (input clk, input si, output reg [7:0] po);
  initial po = 8'h00;
  always @(posedge clk) po <= {po[6:0], si};
endmodule

module tb;
  reg clk, aload; reg [7:0] tx_byte;
  wire line; wire [7:0] rx_byte;
  integer i, errors = 0;
  sreg_piso u_tx (.clk(clk), .aload(aload), .d(tx_byte), .so(line));
  sreg_sipo u_rx (.clk(clk), .si(line), .po(rx_byte));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch4 Ex23+24: PISO->SIPO Loopback (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    tx_byte = 8'h29; aload = 1; #5; aload = 0;
    for (i = 0; i < 8; i = i + 1) begin
      @(posedge clk); #1;
      $display("clk %0d | line=%b | rx_byte=%02h", i+1, line, rx_byte);
    end
    if (rx_byte !== tx_byte) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch4_Ex23_24: tx=%02h rx=%02h, %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, tx_byte, rx_byte, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
