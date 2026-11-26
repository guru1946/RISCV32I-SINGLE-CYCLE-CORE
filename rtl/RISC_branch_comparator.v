`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:25:35
// Design Name: 
// Module Name: RISC_branch_comparator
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


module RISC_branch_comparator(func3, rs1_data, rs2_data, bout);
input [31:0] rs1_data, rs2_data;
input [2:0] func3;
output reg bout;

always @(*) begin

  case(func3) 
    3'b000: bout = (rs1_data == rs2_data);  //beq
    3'b001: bout = (rs1_data != rs2_data);  //bne
    3'b100: bout = ($signed(rs1_data) < $signed(rs2_data));  //blt
    3'b101: bout = ($signed(rs1_data) >= $signed(rs2_data));  //bge
    3'b110: bout = (rs1_data < rs2_data);  //bltu
    3'b111: bout = (rs1_data >= rs2_data);  //bgeu
    default: bout = 1'b0;
  endcase

end
    
endmodule
