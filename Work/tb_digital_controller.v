`timescale 1ns/1ps
module tb_digital_controller;
    reg clk = 0;
    reg reset, enable, input_a, input_b;
    wire out;

    digital_controller dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .out(out)
    );

    always #5 clk = ~clk; // 10 ns period (100 MHz synthetic test clock)

    integer i;
    reg [3:0] vec;
    reg exp_out;

    task apply_and_check(
        input [8*16-1:0] label,
        input r,
        input e,
        input a,
        input b,
        input exp
    );
        begin
            @(negedge clk);
            reset   = r;
            enable  = e;
            input_a = a;
            input_b = b;
            @(posedge clk);
            #1;
            $display("[%0s] time=%0t rst=%b en=%b a=%b b=%b | expected=%b observed=%b | %s",
                     label, $time, reset, enable, input_a, input_b, exp, out,
                     (out === exp) ? "MATCH" : "MISMATCH");
        end
    endtask

    initial begin
    $timeformat(-9, 0, "ns", 0);
        // VCD dump works in EDA Playground (EPWave) and is harmless in Vivado XSim
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_digital_controller);

        // Exhaustive sweep of all 16 rows from Input/practice-data.csv (T01..T16)
        for (i = 0; i < 16; i = i + 1) begin
            vec = i[3:0];
            exp_out = (~vec[3]) & vec[2] & vec[1] & vec[0];
            @(negedge clk);
            reset   = vec[3];
            enable  = vec[2];
            input_a = vec[1];
            input_b = vec[0];
            @(posedge clk);
            #1;
            $display("[PRACTICE-T%0s%0d] time=%0t rst=%b en=%b a=%b b=%b | expected=%b observed=%b | %s",
                     (i + 1 < 10) ? "0" : "", i + 1, $time, reset, enable, input_a, input_b, exp_out, out,
                     (out === exp_out) ? "MATCH" : "MISMATCH");
        end

        // T01: Normal input (matches practice-data.csv row T08)
        apply_and_check("VAL-T01", 1'b0, 1'b1, 1'b1, 1'b1, 1'b1);

        // T02: Missing/empty input modeled as unknown (1'bx on input_a)
        apply_and_check("VAL-T02", 1'b0, 1'b1, 1'bx, 1'b1, 1'bx);

        // T03: Constraint violation (reset=1 with bogus expected_output=1)
        apply_and_check("VAL-T03", 1'b1, 1'b1, 1'b1, 1'b1, 1'b1);

        #10; // Hold one extra cycle so VAL-T03 is clearly visible in the waveform
        $finish;
    end
endmodule