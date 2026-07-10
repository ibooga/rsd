// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table internal header
//
// Internal details; most calling programs do not need this header,
// unless using verilator public meta comments.

#ifndef VERILATED_VTESTFASEARCHTABLE__SYMS_H_
#define VERILATED_VTESTFASEARCHTABLE__SYMS_H_  // guard

#include "verilated.h"

// INCLUDE MODEL CLASS

#include "VTestFaSearchTable.h"

// INCLUDE MODULE CLASSES
#include "VTestFaSearchTable___024root.h"

// SYMS CLASS (contains all model state)
class alignas(VL_CACHE_LINE_BYTES) VTestFaSearchTable__Syms final : public VerilatedSyms {
  public:
    // INTERNAL STATE
    VTestFaSearchTable* const __Vm_modelp;
    VlDeleter __Vm_deleter;
    bool __Vm_didInit = false;

    // MODULE INSTANCE STATE
    VTestFaSearchTable___024root   TOP;

    // CONSTRUCTORS
    VTestFaSearchTable__Syms(VerilatedContext* contextp, const char* namep, VTestFaSearchTable* modelp);
    ~VTestFaSearchTable__Syms();

    // METHODS
    const char* name() const { return TOP.vlNamep; }
};

#endif  // guard
