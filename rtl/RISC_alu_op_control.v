`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:31:40
// Design Name: 
// Module Name: RISC_alu_op_control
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


module RISC_alu_op_control(
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_5,     // instr[30]
    output reg  [3:0] alu_ctrl
    );
        localparam ADD  = 4'b0000, SUB = 4'b0001, SLL = 4'b0010,
               SLT  = 4'b0011, SLTU = 4'b0100, XOR = 4'b0101,
               SRL  = 4'b0110, SRA = 4'b0111, OR  = 4'b1000,
               AND  = 4'b1001;

    always @(*) begin
        case (alu_op)
            2'b00, 2'b01: alu_ctrl = ADD;
            default: begin
                case (funct3)
                    3'b000: alu_ctrl = (alu_op == 2'b10 && funct7_5) ? SUB : ADD;
                    3'b001: alu_ctrl = SLL;
                    3'b010: alu_ctrl = SLT;
                    3'b011: alu_ctrl = SLTU;
                    3'b100: alu_ctrl = XOR;
                    3'b101: alu_ctrl = funct7_5 ? SRA : SRL;
                    3'b110: alu_ctrl = OR;
                    3'b111: alu_ctrl = AND;
                    default: alu_ctrl = ADD;
                endcase
            end
        endcase
    end
endmodule
