`timescale 1ns / 1ps

module pe_register #(
    parameter WIDTH = 17
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             en,
    input  wire [WIDTH-1:0] d,
    output wire [WIDTH-1:0] q
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : GEN_DFF
            pe_dff u_dff (
                .clk(clk),
                .rst(rst),
                .en (en),
                .d  (d[i]),
                .q  (q[i])
            );
        end
    endgenerate

endmodule
