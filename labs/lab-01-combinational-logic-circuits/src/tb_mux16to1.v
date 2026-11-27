// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 7: Self-Checking Testbench for 16:1 Structural Multiplexer
// Verifies all 16 select channels against each bit of the 16-bit input bus
// ============================================================================

`timescale 1ns / 1ps

module tb_mux16to1;

    reg  [15:0] in;
    reg  [3:0]  sel;
    wire        y;

    integer i;
    integer errors = 0;
    reg expected_y;

    // Instantiate 16:1 Structural Multiplexer
    mux16to1_STRU uut (
        .in  (in),
        .sel (sel),
        .y   (y)
    );

    initial begin
        $display("============================================================================");
        $display("Starting Simulation for Experiment 7: 16:1 Structural Multiplexer");
        $display("Time\t\tsel (dec)\tsel (bin)\tin[15:0]\t\tExp_Y\ty\tStatus");
        $display("============================================================================");

        // Test 1: Walking 1s across the 16 inputs
        // Channel i has in[i]=1, all other inputs 0. Then sel sweeps 0..15.
        // For sel==i, y must be 1. For sel!=i, y must be 0.
        for (i = 0; i < 16; i = i + 1) begin
            in = (16'b1 << i);
            sel = i[3:0];
            #10;
            expected_y = in[sel];

            if (y !== expected_y) begin
                $display("%4t ns\tCh %2d\t\t%4b\t\t%16b\t%b\t%b\tFAILED",
                         $time, i, sel, in, expected_y, y);
                errors = errors + 1;
            end else begin
                $display("%4t ns\tCh %2d\t\t%4b\t\t%16b\t%b\t%b\tPASSED",
                         $time, i, sel, in, expected_y, y);
            end
        end

        // Test 2: Walking 0s (active low test) across the 16 inputs
        for (i = 0; i < 16; i = i + 1) begin
            in = ~(16'b1 << i);
            sel = i[3:0];
            #10;
            expected_y = in[sel]; // Should be 0 when sel == i

            if (y !== expected_y) begin
                $display("%4t ns\tCh %2d (inv)\t%4b\t\t%16b\t%b\t%b\tFAILED",
                         $time, i, sel, in, expected_y, y);
                errors = errors + 1;
            end
        end

        $display("============================================================================");
        if (errors == 0)
            $display("TEST PASSED: All 32 test cycles verified perfectly for 16:1 MUX!");
        else
            $display("TEST FAILED: %0d error(s) detected!", errors);
        $display("============================================================================");
        $finish;
    end

endmodule
