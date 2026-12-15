// Example 12 Interface: fifo_if
`timescale 1ns/1ns
interface fifo_if (input logic clk);
  logic       rst_n;
  logic       wr_en, rd_en;
  logic [7:0] din, dout;
  logic       full, empty;
  logic [2:0] count;

  clocking cb @(posedge clk);
    default input #1 output #1;
    output wr_en, rd_en, din;
    input  dout, full, empty, count;
  endclocking
endinterface
