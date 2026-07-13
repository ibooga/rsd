# Makefile for synthesizing on Cadence Genus

SHELL := /bin/bash

# Include core source code definitions (TYPES, CORE_MODULES, RSD_SRC_CFG)
include Makefiles/CoreSources.inc.mk

# Cadence Setup Script
CADENCE_SETUP = /home/cai/cadence/installs/setup_all_cadence.sh

# Working Directory for Genus
GENUS_WORK_DIR = ../Project/Genus

# Source Files
GENUS_SOURCE_FILES = $(TYPES) $(CORE_MODULES)

# Environment Variables to pass to Genus
# We export them so the TCL script can pick them up
export RSD_GENUS_SOURCE_FILES = $(GENUS_SOURCE_FILES)

# Extra Verilog defines for Genus. Genus reads NEITHER RSD_SRC_CFG nor
# SynthesisMacros.sv — its define list is passed via this variable to the
# tcl scripts. By default the cache-mode select (RSD_USE_HYB_DCACHE /
# RSD_USE_FA_DCACHE) AND any geometry overrides (RSD_CONF_DCACHE_*, e.g.
# RSD_CONF_DCACHE_FA_ROW_NUM=16) are derived from RSD_SRC_CFG — so a
# dimension-study synthesis run set up exactly like a verilator build,
#   make -f Makefile.genus.mk ... RSD_EXTRA_CFG="+define+RSD_CONF_DCACHE_FA_ROW_NUM=16"
# reaches Genus with the same geometry. The rest of the config stays
# comparable with earlier plain-DCache runs. Override the whole set with:
#   make -f Makefile.genus.mk ... GENUS_EXTRA_DEFINES="RSD_USE_HYB_DCACHE RSD_MARCH_FP_PIPE"
GENUS_CACHE_DEFINES = $(patsubst +define+%,%,$(filter +define+RSD_USE_% +define+RSD_CONF_%,$(RSD_SRC_CFG)))
GENUS_EXTRA_DEFINES ?= $(GENUS_CACHE_DEFINES)
export RSD_GENUS_EXTRA_DEFINES = $(GENUS_EXTRA_DEFINES)

# ------------------------------------------------------------------------------
# TSMC 28nm Synthesis Configuration
# ------------------------------------------------------------------------------

# Clock period in nanoseconds (default: 10ns = 100MHz)
# Override with: make genus-synth-tsmc28 CLOCK_PERIOD=5.0
CLOCK_PERIOD ?= 10.0
export RSD_CLOCK_PERIOD = $(CLOCK_PERIOD)

# Threshold voltage variant: svt, hvt, or lvt
# svt = Standard Vt (balanced power/performance)
# hvt = High Vt (lower leakage, slower)
# lvt = Low Vt (faster, higher leakage)
# Override with: make genus-synth-tsmc28 VT_VARIANT=lvt
VT_VARIANT ?= svt
export TSMC_VT_VARIANT = $(VT_VARIANT)

# ------------------------------------------------------------------------------
# Synthesis Targets
# ------------------------------------------------------------------------------

# TSMC 28nm HPC+ synthesis
.PHONY: genus-synth-tsmc28
genus-synth-tsmc28:
	@echo "========================================"
	@echo "Starting Genus Synthesis with TSMC 28nm"
	@echo "========================================"
	@echo "Vt Variant: $(VT_VARIANT)"
	@echo "Clock Period: $(CLOCK_PERIOD)ns"
	@echo "Source Files: $(GENUS_SOURCE_FILES)"
	@echo "========================================"
	cd $(GENUS_WORK_DIR) && \
	source $(CADENCE_SETUP) && \
	genus -f synthesize_tsmc28.tcl

# TSMC 28nm HPC+ synthesis with compiled SRAM macros
# Includes DCache data (64x64) and tag (64x14) SRAM .lib/.lef
.PHONY: genus-synth-tsmc28-sram
genus-synth-tsmc28-sram:
	@echo "========================================"
	@echo "Genus Synthesis: TSMC 28nm + SRAM Macros"
	@echo "========================================"
	@echo "Vt Variant: $(VT_VARIANT)"
	@echo "Clock Period: $(CLOCK_PERIOD)ns"
	@echo "========================================"
	cd $(GENUS_WORK_DIR) && \
	source $(CADENCE_SETUP) && \
	genus -f synthesize_tsmc28_sram.tcl

# Interactive mode for debugging
.PHONY: genus-shell-tsmc28
genus-shell-tsmc28:
	@echo "Starting Genus Interactive Shell..."
	cd $(GENUS_WORK_DIR) && \
	source $(CADENCE_SETUP) && \
	genus

# ------------------------------------------------------------------------------
# Clean Targets
# ------------------------------------------------------------------------------

.PHONY: clean
clean:
	rm -f $(GENUS_WORK_DIR)/*.rpt
	rm -f $(GENUS_WORK_DIR)/*.v
	rm -f $(GENUS_WORK_DIR)/*.sdc
	rm -rf $(GENUS_WORK_DIR)/fv
	rm -rf $(GENUS_WORK_DIR)/genus.cmd*
	rm -rf $(GENUS_WORK_DIR)/genus.log*
	rm -rf $(GENUS_WORK_DIR)/reports
	rm -rf $(GENUS_WORK_DIR)/outputs

.PHONY: clean-all
clean-all: clean
	rm -rf $(GENUS_WORK_DIR)/.genus*
	rm -rf $(GENUS_WORK_DIR)/.cadence*
