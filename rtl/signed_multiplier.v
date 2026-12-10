`timescale 1ns / 1ps

// Signed 16 x 16 multiplier: no inferred multiplication in the datapath.
module signed_multiplier (
    input  wire signed [15:0] a,
    input  wire signed [15:0] b,
    output wire signed [31:0] product
);

    wire [17*32-1:0] rows0;
    wire [12*32-1:0] rows1;
    wire [ 8*32-1:0] rows2;
    wire [ 6*32-1:0] rows3;
    wire [ 4*32-1:0] rows4;
    wire [ 3*32-1:0] rows5;
    wire [ 2*32-1:0] rows6;
    wire unused_carry;

    // Explicit row instances
    partial_product #(.ROW(0)) PP0 (
        .a               (a),
        .b_bit           (b[0]),
        .row_out         (rows0[31:0])
    );

    partial_product #(.ROW(1)) PP1 (
        .a               (a),
        .b_bit           (b[1]),
        .row_out         (rows0[63:32])
    );

    partial_product #(.ROW(2)) PP2 (
        .a               (a),
        .b_bit           (b[2]),
        .row_out         (rows0[95:64])
    );

    partial_product #(.ROW(3)) PP3 (
        .a               (a),
        .b_bit           (b[3]),
        .row_out         (rows0[127:96])
    );

    partial_product #(.ROW(4)) PP4 (
        .a               (a),
        .b_bit           (b[4]),
        .row_out         (rows0[159:128])
    );

    partial_product #(.ROW(5)) PP5 (
        .a               (a),
        .b_bit           (b[5]),
        .row_out         (rows0[191:160])
    );

    partial_product #(.ROW(6)) PP6 (
        .a               (a),
        .b_bit           (b[6]),
        .row_out         (rows0[223:192])
    );

    partial_product #(.ROW(7)) PP7 (
        .a               (a),
        .b_bit           (b[7]),
        .row_out         (rows0[255:224])
    );

    partial_product #(.ROW(8)) PP8 (
        .a               (a),
        .b_bit           (b[8]),
        .row_out         (rows0[287:256])
    );

    partial_product #(.ROW(9)) PP9 (
        .a               (a),
        .b_bit           (b[9]),
        .row_out         (rows0[319:288])
    );

    partial_product #(.ROW(10)) PP10 (
        .a               (a),
        .b_bit           (b[10]),
        .row_out         (rows0[351:320])
    );

    partial_product #(.ROW(11)) PP11 (
        .a               (a),
        .b_bit           (b[11]),
        .row_out         (rows0[383:352])
    );

    partial_product #(.ROW(12)) PP12 (
        .a               (a),
        .b_bit           (b[12]),
        .row_out         (rows0[415:384])
    );

    partial_product #(.ROW(13)) PP13 (
        .a               (a),
        .b_bit           (b[13]),
        .row_out         (rows0[447:416])
    );

    partial_product #(.ROW(14)) PP14 (
        .a               (a),
        .b_bit           (b[14]),
        .row_out         (rows0[479:448])
    );

    partial_product #(.ROW(15)) PP15 (
        .a               (a),
        .b_bit           (b[15]),
        .row_out         (rows0[511:480])
    );

    // Baugh-Wooley sign correction: 2^31 + 2^16.
    assign rows0[543:512] = 32'h80010000;

    // Carry-save reduction: 17 -> 12 -> 8 -> 6 -> 4 -> 3 -> 2.
    csa_reduce #(.N_IN(17)) STAGE1 (
        .in_rows         (rows0),
        .out_rows        (rows1)
    );

    csa_reduce #(.N_IN(12)) STAGE2 (
        .in_rows         (rows1),
        .out_rows        (rows2)
    );

    csa_reduce #(.N_IN(8)) STAGE3 (
        .in_rows         (rows2),
        .out_rows        (rows3)
    );

    csa_reduce #(.N_IN(6)) STAGE4 (
        .in_rows         (rows3),
        .out_rows        (rows4)
    );

    csa_reduce #(.N_IN(4)) STAGE5 (
        .in_rows         (rows4),
        .out_rows        (rows5)
    );

    csa_reduce #(.N_IN(3)) STAGE6 (
        .in_rows         (rows5),
        .out_rows        (rows6)
    );

    fulladder32 u_final_add (
        .a               (rows6[31:0]),
        .b               (rows6[63:32]),
        .cin             (1'b0),
        .sum             (product),
        .cout            (unused_carry)
    );

endmodule
