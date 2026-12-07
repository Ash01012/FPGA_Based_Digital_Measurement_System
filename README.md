# FPGA-Based Smart Digital Measurement and Signal Analysis System

An FPGA-based digital measurement and signal analysis system implemented using Verilog HDL on the **Basys 3 (Artix-7) FPGA board**.

The system captures analog signals through the onboard XADC interface, stores samples in a 256-sample buffer, computes signal parameters using dedicated RTL processing modules, and transmits measurement results to a computer through UART.

## Hardware and Tools

- FPGA Board: Digilent Basys 3
- FPGA Device: Xilinx Artix-7 XC7A35T
- HDL: Verilog
- Development Environment: Xilinx Vivado 2024.2
- ADC Interface: Xilinx XADC Wizard (VAUX6)
- Communication: UART (9600 baud)
- PC Terminal: PuTTY

## Architecture

Function Generator → XADC → ADC Controller → 256-Sample Buffer → Measurement Processing → UART Transmitter → PC Terminal

## Key Features

- Analog signal acquisition using the FPGA's XADC.
- Auxiliary analog input through VAUX6.
- 256-sample data buffering.
- Maximum, minimum and peak-to-peak voltage calculation.
- Mean voltage calculation.
- AC RMS calculation.
- Signal period estimation using threshold-crossing detection.
- UART-based transmission of measurement results to a PC.

## RTL Modules

| Module | Function |
|---|---|
| `adc_controller` | Controls XADC data acquisition through the DRP interface |
| `bufferBRAM_256_module` | Stores 256 samples |
| `SAMPLE_PROCESSOR` | Calculates signal MEAN,Maximum,Minimum,peaktopeak|
| `SAMPLE_PROCESSOR_1` | Calculates other statistics signal using MEAN,i.e AC frequency and RMS value|
| `measurement_engine_Controller` | Coordinates measurement processing |
| `measurement_uart_reporter` | Formats measurement results for UART |
| `uart_tx` | Serial data transmission |
| `top_module` | Integrates the complete system |

## Measurement Parameters

- Maximum voltage
- Minimum voltage
- Peak-to-peak voltage
- Mean voltage
- AC RMS voltage
- Estimated signal period

## Hardware Demonstration

The design was tested using a function generator connected to the Basys 3 XADC auxiliary input.

Measurement results were transmitted to a PC through UART and displayed using PuTTY. Sine, square and triangular waveforms were tested.

## Simulation and Verification

The individual RTL modules and measurement flow were tested using Verilog testbenches , given in the folder as RTL_Module_Files,Testbench_Files . Hardware demonstration results are provided in the Output_Files section of the folder.

## Project Configuration and Supporting Files

### XDC Constraints File

The `Basys3_Master.xdc` file contains the FPGA pin assignments and hardware constraints required for the project.

It defines the physical pin mapping for the 100 MHz system clock, reset input, XADC auxiliary analog input (VAUX6) and UART transmission interface on the Basys 3 board.

This file ensures that the RTL design interfaces correctly with the physical FPGA board.

### Input Files

The `Input_File/` directory contains supporting images and hardware setup references used during project development.

It includes a photograph of the function generator used to provide analog input signals for hardware testing, with configurable waveform, frequency, amplitude and DC offset.

These images document the experimental setup used to validate the FPGA-based measurement system.
### BRAM Inference Verification

The Vivado synthesis utilization report is included as evidence of successful Block RAM inference during synthesis.

The report confirms the inference of **0.5 Block RAM Tile (RAMB36 equivalent)**, corresponding to the memory implementation used for sample buffering.

The synthesis report screenshot is available in:
https://github.com/Ash01012/FPGA_Based_Digital_Measurement_System/blob/main/FPGA_Based_Digital_Measurement_System/BRAM_INFERENCE_proof.png

This provides evidence that the sample buffer was inferred as FPGA block memory rather than being implemented entirely using flip-flops.

### Period Estimation and Sampling Rate

The XADC operates at an actual sampling rate of approximately 961.54 kSPS.

The signal period is estimated by counting the number of samples between successive rising crossings of the calculated mean value.

During hardware testing, a sinusoidal input signal with a **function generator frequency of 60 kHz** was applied to the FPGA.

The measurement engine reported a period of 16 samples.

The estimated frequency is calculated as:

$$
f = \frac{F_s}{N}
$$

Where:
- $F_s$ = Actual sampling frequency (961540 samples/second)
- $N$ = Number of samples per signal period

Substituting the measured values:

$$
f = \frac{961540}{16}
$$

$$
f \approx 60.1 \text{ kHz}
$$

**Comparison:**

- Applied input frequency (Function Generator): 60 kHz
- FPGA-estimated frequency: Approximately 60.1 kHz
- Estimated period: 16 samples

The estimated frequency closely matches the applied input frequency, demonstrating the period estimation capability of the FPGA-based measurement system.

## Limitations and Operating Constraints

The current implementation has the following limitations:

1. **Unipolar Input Range:** The XADC input is configured for unipolar operation, accepting positive input voltages only. Therefore, AC signals such as sine, square and triangular waves require an appropriate DC offset to ensure that the entire waveform remains within the permitted input range.

2. **Maximum Input Voltage:** The analog input voltage must remain within the 0–1 V range. Input signals exceeding this range are not supported by the current hardware configuration.

3. **Finite Sampling Buffer:** The system captures 256 samples per measurement cycle. 

## Future Improvements

- Improved frequency estimation.
- Digital filtering and noise analysis.
- Larger sample buffer.
- Continuous measurement mode.
- Enhanced measurement accuracy and calibration.

## References

- AMD, [7 Series FPGAs and Zynq-7000 SoC XADC User Guide (UG480)](https://docs.amd.com/r/en-US/ug480_7Series_XADC/7-Series-FPGAs-and-Zynq-7000-SoC-XADC-Dual-12-Bit-1-MSPS-Analog-to-Digital-Converter-User-Guide-UG480).
- Digilent, [Basys 3 FPGA Board Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/basys-3/basys3_rm.pdf).
- AMD, [Vivado Design Suite User Guide: Synthesis (UG901)](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/Running-Synthesis).


