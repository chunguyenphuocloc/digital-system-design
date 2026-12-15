`timescale 1ns/1ps
// top_de10_standard_lab: Lab 8 (Lab Exercises 0, 1, 2, 3, 5) on Terasic DE10-Standard (5CSXFC6D6F31C6)
//   Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module top_de10_standard_lab #(parameter LAB = 0)
                              (input        CLOCK_50,
                               input  [1:0] KEY,
                               input  [9:0] SW,
                               output [9:0] LEDR,
                               output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire        reset, step;
  wire [15:0] half;
  wire [9:0]  leds;
  debounce #(19) dbr (CLOCK_50, ~KEY[0], reset);
  debounce #(19) dbs (CLOCK_50, ~KEY[1], step);

  generate
    if (LAB == 0) begin : g_lab0
      lab0_demo d (SW, half, leds);
    end else if (LAB == 1) begin : g_lab1
      lab1_demo d (step, reset, SW, half, leds);
    end else if (LAB == 2) begin : g_lab2
      lab2_demo d (SW, half, leds);
    end else if (LAB == 3) begin : g_lab3
      lab3_demo d (SW, half, leds);
    end else begin : g_lab5
      lab5_demo d (SW, half, leds);
    end
  endgenerate

  hex7seg h0 (half[3:0],   HEX0);
  hex7seg h1 (half[7:4],   HEX1);
  hex7seg h2 (half[11:8],  HEX2);
  hex7seg h3 (half[15:12], HEX3);
  assign HEX4 = 7'b1111111;
  assign HEX5 = 7'b1111111;
  assign LEDR = leds;
endmodule
