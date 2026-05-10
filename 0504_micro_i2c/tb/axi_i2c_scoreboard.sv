`ifndef AXI_I2C_SCOREBOARD_SV
`define AXI_I2C_SCOREBOARD_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "axi_i2c_seq_item.sv"

class axi_i2c_scoreboard extends uvm_component;
    `uvm_component_utils(axi_i2c_scoreboard)

    uvm_analysis_imp #(axi_i2c_seq_item, axi_i2c_scoreboard) ap_imp;

    int                                                      num_total     = 0;
    int                                                      num_basic_wr  = 0;
    int                                                      num_alt_wr_rd = 0;
    int                                                      num_bad_addr  = 0;
    int                                                      num_nack_ok   = 0;
    int                                                      num_errors    = 0;

    function new(string name = "axi_i2c_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    function void write(axi_i2c_seq_item tx);
        bit fail;
        fail = 0;
        num_total++;

        // 공통 체크
        if (tx.SR_DONE !== 1'b1) begin
            fail = 1;
            `uvm_error(get_type_name(), "SR_DONE != 1")
        end

        case (tx.SCN_KIND)
            // 1) Basic Write
            SCN_BASIC_WRITE: begin
                num_basic_wr++;

                if (tx.RW_MODE != AXI_I2C_WRITE) begin
                    fail = 1;
                    `uvm_error(get_type_name(),
                               "SCN_BASIC_WRITE but RW_MODE is not WRITE")
                end

                if (tx.S_RX_DATA !== tx.TX_DATA[7:0]) begin
                    fail = 1;
                    `uvm_error(
                        get_type_name(),
                        $sformatf("Basic Write mismatch: exp=0x%02h got=0x%02h",
                                  tx.TX_DATA[7:0], tx.S_RX_DATA))
                end
            end

            // 2) Alternate Write/Read
            SCN_ALT_WR_RD: begin
                num_alt_wr_rd++;

                if (tx.RW_MODE == AXI_I2C_WRITE) begin
                    if (tx.S_RX_DATA !== tx.TX_DATA[7:0]) begin
                        fail = 1;
                        `uvm_error(
                            get_type_name(),
                            $sformatf("Alt WR mismatch: exp=0x%02h got=0x%02h",
                                      tx.TX_DATA[7:0], tx.S_RX_DATA))
                    end
                end else begin
                    // top_i2c slave tx_data = 8'hA5, 2-byte read => 16'hA5A5
                    if (tx.SR_RX_DATA !== 16'hA5A5) begin
                        fail = 1;
                        `uvm_error(
                            get_type_name(),
                            $sformatf("Alt RD mismatch: exp=0xA5A5 got=0x%04h",
                                      tx.SR_RX_DATA))
                    end
                end
            end

            // 3) Bad Address (NACK handling)
            SCN_BAD_ADDR: begin
                num_bad_addr++;

                // 잘못된 주소에서 슬레이브 완료 펄스가 보이면 이상동작
                if ((tx.S_RX_DONE === 1'b1) || (tx.S_TX_DONE === 1'b1)) begin
                    fail = 1;
                    `uvm_error(
                        get_type_name(),
                        $sformatf(
                            "Bad Addr unexpected slave activity: RX_DONE=%0b TX_DONE=%0b",
                            tx.S_RX_DONE, tx.S_TX_DONE))
                end else begin
                    num_nack_ok++;
                end
            end

            default: begin
                fail = 1;
                `uvm_error(get_type_name(), "Unknown scenario kind")
            end
        endcase

        if (fail) begin
            num_errors++;
            `uvm_info(get_type_name(),
                      $sformatf("FAIL: %s", tx.convert2string()), UVM_MEDIUM)
        end else begin
            `uvm_info(get_type_name(), $sformatf("PASS: %s", tx.convert2string()
                      ), UVM_MEDIUM)
        end
    endfunction

    virtual function void report_phase(uvm_phase phase);
        string result;
        result = (num_errors == 0) ? "PASS" : "FAIL";

        `uvm_info(get_type_name(),
                  "========== AXI_I2C SCOREBOARD SUMMARY ==========", UVM_LOW)
        `uvm_info(get_type_name(), $sformatf("RESULT          : %s", result),
                  UVM_LOW)
        `uvm_info(get_type_name(), $sformatf("TOTAL           : %0d", num_total
                  ), UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  "BASIC_WRITE     : %0d", num_basic_wr), UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  "ALT_WR_RD       : %0d", num_alt_wr_rd), UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  "BAD_ADDR        : %0d", num_bad_addr), UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  "NACK_OK         : %0d", num_nack_ok), UVM_LOW)
        `uvm_info(get_type_name(), $sformatf("ERRORS          : %0d", num_errors
                  ), UVM_LOW)
        `uvm_info(get_type_name(),
                  "=================================================", UVM_LOW)
    endfunction

endclass

`endif
