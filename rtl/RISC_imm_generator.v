`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:35:20
// Design Name: 
// Module Name: RISC_imm_generator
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


module RISC_imm_generator(
instr, imm_sel, immediate
    );
input [31:0] instr;
input [2:0] imm_sel;
output reg [31:0] immediate;

always @(*) begin
  case(imm_sel) 
     3'b000: immediate = {{20{instr[31]}}, instr[31:20]};  //Itype
     3'b001: immediate = {{20{instr[31]}}, instr[31:25], instr[11:7]};  //s type
     3'b010: immediate = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}; //b type	
     3'b011: immediate = {instr[31:12], 12'b0};  //u type
     3'b100: immediate = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};  // jtype
     default: immediate = 32'b0;
  endcase
end
endmodule
