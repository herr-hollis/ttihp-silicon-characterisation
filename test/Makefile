SIM ?= icarus
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = project.v si_core.v
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES)) $(PWD)/tb.v
COMPILE_ARGS += -DCOCOTB_SIM=1 -I$(SRC_DIR)
TOPLEVEL = tb
MODULE = test
COCOTB_TEST_MODULES = test
include $(shell cocotb-config --makefiles)/Makefile.sim
