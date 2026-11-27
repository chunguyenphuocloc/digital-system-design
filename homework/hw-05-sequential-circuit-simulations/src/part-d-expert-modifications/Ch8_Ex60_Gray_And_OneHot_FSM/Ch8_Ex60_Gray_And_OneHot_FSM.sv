`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 8 (Ex. 60): Gray-Code and One-Hot Re-encoded Moore FSMs
module fsm_gray (input clk, input reset, input x1, output reg outp, output reg [1:0] state);
  localparam s1 = 2'b00, s2 = 2'b01, s4 = 2'b11, s3 = 2'b10;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else case (state)
      s1: state <= x1 ? s2 : s3;
      s2: state <= s4;
      s3: state <= s4;
      s4: state <= s1;
    endcase
  end
  always @(*) begin
    case (state)
      s1, s2:  outp = 1'b1;
      default: outp = 1'b0;
    endcase
  end
endmodule

module fsm_onehot (input clk, input reset, input x1, output outp, output reg [3:0] state);
  localparam s1 = 4'b0001, s2 = 4'b0010, s3 = 4'b0100, s4 = 4'b1000;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else case (state)
      s1: state <= x1 ? s2 : s3;
      s2: state <= s4;
      s3: state <= s4;
      s4: state <= s1;
      default: state <= s1;
    endcase
  end
  assign outp = state[0] | state[1];
endmodule

module tb;
  reg clk, reset, x1;
  wire outp_g, outp_oh;
  wire [1:0] st_g; wire [3:0] st_oh;
  integer k, errors = 0;
  fsm_gray   u_g  (.clk(clk), .reset(reset), .x1(x1), .outp(outp_g),  .state(st_g));
  fsm_onehot u_oh (.clk(clk), .reset(reset), .x1(x1), .outp(outp_oh), .state(st_oh));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch8 Ex60: Gray vs One-Hot Moore FSM (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    reset = 1; x1 = 1; @(posedge clk); #1; reset = 0;
    for (k = 0; k < 8; k = k + 1) begin
      x1 = (k < 4) ? 1'b1 : 1'b0;
      @(posedge clk); #1;
      $display("t=%0t | x1=%b | Gray=%b(outp=%b) OneHot=%b(outp=%b)", $time, x1, st_g, outp_g, st_oh, outp_oh);
      if (outp_g !== outp_oh) errors = errors + 1;
    end
    $display("RESULT [%s %s] PartD_Ch8_Ex60: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
