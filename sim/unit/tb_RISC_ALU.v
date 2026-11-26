`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 18:42:47
// Design Name: 
// Module Name: RISC_ALU_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns/1ps
module tb_RISC_ALU;
    reg  [31:0] op1, op2;
    reg  [3:0]  alu_ctrl;
    wire [31:0] alu_out;
    integer errors = 0;
    integer tests  = 0;

    RISC_ALU dut (.op1(op1), .op2(op2), .alu_ctrl(alu_ctrl), .alu_out(alu_out));

    localparam ADD  = 4'b0000, SUB = 4'b0001, SLL = 4'b0010,
               SLT  = 4'b0011, SLTU = 4'b0100, XOR = 4'b0101,
               SRL  = 4'b0110, SRA = 4'b0111, OR  = 4'b1000,
               AND  = 4'b1001;

    task check(input [3:0] ctrl, input [31:0] a, input [31:0] b,
               input [31:0] expected, input [255:0] name);
        begin
            alu_ctrl = ctrl; op1 = a; op2 = b; #1;
            tests = tests + 1;
            if (alu_out !== expected) begin
                $display("FAIL %-28s op1=%h op2=%h got=%h expected=%h",
                         name, a, b, alu_out, expected);
                errors = errors + 1;
            end else
                $display("PASS %-28s %h", name, alu_out);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, tb_RISC_ALU);

        // ---------------- ADD ----------------
        check(ADD, 32'd5,        32'd3,        32'd8,        "add 5+3");
        check(ADD, 32'hFFFFFFFF, 32'd1,        32'd0,        "add wraparound");
        check(ADD, 32'hFFFFFFFB, 32'd3,        32'hFFFFFFFE, "add -5+3 = -2");
        check(ADD, 32'h7FFFFFFF, 32'd1,        32'h80000000, "add overflow (no trap)");

        // ---------------- SUB ----------------
        check(SUB, 32'd9,        32'd9,        32'd0,        "sub equal = 0");
        check(SUB, 32'd5,        32'd7,        32'hFFFFFFFE, "sub 5-7 = -2");
        check(SUB, 32'd0,        32'd1,        32'hFFFFFFFF, "sub 0-1 = -1");
        check(SUB, 32'h80000000, 32'd1,        32'h7FFFFFFF, "sub underflow wraps");

        // ---------------- SLL ----------------
        check(SLL, 32'd1,        32'd4,        32'h00000010, "sll 1<<4");
        check(SLL, 32'd1,        32'd31,       32'h80000000, "sll by 31");
        check(SLL, 32'hFFFFFFFF, 32'd0,        32'hFFFFFFFF, "sll by 0");
        check(SLL, 32'd1,        32'h00000025, 32'h00000020, "sll uses only op2[4:0]");

        // ---------------- SRL ----------------
        check(SRL, 32'h80000000, 32'd4,        32'h08000000, "srl fills zeros");
        check(SRL, 32'hFFFFFFFF, 32'd31,       32'h00000001, "srl by 31");
        check(SRL, 32'h80000000, 32'h00000024, 32'h08000000, "srl uses only op2[4:0]");

        // ---------------- SRA ----------------
        check(SRA, 32'h80000000, 32'd4,        32'hF8000000, "sra negative fills ones");
        check(SRA, 32'h40000000, 32'd4,        32'h04000000, "sra positive fills zeros");
        check(SRA, 32'h80000000, 32'd31,       32'hFFFFFFFF, "sra by 31");
        check(SRA, 32'hF0000000, 32'd0,        32'hF0000000, "sra by 0");

        // ---------------- SLT (signed) ----------------
        check(SLT, 32'd3,        32'd7,        32'd1,        "slt 3<7");
        check(SLT, 32'd7,        32'd3,        32'd0,        "slt 7<3 false");
        check(SLT, 32'd4,        32'd4,        32'd0,        "slt equal false");
        check(SLT, 32'hFFFFFFFF, 32'd1,        32'd1,        "slt -1<1 true");
        check(SLT, 32'd1,        32'hFFFFFFFF, 32'd0,        "slt 1<-1 false");
        check(SLT, 32'h80000000, 32'h7FFFFFFF, 32'd1,        "slt min<max true");

        // ---------------- SLTU (unsigned) ----------------
        check(SLTU, 32'd3,        32'd7,        32'd1,       "sltu 3<7");
        check(SLTU, 32'hFFFFFFFF, 32'd1,        32'd0,       "sltu 0xFFFFFFFF<1 false");
        check(SLTU, 32'd1,        32'hFFFFFFFF, 32'd1,       "sltu 1<0xFFFFFFFF true");
        check(SLTU, 32'h80000000, 32'h7FFFFFFF, 32'd0,       "sltu 0x80000000<0x7FFFFFFF");
        check(SLTU, 32'd0,        32'd5,        32'd1,       "sltu 0<5 (snez trick)");

        // ---------------- logic ----------------
        check(XOR, 32'hF0F0F0F0, 32'hFFFF0000, 32'h0F0FF0F0, "xor");
        check(XOR, 32'h12345678, 32'h12345678, 32'h00000000, "xor self = 0");
        check(XOR, 32'h0000FFFF, 32'hFFFFFFFF, 32'hFFFF0000, "xor -1 = not");
        check(OR,  32'hF0F0F0F0, 32'h0F0F0F0F, 32'hFFFFFFFF, "or");
        check(OR,  32'h00000000, 32'h00000000, 32'h00000000, "or zeros");
        check(AND, 32'hFFFF0000, 32'h0F0FF0F0, 32'h0F0F0000, "and");
        check(AND, 32'hFFFFFFFF, 32'h00000000, 32'h00000000, "and with 0");

        // ---------------- unused codes ----------------
        check(4'b1010, 32'hDEADBEEF, 32'h12345678, 32'h0, "unused code 1010 -> 0");
        check(4'b1111, 32'hDEADBEEF, 32'h12345678, 32'h0, "unused code 1111 -> 0");

        $display("------------------------------------------------------------");
        if (errors == 0) $display("ALL %0d TESTS PASSED", tests);
        else             $display("%0d of %0d TEST(S) FAILED", errors, tests);
        $finish;
    end
endmodule
