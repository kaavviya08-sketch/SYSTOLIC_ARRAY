`timescale 1ns / 1ps

module tb_fulladder;
    reg a, b, cin;
    wire sum, cout;
    reg [1:0] expected;
    integer i, errors;

    fulladder dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        errors = 0;
        for (i = 0; i < 8; i = i + 1) begin
            {a,b,cin} = i[2:0];
            expected = {1'b0,a} + {1'b0,b} + {1'b0,cin};
            #1;
            if ({cout,sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL: FA input %b%b%b",a,b,cin);
            end
        end
        if (errors == 0) $display("PASS: 8 full-adder checks");
        else $display("FAIL: %0d full-adder errors",errors);
        $finish;
    end
endmodule
