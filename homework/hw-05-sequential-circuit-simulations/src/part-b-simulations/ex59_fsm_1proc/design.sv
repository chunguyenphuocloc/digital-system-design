`timescale 1ns/1ns
// =============================================================================
//  dsd_cells.v — Gate & Flip-Flop Primitive Cell Library for DSD Homework 5
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`ifndef DSD_CELLS_V
`define DSD_CELLS_V

// Positive-edge D flip-flop
module dff_p (input clk, input d, output reg q);
  initial q = 1'b0;
  always @(posedge clk) q <= d;
endmodule

// Negative-edge D flip-flop
module dff_n (input clk, input d, output reg q);
  initial q = 1'b0;
  always @(negedge clk) q <= d;
endmodule

// Positive-edge D flip-flop with active-high asynchronous clear
module dff_pc (input clk, input clr, input d, output reg q);
  initial q = 1'b0;
  always @(posedge clk or posedge clr)
    if (clr) q <= 1'b0;
    else     q <= d;
endmodule

// Positive-edge D flip-flop with active-high asynchronous preset
module dff_ps (input clk, input pre, input d, output reg q);
  initial q = 1'b1;
  always @(posedge clk or posedge pre)
    if (pre) q <= 1'b1;
    else     q <= d;
endmodule

// Active-high transparent D latch
module dlatch_p (input g, input d, output reg q);
  initial q = 1'b0;
  always @(g or d)
    if (g) q <= d;
endmodule

// 1-bit 2-to-1 multiplexer cell (gate-level building block)
module mux2_cell (input d0, input d1, input s, output y);
  wire ns, a0, a1;
  not g0 (ns, s);
  and g1 (a0, d0, ns);
  and g2 (a1, d1, s);
  or  g3 (y, a0, a1);
endmodule

// 1-bit Full Adder cell (gate-level building block)
module fa_cell (input a, input b, input ci, output sum, output co);
  wire axb, ab, axb_ci;
  xor g0 (axb, a, b);
  xor g1 (sum, axb, ci);
  and g2 (ab, a, b);
  and g3 (axb_ci, axb, ci);
  or  g4 (co, ab, axb_ci);
endmodule

`endif

// =============================================================================
//  Example 59: 4-state Moore FSM with single clocked process (fsm_1proc)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module fsm_1proc_gate (input clk, input reset, input x1, output outp);
  wire q1, q0, nq1, nq0, nx1, q1_xor_q0, s1_nx1, s1_x1, d1, d0, d_outp;
  not g_nq1 (nq1, q1);
  not g_nq0 (nq0, q0);
  not g_nx1 (nx1, x1);
  xor g_xor (q1_xor_q0, q1, q0);
  and g_a1  (s1_nx1, nq1, nq0, nx1);
  and g_a0  (s1_x1,  nq1, nq0, x1);
  or  g_o1  (d1, q1_xor_q0, s1_nx1);
  or  g_o0  (d0, q1_xor_q0, s1_x1);
  dff_pc ff1 (.clk(clk), .clr(reset), .d(d1), .q(q1));
  dff_pc ff0 (.clk(clk), .clr(reset), .d(d0), .q(q0));
  not g_do  (d_outp, d1);
  dff_ps ffo (.clk(clk), .pre(reset), .d(d_outp), .q(outp));
endmodule

module fsm_1proc_dataflow (input clk, input reset, input x1, output outp);
  wire q1, q0;
  wire d1 = (q1 ^ q0) | (~q1 & ~q0 & ~x1);
  wire d0 = (q1 ^ q0) | (~q1 & ~q0 &  x1);
  dff_pc ff1 (.clk(clk), .clr(reset), .d(d1),  .q(q1));
  dff_pc ff0 (.clk(clk), .clr(reset), .d(d0),  .q(q0));
  dff_ps ffo (.clk(clk), .pre(reset), .d(~d1), .q(outp));
endmodule

module fsm_1proc_behav (input clk, input reset, input x1, output reg outp);
  reg [1:0] state = 2'b00;
  parameter s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  initial outp = 1'b1;
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      state <= s1;
      outp  <= 1'b1;
    end else begin
      case (state)
        s1: if (x1 == 1'b1) begin state <= s2; outp <= 1'b1; end
            else            begin state <= s3; outp <= 1'b0; end
        s2: begin state <= s4; outp <= 1'b0; end
        s3: begin state <= s4; outp <= 1'b0; end
        s4: begin state <= s1; outp <= 1'b1; end
      endcase
    end
  end
endmodule

module fsm_1proc_behav_dbg (input clk, input reset, input x1, output reg outp, output [1:0] state_dbg);
  reg [1:0] state = 2'b00;
  parameter s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  initial outp = 1'b1;
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      state <= s1;
      outp  <= 1'b1;
    end else begin
      case (state)
        s1: if (x1 == 1'b1) begin state <= s2; outp <= 1'b1; end
            else            begin state <= s3; outp <= 1'b0; end
        s2: begin state <= s4; outp <= 1'b0; end
        s3: begin state <= s4; outp <= 1'b0; end
        s4: begin state <= s1; outp <= 1'b1; end
      endcase
    end
  end
  assign state_dbg = state;
endmodule
