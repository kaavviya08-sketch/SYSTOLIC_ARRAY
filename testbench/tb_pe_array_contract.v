`timescale 1ns / 1ps
// Test-only wiring of four PEs; not a replacement for teammate's M3 RTL.
module tb_pe_array_contract;
    reg clk=0, rst=1, en=0, clear_acc=0;
    reg signed [15:0] a0,a1,b0,b1;
    reg av0,av1,bv0,bv1;
    wire signed [15:0] ao[0:3],bo[0:3];
    wire avo[0:3],bvo[0:3];
    wire signed [32:0] acc[0:3];
    integer errors=0, checks=0;
    always #5 clk=~clk;
    pe p00(.clk(clk),.rst(rst),.en(en),.clear_acc(clear_acc),
      .a_in(a0),.b_in(b0),.a_valid_in(av0),.b_valid_in(bv0),
      .a_out(ao[0]),.b_out(bo[0]),.a_valid_out(avo[0]),.b_valid_out(bvo[0]),.acc_out(acc[0]));
    pe p01(.clk(clk),.rst(rst),.en(en),.clear_acc(clear_acc),
      .a_in(ao[0]),.b_in(b1),.a_valid_in(avo[0]),.b_valid_in(bv1),
      .a_out(ao[1]),.b_out(bo[1]),.a_valid_out(avo[1]),.b_valid_out(bvo[1]),.acc_out(acc[1]));
    pe p10(.clk(clk),.rst(rst),.en(en),.clear_acc(clear_acc),
      .a_in(a1),.b_in(bo[0]),.a_valid_in(av1),.b_valid_in(bvo[0]),
      .a_out(ao[2]),.b_out(bo[2]),.a_valid_out(avo[2]),.b_valid_out(bvo[2]),.acc_out(acc[2]));
    pe p11(.clk(clk),.rst(rst),.en(en),.clear_acc(clear_acc),
      .a_in(ao[2]),.b_in(bo[1]),.a_valid_in(avo[2]),.b_valid_in(bvo[1]),
      .a_out(ao[3]),.b_out(bo[3]),.a_valid_out(avo[3]),.b_valid_out(bvo[3]),.acc_out(acc[3]));
    function signed [32:0] dot;
        input signed [15:0] x,y,z,w;
        reg signed [63:0] xx,yy,zz,ww;
        begin xx=x; yy=y; zz=z; ww=w; dot=xx*yy+zz*ww; end
    endfunction
    task drive;
        input en_i;
        input [3:0] valid;
        input signed [15:0] x0,x1,y0,y1;
        begin
            @(negedge clk); en=en_i; rst=0; clear_acc=0;
            {av0,av1,bv0,bv1}=valid;
            a0=x0; a1=x1; b0=y0; b1=y1;
            @(posedge clk); #1;
        end
    endtask
    task verify;
        input signed [32:0] c00,c01,c10,c11;
        begin
            checks=checks+1;
            if(acc[0]!==c00 || acc[1]!==c01 || acc[2]!==c10 || acc[3]!==c11) begin
                errors=errors+1;
                $display("FAIL array edge %0d: got %0d %0d %0d %0d expected %0d %0d %0d %0d", checks,acc[0],acc[1],acc[2],acc[3],c00,c01,c10,c11);
            end
        end
    endtask
    task run_matrix;
        input signed [15:0] a00,a01,a10,a11,b00,b01,b10,b11;
        input stall;
        reg signed [32:0] c00,c01,c10,c11;
        begin
            c00=dot(a00,b00,a01,b10); c01=dot(a00,b01,a01,b11);
            c10=dot(a10,b00,a11,b10); c11=dot(a10,b01,a11,b11);
            @(negedge clk); rst=1; en=0; clear_acc=0; {av0,av1,bv0,bv1}=0;
            @(posedge clk); #1; verify(0,0,0,0);
            drive(1,4'b1010,a00,0,b00,0);
            verify(dot(a00,b00,0,0),0,0,0);
            drive(1,4'b1111,a01,a10,b10,b01);
            verify(c00,dot(a00,b01,0,0),dot(a10,b00,0,0),0);
            if(stall) begin
                drive(0,4'b1111,99,99,99,99);
                verify(c00,dot(a00,b01,0,0),dot(a10,b00,0,0),0);
            end
            drive(1,4'b0101,0,a11,0,b11);
            verify(c00,c01,c10,dot(a10,b01,0,0));
            drive(1,4'b0000,0,0,0,0);
            verify(c00,c01,c10,c11);
            $display("Matrix result: [%0d %0d; %0d %0d]",acc[0],acc[1],acc[2],acc[3]);
        end
    endtask
    initial begin
        a0=0; a1=0; b0=0; b1=0; {av0,av1,bv0,bv1}=0;
        run_matrix(1,2,3,4,5,6,7,8,0);
        run_matrix(-1,2,3,-4,5,-6,7,8,1);
        run_matrix(-32768,-32768,-32768,-32768,-32768,-32768,-32768,-32768,0);
        if(errors==0) begin
            $display("PASS: 3 matrices, %0d array edge checks.",checks); $finish;
        end else begin $display("FAIL: %0d array errors",errors); $stop; end
    end
endmodule
