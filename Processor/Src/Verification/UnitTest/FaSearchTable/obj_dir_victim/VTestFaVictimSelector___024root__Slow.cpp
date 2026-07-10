// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VTestFaVictimSelector.h for the primary calling header

#include "VTestFaVictimSelector__pch.h"

void VTestFaVictimSelector___024root___ctor_var_reset(VTestFaVictimSelector___024root* vlSelf);

VTestFaVictimSelector___024root::VTestFaVictimSelector___024root(VTestFaVictimSelector__Syms* symsp, const char* namep)
    : __VdlySched{*symsp->_vm_contextp__}
 {
    vlSymsp = symsp;
    vlNamep = strdup(namep);
    // Reset structure values
    VTestFaVictimSelector___024root___ctor_var_reset(this);
}

void VTestFaVictimSelector___024root::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

VTestFaVictimSelector___024root::~VTestFaVictimSelector___024root() {
    VL_DO_DANGLING(free(const_cast<char*>(vlNamep)), vlNamep);
}
