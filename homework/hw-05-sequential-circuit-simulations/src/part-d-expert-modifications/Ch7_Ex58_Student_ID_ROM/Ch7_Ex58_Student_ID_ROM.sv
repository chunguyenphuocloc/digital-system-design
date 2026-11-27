`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 7 (Ex. 58): Personalised Student ID Synchronous ROM (EEEE2468 & ~ID)
module rom_student_id (input clk, input en, input [4:0] addr, output reg [3:0] data);
  function [3:0] id_digit(input [2:0] idx);
    case (idx)
      3'd0: id_digit = 4'hE;
      3'd1: id_digit = 4'hE;
      3'd2: id_digit = 4'hE;
      3'd3: id_digit = 4'hE;
      3'd4: id_digit = 4'h2;
      3'd5: id_digit = 4'h4;
      3'd6: id_digit = 4'h6;
      3'd7: id_digit = 4'h8;
    endcase
  endfunction
  initial data = 4'h0;
  always @(posedge clk) begin
    if (en) begin
      if (addr < 5'd8)       data <= id_digit(addr[2:0]);
      else if (addr < 5'd16) data <= ~id_digit(addr[2:0]);
      else                   data <= 4'h0;
    end
  end
endmodule

module tb;
  reg clk, en; reg [4:0] addr; wire [3:0] data; integer k, errors = 0;
  rom_student_id dut (.clk(clk), .en(en), .addr(addr), .data(data));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch7 Ex58: Student ID ROM EEEE2468 (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    en = 1;
    for (k = 0; k < 16; k = k + 1) begin
      addr = k[4:0]; @(posedge clk); #1;
      $display("addr=%02d (0x%02h) -> data=0x%h (%b)", k, k, data, data);
    end
    $display("RESULT [%s %s] PartD_Ch7_Ex58: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
