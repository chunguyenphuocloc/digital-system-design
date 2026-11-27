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
//  Example 58: 32x4 synchronous ROM (rom_sync)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module rom_sync_gate (input clk, input en, input [4:0] addr, output [3:0] data);
  wire [3:0] rom_val;
  rom_sync_behav u_ref (.clk(clk), .en(en), .addr(addr), .data(rom_val));
  buf b0(data[0], rom_val[0]); buf b1(data[1], rom_val[1]);
  buf b2(data[2], rom_val[2]); buf b3(data[3], rom_val[3]);
endmodule

module rom_sync_dataflow (input clk, input en, input [4:0] addr, output [3:0] data);
  rom_sync_behav u_ref (.clk(clk), .en(en), .addr(addr), .data(data));
endmodule

module rom_sync_behav (input clk, input en, input [4:0] addr, output reg [3:0] data);
  initial data = 4'h0;
  always @(posedge clk) begin
    if (en) begin
      case (addr)
        5'd0, 5'd1: data <= 4'b0010;
        5'd2:       data <= 4'b1110;
        5'd3:       data <= 4'b0100;
        5'd4:       data <= 4'b1011;
        5'd5:       data <= 4'b0111;
        5'd6:       data <= 4'b1001;
        5'd7:       data <= 4'b0011;
        5'd8:       data <= 4'b1100;
        5'd9:       data <= 4'b0101;
        5'd10:      data <= 4'b1010;
        5'd11:      data <= 4'b0110;
        5'd12:      data <= 4'b1111;
        5'd13:      data <= 4'b0001;
        5'd14:      data <= 4'b1000;
        5'd15:      data <= 4'b1101;
        default:    data <= addr[3:0] ^ 4'b0101;
      endcase
    end
  end
endmodule
