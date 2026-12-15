# Low-Power INT8 Systolic AI Accelerator (SoC Integration & pyUVM Verification)

Synthesizable Verilog RTL, Xilinx Vivado MicroBlaze SoC integration, and Python-based verification (`CocoTB` + `pyUVM`) for a low-power **3×3 INT8 Weight-Stationary Systolic Array AI Accelerator** targeting AMD Xilinx Artix-7 FPGAs.

> **Associated Publication:**  
> Prathihas Gottimukkula and P. R. Mudimela, *"Design, SoC Integration, and Python-Based Verification of a Low-Power INT8 Systolic AI Accelerator,"* Department of Electrical, Electronics and Communication Engineering, GITAM Deemed to be University, Hyderabad Campus, India, 2026.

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
├── processing_element.v          # Single INT8 MAC processing element with dynamic zero-operand gating
├── systolic_array_3x3.v          # 3x3 weight-stationary systolic array compute core
├── INT8_Systolic_AI_AXI_Wrapper.v # AMBA AXI4-Lite slave interface & control/status registers
├── run.py                        # CocoTB / pyUVM testbench & NumPy golden reference comparison
├── CITATION.cff                  # Citation metadata for this repository
├── LICENSE                       # Open-source license
└── README.md                     # Project overview and setup instructions

Running the Python Verification Suite
Prerequisites
Icarus Verilog (iverilog / vvp)

Python 3.9+ with cocotb, pyuvm, and numpy

GTKWave (optional, for viewing .vcd waveforms)

Bash

# 1. Clone the repository
git clone https://github.com/prathihas2003/SYSTOLIC-ARRAY.git
cd SYSTOLIC-ARRAY

# 2. Install Python verification dependencies
pip install cocotb pyuvm numpy

# 3. Run CocoTB + pyUVM co-simulation against the NumPy golden model
python run.py
