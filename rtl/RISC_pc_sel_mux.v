`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 22:31:40
// Design Name: 
// Module Name: RISC_pc_sel_mux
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


module RISC_pc_sel_mux( 
    input  wire [31:0] pc_plus4,     // sequential next instruction
    input  wire [31:0] pc_target,    // PC + imm, from the target adder
    input  wire [31:0] alu_out,   // rs1 + imm, computed by the ALU for JALR
    input  wire [1:0]  pc_sel,       // from control unit
    output reg  [31:0] pc_next       // to the PC register
    );
    
    always @(*) begin
        case (pc_sel)
            2'b00:   pc_next = pc_plus4;
            2'b01:   pc_next = pc_target;
            2'b10:   pc_next = {alu_out[31:1], 1'b0};
            default: pc_next = pc_plus4; 
         endcase
    end
endmodule
