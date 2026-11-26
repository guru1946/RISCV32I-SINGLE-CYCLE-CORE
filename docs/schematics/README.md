# RTL schematics

Screenshots of the RTL schematics from Vivado
(RTL Analysis > Open Elaborated Design > Schematic).

Save them here as PNG files with these names, so the links in the main README work:

| File name | Shows |
| --- | --- |
| `top_level.png` | `main_module`: all blocks and the connections between them |
| `A1_program_counter.png` | `RISC_program_counter` |
| `A2_pc_sel_mux.png` | `RISC_pc_sel_mux` |
| `A3_instruction_memory.png` | `RISC_instruction_memory` |
| `A4_control_unit.png` | `RISC_control_unit` |
| `A5_register_file.png` | `RISC_register_file` |
| `A6_alu_control_mux.png` | `RISC_alu_control_mux` |
| `A7_alu.png` | `RISC_ALU` |
| `A8_data_memory.png` | `RISC_data_memory` |
| `A9_wb_sel_mux.png` | `RISC_wb_sel_mux` |
| `A10_imm_generator.png` | `RISC_imm_generator` |
| `A11_branch_comparator.png` | `RISC_branch_comparator` |
| `A12_pc_plus4_adder.png` | `RISC_pc_plus4_adder` |
| `A13_target_adder.png` | `RISC_target_adder` |

To open one module on its own: in the Netlist window, right-click the instance
(for example `A7`) and choose Schematic. Use Zoom Fit before taking the screenshot.
File names are case sensitive on GitHub.
