`timescale 1ns / 1ps

module tb_pe_register;
    reg clk,rst,en;
    reg [16:0] d;
    wire [16:0] q;
    integer checks,errors;
    pe_register #(.WIDTH(17)) dut (.clk(clk),.rst(rst),.en(en),.d(d),.q(q));
    always #5 clk=~clk;
    task test_reg;
        input r,e;
        input [16:0] x,expected;
        begin
            @(negedge clk); rst=r; en=e; d=x;
            @(posedge clk); #1; checks=checks+1;
            if(q !== expected) begin errors=errors+1; $display("FAIL: register check %0d",checks); end
        end
    endtask
    initial begin
        clk=0; rst=1; en=0; d=0; checks=0; errors=0;
        test_reg(1,1,17'h1ffff,0);
        test_reg(0,1,17'h18001,17'h18001);
        test_reg(0,0,17'h00001,17'h18001);
        test_reg(0,1,17'h00001,17'h00001);
        test_reg(1,0,17'h1ffff,0);
        if(errors==0) $display("PASS: %0d register checks",checks);
        else $display("FAIL: %0d register errors",errors);
        $finish;
    end
endmodule
