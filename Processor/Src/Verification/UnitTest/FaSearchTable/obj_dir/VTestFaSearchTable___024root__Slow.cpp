// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VTestFaSearchTable.h for the primary calling header

#include "VTestFaSearchTable__pch.h"

void VTestFaSearchTable___024root___ctor_var_reset(VTestFaSearchTable___024root* vlSelf);

VTestFaSearchTable___024root::VTestFaSearchTable___024root(VTestFaSearchTable__Syms* symsp, const char* namep)
    : __VdlySched{*symsp->_vm_contextp__}
 {
    vlSymsp = symsp;
    vlNamep = strdup(namep);
    // Reset structure values
    VTestFaSearchTable___024root___ctor_var_reset(this);
}

void VTestFaSearchTable___024root::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

VTestFaSearchTable___024root::~VTestFaSearchTable___024root() {
    VL_DO_DANGLING(free(const_cast<char*>(vlNamep)), vlNamep);
}
