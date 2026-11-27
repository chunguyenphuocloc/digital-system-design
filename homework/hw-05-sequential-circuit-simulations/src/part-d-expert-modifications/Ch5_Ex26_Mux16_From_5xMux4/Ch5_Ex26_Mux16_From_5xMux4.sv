`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 5 (Ex. 26): 16-to-1 Multiplexer Built Structurally from Five 4-to-1 MUXes
module mux4_if (input a, input b, input c, input d, input [1:0] s, output reg o);
  always @(*) begin
    if      (s == 2'b00) o = a;
    else if (s == 2'b01) o = b;
    else if (s == 2'b10) o = c;
    else                 o = d;
  end
endmodule

module mux16_tree (input [15:0] din, input [3:0] sel, output y);
  wire [3:0] m_stage1;
  mux4_if u0 (.a(din[0]),  .b(din[1]),  .c(din[2]),  .d(din[3]),  .s(sel[1:0]), .o(m_stage1[0]));
  mux4_if u1 (.a(din[4]),  .b(din[5]),  .c(din[6]),  .d(din[7]),  .s(sel[1:0]), .o(m_stage1[1]));
  mux4_if u2 (.a(din[8]),  .b(din[9]),  .c(din[10]), .d(din[11]), .s(sel[1:0]), .o(m_stage1[2]));
  mux4_if u3 (.a(din[12]), .b(din[13]), .c(din[14]), .d(din[15]), .s(sel[1:0]), .o(m_stage1[3]));
  mux4_if u4 (.a(m_stage1[0]), .b(m_stage1[1]), .c(m_stage1[2]), .d(m_stage1[3]), .s(sel[3:2]), .o(y));
endmodule

module tb;
  reg [15:0] din; reg [3:0] sel; wire y; integer k, errors = 0;
  mux16_tree dut (.din(din), .sel(sel), .y(y));
  initial begin
    $display("=== Part D Ch5 Ex26: 16-to-1 MUX Tree (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    din = 16'hA529;
    for (k = 0; k < 16; k = k + 1) begin
      sel = k[3:0]; #5;
      $display("sel=%02d (%b) -> y=%b (expected=%b)", k, sel, y, din[k]);
      if (y !== din[k]) errors = errors + 1;
    end
    $display("RESULT [%s %s] PartD_Ch5_Ex26: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
