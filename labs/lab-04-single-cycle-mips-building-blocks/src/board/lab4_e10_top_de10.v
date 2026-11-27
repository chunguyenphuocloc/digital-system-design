`timescale 1ns/1ps
// lab4_e10_top_de10: Experiment 10 - Register file + ALU datapath on DE10-Standard
//   SW[9:7] = alucontrol[2:0] (010: ADD, 110: SUB, 000: AND, 001: OR, 111: SLT)
//   SW[6:4] = rs (source register 1, $0 to $7)
//   SW[3:1] = rt (source register 2, $0 to $7)
//   SW[0]   = rd (destination register: 0 -> $3, 1 -> $4)
//   KEY[0] = execute R[rd] = R[rs] op R[rt]
//   KEY[2] = initialize test registers (R[1] = 5, R[2] = 3)
//   HEX5 = rs register index     HEX4 = rt register index
//   HEX3-0 = ALU result aluout[15:0] (value to be written)
//   LEDR[9:7] = alucontrol       LEDR[0] = zero flag
module lab4_e10_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        exec, init;
  wire [31:0] srca, srcb, aluout, rdval;
  wire        zero;
  wire [4:0]  dest_rd = SW[0] ? 5'd4 : 5'd3;

  key_pulse kp0 (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(exec), .pressed());
  key_pulse kp2 (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(init), .pressed());

  // Initialization sequence counter: loads R[1]=5, R[2]=3
  reg [1:0] init_step = 2'd0;
  reg       init_we   = 1'b0;
  reg [4:0] init_dest = 5'd0;
  reg [31:0] init_data = 32'd0;

  always @(posedge CLOCK_50) begin
    if (init) begin
      init_step <= 2'd1;
      init_we   <= 1'b1;
      init_dest <= 5'd1;
      init_data <= 32'd5;
    end else if (init_step == 2'd1) begin
      init_step <= 2'd2;
      init_we   <= 1'b1;
      init_dest <= 5'd2;
      init_data <= 32'd3;
    end else begin
      init_step <= 2'd0;
      init_we   <= 1'b0;
    end
  end

  wire [4:0]  actual_rd  = init_we ? init_dest : dest_rd;
  wire        actual_we  = exec | init_we;
  wire        load_mode  = init_we;

  rtype_dp dp (
      .clk(CLOCK_50),
      .we(actual_we),
      .load(load_mode),
      .rs({2'b00, SW[6:4]}),
      .rt({2'b00, SW[3:1]}),
      .rd(actual_rd),
      .alucontrol(SW[9:7]),
      .imm(init_data),
      .srca(srca),
      .srcb(srcb),
      .aluout(aluout),
      .rdval(rdval),
      .zero(zero)
  );

  assign LEDR = {SW[9:7], 5'b0, actual_we, zero};

  hex7seg h5 (.hex({1'b0, SW[6:4]}), .seg(HEX5)); // rs index
  hex7seg h4 (.hex({1'b0, SW[3:1]}), .seg(HEX4)); // rt index
  hex7seg h3 (.hex(aluout[15:12]),   .seg(HEX3));
  hex7seg h2 (.hex(aluout[11:8]),    .seg(HEX2));
  hex7seg h1 (.hex(aluout[7:4]),     .seg(HEX1));
  hex7seg h0 (.hex(aluout[3:0]),     .seg(HEX0));
endmodule
