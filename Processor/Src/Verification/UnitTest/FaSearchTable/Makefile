# Unit benches for FaSearchTable, FaVictimSelector, and HybFaTagArray
# (Verilator --binary, no license needed).  Run: make run

VERILATOR ?= $(if $(RSD_VERILATOR_BIN),$(RSD_VERILATOR_BIN),verilator)
VFLAGS = --binary --assert --timing -Wno-WIDTH -Wno-UNUSEDSIGNAL -Wno-TIMESCALEMOD --timescale 1ns/1ps

run: run-table run-victim run-tagarray

run-table: obj_dir/VTestFaSearchTable
	obj_dir/VTestFaSearchTable

run-victim: obj_dir_victim/VTestFaVictimSelector
	obj_dir_victim/VTestFaVictimSelector

run-tagarray: obj_dir_tagarray/VTestHybFaTagArray
	obj_dir_tagarray/VTestHybFaTagArray

obj_dir/VTestFaSearchTable: ../../../Cache/FaSearchTable.sv TestFaSearchTable.sv
	$(VERILATOR) $(VFLAGS) --top-module TestFaSearchTable \
		../../../Cache/FaSearchTable.sv TestFaSearchTable.sv

obj_dir_victim/VTestFaVictimSelector: ../../../Cache/FaVictimSelector.sv TestFaVictimSelector.sv
	$(VERILATOR) $(VFLAGS) --Mdir obj_dir_victim --top-module TestFaVictimSelector \
		../../../Cache/FaVictimSelector.sv TestFaVictimSelector.sv

obj_dir_tagarray/VTestHybFaTagArray: ../../../Cache/HybFaTagArray.sv TestHybFaTagArray.sv
	$(VERILATOR) $(VFLAGS) --Mdir obj_dir_tagarray --top-module TestHybFaTagArray \
		../../../Cache/HybFaTagArray.sv TestHybFaTagArray.sv

clean:
	rm -rf obj_dir obj_dir_victim obj_dir_tagarray
