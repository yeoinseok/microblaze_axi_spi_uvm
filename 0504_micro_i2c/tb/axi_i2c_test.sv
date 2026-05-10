`ifndef AXI_I2C_TEST_SV
`define AXI_I2C_TEST_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

class axi_i2c_base_test extends uvm_test;
    `uvm_component_utils(axi_i2c_base_test)

    axi_i2c_env env;

    function new(string name = "axi_i2c_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = axi_i2c_env::type_id::create("env", this);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        `uvm_info(get_type_name(), "======= UVM Topology =======", UVM_MEDIUM)
        uvm_top.print_topology();
    endfunction
endclass


// 1) Basic Write  슬레이브 수신 확인
class axi_i2c_basic_write_test extends axi_i2c_base_test;
    `uvm_component_utils(axi_i2c_basic_write_test)

    function new(string name = "axi_i2c_basic_write_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_i2c_basic_write_seq seq;
        phase.raise_objection(this);

        seq = axi_i2c_basic_write_seq::type_id::create("seq");
        seq.num_loop = 256;
        seq.start(env.agt.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask
endclass


// 2) Write/Read 교대  양방향 데이터 무결성
class axi_i2c_alt_wr_rd_test extends axi_i2c_base_test;
    `uvm_component_utils(axi_i2c_alt_wr_rd_test)

    function new(string name = "axi_i2c_alt_wr_rd_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_i2c_alt_wr_rd_seq seq;
        phase.raise_objection(this);

        seq = axi_i2c_alt_wr_rd_seq::type_id::create("seq");
        seq.num_loop = 256;
        seq.start(env.agt.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask
endclass


// 3) 잘못된 주소  NACK 에러 처리
class axi_i2c_bad_addr_test extends axi_i2c_base_test;
    `uvm_component_utils(axi_i2c_bad_addr_test)

    function new(string name = "axi_i2c_bad_addr_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_i2c_bad_addr_seq seq;
        phase.raise_objection(this);

        seq = axi_i2c_bad_addr_seq::type_id::create("seq");
        seq.num_loop = 127;
        seq.start(env.agt.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask
endclass


// 3개 시나리오 연속 통합 테스트
class axi_i2c_regression_test extends axi_i2c_base_test;
    `uvm_component_utils(axi_i2c_regression_test)

    function new(string name = "axi_i2c_regression_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_i2c_basic_write_seq seq1;
        axi_i2c_alt_wr_rd_seq   seq2;
        axi_i2c_bad_addr_seq    seq3;

        phase.raise_objection(this);

        seq1 = axi_i2c_basic_write_seq::type_id::create("seq1");
        seq1.num_loop = 256;
        seq1.start(env.agt.sqr);

        seq2 = axi_i2c_alt_wr_rd_seq::type_id::create("seq2");
        seq2.num_loop = 256;
        seq2.start(env.agt.sqr);

        seq3 = axi_i2c_bad_addr_seq::type_id::create("seq3");
        seq3.num_loop = 127;
        seq3.start(env.agt.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask
endclass

// 4) 마스터 잘못된주소 read경우 코너케이스
class axi_i2c_bad_addr_read_test extends axi_i2c_base_test;
    `uvm_component_utils(axi_i2c_bad_addr_read_test)

    function new(string name = "axi_i2c_bad_addr_read_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_i2c_bad_addr_read_seq seq;
        phase.raise_objection(this);

        seq = axi_i2c_bad_addr_read_seq::type_id::create("seq");
        seq.num_loop = 50;  // 충분히 hit 시킬 만큼 반복
        seq.start(env.agt.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask

endclass

`endif
