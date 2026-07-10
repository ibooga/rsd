// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VTestFaSearchTable.h for the primary calling header

#include "VTestFaSearchTable__pch.h"

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_static__TOP(VTestFaSearchTable___024root* vlSelf);

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_static(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_static\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VTestFaSearchTable___024root___eval_static__TOP(vlSelf);
    vlSelfRef.__Vtrigprevexpr___TOP__TestFaSearchTable__DOT__clk__0 = 0U;
}

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_static__TOP(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_static__TOP\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.TestFaSearchTable__DOT__clk = 0U;
    vlSelfRef.TestFaSearchTable__DOT__errorCount = 0U;
}

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_final(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_final\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaSearchTable___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
VL_ATTR_COLD bool VTestFaSearchTable___024root___eval_phase__stl(VTestFaSearchTable___024root* vlSelf);

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_settle(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_settle\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VstlIterCount;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            VTestFaSearchTable___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
#endif
            VL_FATAL_MT("TestFaSearchTable.sv", 18, "", "Settle region did not converge after 100 tries");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
    } while (VTestFaSearchTable___024root___eval_phase__stl(vlSelf));
}

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_triggers__stl(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_triggers__stl\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VstlTriggered
                                      [0U]) | (IData)((IData)(vlSelfRef.__VstlFirstIteration)));
    vlSelfRef.__VstlFirstIteration = 0U;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VTestFaSearchTable___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
    }
#endif
}

VL_ATTR_COLD bool VTestFaSearchTable___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaSearchTable___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(VTestFaSearchTable___024root___trigger_anySet__stl(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD bool VTestFaSearchTable___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___trigger_anySet__stl\n"); );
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

VL_ATTR_COLD void VTestFaSearchTable___024root___stl_sequent__TOP__0(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___stl_sequent__TOP__0\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ TestFaSearchTable__DOT__dut__DOT__newAllocFound;
    TestFaSearchTable__DOT__dut__DOT__newAllocFound = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e;
    TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e;
    TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e;
    TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e = 0;
    // Body
    vlSelfRef.TestFaSearchTable__DOT__entryEpoch[0U] 
        = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
        [0U];
    vlSelfRef.TestFaSearchTable__DOT__entryEpoch[1U] 
        = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
        [1U];
    vlSelfRef.TestFaSearchTable__DOT__entryEpoch[2U] 
        = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
        [2U];
    vlSelfRef.TestFaSearchTable__DOT__entryEpoch[3U] 
        = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
        [3U];
    if (vlSelfRef.TestFaSearchTable__DOT__pendingRead) {
        vlSelfRef.TestFaSearchTable__DOT__scanTag[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [0U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [1U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[2U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [2U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[3U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [3U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[4U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [4U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[5U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [5U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[6U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [6U];
        vlSelfRef.TestFaSearchTable__DOT__scanTag[7U] 
            = vlSelfRef.TestFaSearchTable__DOT__mem
            [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
            [7U];
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[0U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [0U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[1U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [1U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[2U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [2U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[3U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [3U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[4U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [4U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[5U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [5U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[6U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [6U]);
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[7U] 
            = (1U & vlSelfRef.TestFaSearchTable__DOT__memValid
               [vlSelfRef.TestFaSearchTable__DOT__pendingRow]
               [7U]);
    } else {
        vlSelfRef.TestFaSearchTable__DOT__scanTag[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[4U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[5U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[6U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTag[7U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[4U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[5U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[6U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__scanTagValid[7U] = 0U;
    }
    vlSelfRef.TestFaSearchTable__DOT__queryPresent[0U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[0U] = 1U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[0U] = 1U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[0U] = 1U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[0U] = 1U;
    }
    vlSelfRef.TestFaSearchTable__DOT__queryPresent[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__queryHitWay[0U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [0U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [1U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [2U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [3U];
    }
    vlSelfRef.TestFaSearchTable__DOT__queryHitWay[1U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [0U];
    }
    vlSelfRef.TestFaSearchTable__DOT__queryHitRow[0U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [0U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [1U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [2U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [3U];
    }
    vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [0U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [1U];
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [1U];
    }
    vlSelfRef.TestFaSearchTable__DOT__queryHit[0U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHit[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [0U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHit[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [1U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHit[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [2U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHit[0U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [3U];
    }
    vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [0U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [1U];
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [2U];
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [2U];
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [2U];
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[0U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[0U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[0U] = 0U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[0U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[0U] = 1U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[0U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[0U] = 2U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[0U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[0U] = 3U;
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[1U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[1U] = 0U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[1U] = 1U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[1U] = 2U;
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID[1U] = 3U;
    }
    TestFaSearchTable__DOT__dut__DOT__newAllocFound = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID = 0U;
    TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e 
        = VL_MODDIVS_III(32, (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr), (IData)(4U));
    if ((1U & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
               [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e)]))) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(1U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr)), (IData)(4U));
    if ((1U & ((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
               & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
                  [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e)])))) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(2U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr)), (IData)(4U));
    if ((1U & ((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
               & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
                  [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e)])))) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(3U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr)), (IData)(4U));
    if ((1U & ((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
               & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
                  [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e)])))) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk9__DOT__unnamedblk10__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e 
        = VL_MODDIVS_III(32, (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr), (IData)(4U));
    if ((((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
          & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
          [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)]) 
         & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
         [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)])) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(1U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr)), (IData)(4U));
    if ((((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
          & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
          [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)]) 
         & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
         [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)])) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(2U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr)), (IData)(4U));
    if ((((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
          & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
          [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)]) 
         & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
         [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)])) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(3U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr)), (IData)(4U));
    if ((((~ (IData)(TestFaSearchTable__DOT__dut__DOT__newAllocFound)) 
          & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
          [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)]) 
         & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
         [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e)])) {
        TestFaSearchTable__DOT__dut__DOT__newAllocFound = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk11__DOT__unnamedblk12__DOT__e);
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAlloc = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocGrant[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocID[0U] = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__allocReq[0U]) {
        if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match
            [0U]) {
            vlSelfRef.TestFaSearchTable__DOT__allocGrant[0U] = 1U;
            vlSelfRef.TestFaSearchTable__DOT__allocID[0U] 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID
                [0U];
        } else if (TestFaSearchTable__DOT__dut__DOT__newAllocFound) {
            vlSelfRef.TestFaSearchTable__DOT__allocGrant[0U] = 1U;
            vlSelfRef.TestFaSearchTable__DOT__allocID[0U] 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAlloc = 1U;
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__allocGrant[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocID[1U] = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__allocReq[1U]) {
        if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match
            [1U]) {
            vlSelfRef.TestFaSearchTable__DOT__allocGrant[1U] = 1U;
            vlSelfRef.TestFaSearchTable__DOT__allocID[1U] 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID
                [1U];
        } else if (((IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAlloc) 
                    & (vlSelfRef.TestFaSearchTable__DOT__allocTag
                       [1U] == vlSelfRef.TestFaSearchTable__DOT__allocTag
                       [0U]))) {
            vlSelfRef.TestFaSearchTable__DOT__allocGrant[1U] = 1U;
            vlSelfRef.TestFaSearchTable__DOT__allocID[1U] 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__allocEpoch[0U] 
        = (3U & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match
                 [0U] ? vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
                 [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID
                 [0U]] : ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID])));
    vlSelfRef.TestFaSearchTable__DOT__allocEpoch[1U] 
        = (3U & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__match
                 [1U] ? vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
                 [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__matchID
                 [1U]] : ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID])));
    vlSelfRef.TestFaSearchTable__DOT__scanCollided 
        = ((IData)(vlSelfRef.TestFaSearchTable__DOT__collideNext) 
           & (IData)(vlSelfRef.TestFaSearchTable__DOT__pendingRead));
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
        [0U]) {
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [0U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [0U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [0U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [0U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [0U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [0U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [0U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [0U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [0U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [0U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 1U;
            }
        }
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [1U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [1U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [0U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [0U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [0U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [0U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [0U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [0U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [1U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [0U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[0U] = 1U;
            }
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
        [1U]) {
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [0U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [0U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [1U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [1U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [1U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [1U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [1U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [1U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [0U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [1U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 1U;
            }
        }
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [1U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [1U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [1U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [1U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [1U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [1U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [1U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [1U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [1U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [1U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[1U] = 1U;
            }
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
        [2U]) {
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [0U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [0U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [2U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [2U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [2U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [2U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [2U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [2U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [0U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [2U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 1U;
            }
        }
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [1U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [1U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [2U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [2U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [2U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [2U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [2U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [2U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [1U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [2U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[2U] = 1U;
            }
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
        [3U]) {
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [0U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [0U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [3U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [3U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [3U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [3U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [3U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [3U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [0U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [3U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 1U;
            }
        }
        if (vlSelfRef.TestFaSearchTable__DOT__snoopWE
            [1U]) {
            if ((vlSelfRef.TestFaSearchTable__DOT__snoopValid
                 [1U] & (vlSelfRef.TestFaSearchTable__DOT__snoopTag
                         [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                         [3U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 1U;
            }
            if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                   [3U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                   [3U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                            [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
                            [3U])) & (vlSelfRef.TestFaSearchTable__DOT__snoopWay
                                      [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
                                      [3U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 1U;
            }
            if (((~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
                  [3U]) & (vlSelfRef.TestFaSearchTable__DOT__snoopRow
                           [1U] < vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                           [3U]))) {
                vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop[3U] = 1U;
            }
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision[2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision[3U] = 0U;
    if (((((IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifValid) 
           & (IData)(vlSelfRef.TestFaSearchTable__DOT__scanCollided)) 
          & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
             [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID] 
             == (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifSerial))) 
         & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision[vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID] = 1U;
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart[0U] 
        = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop
           [0U] | vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision
           [0U]);
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart[1U] 
        = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop
           [1U] | vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision
           [1U]);
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart[2U] 
        = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop
           [2U] | vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision
           [2U]);
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart[3U] 
        = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartBySnoop
           [3U] | vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restartByCollision
           [3U]);
    vlSelfRef.TestFaSearchTable__DOT__entryDone[0U] 
        = ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [0U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
            [0U]) & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                     [0U]));
    vlSelfRef.TestFaSearchTable__DOT__entryDone[1U] 
        = ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [1U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
            [1U]) & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                     [1U]));
    vlSelfRef.TestFaSearchTable__DOT__entryDone[2U] 
        = ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [2U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
            [2U]) & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                     [2U]));
    vlSelfRef.TestFaSearchTable__DOT__entryDone[3U] 
        = ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [3U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
            [3U]) & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                     [3U]));
    vlSelfRef.TestFaSearchTable__DOT__queryDone[0U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[0U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [0U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [0U]));
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[0U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [1U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [1U]));
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[0U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [2U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [2U]));
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [0U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[0U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [3U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [3U]));
    }
    vlSelfRef.TestFaSearchTable__DOT__queryDone[1U] = 0U;
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [0U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [0U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[1U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [0U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [0U]));
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [1U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [1U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[1U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [1U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [1U]));
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [2U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [2U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryDone[1U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [2U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [2U]));
    }
    if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
         [3U] & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                 [3U] == vlSelfRef.TestFaSearchTable__DOT__queryTag
                 [1U]))) {
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [3U];
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [3U];
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [3U];
        vlSelfRef.TestFaSearchTable__DOT__queryDone[1U] 
            = (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
               [3U] & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                       [3U]));
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick = 0U;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID = 0U;
    TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e 
        = VL_MODDIVS_III(32, (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPtr), (IData)(4U));
    if ((((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
           [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)] 
           & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
              [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
          & (8U > vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
             [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
         & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(1U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPtr)), (IData)(4U));
    if ((((((~ (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick)) 
            & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]) 
           & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
              [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
          & (8U > vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
             [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
         & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(2U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPtr)), (IData)(4U));
    if ((((((~ (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick)) 
            & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]) 
           & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
              [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
          & (8U > vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
             [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
         & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e);
    }
    TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e 
        = VL_MODDIVS_III(32, ((IData)(3U) + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPtr)), (IData)(4U));
    if ((((((~ (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick)) 
            & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]) 
           & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_
              [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
          & (8U > vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
             [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)])) 
         & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
            [(3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e)]))) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID 
            = (3U & TestFaSearchTable__DOT__dut__DOT__unnamedblk5__DOT__unnamedblk6__DOT__e);
    }
    vlSelfRef.TestFaSearchTable__DOT__scanReq = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick;
    vlSelfRef.TestFaSearchTable__DOT__scanRow = (7U 
                                                 & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                                                 [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID]);
}

VL_ATTR_COLD void VTestFaSearchTable___024root___eval_stl(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_stl\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered[0U])) {
        VTestFaSearchTable___024root___stl_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD bool VTestFaSearchTable___024root___eval_phase__stl(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_phase__stl\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VstlExecute;
    // Body
    VTestFaSearchTable___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = VTestFaSearchTable___024root___trigger_anySet__stl(vlSelfRef.__VstlTriggered);
    if (__VstlExecute) {
        VTestFaSearchTable___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

bool VTestFaSearchTable___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaSearchTable___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(VTestFaSearchTable___024root___trigger_anySet__act(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @(posedge TestFaSearchTable.clk)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 1U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 1 is active: @(negedge TestFaSearchTable.clk)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 2U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 2 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void VTestFaSearchTable___024root___ctor_var_reset(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___ctor_var_reset\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->vlNamep);
    vlSelf->TestFaSearchTable__DOT__clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10026597286328323930ull);
    vlSelf->TestFaSearchTable__DOT__rst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2082499433585618978ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__allocReq[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12646192575866201276ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__allocTag[__Vi0] = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 9623758181658266190ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__allocGrant[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11753310297521806659ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__allocID[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 9277872610097810883ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__allocEpoch[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 15464404376016664377ull);
    }
    vlSelf->TestFaSearchTable__DOT__scanReq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8133028779343693575ull);
    vlSelf->TestFaSearchTable__DOT__scanRow = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 9549946442714630990ull);
    vlSelf->TestFaSearchTable__DOT__scanGrant = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13271370848667660419ull);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__scanTag[__Vi0] = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 13406289268209570956ull);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__scanTagValid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15368035082261296097ull);
    }
    vlSelf->TestFaSearchTable__DOT__scanCollided = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3597182707778109623ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__queryTag[__Vi0] = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 5985271913321340543ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__queryPresent[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10493428060246838667ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__queryDone[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11393202758522986899ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__queryHit[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14091280095351596245ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__queryHitRow[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 7565818361336857406ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__queryHitWay[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 12892196932777416246ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__snoopWE[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5303407800908076944ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__snoopRow[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 17706290066401757518ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__snoopWay[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 18047041544793744945ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__snoopTag[__Vi0] = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 3396019533354527422ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__snoopValid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2197779199299971937ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__entryDone[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6768408127042576487ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__entryEpoch[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 7846275528663009507ull);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        for (int __Vi1 = 0; __Vi1 < 8; ++__Vi1) {
            vlSelf->TestFaSearchTable__DOT__mem[__Vi0][__Vi1] = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 6102073885315135980ull);
        }
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        for (int __Vi1 = 0; __Vi1 < 8; ++__Vi1) {
            vlSelf->TestFaSearchTable__DOT__memValid[__Vi0][__Vi1] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14637625623023650015ull);
        }
    }
    vlSelf->TestFaSearchTable__DOT__pendingRead = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11428806674022023500ull);
    vlSelf->TestFaSearchTable__DOT__pendingRow = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 5705632905414890201ull);
    vlSelf->TestFaSearchTable__DOT__collideNext = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 598272147937622197ull);
    vlSelf->TestFaSearchTable__DOT__errorCount = 0;
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__idT[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 1905351653222332576ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__epT[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 11073003161112962090ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__valid_[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10573815095496489506ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__tag_[__Vi0] = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 10223047622957464321ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__done_[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7124591395075213900ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__curRow_[__Vi0] = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 11606314875981514676ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__hit_[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5567251272653736984ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__hitRow_[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 2204515649445555934ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__hitWay_[__Vi0] = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 9137242310375250086ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__epoch_[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 1961725372465700480ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__serial_[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5431929527135830558ull);
    }
    vlSelf->TestFaSearchTable__DOT__dut__DOT__ifValid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13501225291147084353ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__ifID = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 18314535147831185973ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__ifRow = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 1030547549786771794ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__ifSerial = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1874458196666619853ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__scanPtr = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 7139928237633258239ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__allocPtr = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 11303965973770742951ull);
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__restartBySnoop[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12873559772147564798ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__restartByCollision[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6606861174064909092ull);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__restart[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3302977464117779546ull);
    }
    vlSelf->TestFaSearchTable__DOT__dut__DOT__scanPick = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13394920822941215620ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__scanPickID = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 6196050543305767919ull);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__match[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12809776427649518346ull);
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->TestFaSearchTable__DOT__dut__DOT__matchID[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 16059577087695484016ull);
    }
    vlSelf->TestFaSearchTable__DOT__dut__DOT__newAlloc = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8090685987729908305ull);
    vlSelf->TestFaSearchTable__DOT__dut__DOT__newAllocID = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 9700509272904479100ull);
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VstlTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggered[__Vi0] = 0;
    }
    vlSelf->__Vtrigprevexpr___TOP__TestFaSearchTable__DOT__clk__0 = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VnbaTriggered[__Vi0] = 0;
    }
}
