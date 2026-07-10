// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VTestFaSearchTable.h for the primary calling header

#include "VTestFaSearchTable__pch.h"

VlCoroutine VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__0(VTestFaSearchTable___024root* vlSelf);
VlCoroutine VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__1(VTestFaSearchTable___024root* vlSelf);

void VTestFaSearchTable___024root___eval_initial(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_initial\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__0(vlSelf);
    VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__1(vlSelf);
}

VlCoroutine VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__0(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__0\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*1:0*/ TestFaSearchTable__DOT__id0;
    TestFaSearchTable__DOT__id0 = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__id1;
    TestFaSearchTable__DOT__id1 = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__idA;
    TestFaSearchTable__DOT__idA = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__idB;
    TestFaSearchTable__DOT__idB = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__ep0;
    TestFaSearchTable__DOT__ep0 = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__ep1;
    TestFaSearchTable__DOT__ep1 = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__epA;
    TestFaSearchTable__DOT__epA = 0;
    CData/*1:0*/ TestFaSearchTable__DOT__epB;
    TestFaSearchTable__DOT__epB = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__cyc0;
    TestFaSearchTable__DOT__cyc0 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__cyc7;
    TestFaSearchTable__DOT__cyc7 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__cycMiss;
    TestFaSearchTable__DOT__cycMiss = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__cyc;
    TestFaSearchTable__DOT__cyc = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__waitCnt;
    TestFaSearchTable__DOT__waitCnt = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_1__DOT____Vrepeat0;
    TestFaSearchTable__DOT__unnamedblk1_1__DOT____Vrepeat0 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_2__DOT____Vrepeat1;
    TestFaSearchTable__DOT__unnamedblk1_2__DOT____Vrepeat1 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_3__DOT____Vrepeat2;
    TestFaSearchTable__DOT__unnamedblk1_3__DOT____Vrepeat2 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_4__DOT____Vrepeat3;
    TestFaSearchTable__DOT__unnamedblk1_4__DOT____Vrepeat3 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_5__DOT____Vrepeat4;
    TestFaSearchTable__DOT__unnamedblk1_5__DOT____Vrepeat4 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_6__DOT____Vrepeat5;
    TestFaSearchTable__DOT__unnamedblk1_6__DOT____Vrepeat5 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_7__DOT____Vrepeat6;
    TestFaSearchTable__DOT__unnamedblk1_7__DOT____Vrepeat6 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_8__DOT____Vrepeat7;
    TestFaSearchTable__DOT__unnamedblk1_8__DOT____Vrepeat7 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_9__DOT____Vrepeat8;
    TestFaSearchTable__DOT__unnamedblk1_9__DOT____Vrepeat8 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk1_10__DOT____Vrepeat9;
    TestFaSearchTable__DOT__unnamedblk1_10__DOT____Vrepeat9 = 0;
    IData/*31:0*/ TestFaSearchTable__DOT__unnamedblk5__DOT__i;
    TestFaSearchTable__DOT__unnamedblk5__DOT__i = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__2__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__2__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__2__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__2__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__2__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__2__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__3__cond;
    __Vtask_TestFaSearchTable__DOT__Check__3__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__3__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__4__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__4__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__4__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__4__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__4__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__4__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__5__cond;
    __Vtask_TestFaSearchTable__DOT__Check__5__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__5__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__6__cond;
    __Vtask_TestFaSearchTable__DOT__Check__6__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__6__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__7__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__7__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__7__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__7__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__7__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__7__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__8__cond;
    __Vtask_TestFaSearchTable__DOT__Check__8__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__8__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__9__cond;
    __Vtask_TestFaSearchTable__DOT__Check__9__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__9__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__10__cond;
    __Vtask_TestFaSearchTable__DOT__Check__10__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__10__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__12__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__12__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__12__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__12__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__12__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__12__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__13__cond;
    __Vtask_TestFaSearchTable__DOT__Check__13__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__13__msg;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__14__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__14__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__14__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__14__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__15__cond;
    __Vtask_TestFaSearchTable__DOT__Check__15__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__15__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__16__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__16__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__16__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__16__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__16__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__16__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__17__cond;
    __Vtask_TestFaSearchTable__DOT__Check__17__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__17__msg;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__18__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__18__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__18__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__18__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__19__cond;
    __Vtask_TestFaSearchTable__DOT__Check__19__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__19__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__20__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__20__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__20__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__20__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__20__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__20__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__21__cond;
    __Vtask_TestFaSearchTable__DOT__Check__21__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__21__msg;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__22__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__22__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__22__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__22__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__23__cond;
    __Vtask_TestFaSearchTable__DOT__Check__23__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__23__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__24__cond;
    __Vtask_TestFaSearchTable__DOT__Check__24__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__24__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__26__cond;
    __Vtask_TestFaSearchTable__DOT__Check__26__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__26__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__27__cond;
    __Vtask_TestFaSearchTable__DOT__Check__27__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__27__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__28__cond;
    __Vtask_TestFaSearchTable__DOT__Check__28__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__28__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__29__cond;
    __Vtask_TestFaSearchTable__DOT__Check__29__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__29__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__30__cond;
    __Vtask_TestFaSearchTable__DOT__Check__30__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__30__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__32__cond;
    __Vtask_TestFaSearchTable__DOT__Check__32__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__32__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__33__cond;
    __Vtask_TestFaSearchTable__DOT__Check__33__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__33__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__34__cond;
    __Vtask_TestFaSearchTable__DOT__Check__34__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__34__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__35__cond;
    __Vtask_TestFaSearchTable__DOT__Check__35__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__35__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__36__cond;
    __Vtask_TestFaSearchTable__DOT__Check__36__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__36__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__38__cond;
    __Vtask_TestFaSearchTable__DOT__Check__38__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__38__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__39__cond;
    __Vtask_TestFaSearchTable__DOT__Check__39__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__39__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__40__cond;
    __Vtask_TestFaSearchTable__DOT__Check__40__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__40__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__41__cond;
    __Vtask_TestFaSearchTable__DOT__Check__41__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__41__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__42__cond;
    __Vtask_TestFaSearchTable__DOT__Check__42__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__42__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__43__row;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__row = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__43__way;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__way = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__43__t;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__43__v;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__v = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__44__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__44__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__44__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__44__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__45__cond;
    __Vtask_TestFaSearchTable__DOT__Check__45__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__45__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__47__cond;
    __Vtask_TestFaSearchTable__DOT__Check__47__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__47__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__48__cond;
    __Vtask_TestFaSearchTable__DOT__Check__48__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__48__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__49__cond;
    __Vtask_TestFaSearchTable__DOT__Check__49__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__49__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__50__cond;
    __Vtask_TestFaSearchTable__DOT__Check__50__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__50__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__51__cond;
    __Vtask_TestFaSearchTable__DOT__Check__51__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__51__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__52__row;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__row = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__52__way;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__way = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__52__t;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__52__v;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__v = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__53__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__53__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__53__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__53__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__54__cond;
    __Vtask_TestFaSearchTable__DOT__Check__54__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__54__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__56__cond;
    __Vtask_TestFaSearchTable__DOT__Check__56__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__56__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__57__cond;
    __Vtask_TestFaSearchTable__DOT__Check__57__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__57__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__58__cond;
    __Vtask_TestFaSearchTable__DOT__Check__58__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__58__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__59__cond;
    __Vtask_TestFaSearchTable__DOT__Check__59__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__59__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__60__cond;
    __Vtask_TestFaSearchTable__DOT__Check__60__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__60__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__62__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__62__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__62__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__62__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__62__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__62__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__63__cond;
    __Vtask_TestFaSearchTable__DOT__Check__63__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__63__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__64__row;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__row = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__64__way;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__way = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__64__t;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__WriteTag__64__v;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__v = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__65__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__65__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__65__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__65__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__66__cond;
    __Vtask_TestFaSearchTable__DOT__Check__66__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__66__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__68__cond;
    __Vtask_TestFaSearchTable__DOT__Check__68__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__68__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__69__cond;
    __Vtask_TestFaSearchTable__DOT__Check__69__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__69__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__70__cond;
    __Vtask_TestFaSearchTable__DOT__Check__70__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__70__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__71__cond;
    __Vtask_TestFaSearchTable__DOT__Check__71__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__71__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__72__cond;
    __Vtask_TestFaSearchTable__DOT__Check__72__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__72__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__73__cond;
    __Vtask_TestFaSearchTable__DOT__Check__73__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__73__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__75__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__75__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__75__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__75__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__75__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__75__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__76__cond;
    __Vtask_TestFaSearchTable__DOT__Check__76__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__76__msg;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__77__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__77__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__77__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__77__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__78__cond;
    __Vtask_TestFaSearchTable__DOT__Check__78__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__78__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__80__cond;
    __Vtask_TestFaSearchTable__DOT__Check__80__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__80__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__81__cond;
    __Vtask_TestFaSearchTable__DOT__Check__81__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__81__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__82__cond;
    __Vtask_TestFaSearchTable__DOT__Check__82__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__82__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__83__cond;
    __Vtask_TestFaSearchTable__DOT__Check__83__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__83__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__84__cond;
    __Vtask_TestFaSearchTable__DOT__Check__84__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__84__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__85__cond;
    __Vtask_TestFaSearchTable__DOT__Check__85__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__85__msg;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__87__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__87__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__87__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__87__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__87__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__87__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__88__cond;
    __Vtask_TestFaSearchTable__DOT__Check__88__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__88__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__89__cond;
    __Vtask_TestFaSearchTable__DOT__Check__89__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__89__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__90__cond;
    __Vtask_TestFaSearchTable__DOT__Check__90__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__90__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__91__t;
    __Vtask_TestFaSearchTable__DOT__Alloc__91__t = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__91__id;
    __Vtask_TestFaSearchTable__DOT__Alloc__91__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__Alloc__91__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__91__ep = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__92__cond;
    __Vtask_TestFaSearchTable__DOT__Check__92__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__92__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__93__cond;
    __Vtask_TestFaSearchTable__DOT__Check__93__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__93__msg;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__94__id;
    __Vtask_TestFaSearchTable__DOT__WaitDone__94__id = 0;
    CData/*1:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__94__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__94__ep = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles;
    __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__95__cond;
    __Vtask_TestFaSearchTable__DOT__Check__95__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__95__msg;
    IData/*18:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__t;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__t = 0;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expHit;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expHit = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expRow;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expRow = 0;
    IData/*31:0*/ __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expWay;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expWay = 0;
    std::string __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__97__cond;
    __Vtask_TestFaSearchTable__DOT__Check__97__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__97__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__98__cond;
    __Vtask_TestFaSearchTable__DOT__Check__98__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__98__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__99__cond;
    __Vtask_TestFaSearchTable__DOT__Check__99__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__99__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__100__cond;
    __Vtask_TestFaSearchTable__DOT__Check__100__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__100__msg;
    CData/*0:0*/ __Vtask_TestFaSearchTable__DOT__Check__101__cond;
    __Vtask_TestFaSearchTable__DOT__Check__101__cond = 0;
    std::string __Vtask_TestFaSearchTable__DOT__Check__101__msg;
    // Body
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopRow[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopWay[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopTag[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopValid[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocReq[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__queryTag[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopRow[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopWay[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopTag[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__snoopValid[1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__scanGrant = 1U;
    vlSelfRef.TestFaSearchTable__DOT__collideNext = 0U;
    vlSelfRef.TestFaSearchTable__DOT__rst = 1U;
    TestFaSearchTable__DOT__unnamedblk1_1__DOT____Vrepeat0 = 4U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_1__DOT____Vrepeat0)) {
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             190);
        TestFaSearchTable__DOT__unnamedblk1_1__DOT____Vrepeat0 
            = (TestFaSearchTable__DOT__unnamedblk1_1__DOT____Vrepeat0 
               - (IData)(1U));
    }
    vlSelfRef.TestFaSearchTable__DOT__rst = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         192);
    VL_WRITEF_NX("--- T1: allocate / attach / dedup ---\n",0);
    __Vtask_TestFaSearchTable__DOT__Alloc__2__t = 0x00000a11U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__2__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__3__msg = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                                                                     19,
                                                                     __Vtask_TestFaSearchTable__DOT__Alloc__2__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__3__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__3__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__3__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__2__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__2__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__id0 = __Vtask_TestFaSearchTable__DOT__Alloc__2__id;
    TestFaSearchTable__DOT__ep0 = __Vtask_TestFaSearchTable__DOT__Alloc__2__ep;
    __Vtask_TestFaSearchTable__DOT__Alloc__4__t = 0x00000a11U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__4__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__5__msg = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                                                                     19,
                                                                     __Vtask_TestFaSearchTable__DOT__Alloc__4__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__5__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__5__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__5__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__4__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__4__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__id1 = __Vtask_TestFaSearchTable__DOT__Alloc__4__id;
    TestFaSearchTable__DOT__ep1 = __Vtask_TestFaSearchTable__DOT__Alloc__4__ep;
    __Vtask_TestFaSearchTable__DOT__Check__6__msg = "T1: same tag attaches to same entry"s;
    __Vtask_TestFaSearchTable__DOT__Check__6__cond 
        = (((IData)(TestFaSearchTable__DOT__id0) == (IData)(TestFaSearchTable__DOT__id1)) 
           & ((IData)(TestFaSearchTable__DOT__ep0) 
              == (IData)(TestFaSearchTable__DOT__ep1)));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__6__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__6__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__7__t = 0x00000b22U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__7__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__8__msg = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                                                                     19,
                                                                     __Vtask_TestFaSearchTable__DOT__Alloc__7__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__8__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__8__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__8__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__7__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__7__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__idA = __Vtask_TestFaSearchTable__DOT__Alloc__7__id;
    TestFaSearchTable__DOT__epA = __Vtask_TestFaSearchTable__DOT__Alloc__7__ep;
    __Vtask_TestFaSearchTable__DOT__Check__9__msg = "T1: different tag gets a different entry"s;
    __Vtask_TestFaSearchTable__DOT__Check__9__cond 
        = ((IData)(TestFaSearchTable__DOT__idA) != (IData)(TestFaSearchTable__DOT__id0));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__9__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__9__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         204);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] = 0x00000c33U;
    vlSelfRef.TestFaSearchTable__DOT__allocReq[1U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[1U] = 0x00000c33U;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         207);
    __Vtask_TestFaSearchTable__DOT__Check__10__msg = "T1: same-cycle same-tag dual alloc shares one entry"s;
    __Vtask_TestFaSearchTable__DOT__Check__10__cond 
        = ((vlSelfRef.TestFaSearchTable__DOT__allocGrant
            [0U] & vlSelfRef.TestFaSearchTable__DOT__allocGrant
            [1U]) & (vlSelfRef.TestFaSearchTable__DOT__allocID
                     [0U] == vlSelfRef.TestFaSearchTable__DOT__allocID
                     [1U]));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__10__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__10__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         210);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__allocReq[1U] = 0U;
    TestFaSearchTable__DOT__unnamedblk1_2__DOT____Vrepeat1 = 0x00000028U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_2__DOT____Vrepeat1)) {
        co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(posedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             214);
        TestFaSearchTable__DOT__unnamedblk1_2__DOT____Vrepeat1 
            = (TestFaSearchTable__DOT__unnamedblk1_2__DOT____Vrepeat1 
               - (IData)(1U));
    }
    VL_WRITEF_NX("--- T2: constant-time invariant ---\n",0);
    vlSelfRef.TestFaSearchTable__DOT__rst = 1U;
    TestFaSearchTable__DOT__unnamedblk1_3__DOT____Vrepeat2 = 2U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_3__DOT____Vrepeat2)) {
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             219);
        TestFaSearchTable__DOT__unnamedblk1_3__DOT____Vrepeat2 
            = (TestFaSearchTable__DOT__unnamedblk1_3__DOT____Vrepeat2 
               - (IData)(1U));
    }
    vlSelfRef.TestFaSearchTable__DOT__rst = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         219);
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 1U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 2U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 3U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 4U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 5U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 6U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 7U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__11__unnamedblk2__DOT__r = 8U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][3U] = 0x00010000U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][3U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][5U] = 0x00010001U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][5U] = 1U;
    __Vtask_TestFaSearchTable__DOT__Alloc__12__t = 0x00010000U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__12__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__13__msg 
        = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                           19,__Vtask_TestFaSearchTable__DOT__Alloc__12__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__13__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__13__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__13__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__12__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__12__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__id0 = __Vtask_TestFaSearchTable__DOT__Alloc__12__id;
    TestFaSearchTable__DOT__ep0 = __Vtask_TestFaSearchTable__DOT__Alloc__12__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__14__ep 
        = TestFaSearchTable__DOT__ep0;
    __Vtask_TestFaSearchTable__DOT__WaitDone__14__id 
        = TestFaSearchTable__DOT__id0;
    __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__14__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__14__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__14__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__15__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__14__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__15__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__15__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__15__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel0;
            }
        }
        __Vlabel0: ;
    }
    TestFaSearchTable__DOT__cyc0 = __Vtask_TestFaSearchTable__DOT__WaitDone__14__cycles;
    __Vtask_TestFaSearchTable__DOT__Alloc__16__t = 0x00010001U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__16__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__17__msg 
        = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                           19,__Vtask_TestFaSearchTable__DOT__Alloc__16__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__17__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__17__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__17__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__16__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__16__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__id1 = __Vtask_TestFaSearchTable__DOT__Alloc__16__id;
    TestFaSearchTable__DOT__ep1 = __Vtask_TestFaSearchTable__DOT__Alloc__16__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__18__ep 
        = TestFaSearchTable__DOT__ep1;
    __Vtask_TestFaSearchTable__DOT__WaitDone__18__id 
        = TestFaSearchTable__DOT__id1;
    __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__18__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__18__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__18__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__19__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__18__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__19__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__19__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__19__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel1;
            }
        }
        __Vlabel1: ;
    }
    TestFaSearchTable__DOT__cyc7 = __Vtask_TestFaSearchTable__DOT__WaitDone__18__cycles;
    __Vtask_TestFaSearchTable__DOT__Alloc__20__t = 0x00010002U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__20__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__21__msg 
        = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                           19,__Vtask_TestFaSearchTable__DOT__Alloc__20__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__21__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__21__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__21__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__20__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__20__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__idA = __Vtask_TestFaSearchTable__DOT__Alloc__20__id;
    TestFaSearchTable__DOT__epA = __Vtask_TestFaSearchTable__DOT__Alloc__20__ep;
    __Vtask_TestFaSearchTable__DOT__WaitDone__22__ep 
        = TestFaSearchTable__DOT__epA;
    __Vtask_TestFaSearchTable__DOT__WaitDone__22__id 
        = TestFaSearchTable__DOT__idA;
    __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__22__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__22__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__22__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__23__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__22__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__23__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__23__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__23__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel2;
            }
        }
        __Vlabel2: ;
    }
    TestFaSearchTable__DOT__cycMiss = __Vtask_TestFaSearchTable__DOT__WaitDone__22__cycles;
    VL_WRITEF_NX("T2 latencies: hit@row0=%0d, hit@lastrow=%0d, miss=%0d\n",0,
                 32,TestFaSearchTable__DOT__cyc0,32,
                 TestFaSearchTable__DOT__cyc7,32,TestFaSearchTable__DOT__cycMiss);
    __Vtask_TestFaSearchTable__DOT__Check__24__msg = "T2: hit position and hit/miss do NOT change search latency"s;
    __Vtask_TestFaSearchTable__DOT__Check__24__cond 
        = ((TestFaSearchTable__DOT__cyc0 == TestFaSearchTable__DOT__cyc7) 
           & (TestFaSearchTable__DOT__cyc7 == TestFaSearchTable__DOT__cycMiss));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__24__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__24__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name = "T2 row0"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expWay = 3U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expRow = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expHit = 1U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__t = 0x00010000U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__26__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__26__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__26__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__26__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__27__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__27__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__27__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__27__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__28__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__28__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__28__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__28__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__29__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__29__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__29__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__29__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__30__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__25__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__30__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__25__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__30__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__30__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name = "T2 lastrow"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expWay = 5U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expRow = 7U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expHit = 1U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__t = 0x00010001U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__32__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__32__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__32__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__32__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__33__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__33__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__33__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__33__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__34__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__34__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__34__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__34__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__35__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__35__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__35__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__35__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__36__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__31__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__36__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__31__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__36__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__36__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name = "T2 miss"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expWay = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expRow = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expHit = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__t = 0x00010002U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__38__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__38__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__38__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__38__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__39__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__39__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__39__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__39__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__40__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__40__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__40__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__40__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__41__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__41__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__41__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__41__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__42__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__37__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__42__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__37__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__42__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__42__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    VL_WRITEF_NX("--- T3: restart-on-tag-write ---\n",0);
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__v = 1U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__t = 0x00010002U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__way = 1U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__43__row = 2U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         125);
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__snoopRow[0U] 
        = (7U & __Vtask_TestFaSearchTable__DOT__WriteTag__43__row);
    vlSelfRef.TestFaSearchTable__DOT__snoopWay[0U] 
        = (7U & __Vtask_TestFaSearchTable__DOT__WriteTag__43__way);
    vlSelfRef.TestFaSearchTable__DOT__snoopTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__43__t;
    vlSelfRef.TestFaSearchTable__DOT__snoopValid[0U] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__43__v;
    vlSelfRef.TestFaSearchTable__DOT__mem[(7U & __Vtask_TestFaSearchTable__DOT__WriteTag__43__row)][(7U 
                                                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__43__way)] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__43__t;
    vlSelfRef.TestFaSearchTable__DOT__memValid[(7U 
                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__43__row)][(7U 
                                                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__43__way)] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__43__v;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         130);
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 0U;
    TestFaSearchTable__DOT__unnamedblk1_4__DOT____Vrepeat3 = 2U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_4__DOT____Vrepeat3)) {
        co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(posedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             245);
        TestFaSearchTable__DOT__unnamedblk1_4__DOT____Vrepeat3 
            = (TestFaSearchTable__DOT__unnamedblk1_4__DOT____Vrepeat3 
               - (IData)(1U));
    }
    __Vtask_TestFaSearchTable__DOT__WaitDone__44__ep 
        = TestFaSearchTable__DOT__epA;
    __Vtask_TestFaSearchTable__DOT__WaitDone__44__id 
        = TestFaSearchTable__DOT__idA;
    __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__44__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__44__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__44__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__45__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__44__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__45__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__45__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__45__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel3;
            }
        }
        __Vlabel3: ;
    }
    TestFaSearchTable__DOT__cyc = __Vtask_TestFaSearchTable__DOT__WaitDone__44__cycles;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name = "T3a after tag write"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expWay = 1U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expRow = 2U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expHit = 1U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__t = 0x00010002U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__47__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__47__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__47__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__47__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__48__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__48__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__48__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__48__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__49__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__49__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__49__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__49__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__50__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__50__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__50__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__50__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__51__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__46__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__51__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__46__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__51__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__51__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__v = 1U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__t = 0x0001ffffU;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__way = 3U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__52__row = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         125);
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__snoopRow[0U] 
        = (7U & __Vtask_TestFaSearchTable__DOT__WriteTag__52__row);
    vlSelfRef.TestFaSearchTable__DOT__snoopWay[0U] 
        = (7U & __Vtask_TestFaSearchTable__DOT__WriteTag__52__way);
    vlSelfRef.TestFaSearchTable__DOT__snoopTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__52__t;
    vlSelfRef.TestFaSearchTable__DOT__snoopValid[0U] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__52__v;
    vlSelfRef.TestFaSearchTable__DOT__mem[(7U & __Vtask_TestFaSearchTable__DOT__WriteTag__52__row)][(7U 
                                                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__52__way)] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__52__t;
    vlSelfRef.TestFaSearchTable__DOT__memValid[(7U 
                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__52__row)][(7U 
                                                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__52__way)] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__52__v;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         130);
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 0U;
    TestFaSearchTable__DOT__unnamedblk1_5__DOT____Vrepeat4 = 2U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_5__DOT____Vrepeat4)) {
        co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(posedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             251);
        TestFaSearchTable__DOT__unnamedblk1_5__DOT____Vrepeat4 
            = (TestFaSearchTable__DOT__unnamedblk1_5__DOT____Vrepeat4 
               - (IData)(1U));
    }
    __Vtask_TestFaSearchTable__DOT__WaitDone__53__ep 
        = TestFaSearchTable__DOT__ep0;
    __Vtask_TestFaSearchTable__DOT__WaitDone__53__id 
        = TestFaSearchTable__DOT__id0;
    __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__53__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__53__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__53__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__54__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__53__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__54__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__54__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__54__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel4;
            }
        }
        __Vlabel4: ;
    }
    TestFaSearchTable__DOT__cyc = __Vtask_TestFaSearchTable__DOT__WaitDone__53__cycles;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name = "T3b after eviction"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expWay = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expRow = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expHit = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__t = 0x00010000U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__56__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__56__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__56__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__56__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__57__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__57__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__57__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__57__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__58__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__58__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__58__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__58__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__59__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__59__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__59__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__59__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__60__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__55__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__60__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__55__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__60__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__60__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__rst = 1U;
    TestFaSearchTable__DOT__unnamedblk1_6__DOT____Vrepeat5 = 2U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_6__DOT____Vrepeat5)) {
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             256);
        TestFaSearchTable__DOT__unnamedblk1_6__DOT____Vrepeat5 
            = (TestFaSearchTable__DOT__unnamedblk1_6__DOT____Vrepeat5 
               - (IData)(1U));
    }
    vlSelfRef.TestFaSearchTable__DOT__rst = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         256);
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 1U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 2U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 3U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 4U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 5U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 6U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 7U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__61__unnamedblk2__DOT__r = 8U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][2U] = 0x00012345U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][2U] = 1U;
    __Vtask_TestFaSearchTable__DOT__Alloc__62__t = 0x00012345U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__62__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__63__msg 
        = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                           19,__Vtask_TestFaSearchTable__DOT__Alloc__62__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__63__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__63__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__63__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__62__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__62__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__idB = __Vtask_TestFaSearchTable__DOT__Alloc__62__id;
    TestFaSearchTable__DOT__epB = __Vtask_TestFaSearchTable__DOT__Alloc__62__ep;
    TestFaSearchTable__DOT__unnamedblk1_7__DOT____Vrepeat6 = 5U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_7__DOT____Vrepeat6)) {
        co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(posedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             260);
        TestFaSearchTable__DOT__unnamedblk1_7__DOT____Vrepeat6 
            = (TestFaSearchTable__DOT__unnamedblk1_7__DOT____Vrepeat6 
               - (IData)(1U));
    }
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__v = 1U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__t = 0x0001aaaaU;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__way = 7U;
    __Vtask_TestFaSearchTable__DOT__WriteTag__64__row = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         125);
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__snoopRow[0U] 
        = (7U & __Vtask_TestFaSearchTable__DOT__WriteTag__64__row);
    vlSelfRef.TestFaSearchTable__DOT__snoopWay[0U] 
        = (7U & __Vtask_TestFaSearchTable__DOT__WriteTag__64__way);
    vlSelfRef.TestFaSearchTable__DOT__snoopTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__64__t;
    vlSelfRef.TestFaSearchTable__DOT__snoopValid[0U] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__64__v;
    vlSelfRef.TestFaSearchTable__DOT__mem[(7U & __Vtask_TestFaSearchTable__DOT__WriteTag__64__row)][(7U 
                                                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__64__way)] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__64__t;
    vlSelfRef.TestFaSearchTable__DOT__memValid[(7U 
                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__64__row)][(7U 
                                                                                & __Vtask_TestFaSearchTable__DOT__WriteTag__64__way)] 
        = __Vtask_TestFaSearchTable__DOT__WriteTag__64__v;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         130);
    vlSelfRef.TestFaSearchTable__DOT__snoopWE[0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__WaitDone__65__ep 
        = TestFaSearchTable__DOT__epB;
    __Vtask_TestFaSearchTable__DOT__WaitDone__65__id 
        = TestFaSearchTable__DOT__idB;
    __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__65__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__65__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__65__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__66__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__65__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__66__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__66__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__66__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel5;
            }
        }
        __Vlabel5: ;
    }
    TestFaSearchTable__DOT__cyc = __Vtask_TestFaSearchTable__DOT__WaitDone__65__cycles;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name = "T3c after mid-scan restart"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expWay = 2U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expRow = 6U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expHit = 1U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__t = 0x00012345U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__68__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__68__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__68__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__68__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__69__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__69__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__69__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__69__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__70__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__70__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__70__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__70__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__71__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__71__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__71__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__71__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__72__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__67__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__72__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__67__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__72__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__72__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    __Vtask_TestFaSearchTable__DOT__Check__73__msg = "T3c: restart actually re-ran the scan"s;
    __Vtask_TestFaSearchTable__DOT__Check__73__cond 
        = VL_LTS_III(32, 8U, TestFaSearchTable__DOT__cyc);
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__73__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__73__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    VL_WRITEF_NX("--- T4: scan-collision restart ---\n",0);
    vlSelfRef.TestFaSearchTable__DOT__rst = 1U;
    TestFaSearchTable__DOT__unnamedblk1_8__DOT____Vrepeat7 = 2U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_8__DOT____Vrepeat7)) {
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             269);
        TestFaSearchTable__DOT__unnamedblk1_8__DOT____Vrepeat7 
            = (TestFaSearchTable__DOT__unnamedblk1_8__DOT____Vrepeat7 
               - (IData)(1U));
    }
    vlSelfRef.TestFaSearchTable__DOT__rst = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         269);
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 1U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 2U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 3U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 4U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 5U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 6U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 7U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__74__unnamedblk2__DOT__r = 8U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][6U] = 0x0001beefU;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][6U] = 1U;
    __Vtask_TestFaSearchTable__DOT__Alloc__75__t = 0x0001beefU;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__75__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__76__msg 
        = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                           19,__Vtask_TestFaSearchTable__DOT__Alloc__75__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__76__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__76__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__76__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__75__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__75__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__id0 = __Vtask_TestFaSearchTable__DOT__Alloc__75__id;
    TestFaSearchTable__DOT__ep0 = __Vtask_TestFaSearchTable__DOT__Alloc__75__ep;
    TestFaSearchTable__DOT__unnamedblk1_9__DOT____Vrepeat8 = 3U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_9__DOT____Vrepeat8)) {
        co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(posedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             273);
        TestFaSearchTable__DOT__unnamedblk1_9__DOT____Vrepeat8 
            = (TestFaSearchTable__DOT__unnamedblk1_9__DOT____Vrepeat8 
               - (IData)(1U));
    }
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         274);
    vlSelfRef.TestFaSearchTable__DOT__collideNext = 1U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         275);
    vlSelfRef.TestFaSearchTable__DOT__collideNext = 0U;
    __Vtask_TestFaSearchTable__DOT__WaitDone__77__ep 
        = TestFaSearchTable__DOT__ep0;
    __Vtask_TestFaSearchTable__DOT__WaitDone__77__id 
        = TestFaSearchTable__DOT__id0;
    __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__77__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__77__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__77__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__78__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__77__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__78__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__78__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__78__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel6;
            }
        }
        __Vlabel6: ;
    }
    TestFaSearchTable__DOT__cyc = __Vtask_TestFaSearchTable__DOT__WaitDone__77__cycles;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name = "T4 after collision restart"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expWay = 6U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expRow = 4U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expHit = 1U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__t = 0x0001beefU;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__80__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__80__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__80__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__80__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__81__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__81__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__81__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__81__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__82__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__82__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__82__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__82__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__83__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__83__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__83__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__83__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__84__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__79__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__84__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__79__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__84__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__84__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    __Vtask_TestFaSearchTable__DOT__Check__85__msg = "T4: collision actually re-ran the scan"s;
    __Vtask_TestFaSearchTable__DOT__Check__85__cond 
        = VL_LTS_III(32, 8U, TestFaSearchTable__DOT__cyc);
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__85__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__85__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    VL_WRITEF_NX("--- T5: table-full busy + reuse epoch ---\n",0);
    vlSelfRef.TestFaSearchTable__DOT__rst = 1U;
    TestFaSearchTable__DOT__unnamedblk1_10__DOT____Vrepeat9 = 2U;
    while (VL_LTS_III(32, 0U, TestFaSearchTable__DOT__unnamedblk1_10__DOT____Vrepeat9)) {
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             283);
        TestFaSearchTable__DOT__unnamedblk1_10__DOT____Vrepeat9 
            = (TestFaSearchTable__DOT__unnamedblk1_10__DOT____Vrepeat9 
               - (IData)(1U));
    }
    vlSelfRef.TestFaSearchTable__DOT__rst = 0U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         283);
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[0U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[0U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 1U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[1U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[1U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 2U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[2U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[2U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 3U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[3U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[3U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 4U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[4U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[4U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 5U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[5U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[5U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 6U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[6U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[6U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 7U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 0U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][0U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 1U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][1U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][1U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 2U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][2U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][2U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 3U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][3U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][3U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 4U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][4U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][4U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 5U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][5U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][5U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 6U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][6U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][6U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 7U;
    vlSelfRef.TestFaSearchTable__DOT__mem[7U][7U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__memValid[7U][7U] = 0U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__unnamedblk3__DOT__w = 8U;
    __Vtask_TestFaSearchTable__DOT__ClearMem__86__unnamedblk2__DOT__r = 8U;
    vlSelfRef.TestFaSearchTable__DOT__scanGrant = 0U;
    TestFaSearchTable__DOT__unnamedblk5__DOT__i = 0U;
    while (VL_GTS_III(32, 4U, TestFaSearchTable__DOT__unnamedblk5__DOT__i)) {
        __Vtask_TestFaSearchTable__DOT__Alloc__87__t 
            = (0x0007ffffU & ((IData)(0x00014000U) 
                              + TestFaSearchTable__DOT__unnamedblk5__DOT__i));
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             138);
        vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
            = __Vtask_TestFaSearchTable__DOT__Alloc__87__t;
        co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                             nullptr, 
                                             "TestFaSearchTable.sv", 
                                             140);
        __Vtask_TestFaSearchTable__DOT__Check__88__msg 
            = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                               19,__Vtask_TestFaSearchTable__DOT__Alloc__87__t) ;
        __Vtask_TestFaSearchTable__DOT__Check__88__cond 
            = vlSelfRef.TestFaSearchTable__DOT__allocGrant
            [0U];
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__88__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__88__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Alloc__87__id 
            = vlSelfRef.TestFaSearchTable__DOT__allocID
            [0U];
        __Vtask_TestFaSearchTable__DOT__Alloc__87__ep 
            = vlSelfRef.TestFaSearchTable__DOT__allocEpoch
            [0U];
        co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(negedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             144);
        vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__idT[(3U & TestFaSearchTable__DOT__unnamedblk5__DOT__i)] 
            = __Vtask_TestFaSearchTable__DOT__Alloc__87__id;
        vlSelfRef.TestFaSearchTable__DOT__epT[(3U & TestFaSearchTable__DOT__unnamedblk5__DOT__i)] 
            = __Vtask_TestFaSearchTable__DOT__Alloc__87__ep;
        TestFaSearchTable__DOT__unnamedblk5__DOT__i 
            = ((IData)(1U) + TestFaSearchTable__DOT__unnamedblk5__DOT__i);
    }
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         288);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] = 0x00015000U;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         290);
    __Vtask_TestFaSearchTable__DOT__Check__89__msg = "T5: allocation refused while all entries scan"s;
    __Vtask_TestFaSearchTable__DOT__Check__89__cond 
        = (1U & (~ vlSelfRef.TestFaSearchTable__DOT__allocGrant
                 [0U]));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__89__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__89__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         292);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    vlSelfRef.TestFaSearchTable__DOT__scanGrant = 1U;
    TestFaSearchTable__DOT__waitCnt = 0U;
    while (((~ (((vlSelfRef.TestFaSearchTable__DOT__entryDone
                  [vlSelfRef.TestFaSearchTable__DOT__idT
                  [0U]] & vlSelfRef.TestFaSearchTable__DOT__entryDone
                  [vlSelfRef.TestFaSearchTable__DOT__idT
                  [1U]]) & vlSelfRef.TestFaSearchTable__DOT__entryDone
                 [vlSelfRef.TestFaSearchTable__DOT__idT
                 [2U]]) & vlSelfRef.TestFaSearchTable__DOT__entryDone
                [vlSelfRef.TestFaSearchTable__DOT__idT
                [3U]])) & VL_GTS_III(32, 0x0000012cU, TestFaSearchTable__DOT__waitCnt))) {
        co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                             nullptr, 
                                                             "@(posedge TestFaSearchTable.clk)", 
                                                             "TestFaSearchTable.sv", 
                                                             298);
        TestFaSearchTable__DOT__waitCnt = ((IData)(1U) 
                                           + TestFaSearchTable__DOT__waitCnt);
    }
    __Vtask_TestFaSearchTable__DOT__Check__90__msg = "T5: all four scans complete"s;
    __Vtask_TestFaSearchTable__DOT__Check__90__cond 
        = VL_GTS_III(32, 0x0000012cU, TestFaSearchTable__DOT__waitCnt);
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__90__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__90__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__91__t = 0x00015000U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         138);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 1U;
    vlSelfRef.TestFaSearchTable__DOT__allocTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__Alloc__91__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         140);
    __Vtask_TestFaSearchTable__DOT__Check__92__msg 
        = VL_SFORMATF_N_NX("alloc of %05x granted",0,
                           19,__Vtask_TestFaSearchTable__DOT__Alloc__91__t) ;
    __Vtask_TestFaSearchTable__DOT__Check__92__cond 
        = vlSelfRef.TestFaSearchTable__DOT__allocGrant
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__92__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__92__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Alloc__91__id = 
        vlSelfRef.TestFaSearchTable__DOT__allocID[0U];
    __Vtask_TestFaSearchTable__DOT__Alloc__91__ep = 
        vlSelfRef.TestFaSearchTable__DOT__allocEpoch
        [0U];
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         144);
    vlSelfRef.TestFaSearchTable__DOT__allocReq[0U] = 0U;
    TestFaSearchTable__DOT__id1 = __Vtask_TestFaSearchTable__DOT__Alloc__91__id;
    TestFaSearchTable__DOT__ep1 = __Vtask_TestFaSearchTable__DOT__Alloc__91__ep;
    __Vtask_TestFaSearchTable__DOT__Check__93__msg = "T5: reused entry has a new epoch"s;
    __Vtask_TestFaSearchTable__DOT__Check__93__cond 
        = (1U & ((((IData)(TestFaSearchTable__DOT__ep1) 
                   != vlSelfRef.TestFaSearchTable__DOT__epT
                   [TestFaSearchTable__DOT__id1]) | 
                  (~ vlSelfRef.TestFaSearchTable__DOT__entryDone
                   [TestFaSearchTable__DOT__id1])) 
                 | (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                    [TestFaSearchTable__DOT__id1] != 
                    vlSelfRef.TestFaSearchTable__DOT__epT
                    [TestFaSearchTable__DOT__id1])));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__93__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__93__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__WaitDone__94__ep 
        = TestFaSearchTable__DOT__ep1;
    __Vtask_TestFaSearchTable__DOT__WaitDone__94__id 
        = TestFaSearchTable__DOT__id1;
    __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles = 0U;
    {
        while ((1U & (~ (vlSelfRef.TestFaSearchTable__DOT__entryDone
                         [__Vtask_TestFaSearchTable__DOT__WaitDone__94__id] 
                         & (vlSelfRef.TestFaSearchTable__DOT__entryEpoch
                            [__Vtask_TestFaSearchTable__DOT__WaitDone__94__id] 
                            == (IData)(__Vtask_TestFaSearchTable__DOT__WaitDone__94__ep)))))) {
            co_await vlSelfRef.__VtrigSched_hae4c98b1__0.trigger(0U, 
                                                                 nullptr, 
                                                                 "@(posedge TestFaSearchTable.clk)", 
                                                                 "TestFaSearchTable.sv", 
                                                                 154);
            __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles 
                = ((IData)(1U) + __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles);
            if (VL_LTS_III(32, 0x000000c8U, __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles)) {
                __Vtask_TestFaSearchTable__DOT__Check__95__msg 
                    = VL_SFORMATF_N_NX("WaitDone timeout id=%0#",0,
                                       2,__Vtask_TestFaSearchTable__DOT__WaitDone__94__id) ;
                __Vtask_TestFaSearchTable__DOT__Check__95__cond = 0U;
                if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__95__cond)))))) {
                    vlSelfRef.TestFaSearchTable__DOT__errorCount 
                        = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
                    VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,
                                 -1,&(__Vtask_TestFaSearchTable__DOT__Check__95__msg),
                                 64,VL_TIME_UNITED_Q(1000),
                                 -9);
                }
                goto __Vlabel7;
            }
        }
        __Vlabel7: ;
    }
    TestFaSearchTable__DOT__cyc = __Vtask_TestFaSearchTable__DOT__WaitDone__94__cycles;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name = "T5 reused entry result"s;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expWay = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expRow = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expHit = 0U;
    __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__t = 0x00015000U;
    co_await vlSelfRef.__VtrigSched_hae4c9872__0.trigger(0U, 
                                                         nullptr, 
                                                         "@(negedge TestFaSearchTable.clk)", 
                                                         "TestFaSearchTable.sv", 
                                                         167);
    vlSelfRef.TestFaSearchTable__DOT__queryTag[0U] 
        = __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__t;
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "TestFaSearchTable.sv", 
                                         169);
    __Vtask_TestFaSearchTable__DOT__Check__97__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name, ": present"s));
    __Vtask_TestFaSearchTable__DOT__Check__97__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryPresent
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__97__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__97__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__98__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name, ": done"s));
    __Vtask_TestFaSearchTable__DOT__Check__98__cond 
        = vlSelfRef.TestFaSearchTable__DOT__queryDone
        [0U];
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__98__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__98__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    __Vtask_TestFaSearchTable__DOT__Check__99__msg 
        = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name, ": hit flag"s));
    __Vtask_TestFaSearchTable__DOT__Check__99__cond 
        = (vlSelfRef.TestFaSearchTable__DOT__queryHit
           [0U] == (IData)(__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expHit));
    if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__99__cond)))))) {
        vlSelfRef.TestFaSearchTable__DOT__errorCount 
            = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
        VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__99__msg),
                     64,VL_TIME_UNITED_Q(1000),-9);
    }
    if (__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expHit) {
        __Vtask_TestFaSearchTable__DOT__Check__100__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name, ": hit row"s));
        __Vtask_TestFaSearchTable__DOT__Check__100__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitRow
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expRow);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__100__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__100__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
        __Vtask_TestFaSearchTable__DOT__Check__101__msg 
            = VL_CVT_PACK_STR_NN(VL_CONCATN_NNN(__Vtask_TestFaSearchTable__DOT__ExpectQuery__96__name, ": hit way"s));
        __Vtask_TestFaSearchTable__DOT__Check__101__cond 
            = (vlSelfRef.TestFaSearchTable__DOT__queryHitWay
               [0U] == __Vtask_TestFaSearchTable__DOT__ExpectQuery__96__expWay);
        if (VL_UNLIKELY(((1U & (~ (IData)(__Vtask_TestFaSearchTable__DOT__Check__101__cond)))))) {
            vlSelfRef.TestFaSearchTable__DOT__errorCount 
                = ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__errorCount);
            VL_WRITEF_NX("FAIL: %@ (@%0t)\n",0,-1,&(__Vtask_TestFaSearchTable__DOT__Check__101__msg),
                         64,VL_TIME_UNITED_Q(1000),
                         -9);
        }
    }
    if ((0U == vlSelfRef.TestFaSearchTable__DOT__errorCount)) {
        VL_WRITEF_NX("==== ALL FaSearchTable TESTS PASSED ====\n",0);
    } else {
        VL_WRITEF_NX("==== %0d FAILURES ====\n",0,32,
                     vlSelfRef.TestFaSearchTable__DOT__errorCount);
    }
    VL_FINISH_MT("TestFaSearchTable.sv", 312, "");
}

VlCoroutine VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__1(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_initial__TOP__Vtiming__1\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    while (VL_LIKELY(!vlSymsp->_vm_contextp__->gotFinish())) {
        co_await vlSelfRef.__VdlySched.delay(0x0000000000001388ULL, 
                                             nullptr, 
                                             "TestFaSearchTable.sv", 
                                             30);
        vlSelfRef.TestFaSearchTable__DOT__clk = (1U 
                                                 & (~ (IData)(vlSelfRef.TestFaSearchTable__DOT__clk)));
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void VTestFaSearchTable___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

void VTestFaSearchTable___024root___eval_triggers__act(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_triggers__act\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(
                                                    ((vlSelfRef.__VdlySched.awaitingCurrentTime() 
                                                      << 2U) 
                                                     | ((((~ (IData)(vlSelfRef.TestFaSearchTable__DOT__clk)) 
                                                          & (IData)(vlSelfRef.__Vtrigprevexpr___TOP__TestFaSearchTable__DOT__clk__0)) 
                                                         << 1U) 
                                                        | ((IData)(vlSelfRef.TestFaSearchTable__DOT__clk) 
                                                           & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__TestFaSearchTable__DOT__clk__0)))))));
    vlSelfRef.__Vtrigprevexpr___TOP__TestFaSearchTable__DOT__clk__0 
        = vlSelfRef.TestFaSearchTable__DOT__clk;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VTestFaSearchTable___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
}

bool VTestFaSearchTable___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___trigger_anySet__act\n"); );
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

void VTestFaSearchTable___024root___act_comb__TOP__0(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___act_comb__TOP__0\n"); );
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

void VTestFaSearchTable___024root___eval_act(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_act\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((7ULL & vlSelfRef.__VactTriggered[0U])) {
        VTestFaSearchTable___024root___act_comb__TOP__0(vlSelf);
    }
}

void VTestFaSearchTable___024root___nba_sequent__TOP__0(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___nba_sequent__TOP__0\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*2:0*/ __Vdly__TestFaSearchTable__DOT__dut__DOT__ifRow;
    __Vdly__TestFaSearchTable__DOT__dut__DOT__ifRow = 0;
    CData/*0:0*/ __Vdly__TestFaSearchTable__DOT__dut__DOT__ifSerial;
    __Vdly__TestFaSearchTable__DOT__dut__DOT__ifSerial = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v0;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v0 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__valid___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__valid___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v4;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v0;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v0 = 0;
    IData/*18:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__tag___v4;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__tag___v4 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__tag___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__tag___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v4;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v0;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v0 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v1;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v1 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v4;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v4 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v4;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v4 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v4 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v4 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v5;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v5;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v5 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v5;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v5 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v5;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v5 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v5;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v5 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v6;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v6 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v6;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v6 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v6;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v6 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v6;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v6 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v6;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v6 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v7;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v7 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v7;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v7 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v7;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v7 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v7;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v7 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v7;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v7 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v8;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v8 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v8;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v8 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v8;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v8 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v8;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v8 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v8;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v8 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v9;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v9 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v9;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v9 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v9;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v9 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v9;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v9 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v9;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v9 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v10;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v10 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v10;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v10 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v10;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v10 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v10;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v10 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v10;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v10 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v11;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v11 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v11;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v11 = 0;
    CData/*2:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v11;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v11 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v11;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v11 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v11;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v11 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v4;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v4 = 0;
    CData/*0:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v4;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4 = 0;
    CData/*0:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v5;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v5 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5 = 0;
    CData/*0:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v6;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v6 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v6;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v6 = 0;
    CData/*0:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v7;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v7 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7 = 0;
    CData/*3:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__curRow___v8;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__curRow___v8 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v8;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v8 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__curRow___v8;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__curRow___v8 = 0;
    CData/*0:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v8;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v8 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__serial___v8;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__serial___v8 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v8;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v8 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v9;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v9 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v9;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v9 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v16;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v16 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v0;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v0 = 0;
    CData/*1:0*/ __VdlyVal__TestFaSearchTable__DOT__dut__DOT__epoch___v4;
    __VdlyVal__TestFaSearchTable__DOT__dut__DOT__epoch___v4 = 0;
    CData/*1:0*/ __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__epoch___v4;
    __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__epoch___v4 = 0;
    CData/*0:0*/ __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v4;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v4 = 0;
    // Body
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v0 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v4 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v0 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v4 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v0 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v4 = 0U;
    __Vdly__TestFaSearchTable__DOT__dut__DOT__ifRow 
        = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
    __Vdly__TestFaSearchTable__DOT__dut__DOT__ifSerial 
        = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifSerial;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__curRow___v8 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v4 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v4 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v5 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v6 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v7 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v8 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v9 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v10 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v11 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v6 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v8 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v0 = 0U;
    __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v1 = 0U;
    if (vlSelfRef.TestFaSearchTable__DOT__rst) {
        __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v0 = 1U;
        __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v0 = 1U;
        __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v0 = 1U;
        __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v0 = 1U;
        __Vdly__TestFaSearchTable__DOT__dut__DOT__ifRow = 0U;
        __Vdly__TestFaSearchTable__DOT__dut__DOT__ifSerial = 0U;
        __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v1 = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPtr = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID = 0U;
    } else {
        if (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAlloc) {
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__epoch___v4 
                = (3U & ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_
                         [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID]));
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__epoch___v4 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v4 = 1U;
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__tag___v4 
                = vlSelfRef.TestFaSearchTable__DOT__allocTag
                [0U];
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__tag___v4 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v4 = 1U;
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__valid___v4 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v4 = 1U;
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v8 
                = (1U & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                         [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID]));
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__serial___v8 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v8 = 1U;
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v9 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v9 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v16 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID;
            vlSelfRef.TestFaSearchTable__DOT__dut__DOT__allocPtr 
                = (3U & VL_MODDIVS_III(32, ((IData)(1U) 
                                            + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__newAllocID)), (IData)(4U)));
        }
        if ((((((IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifValid) 
                & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
                [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]) 
               & (vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                  [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID] 
                  == (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifSerial))) 
              & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
                 [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
             & (~ (IData)(vlSelfRef.TestFaSearchTable__DOT__scanCollided)))) {
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [0U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [0U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v4 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v4 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v4 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v4 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v4 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [1U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [1U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v5 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v5 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v5 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v5 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v5 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [2U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [2U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v6 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v6 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v6 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v6 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v6 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [3U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [3U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v7 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v7 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v7 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v7 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v7 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [4U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [4U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v8 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v8 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v8 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v8 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v8 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [5U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [5U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v9 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v9 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v9 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v9 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v9 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [6U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [6U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v10 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v10 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v10 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v10 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v10 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if (((vlSelfRef.TestFaSearchTable__DOT__scanTagValid
                  [7U] & (vlSelfRef.TestFaSearchTable__DOT__scanTag
                          [7U] == vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_
                          [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID])) 
                 & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
                    [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID]))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v11 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v11 = 1U;
                __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v11 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v11 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v11 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
            }
            if ((7U == (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow))) {
                __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v4 
                    = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID;
                __VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v4 = 1U;
            }
        }
        if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
             [0U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
             [0U])) {
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v4 
                = (1U & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                         [0U]));
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4 = 1U;
        }
        if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
             [1U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
             [1U])) {
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v5 
                = (1U & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                         [1U]));
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5 = 1U;
        }
        if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
             [2U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
             [2U])) {
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v6 
                = (1U & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                         [2U]));
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v6 = 1U;
        }
        if ((vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_
             [3U] & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__restart
             [3U])) {
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v7 
                = (1U & (~ vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                         [3U]));
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7 = 1U;
        }
        if (((IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick) 
             & (IData)(vlSelfRef.TestFaSearchTable__DOT__scanGrant))) {
            __Vdly__TestFaSearchTable__DOT__dut__DOT__ifRow 
                = (7U & vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                   [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID]);
            __Vdly__TestFaSearchTable__DOT__dut__DOT__ifSerial 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_
                [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID];
            __VdlyVal__TestFaSearchTable__DOT__dut__DOT__curRow___v8 
                = (0x0000000fU & ((IData)(1U) + vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_
                                  [vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID]));
            __VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v8 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID;
            __VdlySet__TestFaSearchTable__DOT__dut__DOT__curRow___v8 = 1U;
            vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPtr 
                = (3U & VL_MODDIVS_III(32, ((IData)(1U) 
                                            + (IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID)), (IData)(4U)));
            vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifID 
                = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPickID;
        }
    }
    vlSelfRef.TestFaSearchTable__DOT__pendingRow = vlSelfRef.TestFaSearchTable__DOT__scanRow;
    vlSelfRef.TestFaSearchTable__DOT__pendingRead = 
        ((IData)(vlSelfRef.TestFaSearchTable__DOT__scanReq) 
         & (IData)(vlSelfRef.TestFaSearchTable__DOT__scanGrant));
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v0) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__epoch___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__epoch_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__epoch___v4] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__epoch___v4;
    }
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifRow 
        = __Vdly__TestFaSearchTable__DOT__dut__DOT__ifRow;
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifSerial 
        = __Vdly__TestFaSearchTable__DOT__dut__DOT__ifSerial;
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v0) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__tag___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__tag_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__tag___v4] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__tag___v4;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v0) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__valid___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__valid_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__valid___v4] = 1U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v0) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[0U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[0U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v1) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[3U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[1U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[0U] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v4;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[0U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[1U] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v5;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[1U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v4] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v4] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v4] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v4;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v5) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v5] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v5] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v5] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v5;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v6) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v6] = 2U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v6] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v6] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v6;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v7) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v7] = 3U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v7] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v7] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v7;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v8) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v8] = 4U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v8] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v8] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v8;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v9) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v9] = 5U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v9] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v9] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v9;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v10) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v10] = 6U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v10] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v10] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v10;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__hit___v11) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitWay___v11] = 7U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v11] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hitRow___v11] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__hitRow___v11;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[0U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[1U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v6) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[2U] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v6;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[2U] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[2U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[3U] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v7;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__curRow___v8) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v8] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__curRow___v8;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__done___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v4] = 1U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v4) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[0U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v5) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[1U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v6) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[2U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v7) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[3U] = 0U;
    }
    if (__VdlySet__TestFaSearchTable__DOT__dut__DOT__serial___v8) {
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__serial_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__serial___v8] 
            = __VdlyVal__TestFaSearchTable__DOT__dut__DOT__serial___v8;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__curRow_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__curRow___v9] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__hit___v16] = 0U;
        vlSelfRef.TestFaSearchTable__DOT__dut__DOT__done_[__VdlyDim0__TestFaSearchTable__DOT__dut__DOT__done___v9] = 0U;
    }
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
    vlSelfRef.TestFaSearchTable__DOT__dut__DOT__ifValid 
        = ((1U & (~ (IData)(vlSelfRef.TestFaSearchTable__DOT__rst))) 
           && ((IData)(vlSelfRef.TestFaSearchTable__DOT__dut__DOT__scanPick) 
               & (IData)(vlSelfRef.TestFaSearchTable__DOT__scanGrant)));
}

void VTestFaSearchTable___024root___nba_comb__TOP__0(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___nba_comb__TOP__0\n"); );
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
        vlSelfRef.TestFaSearchTable__DOT__queryPresent[1U] = 1U;
        vlSelfRef.TestFaSearchTable__DOT__queryHitWay[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitWay_
            [1U];
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [1U];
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
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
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
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [2U];
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
            [2U];
    }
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
        vlSelfRef.TestFaSearchTable__DOT__scanCollided 
            = vlSelfRef.TestFaSearchTable__DOT__collideNext;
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
        vlSelfRef.TestFaSearchTable__DOT__scanCollided = 0U;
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
        vlSelfRef.TestFaSearchTable__DOT__queryHit[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hit_
            [3U];
        vlSelfRef.TestFaSearchTable__DOT__queryHitRow[1U] 
            = vlSelfRef.TestFaSearchTable__DOT__dut__DOT__hitRow_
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

void VTestFaSearchTable___024root___eval_nba(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_nba\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VTestFaSearchTable___024root___nba_sequent__TOP__0(vlSelf);
    }
    if ((7ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VTestFaSearchTable___024root___nba_comb__TOP__0(vlSelf);
    }
}

void VTestFaSearchTable___024root___timing_commit(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___timing_commit\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((! (2ULL & vlSelfRef.__VactTriggered[0U]))) {
        vlSelfRef.__VtrigSched_hae4c9872__0.commit(
                                                   "@(negedge TestFaSearchTable.clk)");
    }
    if ((! (1ULL & vlSelfRef.__VactTriggered[0U]))) {
        vlSelfRef.__VtrigSched_hae4c98b1__0.commit(
                                                   "@(posedge TestFaSearchTable.clk)");
    }
}

void VTestFaSearchTable___024root___timing_resume(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___timing_resume\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((2ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VtrigSched_hae4c9872__0.resume(
                                                   "@(negedge TestFaSearchTable.clk)");
    }
    if ((1ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VtrigSched_hae4c98b1__0.resume(
                                                   "@(posedge TestFaSearchTable.clk)");
    }
    if ((4ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VdlySched.resume();
    }
}

void VTestFaSearchTable___024root___trigger_orInto__act(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___trigger_orInto__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool VTestFaSearchTable___024root___eval_phase__act(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_phase__act\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VactExecute;
    // Body
    VTestFaSearchTable___024root___eval_triggers__act(vlSelf);
    VTestFaSearchTable___024root___timing_commit(vlSelf);
    VTestFaSearchTable___024root___trigger_orInto__act(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    __VactExecute = VTestFaSearchTable___024root___trigger_anySet__act(vlSelfRef.__VactTriggered);
    if (__VactExecute) {
        VTestFaSearchTable___024root___timing_resume(vlSelf);
        VTestFaSearchTable___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

void VTestFaSearchTable___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool VTestFaSearchTable___024root___eval_phase__nba(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_phase__nba\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = VTestFaSearchTable___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        VTestFaSearchTable___024root___eval_nba(vlSelf);
        VTestFaSearchTable___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void VTestFaSearchTable___024root___eval(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            VTestFaSearchTable___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("TestFaSearchTable.sv", 18, "", "NBA region did not converge after 100 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00000064U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                VTestFaSearchTable___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                VL_FATAL_MT("TestFaSearchTable.sv", 18, "", "Active region did not converge after 100 tries");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
        } while (VTestFaSearchTable___024root___eval_phase__act(vlSelf));
    } while (VTestFaSearchTable___024root___eval_phase__nba(vlSelf));
}

#ifdef VL_DEBUG
void VTestFaSearchTable___024root___eval_debug_assertions(VTestFaSearchTable___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VTestFaSearchTable___024root___eval_debug_assertions\n"); );
    VTestFaSearchTable__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}
#endif  // VL_DEBUG
