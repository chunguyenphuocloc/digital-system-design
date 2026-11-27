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
//  Example 54: Dual-port RAM 32x4 (two independent clocks) (dpram_2clk)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module dpram_2clk_gate (input clka, input clkb, input wea, input enb,
                        input [4:0] addra, input [4:0] addrb, input [3:0] dia,
                        output [3:0] doa, output [3:0] dob);
  reg [3:0] RAM [0:31];
  reg [3:0] doa_r = 4'h0, dob_r = 4'h0;
  integer k;
  initial for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  always @(posedge clka) begin
    if (wea) RAM[addra] <= dia;
    doa_r <= RAM[addra];
  end
  always @(posedge clkb) begin
    if (enb) dob_r <= RAM[addrb];
  end
  assign doa = doa_r;
  assign dob = dob_r;
endmodule

module dpram_2clk_dataflow (input clka, input clkb, input wea, input enb,
                            input [4:0] addra, input [4:0] addrb, input [3:0] dia,
                            output [3:0] doa, output [3:0] dob);
  dpram_2clk_gate u0 (.clka(clka), .clkb(clkb), .wea(wea), .enb(enb),
                      .addra(addra), .addrb(addrb), .dia(dia), .doa(doa), .dob(dob));
endmodule

module dpram_2clk_behav (input clka, input clkb, input wea, input enb,
                         input [4:0] addra, input [4:0] addrb, input [3:0] dia,
                         output reg [3:0] doa, output reg [3:0] dob);
  reg [3:0] RAM [0:31];
  integer k;
  initial begin
    doa = 4'h0; dob = 4'h0;
    for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  end
  always @(posedge clka) begin
    if (wea) RAM[addra] <= dia;
    doa <= RAM[addra];
  end
  always @(posedge clkb) begin
    if (enb) dob <= RAM[addrb];
  end
endmodule
