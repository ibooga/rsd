// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "VTestFaVictimSelector__pch.h"

//============================================================
// Constructors

VTestFaVictimSelector::VTestFaVictimSelector(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new VTestFaVictimSelector__Syms(contextp(), _vcname__, this)}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

VTestFaVictimSelector::VTestFaVictimSelector(const char* _vcname__)
    : VTestFaVictimSelector(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

VTestFaVictimSelector::~VTestFaVictimSelector() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void VTestFaVictimSelector___024root___eval_debug_assertions(VTestFaVictimSelector___024root* vlSelf);
#endif  // VL_DEBUG
void VTestFaVictimSelector___024root___eval_static(VTestFaVictimSelector___024root* vlSelf);
void VTestFaVictimSelector___024root___eval_initial(VTestFaVictimSelector___024root* vlSelf);
void VTestFaVictimSelector___024root___eval_settle(VTestFaVictimSelector___024root* vlSelf);
void VTestFaVictimSelector___024root___eval(VTestFaVictimSelector___024root* vlSelf);

void VTestFaVictimSelector::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate VTestFaVictimSelector::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    VTestFaVictimSelector___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        VTestFaVictimSelector___024root___eval_static(&(vlSymsp->TOP));
        VTestFaVictimSelector___024root___eval_initial(&(vlSymsp->TOP));
        VTestFaVictimSelector___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    VTestFaVictimSelector___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool VTestFaVictimSelector::eventsPending() { return !vlSymsp->TOP.__VdlySched.empty(); }

uint64_t VTestFaVictimSelector::nextTimeSlot() { return vlSymsp->TOP.__VdlySched.nextTimeSlot(); }

//============================================================
// Utilities

const char* VTestFaVictimSelector::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void VTestFaVictimSelector___024root___eval_final(VTestFaVictimSelector___024root* vlSelf);

VL_ATTR_COLD void VTestFaVictimSelector::final() {
    VTestFaVictimSelector___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* VTestFaVictimSelector::hierName() const { return vlSymsp->name(); }
const char* VTestFaVictimSelector::modelName() const { return "VTestFaVictimSelector"; }
unsigned VTestFaVictimSelector::threads() const { return 1; }
void VTestFaVictimSelector::prepareClone() const { contextp()->prepareClone(); }
void VTestFaVictimSelector::atClone() const {
    contextp()->threadPoolpOnClone();
}
