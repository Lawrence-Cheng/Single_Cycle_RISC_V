# Single-Cycle RISC-V Processor

A single-cycle RISC-V processor core written in Verilog and synthesized to a standard-cell gate-level netlist with Synopsys Design Compiler.

This was Homework 2 of the Digital System Design course (Spring 2026) at National Taiwan University.

## Supported instructions

| Type | Instructions |
|---|---|
| R-type | `add`, `sub`, `and`, `or`, `slt` |
| Load and store | `lw`, `sw` |
| Branch | `beq` |
| Jump | `jal`, `jalr` |

## Architecture

The core follows the textbook single-cycle datapath. Every instruction is fetched, decoded, executed, and written back within one clock cycle.

```mermaid
flowchart LR
    subgraph FETCH [Fetch]
        PC[PC]
        IROM[(Instruction ROM)]
        ECI[endian_converter]
    end
    subgraph DECODE [Decode]
        CTRL[Control]
        RF[Register_File]
        IMM[Imm_Gen]
        ALUC[ALU_Control]
    end
    subgraph EXECUTE [Execute]
        MUXA{{MUX: ALUSrc}}
        ALU[ALU]
    end
    subgraph MEMORY [Memory]
        ECW[endian_converter]
        DMEM[(Data memory)]
        ECR[endian_converter]
    end
    subgraph WRITEBACK [Write back]
        MUXM{{MUX: MemtoReg}}
        MUXW{{MUX: Jal or Jalr}}
    end
    subgraph NEXTPC [Next PC]
        ADD4[Adder: PC + 4]
        ADDI[Adder: PC + imm]
        JALR[Operator_for_Jalr]
        C2M[Control_to_MUX]
        MUXB{{MUX: branch or jal}}
        MUXP{{MUX: Jalr}}
    end

    PC -- mem_addr_I --> IROM
    IROM -- mem_rdata_I --> ECI
    ECI -- opcode --> CTRL
    ECI -- rs1, rs2, rd --> RF
    ECI --> IMM
    ECI -- opcode, funct3, funct7 --> ALUC

    RF -- Read data 1 --> ALU
    RF -- Read data 2 --> MUXA
    IMM --> MUXA
    MUXA --> ALU
    ALUC -- 4-bit operation --> ALU

    ALU -- mem_addr_D --> DMEM
    RF -- Read data 2 --> ECW
    ECW -- mem_wdata_D --> DMEM
    CTRL -- mem_wen_D --> DMEM
    DMEM -- mem_rdata_D --> ECR

    ECR --> MUXM
    ALU --> MUXM
    MUXM --> MUXW
    ADD4 --> MUXW
    MUXW -- Write data --> RF

    PC --> ADD4
    PC --> ADDI
    IMM --> ADDI
    RF -- Read data 1 --> JALR
    IMM --> JALR
    ALU -- Zero --> C2M
    CTRL -- Branch, Jal --> C2M
    C2M --> MUXB
    ADD4 --> MUXB
    ADDI --> MUXB
    MUXB --> MUXP
    JALR --> MUXP
    MUXP -- next PC --> PC
```

Boxes are modules in `RISC-V/submodules/`, hexagons are multiplexers, and cylinders are the memories outside the core.

### Modules

| Module | File | Function |
|---|---|---|
| `core` | `RISC-V/core.v` | Top level of the processor, connects all submodules |
| `PC` | `submodules/PC.v` | Program counter register with synchronous active-low reset |
| `Register_File` | `submodules/Register_File.v` | 32 registers of 32 bits, with `x0` fixed at zero |
| `Control` | `submodules/Control.v` | Decodes the opcode into datapath control signals |
| `ALU_Control` | `submodules/ALU_Control.v` | Derives the 4-bit ALU operation from the opcode, `funct3`, and `funct7` |
| `ALU` | `submodules/ALU.v` | AND, OR, add, subtract, signed set-less-than, and the zero flag |
| `Imm_Gen` | `submodules/Imm_Gen.v` | Sign-extended immediates for I, S, B, and J formats |
| `Control_to_MUX` | `submodules/Control_to_MUX.v` | Selects the branch or jump target when `beq` is taken or on `jal` |
| `Operator_for_Jalr` | `submodules/Operator_for_Jalr.v` | Computes the `jalr` target and clears its lowest bit |
| `Adder` | `submodules/Adder.v` | 32-bit adder for `PC + 4` and `PC + imm` |
| `MUX` | `submodules/MUX.v` | 32-bit 2-to-1 multiplexer |
| `endian_converter` | `submodules/endian_converter.v` | Reverses byte order between the memories and the core |

### Interface

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | Clock |
| `rst_n` | input | 1 | Synchronous active-low reset |
| `mem_addr_I` | output | 32 | Instruction address |
| `mem_rdata_I` | input | 32 | Instruction from the ROM |
| `mem_wen_D` | output | 1 | Data memory write enable (high for `sw`) |
| `mem_addr_D` | output | 32 | Data memory address |
| `mem_wdata_D` | output | 32 | Data written to memory |
| `mem_rdata_D` | input | 32 | Data read from memory |

### Design notes

- **Next PC selection** uses two multiplexers. The first chooses between `PC + 4` and `PC + imm` (for a taken `beq` or `jal`). The second replaces the result with the `jalr` target.
- **Write-back** selects among the ALU result, the data memory output (`lw`), and `PC + 4` (`jal`, `jalr`).
- **Byte order**: the provided memories store words in the opposite byte order from the core, so instructions and data pass through `endian_converter` on the way in and out.
- **ALU control** is written as Boolean equations on the instruction bits, with no separate `ALUOp` signal from the main control unit.

## Synthesis results

Synthesized with Synopsys Design Compiler (U-2022.12). The design met timing and passed gate-level simulation at the clock period below.

| Metric | Value |
|---|---|
| Clock period | 3.0 ns |
| Total cell area | 87,932.11 µm² |
| Combinational area | 58,336.24 µm² |
| Non-combinational area | 29,595.87 µm² |
| Buffer and inverter area | 7,042.51 µm² |
| Cells | 9,193 |
| Combinational cells | 6,093 |
| Sequential cells | 3,091 |
| Nets | 9,510 |

The synthesized netlist, SDF, and DDC files are not included, because they are derived from a licensed standard-cell library.

## Repository layout

| Path | Contents |
|---|---|
| `RISC-V/core.v` | Processor top level |
| `RISC-V/submodules/` | Datapath and control modules |
| `report_no_id.pdf` | Area report and inferred-register summary from synthesis |
| `DSD_HW2.pdf` | Assignment specification |

## Acknowledgements

The testbench, memory models, and synthesis scripts were provided by the course staff and are not included here. The RTL in `RISC-V/` is my own work.
