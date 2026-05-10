`ifndef AXI_I2C_SEQ_ITEM_SV
`define AXI_I2C_SEQ_ITEM_SV

`include "uvm_macros.svh"
import uvm_pkg::*;

typedef enum bit {
    AXI_I2C_WRITE = 1'b0,
    AXI_I2C_READ  = 1'b1
} axi_i2c_rw_e;

typedef enum int {
    SCN_BASIC_WRITE = 0,
    SCN_ALT_WR_RD   = 1,
    SCN_BAD_ADDR    = 2,
    SCN_BAD_ADDR_READ = 3
} axi_i2c_scn_e;

class axi_i2c_seq_item extends uvm_sequence_item;

    // CR fields
    rand bit                  START;  // slv_reg0[0]
    rand axi_i2c_rw_e         RW_MODE;  // slv_reg0[1]
    rand logic         [ 6:0] SLAVE_ADDR;  // slv_reg0[13:7]

    // Other register programming fields
    rand logic         [ 7:0] CLK_DIV;  // slv_reg1[7:0]
    rand logic         [15:0] TX_DATA;  // slv_reg2[15:0]

    // Scenario tag
    rand axi_i2c_scn_e        SCN_KIND;

    // Observed status (from SR + top monitor)
    logic              [15:0] SR_RX_DATA;  // slv_reg3[15:0]
    logic                     SR_DONE;  // slv_reg3[16]
    logic                     SR_BUSY;  // slv_reg3[17]

    logic              [ 7:0] S_RX_DATA;  // top_i2c.s_rx_data
    logic                     S_RX_DONE;  // top_i2c.s_rx_done
    logic                     S_TX_DONE;  // top_i2c.s_tx_done

    // Expected check points
    rand bit                  EXP_NACK;  // bad address scenario
    rand logic         [ 7:0] EXP_WR_BYTE;
    rand logic         [15:0] EXP_RD_DATA;

    constraint c_default {
        soft START == 1'b1;
        soft CLK_DIV == 8'd249;
        soft SLAVE_ADDR == 7'h12;
        soft EXP_NACK == 1'b0;
    }

    `uvm_object_utils_begin(axi_i2c_seq_item)
        `uvm_field_int(START, UVM_ALL_ON)
        `uvm_field_enum(axi_i2c_rw_e, RW_MODE, UVM_ALL_ON)
        `uvm_field_int(SLAVE_ADDR, UVM_ALL_ON)
        `uvm_field_int(CLK_DIV, UVM_ALL_ON)
        `uvm_field_int(TX_DATA, UVM_ALL_ON)
        `uvm_field_enum(axi_i2c_scn_e, SCN_KIND, UVM_ALL_ON)
        `uvm_field_int(SR_RX_DATA, UVM_ALL_ON)
        `uvm_field_int(SR_DONE, UVM_ALL_ON)
        `uvm_field_int(SR_BUSY, UVM_ALL_ON)
        `uvm_field_int(S_RX_DATA, UVM_ALL_ON)
        `uvm_field_int(S_RX_DONE, UVM_ALL_ON)
        `uvm_field_int(S_TX_DONE, UVM_ALL_ON)
        `uvm_field_int(EXP_NACK, UVM_ALL_ON)
        `uvm_field_int(EXP_WR_BYTE, UVM_ALL_ON)
        `uvm_field_int(EXP_RD_DATA, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "axi_i2c_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "SCN=%0d START=%0b RW=%0b ADDR=0x%02h CLK_DIV=0x%02h TX=0x%04h | SR{RX=0x%04h DONE=%0b BUSY=%0b} SLV{RX=0x%02h RX_DONE=%0b TX_DONE=%0b} EXP_NACK=%0b",
            SCN_KIND,
            START,
            RW_MODE,
            SLAVE_ADDR,
            CLK_DIV,
            TX_DATA,
            SR_RX_DATA,
            SR_DONE,
            SR_BUSY,
            S_RX_DATA,
            S_RX_DONE,
            S_TX_DONE,
            EXP_NACK
        );
    endfunction

endclass

`endif
