
`timescale 1ns / 1ps

// Module 4: Control FSM and Output Controller
// For a 2x2 systolic array with 33-bit signed accumulators.
//
// FSM sequence:
// IDLE -> LOAD -> CLEAR -> COMPUTE -> OUTPUT -> DONE -> IDLE
//
// clear_acc is asserted for one clock cycle in CLEAR.
// array_done must indicate that the final PE results are valid.

module control_unit (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,
    input  wire        load_done,
    input  wire        array_done,

    // 33-bit signed accumulator outputs from Module 3
    input  wire signed [32:0] pe00_acc,
    input  wire signed [32:0] pe01_acc,
    input  wire signed [32:0] pe10_acc,
    input  wire signed [32:0] pe11_acc,

    // Control outputs
    output reg         load_en,
    output reg         compute_en,
    output reg         clear_acc,
    output reg         capture_en,
    output wire        busy,
    output reg         done,

    // Captured 33-bit signed result matrix
    output reg signed [32:0] c00,
    output reg signed [32:0] c01,
    output reg signed [32:0] c10,
    output reg signed [32:0] c11,

    // Current FSM state
    output reg [2:0] state
);

    // FSM state definitions
    localparam IDLE    = 3'b000;
    localparam LOAD    = 3'b001;
    localparam CLEAR   = 3'b010;
    localparam COMPUTE = 3'b011;
    localparam OUTPUT  = 3'b100;
    localparam DONE    = 3'b101;

    reg [2:0] next_state;

    // ------------------------------------------------
    // 1. State register
    // Synchronous active-high reset
    // ------------------------------------------------

    always @(posedge clk) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // ------------------------------------------------
    // 2. Next-state logic
    // ------------------------------------------------

    always @(*) begin
        next_state = state;

        case (state)

            IDLE: begin
                if (start)
                    next_state = LOAD;
            end

            LOAD: begin
                if (load_done)
                    next_state = CLEAR;
            end

            CLEAR: begin
                next_state = COMPUTE;
            end

            COMPUTE: begin
                if (array_done)
                    next_state = OUTPUT;
            end

            OUTPUT: begin
                next_state = DONE;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // ------------------------------------------------
    // 3. Moore-style control outputs
    // ------------------------------------------------

    always @(*) begin

        load_en    = 1'b0;
        compute_en = 1'b0;
        clear_acc  = 1'b0;
        capture_en = 1'b0;
        done       = 1'b0;

        case (state)

            IDLE: begin
                // Wait for start
            end

            LOAD: begin
                load_en = 1'b1;
            end

            CLEAR: begin
                clear_acc = 1'b1;
            end

            COMPUTE: begin
                compute_en = 1'b1;
            end

            OUTPUT: begin
                capture_en = 1'b1;
            end

            DONE: begin
                done = 1'b1;
            end

            default: begin
                // All outputs remain low
            end

        endcase
    end

    // ------------------------------------------------
    // 4. Busy signal
    // ------------------------------------------------

    assign busy = (state == LOAD)    ||
                  (state == CLEAR)   ||
                  (state == COMPUTE) ||
                  (state == OUTPUT);

    // ------------------------------------------------
    // 5. Output controller
    // Capture PE results during OUTPUT state.
    // Results remain stored until next capture or reset.
    // ------------------------------------------------

    always @(posedge clk) begin

        if (rst) begin
            c00 <= 33'sd0;
            c01 <= 33'sd0;
            c10 <= 33'sd0;
            c11 <= 33'sd0;
        end

        else if (capture_en) begin
            c00 <= pe00_acc;
            c01 <= pe01_acc;
            c10 <= pe10_acc;
            c11 <= pe11_acc;
        end

    end

endmodule
