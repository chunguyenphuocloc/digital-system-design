// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Self-Checking Testbench for Full Adder
// Simulates and verifies all implementations:
//   1. Dataflow Model
//   2. Behavioral Model (Case)
//   3. Behavioral Model (If-Else)
//   4. Behavioral Model (Operators)
//   5. Gate-Level Structural Model
// ============================================================================

`timescale 1ns / 1ps

module tb_full_adder;

    reg A;
    reg B;
    reg Cin;

    // Outputs from each implementation
    wire df_s, df_cout;
    wire bh_case_s, bh_case_cout;
    wire bh_ife_s, bh_ife_cout;
    wire bh_op_s, bh_op_cout;
    wire stru_s, stru_cout;

    // 1. Dataflow
    full_adder_DF uut_df (
        .a(A), .b(B), .cin(Cin),
        .S(df_s), .Cout(df_cout)
    );

    // 2. Behavioral (Case)
    full_adder_BH_case uut_case (
        .A(A), .B(B), .Cin(Cin),
        .S(bh_case_s), .Cout(bh_case_cout)
    );

    // 3. Behavioral (If-Else)
    full_adder_BH_ifelse uut_ife (
        .A(A), .B(B), .Cin(Cin),
        .S(bh_ife_s), .Cout(bh_ife_cout)
    );

    // 4. Behavioral (Operators)
    full_adder_BH uut_op (
        .a(A), .b(B), .cin(Cin),
        .sum(bh_op_s), .carry(bh_op_cout)
    );

    // 5. Gate-Level Structural
    full_adder_STRU uut_stru (
        .A(A), .B(B), .Cin(Cin),
        .Sum(stru_s), .Carry(stru_cout)
    );

    integer error_count = 0;
    integer i;
    reg exp_s, exp_cout;

    initial begin
        $display("==========================================================================================================");
        $display("                               STARTING TESTBENCH FOR EXPERIMENT 3: FULL ADDER                            ");
        $display("==========================================================================================================");
        $display(" TIME | A B Cin | Exp(S Cout) | DF(S C) | Case(S C) | IfElse(S C) | Op(S C) | Stru(S C) | All Match");
        $display("----------------------------------------------------------------------------------------------------------");

        for (i = 0; i < 8; i = i + 1) begin
            {A, B, Cin} = i[2:0];
            #20;

            // Golden mathematical addition
            {exp_cout, exp_s} = A + B + Cin;

            $display("%5t | %b %b  %b  |      %b    %b   |   %b   %b  |    %b    %b  |     %b    %b  |   %b  %b  |    %b   %b  |    %s",
                $time, A, B, Cin,
                exp_s, exp_cout,
                df_s, df_cout,
                bh_case_s, bh_case_cout,
                bh_ife_s, bh_ife_cout,
                bh_op_s, bh_op_cout,
                stru_s, stru_cout,
                ({df_s, df_cout} === {exp_s, exp_cout} &&
                 {bh_case_s, bh_case_cout} === {exp_s, exp_cout} &&
                 {bh_ife_s, bh_ife_cout} === {exp_s, exp_cout} &&
                 {bh_op_s, bh_op_cout} === {exp_s, exp_cout} &&
                 {stru_s, stru_cout} === {exp_s, exp_cout}) ? "PASS" : "FAIL"
            );

            if ({df_s, df_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] DF mismatch at %b%b%b: Exp={%b,%b}, Got={%b,%b}", A, B, Cin, exp_s, exp_cout, df_s, df_cout);
                error_count = error_count + 1;
            end
            if ({bh_case_s, bh_case_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] Case mismatch at %b%b%b: Exp={%b,%b}, Got={%b,%b}", A, B, Cin, exp_s, exp_cout, bh_case_s, bh_case_cout);
                error_count = error_count + 1;
            end
            if ({bh_ife_s, bh_ife_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] IfElse mismatch at %b%b%b: Exp={%b,%b}, Got={%b,%b}", A, B, Cin, exp_s, exp_cout, bh_ife_s, bh_ife_cout);
                error_count = error_count + 1;
            end
            if ({bh_op_s, bh_op_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] Op mismatch at %b%b%b: Exp={%b,%b}, Got={%b,%b}", A, B, Cin, exp_s, exp_cout, bh_op_s, bh_op_cout);
                error_count = error_count + 1;
            end
            if ({stru_s, stru_cout} !== {exp_s, exp_cout}) begin
                $display("  [ERROR] Stru mismatch at %b%b%b: Exp={%b,%b}, Got={%b,%b}", A, B, Cin, exp_s, exp_cout, stru_s, stru_cout);
                error_count = error_count + 1;
            end
        end

        $display("==========================================================================================================");
        if (error_count == 0) begin
            $display(">> RESULT: *** FULL ADDER: ALL 5 IMPLEMENTATIONS PASSED 100%% VERIFICATION! ***");
        end else begin
            $display(">> RESULT: FAILED WITH %0d ERROR(S)!", error_count);
        end
        $display("==========================================================================================================");
        $stop;
    end

endmodule
