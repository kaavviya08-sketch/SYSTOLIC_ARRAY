`timescale 1ns / 1ps

module tb_signed_multiplier;
    reg signed [15:0] a,b;
    wire signed [31:0] product;
    reg signed [15:0] edge_values [0:5];
    integer i,j,seed,checks,errors;
    signed_multiplier dut (.a(a), .b(b), .product(product));
    task test_mul;
        input signed [15:0] x,y;
        reg signed [63:0] wx,wy,expected;
        begin
            a=x; b=y; wx=x; wy=y; expected=wx*wy;
            #1;
            checks=checks+1;
            if (product !== expected[31:0]) begin
                errors=errors+1;
                $display("FAIL: %0d * %0d = %0d, expected %0d",a,b,product,expected);
            end
        end
    endtask
    initial begin
        seed=2026; checks=0; errors=0;
        edge_values[0]=16'sh8000; edge_values[1]=-1; edge_values[2]=0;
        edge_values[3]=1; edge_values[4]=16'sh7fff; edge_values[5]=-12345;
        for(i=0;i<6;i=i+1)
            for(j=0;j<6;j=j+1) test_mul(edge_values[i],edge_values[j]);
        for(i=0;i<1000;i=i+1) test_mul($random(seed),$random(seed));
        if(errors==0) $display("PASS: %0d signed multiplier checks",checks);
        else $display("FAIL: %0d multiplier errors",errors);
        $finish;
    end
endmodule
