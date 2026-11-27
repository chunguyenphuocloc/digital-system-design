// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 5: Self-Checking Testbench for 2:1 Multiplexer
// Verifies Dataflow, Behavioral, and Structural models against expected truth table
// ============================================================================

`timescale 1ns / 1ps

module tb_mux2to1;

    reg  i0;
    reg  i1;
    reg  sel;

    wire y_df;
    wire y_bh;
    wire y_gl;

    integer i;
    integer errors = 0;
    reg expected_y;

    // Instantiate all 3 models
    mux21_DF uut_df (
        .i0  (i0),
        .i1  (i1),
        .sel (sel),
        .y   (y_df)
    );

    mux21_BH uut_bh (
        .i0  (i0),
        .i1  (i1),
        .sel (sel),
        .y   (y_bh)
    );

    mux21_GL uut_gl (
        .i0  (i0),
        .i1  (i1),
        .sel (sel),
        .y   (y_gl)
    );

    initial begin
        $display("============================================================================");
        $display("Starting Simulation for Experiment 5: 2:1 Multiplexer");
        $display("Time\t\tsel\ti0\ti1\t|\tExp_Y\ty_df\ty_bh\ty_gl\tStatus");
        $display("============================================================================");

        // Test all 8 possible combinations of (sel, i0, i1)
        for (i = 0; i < 8; i = i + 1) begin
            {sel, i1, i0} = i[2:0];
            #10;
            expected_y = sel ? i1 : i0;

            if ((y_df !== expected_y) || (y_bh !== expected_y) || (y_gl !== expected_y)) begin
                $display("%4t ns\t%b\t%b\t%b\t|\t%b\t%b\t%b\t%b\tFAILED",
                         $time, sel, i0, i1, expected_y, y_df, y_bh, y_gl);
                errors = errors + 1;
            end else begin
                $display("%4t ns\t%b\t%b\t%b\t|\t%b\t%b\t%b\t%b\tPASSED",
                         $time, sel, i0, i1, expected_y, y_df, y_bh, y_gl);
            end
        end

        $display("============================================================================");
        if (errors == 0)
            $display("TEST PASSED: All 8 test cases matched across all 3 models!");
        else
            $display("TEST FAILED: %0d error(s) detected!", errors);
        $display("============================================================================");
        $finish;
    end

endmodule
