
module trickbox(
    input  wire     SYSCLK,
    input  wire     NRST,

    // AXI Trickbox output port 
    output wire         AXI_EXP_SS_awid,
    output wire  [31:0] AXI_EXP_SS_awaddr,
    output wire  [7:0]  AXI_EXP_SS_awlen,
    output wire  [2:0]  AXI_EXP_SS_awsize,
    output wire  [1:0]  AXI_EXP_SS_awburst,
    output wire         AXI_EXP_SS_awlock,
    output wire  [3:0]  AXI_EXP_SS_awcache,
    output wire  [2:0]  AXI_EXP_SS_awprot,
    output wire         AXI_EXP_SS_awvalid,
    input  wire         AXI_EXP_SS_awready,
    output wire  [63:0] AXI_EXP_SS_wdata,
    output wire  [7:0]  AXI_EXP_SS_wstrb,
    output wire         AXI_EXP_SS_wlast,
    output wire         AXI_EXP_SS_wvalid,
    input  wire         AXI_EXP_SS_wready,
    input  wire         AXI_EXP_SS_bid,
    input  wire [1:0]   AXI_EXP_SS_bresp,
    input  wire         AXI_EXP_SS_bvalid,
    output wire         AXI_EXP_SS_bready,
    output wire         AXI_EXP_SS_arid,
    output wire  [31:0] AXI_EXP_SS_araddr,
    output wire  [7:0]  AXI_EXP_SS_arlen,
    output wire  [2:0]  AXI_EXP_SS_arsize,
    output wire  [1:0]  AXI_EXP_SS_arburst,
    output wire         AXI_EXP_SS_arlock,
    output wire  [3:0]  AXI_EXP_SS_arcache,
    output wire  [2:0]  AXI_EXP_SS_arprot,
    output wire         AXI_EXP_SS_arvalid,
    input  wire         AXI_EXP_SS_arready,
    input  wire         AXI_EXP_SS_rid,
    input  wire [63:0]  AXI_EXP_SS_rdata,
    input  wire [1:0]   AXI_EXP_SS_rresp,
    input  wire         AXI_EXP_SS_rlast,
    input  wire         AXI_EXP_SS_rvalid,
    output wire         AXI_EXP_SS_rready
);


endmodule