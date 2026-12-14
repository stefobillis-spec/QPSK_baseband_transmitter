# QPSK Baseband Transmitter in Verilog Implemented on FPGA

## Overview

This project is a synthesizable Verilog implementation of a custom architecture QPSK baseband transmitter. 

The design follows ...
All major components are implemented as synthesizable Verilog, including the symbol mapper, phase accumulator, and the UART module.

The design was developed and tested using AMD Vivado Design Suite (2024.2) and implemented on a Digilent Arty Z7-20 FPGA development board. The design can be adapted to other FPGA platforms, although the clocking, pin assignments, and other board-specific constraints will need to be modified accordingly.

The project includes:

* Synthesizable Verilog implementations of the various modules
* FPGA implementation of the complete system
* UART-based keyboard input



---

## Architecture

The project is organized into individual RTL components that recreate a QPSK baseband transmitter. The details of the QPSK are listed in the following table.

The primary design components are:

* **UART** — Captures inputs from computer
* **NCO** - (Numerically Controlled Oscillator) generates the signal and consists of an RTL-based phase accumulator and a CORDIC IP
* **Symbol Mapper** — Takes the data from the UART and based on each symbol pair outputs the corresponding phase to the NCO
* **CPU** — Decodes and executes Hack instructions

The project also makes use of a block design that incorporates the different modules, a CORDIC IP, the UART module, clocking wizard, a VIO to select desired carrier frequency, 
a debouncer, and an ILA.

The NCO is the core of the system. The phase accumulator outputs the phase data which is fed into the CORDIC IP block. The phase accumulator can output any frequency up to 
the Nyquist of 25Mhz and is user-controlled through the VIO. Input the desired carrier frequency in hex or binary once the design is running on the FPGA. The frequency control 
word (FCW) is calculated inside the phase accumulator. The add_phase takes data from the symbol mapper module and sets the output phase to that value when it receives a phase_vld 
signal. The CORDIC takes the phase data and correspondingly generates the cosine. Important to note, the CORDIC is configured to scaled radians mode, meaning that it expects signed 
fixed-point (-1 to +1) corresponding to the phase, so -1 is -pi, +1 is +pi, 0 is 0, etc. This makes the math easier to work with for the FCW calculation.

The following block diagram illustrates the architecture of the design:



The design uses a 50 MHz system clock, with the maximum carrier frequency being 25MHz. The system is configured to achieve 1Mbps transmission rate.


---

# Building and Running the Design

## Requirements

### Software

* AMD Vivado Design Suite 
* Tera Term or another serial terminal program

### Hardware

The reference implementation was developed using:

* Digilent Arty Z7-20 with the Zynq-7000 SoC
* Digilent USB-to-UART adapter PMOD
* USB connection to the development computer

The design can be ported to another FPGA development board, but the following may need to be modified:

* Clock input frequency
* Clocking Wizard configuration
* XDC constraints
* UART pin assignments
* Reset/button pin assignments

Note: The Arty Z7's onboard USB-UART interface is connected to the Zynq processing system. Because this project does not use the Zynq processing system or Vitis, a separate USB-to-UART adapter is used for the UART interface. The onboard USB-UART is used for programming the FPGA and powering the Arty z7 board.

Here are two images for reference showing how my hardware was set up.

<img width="1016" height="872" alt="Screenshot 2026-08-15 201849" src="https://github.com/user-attachments/assets/104fbfaf-8ae9-4aaa-97f1-405975b277e0" />


---

## FPGA Implementation

### Step 1 — Create the Vivado Project

Create a new Vivado project targeting your FPGA device.

Add the RTL files from the `sources` directory as design sources.

Add the UART source files from `Third Party Sources`. NOTE: the UART modules are in VHDL, however Vivado should synthesize and implement the entire design
even with mixed HDL sources. 

Do not add `design_1_wrapper.v` at this stage. This file is generated later by Vivado from the block design.

After adding the source files, the Design Sources hierarchy should resemble:

![Vivado Design Sources hierarchy](https://github.com/user-attachments/assets/e76d1f6d-c868-4bc8-846c-e4094f5e7c58)
Note: originally the Debouncer.vhd file was called Top.vhd, so in the image Top.vhd is the debouncer file.

---

### Step 2 — Create the Block Design

Create a new Vivado Block Design and add the required RTL modules.

Connect the modules according to the following reference design:

![Vivado block design](https://github.com/user-attachments/assets/3bbdfb0d-e7e0-4b21-82a3-4cb7b7b8282f)

Add a Clocking Wizard connected to the board's clock source and configure the external interfaces as follows:

* `button` from `Debouncer.vhd` to a physical reset button
* `UART_RXD` from `UART.vhd` to the physical UART RX input
* `UART_TXD` from `UART.vhd` to the physical UART TX output

The **ILA** is necessary to see the final QPSK waveform shape. It can also be used for debugging or for observing internal signals while the design is running on the FPGA.

In addition to the final QPSK waveform shape, the ILA is connected to the 8-bit word coming from the UART module, the bit pair from the mapper, the phase from the mapper,
the phase_vld signal from the mapper, and the phase data from the phase accumulator. 


---

### Step 3 — Generate the HDL Wrapper and Implement

Generate the HDL wrapper for the Block Design.

Add the appropriate **Xilinx Design Constraints (`.xdc`)** file.

A constraint file for the reference Arty Z7-20 configuration is included in the repository. If using a different board or hardware configuration, create or modify the constraints accordingly.

Next run synthesis, implementation, and bitstream generation. Program the FPGA with the generated bitstream.

---

### Step 4 — Configure the UART

Open Tera Term and create a serial connection to the USB-to-UART adapter.

Configure the serial port speed to 115200 baud

Use the default UART configuration implemented by the provided UART module for the remaining serial settings.

Once connected, keyboard input entered through Tera Term can be received by the transmitter through the UART interface. 

---
### Step 5 — Seeing the Design in Action


---

# Third-Party Sources and Attribution

This project incorporates and adapts code, documentation examples, educational material, and AI-generated code from external sources.

Third-party material is not covered by the license for the author's original work unless its respective license permits it.

See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for complete attribution, source links, modification information, and applicable licensing information.

Major external sources include:

* Jakub Cabal's FPGA UART implementation
* OpenAI ChatGPT-generated HDL

---

# License

Original work in this repository is licensed under the **MIT License**. See [`LICENSE`](LICENSE) for the full license text.

Third-party source code and other external material remain subject to their respective licenses and terms. See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for details.
