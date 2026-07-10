// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table internal header
//
// Internal details; most calling programs do not need this header,
// unless using verilator public meta comments.

#ifndef VERILATED_VTESTFAVICTIMSELECTOR__SYMS_H_
#define VERILATED_VTESTFAVICTIMSELECTOR__SYMS_H_  // guard

#include "verilated.h"

// INCLUDE MODEL CLASS

#include "VTestFaVictimSelector.h"

// INCLUDE MODULE CLASSES
#include "VTestFaVictimSelector___024root.h"

// SYMS CLASS (contains all model state)
class alignas(VL_CACHE_LINE_BYTES) VTestFaVictimSelector__Syms final : public VerilatedSyms {
  public:
    // INTERNAL STATE
    VTestFaVictimSelector* const __Vm_modelp;
    VlDeleter __Vm_deleter;
    bool __Vm_didInit = false;

    // MODULE INSTANCE STATE
    VTestFaVictimSelector___024root TOP;

    // CONSTRUCTORS
    VTestFaVictimSelector__Syms(VerilatedContext* contextp, const char* namep, VTestFaVictimSelector* modelp);
    ~VTestFaVictimSelector__Syms();

    // METHODS
    const char* name() const { return TOP.vlNamep; }
};

#endif  // guard
