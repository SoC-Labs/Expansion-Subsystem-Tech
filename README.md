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
-   Socrates (with NIC400 IP and license)
-   CocoTB
-   A simulator (e.g. QuestaSim, VCS, xelium)

For FPGA development you will need a Vivado installation

## Setup
1. Setup make config
You will first need to add the path to the DMA-350 and BP301 (SIE300) logical directories. Edit the make.cfg file at the top level of this repository to point to the logical directories of each IP
2. Build configured IP
If this is a fresh version of the repository, you can run:
```make first_time_setup```

This will generate the RTL for the DMA-350 and BP301, it will also create a socrates project for the generation of the NIC400 RTL. You may see a lot of warnings during the building of the NIC400, these are expected. Once run you can check the logical/ directory of the local repository which should contain - DMA350, SMC, and nic400_expansion_subsystem

If you have already run ```make first_time_setup``` or ```make make_project``` you can run:
```make build_ip```
which will build all of the necessary IP.

3. Setup environment variables
You can run ```source set_exp_env.sh``` which will setup the relevant environment variables

## Simulation
Currently cocoTB is the only supported method of simulation, although a verilog testbench is under developement.

To run the current cocoTB verification go to verif/cocotb and run ```make```

This will run the default tests for the expansion subsystem. You can edit the expansion_subsystem_tests.py file to include further tests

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