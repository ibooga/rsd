// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "VTestFaSearchTable__pch.h"

//============================================================
// Constructors

VTestFaSearchTable::VTestFaSearchTable(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new VTestFaSearchTable__Syms(contextp(), _vcname__, this)}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

VTestFaSearchTable::VTestFaSearchTable(const char* _vcname__)
    : VTestFaSearchTable(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

VTestFaSearchTable::~VTestFaSearchTable() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void VTestFaSearchTable___024root___eval_debug_assertions(VTestFaSearchTable___024root* vlSelf);
#endif  // VL_DEBUG
void VTestFaSearchTable___024root___eval_static(VTestFaSearchTable___024root* vlSelf);
void VTestFaSearchTable___024root___eval_initial(VTestFaSearchTable___024root* vlSelf);
void VTestFaSearchTable___024root___eval_settle(VTestFaSearchTable___024root* vlSelf);
void VTestFaSearchTable___024root___eval(VTestFaSearchTable___024root* vlSelf);

void VTestFaSearchTable::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate VTestFaSearchTable::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    VTestFaSearchTable___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        VTestFaSearchTable___024root___eval_static(&(vlSymsp->TOP));
        VTestFaSearchTable___024root___eval_initial(&(vlSymsp->TOP));
        VTestFaSearchTable___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    VTestFaSearchTable___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool VTestFaSearchTable::eventsPending() { return !vlSymsp->TOP.__VdlySched.empty(); }

uint64_t VTestFaSearchTable::nextTimeSlot() { return vlSymsp->TOP.__VdlySched.nextTimeSlot(); }

//============================================================
// Utilities

const char* VTestFaSearchTable::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void VTestFaSearchTable___024root___eval_final(VTestFaSearchTable___024root* vlSelf);

VL_ATTR_COLD void VTestFaSearchTable::final() {
    VTestFaSearchTable___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* VTestFaSearchTable::hierName() const { return vlSymsp->name(); }
const char* VTestFaSearchTable::modelName() const { return "VTestFaSearchTable"; }
unsigned VTestFaSearchTable::threads() const { return 1; }
void VTestFaSearchTable::prepareClone() const { contextp()->prepareClone(); }
void VTestFaSearchTable::atClone() const {
    contextp()->threadPoolpOnClone();
}
