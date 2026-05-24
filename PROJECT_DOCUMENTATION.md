# MAC-16: Custom 16-bit AI-Accelerated Processor
## Architectural & File-by-File Documentation

This document provides a simple, high-quality, comprehensive analysis of the **MAC-16** processor architecture. The MAC-16 is a custom single-cycle RISC-like CPU designed specifically to accelerate neural network operations (such as matrix multiplications, dot products, and activation functions) in hardware.

---

## 1. Architectural Overview

The MAC-16 operates on a 16-bit data path with a 16-bit instruction format. It combines a standard RISC ALU with custom, dedicated hardware accelerators:
1. **Multiply-Accumulate (MAC) Unit**: Executes MAC operations in a single clock cycle using a dedicated accumulator register (`R9`).
2. **SIMD MAC (MAC2) Unit**: Processes two independent 8-bit operations simultaneously on 16-bit register inputs, doubling the execution throughput.
3. **ReLU Activation Unit**: A zero-latency combinational block that performs rectified linear activation ($y = \max(0, x)$).
4. **Zero-Overhead Hardware Looping (REP)**: A specialized state machine in the Program Counter (PC) that freezes instruction fetching to repeat a single instruction back-to-back without loop or branch overhead.

---

## 2. File-by-File Analysis

### 1. [mac16_top.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/mac16_top.v) (Top-Level Module)
* **Purpose**: Serves as the system backbone, orchestrating instruction fetch, decode, execute, memory access, and writeback.
* **Key Mechanisms**:
  - **Instruction Partitioning**: Splits the 16-bit instruction into `opcode` [15:12], `rd_addr` [11:8], `rs1_addr` [7:4], and `rs2_addr` [3:0].
  - **Co-Processor Integration**: Connects the ALU, MAC, ReLU, Data Memory, and PC modules.
  - **Specialized Registers**: Hooks up Register `R9` as the accumulator (`acc_current`) and Register `R10` as the loop count register (`loop_reg`).
  - **Subroutine Call Stack**: Implements a hardware stack (16 words deep) and a stack pointer (`sp`) for `CALL` and `RET` execution.
  - **Writeback Multiplexer**: Directs the correct execution result (Memory, MAC, ReLU, ALU, or Immediate) into the destination register `rd_addr` based on CU enable lines.

### 2. [control_unit.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/control_unit.v) (Instruction Decoder)
* **Purpose**: A combinational decoder that translates the 4-bit opcode into execution control lines.
* **Supported Instructions (4-bit Opcode)**:
  - `4'h0` - **MOV**: Move register contents.
  - `4'h1` - **LDI**: Load an 8-bit immediate value into a register.
  - `4'h2` - **ADD**: Standard 16-bit addition.
  - `4'h3` - **SUB**: Standard 16-bit subtraction.
  - `4'h4` - **MUL**: Standard 16-bit multiplication (baseline).
  - `4'h5` - **MAC**: Multiply-Accumulate (`R9 = R9 + Rs1 * Rs2`).
  - `4'h6` - **MAC2**: SIMD MAC (`R9 = R9 + (Rs1_hi * Rs2_hi) + (Rs1_lo * Rs2_lo)`).
  - `4'h7` - **RELU**: Rectified Linear Unit activation (`Rd = max(0, Rs1)`).
  - `4'h8` - **LOOP**: Program loop control or Zero-Cycle Hardware Repeat (REP).
  - `4'h9` - **JMP**: Unconditional program branch.
  - `4'hA` - **JZ**: Branch if Zero flag is active.
  - `4'hB` - **JN**: Branch if Negative flag is active.
  - `4'hC` - **CALL**: Subroutine function call.
  - `4'hD` - **RET**: Return from subroutine.
  - `4'hE` - **LD**: Load word from Data Memory.
  - `4'hF` - **ST**: Store word to Data Memory.

### 3. [program_counter.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/program_counter.v) (Control Flow Engine)
* **Purpose**: Computes the next instruction address (`pc`) on each clock edge.
* **Zero-Overhead Hardware Loop (REP)**:
  - Detects `LOOP R10, #0` (which compiles to offset 0).
  - Instead of jumping, it enters a `in_rep` mode, sets a hardware `rep_counter` to the loop count (`R10`), and increments the PC once to point to the instruction directly after the loop.
  - While `in_rep` is active, it freezes the PC, repeating the target instruction back-to-back.
  - Once the `rep_counter` reaches 1, it deasserts `in_rep` and unfreezes the PC.
  - This eliminates branch instructions and pipeline flushes, enabling a constant execution rate of **1 operation per cycle**.

### 4. [register_file.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/register_file.v) (Storage Array)
* **Purpose**: Implements 16 general-purpose registers (16-bit wide) with dual read ports and a single write port.
* **Key Design Constraints**:
  - Register `R0` is hardwired to constant `0` (reads always return 16'h0000; writes are ignored).
  - Dual-port asynchronous reads enable instantaneous operands fetching for execution.
  - Synchronous write occurs on the rising clock edge when `wr_en` is active.

### 5. [alu.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/alu.v) (Arithmetic Logic Unit)
* **Purpose**: Performs fundamental arithmetic computation.
* **Operations**: Supports 16-bit Addition (`ADD`), Subtraction (`SUB`), and Multiplication (`MUL`).
* **Flags**: Computes Status Flags dynamically:
  - `zero`: Active if the 16-bit ALU output is zero.
  - `negative`: Captures the MSB (sign bit) of the result.
  - `carry`: Detects arithmetic overflow using a 17-bit internal temporary register.

### 6. [mac_unit.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/mac_unit.v) (Neural Engine Accelerator)
* **Purpose**: Dedicated hardware accelerator for dot products.
* **Dual Operation Modes**:
  - **Standard MAC** (`mac_en`): Computes 16-bit multiplication and adds it to the accumulator register `R9`:
    $$R9 \leftarrow R9 + (Rs1 \times Rs2)$$
  - **SIMD MAC2** (`mac2_en`): Treats the 16-bit registers as containing two packed 8-bit operands. It computes two multiplications and adds them to `R9` in one clock cycle:
    $$R9 \leftarrow R9 + (Rs1[15:8] \times Rs2[15:8]) + (Rs1[7:0] \times Rs2[7:0])$$

### 7. [relu_unit.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/relu_unit.v) (Activation Engine)
* **Purpose**: Computes Rectified Linear Unit activation functions.
* **Mechanism**: A combinational module that inspects the MSB (sign bit) of the input `a`.
  - If MSB is `1` (negative value), it outputs `16'h0000`.
  - If MSB is `0` (positive value), it forwards the input `a` unchanged.
  - Consumes zero clock cycles (combinational delay only).

### 8. [data_memory.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/data_memory.v) (SRAM Interface)
* **Purpose**: Provides 256 words of 16-bit storage for weights, biases, and intermediate activations.
* **Mechanism**: Uses combinational reads (`mem_rd`) for fast access and synchronous writes (`mem_wr` on `posedge clk`) to guarantee write stability. Initialized from `data.hex`.

### 9. [instruction_memory.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sources_1/new/instruction_memory.v) (ROM Interface)
* **Purpose**: Holds the compiled machine instructions.
* **Mechanism**: 256-word memory array initialized from `program.hex`. It performs combinational lookups based on the program counter (`pc`).

### 10. [mac16_tb.v](file:///c:/Users/pavan/MAC_16/MAC_16.srcs/sim_1/new/mac16_tb.v) (Testbench)
* **Purpose**: The cycle-accurate test bench used to simulate neural network kernels.
* **Mechanism**: Generates the system clock (10 ns period) and reset signals. It tracks execution time by measuring cycles from the first write of the accumulator register `R9` to the final output ($108$). It prints statistics to the Vivado simulation console.

---

## 3. Optimization Metrics Summary

For an **18-element dot product** workload:

| Architecture State | Loop Implementation | Cycle Count | Execution Time | Speedup Factor |
| :--- | :--- | :---: | :---: | :---: |
| **Baseline CPU** | Software Loop (`MUL` + `ADD` + Branch) | **51 cycles** | 510 ns | 1.0x (Baseline) |
| **MAC Co-Processor** | Zero-Cycle Hardware Loop (`REP`) | **17 cycles** | 170 ns | **3.0x** |
| **SIMD MAC2 Accelerator** | Zero-Cycle Hardware Loop (`REP`) | **8 cycles** | 80 ns | **6.4x** |
