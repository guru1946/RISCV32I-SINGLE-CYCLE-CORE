`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 22:24:53
// Design Name: 
// Module Name: RISC_wb_sel_mux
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


module RISC_wb_sel_mux(
    input  wire [31:0] alu_out,  
    input  wire [31:0] read_data,    
    input  wire [31:0] pc_plus4,     
    input  wire [31:0] immediate,          
    input  wire [1:0]  wb_sel,       
    output reg  [31:0] rd_data 
    );
    
     always @(*) begin
        case (wb_sel)
            2'b00:   rd_data = alu_out;   
            2'b01:   rd_data = read_data;    
            2'b10:   rd_data = pc_plus4;    
            2'b11:   rd_data = immediate;     //lui      
            default: rd_data = 32'b0;       
        endcase
    end
endmodule
