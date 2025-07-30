//-----------------------------------------------------------------------------
// Expansion Subsystem Wrapper
// A joint work commissioned on behalf of SoC Labs, under Arm Academic Access license.
//
// Contributors
//
// Daniel Newbrook (d.newbrook@soton.ac.uk)
// 
// Copyright � 2021-4, SoC Labs (www.soclabs.org)
//-----------------------------------------------------------------------------
// Modules instantiated:
//  ada_top_sldma350
//  expansion_region
//  SRAM_wrapper
//  nic400_expansion_subsystem
`timescale 1ns/1ps


module expansion_subsystem_wrapper(
    input wire          sys_clk,
    input wire          resetn,
    input wire          exp_clk,
    input wire          exp_clken,
    input wire          expresetn,

    // System Clock domain control
    input wire          CSYSREQ_CD_sys,
    output wire         CSYSACK_CD_sys,
    output wire         CACTIVE_CD_sys,

    // Expansion Clock domain control
    input wire          CSYSREQ_CD_exp,
    output wire         CSYSACK_CD_exp,
    output wire         CACTIVE_CD_exp,

    // AXI Expansion input port 
    input wire  [6:0]  AXI_EXP_SS_awid,
    input wire  [31:0] AXI_EXP_SS_awaddr,
    input wire  [7:0]  AXI_EXP_SS_awlen,
    input wire  [2:0]  AXI_EXP_SS_awsize,
    input wire  [1:0]  AXI_EXP_SS_awburst,
    input wire         AXI_EXP_SS_awlock,
    input wire  [3:0]  AXI_EXP_SS_awcache,
    input wire  [2:0]  AXI_EXP_SS_awprot,
    input wire         AXI_EXP_SS_awvalid,
    output wire        AXI_EXP_SS_awready,
    input wire  [63:0] AXI_EXP_SS_wdata,
    input wire  [7:0]  AXI_EXP_SS_wstrb,
    input wire         AXI_EXP_SS_wlast,
    input wire         AXI_EXP_SS_wvalid,
    output wire        AXI_EXP_SS_wready,
    output wire [6:0]  AXI_EXP_SS_bid,
    output wire [1:0]  AXI_EXP_SS_bresp,
    output wire        AXI_EXP_SS_bvalid,
    input wire         AXI_EXP_SS_bready,
    input wire  [6:0]  AXI_EXP_SS_arid,
    input wire  [31:0] AXI_EXP_SS_araddr,
    input wire  [7:0]  AXI_EXP_SS_arlen,
    input wire  [2:0]  AXI_EXP_SS_arsize,
    input wire  [1:0]  AXI_EXP_SS_arburst,
    input wire         AXI_EXP_SS_arlock,
    input wire  [3:0]  AXI_EXP_SS_arcache,
    input wire  [2:0]  AXI_EXP_SS_arprot,
    input wire         AXI_EXP_SS_arvalid,
    output wire        AXI_EXP_SS_arready,
    output wire [6:0]  AXI_EXP_SS_rid,
    output wire [63:0] AXI_EXP_SS_rdata,
    output wire [1:0]  AXI_EXP_SS_rresp,
    output wire        AXI_EXP_SS_rlast,
    output wire        AXI_EXP_SS_rvalid,
    input wire         AXI_EXP_SS_rready,

    // AXI System output port
    output wire [2:0]     AXI_SYS_awid,
    output wire [31:0]    AXI_SYS_awaddr,
    output wire [7:0]     AXI_SYS_awlen,
    output wire [2:0]     AXI_SYS_awsize,
    output wire [1:0]     AXI_SYS_awburst,
    output wire           AXI_SYS_awlock,
    output wire [3:0]     AXI_SYS_awcache,
    output wire [2:0]     AXI_SYS_awprot,
    output wire           AXI_SYS_awvalid,
    input wire            AXI_SYS_awready,
    output wire [63:0]    AXI_SYS_wdata,
    output wire [7:0]     AXI_SYS_wstrb,
    output wire           AXI_SYS_wlast,
    output wire           AXI_SYS_wvalid,
    input wire            AXI_SYS_wready,
    input wire  [2:0]     AXI_SYS_bid,
    input wire  [1:0]     AXI_SYS_bresp,
    input wire            AXI_SYS_bvalid,
    output wire           AXI_SYS_bready,
    output wire [2:0]     AXI_SYS_arid,
    output wire [31:0]    AXI_SYS_araddr,
    output wire [7:0]     AXI_SYS_arlen,
    output wire [2:0]     AXI_SYS_arsize,
    output wire [1:0]     AXI_SYS_arburst,
    output wire           AXI_SYS_arlock,
    output wire [3:0]     AXI_SYS_arcache,
    output wire [2:0]     AXI_SYS_arprot,
    output wire           AXI_SYS_arvalid,
    input wire            AXI_SYS_arready,
    input wire  [2:0]     AXI_SYS_rid,
    input wire  [63:0]    AXI_SYS_rdata,
    input wire  [1:0]     AXI_SYS_rresp,
    input wire            AXI_SYS_rlast,
    input wire            AXI_SYS_rvalid,
    output wire           AXI_SYS_rready,

    output wire [3:0]     irq_dma_channel,
    output wire           irq_dma_comb_nonsec,

    output wire [2:0]     acc_irqs

);

// Expansion region AXI wires
wire [8:0]  AWID_AXI_EXPANSION;
wire [31:0] AWADDR_AXI_EXPANSION;
wire [7:0]  AWLEN_AXI_EXPANSION;
wire [2:0]  AWSIZE_AXI_EXPANSION;
wire [1:0]  AWBURST_AXI_EXPANSION;
wire        AWLOCK_AXI_EXPANSION;
wire [3:0]  AWCACHE_AXI_EXPANSION;
wire [2:0]  AWPROT_AXI_EXPANSION;
wire        AWVALID_AXI_EXPANSION;
wire        AWREADY_AXI_EXPANSION;
wire [127:0] WDATA_AXI_EXPANSION;
wire [15:0] WSTRB_AXI_EXPANSION;
wire        WLAST_AXI_EXPANSION;
wire        WVALID_AXI_EXPANSION;
wire        WREADY_AXI_EXPANSION;
wire [8:0]  BID_AXI_EXPANSION;
wire [1:0]  BRESP_AXI_EXPANSION;
wire        BVALID_AXI_EXPANSION;
wire        BREADY_AXI_EXPANSION;
wire [8:0]  ARID_AXI_EXPANSION;
wire [31:0] ARADDR_AXI_EXPANSION;
wire [7:0]  ARLEN_AXI_EXPANSION;
wire [2:0]  ARSIZE_AXI_EXPANSION;
wire [1:0]  ARBURST_AXI_EXPANSION;
wire        ARLOCK_AXI_EXPANSION;
wire [3:0]  ARCACHE_AXI_EXPANSION;
wire [2:0]  ARPROT_AXI_EXPANSION;
wire        ARVALID_AXI_EXPANSION;
wire        ARREADY_AXI_EXPANSION;
wire [8:0]  RID_AXI_EXPANSION;
wire [127:0] RDATA_AXI_EXPANSION;
wire [1:0]  RRESP_AXI_EXPANSION;
wire        RLAST_AXI_EXPANSION;
wire        RVALID_AXI_EXPANSION;
wire        RREADY_AXI_EXPANSION;

// SRAM 0 AXI wires
wire [8:0]  AWID_AXI_EXP_SRAM_0;
wire [31:0] AWADDR_AXI_EXP_SRAM_0;
wire [7:0]  AWLEN_AXI_EXP_SRAM_0;
wire [2:0]  AWSIZE_AXI_EXP_SRAM_0;
wire [1:0]  AWBURST_AXI_EXP_SRAM_0;
wire        AWLOCK_AXI_EXP_SRAM_0;
wire [3:0]  AWCACHE_AXI_EXP_SRAM_0;
wire [2:0]  AWPROT_AXI_EXP_SRAM_0;
wire        AWVALID_AXI_EXP_SRAM_0;
wire        AWREADY_AXI_EXP_SRAM_0;
wire [127:0] WDATA_AXI_EXP_SRAM_0;
wire [15:0] WSTRB_AXI_EXP_SRAM_0;
wire        WLAST_AXI_EXP_SRAM_0;
wire        WVALID_AXI_EXP_SRAM_0;
wire        WREADY_AXI_EXP_SRAM_0;
wire [8:0]  BID_AXI_EXP_SRAM_0;
wire [1:0]  BRESP_AXI_EXP_SRAM_0;
wire        BVALID_AXI_EXP_SRAM_0;
wire        BREADY_AXI_EXP_SRAM_0;
wire [8:0]  ARID_AXI_EXP_SRAM_0;
wire [31:0] ARADDR_AXI_EXP_SRAM_0;
wire [7:0]  ARLEN_AXI_EXP_SRAM_0;
wire [2:0]  ARSIZE_AXI_EXP_SRAM_0;
wire [1:0]  ARBURST_AXI_EXP_SRAM_0;
wire        ARLOCK_AXI_EXP_SRAM_0;
wire [3:0]  ARCACHE_AXI_EXP_SRAM_0;
wire [2:0]  ARPROT_AXI_EXP_SRAM_0;
wire        ARVALID_AXI_EXP_SRAM_0;
wire        ARREADY_AXI_EXP_SRAM_0;
wire [8:0]  RID_AXI_EXP_SRAM_0;
wire [127:0] RDATA_AXI_EXP_SRAM_0;
wire [1:0]  RRESP_AXI_EXP_SRAM_0;
wire        RLAST_AXI_EXP_SRAM_0;
wire        RVALID_AXI_EXP_SRAM_0;
wire        RREADY_AXI_EXP_SRAM_0;

// SRAM 1 AXI wires
wire [8:0]  AWID_AXI_EXP_SRAM_1;
wire [31:0] AWADDR_AXI_EXP_SRAM_1;
wire [7:0]  AWLEN_AXI_EXP_SRAM_1;
wire [2:0]  AWSIZE_AXI_EXP_SRAM_1;
wire [1:0]  AWBURST_AXI_EXP_SRAM_1;
wire        AWLOCK_AXI_EXP_SRAM_1;
wire [3:0]  AWCACHE_AXI_EXP_SRAM_1;
wire [2:0]  AWPROT_AXI_EXP_SRAM_1;
wire        AWVALID_AXI_EXP_SRAM_1;
wire        AWREADY_AXI_EXP_SRAM_1;
wire [127:0] WDATA_AXI_EXP_SRAM_1;
wire [15:0] WSTRB_AXI_EXP_SRAM_1;
wire        WLAST_AXI_EXP_SRAM_1;
wire        WVALID_AXI_EXP_SRAM_1;
wire        WREADY_AXI_EXP_SRAM_1;
wire [8:0]  BID_AXI_EXP_SRAM_1;
wire [1:0]  BRESP_AXI_EXP_SRAM_1;
wire        BVALID_AXI_EXP_SRAM_1;
wire        BREADY_AXI_EXP_SRAM_1;
wire [8:0]  ARID_AXI_EXP_SRAM_1;
wire [31:0] ARADDR_AXI_EXP_SRAM_1;
wire [7:0]  ARLEN_AXI_EXP_SRAM_1;
wire [2:0]  ARSIZE_AXI_EXP_SRAM_1;
wire [1:0]  ARBURST_AXI_EXP_SRAM_1;
wire        ARLOCK_AXI_EXP_SRAM_1;
wire [3:0]  ARCACHE_AXI_EXP_SRAM_1;
wire [2:0]  ARPROT_AXI_EXP_SRAM_1;
wire        ARVALID_AXI_EXP_SRAM_1;
wire        ARREADY_AXI_EXP_SRAM_1;
wire [8:0]  RID_AXI_EXP_SRAM_1;
wire [127:0] RDATA_AXI_EXP_SRAM_1;
wire [1:0]  RRESP_AXI_EXP_SRAM_1;
wire        RLAST_AXI_EXP_SRAM_1;
wire        RVALID_AXI_EXP_SRAM_1;
wire        RREADY_AXI_EXP_SRAM_1;

// DMA APB wires
wire [31:0] PADDR_APB_DMA;
wire [31:0] PWDATA_APB_DMA;
wire        PWRITE_APB_DMA;
wire [2:0]  PPROT_APB_DMA;
wire [3:0]  PSTRB_APB_DMA;
wire        PENABLE_APB_DMA;
wire        PSELx_APB_DMA;
wire [31:0] PRDATA_APB_DMA;
wire        PSLVERR_APB_DMA;
wire        PREADY_APB_DMA;

// Expansion Region APB wires
wire [31:0] PADDR_APB_EXP;
wire [31:0] PWDATA_APB_EXP;
wire        PWRITE_APB_EXP;
wire [2:0]  PPROT_APB_EXP;
wire [3:0]  PSTRB_APB_EXP;
wire        PENABLE_APB_EXP;
wire        PSELx_APB_EXP;
wire [31:0] PRDATA_APB_EXP;
wire        PSLVERR_APB_EXP;
wire        PREADY_APB_EXP;

// DMA Port 0 AXI wires
wire [1:0]  AWID_AXI_DMA_0;
wire [31:0] AWADDR_AXI_DMA_0;
wire [7:0]  AWLEN_AXI_DMA_0;
wire [2:0]  AWSIZE_AXI_DMA_0;
wire [1:0]  AWBURST_AXI_DMA_0;
wire        AWLOCK_AXI_DMA_0;
wire [3:0]  AWCACHE_AXI_DMA_0;
wire [2:0]  AWPROT_AXI_DMA_0;
wire        AWVALID_AXI_DMA_0;
wire        AWREADY_AXI_DMA_0;
wire [127:0] WDATA_AXI_DMA_0;
wire [15:0] WSTRB_AXI_DMA_0;
wire        WLAST_AXI_DMA_0;
wire        WVALID_AXI_DMA_0;
wire        WREADY_AXI_DMA_0;
wire [1:0]  BID_AXI_DMA_0;
wire [1:0]  BRESP_AXI_DMA_0;
wire        BVALID_AXI_DMA_0;
wire        BREADY_AXI_DMA_0;
wire [1:0]  ARID_AXI_DMA_0;
wire [31:0] ARADDR_AXI_DMA_0;
wire [7:0]  ARLEN_AXI_DMA_0;
wire [2:0]  ARSIZE_AXI_DMA_0;
wire [1:0]  ARBURST_AXI_DMA_0;
wire        ARLOCK_AXI_DMA_0;
wire [3:0]  ARCACHE_AXI_DMA_0;
wire [2:0]  ARPROT_AXI_DMA_0;
wire        ARVALID_AXI_DMA_0;
wire        ARREADY_AXI_DMA_0;
wire [1:0]  RID_AXI_DMA_0;
wire [127:0] RDATA_AXI_DMA_0;
wire [1:0]  RRESP_AXI_DMA_0;
wire        RLAST_AXI_DMA_0;
wire        RVALID_AXI_DMA_0;
wire        RREADY_AXI_DMA_0;

assign ARLOCK_AXI_DMA_0 = 1'b0;
assign AWLOCK_AXI_DMA_0 = 1'b0;

// DMA port 1 AXI wires
wire [1:0]  AWID_AXI_DMA_1;
wire [31:0] AWADDR_AXI_DMA_1;
wire [7:0]  AWLEN_AXI_DMA_1;
wire [2:0]  AWSIZE_AXI_DMA_1;
wire [1:0]  AWBURST_AXI_DMA_1;
wire        AWLOCK_AXI_DMA_1;
wire [3:0]  AWCACHE_AXI_DMA_1;
wire [2:0]  AWPROT_AXI_DMA_1;
wire        AWVALID_AXI_DMA_1;
wire        AWREADY_AXI_DMA_1;
wire [127:0] WDATA_AXI_DMA_1;
wire [15:0] WSTRB_AXI_DMA_1;
wire        WLAST_AXI_DMA_1;
wire        WVALID_AXI_DMA_1;
wire        WREADY_AXI_DMA_1;
wire [1:0]  BID_AXI_DMA_1;
wire [1:0]  BRESP_AXI_DMA_1;
wire        BVALID_AXI_DMA_1;
wire        BREADY_AXI_DMA_1;
wire [1:0]  ARID_AXI_DMA_1;
wire [31:0] ARADDR_AXI_DMA_1;
wire [7:0]  ARLEN_AXI_DMA_1;
wire [2:0]  ARSIZE_AXI_DMA_1;
wire [1:0]  ARBURST_AXI_DMA_1;
wire        ARLOCK_AXI_DMA_1;
wire [3:0]  ARCACHE_AXI_DMA_1;
wire [2:0]  ARPROT_AXI_DMA_1;
wire        ARVALID_AXI_DMA_1;
wire        ARREADY_AXI_DMA_1;
wire [1:0]  RID_AXI_DMA_1;
wire [127:0] RDATA_AXI_DMA_1;
wire [1:0]  RRESP_AXI_DMA_1;
wire        RLAST_AXI_DMA_1;
wire        RVALID_AXI_DMA_1;
wire        RREADY_AXI_DMA_1;

assign ARLOCK_AXI_DMA_1 = 1'b0;
assign AWLOCK_AXI_DMA_1 = 1'b0;

// DMA 350 instantiation
ada_top_sldma350 u_DMA350(
  .clk(exp_clk),
  .resetn(expresetn),
  .aclken_m0(1'b1),
  .aclken_m1(1'b1),
  .pclken(1'b1),
  .clk_qreqn(1'b1),
  .clk_qacceptn(),
  .clk_qdeny(),
  .clk_qactive(),
  .preq(1'b0),
  .pstate(4'b1000),
  .paccept(),
  .pdeny(),
  .pactive(),
  .pwakeup(1'b1),
  .pdebug(1'b0),
  .psel(PSELx_APB_DMA),
  .penable(PENABLE_APB_DMA),
  .pprot(PPROT_APB_DMA),
  .pwrite(PWRITE_APB_DMA),
  .paddr(PADDR_APB_DMA),
  .pwdata(PWDATA_APB_DMA),
  .pstrb(PSTRB_APB_DMA),
  .pready(PREADY_APB_DMA),
  .pslverr(PSLVERR_APB_DMA),
  .prdata(PRDATA_APB_DMA),

  .awakeup_m0(),
  .awvalid_m0(AWVALID_AXI_DMA_0),
  .awaddr_m0(AWADDR_AXI_DMA_0),
  .awburst_m0(AWBURST_AXI_DMA_0),
  .awid_m0(AWID_AXI_DMA_0),
  .awlen_m0(AWLEN_AXI_DMA_0),
  .awsize_m0(AWSIZE_AXI_DMA_0),
  .awqos_m0(),
  .awprot_m0(AWPROT_AXI_DMA_0),
  .awready_m0(AWREADY_AXI_DMA_0),
  .awcache_m0(AWCACHE_AXI_DMA_0),
  .awinner_m0(),
  .awdomain_m0(),
  .arvalid_m0(ARVALID_AXI_DMA_0),
  .araddr_m0(ARADDR_AXI_DMA_0),
  .arburst_m0(ARBURST_AXI_DMA_0),
  .arid_m0(ARID_AXI_DMA_0),
  .arlen_m0(ARLEN_AXI_DMA_0),
  .arsize_m0(ARSIZE_AXI_DMA_0),
  .arqos_m0(),
  .arprot_m0(ARPROT_AXI_DMA_0),
  .arready_m0(ARREADY_AXI_DMA_0),
  .arcache_m0(ARCACHE_AXI_DMA_0),
  .arinner_m0(),
  .ardomain_m0(),
  .arcmdlink_m0(),
  .wvalid_m0(WVALID_AXI_DMA_0),
  .wlast_m0(WLAST_AXI_DMA_0),
  .wstrb_m0(WSTRB_AXI_DMA_0),
  .wdata_m0(WDATA_AXI_DMA_0),
  .wready_m0(WREADY_AXI_DMA_0),
  .rvalid_m0(RVALID_AXI_DMA_0),
  .rid_m0(RID_AXI_DMA_0),
  .rlast_m0(RLAST_AXI_DMA_0),
  .rdata_m0(RDATA_AXI_DMA_0),
  .rpoison_m0(2'b00),
  .rresp_m0(RRESP_AXI_DMA_0),
  .rready_m0(RREADY_AXI_DMA_0),
  .bvalid_m0(BVALID_AXI_DMA_0),
  .bid_m0(BID_AXI_DMA_0),
  .bresp_m0(BRESP_AXI_DMA_0),
  .bready_m0(BREADY_AXI_DMA_0),

  .awakeup_m1(),
  .awvalid_m1(AWVALID_AXI_DMA_1),
  .awaddr_m1(AWADDR_AXI_DMA_1),
  .awburst_m1(AWBURST_AXI_DMA_1),
  .awid_m1(AWID_AXI_DMA_1),
  .awlen_m1(AWLEN_AXI_DMA_1),
  .awsize_m1(AWSIZE_AXI_DMA_1),
  .awqos_m1(),
  .awprot_m1(AWPROT_AXI_DMA_1),
  .awready_m1(AWREADY_AXI_DMA_1),
  .awcache_m1(AWCACHE_AXI_DMA_1),
  .awinner_m1(),
  .awdomain_m1(),
  .arvalid_m1(ARVALID_AXI_DMA_1),
  .araddr_m1(ARADDR_AXI_DMA_1),
  .arburst_m1(ARBURST_AXI_DMA_1),
  .arid_m1(ARID_AXI_DMA_1),
  .arlen_m1(ARLEN_AXI_DMA_1),
  .arsize_m1(ARSIZE_AXI_DMA_1),
  .arqos_m1(),
  .arprot_m1(ARPROT_AXI_DMA_1),
  .arready_m1(ARREADY_AXI_DMA_1),
  .arcache_m1(ARCACHE_AXI_DMA_1),
  .arinner_m1(),
  .ardomain_m1(),
  .arcmdlink_m1(),
  .wvalid_m1(WVALID_AXI_DMA_1),
  .wlast_m1(WLAST_AXI_DMA_1),
  .wstrb_m1(WSTRB_AXI_DMA_1),
  .wdata_m1(WDATA_AXI_DMA_1),
  .wready_m1(WREADY_AXI_DMA_1),
  .rvalid_m1(RVALID_AXI_DMA_1),
  .rid_m1(RID_AXI_DMA_1),
  .rlast_m1(RLAST_AXI_DMA_1),
  .rdata_m1(RDATA_AXI_DMA_1),
  .rpoison_m1(2'b00),
  .rresp_m1(RRESP_AXI_DMA_1),
  .rready_m1(RREADY_AXI_DMA_1),
  .bvalid_m1(BVALID_AXI_DMA_1),
  .bid_m1(BID_AXI_DMA_1),
  .bresp_m1(BRESP_AXI_DMA_1),
  .bready_m1(BREADY_AXI_DMA_1),

  .trig_in_0_req(1'b0),
  .trig_in_0_req_type(),
  .trig_in_0_ack(),
  .trig_in_0_ack_type(),
  .trig_in_1_req(1'b0),
  .trig_in_1_req_type(),
  .trig_in_1_ack(),
  .trig_in_1_ack_type(),
  .trig_out_0_req(),
  .trig_out_0_ack(),
  .trig_out_1_req(),
  .trig_out_1_ack(),
  .irq_channel(irq_dma_channel),
  .irq_comb_nonsec(irq_dma_comb_nonsec),
  .str_out_0_tvalid(),
  .str_out_0_tready(),
  .str_out_0_tdata(),
  .str_out_0_tstrb(),
  .str_out_0_tlast(),
  .str_in_0_tvalid(),
  .str_in_0_tready(),
  .str_in_0_tdata(),
  .str_in_0_tstrb(),
  .str_in_0_tlast(),
  .str_in_0_flush(),
  .str_out_1_tvalid(),
  .str_out_1_tready(),
  .str_out_1_tdata(),
  .str_out_1_tstrb(),
  .str_out_1_tlast(),
  .str_in_1_tvalid(),
  .str_in_1_tready(),
  .str_in_1_tdata(),
  .str_in_1_tstrb(),
  .str_in_1_tlast(),
  .str_in_1_flush(),
  .gpo_ch_0(),
  .gpo_ch_1(),
  .allch_stop_req_nonsec(1'b0),
  .allch_stop_ack_nonsec(),
  .allch_pause_req_nonsec(1'b0),
  .allch_pause_ack_nonsec(),
  .ch_enabled(),
  .ch_err(),
  .ch_stopped(),
  .ch_paused(),
  .ch_priv(),
  .halt_req(1'b0),
  .restart_req(1'b0),
  .halted(),
  .boot_en(1'b0),
  .boot_addr(),
  .boot_memattr(),
  .boot_shareattr()
);

// Expansion region instantiation
expansion_region u_expansion_region(
    .clk(exp_clk),
    .resetn(expresetn),
    
    .AWID_AXI_EXPANSION(AWID_AXI_EXPANSION),
    .AWADDR_AXI_EXPANSION(AWADDR_AXI_EXPANSION),
    .AWLEN_AXI_EXPANSION(AWLEN_AXI_EXPANSION),
    .AWSIZE_AXI_EXPANSION(AWSIZE_AXI_EXPANSION),
    .AWBURST_AXI_EXPANSION(AWBURST_AXI_EXPANSION),
    .AWLOCK_AXI_EXPANSION(AWLOCK_AXI_EXPANSION),
    .AWCACHE_AXI_EXPANSION(AWCACHE_AXI_EXPANSION),
    .AWPROT_AXI_EXPANSION(AWPROT_AXI_EXPANSION),
    .AWVALID_AXI_EXPANSION(AWVALID_AXI_EXPANSION),
    .AWREADY_AXI_EXPANSION(AWREADY_AXI_EXPANSION),
    .WDATA_AXI_EXPANSION(WDATA_AXI_EXPANSION),
    .WSTRB_AXI_EXPANSION(WSTRB_AXI_EXPANSION),
    .WLAST_AXI_EXPANSION(WLAST_AXI_EXPANSION),
    .WVALID_AXI_EXPANSION(WVALID_AXI_EXPANSION),
    .WREADY_AXI_EXPANSION(WREADY_AXI_EXPANSION),
    .BID_AXI_EXPANSION(BID_AXI_EXPANSION),
    .BRESP_AXI_EXPANSION(BRESP_AXI_EXPANSION),
    .BVALID_AXI_EXPANSION(BVALID_AXI_EXPANSION),
    .BREADY_AXI_EXPANSION(BREADY_AXI_EXPANSION),
    .ARID_AXI_EXPANSION(ARID_AXI_EXPANSION),
    .ARADDR_AXI_EXPANSION(ARADDR_AXI_EXPANSION),
    .ARLEN_AXI_EXPANSION(ARLEN_AXI_EXPANSION),
    .ARSIZE_AXI_EXPANSION(ARSIZE_AXI_EXPANSION),
    .ARBURST_AXI_EXPANSION(ARBURST_AXI_EXPANSION),
    .ARLOCK_AXI_EXPANSION(ARLOCK_AXI_EXPANSION),
    .ARCACHE_AXI_EXPANSION(ARCACHE_AXI_EXPANSION),
    .ARPROT_AXI_EXPANSION(ARPROT_AXI_EXPANSION),
    .ARVALID_AXI_EXPANSION(ARVALID_AXI_EXPANSION),
    .ARREADY_AXI_EXPANSION(ARREADY_AXI_EXPANSION),
    .RID_AXI_EXPANSION(RID_AXI_EXPANSION),
    .RDATA_AXI_EXPANSION(RDATA_AXI_EXPANSION),
    .RRESP_AXI_EXPANSION(RRESP_AXI_EXPANSION),
    .RLAST_AXI_EXPANSION(RLAST_AXI_EXPANSION),
    .RVALID_AXI_EXPANSION(RVALID_AXI_EXPANSION),
    .RREADY_AXI_EXPANSION(RREADY_AXI_EXPANSION),

    .acc_irqs(acc_irqs)
);

// SRAM 0 instantiation
EXP_SRAM_wrapper u_EXP_SRAM_0(
    .ACLK(exp_clk),
    .ARESETn(expresetn),
    .AWVALID(AWVALID_AXI_EXP_SRAM_0),
    .AWREADY(AWREADY_AXI_EXP_SRAM_0),
    .AWID(AWID_AXI_EXP_SRAM_0),
    .AWADDR(AWADDR_AXI_EXP_SRAM_0),
    .AWLEN(AWLEN_AXI_EXP_SRAM_0),
    .AWSIZE(AWSIZE_AXI_EXP_SRAM_0),
    .AWBURST(AWBURST_AXI_EXP_SRAM_0),
    .AWLOCK(AWLOCK_AXI_EXP_SRAM_0),
    .AWPROT(AWPROT_AXI_EXP_SRAM_0),
    .AWQOS(),
    .WVALID(WVALID_AXI_EXP_SRAM_0),
    .WREADY(WREADY_AXI_EXP_SRAM_0),
    .WDATA(WDATA_AXI_EXP_SRAM_0),
    .WSTRB(WSTRB_AXI_EXP_SRAM_0),
    .WLAST(WLAST_AXI_EXP_SRAM_0),
    .WPOISON(2'b00),
    .BVALID(BVALID_AXI_EXP_SRAM_0),
    .BREADY(BREADY_AXI_EXP_SRAM_0),
    .BID(BID_AXI_EXP_SRAM_0),
    .BRESP(BRESP_AXI_EXP_SRAM_0),
    .ARVALID(ARVALID_AXI_EXP_SRAM_0),
    .ARREADY(ARREADY_AXI_EXP_SRAM_0),
    .ARID(ARID_AXI_EXP_SRAM_0),
    .ARADDR(ARADDR_AXI_EXP_SRAM_0),
    .ARLEN(ARLEN_AXI_EXP_SRAM_0),
    .ARSIZE(ARSIZE_AXI_EXP_SRAM_0),
    .ARBURST(ARBURST_AXI_EXP_SRAM_0),
    .ARLOCK(ARLOCK_AXI_EXP_SRAM_0),
    .ARPROT(ARPROT_AXI_EXP_SRAM_0),
    .ARQOS(),
    .RVALID(RVALID_AXI_EXP_SRAM_0),
    .RREADY(RREADY_AXI_EXP_SRAM_0),
    .RID(RID_AXI_EXP_SRAM_0),
    .RDATA(RDATA_AXI_EXP_SRAM_0),
    .RRESP(RRESP_AXI_EXP_SRAM_0),
    .RLAST(RLAST_AXI_EXP_SRAM_0),
    .RPOISON(),
    .AWAKEUP(1'b1),
    .clk_qreqn(1'b1),
    .clk_qacceptn(),
    .clk_qdeny(),
    .clk_qactive(),
    .pwr_qreqn(1'b1),
    .pwr_qacceptn(),
    .pwr_qdeny(),
    .pwr_qactive(),
    .ext_gt_qreqn(1'b1),
    .ext_gt_qacceptn(),
    .cfg_gate_resp(1'b0)
);

EXP_SRAM_wrapper u_EXP_SRAM_1(
    .ACLK(exp_clk),
    .ARESETn(expresetn),
    .AWVALID(AWVALID_AXI_EXP_SRAM_1),
    .AWREADY(AWREADY_AXI_EXP_SRAM_1),
    .AWID(AWID_AXI_EXP_SRAM_1),
    .AWADDR(AWADDR_AXI_EXP_SRAM_1),
    .AWLEN(AWLEN_AXI_EXP_SRAM_1),
    .AWSIZE(AWSIZE_AXI_EXP_SRAM_1),
    .AWBURST(AWBURST_AXI_EXP_SRAM_1),
    .AWLOCK(AWLOCK_AXI_EXP_SRAM_1),
    .AWPROT(AWPROT_AXI_EXP_SRAM_1),
    .AWQOS(),
    .WVALID(WVALID_AXI_EXP_SRAM_1),
    .WREADY(WREADY_AXI_EXP_SRAM_1),
    .WDATA(WDATA_AXI_EXP_SRAM_1),
    .WSTRB(WSTRB_AXI_EXP_SRAM_1),
    .WLAST(WLAST_AXI_EXP_SRAM_1),
    .WPOISON(2'b00),
    .BVALID(BVALID_AXI_EXP_SRAM_1),
    .BREADY(BREADY_AXI_EXP_SRAM_1),
    .BID(BID_AXI_EXP_SRAM_1),
    .BRESP(BRESP_AXI_EXP_SRAM_1),
    .ARVALID(ARVALID_AXI_EXP_SRAM_1),
    .ARREADY(ARREADY_AXI_EXP_SRAM_1),
    .ARID(ARID_AXI_EXP_SRAM_1),
    .ARADDR(ARADDR_AXI_EXP_SRAM_1),
    .ARLEN(ARLEN_AXI_EXP_SRAM_1),
    .ARSIZE(ARSIZE_AXI_EXP_SRAM_1),
    .ARBURST(ARBURST_AXI_EXP_SRAM_1),
    .ARLOCK(ARLOCK_AXI_EXP_SRAM_1),
    .ARPROT(ARPROT_AXI_EXP_SRAM_1),
    .ARQOS(),
    .RVALID(RVALID_AXI_EXP_SRAM_1),
    .RREADY(RREADY_AXI_EXP_SRAM_1),
    .RID(RID_AXI_EXP_SRAM_1),
    .RDATA(RDATA_AXI_EXP_SRAM_1),
    .RRESP(RRESP_AXI_EXP_SRAM_1),
    .RLAST(RLAST_AXI_EXP_SRAM_1),
    .RPOISON(),
    .AWAKEUP(1'b1),
    .clk_qreqn(1'b1),
    .clk_qacceptn(),
    .clk_qdeny(),
    .clk_qactive(),
    .pwr_qreqn(1'b1),
    .pwr_qacceptn(),
    .pwr_qdeny(),
    .pwr_qactive(),
    .ext_gt_qreqn(1'b1),
    .ext_gt_qacceptn(),
    .cfg_gate_resp(1'b0)
);


// NIC 400 Bus for expansion subsystem instatiation

nic400_expansion_subsystem u_nic400_expansion_subsystem(
  .AWID_AXI_EXPANSION(AWID_AXI_EXPANSION),
  .AWADDR_AXI_EXPANSION(AWADDR_AXI_EXPANSION),
  .AWLEN_AXI_EXPANSION(AWLEN_AXI_EXPANSION),
  .AWSIZE_AXI_EXPANSION(AWSIZE_AXI_EXPANSION),
  .AWBURST_AXI_EXPANSION(AWBURST_AXI_EXPANSION),
  .AWLOCK_AXI_EXPANSION(AWLOCK_AXI_EXPANSION),
  .AWCACHE_AXI_EXPANSION(AWCACHE_AXI_EXPANSION),
  .AWPROT_AXI_EXPANSION(AWPROT_AXI_EXPANSION),
  .AWVALID_AXI_EXPANSION(AWVALID_AXI_EXPANSION),
  .AWREADY_AXI_EXPANSION(AWREADY_AXI_EXPANSION),
  .WDATA_AXI_EXPANSION(WDATA_AXI_EXPANSION),
  .WSTRB_AXI_EXPANSION(WSTRB_AXI_EXPANSION),
  .WLAST_AXI_EXPANSION(WLAST_AXI_EXPANSION),
  .WVALID_AXI_EXPANSION(WVALID_AXI_EXPANSION),
  .WREADY_AXI_EXPANSION(WREADY_AXI_EXPANSION),
  .BID_AXI_EXPANSION(BID_AXI_EXPANSION),
  .BRESP_AXI_EXPANSION(BRESP_AXI_EXPANSION),
  .BVALID_AXI_EXPANSION(BVALID_AXI_EXPANSION),
  .BREADY_AXI_EXPANSION(BREADY_AXI_EXPANSION),
  .ARID_AXI_EXPANSION(ARID_AXI_EXPANSION),
  .ARADDR_AXI_EXPANSION(ARADDR_AXI_EXPANSION),
  .ARLEN_AXI_EXPANSION(ARLEN_AXI_EXPANSION),
  .ARSIZE_AXI_EXPANSION(ARSIZE_AXI_EXPANSION),
  .ARBURST_AXI_EXPANSION(ARBURST_AXI_EXPANSION),
  .ARLOCK_AXI_EXPANSION(ARLOCK_AXI_EXPANSION),
  .ARCACHE_AXI_EXPANSION(ARCACHE_AXI_EXPANSION),
  .ARPROT_AXI_EXPANSION(ARPROT_AXI_EXPANSION),
  .ARVALID_AXI_EXPANSION(ARVALID_AXI_EXPANSION),
  .ARREADY_AXI_EXPANSION(ARREADY_AXI_EXPANSION),
  .RID_AXI_EXPANSION(RID_AXI_EXPANSION),
  .RDATA_AXI_EXPANSION(RDATA_AXI_EXPANSION),
  .RRESP_AXI_EXPANSION(RRESP_AXI_EXPANSION),
  .RLAST_AXI_EXPANSION(RLAST_AXI_EXPANSION),
  .RVALID_AXI_EXPANSION(RVALID_AXI_EXPANSION),
  .RREADY_AXI_EXPANSION(RREADY_AXI_EXPANSION),
  
// Instance: u_amib_AXI_EXP_SRAM_0, Port: AXI_EXP_SRAM_0_m

  .AWID_AXI_EXP_SRAM_0(AWID_AXI_EXP_SRAM_0),
  .AWADDR_AXI_EXP_SRAM_0(AWADDR_AXI_EXP_SRAM_0),
  .AWLEN_AXI_EXP_SRAM_0(AWLEN_AXI_EXP_SRAM_0),
  .AWSIZE_AXI_EXP_SRAM_0(AWSIZE_AXI_EXP_SRAM_0),
  .AWBURST_AXI_EXP_SRAM_0(AWBURST_AXI_EXP_SRAM_0),
  .AWLOCK_AXI_EXP_SRAM_0(AWLOCK_AXI_EXP_SRAM_0),
  .AWCACHE_AXI_EXP_SRAM_0(AWCACHE_AXI_EXP_SRAM_0),
  .AWPROT_AXI_EXP_SRAM_0(AWPROT_AXI_EXP_SRAM_0),
  .AWVALID_AXI_EXP_SRAM_0(AWVALID_AXI_EXP_SRAM_0),
  .AWREADY_AXI_EXP_SRAM_0(AWREADY_AXI_EXP_SRAM_0),
  .WDATA_AXI_EXP_SRAM_0(WDATA_AXI_EXP_SRAM_0),
  .WSTRB_AXI_EXP_SRAM_0(WSTRB_AXI_EXP_SRAM_0),
  .WLAST_AXI_EXP_SRAM_0(WLAST_AXI_EXP_SRAM_0),
  .WVALID_AXI_EXP_SRAM_0(WVALID_AXI_EXP_SRAM_0),
  .WREADY_AXI_EXP_SRAM_0(WREADY_AXI_EXP_SRAM_0),
  .BID_AXI_EXP_SRAM_0(BID_AXI_EXP_SRAM_0),
  .BRESP_AXI_EXP_SRAM_0(BRESP_AXI_EXP_SRAM_0),
  .BVALID_AXI_EXP_SRAM_0(BVALID_AXI_EXP_SRAM_0),
  .BREADY_AXI_EXP_SRAM_0(BREADY_AXI_EXP_SRAM_0),
  .ARID_AXI_EXP_SRAM_0(ARID_AXI_EXP_SRAM_0),
  .ARADDR_AXI_EXP_SRAM_0(ARADDR_AXI_EXP_SRAM_0),
  .ARLEN_AXI_EXP_SRAM_0(ARLEN_AXI_EXP_SRAM_0),
  .ARSIZE_AXI_EXP_SRAM_0(ARSIZE_AXI_EXP_SRAM_0),
  .ARBURST_AXI_EXP_SRAM_0(ARBURST_AXI_EXP_SRAM_0),
  .ARLOCK_AXI_EXP_SRAM_0(ARLOCK_AXI_EXP_SRAM_0),
  .ARCACHE_AXI_EXP_SRAM_0(ARCACHE_AXI_EXP_SRAM_0),
  .ARPROT_AXI_EXP_SRAM_0(ARPROT_AXI_EXP_SRAM_0),
  .ARVALID_AXI_EXP_SRAM_0(ARVALID_AXI_EXP_SRAM_0),
  .ARREADY_AXI_EXP_SRAM_0(ARREADY_AXI_EXP_SRAM_0),
  .RID_AXI_EXP_SRAM_0(RID_AXI_EXP_SRAM_0),
  .RDATA_AXI_EXP_SRAM_0(RDATA_AXI_EXP_SRAM_0),
  .RRESP_AXI_EXP_SRAM_0(RRESP_AXI_EXP_SRAM_0),
  .RLAST_AXI_EXP_SRAM_0(RLAST_AXI_EXP_SRAM_0),
  .RVALID_AXI_EXP_SRAM_0(RVALID_AXI_EXP_SRAM_0),
  .RREADY_AXI_EXP_SRAM_0(RREADY_AXI_EXP_SRAM_0),
  
// Instance: u_amib_AXI_EXP_SRAM_1, Port: AXI_EXP_SRAM_1_m

  .AWID_AXI_EXP_SRAM_1(AWID_AXI_EXP_SRAM_1),
  .AWADDR_AXI_EXP_SRAM_1(AWADDR_AXI_EXP_SRAM_1),
  .AWLEN_AXI_EXP_SRAM_1(AWLEN_AXI_EXP_SRAM_1),
  .AWSIZE_AXI_EXP_SRAM_1(AWSIZE_AXI_EXP_SRAM_1),
  .AWBURST_AXI_EXP_SRAM_1(AWBURST_AXI_EXP_SRAM_1),
  .AWLOCK_AXI_EXP_SRAM_1(AWLOCK_AXI_EXP_SRAM_1),
  .AWCACHE_AXI_EXP_SRAM_1(AWCACHE_AXI_EXP_SRAM_1),
  .AWPROT_AXI_EXP_SRAM_1(AWPROT_AXI_EXP_SRAM_1),
  .AWVALID_AXI_EXP_SRAM_1(AWVALID_AXI_EXP_SRAM_1),
  .AWREADY_AXI_EXP_SRAM_1(AWREADY_AXI_EXP_SRAM_1),
  .WDATA_AXI_EXP_SRAM_1(WDATA_AXI_EXP_SRAM_1),
  .WSTRB_AXI_EXP_SRAM_1(WSTRB_AXI_EXP_SRAM_1),
  .WLAST_AXI_EXP_SRAM_1(WLAST_AXI_EXP_SRAM_1),
  .WVALID_AXI_EXP_SRAM_1(WVALID_AXI_EXP_SRAM_1),
  .WREADY_AXI_EXP_SRAM_1(WREADY_AXI_EXP_SRAM_1),
  .BID_AXI_EXP_SRAM_1(BID_AXI_EXP_SRAM_1),
  .BRESP_AXI_EXP_SRAM_1(BRESP_AXI_EXP_SRAM_1),
  .BVALID_AXI_EXP_SRAM_1(BVALID_AXI_EXP_SRAM_1),
  .BREADY_AXI_EXP_SRAM_1(BREADY_AXI_EXP_SRAM_1),
  .ARID_AXI_EXP_SRAM_1(ARID_AXI_EXP_SRAM_1),
  .ARADDR_AXI_EXP_SRAM_1(ARADDR_AXI_EXP_SRAM_1),
  .ARLEN_AXI_EXP_SRAM_1(ARLEN_AXI_EXP_SRAM_1),
  .ARSIZE_AXI_EXP_SRAM_1(ARSIZE_AXI_EXP_SRAM_1),
  .ARBURST_AXI_EXP_SRAM_1(ARBURST_AXI_EXP_SRAM_1),
  .ARLOCK_AXI_EXP_SRAM_1(ARLOCK_AXI_EXP_SRAM_1),
  .ARCACHE_AXI_EXP_SRAM_1(ARCACHE_AXI_EXP_SRAM_1),
  .ARPROT_AXI_EXP_SRAM_1(ARPROT_AXI_EXP_SRAM_1),
  .ARVALID_AXI_EXP_SRAM_1(ARVALID_AXI_EXP_SRAM_1),
  .ARREADY_AXI_EXP_SRAM_1(ARREADY_AXI_EXP_SRAM_1),
  .RID_AXI_EXP_SRAM_1(RID_AXI_EXP_SRAM_1),
  .RDATA_AXI_EXP_SRAM_1(RDATA_AXI_EXP_SRAM_1),
  .RRESP_AXI_EXP_SRAM_1(RRESP_AXI_EXP_SRAM_1),
  .RLAST_AXI_EXP_SRAM_1(RLAST_AXI_EXP_SRAM_1),
  .RVALID_AXI_EXP_SRAM_1(RVALID_AXI_EXP_SRAM_1),
  .RREADY_AXI_EXP_SRAM_1(RREADY_AXI_EXP_SRAM_1),
  
// Instance: u_amib_apb_group0, Port: APB_DMA

  .PADDR_APB_DMA(PADDR_APB_DMA),
  .PWDATA_APB_DMA(PWDATA_APB_DMA),
  .PWRITE_APB_DMA(PWRITE_APB_DMA),
  .PPROT_APB_DMA(PPROT_APB_DMA),
  .PSTRB_APB_DMA(PSTRB_APB_DMA),
  .PENABLE_APB_DMA(PENABLE_APB_DMA),
  .PSELx_APB_DMA(PSELx_APB_DMA),
  .PRDATA_APB_DMA(PRDATA_APB_DMA),
  .PSLVERR_APB_DMA(PSLVERR_APB_DMA),
  .PREADY_APB_DMA(PREADY_APB_DMA),
  
// Instance: u_amib_apb_group0, Port: APB_EXP

  .PADDR_APB_EXP(PADDR_APB_EXP),
  .PWDATA_APB_EXP(PWDATA_APB_EXP),
  .PWRITE_APB_EXP(PWRITE_APB_EXP),
  .PPROT_APB_EXP(PPROT_APB_EXP),
  .PSTRB_APB_EXP(PSTRB_APB_EXP),
  .PENABLE_APB_EXP(PENABLE_APB_EXP),
  .PSELx_APB_EXP(PSELx_APB_EXP),
  .PRDATA_APB_EXP(PRDATA_APB_EXP),
  .PSLVERR_APB_EXP(PSLVERR_APB_EXP),
  .PREADY_APB_EXP(PREADY_APB_EXP),
  
// Instance: u_asib_AXI_DMA_0, Port: AXI_DMA_0_s
  .AWID_AXI_DMA_0(AWID_AXI_DMA_0),
  .AWADDR_AXI_DMA_0(AWADDR_AXI_DMA_0),
  .AWLEN_AXI_DMA_0(AWLEN_AXI_DMA_0),
  .AWSIZE_AXI_DMA_0(AWSIZE_AXI_DMA_0),
  .AWBURST_AXI_DMA_0(AWBURST_AXI_DMA_0),
  .AWLOCK_AXI_DMA_0(AWLOCK_AXI_DMA_0),
  .AWCACHE_AXI_DMA_0(AWCACHE_AXI_DMA_0),
  .AWPROT_AXI_DMA_0(AWPROT_AXI_DMA_0),
  .AWVALID_AXI_DMA_0(AWVALID_AXI_DMA_0),
  .AWREADY_AXI_DMA_0(AWREADY_AXI_DMA_0),
  .WDATA_AXI_DMA_0(WDATA_AXI_DMA_0),
  .WSTRB_AXI_DMA_0(WSTRB_AXI_DMA_0),
  .WLAST_AXI_DMA_0(WLAST_AXI_DMA_0),
  .WVALID_AXI_DMA_0(WVALID_AXI_DMA_0),
  .WREADY_AXI_DMA_0(WREADY_AXI_DMA_0),
  .BID_AXI_DMA_0(BID_AXI_DMA_0),
  .BRESP_AXI_DMA_0(BRESP_AXI_DMA_0),
  .BVALID_AXI_DMA_0(BVALID_AXI_DMA_0),
  .BREADY_AXI_DMA_0(BREADY_AXI_DMA_0),
  .ARID_AXI_DMA_0(ARID_AXI_DMA_0),
  .ARADDR_AXI_DMA_0(ARADDR_AXI_DMA_0),
  .ARLEN_AXI_DMA_0(ARLEN_AXI_DMA_0),
  .ARSIZE_AXI_DMA_0(ARSIZE_AXI_DMA_0),
  .ARBURST_AXI_DMA_0(ARBURST_AXI_DMA_0),
  .ARLOCK_AXI_DMA_0(ARLOCK_AXI_DMA_0),
  .ARCACHE_AXI_DMA_0(ARCACHE_AXI_DMA_0),
  .ARPROT_AXI_DMA_0(ARPROT_AXI_DMA_0),
  .ARVALID_AXI_DMA_0(ARVALID_AXI_DMA_0),
  .ARREADY_AXI_DMA_0(ARREADY_AXI_DMA_0),
  .RID_AXI_DMA_0(RID_AXI_DMA_0),
  .RDATA_AXI_DMA_0(RDATA_AXI_DMA_0),
  .RRESP_AXI_DMA_0(RRESP_AXI_DMA_0),
  .RLAST_AXI_DMA_0(RLAST_AXI_DMA_0),
  .RVALID_AXI_DMA_0(RVALID_AXI_DMA_0),
  .RREADY_AXI_DMA_0(RREADY_AXI_DMA_0),
  
// Instance: u_asib_AXI_DMA_1, Port: AXI_DMA_1_s
  .AWID_AXI_DMA_1(AWID_AXI_DMA_1),
  .AWADDR_AXI_DMA_1(AWADDR_AXI_DMA_1),
  .AWLEN_AXI_DMA_1(AWLEN_AXI_DMA_1),
  .AWSIZE_AXI_DMA_1(AWSIZE_AXI_DMA_1),
  .AWBURST_AXI_DMA_1(AWBURST_AXI_DMA_1),
  .AWLOCK_AXI_DMA_1(AWLOCK_AXI_DMA_1),
  .AWCACHE_AXI_DMA_1(AWCACHE_AXI_DMA_1),
  .AWPROT_AXI_DMA_1(AWPROT_AXI_DMA_1),
  .AWVALID_AXI_DMA_1(AWVALID_AXI_DMA_1),
  .AWREADY_AXI_DMA_1(AWREADY_AXI_DMA_1),
  .WDATA_AXI_DMA_1(WDATA_AXI_DMA_1),
  .WSTRB_AXI_DMA_1(WSTRB_AXI_DMA_1),
  .WLAST_AXI_DMA_1(WLAST_AXI_DMA_1),
  .WVALID_AXI_DMA_1(WVALID_AXI_DMA_1),
  .WREADY_AXI_DMA_1(WREADY_AXI_DMA_1),
  .BID_AXI_DMA_1(BID_AXI_DMA_1),
  .BRESP_AXI_DMA_1(BRESP_AXI_DMA_1),
  .BVALID_AXI_DMA_1(BVALID_AXI_DMA_1),
  .BREADY_AXI_DMA_1(BREADY_AXI_DMA_1),
  .ARID_AXI_DMA_1(ARID_AXI_DMA_1),
  .ARADDR_AXI_DMA_1(ARADDR_AXI_DMA_1),
  .ARLEN_AXI_DMA_1(ARLEN_AXI_DMA_1),
  .ARSIZE_AXI_DMA_1(ARSIZE_AXI_DMA_1),
  .ARBURST_AXI_DMA_1(ARBURST_AXI_DMA_1),
  .ARLOCK_AXI_DMA_1(ARLOCK_AXI_DMA_1),
  .ARCACHE_AXI_DMA_1(ARCACHE_AXI_DMA_1),
  .ARPROT_AXI_DMA_1(ARPROT_AXI_DMA_1),
  .ARVALID_AXI_DMA_1(ARVALID_AXI_DMA_1),
  .ARREADY_AXI_DMA_1(ARREADY_AXI_DMA_1),
  .RID_AXI_DMA_1(RID_AXI_DMA_1),
  .RDATA_AXI_DMA_1(RDATA_AXI_DMA_1),
  .RRESP_AXI_DMA_1(RRESP_AXI_DMA_1),
  .RLAST_AXI_DMA_1(RLAST_AXI_DMA_1),
  .RVALID_AXI_DMA_1(RVALID_AXI_DMA_1),
  .RREADY_AXI_DMA_1(RREADY_AXI_DMA_1),
  
  .CSYSREQ_CD_exp(CSYSREQ_CD_exp),
  .CSYSACK_CD_exp(CSYSACK_CD_exp),
  .CACTIVE_CD_exp(CACTIVE_CD_exp),

// Instance: u_asib_AXI_EXP_SS, Port: AXI_EXP_SS_s
  .AWID_AXI_EXP_SS(AXI_EXP_SS_awid),
  .AWADDR_AXI_EXP_SS(AXI_EXP_SS_awaddr),
  .AWLEN_AXI_EXP_SS(AXI_EXP_SS_awlen),
  .AWSIZE_AXI_EXP_SS(AXI_EXP_SS_awsize),
  .AWBURST_AXI_EXP_SS(AXI_EXP_SS_awburst),
  .AWLOCK_AXI_EXP_SS(AXI_EXP_SS_awlock),
  .AWCACHE_AXI_EXP_SS(AXI_EXP_SS_awcache),
  .AWPROT_AXI_EXP_SS(AXI_EXP_SS_awprot),
  .AWVALID_AXI_EXP_SS(AXI_EXP_SS_awvalid),
  .AWREADY_AXI_EXP_SS(AXI_EXP_SS_awready),
  .WDATA_AXI_EXP_SS(AXI_EXP_SS_wdata),
  .WSTRB_AXI_EXP_SS(AXI_EXP_SS_wstrb),
  .WLAST_AXI_EXP_SS(AXI_EXP_SS_wlast),
  .WVALID_AXI_EXP_SS(AXI_EXP_SS_wvalid),
  .WREADY_AXI_EXP_SS(AXI_EXP_SS_wready),
  .BID_AXI_EXP_SS(AXI_EXP_SS_bid),
  .BRESP_AXI_EXP_SS(AXI_EXP_SS_bresp),
  .BVALID_AXI_EXP_SS(AXI_EXP_SS_bvalid),
  .BREADY_AXI_EXP_SS(AXI_EXP_SS_bready),
  .ARID_AXI_EXP_SS(AXI_EXP_SS_arid),
  .ARADDR_AXI_EXP_SS(AXI_EXP_SS_araddr),
  .ARLEN_AXI_EXP_SS(AXI_EXP_SS_arlen),
  .ARSIZE_AXI_EXP_SS(AXI_EXP_SS_arsize),
  .ARBURST_AXI_EXP_SS(AXI_EXP_SS_arburst),
  .ARLOCK_AXI_EXP_SS(AXI_EXP_SS_arlock),
  .ARCACHE_AXI_EXP_SS(AXI_EXP_SS_arcache),
  .ARPROT_AXI_EXP_SS(AXI_EXP_SS_arprot),
  .ARVALID_AXI_EXP_SS(AXI_EXP_SS_arvalid),
  .ARREADY_AXI_EXP_SS(AXI_EXP_SS_arready),
  .RID_AXI_EXP_SS(AXI_EXP_SS_rid),
  .RDATA_AXI_EXP_SS(AXI_EXP_SS_rdata),
  .RRESP_AXI_EXP_SS(AXI_EXP_SS_rresp),
  .RLAST_AXI_EXP_SS(AXI_EXP_SS_rlast),
  .RVALID_AXI_EXP_SS(AXI_EXP_SS_rvalid),
  .RREADY_AXI_EXP_SS(AXI_EXP_SS_rready),

  .AWID_AXI_SYS(AXI_SYS_awid),
  .AWADDR_AXI_SYS(AXI_SYS_awaddr),
  .AWLEN_AXI_SYS(AXI_SYS_awlen),
  .AWSIZE_AXI_SYS(AXI_SYS_awsize),
  .AWBURST_AXI_SYS(AXI_SYS_awburst),
  .AWLOCK_AXI_SYS(AXI_SYS_awlock),
  .AWCACHE_AXI_SYS(AXI_SYS_awcache),
  .AWPROT_AXI_SYS(AXI_SYS_awprot),
  .AWVALID_AXI_SYS(AXI_SYS_awvalid),
  .AWREADY_AXI_SYS(AXI_SYS_awready),
  .WDATA_AXI_SYS(AXI_SYS_wdata),
  .WSTRB_AXI_SYS(AXI_SYS_wstrb),
  .WLAST_AXI_SYS(AXI_SYS_wlast),
  .WVALID_AXI_SYS(AXI_SYS_wvalid),
  .WREADY_AXI_SYS(AXI_SYS_wready),
  .BID_AXI_SYS(AXI_SYS_bid),
  .BRESP_AXI_SYS(AXI_SYS_bresp),
  .BVALID_AXI_SYS(AXI_SYS_bvalid),
  .BREADY_AXI_SYS(AXI_SYS_bready),
  .ARID_AXI_SYS(AXI_SYS_arid),
  .ARADDR_AXI_SYS(AXI_SYS_araddr),
  .ARLEN_AXI_SYS(AXI_SYS_arlen),
  .ARSIZE_AXI_SYS(AXI_SYS_arsize),
  .ARBURST_AXI_SYS(AXI_SYS_arburst),
  .ARLOCK_AXI_SYS(AXI_SYS_arlock),
  .ARCACHE_AXI_SYS(AXI_SYS_arcache),
  .ARPROT_AXI_SYS(AXI_SYS_arprot),
  .ARVALID_AXI_SYS(AXI_SYS_arvalid),
  .ARREADY_AXI_SYS(AXI_SYS_arready),
  .RID_AXI_SYS(AXI_SYS_rid),
  .RDATA_AXI_SYS(AXI_SYS_rdata),
  .RRESP_AXI_SYS(AXI_SYS_rresp),
  .RLAST_AXI_SYS(AXI_SYS_rlast),
  .RVALID_AXI_SYS(AXI_SYS_rvalid),
  .RREADY_AXI_SYS(AXI_SYS_rready),

// Instance: u_cd_sys, Port: cd_sys
  .CSYSREQ_CD_sys(CSYSREQ_CD_sys),
  .CSYSACK_CD_sys(CSYSACK_CD_sys),
  .CACTIVE_CD_sys(CACTIVE_CD_sys),


//  Non-bus signals
  .expclk(exp_clk),
  .expclken(exp_clken),
  .expresetn(expresetn),
  .sysclk(sys_clk),
  .sysresetn(resetn)
);

endmodule