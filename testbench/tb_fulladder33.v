`timescale 1ns / 1ps

module tb_fulladder33;
    reg [32:0] a, b;
    reg cin;
    wire [32:0] sum;
    wire cout;
    integer i, seed, errors, checks;
    fulladder33 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    task test_add;
        input [32:0] x, y;
        input c;
        reg [33:0] expected;
        begin
            a = x; b = y; cin = c;
            expected = {1'b0,x} + {1'b0,y} + c;
            #1;
            checks = checks + 1;
            if ({cout,sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL: add %h %h %b",a,b,cin);
            end
        end
    endtask
    initial begin
        seed = 2026; errors = 0; checks = 0;
        test_add(0,0,0);
        test_add(33'h1ffffffff,0,1);
        test_add(33'hffffffff,1,0);
        test_add(33'h1ffffffff,33'h1ffffffff,1);
        for (i=0; i<200; i=i+1)
            test_add({$random(seed),$random(seed)},{$random(seed),$random(seed)},i[0]);
        if (errors == 0) $display("PASS: %0d 33-bit adder checks",checks);
        else $display("FAIL: %0d 33-bit adder errors",errors);
        $finish;
    end
endmodule
