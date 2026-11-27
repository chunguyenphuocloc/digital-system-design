`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 2 (Ex. 7): 8-bit Tri-State Bus Driver with Shared Enable t
module tristate_8bit (input [7:0] i, input t, output [7:0] o);
  assign o = (~t) ? i : 8'hZZ;
endmodule

module tb;
  reg [7:0] i; reg t; wire [7:0] o; integer errors = 0;
  tristate_8bit dut (.i(i), .t(t), .o(o));
  initial begin
    $display("=== Part D Ch2 Ex07: 8-bit Tri-State Bus Driver (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    t = 0; i = 8'h29; #5;
    $display("t=%b i=%02h -> o=%b (0x%02h)", t, i, o, o);
    if (o !== 8'h29) errors = errors + 1;
    t = 1; i = 8'h29; #5;
    $display("t=%b i=%02h -> o=%b (High-Z)", t, i, o);
    if (o !== 8'hZZ) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch2_Ex07: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
