(*****************************************************************************

  Unit XLib

    Copyright 1985, 1986, 1987, 1991, 1998  The Open Group

    Permission to use, copy, modify, distribute, and sell this software and
    its documentation for any purpose is hereby granted without fee, provided
    that the above copyright notice appear in all copies and that both that
    copyright notice and this permission notice appear in supporting
    documentation.

    The above copyright notice and this permission notice shall be included in
    all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
    THE OPEN GROUP BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
    WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF
    OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

    Except as contained in this notice, the name of The Open Group shall not
    be used in advertising or otherwise to promote the sale, use or other
    dealings in this Software without prior written authorization from The
    Open Group.

  Translated by Paul Renaud
    with help for h2pas program.

  Compilers:
    Virtual Pascal versions 2.1+
    FreePascal versions 3+
    SpeedPascal/2 versions 1.5+

  Platforms:
    Linux Arm(32/64), Intel(32/64)

*****************************************************************************)

Unit X_Lib;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef FreePascal}
    Uses
      CThreads;
     {$PackRecords C}
   {$EndIf}

    Type
     {$IfDef VirtualPascal}
      DWord = Cardinal;
     {$EndIf}
      PLongInt  = ^LongInt;
      PSmallInt = ^SmallInt;
      PByte     = ^Byte;
      PWord     = ^Word;
      PDWord    = ^DWord;
      PDouble   = ^Double;

    Type
     { Undefined structures }
      _XOC = packed Record
             End;
      _XOM = packed Record
             End;
      _XIC = packed Record
             End;
      _XIM = packed Record
             End;
      PWChar = Pointer;

  (*
   *    Xlib.h - Header definition and support file for the C subroutine
   *    interface library (Xlib) to the X Window System Protocol (V11).
   *    Structures and symbols starting with "_" are private to the library.
   *)

{$define _X11_XLIB_H_}

    Const
      XlibSpecificationRelease = 6;

{ $include <sys/types.h>}

{$IfDef __SCO__}
  {$include <stdint.h>}
{$Else}
{$IfDef __UnitWare__}
  {$include <stdint.h>}
{$EndIf}
{$EndIf}

(**************************************

  X.H

**************************************)

  {$define X_H}

(**********************************************************

  Copyright 1987, 1998  The Open Group

  Permission to use, copy, modify, distribute, and sell this software and its
  documentation for any purpose is hereby granted without fee, provided that
  the above copyright notice appear in all copies and that both that
  copyright notice and this permission notice appear in supporting
  documentation.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
  OPEN GROUP BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
  AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

  Except as contained in this notice, the name of The Open Group shall not be
  used in advertising or otherwise to promote the sale, use or other dealings
  in this Software without prior written authorization from The Open Group.


  Copyright 1987 by Digital Equipment Corporation, Maynard, Massachusetts.

                          All Rights Reserved

  Permission to use, copy, modify, and distribute this software and its
  documentation for any purpose and without fee is hereby granted,
  provided that the above copyright notice appear in all copies and that
  both that copyright notice and this permission notice appear in
  supporting documentation, and that the name of Digital not be
  used in advertising or publicity pertaining to distribution of the
  software without specific, written prior permission.

  DIGITAL DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE, INCLUDING
  ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS, IN NO EVENT SHALL
  DIGITAL BE LIABLE FOR ANY SPECIAL, INDIRECT OR CONSEQUENTIAL DAMAGES OR
  ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS,
  WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION,
  ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS
  SOFTWARE.

*****************************************************************)

    Const
      X_PROTOCOL = 11;         { current protocol version  }
      X_PROTOCOL_REVISION = 0; { current minor version  }

(* Resources *)

(*
   _XSERVER64 must ONLY be defined when compiling X server sources on
   systems where unsigned long is not 32 bits, must NOT be used in
   client or library code.
*)

    Type
     {$IfDef CPU64}
      ULong = QWord;
      XID = ULong;
      Mask = ULong;
      Atom = ULong;
      VisualID = ULong;
      Time = ULong;
     {$Else}
     {$IfDef CPU32}
      ULong = DWord;
      XID = DWord;
      Mask = DWord;
      Atom = DWord;
      VisualID = DWord;
      Time = DWord;
     {$Else}
      Unfinished.
     {$EndIf} {CPU32}
     {$EndIf} {CPU64}
      PAtom = ^Atom;
      Window = XID;
      PWindow = ^Window;
      TWindow = Window;
      TAtom = Atom;
      Drawable = XID;
      Font = XID;
      Pixmap = XID;
      Cursor = XID;
      Colormap = XID;
      PColorMap = ^ColorMap;
      TColorMap = ColorMap;
      GContext = XID;
      KeySym = XID;
      TKeySym = KeySym;
      PKeySym = ^KeySym;
      KeyCode = byte;
      PKeyCode = ^KeyCode;

(*************************************************


 RESERVED RESOURCE AND CONSTANT DEFINITIONS


*************************************************)

    Const
      None = 0; { universal null resource or null atom }

      ParentRelative = 1;  { background pixmap in CreateWindow and ChangeWindowAttributes }

      CopyFromParent = 0;  { border pixmap in CreateWindow and ChangeWindowAttributes special
                             VisualID and special window class passed to CreateWindow }

      PointerWindow = 0;   { destination window in SendEvent  }
      InputFocus = 1;      { destination window in SendEvent  }

      PointerRoot = 1;     { focus window in SetInputFocus  }

      AnyPropertyType = 0; { special Atom, passed to GetProperty  }

      AnyKey = 0;          { special Key Code, passed to GrabKey  }

      AnyButton = 0;       { special Button Code, passed to GrabButton  }

      AllTemporary = 0;    { special Resource ID passed to KillClient  }

      CurrentTime = 0;     { special Time  }

      NoSymbol = 0;        { special KeySym  }

(***************************************

  EVENT DEFINITIONS

***************************************)

    { Input Event Masks. Used as event-mask window attribute and as arguments
      to Grab requests.  Not to be confused with event names. }

      NoEventMask = 0;
      KeyPressMask = 1 shl 0;
      KeyReleaseMask = 1 shl 1;
      ButtonPressMask = 1 shl 2;
      ButtonReleaseMask = 1 shl 3;
      EnterWindowMask = 1 shl 4;
      LeaveWindowMask = 1 shl 5;
      PointerMotionMask = 1 shl 6;
      PointerMotionHintMask = 1 shl 7;
      Button1MotionMask = 1 shl 8;
      Button2MotionMask = 1 shl 9;
      Button3MotionMask = 1 shl 10;
      Button4MotionMask = 1 shl 11;
      Button5MotionMask = 1 shl 12;
      ButtonMotionMask = 1 shl 13;
      KeymapStateMask = 1 shl 14;
      ExposureMask = 1 shl 15;
      VisibilityChangeMask = 1 shl 16;
      StructureNotifyMask = 1 shl 17;
      ResizeRedirectMask = 1 shl 18;
      SubstructureNotifyMask = 1 shl 19;
      SubstructureRedirectMask = 1 shl 20;
      FocusChangeMask = 1 shl 21;
      PropertyChangeMask = 1 shl 22;
      ColormapChangeMask = 1 shl 23;
      OwnerGrabButtonMask = 1 shl 24;

    { Event names.  Used in "type" field in XEvent structures.  Not to be
      confused with event masks above.  They start from 2 because 0 and 1
      are reserved in the protocol for errors and replies.  }

      KeyPress = 2;
      KeyRelease = 3;
      ButtonPress = 4;
      ButtonRelease = 5;
      MotionNotify = 6;
      EnterNotify = 7;
      LeaveNotify = 8;
      FocusIn = 9;
      FocusOut = 10;
      KeymapNotify = 11;
      Expose = 12;
      GraphicsExpose = 13;
      NoExpose = 14;
      VisibilityNotify = 15;
      CreateNotify = 16;
      DestroyNotify = 17;
      UnmapNotify = 18;
      MapNotify = 19;
      MapRequest = 20;
      ReparentNotify = 21;
      ConfigureNotify = 22;
      ConfigureRequest = 23;
      GravityNotify = 24;
      ResizeRequest = 25;
      CirculateNotify = 26;
      CirculateRequest = 27;
      PropertyNotify = 28;
      SelectionClear = 29;
      SelectionRequest = 30;
      SelectionNotify = 31;
      ColormapNotify = 32;
      ClientMessage = 33;
      MappingNotify = 34;
      GenericEvent = 35;
      LASTEvent = 36;      { must be bigger than any event #  }

    { Key masks. Used as modifiers to GrabButton and GrabKey, results of QueryPointer,
      state in various key-, mouse-, and button-related events.  }

      ShiftMask = 1 shl 0;
      LockMask = 1 shl 1;
      ControlMask = 1 shl 2;
      Mod1Mask = 1 shl 3;
      Mod2Mask = 1 shl 4;
      Mod3Mask = 1 shl 5;
      Mod4Mask = 1 shl 6;
      Mod5Mask = 1 shl 7;

    { modifier names.  Used to build a SetModifierMapping request or
      to read a GetModifierMapping request.  These correspond to the
      masks defined above.  }

      ShiftMapIndex = 0;
      LockMapIndex = 1;
      ControlMapIndex = 2;
      Mod1MapIndex = 3;
      Mod2MapIndex = 4;
      Mod3MapIndex = 5;
      Mod4MapIndex = 6;
      Mod5MapIndex = 7;

    { button masks.  Used in same manner as Key masks above. Not to be confused
      with button names below.  }

      Button1Mask = 1 shl 8;
      Button2Mask = 1 shl 9;
      Button3Mask = 1 shl 10;
      Button4Mask = 1 shl 11;
      Button5Mask = 1 shl 12;


      AnyModifier = 1 shl 15;  { used in GrabButton, GrabKey }

    { button names. Used as arguments to GrabButton and as detail in ButtonPress
      and ButtonRelease events.  Not to be confused with button masks above.
      Note that 0 is already defined above as "AnyButton". }

      Button1 = 1;
      Button2 = 2;
      Button3 = 3;
      Button4 = 4;
      Button5 = 5;

    { Notify modes  }

      NotifyNormal = 0;
      NotifyGrab = 1;
      NotifyUngrab = 2;
      NotifyWhileGrabbed = 3;

      NotifyHint = 1;   { for MotionNotify events  }

    { Notify detail  }

      NotifyAncestor = 0;
      NotifyVirtual = 1;
      NotifyInferior = 2;
      NotifyNonlinear = 3;
      NotifyNonlinearVirtual = 4;
      NotifyPointer = 5;
      NotifyPointerRoot = 6;
      NotifyDetailNone = 7;

    { Visibility notify  }

      VisibilityUnobscured = 0;
      VisibilityPartiallyObscured = 1;
      VisibilityFullyObscured = 2;

    { Circulation request  }

      PlaceOnTop = 0;
      PlaceOnBottom = 1;

    { protocol families  }

      FamilyInternet = 0;  { IPv4 }
      FamilyDECnet = 1;
      FamilyChaos = 2;
      FamilyInternet6 = 6; { IPv6 }

    { authentication families not tied to a specific protocol  }
      FamilyServerInterpreted = 5;

    { Property notification  }

      PropertyNewValue = 0;
      PropertyDelete = 1;

    { Color Map notification  }

      ColormapUninstalled = 0;
      ColormapInstalled = 1;

    { GrabPointer, GrabButton, GrabKeyboard, GrabKey Modes  }

      GrabModeSync = 0;
      GrabModeAsync = 1;

    { GrabPointer, GrabKeyboard reply status  }

      GrabSuccess = 0;
      AlreadyGrabbed = 1;
      GrabInvalidTime = 2;
      GrabNotViewable = 3;
      GrabFrozen = 4;

    { AllowEvents modes  }

      AsyncPointer = 0;
      SyncPointer = 1;
      ReplayPointer = 2;
      AsyncKeyboard = 3;
      SyncKeyboard = 4;
      ReplayKeyboard = 5;
      AsyncBoth = 6;
      SyncBoth = 7;

    { Used in SetInputFocus, GetInputFocus  }

    Const
      RevertToNone: LongInt = None;
      RevertToPointerRoot: LongInt = PointerRoot;
      RevertToParent = 2;

(***************************************

  ERROR CODES

***************************************)

    Const
      Success = 0;        { everything's okay  }
      BadRequest = 1;     { bad request code  }
      BadValue = 2;       { int parameter out of range  }
      BadWindow = 3;      { parameter not a Window  }
      BadPixmap = 4;      { parameter not a Pixmap  }
      BadAtom = 5;        { parameter not an Atom  }
      BadCursor = 6;      { parameter not a Cursor  }
      BadFont = 7;        { parameter not a Font  }
      BadMatch = 8;       { parameter mismatch  }
      BadDrawable = 9;    { parameter not a Pixmap or Window  }
      BadAccess = 10;     { depending on context:
                            - key/button already grabbed
                            - attempt to free an illegal cmap entry
                            - attempt to store into a read-only color map entry.
                            - attempt to modify the access control list from other than the local host. }
      BadAlloc = 11;      { insufficient resources  }
      BadColor = 12;      { no such colormap  }
      BadGC = 13;             { parameter not a GC  }
      BadIDChoice = 14;       { choice not in range or already used  }
      BadName = 15;           { font or color name doesn't exist  }
      BadLength = 16;         { Request length incorrect  }
      BadImplementation = 17; { server is defective  }

      FirstExtensionError = 128;
      LastExtensionError = 255;

(***************************************

  WINDOW DEFINITIONS

***************************************)

    { Window classes used by CreateWindow  }
    { Note that CopyFromParent is already defined as 0 above  }

      InputOutput = 1;
      InputOnly = 2;

     { Window attributes for CreateWindow and ChangeWindowAttributes }

      CWBackPixmap = 1 shl 0;
      CWBackPixel = 1 shl 1;
      CWBorderPixmap = 1 shl 2;
      CWBorderPixel = 1 shl 3;
      CWBitGravity = 1 shl 4;
      CWWinGravity = 1 shl 5;
      CWBackingStore = 1 shl 6;
      CWBackingPlanes = 1 shl 7;
      CWBackingPixel = 1 shl 8;
      CWOverrideRedirect = 1 shl 9;
      CWSaveUnder = 1 shl 10;
      CWEventMask = 1 shl 11;
      CWDontPropagate = 1 shl 12;
      CWColormap = 1 shl 13;
      CWCursor = 1 shl 14;

    { ConfigureWindow structure  }

      CWX = 1 shl 0;
      CWY = 1 shl 1;
      CWWidth = 1 shl 2;
      CWHeight = 1 shl 3;
      CWBorderWidth = 1 shl 4;
      CWSibling = 1 shl 5;
      CWStackMode = 1 shl 6;

    { Bit Gravity  }

      ForgetGravity = 0;
      NorthWestGravity = 1;
      NorthGravity = 2;
      NorthEastGravity = 3;
      WestGravity = 4;
      CenterGravity = 5;
      EastGravity = 6;
      SouthWestGravity = 7;
      SouthGravity = 8;
      SouthEastGravity = 9;
      StaticGravity = 10;

    { Window gravity + bit gravity above  }

      UnmapGravity = 0;

    { Used in CreateWindow for backing-store hint  }

      NotUseful = 0;
      WhenMapped = 1;
      Always = 2;

    { Used in GetWindowAttributes reply  }

      IsUnmapped = 0;
      IsUnviewable = 1;
      IsViewable = 2;

    { Used in ChangeSaveSet  }

      SetModeInsert = 0;
      SetModeDelete = 1;

    { Used in ChangeCloseDownMode  }

      DestroyAll = 0;
      RetainPermanent = 1;
      RetainTemporary = 2;

    { Window stacking method (in configureWindow)  }

      Above = 0;
      Below = 1;
      TopIf = 2;
      BottomIf = 3;
      Opposite = 4;

    { Circulation direction  }

      RaiseLowest = 0;
      LowerHighest = 1;

    { Property modes  }

      PropModeReplace = 0;
      PropModePrepend = 1;
      PropModeAppend = 2;

(***************************************

  GRAPHICS DEFINITIONS

***************************************)

    { graphics functions, as in GC.alu  }

      GXclear = $0;        { 0  }
      GXand = $1;          { src AND dst  }
      GXandReverse = $2;   { src AND NOT dst  }
      GXcopy = $3;         { src  }
      GXandInverted = $4;  { NOT src AND dst  }
      GXnoop = $5;         { dst  }
      GXxor = $6;          { src XOR dst  }
      GXor = $7;           { src OR dst  }
      GXnor = $8;          { NOT src AND NOT dst  }
      GXequiv = $9;        { NOT src XOR dst  }
      GXinvert = $a;       { NOT dst  }
      GXorReverse = $b;    { src OR NOT dst  }
      GXcopyInverted = $c; { NOT src  }
      GXorInverted = $d;   { NOT src OR dst  }
      GXnand = $e;         { NOT src OR NOT dst  }
      GXset = $f;          { 1  }

    { LineStyle  }

      LineSolid = 0;
      LineOnOffDash = 1;
      LineDoubleDash = 2;

    { capStyle  }

      CapNotLast = 0;
      CapButt = 1;
      CapRound = 2;
      CapProjecting = 3;

    { joinStyle  }

      JoinMiter = 0;
      JoinRound = 1;
      JoinBevel = 2;

    { fillStyle  }

      FillSolid = 0;
      FillTiled = 1;
      FillStippled = 2;
      FillOpaqueStippled = 3;

    { fillRule  }

      EvenOddRule = 0;
      WindingRule = 1;

    { subwindow mode  }

      ClipByChildren = 0;
      IncludeInferiors = 1;

    { SetClipRectangles ordering  }

      Unsorted = 0;
      YSorted = 1;
      YXSorted = 2;
      YXBanded = 3;

    { CoordinateMode for drawing routines  }

      CoordModeOrigin = 0;   { relative to the origin  }
      CoordModePrevious = 1; { relative to previous point  }

    { Polygon shapes  }


      Complex = 0;   { paths may intersect  }
      Nonconvex = 1; { no paths intersect, but not convex  }
      Convex = 2;    { wholly convex  }

    { Arc modes for PolyFillArc  }

      ArcChord = 0;    { join endpoints of arc  }
      ArcPieSlice = 1; { join endpoints to center of arc  }

    { GC components: masks used in CreateGC, CopyGC, ChangeGC, OR'ed into GC.stateChanges }

      GCFunction = 1 shl 0;
      GCPlaneMask = 1 shl 1;
      GCForeground = 1 shl 2;
      GCBackground = 1 shl 3;
      GCLineWidth = 1 shl 4;
      GCLineStyle = 1 shl 5;
      GCCapStyle = 1 shl 6;
      GCJoinStyle = 1 shl 7;
      GCFillStyle = 1 shl 8;
      GCFillRule = 1 shl 9;
      GCTile = 1 shl 10;
      GCStipple = 1 shl 11;
      GCTileStipXOrigin = 1 shl 12;
      GCTileStipYOrigin = 1 shl 13;
      GCFont = 1 shl 14;
      GCSubwindowMode = 1 shl 15;
      GCGraphicsExposures = 1 shl 16;
      GCClipXOrigin = 1 shl 17;
      GCClipYOrigin = 1 shl 18;
      GCClipMask = 1 shl 19;
      GCDashOffset = 1 shl 20;
      GCDashList = 1 shl 21;
      GCArcMode = 1 shl 22;

      GCLastBit = 22;

(***************************************

  FONTS

***************************************)

    { used in QueryFont -- draw direction  }

      FontLeftToRight = 0;
      FontRightToLeft = 1;

      FontChange = 255;

(***************************************

   IMAGING

***************************************)

    { ImageFormat -- PutImage, GetImage  }

      XYBitmap = 0; { depth 1, XYFormat  }
      XYPixmap = 1; { depth == drawable depth  }
      ZPixmap = 2;  { depth == drawable depth  }

(***************************************

   COLOR MAP STUFF

***************************************)

    { For CreateColormap  }

      AllocNone = 0; { create map with no entries  }
      AllocAll = 1;  { allocate entire map writeable  }

    { Flags used in StoreNamedColor, StoreColors  }

      DoRed = 1 shl 0;
      DoGreen = 1 shl 1;
      DoBlue = 1 shl 2;

(****************************************************************

  CURSOR STUFF

****************************************************************)

    { QueryBestSize Class  }

      CursorShape = 0;    { largest size that can be displayed  }
      TileShape = 1;      { size tiled fastest  }
      StippleShape = 2;   { size stippled fastest  }

(***************************************

  KEYBOARD/POINTER STUFF

***************************************)

      AutoRepeatModeOff = 0;
      AutoRepeatModeOn = 1;
      AutoRepeatModeDefault = 2;

      LedModeOff = 0;
      LedModeOn = 1;

    { masks for ChangeKeyboardControl  }

      KBKeyClickPercent = 1 shl 0;
      KBBellPercent = 1 shl 1;
      KBBellPitch = 1 shl 2;
      KBBellDuration = 1 shl 3;
      KBLed = 1 shl 4;
      KBLedMode = 1 shl 5;
      KBKey = 1 shl 6;
      KBAutoRepeatMode = 1 shl 7;

      MappingSuccess = 0;
      MappingBusy = 1;
      MappingFailed = 2;

      MappingModifier = 0;
      MappingKeyboard = 1;
      MappingPointer = 2;

(***************************************

  SCREEN SAVER STUFF

***************************************)

      DontPreferBlanking = 0;
      PreferBlanking = 1;
      DefaultBlanking = 2;

      DisableScreenSaver = 0;
      DisableScreenInterval = 0;

      DontAllowExposures = 0;
      AllowExposures = 1;
      DefaultExposures = 2;

    { for ForceScreenSaver  }

      ScreenSaverReset = 0;
      ScreenSaverActive = 1;

(***************************************

  HOSTS AND CONNECTIONS

***************************************)

    { for ChangeHosts }

      HostInsert = 0;
      HostDelete = 1;

    { for ChangeAccessControl  }

      EnableAccess = 1;
      DisableAccess = 0;

    (* Display classes  used in opening the connection
     * Note that the statically allocated ones are even numbered and the
     * dynamically changeable ones are odd numbered *)

      StaticGray = 0;
      GrayScale = 1;
      StaticColor = 2;
      PseudoColor = 3;
      TrueColor = 4;
      DirectColor = 5;

    { Byte order  used in imageByteOrder and bitmapBitOrder  }

      LSBFirst = 0;
      MSBFirst = 1;

(**************************************

  X_Lib continued

**************************************)

  { applications should not depend on these two headers being included! }
{ $include <X11/Xfuncproto.h>}
{ $include <X11/Xosdefs.h>}

{$ifndef X_WCHAR}
 { $include <stddef.h>}
{$else}
 {$ifdef __UNIXOS2__}
  {$include <stdlib.h>}
 {$else}
  { replace this with #include or typedef appropriate for your system }

    Type
      PWChar_t = ^WChar_t;
      WChar_t = ULong;

 {$endif}
{$endif}

    Function _Xmblen( str: PChar; len: LongInt ): LongInt; cdecl;

  { API mentioning "UTF8" or "utf8" is an XFree86 extension, introduced in
     November 2000. Its presence is indicated through the following macro. }

    Const
      X_HAVE_UTF8_STRING = 1;
  { The Xlib structs are full of implicit padding to properly align members.
     We can't clean that up without breaking ABI, so tell clang not to bother
     complaining about it. }

    Type
      PXPointer = ^XPointer;
      XPointer = PChar;
     {$IfDef VirtualPascal}
      Bool = LongBool;
     {$Else}
     {$IfDef FreePascal}
      Bool = LongBool;
     {$Else}
      Bool = LongInt;
     {$EndIf} {FP}
     {$EndIf} {VP}
      Status = LongInt;

    Const
      QueuedAlready = 0;
      QueuedAfterReading = 1;
      QueuedAfterFlush = 2;

(************************************

  Macros moved back from here.

************************************)


    (*
     * Extensions need a way to hang private data on some structures.
     *)

    Type
      P_XExtData = ^_XExtData;
      _XExtData = Record {nonpacked}
                    number: LongInt;        { number returned by XRegisterExtension }
                    next: P_XExtData;       { next item on list of data for structure }
                   {$IfDef VirtualPascal}
                   {&Cdecl+}                { called to free private storage }
                    free_private: Function( extension: P_XExtData ): LongInt;
                   {&Cdecl-}
                   {$Else}
                    free_private: Function( extension: P_XExtData ): LongInt; cdecl;
                   {$EndIf} {VP}
                    private_data: XPointer; { data private to this extension. }
                  End;
      XExtData = _XExtData;
      PXExtData = ^XExtData;
      PPXExtData = ^PXExtData;

    (*
     * This file contains structures used by the extension mechanism.
     *)

      PXExtCodes = ^XExtCodes;
      XExtCodes = packed Record           { public to extension, cannot be changed }
                    extension,            { extension number }
                    major_opcode,         { major op-code assigned by server }
                    first_event,          { first event number for the extension }
                    first_error: LongInt; { first error number for the extension }
                  End;
    (*
     * Data structure for retrieving info about pixmap formats.
     *)

      PXPixmapFormatValues = ^XPixmapFormatValues;
      XPixmapFormatValues = packed Record
                              depth,
                              bits_per_pixel,
                              scanline_pad: LongInt;
                            End;
    (*
     * Data structure for setting graphics context.
     *)

      PXGCValues = ^XGCValues;
      XGCValues = Record {nonpacked}
                    _Function: LongInt;       { logical operation }
                    plane_mask,               { plane mask }
                    foreground,               { foreground pixel }
                    background: ULong;        { background pixel }
                    line_width,               { line width }
                    line_style,               { LineSolid, LineOnOffDash, LineDoubleDash }
                    cap_style,                { CapNotLast, CapButt, CapRound, CapProjecting }
                    join_style,               { JoinMiter, JoinRound, JoinBevel }
                    fill_style,               { FillSolid, FillTiled, FillStippled, FillOpaeueStippled }
                    fill_rule,                { EvenOddRule, WindingRule }
                    arc_mode: LongInt;        { ArcChord, ArcPieSlice }
                    tile,                     { tile pixmap for tiling operations }
                    stipple: Pixmap;          { stipple 1 plane pixmap for stipping }
                    ts_x_origin,              { offset for tile or stipple operations }
                    ts_y_origin: LongInt;
                    font: Font;               { default text font for text operations }
                    subwindow_mode: LongInt;  { ClipByChildren, IncludeInferiors }
                    graphics_exposures: Bool; { boolean, should exposures be generated }
                    clip_x_origin,            { origin for clipping }
                    clip_y_origin: LongInt;
                    clip_mask: Pixmap;        { bitmap clipping; other calls for rects }
                    dash_offset: LongInt;     { patterned/dashed line information }
                    dashes: char;
                  End;

    (*
     * Graphics context.  The contents of this structure are implementation
     * dependent.  A GC should be treated as opaque by application code.
     *)

    Type
      P_XGC = ^_XGC;
      _XGC = packed Record
              {$ifdef XLIB_ILLEGAL_ACCESS}
               ext_data: PXExtData; { hook for extension to hang data }
               gid: GContext;       { protocol ID for graphics context }
              {$endif}
              { there is more to this structure, but it is private to Xlib }
             End;
      GC = P_XGC;
      PGC = ^GC;

    (*
     * Visual structure; contains information about colormapping possible.
     *)

    Type
      PVisual = ^Visual;
      Visual = Record {unpacked}
                 ext_data: PXExtData;  { hook for extension to hang data }
                 visualid: VisualID;   { visual id of this visual }
                {$ifdef __cplusplus}
                 c_class: LongInt;     { C++ class of screen (monochrome, etc.) }
                {$else}
                 _class: LongInt;      { class of screen (monochrome, etc.) }
                {$endif}
                 red_mask,             { mask values }
                 green_mask,
                 blue_mask: ULong;
                 bits_per_rgb,         { log base 2 of distinct color values }
                 map_entries: LongInt; { color map entries }
               End;

    (*
     * Depth structure; contains information for each possible depth.
     *)

      PDepth = ^Depth;
      Depth = packed Record
                depth,             { this depth (Z) of the depth }
                nvisuals: LongInt; { number of Visual types at this depth }
                visuals: PVisual;  { list of visuals possible at this depth }
              End;

    (*
     * Information about the screen.  The contents of this structure are
     * implementation dependent.  A Screen should be treated as opaque
     * by application code.
     *)

      P_XDisplay = ^_XDisplay;

      PScreen = ^Screen;
      Screen = Record {Unpacked}
                 ext_data: PXExtData;      { hook for extension to hang data }
                 display: P_XDisplay;      { back pointer to display structure }
                 root: Window;             { Root window id. }
                 width,                    { width and height of screen }
                 height,
                 mwidth,                   { width and height of  in millimeters }
                 mheight,
                 ndepths: LongInt;         { number of depths possible }
                 depths: PDepth;           { list of allowable depths on the screen }
                 root_depth: LongInt;      { bits per pixel }
                 root_visual: PVisual;     { root visual }
                 default_gc: GC;           { GC for the root root visual }
                 cmap: Colormap;           { default color map }
                 white_pixel,              { White and Black pixel values }
                 black_pixel: ULong;
                 max_maps,                 { max and min color maps }
                 min_maps,
                 backing_store: LongInt;   { Never, WhenMapped, Always }
                 save_unders: Bool;
                 root_input_mask: LongInt; { initial root input mask }
               End;

    (*
     * Format structure; describes ZFormat data the screen will understand.
     *)

      PScreenFormat = ^ScreenFormat;
      ScreenFormat = Record {unpacked}
                       ext_data: PXExtData;   { hook for extension to hang data }
                       depth,                 { depth of this image format }
                       bits_per_pixel,        { bits/pixel at this depth }
                       scanline_pad: LongInt; { scanline must padded to this multiple }
                     End;
    (*
     * Data structure for setting window attributes.
     *)

      PXSetWindowAttributes = ^XSetWindowAttributes;
      XSetWindowAttributes = Record {Unpacked}
                               background_pixmap: Pixmap;      { background or None or ParentRelative }
                               background_pixel: ULong;        { background pixel }
                               border_pixmap: Pixmap;          { border of the window }
                               border_pixel: ULong;            { border pixel value }
                               bit_gravity,                    { one of bit gravity values }
                               win_gravity,                    { one of the window gravity values }
                               backing_store: LongInt;         { NotUseful, WhenMapped, Always }
                               backing_planes,                 { planes to be preseved if possible }
                               backing_pixel: ULong;           { value to use in restoring planes }
                               save_under: Bool;               { should bits under be saved? (popups) }
                               event_mask,                     { set of events that should be saved }
                               do_not_propagate_mask: ULong;   { set of events that should not propagate }
                               override_redirect: Bool;        { boolean value for override-redirect }
                               colormap: Colormap;             { color map to be associated with window }
                               cursor: Cursor;                 { cursor to be displayed (or None) }
                             End;

      PXWindowAttributes = ^XWindowAttributes;
      XWindowAttributes = Record {Unpacked}
                            x,                              { location of window }
                            y,
                            width,                          { width and height of window }
                            height,
                            border_width,                   { border width of window }
                            depth: LongInt;                 { depth of window }
                            visual: PVisual;                { the associated visual structure }
                            root: Window;                   { root of screen containing window }
                           {$ifdef __cplusplus}
                            c_class: LongInt;               { C++ InputOutput, InputOnly }
                           {$else}
                            _class: LongInt;                { InputOutput, InputOnly }
                           {$endif}
                            bit_gravity,                    { one of bit gravity values }
                            win_gravity,                    { one of the window gravity values }
                            backing_store: LongInt;         { NotUseful, WhenMapped, Always }
                            backing_planes,                 { planes to be preserved if possible }
                            backing_pixel: ULong;           { value to be used when restoring planes }
                            save_under: Bool;               { boolean, should bits under be saved? }
                            colormap: Colormap;             { color map to be associated with window }
                            map_installed: Bool;            { boolean, is color map currently installed }
                            map_state: LongInt;             { IsUnmapped, IsUnviewable, IsViewable }
                            all_event_masks,                { set of events all people have interest in }
                            your_event_mask,                { my event mask }
                            do_not_propagate_mask: ULong;   { set of events that should not propagate }
                            override_redirect: Bool;        { boolean value for override-redirect }
                            screen: PScreen;                { back pointer to correct screen }
                          End;
    (*
     * Data structure for host setting; getting routines.
     *
     *)

      PXHostAddress = ^XHostAddress;
      XHostAddress = packed Record
                       family,          { for example FamilyInternet }
                       length: LongInt; { length of address, in bytes }
                       address: PChar;  { pointer to where to find the bytes }
                     End;

    (*
     * Data structure for ServerFamilyInterpreted addresses in host routines
     *)

      PXServerInterpretedAddress = ^XServerInterpretedAddress;
      XServerInterpretedAddress = packed Record
                                    typelength,           { length of type string, in bytes }
                                    valuelength: LongInt; { length of value string, in bytes }
                                    _type,                { pointer to where to find the type string }
                                    value: PChar;         { pointer to where to find the address }
                                  End;
    (*
     * Data structure for "image" data, used by image manipulation routines.
     *)

      P_XImage = ^_XImage;
      _XImage = Record {Unpacked}
                  width,                   { size of image }
                  height,
                  xoffset,                 { number of pixels offset in X direction }
                  format: LongInt;         { XYBitmap, XYPixmap, ZPixmap }
                  data: PChar;             { pointer to image data }
                  byte_order,              { data byte order, LSBFirst, MSBFirst }
                  bitmap_unit,             { quant. of scanline 8, 16, 32 }
                  bitmap_bit_order,        { LSBFirst, MSBFirst }
                  bitmap_pad,              { 8, 16, 32 either XY or ZPixmap }
                  depth,                   { depth of image }
                  bytes_per_line,          { accelarator to next line }
                  bits_per_pixel: LongInt; { bits per pixel (ZPixmap) }
                  red_mask,                { bits in z arrangment }
                  green_mask,
                  blue_mask: ULong;
                  obdata: XPointer;        { hook for the object routines to hang on }
                  f: Record {Unpacked}     { image manipulation routines }
                      {$IfDef VirtualPascal}
                      {&Cdecl+}
                       create_image: Function( Display: P_XDisplay;
                                               Visual: PVisual;
                                               Depth: DWord;
                                               Format,
                                               Offset: LongInt;
                                               Data: PChar;
                                               Width,
                                               Height: DWord;
                                               Bitmap_Pad,
                                               Bytes_Per_Line: LongInt ): P_XImage;
                       destroy_image: Function( p1: P_XImage ): LongInt;
                       get_pixel: Function( p1: P_XImage; p2, p3: LongInt ): ULong;
                       put_pixel: Function( p1: P_XImage; p2, p3: LongInt; p4: ULong ): LongInt;
                       sub_image: Function( p1: P_XImage; p2, p3: LongInt; p4, p5: DWord ): P_XImage;
                       add_pixel: Function( p1: P_XImage; p2: LongInt ): LongInt;
                      {&Cdecl-}
                      {$Else}
                       create_image: Function( Display: P_XDisplay;
                                               Visual: PVisual;
                                               Depth: DWord;
                                               Format,
                                               Offset: LongInt;
                                               Data: PChar;
                                               Width,
                                               Height: DWord;
                                               Bitmap_Pad,
                                               Bytes_Per_Line: LongInt ): P_XImage; cdecl;
                       destroy_image: Function( p1: P_XImage ): LongInt; cdecl;
                       get_pixel: Function( p1: P_XImage; p2, p3: LongInt ): DWord; cdecl;
                       put_pixel: Function( p1: P_XImage; p2, p3: LongInt; p4: DWord ): LongInt; cdecl;
                       sub_image: Function( p1: P_XImage; p2, p3: LongInt; p4, p5: DWord ): P_XImage; cdecl;
                       add_pixel: Function( p1: P_XImage; p2: LongInt ): LongInt; cdecl;
                      {$EndIf} {VP}
                  End;
                End;
      XImage = _XImage;
      PXImage = P_XImage;

    (*
     * Data structure for XReconfigureWindow
     *)

      PXWindowChanges = ^XWindowChanges;
      XWindowChanges = Record {Unpacked}
                         x,
                         y,
                         width,
                         height,
                         border_width: LongInt;
                         sibling: Window;
                         stack_mode: LongInt;
                       End;

    (*
     * Data structure used by color operations
     *)

      PXColor = ^XColor;
      XColor = packed Record
                 pixel: ULong;
                 red,
                 green,
                 blue: word;
                 flags: Byte; { do_red, do_green, do_blue }
                 pad: char;
               End;
      TXColor = XColor;

    (*
     * Data structures for graphics operations.  On most machines, these are
     * congruent with the wire protocol structures, so reformatting the data
     * can be avoided on these architectures.
     *)

      PXSegment = ^XSegment;
      XSegment = packed Record
                   x1,
                   y1,
                   x2,
                   y2: smallint;
                 End;

      PXPoint = ^XPoint;
      XPoint = packed Record
                 x,
                 y: smallint;
               End;

      PXRectangle = ^XRectangle;
      XRectangle = packed Record
                     x,
                     y: smallint;
                     width,
                     height: word;
                   End;

      PXArc = ^XArc;
      XArc = packed Record
               x,
               y: smallint;
               width,
               height: word;
               angle1,
               angle2: smallint;
             End;

     { Data structure for XChangeKeyboardControl }
      PXKeyboardControl = ^XKeyboardControl;
      XKeyboardControl = packed Record
                           key_click_percent,
                           bell_percent,
                           bell_pitch,
                           bell_duration,
                           led,
                           led_mode,
                           key,
                           auto_repeat_mode: LongInt; { On, Off, Default }
                         End;

     { Data structure for XGetKeyboardControl }
      PXKeyboardState = ^XKeyboardState;
      XKeyboardState = Record {Unpacked}
                         key_click_percent,
                         bell_percent: LongInt;
                         bell_pitch,
                         bell_duration: DWord;
                         led_mask: ULong;
                         global_auto_repeat: LongInt;
                         auto_repeats: packed Array[ 0 .. 31 ] of char;
                       End;

     { Data structure for XGetMotionEvents.  }
      PXTimeCoord = ^XTimeCoord;
      XTimeCoord = Record {Unpacked}
                     time: Time;
                     x,
                     y: smallint;
                   End;

     { Data structure for XSet,GetModifierMapping }
      PXModifierKeymap = ^XModifierKeymap;
      XModifierKeymap = Record {Unpacked}
                          max_keypermod: LongInt; { The server's max # of keys per modifier }
                          modifiermap: PKeyCode;  { An 8 by max_keypermod array of modifiers }
                        End;

    (*
     * Display datatype maintaining display specific data.
     * The contents of this structure are implementation dependent.
     * A Display should be treated as opaque by application code.
     *)

      P_XPrivate = ^_XPrivate;
      _XPrivate = packed Record { Forward declare before use for C++ }
                  End;

      P_XrmHashBucketRec = ^_XrmHashBucketRec;
      _XrmHashBucketRec = packed Record
                          End;

      _XDisplay = Record {unpacked}
                    ext_data: PXExtData;          { hook for extension to hang data }
                    private1: P_XPrivate;
                    fd,                           { Network socket. }
                    private2,
                    proto_major_version,          { major version of server's X protocol }
                    proto_minor_version: LongInt; { minor version of servers X protocol }
                    vendor: PChar;                { vendor of the server hardware }
                    private3,
                    private4,
                    private5: XID;
                    private6: LongInt;
                   {$IfDef VirtualPascal}         { allocator function }
                   {&Cdecl+}
                    resource_alloc: Function( P1: P_XDisplay ): XID;
                   {&Cdecl-}
                   {$Else}
                    resource_alloc: Function( P1: P_XDisplay ): XID; cdecl;
                   {$EndIf} {VP}
                    byte_order,                   { screen byte order, LSBFirst, MSBFirst }
                    bitmap_unit,                  { padding and data requirements }
                    bitmap_pad,                   { padding requirements on bitmaps }
                    bitmap_bit_order,             { LeastSignificant or MostSignificant }
                    nformats: LongInt;            { number of pixmap formats in list }
                    pixmap_format: PScreenFormat; { pixmap format list }
                    private8,
                    release: LongInt;             { release of the server }
                    private9,
                    private10: P_XPrivate;
                    qlen: LongInt;                { Length of input event queue }
                    last_request_read,            { seq number of last event read }
                    request: ULong;               { sequence number of last request. }
                    private11,
                    private12,
                    private13,
                    private14: XPointer;
                    max_request_size: Word;       { maximum number 32 bit words in request }
                    db: P_XrmHashBucketRec;
                   {$IfDef VirtualPascal}
                   {&Cdecl+}
                    private15: Function( P1: P_XDisplay ): LongInt;
                   {&Cdecl-}
                   {$Else}
                    private15: Function( P1: P_XDisplay ): LongInt; cdecl;
                   {$EndIf} {VP}
                    display_name: PChar;          { "host:display" string used on this connect }
                    default_screen,               { default screen for operations }
                    nscreens: LongInt;            { number of screens on this server }
                    screens: PScreen;             { pointer to list of screens }
                    motion_buffer,                { size of motion buffer }
                    private16: ULong;
                    min_keycode,                  { minimum defined keycode }
                    max_keycode: LongInt;         { maximum defined keycode }
                    private17,
                    private18: XPointer;
                    private19: LongInt;
                    xdefaults: PChar;             { contents of defaults from server }
                   { there is more to this structure, but it is private to Xlib }
                  End;
      Display = _XDisplay;
      PDisplay = ^Display;
      _XPrivDisplay = P_XDisplay;
      P_XPrivDisplay = ^_XPrivDisplay;

{$undef _XEVENT_}
{$ifndef _XEVENT_}

    (*
     * Definitions of specific events.
     *)

      PXKeyEvent = ^XKeyEvent;
      XKeyEvent = Record {Unpacked}
                    _type: LongInt;    { of event }
                    serial: ULong;     { # of last request processed by server }
                    send_event: Bool;  { true if this came from a SendEvent request }
                    display: PDisplay; { Display the event was read from }
                    window,            { "event" window it is reported relative to }
                    root,              { root window that the event occurred on }
                    subwindow: Window; { child window }
                    time: Time;        { milliseconds }
                    x,                 { pointer x, y coordinates in event window }
                    y,
                    x_root,            { coordinates relative to root }
                    y_root: LongInt;
                    state,             { key or button mask }
                    keycode: DWord;    { detail }
                    same_screen: Bool; { same screen flag }
                  End;

      PXKeyPressedEvent = ^XKeyPressedEvent;
      XKeyPressedEvent = XKeyEvent;

      PXKeyReleasedEvent = ^XKeyReleasedEvent;
      XKeyReleasedEvent = XKeyEvent;

      PXButtonEvent = ^XButtonEvent;
      XButtonEvent = Record {Unpacked}
                       _type: LongInt;    { of event }
                       serial: ULong;     { # of last request processed by server }
                       send_event: Bool;  { true if this came from a SendEvent request }
                       display: PDisplay; { Display the event was read from }
                       window,            { "event" window it is reported relative to }
                       root,              { root window that the event occurred on }
                       subwindow: Window; { child window }
                       time: Time;        { milliseconds }
                       x,                 { pointer x, y coordinates in event window }
                       y,
                       x_root,            { coordinates relative to root }
                       y_root: LongInt;
                       state,             { key or button mask }
                       button: DWord;     { detail }
                       same_screen: Bool; { same screen flag }
                     End;

      PXButtonPressedEvent = ^XButtonPressedEvent;
      XButtonPressedEvent = XButtonEvent;

      PXButtonReleasedEvent = ^XButtonReleasedEvent;
      XButtonReleasedEvent = XButtonEvent;

      PXMotionEvent = ^XMotionEvent;
      XMotionEvent = Record {Unpacked}
                       _type: LongInt;    { of event }
                       serial: ULong;     { # of last request processed by server }
                       send_event: Bool;  { true if this came from a SendEvent request }
                       display: PDisplay; { Display the event was read from }
                       window,            { "event" window reported relative to }
                       root,              { root window that the event occurred on }
                       subwindow: Window; { child window }
                       time: Time;        { milliseconds }
                       x,                 { pointer x, y coordinates in event window }
                       y,
                       x_root,            { coordinates relative to root }
                       y_root: LongInt;
                       state: DWord;      { key or button mask }
                       is_hint: char;     { detail }
                       same_screen: Bool; { same screen flag }
                     End;

      PXPointerMovedEvent = ^XPointerMovedEvent;
      XPointerMovedEvent = XMotionEvent;

      PXCrossingEvent = ^XCrossingEvent;
      XCrossingEvent = Record {Unpacked}
                         _type: LongInt;    { of event }
                         serial: ULong;     { # of last request processed by server }
                         send_event: Bool;  { true if this came from a SendEvent request }
                         display: PDisplay; { Display the event was read from }
                         window,            { "event" window reported relative to }
                         root,              { root window that the event occurred on }
                         subwindow: Window; { child window }
                         time: Time;        { milliseconds }
                         x,                 { pointer x, y coordinates in event window }
                         y,
                         x_root,            { coordinates relative to root }
                         y_root,
                         mode,              { NotifyNormal, NotifyGrab, NotifyUngrab }
                         detail: LongInt;
                         (*
                          * NotifyAncestor, NotifyVirtual, NotifyInferior,
                          * NotifyNonlinear,NotifyNonlinearVirtual
                          *)
                         same_screen,       { same screen flag }
                         focus: Bool;       { boolean focus }
                         state: DWord;      { key or button mask }
                       End;

      PXEnterWindowEvent = ^XEnterWindowEvent;
      XEnterWindowEvent = XCrossingEvent;

      PXLeaveWindowEvent = ^XLeaveWindowEvent;
      XLeaveWindowEvent = XCrossingEvent;

      PXFocusChangeEvent = ^XFocusChangeEvent;
      XFocusChangeEvent = Record {Unpacked}
                            _type: LongInt;    { FocusIn or FocusOut }
                            serial: ULong;     { # of last request processed by server }
                            send_event: Bool;  { true if this came from a SendEvent request }
                            display: PDisplay; { Display the event was read from }
                            window: Window;    { window of event }
                            mode,              { NotifyNormal, NotifyWhileGrabbed, NotifyGrab, NotifyUngrab }
                            detail: LongInt;
                            (*
                             * NotifyAncestor, NotifyVirtual, NotifyInferior,
                             * NotifyNonlinear,NotifyNonlinearVirtual, NotifyPointer,
                             * NotifyPointerRoot, NotifyDetailNone
                             *)
                          End;

      PXFocusInEvent = ^XFocusInEvent;
      XFocusInEvent = XFocusChangeEvent;

      PXFocusOutEvent = ^XFocusOutEvent;
      XFocusOutEvent = XFocusChangeEvent;

     { generated on EnterWindow and FocusIn  when KeyMapState selected }
      PXKeymapEvent = ^XKeymapEvent;
      XKeymapEvent = Record {Unpacked}
                       _type: LongInt;
                       serial: ULong;     { # of last request processed by server }
                       send_event: Bool;  { true if this came from a SendEvent request }
                       display: PDisplay; { Display the event was read from }
                       window: Window;
                       key_vector: packed Array[ 0 .. 31 ] of char;
                     End;

      PXExposeEvent = ^XExposeEvent;
      XExposeEvent = Record {Unpacked}
                       _type: LongInt;
                       serial: ULong;     { # of last request processed by server }
                       send_event: Bool;  { true if this came from a SendEvent request }
                       display: PDisplay; { Display the event was read from }
                       window: Window;
                       x,
                       y,
                       width,
                       height,
                       count: LongInt;   { if non-zero, at least this many more }
                     End;

      PXGraphicsExposeEvent = ^XGraphicsExposeEvent;
      XGraphicsExposeEvent = Record {unpacked}
                               _type: LongInt;
                               serial: ULong;       { # of last request processed by server }
                               send_event: Bool;    { true if this came from a SendEvent request }
                               display: PDisplay;   { Display the event was read from }
                               drawable: Drawable;
                               x,
                               y,
                               width,
                               height,
                               count,               { if non-zero, at least this many more }
                               major_code,          { core is CopyArea or CopyPlane }
                               minor_code: LongInt; { not defined in the core }
                             End;

      PXNoExposeEvent = ^XNoExposeEvent;
      XNoExposeEvent = Record {unpacked}
                         _type: LongInt;
                         serial: ULong;       { # of last request processed by server }
                         send_event: Bool;    { true if this came from a SendEvent request }
                         display: PDisplay;   { Display the event was read from }
                         drawable: Drawable;
                         major_code,          { core is CopyArea or CopyPlane }
                         minor_code: LongInt; { not defined in the core }
                       End;

      PXVisibilityEvent = ^XVisibilityEvent;
      XVisibilityEvent = Record {Unpacked}
                           _type: LongInt;
                           serial: ULong;     { # of last request processed by server }
                           send_event: Bool;  { true if this came from a SendEvent request }
                           display: PDisplay; { Display the event was read from }
                           window: Window;
                           state: LongInt;    { Visibility state }
                         End;

      PXCreateWindowEvent = ^XCreateWindowEvent;
      XCreateWindowEvent = Record {unpacked}
                             _type: LongInt;
                             serial: ULong;           { # of last request processed by server }
                             send_event: Bool;        { true if this came from a SendEvent request }
                             display: PDisplay;       { Display the event was read from }
                             parent,                  { parent of the window }
                             window: Window;          { window id of window created }
                             x,                       { window location }
                             y,
                             width,                   { size of window }
                             height,
                             border_width: LongInt;   { border width }
                             override_redirect: Bool; { creation should be overridden }
                           End;

      PXDestroyWindowEvent = ^XDestroyWindowEvent;
      XDestroyWindowEvent = Record {Unpacked}
                              _type: LongInt;
                              serial: ULong;     { # of last request processed by server }
                              send_event: Bool;  { true if this came from a SendEvent request }
                              display: PDisplay; { Display the event was read from }
                              event,
                              window: Window;
                            End;

      PXUnmapEvent = ^XUnmapEvent;
      XUnmapEvent = Record {Unpacked}
                      _type: LongInt;
                      serial: ULong;     { # of last request processed by server }
                      send_event: Bool;  { true if this came from a SendEvent request }
                      display: PDisplay; { Display the event was read from }
                      event,
                      window: Window;
                      from_configure: Bool;
                    End;

      PXMapEvent = ^XMapEvent;
      XMapEvent = Record {Unpacked}
                    _type: LongInt;
                    serial: ULong;           { # of last request processed by server }
                    send_event: Bool;        { true if this came from a SendEvent request }
                    display: PDisplay;       { Display the event was read from }
                    event,
                    window: Window;
                    override_redirect: Bool; { boolean, is override set... }
                  End;

      PXMapRequestEvent = ^XMapRequestEvent;
      XMapRequestEvent = Record {unpacked}
                           _type: LongInt;
                           serial: ULong;     { # of last request processed by server }
                           send_event: Bool;  { true if this came from a SendEvent request }
                           display: PDisplay; { Display the event was read from }
                           parent,
                           window: Window;
                         End;

      PXReparentEvent = ^XReparentEvent;
      XReparentEvent = Record {unpacked}
                         _type: LongInt;
                         serial: ULong;     { # of last request processed by server }
                         send_event: Bool;  { true if this came from a SendEvent request }
                         display: PDisplay; { Display the event was read from }
                         event,
                         window,
                         parent: Window;
                         x,
                         y: LongInt;
                         override_redirect: Bool;
                       End;

      PXConfigureEvent = ^XConfigureEvent;
      XConfigureEvent = Record {unpacked}
                          _type: LongInt;
                          serial: ULong;     { # of last request processed by server }
                          send_event: Bool;  { true if this came from a SendEvent request }
                          display: PDisplay; { Display the event was read from }
                          event,
                          window: Window;
                          x,
                          y,
                          width,
                          height,
                          border_width: LongInt;
                          above: Window;
                          override_redirect: Bool;
                        End;

      PXGravityEvent = ^XGravityEvent;
      XGravityEvent = Record {unpacked}
                        _type: LongInt;
                        serial: ULong;     { # of last request processed by server }
                        send_event: Bool;  { true if this came from a SendEvent request }
                        display: PDisplay; { Display the event was read from }
                        event,
                        window: Window;
                        x,
                        y: LongInt;
                      End;

      PXResizeRequestEvent = ^XResizeRequestEvent;
      XResizeRequestEvent = Record {unpacked}
                              _type: LongInt;
                              serial: ULong;     { # of last request processed by server }
                              send_event: Bool;  { true if this came from a SendEvent request }
                              display: PDisplay; { Display the event was read from }
                              window: Window;
                              width,
                              height: LongInt;
                            End;

      PXConfigureRequestEvent = ^XConfigureRequestEvent;
      XConfigureRequestEvent = Record {unpacked}
                                 _type: LongInt;
                                 serial: ULong;     { # of last request processed by server }
                                 send_event: Bool;  { true if this came from a SendEvent request }
                                 display: PDisplay; { Display the event was read from }
                                 parent,
                                 window: Window;
                                 x,
                                 y,
                                 width,
                                 height,
                                 border_width: LongInt;
                                 above: Window;
                                 detail: LongInt;   { Above, Below, TopIf, BottomIf, Opposite }
                                 value_mask: ULong;
                               End;

      PXCirculateEvent = ^XCirculateEvent;
      XCirculateEvent = Record {unpacked}
                          _type: LongInt;
                          serial: ULong;     { # of last request processed by server }
                          send_event: Bool;  { true if this came from a SendEvent request }
                          display: PDisplay; { Display the event was read from }
                          event,
                          window: Window;
                          place: LongInt;    { PlaceOnTop, PlaceOnBottom }
                        End;

      PXCirculateRequestEvent = ^XCirculateRequestEvent;
      XCirculateRequestEvent = Record {unpacked}
                                 _type: LongInt;
                                 serial: ULong;     { # of last request processed by server }
                                 send_event: Bool;  { true if this came from a SendEvent request }
                                 display: PDisplay; { Display the event was read from }
                                 parent,
                                 window: Window;
                                 place: LongInt;    { PlaceOnTop, PlaceOnBottom }
                               End;

      PXPropertyEvent = ^XPropertyEvent;
      XPropertyEvent = Record {Unpacked}
                         _type: LongInt;
                         serial: ULong;     { # of last request processed by server }
                         send_event: Bool;  { true if this came from a SendEvent request }
                         display: PDisplay; { Display the event was read from }
                         window: Window;
                         atom: Atom;
                         time: Time;
                         state: LongInt;    { NewValue, Deleted }
                       End;

      PXSelectionClearEvent = ^XSelectionClearEvent;
      XSelectionClearEvent = Record {Unpacked}
                               _type: LongInt;
                               serial: ULong;     { # of last request processed by server }
                               send_event: Bool;  { true if this came from a SendEvent request }
                               display: PDisplay; { Display the event was read from }
                               window: Window;
                               selection: Atom;
                               time: Time;
                             End;

      PXSelectionRequestEvent = ^XSelectionRequestEvent;
      XSelectionRequestEvent = Record {Unpacked}
                                 _type: LongInt;
                                 serial: ULong;     { # of last request processed by server }
                                 send_event: Bool;  { true if this came from a SendEvent request }
                                 display: PDisplay; { Display the event was read from }
                                 owner,
                                 requestor: Window;
                                 selection,
                                 target,
                                 _property: Atom;
                                 time: Time;
                               End;

      PXSelectionEvent = ^XSelectionEvent;
      XSelectionEvent = Record {Unpacked}
                          _type: LongInt;
                          serial: ULong;     { # of last request processed by server }
                          send_event: Bool;  { true if this came from a SendEvent request }
                          display: PDisplay; { Display the event was read from }
                          requestor: Window;
                          selection,
                          target,
                          _property: Atom;   { ATOM or None }
                          time: Time;
                        End;

      PXColormapEvent = ^XColormapEvent;
      XColormapEvent = Record {unpacked}
                         _type: LongInt;
                         serial: ULong;      { # of last request processed by server }
                         send_event: Bool;   { true if this came from a SendEvent request }
                         display: PDisplay;  { Display the event was read from }
                         window: Window;
                         colormap: Colormap; { COLORMAP or None }
                        {$IfDef __cplusplus}
                         c_new: Bool;        { C++ }
                        {$else}
                         _new: Bool;
                        {$endif}
                         state: LongInt;     { ColormapInstalled, ColormapUninstalled }
                       End;

      PXClientMessageEvent = ^XClientMessageEvent;
      XClientMessageEvent = Record {Unpacked}
                              _type: LongInt;
                              serial: ULong;      { # of last request processed by server }
                              send_event: Bool;   { true if this came from a SendEvent request }
                              display: PDisplay;  { Display the event was read from }
                              window: Window;
                              message_type: Atom;
                              format: LongInt;
                              data: packed Record
                                      Case LongInt of
                                        0: ( b: packed Array[ 0 .. 19 ] of char );
                                        1: ( s: packed Array[ 0 .. 9 ] of Integer );
                                        2: ( l: packed Array[ 0 .. 4 ] of ULong );
                                    End;
                            End;

      PXMappingEvent = ^XMappingEvent;
      XMappingEvent = Record {Unpacked}
                        _type: LongInt;
                        serial: ULong;     { # of last request processed by server }
                        send_event: Bool;  { true if this came from a SendEvent request }
                        display: PDisplay; { Display the event was read from }
                        window: Window;    { unused }
                        request,           { one of MappingModifier, MappingKeyboard, MappingPointer }
                        first_keycode,     { first keycode }
                        count: LongInt;    { defines range of change w. first_keycode }
                      End;

      PXErrorEvent = ^XErrorEvent;
      XErrorEvent = Record {Unpacked}
                      _type: LongInt;
                      display: PDisplay; { Display the event was read from }
                      resourceid: XID;   { resource id }
                      serial: ULong;     { serial number of failed request }
                      error_code,        { error code of failed request }
                      request_code,      { Major op-code of failed request }
                      minor_code: byte;  { Minor op-code of failed request }
                    End;

      PXAnyEvent = ^XAnyEvent;
      XAnyEvent = Record {unpacked}
                    _type: LongInt;
                    serial: ULong;     { # of last request processed by server }
                    send_event: Bool;  { true if this came from a SendEvent request }
                    display: PDisplay; { Display the event was read from }
                    window: Window;    { window on which event was requested in event mask }
                  End;

(**************************************************************
 *
 * GenericEvent.  This event is the standard event for all newer extensions.
 *)

    Type
      PXGenericEvent = ^XGenericEvent;
      XGenericEvent = Record {Unpacked}
                        _type: LongInt;    { of event. Always GenericEvent }
                        serial: ULong;     { # of last request processed }
                        send_event: Bool;  { true if from SendEvent request }
                        display: PDisplay; { Display the event was read from }
                        extension,         { major opcode of extension that caused the event }
                        evtype: LongInt;   { actual event type. }
                      End;

      PXGenericEventCookie = ^XGenericEventCookie;
      XGenericEventCookie = Record {Unpacked}
                              _type: LongInt;    { of event. Always GenericEvent }
                              serial: ULong;     { # of last request processed }
                              send_event: Bool;  { true if from SendEvent request }
                              display: PDisplay; { Display the event was read from }
                              extension,         { major opcode of extension that caused the event }
                              evtype: LongInt;   { actual event type. }
                              cookie: DWord;
                              data: pointer;
                            End;

    (*
     * this union is defined so Xlib can always use the same sized
     * event structure internally, to avoid memory fragmentation.
     *)

      P_XEvent = ^_XEvent;
      _XEvent = packed Record
                  Case LongInt of
                    0: ( _type: LongInt ); { must not be changed; first element }
                    1: ( xany: XAnyEvent );
                    2: ( xkey: XKeyEvent );
                    3: ( xbutton: XButtonEvent );
                    4: ( xmotion: XMotionEvent );
                    5: ( xcrossing: XCrossingEvent );
                    6: ( xfocus: XFocusChangeEvent );
                    7: ( xexpose: XExposeEvent );
                    8: ( xgraphicsexpose: XGraphicsExposeEvent );
                    9: ( xnoexpose: XNoExposeEvent );
                    10: ( xvisibility: XVisibilityEvent );
                    11: ( xcreatewindow: XCreateWindowEvent );
                    12: ( xdestroywindow: XDestroyWindowEvent );
                    13: ( xunmap: XUnmapEvent );
                    14: ( xmap: XMapEvent );
                    15: ( xmaprequest: XMapRequestEvent );
                    16: ( xreparent: XReparentEvent );
                    17: ( xconfigure: XConfigureEvent );
                    18: ( xgravity: XGravityEvent );
                    19: ( xresizerequest: XResizeRequestEvent );
                    20: ( xconfigurerequest: XConfigureRequestEvent );
                    21: ( xcirculate: XCirculateEvent );
                    22: ( xcirculaterequest: XCirculateRequestEvent );
                    23: ( xproperty: XPropertyEvent );
                    24: ( xselectionclear: XSelectionClearEvent );
                    25: ( xselectionrequest: XSelectionRequestEvent );
                    26: ( xselection: XSelectionEvent );
                    27: ( xcolormap: XColormapEvent );
                    28: ( xclient: XClientMessageEvent );
                    29: ( xmapping: XMappingEvent );
                    30: ( xerror: XErrorEvent );
                    31: ( xkeymap: XKeymapEvent );
                    32: ( xgeneric: XGenericEvent );
                    33: ( xcookie: XGenericEventCookie );
                    34: ( pad: packed Array[ 0 .. 23 ] of ULong );
                End;
      XEvent = _XEvent;
      PXEvent = ^XEvent;
      TXEvent = XEvent;

{$endif} {_XEvent_}

    Function XAllocID( dpy: PDisplay ): XID;

    (*
     * per character font metric information.
     *)

    Type
      PXCharStruct = ^XCharStruct;
      XCharStruct = packed Record
                      lbearing,          { origin to left edge of raster }
                      rbearing,          { origin to right edge of raster }
                      width,             { advance to next char's origin }
                      ascent,            { baseline to top edge of raster }
                      descent: smallint; { baseline to bottom edge of raster }
                      attributes: word;  { per char flags (not predefined) }
                    End;
    (*
     * To allow arbitrary information with fonts, there are additional properties
     * returned.
     *)

      PXFontProp = ^XFontProp;
      XFontProp = packed Record
                    name: Atom;
                    card32: ULong;
                  End;

      PXFontStruct = ^XFontStruct;
      XFontStruct = Record {packed}
                      ext_data: PXExtData;     { hook for extension to hang data }
                      fid: Font;               { Font id for this font }
                      direction,               { hint about direction the font is painted }
                      min_char_or_byte2,       { first character }
                      max_char_or_byte2,       { last character }
                      min_byte1,               { first row that exists }
                      max_byte1: DWord;        { last row that exists }
                      all_chars_exist: Bool;   { flag if all characters have non-zero size }
                      default_char: DWord;     { char to print for undefined character }
                      n_properties: LongInt;   { how many properties there are }
                      properties: PXFontProp;  { pointer to array of additional properties }
                      min_bounds,              { minimum bounds over all existing char }
                      max_bounds: XCharStruct; { maximum bounds over all existing char }
                      per_char: PXCharStruct;  { first_char to last_char information }
                      ascent,                  { log. extent above baseline for spacing }
                      descent: LongInt;        { log. descent below baseline for spacing }
                    End;
      PPXFontStruct = ^PXFontStruct;

    (*
     * PolyText routines take these as arguments.
     *)

      PXTextItem = ^XTextItem;
      XTextItem = packed Record
                    chars: PChar;   { pointer to string }
                    nchars,         { number of characters }
                    delta: LongInt; { delta between strings }
                    font: Font;     { font to print it in, None don't change }
                  End;

      PXChar2b = ^XChar2b;
      XChar2b = packed Record { normal 16 bit characters are two bytes }
                  byte1,
                  byte2: byte;
                End;

      PXTextItem16 = ^XTextItem16;
      XTextItem16 = packed Record
                      chars: PXChar2b; { two byte characters }
                      nchars,          { number of characters }
                      delta: LongInt;  { delta between strings }
                      font: Font;      { font to print it in, None don't change }
                    End;

      PXEDataObject = ^XEDataObject;
      XEDataObject = packed Record
                       Case LongInt of
                         0: ( display: PDisplay );
                         1: ( gc: GC );
                         2: ( visual: PVisual );
                         3: ( screen: PScreen );
                         4: ( pixmap_format: PScreenFormat );
                         5: ( font: PXFontStruct );
                     End;

      PXFontSetExtents = ^XFontSetExtents;
      XFontSetExtents = packed Record
                          max_ink_extent,
                          max_logical_extent: XRectangle;
                        End;

(* unused:
      XOMProc: Procedure; *)

      P_XOM  = ^_XOM;
      PXOM = ^XOM;
      XOM = P_XOM;

      P_XOC  = ^_XOC;
      PXOC = ^XOC;
      XOC = P_XOC;
      XFontSet = PXOC;
      PXFontSet = ^XFontSet;

      PWChar_t = ^WChar_t;
      WChar_t = DWord;

      PXmbTextItem = ^XmbTextItem;
      XmbTextItem = packed Record
                      chars: PChar;
                      nchars,
                      delta: LongInt;
                      font_set: XFontSet;
                    End;

      PXwcTextItem = ^XwcTextItem;
      XwcTextItem = packed Record
                      chars: Pwchar_t;
                      nchars,
                      delta: LongInt;
                      font_set: XFontSet;
                    End;

    Const
      XNRequiredCharSet = 'requiredCharSet';
      XNQueryOrientation = 'queryOrientation';
      XNBaseFontName = 'baseFontName';
      XNOMAutomatic = 'omAutomatic';
      XNMissingCharSet = 'missingCharSet';
      XNDefaultString = 'defaultString';
      XNOrientation = 'orientation';
      XNDirectionalDependentDrawing = 'directionalDependentDrawing';
      XNContextualDrawing = 'contextualDrawing';
      XNFontInfo = 'fontInfo';

    Type
      PXOMCharSetList = ^XOMCharSetList;
      XOMCharSetList = Record {Unpacked}
                         charset_count: LongInt;
                         charset_list : ^PChar;
                       End;

      PXOrientation = ^XOrientation;
      XOrientation =  LongInt;

    Const
      XOMOrientation_LTR_TTB = 0;
      XOMOrientation_RTL_TTB = 1;
      XOMOrientation_TTB_LTR = 2;
      XOMOrientation_TTB_RTL = 3;
      XOMOrientation_Context = 4;

    Type
      PXOMOrientation = ^XOMOrientation;
      XOMOrientation = Record {Unpacked}
                         num_orientation: LongInt;
                         orientation: PXOrientation; { Input Text description }
                       End;

      PXOMFontInfo = ^XOMFontInfo;
      XOMFontInfo = Record {Unpacked}
                      num_font: LongInt;
                      font_struct_list: ^PXFontStruct;
                      font_name_list: ^PChar;
                    End;

      P_XIM  = ^_XIM;
      PXIM = ^XIM;
      XIM = P_XIM;

      P_XIC  = ^_XIC;
      PXIC = ^XIC;
      XIC = P_XIC;

     {$IfDef VirtualPascal}
     {&Cdecl+}
      XIMProc = Procedure( P1: XIM; P2, P3: XPointer );

      XICProc = Function( P1: XIC; P2, P3: XPointer ): Bool;

      XIDProc = Procedure( P1: PDisplay; P2, P3: XPointer );
     {&Cdecl-}
     {$Else}
      XIMProc = Procedure( P1: XIM; P2, P3: XPointer ); cdecl;

      XICProc = Function( P1: XIC; P2, P3: XPointer ): Bool; cdecl;

      XIDProc = Procedure( P1: PDisplay; P2, P3: XPointer ); cdecl;
     {$EndIf} {VP}

      PXIMStyle = ^XIMStyle;
      XIMStyle = ULong;

      PXIMStyles = ^XIMStyles;
      XIMStyles = Record {Unpacked}
                    count_styles: word;
                    supported_styles: PXIMStyle;
                  End;

    Const
      XIMPreeditArea = $0001;
      XIMPreeditCallbacks = $0002;
      XIMPreeditPosition = $0004;
      XIMPreeditNothing = $0008;
      XIMPreeditNone = $0010;
      XIMStatusArea = $0100;
      XIMStatusCallbacks = $0200;
      XIMStatusNothing = $0400;
      XIMStatusNone = $0800;

      XNVaNestedList = 'XNVaNestedList';
      XNQueryInputStyle = 'queryInputStyle';
      XNClientWindow = 'clientWindow';
      XNInputStyle = 'inputStyle';
      XNFocusWindow = 'focusWindow';
      XNResourceName = 'resourceName';
      XNResourceClass = 'resourceClass';
      XNGeometryCallback = 'geometryCallback';
      XNDestroyCallback = 'destroyCallback';
      XNFilterEvents = 'filterEvents';
      XNPreeditStartCallback = 'preeditStartCallback';
      XNPreeditDoneCallback = 'preeditDoneCallback';
      XNPreeditDrawCallback = 'preeditDrawCallback';
      XNPreeditCaretCallback = 'preeditCaretCallback';
      XNPreeditStateNotifyCallback = 'preeditStateNotifyCallback';
      XNPreeditAttributes = 'preeditAttributes';
      XNStatusStartCallback = 'statusStartCallback';
      XNStatusDoneCallback = 'statusDoneCallback';
      XNStatusDrawCallback = 'statusDrawCallback';
      XNStatusAttributes = 'statusAttributes';
      XNArea = 'area';
      XNAreaNeeded = 'areaNeeded';
      XNSpotLocation = 'spotLocation';
      XNColormap = 'colorMap';
      XNStdColormap = 'stdColorMap';
      XNForeground = 'foreground';
      XNBackground = 'background';
      XNBackgroundPixmap = 'backgroundPixmap';
      XNFontSet = 'fontSet';
      XNLineSpace = 'lineSpace';

      XNCursor = 'cursor';
      XNQueryIMValuesList = 'queryIMValuesList';
      XNQueryICValuesList = 'queryICValuesList';
      XNVisiblePosition = 'visiblePosition';
      XNR6PreeditCallback = 'r6PreeditCallback';
      XNStringConversionCallback = 'stringConversionCallback';
      XNStringConversion = 'stringConversion';
      XNResetState = 'resetState';
      XNHotKey = 'hotKey';
      XNHotKeyState = 'hotKeyState';
      XNPreeditState = 'preeditState';
      XNSeparatorofNestedList = 'separatorofNestedList';

      XBufferOverflow = -1;
      XLookupNone = 1;
      XLookuPChars = 2;
      XLookupKeySym = 3;
      XLookupBoth = 4;

    Type
      PXVaNestedList = ^XVaNestedList;
      XVaNestedList = pointer;

      PXIMCallback = ^XIMCallback;
      XIMCallback = packed Record
                      client_data: XPointer;
                      callback: XIMProc;
                    End;

      PXICCallback = ^XICCallback;
      XICCallback = packed Record
                      client_data: XPointer;
                      callback: XICProc;
                    End;

      PXIMFeedback = ^XIMFeedback;
      XIMFeedback = ULong;

    Const
      XIMReverse = 1;
      XIMUnderline = 1 shl 1;
      XIMHighlight = 1 shl 2;
      XIMPrimary = 1 shl 5;
      XIMSecondary = 1 shl 6;
      XIMTertiary = 1 shl 7;
      XIMVisibleToForward = 1 shl 8;
      XIMVisibleToBackword = 1 shl 9;
      XIMVisibleToCenter = 1 shl 10;

    Type
      P_XIMText = ^_XIMText;
      _XIMText = Record {Unpacked}
                   length: word;
                   feedback: PXIMFeedback;
                   encoding_is_wchar: Bool;
                   _string: packed Record
                              Case LongInt of
                                0: ( multi_byte: PChar );
                                1: ( wide_char: Pwchar_t );
                            End;
                 End;
      XIMText = _XIMText;
      PXIMText = ^XIMText;

      PXIMPreeditState = ^XIMPreeditState;
      XIMPreeditState = ULong;

    Const
      XIMPreeditUnKnown = 0;
      XIMPreeditEnable = 1;
      XIMPreeditDisable = 1 shl 1;

    Type
      P_XIMPreeditStateNotifyCallbackStruct = ^_XIMPreeditStateNotifyCallbackStruct;
      _XIMPreeditStateNotifyCallbackStruct = packed Record
                                               state: XIMPreeditState;
                                             End;
      XIMPreeditStateNotifyCallbackStruct = _XIMPreeditStateNotifyCallbackStruct;
      PXIMPreeditStateNotifyCallbackStruct = ^XIMPreeditStateNotifyCallbackStruct;

      PXIMResetState = ^XIMResetState;
      XIMResetState = DWord;

    Const
      XIMInitialState = 1;
      XIMPreserveState = 1 shl 1;

    Type
      PXIMStringConversionFeedback = ^XIMStringConversionFeedback;
      XIMStringConversionFeedback = ULong;

    Const
      XIMStringConversionLeftEdge = $00000001;
      XIMStringConversionRightEdge = $00000002;
      XIMStringConversionTopEdge = $00000004;
      XIMStringConversionBottomEdge = $00000008;
      XIMStringConversionConcealed = $00000010;
      XIMStringConversionWrapped = $00000020;

    Type
      P_XIMStringConversionText = ^_XIMStringConversionText;
      _XIMStringConversionText = Record {Unpacked}
                                   length: word;
                                   feedback: PXIMStringConversionFeedback;
                                   encoding_is_wchar: Bool;
                                   _string: packed Record
                                              Case LongInt of
                                                0: ( mbs: PChar );
                                                1: ( wcs: Pwchar_t );
                                            End;
                                 End;
      XIMStringConversionText = _XIMStringConversionText;
      PXIMStringConversionText = ^XIMStringConversionText;

      PXIMStringConversionPosition = ^XIMStringConversionPosition;
      XIMStringConversionPosition = word;

      PXIMStringConversionType = ^XIMStringConversionType;
      XIMStringConversionType = word;

    Const
      XIMStringConversionBuffer = $0001;
      XIMStringConversionLine = $0002;
      XIMStringConversionWord = $0003;
      XIMStringConversionChar = $0004;

    Type
      PXIMStringConversionOperation = ^XIMStringConversionOperation;
      XIMStringConversionOperation = word;

    Const
      XIMStringConversionSubstitution = $0001;
      XIMStringConversionRetrieval = $0002;

    Type
      PXIMCaretDirection = ^XIMCaretDirection;
      XIMCaretDirection =  LongInt;

    Const
      XIMForwardChar = 0;
      XIMBackwardChar = 1;
      XIMForwarDWord = 2;
      XIMBackwarDWord = 3;
      XIMCaretUp = 4;
      XIMCaretDown = 5;
      XIMNextLine = 6;
      XIMPreviousLine = 7;
      XIMLineStart = 8;
      XIMLineEnd = 9;
      XIMAbsolutePosition = 10;
      XIMDontChange = 11;

    Type
      P_XIMStringConversionCallbackStruct = ^_XIMStringConversionCallbackStruct;
      _XIMStringConversionCallbackStruct = Record {Unpacked}
                                             position: XIMStringConversionPosition;
                                             direction: XIMCaretDirection;
                                             operation: XIMStringConversionOperation;
                                             factor: word;
                                             text : PXIMStringConversionText;
                                           End;
      XIMStringConversionCallbackStruct = _XIMStringConversionCallbackStruct;
      PXIMStringConversionCallbackStruct = ^XIMStringConversionCallbackStruct;

      P_XIMPreeditDrawCallbackStruct = ^_XIMPreeditDrawCallbackStruct;
      _XIMPreeditDrawCallbackStruct = Record {Unpacked}
                                        caret,               { Cursor offset within pre-edit string }
                                        chg_first,           { Starting change position }
                                        chg_length: LongInt; { Length of the change in character count }
                                        text: PXIMText;
                                      End;
      XIMPreeditDrawCallbackStruct = _XIMPreeditDrawCallbackStruct;
      PXIMPreeditDrawCallbackStruct = ^XIMPreeditDrawCallbackStruct;

      PXIMCaretStyle = ^XIMCaretStyle;
      XIMCaretStyle = LongInt;

    Const
      XIMIsInvisible = 0; { Disable caret feedback }
      XIMIsPrimary = 1;   { UI defined caret feedback }
      XIMIsSecondary = 2; { UI defined caret feedback }

    Type
      P_XIMPreeditCaretCallbackStruct = ^_XIMPreeditCaretCallbackStruct;
      _XIMPreeditCaretCallbackStruct = packed Record
                                         position: LongInt;            { Caret offset within pre-edit string }
                                         direction: XIMCaretDirection; { Caret moves direction }
                                         style: XIMCaretStyle;         { Feedback of the caret }
                                       End;
      XIMPreeditCaretCallbackStruct = _XIMPreeditCaretCallbackStruct;
      PXIMPreeditCaretCallbackStruct = ^XIMPreeditCaretCallbackStruct;

      PXIMStatusDataType = ^XIMStatusDataType;
      XIMStatusDataType =  LongInt;

    Const
      XIMTextType = 0;
      XIMBitmapType = 1;

    Type
      P_XIMStatusDrawCallbackStruct = ^_XIMStatusDrawCallbackStruct;
      _XIMStatusDrawCallbackStruct = Record {Unpacked}
                                       _type: XIMStatusDataType;
                                       data: packed Record
                                               Case LongInt of
                                                 0: ( text: PXIMText );
                                                 1: ( bitmap: Pixmap );
                                             End;
                                     End;
      XIMStatusDrawCallbackStruct = _XIMStatusDrawCallbackStruct;
      PXIMStatusDrawCallbackStruct = ^XIMStatusDrawCallbackStruct;

      P_XIMHotKeyTrigger = ^_XIMHotKeyTrigger;
      _XIMHotKeyTrigger = Record {Unpacked}
                            keysym: KeySym;
                            modifier,
                            modifier_mask: LongInt;
                          End;
      XIMHotKeyTrigger = _XIMHotKeyTrigger;
      PXIMHotKeyTrigger = ^XIMHotKeyTrigger;

      P_XIMHotKeyTriggers = ^_XIMHotKeyTriggers;
      _XIMHotKeyTriggers = Record {Unpacked}
                             num_hot_key: LongInt;
                             key: PXIMHotKeyTrigger;
                           End;
      XIMHotKeyTriggers = _XIMHotKeyTriggers;
      PXIMHotKeyTriggers = ^XIMHotKeyTriggers;

      PXIMHotKeyState = ^XIMHotKeyState;
      XIMHotKeyState = ULong;

    Const
      XIMHotKeyStateON = $0001;
      XIMHotKeyStateOFF = $0002;

    Type
      PXIMValuesList = ^XIMValuesList;
      XIMValuesList = Record {Unpacked}
                        count_values: word;
                        supported_values: ^PChar;
                      End;
{$IfDef Win32}
{$IfNDef _XLIBINT_}
// #define _Xdebug (*_Xdebug_p)
{$EndIf} {_XLibInt_}
{$EndIf} {Win32}

      Var
       {$IfDef FreePascal}
        _Xdebug: LongInt; Cvar; external;
       {$Else}
{unfinished}
         _Xdebug: LongInt;
       {$EndIf} {FP}

    Function XLoadQueryFont( Display: PDisplay; Name: PChar ): PXFontStruct; cdecl;

    Function XQueryFont( Display: PDisplay; Font_ID: XID ): PXFontStruct; cdecl;

    Function XGetMotionEvents( Display: PDisplay; W: Window; Start, Stop: Time;
                               Var NEvents_Return: LongInt ): PXTimeCoord; cdecl;

    Function XDeleteModifiermapEntry( ModMap: PXModifierKeymap;
                                     {$ifDef NeedWidePrototypes}
                                      KeyCode_Entry: DWord;
                                     {$Else}
                                      KeyCode_Entry: KeyCode;
                                     {$EndIf}
                                      Modifier: LongInt ): PXModifierKeymap; cdecl;

    Function XGetModifierMapping( Display: PDisplay ): PXModifierKeymap; cdecl;

    Function XInsertModifiermapEntry( ModMap: PXModifierKeymap;
                                     {$ifDef NeedWidePrototypes}
                                      KeyCode_Entry: DWord;
                                     {$else}
                                      KeyCode_Entry: KeyCode;
                                     {$EndIf}
                                      Modifier: LongInt ): PXModifierKeymap; cdecl;

    Function XNewModifiermap( Max_Keys_Per_Mod: LongInt ): PXModifierKeymap; cdecl;

    Function XCreateImage( Display: PDisplay; Visual: PVisual; Depth: DWord; Format, Offset: LongInt; Data: PChar;
                           Width, Height: DWord; Bitmap_Pad, Bytes_Per_Line: LongInt ): PXImage; cdecl;

    Function XInitImage( Image: PXImage ): Status; cdecl;

    Function XGetImage( Display: PDisplay; D: Drawable; X, Y: LongInt; Width,
                        Height, Plane_Mask: ULong; Format: LongInt ): PXImage; cdecl;

    Function XGetSubImage( Display: PDisplay; D: Drawable; X, Y: LongInt; Width, Height: DWord; Plane_Mask: ULong;
                           Format: LongInt; Dest_Image: PXImage; Dest_X, Dest_Y: LongInt ): PXImage; cdecl;

    (*
     * X function declarations.
     *)

    Function XOpenDisplay( Display_Name: PChar ): PDisplay; cdecl;

    Procedure XrmInitialize; cdecl;

    Function XFetchBytes( Display: PDisplay; Var NBytes_Return: LongInt ): PChar; cdecl;

    Function XFetchBuffer( Display: PDisplay; Var NBytes_Return: LongInt; Buffer: LongInt ): PChar; cdecl;

    Function XGetAtomName( Display: PDisplay; Which_Atom: Atom ): PChar; cdecl;

    Function XGetAtomNames( Dpy: PDisplay; Var Atoms: Atom; Count: LongInt; Var Names_Return: PChar ): Status; cdecl;

    Function XGetDefault( Display: PDisplay; _Program, Option: PChar ): PChar; Cdecl;

    Function XDisplayName( _String: PChar ): PChar; Cdecl;

    Function XKeysymToString( Key_Sym: KeySym ): PChar; cdecl;

    Type
     {$IfDef VirtualPascal}
     {&Cdecl+}
      First_Function_Type = Function( Display: PDisplay ): LongInt;
     {&Cdecl-}
     {$Else}
      First_Function_Type = Function( Display: PDisplay ): LongInt; cdecl;
     {$EndIf} {VP}
      PPChar = ^PChar;

    Function XSynchronize( Display: PDisplay; OnOff: Bool ): First_Function_Type; cdecl;

    Function XSetAfterFunction( Display: PDisplay; P1: First_Function_Type ): First_Function_Type; cdecl;

    Function XInternAtom( Display: PDisplay; Atom_Name: PChar; Only_If_Exists: Bool ): Atom; cdecl;

    Function XInternAtoms( Dpy: PDisplay; Var Names: PChar; Count: LongInt;
                                          OnlyIfExists: Bool; Var Atoms_Return: Atom ): Status; cdecl;

    Function XCopyColormapAndFree( Display: PDisplay; Color_Map: Colormap ): Colormap; cdecl;

    Function XCreateColormap( Display: PDisplay; W: Window; Visual: PVisual; Alloc: LongInt ): Colormap; cdecl;

    Function XCreatePixmapCursor( Display: PDisplay;  Source: Pixmap; Mask: Pixmap;
                                  ForeGround_Color, Background_Color: PXColor; X, Y: DWord ): Cursor; cdecl;

    Function XCreateGlyphCursor( Display: PDisplay; Source_Font, Mask_Font: Font; Source_Char, Mask_Char: DWord;
                                 Foreground_Color, Background_Color: PXColor ): Cursor; cdecl;

    Function XCreateFontCursor( Display: PDisplay; Shape: DWord ): Cursor; cdecl;

    Function XLoadFont( Display: PDisplay; Name: PChar ): Font; cdecl;

    Function XCreateGC( Display: PDisplay; D: Drawable; ValueMask: ULong; Values: PXGCValues): GC; cdecl;

    Function XGContextFromGC( G_C: GC ): GContext; cdecl;

    Procedure XFlushGC( Display: PDisplay; G_C: GC ); cdecl;

    Function XCreatePixmap( Display: PDisplay; D: Drawable; Width, Height, Depth: DWord ): Pixmap; cdecl;

    Function XCreateBitmapFromData( Display: PDisplay; D: Drawable; Data: PChar; Width, Height: LongInt ): Pixmap; cdecl;

    Function XCreatePixmapFromBitmapData( Display: PDisplay; D: Drawable; Data: PChar; Width, Height: DWord;
                                          FG, BG: ULong; Depth: DWord ): Pixmap; cdecl;

    Function XCreateSimpleWindow( Display: PDisplay; Parent: Window; X, Y: LongInt; Width, Height,
                                  Border_Width: DWord; Border, Background: ULong ): Window; cdecl;

    Function XGetSelectionOwner( Display: PDisplay; Selection: Atom ): Window; cdecl;

    Function XCreateWindow( Display: PDisplay; Parent: Window; X, Y: LongInt; Width, Height, Border_Width: DWord;
                            Depth: LongInt; _Class: DWord; Visual: PVisual;
                            ValueMask: ULong; Attributes: PXSetWindowAttributes ): Window; cdecl;

    Function XListInstalledColormaps( Display: PDisplay; W: Window; Num_Return: PLongInt ): PColormap; cdecl;

    Function XListFonts( Display: PDisplay; Pattern: PChar; MaxNames: LongInt;
                         Var Actual_Count_Return: LongInt ): PPChar; cdecl;

    Function XListFontsWithInfo( Display: PDisplay; Pattern: PChar; MaxNames: LongInt;
                                 Var Count_Return: LongInt; Var Info_Return: PXFontStruct ): PPChar; cdecl;

    Function XGetFontPath( Display: PDisplay; Var NPaths_Return: LongInt): PPChar; cdecl;

    Function XListExtensions( Display: PDisplay; Var NExtensions_Return: LongInt ): PPChar; cdecl;

    Function XListProperties( Display: PDisplay; W: Window; Var Num_Prop_Return: LongInt ): PAtom; cdecl;

    Function XListHosts( Display: PDisplay; Var NHosts_Return: LongInt; Var State_Return: Bool ): PXHostAddress; cdecl;

    Function XKeycodeToKeysym( Display: PDisplay;
                              {$ifDef NeedWidePrototypes}
                               key_code: DWord;
                              {$else}
                               key_code: KeyCode;
                              {$endif}
                               index: LongInt ): KeySym; cdecl;

    Function _XLookupKeysym( Key_Event: PXKeyEvent; Index: LongInt ): KeySym; cdecl;

    Function XGetKeyboardMapping( Display: PDisplay;
                                 {$ifDef NeedWidePrototypes}
                                  First_KeyCode: DWord;
                                 {$else}
                                  First_KeyCode: KeyCode;
                                 {$endif}
                                  Keycode_Count: LongInt;
                                  Var keysyms_per_keycode_return: LongInt ): PKeySym; cdecl;

    Function XStringToKeysym( _String: PChar ): KeySym; cdecl;

    Function XMaxRequestSize( Display: PDisplay ): LongInt; cdecl;

    Function XExtendedMaxRequestSize( Display: PDisplay ): LongInt; cdecl;

    Function XResourceManagerString( Display: PDisplay ): PChar; cdecl;

    Function XScreenResourceString( Screen: PScreen ): PChar; cdecl;

    Function XDisplayMotionBufferSize( Display: PDisplay ): ULong; cdecl;

    Function XVisualIDFromVisual( Visual: PVisual ): VisualID; cdecl;

    (* multithread routines *)

    Function XInitThreads: Status; cdecl;

    Procedure XLockDisplay( Display: PDisplay ); cdecl;

    Procedure XUnlockDisplay( Display: PDisplay ); cdecl;

    (* routines for dealing with extensions *)

    Function XInitExtension( Display: PDisplay; Name: PChar ): PXExtCodes; cdecl;

    Function XAddExtension( Display: PDisplay ): PXExtCodes; cdecl;

    Function XFindOnExtensionList( Var Structure: PXExtData; Number: LongInt ): PXExtData; cdecl;

    Function XEHeadOfExtensionList( _object: XEDataObject ): PPXExtData; cdecl;

    (* these are routines for which there are also macros *)

    Function XRootWindow( Display: PDisplay; Screen_Number: LongInt ): Window; cdecl;

    Function XDefaultRootWindow( Display: PDisplay ): Window; cdecl;

    Function XRootWindowOfScreen( Screen: PScreen ): Window; cdecl;

    Function XDefaultVisual( Display: PDisplay; Screen_Number: LongInt ): PVisual; cdecl;

    Function XDefaultVisualOfScreen( Screen: PScreen ): PVisual; cdecl;

    Function XDefaultGC( Display: PDisplay; Screen_Number: LongInt ): GC; cdecl;

    Function XDefaultGCOfScreen( Screen: PScreen ): GC; cdecl;

    Function XBlackPixel( Display: PDisplay; Screen_Number: LongInt ): ULong; cdecl;

    Function XWhitePixel( Display: PDisplay; Screen_Number: LongInt ): ULong; cdecl;

    Function XAllPlanes: ULong; cdecl;

    Function XBlackPixelOfScreen( Screen: PScreen ): ULong; cdecl;

    Function XWhitePixelOfScreen( Screen: PScreen ): ULong; cdecl;

    Function XNextRequest( Display: PDisplay ): ULong; cdecl;

    Function XLastKnownRequestProcessed( Display: PDisplay ): ULong; cdecl;

    Function XServerVendor( Display: PDisplay ): PChar; cdecl;

    Function XDisplayString( Display: PDisplay ): PChar; cdecl;

    Function XDefaultColormap( Display: PDisplay; Screen_Number: LongInt ): Colormap; cdecl;

    Function XDefaultColormapOfScreen( Screen: PScreen ): Colormap; cdecl;

    Function XDisplayOfScreen( Screen: PScreen ): PDisplay; cdecl;

    Function XScreenOfDisplay( Display: PDisplay; Screen_Number: LongInt ): PScreen; cdecl;

    Function XDefaultScreenOfDisplay( Display: PDisplay ): PScreen; cdecl;

    Function XEventMaskOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XScreenNumberOfScreen( Screen: PScreen ): LongInt; cdecl;

    Type
     { WARNING, this type not in Xlib spec }
     {$IfDef VirtualPascal}
     {&Cdecl+}
      XErrorHandler = Function( Display: PDisplay; Error_Event: PXErrorEvent ): LongInt;
     {&Cdecl-}
     {$Else}
      XErrorHandler = Function( Display: PDisplay; Error_Event: PXErrorEvent ): LongInt; cdecl;
     {$EndIf} {VP}

    Function XSetErrorHandler( Handler: XErrorHandler ): XErrorHandler; cdecl;

    Type
    { WARNING, this type not in Xlib spec }
     {$IfDef VirtualPascal}
     {&Cdecl+}
      XIOErrorHandler = Function( Display: PDisplay ): LongInt;
     {&Cdecl-}
     {$Else}
      XIOErrorHandler = Function( Display: PDisplay ): LongInt; cdecl;
     {$EndIf} {VP}

    Function XSetIOErrorHandler( Handler: XIOErrorHandler ): XIOErrorHandler; cdecl;

    Function XListPixmapFormats( Display: PDisplay; Count_Return: PLongInt ): PXPixmapFormatValues; cdecl;

    Function XListDepths( Display: PDisplay; Screen_Number: LongInt; Var Count_Return: LongInt ): PLongInt; cdecl;

    (* ICCCM routines for things that don't require special include files; *)
    (* other declarations are given in Xutil.h                             *)

    Function XReconfigureWMWindow( Display: PDisplay; W: Window; Screen_Number: LongInt;
                                   Mask: DWord; Changes: PXWindowChanges ): Status; cdecl;

    Function XGetWMProtocols( Display: PDisplay; W: Window; Var Protocols_Return: PAtom;
                              Count_Return: PLongInt ): Status; cdecl;

    Function XSetWMProtocols( Display: PDisplay; W: Window; Protocols: PAtom; Count: LongInt ): Status; cdecl;

    Function XIconifyWindow( Display: PDisplay; W: Window; Screen_Number: LongInt ): Status; cdecl;

    Function XWithdrawWindow( Display: PDisplay; W: Window; Screen_Number: LongInt ): Status; cdecl;

    Function XGetCommand( Display: PDisplay; W: Window; Var ArgV_Return: PPChar; Var ArgC_Return: LongInt ): Status; cdecl;

    Function XGetWMColormapWindows( Display: PDisplay; W: Window; Var Windows_Return: PWindow;
                                    Var Count_Return: LongInt ): Status; cdecl;

    Function XSetWMColormapWindows( Display: PDisplay; W: Window; ColorMap_Windows: PWindow; Count: LongInt ): Status; cdecl;

    Procedure XFreeStringList( list: PPChar ); cdecl;

    Function XSetTransientForHint( Display: PDisplay; W: Window; Prop_Window: Window ): LongInt; cdecl;

    (* The following are given in alphabetical order *)

    Function XActivateScreenSaver( Display: PDisplay ): LongInt; cdecl;

    Function XAddHost( Display: PDisplay; Host: PXHostAddress ): LongInt; cdecl;

    Function XAddHosts( Display: PDisplay; Hosts: PXHostAddress; Num_Hosts: LongInt ): LongInt; cdecl;

    Function XAddToExtensionList( Var Structure: P_XExtData; Ext_Data: PXExtData ): LongInt; cdecl;

    Function XAddToSaveSet( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XAllocColor( Display: PDisplay; Color_Map: Colormap; Screen_In_Out: PXColor ): Status; cdecl;

    Function XAllocColorCells( Display: PDisplay; Color_Map: Colormap; Contig: Bool;
                               Var Plane_Masks_Return: ULong; NPlanes: DWord;
                               Var Pixels_Return: ULong; NPixels: DWord ): Status; cdecl;

    Function XAllocColorPlanes( Display: PDisplay; Color_Map: Colormap; Contig: Bool; Var Pixels_Return: ULong;
                                NColors: LongInt; NReds, NGreens, Nblues: LongInt;
                                Var RMask_Return, GMask_Resurn, BMask_Return: ULong ): Status; cdecl;

    Function XAllocNamedColor( Display: PDisplay; Color_Map: Colormap; Color_Name: PChar;
                               Var Screen_Def_Return, Exact_Def_Return: XColor ): Status; cdecl;

    Function XAllowEvents( Display: PDisplay; Event_Mode: LongInt; _Time: Time ): LongInt; cdecl;

    Function XAutoRepeatOff( Display: PDisplay ): LongInt; cdecl;

    Function XAutoRepeatOn( Display: PDisplay ): LongInt; cdecl;

    Function XBell( Display: PDisplay; Percent: LongInt ): LongInt; cdecl;

    Function XBitmapBitOrder( Display: PDisplay ): LongInt; cdecl;

    Function XBitmapPad( Display: PDisplay ): LongInt; cdecl;

    Function XBitmapUnit( Display: PDisplay ): LongInt; cdecl;

    Function XCellsOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XChangeActivePointerGrab( Display: PDisplay; Event_Mask: DWord; _Cursor: Cursor; _Time: Time ): LongInt; cdecl;

    Function XChangeGC( Display: PDisplay; _GC: GC; ValueMask: ULong; Values: PXGCValues ): LongInt; cdecl;

    Function XChangeKeyboardControl( Display: PDisplay; Value_Mask: ULong; Values: PXKeyboardControl ): LongInt; cdecl;

    Function XChangeKeyboardMapping( Display: PDisplay; First_KeyCode, KeySyms_Per_KeyCode: LongInt;
                                     KeySyms: PKeySym; Num_Codes: LongInt ): LongInt; cdecl;

    Function XChangePointerControl( Display: PDisplay; Do_Accel, Do_Threshold: Bool; Accel_Numerator,
                                    Accel_Denominator, Threshold: LongInt ): LongInt; cdecl;

    Function XChangeProperty( Display: PDisplay; W: Window; _Property, _Type: Atom;
                              Format, Mode: LongInt; Var Data; NElements: LongInt ): LongInt; cdecl;

    Function XChangeSaveSet( Display: PDisplay; W: Window; Change_Mode: LongInt ): LongInt; cdecl;

    Function XChangeWindowAttributes( Display: PDisplay; W: Window; ValueMask: ULong;
                                      Attributes: PXSetWindowAttributes ): LongInt; cdecl;

    Type
     {$IfDef VirtualPascal}
     {&Cdecl+}
      Second_Function_Type = Function( Display: PDisplay; Event: PXEvent; Arg: XPointer ): Bool;
     {&Cdecl-}
     {$Else}
      Second_Function_Type = Function( Display: PDisplay; Event: PXEvent; Arg: XPointer ): Bool; cdecl;
     {$EndIf} {VP}

    Function XCheckIfEvent( Display: PDisplay; Event_Return: PXEvent;
                            Predicate: Second_Function_Type; Arg: XPointer ): Bool; cdecl;

    Function XCheckMaskEvent( Display: PDisplay; Event_Mask: LongInt; Event_Return: PXEvent ): Bool; cdecl;

    Function XCheckTypedEvent( Display: PDisplay; Event_Type: LongInt; Event_Return: PXEvent ): Bool; cdecl;

    Function XCheckTypedWindowEvent( Display: PDisplay; W: Window; Event_Type: LongInt; Event_Return: PXEvent ): Bool; cdecl;

    Function XCheckWindowEvent( Display: PDisplay; W: Window; Event_Mask: LongInt; Event_Return: PXEvent ): Bool; cdecl;

    Function XCirculateSubwindows( Display: PDisplay; W: Window; Direction: LongInt ): LongInt; cdecl;

    Function XCirculateSubwindowsDown( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XCirculateSubwindowsUp( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XClearArea( Display: PDisplay; W: Window; X, Y:LongInt; Width, Height: DWord; Exposures: Bool ): LongInt; cdecl;

    Function XClearWindow( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XCloseDisplay( Display: PDisplay ): LongInt; cdecl;

    Function XConfigureWindow( Display: PDisplay; W: Window; Value_Mask: DWord; Values: PXWindowChanges ): LongInt; cdecl;

    Function XConnectionNumber( Display: PDisplay ): LongInt; cdecl;

    Function XConvertSelection( Display: PDisplay; Selection, Target, _Property: Atom;
                                Requestor: Window; _Time: Time ): LongInt; cdecl;

    Function XCopyArea( Display: PDisplay; Src, Dest: Drawable; _GC: GC; Src_X, Src_Y: LongInt;
                                 Width, Height: DWord; Dest_X: LongInt; Dest_Y: LongInt ): LongInt; cdecl;

    Function XCopyGC( Display: PDisplay; Src: GC; ValueMask: ULong; Dest: GC ): LongInt; cdecl;

    Function XCopyPlane( Display: PDisplay; Src, Dest: Drawable; _GC: GC; Src_X, Src_Y: LongInt;
                         Width, Height: DWord; Dest_X, Dest_Y: LongInt; Plane: ULong ): LongInt; cdecl;

    Function XDefaultDepth( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDefaultDepthOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XDefaultScreen( Display: PDisplay ): LongInt; cdecl;

    Function XDefineCursor( Display: PDisplay; W: Window; _Cursor: Cursor ): LongInt; cdecl;

    Function XDeleteProperty( Display: PDisplay; W: Window; _Property: Atom ): LongInt; cdecl;

    Function XDestroyWindow( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XDestroySubwindows( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XDoesBackingStore( Screen: PScreen ): LongInt; cdecl;

    Function XDoesSaveUnders( Screen: PScreen ): Bool; cdecl;

    Function XDisableAccessControl( Display: PDisplay ): LongInt; cdecl;

    Function XDisplayCells( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDisplayHeight( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDisplayHeightMM( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDisplayKeycodes( Display: PDisplay; Min_KeyCodes_Return, Max_KeyCodes_Return: PLongInt ): LongInt; cdecl;

    Function XDisplayPlanes( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDisplayWidth( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDisplayWidthMM( Display: PDisplay; Screen_Number: LongInt ): LongInt; cdecl;

    Function XDrawArc( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                                Width, Height: DWord; Angle1, Angle2: LongInt ): LongInt; cdecl;

    Function XDrawArcs( Display: PDisplay; D: Drawable; _GC: GC; Arcs: PXArc; NArcs: LongInt ): LongInt; cdecl;

    Function XDrawImageString( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                               _String: PChar; Length: LongInt ): LongInt; cdecl;

    Function XDrawImageString16( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                                 Var _String; Length: LongInt ): LongInt; cdecl;

    Function XDrawLine( Display: PDisplay; D: Drawable; _GC: GC; X1, Y1, X2, Y2: LongInt ): LongInt; cdecl;

    Function XDrawLines( Display: PDisplay; D: Drawable; _GC: GC; Points: PXPoint;
                         NPoints: LongInt; Mode: LongInt ): LongInt; cdecl;

    Function XDrawPoint( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt ): LongInt; cdecl;

    Function XDrawPoints( Display: PDisplay; D: Drawable; _GC: GC; Points: PXPoint;
                          NPoints: LongInt; Mode: LongInt ): LongInt; cdecl;

    Function XDrawRectangle( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                             Width, Height: DWord ): LongInt; cdecl;

    Function XDrawRectangles( Display: PDisplay; D: Drawable; _GC: GC; Rectangles:
                              PXRectangle; NRectangles: LongInt ): LongInt; cdecl;

    Function XDrawSegments( Display: PDisplay; D: Drawable; _GC: GC;
                            Segments: PXSegment; NSegments: LongInt ): LongInt; cdecl;

    Function XDrawString( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                          _String: PChar; Length: LongInt ): LongInt; cdecl;

    Function XDrawString16( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                            Var _String; Length: LongInt ): LongInt; cdecl;

    Function XDrawText( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                        Items: PXTextItem; NItems: LongInt ): LongInt; cdecl;

    Function XDrawText16( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                          Items: PXTextItem16; NItems: LongInt ): LongInt; cdecl;

    Function XEnableAccessControl( Display: PDisplay ): LongInt; cdecl;

    Function XEventsQueued( Display: PDisplay; Mode: LongInt ): LongInt; cdecl;

    Function XFetchName( Display: PDisplay; W: Window; Var Window_NAme_Return: PChar ): Status; cdecl;

    Function XFillArc( _Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                       Width, Height: DWord; Angle1, Angle2: LongInt ): LongInt; cdecl;

    Function XFillArcs( Display: PDisplay; D: Drawable; _GC: GC; Arcs: PXArc; NArcs: LongInt ): LongInt; cdecl;

    Function XFillPolygon( Display: PDisplay; D: Drawable; _GC: GC; Points: PXPoint;
                           NPoints: LongInt; Shape: LongInt; Mode: LongInt ): LongInt; cdecl;

    Function XFillRectangle( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt; Width, Height: DWord ): LongInt; cdecl;

    Function XFillRectangles( Display: PDisplay; D: Drawable; _GC: GC;
                              Rectangles: PXRectangle; NRectangles: LongInt ): LongInt; cdecl;

    Function XFlush( Display: PDisplay ): LongInt; cdecl;

    Function XForceScreenSaver( Display: PDisplay; Mode: LongInt ): LongInt; cdecl;

    Function XFree( Data: pointer ): LongInt; cdecl;

    Function XFreeColormap( Display: PDisplay; Color_Map: Colormap ): LongInt; cdecl;

    Function XFreeColors( Display: PDisplay; Color_Map: Colormap; Var Pixels: ULong;
                          NPixels: LongInt; Planes: ULong ): LongInt; cdecl;

    Function XFreeCursor( Display: PDisplay; _Cursor: Cursor ): LongInt; cdecl;

    Function XFreeExtensionList( List: PPChar ): LongInt; cdecl;

    Function XFreeFont( Display: PDisplay; Font_Struct: PXFontStruct ): LongInt; cdecl;

    Function XFreeFontInfo( Names: PPChar; Free_Info: PXFontStruct; Actual_Count: LongInt ): LongInt; cdecl;

    Function XFreeFontNames( List: PPChar ): LongInt; cdecl;

    Function XFreeFontPath( List: PPChar ): LongInt; cdecl;

    Function XFreeGC( Display: PDisplay; _GC: GC ): LongInt; cdecl;

    Function XFreeModifiermap( ModMap: PXModifierKeymap ): LongInt; cdecl;

    Function XFreePixmap( Display: PDisplay; Pix_Map: Pixmap ): LongInt; cdecl;

    Function XGeometry( Display: PDisplay; Screen: LongInt; Position, Default_Position: PChar;
                        BWidth, FWidth, FHeight: DWord; XAdder, YAdder: LongInt;
                        Var X_Return, Y_Return, Width_Return, Height_Return: LongInt ): LongInt; cdecl;

    Function XGetErrorDatabaseText( Display: PDisplay; _Name, _Message, Default_String,
                                    Buffer_Return: PChar; Length: LongInt ): LongInt; cdecl;

    Function XGetErrorText( Display: PDisplay; Code: LongInt; Buffer_Return: PChar; Length: LongInt ): LongInt; cdecl;

    Function XGetFontProperty( Font_Struct: PXFontStruct; _Atom: Atom; Var Value_Return: ULong ): Bool; cdecl;

    Function XGetGCValues( Display: PDisplay; _GC: GC; ValueMask: ULong; Values_Return: PXGCValues ): Status; cdecl;

    Function XGetGeometry( Display: PDisplay; D: Drawable; Root_Return: PWindow; Var X_Return, Y_Return: LongInt;
                           Var Width_Return, Height_Return, Border_Width_Return, Depth_Return: DWord ): Status; cdecl;

    Function XGetIconName( Display: PDisplay; W: Window; Var Icon_Name_Return: PChar ): Status; cdecl;

    Function XGetInputFocus( Display: PDisplay; Var Focus_Return: Window; Var Revert_To_Return: LongInt ): LongInt; cdecl;

    Function XGetKeyboardControl( Display: PDisplay; Values_Return: PXKeyboardState ): LongInt; cdecl;

    Function XGetPointerControl( Display: PDisplay; Var Accel_Numerator_Return,
                                 Accel_Denominator_Return, Threshold_Return: LongInt ): LongInt; cdecl;

    Function XGetPointerMapping( Display: PDisplay; Var Map_Return: Byte; NMap: LongInt ): LongInt; cdecl;

    Function XGetScreenSaver( Display: PDisplay; Var TimeOut_Return, Interval_Return,
                              Prefer_Blanking_Return, Allow_Exposures_Return: LongInt ): LongInt; cdecl;

    Function XGetTransientForHint( Display: PDisplay; W: Window; Var Prop_Window_Return: Window ): Status; cdecl;

    Function XGetWindowProperty( Display: PDisplay; W: Window; _Property: Atom; _Long_Offset, Long_Length: LongInt;
                                 Delete: Bool; Req_Type: Atom; Var Actual_Type_Return: Atom;
                                 Var Axtual_Format_Return: LongInt; Var NItems_Return, Bytes_After_Return: ULong;
                                 Var Prop_Return: PChar ): LongInt; cdecl;

    Function XGetWindowAttributes( Display: PDisplay; W: Window;
                                   Var Window_Attributes_Return: XWindowAttributes ): Status; cdecl;


    Function XGrabButton( Display: PDisplay; Button, Modifiers :DWord; Grab_Window: Window;
                          Owner_Events: Bool; Event_Mask: DWord; Pointer_Mode, KeyBoard_Mode: LongInt;
                          Confine_To: Window; _Cursor: Cursor ): LongInt; cdecl;

    Function XGrabKey( Display: PDisplay; KeyCode: LongInt; Modifiers: DWord; Grab_Window: Window;
                       Owner_Events: Bool; Pointer_Mode, KeyBoard_Mode: LongInt ): LongInt; cdecl;

    Function XGrabKeyboard( Display: PDisplay; Grab_Window: Window; Owner_Events: Bool;
                            Pointer_Mode, KeyBoard_Mode: LongInt; _Time: Time ): LongInt; cdecl;

    Function XGrabPointer( Display: PDisplay; Grab_Window: Window; Owner_Events: Bool;
                           Event_Mask: DWord; Pointer_Mode, KeyBoard_Mode: LongInt;
                           Confine_To: Window; _Cursor: Cursor; _Time: Time ): LongInt; cdecl;

    Function XGrabServer( Display: PDisplay ): LongInt; cdecl;

    Function XHeightMMOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XHeightOfScreen( Screen: PScreen ): LongInt; cdecl;

    Type
     {$IfDef VirtualPascal}
     {&Cdecl+}
      Third_Function_Type = Function( Display: PDisplay; Event: PXEvent; Arg: XPointer ): Bool;
     {&Cdecl-}
     {$Else}
      Third_Function_Type = Function( Display: PDisplay; Event: PXEvent; Arg: XPointer ): Bool; cdecl;
     {$EndIf} {VP}

    Function XIfEvent( Display: PDisplay; Var Event_Return: XEvent;
                       Predicate: Third_Function_Type; Arg: XPointer ): LongInt; cdecl;

    Function XImageByteOrder( Display: PDisplay ): LongInt; cdecl;

    Function XInstallColormap( Display: PDisplay; Color_Map: Colormap ): LongInt; cdecl;

    Function XKeysymToKeycode( Display: PDisplay; Key_Sym: KeySym ): KeyCode; cdecl;

    Function XKillClient( Display: PDisplay; Resource: XID ): LongInt; cdecl;

    Function XLookupColor( Display: PDisplay; Color_Map: ColorMap; Color_Name: PChar;
                           Var Exact_Def_Return, Screen_Def_Return: XColor ): Status; cdecl;

    Function XLowerWindow( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XMapRaised( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XMapSubwindows( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XMapWindow( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XMaskEvent( Display: PDisplay; Event_MAsk: LongInt; Var Event_Return: XEvent ): LongInt; cdecl;

    Function XMaxCmapsOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XMinCmapsOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XMoveResizeWindow( Display: PDisplay; W: Window; X, Y: LongInt; Width, Height: DWord ): LongInt; cdecl;

    Function XMoveWindow( Display: PDisplay; W: Window; X, Y: LongInt ): LongInt; cdecl;

    Function XNextEvent( Display: PDisplay; Var Event_Return: XEvent ): LongInt; cdecl;

    Function XNoOp( Display: PDisplay ): LongInt; cdecl;

    Function XParseColor( Display: PDisplay; Color_Map: Colormap; Spec: PChar; Var Exact_Def_Return: XColor ): Status; cdecl;

    Function XParseGeometry( ParseString: PChar; Var X_Return, Y_Return: LongInt;
                             Var Width_Return, Height_Return: DWord ): LongInt; cdecl;

    Function XPeekEvent( Display: PDisplay; Var Event_Return: XEvent ): LongInt; cdecl;

    Type
     {$IfDef VirtualPascal}
     {&Cdecl+}
      Fourth_Function_Type = Function(  Display: PDisplay; Var Event: XEvent; Arg: XPointer ): Bool;
     {&Cdecl-}
     {$Else}
      Fourth_Function_Type = Function(  Display: PDisplay; Var Event: XEvent; Arg: XPointer ): Bool; cdecl;
     {$EndIf} {VP}

    Function XPeekIfEvent( Display: PDisplay; Var Event_Return: XEvent;
                           Predicate: Fourth_Function_Type; Arg: XPointer ): LongInt; cdecl;

    Function XPending( Display: PDisplay ): LongInt; cdecl;

    Function XPlanesOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XProtocolRevision( Display: PDisplay ): LongInt; cdecl;

    Function XProtocolVersion( Display: PDisplay ): LongInt; cdecl;

    Function XPutBackEvent( Display: PDisplay; Event: PXEvent ): LongInt; cdecl;

    Function XPutImage( Display: PDisplay; D: Drawable; _GC: GC; Image: PXImage;
                        Src_X, Src_Y, Dest_X, Dest_Y: LongInt; Width, Height: DWord ): LongInt; cdecl;

    Function XQLength( Display: PDisplay ): LongInt; cdecl;

    Function XQueryBestCursor( Display: PDisplay; D: Drawable; Width, Height: DWord;
                               Var Width_Return, Height_Return: DWord ): Status; cdecl;

    Function XQueryBestSize( Display: PDisplay; _Class: LongInt; Which_Screen: Drawable;
                             Width, Height: DWord; Var Width_Return, Height_Return: DWord ): Status; cdecl;

    Function XQueryBestStipple( Display: PDisplay; Which_Screen: Drawable; Width, Height: DWord;
                                Var Width_Return, Height_Return: DWord ): Status; cdecl;

    Function XQueryBestTile( Display: PDisplay; Which_Screen: Drawable; Width, Height: DWord;
                             Var Width_Return, Height_Return: DWord ): Status; cdecl;

    Function XQueryColor( Display: PDisplay; Color_Map: Colormap; Var Def_In_Out: XColor ): LongInt; cdecl;

    Function XQueryColors( Display: PDisplay; Color_Map: Colormap;
                           Var Def_In_Out: XColor; NColors: LongInt ): LongInt; cdecl;

    Function XQueryExtension( Display: PDisplay; _Name: PChar; Var Major_Obcode_Return,
                              First_Event_Return, First_Error_Return: LongInt ): Bool; cdecl;

    Function XQueryKeymap( Display: PDisplay; Var Keys_Return ): LongInt; cdecl;

    Function XQueryPointer( Display: PDisplay; W: Window; Var Root_Return, Child_Return: Window;
                            Var Root_X_Return, Root_Y_Return, Win_X_Return, Win_Y_Return: LongInt;
                            Var Mask_Return: DWord ): Bool; cdecl;

    Function XQueryTextExtents( Display: PDisplay; Font_ID: XID; _String: PChar; NChars: LongInt;
                                Var Direction_Return, Font_Ascent_Return, Font_Descent_Return: LongInt;
                                Var OverAll_Return: XCharStruct ): LongInt; cdecl;

    Function XQueryTextExtents16( Display: PDisplay; Font_ID: XID; Var _String; NChars: LongInt;
                                  Var Direction_Return, Font_Ascent_Return, Font_Descent_Return: LongInt;
                                  Var OverAll_Return: XCharStruct ): LongInt; cdecl;

    Function XQueryTree( Display: PDisplay; W: Window; Var Root_Return, Parent_Return: Window;
                         Var Children_Return: PWindow; Var NChildren_Return: DWord ): Status; cdecl;

    Function XRaiseWindow( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XReadBitmapFile( Display: PDisplay; D: Drawable; FileName: PChar; Var Width_Return, Height_Return: DWord;
                              Var Bitmap_Return: PixMap; Var X_Hot_Return, Y_Hot_Return: LongInt ): LongInt; cdecl;

    Function XReadBitmapFileData( FileName: PChar; Var Width_Return, Height_Return: DWord; Var Data_Return;
                                  Var X_Hot_Return, Y_Hot_Return: LongInt ): LongInt; cdecl;

    Function XRebindKeysym( Display: PDisplay; Key_Sym: KeySym; Var List: KeySym; Mod_Count: LongInt;
                            _String: PChar; Bytes_String: LongInt ): LongInt; cdecl;

    Function XRecolorCursor( Display: PDisplay; _Cursor: Cursor;
                             Foreground_Color, Background_Color: PXColor ): LongInt; cdecl;

    Function XRefreshKeyboardMapping( Event_Map: PXMappingEvent ): LongInt; cdecl;

    Function XRemoveFromSaveSet( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XRemoveHost( Display: PDisplay; Host: PXHostAddress ): LongInt; cdecl;

    Function XRemoveHosts( Display: PDisplay; Hosts: PXHostAddress; Num_Hosts: LongInt ): LongInt; cdecl;

    Function XReparentWindow( Display: PDisplay; W, Parent: Window; X, Y: LongInt ): LongInt; cdecl;

    Function XResetScreenSaver( Display: PDisplay ): LongInt; cdecl;

    Function XResizeWindow( Display: PDisplay; W: Window; Width, Height: DWord ): LongInt; cdecl;

    Function XRestackWindows( Display: PDisplay; Windows: PWindow; NWindows: LongInt ): LongInt; cdecl;

    Function XRotateBuffers( Display: PDisplay; Rotate: LongInt ): LongInt; cdecl;

    Function XRotateWindowProperties( Display: PDisplay; W: Window; Properties: PAtom;
                                      Num_Prop, NPositions: LongInt ): LongInt; cdecl;

    Function XScreenCount( Display: PDisplay ): LongInt; cdecl;

    Function XSelectInput( Display: PDisplay; W: Window; Event_Mask: LongInt ): LongInt; cdecl;

    Function XSendEvent( Display: PDisplay; W: Window; Propagate: Bool;
                         Event_Mask: LongInt; Event_Send: PXEvent ): Status; cdecl;

    Function XSetAccessControl( Display: PDisplay; Mode: LongInt ): LongInt; cdecl;

    Function XSetArcMode( Display: PDisplay; _GC: GC; Arc_Mode: LongInt ): LongInt; cdecl;

    Function XSetBackground( Display: PDisplay; _GC: GC; Background: ULong ): LongInt; cdecl;

    Function XSetClipMask( Display: PDisplay; _GC: GC; Pix_Map: Pixmap ): LongInt; cdecl;

    Function XSetClipOrigin( Display: PDisplay; _GC: GC; Clip_X_Origin, Clip_Y_Origin: LongInt ): LongInt; cdecl;

    Function XSetClipRectangles( Display: PDisplay; _GC: GC; Clip_X_Origin, Clip_Y_Origin: LongInt;
                                 Rectangles: PXRectangle; N, Ordering: LongInt ): LongInt; cdecl;

    Function XSetCloseDownMode( Display: PDisplay; Close_Mode: LongInt ): LongInt; cdecl;

    Function XSetCommand( Display: PDisplay; W: Window; Var ArgV: PChar; ArgC: LongInt ): LongInt; cdecl;

    Function XSetDashes( Display: PDisplay; _GC: GC; Dash_Offset: LongInt; Dash_List: PChar; N: LongInt ): LongInt; cdecl;

    Function XSetFillRule( Display: PDisplay; _GC: GC; Fill_Rule: LongInt ): LongInt; cdecl;

    Function XSetFillStyle( Display: PDisplay; _GC: GC; Fill_Style: LongInt ): LongInt; cdecl;

    Function XSetFont( Display: PDisplay; _GC: GC; _Font: Font ): LongInt; cdecl;

    Function XSetFontPath( Display: PDisplay; Var Directories: PChar; NDirs: LongInt ): LongInt; cdecl;

    Function XSetForeground( Display: PDisplay; _GC: GC; Foreground: ULong ): LongInt; cdecl;

    Function XSetFunction( Display: PDisplay; _GC: GC; _Function: LongInt ): LongInt; cdecl;

    Function XSetGraphicsExposures( Display: PDisplay; _GC: GC; Graphics_Exposures: Bool ): LongInt; cdecl;

    Function XSetIconName( Display: PDisplay; W: Window; Icon_Name: PChar ): LongInt; cdecl;

    Function XSetInputFocus( Display: PDisplay; Focus: Window; Revert_To: LongInt; _Time: Time ): LongInt; cdecl;

    Function XSetLineAttributes( Display: PDisplay; _GC: GC; Line_Width: DWord;
                                 Line_Style, Cap_Style, Join_Style: LongInt ): LongInt; cdecl;

    Function XSetModifierMapping( Display: PDisplay; ModMap: PXModifierKeymap ): LongInt; cdecl;

    Function XSetPlaneMask( Display: PDisplay; _GC: GC; Plane_Mask: ULong ): LongInt; cdecl;

    Function XSetPointerMapping( Display: PDisplay; Var Map; NMap: LongInt ): LongInt; cdecl;

    Function XSetScreenSaver( Display: PDisplay; TimeOut, Interval,
                              Prefer_Blanking, Allow_Exposures: LongInt ): LongInt; cdecl;

    Function XSetSelectionOwner( Display: PDisplay; Selection: Atom; Owner: Window; _Time: Time ): LongInt; cdecl;

    Function XSetState( Display: PDisplay; _GC: GC; Foreground, Background: ULong;
                        _Function: LongInt; Plane_Mask: ULong ): LongInt; cdecl;

    Function XSetStipple( Display: PDisplay; _GC: GC; Stipple: Pixmap ): LongInt; cdecl;

    Function XSetSubwindowMode( Display: PDisplay; _GC: GC; Subwindow_Mode: LongInt ): LongInt; cdecl;

    Function XSetTSOrigin( Display: PDisplay; _GC: GC; Ts_X_Origin, Ts_Y_Origin: LongInt ): LongInt; cdecl;

    Function XSetTile( Display: PDisplay; _GC: GC; Tile: Pixmap ): LongInt; cdecl;

    Function XSetWindowBackground( Display: PDisplay; W: Window; Background_Pixel: ULong ): LongInt; cdecl;

    Function XSetWindowBackgroundPixmap( Display: PDisplay; W: Window; Background_Pixmap: Pixmap ): LongInt; cdecl;

    Function XSetWindowBorder( Display: PDisplay; W: Window; Border_Pixel: ULong ): LongInt; cdecl;

    Function XSetWindowBorderPixmap( Display: PDisplay; W: Window; Border_PixMap: Pixmap ): LongInt; cdecl;

    Function XSetWindowBorderWidth( Display: PDisplay; W: Window; Width: DWord ): LongInt; cdecl;

    Function XSetWindowColormap( Display: PDisplay; W: Window; Color_Map: Colormap ): LongInt; cdecl;

    Function XStoreBuffer( Display: PDisplay; Bytes: PChar; NBytes, Buffer: LongInt ): LongInt; cdecl;

    Function XStoreBytes( Display: PDisplay; Bytes: PChar; NBytes: LongInt ): LongInt; cdecl;

    Function XStoreColor( Display: PDisplay; Color_Map: Colormap; Color: PXColor ): LongInt; cdecl;

    Function XStoreColors( Display: PDisplay; Color_Map: Colormap; Color: PXColor; NColors: LongInt ): LongInt; cdecl;

    Function XStoreName( Display: PDisplay; W: Window; Window_Name: PChar ): LongInt; cdecl;

    Function XStoreNamedColor( Display: PDisplay; Color_Map: ColorMap; Color: PChar;
                               Pixel: ULong; Flags: LongInt ): LongInt; cdecl;

    Function XSync( Display: PDisplay; Discard: Bool ): LongInt; cdecl;

    Function XTextExtents( Font_Struct: PXFontStruct; _String: PChar; NChars: LongInt; Var Direction_Return,
                           Font_Ascent_Return, Font_Descent_Return: LongInt; Overall_Return: PXCharStruct ): LongInt; cdecl;

    Function XTextExtents16( Font_Struct: PXFontStruct; Var _String; NChars: LongInt;
                             Var Direction_Return, Font_Ascent_Return, Font_Descent_Return: LongInt;
                             Overall_Return: PXCharStruct ): LongInt; cdecl;

    Function XTextWidth( Font_Struct: PXFontStruct; _String: PChar; Count: LongInt ): LongInt; cdecl;

    Function XTextWidth16( Font_Struct: PXFontStruct; Var _String; Count: LongInt ): LongInt; cdecl;

    Function XTranslateCoordinates( Display: PDisplay; Src_W, Dest_W: Window; Src_X, Src_Y: LongInt;
                                    Var Dest_X_Return, Dest_Y_Return: LongInt; Child_Return: PWindow ): Bool; cdecl;

    Function XUndefineCursor( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XUngrabButton( Display: PDisplay; Button, Modifiers: DWord; Grab_Window: Window ): LongInt; cdecl;

    Function XUngrabKey( Display: PDisplay; KeyCode: LongInt; Modifiers: DWord; Grab_Window: Window ): LongInt; cdecl;

    Function XUngrabKeyboard( Display: PDisplay; _Time: Time ): LongInt; cdecl;

    Function XUngrabPointer( Display: PDisplay; _Time: Time ): LongInt; cdecl;

    Function XUngrabServer( Display: PDisplay ): LongInt; cdecl;

    Function XUninstallColormap( Display: PDisplay; Color_Map: Colormap ): LongInt; cdecl;

    Function XUnloadFont( Display: PDisplay; _Font: Font ): LongInt; cdecl;

    Function XUnmapSubwindows( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XUnmapWindow( Display: PDisplay; W: Window ): LongInt; cdecl;

    Function XVendorRelease( Display: PDisplay ): LongInt; cdecl;

    Function XWarpPointer( Display: PDisplay; Src_W, Dest_W: Window; Src_X, Src_Y: LongInt;
                           Src_Width, Src_Height: DWord; Dest_X, Dest_Y: LongInt ): LongInt; cdecl;

    Function XWidthMMOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XWidthOfScreen( Screen: PScreen ): LongInt; cdecl;

    Function XWindowEvent( Display: PDisplay; W: Window; Event_Mask: LongInt; Event_Return: PXEvent ): LongInt; cdecl;

    Function XWriteBitmapFile( Display: PDisplay; FileName: PChar; Bitmap: Pixmap;
                               Width, Height: DWord; X_Hot, Y_Hot: LongInt ): LongInt; cdecl;

    Function XSupportsLocale: Bool; cdecl;

    Function XSetLocaleModifiers( Modifier_List: PChar ): PChar; cdecl;

    Function XOpenOM( Display: PDisplay; Var RBG: _XRmHashBucketRec; Res_Name, Res_Class: PChar ): XOM; cdecl;

    Function XCloseOM( OM: XOM ): Status; cdecl;

    Function XSetOMValues( OM: XOM{; dotdotdot: array of const} ): PChar; cdecl;

    Function XGetOMValues( OM: XOM{; dotdotdot: array of const} ): PChar; cdecl;

    Function XDisplayOfOM( OM: XOM ): PDisplay; cdecl;

    Function XLocaleOfOM( OM: XOM ): PChar; cdecl;

    Function XCreateOC( OM: XOM{; dotdotdot: array of const} ): XOC; cdecl;

    Procedure XDestroyOC( OC: XOC ); cdecl;

    Function XOMOfOC( OC: XOC ): XOM; cdecl;

    Function XSetOCValues( OC: XOC{; dotdotdot: array of const} ): PChar; cdecl;

    Function XGetOCValues( OC: XOC{; dotdotdot: array of const} ): PChar; cdecl;

    Function XCreateFontSet( Display: PDisplay; Base_Font_Name_List: PChar; Var Missing_CharSet_List: PPChar;
                             Var Missing_CharSet_Count: LongInt; Var Def_String: PChar ): XFontSet; cdecl;

    Procedure XFreeFontSet( Display: PDisplay; Font_Set: XFontSet ); cdecl;

    Function XFontsOfFontSet( Font_Set: XFontSet; Var Font_Struct_List: PPXFontStruct;
                              Var Font_Name_List: PPChar ): LongInt; cdecl;

    Function XBaseFontNameListOfFontSet( Font_Set: XFontSet ): PChar; cdecl;

    Function XLocaleOfFontSet( Font_Set: XFontSet ): PChar; cdecl;

    Function XContextDependentDrawing( Font_Set: XFontSet ): Bool; cdecl;

    Function XDirectionalDependentDrawing( Font_Set: XFontSet ): Bool; cdecl;

    Function XContextualDrawing( Font_Set: XFontSet ): Bool; cdecl;

    Function XExtentsOfFontSet( Font_Set: XFontSet ): PXFontSetExtents; cdecl;

    Function XmbTextEscapement( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt ): LongInt; cdecl;

    Function XwcTextEscapement( Font_Set: XFontSet; Text: PWChar; Num_WChars: LongInt ): LongInt; cdecl;

    Function Xutf8TextEscapement( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt ): LongInt; cdecl;

    Function XmbTextExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                             Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): LongInt; cdecl;

    Function XwcTextExtents( Font_Set: XFontSet; Text: PWChar; Num_WChars: LongInt;
                             Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): LongInt; cdecl;

    Function Xutf8TextExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                               Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): LongInt; cdecl;

    Function XmbTextPerCharExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                                    Var Ink_Extents_Buffer, Logical_Extents_Buffer: XRectangle;
                                    Buffer_Size: LongInt; Var Num_Chars: LongInt; Var Overall_Ink_Return,
                                    Overall_Logical_Return: XRectangle ): Status; cdecl;

    Function XwcTextPerCharExtents( Font_Set: XFontSet; Text: PWChar; Num_WChars: LongInt;
                                    Var Ink_Extents_Buffer, Logical_Extents_Buffer: XRectangle;
                                    Buffer_Size: LongInt; Var Num_Chars: LongInt; Var Overall_Ink_Return,
                                    Overall_Logical_Return: XRectangle ): Status; cdecl;

    Function Xutf8TextPerCharExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                                      Var Ink_Extents_Buffer, Logical_Extents_Buffer: XRectangle;
                                      Buffer_Size: LongInt; Var Num_Chars: LongInt;
                                      Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): Status; cdecl;

    Procedure XmbDrawText( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                           Text_Items: PXmbTextItem; NItems: LongInt ); cdecl;

    Procedure XwcDrawText( Display: PDisplay;  D: Drawable; _GC: GC; X, Y: LongInt;
                           Text_Items: PXwcTextItem; NItmes: LongInt ); cdecl;

    Procedure Xutf8DrawText( Display: PDisplay; _D: Drawable; _GC: GC; X, Y: LongInt;
                             Text_Items: PXmbTextItem; NItmes: LongInt ); cdecl;

    Procedure XmbDrawString( Display: PDisplay; D: Drawable; Font_Set: XFontSet; _GC: GC;
                             X, Y: LongINt; Text: PChar; Bytes_Text: LongInt ); cdecl;

    Procedure XwcDrawString( Display: PDisplay; D: Drawable; Font_Set: XFontSet; _GC: GC;
                             X, Y: LongInt; Text: PWChar; Num_WChars: LongInt ); cdecl;

    Procedure Xutf8DrawString( Display: PDisplay; D: Drawable; Font_Set: XFontSet; _GC: GC;
                               X, Y: LongInt; Text: PChar; Bytes_Text: LongINt ); cdecl;

    Procedure XmbDrawImageString( Display: PDisplay; D: Drawable; Font_Set: XFontSet; _GC: GC;
                                  X, Y: LongInt; Text: PChar; Bytes_Text: LongInt ); cdecl;

    Procedure XwcDrawImageString( Display: PDisplay; D: Drawable; Font_Set: XFontSet; _GC: GC;
                                  X, Y: LongInt; Text: PWChar; Num_WChars: LongInt ); cdecl;

    Procedure Xutf8DrawImageString( Display: PDisplay; D: Drawable; Font_Set: XFontSet; _GC: GC;
                                    X, Y: LongInt; Text: PChar; Bytes_Text: LongInt ); cdecl;

    Function XOpenIM( Dpy: PDisplay; Rdb: P_XrmHashBucketRec; Res_Name, Res_Class: PChar ): XIM; cdecl;

    Function XCloseIM( IM: XIM ): Status; cdecl;

    Function XGetIMValues( IM: XIM{; dotdotdot: array of const} ): PChar; cdecl;

    Function XSetIMValues( IM: XIM{; dotdotdot: array of const} ): PChar; cdecl;

    Function XDisplayOfIM( IM: XIM ): PDisplay; cdecl;

    Function XLocaleOfIM( IM: XIM ): PChar; cdecl;

    Function XCreateIC( IM: XIM{; dotdotdot: array of const} ): XIC; cdecl;

    Procedure XDestroyIC( IM: XIC ); cdecl;

    Procedure XSetICFocus( IC: XIC ); cdecl;

    Procedure XUnsetICFocus( IC: XIC ); cdecl;

    Function XwcResetIC( IC: XIC ): Pwchar_t; cdecl;

    Function XmbResetIC( IC: XIC ): PChar; cdecl;

    Function Xutf8ResetIC( IC: XIC ): PChar; cdecl;

    Function XSetICValues( IC: XIC{; dotdotdot: array of const} ): PChar; cdecl;

    Function XGetICValues( IC: XIC{; dotdotdot: array of const} ): PChar; cdecl;

    Function XIMOfIC( IC: XIC ): XIM; cdecl;

    Function XFilterEvent( Event: PXEvent; _Window: Window ): Bool; cdecl;

    Function XmbLookupString( IC: XIC; Event: PXKeyPressedEvent; Buffer_Return: PChar; Bytes_Buffer: LongInt;
                              Var KeySym_Return: KeySym; Var Status_Return: Status ): LongInt; cdecl;

    Function XwcLookupString( IC: XIC; Event: PXKeyPressedEvent; Buffer_Return: Pwchar_t; WChars_Buffer: LongInt;
                              Var KeySym_Return: KeySym; Var Status_Return: Status ): LongInt; cdecl;

    Function Xutf8LookupString( IC: XIC; Event: PXKeyPressedEvent; Buffer_Return: PChar; Bytes_Return: LongInt;
                                Var KeySym_Return: KeySym; Var Status_Return: Status ): LongInt; cdecl;

    Function XVaCreateNestedList( Unused: LongInt{; dotdotdot: array of const} ): XVaNestedList; cdecl;

    (* internal connections for IMs *)

    Function XRegisterIMInstantiateCallback( Dpy: PDisplay; Rbd: P_XrmHashBucketRec; Res_Name, Res_Class: PChar;
                                             CallBack: XIDProc; Client_Data: XPointer ): Bool; cdecl;

    Function XUnregisterIMInstantiateCallback( Dpy: PDisplay; rbd: P_XrmHashBucketRec; Res_Name, Res_Class: PChar;
                                               CallBack: XIDProc; Client_Data: XPointer ): Bool; cdecl;

    Type
     {$IfDef VirtualPascal}
     {&Cdecl+}
      XConnectionWatchProc = Procedure( Dpy: PDisplay; Client_Data: XPointer; FD: LongInt;
                                        Opening: Bool; Watch_Data: PXPointer );
     {&Cdecl-}
     {$Else}
      XConnectionWatchProc = Procedure( Dpy: PDisplay; Client_Data: XPointer; FD: LongInt;
                                        Opening: Bool; { open or close flag }
                                        Watch_Data: PXPointer { open sets, close uses }
                                        ); cdecl;
     {$EndIf} {VP}

    Function XInternalConnectionNumbers( Dpy: PDisplay; Var Fd_Return: PLongInt; Var Count_Return: LongInt ): Status; cdecl;

    Procedure XProcessInternalConnection( Dpy: PDisplay; FD: LongInt ); cdecl;

    Function XAddConnectionWatch( Dpy: PDisplay; CallBack: XConnectionWatchProc; Client_Data: XPointer ): Status; cdecl;

    Procedure XRemoveConnectionWatch( Dpy: PDisplay; CallBack: XConnectionWatchProc; Client_Data: XPointer ); cdecl;

    Procedure XSetAuthorization( _Name: PChar; NameLen: LongInt; Data: PChar; DataLen: LongInt ); cdecl;

    Function _Xmbtowc( WStr: Pwchar_t; Str: PChar; Len: LongInt ): LongInt; cdecl;

    Function _Xwctomb( Str: PChar; WC: wchar_t ): LongInt; cdecl;

    Function XGetEventData( Dpy: PDisplay; Cookie: PXGenericEventCookie ): Bool; cdecl;

    Procedure XFreeEventData( Dpy: PDisplay; Cookie: PXGenericEventCookie ); cdecl;

(**************************************

  Macros moved to here.

**************************************)

    Function ConnectionNumber( dpy: PDisplay ): LongInt;

    Function RootWindow( dpy: PDisplay; scr: LongInt ): Window;

    Function DefaultScreen( dpy: PDisplay ): LongInt;

    Function DefaultRootWindow( dpy: PDisplay ): Window;

    Function DefaultVisual( dpy: PDisplay; scr: LongInt ): PVisual;

    Function DefaultGC( dpy: PDisplay; scr: LongInt ): GC;

    Function BlackPixel( dpy: PDisplay; scr: LongInt ): DWord;

    Function WhitePixel( dpy: PDisplay; scr: LongInt ): DWord;

    Function AllPlanes: ULong;

    Function QLength( dpy: PDisplay ): LongInt;

    Function DisplayWidth( dpy: PDisplay; scr: LongInt ): LongInt;

    Function DisplayHeight( dpy: PDisplay; scr: LongInt ): LongInt;

    Function DisplayWidthMM( dpy: PDisplay; scr: LongInt ): LongInt;

    Function DisplayHeightMM( dpy: PDisplay; scr: LongInt ): LongInt;

    Function DisplayPlanes( dpy: PDisplay; scr: LongInt ): LongInt;

    Function DisplayCells( dpy: PDisplay; scr: LongInt): LongInt;

    Function ScreenCount( dpy: PDisplay ): LongInt;

    Function ServerVendor( dpy: PDisplay ): PChar;

    Function ProtocolVersion( dpy: PDisplay ): LongInt;

    Function ProtocolRevision( dpy: PDisplay ): LongInt;

    Function VendorRelease( dpy: PDisplay ): LongInt;

    Function DisplayString( dpy: PDisplay ): PChar;

    Function DefaultDepth( dpy: PDisplay; scr: LongInt ): LongInt;

    Function DefaultColormap( dpy: PDisplay; scr: LongInt ): LongInt;

    Function BitmapUnit( dpy: PDisplay ): LongInt;

    Function BitmapBitOrder( dpy: PDisplay ): LongInt;

    Function BitmapPad( dpy: PDisplay ): LongInt;

    Function ImageByteOrder( dpy: PDisplay ): LongInt;

    Function NextRequest( dpy: PDisplay ): DWord;

    Function LastKnownRequestProcessed( dpy: PDisplay ): LongInt;

    Function ScreenOfDisplay( dpy: PDisplay; scr: LongInt ): PScreen;

    Function DefaultScreenOfDisplay( dpy: PDisplay ): PScreen;

    Function DisplayOfScreen( s: PScreen ): PDisplay;

    Function RootWindowOfScreen( s: PScreen ): Window;

    Function BlackPixelOfScreen( s: PScreen ): DWord;

    Function WhitePixelOfScreen( s: PScreen ): DWord;

    Function DefaultColormapOfScreen( s: PScreen ): ColorMap;

    Function DefaultDepthOfScreen( s: PScreen ): LongInt;

    Function DefaultGCOfScreen( s: PScreen ): GC;

    Function DefaultVisualOfScreen( s: PScreen ): PVisual;

    Function WidthOfScreen( s: PScreen ): LongInt;

    Function HeightOfScreen( s: PScreen ): LongInt;

    Function WidthMMOfScreen( s: PScreen ): LongInt;

    Function HeightMMOfScreen( s: PScreen ): LongInt;

    Function PlanesOfScreen( s: PScreen ): LongInt;

    Function CellsOfScreen( s: PScreen ): LongInt;

    Function MinCmapsOfScreen( s: PScreen ): LongInt;

    Function MaxCmapsOfScreen( s: PScreen ): LongInt;

    Function DoesSaveUnders( s: PScreen ): Bool;

    Function DoesBackingStore( s: PScreen ): LongInt;

    Function EventMaskOfScreen( s: PScreen ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional debuging code }
    {$UnDef Debug}
    {$Define Debug}

    Const
      Invalid_Size = 27;
      LibX = 'X11';

{----------------------------------------------------------------------------}

(***************************************

 Defined Macros

***************************************)

    Function ConnectionNumber( dpy: PDisplay ): LongInt;
      Begin
       { ConnectionNumber :=  _XPrivDisplay( dpy )^.fd; }
        ConnectionNumber := XConnectionNumber( Dpy );
      End;

    Function RootWindow( dpy: PDisplay; scr: LongInt ): Window;
      Begin
       { RootWindow := ScreenOfDisplay( dpy, scr )^.root; }
        RootWindow := XRootWindow( Dpy, Scr );
      End;

    Function DefaultScreen( dpy: PDisplay ): LongInt;
      Begin
       { DefaultScreen := _XPrivDisplay( dpy )^.default_screen; }
        DefaultScreen := XDefaultScreen( Dpy );
      End;

    Function DefaultRootWindow( dpy: PDisplay ): Window;
      Begin
       { DefaultRootWindow := ScreenOfDisplay( dpy, DefaultScreen( dpy ) )^.root; }
        DefaultRootWindow := XDefaultRootWindow( Dpy );
      End;

    Function DefaultVisual( dpy: PDisplay; scr: LongInt ): PVisual;
      Begin
       { DefaultVisual := ScreenOfDisplay( dpy, scr )^.root_visual; }
        DefaultVisual := XDefaultVisual( Dpy, Scr );
      End;

    Function DefaultGC( dpy: PDisplay; scr: LongInt ): GC;
      Begin
       { DefaultGC := ScreenOfDisplay( dpy, scr )^.default_gc; }
        DefaultGC := XDefaultGC( Dpy, Scr );
      End;

    Function BlackPixel( dpy: PDisplay; scr: LongInt ): DWord;
      Begin
       { BlackPixel := ScreenOfDisplay( dpy, scr )^.black_pixel; }
        BlackPixel := XBlackPixel( Dpy, Scr );
      End;

    Function WhitePixel( dpy: PDisplay; scr: LongInt ): DWord;
      Begin
       { WhitePixel := ScreenOfDisplay( dpy, scr )^.white_pixel; }
        WhitePixel := XWhitePixel( Dpy, Scr );
      End;

    Function AllPlanes: ULong;
      Begin
        AllPlanes := ULong( not 0 );
      End;

    Function QLength( dpy: PDisplay ): LongInt;
      Begin
       { QLength:= _XPrivDisplay( dpy )^.qlen; }
        QLength := XQLength( Dpy );
      End;

    Function DisplayWidth( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DisplayWidth := ScreenOfDisplay( dpy, scr )^.width; }
        DisplayWidth := XDisplayWidth( Dpy, Scr );
      End;

    Function DisplayHeight( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DisplayHeight := ScreenOfDisplay( dpy, scr )^.height; }
        DisplayHeight := XDisplayHeight( Dpy, Scr );
      End;

    Function DisplayWidthMM( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DisplayWidthMM := ScreenOfDisplay( dpy, scr )^.mwidth; }
        DisplayWidthMM := XDisplayWidthMM( Dpy, Scr );
      End;

    Function DisplayHeightMM( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DisplayHeightMM := ScreenOfDisplay( dpy, scr )^.mheight; }
        DisplayHeightMM := XDisplayHeightMM( Dpy, Scr );
      End;

    Function DisplayPlanes( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DisplayPlanes := ScreenOfDisplay( dpy, scr )^.root_depth; }
        DisplayPlanes := XDisplayPlanes( Dpy, Scr );
      End;

    Function DisplayCells( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DisplayCells := DefaultVisual( dpy, scr )^.map_entries; }
        DisplayCells := XDisplayCells( Dpy, Scr );
      End;

    Function ScreenCount( dpy: PDisplay ): LongInt;
      Begin
       { ScreenCount := _XPrivDisplay( dpy )^.nscreens; }
        ScreenCount := XScreenCount( Dpy );
      End;

    Function ServerVendor( dpy: PDisplay ): PChar;
      Begin
       { ServerVendor := _XPrivDisplay( dpy )^.vendor; }
        ServerVendor := XServerVendor( Dpy );
      End;

    Function ProtocolVersion( dpy: PDisplay ): LongInt;
      Begin
       { ProtocolVersion := _XPrivDisplay( dpy )^.proto_major_version; }
        ProtocolVersion := XProtocolVersion( Dpy );
      End;

    Function ProtocolRevision( dpy: PDisplay ): LongInt;
      Begin
       { ProtocolRevision := _XPrivDisplay( dpy )^.proto_minor_version; }
        ProtocolRevision := XProtocolRevision( Dpy );
      End;

    Function VendorRelease( dpy: PDisplay ): LongInt;
      Begin
       { VendorRelease := _XPrivDisplay( dpy )^.release; }
        VendorRelease := XVendorRelease( Dpy );
      End;

    Function DisplayString( dpy: PDisplay ): PChar;
      Begin
       { DisplayString := _XPrivDisplay( dpy )^.display_name; }
        DisplayString := XDisplayString( Dpy );
      End;

    Function DefaultDepth( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DefaultDepth := ScreenOfDisplay( dpy, scr )^.root_depth; }
        DefaultDepth := XDefaultDepth( Dpy, Scr );
      End;

    Function DefaultColormap( dpy: PDisplay; scr: LongInt ): LongInt;
      Begin
       { DefaultColormap := ScreenOfDisplay( dpy, scr )^.cmap; }
        DefaultColormap := XDefaultColormap( Dpy, Scr );
      End;

    Function BitmapUnit( dpy: PDisplay ): LongInt;
      Begin
       { BitmapUnit := _XPrivDisplay( dpy )^.bitmap_unit; }
        BitmapUnit := XBitmapUnit( Dpy );
      End;

    Function BitmapBitOrder( dpy: PDisplay ): LongInt;
      Begin
       { BitmapBitOrder := _XPrivDisplay( dpy )^.bitmap_bit_order; }
        BitmapBitOrder := XBitmapBitOrder( Dpy );
      End;

    Function BitmapPad( dpy: PDisplay ): LongInt;
      Begin
       { BitmapPad := _XPrivDisplay( dpy )^.bitmap_pad; }
        BitmapPad := XBitmapPad( Dpy );
      End;

    Function ImageByteOrder( dpy: PDisplay ): LongInt;
      Begin
       { ImageByteOrder := _XPrivDisplay( dpy )^.byte_order; }
        ImageByteOrder := XImageByteOrder( Dpy );
      End;

    Function NextRequest( dpy: PDisplay ): DWord;
      Begin
       { NextRequest := _XPrivDisplay( dpy )^.request + 1; }
        NextRequest := XNextRequest( Dpy );
      End;

    Function LastKnownRequestProcessed( dpy: PDisplay ): LongInt;
      Begin
       { LastKnownRequestProcessed := _XPrivDisplay( dpy )^.last_request_read; }
        LastKnownRequestProcessed := XLastKnownRequestProcessed( Dpy );
      End;

    Function ScreenOfDisplay( dpy: PDisplay; scr: LongInt ): PScreen;
      Begin
       { ScreenOfDisplay := @( _XPrivDisplay( dpy )^.screens^[ scr ] ); }
        ScreenOfDisplay := XScreenOfDisplay( Dpy, Scr );
      End;

    Function DefaultScreenOfDisplay( dpy: PDisplay ): PScreen;
      Begin
       { DefaultScreenOfDisplay := ScreenOfDisplay( dpy, DefaultScreen( dpy ) ); }
        DefaultScreenOfDisplay := XDefaultScreenOfDisplay( Dpy );
      End;

    Function DisplayOfScreen( s: PScreen ): PDisplay;
      Begin
       { DisplayOfScreen := S^.Root; }
        DisplayOfScreen := XDisplayOfScreen( S );
      End;

    Function RootWindowOfScreen( s: PScreen ): Window;
      Begin
       { RootWindowOfScreen := s^.root; }
        RootWindowOfScreen := XRootWindowOfScreen( S );
      End;

    Function BlackPixelOfScreen( s: PScreen ): DWord;
      Begin
       { BlackPixelOfScreen := s^.black_pixel; }
        BlackPixelOfScreen := XBlackPixelOfScreen( S );
      End;

    Function WhitePixelOfScreen( s: PScreen ): DWord;
      Begin
       { WhitePixelOfScreen := s^.white_pixel; }
        WhitePixelOfScreen := XWhitePixelOfScreen( S );
      End;

    Function DefaultColormapOfScreen( s: PScreen ): ColorMap;
      Begin
       { DefaultColormapOfScreen := s^.cmap; }
        DefaultColormapOfScreen := XDefaultColormapOfScreen( S );
      End;

    Function DefaultDepthOfScreen( s: PScreen ): LongInt;
      Begin
       { DefaultDepthOfScreen := s^.root_depth; }
        DefaultDepthOfScreen := XDefaultDepthOfScreen( S );
      End;

    Function DefaultGCOfScreen( s: PScreen ): GC;
      Begin
       { DefaultGCOfScreen := s^.default_gc; }
        DefaultGCOfScreen := XDefaultGCOfScreen( S );
      End;

    Function DefaultVisualOfScreen( s: PScreen ): PVisual;
      Begin
       { DefaultVisualOfScreen := s^.root_visual; }
        DefaultVisualOfScreen := XDefaultVisualOfScreen( S );
      End;

    Function WidthOfScreen( s: PScreen ): LongInt;
      Begin
       { WidthOfScreen := s^.width; }
        WidthOfScreen := XWidthOfScreen( S );
      End;

    Function HeightOfScreen( s: PScreen ): LongInt;
      Begin
       { HeightOfScreen := s^.height; }
        HeightOfScreen := XHeightOfScreen( S );
      End;

    Function WidthMMOfScreen( s: PScreen ): LongInt;
      Begin
       { WidthMMOfScreen := s^.mwidth; }
        WidthMMOfScreen := XWidthMMOfScreen( S );
      End;

    Function HeightMMOfScreen( s: PScreen ): LongInt;
      Begin
       { HeightMMOfScreen := s^.mheight; }
        HeightMMOfScreen := XHeightMMOfScreen( S );
      End;

    Function PlanesOfScreen( s: PScreen ): LongInt;
      Begin
       { PlanesOfScreen := s^.root_depth; }
        PlanesOfScreen := XPlanesOfScreen( S );
      End;

    Function CellsOfScreen( s: PScreen ): LongInt;
      Begin
       { CellsOfScreen := DefaultVisualOfScreen( s )^.map_entries; }
        CellsOfScreen := XCellsOfScreen( S );
      End;

    Function MinCmapsOfScreen( s: PScreen ): LongInt;
      Begin
       { MinCmapsOfScreen := s^.min_maps; }
        MinCmapsOfScreen := XMinCmapsOfScreen( S );
      End;

    Function MaxCmapsOfScreen( s: PScreen ): LongInt;
      Begin
       { MaxCmapsOfScreen := s^.max_maps; }
        MaxCmapsOfScreen := XMaxCmapsOfScreen( S );
      End;

    Function DoesSaveUnders( s: PScreen ): Bool;
      Begin
       { DoesSaveUnders := s^.save_unders; }
        DoesSaveUnders := XDoesSaveUnders( S );
      End;

    Function DoesBackingStore( s: PScreen ): LongInt;
      Begin
       { DoesBackingStore := s^.backing_store; }
        DoesBackingStore := XDoesBackingStore( S );
      End;

    Function EventMaskOfScreen( s: PScreen ): LongInt;
      Begin
       { EventMaskOfScreen := s^.root_input_mask; }
        EventMaskOfScreen := XEventMaskOfScreen( S );
      End;

    Function XAllocID( dpy: PDisplay ): XID;
      Begin
        XAllocID := _XPrivDisplay( dpy )^.resource_alloc( @dpy );
      End;

(***************************************

  Imports from library.

***************************************)

    Function _Xmblen( str: PChar; len: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name '_Xmblen';

    Function XLoadQueryFont( Display: PDisplay; Name: PChar ): PXFontStruct;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLoadQueryFont';

    Function XQueryFont( Display: PDisplay; Font_ID: XID ): PXFontStruct;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryFont';

    Function XGetMotionEvents( Display: PDisplay; W: Window; Start, Stop: Time; Var NEvents_Return: LongInt ): PXTimeCoord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetMotionEvents';

    Function XDeleteModifiermapEntry( ModMap: PXModifierKeymap;
                                     {$ifDef NeedWidePrototypes}
                                      KeyCode_Entry: DWord;
                                     {$Else}
                                      KeyCode_Entry: KeyCode;
                                     {$EndIf}
                                      Modifier: LongInt ): PXModifierKeymap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDeleteModifiermapEntry';

    Function XGetModifierMapping( Display: PDisplay ): PXModifierKeymap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetModifierMapping';

    Function XInsertModifiermapEntry( ModMap: PXModifierKeymap;
                                     {$ifDef NeedWidePrototypes}
                                      KeyCode_Entry: DWord;
                                     {$else}
                                      KeyCode_Entry: KeyCode;
                                     {$EndIf}
                                      Modifier: LongInt ): PXModifierKeymap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInsertModifiermapEntry';

    Function XNewModifiermap( Max_Keys_Per_Mod: LongInt ): PXModifierKeymap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XNewModifiermap';

    Function XCreateImage( Display: PDisplay; Visual: PVisual; Depth: DWord; Format, Offset: LongInt;
                           Data: PChar; Width, Height: DWord; Bitmap_Pad, Bytes_Per_Line: LongInt ): PXImage;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateImage';

    Function XInitImage( Image: PXImage ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInitImage';

    Function XGetImage( Display: PDisplay; D: Drawable; X, Y: LongInt;
                        Width, Height, Plane_Mask: ULong; Format: LongInt ): PXImage;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetImage';

    Function XGetSubImage( Display: PDisplay; D: Drawable; X, Y: LongInt; Width, Height: DWord;
                           Plane_Mask: ULong; Format: LongInt; Dest_Image: PXImage; Dest_X, Dest_Y: LongInt ): PXImage;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetSubImage';

    Function XOpenDisplay( Display_Name: PChar ): PDisplay;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XOpenDisplay';

    Procedure XrmInitialize;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XrmInitialize';

    Function XFetchBytes( Display: PDisplay; Var NBytes_Return: LongInt ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFetchBytes';

    Function XFetchBuffer( Display: PDisplay; Var NBytes_Return: LongInt; Buffer: LongInt ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFetchBuffer';

    Function XGetAtomName( Display: PDisplay; Which_Atom: Atom ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetAtomName';

    Function XGetAtomNames( Dpy: PDisplay; Var Atoms: Atom; Count: LongInt; Var Names_Return: PChar ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetAtomNames';

    Function XGetDefault( Display: PDisplay; _Program, Option: PChar ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetDefault';

    Function XDisplayName( _String: PChar ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayName';

    Function XKeysymToString( Key_Sym: KeySym ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XKeysymToString';

    Function XSynchronize( Display: PDisplay; OnOff: Bool ): First_Function_Type;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSynchronize';

    Function XSetAfterFunction( Display: PDisplay; P1: First_Function_Type ): First_Function_Type;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetAfterFunction';

    Function XInternAtom( Display: PDisplay; Atom_Name: PChar; Only_If_Exists: Bool ): Atom;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInternAtom';

    Function XInternAtoms( Dpy: PDisplay; Var Names: PChar; Count: LongInt;
                           OnlyIfExists: Bool; Var Atoms_Return: Atom ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInternAtoms';

    Function XCopyColormapAndFree( Display: PDisplay; Color_Map: Colormap ): Colormap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCopyColormapAndFree';

    Function XCreateColormap( Display: PDisplay; W: Window; Visual: PVisual; Alloc: LongInt ): Colormap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateColormap';

    Function XCreatePixmapCursor( Display: PDisplay;  Source: Pixmap; Mask: Pixmap;
                                  ForeGround_Color, Background_Color: PXColor; X, Y: DWord ): Cursor;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreatePixmapCursor';

    Function XCreateGlyphCursor( Display: PDisplay; Source_Font, Mask_Font: Font; Source_Char, Mask_Char: DWord;
                                 Foreground_Color, Background_Color: PXColor ): Cursor;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateGlyphCursor';

    Function XCreateFontCursor( Display: PDisplay; Shape: DWord ): Cursor;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateFontCursor';

    Function XLoadFont( Display: PDisplay; Name: PChar ): Font;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLoadFont';

    Function XCreateGC( Display: PDisplay; D: Drawable; ValueMask: ULong; Values: PXGCValues): GC;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateGC';

    Function XGContextFromGC( G_C: GC ): GContext;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGContextFromGC';

    Procedure XFlushGC( Display: PDisplay; G_C: GC );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFlushGC';

    Function XCreatePixmap( Display: PDisplay; D: Drawable; Width, Height, Depth: DWord ): Pixmap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreatePixmap';

    Function XCreateBitmapFromData( Display: PDisplay; D: Drawable; Data: PChar; Width, Height: LongInt ): Pixmap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateBitmapFromData';

    Function XCreatePixmapFromBitmapData( Display: PDisplay; D: Drawable; Data: PChar;
                                          Width, Height: DWord; FG, BG: ULong; Depth: DWord ): Pixmap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreatePixmapFromBitmapData';

    Function XCreateSimpleWindow( Display: PDisplay; Parent: Window; X, Y: LongInt;
                                  Width, Height, Border_Width: DWord; Border, Background: ULong ): Window;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateSimpleWindow';

    Function XGetSelectionOwner( Display: PDisplay; Selection: Atom ): Window;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetSelectionOwner';

    Function XCreateWindow( Display: PDisplay; Parent: Window; X, Y: LongInt; Width, Height,
                            Border_Width: DWord; Depth: LongInt; _Class: DWord; Visual: PVisual;
                            ValueMask: ULong; Attributes: PXSetWindowAttributes ): Window;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateWindow';

    Function XListInstalledColormaps( Display: PDisplay; W: Window; Num_Return: PLongInt ): PColormap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListInstalledColormaps';

    Function XListFonts( Display: PDisplay; Pattern: PChar; MaxNames: LongInt; Var Actual_Count_Return: LongInt ): PPChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListFonts';

    Function XListFontsWithInfo( Display: PDisplay; Pattern: PChar; MaxNames: LongInt;
                                 Var Count_Return: LongInt; Var Info_Return: PXFontStruct ): PPChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListFontsWithInfo';

    Function XGetFontPath( Display: PDisplay; Var NPaths_Return: LongInt): PPChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetFontPath';

    Function XListExtensions( Display: PDisplay; Var NExtensions_Return: LongInt ): PPChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListExtensions';

    Function XListProperties( Display: PDisplay; W: Window; Var Num_Prop_Return: LongInt ): PAtom;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListProperties';

    Function XListHosts( Display: PDisplay; Var NHosts_Return: LongInt; Var State_Return: Bool ): PXHostAddress;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListHosts';

    Function XKeycodeToKeysym( Display: PDisplay;
                              {$ifDef NeedWidePrototypes}
                               key_code: DWord;
                              {$else}
                               key_code: KeyCode;
                              {$endif}
                               index: LongInt ): KeySym;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XKeycodeToKeysym';

    Function _XLookupKeysym( Key_Event: PXKeyEvent; Index: LongInt ): KeySym;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name '_XLookupKeysym';

    Function XGetKeyboardMapping( Display: PDisplay;
                                 {$ifDef NeedWidePrototypes}
                                  First_KeyCode: DWord;
                                 {$else}
                                  First_KeyCode: KeyCode;
                                 {$endif}
                                  Keycode_Count: LongInt;
                                  Var keysyms_per_keycode_return: LongInt ): PKeySym;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetKeyboardMapping';

    Function XStringToKeysym( _String: PChar ): KeySym;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStringToKeysym';

    Function XMaxRequestSize( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMaxRequestSize';

    Function XExtendedMaxRequestSize( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XExtendedMaxRequestSize';

    Function XResourceManagerString( Display: PDisplay ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XResourceManagerString';

    Function XScreenResourceString( Screen: PScreen ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XScreenResourceString';

    Function XDisplayMotionBufferSize( Display: PDisplay ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayMotionBufferSize';

    Function XVisualIDFromVisual( Visual: PVisual ): VisualID;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XVisualIDFromVisual';

    Function XInitThreads: Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInitThreads';

    Procedure XLockDisplay( Display: PDisplay );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLockDisplay';

    Procedure XUnlockDisplay( Display: PDisplay );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnlockDisplay';

    Function XInitExtension( Display: PDisplay; Name: PChar ): PXExtCodes;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInitExtension';

    Function XAddExtension( Display: PDisplay ): PXExtCodes;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddExtension';

    Function XFindOnExtensionList( Var Structure: PXExtData; Number: LongInt ): PXExtData;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFindOnExtensionList';

    Function XEHeadOfExtensionList( _object: XEDataObject ): PPXExtData;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XEHeadOfExtensionList';

    Function XRootWindow( Display: PDisplay; Screen_Number: LongInt ): Window;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRootWindow';

    Function XDefaultRootWindow( Display: PDisplay ): Window;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultRootWindow';

    Function XRootWindowOfScreen( Screen: PScreen ): Window;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRootWindowOfScreen';

    Function XDefaultVisual( Display: PDisplay; Screen_Number: LongInt ): PVisual;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultVisual';

    Function XDefaultVisualOfScreen( Screen: PScreen ): PVisual;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultVisualOfScreen';

    Function XDefaultGC( Display: PDisplay; Screen_Number: LongInt ): GC;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultGC';

    Function XDefaultGCOfScreen( Screen: PScreen ): GC;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultGCOfScreen';

    Function XBlackPixel( Display: PDisplay; Screen_Number: LongInt ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBlackPixel';

    Function XWhitePixel( Display: PDisplay; Screen_Number: LongInt ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWhitePixel';

    Function XAllPlanes: ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllPlanes';

    Function XBlackPixelOfScreen( Screen: PScreen ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBlackPixelOfScreen';

    Function XWhitePixelOfScreen( Screen: PScreen ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWhitePixelOfScreen';

    Function XNextRequest( Display: PDisplay ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XNextRequest';

    Function XLastKnownRequestProcessed( Display: PDisplay ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLastKnownRequestProcessed';

    Function XServerVendor( Display: PDisplay ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XServerVendor';

    Function XDisplayString( Display: PDisplay ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayString';

    Function XDefaultColormap( Display: PDisplay; Screen_Number: LongInt ): Colormap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultColormap';

    Function XDefaultColormapOfScreen( Screen: PScreen ): Colormap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultColormapOfScreen';

    Function XDisplayOfScreen( Screen: PScreen ): PDisplay;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayOfScreen';

    Function XScreenOfDisplay( Display: PDisplay; Screen_Number: LongInt ): PScreen;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XScreenOfDisplay';

    Function XDefaultScreenOfDisplay( Display: PDisplay ): PScreen;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultScreenOfDisplay';

    Function XEventMaskOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XEventMaskOfScreen';

    Function XScreenNumberOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XScreenNumberOfScreen';

    Function XSetErrorHandler( Handler: XErrorHandler ): XErrorHandler;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetErrorHandler';

    Function XSetIOErrorHandler( Handler: XIOErrorHandler ): XIOErrorHandler;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetIOErrorHandler';

    Function XListPixmapFormats( Display: PDisplay; Count_Return: PLongInt ): PXPixmapFormatValues;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListPixmapFormats';

    Function XListDepths( Display: PDisplay; Screen_Number: LongInt; Var Count_Return: LongInt ): PLongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XListDepths';

    Function XReconfigureWMWindow( Display: PDisplay; W: Window; Screen_Number: LongInt;
                                   Mask: DWord; Changes: PXWindowChanges ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XReconfigureWMWindow';

    Function XGetWMProtocols( Display: PDisplay; W: Window; Var Protocols_Return: PAtom; Count_Return: PLongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMProtocols';

    Function XSetWMProtocols( Display: PDisplay; W: Window; Protocols: PAtom; Count: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMProtocols';

    Function XIconifyWindow( Display: PDisplay; W: Window; Screen_Number: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XIconifyWindow';

    Function XWithdrawWindow( Display: PDisplay; W: Window; Screen_Number: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWithdrawWindow';

    Function XGetCommand( Display: PDisplay; W: Window; Var ArgV_Return: PPChar; Var ArgC_Return: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetCommand';

    Function XGetWMColormapWindows( Display: PDisplay; W: Window;
                                    Var Windows_Return: PWindow; Var Count_Return: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMColormapWindows';

    Function XSetWMColormapWindows( Display: PDisplay; W: Window; ColorMap_Windows: PWindow; Count: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMColormapWindows';

    Procedure XFreeStringList( list: PPChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeStringList';

    Function XSetTransientForHint( Display: PDisplay; W: Window; Prop_Window: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetTransientForHint';

    Function XActivateScreenSaver( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XActivateScreenSaver';

    Function XAddHost( Display: PDisplay; Host: PXHostAddress ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddHost';

    Function XAddHosts( Display: PDisplay; Hosts: PXHostAddress; Num_Hosts: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddHosts';

    Function XAddToExtensionList( Var Structure: P_XExtData; Ext_Data: PXExtData ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddToExtensionList';

    Function XAddToSaveSet( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddToSaveSet';

    Function XAllocColor( Display: PDisplay; Color_Map: Colormap; Screen_In_Out: PXColor ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocColor';

    Function XAllocColorCells( Display: PDisplay; Color_Map: Colormap; Contig: Bool; Var Plane_Masks_Return: ULong;
                               NPlanes: DWord; Var Pixels_Return: ULong; NPixels: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocColorCells';

    Function XAllocColorPlanes( Display: PDisplay; Color_Map: Colormap; Contig: Bool;
                                Var Pixels_Return: ULong; NColors, NReds, NGreens, Nblues: LongInt;
                                Var RMask_Return, GMask_Resurn, BMask_Return: ULong ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocColorPlanes';

    Function XAllocNamedColor( Display: PDisplay; Color_Map: Colormap; Color_Name: PChar;
                               Var Screen_Def_Return, Exact_Def_Return: XColor ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocNamedColor';

    Function XAllowEvents( Display: PDisplay; Event_Mode: LongInt; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllowEvents';

    Function XAutoRepeatOff( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAutoRepeatOff';

    Function XAutoRepeatOn( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAutoRepeatOn';

    Function XBell( Display: PDisplay; Percent: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBell';

    Function XBitmapBitOrder( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBitmapBitOrder';

    Function XBitmapPad( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBitmapPad';

    Function XBitmapUnit( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBitmapUnit';

    Function XCellsOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCellsOfScreen';

    Function XChangeActivePointerGrab( Display: PDisplay; Event_Mask: DWord; _Cursor: Cursor; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeActivePointerGrab';

    Function XChangeGC( Display: PDisplay; _GC: GC; ValueMask: ULong; Values: PXGCValues ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeGC';

    Function XChangeKeyboardControl( Display: PDisplay; Value_Mask: ULong; Values: PXKeyboardControl ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeKeyboardControl';

    Function XChangeKeyboardMapping( Display: PDisplay; First_KeyCode, KeySyms_Per_KeyCode: LongInt;
                                     KeySyms: PKeySym; Num_Codes: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeKeyboardMapping';

    Function XChangePointerControl( Display: PDisplay; Do_Accel, Do_Threshold: Bool; Accel_Numerator,
                                    Accel_Denominator, Threshold: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangePointerControl';

    Function XChangeProperty( Display: PDisplay; W: Window; _Property, _Type: Atom;
                              Format, Mode: LongInt; Var Data; NElements: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeProperty';

    Function XChangeSaveSet( Display: PDisplay; W: Window; Change_Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeSaveSet';

    Function XChangeWindowAttributes( Display: PDisplay; W: Window; ValueMask: ULong;
                                      Attributes: PXSetWindowAttributes ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XChangeWindowAttributes';

    Function XCheckIfEvent( Display: PDisplay; Event_Return: PXEvent;
                            Predicate: Second_Function_Type; Arg: XPointer ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCheckIfEvent';

    Function XCheckMaskEvent( Display: PDisplay; Event_Mask: LongInt; Event_Return: PXEvent ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCheckMaskEvent';

    Function XCheckTypedEvent( Display: PDisplay; Event_Type: LongInt; Event_Return: PXEvent ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCheckTypedEvent';

    Function XCheckTypedWindowEvent( Display: PDisplay; W: Window; Event_Type: LongInt; Event_Return: PXEvent ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCheckTypedWindowEvent';

    Function XCheckWindowEvent( Display: PDisplay; W: Window; Event_Mask: LongInt; Event_Return: PXEvent ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCheckWindowEvent';

    Function XCirculateSubwindows( Display: PDisplay; W: Window; Direction: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCirculateSubwindows';

    Function XCirculateSubwindowsDown( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCirculateSubwindowsDown';

    Function XCirculateSubwindowsUp( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCirculateSubwindowsUp';

    Function XClearArea( Display: PDisplay; W: Window; X, Y:LongInt; Width, Height: DWord; Exposures: Bool ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XClearArea';

    Function XClearWindow( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XClearWindow';

    Function XCloseDisplay( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCloseDisplay';

    Function XConfigureWindow( Display: PDisplay; W: Window; Value_Mask: DWord; Values: PXWindowChanges ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XConfigureWindow';

    Function XConnectionNumber( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XConnectionNumber';

    Function XConvertSelection( Display: PDisplay; Selection, Target, _Property: Atom;
                                Requestor: Window; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XConvertSelection';

    Function XCopyArea( Display: PDisplay; Src, Dest: Drawable; _GC: GC; Src_X, Src_Y: LongInt;
                        Width, Height: DWord; Dest_X: LongInt; Dest_Y: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCopyArea';

    Function XCopyGC( Display: PDisplay; Src: GC; ValueMask: ULong; Dest: GC ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCopyGC';

    Function XCopyPlane( Display: PDisplay; Src, Dest: Drawable; _GC: GC; Src_X, Src_Y: LongInt;
                         Width, Height: DWord; Dest_X, Dest_Y: LongInt; Plane: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCopyPlane';

    Function XDefaultDepth( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultDepth';

    Function XDefaultDepthOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultDepthOfScreen';

    Function XDefaultScreen( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultScreen';

    Function XDefineCursor( Display: PDisplay; W: Window; _Cursor: Cursor ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefineCursor';

    Function XDeleteProperty( Display: PDisplay; W: Window; _Property: Atom ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDeleteProperty';

    Function XDestroyWindow( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDestroyWindow';

    Function XDestroySubwindows( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDestroySubwindows';

    Function XDoesBackingStore( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDoesBackingStore';

    Function XDoesSaveUnders( Screen: PScreen ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDoesSaveUnders';

    Function XDisableAccessControl( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisableAccessControl';

    Function XDisplayCells( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayCells';

    Function XDisplayHeight( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayHeight';

    Function XDisplayHeightMM( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayHeightMM';

    Function XDisplayKeycodes( Display: PDisplay; Min_KeyCodes_Return, Max_KeyCodes_Return: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayKeycodes';

    Function XDisplayPlanes( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayPlanes';

    Function XDisplayWidth( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayWidth';

    Function XDisplayWidthMM( Display: PDisplay; Screen_Number: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayWidthMM';

    Function XDrawArc( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                       Width, Height: DWord; Angle1, Angle2: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawArc';

    Function XDrawArcs( Display: PDisplay; D: Drawable; _GC: GC; Arcs: PXArc; NArcs: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawArcs';

    Function XDrawImageString( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                               _String: PChar; Length: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawImageString';

    Function XDrawImageString16( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                                 Var _String; Length: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawImageString16';

    Function XDrawLine( Display: PDisplay; D: Drawable; _GC: GC; X1, Y1, X2, Y2: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawLine';

    Function XDrawLines( Display: PDisplay; D: Drawable; _GC: GC; Points: PXPoint; NPoints: LongInt; Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawLines';

    Function XDrawPoint( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawPoint';

    Function XDrawPoints( Display: PDisplay; D: Drawable; _GC: GC; Points:
                          PXPoint; NPoints: LongInt; Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawPoints';

    Function XDrawRectangle( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt; Width, Height: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawRectangle';

    Function XDrawRectangles( Display: PDisplay; D: Drawable; _GC: GC; Rectangles:
                              PXRectangle; NRectangles: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawRectangles';

    Function XDrawSegments( Display: PDisplay; D: Drawable; _GC: GC; Segments: PXSegment; NSegments: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawSegments';

    Function XDrawString( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt; _String: PChar; Length: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawString';

    Function XDrawString16( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt; Var _String; Length: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawString16';

    Function XDrawText( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                        Items: PXTextItem; NItems: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawText';

    Function XDrawText16( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                          Items: PXTextItem16; NItems: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDrawText16';

    Function XEnableAccessControl( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XEnableAccessControl';

    Function XEventsQueued( Display: PDisplay; Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XEventsQueued';

    Function XFetchName( Display: PDisplay; W: Window; Var Window_NAme_Return: PChar ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFetchName';

    Function XFillArc( _Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                       Width, Height: DWord; Angle1, Angle2: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFillArc';

    Function XFillArcs( Display: PDisplay; D: Drawable; _GC: GC; Arcs: PXArc; NArcs: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFillArcs';

    Function XFillPolygon( Display: PDisplay; D: Drawable; _GC: GC; Points:
                           PXPoint; NPoints: LongInt; Shape: LongInt; Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFillPolygon';

    Function XFillRectangle( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt; Width, Height: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFillRectangle';

    Function XFillRectangles( Display: PDisplay; D: Drawable; _GC: GC;
                              Rectangles: PXRectangle; NRectangles: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFillRectangles';

    Function XFlush( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFlush';

    Function XForceScreenSaver( Display: PDisplay; Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XForceScreenSaver';

    Function XFree( Data: pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFree';

    Function XFreeColormap( Display: PDisplay; Color_Map: Colormap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeColormap';

    Function XFreeColors( Display: PDisplay; Color_Map: Colormap; Var Pixels: ULong;
                          NPixels: LongInt; Planes: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeColors';

    Function XFreeCursor( Display: PDisplay; _Cursor: Cursor ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeCursor';

    Function XFreeExtensionList( List: PPChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeExtensionList';

    Function XFreeFont( Display: PDisplay; Font_Struct: PXFontStruct ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeFont';

    Function XFreeFontInfo( Names: PPChar; Free_Info: PXFontStruct; Actual_Count: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeFontInfo';

    Function XFreeFontNames( List: PPChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeFontNames';

    Function XFreeFontPath( List: PPChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeFontPath';

    Function XFreeGC( Display: PDisplay; _GC: GC ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeGC';

    Function XFreeModifiermap( ModMap: PXModifierKeymap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeModifiermap';

    Function XFreePixmap( Display: PDisplay; Pix_Map: Pixmap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreePixmap';

    Function XGeometry( Display: PDisplay; Screen: LongInt; Position, Default_Position: PChar;
                        BWidth, FWidth, FHeight: DWord; XAdder, YAdder: LongInt;
                        Var X_Return, Y_Return, Width_Return, Height_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGeometry';

    Function XGetErrorDatabaseText( Display: PDisplay; _Name, _Message, Default_String,
                                    Buffer_Return: PChar; Length: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetErrorDatabaseText';

    Function XGetErrorText( Display: PDisplay; Code: LongInt; Buffer_Return: PChar; Length: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetErrorText';

    Function XGetFontProperty( Font_Struct: PXFontStruct; _Atom: Atom; Var Value_Return: ULong ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetFontProperty';

    Function XGetGCValues( Display: PDisplay; _GC: GC; ValueMask: ULong; Values_Return: PXGCValues ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetGCValues';

    Function XGetGeometry( Display: PDisplay; D: Drawable; Root_Return: PWindow; Var X_Return, Y_Return: LongInt;
                           Var Width_Return, Height_Return, Border_Width_Return, Depth_Return: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetGeometry';

    Function XGetIconName( Display: PDisplay; W: Window; Var Icon_Name_Return: PChar ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetIconName';

    Function XGetInputFocus( Display: PDisplay; Var Focus_Return: Window; Var Revert_To_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetInputFocus';

    Function XGetKeyboardControl( Display: PDisplay; Values_Return: PXKeyboardState ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetKeyboardControl';

    Function XGetPointerControl( Display: PDisplay; Var Accel_Numerator_Return,
                                 Accel_Denominator_Return, Threshold_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetPointerControl';

    Function XGetPointerMapping( Display: PDisplay; Var Map_Return: Byte; NMap: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetPointerMapping';

    Function XGetScreenSaver( Display: PDisplay; Var TimeOut_Return, Interval_Return,
                              Prefer_Blanking_Return, Allow_Exposures_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetScreenSaver';

    Function XGetTransientForHint( Display: PDisplay; W: Window; Var Prop_Window_Return: Window ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetTransientForHint';

    Function XGetWindowProperty( Display: PDisplay; W: Window; _Property: Atom; _Long_Offset, Long_Length: LongInt;
                                 Delete: Bool; Req_Type: Atom; Var Actual_Type_Return: Atom;
                                 Var Axtual_Format_Return: LongInt; Var NItems_Return, Bytes_After_Return: ULong;
                                 Var Prop_Return: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWindowProperty';

    Function XGetWindowAttributes( Display: PDisplay; W: Window; Var Window_Attributes_Return: XWindowAttributes ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWindowAttributes';

    Function XGrabButton( Display: PDisplay; Button, Modifiers :DWord; Grab_Window: Window;
                          Owner_Events: Bool; Event_Mask: DWord; Pointer_Mode, KeyBoard_Mode: LongInt;
                          Confine_To: Window; _Cursor: Cursor ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGrabButton';

    Function XGrabKey( Display: PDisplay; KeyCode: LongInt; Modifiers: DWord; Grab_Window: Window;
                       Owner_Events: Bool; Pointer_Mode, KeyBoard_Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGrabKey';

    Function XGrabKeyboard( Display: PDisplay; Grab_Window: Window; Owner_Events: Bool;
                            Pointer_Mode, KeyBoard_Mode: LongInt; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGrabKeyboard';

    Function XGrabPointer( Display: PDisplay; Grab_Window: Window; Owner_Events: Bool;
                           Event_Mask: DWord; Pointer_Mode, KeyBoard_Mode: LongInt;
                           Confine_To: Window; _Cursor: Cursor; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGrabPointer';

    Function XGrabServer( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGrabServer';

    Function XHeightMMOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XHeightMMOfScreen';

    Function XHeightOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XHeightOfScreen';

    Function XIfEvent( Display: PDisplay; Var Event_Return: XEvent;
                       Predicate: Third_Function_Type; Arg: XPointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XIfEvent';

    Function XImageByteOrder( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XImageByteOrder';

    Function XInstallColormap( Display: PDisplay; Color_Map: Colormap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInstallColormap';

    Function XKeysymToKeycode( Display: PDisplay; Key_Sym: KeySym ): KeyCode;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XKeysymToKeycode';

    Function XKillClient( Display: PDisplay; Resource: XID ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XKillClient';

    Function XLookupColor( Display: PDisplay; Color_Map: ColorMap; Color_Name: PChar;
                           Var Exact_Def_Return, Screen_Def_Return: XColor ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLookupColor';

    Function XLowerWindow( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLowerWindow';

    Function XMapRaised( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMapRaised';

    Function XMapSubwindows( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMapSubwindows';

    Function XMapWindow( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMapWindow';

    Function XMaskEvent( Display: PDisplay; Event_MAsk: LongInt; Var Event_Return: XEvent ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMaskEvent';

    Function XMaxCmapsOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMaxCmapsOfScreen';

    Function XMinCmapsOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMinCmapsOfScreen';

    Function XMoveResizeWindow( Display: PDisplay; W: Window; X, Y: LongInt; Width, Height: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMoveResizeWindow';

    Function XMoveWindow( Display: PDisplay; W: Window; X, Y: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMoveWindow';

    Function XNextEvent( Display: PDisplay; Var Event_Return: XEvent ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XNextEvent';

    Function XNoOp( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XNoOp';

    Function XParseColor( Display: PDisplay; Color_Map: Colormap; Spec: PChar; Var Exact_Def_Return: XColor ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XParseColor';

    Function XParseGeometry( ParseString: PChar; Var X_Return, Y_Return: LongInt;
                             Var Width_Return, Height_Return: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XParseGeometry';

    Function XPeekEvent( Display: PDisplay; Var Event_Return: XEvent ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPeekEvent';

    Function XPeekIfEvent( Display: PDisplay; Var Event_Return: XEvent;
                           Predicate: Fourth_Function_Type; Arg: XPointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPeekIfEvent';

    Function XPending( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPending';

    Function XPlanesOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPlanesOfScreen';

    Function XProtocolRevision( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XProtocolRevision';

    Function XProtocolVersion( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XProtocolVersion';

    Function XPutBackEvent( Display: PDisplay; Event: PXEvent ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPutBackEvent';

    Function XPutImage( Display: PDisplay; D: Drawable; _GC: GC; Image: PXImage;
                        Src_X, Src_Y, Dest_X, Dest_Y: LongInt; Width, Height: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPutImage';

    Function XQLength( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQLength';

    Function XQueryBestCursor( Display: PDisplay; D: Drawable; Width, Height: DWord;
                               Var Width_Return, Height_Return: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryBestCursor';

    Function XQueryBestSize( Display: PDisplay; _Class: LongInt; Which_Screen: Drawable;
                             Width, Height: DWord; Var Width_Return, Height_Return: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryBestSize';

    Function XQueryBestStipple( Display: PDisplay; Which_Screen: Drawable; Width, Height: DWord;
                                Var Width_Return, Height_Return: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryBestStipple';

    Function XQueryBestTile( Display: PDisplay; Which_Screen: Drawable; Width, Height: DWord;
                             Var Width_Return, Height_Return: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryBestTile';

    Function XQueryColor( Display: PDisplay; Color_Map: Colormap; Var Def_In_Out: XColor ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryColor';

    Function XQueryColors( Display: PDisplay; Color_Map: Colormap; Var Def_In_Out: XColor; NColors: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryColors';

    Function XQueryExtension( Display: PDisplay; _Name: PChar; Var Major_Obcode_Return,
                              First_Event_Return, First_Error_Return: LongInt ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryExtension';

    Function XQueryKeymap( Display: PDisplay; Var Keys_Return ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryKeymap';

    Function XQueryPointer( Display: PDisplay; W: Window; Var Root_Return, Child_Return: Window; Var Root_X_Return,
                            Root_Y_Return, Win_X_Return, Win_Y_Return: LongInt; Var Mask_Return: DWord ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryPointer';

    Function XQueryTextExtents( Display: PDisplay; Font_ID: XID; _String: PChar; NChars: LongInt; Var Direction_Return,
                                Font_Ascent_Return, Font_Descent_Return: LongInt; Var OverAll_Return: XCharStruct ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryTextExtents';

    Function XQueryTextExtents16( Display: PDisplay; Font_ID: XID; Var _String; NChars: LongInt;
                                  Var Direction_Return, Font_Ascent_Return, Font_Descent_Return: LongInt;
                                  Var OverAll_Return: XCharStruct ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryTextExtents16';

    Function XQueryTree( Display: PDisplay; W: Window; Var Root_Return, Parent_Return: Window;
                         Var Children_Return: PWindow; Var NChildren_Return: DWord ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XQueryTree';

    Function XRaiseWindow( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRaiseWindow';

    Function XReadBitmapFile( Display: PDisplay; D: Drawable; FileName: PChar; Var Width_Return, Height_Return: DWord;
                              Var Bitmap_Return: PixMap; Var X_Hot_Return, Y_Hot_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XReadBitmapFile';

    Function XReadBitmapFileData( FileName: PChar; Var Width_Return, Height_Return: DWord;
                                  Var Data_Return; Var X_Hot_Return, Y_Hot_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XReadBitmapFileData';

    Function XRebindKeysym( Display: PDisplay; Key_Sym: KeySym; Var List: KeySym;
                            Mod_Count: LongInt; _String: PChar; Bytes_String: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRebindKeysym';

    Function XRecolorCursor( Display: PDisplay; _Cursor: Cursor; Foreground_Color, Background_Color: PXColor ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRecolorCursor';

    Function XRefreshKeyboardMapping( Event_Map: PXMappingEvent ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRefreshKeyboardMapping';

    Function XRemoveFromSaveSet( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRemoveFromSaveSet';

    Function XRemoveHost( Display: PDisplay; Host: PXHostAddress ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRemoveHost';

    Function XRemoveHosts( Display: PDisplay; Hosts: PXHostAddress; Num_Hosts: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRemoveHosts';

    Function XReparentWindow( Display: PDisplay; W, Parent: Window; X, Y: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XReparentWindow';

    Function XResetScreenSaver( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XResetScreenSaver';

    Function XResizeWindow( Display: PDisplay; W: Window; Width, Height: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XResizeWindow';

    Function XRestackWindows( Display: PDisplay; Windows: PWindow; NWindows: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRestackWindows';

    Function XRotateBuffers( Display: PDisplay; Rotate: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRotateBuffers';

    Function XRotateWindowProperties( Display: PDisplay; W: Window; Properties: PAtom;
                                      Num_Prop, NPositions: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRotateWindowProperties';

    Function XScreenCount( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XScreenCount';

    Function XSelectInput( Display: PDisplay; W: Window; Event_Mask: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSelectInput';

    Function XSendEvent( Display: PDisplay; W: Window; Propagate: Bool; Event_Mask: LongInt; Event_Send: PXEvent ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSendEvent';

    Function XSetAccessControl( Display: PDisplay; Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetAccessControl';

    Function XSetArcMode( Display: PDisplay; _GC: GC; Arc_Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetArcMode';

    Function XSetBackground( Display: PDisplay; _GC: GC; Background: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetBackground';

    Function XSetClipMask( Display: PDisplay; _GC: GC; Pix_Map: Pixmap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetClipMask';

    Function XSetClipOrigin( Display: PDisplay; _GC: GC; Clip_X_Origin, Clip_Y_Origin: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetClipOrigin';

    Function XSetClipRectangles( Display: PDisplay; _GC: GC; Clip_X_Origin, Clip_Y_Origin: LongInt;
                                 Rectangles: PXRectangle; N, Ordering: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetClipRectangles';

    Function XSetCloseDownMode( Display: PDisplay; Close_Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetCloseDownMode';

    Function XSetCommand( Display: PDisplay; W: Window; Var ArgV: PChar; ArgC: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetCommand';

    Function XSetDashes( Display: PDisplay; _GC: GC; Dash_Offset: LongInt; Dash_List: PChar; N: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetDashes';

    Function XSetFillRule( Display: PDisplay; _GC: GC; Fill_Rule: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetFillRule';

    Function XSetFillStyle( Display: PDisplay; _GC: GC; Fill_Style: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetFillStyle';

    Function XSetFont( Display: PDisplay; _GC: GC; _Font: Font ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetFont';

    Function XSetFontPath( Display: PDisplay; Var Directories: PChar; NDirs: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetFontPath';

    Function XSetForeground( Display: PDisplay; _GC: GC; Foreground: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetForeground';

    Function XSetFunction( Display: PDisplay; _GC: GC; _Function: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetFunction';

    Function XSetGraphicsExposures( Display: PDisplay; _GC: GC; Graphics_Exposures: Bool ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetGraphicsExposures';

    Function XSetIconName( Display: PDisplay; W: Window; Icon_Name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetIconName';

    Function XSetInputFocus( Display: PDisplay; Focus: Window; Revert_To: LongInt; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetInputFocus';

    Function XSetLineAttributes( Display: PDisplay; _GC: GC; Line_Width: DWord;
                                 Line_Style, Cap_Style, Join_Style: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetLineAttributes';

    Function XSetModifierMapping( Display: PDisplay; ModMap: PXModifierKeymap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetModifierMapping';

    Function XSetPlaneMask( Display: PDisplay; _GC: GC; Plane_Mask: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetPlaneMask';

    Function XSetPointerMapping( Display: PDisplay; Var Map; NMap: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetPointerMapping';

    Function XSetScreenSaver( Display: PDisplay; TimeOut, Interval, Prefer_Blanking, Allow_Exposures: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetScreenSaver';

    Function XSetSelectionOwner( Display: PDisplay; Selection: Atom; Owner: Window; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetSelectionOwner';

    Function XSetState( Display: PDisplay; _GC: GC; Foreground, Background: ULong;
                        _Function: LongInt; Plane_Mask: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetState';

    Function XSetStipple( Display: PDisplay; _GC: GC; Stipple: Pixmap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetStipple';

    Function XSetSubwindowMode( Display: PDisplay; _GC: GC; Subwindow_Mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetSubwindowMode';

    Function XSetTSOrigin( Display: PDisplay; _GC: GC; Ts_X_Origin, Ts_Y_Origin: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetTSOrigin';

    Function XSetTile( Display: PDisplay; _GC: GC; Tile: Pixmap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetTile';

    Function XSetWindowBackground( Display: PDisplay; W: Window; Background_Pixel: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWindowBackground';

    Function XSetWindowBackgroundPixmap( Display: PDisplay; W: Window; Background_Pixmap: Pixmap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWindowBackgroundPixmap';

    Function XSetWindowBorder( Display: PDisplay; W: Window; Border_Pixel: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWindowBorder';

    Function XSetWindowBorderPixmap( Display: PDisplay; W: Window; Border_PixMap: Pixmap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWindowBorderPixmap';

    Function XSetWindowBorderWidth( Display: PDisplay; W: Window; Width: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWindowBorderWidth';

    Function XSetWindowColormap( Display: PDisplay; W: Window; Color_Map: Colormap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWindowColormap';

    Function XStoreBuffer( Display: PDisplay; Bytes: PChar; NBytes, Buffer: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStoreBuffer';

    Function XStoreBytes( Display: PDisplay; Bytes: PChar; NBytes: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStoreBytes';

    Function XStoreColor( Display: PDisplay; Color_Map: Colormap; Color: PXColor ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStoreColor';

    Function XStoreColors( Display: PDisplay; Color_Map: Colormap; Color: PXColor; NColors: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStoreColors';

    Function XStoreName( Display: PDisplay; W: Window; Window_Name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStoreName';

    Function XStoreNamedColor( Display: PDisplay; Color_Map: ColorMap; Color: PChar; Pixel: ULong; Flags: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStoreNamedColor';

    Function XSync( Display: PDisplay; Discard: Bool ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSync';

    Function XTextExtents( Font_Struct: PXFontStruct; _String: PChar; NChars: LongInt; Var Direction_Return,
                           Font_Ascent_Return, Font_Descent_Return: LongInt; Overall_Return: PXCharStruct ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XTextExtents';

    Function XTextExtents16( Font_Struct: PXFontStruct; Var _String; NChars: LongInt; Var Direction_Return,
                             Font_Ascent_Return, Font_Descent_Return: LongInt; Overall_Return: PXCharStruct ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XTextExtents16';

    Function XTextWidth( Font_Struct: PXFontStruct; _String: PChar; Count: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XTextWidth';

    Function XTextWidth16( Font_Struct: PXFontStruct; Var _String; Count: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XTextWidth16';

    Function XTranslateCoordinates( Display: PDisplay; Src_W, Dest_W: Window; Src_X, Src_Y: LongInt;
                                    Var Dest_X_Return, Dest_Y_Return: LongInt; Child_Return: PWindow ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XTranslateCoordinates';

    Function XUndefineCursor( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUndefineCursor';

    Function XUngrabButton( Display: PDisplay; Button, Modifiers: DWord; Grab_Window: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUngrabButton';

    Function XUngrabKey( Display: PDisplay; KeyCode: LongInt; Modifiers: DWord; Grab_Window: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUngrabKey';

    Function XUngrabKeyboard( Display: PDisplay; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUngrabKeyboard';

    Function XUngrabPointer( Display: PDisplay; _Time: Time ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUngrabPointer';

    Function XUngrabServer( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUngrabServer';

    Function XUninstallColormap( Display: PDisplay; Color_Map: Colormap ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUninstallColormap';

    Function XUnloadFont( Display: PDisplay; _Font: Font ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnloadFont';

    Function XUnmapSubwindows( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnmapSubwindows';

    Function XUnmapWindow( Display: PDisplay; W: Window ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnmapWindow';

    Function XVendorRelease( Display: PDisplay ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XVendorRelease';

    Function XWarpPointer( Display: PDisplay; Src_W, Dest_W: Window; Src_X, Src_Y: LongInt;
                           Src_Width, Src_Height: DWord; Dest_X, Dest_Y: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWarpPointer';

    Function XWidthMMOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWidthMMOfScreen';

    Function XWidthOfScreen( Screen: PScreen ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWidthOfScreen';

    Function XWindowEvent( Display: PDisplay; W: Window; Event_Mask: LongInt; Event_Return: PXEvent ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWindowEvent';

    Function XWriteBitmapFile( Display: PDisplay; FileName:PChar; Bitmap: Pixmap;
                               Width, Height: DWord; X_Hot, Y_Hot: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWriteBitmapFile';

    Function XSupportsLocale: Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSupportsLocale';

    Function XSetLocaleModifiers( Modifier_List: PChar ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetLocaleModifiers';

    Function XOpenOM( Display: PDisplay; Var RBG: _XRmHashBucketRec; Res_Name, Res_Class: PChar ): XOM;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XOpenOM';

    Function XCloseOM( OM: XOM ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCloseOM';

    Function XSetOMValues( OM: XOM{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetOMValues';

    Function XGetOMValues( OM: XOM{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetOMValues';

    Function XDisplayOfOM( OM: XOM ): PDisplay;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayOfOM';

    Function XLocaleOfOM( OM: XOM ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLocaleOfOM';

    Function XCreateOC( OM: XOM{; dotdotdot: array of const} ): XOC;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateOC';

    Procedure XDestroyOC( OC: XOC );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDestroyOC';

    Function XOMOfOC( OC: XOC ): XOM;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XOMOfOC';

    Function XSetOCValues( OC: XOC{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetOCValues';

    Function XGetOCValues( OC: XOC{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetOCValues';

    Function XCreateFontSet( Display: PDisplay; Base_Font_Name_List: PChar; Var Missing_CharSet_List: PPChar;
                             Var Missing_CharSet_Count: LongInt; Var Def_String: PChar ): XFontSet;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateFontSet';

    Procedure XFreeFontSet( Display: PDisplay; Font_Set: XFontSet );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeFontSet';

    Function XFontsOfFontSet( Font_Set: XFontSet; Var Font_Struct_List: PPXFontStruct; Var Font_Name_List: PPChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFontsOfFontSet';

    Function XBaseFontNameListOfFontSet( Font_Set: XFontSet ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XBaseFontNameListOfFontSet';

    Function XLocaleOfFontSet( Font_Set: XFontSet ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLocaleOfFontSet';

    Function XContextDependentDrawing( Font_Set: XFontSet ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XContextDependentDrawing';

    Function XDirectionalDependentDrawing( Font_Set: XFontSet ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDirectionalDependentDrawing';

    Function XContextualDrawing( Font_Set: XFontSet ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XContextualDrawing';

    Function XExtentsOfFontSet( Font_Set: XFontSet ): PXFontSetExtents;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XExtentsOfFontSet';

    Function XmbTextEscapement( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbTextEscapement';

    Function XwcTextEscapement( Font_Set: XFontSet; Text: PWChar; Num_WChars: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcTextEscapement';

    Function Xutf8TextEscapement( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8TextEscapement';

    Function XmbTextExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                             Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbTextExtents';

    Function XwcTextExtents( Font_Set: XFontSet; Text: PWChar; Num_WChars: LongInt;
                             Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcTextExtents';

    Function Xutf8TextExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                               Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8TextExtents';

    Function XmbTextPerCharExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt;
                                    Var Ink_Extents_Buffer, Logical_Extents_Buffer: XRectangle;
                                    Buffer_Size: LongInt; Var Num_Chars: LongInt;
                                    Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbTextPerCharExtents';

    Function XwcTextPerCharExtents( Font_Set: XFontSet; Text: PWChar; Num_WChars: LongInt;
                                    Var Ink_Extents_Buffer, Logical_Extents_Buffer: XRectangle;
                                    Buffer_Size: LongInt; Var Num_Chars: LongInt;
                                    Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcTextPerCharExtents';

    Function Xutf8TextPerCharExtents( Font_Set: XFontSet; Text: PChar; Bytes_Text: LongInt; Var Ink_Extents_Buffer,
                                      Logical_Extents_Buffer: XRectangle; Buffer_Size: LongInt; Var Num_Chars: LongInt;
                                      Var Overall_Ink_Return, Overall_Logical_Return: XRectangle ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8TextPerCharExtents';

    Procedure XmbDrawText( Display: PDisplay; D: Drawable; _GC: GC; X, Y: LongInt;
                           Text_Items: PXmbTextItem; NItems: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbDrawText';

    Procedure XwcDrawText( Display: PDisplay;  D: Drawable; _GC: GC; X, Y: LongInt;
                           Text_Items: PXwcTextItem; NItmes: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcDrawText';

    Procedure Xutf8DrawText( Display: PDisplay; _D: Drawable; _GC: GC; X, Y: LongInt;
                             Text_Items: PXmbTextItem; NItmes: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8DrawText';

    Procedure XmbDrawString( Display: PDisplay; D: Drawable; Font_Set: XFontSet;
                             _GC: GC; X, Y: LongINt; Text: PChar; Bytes_Text: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbDrawString';

    Procedure XwcDrawString( Display: PDisplay; D: Drawable; Font_Set: XFontSet;
                             _GC: GC; X, Y: LongInt; Text: PWChar; Num_WChars: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcDrawString';

    Procedure Xutf8DrawString( Display: PDisplay; D: Drawable; Font_Set: XFontSet;
                               _GC: GC; X, Y: LongInt; Text: PChar; Bytes_Text: LongINt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8DrawString';

    Procedure XmbDrawImageString( Display: PDisplay; D: Drawable; Font_Set: XFontSet;
                                  _GC: GC; X, Y: LongInt; Text: PChar; Bytes_Text: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbDrawImageString';

    Procedure XwcDrawImageString( Display: PDisplay; D: Drawable; Font_Set: XFontSet;
                                  _GC: GC; X, Y: LongInt; Text: PWChar; Num_WChars: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcDrawImageString';

    Procedure Xutf8DrawImageString( Display: PDisplay; D: Drawable; Font_Set: XFontSet;
                                    _GC: GC; X, Y: LongInt; Text: PChar; Bytes_Text: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8DrawImageString';

    Function XOpenIM( Dpy: PDisplay; Rdb: P_XrmHashBucketRec; Res_Name, Res_Class: PChar ): XIM;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XOpenIM';

    Function XCloseIM( IM: XIM ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCloseIM';

    Function XGetIMValues( IM: XIM{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetIMValues';

    Function XSetIMValues( IM: XIM{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetIMValues';

    Function XDisplayOfIM( IM: XIM ): PDisplay;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDisplayOfIM';

    Function XLocaleOfIM( IM: XIM ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLocaleOfIM';

    Function XCreateIC( IM: XIM{; dotdotdot: array of const} ): XIC;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateIC';

    Procedure XDestroyIC( IM: XIC );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDestroyIC';

    Procedure XSetICFocus( IC: XIC );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetICFocus';

    Procedure XUnsetICFocus( IC: XIC );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnsetICFocus';

    Function XwcResetIC( IC: XIC ): Pwchar_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcResetIC';

    Function XmbResetIC( IC: XIC ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbResetIC';

    Function Xutf8ResetIC( IC: XIC ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8ResetIC';

    Function XSetICValues( IC: XIC{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetICValues';

    Function XGetICValues( IC: XIC{; dotdotdot: array of const} ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetICValues';

    Function XIMOfIC( IC: XIC ): XIM;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XIMOfIC';

    Function XFilterEvent( Event: PXEvent; _Window: Window ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFilterEvent';

    Function XmbLookupString( IC: XIC; Event: PXKeyPressedEvent; Buffer_Return: PChar;
                              Bytes_Buffer: LongInt; Var KeySym_Return: KeySym; Var Status_Return: Status ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbLookupString';

    Function XwcLookupString( IC: XIC; Event: PXKeyPressedEvent; Buffer_Return: Pwchar_t;
                              WChars_Buffer: LongInt; Var KeySym_Return: KeySym; Var Status_Return: Status ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcLookupString';

    Function Xutf8LookupString( IC: XIC; Event: PXKeyPressedEvent; Buffer_Return: PChar;
                                Bytes_Return: LongInt; Var KeySym_Return: KeySym; Var Status_Return: Status ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8LookupString';

    Function XVaCreateNestedList( Unused: LongInt{; dotdotdot: array of const} ): XVaNestedList;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XVaCreateNestedList';

    Function XRegisterIMInstantiateCallback( Dpy: PDisplay; Rbd: P_XrmHashBucketRec; Res_Name, Res_Class: PChar;
                                             CallBack: XIDProc; Client_Data: XPointer ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRegisterIMInstantiateCallback';

    Function XUnregisterIMInstantiateCallback( Dpy: PDisplay; rbd: P_XrmHashBucketRec; Res_Name, Res_Class: PChar;
                                               CallBack: XIDProc; Client_Data: XPointer ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnregisterIMInstantiateCallback';

    Function XInternalConnectionNumbers( Dpy: PDisplay; Var Fd_Return: PLongInt; Var Count_Return: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XInternalConnectionNumbers';

    Procedure XProcessInternalConnection( Dpy: PDisplay; FD: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XProcessInternalConnection';

    Function XAddConnectionWatch( Dpy: PDisplay; CallBack: XConnectionWatchProc; Client_Data: XPointer ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddConnectionWatch';

    Procedure XRemoveConnectionWatch( Dpy: PDisplay; CallBack: XConnectionWatchProc; Client_Data: XPointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRemoveConnectionWatch';

    Procedure XSetAuthorization( _Name: PChar; NameLen: LongInt; Data: PChar; DataLen: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetAuthorization';

    Function _Xmbtowc( WStr: Pwchar_t; Str: PChar; Len: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name '_Xmbtowc';

    Function _Xwctomb( Str: PChar; WC: wchar_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name '_Xwctomb';

    Function XGetEventData( Dpy: PDisplay; Cookie: PXGenericEventCookie ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetEventData';

    Procedure XFreeEventData( Dpy: PDisplay; Cookie: PXGenericEventCookie );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFreeEventData';

{----------------------------------------------------------------------------}

(**************************************

  Procedure:  Initialize.

    This procedure makes sure that the
    structure sizes are correct.

**************************************)

    Procedure Initialize;
      Const
       {$IfDef CPU64}
        XID_Size = 8;
        XExtData_Size = 32;
        XGCValues_Size  = 128;
        Visual_Size = 56;
        Depth_Size = 16;
        Screen_Size = 128;
        ScreenFormat_Size = 24;
        XSetWindowAttributes_Size = 112;
        XWindowAttributes_Size = 136;
        XHostAddress_Size = 16;
        XImage_Size = 136;
        XWindowChanges_Size = 40;
        XColor_Size = 16;
        XKeyboardState_Size = 64;
        XTimeCoord_Size = 16;
        XModifierKeymap_Size = 16;
        XDisplay_Size = 296;
        XKeyEvent_Size = 96;
        XButtonEvent_Size = 96;
        XMotionEvent_Size = 96;
        XCrossingEvent_Size = 104;
        XFocusChangeEvent_Size = 48;
        XKeymapEvent_Size = 72;
        XExposeEvent_Size = 64;
        XGraphicsExposeEvent_Size = 72;
        XNoExposeEvent_Size = 48;
        XVisibilityEvent_Size = 48;
        XCreateWindowEvent_Size = 72;
        XDestroyWindowEvent_Size = 48;
        XUnmapEvent_Size = 56;
        XMapEvent_Size = 56;
        XMapRequestEvent_Size = 48;
        XReparentEvent_Size = 72;
        XConfigureEvent_Size = 88;
        XGravityEvent_Size = 56;
        XResizeRequestEvent_Size = 48;
        XConfigureRequestEvent_Size = 96;
        XCirculateEvent_Size = 56;
        XCirculateRequestEvent_Size = 56;
        XPropertyEvent_Size = 64;
        XSelectionClearEvent_Size = 56;
        XSelectionRequestEvent_Size = 80;
        XSelectionEvent_Size = 72;
        XColormapEvent_Size = 56;
        XClientMessageEvent_Size = 96;
        XMappingEvent_Size = 56;
        XErrorEvent_Size = 40;
        XAnyEvent_Size = 40;
        XGenericEvent_Size = 40;
        XGenericEventCookie_Size = 56;
        XEvent_Size = 192;
        XFontProp_Size = 16;
        XFontStruct_Size = 96;
        XTextItem_Size = 24;
        XTextItem16_Size = 24;
        XEDataObject_Size = 8;
        XmbTextItem_Size = 24;
        XwcTextItem_Size = 24;
        XOMCharSetList_Size = 16;
        XOMOrientation_Size = 16;
        XOMFontInfo_Size = 24;
        XIMStyles_Size = 16;
        XIMCallback_Size = 16;
        XICCallback_Size = 16;
        XIMText_Size = 32;
        XIMStringConversionText_Size = 32;
        XIMStringConversionCallbackStruct_Size = 24;
        XIMPreeditDrawCallbackStruct_Size = 24;
        XIMPreeditCaretCallbackStruct_Size = 12;
        XIMStatusDrawCallbackStruct_Size = 16;
        XIMHotkeyTrigger_Size = 16;
        XIMHotkeyTriggers_Size = 16;
        XIMValuesList_Size = 16;
       {$Else}
       {$IfDef CPU32}
        XID_Size = 4;
        XExtData_Size = 16;
        XGCValues_Size  = 92;
        Visual_Size = 32;
        Depth_Size = 12;
        Screen_Size = 80;
        ScreenFormat_Size = 16;
        XSetWindowAttributes_Size = 60;
        XWindowAttributes_Size = 92;
        XHostAddress_Size = 12;
        XImage_Size = 88;
        XWindowChanges_Size = 28;
        XColor_Size = 12;
        XKeyboardState_Size = 56;
        XTimeCoord_Size = 8;
        XModifierKeymap_Size = 8;
        XDisplay_Size = 176;
        XKeyEvent_Size = 60;
        XButtonEvent_Size = 60;
        XMotionEvent_Size = 60;
        XCrossingEvent_Size = 68;
        XFocusChangeEvent_Size = 28;
        XKeymapEvent_Size = 52;
        XExposeEvent_Size = 40;
        XGraphicsExposeEvent_Size = 48;
        XNoExposeEvent_Size = 28;
        XVisibilityEvent_Size = 24;
        XCreateWindowEvent_Size = 48;
        XDestroyWindowEvent_Size = 24;
        XUnmapEvent_Size = 28;
        XMapEvent_Size = 28;
        XMapRequestEvent_Size = 24;
        XReparentEvent_Size = 40;
        XConfigureEvent_Size = 52;
        XGravityEvent_Size = 32;
        XResizeRequestEvent_Size = 28;
        XConfigureRequestEvent_Size = 56;
        XCirculateEvent_Size = 28;
        XCirculateRequestEvent_Size = 28;
        XPropertyEvent_Size = 32;
        XSelectionClearEvent_Size = 28;
        XSelectionRequestEvent_Size = 40;
        XSelectionEvent_Size = 36;
        XColormapEvent_Size = 32;
        XClientMessageEvent_Size = 48;
        XMappingEvent_Size = 32;
        XErrorEvent_Size = 20;
        XAnyEvent_Size = 20;
        XGenericEvent_Size = 24;
        XGenericEventCookie_Size = 32;
        XEvent_Size = 96;
        XFontProp_Size = 8;
        XFontStruct_Size = 80;
        XTextItem_Size = 16;
        XTextItem16_Size = 16;
        XEDataObject_Size = 4;
        XmbTextItem_Size = 16;
        XwcTextItem_Size = 16;
        XOMCharSetList_Size = 8;
        XOMOrientation_Size = 8;
        XOMFontInfo_Size = 12;
        XIMStyles_Size = 8;
        XIMCallback_Size = 8;
        XICCallback_Size = 8;
        XIMText_Size = 16;
        XIMStringConversionText_Size = 16;
        XIMStringConversionCallbackStruct_Size = 16;
        XIMPreeditDrawCallbackStruct_Size = 16;
        XIMPreeditCaretCallbackStruct_Size = 12;
        XIMStatusDrawCallbackStruct_Size = 8;
        XIMHotkeyTrigger_Size = 12;
        XIMHotkeyTriggers_Size = 8;
        XIMValuesList_Size = 8;
       {$Else}
        Unfinished.
       {$EndIf} {CPU32}
       {$EndIf} {CPU64}
        XGC_Size = 0;
        XExtCodes_Size = 16;
        XPixmapFormatValues_Size = 12;
        XSegment_Size = 8;
        XPoint_Size = 4;
        XRectangle_Size = 8;
        XArc_Size = 12;
        XKeyboardControl_Size = 32;
        XCharStruct_Size = 12;
        XChar2B_Size = 2;
        XFontSetExtents_Size = 16;
      Begin
       {$IfDef Debug}
        If SizeOf( XID ) <> XID_Size
          then
            Begin
              WriteLn( 'XID error: Size is ', SizeOf( XID ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XExtData ) <> XExtData_Size
          then
            Begin
              WriteLn( 'XExtData error:  Size is ', SizeOf( XExtData ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XExtCodes ) <> XExtCodes_Size
          then
            Begin
              WriteLn( 'XExtCodes error: Size is ', SizeOf( XExtCodes ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XPixmapFormatValues ) <> XPixmapFormatValues_Size
          then
            Begin
              WriteLn( 'XPixmapFormatValues: Size is ', SizeOf( XPixmapFormatValues ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XGCValues ) <> XGCValues_Size
          then
            Begin
              WriteLn( 'XGCValues: Size is ', SizeOf( XGCValues ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XGC ) <> XGC_Size
          then
            Begin
              WriteLn( '_XGC: Size is ', SizeOf( _XGC ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( Visual ) <> Visual_Size
          then
            Begin
              WriteLn( 'Visual: Size is ', SizeOf( Visual ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( Depth ) <> Depth_Size
          then
            Begin
              WriteLn( 'Depth: Size is ', SizeOf( Depth ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( Screen ) <> Screen_Size
          then
            Begin
              WriteLn( 'Screen: Size is ', SizeOf( Screen ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( ScreenFormat ) <> ScreenFormat_Size
          then
            Begin
              WriteLn( 'ScreenFormat: Size is ', SizeOf( ScreenFormat ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XSetWindowAttributes ) <> XSetWindowAttributes_Size
          then
            Begin
              WriteLn( 'XSetWindowAttributes: Size is ', SizeOf( XSetWindowAttributes ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XWindowAttributes ) <> XWindowAttributes_Size
          then
            Begin
              WriteLn( 'XWindowAttributes: Size is ', SizeOf( XWindowAttributes ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XHostAddress ) <> XHostAddress_Size
          then
            Begin
              WriteLn( 'XHostAddress: Size is ', SizeOf( XHostAddress ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XImage ) <> XImage_Size
          then
            Begin
              WriteLn( 'XImage: Size is ', SizeOf( XImage ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XWindowChanges ) <> XWindowChanges_Size
          then
            Begin
              WriteLn( 'XWindowChanges: Size is ', SizeOf( XWindowChanges ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XColor ) <> XColor_Size
          then
            Begin
              WriteLn( 'XColor: Size is ', SizeOf( XColor ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XSegment ) <> XSegment_Size
          then
            Begin
              WriteLn( 'XSegment: Size is ', SizeOf( XSegment ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XPoint ) <> XPoint_Size
          then
            Begin
              WriteLn( 'XPoint: Size is ', SizeOf( XPoint ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XRectangle ) <> XRectangle_Size
          then
            Begin
              WriteLn( 'XRectangle: Size is ', SizeOf( XRectangle ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XArc ) <> XArc_Size
          then
            Begin
              WriteLn( 'XArc: Size is ', SizeOf( XArc ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XKeyboardControl ) <> XKeyboardControl_Size
          then
            Begin
              WriteLn( 'XKeyboardControl: Size is ', SizeOf( XKeyboardControl ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XKeyboardState ) <> XKeyboardState_Size
          then
            Begin
              WriteLn( 'XKeyboardState: Size is ', SizeOf( XKeyboardState ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XTimeCoord ) <> XTimeCoord_Size
          then
            Begin
              WriteLn( 'XTimeCoord: Size is ', SizeOf( XTimeCoord ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XModifierKeymap ) <> XModifierKeymap_Size
          then
            Begin
              WriteLn( 'XModifierKeymap: Size is ', SizeOf( XModifierKeymap ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XDisplay ) <> XDisplay_Size
          then
            Begin
              WriteLn( '_XDisplay: Size is ', SizeOf( _XDisplay ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XKeyEvent ) <> XKeyEvent_Size
          then
            Begin
              WriteLn( 'XKeyEvent: Size is ', SizeOf( XKeyEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XButtonEvent ) <> XButtonEvent_Size
          then
            Begin
              WriteLn( 'XButtonEvent: Size is ', SizeOf( XButtonEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XMotionEvent ) <> XMotionEvent_Size
          then
            Begin
              WriteLn( 'XMotionEvent: Size is ', SizeOf( XMotionEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XCrossingEvent ) <> XCrossingEvent_Size
          then
            Begin
              WriteLn( 'XCrossingEvent: Size is ', SizeOf( XCrossingEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XFocusChangeEvent ) <> XFocusChangeEvent_Size
          then
            Begin
              WriteLn( 'XFocusChangeEvent: Size is ', SizeOf( XFocusChangeEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XKeymapEvent ) <> XKeymapEvent_Size
          then
            Begin
              WriteLn( 'XKeymapEvent: Size is ', SizeOf( XKeymapEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XExposeEvent ) <> XExposeEvent_Size
          then
            Begin
              WriteLn( 'XExposeEvent: Size is ', SizeOf( XExposeEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XGraphicsExposeEvent ) <> XGraphicsExposeEvent_Size
          then
            Begin
              WriteLn( 'XGraphicExposesEvent: Size is ', SizeOf( XGraphicsExposeEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XNoExposeEvent ) <> XNoExposeEvent_Size
          then
            Begin
              WriteLn( 'XNoExposeEvent: Size is ', SizeOf( XNoExposeEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XVisibilityEvent ) <> XVisibilityEvent_Size
          then
            Begin
              WriteLn( 'XVisibilityEvent: Size is ', SizeOf( XVisibilityEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XCreateWindowEvent ) <> XCreateWindowEvent_Size
          then
            Begin
              WriteLn( 'XCreateWindowEvent: Size is ', SizeOf( XCreateWindowEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XDestroyWindowEvent ) <> XDestroyWindowEvent_Size
          then
            Begin
              WriteLn( 'XDestroyWindowEvent: Size is ', SizeOf( XDestroyWindowEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XUnmapEvent ) <> XUnmapEvent_Size
          then
            Begin
              WriteLn( 'XUnmapEvent: Size is ', SizeOf( XUnmapEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XMapEvent ) <> XMapEvent_Size
          then
            Begin
              WriteLn( 'XMapEvent: Size is ', SizeOf( XMapEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XMapRequestEvent ) <> XMapRequestEvent_Size
          then
            Begin
              WriteLn( 'XMapRequestEvent: Size is ', SizeOf( XMapRequestEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XReparentEvent ) <> XReparentEvent_Size
          then
            Begin
              WriteLn( 'XReparentEvent: Size is ', SizeOf( XReparentEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XConfigureEvent ) <> XConfigureEvent_Size
          then
            Begin
              WriteLn( 'XConfigureEvent: Size is ', SizeOf( XConfigureEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XGravityEvent ) <> XGravityEvent_Size
          then
            Begin
              WriteLn( 'XGravityEvent: Size is ', SizeOf( XGravityEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XResizeRequestEvent ) <> XResizeRequestEvent_Size
          then
            Begin
              WriteLn( 'XResizeRequestEvent: Size is ', SizeOf( XResizeRequestEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XConfigureRequestEvent ) <> XConfigureRequestEvent_Size
          then
            Begin
              WriteLn( 'XConfigureRequestEvent: Size is ', SizeOf( XConfigureRequestEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XCirculateEvent ) <> XCirculateEvent_Size
          then
            Begin
              WriteLn( 'XCirculateEvent: Size is ', SizeOf( XCirculateEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XCirculateRequestEvent ) <> XCirculateRequestEvent_Size
          then
            Begin
              WriteLn( 'XCirculateRequestEvent: Size is ', SizeOf( XCirculateRequestEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XPropertyEvent ) <> XPropertyEvent_Size
          then
            Begin
              WriteLn( 'XPropertyEvent: Size is ', SizeOf( XPropertyEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XSelectionClearEvent ) <> XSelectionClearEvent_Size
          then
            Begin
              WriteLn( 'XSelectionClearEvent: Size is ', SizeOf( XSelectionClearEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XSelectionRequestEvent ) <> XSelectionRequestEvent_Size
          then
            Begin
              WriteLn( 'XSelectionRequestEvent: Size is ', SizeOf( XSelectionRequestEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XSelectionEvent ) <> XSelectionEvent_Size
          then
            Begin
              WriteLn( 'XSelectionEvent: Size is ', SizeOf( XSelectionEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XColormapEvent ) <> XColormapEvent_Size
          then
            Begin
              WriteLn( 'XColormapEvent: Size is ', SizeOf( XColormapEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XClientMessageEvent ) <> XClientMessageEvent_Size
          then
            Begin
              WriteLn( 'XClientMessageEvent: Size is ', SizeOf( XClientMessageEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XMappingEvent ) <> XMappingEvent_Size
          then
            Begin
              WriteLn( 'XMappingEvent: Size is ', SizeOf( XMappingEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XErrorEvent ) <> XErrorEvent_Size
          then
            Begin
              WriteLn( 'XErrorEvent: Size is ', SizeOf( XErrorEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XAnyEvent ) <> XAnyEvent_Size
          then
            Begin
              WriteLn( 'XAnyEvent: Size is ', SizeOf( XAnyEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XGenericEvent ) <> XGenericEvent_Size
          then
            Begin
              WriteLn( 'XGenericEvent: Size is ', SizeOf( XGenericEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XGenericEventCookie ) <> XGenericEventCookie_Size
          then
            Begin
              WriteLn( 'XGenericEventCookie: Size is ', SizeOf( XGenericEventCookie ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XEvent ) <> XEvent_Size
          then
            Begin
              WriteLn( 'XEvent: Size is ', SizeOf( XEvent ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XCharStruct ) <> XCharStruct_Size
          then
            Begin
              WriteLn( 'XCharStruct: Size is ', SizeOf( XCharStruct ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XFontProp ) <> XFontProp_Size
          then
            Begin
              WriteLn( 'XFontProp: Size is ', SizeOf( XFontProp ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XFontStruct ) <> XFontStruct_Size
          then
            Begin
              WriteLn( 'XFontStruct: Size is ', SizeOf( XFontStruct ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XTextItem ) <> XTextItem_Size
          then
            Begin
              WriteLn( 'XTextItem: Size is ', SizeOf( XTextItem ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XChar2B ) <> XChar2B_Size
          then
            Begin
              WriteLn( 'XChar2B: Size is ', SizeOf( XChar2B ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XTextItem16 ) <> XTextItem16_Size
          then
            Begin
              WriteLn( 'XTextItem16: Size is ', SizeOf( XTextItem16 ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XEDataObject ) <> XEDataObject_Size
          then
            Begin
              WriteLn( 'XEDataObject: Size is ', SizeOf( XEDataObject ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XFontSetExtents ) <> XFontSetExtents_Size
          then
            Begin
              WriteLn( 'XFontSetExtents: Size is ', SizeOf( XFontSetExtents ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XmbTextItem ) <> XmbTextItem_Size
          then
            Begin
              WriteLn( 'XmbTextItem: Size is ', SizeOf( XmbTextItem ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XwcTextItem ) <> XwcTextItem_Size
          then
            Begin
              WriteLn( 'XwcTextItem: Size is ', SizeOf( XwcTextItem ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XOMCharSetList ) <> XOMCharSetList_Size
          then
            Begin
              WriteLn( 'XOMCharSetList: Size is ', SizeOf( XOMCharSetList ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XOMOrientation ) <> XOMOrientation_Size
          then
            Begin
              WriteLn( 'XOMOrientation: Size is ', SizeOf( XOMOrientation ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XOMFontInfo ) <> XOMFontInfo_Size
          then
            Begin
              WriteLn( 'XOMFontInfo: Size is ', SizeOf( XOMFontInfo ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XIMStyles ) <> XIMStyles_Size
          then
            Begin
              WriteLn( 'XIMStyles: Size is ', SizeOf( XIMStyles ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XIMCallback ) <> XIMCallback_Size
          then
            Begin
              WriteLn( 'XIMCallback: Size is ', SizeOf( XIMCallback ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XICCallback ) <> XICCallback_Size
          then
            Begin
              WriteLn( 'XICCallback: Size is ', SizeOf( XICCallback ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMText ) <> XIMText_Size
          then
            Begin
              WriteLn( '_XIMText: Size is ', SizeOf( _XIMText ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMStringConversionText ) <> XIMStringConversionText_Size
          then
            Begin
              WriteLn( '_XIMStringConversionText: Size is ', SizeOf( _XIMStringConversionText ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMStringConversionCallbackStruct ) <> XIMStringConversionCallbackStruct_Size
          then
            Begin
              WriteLn( '_XIMStringConversionCallbackStruct: Size is ', SizeOf( _XIMStringConversionCallbackStruct ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMPreeditDrawCallbackStruct ) <> XIMPreeditDrawCallbackStruct_Size
          then
            Begin
              WriteLn( '_XIMPreeditDrawCallbackStruct: Size is ', SizeOf( _XIMPreeditDrawCallbackStruct ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMPreeditCaretCallbackStruct ) <> XIMPreeditCaretCallbackStruct_Size
          then
            Begin
              WriteLn( '_XIMPreeditCaretCallbackStruct: Size is ', SizeOf( _XIMPreeditCaretCallbackStruct ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMStatusDrawCallbackStruct ) <> XIMStatusDrawCallbackStruct_Size
          then
            Begin
              WriteLn( '_XIMStatusDrawCallbackStruct: Size is ', SizeOf( _XIMStatusDrawCallbackStruct ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMHotkeyTrigger ) <> XIMHotkeyTrigger_Size
          then
            Begin
              WriteLn( '_XIMHotkeyTrigger: Size is ', SizeOf( _XIMHotkeyTrigger ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( _XIMHotkeyTriggers ) <> XIMHotkeyTriggers_Size
          then
            Begin
              WriteLn( '_XIMHotkeyTriggers: Size is ', SizeOf( _XIMHotkeyTriggers ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XIMValuesList ) <> XIMValuesList_Size
          then
            Begin
              WriteLn( 'XIMValueList: Size is ', SizeOf( XIMValuesList ) );
              RunError( Invalid_Size );
            End;
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Unit main.

    Initialize the structure sizes.

**************************************)

  Begin
    Initialize;
  End.





