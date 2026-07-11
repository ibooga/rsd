
# Genus Synthesis Script for RSD with TSMC 28nm HPC+ PDK + SRAM Macros
#
# Extends synthesize_tsmc28.tcl with compiled SRAM macros for DCache and ICache.
# SRAM macros are treated as hard macros: their .lib provides timing/power,
# their .lef provides physical dimensions, and Genus does not optimize inside them.

# ------------------------------------------------------------------------------
# 1. Setup and Variables
# ------------------------------------------------------------------------------

set design_name Core

# TSMC 28nm PDK paths
set tsmc_root "/home/cai/cadence/tsmc"
set stdcell_root "${tsmc_root}/28nm_StandardCell"
set sram_root "${tsmc_root}/SRAM"

# Standard cell library variant (SVT by default, can use HVT or LVT)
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

# Standard cell timing library paths (NLDM format)
set timing_root "${lib_dir}/TSMCHOME/digital/Front_End/timing_power_noise/NLDM/${lib_name}_180a"

# Standard cell LEF paths
set lef_root "${lib_dir}/TSMCHOME/digital/Back_End/lef/${lib_name}_110a/lef"
set tech_lef "${tsmc_root}/28LEF/tsmcn28_10lm5X2Y2RUTRDL.tlef"

# Standard cell timing libraries for multi-corner analysis
set slow_lib "${timing_root}/${lib_name}ssg0p81v125c.lib"
set fast_lib "${timing_root}/${lib_name}ffg1p05vm40c.lib"
set typ_lib "${timing_root}/${lib_name}tt0p9v25c.lib"

# ------------------------------------------------------------------------------
# 1b. SRAM Macro Definitions
# ------------------------------------------------------------------------------

# DCache Data SRAM: 64-deep x 64-bit, dual-port, byte write enable
# 8 instances (one per way) in DCacheArray
set dcache_data_sram_name "tsdn28hpcpuhdb64x64m4mwa"
set dcache_data_sram_dir "${sram_root}/dcache/${dcache_data_sram_name}_170a"

# DCache Tag+Valid SRAM: 64-deep x 14-bit, dual-port
# 8 instances (one per way) in DCacheArray
set dcache_tag_sram_name "tsdn28hpcpuhdb64x14m4mwa"
set dcache_tag_sram_dir "${sram_root}/dcache/${dcache_tag_sram_name}_170a"

# ICache SRAM: 256-deep x 80-bit, dual-port
# (already generated previously)
set icache_sram_name "tsdn28hpcpuhdb256x80m4mwa"
set icache_sram_dir "${sram_root}/icache/${icache_sram_name}_170a"

# Collect all SRAM macros into lists for easy iteration
set sram_macros [list]
set sram_dirs [list]

foreach {name dir} [list \
    $dcache_data_sram_name $dcache_data_sram_dir \
    $dcache_tag_sram_name  $dcache_tag_sram_dir \
] {
    if { [file isdirectory $dir] } {
        lappend sram_macros $name
        lappend sram_dirs $dir
    } else {
        puts "Warning: SRAM macro directory not found: $dir (skipping $name)"
    }
}

# Optionally include ICache SRAM if available
if { [file isdirectory $icache_sram_dir] } {
    lappend sram_macros $icache_sram_name
    lappend sram_dirs $icache_sram_dir
} else {
    puts "Note: ICache SRAM not found at $icache_sram_dir (skipping)"
}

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

puts "========================================"
puts "TSMC 28nm HPC+ Synthesis with SRAM Macros"
puts "========================================"
puts "Vt variant: $vt_variant"
puts "Clock period: ${clock_period}ns"
puts ""

# --- Standard cell libraries ---
puts "Standard cell libraries:"
puts "  Slow: $slow_lib"
puts "  Fast: $fast_lib"
puts "  Typical: $typ_lib"

foreach lib_file [list $slow_lib $fast_lib $typ_lib] {
    if { ![file exists $lib_file] } {
        puts "Error: Standard cell library not found: $lib_file"
        exit 1
    }
}

# --- SRAM macro libraries (same PVT corners) ---
puts ""
puts "SRAM macros:"

set sram_slow_libs [list]
set sram_fast_libs [list]
set sram_typ_libs [list]
set sram_lef_files [list]

for {set i 0} {$i < [llength $sram_macros]} {incr i} {
    set macro [lindex $sram_macros $i]
    set dir [lindex $sram_dirs $i]

    set s_lib "${dir}/NLDM/${macro}_170a_ssg0p81v125c.lib"
    set f_lib "${dir}/NLDM/${macro}_170a_ffg1p05vm40c.lib"
    set t_lib "${dir}/NLDM/${macro}_170a_tt0p9v25c.lib"
    set l_file "${dir}/LEF/${macro}_170a.lef"

    # Verify all required files exist
    set missing 0
    foreach f [list $s_lib $f_lib $t_lib $l_file] {
        if { ![file exists $f] } {
            puts "  Warning: Missing file: $f"
            set missing 1
        }
    }
    if { $missing } {
        puts "  Skipping $macro due to missing files"
        continue
    }

    lappend sram_slow_libs $s_lib
    lappend sram_fast_libs $f_lib
    lappend sram_typ_libs $t_lib
    lappend sram_lef_files $l_file

    puts "  [string toupper $macro]: ${dir}"
}

# Set timing libraries: standard cells + SRAM macros (slow corner for synthesis)
set all_slow_libs [concat $slow_lib $sram_slow_libs]
set_db library $all_slow_libs

# Set LEF files: tech LEF + standard cells + SRAM macros
set all_lef_files [list]
if { [file exists $tech_lef] } {
    lappend all_lef_files $tech_lef
    lappend all_lef_files "${lef_root}/${lib_name}.lef"
    foreach lf $sram_lef_files {
        lappend all_lef_files $lf
    }
    set_db lef_library $all_lef_files
    puts ""
    puts "LEF files loaded ([llength $all_lef_files] files, physical-aware synthesis)"
} else {
    puts "Warning: Tech LEF not found, running without physical awareness"
}

# ------------------------------------------------------------------------------
# 3. Read HDL
# ------------------------------------------------------------------------------

if { [info exists env(RSD_GENUS_SOURCE_FILES)] } {
    set file_names $env(RSD_GENUS_SOURCE_FILES)
} else {
    puts "Error: RSD_GENUS_SOURCE_FILES environment variable not set."
    exit 1
}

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

puts ""
puts "Reading HDL files..."
read_hdl -sv -define $my_defines $file_names

# ------------------------------------------------------------------------------
# 4. Elaborate
# ------------------------------------------------------------------------------

puts "Elaborating design: $design_name"
elaborate $design_name

check_design -unresolved

# Guard against silent configuration fallback: when synthesizing the HYB
# config, the elaborated hierarchy must contain HybDCacheArray — a
# define-plumbing failure would otherwise re-synthesize the plain DCache
# with a clean check_design and plausible-looking numbers.
if { [lsearch -exact $my_defines RSD_USE_HYB_DCACHE] >= 0 } {
    set hyb_insts [get_cells -hierarchical -filter "ref_name =~ HybDCacheArray*" -quiet]
    if { [llength $hyb_insts] == 0 } {
        puts "Error: RSD_USE_HYB_DCACHE is set but no HybDCacheArray instance"
        puts "       exists in the elaborated netlist - define plumbing failed."
        exit 1
    }
    puts "HYB config check: [llength $hyb_insts] HybDCacheArray instance(s) present."
}

# ------------------------------------------------------------------------------
# 4b. Hierarchy Preservation & SRAM Macro Handling
# ------------------------------------------------------------------------------

# Preserve hierarchy for area/power analysis
set_db auto_ungroup none

# Mark SRAM macro instances as dont_touch so Genus treats them as hard macros
# and does not attempt to optimize or remap their internals.
# The SRAM module names (from .lib) use uppercase: TSDN28HPCPUHDB64X64M4MWA etc.
puts ""
puts "Configuring SRAM macro handling..."
foreach macro $sram_macros {
    set upper_name [string toupper $macro]
    # Find all instances of this SRAM macro in the design
    set sram_insts [get_cells -hierarchical -filter "ref_name == $upper_name" -quiet]
    if { [llength $sram_insts] > 0 } {
        puts "  Found [llength $sram_insts] instance(s) of $upper_name — setting dont_touch"
        set_dont_touch $sram_insts
    } else {
        puts "  No instances of $upper_name found in design (RTL may use behavioral model)"
    }
}

# ------------------------------------------------------------------------------
# 5. Constraints
# ------------------------------------------------------------------------------

puts ""
puts "Applying timing constraints..."

create_clock -name clk -period $clock_period [get_ports clk]

set input_delay [expr {$clock_period * 0.2}]
set output_delay [expr {$clock_period * 0.2}]

set_input_delay $input_delay -clock clk [all_inputs]
set_output_delay $output_delay -clock clk [all_outputs]

set_false_path -from [get_ports clk]

set_driving_cell -lib_cell BUFFD1BWP30P140 [all_inputs]
set_load 0.01 [all_outputs]

puts "Clock period: ${clock_period}ns (target: [expr {1000.0 / $clock_period}] MHz)"

# ------------------------------------------------------------------------------
# 6. Synthesis
# ------------------------------------------------------------------------------

puts ""
puts "Synthesizing (Generic)..."
syn_generic

puts "Synthesizing (Mapping)..."
syn_map

puts "Synthesizing (Optimization)..."
syn_opt

# ------------------------------------------------------------------------------
# 7. Save Database
# ------------------------------------------------------------------------------

puts "Saving design database..."
file mkdir db
write_db -to_file db/${design_name}_syn.db

# ------------------------------------------------------------------------------
# 8. Reporting
# ------------------------------------------------------------------------------

puts "Generating reports..."
file mkdir reports

report_timing > reports/timing.rpt
report_timing -max_slack 0 > reports/timing_violations.rpt

report_area -depth 100 > reports/area.rpt
report_area -detail > reports/area_detail.rpt
report_gates > reports/gates.rpt

report_power > reports/power.rpt

report_qor > reports/qor.rpt

report_dp > reports/datapath.rpt

puts "Reports generated in ./reports/"

# ------------------------------------------------------------------------------
# 9. Write Outputs
# ------------------------------------------------------------------------------

puts "Writing outputs..."
file mkdir outputs

write_hdl > outputs/${design_name}_netlist.v
write_sdc > outputs/${design_name}.sdc
write_db -to_file outputs/${design_name}.db

puts "Outputs written to ./outputs/"
puts ""
puts "========================================"
puts "Synthesis Complete (with SRAM macros)"
puts "========================================"
puts "Design:     $design_name"
puts "Technology: TSMC 28nm HPC+ ($vt_variant)"
puts "Clock:      ${clock_period}ns"
puts "SRAM macros loaded: [llength $sram_macros]"
foreach macro $sram_macros {
    puts "  - [string toupper $macro]"
}
puts "========================================"

exit
