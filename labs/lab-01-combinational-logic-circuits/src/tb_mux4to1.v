// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 6: Self-Checking Testbench for 4:1 Multiplexer
// Verifies Dataflow, Behavioral, and Structural models against expected behavior
// ============================================================================

`timescale 1ns / 1ps

module tb_mux4to1;

    reg  i0, i1, i2, i3;
    reg  s0, s1;

    wire y_df;
    wire y_bh;
    wire y_stru;

    integer test_case;
    integer errors = 0;
    reg expected_y;

    // Instantiate Dataflow model
    mux41_DF uut_df (
        .i0 (i0),
        .i1 (i1),
        .i2 (i2),
        .i3 (i3),
        .s0 (s0),
        .s1 (s1),
        .y  (y_df)
    );

    // Instantiate Behavioral model
    mux41_BH uut_bh (
        .i0 (i0),
        .i1 (i1),
        .i2 (i2),
        .i3 (i3),
        .s0 (s0),
        .s1 (s1),
        .y  (y_bh)
    );

    // Instantiate Structural model
    mux41_STRU uut_stru (
        .i0 (i0),
        .i1 (i1),
        .i2 (i2),
        .i3 (i3),
        .s0 (s0),
        .s1 (s1),
        .y  (y_stru)
    );

    initial begin
        $display("============================================================================");
        $display("Starting Simulation for Experiment 6: 4:1 Multiplexer");
        $display("Time\t\t{s1,s0}\t{i3,i2,i1,i0}\t|\tExp_Y\ty_df\ty_bh\ty_stru\tStatus");
        $display("============================================================================");

        // Exhaustive test: loop through all combinations of select and data inputs
        // 64 combinations tested
        for (test_case = 0; test_case < 64; test_case = test_case + 1) begin
            {s1, s0, i3, i2, i1, i0} = test_case[5:0];
            #10;

            case ({s1, s0})
                2'b00: expected_y = i0;
                2'b01: expected_y = i1;
                2'b10: expected_y = i2;
                2'b11: expected_y = i3;
            endcase

            if ((y_df !== expected_y) || (y_bh !== expected_y) || (y_stru !== expected_y)) begin
                $display("%4t ns\t%b%b\t%b%b%b%b\t|\t%b\t%b\t%b\t%b\tFAILED",
                         $time, s1, s0, i3, i2, i1, i0, expected_y, y_df, y_bh, y_stru);
                errors = errors + 1;
            end else begin
                // Display first 8 samples and then every 8th sample
                if (test_case < 8 || test_case % 8 == 0) begin
                    $display("%4t ns\t%b%b\t%b%b%b%b\t|\t%b\t%b\t%b\t%b\tPASSED",
                             $time, s1, s0, i3, i2, i1, i0, expected_y, y_df, y_bh, y_stru);
                end
            end
        end

        $display("============================================================================");
        if (errors == 0)
            $display("TEST PASSED: All 64 test vectors passed across all 3 models!");
        else
            $display("TEST FAILED: %0d error(s) detected!", errors);
        $display("============================================================================");
        $finish;
    end

endmodule
