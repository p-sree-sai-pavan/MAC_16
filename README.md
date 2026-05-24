# MAC-16: Custom 16-Bit AI-Accelerated RISC Processor

![Verilog HDL](https://img.shields.io/badge/Language-Verilog_HDL-3F51B5.svg?style=for-the-badge&logo=cpu)
![Vivado](https://img.shields.io/badge/Tools-Xilinx_Vivado-FF6F00.svg?style=for-the-badge&logo=xilinx)
![FPGA Target](https://img.shields.io/badge/Platform-FPGA_RTL-8A2BE2.svg?style=for-the-badge)
![Speedup Metric](https://img.shields.io/badge/Performance-6.4x_Acceleration-success.svg?style=for-the-badge&logo=speedtest)

MAC-16 is a custom, single-cycle **16-bit RISC processor** designed from scratch and optimized specifically to accelerate neural network compute kernels (such as dot products, matrix multiplications, and ReLU activations). 

By integrating specialized **co-processors (MAC & SIMD MAC2)** and a hardware-level **Zero-Overhead Hardware Loop (REP)** engine, this design achieves up to **6.4x speedup** compared to standard RISC architectures.

---

## 🚀 Key Performance Breakthroughs

For a standard **18-element dot product** workload (a core operation in Dense and Convolutional layers):

* **Baseline Software (MUL + ADD + Jumps)**: `51 cycles` (510 ns @ 100MHz)
* **Hardware Co-Processor (MAC + REP)**: `17 cycles` (170 ns @ 100MHz) — **3.0x Speedup**
* **Dual-Lane SIMD Accelerator (MAC2 + REP)**: `8 cycles` (80 ns @ 100MHz) — **6.4x Speedup**

### 📊 Performance Metric Visualization
![Performance Benchmark Chart](assets/performance_chart.png)

---

## 🛠️ Processor Architecture

The processor merges a standard RISC register file and ALU with dedicated DSP-like hardware engines that operate in parallel.

![MAC-16 Processor Architecture Diagram](assets/architecture.png)

### Core Co-Processor Units
1. **Multiply-Accumulate (MAC)**: Performs $R9 \leftarrow R9 + (Rs1 \times Rs2)$ in a single clock cycle using `R9` as a dedicated hardware accumulator.
2. **SIMD MAC2**: Operates on two 8-bit pairs packed inside the 16-bit registers simultaneously. In a single cycle, it computes:
   $$R9 \leftarrow R9 + (Rs1[15:8] \times Rs2[15:8]) + (Rs1[7:0] \times Rs2[7:0])$$
3. **ReLU Activation**: A combinational logic block that executes the rectified linear unit activation $y = \max(0, x)$ in zero clock cycles by multiplexing output based on the input sign-bit (MSB).
4. **Zero-Overhead Hardware Loop (REP)**: Freezes the Program Counter (PC) during loop execution, eliminating the branch penalty. The repeated math instruction executes back-to-back at exactly **1 instruction per cycle**.

---

## 💻 Instruction Set Architecture (ISA)

MAC-16 instructions are 16 bits wide, categorized into memory, control, ALU, and AI acceleration instructions.

| Instruction Format | `[15:12]` Opcode | `[11:8]` Destination Register (`Rd`) | `[7:4]` Source 1 (`Rs1`) / Imm | `[3:0]` Source 2 (`Rs2`) / Imm |
| :--- | :---: | :---: | :---: | :---: |

### Opcode Map

| Opcode | Mnemonic | Format | Description |
| :--- | :--- | :--- | :--- |
| `4'h0` | **MOV** | `MOV Rd, Rs1` | Copy contents of `Rs1` to `Rd` |
| `4'h1` | **LDI** | `LDI Rd, imm` | Load 8-bit immediate value into `Rd` |
| `4'h2` | **ADD** | `ADD Rd, Rs1, Rs2` | `Rd = Rs1 + Rs2` |
| `4'h3` | **SUB** | `SUB Rd, Rs1, Rs2` | `Rd = Rs1 - Rs2` |
| `4'h4` | **MUL** | `MUL Rd, Rs1, Rs2` | `Rd = Rs1 * Rs2` (Baseline multiplication) |
| `4'h5` | **MAC** | `MAC Rd, Rs1, Rs2` | Multiply-Accumulate: `R9 = R9 + (Rs1 * Rs2)` |
| `4'h6` | **MAC2** | `MAC2 Rd, Rs1, Rs2` | SIMD Multiply-Accumulate on packed 8-bit halves |
| `4'h7` | **RELU** | `RELU Rd, Rs1` | ReLU activation: `Rd = max(0, Rs1)` |
| `4'h8` | **LOOP** | `LOOP R10, offset` | If `offset == 0`, enters **Zero-Cycle REP** mode for `R10` iterations |
| `4'h9` | **JMP** | `JMP imm` | Unconditional jump |
| `4'hA` | **JZ** | `JZ imm` | Jump to immediate address if Zero flag is set |
| `4'hB` | **JN** | `JN imm` | Jump to immediate address if Negative flag is set |
| `4'hC` | **CALL** | `CALL imm` | Push `PC + 1` to Stack and branch to subroutine |
| `4'hD` | **RET** | `RET` | Pop PC from stack and return from subroutine |
| `4'hE` | **LD** | `LD Rd, Rs1` | Load word from Data Memory: `Rd = Mem[Rs1]` |
| `4'hF` | **ST** | `ST Rs1, Rs2` | Store word to Data Memory: `Mem[Rs1] = Rs2` |

---

## 📂 Project Structure

```directory
MAC_16/
├── MAC_16.xpr                  # Xilinx Vivado Project File
├── README.md                   # Project Overview (This file)
├── PROJECT_DOCUMENTATION.md    # Detailed Module-by-Module Technical Summary
├── assets/                     # Architectural Diagrams & Charts
│   ├── architecture.png
│   └── performance_chart.png
└── MAC_16.srcs/
    ├── sources_1/new/          # Verilog RTL Code
    │   ├── mac16_top.v         # Top-level Design
    │   ├── alu.v               # Arithmetic Logic Unit
    │   ├── control_unit.v      # Decoder & Control Logic
    │   ├── program_counter.v   # Program Counter & REP Logic
    │   ├── register_file.v     # Register file (R0-R15)
    │   ├── mac_unit.v          # MAC & SIMD Co-processor
    │   ├── relu_unit.v         # Zero-latency ReLU unit
    │   ├── data_memory.v       # 256x16 SRAM Data Memory
    │   └── instruction_memory.v# 256x16 ROM Instruction Memory
    └── sim_1/new/
        └── mac16_tb.v          # Cycle-Accurate Verification Testbench
```

---

## 🧪 Simulation & Verification in Vivado

### 1. Load the Program
In Vivado, program instructions and weights are loaded via hex files. Write your machine instructions in hex format to:
* **Instructions**: `MAC_16.sim/sim_1/behav/xsim/program.hex`
* **Data/Weights**: `MAC_16.sim/sim_1/behav/xsim/data.hex`

### 2. Example: 18-element Dot Product (SIMD + REP)
Copy this hex code to `program.hex` to run the optimized dot product using SIMD and the Zero-Cycle loop:
```text
13FF   ; LDI R3, 8'hFF
1402   ; LDI R4, 8'h02
2334   ; ADD R3, R3, R4     -> R3 = 16'h0101
1502   ; LDI R5, 8'h02
4135   ; MUL R1, R3, R5     -> R1 = 16'h0202 (Packed [2, 2])
1603   ; LDI R6, 8'h03
4236   ; MUL R2, R3, R6     -> R2 = 16'h0303 (Packed [3, 3])
1900   ; LDI R9, 8'h00     -> Clear R9 accumulator
1A09   ; LDI R10, 8'h09    -> Set loop count to 9 (18 elements / 2 per SIMD instruction)
8A00   ; LOOP R10, #0      -> Freeze PC on next instruction (REP)
6912   ; MAC2 R9, R1, R2   -> Executes 9 times back-to-back in 9 cycles
```

### 3. Run Simulation
1. Open the project in Xilinx Vivado.
2. Click **Run Simulation** -> **Run Behavioral Simulation**.
3. In the Vivado Tcl Console, enter:
   ```tcl
   relaunch_sim
   run 2000ns
   ```
4. Check the console output. The testbench (`mac16_tb.v`) will display the clock period, start cycle, end cycle, and execution time:
   ```text
   =========================================
           MAC-16 BENCHMARK RESULTS        
   =========================================
   Clock period     : 10 ns
   Start cycle      : 11
   End cycle        : 19
   Total cycles     : 8
   Total time       : 80 ns
   Result (R9)      : 108
   =========================================
   ```

---

## 📌 Resume / CV Bullet Points

Here is how you can present this project on your resume/CV to demonstrate hardware engineering expertise:

* **Designed and verified a custom 16-bit AI-Accelerated RISC Processor** in Verilog HDL, targeting FPGA architectures for neural network edge inference workloads.
* **Developed dual-lane SIMD MAC2 execution unit** performing dual parallel 8-bit operations per clock cycle, doubling throughput for matrix-matrix and matrix-vector operations.
* **Implemented custom Zero-Overhead Hardware Loop (REP)** logic in the Program Counter, reducing control flow branch overhead to zero and achieving a **6.4x overall execution speedup** (reduced dot-product computation from 51 to 8 cycles).
* **Validated processor logic using Vivado Behavioral Simulator** with cycle-accurate testbenches, verifying register file data-integrity, accumulator writebacks, and zero-latency combinational ReLU execution.
