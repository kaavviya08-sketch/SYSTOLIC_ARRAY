`timescale 1ns / 1ps

// One row of a 16-bit signed Baugh-Wooley partial-product matrix.
module partial_product #(
    parameter ROW = 0
)(
    input  wire [15:0] a,
    input  wire        b_bit,
    output wire [31:0] row_out
);

    wire [15:0] pp;
    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : GEN_PP
            if (((ROW == 15) && (i != 15)) ||
                ((ROW != 15) && (i == 15))) begin : NEG_TERM
                nand u_gate (pp[i], a[i], b_bit);
            end else begin : POS_TERM
                and u_gate (pp[i], a[i], b_bit);
            end
        end
    endgenerate

    assign row_out = {16'b0, pp} << ROW;

endmodule
