// Example 08: Constrained Randomization
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  typedef enum bit [1:0] {ADD, SUB, AND, OR} op_t;

  class RandTxn;
    randc bit [1:0] tag;
    rand  bit [7:0] a, b;
    rand  op_t      op;
    rand  int unsigned len;
    rand  bit [7:0] data[];

    constraint c_range { a inside {[0:100]}; }
    constraint c_dist  { op dist { ADD := 4, SUB := 2, AND := 1, OR := 1 }; }
    constraint c_impl  { (op == SUB) -> (a >= b); }
    constraint c_len   { len inside {[1:4]}; data.size() == len; }
    constraint c_elems { foreach (data[i]) data[i] < 10; }
    constraint c_order { solve op before a; }

    function void post_randomize();
      if (op == AND) b = b | 8'h01;
    endfunction

    function void show(int idx);
      string ds = "[";
      foreach (data[i]) ds = {ds, $sformatf("%0d%s", data[i], (i < data.size()-1) ? "," : "")};
      ds = {ds, "]"};
      $display("  #%0d | tag=%0d op=%-3s a=%3d b=%3d len=%0d data=%s", idx, tag, op.name(), a, b, len, ds);
    endfunction
  endclass

  RandTxn t;
  int hist[4];
  int ok, dice;

  initial begin
    $display("=== Example 08: Constrained Randomization (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    t = new();
    $display("First 6 constrained-random transactions:");
    for (int i = 1; i <= 6; i++) begin
      if (!t.randomize()) $fatal(1, "randomize failed");
      t.show(i);
    end

    for (int k = 0; k < 4; k++) hist[k] = 0;
    repeat (2000) begin
      if (!t.randomize()) $fatal(1, "randomize failed");
      hist[t.op]++;
    end
    $display("Histogram over 2000 calls:");
    $display("  ADD = %4d (%5.1f%%)  [exp 50.0%%]", hist[ADD], 100.0 * hist[ADD] / 2000.0);
    $display("  SUB = %4d (%5.1f%%)  [exp 25.0%%]", hist[SUB], 100.0 * hist[SUB] / 2000.0);
    $display("  AND = %4d (%5.1f%%)  [exp 12.5%%]", hist[AND], 100.0 * hist[AND] / 2000.0);
    $display("  OR  = %4d (%5.1f%%)  [exp 12.5%%]", hist[OR],  100.0 * hist[OR]  / 2000.0);

    ok = t.randomize() with { op == SUB; a == 50; };
    $display("Inline constraint (op==SUB, a==50): ok=%0d op=%s a=%0d b=%0d", ok, t.op.name(), t.a, t.b);

    t.c_range.constraint_mode(0);
    ok = t.randomize() with { a > 200; };
    $display("c_range OFF, with {a > 200}: ok=%0d a=%0d", ok, t.a);

    t.c_range.constraint_mode(1);
    void'(t.randomize() with { a == 42; });
    ok = t.randomize() with { a > 200; };
    $display("c_range ON,  with {a > 200}: ok=%0d (conflict! t.a stays %0d)", ok, t.a);

    t.a.rand_mode(0);
    t.a = 7;
    ok = t.randomize() with { op == SUB; };
    $display("a.rand_mode(0), a=7, op==SUB: ok=%0d a=%0d b=%0d (0 <= b <= 7)", ok, t.a, t.b);

    void'(std::randomize(dice) with { dice inside {[1:6]}; });
    $display("std::randomize dice = %0d, $urandom_range(1,6) = %0d", dice, $urandom_range(1, 6));
    $finish;
  end
endmodule
