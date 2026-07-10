// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VTestFaVictimSelector.h for the primary calling header

#include "VTestFaVictimSelector__pch.h"

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_static__TOP(VTestFaVictimSelector___024root* vlSelf);

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_static(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_static\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VTestFaVictimSelector___024root___eval_static__TOP(vlSelf);
    vlSelfRef.__Vtrigprevexpr___TOP__TestFaVictimSelector__DOT__clk__0 = 0U;
}

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_static__TOP(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_static__TOP\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.TestFaVictimSelector__DOT__clk = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__errorCount = 0U;
}

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_final(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_final\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaVictimSelector___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
VL_ATTR_COLD bool VTestFaVictimSelector___024root___eval_phase__stl(VTestFaVictimSelector___024root* vlSelf);

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_settle(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_settle\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VstlIterCount;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            VTestFaVictimSelector___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
#endif
            VL_FATAL_MT("TestFaVictimSelector.sv", 17, "", "Settle region did not converge after 100 tries");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
    } while (VTestFaVictimSelector___024root___eval_phase__stl(vlSelf));
}

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_triggers__stl(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_triggers__stl\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VstlTriggered
                                      [0U]) | (IData)((IData)(vlSelfRef.__VstlFirstIteration)));
    vlSelfRef.__VstlFirstIteration = 0U;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VTestFaVictimSelector___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
    }
#endif
}

VL_ATTR_COLD bool VTestFaVictimSelector___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaVictimSelector___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(VTestFaVictimSelector___024root___trigger_anySet__stl(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD bool VTestFaVictimSelector___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___trigger_anySet__stl\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((1U > n));
    return (0U);
}

VL_ATTR_COLD void VTestFaVictimSelector___024root___stl_sequent__TOP__0(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___stl_sequent__TOP__0\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick;
    TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree;
    TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__secondVictim;
    TestFaVictimSelector__DOT__dutP__DOT__secondVictim = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir = 0;
    CData/*7:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick;
    TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree;
    TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutR__DOT__secondVictim;
    TestFaVictimSelector__DOT__dutR__DOT__secondVictim = 0;
    CData/*7:0*/ TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex;
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2;
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2;
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick;
    TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree;
    TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__secondVictim;
    TestFaVictimSelector__DOT__dutC__DOT__secondVictim = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir = 0;
    CData/*5:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0;
    TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0 = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base = 0;
    CData/*7:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base = 0;
    CData/*7:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base = 0;
    CData/*5:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e = 0;
    // Body
    vlSelfRef.TestFaVictimSelector__DOT__resGrantP[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqP
        [0U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantP[1U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqP
        [1U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantR[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqR
        [0U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantR[1U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqR
        [1U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantC[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqC
        [0U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantC[1U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqC
        [1U];
    vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsrFeedback 
        = (1U & VL_REDXOR_16((0xb400U & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsr))));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir 
        = (1U & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruState));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e 
        = TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx 
        = ((IData)(1U) + (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir 
        = (1U & ((6U >= (7U & TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx)) 
                 && (1U & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruState) 
                           >> (7U & TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx)))));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e 
        = (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e) 
           + (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx 
        = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx) 
                          + (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir)));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir 
        = (1U & ((6U >= (7U & TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx)) 
                 && (1U & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruState) 
                           >> (7U & TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx)))));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e 
        = (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e) 
           + (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx 
        = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx) 
                          + (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir)));
    vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruVictim 
        = (7U & TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e);
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir 
        = (1U & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruState));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e 
        = TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx 
        = ((IData)(1U) + (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir 
        = ((~ ((6U >= (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx)) 
               && (1U & (0x44U >> (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx))))) 
           & ((6U >= (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx)) 
              && (1U & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruState) 
                        >> (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx)))));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e 
        = (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e) 
           + (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx 
        = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx) 
                          + (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir)));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir 
        = ((~ ((6U >= (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx)) 
               && (1U & (0x44U >> (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx))))) 
           & ((6U >= (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx)) 
              && (1U & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruState) 
                        >> (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx)))));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e 
        = (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e) 
           + (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx 
        = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx) 
                          + (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir)));
    vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruVictim 
        = (7U & TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e);
    vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask = 0U;
    if (vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid
        [0U]) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask 
            = ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
               | (0x00ffU & ((IData)(1U) << vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resEntry
                             [0U])));
    }
    if (vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid
        [1U]) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask 
            = ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
               | (0x00ffU & ((IData)(1U) << vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resEntry
                             [1U])));
    }
    vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask = 0U;
    if (vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid
        [0U]) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask 
            = ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
               | (0x00ffU & ((IData)(1U) << vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resEntry
                             [0U])));
    }
    if (vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid
        [1U]) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask 
            = ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
               | (0x00ffU & ((IData)(1U) << vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resEntry
                             [1U])));
    }
    vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask = 0U;
    if (vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid
        [0U]) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h6beba215__0 = 1U;
        if ((5U >= vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry
             [0U])) {
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask 
                = (((~ ((IData)(1U) << vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry
                        [0U])) & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask)) 
                   | (0x3fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h6beba215__0) 
                               << vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry
                               [0U])));
        }
    }
    if (vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid
        [1U]) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h6beba215__0 = 1U;
        if ((5U >= vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry
             [1U])) {
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask 
                = (((~ ((IData)(1U) << vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry
                        [1U])) & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask)) 
                   | (0x3fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h6beba215__0) 
                               << vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry
                               [1U])));
        }
    }
    TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 7U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 7U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 6U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 6U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 5U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 4U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 3U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 2U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 1U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
    }
    TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 7U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 7U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 7U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 6U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 6U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 6U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 5U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 5U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 4U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 4U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 3U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 3U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 2U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 2U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 1U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 1U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__validP)) 
               & (~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask))))) {
        TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 0U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask 
        = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base 
        = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruVictim;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
        = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 0U;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base), (IData)(8U));
    if ((1U & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                  >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(2U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(3U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(4U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(5U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(6U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e 
        = VL_MODDIVS_III(32, ((IData)(7U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__e);
        __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__Vfuncout 
        = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__pick;
    vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__policyPick 
        = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__17__Vfuncout;
    TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 7U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 7U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 6U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 6U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 5U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 4U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 3U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 2U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 1U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
    }
    TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 7U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 7U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 7U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 6U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 6U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 6U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 5U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 5U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 4U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 4U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 3U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 3U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 2U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 2U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 1U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 1U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__validR)) 
               & (~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask))))) {
        TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick = 0U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask 
        = vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base 
        = (7U & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsr));
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
        = __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 0U;
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base), (IData)(8U));
    if ((1U & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                  >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(2U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(3U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(4U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(5U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(6U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e 
        = VL_MODDIVS_III(32, ((IData)(7U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__base)), (IData)(8U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found)) 
               & (~ ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__excludeMask) 
                     >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e)))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__e);
        __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__Vfuncout 
        = __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__pick;
    vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__policyPick 
        = __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__21__Vfuncout;
    TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 5U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 4U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 3U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 2U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 1U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 1U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 1U;
    }
    TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 5U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 5U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 4U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 4U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 3U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 3U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 2U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 2U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 1U)) & (~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 1U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__validC)) 
               & (~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask))))) {
        TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick = 0U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask 
        = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base 
        = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruVictim;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
        = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 0U;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e 
        = VL_MODDIVS_III(32, (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base), (IData)(6U));
    if ((1U & (~ ((5U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)) 
                  && (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask) 
                            >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e))))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e);
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e 
        = VL_MODDIVS_III(32, ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base)), (IData)(6U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found)) 
               & (~ ((5U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)) 
                     && (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask) 
                               >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)))))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e);
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e 
        = VL_MODDIVS_III(32, ((IData)(2U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base)), (IData)(6U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found)) 
               & (~ ((5U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)) 
                     && (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask) 
                               >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)))))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e);
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e 
        = VL_MODDIVS_III(32, ((IData)(3U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base)), (IData)(6U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found)) 
               & (~ ((5U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)) 
                     && (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask) 
                               >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)))))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e);
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e 
        = VL_MODDIVS_III(32, ((IData)(4U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base)), (IData)(6U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found)) 
               & (~ ((5U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)) 
                     && (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask) 
                               >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)))))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e);
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e 
        = VL_MODDIVS_III(32, ((IData)(5U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__base)), (IData)(6U));
    if ((1U & ((~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found)) 
               & (~ ((5U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)) 
                     && (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__excludeMask) 
                               >> (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e)))))))) {
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick 
            = (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__e);
        __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__found = 1U;
    }
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__Vfuncout 
        = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__pick;
    vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__policyPick 
        = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__23__Vfuncout;
    vlSelfRef.TestFaVictimSelector__DOT__victimP = 
        ((IData)(TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree)
          ? (IData)(TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick)
          : (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__policyPick));
    vlSelfRef.TestFaVictimSelector__DOT__victimR = 
        ((IData)(TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree)
          ? (IData)(TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick)
          : (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__policyPick));
    vlSelfRef.TestFaVictimSelector__DOT__victimC = 
        ((IData)(TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree)
          ? (IData)(TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick)
          : (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__policyPick));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex 
        = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__reservedMask;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex 
        = ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
           | (0x00ffU & ((IData)(1U) << (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP))));
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 0U;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 7U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 7U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 7U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 6U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 6U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 6U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 5U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 5U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 4U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 4U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 3U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 3U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 2U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 2U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                   >> 1U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 1U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__validP)) 
               & (~ (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex))))) {
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2 = 0U;
    }
    TestFaVictimSelector__DOT__dutP__DOT__secondVictim 
        = ((IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__anyInv2)
            ? (IData)(TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__inv2)
            : ([&]() {
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask 
                    = TestFaVictimSelector__DOT__dutP__DOT__unnamedblk9__DOT__ex;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base 
                    = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruVictim;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                    = vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 0U;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base), (IData)(8U));
                if ((1U & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                              >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(1U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(2U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(3U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(4U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(5U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(6U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e 
                    = VL_MODDIVS_III(32, ((IData)(7U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__Vfuncout 
                    = vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick;
            }(), (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__Vfuncout)));
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex 
        = vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__reservedMask;
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex 
        = ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
           | (0x00ffU & ((IData)(1U) << (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimR))));
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 0U;
    TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 7U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 7U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 7U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 6U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 6U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 6U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 5U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 5U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 4U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 4U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 3U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 3U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 2U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 2U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validR) 
                   >> 1U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 1U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__validR)) 
               & (~ (IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex))))) {
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2 = 0U;
    }
    TestFaVictimSelector__DOT__dutR__DOT__secondVictim 
        = ((IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__anyInv2)
            ? (IData)(TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__inv2)
            : ([&]() {
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask 
                    = TestFaVictimSelector__DOT__dutR__DOT__unnamedblk9__DOT__ex;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base 
                    = (7U & VL_MODDIVS_III(32, ((IData)(1U) 
                                                + (7U 
                                                   & (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsr))), (IData)(8U)));
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                    = vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 0U;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base), (IData)(8U));
                if ((1U & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                              >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(1U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(2U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(3U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(4U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(5U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(6U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e 
                    = VL_MODDIVS_III(32, ((IData)(7U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base)), (IData)(8U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found)) 
                           & (~ ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask) 
                                 >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e)))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__Vfuncout 
                    = vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick;
            }(), (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__Vfuncout)));
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex 
        = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__reservedMask;
    TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0 = 1U;
    if ((5U >= (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimC))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex 
            = (((~ ((IData)(1U) << (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimC))) 
                & (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex)) 
               | (0x3fU & ((IData)(TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0) 
                           << (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimC))));
    }
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 0U;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 0U;
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 5U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex) 
                                 >> 5U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 5U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 4U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex) 
                                 >> 4U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 4U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 3U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex) 
                                 >> 3U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 3U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 2U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex) 
                                 >> 2U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 2U;
    }
    if ((1U & ((~ ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validC) 
                   >> 1U)) & (~ ((IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex) 
                                 >> 1U))))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 1U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__validC)) 
               & (~ (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex))))) {
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 1U;
        TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 0U;
    }
    TestFaVictimSelector__DOT__dutC__DOT__secondVictim 
        = ((IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2)
            ? (IData)(TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2)
            : ([&]() {
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask 
                    = TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base 
                    = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruVictim;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                    = vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 0U;
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e 
                    = VL_MODDIVS_III(32, (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base), (IData)(6U));
                if ((1U & (~ ((5U >= (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)) 
                              && (1U & ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask) 
                                        >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e))))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e 
                    = VL_MODDIVS_III(32, ((IData)(1U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base)), (IData)(6U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found)) 
                           & (~ ((5U >= (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)) 
                                 && (1U & ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask) 
                                           >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)))))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e 
                    = VL_MODDIVS_III(32, ((IData)(2U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base)), (IData)(6U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found)) 
                           & (~ ((5U >= (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)) 
                                 && (1U & ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask) 
                                           >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)))))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e 
                    = VL_MODDIVS_III(32, ((IData)(3U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base)), (IData)(6U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found)) 
                           & (~ ((5U >= (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)) 
                                 && (1U & ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask) 
                                           >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)))))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e 
                    = VL_MODDIVS_III(32, ((IData)(4U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base)), (IData)(6U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found)) 
                           & (~ ((5U >= (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)) 
                                 && (1U & ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask) 
                                           >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)))))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e 
                    = VL_MODDIVS_III(32, ((IData)(5U) 
                                          + (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base)), (IData)(6U));
                if ((1U & ((~ (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found)) 
                           & (~ ((5U >= (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)) 
                                 && (1U & ((IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask) 
                                           >> (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e)))))))) {
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick 
                        = (7U & vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e);
                    vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 1U;
                }
                vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__Vfuncout 
                    = vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick;
            }(), (IData)(vlSelfRef.__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__Vfuncout)));
    vlSelfRef.TestFaVictimSelector__DOT__resEntryP[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__victimP;
    vlSelfRef.TestFaVictimSelector__DOT__resEntryP[1U] 
        = (vlSelfRef.TestFaVictimSelector__DOT__resReqP
           [0U] ? (IData)(TestFaVictimSelector__DOT__dutP__DOT__secondVictim)
            : (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP));
    vlSelfRef.TestFaVictimSelector__DOT__resEntryR[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__victimR;
    vlSelfRef.TestFaVictimSelector__DOT__resEntryR[1U] 
        = (vlSelfRef.TestFaVictimSelector__DOT__resReqR
           [0U] ? (IData)(TestFaVictimSelector__DOT__dutR__DOT__secondVictim)
            : (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimR));
    vlSelfRef.TestFaVictimSelector__DOT__resEntryC[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__victimC;
    vlSelfRef.TestFaVictimSelector__DOT__resEntryC[1U] 
        = (vlSelfRef.TestFaVictimSelector__DOT__resReqC
           [0U] ? (IData)(TestFaVictimSelector__DOT__dutC__DOT__secondVictim)
            : (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimC));
}

VL_ATTR_COLD void VTestFaVictimSelector___024root___eval_stl(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_stl\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered[0U])) {
        VTestFaVictimSelector___024root___stl_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD bool VTestFaVictimSelector___024root___eval_phase__stl(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_phase__stl\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VstlExecute;
    // Body
    VTestFaVictimSelector___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = VTestFaVictimSelector___024root___trigger_anySet__stl(vlSelfRef.__VstlTriggered);
    if (__VstlExecute) {
        VTestFaVictimSelector___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

bool VTestFaVictimSelector___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaVictimSelector___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(VTestFaVictimSelector___024root___trigger_anySet__act(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @(posedge TestFaVictimSelector.clk)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 1U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 1 is active: @(negedge TestFaVictimSelector.clk)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 2U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 2 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void VTestFaVictimSelector___024root___ctor_var_reset(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___ctor_var_reset\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->vlNamep);
    vlSelf->TestFaVictimSelector__DOT__clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7093343369446085164ull);
    vlSelf->TestFaVictimSelector__DOT__rst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11661382621651924810ull);
    vlSelf->TestFaVictimSelector__DOT__errorCount = 0;
    vlSelf->TestFaVictimSelector__DOT__validP = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6960252288012534874ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__touchVP[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6653154066738983313ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__touchEP[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 9677996145432082277ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resReqP[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4500446808220288319ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resSlotP[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9677431399516370380ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resGrantP[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14865962755520256601ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resEntryP[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 5238617141156082339ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__relReqP[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1036001454725797729ull);
    }
    vlSelf->TestFaVictimSelector__DOT__victimP = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 6848427685476791534ull);
    vlSelf->TestFaVictimSelector__DOT__validR = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 12718312020197750702ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resReqR[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7496604353746975369ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resSlotR[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4781604434195152052ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resGrantR[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8997901231253947084ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resEntryR[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 4232427952753702159ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__relReqR[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9011075795221012414ull);
    }
    vlSelf->TestFaVictimSelector__DOT__victimR = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 14171061796678918987ull);
    vlSelf->TestFaVictimSelector__DOT__validC = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 4614086218373672196ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__touchVC[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13651063589796392570ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__touchEC[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 1755234676113259249ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resReqC[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7526207676216611576ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resSlotC[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 674812171458797226ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resGrantC[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 335336371486223592ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__resEntryC[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 2435699152543538545ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__relReqC[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14540876727260101355ull);
    }
    vlSelf->TestFaVictimSelector__DOT__victimC = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 6928142364630770457ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__dutP__DOT__resValid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6928084150720085721ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__dutP__DOT__resEntry[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 12595114270224072688ull);
    }
    vlSelf->TestFaVictimSelector__DOT__dutP__DOT__reservedMask = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 906895550609220497ull);
    vlSelf->TestFaVictimSelector__DOT__dutP__DOT__plruState = VL_SCOPED_RAND_RESET_I(7, __VscopeHash, 14003741720507125061ull);
    vlSelf->TestFaVictimSelector__DOT__dutP__DOT__plruVictim = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 4073633923699783405ull);
    vlSelf->TestFaVictimSelector__DOT__dutP__DOT__policyPick = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 8142520435616267394ull);
    vlSelf->TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st = VL_SCOPED_RAND_RESET_I(7, __VscopeHash, 7907959521847006919ull);
    vlSelf->TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 = 0;
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__dutR__DOT__resValid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8869858528199003358ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__dutR__DOT__resEntry[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 11247469513888996479ull);
    }
    vlSelf->TestFaVictimSelector__DOT__dutR__DOT__reservedMask = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 466130703890873603ull);
    vlSelf->TestFaVictimSelector__DOT__dutR__DOT__lfsr = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 15588406169740726719ull);
    vlSelf->TestFaVictimSelector__DOT__dutR__DOT__lfsrFeedback = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7426451476875838321ull);
    vlSelf->TestFaVictimSelector__DOT__dutR__DOT__policyPick = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 17250189587194945491ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__dutC__DOT__resValid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16910018760688803990ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaVictimSelector__DOT__dutC__DOT__resEntry[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 12874135866157770310ull);
    }
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT__reservedMask = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 14237666138936933161ull);
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT__plruState = VL_SCOPED_RAND_RESET_I(7, __VscopeHash, 1736490544960779836ull);
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT__plruVictim = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 6685534341583716398ull);
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT__policyPick = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 8963741308969798158ull);
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st = VL_SCOPED_RAND_RESET_I(7, __VscopeHash, 12874091191107667091ull);
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h6beba215__0 = 0;
    vlSelf->TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__Vfuncout = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__Vfuncout = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__Vfuncout = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found = 0;
    vlSelf->__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VstlTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggered[__Vi0] = 0;
    }
    vlSelf->__Vtrigprevexpr___TOP__TestFaVictimSelector__DOT__clk__0 = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VnbaTriggered[__Vi0] = 0;
    }
}
