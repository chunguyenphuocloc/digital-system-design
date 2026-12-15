// Example 11: assume, assert, cover, $assertoff/$asserton & assert final
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module rr_arbiter (
  input  logic       clk, rst_n,
  input  logic [1:0] req,
  output logic [1:0] gnt
);
  logic last;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      gnt  <= 2'b00;
      last <= 1'b0;
    end else begin
      if (req == 2'b11) begin
        if (last == 1'b0) begin gnt <= 2'b10; last <= 1'b1; end
        else              begin gnt <= 2'b01; last <= 1'b0; end
      end else begin
        gnt <= req;
        if (req == 2'b01) last <= 1'b0;
        else if (req == 2'b10) last <= 1'b1;
      end
    end
  end
endmodule

module tb;
  logic       clk = 0, rst_n = 0;
  logic [1:0] req = 2'b00, gnt;
  int         cov_both = 0, errs = 0;
  always #5 clk = ~clk;

  rr_arbiter dut (.*);

  default clocking @(posedge clk); endclocking
  default disable iff (!rst_n);

  M_REQ_HOLD : assume property (req[0] && !gnt[0] |=> req[0])
                 else begin errs++; $error("assume: req[0] dropped without grant"); end
  A_MUTEX    : assert property ($onehot0(gnt))
                 else begin errs++; $error("A_MUTEX: both grants high gnt=%b", gnt); end
  A_GNT_REQ  : assert property ((gnt & ~$past(req)) == 2'b00)
                 else begin errs++; $error("A_GNT_REQ: gnt=%b without past req=%b", gnt, $past(req)); end
  A_FAIR     : assert property (req == 2'b11 ##1 req == 2'b11 |=> gnt != $past(gnt))
                 else begin errs++; $error("A_FAIR: arbiter did not alternate gnt=%b", gnt); end
  C_BOTH     : cover  property (req == 2'b11 ##1 gnt[1] ##1 gnt[0]) cov_both++;

  always_comb A_DEFER: assert final (!(gnt[0] && gnt[1]))
    else $error("A_DEFER: simultaneous grants");

  logic hold_req0 = 1'b0;
  always @(posedge clk) begin
    // Capture the exact pre-edge condition M_REQ_HOLD samples
    hold_req0 <= rst_n && req[0] && !gnt[0];
  end

  task automatic random_req();
    logic [1:0] nxt;
    @(negedge clk);
    nxt = 2'($urandom());
    // Obey M_REQ_HOLD: if req[0] was 1 and not granted at the preceding posedge, keep req[0]=1
    // Q1: removed req[0] hold -> violates M_REQ_HOLD!
    req = nxt;
  endtask

  initial begin
    $display("=== Example 11: assume, assert, cover & control (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    rst_n = 0; req = 2'b00;
    repeat (2) @(negedge clk);
    rst_n = 1;

    // Directed both-request burst to ensure C_BOTH hits
    @(negedge clk) req = 2'b11;
    repeat (4) @(negedge clk);

    repeat (20) random_req();
    $assertoff(0, tb.A_FAIR);
    repeat (10) random_req();
    $asserton(0, tb.A_FAIR);
    repeat (20) random_req();

    $display("SUMMARY: C_BOTH hits=%0d assertion/assume errors=%0d -> %s",
             cov_both, errs, (errs == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
