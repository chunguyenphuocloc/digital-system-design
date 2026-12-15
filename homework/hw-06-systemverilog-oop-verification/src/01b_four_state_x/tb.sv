// Example 01b: Four-State Values X and Z
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ps
module tb;
  logic [3:0] l4;
  bit   [3:0] b4;
  logic       en, d;
  wire        bus;

  assign bus = en ? d : 1'bz;

  initial begin
    $display("=== Example 01b: Four-State Values X and Z (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    $display("default init: l4 = %b (logic), b4 = %b (bit)", l4, b4);

    l4 = 4'b10xz;
    b4 = l4;
    $display("after l4 = 4'b10xz; b4 = l4 -> l4 = %b, b4 = %b", l4, b4);

    $display("l4 + 1       = %b", l4 + 4'd1);
    $display("l4 & 4'b0000 = %b", l4 & 4'b0000);
    $display("(l4 ==  4'b10xz) = %b", (l4 ==  4'b10xz));
    $display("(l4 === 4'b10xz) = %b", (l4 === 4'b10xz));

    if (l4 == 4'b1000)
      $display("if (l4 == 4'b1000) -> THEN branch");
    else
      $display("if (l4 == 4'b1000) -> ELSE branch (X treated as false!)");

    en = 1'b0; d = 1'b1; #1;
    $display("tri-state en=0 -> bus = %b", bus);
    en = 1'b1; d = 1'b1; #1;
    $display("tri-state en=1 -> bus = %b", bus);

    $display("$isunknown(l4) = %0d, $isunknown(b4) = %0d", $isunknown(l4), $isunknown(b4));
    $finish;
  end
endmodule
