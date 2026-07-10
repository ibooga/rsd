// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See VTestFaSearchTable.h for the primary calling header

#ifndef VERILATED_VTESTFASEARCHTABLE___024ROOT_H_
#define VERILATED_VTESTFASEARCHTABLE___024ROOT_H_  // guard

#include "verilated.h"
#include "verilated_timing.h"


class VTestFaSearchTable__Syms;

class alignas(VL_CACHE_LINE_BYTES) VTestFaSearchTable___024root final {
  public:

    // DESIGN SPECIFIC STATE
    CData/*0:0*/ TestFaSearchTable__DOT__clk;
    CData/*0:0*/ TestFaSearchTable__DOT__rst;
    CData/*0:0*/ TestFaSearchTable__DOT__scanReq;
    CData/*2:0*/ TestFaSearchTable__DOT__scanRow;
    CData/*0:0*/ TestFaSearchTable__DOT__scanGrant;
    CData/*0:0*/ TestFaSearchTable__DOT__scanCollided;
    CData/*0:0*/ TestFaSearchTable__DOT__pendingRead;
    CData/*2:0*/ TestFaSearchTable__DOT__pendingRow;
    CData/*0:0*/ TestFaSearchTable__DOT__collideNext;
    CData/*0:0*/ TestFaSearchTable__DOT__dut__DOT__ifValid;
    CData/*1:0*/ TestFaSearchTable__DOT__dut__DOT__ifID;
    CData/*2:0*/ TestFaSearchTable__DOT__dut__DOT__ifRow;
    CData/*0:0*/ TestFaSearchTable__DOT__dut__DOT__ifSerial;
    CData/*1:0*/ TestFaSearchTable__DOT__dut__DOT__scanPtr;
    CData/*1:0*/ TestFaSearchTable__DOT__dut__DOT__allocPtr;
    CData/*0:0*/ TestFaSearchTable__DOT__dut__DOT__scanPick;
    CData/*1:0*/ TestFaSearchTable__DOT__dut__DOT__scanPickID;
    CData/*0:0*/ TestFaSearchTable__DOT__dut__DOT__newAlloc;
    CData/*1:0*/ TestFaSearchTable__DOT__dut__DOT__newAllocID;
    CData/*0:0*/ __VstlFirstIteration;
    CData/*0:0*/ __Vtrigprevexpr___TOP__TestFaSearchTable__DOT__clk__0;
    IData/*31:0*/ TestFaSearchTable__DOT__errorCount;
    IData/*31:0*/ __VactIterCount;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__allocReq;
    VlUnpacked<IData/*18:0*/, 2> TestFaSearchTable__DOT__allocTag;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__allocGrant;
    VlUnpacked<CData/*1:0*/, 2> TestFaSearchTable__DOT__allocID;
    VlUnpacked<CData/*1:0*/, 2> TestFaSearchTable__DOT__allocEpoch;
    VlUnpacked<IData/*18:0*/, 8> TestFaSearchTable__DOT__scanTag;
    VlUnpacked<CData/*0:0*/, 8> TestFaSearchTable__DOT__scanTagValid;
    VlUnpacked<IData/*18:0*/, 2> TestFaSearchTable__DOT__queryTag;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__queryPresent;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__queryDone;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__queryHit;
    VlUnpacked<CData/*2:0*/, 2> TestFaSearchTable__DOT__queryHitRow;
    VlUnpacked<CData/*2:0*/, 2> TestFaSearchTable__DOT__queryHitWay;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__snoopWE;
    VlUnpacked<CData/*2:0*/, 2> TestFaSearchTable__DOT__snoopRow;
    VlUnpacked<CData/*2:0*/, 2> TestFaSearchTable__DOT__snoopWay;
    VlUnpacked<IData/*18:0*/, 2> TestFaSearchTable__DOT__snoopTag;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__snoopValid;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__entryDone;
    VlUnpacked<CData/*1:0*/, 4> TestFaSearchTable__DOT__entryEpoch;
    VlUnpacked<VlUnpacked<IData/*18:0*/, 8>, 8> TestFaSearchTable__DOT__mem;
    VlUnpacked<VlUnpacked<CData/*0:0*/, 8>, 8> TestFaSearchTable__DOT__memValid;
    VlUnpacked<CData/*1:0*/, 4> TestFaSearchTable__DOT__idT;
    VlUnpacked<CData/*1:0*/, 4> TestFaSearchTable__DOT__epT;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__valid_;
    VlUnpacked<IData/*18:0*/, 4> TestFaSearchTable__DOT__dut__DOT__tag_;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__done_;
    VlUnpacked<CData/*3:0*/, 4> TestFaSearchTable__DOT__dut__DOT__curRow_;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__hit_;
    VlUnpacked<CData/*2:0*/, 4> TestFaSearchTable__DOT__dut__DOT__hitRow_;
    VlUnpacked<CData/*2:0*/, 4> TestFaSearchTable__DOT__dut__DOT__hitWay_;
    VlUnpacked<CData/*1:0*/, 4> TestFaSearchTable__DOT__dut__DOT__epoch_;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__serial_;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__restartBySnoop;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__restartByCollision;
    VlUnpacked<CData/*0:0*/, 4> TestFaSearchTable__DOT__dut__DOT__restart;
    VlUnpacked<CData/*0:0*/, 2> TestFaSearchTable__DOT__dut__DOT__match;
    VlUnpacked<CData/*1:0*/, 2> TestFaSearchTable__DOT__dut__DOT__matchID;
    VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;
    VlDelayScheduler __VdlySched;
    VlTriggerScheduler __VtrigSched_hae4c9872__0;
    VlTriggerScheduler __VtrigSched_hae4c98b1__0;

    // INTERNAL VARIABLES
    VTestFaSearchTable__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    VTestFaSearchTable___024root(VTestFaSearchTable__Syms* symsp, const char* namep);
    ~VTestFaSearchTable___024root();
    VL_UNCOPYABLE(VTestFaSearchTable___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
