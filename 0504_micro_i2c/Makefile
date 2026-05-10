# vcs -full64 -sverilog -debug_access+all -kdb -lca -ntb_opts uvm-1.2 -timescale=1ns/1ps -o simv ./rtl/top_i2c.sv ./tb/tb_axi_i2c.sv
TC ?= axi_i2c_basic_write_test
SEED ?= 1234

VCS_OPTS  = -full64 -sverilog
VCS_OPTS += -ntb_opts uvm-1.2
VCS_OPTS += -timescale=1ns/1ps
VCS_OPTS += -debug_access+all -kdb -lca
VCS_OPTS += +incdir+./tb
VCS_OPTS += -cm line+cond+fsm+tgl+branch+assert

# SIM_OPTS += +UVM_VERBOSITY=UVM_HIGH
SIM_OPTS  = +ntb_random_seed=$(SEED)
# SIM_OPTS += +UVM_TESTNAME=$(TC)
SIM_OPTS += -cm line+cond+fsm+tgl+branch+assert
SIM_OPTS += -cm_dir coverage.vdb
SIM_OPTS += -cm_name sim1

VERDI_OPTS = -cov -covdir coverage.vdb -dbdir simv.daidir -ssf axi_i2c_sim.fsdb

.PHONY: compile sim clean verdi vw vc

compile:
	vcs $(VCS_OPTS) -f filelist.f -o simv
	@echo "타겟 [$@] 완료"

sim: compile
	./simv $(SIM_OPTS) +UVM_TESTNAME=axi_i2c_basic_write_test
	@echo "의존 타겟 [$<] 완료"
	@echo "타겟 [$@] 완료"

verdi: sim
	verdi $(VERDI_OPTS) &

vw:
	verdi -dbdir simv.daidir -ssf axi_i2c_sim.fsdb &

vc:
	verdi -cov -covdir coverage.vdb &

clean:
	rm -rf simv* csrc *.key *.h *.log *.fsdb novas* *.conf *Log *vdb DVEfiles ucli.key
	@echo "결과물 정리중.."
