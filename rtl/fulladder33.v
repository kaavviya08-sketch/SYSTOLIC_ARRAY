`timescale 1ns / 1ps

module fulladder33 (
    input  wire [32:0] a,
    input  wire [32:0] b,
    input  wire        cin,
    output wire [32:0] sum,
    output wire        cout
);

    wire c32;

    fulladder32 FA32 (
        .a               (a[31:0]),
        .b               (b[31:0]),
        .cin             (cin),
        .sum             (sum[31:0]),
        .cout            (c32)
    );

    fulladder FA32_MSB (
        .a               (a[32]),
        .b               (b[32]),
        .cin             (c32),
        .sum             (sum[32]),
        .cout            (cout)
    );

endmodule
