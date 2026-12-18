# FPGA-Based QPSK Baseband Transmitter

A custom RTL implementation of a QPSK baseband transmitter, developed in
Verilog and implemented on a Digilent Arty Z7-20 FPGA.

## Overview

This project implements an FPGA-based QPSK (Quadrature Phase Shift
Keying) baseband transmitter. It accepts serial data from a PC over
UART, maps incoming bits into QPSK phase states, and uses a numerically
controlled oscillator (NCO) architecture to generate the corresponding
phase-modulated output waveform.

The design uses a custom RTL-based phase accumulator together with
AMD/Xilinx CORDIC IP. Rather than relying on a pre-built QPSK modulator,
the project implements the data-to-phase control path in RTL and
integrates the individual modules into a complete FPGA design.

The following figure shows the mathematical characteristics of QPSK
modulation. It lists the bit patterns and the corresponding phase shift,
waveform pattern, and the fixed-point binary representation (Q3.21). 
Additionally, the equation of the modulated signal and the constellation
diagram are pictured. 
<img width="1200" height="1200" alt="1" src="https://github.com/user-attachments/assets/097fefa2-6e31-42b4-8b8f-6518d7097e76" />

The project was developed with AMD Vivado Design Suite 2024.2 and
implemented on a Digilent Arty Z7-20 development board featuring a
Zynq-7000 SoC. The design uses the programmable logic (PL); it does not
require the Zynq processing system or Vitis.

### Project highlights

-   Custom synthesizable RTL for the QPSK symbol mapper and phase
    accumulator
-   UART-based data input from a PC
-   NCO signal generation using a phase accumulator and CORDIC IP
-   Vivado block-design integration, synthesis, implementation, and
    bitstream generation
-   On-chip verification and debugging with the Integrated Logic
    Analyzer (ILA)
-   Hardware testing on a Digilent Arty Z7-20 FPGA

<img width="1860" height="1399" alt="IMG20261216201351 1" src="https://github.com/user-attachments/assets/5639e7b1-b87a-49b5-aeff-563d0abac505" />


## Architecture

The transmitter is organized into several functional blocks:

-   **UART interface** --- Receives serial data sent from a PC terminal
    and presents the received byte to the transmitter logic.
-   **QPSK symbol mapper** --- Processes the input data as 2-bit symbol
    pairs and selects the corresponding phase state for each symbol.
-   **Phase accumulator / NCO** --- Generates the carrier phase. The
    phase accumulator supports carrier-frequency control and accepts
    phase updates from the symbol mapper.
-   **CORDIC IP** --- Converts the phase information into the
    corresponding waveform output. The CORDIC is configured for cosine
    generation in scaled-radians mode.
-   **Clocking and debug logic** --- A Clocking Wizard provides the
    design clock, a VIO core allows the carrier-frequency control word
    to be adjusted while the FPGA is running, and an ILA captures
    internal signals for verification.

### Signal flow

PC terminal → UART receiver → QPSK symbol mapper → phase accumulator /
NCO → CORDIC → baseband output

<img width="1200" height="1200" alt="1" src="https://github.com/user-attachments/assets/d4028f55-08f3-4323-9364-094e283e8fd3" />

### NCO and phase representation

The NCO is a central part of the design. The phase accumulator advances
the carrier phase according to a frequency control word (FCW). The FCW
is calculated within the phase-accumulator module based on the selected
carrier frequency. The carrier frequency can be adjusted at run time
through the Vivado Virtual Input/Output (VIO) core by entering the
appropriate control value in hexadecimal or binary.

The symbol mapper also supplies phase-update data to the phase
accumulator. When the mapper asserts `phase_vld`, the accumulator uses
the supplied phase value to update the phase state. This allows the
transmitted carrier phase to change according to the incoming 2-bit
symbols.

The CORDIC IP receives the phase information and generates the
corresponding cosine waveform. It is configured to use
**scaled-radians** phase format, in which the signed input range maps to
the phase interval from -π to +π. `-1`represents (-π), `0` represents `0`, 
and `+1` represents `+π`. This representation is used by the design's phase 
and frequency calculations.

### Design parameters

  Parameter                                                  Configuration
  --------------------------------------- --------------------------------
  FPGA board                                           Digilent Arty Z7-20
  System clock                                                      50 MHz
  Nyquist frequency at the system clock                             25 MHz
  UART baud rate                                                    115200
  Target QPSK bit rate                                              1 Mbps
  Development environment                   AMD Vivado Design Suite 2024.2

The 25 MHz Nyquist limit is the theoretical upper frequency limit for a
50 MHz sampled system. The practical usable carrier-frequency range also
depends on the implementation and the characteristics of the output
path.

**Rate note:** The UART baud rate and the configured QPSK bit rate
describe different parts of the system. The UART link is the PC-to-FPGA
input interface; its throughput limits how quickly new user data can be
supplied. The 1 Mbps figure is the transmitter's target/configured QPSK
bit rate, not the UART baud rate.

------------------------------------------------------------------------

# Building and Running the Design

## Requirements

### Software

-   AMD Vivado Design Suite 2024.2 (or a compatible version)
-   Tera Term or another serial-terminal application

### Hardware

The reference implementation uses:

-   Digilent Arty Z7-20 FPGA development board with Zynq-7000 SoC
-   Digilent USB-to-UART Pmod adapter
-   USB connection to the development computer

The design may be ported to another FPGA development board. A port will
likely require changes to:

-   Input clock frequency and Clocking Wizard configuration
-   Xilinx Design Constraints (`.xdc`) file
-   UART RX/TX pin assignments
-   Reset/button pin assignments

### UART hardware connection

The Arty Z7's onboard USB-UART interface is connected to the Zynq
processing system. This project uses the programmable logic and does not
use the processing system or Vitis. Therefore, a separate USB-to-UART
Pmod adapter is used to connect the PC's serial terminal to the UART
implemented in the FPGA fabric.

The onboard USB connection is still used to power the board and program
the FPGA.


------------------------------------------------------------------------

## FPGA Implementation

### Step 1 --- Create the Vivado Project

1.  Create a new Vivado project and select the target FPGA device for
    the Digilent Arty Z7-20.
2.  Add the RTL files from the `sources` directory as design sources.
3.  Add the UART source files from the `UART module (3rd Party)` directory.
    The UART implementation is written in VHDL; Vivado supports
    mixed-language designs containing both Verilog and VHDL.
4.  Do **not** add `design_1_wrapper.v` at this stage. Vivado generates
    this wrapper later from the block design. It is included for reference.

After adding the source files, the Design Sources hierarchy should
contain the project RTL and UART source files.

<img width="646" height="305" alt="Screenshot 2026-12-16 212512" src="https://github.com/user-attachments/assets/58a68cf3-2abf-4f87-b600-b238c8f89d14" />


*Note: In an earlier version of the project, `Debouncer.vhd` was named
`Top.vhd`. If an old screenshot still shows `Top.vhd`, it refers to the
debouncer module.*

### Step 2 --- Create the Block Design

1.  Create a new Vivado Block Design.
2.  Add the required RTL modules and IP cores.
3.  Connect the modules according to the project architecture.

<img width="1690" height="372" alt="Screenshot 2026-12-16 191525" src="https://github.com/user-attachments/assets/9189ff04-b0df-4a9f-acf4-e4b957c1e32f" />

Add and configure a Clocking Wizard connected to the board's clock
source. Configure the external interfaces and board connections as
follows:

-   Connect `button` from `Debouncer.vhd` to the physical reset button.
-   Connect `UART_RXD` from the UART module to the physical UART RX
    input.
-   Connect `UART_TXD` from the UART module to the physical UART TX
    output.

*Note: The UART module is in loop back mode where the data that the UART 
module receives is sent back to the host computer. This is done just as a 
precaution to make sure that the UART is properly receiving data. The loop
back can be optionally omitted. It does not affect the performance of the 
QPSK transmitter.*

The **Integrated Logic Analyzer (ILA)** is used to observe the generated
waveform and debug the design while it is running on the FPGA. In the
current design, the ILA probes include:

-   The 8-bit word received by the UART module
-   The 2-bit symbol pair selected by the mapper
-   The phase value generated by the mapper
-   The mapper's `phase_vld` signal (used for triggering the ILA)
-   The phase data from the phase accumulator
-   The generated waveform signal (coming from xslixe_1)

*Note: The xlsice_0 outputs the sine generated from the CORDIC IP. It can
be omitted since xlsice_1 outputs the cosine, which is the true modulated
QPSK output.*

The **Virtual Input/Output (VIO)** core provides run-time control of the
carrier-frequency setting.

### Step 3 --- Generate the HDL Wrapper and Implement

1.  Generate the HDL wrapper for the block design.
2.  Add the appropriate Xilinx Design Constraints (`.xdc`) file.
3.  Use the supplied constraints file for the reference Arty Z7-20
    configuration. If using a different board or pin configuration,
    update the constraints accordingly.
4.  Run synthesis and implementation.
5.  Generate the bitstream and program the FPGA.

Review the synthesis and implementation reports for errors and timing
warnings before programming the device.

### Step 4 --- Configure the UART

1.  Connect the USB-to-UART adapter to the FPGA's UART RX and TX pins,
    as defined in the constraints file.
2.  Open Tera Term (or another serial-terminal application) and connect
    to the COM port assigned to the USB-to-UART adapter.
3.  Set the baud rate to **115200**.
4.  Use the remaining serial settings expected by the UART module.
5.  Send keyboard input through the terminal. The FPGA receives the
    serial data through the UART interface and passes the received data
    to the QPSK transmitter logic.

### Step 5 --- Observe the Design in Operation

Use the ILA in Vivado Hardware Manager to observe the internal signals
while the FPGA is running.

For a useful verification capture, trigger on the UART receive-valid
event or the mapper's `phase_vld` signal. Inspect the received byte, the
sequence of 2-bit symbol pairs, the corresponding phase updates, and the
resulting waveform.

<img width="1653" height="547" alt="Screenshot 2026-12-16 194913" src="https://github.com/user-attachments/assets/f3839c20-9381-43ef-bcfb-cae3e86cf2d0" />

<img width="2046" height="1060" alt="Screenshot 2026-12-17 220215" src="https://github.com/user-attachments/assets/18c18b98-196f-406d-aefd-9552e37eb332" />


------------------------------------------------------------------------

# Repository Contents

The source files are organized into the following main locations:

-   `sources/` --- Project RTL source files.
-   `UART module (3rd Party)/` --- External source files used by the
    project.
-   `*.xdc` --- Pin and timing constraints for the reference board.
-   `THIRD_PARTY_NOTICES.md` --- Third-party source attributions and
    licensing information.
-   `LICENSE` --- License for the original work in this repository.

------------------------------------------------------------------------

# Third-Party Sources and Attribution

This project incorporates and adapts code, documentation examples,
educational material, and AI-generated code from external sources.

Third-party material is not covered by the license for the author's
original work unless its respective license permits it.

See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for complete
attribution, source links, modification information, and applicable
licensing information.

Major external sources include:

-   Jakub Cabal's FPGA UART implementation
-   HDL code generated with assistance from OpenAI ChatGPT

------------------------------------------------------------------------

# License

Original work in this repository is licensed under the **MIT License**.
See [`LICENSE`](LICENSE) for the full license text.

Third-party source code and other external material remain subject to
their respective licenses and terms. See
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for details.
