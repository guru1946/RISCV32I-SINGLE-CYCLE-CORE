`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:36:35
// Design Name: 
// Module Name: RISC_instruction_memory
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


module RISC_instruction_memory(
pc_address, instr
    );
input [31:0] pc_address;
output [31:0] instr;

reg [31:0] instructions [0:255];   // 256 locations with each instruction of 32 bits

initial begin
    $readmemh("program.mem", instructions);
end

assign instr = instructions[pc_address[9:2]]; //PC[1:0] are omitted because instructions are 4-byte aligned.

//for 256 locations 8bits of the address is enough
endmodule
