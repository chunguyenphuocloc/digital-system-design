`timescale 1ns/1ps
// F06: 4x4 Shift-and-Add Multiplier partitioned into Controller + Datapath
// Controller states: IDLE -> ADD -> SHIFT -> (repeat 4 times) -> DONE -> IDLE
module mult4_datapath (
    input        clk,
    input        reset,
    input        load,
    input        add,
    input        shift,
    input  [3:0] a_in,
    input  [3:0] b_in,
    output       b0,
    output       last,
    output [7:0] p
);
  reg [7:0] ra;
  reg [3:0] rb;
  reg [7:0] acc;
  reg [1:0] cnt;

  always @(posedge clk) begin
    if (reset) begin
      ra  <= 8'd0;
      rb  <= 4'd0;
      acc <= 8'd0;
      cnt <= 2'd0;
    end else if (load) begin
      ra  <= {4'd0, a_in};
      rb  <= b_in;
      acc <= 8'd0;
      cnt <= 2'd0;
    end else begin
      if (add) begin
        acc <= acc + ra;
      end
      if (shift) begin
        ra  <= ra << 1;
        rb  <= rb >> 1;
        cnt <= cnt + 2'd1;
      end
    end
  end

  assign b0   = rb[0];
  assign last = (cnt == 2'd3);
  assign p    = acc;
endmodule

module mult4_controller (
    input      clk,
    input      reset,
    input      start,
    input      b0,
    input      last,
    output reg load,
    output reg add,
    output reg shift,
    output     done
);
  localparam [1:0] IDLE  = 2'd0,
                   ADD   = 2'd1,
                   SHIFT = 2'd2,
                   DONE  = 2'd3;

  reg [1:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= IDLE;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      IDLE:    next_state = start ? ADD   : IDLE;
      ADD:     next_state = SHIFT;
      SHIFT:   next_state = last  ? DONE  : ADD;
      DONE:    next_state = IDLE;
      default: next_state = IDLE;
    endcase
  end

  // Block 3: Control and status outputs
  always @(*) begin
    load  = (state == IDLE) && start;
    add   = (state == ADD)  && b0;
    shift = (state == SHIFT);
  end
  assign done = (state == DONE);
endmodule

module mult4 (
    input        clk,
    input        reset,
    input        start,
    input  [3:0] a,
    input  [3:0] b,
    output [7:0] p,
    output       done
);
  wire load, add, shift, b0, last;

  mult4_controller u_ctrl (
      .clk(clk), .reset(reset), .start(start),
      .b0(b0), .last(last),
      .load(load), .add(add), .shift(shift), .done(done)
  );

  mult4_datapath u_dp (
      .clk(clk), .reset(reset),
      .load(load), .add(add), .shift(shift),
      .a_in(a), .b_in(b),
      .b0(b0), .last(last), .p(p)
  );
endmodule
