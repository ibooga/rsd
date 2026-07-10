# Unit bench for FaSearchTable (Verilator --binary, no license needed)
# Run: make run

VERILATOR ?= $(if $(RSD_VERILATOR_BIN),$(RSD_VERILATOR_BIN),verilator)

SRC = ../../../Cache/FaSearchTable.sv TestFaSearchTable.sv

run: obj_dir/VTestFaSearchTable
	obj_dir/VTestFaSearchTable

obj_dir/VTestFaSearchTable: $(SRC)
	$(VERILATOR) --binary --timing -Wno-WIDTH -Wno-UNUSEDSIGNAL -Wno-TIMESCALEMOD --timescale 1ns/1ps \
		--top-module TestFaSearchTable $(SRC)

clean:
	rm -rf obj_dir
