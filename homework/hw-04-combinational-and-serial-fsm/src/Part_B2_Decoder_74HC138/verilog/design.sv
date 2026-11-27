`timescale 1ns/1ps
// DSD Homework 4 - B2: 74HC138 3-to-8 decoder with enables
// Student: Chu Nguyen Phuoc Loc
// EN = g1 . g2a_n' . g2b_n' ;  y_n[i] = (EN . m_i)'

// ---------------- Structural: AND3 for EN, one NAND4 per output ----------------
module dec138_str (input wire [2:0] a, input wire g1, g2a_n, g2b_n,
                   output wire [7:0] y_n);
  wire a0_n, a1_n, a2_n, g2a, g2b, en;
  not g_a0 (a0_n, a[0]);
  not g_a1 (a1_n, a[1]);
  not g_a2 (a2_n, a[2]);
  not g_ga (g2a, g2a_n);
  not g_gb (g2b, g2b_n);
  and g_en (en, g1, g2a, g2b);
  nand g_y0 (y_n[0], en, a2_n,  a1_n,  a0_n);
  nand g_y1 (y_n[1], en, a2_n,  a1_n,  a[0]);
  nand g_y2 (y_n[2], en, a2_n,  a[1],  a0_n);
  nand g_y3 (y_n[3], en, a2_n,  a[1],  a[0]);
  nand g_y4 (y_n[4], en, a[2],  a1_n,  a0_n);
  nand g_y5 (y_n[5], en, a[2],  a1_n,  a[0]);
  nand g_y6 (y_n[6], en, a[2],  a[1],  a0_n);
  nand g_y7 (y_n[7], en, a[2],  a[1],  a[0]);
endmodule

// ---------------- Dataflow ----------------
module dec138_df (input wire [2:0] a, input wire g1, g2a_n, g2b_n,
                  output wire [7:0] y_n);
  wire en;
  assign en  = g1 & ~g2a_n & ~g2b_n;
  assign y_n = en ? ~(8'b1 << a) : 8'hFF;
endmodule

// ---------------- Behavioral ----------------
module dec138_beh (input wire [2:0] a, input wire g1, g2a_n, g2b_n,
                   output reg [7:0] y_n);
  always @(*) begin
    if (g1 && !g2a_n && !g2b_n) begin
      case (a)
        3'd0:    y_n = 8'b1111_1110;
        3'd1:    y_n = 8'b1111_1101;
        3'd2:    y_n = 8'b1111_1011;
        3'd3:    y_n = 8'b1111_0111;
        3'd4:    y_n = 8'b1110_1111;
        3'd5:    y_n = 8'b1101_1111;
        3'd6:    y_n = 8'b1011_1111;
        default: y_n = 8'b0111_1111;   // 3'd7
      endcase
    end else
      y_n = 8'hFF;
  end
endmodule
