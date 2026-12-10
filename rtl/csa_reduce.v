`timescale 1ns / 1ps
// A balanced reduction stage: groups of three become two; leftovers pass through.
module csa_reduce #(
    parameter WIDTH=32,
    parameter N_IN=17,
    parameter N_OUT=2*(N_IN/3)+(N_IN%3)
)(
    input wire [N_IN*WIDTH-1:0] in_rows,
    output wire [N_OUT*WIDTH-1:0] out_rows
);
    localparam GROUPS=N_IN/3;
    genvar g,r;
    generate
        for (g=0; g<GROUPS; g=g+1) begin : GEN_CSA
            carry_save_adder #(.WIDTH(WIDTH)) u_csa(
                .a(in_rows[(3*g)*WIDTH +: WIDTH]),
                .b(in_rows[(3*g+1)*WIDTH +: WIDTH]),
                .c(in_rows[(3*g+2)*WIDTH +: WIDTH]),
                .sum(out_rows[(2*g)*WIDTH +: WIDTH]),
                .carry_shifted(out_rows[(2*g+1)*WIDTH +: WIDTH])
            );
        end
        for (r=0; r<N_IN%3; r=r+1) begin : GEN_REMAINDER
            assign out_rows[(2*GROUPS+r)*WIDTH +: WIDTH] =
                   in_rows[(3*GROUPS+r)*WIDTH +: WIDTH];
        end
    endgenerate
endmodule
