
`timescale 1ns / 1ps

module top (
    input wire clk,
    input wire rst,
    input wire start,

    // Testbench-controlled matrix loading
    input wire matrix_sel,
    input wire [1:0] addr,
    input wire signed [15:0] data_in,

    // Testbench-controlled completion signals
    input wire load_done,
    input wire array_done,

    // Debug and verification outputs
    output wire busy,
    output wire done,

    output wire signed [32:0] c00,
    output wire signed [32:0] c01,
    output wire signed [32:0] c10,
    output wire signed [32:0] c11
);
    reg compute_en_d;
    wire buffer_start;
    
    assign buffer_start = compute_en & ~compute_en_d;
    
    always @(posedge clk) begin
        if (rst)
            compute_en_d <= 1'b0;
        else
            compute_en_d <= compute_en;
    end
    // ------------------------------------------------
    // Module 4: Control signals
    // ------------------------------------------------

    wire load_en;
    wire compute_en;
    wire clear_acc;
    wire capture_en;

    wire [2:0] state;

    // ------------------------------------------------
    // Module 1: Input buffer outputs
    // ------------------------------------------------

    wire signed [15:0] a_row0;
    wire signed [15:0] a_row1;
    wire signed [15:0] b_col0;
    wire signed [15:0] b_col1;

    wire a0_valid;
    wire a1_valid;
    wire b0_valid;
    wire b1_valid;

    wire buffer_busy;
    wire buffer_done;

    // ------------------------------------------------
    // Module 3: Systolic array accumulator outputs
    // ------------------------------------------------

    wire signed [32:0] pe_c00;
    wire signed [32:0] pe_c01;
    wire signed [32:0] pe_c10;
    wire signed [32:0] pe_c11;

    // ------------------------------------------------
    // Module 1: Input Buffer
    // ------------------------------------------------

    input_buffer U_INPUT_BUFFER (
        .clk(clk),
        .rst(rst),

        .load_en(load_en),
        .matrix_sel(matrix_sel),
        .addr(addr),
        .data_in(data_in),

        // Start scheduling when computation begins
        .start(buffer_start),

        .a_row0(a_row0),
        .a_row1(a_row1),
        .b_col0(b_col0),
        .b_col1(b_col1),

        .a0_valid(a0_valid),
        .a1_valid(a1_valid),
        .b0_valid(b0_valid),
        .b1_valid(b1_valid),

        .busy(buffer_busy),
        .done(buffer_done)
    );

    // ------------------------------------------------
    // Module 4: Control FSM and Output Controller
    // ------------------------------------------------

    control_unit U_CONTROL (
        .clk(clk),
        .rst(rst),
        .start(start),

        .load_done(load_done),
        .array_done(array_done),

        .pe00_acc(pe_c00),
        .pe01_acc(pe_c01),
        .pe10_acc(pe_c10),
        .pe11_acc(pe_c11),

        .load_en(load_en),
        .compute_en(compute_en),
        .clear_acc(clear_acc),
        .capture_en(capture_en),

        .busy(busy),
        .done(done),

        .c00(c00),
        .c01(c01),
        .c10(c10),
        .c11(c11),

        .state(state)
    );

    // ------------------------------------------------
    // Module 3: 2x2 Systolic Array
    // ------------------------------------------------

    systolic_array U_ARRAY (
        .clk(clk),
        .rst(rst),

        .en(compute_en),
        .clear_acc(clear_acc),

        // Module 1 -> Module 3
        .a00_in(a_row0),
        .a10_in(a_row1),
        .b00_in(b_col0),
        .b01_in(b_col1),

        .a00_valid_in(a0_valid),
        .a10_valid_in(a1_valid),
        .b00_valid_in(b0_valid),
        .b01_valid_in(b1_valid),

        // Module 3 -> Module 4
        .c00(pe_c00),
        .c01(pe_c01),
        .c10(pe_c10),
        .c11(pe_c11)
    );

endmodule
