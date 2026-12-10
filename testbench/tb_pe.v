`timescale 1ns / 1ps

module tb_pe;
    reg clk, rst, en, clear_acc;
    reg signed [15:0] a_in, b_in;
    reg a_valid_in, b_valid_in;
    wire signed [15:0] a_out, b_out;
    wire a_valid_out, b_valid_out;
    wire signed [32:0] acc_out;

    pe dut (
        .clk(clk), .rst(rst), .en(en), .clear_acc(clear_acc),
        .a_in(a_in), .b_in(b_in),
        .a_valid_in(a_valid_in), .b_valid_in(b_valid_in),
        .a_out(a_out), .b_out(b_out),
        .a_valid_out(a_valid_out), .b_valid_out(b_valid_out),
        .acc_out(acc_out)
    );

    always #5 clk = ~clk;

    integer checks, errors, i, seed;
    reg signed [15:0] exp_a, exp_b;
    reg exp_av, exp_bv;
    reg signed [15:0] ra, rb, rc, rd;
    reg signed [32:0] ref_p1, ref_p2;

    // Independent reference: multiply after widening to 64 bits.
    function signed [32:0] ref_product;
        input signed [15:0] a, b;
        reg signed [63:0] aw, bw;
        begin
            aw = a;
            bw = b;
            ref_product = aw * bw;
        end
    endfunction

    // Drive on falling edge; check after rising-edge updates.
    task step;
        input reset_i, enable_i, clear_i;
        input av, bv;
        input signed [15:0] a, b;
        input signed [32:0] expected_acc;
        begin
            @(negedge clk);
            rst = reset_i;
            en = enable_i;
            clear_acc = clear_i;
            a_valid_in = av;
            b_valid_in = bv;
            a_in = a;
            b_in = b;

            if (reset_i) begin
                exp_a = 0; exp_b = 0;
                exp_av = 0; exp_bv = 0;
            end else if (enable_i) begin
                exp_a = a; exp_b = b;
                exp_av = av; exp_bv = bv;
            end

            @(posedge clk);
            #1;
            checks = checks + 1;
            if (acc_out !== expected_acc ||
                a_out !== exp_a || b_out !== exp_b ||
                a_valid_out !== exp_av || b_valid_out !== exp_bv) begin
                errors = errors + 1;
                $display("FAIL step %0d time %0t: acc=%0d expected=%0d",
                         checks, $time, acc_out, expected_acc);
                $display("  forward=(%0d,%0d,%b,%b) expected=(%0d,%0d,%b,%b)",
                         a_out,b_out,a_valid_out,b_valid_out,
                         exp_a,exp_b,exp_av,exp_bv);
            end
        end
    endtask

    initial begin
        clk = 0; rst = 1; en = 0; clear_acc = 0;
        a_in = 0; b_in = 0; a_valid_in = 0; b_valid_in = 0;
        checks = 0; errors = 0; seed = 2026;
        exp_a = 0; exp_b = 0; exp_av = 0; exp_bv = 0;

        // step(reset, enable, clear, A_valid, B_valid, A, B, expected ACC)
        step(1,0,0,0,0,0,0,0);          // reset
        step(0,1,0,1,1,3,4,12);         // positive product
        step(0,1,0,1,1,2,5,22);         // two-product sum
        step(0,0,0,1,1,9,9,22);         // stall: hold all registers
        step(0,1,0,1,0,7,8,22);         // A valid only
        step(0,1,0,0,1,5,6,22);         // B valid only
        step(0,1,0,0,0,9,8,22);         // neither valid
        step(0,0,1,1,1,1,2,0);          // clear while disabled
        step(0,1,0,1,1,3,-4,-12);       // positive times negative
        step(0,1,0,1,1,-2,-5,-2);       // negative times negative
        step(0,1,1,1,1,7,8,0);          // clear beats MAC; forward still
        step(0,1,0,1,1,-3,4,-12);       // negative times positive
        step(0,1,0,1,1,0,-32768,-12);   // zero product
        step(1,1,1,1,1,9,9,0);          // reset overrides everything

        // Signed-width boundary: result exceeds signed 32-bit maximum.
        step(0,1,0,1,1,-32768,-32768,33'sd1073741824);
        step(0,1,0,1,1,-32768,-32768,33'sd2147483648);
        step(0,1,1,0,0,0,0,0);
        step(0,1,0,1,1,-32768,32767,-33'sd1073709056);
        step(0,1,0,1,1,-32768,32767,-33'sd2147418112);
        step(0,1,1,0,0,0,0,0);
        step(0,1,0,1,1,32767,32767,33'sd1073676289);
        step(0,1,0,1,1,32767,32767,33'sd2147352578);

        // 100 reproducible random two-product accumulations.
        for (i = 0; i < 100; i = i + 1) begin
            ra = $random(seed); rb = $random(seed);
            rc = $random(seed); rd = $random(seed);
            ref_p1 = ref_product(ra, rb);
            ref_p2 = ref_product(rc, rd);
            step(0,1,1,0,0,0,0,0);
            step(0,1,0,1,1,ra,rb,ref_p1);
            step(0,1,0,1,1,rc,rd,ref_p1 + ref_p2);
        end

        if (errors == 0) begin
            $display("PASS: All %0d PE checks passed.", checks);
            $finish;
        end else begin
            $display("FAIL: %0d of %0d checks failed.", errors, checks);
            $stop;
        end
    end
endmodule
