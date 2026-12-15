// Example 01 TB: Immediate Assertions
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic       a, b, sel, y_inv, y_mux;
  logic [3:0] x4, y4;
  logic [4:0] sum5;
  logic       eq, gt, lt;
  logic [7:0] p, q, r;
  logic [2:0] op;
  int         checks = 0, errors = 0;

  inv1   u_inv (.a(a), .y(y_inv));
  mux2   u_mux (.a(a), .b(b), .sel(sel), .y(y_mux));
  adder4 u_add (.a(x4), .b(y4), .sum(sum5));
  comp4  u_cmp (.a(x4), .b(y4), .eq(eq), .gt(gt), .lt(lt));
  alu8   u_alu (.a(p), .b(q), .op(op), .r(r));

  function automatic logic [7:0] alu_ref(logic [7:0] pa, pb, logic [2:0] opc);
    case (opc)
      3'd0:    return pa + pb;
      3'd1:    return pa - pb;
      3'd2:    return pa & pb;
      3'd3:    return pa | pb;
      3'd4:    return pa ^ pb;
      default: return 8'h00;
    endcase
  endfunction

  initial begin
    $display("=== Example 01: Immediate Assertions (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    // 1. Exhaustive inverter + 2:1 mux: 8 x 2 = 16 checks
    for (int i = 0; i < 8; i++) begin
      {a, b, sel} = 3'(i); #1;
      INV: assert (y_inv === ~a) else begin errors++; $error("inverter: a=%b y=%b", a, y_inv); end
      MUX: assert (y_mux === (sel ? b : a)) else begin errors++; $error("mux: a=%b b=%b sel=%b y=%b", a, b, sel, y_mux); end
      checks += 2;
    end
    // 2. Exhaustive 4-bit adder + comparator: 16 x 16 x 2 = 512 checks
    for (int i = 0; i < 16; i++) begin
      for (int j = 0; j < 16; j++) begin
        x4 = 4'(i); y4 = 4'(j); #1;
        ADD: assert (sum5 === 5'(i + j)) else begin errors++; $error("adder: %0d+%0d=%0d", i, j, sum5); end
        CMP: assert ($onehot({eq, gt, lt}) && eq == (i == j) && gt == (i > j))
             else begin errors++; $error("comp: %0d vs %0d eq=%b gt=%b lt=%b", i, j, eq, gt, lt); end
        checks += 2;
      end
    end
    // 3. Random ALU: 200 checks
    for (int k = 0; k < 200; k++) begin
      p = 8'($urandom()); q = 8'($urandom()); op = 3'($urandom()); #1;
      ALU: assert (r === alu_ref(p, q, op)) checks++;
           else begin errors++; $fatal(1, "alu op=%0d p=%0d q=%0d r=%0d exp=%0d", op, p, q, r, alu_ref(p, q, op)); end
    end
    // Severity levels
    a = 1'b1; #1;
    assert (y_inv == 0) $info("info: inverter output is 0 as expected");
    assert (checks > 500) else $warning("only %0d checks were done", checks);

    $display("TOTAL: checks=%0d errors=%0d -> %s", checks, errors, (errors == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
