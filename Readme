# Low-Power INT8 Systolic AI Accelerator (SoC Integration & pyUVM Verification)

Synthesizable Verilog RTL, Xilinx Vivado MicroBlaze SoC integration, and Python-based verification (`CocoTB` + `pyUVM`) for a low-power **3×3 INT8 Weight-Stationary Systolic Array AI Accelerator** targeting AMD Xilinx Artix-7 FPGAs.

> **Associated Publication:**  
> P. Gottimukkula and P. R. Mudimela, *"Design, SoC Integration, and Python-Based Verification of a Low-Power INT8 Systolic AI Accelerator,"* Department of Electrical, Electronics and Communication Engineering, GITAM Deemed to be University, Hyderabad Campus, India, 2026.

---

## Key Architectural Features

* **Compute Core:** Parameterized 3×3 2D Processing Element (PE) grid implementing a **weight-stationary dataflow** with **INT8** operands and **32-bit internal accumulation**.
* **Dynamic Zero-Operand Gating:** Suppresses multiplier switching activity whenever either activation or weight input is zero, reducing dynamic power on sparse workloads.
* **SoC Integration:** Packaged as a custom Vivado IP (`INT8_Systolic_AI_0`) and integrated with a **MicroBlaze** soft processor via **AMBA AXI4-Lite** and dual-port ping-pong BRAM.
* **Interrupt-Driven Execution:** Uses an **AXI Interrupt Controller** to raise a completion IRQ to MicroBlaze, eliminating continuous CPU register polling.
* **Bit-Accurate Python Verification:** Co-simulated with **Icarus Verilog**, **CocoTB**, and **pyUVM** against a **NumPy** golden reference model.

---

## Post-Implementation Results (AMD Xilinx Artix-7 @ 100 MHz)

| Metric | Reported Value |
| :--- | :--- |
| **Target FPGA** | AMD Xilinx Artix-7 (`xc7a200tsbv484-1`) |
| **Clock Frequency** | 100 MHz (10 ns period) |
| **Core Compute Latency** | 11 clock cycles (90 ns core execution; 115 ns end-to-end) |
| **Effective Output Throughput** | 200 MBps (~1.6 Gbps) |
| **Accelerator Core Power** | 0.250 W (with dynamic zero-gating active) |
| **Slice LUTs** | 2,351 / 63,400 (3.7%) |
| **Slice Registers** | 1,840 / 126,800 (1.4%) |
| **Block RAM (BRAM)** | 2.5 / 135 (1.8%) |
| **DSP48E1 Slices** | 9 / 240 (3.7%) |



## Repository Structure

```text
SYSTOLIC-ARRAY/
├── rtl/                  # Synthesizable Verilog modules (PE, 3x3 array, FSM, AXI4-Lite wrapper)
├── tb/                   # CocoTB & pyUVM testbench, drivers, monitors, and NumPy scoreboard
├── vivado/               # Vivado IP Integrator block design scripts & constraints (.xdc)
├── docs/                 # Architecture diagrams, timing waveforms, and synthesis reports
├── Makefile              # Simulation build & run target for Icarus Verilog + CocoTB
└── README.md
