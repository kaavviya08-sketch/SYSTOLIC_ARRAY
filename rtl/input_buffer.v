module input_buffer (
    input clk,
    input rst,
    input load_en,
    input matrix_sel,
    input [1:0] addr,
    input signed [15:0] data_in,
    input start,

    output reg signed [15:0] a_row0,
    output reg signed [15:0] a_row1,
    output reg signed [15:0] b_col0,
    output reg signed [15:0] b_col1,

    output reg a0_valid,
    output reg a1_valid,
    output reg b0_valid,
    output reg b1_valid,

    output reg busy,
    output reg done
);

reg signed [15:0] A [0:3];
reg signed [15:0] B [0:3];

reg [1:0] cycle_count;

integer i;

always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < 4; i = i + 1) begin
            A[i] <= 0;
            B[i] <= 0;
        end

        cycle_count <= 0;
        busy <= 0;
        done <= 0;
    end
    else begin
        done <= 0;

        if (load_en && !busy) begin
            if (matrix_sel == 0)
                A[addr] <= data_in;
            else
                B[addr] <= data_in;
        end

        if (start && !busy) begin
            busy <= 1;
            cycle_count <= 0;
        end
        else if (busy) begin
            if (cycle_count == 2) begin
                busy <= 0;
                done <= 1;
            end
            else begin
                cycle_count <= cycle_count + 1;
            end
        end
    end
end

always @(*) begin
    a_row0 = 0;
    a_row1 = 0;
    b_col0 = 0;
    b_col1 = 0;

    a0_valid = 0;
    a1_valid = 0;
    b0_valid = 0;
    b1_valid = 0;

    if (busy) begin
        case (cycle_count)

            0: begin
                a_row0 = A[0];
                b_col0 = B[0];

                a0_valid = 1;
                b0_valid = 1;
            end

            1: begin
                a_row0 = A[1];
                a_row1 = A[2];

                b_col0 = B[2];
                b_col1 = B[1];

                a0_valid = 1;
                a1_valid = 1;
                b0_valid = 1;
                b1_valid = 1;
            end

            2: begin
                a_row1 = A[3];
                b_col1 = B[3];

                a1_valid = 1;
                b1_valid = 1;
            end

        endcase
    end
end

endmodule
