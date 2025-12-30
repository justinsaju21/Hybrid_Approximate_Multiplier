# High-Accuracy Approximate Multiplier (HAM)

A Verilog implementation of a High-Accuracy Approximate Multiplier using the **H6L9 Mixed Piecewise Linear (PWL)** approximation method. This project targets FPGA deployment (specifically utilizing Xilinx ISE/Vivado workflows) and allows for efficient, low-power multiplication with high accuracy for error-tolerant applications.

## 📌 Project Overview

This repository contains the Verilog HDL source code for a 16-bit signed approximate multiplier. The design decomposes the multiplication into:
1.  **Magnitude Extraction**: Separating sign and magnitude.
2.  **Exponent/Mantissa Conversion**: Converting fixed-point integers into a custom floating-point-like format.
3.  **Approximate Mantissa Multiplication**: Using the H6L9 Mixed PWL technique to estimate the product of mantissas.
4.  **Reconstruction**: Combining exponents and approximate mantissa product and restoring the sign.

The core innovation lies in the `mixed_pwl_h6l9.v` module, which reduces hardware complexity compared to exact multipliers while maintaining a high degree of precision.

## 📂 Directory Structure

```text
HAM/
├── ham_multiplier.v               # Top-level module
├── mixed_pwl_h6l9.v               # PWL approximation logic (Core Algo)
├── exponent_mantissa_converter.v  # Input pre-processing
├── magnitude_extraction.v         # Sign/Magnitude separation
├── magnitude_to_signed.v          # Output post-processing
├── final_output_stage.v           # Final shifts and zero-handling
├── n_bit_adder.v                  # Parameterized adder
├── n_bit_subtractor.v             # Parameterized subtractor
├── n_bit_mux_2to1.v               # Parameterized MUX
├── testbench.v                    # Simulation testbench
└── ... (Helper modules like full_adder, half_adder)
```

## 🚀 Key Features

*   **Signed 16-bit Input**: Supports standard 2's complement integers.
*   **H6L9 PWL Approximation**: Uses a hybrid approach with 6 high bits and 9 low bits for the piecewise linear approximation regions, optimizing the trade-off between area and error.
*   **Modular Design**: Heavily parameterized helper modules (adders, muxes) for easy resizing or reuse.
*   **Simulation Ready**: Includes a `testbench.v` that verifies corner cases, positive/negative multiplication, and specific algorithmic test vectors.

## 🛠️ Prerequisites

To simulate or synthesize this project, you will need:
*   **Simulation**: ModelSim, Questasim, or Vivado Simulator (xsim).
*   **Synthesis**: Xilinx ISE (for older Spartan/Virtex families) or Xilinx Vivado (for Artix/Kintex/Virtex-7+).
*   **Git**: For version control.

## 💻 How to Run Simulation

1.  **Open your simulator** (e.g., ModelSim).
2.  **Create a new project** and add all `.v` files from this directory.
3.  **Compile** all files. Ensure `ham_multiplier.v` is set as the top module for synthesis/elaboration check, but `testbench.v` is the top module for simulation.
4.  **Run Simulation**:
    *   Load `testbench`.
    *   Run for ~100ns (or `run -all`).
    *   View the `waveform.vcd` or use the simulator's waveform viewer to inspect `A_tb`, `B_tb`, and `Product_tb`.

### Expected Output (Console)
```text
Test 1 (10 x 20): Expected 200, Approx [Value]
Test 2 (neg 5 x 8): Expected -40, Approx [Value]
...
Test 7 (1290 x neg 270): Expected -348300, Approx [Value]
```

## ⚙️ Synthesis

This project uses standard Verilog-2001 syntax and is synthesizable on most standard FPGA toolchains.
*   **Top Module**: `ham_multiplier`
*   **Clock**: Combinational design (no clock required for the core multiplier logic, though pipelining registers can be added for higher frequency).

## 📄 License

[MIT License](LICENSE) (or specify your license preference)
