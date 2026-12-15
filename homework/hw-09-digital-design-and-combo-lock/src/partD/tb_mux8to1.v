`timescale 1ns/1ps
module tb_mux8to1;
    reg  [7:0] d;
    reg  [2:0] s;
    wire       y_case, y_tree;
    integer i, errors;

    mux8_case u_case (.d(d), .s(s), .y(y_case));
    mux8_tree u_tree (.d(d), .s(s), .y(y_tree));

    initial begin
        errors = 0;
        for (i = 0; i < 2048; i = i + 1) begin
            {s, d} = i[10:0];
            #1;
            if (y_case !== d[s] || y_tree !== d[s] || y_case !== y_tree) begin
                $display("FAIL i=%0d s=%0d d=%b: case=%b tree=%b exp=%b", i, s, d, y_case, y_tree, d[s]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("PASS tb_mux8to1 (2048/2048 input combinations verified)");
        else             $display("FAIL tb_mux8to1 (%0d errors)", errors);
        $finish;
    end
endmodule
