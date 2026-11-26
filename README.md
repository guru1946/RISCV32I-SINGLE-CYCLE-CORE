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

## Test programs

Each folder in `sim/` holds a program (`program.mem`, one 32-bit instruction per line in hex,
with the assembly as a comment), a self-checking testbench for the whole design, and the console
output a correct design produces (`expected_output.txt`).

### Fibonacci (`sim/fibonacci`)

Computes the first 20 Fibonacci numbers and stores F(i) in data memory at byte address `4*i`,
then reads F(19) back with `lw`.

- Expected: `0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233, 377, 610, 987, 1597, 2584, 4181`
- Reaches the end of the program after **145 clock cycles**
- Instructions used: `addi`, `add`, `sw`, `lw`, `bne`, `jal`

### Armstrong number check (`sim/armstrong`)

An Armstrong number equals the sum of its digits, each raised to the power of the number of
digits (153 = 1³ + 5³ + 3³). The program checks 10 numbers using a subroutine called with
`jal` and returning with `jalr`. RV32I has no multiply or divide instructions, so the program
divides by 10 with repeated subtraction and multiplies with shift-and-add.

| Number | Result |
| --- | --- |
| 7, 153, 370, 371, 407, 1634, 9474 | Armstrong |
| 10, 154, 9475 | not Armstrong |

- Memory layout: inputs at addresses 0 to 36, results (1 or 0) at 64 to 100, count (7) at 128
- Reaches the end of the program after **22,279 clock cycles**
- Instructions used: `addi`, `add`, `sub`, `andi`, `slli`, `srli`, `sltiu`, `lui`, `lw`, `sw`,
  `beq`, `bne`, `bltu`, `jal`, `jalr`

Both testbenches check every result in data memory, the final register values, and that the
cycle count matches the number of instructions executed (one instruction per cycle).

### ALU unit test (`sim/unit`)

`tb_RISC_ALU.v` tests the ALU on its own: all 10 operations, including signed vs unsigned
comparisons, shift amounts and overflow cases, 39 checks in total. It needs only
`rtl/RISC_ALU.v` and prints `ALL 39 TESTS PASSED` when the ALU is correct.

```bash
cd sim/unit
iverilog -g2005 -o alu.vvp ../../rtl/RISC_ALU.v tb_RISC_ALU.v
vvp alu.vvp
```

### Testbench requirements

The testbenches look inside the design, so `main_module` must have:

- ports `clk`, `pc_reset` (active high) and `debug_pc[31:0]`
- the register file instantiated as `A5` (array `regs`) and the data memory as `A8` (array `data_memory`)
- the wires `mem_write`, `alu_out` and `rs2_data`
- an instruction memory that loads the file `program.mem`

## Running a simulation

### Vivado

1. Add all files in `rtl/` as design sources.
2. Add the `program.mem` of **one** program as a design source. Both programs use the same
   file name, so add only one at a time.
3. Add the matching testbench (`tb_fibonacci.v` or `tb_armstrong.v`) as a simulation source and
   set it as the simulation top.
4. Settings > Simulation > Simulation tab: set `xsim.simulate.runtime` to `-all`.
5. Run Behavioral Simulation and compare the Tcl Console with `expected_output.txt`.

### Icarus Verilog

```bash
cd sim/fibonacci
iverilog -g2005 -o sim.vvp ../../rtl/*.v tb_fibonacci.v
vvp sim.vvp
```

Run from inside the program folder, so the simulator finds `program.mem`.

## Synthesis results

Vivado, target device Zynq-7010 (`xc7z010iclg225-1L`), clock constraint 10 ns
(`constraints/core.xdc`).

| Metric | Value |
| --- | --- |
| Slice LUTs | 1,254 of 17,600 (7.1%) |
| Slice registers | 32 (the PC) |
| F7 / F8 muxes | 64 / 32 |
| Register file and data memory | Mapped to distributed (LUT) RAM |
| Setup WNS at 10 ns | -3.915 ns |
| Estimated maximum frequency | about 72 MHz |
| Hold | met (WHS +0.419 ns) |

These are post-synthesis estimates and do not include routing delay. The LUT count depends
slightly on the program stored in the instruction memory. The critical path is the full
single-cycle path: PC, instruction memory, register file, ALU, data memory and write-back
to the register file.

## Roadmap

- 5-stage pipelined version (IF, ID, EX, MEM, WB) with forwarding and hazard detection
- Compare area and maximum frequency against this single-cycle design
