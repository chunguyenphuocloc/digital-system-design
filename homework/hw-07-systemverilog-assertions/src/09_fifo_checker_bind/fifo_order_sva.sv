// Exercise 6.1 solution: data-integrity checker for a FIFO, attached with bind.
// Modelling code keeps the expected data in order; a one-line assertion checks every read.
module fifo_order_sva #(parameter int MAXQ = 16) (
  input logic clk, rst_n, wr_en, rd_en, full, empty,
  input logic [7:0] din, dout
);
  wire do_wr = wr_en && !full;
  wire do_rd = rd_en && !empty;

  // ---- modelling code: a circular buffer of expected values (independent of the DUT depth)
  logic [7:0]  exp_mem [MAXQ];
  int unsigned wr_cnt, rd_cnt;                     // number of accepted writes / reads so far
  logic [7:0]  exp_head;                           // value the next read must return
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin wr_cnt <= 0; rd_cnt <= 0; end
    else begin
      if (do_wr) begin exp_mem[wr_cnt % MAXQ] <= din; wr_cnt <= wr_cnt + 1; end
      if (do_rd) rd_cnt <= rd_cnt + 1;
    end
  assign exp_head = exp_mem[rd_cnt % MAXQ];

  // ---- the assertions
  A_ORDER : assert property (@(posedge clk) disable iff (!rst_n) do_rd |-> dout == exp_head)
              else $error("read #%0d returned %h, expected %h", rd_cnt, dout, exp_head);
  A_UNDER : assert property (@(posedge clk) disable iff (!rst_n) rd_cnt <= wr_cnt)
              else $error("FIFO returned more entries (%0d) than were written (%0d)", rd_cnt, wr_cnt);
  A_MODEL : assert property (@(posedge clk) disable iff (!rst_n) rd_cnt > wr_cnt || wr_cnt - rd_cnt <= MAXQ)
              else $error("checker model overflow: increase MAXQ");
  final if (wr_cnt > rd_cnt) $error("%0d written entries were never read", wr_cnt - rd_cnt);

  int n_ok;
  C_READ  : cover property (@(posedge clk) disable iff (!rst_n) do_rd) n_ok++;
  final $display("A_ORDER: %0d writes, %0d reads checked", wr_cnt, n_ok);
endmodule
