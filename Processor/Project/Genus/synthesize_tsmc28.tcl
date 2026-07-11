
# Genus Synthesis Script for RSD with TSMC 28nm HPC+ PDK

# ------------------------------------------------------------------------------
# 1. Setup and Variables
# ------------------------------------------------------------------------------

set design_name Core

# TSMC 28nm PDK paths
set tsmc_root "/home/cai/cadence/tsmc"
set stdcell_root "${tsmc_root}/28nm_StandardCell"

# Standard cell library variant (SVT by default, can use HVT or LVT)
# SVT = Standard Vt (balanced), HVT = High Vt (lower leakage), LVT = Low Vt (faster)
if { [info exists env(TSMC_VT_VARIANT)] } {
    set vt_variant $env(TSMC_VT_VARIANT)
} else {
    set vt_variant "svt"
}

# Set library paths based on Vt variant
switch $vt_variant {
    "svt" {
        set lib_name "tcbn28hpcplusbwp30p140"
        set lib_dir "${stdcell_root}/tcbn28hpcplusbwp30p140_190a"
    }
    "hvt" {
        set lib_name "tcbn28hpcplusbwp30p140hvt"
        set lib_dir "${stdcell_root}/tcbn28hpcplusbwp30p140hvt_190a"
    }
    "lvt" {
        set lib_name "tcbn28hpcplusbwp30p140lvt"
        set lib_dir "${stdcell_root}/tcbn28hpcplusbwp30p140lvt_190a"
    }
    default {
        puts "Error: Unknown Vt variant '$vt_variant'. Use svt, hvt, or lvt."
        exit 1
    }
}

# Timing library paths (NLDM format)
set timing_root "${lib_dir}/TSMCHOME/digital/Front_End/timing_power_noise/NLDM/${lib_name}_180a"

# LEF paths
set lef_root "${lib_dir}/TSMCHOME/digital/Back_End/lef/${lib_name}_110a/lef"
set tech_lef "${tsmc_root}/28LEF/tsmcn28_10lm5X2Y2RUTRDL.tlef"

# Timing libraries for multi-corner analysis
# IMPORTANT: Use single-voltage libraries (NOT dual-voltage like *0p81v0p9v* which only have level shifters)
# Slow corner (setup analysis): SSG 0.81V 125C
# Fast corner (hold analysis): FFG 1.05V -40C
# Typical corner: TT 0.9V 25C
set slow_lib "${timing_root}/${lib_name}ssg0p81v125c.lib"
set fast_lib "${timing_root}/${lib_name}ffg1p05vm40c.lib"
set typ_lib "${timing_root}/${lib_name}tt0p9v25c.lib"

# Clock period (in ns) - default 10ns = 100MHz
if { [info exists env(RSD_CLOCK_PERIOD)] } {
    set clock_period $env(RSD_CLOCK_PERIOD)
} else {
    set clock_period 10.0
}

# Set search paths to look for source files in Processor/Src/
set_db init_hdl_search_path "../../Src/"

# ------------------------------------------------------------------------------
# 2. Library Setup
# ------------------------------------------------------------------------------

puts "Setting up TSMC 28nm HPC+ libraries (${vt_variant} variant)..."
puts "  Slow corner: $slow_lib"
puts "  Fast corner: $fast_lib"
puts "  Typical corner: $typ_lib"

# Verify library files exist
foreach lib_file [list $slow_lib $fast_lib $typ_lib] {
    if { ![file exists $lib_file] } {
        puts "Error: Library file not found: $lib_file"
        exit 1
    }
}

# Set timing libraries - use slow corner for synthesis (conservative)
set_db library $slow_lib

# Set LEF files for physical awareness
if { [file exists $tech_lef] } {
    set_db lef_library "$tech_lef ${lef_root}/${lib_name}.lef"
    puts "LEF files loaded for physical-aware synthesis"
} else {
    puts "Warning: Tech LEF not found, running without physical awareness"
}

# ------------------------------------------------------------------------------
# 3. Read HDL
# ------------------------------------------------------------------------------

# Get source files from environment variable
if { [info exists env(RSD_GENUS_SOURCE_FILES)] } {
    set file_names $env(RSD_GENUS_SOURCE_FILES)
} else {
    puts "Error: RSD_GENUS_SOURCE_FILES environment variable not set."
    exit 1
}

# Define macros for synthesis
set my_defines {RSD_SYNTHESIS RSD_SYNTHESIS_GENUS}
# Configuration defines from the environment (set by Makefile.genus.mk;
# Genus reads neither RSD_SRC_CFG nor SynthesisMacros.sv, so e.g.
# RSD_USE_HYB_DCACHE must arrive through here).
if { [info exists env(RSD_GENUS_EXTRA_DEFINES)] } {
    foreach d $env(RSD_GENUS_EXTRA_DEFINES) {
        lappend my_defines $d
    }
    puts "Extra defines: $env(RSD_GENUS_EXTRA_DEFINES)"
}

puts "Reading HDL files..."
read_hdl -sv -define $my_defines $file_names

# ------------------------------------------------------------------------------
# 4. Elaborate
# ------------------------------------------------------------------------------

puts "Elaborating design: $design_name"
elaborate $design_name

# Check for errors after elaboration
check_design -unresolved

# ------------------------------------------------------------------------------
# 4b. Hierarchy Preservation
# ------------------------------------------------------------------------------
# Disable automatic ungrouping to preserve hierarchical instance names
# This allows hierarchical area reports and helps with later ECO/debug
set_db auto_ungroup none

# Alternative: preserve specific important modules
# set_db [get_hinsts dCache] .preserve_hierarchy true
# set_db [get_hinsts iCache] .preserve_hierarchy true
# set_db [get_hinsts registerFile] .preserve_hierarchy true

# ------------------------------------------------------------------------------
# 5. Constraints
# ------------------------------------------------------------------------------

puts "Applying timing constraints..."

# Create clock constraint
# Assumes clock signal is named 'clk' - adjust if different
create_clock -name clk -period $clock_period [get_ports clk]

# Set input/output delays (conservative defaults)
set input_delay [expr {$clock_period * 0.2}]
set output_delay [expr {$clock_period * 0.2}]

set_input_delay $input_delay -clock clk [all_inputs]
set_output_delay $output_delay -clock clk [all_outputs]

# Don't time clock input
set_false_path -from [get_ports clk]

# Set driving cell and load for I/O
# Using buffer from the library for realistic conditions
set_driving_cell -lib_cell BUFFD1BWP30P140 [all_inputs]
set_load 0.01 [all_outputs]

puts "Clock period: ${clock_period}ns (target frequency: [expr {1000.0 / $clock_period}] MHz)"

# ------------------------------------------------------------------------------
# 6. Synthesis
# ------------------------------------------------------------------------------

puts "Synthesizing (Generic)..."
syn_generic

puts "Synthesizing (Mapping)..."
syn_map

puts "Synthesizing (Optimization)..."
syn_opt

# Optional: Additional optimization passes
# syn_opt -incremental

# ------------------------------------------------------------------------------
# 7. Save Database (checkpoint before reporting)
# ------------------------------------------------------------------------------

puts "Saving design database..."
file mkdir db
write_db -to_file db/${design_name}_syn.db

# ------------------------------------------------------------------------------
# 8. Reporting
# ------------------------------------------------------------------------------

puts "Generating reports..."

# Create reports directory
file mkdir reports

# Timing reports
report_timing > reports/timing.rpt
report_timing -max_slack 0 > reports/timing_violations.rpt

# Area reports
# Use -depth 100 for full hierarchy, -min_area 0 to show all modules
# When LEF files are loaded (physical-aware synthesis), defaults may differ
report_area -depth 100 > reports/area.rpt
report_area -detail > reports/area_detail.rpt
report_gates > reports/gates.rpt

# Power reports
report_power > reports/power.rpt

# QoR summary
report_qor > reports/qor.rpt

# Design statistics
report_dp > reports/datapath.rpt

puts "Reports generated in ./reports/"

# ------------------------------------------------------------------------------
# 9. Write Outputs
# ------------------------------------------------------------------------------

puts "Writing outputs..."

# Create output directory
file mkdir outputs

# Write synthesized netlist
write_hdl > outputs/${design_name}_netlist.v

# Write timing constraints
write_sdc > outputs/${design_name}.sdc

# Write design database (for Innovus P&R)
# Note: write_design -innovus is obsolete in Genus 25.x, use write_db instead
write_db -to_file outputs/${design_name}.db

puts "Outputs written to ./outputs/"
puts ""
puts "========================================"
puts "Synthesis Complete"
puts "========================================"
puts "Design: $design_name"
puts "Technology: TSMC 28nm HPC+ ($vt_variant)"
puts "Target Clock: ${clock_period}ns"
puts "========================================"

exit
