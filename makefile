#-----------------------------------------------------------------------------
# Expansion subsystem  Top-Level Makefile 
# - Includes other Makefiles in flow directory
# A joint work commissioned on behalf of SoC Labs, under Arm Academic Access l
#
# Contributors
#
# David Flynn (d.w.flynn@soton.ac.uk)
# Daniel Newbrook (d.newbrook@soton.ac.uk)
# Copyright (C) 2021-4, SoC Labs (www.soclabs.org)
#-----------------------------------------------------------------------------

include ./flows/makefile.simulate
include ./make.cfg


#-------------------------------------
# - Commonly Overloaded Variables
#-------------------------------------
# Name of test directory - Default Test is Hello World
TESTNAME   ?= hello

# Simulator type (mti/vcs/xm)
SIMULATOR   = mti

# Is an accelerator subsystem present in the design?
ACCELERATOR ?= yes

# Is this for a backend ASIC flow?
ASIC ?= no

#-------------------------------------
# - Directory Setups
#-------------------------------------
# Directory of Testcodes
TESTCODES_DIR    := $(SOCLABS_EXP_SUBSYSTEM_TECH_DIR)/testcodes

# Project System Directory
FPGA_IMP_DIR     := $(SOCLABS_EXP_SUBSYSTEM_TECH_DIR)/imp/fpga

# Directory to put simulation files
EXP_SIM_TOP_DIR := $(SOCLABS_EXP_SUBSYSTEM_TECH_DIR)/simulate/sim
EXP_SIM_DIR     := $(EXP_SIM_TOP_DIR)/$(TESTNAME)



DESIGN_VC            ?= $(SOCLABS_EXP_SUBSYSTEM_TECH_DIR)/flist/expansion_subsystem.vc
TBENCH_VC            ?= $(SOCLABS_EXP_SUBSYSTEM_TECH_DIR)/verif/testbench/logical/expansion_subsystem_tb.vc
TB_TOP               ?= expansion_subsystem_tb

build_dma350:
	@$(DMA350_IP_LOGICAL_DIR)/generate --config ./socrates/DMA350/config/cfg_dma_axi.yaml --output ./logical/dma350/
build_sie300_sram_ctrl:
	@$(SIE300_IP_LOGICAL_DIR)/generate --config ./socrates/BP301_SRAM/config/SRAM_ctrl.yaml --output ./logical/SMC
build_nic400:
	socrates_cli --project expansion_subsystem_tech -data ../ --flow build.configured.component configuredComponentName=nic400_expansion_subsystem
build_ip: build_dma350 build_sie300_sram_ctrl build_nic400

make_project:
	socrates_cli --project expansion_subsystem_tech -data ../ --flow AddNewProject

first_time_setup: make_project build_ip

all: first_time_setup

clean:
	@rm -rf ./logical/dma350
	@rm -rf ./logical/nic400_expansion_subsystem
	@rm -rf ./logical/shared/ipxact
	@rm -rf ./logical/SMC
