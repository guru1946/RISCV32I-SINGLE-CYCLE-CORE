# RV32I Single-Cycle Processor

A 32-bit RISC-V processor implementing the RV32I base integer instruction set, written in
synthesizable Verilog. Every instruction completes in one clock cycle. The design is verified
by running complete programs on it (a Fibonacci sequence and an Armstrong number check) and
was synthesized with AMD Vivado.

## Features

- 37 RV32I instructions: register and immediate arithmetic/logic, shifts, `slt`/`sltu`,
  loads and stores (byte, halfword, word; signed and unsigned loads), all six branches,
  `jal`, `jalr`, `lui`, `auipc`. Not implemented: `fence`, `ecall`, `ebreak`, CSRs.
- Single-cycle datapath: one instruction per clock (CPI = 1)
- Separate instruction memory and data memory, 256 words (1 KiB) each
- Purely combinational control unit (no FSM)
- Synchronous, active-high reset to address `0x00000000`

## Repository structure

```
rv32i-single-cycle/
├── rtl/                     Verilog source files (see rtl/README.md)
├── sim/
│   ├── fibonacci/           program.mem, tb_fibonacci.v, expected_output.txt
│   ├── armstrong/           program.mem, tb_armstrong.v, expected_output.txt
│   └── unit/                tb_RISC_ALU.v (self-checking ALU unit test)
├── constraints/
│   └── core.xdc             10 ns clock constraint used for synthesis
├── docs/
│   └── schematics/          RTL schematic screenshots from Vivado
└── README.md
```

## Architecture

![Top-level RTL schematic](docs/schematics/top_level.png)

| Instance | Module | Function |
| --- | --- | --- |
| `A1` | `RISC_program_counter` | 32-bit PC register with synchronous reset |
| `A2` | `RISC_pc_sel_mux` | Selects the next PC |
| `A3` | `RISC_instruction_memory` | 256-word ROM, loaded from `program.mem` |
| `A4` | `RISC_control_unit` | Main decoder + ALU control + next-PC select |
| `A5` | `RISC_register_file` | 32 x 32-bit registers, 2 read ports, 1 write port, `x0` = 0 |
| `A6` | `RISC_alu_control_mux` | Selects the two ALU operands |
| `A7` | `RISC_ALU` | 10 operations (see below) |
| `A8` | `RISC_data_memory` | 1 KiB, byte addressable, little endian |
| `A9` | `RISC_wb_sel_mux` | Selects the value written back to the register file |
| `A10` | `RISC_imm_generator` | Builds I, S, B, U and J immediates |
| `A11` | `RISC_branch_comparator` | Evaluates the branch condition selected by funct3 |
| `A12` | `RISC_pc_plus4_adder` | PC + 4 |
| `A13` | `RISC_target_adder` | PC + immediate (branch and JAL target) |

Per-module schematics: [A1](docs/schematics/A1_program_counter.png) ·
[A2](docs/schematics/A2_pc_sel_mux.png) · [A3](docs/schematics/A3_instruction_memory.png) ·
[A4](docs/schematics/A4_control_unit.png) · [A5](docs/schematics/A5_register_file.png) ·
[A6](docs/schematics/A6_alu_control_mux.png) · [A7](docs/schematics/A7_alu.png) ·
[A8](docs/schematics/A8_data_memory.png) · [A9](docs/schematics/A9_wb_sel_mux.png) ·
[A10](docs/schematics/A10_imm_generator.png) · [A11](docs/schematics/A11_branch_comparator.png) ·
[A12](docs/schematics/A12_pc_plus4_adder.png) · [A13](docs/schematics/A13_target_adder.png)

### Control signals

| Signal | Width | Values |
| --- | --- | --- |
| `reg_write` | 1 | 1 = write `rd` at the clock edge |
| `alu_src_a` | 1 | 0 = rs1, 1 = PC (AUIPC) |
| `alu_src_b` | 1 | 0 = rs2, 1 = immediate |
| `imm_sel` | 3 | 000 I, 001 S, 010 B, 011 U, 100 J |
| `alu_ctrl` | 4 | 0000 ADD, 0001 SUB, 0010 SLL, 0011 SLT, 0100 SLTU, 0101 XOR, 0110 SRL, 0111 SRA, 1000 OR, 1001 AND |
| `mem_read` / `mem_write` | 1 / 1 | data memory read / write enable |
| `mem_size` | 2 | funct3[1:0]: 00 byte, 01 halfword, 10 word |
| `mem_unsigned` | 1 | funct3[2]: 1 = zero-extend loads (`lbu`, `lhu`) |
| `wb_sel` | 2 | 00 ALU result, 01 memory data, 10 PC + 4, 11 immediate (LUI) |
| `pc_sel` | 2 | 00 PC + 4, 01 PC + immediate (taken branch, JAL), 10 (rs1 + imm) with bit 0 cleared (JALR) |

The branch comparator outputs a single bit, `bout`, which is true when the condition selected
by funct3 holds. The control unit takes a branch only when the instruction is a branch **and**
`bout` is 1.

## Simulation

The complete design was simulated with two test programs, a Fibonacci sequence and an
Armstrong number check, and the ALU was tested on its own with a unit testbench. All test
cases passed.

## Synthesis results

Vivado, target device Zynq-7010 (`xc7z010iclg225-1L`), clock constraint 10 ns
(`constraints/core.xdc`), synthesized with the Fibonacci program (`sim/fibonacci/program.mem`)
loaded in the instruction memory.

| Metric | Value |
| --- | --- |
| Slice LUTs | 463 of 17,600 (2.6%) |
| Slice registers | 36 of 35,200 (0.1%) |
| F7 / F8 muxes | 64 / 32 |
| Register file and data memory | Mapped to distributed (LUT) RAM |

**The results depend on the program.** The instruction memory is a ROM whose contents are
fixed at synthesis time, so Vivado removes any logic the loaded program can never use, such as
ALU operations, instruction types and registers it never touches. A program that uses more of
the instruction set gives higher utilization.

## Roadmap

- 5-stage pipelined version (IF, ID, EX, MEM, WB) with forwarding and hazard detection
- Compare area and maximum frequency against this single-cycle design
