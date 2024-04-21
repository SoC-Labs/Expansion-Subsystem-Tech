`timescale 1ns/1ps
module expansion_subsystem_tb;

// Clock and Reset Signals
wire    SYSCLK;
wire    EXPCLK;
wire    NRST;
wire    EXP_NRST;

// Clock Control Signals
wire    CSYSREQ_CD_sys;
wire    CSYSACK_CD_sys;
wire    CACTIVE_CD_sys;
wire    CSYSREQ_CD_exp;
wire    CSYSACK_CD_exp;
wire    CACTIVE_CD_exp;


reg [31:0] timer;
initial begin 
    #500 timer <= 32'd0;
end
clkreset u_clkreset(
    .SYSCLK(SYSCLK),
    .EXPCLK(EXPCLK),
    .NRST(NRST),
    .EXP_NRST(EXP_NRST)
);

clk_ctrl u_clk_ctrl(
    .SYSCLK(SYSCLK),
    .NRST(NRST),
    .EXPCLK(EXPCLK),
    .EXP_NRST(EXP_NRST),

    .CSYSREQ_CD_sys(CSYSREQ_CD_sys),
    .CSYSACK_CD_sys(CSYSACK_CD_sys),
    .CACTIVE_CD_sys(CACTIVE_CD_sys),

    .CSYSREQ_CD_exp(CSYSREQ_CD_exp),
    .CSYSACK_CD_exp(CSYSACK_CD_exp),
    .CACTIVE_CD_exp(CACTIVE_CD_exp)
);

// AXI EXP SS
wire            AXI_EXP_SS_awid;
wire  [31:0]    AXI_EXP_SS_awaddr;
wire  [7:0]     AXI_EXP_SS_awlen;
wire  [2:0]     AXI_EXP_SS_awsize;
wire  [1:0]     AXI_EXP_SS_awburst;
wire            AXI_EXP_SS_awlock;
wire  [3:0]     AXI_EXP_SS_awcache;
wire  [2:0]     AXI_EXP_SS_awprot;
wire            AXI_EXP_SS_awvalid;
wire            AXI_EXP_SS_awready;
wire  [63:0]    AXI_EXP_SS_wdata;
wire  [7:0]     AXI_EXP_SS_wstrb;
wire            AXI_EXP_SS_wlast;
wire            AXI_EXP_SS_wvalid;
wire            AXI_EXP_SS_wready;
wire            AXI_EXP_SS_bid;
wire [1:0]      AXI_EXP_SS_bresp;
wire            AXI_EXP_SS_bvalid;
wire            AXI_EXP_SS_bready;
wire            AXI_EXP_SS_arid;
wire  [31:0]    AXI_EXP_SS_araddr;
wire  [7:0]     AXI_EXP_SS_arlen;
wire  [2:0]     AXI_EXP_SS_arsize;
wire  [1:0]     AXI_EXP_SS_arburst;
wire            AXI_EXP_SS_arlock;
wire  [3:0]     AXI_EXP_SS_arcache;
wire  [2:0]     AXI_EXP_SS_arprot;
wire            AXI_EXP_SS_arvalid;
wire            AXI_EXP_SS_arready;
wire            AXI_EXP_SS_rid;
wire [63:0]     AXI_EXP_SS_rdata;
wire [1:0]      AXI_EXP_SS_rresp;
wire            AXI_EXP_SS_rlast;
wire            AXI_EXP_SS_rvalid;
wire            AXI_EXP_SS_rready;

// AXI System output port
wire [1:0]      AXI_SYS_awid;
wire [31:0]     AXI_SYS_awaddr;
wire [7:0]      AXI_SYS_awlen;
wire [2:0]      AXI_SYS_awsize;
wire [1:0]      AXI_SYS_awburst;
wire            AXI_SYS_awlock;
wire [3:0]      AXI_SYS_awcache;
wire [2:0]      AXI_SYS_awprot;
wire            AXI_SYS_awvalid;
wire            AXI_SYS_awready;
wire [63:0]     AXI_SYS_wdata;
wire [7:0]      AXI_SYS_wstrb;
wire            AXI_SYS_wlast;
wire            AXI_SYS_wvalid;
wire            AXI_SYS_wready;
wire  [1:0]     AXI_SYS_bid;
wire  [1:0]     AXI_SYS_bresp;
wire            AXI_SYS_bvalid;
wire            AXI_SYS_bready;
wire [1:0]      AXI_SYS_arid;
wire [31:0]     AXI_SYS_araddr;
wire [7:0]      AXI_SYS_arlen;
wire [2:0]      AXI_SYS_arsize;
wire [1:0]      AXI_SYS_arburst;
wire            AXI_SYS_arlock;
wire [3:0]      AXI_SYS_arcache;
wire [2:0]      AXI_SYS_arprot;
wire            AXI_SYS_arvalid;
wire            AXI_SYS_arready;
wire  [1:0]     AXI_SYS_rid;
wire  [63:0]    AXI_SYS_rdata;
wire  [1:0]     AXI_SYS_rresp;
wire            AXI_SYS_rlast;
wire            AXI_SYS_rvalid;
wire            AXI_SYS_rready;


expansion_subsystem_wrapper u_expansion_subsystem_wrapper(
    .sys_clk(SYSCLK),
    .resetn(NRST),
    .exp_clk(EXPCLK),
    .exp_clken(1'b1),
    .expresetn(EXP_NRST),

    .CSYSREQ_CD_sys(CSYSREQ_CD_sys),
    .CSYSACK_CD_sys(CSYSACK_CD_sys),
    .CACTIVE_CD_sys(CACTIVE_CD_sys),

    .CSYSREQ_CD_exp(CSYSREQ_CD_exp),
    .CSYSACK_CD_exp(CSYSACK_CD_exp),
    .CACTIVE_CD_exp(CACTIVE_CD_exp),

    .AXI_EXP_SS_awid(AXI_EXP_SS_awid),
    .AXI_EXP_SS_awaddr(AXI_EXP_SS_awaddr),
    .AXI_EXP_SS_awlen(AXI_EXP_SS_awlen),
    .AXI_EXP_SS_awsize(AXI_EXP_SS_awsize),
    .AXI_EXP_SS_awburst(AXI_EXP_SS_awburst),
    .AXI_EXP_SS_awlock(AXI_EXP_SS_awlock),
    .AXI_EXP_SS_awcache(AXI_EXP_SS_awcache),
    .AXI_EXP_SS_awprot(AXI_EXP_SS_awprot),
    .AXI_EXP_SS_awvalid(AXI_EXP_SS_awvalid),
    .AXI_EXP_SS_awready(AXI_EXP_SS_awready),
    .AXI_EXP_SS_wdata(AXI_EXP_SS_wdata),
    .AXI_EXP_SS_wstrb(AXI_EXP_SS_wstrb),
    .AXI_EXP_SS_wlast(AXI_EXP_SS_wlast),
    .AXI_EXP_SS_wvalid(AXI_EXP_SS_wvalid),
    .AXI_EXP_SS_wready(AXI_EXP_SS_wready),
    .AXI_EXP_SS_bid(AXI_EXP_SS_bid),
    .AXI_EXP_SS_bresp(AXI_EXP_SS_bresp),
    .AXI_EXP_SS_bvalid(AXI_EXP_SS_bvalid),
    .AXI_EXP_SS_bready(AXI_EXP_SS_bready),
    .AXI_EXP_SS_arid(AXI_EXP_SS_arid),
    .AXI_EXP_SS_araddr(AXI_EXP_SS_araddr),
    .AXI_EXP_SS_arlen(AXI_EXP_SS_arlen),
    .AXI_EXP_SS_arsize(AXI_EXP_SS_arsize),
    .AXI_EXP_SS_arburst(AXI_EXP_SS_arburst),
    .AXI_EXP_SS_arlock(AXI_EXP_SS_arlock),
    .AXI_EXP_SS_arcache(AXI_EXP_SS_arcache),
    .AXI_EXP_SS_arprot(AXI_EXP_SS_arprot),
    .AXI_EXP_SS_arvalid(AXI_EXP_SS_arvalid),
    .AXI_EXP_SS_arready(AXI_EXP_SS_arready),
    .AXI_EXP_SS_rid(AXI_EXP_SS_rid),
    .AXI_EXP_SS_rdata(AXI_EXP_SS_rdata),
    .AXI_EXP_SS_rresp(AXI_EXP_SS_rresp),
    .AXI_EXP_SS_rlast(AXI_EXP_SS_rlast),
    .AXI_EXP_SS_rvalid(AXI_EXP_SS_rvalid),
    .AXI_EXP_SS_rready(AXI_EXP_SS_rready),

    .AXI_SYS_awid(AXI_SYS_awid),
    .AXI_SYS_awaddr(AXI_SYS_awaddr),
    .AXI_SYS_awlen(AXI_SYS_awlen),
    .AXI_SYS_awsize(AXI_SYS_awsize),
    .AXI_SYS_awburst(AXI_SYS_awburst),
    .AXI_SYS_awlock(AXI_SYS_awlock),
    .AXI_SYS_awcache(AXI_SYS_awcache),
    .AXI_SYS_awprot(AXI_SYS_awprot),
    .AXI_SYS_awvalid(AXI_SYS_awvalid),
    .AXI_SYS_awready(AXI_SYS_awready),
    .AXI_SYS_wdata(AXI_SYS_wdata),
    .AXI_SYS_wstrb(AXI_SYS_wstrb),
    .AXI_SYS_wlast(AXI_SYS_wlast),
    .AXI_SYS_wvalid(AXI_SYS_wvalid),
    .AXI_SYS_wready(AXI_SYS_wready),
    .AXI_SYS_bid(AXI_SYS_bid),
    .AXI_SYS_bresp(AXI_SYS_bresp),
    .AXI_SYS_bvalid(AXI_SYS_bvalid),
    .AXI_SYS_bready(AXI_SYS_bready),
    .AXI_SYS_arid(AXI_SYS_arid),
    .AXI_SYS_araddr(AXI_SYS_araddr),
    .AXI_SYS_arlen(AXI_SYS_arlen),
    .AXI_SYS_arsize(AXI_SYS_arsize),
    .AXI_SYS_arburst(AXI_SYS_arburst),
    .AXI_SYS_arlock(AXI_SYS_arlock),
    .AXI_SYS_arcache(AXI_SYS_arcache),
    .AXI_SYS_arprot(AXI_SYS_arprot),
    .AXI_SYS_arvalid(AXI_SYS_arvalid),
    .AXI_SYS_arready(AXI_SYS_arready),
    .AXI_SYS_rid(AXI_SYS_rid),
    .AXI_SYS_rdata(AXI_SYS_rdata),
    .AXI_SYS_rresp(AXI_SYS_rresp),
    .AXI_SYS_rlast(AXI_SYS_rlast),
    .AXI_SYS_rvalid(AXI_SYS_rvalid),
    .AXI_SYS_rready(AXI_SYS_rready),

    .irq_dma_channel(),
    .irq_dma_comb_nonsec()
);

trickbox u_trickbox(
    .SYSCLK(SYSCLK),
    .NRST(NRST),
    .AXI_EXP_SS_awid(AXI_EXP_SS_awid),
    .AXI_EXP_SS_awaddr(AXI_EXP_SS_awaddr),
    .AXI_EXP_SS_awlen(AXI_EXP_SS_awlen),
    .AXI_EXP_SS_awsize(AXI_EXP_SS_awsize),
    .AXI_EXP_SS_awburst(AXI_EXP_SS_awburst),
    .AXI_EXP_SS_awlock(AXI_EXP_SS_awlock),
    .AXI_EXP_SS_awcache(AXI_EXP_SS_awcache),
    .AXI_EXP_SS_awprot(AXI_EXP_SS_awprot),
    .AXI_EXP_SS_awvalid(AXI_EXP_SS_awvalid),
    .AXI_EXP_SS_awready(AXI_EXP_SS_awready),
    .AXI_EXP_SS_wdata(AXI_EXP_SS_wdata),
    .AXI_EXP_SS_wstrb(AXI_EXP_SS_wstrb),
    .AXI_EXP_SS_wlast(AXI_EXP_SS_wlast),
    .AXI_EXP_SS_wvalid(AXI_EXP_SS_wvalid),
    .AXI_EXP_SS_wready(AXI_EXP_SS_wready),
    .AXI_EXP_SS_bid(AXI_EXP_SS_bid),
    .AXI_EXP_SS_bresp(AXI_EXP_SS_bresp),
    .AXI_EXP_SS_bvalid(AXI_EXP_SS_bvalid),
    .AXI_EXP_SS_bready(AXI_EXP_SS_bready),
    .AXI_EXP_SS_arid(AXI_EXP_SS_arid),
    .AXI_EXP_SS_araddr(AXI_EXP_SS_araddr),
    .AXI_EXP_SS_arlen(AXI_EXP_SS_arlen),
    .AXI_EXP_SS_arsize(AXI_EXP_SS_arsize),
    .AXI_EXP_SS_arburst(AXI_EXP_SS_arburst),
    .AXI_EXP_SS_arlock(AXI_EXP_SS_arlock),
    .AXI_EXP_SS_arcache(AXI_EXP_SS_arcache),
    .AXI_EXP_SS_arprot(AXI_EXP_SS_arprot),
    .AXI_EXP_SS_arvalid(AXI_EXP_SS_arvalid),
    .AXI_EXP_SS_arready(AXI_EXP_SS_arready),
    .AXI_EXP_SS_rid(AXI_EXP_SS_rid),
    .AXI_EXP_SS_rdata(AXI_EXP_SS_rdata),
    .AXI_EXP_SS_rresp(AXI_EXP_SS_rresp),
    .AXI_EXP_SS_rlast(AXI_EXP_SS_rlast),
    .AXI_EXP_SS_rvalid(AXI_EXP_SS_rvalid),
    .AXI_EXP_SS_rready(AXI_EXP_SS_rready)
);

endmodule