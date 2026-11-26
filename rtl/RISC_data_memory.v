`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:33:49
// Design Name: 
// Module Name: RISC_data_memory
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


module RISC_data_memory(
clk, mem_size, mem_unsigned, mem_addr, mem_read, mem_write, write_data, read_data
    );
input clk, mem_read, mem_write;
input [1:0] mem_size;  //00-b, 01-h, 10-w
input mem_unsigned;	
input [31:0] write_data, mem_addr;
output reg [31:0] read_data;

reg [31:0] data_memory [0:255]; //considered only 256 locations

// asynchronous read and synchronous write
//should take care of load and store operations/instructions also in this

wire [7:0] word_index = mem_addr[9:2];
wire [1:0] which_byte = mem_addr[1:0];
wire [31:0] word = data_memory[mem_addr[9:2]];

reg [7:0] sel_byte;
reg [15:0] sel_half;

always @(*) begin
     case(which_byte) 
         2'b00: sel_byte = word[7:0];
         2'b01: sel_byte = word[15:8];
         2'b10: sel_byte = word[23:16];
         2'b11: sel_byte = word[31:24];
     endcase
     sel_half = which_byte[1] ? word[31:16] : word[15:0];
end

//read
always @(*) begin
  read_data= 32'b0;   // default: doesnt infer a latch
  if(mem_read) begin
     case(mem_size)
        2'b00: read_data = mem_unsigned ? {24'b0, sel_byte} : {{24{sel_byte[7]}}, sel_byte};  //lb
        2'b01: read_data = mem_unsigned ? {16'b0, sel_half} : {{16{sel_half[15]}}, sel_half};  //lh
        2'b10: read_data = word;  //lw
        //3'b100: read_data = {24'b0, data_memory[mem_addr[9:2]][7:0]};  //lbu
        //3'b101: read_data = {16'b0, data_memory[mem_addr[9:2]][15:0]};  //lhu
        default: read_data = 32'b0;
     endcase
end
end

//write

always @(posedge clk) begin
   if(mem_write) begin
       case(mem_size)
          2'b00: case (which_byte)
                      2'b00: data_memory[word_index][7:0] <= write_data[7:0];  //sb
                      2'b01: data_memory[word_index][15:8] <= write_data[7:0]; 
                      2'b10: data_memory[word_index][23:16] <= write_data[7:0];
                      2'b11: data_memory[word_index][31:24] <= write_data[7:0];
                 endcase
                      
          2'b01: if(which_byte[1]) data_memory[word_index][31:16] <= write_data[15:0];
                 else data_memory[word_index][15:0] <= write_data[15:0];
                 
          2'b10: data_memory[word_index] <= write_data;
          default: ;
       endcase
end
end
endmodule
