// digital_controller_tb.v
// Self-checking testbench for digital_controller.
// Applies all 16 input combinations from practice-data.csv (T01-T16),
// compares the observed output with the expected output, and prints
// a PASS/FAIL line for every case.

`timescale 1ns/1ps

module digital_controller_tb;

    reg  reset, enable, input_a, input_b;
    wire output_y;

    integer i;
    integer errors;
    reg expected;

    digital_controller dut (
        .reset    (reset),
        .enable   (enable),
        .input_a  (input_a),
        .input_b  (input_b),
        .output_y (output_y)
    );

    // Expected outputs for T01..T16, in the same order as
    // practice-data.csv. Only T08 expects a 1.
    reg [0:15] expected_table;

    initial begin
        expected_table = 16'b0000_0001_0000_0000;
        errors = 0;

        $dumpfile("evidence/digital_controller.vcd");
        $dumpvars(0, digital_controller_tb);

        $display("case_id reset enable input_a input_b expected observed result");
        for (i = 0; i < 16; i = i + 1) begin
            // Case order in practice-data.csv counts through
            // reset, enable, input_a, input_b as a binary number.
            {reset, enable, input_a, input_b} = i[3:0];
            expected = expected_table[i];
            #10;
            if (output_y === expected) begin
                $display("T%02d     %b     %b      %b       %b       %b        %b        PASS",
                         i + 1, reset, enable, input_a, input_b, expected, output_y);
            end else begin
                errors = errors + 1;
                $display("T%02d     %b     %b      %b       %b       %b        %b        FAIL",
                         i + 1, reset, enable, input_a, input_b, expected, output_y);
            end
        end

        if (errors == 0)
            $display("ALL 16 TESTS PASSED");
        else
            $display("%0d OF 16 TESTS FAILED", errors);
        $finish;
    end

endmodule
