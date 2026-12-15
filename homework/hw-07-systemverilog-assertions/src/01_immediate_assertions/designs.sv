// Example 01 Designs: 5 combinational blocks (+define+BUG returns 8'hFF for ALU op=5)
module inv1 (input logic a, output logic y);
  assign y = ~a;
endmodule

module mux2 (input logic a, b, sel, output logic y);
  assign y = sel ? b : a;
endmodule

module adder4 (input logic [3:0] a, b, output logic [4:0] sum);
  assign sum = {1'b0, a} + {1'b0, b};
endmodule

module comp4 (input logic [3:0] a, b, output logic eq, gt, lt);
  assign eq = (a == b);
  assign gt = (a >  b);
  assign lt = (a <  b);
endmodule

module alu8 (input logic [7:0] a, b, input logic [2:0] op, output logic [7:0] r);
  always_comb begin
    case (op)
      3'd0: r = a + b;
      3'd1: r = a - b;
      3'd2: r = a & b;
      3'd3: r = a | b;
      3'd4: r = a ^ b;
`ifdef BUG
      3'd5: r = 8'hFF;  // BUG: undefined opcode 5 should return 0, returns 8'hFF
`endif
      default: r = 8'h00;
    endcase
  end
endmodule
