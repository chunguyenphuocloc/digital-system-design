`timescale 1ns/1ps
module tb_seq1010_fsm;
    reg  clk, reset, x;
    wire y_moore, y_mealy;
    reg  [3:0] hist;
    integer i, errors, hits_mealy, hits_moore, seed;

    seq1010_moore u_moore (.clk(clk), .reset(reset), .x(x), .y(y_moore));
    seq1010_mealy u_mealy (.clk(clk), .reset(reset), .x(x), .y(y_mealy));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_seq1010_fsm.vcd");
        $dumpvars(0, tb_seq1010_fsm);
        clk = 0; reset = 1; x = 0; hist = 4'b0000;
        errors = 0; hits_mealy = 0; hits_moore = 0; seed = 32'h20261010;
        #12 reset = 0;

        // First inject explicit overlapping pattern 101010, then 500 random bits
        for (i = 0; i < 506; i = i + 1) begin
            if      (i == 0) x = 1;
            else if (i == 1) x = 0;
            else if (i == 2) x = 1;
            else if (i == 3) x = 0;
            else if (i == 4) x = 1;
            else if (i == 5) x = 0;
            else             x = $random(seed) & 1'b1;

            #1; // check Mealy before rising edge (combinational with current x)
            if (i >= 3) begin
                if (y_mealy !== ({hist[2:0], x} == 4'b1010)) begin
                    $display("FAIL Mealy at bit %0d: hist=%b x=%b y=%b", i, hist, x, y_mealy);
                    errors = errors + 1;
                end
                if (y_mealy) hits_mealy = hits_mealy + 1;
            end

            @(posedge clk);
            hist = {hist[2:0], x};
            #1; // check Moore right after rising edge
            if (i >= 3) begin
                if (y_moore !== (hist == 4'b1010)) begin
                    $display("FAIL Moore at bit %0d: hist=%b y=%b", i, hist, y_moore);
                    errors = errors + 1;
                end
                if (y_moore) hits_moore = hits_moore + 1;
            end
        end
        if (errors == 0)
            $display("PASS tb_seq1010_fsm (506 bits verified; Mealy hits=%0d, Moore hits=%0d)", hits_mealy, hits_moore);
        else
            $display("FAIL tb_seq1010_fsm (%0d errors)", errors);
        $finish;
    end
endmodule
