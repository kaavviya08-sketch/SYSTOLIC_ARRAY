`timescale 1ns / 1ps

module tb_accumulator;
    reg clk,rst,en,clear_acc;
    reg signed [31:0] product;
    wire signed [32:0] acc_out;
    integer checks,errors;
    accumulator dut (.clk(clk),.rst(rst),.en(en),.clear_acc(clear_acc),.product(product),.acc_out(acc_out));
    always #5 clk=~clk;
    task test_acc;
        input r,e,c;
        input signed [31:0] p;
        input signed [32:0] expected;
        begin
            @(negedge clk); rst=r; en=e; clear_acc=c; product=p;
            @(posedge clk); #1; checks=checks+1;
            if(acc_out !== expected) begin
                errors=errors+1;
                $display("FAIL: accumulator check %0d got %0d expected %0d",checks,acc_out,expected);
            end
        end
    endtask
    initial begin
        clk=0; rst=1; en=0; clear_acc=0; product=0; checks=0; errors=0;
        test_acc(1,1,1,99,0);
        test_acc(0,1,0,12,12);
        test_acc(0,1,0,10,22);
        test_acc(0,0,0,100,22);
        test_acc(0,0,1,100,0);
        test_acc(0,1,0,-12,-12);
        test_acc(0,1,0,10,-2);
        test_acc(0,1,1,100,0);
        test_acc(0,1,0,32'sd1073741824,33'sd1073741824);
        test_acc(0,1,0,32'sd1073741824,33'sd2147483648);
        test_acc(1,0,0,0,0);
        if(errors==0) $display("PASS: %0d accumulator checks",checks);
        else $display("FAIL: %0d accumulator errors",errors);
        $finish;
    end
endmodule
