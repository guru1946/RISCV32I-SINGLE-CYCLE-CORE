`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 22:59:24
// Design Name: 
// Module Name: RISC_program_counter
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


module RISC_program_counter(
    output reg [31:0] pc_address,
    input [31:0] pc_next,
    input pc_reset,
    input clk
    );
    
    always @(posedge clk) begin
    if(pc_reset) pc_address <= 32'b0;
    else   pc_address <= pc_next;
    end
endmodule
