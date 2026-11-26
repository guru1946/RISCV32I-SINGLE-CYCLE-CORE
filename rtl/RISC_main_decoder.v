`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:38:11
// Design Name: 
// Module Name: RISC_main_decoder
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


module RISC_main_decoder(
    input  wire [6:0] opcode,
    output reg        reg_write,
    output reg        alu_src_a,  //
    output reg        alu_src_b,  //2 things to select from : imm and rs2_data  
    output reg  [2:0] imm_sel,
    output reg        mem_read,
    output reg        mem_write,
    output reg  [1:0] wb_sel,
    output reg        branch,
    output reg        jal,
    output reg        jalr,
    output reg  [1:0] alu_op  //alu used for address calculations in lod, str and other instructions
    );
    //there are two ways is which we can implement the U instr - directly giving the imm to the wb mux


    localparam I_LOD   = 7'b0000011;
    localparam I_ALU   = 7'b0010011;
    localparam AUIPC = 7'b0010111;
    localparam S_TYPE  = 7'b0100011;
    localparam R_TYPE   = 7'b0110011;
    localparam LUI    = 7'b0110111;
    localparam B_TYPE = 7'b1100011;
    localparam JALR   = 7'b1100111;
    localparam JAL    = 7'b1101111;


//first we declare the defaults, so that latch may not be inferred when not assigned
    always @(*) begin
        reg_write = 1'b0;
        alu_src_a = 1'b0;
        alu_src_b = 1'b0;
        imm_sel   = 3'b000;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        wb_sel    = 2'b00;
        branch    = 1'b0;
        jal       = 1'b0;
        jalr      = 1'b0;
        alu_op    = 2'b00;

        case (opcode)
            R_TYPE: begin
                reg_write = 1'b1;
                alu_op    = 2'b10;
            end

            I_ALU: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel   = 3'b000;
                alu_op    = 2'b11;
            end

            I_LOD: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel   = 3'b000;
                mem_read  = 1'b1;
                wb_sel    = 2'b01;
            end

            S_TYPE: begin
                alu_src_b = 1'b1;
                imm_sel   = 3'b001;
                mem_write = 1'b1;
            end

            B_TYPE: begin
                imm_sel   = 3'b010;
                branch    = 1'b1;
                alu_op    = 2'b01;
            end

            JAL: begin  //this saves the address of pc+4 in rd nd then executed pc+offset and comes back to the saved address
                reg_write = 1'b1;
                imm_sel   = 3'b100;
                wb_sel    = 2'b10;
                jal       = 1'b1;
            end

            JALR: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel   = 3'b000;
                wb_sel    = 2'b10;
                jalr      = 1'b1;
            end

            LUI: begin
                reg_write = 1'b1;
                imm_sel   = 3'b011;
                wb_sel    = 2'b11;      // write imm straight to rd
            end
            AUIPC: begin
                reg_write = 1'b1;
                alu_src_a = 1'b1;       // PC + imm
                alu_src_b = 1'b1;
                imm_sel   = 3'b011;
            end
            default: ;
        endcase
    end
endmodule
