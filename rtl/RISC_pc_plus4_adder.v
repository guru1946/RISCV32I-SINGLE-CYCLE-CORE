`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.10.2026 06:13:36
// Design Name: 
// Module Name: RISC_pc_plus4_adder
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


module RISC_pc_plus4_adder(
     input [31:0] pc_address,
     output [31:0] pc_plus4
    );
    assign pc_plus4 = pc_address + 32'd4;
endmodule
