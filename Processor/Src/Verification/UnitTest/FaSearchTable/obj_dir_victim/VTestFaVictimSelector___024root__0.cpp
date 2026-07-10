// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VTestFaVictimSelector.h for the primary calling header

#include "VTestFaVictimSelector__pch.h"

VlCoroutine VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__0(VTestFaVictimSelector___024root* vlSelf);
VlCoroutine VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__1(VTestFaVictimSelector___024root* vlSelf);

void VTestFaVictimSelector___024root___eval_initial(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_initial\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__0(vlSelf);
    VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__1(vlSelf);
}

VlCoroutine VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__0(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__0\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__touchVR;
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        TestFaVictimSelector__DOT__touchVR[__Vi0] = 0;
    }
    VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__touchER;
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        TestFaVictimSelector__DOT__touchER[__Vi0] = 0;
    }
    CData/*2:0*/ TestFaVictimSelector__DOT__rx;
    TestFaVictimSelector__DOT__rx = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__ry;
    TestFaVictimSelector__DOT__ry = 0;
    CData/*7:0*/ TestFaVictimSelector__DOT__seen;
    TestFaVictimSelector__DOT__seen = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__cnt;
    TestFaVictimSelector__DOT__cnt = 0;
    SData/*15:0*/ TestFaVictimSelector__DOT__tbRand;
    TestFaVictimSelector__DOT__tbRand = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__unnamedblk1_1__DOT____Vrepeat0;
    TestFaVictimSelector__DOT__unnamedblk1_1__DOT____Vrepeat0 = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__unnamedblk2__DOT__i;
    TestFaVictimSelector__DOT__unnamedblk2__DOT__i = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__unnamedblk3__DOT__i;
    TestFaVictimSelector__DOT__unnamedblk3__DOT__i = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__unnamedblk5__DOT__i;
    TestFaVictimSelector__DOT__unnamedblk5__DOT__i = 0;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__1__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__1__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__1__msg;
    IData/*31:0*/ __Vtask_TestFaVictimSelector__DOT__TouchP__2__e;
    __Vtask_TestFaVictimSelector__DOT__TouchP__2__e = 0;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__3__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__3__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__3__msg;
    IData/*31:0*/ __Vtask_TestFaVictimSelector__DOT__TouchP__4__e;
    __Vtask_TestFaVictimSelector__DOT__TouchP__4__e = 0;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__5__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__5__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__5__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__6__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__6__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__6__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__7__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__7__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__7__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__8__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__8__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__8__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__9__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__9__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__9__msg;
    IData/*31:0*/ __Vtask_TestFaVictimSelector__DOT__TouchP__10__e;
    __Vtask_TestFaVictimSelector__DOT__TouchP__10__e = 0;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__11__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__11__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__11__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__12__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__12__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__12__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__13__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__13__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__13__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__14__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__14__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__14__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__15__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__15__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__15__msg;
    CData/*0:0*/ __Vtask_TestFaVictimSelector__DOT__Check__16__cond;
    __Vtask_TestFaVictimSelector__DOT__Check__16__cond = 0;
    std::string __Vtask_TestFaVictimSelector__DOT__Check__16__msg;
    // Body
    vlSelfRef.TestFaVictimSelector__DOT__validP = 0xffU;
    vlSelfRef.TestFaVictimSelector__DOT__validR = 0xffU;
    vlSelfRef.TestFaVictimSelector__DOT__validC = 0x3fU;
    vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchEP[0U] = 0U;
    TestFaVictimSelector__DOT__touchVR[0U] = 0U;
    TestFaVictimSelector__DOT__touchER[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchVC[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchEC[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqP[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resSlotP[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqR[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resSlotR[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqC[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resSlotC[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__relReqP[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__relReqR[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__relReqC[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchVP[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchEP[1U] = 0U;
    TestFaVictimSelector__DOT__touchVR[1U] = 0U;
    TestFaVictimSelector__DOT__touchER[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchVC[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__touchEC[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqP[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resSlotP[1U] = 1U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqR[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resSlotR[1U] = 1U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqC[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resSlotC[1U] = 1U;
    vlSelfRef.TestFaVictimSelector__DOT__relReqP[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__relReqR[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__relReqC[1U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__rst = 1U;
    TestFaVictimSelector__DOT__unnamedblk1_1__DOT____Vrepeat0 = 4U;
    while (VL_LTS_III(32, 0U, TestFaVictimSelector__DOT__unnamedblk1_1__DOT____Vrepeat0)) {
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             139);
        TestFaVictimSelector__DOT__unnamedblk1_1__DOT____Vrepeat0 
            = (TestFaVictimSelector__DOT__unnamedblk1_1__DOT____Vrepeat0 
               - (IData)(1U));
    }
    vlSelfRef.TestFaVictimSelector__DOT__rst = 0U;
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         141);
    VL_WRITEF_NX("--- T6a: tree-PLRU directed behavior ---\n",0);
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         146);
    __Vtask_TestFaVictimSelector__DOT__Check__1__msg = "T6a: all-zero state picks entry 0"s;
    __Vtask_TestFaVictimSelector__DOT__Check__1__cond 
        = (0U == (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__1__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__1__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaVictimSelector__DOT__TouchP__2__e = 0U;
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         125);
    vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 1U;
    vlSelfRef.TestFaVictimSelector__DOT__touchEP[0U] 
        = (7U & __Vtask_TestFaVictimSelector__DOT__TouchP__2__e);
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         127);
    vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 0U;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         149);
    __Vtask_TestFaVictimSelector__DOT__Check__3__msg = "T6a: after touch(0) the pick crosses the root"s;
    __Vtask_TestFaVictimSelector__DOT__Check__3__cond 
        = (4U == (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__3__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__3__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaVictimSelector__DOT__TouchP__4__e = 4U;
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         125);
    vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 1U;
    vlSelfRef.TestFaVictimSelector__DOT__touchEP[0U] 
        = (7U & __Vtask_TestFaVictimSelector__DOT__TouchP__4__e);
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         127);
    vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 0U;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         152);
    __Vtask_TestFaVictimSelector__DOT__Check__5__msg = "T6a: after touch(0),touch(4) pick is 2"s;
    __Vtask_TestFaVictimSelector__DOT__Check__5__cond 
        = (2U == (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__5__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__5__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    VL_WRITEF_NX("--- T6b: invalid-first override ---\n",0);
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         158);
    vlSelfRef.TestFaVictimSelector__DOT__validP = (0xdfU 
                                                   & (IData)(vlSelfRef.TestFaVictimSelector__DOT__validP));
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         160);
    __Vtask_TestFaVictimSelector__DOT__Check__6__msg = "T6b: invalid entry preferred (PLRU)"s;
    __Vtask_TestFaVictimSelector__DOT__Check__6__cond 
        = (5U == (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__6__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__6__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    vlSelfRef.TestFaVictimSelector__DOT__validP = (0x00000020U 
                                                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__validP));
    vlSelfRef.TestFaVictimSelector__DOT__validR = (0xf7U 
                                                   & (IData)(vlSelfRef.TestFaVictimSelector__DOT__validR));
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         164);
    __Vtask_TestFaVictimSelector__DOT__Check__7__msg = "T6b: invalid entry preferred (RANDOM)"s;
    __Vtask_TestFaVictimSelector__DOT__Check__7__cond 
        = (3U == (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimR));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__7__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__7__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    vlSelfRef.TestFaVictimSelector__DOT__validR = (8U 
                                                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__validR));
    VL_WRITEF_NX("--- T5: reservation exclusivity ---\n",0);
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         172);
    vlSelfRef.TestFaVictimSelector__DOT__resReqP[0U] = 1U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqP[1U] = 1U;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         174);
    __Vtask_TestFaVictimSelector__DOT__Check__8__msg = "T5: both reserves granted"s;
    __Vtask_TestFaVictimSelector__DOT__Check__8__cond 
        = (vlSelfRef.TestFaVictimSelector__DOT__resGrantP
           [0U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantP
           [1U]);
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__8__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__8__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    TestFaVictimSelector__DOT__rx = vlSelfRef.TestFaVictimSelector__DOT__resEntryP
        [0U];
    TestFaVictimSelector__DOT__ry = vlSelfRef.TestFaVictimSelector__DOT__resEntryP
        [1U];
    __Vtask_TestFaVictimSelector__DOT__Check__9__msg = "T5: same-cycle reserves get DISTINCT victims"s;
    __Vtask_TestFaVictimSelector__DOT__Check__9__cond 
        = ((IData)(TestFaVictimSelector__DOT__rx) != (IData)(TestFaVictimSelector__DOT__ry));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__9__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__9__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         178);
    vlSelfRef.TestFaVictimSelector__DOT__resReqP[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__resReqP[1U] = 0U;
    TestFaVictimSelector__DOT__unnamedblk2__DOT__i = 0U;
    while (VL_GTS_III(32, 0x00000020U, TestFaVictimSelector__DOT__unnamedblk2__DOT__i)) {
        __Vtask_TestFaVictimSelector__DOT__TouchP__10__e 
            = VL_MODDIVS_III(32, TestFaVictimSelector__DOT__unnamedblk2__DOT__i, (IData)(8U));
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             125);
        vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 1U;
        vlSelfRef.TestFaVictimSelector__DOT__touchEP[0U] 
            = (7U & __Vtask_TestFaVictimSelector__DOT__TouchP__10__e);
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             127);
        vlSelfRef.TestFaVictimSelector__DOT__touchVP[0U] = 0U;
        co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                             nullptr, 
                                             "TestFaVictimSelector.sv", 
                                             184);
        __Vtask_TestFaVictimSelector__DOT__Check__11__msg = "T5: reserved entries never proposed"s;
        __Vtask_TestFaVictimSelector__DOT__Check__11__cond 
            = (((IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP) 
                != (IData)(TestFaVictimSelector__DOT__rx)) 
               & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP) 
                  != (IData)(TestFaVictimSelector__DOT__ry)));
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__11__cond)))))) {
            vlSelfRef.TestFaVictimSelector__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__11__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        TestFaVictimSelector__DOT__unnamedblk2__DOT__i 
            = ((IData)(1U) + TestFaVictimSelector__DOT__unnamedblk2__DOT__i);
    }
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         190);
    vlSelfRef.TestFaVictimSelector__DOT__relReqP[0U] = 1U;
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         192);
    vlSelfRef.TestFaVictimSelector__DOT__relReqP[0U] = 0U;
    vlSelfRef.TestFaVictimSelector__DOT__validP = (
                                                   (~ 
                                                    ((IData)(1U) 
                                                     << (IData)(TestFaVictimSelector__DOT__rx))) 
                                                   & (IData)(vlSelfRef.TestFaVictimSelector__DOT__validP));
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         195);
    __Vtask_TestFaVictimSelector__DOT__Check__12__msg = "T5: released+invalid entry proposed again"s;
    __Vtask_TestFaVictimSelector__DOT__Check__12__cond 
        = ((IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP) 
           == (IData)(TestFaVictimSelector__DOT__rx));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__12__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__12__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    vlSelfRef.TestFaVictimSelector__DOT__validP = ((IData)(vlSelfRef.TestFaVictimSelector__DOT__validP) 
                                                   | (0x00ffU 
                                                      & ((IData)(1U) 
                                                         << (IData)(TestFaVictimSelector__DOT__rx))));
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         198);
    vlSelfRef.TestFaVictimSelector__DOT__relReqP[1U] = 1U;
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         200);
    vlSelfRef.TestFaVictimSelector__DOT__relReqP[1U] = 0U;
    VL_WRITEF_NX("--- T6c: randomized policy coverage + exclusion ---\n",0);
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         207);
    vlSelfRef.TestFaVictimSelector__DOT__resReqR[0U] = 1U;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaVictimSelector.sv", 
                                         209);
    TestFaVictimSelector__DOT__rx = vlSelfRef.TestFaVictimSelector__DOT__resEntryR
        [0U];
    co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaVictimSelector.clk)", 
                                                         "TestFaVictimSelector.sv", 
                                                         211);
    vlSelfRef.TestFaVictimSelector__DOT__resReqR[0U] = 0U;
    TestFaVictimSelector__DOT__seen = 0U;
    TestFaVictimSelector__DOT__unnamedblk3__DOT__i = 0U;
    while (VL_GTS_III(32, 0x000000c8U, TestFaVictimSelector__DOT__unnamedblk3__DOT__i)) {
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             217);
        vlSelfRef.TestFaVictimSelector__DOT__resReqR[1U] = 1U;
        co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                             nullptr, 
                                             "TestFaVictimSelector.sv", 
                                             219);
        __Vtask_TestFaVictimSelector__DOT__Check__13__msg = "T6c: reserved entry never selected"s;
        __Vtask_TestFaVictimSelector__DOT__Check__13__cond 
            = (vlSelfRef.TestFaVictimSelector__DOT__resEntryR
               [1U] != (IData)(TestFaVictimSelector__DOT__rx));
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__13__cond)))))) {
            vlSelfRef.TestFaVictimSelector__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__13__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        TestFaVictimSelector__DOT__seen = ((IData)(TestFaVictimSelector__DOT__seen) 
                                           | (0x00ffU 
                                              & ((IData)(1U) 
                                                 << 
                                                 vlSelfRef.TestFaVictimSelector__DOT__resEntryR
                                                 [1U])));
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             222);
        vlSelfRef.TestFaVictimSelector__DOT__resReqR[1U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__relReqR[1U] = 1U;
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             225);
        vlSelfRef.TestFaVictimSelector__DOT__relReqR[1U] = 0U;
        TestFaVictimSelector__DOT__unnamedblk3__DOT__i 
            = ((IData)(1U) + TestFaVictimSelector__DOT__unnamedblk3__DOT__i);
    }
    TestFaVictimSelector__DOT__cnt = 0U;
    if ((1U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((2U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((4U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((8U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((0x00000010U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((0x00000020U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((0x00000040U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    if ((0x00000080U & (IData)(TestFaVictimSelector__DOT__seen))) {
        TestFaVictimSelector__DOT__cnt = ((IData)(1U) 
                                          + TestFaVictimSelector__DOT__cnt);
    }
    __Vtask_TestFaVictimSelector__DOT__Check__14__msg = "T6c: reserved entry absent from coverage set"s;
    __Vtask_TestFaVictimSelector__DOT__Check__14__cond 
        = (1U & (~ ((IData)(TestFaVictimSelector__DOT__seen) 
                    >> (IData)(TestFaVictimSelector__DOT__rx))));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__14__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__14__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaVictimSelector__DOT__Check__15__msg = "T6c: all non-reserved entries eventually selected"s;
    __Vtask_TestFaVictimSelector__DOT__Check__15__cond 
        = VL_LTES_III(32, 7U, TestFaVictimSelector__DOT__cnt);
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__15__cond)))))) {
        vlSelfRef.TestFaVictimSelector__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__15__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    VL_WRITEF_NX("--- T6d: phantom clamp (ENTRY_NUM=6) ---\n",0);
    TestFaVictimSelector__DOT__tbRand = 0x5a5aU;
    TestFaVictimSelector__DOT__unnamedblk5__DOT__i = 0U;
    while (VL_GTS_III(32, 0x000001f4U, TestFaVictimSelector__DOT__unnamedblk5__DOT__i)) {
        co_await vlSelfRef.__VtrigSched_h2b45739c__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaVictimSelector.clk)", 
                                                             "TestFaVictimSelector.sv", 
                                                             239);
        vlSelfRef.TestFaVictimSelector__DOT__touchVC[0U] = 1U;
        vlSelfRef.TestFaVictimSelector__DOT__touchEC[0U] 
            = (7U & VL_MODDIV_III(32, (IData)(TestFaVictimSelector__DOT__tbRand), (IData)(6U)));
        TestFaVictimSelector__DOT__tbRand = ((0x0000fffeU 
                                              & ((IData)(TestFaVictimSelector__DOT__tbRand) 
                                                 << 1U)) 
                                             | (1U 
                                                & VL_REDXOR_16(
                                                               (0xb400U 
                                                                & (IData)(TestFaVictimSelector__DOT__tbRand)))));
        co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                             nullptr, 
                                             "TestFaVictimSelector.sv", 
                                             243);
        __Vtask_TestFaVictimSelector__DOT__Check__16__msg = "T6d: pick never lands on a phantom"s;
        __Vtask_TestFaVictimSelector__DOT__Check__16__cond 
            = VL_GTS_III(32, 6U, (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimC));
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaVictimSelector__DOT__Check__16__cond)))))) {
            vlSelfRef.TestFaVictimSelector__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaVictimSelector__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaVictimSelector__DOT__Check__16__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        TestFaVictimSelector__DOT__unnamedblk5__DOT__i 
            = ((IData)(1U) + TestFaVictimSelector__DOT__unnamedblk5__DOT__i);
    }
    vlSelfRef.TestFaVictimSelector__DOT__touchVC[0U] = 0U;
    if ((0U == vlSelfRef.TestFaVictimSelector__DOT__errorCount)) {
        VL_WRITEF_NX("==== ALL FaVictimSelector TESTS PASSED ====\n",0);
    } else {
        VL_WRITEF_NX("==== %0d FAILURES ====\n",0,32,
                     vlSelfRef.TestFaVictimSelector__DOT__errorCount);
    }
    VL_FINISH_MT("TestFaVictimSelector.sv", 253, "");
}

VlCoroutine VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__1(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_initial__TOP__Vtiming__1\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    while (VL_LIKELY(!vlSymsp->_vm_contextp__->gotFinish())) {
        co_await vlSelfRef.__VdlySched.delay(0x0000000000001388ULL, 
                                             nullptr, 
                                             "TestFaVictimSelector.sv", 
                                             23);
        vlSelfRef.TestFaVictimSelector__DOT__clk = 
            (1U & (~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__clk)));
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaVictimSelector___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

void VTestFaVictimSelector___024root___eval_triggers__act(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_triggers__act\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(
                                                    ((vlSelfRef.__VdlySched.awaitingCurrentTime() 
                                                      << 2U) 
                                                     | ((((~ (IData)(vlSelfRef.TestFaVictimSelector__DOT__clk)) 
                                                          & (IData)(vlSelfRef.__Vtrigprevexpr___TOP__TestFaVictimSelector__DOT__clk__0)) 
                                                         << 1U) 
                                                        | ((IData)(vlSelfRef.TestFaVictimSelector__DOT__clk) 
                                                           & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__TestFaVictimSelector__DOT__clk__0)))))));
    vlSelfRef.__Vtrigprevexpr___TOP__TestFaVictimSelector__DOT__clk__0 
        = vlSelfRef.TestFaVictimSelector__DOT__clk;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VTestFaVictimSelector___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
}

bool VTestFaVictimSelector___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___trigger_anySet__act\n"); );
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

void VTestFaVictimSelector___024root___act_comb__TOP__0(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___act_comb__TOP__0\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick;
    TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree;
    TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__secondVictim;
    TestFaVictimSelector__DOT__dutP__DOT__secondVictim = 0;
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
    CData/*5:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0;
    TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0 = 0;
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

void VTestFaVictimSelector___024root___eval_act(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_act\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((6ULL & vlSelfRef.__VactTriggered[0U])) {
        VTestFaVictimSelector___024root___act_comb__TOP__0(vlSelf);
    }
}

void VTestFaVictimSelector___024root___nba_sequent__TOP__0(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___nba_sequent__TOP__0\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__nodeIdx = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__e = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir;
    TestFaVictimSelector__DOT__dutP__DOT__unnamedblk4__DOT__dir = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__nodeIdx = 0;
    IData/*31:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__e = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk4__DOT__dir = 0;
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
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__state;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__state = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__state;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__state = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel;
    __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel = 0;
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
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__state;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__state = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__Vfuncout;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__Vfuncout = 0;
    CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__state;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__state = 0;
    CData/*6:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s = 0;
    IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx = 0;
    CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel;
    __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel = 0;
    CData/*6:0*/ __Vdly__TestFaVictimSelector__DOT__dutP__DOT__plruState;
    __Vdly__TestFaVictimSelector__DOT__dutP__DOT__plruState = 0;
    SData/*15:0*/ __Vdly__TestFaVictimSelector__DOT__dutR__DOT__lfsr;
    __Vdly__TestFaVictimSelector__DOT__dutR__DOT__lfsr = 0;
    CData/*6:0*/ __Vdly__TestFaVictimSelector__DOT__dutC__DOT__plruState;
    __Vdly__TestFaVictimSelector__DOT__dutC__DOT__plruState = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v0;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v0 = 0;
    CData/*2:0*/ __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2;
    __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2;
    __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 = 0;
    CData/*2:0*/ __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3;
    __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3;
    __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v0;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v0 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v2;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v2 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v3;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v3 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4;
    __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5;
    __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v0;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v0 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v2;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v2 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v3;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v3 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4;
    __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5;
    __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v0;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v0 = 0;
    CData/*2:0*/ __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2;
    __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2;
    __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 = 0;
    CData/*2:0*/ __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3;
    __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3;
    __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v0;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v0 = 0;
    CData/*2:0*/ __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2;
    __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2;
    __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 = 0;
    CData/*2:0*/ __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3;
    __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3;
    __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v0;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v0 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v2;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v2 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v3;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v3 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4;
    __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4 = 0;
    CData/*0:0*/ __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5;
    __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5 = 0;
    // Body
    __Vdly__TestFaVictimSelector__DOT__dutR__DOT__lfsr 
        = vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsr;
    __Vdly__TestFaVictimSelector__DOT__dutP__DOT__plruState 
        = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruState;
    __Vdly__TestFaVictimSelector__DOT__dutC__DOT__plruState 
        = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruState;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v0 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v2 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v3 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v0 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v2 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v3 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v0 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v0 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v0 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v2 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v3 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v0 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 = 0U;
    __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 = 0U;
    if (vlSelfRef.TestFaVictimSelector__DOT__rst) {
        __Vdly__TestFaVictimSelector__DOT__dutR__DOT__lfsr = 0xace1U;
        __Vdly__TestFaVictimSelector__DOT__dutP__DOT__plruState = 0U;
        __Vdly__TestFaVictimSelector__DOT__dutC__DOT__plruState = 0U;
        __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v0 = 1U;
        __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v0 = 1U;
        __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v0 = 1U;
        __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v0 = 1U;
        __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v0 = 1U;
        __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v0 = 1U;
    } else {
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqR
             [0U] | vlSelfRef.TestFaVictimSelector__DOT__resReqR
             [1U])) {
            __Vdly__TestFaVictimSelector__DOT__dutR__DOT__lfsr 
                = ((0x0000fffeU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsr) 
                                   << 1U)) | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsrFeedback));
        }
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st 
            = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruState;
        if (vlSelfRef.TestFaVictimSelector__DOT__touchVP
            [0U]) {
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__touchEP
                [0U];
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__state;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__Vfuncout;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__touchVP
            [1U]) {
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__touchEP
                [1U];
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__state;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__19__Vfuncout;
        }
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqP
             [0U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantP
             [0U])) {
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryP
                [0U];
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__state;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__Vfuncout;
            __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotP
                [0U];
            __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4 = 1U;
            __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryP
                [0U];
            __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotP
                [0U];
            __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2 = 1U;
        }
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqP
             [1U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantP
             [1U])) {
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryP
                [1U];
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__state;
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__PlruTouchMaskVal__20__Vfuncout;
            __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotP
                [1U];
            __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5 = 1U;
            __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryP
                [1U];
            __VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotP
                [1U];
            __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3 = 1U;
        }
        __Vdly__TestFaVictimSelector__DOT__dutP__DOT__plruState 
            = vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st;
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st 
            = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruState;
        if (vlSelfRef.TestFaVictimSelector__DOT__touchVC
            [0U]) {
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__touchEC
                [0U];
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__state;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                = (0x3bU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__Vfuncout;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__touchVC
            [1U]) {
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__touchEC
                [1U];
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__state;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s 
                = (0x3bU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__25__Vfuncout;
        }
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqC
             [0U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantC
             [0U])) {
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryC
                [0U];
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__state;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                = (0x3bU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__Vfuncout;
            __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotC
                [0U];
            __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4 = 1U;
            __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryC
                [0U];
            __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotC
                [0U];
            __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2 = 1U;
        }
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqC
             [1U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantC
             [1U])) {
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__state 
                = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryC
                [1U];
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__state;
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry) 
                         >> 2U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                = ((0x7eU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s)) 
                   | (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx 
                = ((IData)(1U) + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel 
                = (1U & ((IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry) 
                         >> 1U));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel 
                = (1U & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__entry));
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0 
                = (1U & (~ (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            if ((6U >= (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) {
                __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                    = (((~ ((IData)(1U) << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))) 
                        & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s)) 
                       | (0x7fU & ((IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0) 
                                   << (7U & __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx))));
            }
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx 
                = ((IData)(1U) + (VL_MULS_III(32, (IData)(2U), __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__nodeIdx) 
                                  + (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__bitAtLevel)));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s 
                = (0x3bU & (IData)(__Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s));
            __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__Vfuncout 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__s;
            vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st 
                = __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__PlruTouchMaskVal__26__Vfuncout;
            __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotC
                [1U];
            __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5 = 1U;
            __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryC
                [1U];
            __VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotC
                [1U];
            __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3 = 1U;
        }
        __Vdly__TestFaVictimSelector__DOT__dutC__DOT__plruState 
            = vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st;
        if (vlSelfRef.TestFaVictimSelector__DOT__relReqR
            [0U]) {
            __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v2 = 1U;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__relReqR
            [1U]) {
            __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v3 = 1U;
        }
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqR
             [0U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantR
             [0U])) {
            __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotR
                [0U];
            __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4 = 1U;
            __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryR
                [0U];
            __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotR
                [0U];
            __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2 = 1U;
        }
        if ((vlSelfRef.TestFaVictimSelector__DOT__resReqR
             [1U] & vlSelfRef.TestFaVictimSelector__DOT__resGrantR
             [1U])) {
            __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotR
                [1U];
            __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5 = 1U;
            __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 
                = vlSelfRef.TestFaVictimSelector__DOT__resEntryR
                [1U];
            __VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 
                = vlSelfRef.TestFaVictimSelector__DOT__resSlotR
                [1U];
            __VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3 = 1U;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__relReqP
            [0U]) {
            __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v2 = 1U;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__relReqP
            [1U]) {
            __VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v3 = 1U;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__relReqC
            [0U]) {
            __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v2 = 1U;
        }
        if (vlSelfRef.TestFaVictimSelector__DOT__relReqC
            [1U]) {
            __VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v3 = 1U;
        }
    }
    vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__lfsr 
        = __Vdly__TestFaVictimSelector__DOT__dutR__DOT__lfsr;
    vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__plruState 
        = __Vdly__TestFaVictimSelector__DOT__dutP__DOT__plruState;
    vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__plruState 
        = __Vdly__TestFaVictimSelector__DOT__dutC__DOT__plruState;
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v0) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid[0U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v2) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid[0U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v3) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid[__VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v4] = 1U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resValid[__VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resValid__v5] = 1U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v0) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid[0U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v2) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid[0U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v3) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid[__VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v4] = 1U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resValid[__VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resValid__v5] = 1U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v0) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resEntry[0U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resEntry[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resEntry[__VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2] 
            = __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v2;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3) {
        vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__resEntry[__VdlyDim0__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3] 
            = __VdlyVal__TestFaVictimSelector__DOT__dutR__DOT__resEntry__v3;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v0) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resEntry[0U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resEntry[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resEntry[__VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2] 
            = __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v2;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3) {
        vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__resEntry[__VdlyDim0__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3] 
            = __VdlyVal__TestFaVictimSelector__DOT__dutP__DOT__resEntry__v3;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v0) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid[0U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v2) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid[0U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v3) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid[__VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v4] = 1U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resValid[__VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resValid__v5] = 1U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v0) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry[0U] = 0U;
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry[1U] = 0U;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry[__VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2] 
            = __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v2;
    }
    if (__VdlySet__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3) {
        vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__resEntry[__VdlyDim0__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3] 
            = __VdlyVal__TestFaVictimSelector__DOT__dutC__DOT__resEntry__v3;
    }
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
}

void VTestFaVictimSelector___024root___nba_comb__TOP__0(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___nba_comb__TOP__0\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.TestFaVictimSelector__DOT__resGrantR[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqR
        [0U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantR[1U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqR
        [1U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantP[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqP
        [0U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantP[1U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqP
        [1U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantC[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqC
        [0U];
    vlSelfRef.TestFaVictimSelector__DOT__resGrantC[1U] 
        = vlSelfRef.TestFaVictimSelector__DOT__resReqC
        [1U];
}

void VTestFaVictimSelector___024root___nba_comb__TOP__1(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___nba_comb__TOP__1\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick;
    TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree;
    TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__secondVictim;
    TestFaVictimSelector__DOT__dutP__DOT__secondVictim = 0;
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
    CData/*5:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__ex = 0;
    CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__inv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2;
    TestFaVictimSelector__DOT__dutC__DOT__unnamedblk9__DOT__anyInv2 = 0;
    CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0;
    TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_hac8e4b7c__0 = 0;
    // Body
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
    vlSelfRef.TestFaVictimSelector__DOT__victimR = 
        ((IData)(TestFaVictimSelector__DOT__dutR__DOT__anyInvalidFree)
          ? (IData)(TestFaVictimSelector__DOT__dutR__DOT__invalidFirstPick)
          : (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutR__DOT__policyPick));
    vlSelfRef.TestFaVictimSelector__DOT__victimP = 
        ((IData)(TestFaVictimSelector__DOT__dutP__DOT__anyInvalidFree)
          ? (IData)(TestFaVictimSelector__DOT__dutP__DOT__invalidFirstPick)
          : (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutP__DOT__policyPick));
    vlSelfRef.TestFaVictimSelector__DOT__victimC = 
        ((IData)(TestFaVictimSelector__DOT__dutC__DOT__anyInvalidFree)
          ? (IData)(TestFaVictimSelector__DOT__dutC__DOT__invalidFirstPick)
          : (IData)(vlSelfRef.TestFaVictimSelector__DOT__dutC__DOT__policyPick));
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
    vlSelfRef.TestFaVictimSelector__DOT__resEntryR[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__victimR;
    vlSelfRef.TestFaVictimSelector__DOT__resEntryR[1U] 
        = (vlSelfRef.TestFaVictimSelector__DOT__resReqR
           [0U] ? (IData)(TestFaVictimSelector__DOT__dutR__DOT__secondVictim)
            : (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimR));
    vlSelfRef.TestFaVictimSelector__DOT__resEntryP[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__victimP;
    vlSelfRef.TestFaVictimSelector__DOT__resEntryP[1U] 
        = (vlSelfRef.TestFaVictimSelector__DOT__resReqP
           [0U] ? (IData)(TestFaVictimSelector__DOT__dutP__DOT__secondVictim)
            : (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimP));
    vlSelfRef.TestFaVictimSelector__DOT__resEntryC[0U] 
        = vlSelfRef.TestFaVictimSelector__DOT__victimC;
    vlSelfRef.TestFaVictimSelector__DOT__resEntryC[1U] 
        = (vlSelfRef.TestFaVictimSelector__DOT__resReqC
           [0U] ? (IData)(TestFaVictimSelector__DOT__dutC__DOT__secondVictim)
            : (IData)(vlSelfRef.TestFaVictimSelector__DOT__victimC));
}

void VTestFaVictimSelector___024root___eval_nba(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_nba\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VTestFaVictimSelector___024root___nba_sequent__TOP__0(vlSelf);
    }
    if ((6ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VTestFaVictimSelector___024root___nba_comb__TOP__0(vlSelf);
    }
    if ((7ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VTestFaVictimSelector___024root___nba_comb__TOP__1(vlSelf);
    }
}

void VTestFaVictimSelector___024root___timing_commit(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___timing_commit\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((! (2ULL & vlSelfRef.__VactTriggered[0U]))) {
        vlSelfRef.__VtrigSched_h2b45739c__0.commit(
                                                   "@(negedge TestFaVictimSelector.clk)");
    }
}

void VTestFaVictimSelector___024root___timing_resume(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___timing_resume\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((2ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VtrigSched_h2b45739c__0.resume(
                                                   "@(negedge TestFaVictimSelector.clk)");
    }
    if ((4ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VdlySched.resume();
    }
}

void VTestFaVictimSelector___024root___trigger_orInto__act(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___trigger_orInto__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool VTestFaVictimSelector___024root___eval_phase__act(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_phase__act\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VactExecute;
    // Body
    VTestFaVictimSelector___024root___eval_triggers__act(vlSelf);
    VTestFaVictimSelector___024root___timing_commit(vlSelf);
    VTestFaVictimSelector___024root___trigger_orInto__act(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    __VactExecute = VTestFaVictimSelector___024root___trigger_anySet__act(vlSelfRef.__VactTriggered);
    if (__VactExecute) {
        VTestFaVictimSelector___024root___timing_resume(vlSelf);
        VTestFaVictimSelector___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

void VTestFaVictimSelector___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool VTestFaVictimSelector___024root___eval_phase__nba(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_phase__nba\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = VTestFaVictimSelector___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        VTestFaVictimSelector___024root___eval_nba(vlSelf);
        VTestFaVictimSelector___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void VTestFaVictimSelector___024root___eval(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            VTestFaVictimSelector___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("TestFaVictimSelector.sv", 17, "", "NBA region did not converge after 100 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00000064U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                VTestFaVictimSelector___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                VL_FATAL_MT("TestFaVictimSelector.sv", 17, "", "Active region did not converge after 100 tries");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
        } while (VTestFaVictimSelector___024root___eval_phase__act(vlSelf));
    } while (VTestFaVictimSelector___024root___eval_phase__nba(vlSelf));
}

#ifdef VL_DEBUG
void VTestFaVictimSelector___024root___eval_debug_assertions(VTestFaVictimSelector___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaVictimSelector___024root___eval_debug_assertions\n"); );
    VTestFaVictimSelector__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}
#endif  // VL_DEBUG
