// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 2: Self-Checking Testbench for Half Adder
// Simulates and verifies Dataflow, Behavioral, and Gate-Level models
// ============================================================================

`timescale 1ns / 1ps

module tb_half_adder;

    reg a;
    reg b;

    wire df_s, df_cout;
    wire bh_s, bh_cout;
    wire gl_s, gl_cout;

    // Instantiate Dataflow Model
    half_adder_DF uut_df (
        .a(a), .b(b),
        .s(df_s), .Cout(df_cout)
    );

    // Instantiate Behavioral Model
    half_adder_BH uut_bh (
        .a(a), .b(b),
        .s(bh_s), .Cout(bh_cout)
    );

    // Instantiate Gate-Level Model
    half_adder_GL uut_gl (
        .a(a), .b(b),
        .s(gl_s), .Cout(gl_cout)
    );

    integer error_count = 0;
    integer i;
    reg exp_s, exp_cout;

    initial begin
        $display("=========================================================================");
        $display("              STARTING TESTBENCH FOR EXPERIMENT 2: HALF ADDER             ");
        $display("=========================================================================");
        $display(" TIME | A B | Exp (S Cout) | DF (S Cout) | BH (S Cout) | GL (S Cout) | Status");
        $display("-------------------------------------------------------------------------");

        for (i = 0; i < 4; i = i + 1) begin
            {a, b} = i[1:0];
            #20;

            // Golden model calculation
            exp_s    = a ^ b;
            exp_cout = a & b;

            $display("%5t | %b %b |      %b    %b   |    %b    %b    |    %b    %b    |    %b    %b    |  %s",
                $time, a, b,
                exp_s, exp_cout,
                df_s, df_cout,
                bh_s, bh_cout,
                gl_s, gl_cout,
                ({df_s, df_cout} === {exp_s, exp_cout} &&
                 {bh_s, bh_cout} === {exp_s, exp_cout} &&
                 {gl_s, gl_cout} === {exp_s, exp_cout}) ? "PASS" : "FAIL"
            );

            if ({df_s, df_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] DF mismatch: Exp={%b,%b}, Got={%b,%b}", exp_s, exp_cout, df_s, df_cout);
                error_count = error_count + 1;
            end
            if ({bh_s, bh_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] BH mismatch: Exp={%b,%b}, Got={%b,%b}", exp_s, exp_cout, bh_s, bh_cout);
                error_count = error_count + 1;
            end
            if ({gl_s, gl_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] GL mismatch: Exp={%b,%b}, Got={%b,%b}", exp_s, exp_cout, gl_s, gl_cout);
                error_count = error_count + 1;
            end
        end

        $display("=========================================================================");
        if (error_count == 0) begin
            $display(">> RESULT: *** HALF ADDER: ALL 3 MODELS PASSED 100%% VERIFICATION! ***");
        end else begin
            $display(">> RESULT: FAILED WITH %0d ERROR(S)!", error_count);
        end
        $display("=========================================================================");
        $stop;
    end

endmodule
