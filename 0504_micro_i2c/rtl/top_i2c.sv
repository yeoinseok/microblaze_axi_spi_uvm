`timescale 1ns / 1ps

module top_i2c (
    input logic clk,
    input logic reset,

    // =============================================
    //  AXI-Lite Interface (UVM Driver가 여기에 연결)
    // =============================================
    // Write Address Channel
    input  logic [ 3:0] s_axi_awaddr,
    input  logic [ 2:0] s_axi_awprot,
    input  logic        s_axi_awvalid,
    output logic        s_axi_awready,
    // Write Data Channel
    input  logic [31:0] s_axi_wdata,
    input  logic [ 3:0] s_axi_wstrb,
    input  logic        s_axi_wvalid,
    output logic        s_axi_wready,
    // Write Response Channel
    output logic [ 1:0] s_axi_bresp,
    output logic        s_axi_bvalid,
    input  logic        s_axi_bready,
    // Read Address Channel
    input  logic [ 3:0] s_axi_araddr,
    input  logic [ 2:0] s_axi_arprot,
    input  logic        s_axi_arvalid,
    output logic        s_axi_arready,
    // Read Data Channel
    output logic [31:0] s_axi_rdata,
    output logic [ 1:0] s_axi_rresp,
    output logic        s_axi_rvalid,
    input  logic        s_axi_rready,


    output logic [7:0] s_rx_data,
    output logic       s_rx_done,
    output logic       s_tx_done,


    output logic scl
);

    // ─── Internal I2C Bus ───
    wire sda;
    pullup (sda);

    axi_i2c_v1_0 #(
        .C_S00_AXI_DATA_WIDTH(32),
        .C_S00_AXI_ADDR_WIDTH(4)
    ) U_AXI_I2C_BRIDGE (
        .s00_axi_aclk   (clk),
        .s00_axi_aresetn(~reset),         // bridge: active-low reset
        // Write Address
        .s00_axi_awaddr (s_axi_awaddr),
        .s00_axi_awprot (s_axi_awprot),
        .s00_axi_awvalid(s_axi_awvalid),
        .s00_axi_awready(s_axi_awready),
        // Write Data
        .s00_axi_wdata  (s_axi_wdata),
        .s00_axi_wstrb  (s_axi_wstrb),
        .s00_axi_wvalid (s_axi_wvalid),
        .s00_axi_wready (s_axi_wready),
        // Write Response
        .s00_axi_bresp  (s_axi_bresp),
        .s00_axi_bvalid (s_axi_bvalid),
        .s00_axi_bready (s_axi_bready),
        // Read Address
        .s00_axi_araddr (s_axi_araddr),
        .s00_axi_arprot (s_axi_arprot),
        .s00_axi_arvalid(s_axi_arvalid),
        .s00_axi_arready(s_axi_arready),
        // Read Data
        .s00_axi_rdata  (s_axi_rdata),
        .s00_axi_rresp  (s_axi_rresp),
        .s00_axi_rvalid (s_axi_rvalid),
        .s00_axi_rready (s_axi_rready),
        // I2C
        .scl            (scl),
        .sda            (sda)
    );

    i2c_slave_top U_I2C_SLAVE (
        .clk(clk),
        .reset(reset),
        .slave_addr(7'h12),  // 고정 슬레이브 주소
        .tx_data(8'hA5),  // Read 시 슬레이브가 보내줄 데이터
        .rx_data(s_rx_data),  // Write 시 슬레이브가 수신한 데이터
        .rx_done(s_rx_done),
        .tx_done(s_tx_done),
        .scl(scl),
        .sda(sda)
    );

endmodule
