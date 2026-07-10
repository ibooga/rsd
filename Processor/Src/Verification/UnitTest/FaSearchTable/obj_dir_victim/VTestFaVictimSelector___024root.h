// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See VTestFaVictimSelector.h for the primary calling header

#ifndef VERILATED_VTESTFAVICTIMSELECTOR___024ROOT_H_
#define VERILATED_VTESTFAVICTIMSELECTOR___024ROOT_H_  // guard

#include "verilated.h"
#include "verilated_timing.h"


class VTestFaVictimSelector__Syms;

class alignas(VL_CACHE_LINE_BYTES) VTestFaVictimSelector___024root final {
  public:

    // DESIGN SPECIFIC STATE
    // Anonymous structures to workaround compiler member-count bugs
    struct {
        CData/*0:0*/ TestFaVictimSelector__DOT__clk;
        CData/*0:0*/ TestFaVictimSelector__DOT__rst;
        CData/*7:0*/ TestFaVictimSelector__DOT__validP;
        CData/*2:0*/ TestFaVictimSelector__DOT__victimP;
        CData/*7:0*/ TestFaVictimSelector__DOT__validR;
        CData/*2:0*/ TestFaVictimSelector__DOT__victimR;
        CData/*5:0*/ TestFaVictimSelector__DOT__validC;
        CData/*2:0*/ TestFaVictimSelector__DOT__victimC;
        CData/*7:0*/ TestFaVictimSelector__DOT__dutP__DOT__reservedMask;
        CData/*6:0*/ TestFaVictimSelector__DOT__dutP__DOT__plruState;
        CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__plruVictim;
        CData/*2:0*/ TestFaVictimSelector__DOT__dutP__DOT__policyPick;
        CData/*6:0*/ TestFaVictimSelector__DOT__dutP__DOT__unnamedblk14__DOT__st;
        CData/*0:0*/ TestFaVictimSelector__DOT__dutP__DOT____Vlvbound_h4969e23e__0;
        CData/*7:0*/ TestFaVictimSelector__DOT__dutR__DOT__reservedMask;
        CData/*0:0*/ TestFaVictimSelector__DOT__dutR__DOT__lfsrFeedback;
        CData/*2:0*/ TestFaVictimSelector__DOT__dutR__DOT__policyPick;
        CData/*5:0*/ TestFaVictimSelector__DOT__dutC__DOT__reservedMask;
        CData/*6:0*/ TestFaVictimSelector__DOT__dutC__DOT__plruState;
        CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__plruVictim;
        CData/*2:0*/ TestFaVictimSelector__DOT__dutC__DOT__policyPick;
        CData/*6:0*/ TestFaVictimSelector__DOT__dutC__DOT__unnamedblk14__DOT__st;
        CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h6beba215__0;
        CData/*0:0*/ TestFaVictimSelector__DOT__dutC__DOT____Vlvbound_h4969e23e__0;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__Vfuncout;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__base;
        CData/*7:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__excludeMask;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__pick;
        CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__found;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__Vfuncout;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__base;
        CData/*7:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__excludeMask;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__pick;
        CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__found;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__Vfuncout;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__base;
        CData/*5:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__excludeMask;
        CData/*2:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__pick;
        CData/*0:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__found;
        CData/*0:0*/ __VstlFirstIteration;
        CData/*0:0*/ __Vtrigprevexpr___TOP__TestFaVictimSelector__DOT__clk__0;
        SData/*15:0*/ TestFaVictimSelector__DOT__dutR__DOT__lfsr;
        IData/*31:0*/ TestFaVictimSelector__DOT__errorCount;
        IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutP__DOT__SelectFrom__18__e;
        IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutR__DOT__SelectFrom__22__e;
        IData/*31:0*/ __Vfunc_TestFaVictimSelector__DOT__dutC__DOT__SelectFrom__24__e;
        IData/*31:0*/ __VactIterCount;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__touchVP;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__touchEP;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resReqP;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resSlotP;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resGrantP;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__resEntryP;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__relReqP;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resReqR;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resSlotR;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resGrantR;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__resEntryR;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__relReqR;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__touchVC;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__touchEC;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resReqC;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resSlotC;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__resGrantC;
    };
    struct {
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__resEntryC;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__relReqC;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__dutP__DOT__resValid;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__dutP__DOT__resEntry;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__dutR__DOT__resValid;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__dutR__DOT__resEntry;
        VlUnpacked<CData/*0:0*/, 2> TestFaVictimSelector__DOT__dutC__DOT__resValid;
        VlUnpacked<CData/*2:0*/, 2> TestFaVictimSelector__DOT__dutC__DOT__resEntry;
        VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;
    };
    VlDelayScheduler __VdlySched;
    VlTriggerScheduler __VtrigSched_h2b45739c__0;

    // INTERNAL VARIABLES
    VTestFaVictimSelector__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    VTestFaVictimSelector___024root(VTestFaVictimSelector__Syms* symsp, const char* namep);
    ~VTestFaVictimSelector___024root();
    VL_UNCOPYABLE(VTestFaVictimSelector___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
