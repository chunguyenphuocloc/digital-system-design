// Example 09 Checker: Separate SVA Checker Module Attached via bind
`timescale 1ns/1ns
module fifo_sva #(parameter int DEPTH = 4) (
  input logic       clk, rst_n, wr_en, rd_en, full, empty,
  input logic [2:0] count
);
  default clocking @(posedge clk); endclocking
  default disable iff (!rst_n);

  int n_full = 0, n_fill = 0, n_wr_full = 0, n_rd_empty = 0, n_simul = 0;

  A_COUNT_MAX : assert property (count <= 3'(DEPTH))
                  else $error("A_COUNT_MAX: count %0d > DEPTH %0d", count, DEPTH);
  A_FULL      : assert property (full  == (count == 3'(DEPTH)))
                  else $error("A_FULL: full=%b wrong (count=%0d)", full, count);
  A_EMPTY     : assert property (empty == (count == 3'd0))
                  else $error("A_EMPTY: empty=%b wrong (count=%0d)", empty, count);
  A_NOT_BOTH  : assert property (!(full && empty))
                  else $error("A_NOT_BOTH: both full and empty high");
  A_INC       : assert property (wr_en && !full && !rd_en |=> count == 3'($past(count) + 1))
                  else $error("A_INC: count=%0d after write from %0d", count, $past(count));
  A_DEC       : assert property (rd_en && !empty && !wr_en |=> count == 3'($past(count) - 1))
                  else $error("A_DEC: count=%0d after read from %0d", count, $past(count));
  A_HOLD_FULL : assert property (full && wr_en && !rd_en |=> full)
                  else $error("A_HOLD_FULL: full dropped while writing full FIFO");
  A_NO_X      : assert property (!$isunknown({full, empty, count}))
                  else $error("A_NO_X: X/Z on control signals");

  C_FULL      : cover property ($rose(full))                            n_full++;
  C_FILL      : cover property (empty ##1 (!empty)[*3] ##1 full)        n_fill++;
  C_WR_FULL   : cover property (full && wr_en)                          n_wr_full++;
  C_RD_EMPTY  : cover property (empty && rd_en)                         n_rd_empty++;
  C_SIMUL     : cover property (wr_en && rd_en && !full && !empty)      n_simul++;

  final $display("COVER: full reached %0d, fast fill %0d, wr_full %0d, rd_empty %0d, simul %0d",
                 n_full, n_fill, n_wr_full, n_rd_empty, n_simul);
endmodule
