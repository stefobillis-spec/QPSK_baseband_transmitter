# Third-Party Notices

This file documents third-party source code, documentation, educational material, architectural references, and AI-assisted code used in this project.

This project is a personal, non-commercial engineering project. The presence of third-party material in this repository does not imply endorsement by the original authors, organizations, or service providers.

The project contains material under different licenses. The license that applies to the author's original work does **not** replace or override the licenses applicable to third-party material. Because of this, please consult the notices below before reusing individual files.

---

## 1. UART Controller — Jakub Cabal

**Source:**  
https://github.com/jakubcabal/uart-for-fpga

**Author:** Jakub Cabal

**License:** MIT License

The UART controller used in this project was copied from the above repository. The original UART source code was incorporated into this project essentially unchanged, with the exception of changing the `CLK_FREQ` generic in the main `UART.vhd` module from 50 MHz to 40 MHz to match the clock used by this project.

The original project describes itself as a VHDL 93 UART controller for FPGA applications and identifies its source code as being available under the MIT License.

---


## 2. AI-Assisted Code — OpenAI ChatGPT

This notice is included for transparency regarding the development process. The module should not be represented as entirely hand-written by the project author.

**Attribution:** OpenAI ChatGPT was used as an AI coding assistant in the creation of the modules. The project author reviewed and integrated the generated code and made subsequent modifications.

---

## 3. Original Work in This Repository

Unless otherwise identified in this notice, the project author claims authorship of the original design work, HDL integration, system architecture decisions, modifications, testbench work, FPGA implementation work, documentation, and other original material contained in this repository.

Third-party material remains subject to its respective license and attribution requirements.

Where a source was copied or adapted, this notice identifies the source rather than representing the corresponding material as wholly original.

---

## 4. Disclaimer

This file is intended to provide clear attribution and provenance information for an educational/personal engineering project. It is not legal advice.

Where the licensing status of a source is uncertain, the original source and its applicable license or terms should be consulted directly.

Last updated: August 2026
