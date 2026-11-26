`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.10.2026 03:30:31
// Design Name: 
// Module Name: RISC_alu_control_mux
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


module RISC_alu_control_mux(
     input alu_src_a, alu_src_b,
     input [31:0] rs1_data, rs2_data,
     input [31:0] immediate,
     input [31:0] pc_address,
     output reg [31:0] op1, op2
    );
    
    always @(*) begin
        op1 = alu_src_a ? pc_address : rs1_data;
    end
    
    always @(*) begin
       op2 = alu_src_b ? immediate: rs2_data;
    end
endmodule
