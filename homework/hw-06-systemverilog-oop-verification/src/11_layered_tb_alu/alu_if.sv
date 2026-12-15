// Example 11 Interface: alu_if
`timescale 1ns/1ns
interface alu_if (input logic clk);
  logic       rst_n;
  logic       valid_in;
  logic [1:0] op;
  logic [7:0] a, b;
  logic       valid_out;
  logic [8:0] result;

  clocking drv_cb @(posedge clk);
    default input #1 output #1;
    output valid_in, op, a, b;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1;
    input valid_in, op, a, b, valid_out, result;
  endclocking
endinterface
