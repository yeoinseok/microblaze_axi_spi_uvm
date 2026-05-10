interface axi_i2c_interface (
    input logic ACLK,
    input logic ARESETn
);

    // AXI-Lite
    logic [31:0] AWADDR;
    logic [ 2:0] AWPROT;
    logic        AWVALID;
    logic        AWREADY;

    logic [31:0] WDATA;
    logic [ 3:0] WSTRB;
    logic        WVALID;
    logic        WREADY;

    logic [ 1:0] BRESP;
    logic        BVALID;
    logic        BREADY;

    logic [31:0] ARADDR;
    logic [ 2:0] ARPROT;
    logic        ARVALID;
    logic        ARREADY;

    logic [31:0] RDATA;
    logic [ 1:0] RRESP;
    logic        RVALID;
    logic        RREADY;

    // DUT observe signals
    logic [ 7:0] S_RX_DATA;
    logic        S_RX_DONE;
    logic        S_TX_DONE;
    logic        SCL;

    clocking drv_cb @(posedge ACLK);
        default input #1step output #0;
        output AWADDR, AWPROT, AWVALID;
        input AWREADY;
        output WDATA, WSTRB, WVALID;
        input WREADY;
        input BRESP, BVALID;
        output BREADY;
        output ARADDR, ARPROT, ARVALID;
        input ARREADY;
        input RDATA, RRESP, RVALID;
        output RREADY;
    endclocking

    clocking mon_cb @(posedge ACLK);
        default input #1step;
        input AWADDR, AWPROT, AWVALID, AWREADY;
        input WDATA, WSTRB, WVALID, WREADY;
        input BRESP, BVALID, BREADY;
        input ARADDR, ARPROT, ARVALID, ARREADY;
        input RDATA, RRESP, RVALID, RREADY;
        input S_RX_DATA, S_RX_DONE, S_TX_DONE, SCL;
    endclocking

    modport mp_drv(clocking drv_cb, input ACLK, input ARESETn);
    modport mp_mon(clocking mon_cb, input ACLK, input ARESETn);

endinterface
