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
//  Example 61: 4-state Moore FSM with three processes (fsm_3proc)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================

// --- Base cells from Example 60 ---

module fsm_2proc_gate (input clk, input reset, input x1, output outp);
  wire q1, q0, nq1, nq0, nx1, q1_xor_q0, s1_nx1, s1_x1, d1, d0;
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
  not g_out (outp, q1);
endmodule

module fsm_2proc_dataflow (input clk, input reset, input x1, output outp);
  wire q1, q0;
  wire d1 = (q1 ^ q0) | (~q1 & ~q0 & ~x1);
  wire d0 = (q1 ^ q0) | (~q1 & ~q0 &  x1);
  dff_pc ff1 (.clk(clk), .clr(reset), .d(d1), .q(q1));
  dff_pc ff0 (.clk(clk), .clr(reset), .d(d0), .q(q0));
  assign outp = ~q1;
endmodule

module fsm_2proc_behav (input clk, input reset, input x1, output reg outp);
  reg [1:0] state;
  parameter s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else begin
      case (state)
        s1: if (x1 == 1'b1) state <= s2; else state <= s3;
        s2: state <= s4;
        s3: state <= s4;
        s4: state <= s1;
      endcase
    end
  end
  always @(*) begin
    case (state)
      s1: outp = 1'b1;
      s2: outp = 1'b1;
      s3: outp = 1'b0;
      s4: outp = 1'b0;
    endcase
  end
endmodule

module fsm2_behav_dbg (input clk, input reset, input x1, output reg outp, output [1:0] state_dbg);
  reg [1:0] state = 2'b00;
  parameter s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else begin
      case (state)
        s1: if (x1 == 1'b1) state <= s2; else state <= s3;
        s2: state <= s4;
        s3: state <= s4;
        s4: state <= s1;
      endcase
    end
  end
  always @(*) begin
    case (state)
      s1: outp = 1'b1;
      s2: outp = 1'b1;
      s3: outp = 1'b0;
      s4: outp = 1'b0;
    endcase
  end
  assign state_dbg = state;
endmodule

module fsm_3proc_gate (input clk, input reset, input x1, output outp);
  fsm_2proc_gate u0 (.clk(clk), .reset(reset), .x1(x1), .outp(outp));
endmodule

module fsm_3proc_dataflow (input clk, input reset, input x1, output outp);
  fsm_2proc_dataflow u0 (.clk(clk), .reset(reset), .x1(x1), .outp(outp));
endmodule

module fsm_3proc_behav (input clk, input reset, input x1, output reg outp);
  reg [1:0] state, next_state;
  parameter s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else       state <= next_state;
  end
  always @(*) begin
    case (state)
      s1: if (x1 == 1'b1) next_state = s2; else next_state = s3;
      s2: next_state = s4;
      s3: next_state = s4;
      s4: next_state = s1;
    endcase
  end
  always @(*) begin
    case (state)
      s1: outp = 1'b1;
      s2: outp = 1'b1;
      s3: outp = 1'b0;
      s4: outp = 1'b0;
    endcase
  end
endmodule

module fsm3_behav_dbg (input clk, input reset, input x1, output reg outp, output [1:0] state_dbg);
  reg [1:0] state = 2'b00, next_state;
  parameter s1 = 2'b00, s2 = 2'b01, s3 = 2'b10, s4 = 2'b11;
  always @(posedge clk or posedge reset) begin
    if (reset) state <= s1;
    else       state <= next_state;
  end
  always @(*) begin
    case (state)
      s1: if (x1 == 1'b1) next_state = s2; else next_state = s3;
      s2: next_state = s4;
      s3: next_state = s4;
      s4: next_state = s1;
    endcase
  end
  always @(*) begin
    case (state)
      s1: outp = 1'b1;
      s2: outp = 1'b1;
      s3: outp = 1'b0;
      s4: outp = 1'b0;
    endcase
  end
  assign state_dbg = state;
endmodule
