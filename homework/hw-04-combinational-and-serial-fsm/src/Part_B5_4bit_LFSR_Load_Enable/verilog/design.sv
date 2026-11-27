`timescale 1ns/1ps
// DSD Homework 4 - B5: 4-bit LFSR with load and enable
// Student: Chu Nguyen Phuoc Loc
// rst: q = 0001 ; load > en > hold ; shift: q <= {q[2:0], q[3]^q[2]}

// ---- cells_hw4.v : leaf flip-flops allowed in the structural models ----
module dff_r (input wire d, clk, rst, output reg q);   // async reset to 0
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule
module dff_s (input wire d, clk, rst, output reg q);   // async set to 1
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b1; else q <= d;
endmodule

// ---- gate-level 2:1 multiplexer: s = 0 -> a, s = 1 -> b ----
module mux2_g (input wire a, b, s, output wire y);
  wire s_n, t0, t1;
  not g_s  (s_n, s);
  and g_t0 (t0, a, s_n);
  and g_t1 (t1, b, s);
  or  g_y  (y, t0, t1);
endmodule

// ---------------- Structural ----------------
module lfsr4_str (input wire clk, rst, load, en, input wire [3:0] d, output wire [3:0] q);
  wire fb;
  wire [3:0] sh, m, dn;
  xor g_fb (fb, q[3], q[2]);
  buf g_s0 (sh[0], fb);                 // shift-in values
  buf g_s1 (sh[1], q[0]);
  buf g_s2 (sh[2], q[1]);
  buf g_s3 (sh[3], q[2]);
  // level 1: en ? shift : hold      level 2: load ? d : level 1
  mux2_g m0a (q[0], sh[0], en, m[0]);   mux2_g m0b (m[0], d[0], load, dn[0]);
  mux2_g m1a (q[1], sh[1], en, m[1]);   mux2_g m1b (m[1], d[1], load, dn[1]);
  mux2_g m2a (q[2], sh[2], en, m[2]);   mux2_g m2b (m[2], d[2], load, dn[2]);
  mux2_g m3a (q[3], sh[3], en, m[3]);   mux2_g m3b (m[3], d[3], load, dn[3]);
  dff_s  f0 (dn[0], clk, rst, q[0]);    // q0 resets to 1
  dff_r  f1 (dn[1], clk, rst, q[1]);
  dff_r  f2 (dn[2], clk, rst, q[2]);
  dff_r  f3 (dn[3], clk, rst, q[3]);
endmodule

// ---------------- Dataflow: q_next + register block ----------------
module lfsr4_df (input wire clk, rst, load, en, input wire [3:0] d, output wire [3:0] q);
  wire       fb;
  wire [3:0] q_next;
  reg  [3:0] q_reg;
  assign fb     = q_reg[3] ^ q_reg[2];
  assign q_next = load ? d : (en ? {q_reg[2:0], fb} : q_reg);
  always @(posedge clk or posedge rst)
    if (rst) q_reg <= 4'b0001; else q_reg <= q_next;
  assign q = q_reg;
endmodule

// ---------------- Behavioral ----------------
module lfsr4_beh (input wire clk, rst, load, en, input wire [3:0] d, output reg [3:0] q);
  always @(posedge clk or posedge rst) begin
    if (rst)       q <= 4'b0001;
    else if (load) q <= d;
    else if (en)   q <= {q[2:0], q[3] ^ q[2]};
  end
endmodule
