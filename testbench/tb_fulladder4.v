`timescale 1ns / 1ps

module tb_fulladder4;
    reg [3:0] a, b;
    reg cin;
    wire [3:0] sum;
    wire cout;
    reg [4:0] expected;
    integer i, errors;
    fulladder4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    initial begin
        errors = 0;
        for (i = 0; i < 512; i = i + 1) begin
            {a,b,cin} = i[8:0];
            expected = {1'b0,a} + {1'b0,b} + cin;
            #1;
            if ({cout,sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL: 4-bit adder input %h %h %b",a,b,cin);
            end
        end
        if (errors == 0) $display("PASS: 512 four-bit adder checks");
        else $display("FAIL: %0d four-bit adder errors",errors);
        $finish;
    end
endmodule
