# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

RSD is a 32-bit RISC-V out-of-order superscalar processor core written in SystemVerilog. Key features:
- ISA: RV32IMF with Zephyr support
- Microarchitecture: 2-fetch front-end, 6-issue back-end, up to 64 instructions in-flight
- Configurable parameters in `Processor/Src/MicroArchConf.sv`

## Build Commands

All commands run from `Processor/Src/`:

### Verilator Simulation (Primary)
```bash
make -f Makefile.verilator.mk          # Build
make -f Makefile.verilator.mk run      # Run simulation
make -f Makefile.verilator.mk kanata   # Run + generate Kanata pipeline log
make -f Makefile.verilator.mk clean    # Clean build artifacts
```

### Cadence Xcelium Simulation
```bash
make -f Makefile.cadence.mk            # Elaborate
make -f Makefile.cadence.mk run        # Run simulation
make -f Makefile.cadence.mk kanata     # Run + generate Kanata log
```

### ModelSim/QuestaSim Simulation
```bash
make                                   # Compile
make run                               # Run simulation
make kanata                            # Run + generate Kanata log
```

### Testing
```bash
make -f Makefile.verilator.mk test-1   # Run level 1 tests (basic)
make -f Makefile.verilator.mk test-2   # Run level 2 tests (benchmarks)
make -f Makefile.verilator.mk test-all # Run all tests
```

Build test code first:
```bash
make -f Makefile.verilator.mk test-build
```

## Environment Variables

Set via `source Processor/Tools/SetEnv/SetEnv.sh` (copy and customize):
- `RSD_ROOT` - Repository root (required)
- `RSD_VERILATOR_BIN` - Path to Verilator binary
- `RSD_QUESTASIM_PATH` - Path to ModelSim/QuestaSim binaries
- `RSD_GCC_PATH` / `RSD_GCC_PREFIX` - RISC-V cross-compiler

## Architecture Overview

### Core Pipeline (`Processor/Src/Core.sv`)
The processor uses interface-based module communication. The pipeline consists of:

1. **Front-end**: NextPCStage → FetchStage → PreDecodeStage → DecodeStage → RenameStage → DispatchStage
2. **Scheduler**: ScheduleStage with IssueQueue and ReplayQueue
3. **Back-end pipelines**:
   - Integer: IntegerIssueStage → IntegerRegisterReadStage → IntegerExecutionStage → IntegerRegisterWriteStage
   - Complex Integer (mul/div): Similar stages with `Complex` prefix
   - Memory: MemoryIssueStage → MemoryRegisterReadStage → MemoryExecutionStage → MemoryTagAccessStage → MemoryAccessStage → MemoryRegisterWriteStage
   - FP (optional): FPIssueStage → FPRegisterReadStage → FPExecutionStage → FPRegisterWriteStage
4. **Commit**: CommitStage with RecoveryManager

### Source Structure
- `Processor/Src/` - RTL source code
  - Type definitions: `BasicTypes.sv`, `MicroArchConf.sv`, `*Types.sv` in subdirectories
  - Interfaces: `*IF.sv` files define module interfaces
  - Stages: `Pipeline/*/` contains pipeline stage implementations
  - Cache: `Cache/DCache.sv` (set-associative), `Cache/HybDCache.sv` (hybrid SA/FA, also serves the pure-FA build), `Cache/ICache.sv`
- `Processor/Src/Makefiles/CoreSources.inc.mk` - Defines all source files and compilation order

### Configuration System
Microarchitecture parameters set in two places:
1. `MicroArchConf.sv` - Pipeline widths, queue sizes, cache parameters
2. `Makefiles/CoreSources.inc.mk` - Compile-time defines via `RSD_SRC_CFG`:
   - `RSD_MARCH_INT_ISSUE_WIDTH=N` - Integer issue width
   - `RSD_MARCH_FP_PIPE` - Enable FP pipeline
   - `RSD_MARCH_UNIFIED_LDST_MEM_PIPE` - Unified load/store pipeline
   - `RSD_MARCH_UNIFIED_MULDIV_MEM_PIPE` - Integrate mul/div into memory pipe
   - `RSD_USE_HYB_DCACHE` - Hybrid SA/FA DCache switched at runtime via mcachectl CSR (0x7C0)
   - `RSD_USE_FA_DCACHE` - Pure fully-associative DCache (HybDCache modules with FA forced at reset)

### Simulation Output
- `RSD.log` - Execution log for Kanata converter
- `Kanata.log` - Pipeline visualization log (use Konata viewer)
- `Register.csv` - Register file dump per cycle

## Notes

- Test code in `Verification/TestCode/` with Asm and C subdirectories
- Simulation parameters (MAX_TEST_CYCLES, TEST_CODE) set in Makefile headers
- The codebase uses Japanese comments in some files; Cadence tools require UTF-8 workarounds
