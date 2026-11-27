`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 8 (Ex. 61): 3-Process FSM with Hold Input x2 and Mealy Output mealy_o
module fsm3_mealy (input clk, input reset, input x1, input x2,
                   output reg outp, output mealy_o, output [1:0] state_dbg);
  localparam s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  reg [1:0] state, next_state;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else       state <= next_state;
  end
  always @(*) begin
    case (state)
      s1: next_state = x1 ? s2 : s3;
      s2: next_state = s4;
      s3: next_state = s4;
      s4: next_state = x2 ? s4 : s1;
    endcase
  end
  always @(*) begin
    case (state)
      s1, s2:  outp = 1'b1;
      default: outp = 1'b0;
    endcase
  end
  assign mealy_o   = (state == s1) & x1;
  assign state_dbg = state;
endmodule

module tb;
  reg clk, reset, x1, x2;
  wire outp, mealy_o; wire [1:0] st;
  integer errors = 0;
  fsm3_mealy dut (.clk(clk), .reset(reset), .x1(x1), .x2(x2), .outp(outp), .mealy_o(mealy_o), .state_dbg(st));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch8 Ex61: Mealy Output & x2 Hold Extension (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    reset = 1; x1 = 0; x2 = 0; @(posedge clk); #1; reset = 0;
    #3 x1 = 1; #1;
    $display("t=%0t (mid-cycle in s1, x1->1) | mealy_o=%b (instant!) outp=%b", $time, mealy_o, outp);
    if (mealy_o !== 1'b1) errors = errors + 1;
    @(posedge clk); #1; // s1 -> s2
    @(posedge clk); #1; // s2 -> s4
    x2 = 1; @(posedge clk); #1; // hold in s4
    $display("t=%0t (in s4 with x2=1)        | state=%b (held in s4!)", $time, st);
    if (st !== 2'b11) errors = errors + 1;
    x2 = 0; @(posedge clk); #1; // s4 -> s1
    $display("t=%0t (in s4 with x2=0)        | state=%b (returned to s1!)", $time, st);
    if (st !== 2'b00) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch8_Ex61: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
