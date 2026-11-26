`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.10.2026 03:15:37
// Design Name: 
// Module Name: main_module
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


module main_module(
    input pc_reset,
    input clk,
    output [31:0] debug_pc, //just for the purpose of synthesis - so that the tool doesnt regard the design a unused logic
    output [31:0] debug_wb_data,     // value being written to a register
    output        debug_reg_write,
    output [31:0] debug_mem_addr,    // data-memory address
    output [31:0] debug_mem_wdata,   // data being stored
    output        debug_mem_write 
 
    );
   
    wire [31:0] instr;
    wire [31:0] pc_next, pc_address, pc_plus4, pc_target ;
    wire reg_write, alu_src_a, alu_src_b, mem_write, mem_read, mem_unsigned;
    wire [1:0] wb_sel, pc_sel;
    wire [1:0] mem_size;
    wire [3:0] alu_ctrl;
    wire[2:0] imm_sel;
    
    wire [31:0] rd_data, rs1_data, rs2_data, immediate, op1, op2, alu_out;
    wire [4:0] rd_addr, rs1_addr, rs2_addr;
    
    wire [31:0] read_data, write_data;
    wire bout;
    
    RISC_program_counter A1(.pc_next(pc_next), .pc_address(pc_address), .clk(clk), .pc_reset(pc_reset));
    RISC_pc_sel_mux A2(.pc_plus4(pc_plus4), .pc_sel(pc_sel), .pc_target(pc_target), .alu_out(alu_out), .pc_next(pc_next));
    
    RISC_instruction_memory A3(.pc_address(pc_address), .instr(instr));
    
    RISC_control_unit A4(.bout(bout), .instr(instr), .reg_write(reg_write), .alu_src_a(alu_src_a), .alu_src_b(alu_src_b), .mem_write(mem_write), .mem_read(mem_read), .wb_sel(wb_sel), .pc_sel(pc_sel), .mem_size(mem_size), .mem_unsigned(mem_unsigned), .alu_ctrl(alu_ctrl), .imm_sel(imm_sel));
    
    RISC_register_file A5(.clk(clk), .rd_data(rd_data), .rs1_addr(instr[19:15]), .rs2_addr(instr[24:20]), .rd_addr(instr[11:7]), .reg_write(reg_write), .rs1_data(rs1_data), .rs2_data(rs2_data));
    
    RISC_alu_control_mux A6(.alu_src_a(alu_src_a), .alu_src_b(alu_src_b), .immediate(immediate), .pc_address(pc_address), .rs1_data(rs1_data), .rs2_data(rs2_data), .op1(op1), .op2(op2));
    
    RISC_ALU A7(.op1(op1), .op2(op2), .alu_ctrl(alu_ctrl), .alu_out(alu_out));
    
    RISC_data_memory A8(.clk(clk), .mem_read(mem_read), .mem_write(mem_write), .mem_size(mem_size), .mem_unsigned(mem_unsigned), .write_data(rs2_data), .mem_addr(alu_out), .read_data(read_data));
    
    RISC_wb_sel_mux A9(.wb_sel(wb_sel), .alu_out(alu_out), .pc_plus4(pc_plus4), .read_data(read_data), .immediate(immediate), .rd_data(rd_data));
    
    RISC_imm_generator A10(.imm_sel(imm_sel), .instr(instr), .immediate(immediate));
    
    RISC_branch_comparator A11(.rs1_data(rs1_data), .rs2_data(rs2_data), .bout(bout), .func3(instr[14:12]));
    
    RISC_pc_plus4_adder A12(.pc_address(pc_address), .pc_plus4(pc_plus4));
    RISC_target_adder A13(.pc_address(pc_address), .immediate(immediate), .pc_target(pc_target));
    
    assign debug_pc = pc_address;
    assign debug_wb_data   = rd_data;
    assign debug_reg_write = reg_write;
    assign debug_mem_addr  = alu_out;
    assign debug_mem_wdata = rs2_data;
    assign debug_mem_write = mem_write;
endmodule
