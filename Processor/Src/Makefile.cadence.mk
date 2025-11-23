# Specify test code and simulation cycles
MAX_TEST_CYCLES = 100000
SHOW_SERIAL_OUT = 1
ENABLE_PC_GOAL = 1
TEST_CODE = Verification/TestCode/Asm/FP
#TEST_CODE = Verification/TestCode/C/FP
#TEST_CODE = Verification/TestCode/C/HelloWorld

CADENCE_XRUN_BIN = xrun

SOURCE_ROOT  = ./
TOOLS_ROOT   = ../Tools/
PROJECT_WORK =  ../Project/Cadence
LIBRARY_WORK_RTL = $(PROJECT_WORK)/xcelium.d

# Specify a top module name for test
UNIT_NAME         = Main
# Simulation target
TEST_BENCH_MODULE = Test$(UNIT_NAME)

# Convert a RSD log to a Kanata log.
KANATA_CONVERTER = python3 ../Tools/KanataConverter/KanataConverter.py
RSD_LOG_FILE_RTL = RSD.log
KANATA_LOG_FILE_RTL = Kanata.log

# Include core source code definition
include Makefiles/CoreSources.inc.mk


DEPS_RTL = \
	$(TYPES:%=$(SOURCE_ROOT)%) \
	$(MODULES:%=$(SOURCE_ROOT)%) \
	$(TEST_MODULES:%=$(SOURCE_ROOT)%) \

# RSD specific constants
# RSD_SRC_CFG is defined in Makefiles/CoreSources.inc.mk
RSD_CADENCE_DEFINITION = \
	+define+RSD_FUNCTIONAL_SIMULATION \
	+define+RSD_FUNCTIONAL_SIMULATION_CADENCE \
	+define+RSD_VIVADO_SIMULATION \
	$(RSD_SRC_CFG) \
# NOTE: we define RSD_VIVADO_SIMULATION because it disables code that also causes problems with Cadence

CADENCE_XRUN_COMMON_OPTIONS = \
	-64bit \
	-nohistory \
	-l /dev/null \
	-xmlibdirpath $(PROJECT_WORK)

CADENCE_XRUN_ELABORATE_OPTIONS = \
	-sv \
	-elaborate \
	-top $(TEST_BENCH_MODULE) \
	-timescale 1ps/1ps \
	-access +rwc \
	$(RSD_CADENCE_DEFINITION) \
	$(CADENCE_XRUN_COMMON_OPTIONS)

CADENCE_XRUN_SIMULATE_OPTIONS = \
	-R \
	$(CADENCE_XRUN_COMMON_OPTIONS)

all: $(PROJECT_WORK) $(DEPS_RTL) Makefiles/CoreSources.inc.mk
	$(CADENCE_XRUN_BIN) $(CADENCE_XRUN_ELABORATE_OPTIONS) $(DEPS_RTL)
	@echo "==== Build Successful ===="

run:
	$(CADENCE_XRUN_BIN) $(CADENCE_XRUN_SIMULATE_OPTIONS) \
		+MAX_TEST_CYCLES=$(MAX_TEST_CYCLES) \
		+TEST_CODE=$(TEST_CODE) +ENABLE_PC_GOAL=$(ENABLE_PC_GOAL) +SHOW_SERIAL_OUT=$(SHOW_SERIAL_OUT)

kanata:
	$(CADENCE_XRUN_BIN) $(CADENCE_XRUN_SIMULATE_OPTIONS) \
		+MAX_TEST_CYCLES=$(MAX_TEST_CYCLES) \
		+TEST_CODE=$(TEST_CODE) +ENABLE_PC_GOAL=$(ENABLE_PC_GOAL) +SHOW_SERIAL_OUT=$(SHOW_SERIAL_OUT) \
		+REG_CSV_FILE=Register.csv \
		+RSD_LOG_FILE=RSD.log
	$(KANATA_CONVERTER) $(RSD_LOG_FILE_RTL) $(KANATA_LOG_FILE_RTL)


# -------------------------------
# Dump : Run test and dump values of register files for each cycle.
#        This is only for pre-translate simulation.
#
dump:	
	$(CADENCE_XRUN_BIN) $(CADENCE_XRUN_SIMULATE_OPTIONS) \
		+MAX_TEST_CYCLES=$(MAX_TEST_CYCLES) \
		+TEST_CODE=$(TEST_CODE) +ENABLE_PC_GOAL=$(ENABLE_PC_GOAL) +SHOW_SERIAL_OUT=$(SHOW_SERIAL_OUT) \
		+REG_CSV_FILE=Register.csv \
		+RSD_LOG_FILE=RSD.log \
		+WAVE_LOG_FILE=simx.vcd
	$(KANATA_CONVERTER) $(RSD_LOG_FILE_RTL) $(KANATA_LOG_FILE_RTL)

$(PROJECT_WORK):
	mkdir $(PROJECT_WORK) -p

clean:
	rm -rf $(LIBRARY_WORK_RTL)


# -------------------------------
# Test related items are defined in this file
RUN_TEST = @python3 ../Tools/TestDriver/RunTest.py --simulator=cadence
RUN_TEST_OMIT_MSG = \
	@python3 ../Tools/TestDriver/RunTest.py -o --simulator=cadence
include Makefiles/TestCommands.inc.mk


