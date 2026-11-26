`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:39:40
// Design Name: 
// Module Name: RISC_register_file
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


module RISC_register_file(
rs1_data, rs2_data, rs1_addr, rs2_addr, rd_data, rd_addr, reg_write, clk
    );
    //two combinational reading operations and one sequential clocked writing 

input clk,reg_write;
output [31:0] rs1_data, rs2_data;
input  [31:0] rd_data;
input [4:0] rs1_addr, rs2_addr, rd_addr;	

reg [31:0] regs [0:31]; //32 registers each of lenght 32 bits regs[0] =  x0 of 32 bits
//two combinational reading operations

integer i;
initial begin
    for (i = 0; i < 32; i = i + 1)
        regs[i] = 32'b0;
end

assign rs1_data = (rs1_addr == 5'b0) ? 32'b0 : regs[rs1_addr];

assign rs2_data = (rs2_addr == 5'b0) ? 32'b0 : regs[rs2_addr];

//one sequential clocked writing 

always @(posedge clk) begin
if(reg_write && rd_addr != 5'b0) regs[rd_addr] <= rd_data;
end
endmodule
