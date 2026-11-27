// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 1: Self-Checking Testbench for All Logic Gates
// Simulates and compares all 3 modeling methods (DF, BH, GL) simultaneously
// ============================================================================

`timescale 1ns / 1ps

module tb_allgate;

    // Testbench Stimulus Signals
    reg a;
    reg b;

    // Outputs from Dataflow Model
    wire df_and, df_or, df_not, df_nand, df_nor, df_xor, df_xnor;

    // Outputs from Behavioral Model
    wire bh_and, bh_or, bh_not, bh_nand, bh_nor, bh_xor, bh_xnor;

    // Outputs from Gate-Level Model
    wire gl_and, gl_or, gl_not, gl_nand, gl_nor, gl_xor, gl_xnor;

    // Instantiate Dataflow Model
    allgate_DF uut_df (
        .a(a), .b(b),
        .yand(df_and), .yor(df_or), .ynot(df_not),
        .ynand(df_nand), .ynor(df_nor), .yxor(df_xor), .yxnor(df_xnor)
    );

    // Instantiate Behavioral Model
    allgate_BH uut_bh (
        .a(a), .b(b),
        .yand(bh_and), .yor(bh_or), .ynot(bh_not),
        .ynand(bh_nand), .ynor(bh_nor), .yxor(bh_xor), .yxnor(bh_xnor)
    );

    // Instantiate Gate-Level Model
    allgate_GL uut_gl (
        .a(a), .b(b),
        .yand(gl_and), .yor(gl_or), .ynot(gl_not),
        .ynand(gl_nand), .ynor(gl_nor), .yxor(gl_xor), .yxnor(gl_xnor)
    );

    integer error_count = 0;
    integer i;

    // Golden Reference Logic Functions
    function [6:0] get_expected(input bit_a, input bit_b);
        reg ref_and, ref_or, ref_not, ref_nand, ref_nor, ref_xor, ref_xnor;
        begin
            ref_and  = bit_a & bit_b;
            ref_or   = bit_a | bit_b;
            ref_not  = ~bit_a;
            ref_nand = ~(bit_a & bit_b);
            ref_nor  = ~(bit_a | bit_b);
            ref_xor  = bit_a ^ bit_b;
            ref_xnor = ~(bit_a ^ bit_b);
            get_expected = {ref_and, ref_or, ref_not, ref_nand, ref_nor, ref_xor, ref_xnor};
        end
    endfunction

    reg [6:0] exp_out;
    wire [6:0] df_bus = {df_and, df_or, df_not, df_nand, df_nor, df_xor, df_xnor};
    wire [6:0] bh_bus = {bh_and, bh_or, bh_not, bh_nand, bh_nor, bh_xor, bh_xnor};
    wire [6:0] gl_bus = {gl_and, gl_or, gl_not, gl_nand, gl_nor, gl_xor, gl_xnor};

    initial begin
        $display("=========================================================================================");
        $display("                   STARTING TESTBENCH FOR EXPERIMENT 1: ALL LOGIC GATES                  ");
        $display("=========================================================================================");
        $display(" TIME | A B | AND OR NOT NAND NOR XOR XNOR | DF Status | BH Status | GL Status");
        $display("-----------------------------------------------------------------------------------------");

        for (i = 0; i < 4; i = i + 1) begin
            {a, b} = i[1:0];
            #20; // Wait 20ns for propagation
            exp_out = get_expected(a, b);

            $display("%5t | %b %b |  %b   %b   %b    %b    %b   %b    %b  |    %s    |    %s    |    %s",
                $time, a, b,
                df_and, df_or, df_not, df_nand, df_nor, df_xor, df_xnor,
                (df_bus === exp_out) ? "PASS" : "FAIL",
                (bh_bus === exp_out) ? "PASS" : "FAIL",
                (gl_bus === exp_out) ? "PASS" : "FAIL"
            );

            if (df_bus !== exp_out) begin
                $display("  [ERROR] Dataflow mismatch at time %t: Exp=%b, Got=%b", $time, exp_out, df_bus);
                error_count = error_count + 1;
            end
            if (bh_bus !== exp_out) begin
                $display("  [ERROR] Behavioral mismatch at time %t: Exp=%b, Got=%b", $time, exp_out, bh_bus);
                error_count = error_count + 1;
            end
            if (gl_bus !== exp_out) begin
                $display("  [ERROR] Gate-level mismatch at time %t: Exp=%b, Got=%b", $time, exp_out, gl_bus);
                error_count = error_count + 1;
            end
        end

        $display("=========================================================================================");
        if (error_count == 0) begin
            $display(">> RESULT: *** ALL 3 MODELS PASSED 100%% OF TEST CASES! ***");
        end else begin
            $display(">> RESULT: FAILED WITH %0d ERROR(S)!", error_count);
        end
        $display("=========================================================================================");
        $stop;
    end

endmodule
