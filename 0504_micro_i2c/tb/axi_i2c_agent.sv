`ifndef AXI_I2C_AGENT_SV
`define AXI_I2C_AGENT_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "axi_i2c_seq_item.sv"

class axi_i2c_agent extends uvm_agent;
    `uvm_component_utils(axi_i2c_agent)

    axi_i2c_driver drv;
    axi_i2c_monitor mon;
    uvm_sequencer #(axi_i2c_seq_item) sqr;

    function new(string name = "axi_i2c_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        drv = axi_i2c_driver::type_id::create("drv", this);
        mon = axi_i2c_monitor::type_id::create("mon", this);
        sqr = uvm_sequencer#(axi_i2c_seq_item)::type_id::create("sqr", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass

`endif
