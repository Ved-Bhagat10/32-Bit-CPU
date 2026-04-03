# 32-Bit CPU using Verilog

This project implements a simple 32-bit single-cycle CPU using Verilog.
The goal of this design was to understand how a CPU works internally by building it step by step—from basic components to a complete execution system.

---

## Approach

The CPU was designed in a modular way by first building individual components and then combining them together.
The components used were:

1. ALU (Arithmetic and Logic Unit)
2. Register File
3. Datapath (combining Register File and ALU)
4. Control Unit (consists of Instruction Decoder)
5. Execution Core (combining Datapath and Control Unit)
6. Instruction Memory (consists of Instruction Memory, Instruction Register and Program Counter)
7. CPU (combining Instruction Memory and Execution Core)

---

## The Instruction Set

The instruction set was intentionally kept simple to focus on understanding the working of a single-cycle CPU.

The Instruction Set of a CPU plays a very important role in determining what operations the CPU can perform. The instructions are 16 bits long. These instructions are sent to the Instruction Register by Instruction Memory.

The instruction field is as follows:

```
[15:13] -> OPCODE
[12:10] -> RD  (Destination Register)
[9:7]   -> RS1 (Source Register 1)
[6:4]   -> RS2 (Source Register 2)
[9:0]   -> IMM (Immediate 10-bit data)
```

When the opcode is any value from `000` to `110`, the instruction field looks like:

```
[15:13] -> OPCODE
[12:10] -> RD  (Destination Register)
[9:7]   -> RS1 (Source Register 1)
[6:4]   -> RS2 (Source Register 2)
[3:0]   -> Reserved Bits
```

When the opcode is `111`, the instruction field looks like:

```
[15:13] -> OPCODE
[12:10] -> RD  (Destination Register)
[9:0]   -> IMM (Immediate 10-bit data)
```

This design supports only one mode for performing operations — using registers. Since data memory is not used, only immediate data can be loaded into the Register File.

The supported operations are:

| Opcode | Operation                  |
|--------|----------------------------|
| `000`  | ADD                        |
| `001`  | SUBTRACT                   |
| `010`  | Bitwise AND                |
| `011`  | Bitwise OR                 |
| `100`  | Bitwise XOR                |
| `101`  | Logical Left Shift         |
| `110`  | Logical Right Shift        |
| `111`  | Load Immediate to Register |

---

## Flow

### 1. Instruction Fetch
PC provides address → Instruction Memory outputs 16-bit instruction.

### 2. Instruction Decode
Control Unit decodes the instruction:
- Extracts opcode
- Determines RD, RS1, RS2
- Generates control signals: `we`, `imm`, `alu_sel`

### 3. Operand Read
Register File reads:
- `RD1 = regfile[RS1]`
- `RD2 = regfile[RS2]`

`RD1` and `RD2` are the data inputs to the ALU.

### 4. Execute (ALU)
ALU performs the operation based on `alu_sel`:
- Arithmetic: ADD, SUB
- Logical: AND, OR, XOR
- Shift: `<<`, `>>`

Also generates flags:
- `zero`
- `carry`
- `overflow`

### 5. Write Back Selection
A multiplexer selects the write data:

```
wd = (imm == 1) ? imm_data : result
```

### 6. Register Write
On positive clock edge:

```
if (we == 1)
    regfile[rd] <- wd
```

---

## Code

The source files for the entire design, along with testbenches, are provided in the folder. All code has been executed and verified for correct functioning.

---

## Waveform Verification

The following waveforms show the execution of instructions and validate the correct working of the CPU.

### General Operation

- PC increments every clock cycle
- Instructions are fetched and decoded correctly
- Register values are read and passed to the ALU
- Results are written back to the register file

![General Operations](03-images/General_ops_waveform.png)

### Carry and Overflow Conditions

- Carry flag is generated correctly for addition and subtraction
- Overflow flag is triggered for signed arithmetic overflow
- ALU outputs and flags behave as expected

![Carry and Overflow](03-images/Flags_waveform.png)
















