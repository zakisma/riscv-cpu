# Single-Cycle Processor and Primality Tester

## Overview

This repository contains a Verilog implementation of a 32-bit single-cycle processor. It also includes a RISC-V assembly program designed to iterate over an array of integers in memory, evaluate their primality, and overwrite the original values with boolean results.

---

## Source Files

* **`Ismoilov_Abdulaziz_CPU.v`**: The primary hardware description file containing the top-level processor instantiation and sub-modules. Key components include the Arithmetic Logic Unit (`mod_alu_block`), instruction decoder (`mod_opcode_decoder`), and dedicated instruction and data memory modules.
* **`testbench.v`**: The simulation environment that initializes the CPU, generates the clock signal, toggles the reset state, and handles file dumping.
* **`Ismoilov_Abdulaziz_prog1.asm`**: The RISC-V assembly source code for the prime number calculation routine.

---

## CPU Architecture

The processor implements a single-cycle datapath compatible with standard RISC-V instruction formats (R, I, S, B, U, and J types).

The Instruction Set Architecture (ISA) supports the following operations:

* **Arithmetic & Logic**: `add`, `addi`, `sub`, `and`, `andi`, `or`, `ori`, `xor`, `xori`.
* **Multiplication & Division**: `div`, `rem`.
* **Shifts**: `sll`, `slli`, `srl`, `srli`, `sra`, `srai`.
* **Comparisons**: `slt`, `sltu`, `slti`, `sltiu`.
* **Control Flow**: `beq`, `bne`, `blt`, `jal`, `jalr`.
* **Memory Access**: `lw`, `sw` (implemented as word-aligned operations).
* **Upper Immediate**: `lui`, `auipc`.

---

## Software Implementation (`prog1.asm`)

The assembly routine executes the following sequence:

1. Initializes execution by loading the base address (pointer) of the target array and the total array size directly from memory.
2. Enters a main execution loop (`for`) that processes each array element sequentially.
3. Executes a primality check (`prime` routine) by attempting modulo division (`rem`) against incrementing integer values.
4. Overwrites the original memory address with `1` if the integer is prime, or `0` if it is not prime.

---

## Simulation Setup

To compile and simulate this project:

1. Ensure the compiled hexadecimal memory files are located in the working directory. Instruction memory requires `Ismoilov_Abdulaziz_prog1.hex`. Data memory initializes from `memfile_data.hex`.
2. Compile the design using a standard Verilog simulator (e.g., Icarus Verilog).
3. Execute the resulting simulation binary. The testbench is configured to assert the reset line, run the simulation for 100 time units, and then terminate.
4. Upon successful completion, the testbench writes the updated contents of the data memory (`RAM[0]` through `RAM[63]`) to a file named `after_test.hex` for verification.
