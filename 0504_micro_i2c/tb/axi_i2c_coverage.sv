`ifndef AXI_I2C_COVERAGE_SV
`define AXI_I2C_COVERAGE_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "axi_i2c_seq_item.sv"

class axi_i2c_coverage extends uvm_subscriber #(axi_i2c_seq_item);
    `uvm_component_utils(axi_i2c_coverage)

    axi_i2c_seq_item tx;

    covergroup axi_i2c_cg;
        cp_scn: coverpoint tx.SCN_KIND {
            bins basic_write = {SCN_BASIC_WRITE};
            bins alt_wr_rd = {SCN_ALT_WR_RD};
            bins bad_addr = {SCN_BAD_ADDR};
        }

        cp_rw: coverpoint tx.RW_MODE {
            bins wr = {AXI_I2C_WRITE}; bins rd = {AXI_I2C_READ};
        }

        cp_addr_type: coverpoint (tx.SLAVE_ADDR == 7'h12) {
            bins good_addr = {1'b1}; bins bad_addr = {1'b0};
        }

        cp_result: coverpoint (tx.SR_DONE &&
                           ((tx.SCN_KIND == SCN_BAD_ADDR) ?
                            (~tx.S_RX_DONE && ~tx.S_TX_DONE) : 1'b1)) {
            bins pass = {1'b1}; bins fail = {1'b0};
        }

        cx_scn_rw: cross cp_scn, cp_rw;
    endgroup


    function new(string name = "axi_i2c_coverage", uvm_component parent = null);
        super.new(name, parent);
        axi_i2c_cg = new();
    endfunction

    function void write(axi_i2c_seq_item t);
        tx = t;
        axi_i2c_cg.sample();
    endfunction

endclass

`endif
