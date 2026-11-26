# rtl

Place the Verilog source files of the core here:

| File | Instance in `main_module` |
| --- | --- |
| `main_module.v` | top level |
| `RISC_program_counter.v` | `A1` |
| `RISC_pc_sel_mux.v` | `A2` |
| `RISC_instruction_memory.v` | `A3` |
| `RISC_control_unit.v` | `A4` |
| `RISC_main_decoder.v` | inside `A4` |
| `RISC_alu_op_control.v` | inside `A4` |
| `RISC_register_file.v` | `A5` |
| `RISC_alu_control_mux.v` | `A6` |
| `RISC_ALU.v` | `A7` |
| `RISC_data_memory.v` | `A8` |
| `RISC_wb_sel_mux.v` | `A9` |
| `RISC_imm_generator.v` | `A10` |
| `RISC_branch_comparator.v` | `A11` |
| `RISC_pc_plus4_adder.v` | `A12` |
| `RISC_target_adder.v` | `A13` |
