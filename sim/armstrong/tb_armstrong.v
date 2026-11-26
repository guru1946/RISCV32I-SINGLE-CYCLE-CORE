`timescale 1ns/1ps
// ============================================================================
// Full-design testbench: Armstrong number check
//
// An Armstrong number equals the sum of its digits, each raised to the power
// of the number of digits, e.g. 153 = 1^3 + 5^3 + 3^3.
//
// Program (program.mem):
//   1. writes 10 test numbers into data memory, words 0..9 (addresses 0..36)
//   2. for each number calls the subroutine 'isarm' (jal / jalr), which
//        - counts the digits (division by 10 using repeated subtraction)
//        - adds up digit^d   (multiplication using shift-and-add)
//        - returns 1 if the sum equals the number, else 0
//   3. stores each result in words 16..25 (addresses 64..100)
//   4. stores the number of Armstrong numbers found in word 32 (address 128)
// RV32I has no multiply or divide instructions, so both are done in software.
//
// Requirements on the design under test (main_module):
//   ports    : clk, pc_reset (active high), debug_pc[31:0]
//   instances: register file named A5 (array 'regs'),
//              data memory   named A8 (array 'data_memory')
//   signals  : mem_write, alu_out, rs2_data (wires inside main_module)
//   the instruction memory must load the file "program.mem"
// ============================================================================
module tb_armstrong;
    reg         clk = 0;
    reg         pc_reset = 1;
    wire [31:0] debug_pc;

    integer     errors = 0;
    integer     cycles = 0;
    integer     i;
    integer     idx;
    reg  [31:0] number   [0:9];
    reg         expected [0:9];

    localparam END_PC        = 32'h00000080;   // address of 'end: jal x0, end'
    localparam EXPECT_CYCLES = 22279;         // instructions executed before reaching 'end'
    localparam TIMEOUT       = 50000;
    localparam RESULT_BASE   = 64;           // results start at byte address 64 (word 16)
    localparam COUNT_ADDR    = 128;          // count stored at byte address 128 (word 32)

    main_module dut (.clk(clk), .pc_reset(pc_reset), .debug_pc(debug_pc));

    always #5 clk = ~clk;                    // 10 ns clock period

    // ---- trace: print each verdict as the program stores it ----
    always @(posedge clk) begin
        if (!pc_reset && dut.mem_write) begin
            if (dut.alu_out >= RESULT_BASE && dut.alu_out < RESULT_BASE + 40) begin
                idx = (dut.alu_out - RESULT_BASE) / 4;
                $display("n = %4d  ->  %0s", dut.A8.data_memory[idx],
                         (dut.rs2_data == 1) ? "Armstrong number" : "not an Armstrong number");
            end
            else if (dut.alu_out == COUNT_ADDR)
                $display("count of Armstrong numbers = %0d", dut.rs2_data);
        end
    end

    initial begin
        number[0] = 32'd7    ;  expected[0] = 1'b1;   // Armstrong
        number[1] = 32'd10   ;  expected[1] = 1'b0;   // not Armstrong
        number[2] = 32'd153  ;  expected[2] = 1'b1;   // Armstrong
        number[3] = 32'd154  ;  expected[3] = 1'b0;   // not Armstrong
        number[4] = 32'd370  ;  expected[4] = 1'b1;   // Armstrong
        number[5] = 32'd371  ;  expected[5] = 1'b1;   // Armstrong
        number[6] = 32'd407  ;  expected[6] = 1'b1;   // Armstrong
        number[7] = 32'd1634 ;  expected[7] = 1'b1;   // Armstrong
        number[8] = 32'd9474 ;  expected[8] = 1'b1;   // Armstrong
        number[9] = 32'd9475 ;  expected[9] = 1'b0;   // not Armstrong

        $display("==== Armstrong number check: 10 numbers ====");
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

        for (i = 0; i < 10; i = i + 1) begin
            if (dut.A8.data_memory[i] !== number[i]) begin
                $display("FAIL input table word %0d = %0d, expected %0d", i, dut.A8.data_memory[i], number[i]);
                errors = errors + 1;
            end
            if (dut.A8.data_memory[16 + i] !== {31'b0, expected[i]}) begin
                $display("FAIL result for %0d = %0d, expected %0d", number[i], dut.A8.data_memory[16 + i], expected[i]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("PASS all 10 results are correct");

        if (dut.A8.data_memory[32] !== 32'd7) begin
            $display("FAIL count = %0d, expected 7", dut.A8.data_memory[32]);
            errors = errors + 1;
        end else
            $display("PASS count = %0d", dut.A8.data_memory[32]);

        $display("--------------------------------------------");
        if (errors == 0) $display("ARMSTRONG TEST PASSED");
        else             $display("ARMSTRONG TEST FAILED: %0d error(s)", errors);
        $finish;
    end
endmodule
