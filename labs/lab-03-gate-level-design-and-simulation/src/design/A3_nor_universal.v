// A3 - NOR is also universal: NOT, OR, AND, NAND and XNOR built from 2-input NOR gates only
`timescale 1ns/1ps
module nor_universal (input a, b,
                      output y_not, y_or, y_and, y_nand, y_xnor);
  wire n_ab, na, nb, x1, x2;
  nor g_not  (y_not, a, a);
  nor g_or_i (n_ab, a, b);
  nor g_or   (y_or, n_ab, n_ab);
  nor g_na   (na, a, a);
  nor g_nb   (nb, b, b);
  nor g_and  (y_and, na, nb);
  nor g_nand (y_nand, y_and, y_and);
  nor g_x1   (x1, a, n_ab);
  nor g_x2   (x2, b, n_ab);
  nor g_xnor (y_xnor, x1, x2);
endmodule
