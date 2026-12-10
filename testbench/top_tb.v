`timescale 1ns / 1ps

module top_tb;

reg clk = 0;
    reg rst = 1;
    reg start = 0;

reg matrix_sel = 0;
    reg [1:0] addr = 0;
    reg signed [15:0] data_in = 0;

reg load_done = 0;
    reg array_done = 0;

wire busy;
    wire done;

wire signed [32:0] c00;
    wire signed [32:0] c01;
    wire signed [32:0] c10;
    wire signed [32:0] c11;

    integer errors = 0;

// 100 MHz simulation clock
    always #5 clk = ~clk;

top dut (
        .clk(clk),
        .rst(rst),
        .start(start),

.matrix_sel(matrix_sel),
        .addr(addr),
        .data_in(data_in),

.load_done(load_done),
        .array_done(array_done),

.busy(busy),
        .done(done),

.c00(c00),
        .c01(c01),
        .c10(c10),
        .c11(c11)
    );

// Load one matrix element while the FSM is in LOAD.
    task load_element;
        input sel;
        input [1:0] address;
        input signed [15:0] value;

begin
            @(negedge clk);
            matrix_sel = sel;
            addr = address;
            data_in = value;
        end
    endtask

    initial begin

$display("======================================");
        $display(" Integrated 2x2 Systolic Array Test");
        $display("======================================");

// --------------------------------------------
        // Reset
        // --------------------------------------------

repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

// --------------------------------------------
        // Start FSM: IDLE -> LOAD
        // --------------------------------------------

start = 1;
        @(negedge clk);
        start = 0;

// --------------------------------------------
        // Load matrix A:
        // A = [1 2; 3 4]
        // --------------------------------------------

load_element(0, 0, 1);
        load_element(0, 1, 2);
        load_element(0, 2, 3);
        load_element(0, 3, 4);

// --------------------------------------------
        // Load matrix B:
        // B = [5 6; 7 8]
        // --------------------------------------------

load_element(1, 0, 5);
        load_element(1, 1, 6);
        load_element(1, 2, 7);
        load_element(1, 3, 8);

// --------------------------------------------
        // Signal that matrix loading is complete
        // --------------------------------------------

@(negedge clk);
        load_done = 1;

@(negedge clk);
        load_done = 0;

// --------------------------------------------
        // Wait for COMPUTE state
        // --------------------------------------------

        wait (dut.compute_en == 1);

        $display("FSM entered COMPUTE at time %0t", $time);

// --------------------------------------------
        // Wait for input scheduling and PE forwarding
        //
        // The input buffer schedules 3 cycles.
        // Additional cycles allow operands to propagate
        // through the registered PE interconnect.
        // --------------------------------------------

        repeat (6) @(negedge clk);

// --------------------------------------------
        // Indicate that the array computation is complete
        // --------------------------------------------

        array_done = 1;

@(negedge clk);
        array_done = 0;

// --------------------------------------------
        // Wait for result capture and completion
        // --------------------------------------------

wait (done == 1);
        #1;

$display("--------------------------------------");
        $display("Captured result matrix:");
        $display("[%0d %0d]", c00, c01);
        $display("[%0d %0d]", c10, c11);
        $display("--------------------------------------");

// --------------------------------------------
        // Verify expected matrix multiplication
        //
        // [1 2] * [5 6] = [19 22]
        // [3 4]   [7 8]   [43 50]
        // --------------------------------------------

if (c00 !== 33'sd19) begin
            $display("FAIL: c00 expected 19, got %0d", c00);
            errors = errors + 1;
        end

if (c01 !== 33'sd22) begin
            $display("FAIL: c01 expected 22, got %0d", c01);
            errors = errors + 1;
        end

if (c10 !== 33'sd43) begin
            $display("FAIL: c10 expected 43, got %0d", c10);
            errors = errors + 1;
        end

if (c11 !== 33'sd50) begin
            $display("FAIL: c11 expected 50, got %0d", c11);
            errors = errors + 1;
        end

if (errors == 0)
            $display("PASS: Integrated matrix multiplication verified.");
        else
            $display("FAIL: %0d errors detected.", errors);

$finish;
    end

endmodule