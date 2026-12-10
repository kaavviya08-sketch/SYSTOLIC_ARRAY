`timescale 1ns / 1ps

module pe_dff (
    input  wire clk,
    input  wire rst,
    input  wire en,
    input  wire d,
    output reg  q
);

    // Synchronous active-high reset, not the reference CPU's async reset.
    always @(posedge clk) begin
        if (rst)
            q <= 1'b0;
        else if (en)
            q <= d;
    end

endmodule
