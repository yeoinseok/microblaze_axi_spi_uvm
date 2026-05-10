`ifndef AXI_I2C_MONITOR_SV
`define AXI_I2C_MONITOR_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "axi_i2c_seq_item.sv"

class axi_i2c_monitor extends uvm_component;
    `uvm_component_utils(axi_i2c_monitor)

    uvm_analysis_port #(axi_i2c_seq_item)        ap;
    virtual axi_i2c_interface                    vif;

    // Shadow regs (AXI slave register mirror)
    logic                                 [31:0] SH_CR;
    logic                                 [31:0] SH_CLK_DIV;
    logic                                 [31:0] SH_TX_DATA;

    // Write channel pairing
    bit                                          aw_seen,      w_seen;
    logic                                 [31:0] awaddr_q,     wdata_q;

    // Read channel tracking
    bit                                          ar_pending;
    logic                                 [31:0] araddr_q;

    // Pending command context
    bit                                          cmd_pending;
    axi_i2c_rw_e                                 pend_rw;
    axi_i2c_scn_e                                pend_scn;
    logic                                 [ 6:0] pend_addr;
    logic                                 [ 7:0] pend_clk_div;
    logic                                 [15:0] pend_tx_data;

    function new(string name = "axi_i2c_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual axi_i2c_interface)::get(
                this, "", "vif", vif
            )) begin
            `uvm_fatal(get_type_name(), "uvm_config_db get(vif) failed")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        SH_CR       = '0;
        SH_CLK_DIV  = '0;
        SH_TX_DATA  = '0;

        aw_seen     = 1'b0;
        w_seen      = 1'b0;
        ar_pending  = 1'b0;
        cmd_pending = 1'b0;
        pend_scn    = SCN_BASIC_WRITE;

        forever begin
            @(vif.mon_cb);

            // AXI Write capture
            if (vif.mon_cb.AWVALID && vif.mon_cb.AWREADY) begin
                awaddr_q = vif.mon_cb.AWADDR;
                aw_seen  = 1'b1;
            end

            if (vif.mon_cb.WVALID && vif.mon_cb.WREADY) begin
                wdata_q = vif.mon_cb.WDATA;
                w_seen  = 1'b1;
            end

            if (aw_seen && w_seen) begin
                apply_reg_write(awaddr_q, wdata_q);
                aw_seen = 1'b0;
                w_seen  = 1'b0;
            end

            // AXI Read capture
            if (vif.mon_cb.ARVALID && vif.mon_cb.ARREADY) begin
                araddr_q   = vif.mon_cb.ARADDR;
                ar_pending = 1'b1;
            end

            if (ar_pending && vif.mon_cb.RVALID && vif.mon_cb.RREADY) begin
                process_reg_read(araddr_q, vif.mon_cb.RDATA);
                ar_pending = 1'b0;
            end
        end
    endtask

    function void apply_reg_write(input logic [31:0] addr,
                                  input logic [31:0] data);
        case (addr[3:2])
            2'h0: begin
                SH_CR = data;

                if (data[0]) begin
                    cmd_pending = 1'b1;
                    pend_rw = axi_i2c_rw_e'(data[1]);
                    pend_addr = data[13:7];
                    pend_clk_div = SH_CLK_DIV[7:0];
                    pend_tx_data = SH_TX_DATA[15:0];
                    pend_scn     = axi_i2c_scn_e'(data[23:16]); // scenario tag from driver
                end
            end
            2'h1: SH_CLK_DIV = data;
            2'h2: SH_TX_DATA = data;
            default: ;
        endcase
    endfunction

    function void process_reg_read(input logic [31:0] addr,
                                   input logic [31:0] data);
        axi_i2c_seq_item tx;

        if ((addr[3:2] == 2'h3) && cmd_pending && data[16]) begin
            tx            = axi_i2c_seq_item::type_id::create("mon_tx");

            tx.START      = 1'b1;
            tx.RW_MODE    = pend_rw;
            tx.SLAVE_ADDR = pend_addr;
            tx.CLK_DIV    = pend_clk_div;
            tx.TX_DATA    = pend_tx_data;
            tx.SCN_KIND   = pend_scn;

            tx.SR_RX_DATA = data[15:0];
            tx.SR_DONE    = data[16];
            tx.SR_BUSY    = data[17];

            tx.S_RX_DATA  = vif.mon_cb.S_RX_DATA;
            tx.S_RX_DONE  = vif.mon_cb.S_RX_DONE;
            tx.S_TX_DONE  = vif.mon_cb.S_TX_DONE;

            ap.write(tx);
            cmd_pending = 1'b0;
        end
    endfunction

endclass

`endif
