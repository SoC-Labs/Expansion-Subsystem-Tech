# MilliSoC Expansion Tech
Part of the milliSoC SoC reference design. This expansion sub-system is where you will integrate your accelerator IP into.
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

## Support
For support please go to soclabs.org

## Contributing
Open to collaborations, if you're interested please head over to soclabs.org and register your interest on the millisoc reference design project

## Authors and acknowledgment
Daniel Newbrook (d.newbrook@soton.ac.uk)

## Project status
Under Development