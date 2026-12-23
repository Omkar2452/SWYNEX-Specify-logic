`timescale 1ns/1ps
// Swynex Task 01 - Simulated Digital Controller (Synthetic Practice Logic)
// Assumptions: single clock (posedge clk), synchronous active-high reset,
// 1-bit binary signals {0,1}. clk is an added RTL assumption not in practice-data.csv.
module digital_controller (
    input  wire clk,
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  out
);
    always @(posedge clk) begin
        if (reset)
            out <= 1'b0;
        else if (enable)
            out <= input_a & input_b;
        else
            out <= 1'b0; // Matches practice-data.csv T01-T04 (forces 0, does not hold)
    end
endmodule