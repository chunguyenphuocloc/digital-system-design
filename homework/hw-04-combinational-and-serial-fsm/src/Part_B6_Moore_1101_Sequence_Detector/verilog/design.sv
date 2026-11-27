`timescale 1ns/1ps
// DSD Homework 4 - B6: Moore "1101" sequence detector (overlapping)
// Student: Chu Nguyen Phuoc Loc

// ---- cells_hw4.v : leaf flip-flops allowed in the structural models ----
module dff_r (input wire d, clk, rst, output reg q);   // async reset to 0
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule
module dff_s (input wire d, clk, rst, output reg q);   // async set to 1
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b1; else q <= d;
endmodule

// ---------------- Structural: one-hot, 5 flip-flops ----------------
// n0 = x'(s0+s1+s3+s4)  n1 = x s0  n2 = x(s1+s2+s4)  n3 = x' s2  n4 = x s3  z = s4
module det1101_str (input wire clk, rst, x, output wire z);
  wire [4:0] s;
  wire [4:0] n;
  wire x_n, o0, o2;
  not g_x  (x_n, x);
  or  g_o0 (o0, s[0], s[1], s[3], s[4]);
  and g_n0 (n[0], x_n, o0);
  and g_n1 (n[1], x, s[0]);
  or  g_o2 (o2, s[1], s[2], s[4]);
  and g_n2 (n[2], x, o2);
  and g_n3 (n[3], x_n, s[2]);
  and g_n4 (n[4], x, s[3]);
  dff_s f0 (n[0], clk, rst, s[0]);      // S0 is the reset state
  dff_r f1 (n[1], clk, rst, s[1]);
  dff_r f2 (n[2], clk, rst, s[2]);
  dff_r f3 (n[3], clk, rst, s[3]);
  dff_r f4 (n[4], clk, rst, s[4]);
  buf  g_z (z, s[4]);                   // Moore output
endmodule

// ---------------- Dataflow: binary code S0=000 ... S4=100 ----------------
module det1101_df (input wire clk, rst, x, output wire z);
  reg  [2:0] cs;
  wire [2:0] ns;
  assign ns = (cs == 3'd0) ? (x ? 3'd1 : 3'd0) :
              (cs == 3'd1) ? (x ? 3'd2 : 3'd0) :
              (cs == 3'd2) ? (x ? 3'd2 : 3'd3) :
              (cs == 3'd3) ? (x ? 3'd4 : 3'd0) :
              (cs == 3'd4) ? (x ? 3'd2 : 3'd0) : 3'd0;
  assign z = (cs == 3'd4);
  always @(posedge clk or posedge rst)
    if (rst) cs <= 3'd0; else cs <= ns;
endmodule

// ---------------- Behavioral: state register + next-state case ----------------
module det1101_beh (input wire clk, rst, x, output reg z);
  localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
  reg [2:0] state, nstate;

  always @(posedge clk or posedge rst) begin      // state register
    if (rst) state <= S0;
    else     state <= nstate;
  end

  always @(*) begin                               // next state + Moore output
    nstate = S0;
    z      = 1'b0;
    case (state)
      S0:      nstate = x ? S1 : S0;
      S1:      nstate = x ? S2 : S0;
      S2:      nstate = x ? S2 : S3;
      S3:      nstate = x ? S4 : S0;
      S4:      begin nstate = x ? S2 : S0; z = 1'b1; end
      default: nstate = S0;
    endcase
  end
endmodule
