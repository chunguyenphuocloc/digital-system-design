// Example 10: Functional Coverage
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  typedef enum bit [1:0] {ADD, SUB, AND, OR} op_t;

  class AluTxn;
    rand bit [7:0] a, b;
    rand op_t      op;
    constraint c_corner {
      a dist { 0 := 1, 255 := 1, [1:254] :/ 8 };
      b dist { 0 := 1, 255 := 1, [1:254] :/ 8 };
    }
  endclass

  covergroup alu_cg with function sample(bit [7:0] a, bit [7:0] b, op_t op);
    option.per_instance = 1;
    cp_op : coverpoint op;
    cp_a  : coverpoint a {
      bins zero = {0};
      bins low  = {[1:15]};
      bins mid  = {[16:239]};
      bins high = {[240:254]};
      bins max  = {255};
    }
    cp_b  : coverpoint b {
      bins zero  = {0};
      bins max   = {255};
      bins other = default;
    }
    op_x_a : cross cp_op, cp_a;
  endgroup

  AluTxn t;
  alu_cg cg;

  initial begin
    $display("=== Example 10: Functional Coverage (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    t  = new();
    cg = new();

    for (int n = 1; n <= 400; n++) begin
      if (!t.randomize()) $fatal(1, "randomize failed");
      cg.sample(t.a, t.b, t.op);
      if (n inside {10, 50, 100, 200, 400}) begin
        $display("after %3d random txns | total=%5.1f%% | op=%5.1f%% a=%5.1f%% b=%5.1f%% op_x_a=%5.1f%%",
                 n, cg.get_inst_coverage(), cg.cp_op.get_inst_coverage(),
                 cg.cp_a.get_inst_coverage(), cg.cp_b.get_inst_coverage(),
                 cg.op_x_a.get_inst_coverage());
      end
    end

    // Directed closure for corners 0 and 255
    for (int i = 0; i < 4; i++) begin
      op_t o;
      o = op_t'(i);
      cg.sample(8'd0,   8'd0,   o);
      cg.sample(8'd255, 8'd255, o);
      $display("after directed %-3s (0 & 255) | total=%5.1f%% | a=%5.1f%% b=%5.1f%% op_x_a=%5.1f%%",
               o.name(), cg.get_inst_coverage(), cg.cp_a.get_inst_coverage(),
               cg.cp_b.get_inst_coverage(), cg.op_x_a.get_inst_coverage());
    end
    $finish;
  end
endmodule
