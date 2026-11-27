`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 6 (Ex. 36): 8-bit Adder/Subtractor (sub=1 -> a - b) with Signed Overflow (v)
module addsub_u8_ovf (input [7:0] a, input [7:0] b, input sub,
                      output [7:0] res, output co, output v);
  wire [7:0] b_xor = b ^ {8{sub}};
  wire [7:0] c;
  assign {c[0], res[0]} = a[0] + b_xor[0] + sub;
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_as
      assign {c[i], res[i]} = a[i] + b_xor[i] + c[i-1];
    end
  endgenerate
  assign co = c[7];
  assign v  = c[7] ^ c[6]; // Signed overflow = carry into MSB ^ carry out of MSB
endmodule

module tb;
  reg [7:0] a, b; reg sub; wire [7:0] res; wire co, v; integer errors = 0;
  addsub_u8_ovf dut (.a(a), .b(b), .sub(sub), .res(res), .co(co), .v(v));
  initial begin
    $display("=== Part D Ch6 Ex36: 8-bit Adder/Subtractor with Overflow (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    sub = 0; a = 8'd100; b = 8'd50; #5;
    $display("ADD: 100 + 50  -> res=%0d (0x%02h) co=%b v=%b (signed overflow!)", $signed(res), res, co, v);
    if (v !== 1'b1) errors = errors + 1;
    sub = 1; a = 8'd100; b = 8'd29; #5;
    $display("SUB: 100 - 29  -> res=%0d (0x%02h) co=%b v=%b", res, res, co, v);
    if (res !== 8'd71 || v !== 1'b0) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch6_Ex36: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
