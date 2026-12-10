`timescale 1ns / 1ps

module pe (
    input  wire               clk,
    input  wire               rst,
    input  wire               en,
    input  wire               clear_acc,

    input  wire signed [15:0] a_in,
    input  wire signed [15:0] b_in,
    input  wire               a_valid_in,
    input  wire               b_valid_in,

    output wire signed [15:0] a_out,
    output wire signed [15:0] b_out,
    output wire               a_valid_out,
    output wire               b_valid_out,
    output wire signed [32:0] acc_out
);

    wire signed [31:0] product;
    wire mac_en;

    assign mac_en = en & a_valid_in & b_valid_in;

    // Direct-input multiplier: no extra pipeline stage.
    signed_multiplier u_mult (
        .a               (a_in),
        .b               (b_in),
        .product         (product)
    );

    // Output-stationary accumulator.
    accumulator u_acc (
        .clk             (clk),
        .rst             (rst),
        .en              (mac_en),
        .clear_acc       (clear_acc),
        .product         (product),
        .acc_out         (acc_out)
    );

    // Forward data and its valid bit together.
    pe_register #(.WIDTH(17)) u_a_reg (
        .clk             (clk),
        .rst             (rst),
        .en              (en),
        .d               ({a_valid_in, a_in}),
        .q               ({a_valid_out, a_out})
    );

    pe_register #(.WIDTH(17)) u_b_reg (
        .clk             (clk),
        .rst             (rst),
        .en              (en),
        .d               ({b_valid_in, b_in}),
        .q               ({b_valid_out, b_out})
    );

endmodule
