`ifndef AXI_I2C_DRIVER_SV
`define AXI_I2C_DRIVER_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "axi_i2c_seq_item.sv"

class axi_i2c_driver extends uvm_driver #(axi_i2c_seq_item);
    `uvm_component_utils(axi_i2c_driver)

    virtual axi_i2c_interface vif;

    localparam logic [31:0] REG_CR = 32'h0000_0000;  // slv_reg0
    localparam logic [31:0] REG_CLK_DIV = 32'h0000_0004;  // slv_reg1
    localparam logic [31:0] REG_TX_DATA = 32'h0000_0008;  // slv_reg2
    localparam logic [31:0] REG_SR = 32'h0000_000C;  // slv_reg3

    function new(string name = "axi_i2c_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi_i2c_interface)::get(
                this, "", "vif", vif
            )) begin
            `uvm_fatal(get_type_name(), "uvm_config_db get(vif) failed")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_bus_init();
        wait (vif.ARESETn == 1'b1);
        `uvm_info(get_type_name(),
                  "ARESETn deassert 확인, 트랜잭션 시작", UVM_MEDIUM)

        forever begin
            axi_i2c_seq_item tx;
            logic [31:0] sr_word;
            logic [31:0] cr_word;

            seq_item_port.get_next_item(tx);

            // 1) Program registers
            axi_write(REG_CLK_DIV, {24'h0, tx.CLK_DIV});
            axi_write(REG_TX_DATA, {16'h0, tx.TX_DATA});

            // 2) CR base write (START=0)
            cr_word = 32'h0;
            cr_word[23:16] = tx.SCN_KIND;
            cr_word[13:7] = tx.SLAVE_ADDR;
            cr_word[1]    = tx.RW_MODE;
            cr_word[0]    = 1'b0;
            axi_write(REG_CR, cr_word);

            // 3) START pulse (START=1)
            cr_word[0] = 1'b1;
            axi_write(REG_CR, cr_word);

            // 3-1) START clear (0으로 복귀)
            cr_word[0] = 1'b0;
            axi_write(REG_CR, cr_word);

            // 4) Poll SR.done
            wait_done(sr_word);

            // 5) Capture result
            tx.SR_RX_DATA = sr_word[15:0];
            tx.SR_DONE    = sr_word[16];
            tx.SR_BUSY    = sr_word[17];

            tx.S_RX_DATA  = vif.S_RX_DATA;
            tx.S_RX_DONE  = vif.S_RX_DONE;
            tx.S_TX_DONE  = vif.S_TX_DONE;
            `uvm_info(get_type_name(), $sformatf(
                      "DRV DONE: %s", tx.convert2string()), UVM_MEDIUM)
            seq_item_port.item_done();
        end
    endtask

    task axi_bus_init();
        vif.drv_cb.AWADDR  <= '0;
        vif.drv_cb.AWPROT  <= '0;
        vif.drv_cb.AWVALID <= 1'b0;

        vif.drv_cb.WDATA   <= '0;
        vif.drv_cb.WSTRB   <= 4'hF;
        vif.drv_cb.WVALID  <= 1'b0;

        vif.drv_cb.BREADY  <= 1'b0;

        vif.drv_cb.ARADDR  <= '0;
        vif.drv_cb.ARPROT  <= '0;
        vif.drv_cb.ARVALID <= 1'b0;

        vif.drv_cb.RREADY  <= 1'b0;
    endtask

    task axi_write(input logic [31:0] addr, input logic [31:0] data);
        bit aw_hs, w_hs;
        aw_hs = 0;
        w_hs  = 0;

        @(vif.drv_cb);
        vif.drv_cb.AWADDR  <= addr;
        vif.drv_cb.AWPROT  <= 3'b000;
        vif.drv_cb.AWVALID <= 1'b1;

        vif.drv_cb.WDATA   <= data;
        vif.drv_cb.WSTRB   <= 4'hF;
        vif.drv_cb.WVALID  <= 1'b1;

        vif.drv_cb.BREADY  <= 1'b1;

        do begin
            @(vif.drv_cb);
            if (vif.drv_cb.AWREADY) aw_hs = 1;
            if (vif.drv_cb.WREADY) w_hs = 1;
        end while (!(aw_hs && w_hs));

        vif.drv_cb.AWVALID <= 1'b0;
        vif.drv_cb.WVALID  <= 1'b0;

        do @(vif.drv_cb); while (!vif.drv_cb.BVALID);
        @(vif.drv_cb);
        vif.drv_cb.BREADY <= 1'b0;
    endtask

    task axi_read(input logic [31:0] addr, output logic [31:0] data);
        @(vif.drv_cb);
        vif.drv_cb.ARADDR  <= addr;
        vif.drv_cb.ARPROT  <= 3'b000;
        vif.drv_cb.ARVALID <= 1'b1;
        vif.drv_cb.RREADY  <= 1'b1;

        do @(vif.drv_cb); while (!vif.drv_cb.ARREADY);
        vif.drv_cb.ARVALID <= 1'b0;

        do @(vif.drv_cb); while (!vif.drv_cb.RVALID);
        data = vif.drv_cb.RDATA;

        @(vif.drv_cb);
        vif.drv_cb.RREADY <= 1'b0;
    endtask

    task wait_done(output logic [31:0] sr_word);
        int timeout;
        timeout = 5000;
        sr_word = '0;

        while (timeout > 0) begin
            axi_read(REG_SR, sr_word);
            if (sr_word[16]) return;  // DONE
            timeout--;
            @(vif.drv_cb);
        end

        `uvm_fatal(get_type_name(), "wait_done timeout")
    endtask

endclass

`endif
