
`timescale 1ns / 1ps

// Module 3: 2x2 Systolic Array Interconnect
// Uses the PE implementation provided by Module 2.

module systolic_array (

    // Common control signals
    input wire clk,
    input wire rst,
    input wire en,
    input wire clear_acc,

    // Inputs from Module 1: Input Buffer
    input wire signed [15:0] a00_in,
    input wire signed [15:0] a10_in,
    input wire signed [15:0] b00_in,
    input wire signed [15:0] b01_in,

    input wire a00_valid_in,
    input wire a10_valid_in,
    input wire b00_valid_in,
    input wire b01_valid_in,

    // Accumulator outputs
    output wire signed [32:0] c00,
    output wire signed [32:0] c01,
    output wire signed [32:0] c10,
    output wire signed [32:0] c11
);

    // ------------------------------------------------
    // Internal forwarding connections
    // ------------------------------------------------

    wire signed [15:0] a00_fwd;
    wire signed [15:0] a10_fwd;

    wire signed [15:0] b00_fwd;
    wire signed [15:0] b01_fwd;

    wire a00_valid_fwd;
    wire a10_valid_fwd;

    wire b00_valid_fwd;
    wire b01_valid_fwd;


    // ------------------------------------------------
    // PE00: Top-left Processing Element
    // ------------------------------------------------

    pe PE00 (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),

        .a_in(a00_in),
        .b_in(b00_in),

        .a_valid_in(a00_valid_in),
        .b_valid_in(b00_valid_in),

        .a_out(a00_fwd),
        .b_out(b00_fwd),

        .a_valid_out(a00_valid_fwd),
        .b_valid_out(b00_valid_fwd),

        .acc_out(c00)
    );


    // ------------------------------------------------
    // PE01: Top-right Processing Element
    // A comes from PE00.
    // B enters directly from the input buffer.
    // ------------------------------------------------

    pe PE01 (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),

        .a_in(a00_fwd),
        .b_in(b01_in),

        .a_valid_in(a00_valid_fwd),
        .b_valid_in(b01_valid_in),

        .a_out(),
        .b_out(b01_fwd),

        .a_valid_out(),
        .b_valid_out(b01_valid_fwd),

        .acc_out(c01)
    );


    // ------------------------------------------------
    // PE10: Bottom-left Processing Element
    // A enters directly from the input buffer.
    // B comes from PE00.
    // ------------------------------------------------

    pe PE10 (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),

        .a_in(a10_in),
        .b_in(b00_fwd),

        .a_valid_in(a10_valid_in),
        .b_valid_in(b00_valid_fwd),

        .a_out(a10_fwd),
        .b_out(),

        .a_valid_out(a10_valid_fwd),
        .b_valid_out(),

        .acc_out(c10)
    );


    // ------------------------------------------------
    // PE11: Bottom-right Processing Element
    // A comes from PE10.
    // B comes from PE01.
    // ------------------------------------------------

    pe PE11 (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),

        .a_in(a10_fwd),
        .b_in(b01_fwd),

        .a_valid_in(a10_valid_fwd),
        .b_valid_in(b01_valid_fwd),

        .a_out(),
        .b_out(),

        .a_valid_out(),
        .b_valid_out(),

        .acc_out(c11)
    );

endmodule
