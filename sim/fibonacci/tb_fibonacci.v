`timescale 1ns/1ps
// ============================================================================
// Full-design testbench: Fibonacci sequence
//
// Program (program.mem): computes the first 20 Fibonacci numbers
//   F(0) = 0, F(1) = 1, F(n) = F(n-1) + F(n-2)
// and stores F(i) in data memory at byte address 4*i (words 0..19).
// It then reads F(19) back into x6 and stops in a self-loop at 'end'.
//
// Requirements on the design under test (main_module):
//   ports    : clk, pc_reset (active high), debug_pc[31:0]
//   instances: register file named A5 (array 'regs'),
//              data memory   named A8 (array 'data_memory')
//   signals  : mem_write, alu_out, rs2_data (wires inside main_module)
//   the instruction memory must load the file "program.mem"
// ============================================================================
module tb_fibonacci;
    reg         clk = 0;
    reg         pc_reset = 1;
    wire [31:0] debug_pc;

    integer     errors = 0;
    integer     cycles = 0;
    integer     i;
    reg  [31:0] expected [0:19];

    localparam END_PC        = 32'h00000030;   // address of 'end: jal x0, end'
    localparam EXPECT_CYCLES = 145;           // instructions executed before reaching 'end'
    localparam TIMEOUT       = 1000;

    main_module dut (.clk(clk), .pc_reset(pc_reset), .debug_pc(debug_pc));

    always #5 clk = ~clk;                    // 10 ns clock period

    // ---- trace: print each term as the store instruction writes it ----
    always @(posedge clk) begin
        if (!pc_reset && dut.mem_write)
            $display("F(%0d) = %0d    (stored at address %0d)",
                     dut.alu_out / 4, dut.rs2_data, dut.alu_out);
    end

    task check(input [31:0] actual, input [31:0] exp_value, input [255:0] what);
        begin
            if (actual !== exp_value) begin
                $display("FAIL %0s = %0d, expected %0d", what, actual, exp_value);
                errors = errors + 1;
            end else
                $display("PASS %0s = %0d", what, actual);
        end
    endtask

    initial begin
        expected[ 0] = 32'd0;
        expected[ 1] = 32'd1;
        expected[ 2] = 32'd1;
        expected[ 3] = 32'd2;
        expected[ 4] = 32'd3;
        expected[ 5] = 32'd5;
        expected[ 6] = 32'd8;
        expected[ 7] = 32'd13;
        expected[ 8] = 32'd21;
        expected[ 9] = 32'd34;
        expected[10] = 32'd55;
        expected[11] = 32'd89;
        expected[12] = 32'd144;
        expected[13] = 32'd233;
        expected[14] = 32'd377;
        expected[15] = 32'd610;
        expected[16] = 32'd987;
        expected[17] = 32'd1597;
        expected[18] = 32'd2584;
        expected[19] = 32'd4181;

        $display("==== Fibonacci: first 20 terms ====");
        repeat (2) @(posedge clk);           // hold reset for 2 clock edges
        @(negedge clk) pc_reset = 0;         // release reset, program starts at address 0

        // run until the PC reaches 'end' (timeout guards against a hang)
        while (debug_pc !== END_PC && cycles < TIMEOUT) begin
            @(posedge clk); #1;
            cycles = cycles + 1;
        end

        $display("==== reached 'end' after %0d clock cycles ====", cycles);
        if (cycles >= TIMEOUT) begin
            $display("FAIL timeout: program never reached 'end' (pc = %h)", debug_pc);
            errors = errors + 1;
        end
        if (cycles != EXPECT_CYCLES) begin
            $display("FAIL cycle count = %0d, expected %0d", cycles, EXPECT_CYCLES);
            errors = errors + 1;
        end

        for (i = 0; i < 20; i = i + 1)
            if (dut.A8.data_memory[i] !== expected[i]) begin
                $display("FAIL memory word %0d = %0d, expected F(%0d) = %0d",
                         i, dut.A8.data_memory[i], i, expected[i]);
                errors = errors + 1;
            end
        if (errors == 0) $display("PASS all 20 terms in data memory are correct");

        check(dut.A5.regs[6], 32'd4181,  "x6 (F(19) read back with lw)");
        check(dut.A5.regs[1], 32'd6765,  "x1 (F(20))");
        check(dut.A5.regs[2], 32'd10946, "x2 (F(21))");

        $display("--------------------------------------------");
        if (errors == 0) $display("FIBONACCI TEST PASSED");
        else             $display("FIBONACCI TEST FAILED: %0d error(s)", errors);
        $finish;
    end
endmodule
