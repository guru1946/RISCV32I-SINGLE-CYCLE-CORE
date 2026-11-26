`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 18:39:32
// Design Name: 
// Module Name: RISC_ALU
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

module RISC_ALU(op1, op2, alu_ctrl, alu_out);

input [31:0] op1, op2;
input [3:0] alu_ctrl;
output reg [31:0] alu_out;

wire [4:0] shift;
assign shift = op2[4:0];


    localparam ADD  = 4'b0000, SUB = 4'b0001, SLL = 4'b0010,
               SLT  = 4'b0011, SLTU = 4'b0100, XOR = 4'b0101,
               SRL  = 4'b0110, SRA = 4'b0111, OR  = 4'b1000,
               AND  = 4'b1001;

always @(*) begin 

  case(alu_ctrl) 
     ADD: alu_out = op1+op2;  //add
     SUB: alu_out = op1-op2;  //sub
     SLL: alu_out = op1<< shift;  //sll
     SLT: alu_out = {31'b0,$signed(op1) < $signed(op2)};  //slt
     SLTU: alu_out = {31'b0, op1 < op2}; //sltu
     XOR: alu_out = op1^op2;  //xor
     SRL: alu_out = op1 >> shift;  //srl
     SRA: alu_out = $signed(op1) >>> shift;   //sra
     OR: alu_out = op1 | op2;  //or
     AND: alu_out = op1 & op2;  //and
     default: alu_out = 32'b0;  // default case

  endcase

end

endmodule
