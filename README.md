# Low-Power ALU Design using Verilog

## Overview
This repository contains the RTL design and verification environment for an 8-bit parameterized Arithmetic Logic Unit (ALU) implemented in Verilog. The core engineering focus of this project is the implementation of Operand Isolation, a structural low-power digital design technique utilized to minimize dynamic power dissipation by reducing unnecessary switching activity factor.

## Key Features
* Parameterized 8-bit architecture (easily scalable to 16, 32, or 64 bits).
* 11 fundamental arithmetic, logical, and shift operations.
* Standard processor flag generation (Zero, Carry, Overflow, Negative).
* Hardware-level dynamic power optimization via operand isolation.
* Fully automated, self-checking testbench environment.

## Low-Power Concept: Operand Isolation
Dynamic power in CMOS logic is primarily dictated by the equation P = a * C * V^2 * f, where 'a' represents the switching activity. In standard ALUs, inputs continuously propagate through combinational logic networks, causing gate toggling and power drain even when the ALU output is not actively required by the system. 

This design mitigates this by routing the A and B inputs through multiplexing logic tied to an Enable signal. When the ALU is in sleep mode (Enable = 0), the internal operands are isolated and driven to a static 0. This acts as a hardware firewall, freezing the internal combinational states and dropping the internal switching activity strictly to zero, irrespective of external bus traffic.

## Supported Operations

| Opcode | Operation | Expression | Flags Updated |
| :--- | :--- | :--- | :--- |
| 0000 | ADD | A + B | Z, C, V, N |
| 0001 | SUB | A - B | Z, C, V, N |
| 0010 | AND | A & B | Z, N |
| 0011 | OR | A | B | Z, N |
| 0100 | XOR | A ^ B | Z, N |
| 0101 | NOT A | ~A | Z, N |
| 0110 | Shift Left | A << 1 | Z, N |
| 0111 | Shift Right | A >> 1 | Z, N |
| 1000 | Increment A | A + 1 | Z, C, V, N |
| 1001 | Decrement A | A - 1 | Z, C, V, N |
| 1010 | Compare | A == B | Z |

## Directory Structure
```text
Low-Power-ALU-Verilog/
├── hardware_logic/
│   └── alu_low_power.v
├── testbenches/
│   ├── alu_tb.v
│   └── power_proof_tb.v
├── images/
│   ├── power_optimization_proof.png
│   └── source_code_and_simulation.png
├── simulation/            (Generated during compilation)
├── waveforms/             (Generated during simulation)
├── .gitignore
└── README.md

```

## Prerequisites

To compile, run, and view the simulations locally, you must have the following open-source EDA tools installed and added to your system PATH:

* Icarus Verilog (Compiler and Simulator)
* GTKWave (Waveform Viewer)

## Getting Started

1. Clone the repository:

```bash
git clone [https://github.com/m-karthikeya/Low-Power-ALU-Verilog.git](https://github.com/m-karthikeya/Low-Power-ALU-Verilog.git)
cd Low-Power-ALU-Verilog

```

2. Compile the power-proof simulation:

```bash
iverilog -o simulation/power_sim hardware_logic/alu_low_power.v testbenches/power_proof_tb.v

```

3. Run the simulation to generate the VCD waveform file:

```bash
vvp simulation/power_sim

```

4. Launch GTKWave to view the hardware behavior:

```bash
gtkwave waveforms/power_proof.vcd

```

## Visual Showcase

### RTL Architecture & Testbench Execution
The following image demonstrates the active verification environment. The top section shows the core Verilog logic utilizing ternary operators for the operand isolation architecture. The integrated terminal displays the output of the self-checking testbench, proving the mathematical accuracy and functional sleep mode states.

![RTL Verification Environment](images/source_code_and_simulation.png)

### Simulation: Operand Isolation in Sleep Mode
The waveform below provides empirical proof of the low-power structural design. In the first half of the simulation (Enable = 0), high-frequency random data is applied to the main system bus (A and B). However, the internal operand wires (isolated_A and isolated_B) remain statically grounded at 00. This confirms that the logic gates within the ALU core are entirely shielded from the switching activity, effectively eliminating dynamic power waste during idle cycles.

![Waveform Proof: Zero Internal Switching Activity](images/power_optimization_proof.png)

## Future Scope

While architectural operand isolation successfully reduces switching activity at the RTL level, true silicon-level power optimization requires advanced EDA intervention. Future improvements to this project include:
* **Clock Gating:** Implementing automated clock gating for sequential output registers.
* **ASIC Synthesis:** Passing the RTL through a physical synthesis tool (like Synopsys Design Compiler) using a standard cell library to generate precise milliwatt (mW) power reports.
* **Power Gating (UPF/CPF):** Defining power domains to completely shut off $V_{DD}$ to the ALU block during deep sleep states.