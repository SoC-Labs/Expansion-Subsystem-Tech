# Expansion Subsystem Tech



Part of the milliSoC and megaSoC SoC reference design. This expansion sub-system is where you will integrate your accelerator IP into.
This subsystem includes a DMA-350, 2x 128 bit SRAMs, and an adress region for your accelerator.
The purpose of this subsystem is deliver high bandwidth data to and from your hardware accelerator. The NIC400 bus with DMA-350 as master can reach bandwidths of 106 Gbps at a clock speed of 1 GHz


## Pre-requisites
You will need the following IP from Arm, all available through Arm Academic Access (AAA)

-   DMA-350
-   BP301
-   NIC400

You will also need installed
-   Socrates
-   CocoTB
-   A simulator (e.g. QuestaSim, VCS, xelium)

For FPGA development you will need a Vivado installation

## Usage


## Accelerator integration
The subsystem has an expansion region where you can integrate your accelerator. This includes a full AXI slave port with 128-bit data width, an APB port for register interfacing with your accelerator, as well as clock and power control (Q and P-channel).

## Memory Map
|    Region       | Base Adress | Size     | End Adress |
| ------          | ------      | ------   | ------     |
| System (AXI)    | 0x00000000  | 0x100000 | 0x001FFFFF | 
| SRAM 0          | 0x60000000  | 0x40000  | 0x6003FFFF |
| SRAM 1          | 0x60040000  | 0x40000  | 0x6007FFFF |
| Expansion (AXI) | 0x60080000  | 0x40000  | 0x600BFFFF |
| DMA (APB)       | 0x600C0000  | 0x2000   | 0x600C1FFF |
| Expansion (APB) | 0x600C2000  | 0x1000   | 0x600C2FFF |
| SRAM 0 (Alias)  | 0x68000000  | 0x40000  | 0x6803FFFF |
| SRAM 1 (Alias)  | 0x68040000  | 0x40000  | 0x6807FFFF |


## Support
For support please go to [soclabs.org](https://soclabs.org/)

## Contributing
Open to collaborations, if you're interested please head over to soclabs.org and register your interest on the millisoc reference design project

## Authors and acknowledgment
Daniel Newbrook (d.newbrook@soton.ac.uk)

## Project status
Under Development