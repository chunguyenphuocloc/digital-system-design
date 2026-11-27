// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 4: Self-Checking Testbench for 4-Bit Ripple Carry Adder
// Simulates and verifies:
//   1. Structural Model (four_bit_adder_STRU)
//   2. Dataflow Model (Four_bit_Adder_DF)
//   3. Behavioral Model (four_bit_adder_BH)
// Exhaustively tests all 512 combinations of {Cin, B, A}
// ============================================================================

`timescale 1ns / 1ps

module tb_four_bit_adder;

    reg  [3:0] A;
    reg  [3:0] B;
    reg        Cin;

    // Outputs from each implementation
    wire [3:0] stru_s;
    wire       stru_cout;

    wire [3:0] df_s;
    wire       df_cout;

    wire [3:0] bh_s;
    wire       bh_cout;

    // 1. Structural
    four_bit_adder_STRU uut_stru (
        .cin(Cin), .a(A), .b(B),
        .s(stru_s), .cout(stru_cout)
    );

    // 2. Dataflow
    Four_bit_Adder_DF uut_df (
        .A(A), .B(B), .Cin(Cin),
        .Sum(df_s), .Cout(df_cout)
    );

    // 3. Behavioral
    four_bit_adder_BH uut_bh (
        .A(A), .B(B), .Cin(Cin),
        .Sum(bh_s), .Cout(bh_cout)
    );

    integer error_count = 0;
    integer i, j, k;
    reg [4:0] expected_sum;

    initial begin
        $display("========================================================================================");
        $display("               STARTING TESTBENCH FOR EXPERIMENT 4: 4-BIT RIPPLE CARRY ADDER            ");
        $display("========================================================================================");
        $display(" SAMPLE TESTS (Showing selected vectors from all 512 exhaustive combinations):");
        $display(" TIME | A    B   Cin | Exp (Cout Sum) | Stru (Cout S) | DF (Cout S) | BH (Cout S) | Status");
        $display("----------------------------------------------------------------------------------------");

        for (k = 0; k < 2; k = k + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                for (i = 0; i < 16; i = i + 1) begin
                    A   = i[3:0];
                    B   = j[3:0];
                    Cin = k[0];
                    #10;

                    // Golden reference addition
                    expected_sum = A + B + Cin;

                    // Display boundary cases and representative samples
                    if ((A == 0 && B == 0) || (A == 15 && B == 15) || (A == 5 && B == 10) || (A == 8 && B == 8)) begin
                        $display("%5t | %4b %4b  %b  |      %b    %4b    |     %b    %4b   |    %b   %4b  |    %b   %4b  |  %s",
                            $time, A, B, Cin,
                            expected_sum[4], expected_sum[3:0],
                            stru_cout, stru_s,
                            df_cout, df_s,
                            bh_cout, bh_s,
                            ({stru_cout, stru_s} === expected_sum &&
                             {df_cout, df_s} === expected_sum &&
                             {bh_cout, bh_s} === expected_sum) ? "PASS" : "FAIL"
                        );
                    end

                    // Verify correctness for every single combination
                    if ({stru_cout, stru_s} !== expected_sum) begin
                        $display("  [ERROR] Structural mismatch at A=%b, B=%b, Cin=%b: Exp=%b, Got=%b",
                                 A, B, Cin, expected_sum, {stru_cout, stru_s});
                        error_count = error_count + 1;
                    end
                    if ({df_cout, df_s} !== expected_sum) begin
                        $display("  [ERROR] Dataflow mismatch at A=%b, B=%b, Cin=%b: Exp=%b, Got=%b",
                                 A, B, Cin, expected_sum, {df_cout, df_s});
                        error_count = error_count + 1;
                    end
                    if ({bh_cout, bh_s} !== expected_sum) begin
                        $display("  [ERROR] Behavioral mismatch at A=%b, B=%b, Cin=%b: Exp=%b, Got=%b",
                                 A, B, Cin, expected_sum, {bh_cout, bh_s});
                        error_count = error_count + 1;
                    end
                end
            end
        end

        $display("========================================================================================");
        $display(" TOTAL COMBINATIONS TESTED: 512 / 512 (100%% Coverage)");
        if (error_count == 0) begin
            $display(">> RESULT: *** 4-BIT ADDER: ALL 3 MODELS PASSED 100%% VERIFICATION! ***");
        end else begin
            $display(">> RESULT: FAILED WITH %0d ERROR(S)!", error_count);
        end
        $display("========================================================================================");
        $stop;
    end

endmodule
