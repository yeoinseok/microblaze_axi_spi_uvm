`include "uvm_macros.svh"
import uvm_pkg::*;

`include "axi_i2c_interface.sv"
`include "axi_i2c_seq_item.sv"
`include "axi_i2c_sequence.sv"
`include "axi_i2c_driver.sv"
`include "axi_i2c_monitor.sv"
`include "axi_i2c_agent.sv"
`include "axi_i2c_scoreboard.sv"
`include "axi_i2c_coverage.sv"
`include "axi_i2c_env.sv"
`include "axi_i2c_test.sv"

module tb_axi_i2c;

    logic ACLK;
    logic ARESETn;

    always #5 ACLK = ~ACLK;

    axi_i2c_interface axi_if (
        .ACLK   (ACLK),
        .ARESETn(ARESETn)
    );

    // DUT: MicroBlaze 제거한 top_i2c
    top_i2c dut (
        .clk  (ACLK),
        .reset(~ARESETn),

        // AXI-Lite
        .s_axi_awaddr (axi_if.AWADDR[3:0]),
        .s_axi_awprot (axi_if.AWPROT),
        .s_axi_awvalid(axi_if.AWVALID),
        .s_axi_awready(axi_if.AWREADY),

        .s_axi_wdata (axi_if.WDATA),
        .s_axi_wstrb (axi_if.WSTRB),
        .s_axi_wvalid(axi_if.WVALID),
        .s_axi_wready(axi_if.WREADY),

        .s_axi_bresp (axi_if.BRESP),
        .s_axi_bvalid(axi_if.BVALID),
        .s_axi_bready(axi_if.BREADY),

        .s_axi_araddr (axi_if.ARADDR[3:0]),
        .s_axi_arprot (axi_if.ARPROT),
        .s_axi_arvalid(axi_if.ARVALID),
        .s_axi_arready(axi_if.ARREADY),

        .s_axi_rdata (axi_if.RDATA),
        .s_axi_rresp (axi_if.RRESP),
        .s_axi_rvalid(axi_if.RVALID),
        .s_axi_rready(axi_if.RREADY),

        // Monitor outputs
        .s_rx_data(axi_if.S_RX_DATA),
        .s_rx_done(axi_if.S_RX_DONE),
        .s_tx_done(axi_if.S_TX_DONE),
        .scl      (axi_if.SCL)
    );

    initial begin
        ACLK    = 1'b0;
        ARESETn = 1'b0;
        repeat (10) @(posedge ACLK);
        ARESETn = 1'b1;
    end

    initial begin
        uvm_config_db#(virtual axi_i2c_interface)::set(null, "*", "vif",
                                                       axi_if);
        run_test();
    end

    initial begin
        $fsdbDumpfile("axi_i2c_sim.fsdb");
        $fsdbDumpvars(0, tb_axi_i2c, "+all");
    end

endmodule
