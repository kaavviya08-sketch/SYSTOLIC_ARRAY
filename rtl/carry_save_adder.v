`timescale 1ns / 1ps

// One layer of independent full adders: A+B+C = sum+carry (mod 2^WIDTH).
module carry_save_adder #(
    parameter WIDTH = 32
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [WIDTH-1:0] c,
    output wire [WIDTH-1:0] sum,
    output wire [WIDTH-1:0] carry_shifted
);

    wire [WIDTH-1:0] carry;
    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : GEN_FA
            fulladder u_fa (
                .a   (a[i]),
                .b   (b[i]),
                .cin (c[i]),
                .sum (sum[i]),
                .cout(carry[i])
            );
        end
    endgenerate

    assign carry_shifted = {carry[WIDTH-2:0], 1'b0};

endmodule
