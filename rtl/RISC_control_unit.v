`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 19:41:48
// Design Name: 
// Module Name: RISC_control_unit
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


module RISC_control_unit(
    input  wire [31:0] instr,
    input  wire        bout,

    output wire        reg_write,
    output wire        alu_src_a,      
    output wire        alu_src_b,
    output wire [2:0]  imm_sel,
    output wire [3:0]  alu_ctrl,
    output wire        mem_read,
    output wire        mem_write,
    output wire [1:0]  mem_size,
    output wire        mem_unsigned,
    output wire [1:0]  wb_sel,
    output reg  [1:0]  pc_sel
    );
    wire [6:0] opcode   = instr[6:0];
    wire [2:0] funct3   = instr[14:12];
    wire       funct7_5 = instr[30];

    wire       branch, jal, jalr;
    wire [1:0] alu_op; //internal signal for the alu_control

    RISC_main_decoder u_decoder (
        .opcode(opcode),
        .reg_write(reg_write), .alu_src_a(alu_src_a), .alu_src_b(alu_src_b),
        .imm_sel(imm_sel), .mem_read(mem_read), .mem_write(mem_write),
        .wb_sel(wb_sel), .branch(branch), .jal(jal), .jalr(jalr),
        .alu_op(alu_op)
    );

    RISC_alu_op_control u_alu_ctrl (
        .alu_op(alu_op), .funct3(funct3), .funct7_5(funct7_5),
        .alu_ctrl(alu_ctrl)
    );

    assign mem_size     = funct3[1:0];
    assign mem_unsigned = funct3[2];
    
     always @(*) begin
        if (jalr)                       pc_sel = 2'b10;
        else if (jal | (branch & bout)) pc_sel = 2'b01;  //also always ensure if it is the appropriate instruction
        else                            pc_sel = 2'b00;
    end
endmodule
