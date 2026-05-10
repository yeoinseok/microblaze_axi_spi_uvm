`ifndef AXI_I2C_SEQUENCE_SV
`define AXI_I2C_SEQUENCE_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "axi_i2c_seq_item.sv"

// ==========================================================================
// Base Sequence
// ==========================================================================
class axi_i2c_base_seq extends uvm_sequence #(axi_i2c_seq_item);
    `uvm_object_utils(axi_i2c_base_seq)

    function new(string name = "axi_i2c_base_seq");
        super.new(name);
    endfunction

    task do_item(axi_i2c_scn_e scn, axi_i2c_rw_e rw_mode, bit [6:0] slave_addr,
                 bit [15:0] tx_data, bit [7:0] exp_wr_byte,
                 bit [15:0] exp_rd_data, bit exp_nack);
        axi_i2c_seq_item item;
        item = axi_i2c_seq_item::type_id::create("item");

        start_item(item);
        if (!item.randomize() with {
                SCN_KIND == scn;
                START == 1'b1;
                RW_MODE == rw_mode;
                SLAVE_ADDR == slave_addr;
                CLK_DIV == 8'd249;  // 기존 RTL 100k 근처 설정
                TX_DATA == tx_data;
                EXP_WR_BYTE == exp_wr_byte;
                EXP_RD_DATA == exp_rd_data;
                EXP_NACK == exp_nack;
            }) begin
            `uvm_fatal(get_type_name(), "do_item() randomize failed")
        end
        finish_item(item);

        `uvm_info(get_type_name(),
                  $sformatf("SEND: %s", item.convert2string()), UVM_MEDIUM)
    endtask

    virtual task body();
    endtask
endclass


// ==========================================================================
// 1) Basic Write 슬레이브 수신 확인
// ==========================================================================
class axi_i2c_basic_write_seq extends axi_i2c_base_seq;
    `uvm_object_utils(axi_i2c_basic_write_seq)

    int num_loop = 8;

    function new(string name = "axi_i2c_basic_write_seq");
        super.new(name);
    endfunction

    virtual task body();
        bit [7:0] wr_byte;

        for (int i = 0; i < num_loop; i++) begin
            wr_byte = i[7:0];
            // TX_DATA는 2바이트 전송이므로 low byte를 체크 대상으로 둠
            do_item(SCN_BASIC_WRITE, AXI_I2C_WRITE, 7'h12, {8'h00, wr_byte},
                    wr_byte, 16'h0000, 1'b0);
        end
    endtask
endclass


// ==========================================================================
// 2) Write/Read 교대 양방향 데이터 무결성
// ==========================================================================
class axi_i2c_alt_wr_rd_seq extends axi_i2c_base_seq;
    `uvm_object_utils(axi_i2c_alt_wr_rd_seq)

    int num_loop = 8;

    function new(string name = "axi_i2c_alt_wr_rd_seq");
        super.new(name);
    endfunction

    virtual task body();
        bit [7:0] wr_byte;

        for (int i = 0; i < num_loop; i++) begin
            wr_byte = $urandom_range(0, 255);

            // WRITE
            do_item(SCN_ALT_WR_RD, AXI_I2C_WRITE, 7'h12, {8'h00, wr_byte},
                    wr_byte, 16'h0000, 1'b0);

            // READ (slave tx_data=8'hA5 고정이므로 master rx_data 기대값은 A5A5)
            do_item(SCN_ALT_WR_RD, AXI_I2C_READ, 7'h12, 16'h0000, 8'h00,
                    16'hA5A5, 1'b0);
        end
    endtask
endclass


// ==========================================================================
// 3) 잘못된 주소  NACK 에러 처리
// ==========================================================================
class axi_i2c_bad_addr_seq extends axi_i2c_base_seq;
    `uvm_object_utils(axi_i2c_bad_addr_seq)

    int num_loop = 8;

    function new(string name = "axi_i2c_bad_addr_seq");
        super.new(name);
    endfunction

    virtual task body();
        bit [7:0] wr_byte;

        for (int i = 0; i < num_loop; i++) begin
            wr_byte = $urandom_range(0, 255);

            do_item(SCN_BAD_ADDR, AXI_I2C_WRITE, 7'h7F, {8'h00, wr_byte},
                    wr_byte, 16'h0000, 1'b1);
        end
    endtask
endclass


// ==========================================================================
// 4 코너
// ==========================================================================
class axi_i2c_bad_addr_read_seq extends axi_i2c_base_seq;
    `uvm_object_utils(axi_i2c_bad_addr_read_seq)

    int num_loop = 50;

    function new(string name = "axi_i2c_bad_addr_read_seq");
        super.new(name);
    endfunction

    virtual task body();
        axi_i2c_seq_item req;

        repeat (num_loop) begin
            req = axi_i2c_seq_item::type_id::create("req");
            start_item(req);

            req.SCN_KIND = SCN_BAD_ADDR;

            if (!req.randomize() with {SLAVE_ADDR != 7'h12;}) begin
                `uvm_error("SEQ", "Randomization failed")
            end

            req.RW_MODE = AXI_I2C_READ;

            finish_item(req);
        end
    endtask
endclass

`endif
