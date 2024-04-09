#-----------------------------------------------------------------------------
# milliSoC Expansion region Top-Level Makefile 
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
build_dma350:
	@$(DMA350_IP_LOGICAL_DIR)/generate --config ./socrates/DMA350/config/cfg_dma_axi.yaml --output ./logical/dma350/
build_sie300_sram_ctrl:
	@$(SIE300_IP_LOGICAL_DIR)/generate --config ./socrates/BP301_SRAM/config/SRAM_ctrl.yaml --output ./logical/SMC
build_nic400:
	socrates_cli --project millisoc_expansion_tech -data ../ --flow build.configured.component configuredComponentName=nic400_millisoc_expansion
build_ip: build_dma350 build_sie300_sram_ctrl build_nic400

make_project:
	socrates_cli --project millisoc_expansion_tech -data ../ --flow AddNewProject

first_time_setup: make_project build_ip

all: first_time_setup

clean:
	@rm -rf ./logical/dma350
	@rm -rf ./logical/nic400_millisoc_expansion
	@rm -rf ./logical/shared/ipxact
	@rm -rf ./logical/SMC
