// Example 04 Interface: add_if with Clocking Block & Modports
`timescale 1ns/1ps
interface add_if (input logic clk);
  logic       rst_n;
  logic       in_valid;
  logic [7:0] a, b;
  logic [8:0] sum;
  logic       out_valid;

  clocking cb @(posedge clk);
    default input #1ns output #2ns;
    output in_valid, a, b;
    input  sum, out_valid;
  endclocking

  modport DUT (input clk, rst_n, in_valid, a, b, output sum, out_valid);
  modport TB  (clocking cb, output rst_n);
endinterface
