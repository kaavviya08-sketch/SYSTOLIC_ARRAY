`timescale 1ns / 1ps

module accumulator (
    input  wire               clk,
    input  wire               rst,
    input  wire               en,
    input  wire               clear_acc,
    input  wire signed [31:0] product,
    output wire signed [32:0] acc_out
);

    wire signed [32:0] product_ext;
    wire [32:0] next_acc;
    wire unused_carry;
    wire acc_reset;

    assign product_ext = {product[31], product};
    assign acc_reset   = rst | clear_acc;

    fulladder33 u_add (
        .a               (acc_out),
        .b               (product_ext),
        .cin             (1'b0),
        .sum             (next_acc),
        .cout            (unused_carry)
    );

    pe_register #(.WIDTH(33)) u_acc_reg (
        .clk             (clk),
        .rst             (acc_reset),
        .en              (en),
        .d               (next_acc),
        .q               (acc_out)
    );

endmodule
