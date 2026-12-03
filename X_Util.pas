(*****************************************************************************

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

  Translated by P. Renaud
    with assistance from H2Pas.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Speed Pascal/2 versions 1.5;

  Systems
    Linux ARM(32/64), Intel(32/64)

*****************************************************************************)

Unit X_Util;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef FreePascal}
    {$PackRecords C}
   {$EndIf}

    Uses
      X_Lib,
      KeySym;

(***************************************

  Bitmask returned by XParseGeometry().
  Each bit tells if the corresponding
  value (x, y, width, height) was found
  in the parsed string.

***************************************)

    Const
      NoValue = $0000;
      XValue = $0001;
      YValue = $0002;
      WidthValue = $0004;
      HeightValue = $0008;
      AllValues = $000F;
      XNegative = $0010;
      YNegative = $0020;

(***************************************

  new version containing base_width,
  base_height, and win_gravity fields;
  used with WM_NORMAL_HINTS.

***************************************)

    Type
     {$IfDef CPU64}
      Long = QWord;
     {$Else}
      Long = Dword;
     {$EndIf} {CPU64}
      PByte = ^Byte;
      PPWChar_t = ^PWChar_T;
      XSizeHints = record
                     flags: Long; { marks which fields in this structure are defined  }
                     x,           { obsolete for new window mgrs, but clients  }
                     y,
                     width,       { should set so old wm's don't mess up  }
                     height,
                     min_width,
                     min_height,
                     max_width,
                     max_height,
                     width_inc,
                     height_inc: LongInt;
                     min_aspect,
                     Max_Aspect: record
                                   x,          { numerator  }
                                   y: LongInt; { denominator  }
                                 end;
                     base_width,
                     base_height,          { added by ICCCM version 1  }
                     win_gravity: LongInt; { added by ICCCM version 1  }
                   end;
      PXSizeHints  = ^XSizeHints;

(***************************************

  The next block of definitions are for
  window manager properties that clients
  and applications use for communication.

***************************************)

    Const
     { flags argument in size hints  }
      USPosition = 1 shl 0;  { user specified x, y  }
      USSize = 1 shl 1;      { user specified width, height  }

      PPosition = 1 shl 2;   { program specified position  }
      PSize = 1 shl 3;       { program specified size  }
      PMinSize = 1 shl 4;    { program specified minimum size  }
      PMaxSize = 1 shl 5;    { program specified maximum size  }
      PResizeInc = 1 shl 6;  { program specified resize increments  }
      PAspect = 1 shl 7;     { program specified min and max aspect ratios  }
      PBaseSize = 1 shl 8;   { program specified base for incrementing  }
      PWinGravity = 1 shl 9; { program specified window gravity  }

     { obsolete  }
      PAllHints = ((((PPosition or PSize) or PMinSize) or PMaxSize) or PResizeInc) or PAspect;

    Type
      XWMHints = record
                   flags: LongInt;         { marks which fields in this structure are defined  }
                   input: Bool;            { does this application rely on the window manager to get keyboard input?  }
                   initial_state: LongInt; { see below  }
                   icon_pixmap: Pixmap;    { pixmap to be used as icon  }
                   icon_window: Window;    { window to be used as icon  }
                   icon_x,                 { initial position of icon  }
                   icon_y: LongInt;
                   icon_mask: Pixmap;      { icon mask bitmap  }
                   window_group: XID;      { id of related window group  }
                  { this structure may be extended in the future  }
                 end;
      PXWMHints  = ^XWMHints;

    Const
     { definition for flags of XWMHints  }
      InputHint = 1 shl 0;
      StateHint = 1 shl 1;
      IconPixmapHint = 1 shl 2;
      IconWindowHint = 1 shl 3;
      IconPositionHint = 1 shl 4;
      IconMaskHint = 1 shl 5;
      WindowGroupHint = 1 shl 6;
      AllHints = (((((InputHint or StateHint) or IconPixmapHint) or IconWindowHint) or IconPositionHint) or
                  IconMaskHint) or WindowGroupHint;
      XUrgencyHint = 1 shl 8;

     { definitions for initial window state  }
      WithdrawnState = 0; { for windows that are not mapped  }
      NormalState = 1;    { most applications want to start this way  }
      IconicState = 3;    { application wants to start as an icon  }

    (* Obsolete states no longer defined by ICCCM *)

      DontCareState = 0; { don't know or care  }
      ZoomState = 2;     { application wants to start zoomed  }
      InactiveState = 4; { application believes it is seldom used;
                           some wm's may put it on inactive menu  }

(***************************************

  new structure for manipulating TEXT
  properties; used with WM_NAME,
  WM_ICON_NAME, WM_CLIENT_MACHINE, and
  WM_COMMAND.

***************************************)

    Type
      XTextProperty = record
                        value: PByte;    { same as Property routines  }
                        encoding: Atom;  { prop type  }
                        format: LongInt; { prop data format: 8, 16, or 32  }
                        nitems: ULong;   { number of data items in value  }
                      end;
      PXTextProperty  = ^XTextProperty;

    Const
      XNoMemory = -1;
      XLocaleNotSupported = -2;
      XConverterNotFound = -3;

    Type
      XICCEncodingStyle = LongInt;
    Const
      XStringStyle = 0;       { STRING  }
      XCompoundTextStyle = 1; { COMPOUND_TEXT  }
      XTextStyle = 2;         { text in owner's encoding (current locale) }
      XStdICCTextStyle = 3;   { STRING, else COMPOUND_TEXT  }
     { The following is an XFree86 extension, introduced in November 2000  }
      XUTF8StringStyle = 4;   { UTF8_STRING  }

    Type
      XIconSize = record
                    min_width,
                    min_height,
                    max_width,
                    max_height,
                    width_inc,
                    height_inc: LongInt;
                  end;
      PXIconSize  = ^XIconSize;

      XClassHint = record
                     res_name,
                     res_class: PChar;
                   end;
      PXClassHint  = ^XClassHint;

{$ifdef XUTIL_DEFINE_FUNCTIONS}

    function XDestroyImage( ximage: PXImage ): LongInt; cdecl;

    function XGetPixel( ximage: PXImage; x, y: LongInt ): ULong; cdecl;

    function XPutPixel( ximage: PXImage; x, y: LongInt; pixel: ULong ): LongInt; cdecl;

    function XSubImage( ximage: PXImage; x, y: LongInt; width:, height: dword ): PXImage; cdecl;

    function XAddPixel( ximage: PXImage; value: Long ): LongInt; cdecl;

{$else}

    (* These macros are used to give some sugar to the image routines so that
       naive people are more comfortable with them. *)

    function XDestroyImage( ximage: PXImage ): LongInt;

    function XGetPixel( ximage: PXImage; x, y: LongInt ): ULong;

    function XPutPixel( ximage: PXImage; x, y: LongInt; pixel: ULong ): LongInt;

    function XSubImage( ximage: PXImage; x, y: LongInt; width, height: DWord ): PXImage;

    function XAddPixel( ximage: PXImage; value: Long ): LongInt;

{$endif}

    (* Compose sequence status structure, used in calling XLookupString. *)

    Type
      _XComposeStatus = record
                          compose_ptr: XPointer;  { state table pointer  }
                          chars_matched: LongInt; { match state  }
                        end;
      XComposeStatus = _XComposeStatus;
      PXComposeStatus  = ^XComposeStatus;

    (* Keysym macros, used on Keysyms to test for classes of symbols *)

    function IsKeypadKey( _keysym: TKeySym ): Boolean;

    function IsPrivateKeypadKey( _keysym: TKeySym ): Boolean;

    function IsCursorKey( _keysym: TKeySym ): Boolean;

    function IsPFKey( _keysym: TKeySym ): Boolean;

    function IsFunctionKey( _keysym: TKeySym ): Boolean;

    function IsMiscFunctionKey( _keysym: TKeySym ): Boolean;

{$ifdef XK_XKB_KEYS}

(*
#define IsModifierKey(keysym) \
  ((((KeySym)(keysym) >= XK_Shift_L) && ((KeySym)(keysym) <= XK_Hyper_R)) \
   || (((KeySym)(keysym) >= XK_ISO_Lock) && \
       ((KeySym)(keysym) <= XK_ISO_Level5_Lock)) \
   || ((KeySym)(keysym) == XK_Mode_switch) \
   || ((KeySym)(keysym) == XK_Num_Lock))
*)

{$else}

(*
#define IsModifierKey(keysym) \
  ((((KeySym)(keysym) >= XK_Shift_L) && ((KeySym)(keysym) <= XK_Hyper_R)) \
   || ((KeySym)(keysym) == XK_Mode_switch) \
   || ((KeySym)(keysym) == XK_Num_Lock))
*)

{$endif}

    (* opaque reference to Region data type *)

    Type
      _XRegion = record { Undefined type }
                 end;
      Region = ^_XRegion;

    Const
     { Return values from XRectInRegion()  }
      RectangleOut = 0;
      RectangleIn = 1;
      RectanglePart = 2;

(***************************************

  Information used by the visual utility
  routines to find desired visual type
  from the many visuals a display may
  support.

***************************************)

    Type
      XVisualInfo = record
                      visual: PVisual;
                      visualid: VisualID;
                      screen,
                      depth: LongInt;
                     {$ifdef __cplusplus}
                      c_class: LongInt; { C++ }
                     {$else}
                      _class : LongInt;
                     {$endif}
                      red_mask,
                      green_mask,
                      blue_mask: ULong;
                      colormap_size,
                      bits_per_rgb: LongInt;
                    end;
      PXVisualInfo  = ^XVisualInfo;

    Const
      VisualNoMask = $0;
      VisualIDMask = $1;
      VisualScreenMask = $2;
      VisualDepthMask = $4;
      VisualClassMask = $8;
      VisualRedMaskMask = $10;
      VisualGreenMaskMask = $20;
      VisualBlueMaskMask = $40;
      VisualColormapSizeMask = $80;
      VisualBitsPerRGBMask = $100;
      VisualAllMask = $1FF;

(***************************************

  This defines a window manager property
  that clients may use to share standard
  color maps of type RGB_COLOR_MAP:

***************************************)

    Type
      XStandardColormap = record
                            color_map: Colormap;
                            red_max,
                            red_mult,
                            green_max,
                            green_mult,
                            blue_max,
                            blue_mult,
                            base_pixel: ULong;
                            Visual_Id: VisualID; { added by ICCCM version 1  }
                            KillId: XID;          { added by ICCCM version 1  }
                          end;
      PXStandardColormap  = ^XStandardColormap;

    Const
      ReleaseByFreeingColormap: XID = 1; { for killid field above  }

    (* return codes for XReadBitmapFile and XWriteBitmapFile *)

    Const
      BitmapSuccess = 0;
      BitmapOpenFailed = 1;
      BitmapFileInvalid = 2;
      BitmapNoMemory = 3;

(***************************************

  Context Management

***************************************)

    Const
     { Associative lookup table return codes  }
      XCSUCCESS = 0; { No error.  }
      XCNOMEM = 1;   { Out of memory  }
      XCNOENT = 2;   { No entry in table  }

    Type
      XContext = LongInt;

    function XUniqueContext: XContext;

    function XStringToContext( _string: PChar ): XContext;

   { The following declarations are alphabetized.  }

    Function XAllocClassHint: PXClassHint; cdecl;

    function XAllocIconSize: PXIconSize; cdecl;

    function XAllocSizeHints: PXSizeHints; cdecl;

    function XAllocStandardColormap: PXStandardColormap; cdecl;

    function XAllocWMHints: PXWMHints; cdecl;

    function XClipBox( R: Region; Rect_Return: PXRectangle ): LongInt; cdecl;

    function XCreateRegion: Region; cdecl;

    function XDefaultString: Pchar; cdecl;

    function XDeleteContext( Display: PDisplay; Rid: XID; Context: XContext ): LongInt; cdecl;

    function XDestroyRegion( R: Region ): LongInt; cdecl;

    function XEmptyRegion( R: Region ): LongInt; cdecl;

    function XEqualRegion( R1,R2: Region ): LongInt; cdecl;

    function XFindContext( Display: PDisplay; Rid: XID; Context: XContext; Var Data_Return: XPointer ): LongInt; cdecl;

    function XGetClassHint( Display: PDisplay; W: Window; Var Class_Hints_Return: XClassHint ): Status; cdecl;

    function XGetIconSizes( Dispaly: PDisplay; W: Window; Var Size_List_Return: PXIconSize;
                            Var Count_Return :LongInt ): Status; cdecl;

    function XGetNormalHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints ): Status; cdecl;

    function XGetRGBColormaps( Display: PDisplay; W: Window; Var Stdcmap_Return: PXStandardColormap;
                               Var Count_Return: LongInt; _Property: Atom ): Status; cdecl;

    function XGetSizeHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints; _Property: Atom ): Status; cdecl;

    function XGetStandardColormap( Display: PDisplay; W: Window; Var Colormap_Return: XStandardColormap;
                                   _Property: Atom ): Status; cdecl;

    function XGetTextProperty( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty;
                               _Property: Atom ): Status; cdecl;

    function XGetVisualInfo( Display: PDisplay; VInfo_Mask: Long; VInfo_Template: PXVisualInfo;
                             Var NItmes_Return: LongInt ): PXVisualInfo; cdecl;

    function XGetWMClientMachine( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty ): Status; cdecl;

    function XGetWMHints( Display: PDisplay; W: Window ): PXWMHints; cdecl;

    function XGetWMIconName( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty ): Status; cdecl;

    function XGetWMName( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty ): Status; cdecl;

    function XGetWMNormalHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints;
                                Var Supplied_Return: Long ): Status; cdecl;

    function XGetWMSizeHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints;
                              Var Supplied_Return: Long; _Property: Atom ): Status; cdecl;

    function XGetZoomHints( Display: PDisplay; W: Window; Var ZHints_Return: XSizeHints ): Status; cdecl;

    function XIntersectRegion( SrA, SrB, Dr_Return: Region ): LongInt; cdecl;

    procedure XConvertCase( Sym: TKeySym; Var Lower, Upper: TKeySym ); cdecl;

    function XLookupString( Event_Struct: PXKeyEvent; Buffer_Return: Pchar; Bytes_Buffer: LongInt;
                            KeySym_Return: PKeySym; Status_In_Out: PXComposeStatus ): LongInt; cdecl;

    function XMatchVisualInfo( Display: PDisplay; Screen, Depth, _Class: LongInt;
                               Var VInfo_Return: XVisualInfo ): Status; cdecl;

    function XOffsetRegion( R: Region; Dx, Dy: LongInt ): LongInt; cdecl;

    function XPointInRegion( R: Region; X, Y: LongInt ): Bool; cdecl;

    function XPolygonRegion( Points: PXPoint; N, Fill_Rule: LongInt ): Region; cdecl;

    function XRectInRegion( R: Region; X, Y: LongInt; Width, Height: dword ): LongInt; cdecl;

    Function XSaveContext( Display: PDisplay; Rid: XID; Context: XContext; Data: PChar ): LongInt; cdecl;

    function XSetClassHint( Display: PDisplay; W: Window; Class_Hints: PXClassHint ): LongInt; cdecl;

    function XSetIconSizes( Display: PDisplay; W: Window; Size_List: PXIconSize; Count: LongInt ): LongInt; cdecl;

    function XSetNormalHints( Display: PDisplay; W: Window; Hints: PXSizeHints ): LongInt; cdecl;

    procedure XSetRGBColormaps( Display: PDisplay; W: Window; Stdcmaps: PXStandardColormap;
                                Count: LongInt; _Property: Atom ); cdecl;

    function XSetSizeHints( Display: PDisplay; W: Window; Hints: PXSizeHints; _Property: Atom ): LongInt; cdecl;

    Function XSetStandardProperties( Display: PDisplay; W: Window; Window_Name, Icon_Name: PChar; Icon_Pixmap: Pixmap;
                                     Var ArgV: PChar; ArgC: LongInt; Hints: PXSizeHints ): LongInt; cdecl;

    procedure XSetTextProperty( Display: PDisplay; W: Window; Text_Prop: PXTextProperty; _Property: Atom ); cdecl;

    procedure XSetWMClientMachine( Display: PDisplay; W: Window; Text_Prop: PXTextProperty ); cdecl;

    function XSetWMHints( Display: PDisplay; W: Window; WM_Hints: PXWMHints ): LongInt; cdecl;

    procedure XSetWMIconName( Display: PDisplay; W: Window; Text_Prop: PXTextProperty ); cdecl;

    procedure XSetWMName( Display: PDisplay; W: Window; Text_Prop: PXTextProperty ); cdecl;

    procedure XSetWMNormalHints( Display: PDisplay; W: Window; Hints: PXSizeHints ); cdecl;

    procedure XSetWMProperties( Display: PDisplay; W: Window; Window_Name, Icon_Name: PXTextProperty;
                                Var ArgV: Pchar; ArgC: LongInt; Normal_Hints: PXSizeHints;
                                WM_Hints: PXWMHints; Class_Hints: PXClassHint ); cdecl;

    Procedure XmbSetWMProperties( Display: PDisplay; W: Window; Window_NAme, Icon_Name: PChar;
                                  Var ArgV: PChar; ArgC: LongInt; Normal_Hints: PXSizeHints;
                                  WM_Hints: PXWMHints; Class_Hints: PXClassHint ); cdecl;

    Procedure Xutf8SetWMProperties( Display: PDisplay; W: Window; Window_Name, Icon_Name: PChar;
                                    Var ArgV: PChar; ArgC: LongInt; Normal_Hints: PXSizeHints;
                                    WM_Hints: PXWMHints; Class_Hints: PXClassHint ); cdecl;

    procedure XSetWMSizeHints( Display: PDisplay; W: Window; Hints: PXSizeHints; _Property: Atom ); cdecl;

    function XSetRegion( Display: PDisplay; _GC: GC; R: Region ): LongInt; cdecl;

    procedure XSetStandardColormap( Display: PDisplay; W: Window; Colormap: PXStandardColormap; _Property: Atom ); cdecl;

    function XSetZoomHints( Display: PDisplay; W: Window; ZHints: PXSizeHints ): LongInt; cdecl;

    function XShrinkRegion( R: Region; Dx, Dy: LongInt ): LongInt; cdecl;

    function XStringListToTextProperty( Var List: PChar; Count: LongInt;
                                        Var Text_Prop_Return: XTextProperty ): Status; cdecl;

    function XSubtractRegion( SrA, SrB, Dr_Return: Region ): LongInt; cdecl;

    function XmbTextListToTextProperty( Display: PDisplay; Var List: PChar; Count: LongInt; Style: XICCEncodingStyle;
                                        Var Text_prop_return: XTextProperty ): LongInt; cdecl;

    function XwcTextListToTextProperty( Display: PDisplay; Var List: PWChar_t; Count: LongInt; Style: XICCEncodingStyle;
                                        Var Text_prop_return: XTextProperty ): LongInt; cdecl;

    function Xutf8TextListToTextProperty( Display: PDisplay; Var List: PChar; Count: LongInt; Style: XICCEncodingStyle;
                                          Var Text_prop_return: XTextProperty ): LongInt; cdecl;

    procedure XwcFreeStringList( Var List: PWChar_t ); cdecl;

    function XTextPropertyToStringList( Text_Prop: PXTextProperty; Var List_Return: PPchar;
                                        Var Count_Return: LongInt ): Status; cdecl;

    function XmbTextPropertyToTextList( Display: PDisplay; Text_prop: PXTextProperty;
                                        Var List_return: PPChar; Var Count_return: LongInt ): LongInt; cdecl;

    function XwcTextPropertyToTextList( Display: PDisplay; Text_prop: PXTextProperty;
                                        Var List_return: PPWChar_t; Var Count_return: LongInt ): LongInt; cdecl;

    function Xutf8TextPropertyToTextList( Display: PDisplay; Text_prop: PXTextProperty;
                                          Var List_return: PPChar; Var Count_return: LongInt ): LongInt; cdecl;

    function XUnionRectWithRegion( Rectangle: PXRectangle; Src_Region, Dest_Region_Return: Region ): LongInt; cdecl;

    function XUnionRegion( SrA, SrB, Dr_Return: Region ): LongInt; cdecl;

    Function XWMGeometry( Display: PDisplay; Screen_Number: LongInt; User_Geometry, Default_Geometry: PChar;
                          Border_Width: DWord; Hints: PXSizeHints;
                          Var X_Return, Y_Return, Width_Return, Height_Return, Gravity_Return: LongInt ): LongInt; cdecl;

    function XXorRegion( SrA, SrB, Dr_Return: Region ): LongInt; cdecl;

{----------------------------------------------------------------------------}

  Implementation

    Const
      Invalid_Size = 27;
      LibX = 'X11';

{----------------------------------------------------------------------------}

    function XDestroyImage( ximage: PXImage ): LongInt;
      begin
        XDestroyImage := ximage^.f.destroy_image( ximage );
      end;

    function XGetPixel( ximage: PXImage; x, y: LongInt ): ULong;
      begin
        XGetPixel := ximage^.f.get_pixel( ximage, x, y );
      end;

    function XPutPixel( ximage: PXImage; x, y: LongInt; pixel: ULong ): LongInt;
      begin
        XPutPixel := ximage^.f.put_pixel( ximage, x, y, pixel );
      end;

    function XSubImage( ximage: PXImage; x, y: LongInt; width, height: DWord ): PXImage;
      begin
        XSubImage := ximage^.f.sub_image( ximage, x, y, width, height );
      end;

    function XAddPixel( ximage: PXImage; value: Long ): LongInt;
      begin
        XAddPixel := ximage^.f.add_pixel( ximage, value );
      end;

    function IsKeypadKey( _keysym: TKeySym ): Boolean;
      begin
        IsKeypadKey := ( _keysym >= XK_KP_Space ) and ( _keysym <= XK_KP_Equal );
      end;

    function IsPrivateKeypadKey( _keysym: TKeySym ): Boolean;
      begin
        IsPrivateKeypadKey := ( _keysym >= $11000000 ) and ( _keysym <= $1100FFFF );
      end;

    function IsCursorKey( _keysym: TKeySym ): Boolean;
      begin
        IsCursorKey := ( _keysym >= XK_Home ) and ( _keysym < XK_Select );
      end;

    function IsPFKey( _keysym: TKeySym ): Boolean;
      begin
        IsPFKey := ( _keysym >= XK_KP_F1 ) and ( _keysym <= XK_KP_F4 );
      end;

    function IsFunctionKey( _keysym: TKeySym ): Boolean;
      begin
        IsFunctionKey := ( _keysym >= XK_F1 ) and ( _keysym <= XK_F35 );
      end;

    function IsMiscFunctionKey( _keysym: TKeySym ): Boolean;
      begin
        IsMiscFunctionKey := ( _keysym >= XK_Select ) and ( _keysym <= XK_Break );
      end;

    function XUniqueContext: XContext;
      begin
{        XUniqueContext:=XContext(XrmUniqueQuark); }
        XUniqueContext := 0;
      end;

    function XStringToContext( _string: PChar ): XContext;
      begin
{        XStringToContext:=XContext(XrmStringToQuark(_string)); }
        XStringToContext := 0;
      end;

{$ifdef XUTIL_DEFINE_FUNCTIONS}

    function XDestroyImage( ximage: PXImage ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDestroyImage';

    function XGetPixel( ximage: PXImage; x, y: LongInt ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetPixel';

    function XPutPixel( ximage: PXImage; x, y: LongInt; pixel: ULong ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPutPixel';

    function XSubImage( ximage: PXImage; x, y: LongInt; width:, height: dword ): PXImage;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSubImage';

    function XAddPixel( ximage: PXImage; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAddPixel';

{$endif}

    Function XAllocClassHint: PXClassHint;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocClassHint';

    function XAllocIconSize: PXIconSize;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocIconSize';

    function XAllocSizeHints: PXSizeHints;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocSizeHints';

    function XAllocStandardColormap: PXStandardColormap;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocStandardColormap';

    function XAllocWMHints: PXWMHints;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XAllocWMHints';

    function XClipBox( R: Region; Rect_Return: PXRectangle ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XClipBox';

    function XCreateRegion: Region;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XCreateRegion';

    function XDefaultString: Pchar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDefaultString';

    function XDeleteContext( Display: PDisplay; Rid: XID; Context: XContext ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDeleteContext';

    function XDestroyRegion( R: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XDestroyRegion';

    function XEmptyRegion( R: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XEmptyRegion';

    function XEqualRegion( R1,R2: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XEqualRegion';

    function XFindContext( Display: PDisplay; Rid: XID; Context: XContext; Var Data_Return: XPointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XFindContext';

    function XGetClassHint( Display: PDisplay; W: Window; Var Class_Hints_Return: XClassHint ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetClassHint';

    function XGetIconSizes( Dispaly: PDisplay; W: Window; Var Size_List_Return: PXIconSize;
                            Var Count_Return :LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetIconSizes';

    function XGetNormalHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetNormalHints';

    function XGetRGBColormaps( Display: PDisplay; W: Window; Var Stdcmap_Return: PXStandardColormap;
                               Var Count_Return: LongInt; _Property: Atom ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetRGBColormaps';

    function XGetSizeHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints; _Property: Atom ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetSizeHints';

    function XGetStandardColormap( Display: PDisplay; W: Window;
                                   Var Colormap_Return: XStandardColormap; _Property: Atom ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetStandardColormap';

    function XGetTextProperty( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty; _Property: Atom ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetTextProperty';

    function XGetVisualInfo( Display: PDisplay; VInfo_Mask: Long; VInfo_Template: PXVisualInfo;
                             Var NItmes_Return: LongInt ): PXVisualInfo;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetVisualInfo';

    function XGetWMClientMachine( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMClientMachine';

    function XGetWMHints( Display: PDisplay; W: Window ): PXWMHints;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMHints';

    function XGetWMIconName( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMIconName';

    function XGetWMName( Display: PDisplay; W: Window; Var Text_Prop_Return: XTextProperty ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMName';

    function XGetWMNormalHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints;
                                Var Supplied_Return: Long ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMNormalHints';

    function XGetWMSizeHints( Display: PDisplay; W: Window; Var Hints_Return: XSizeHints;
                              Var Supplied_Return: Long; _Property: Atom ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetWMSizeHints';

    function XGetZoomHints( Display: PDisplay; W: Window; Var ZHints_Return: XSizeHints ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XGetZoomHints';

    function XIntersectRegion( SrA, SrB, Dr_Return: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XIntersectRegion';

    procedure XConvertCase( Sym: TKeySym; Var Lower, Upper: TKeySym );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XConvertCase';

    function XLookupString( Event_Struct: PXKeyEvent; Buffer_Return: Pchar; Bytes_Buffer: LongInt;
                            KeySym_Return: PKeySym; Status_In_Out: PXComposeStatus ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XLookupString';

    function XMatchVisualInfo( Display: PDisplay; Screen, Depth, _Class: LongInt; Var VInfo_Return: XVisualInfo ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XMatchVisualInfo';

    function XOffsetRegion( R: Region; Dx, Dy: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XOffsetRegion';

    function XPointInRegion( R: Region; X, Y: LongInt ): Bool;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPointInRegion';

    function XPolygonRegion( Points: PXPoint; N, Fill_Rule: LongInt ): Region;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XPolygonRegion';

    function XRectInRegion( R: Region; X, Y: LongInt; Width, Height: dword ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XRectInRegion';

    Function XSaveContext( Display: PDisplay; Rid: XID; Context: XContext; Data: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSaveContext';

    function XSetClassHint( Display: PDisplay; W: Window; Class_Hints: PXClassHint ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetClassHint';

    function XSetIconSizes( Display: PDisplay; W: Window; Size_List: PXIconSize; Count: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetIconSizes';

    function XSetNormalHints( Display: PDisplay; W: Window; Hints: PXSizeHints ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetNormalHints';

    procedure XSetRGBColormaps( Display: PDisplay; W: Window; Stdcmaps: PXStandardColormap;
                                Count: LongInt; _Property: Atom );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetRGBColormaps';

    function XSetSizeHints( Display: PDisplay; W: Window; Hints: PXSizeHints; _Property: Atom ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetSizeHints';

    Function XSetStandardProperties( Display: PDisplay; W: Window; Window_Name, Icon_Name: PChar; Icon_Pixmap: Pixmap;
                                     Var ArgV: PChar; ArgC: LongInt; Hints: PXSizeHints ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetStandardProperties';

    procedure XSetTextProperty( Display: PDisplay; W: Window; Text_Prop: PXTextProperty; _Property: Atom );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetTextProperty';

    procedure XSetWMClientMachine( Display: PDisplay; W: Window; Text_Prop: PXTextProperty );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMClientMachine';

    function XSetWMHints( Display: PDisplay; W: Window; WM_Hints: PXWMHints ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMHints';

    procedure XSetWMIconName( Display: PDisplay; W: Window; Text_Prop: PXTextProperty );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMIconName';

    procedure XSetWMName( Display: PDisplay; W: Window; Text_Prop: PXTextProperty );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMName';

    procedure XSetWMNormalHints( Display: PDisplay; W: Window; Hints: PXSizeHints );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMNormalHints';

    procedure XSetWMProperties( Display: PDisplay; W: Window; Window_Name, Icon_Name: PXTextProperty; Var ArgV: Pchar;
                                ArgC: LongInt; Normal_Hints: PXSizeHints; WM_Hints: PXWMHints; Class_Hints: PXClassHint );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMProperties';

    Procedure XmbSetWMProperties( Display: PDisplay; W: Window; Window_NAme, Icon_Name: PChar; Var ArgV: PChar;
                                  ArgC: LongInt; Normal_Hints: PXSizeHints; WM_Hints: PXWMHints; Class_Hints: PXClassHint );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbSetWMProperties';

    Procedure Xutf8SetWMProperties( Display: PDisplay; W: Window; Window_Name, Icon_Name: PChar; Var ArgV: PChar;
                                    ArgC: LongInt; Normal_Hints: PXSizeHints; WM_Hints: PXWMHints; Class_Hints: PXClassHint );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8SetWMProperties';

    procedure XSetWMSizeHints( Display: PDisplay; W: Window; Hints: PXSizeHints; _Property: Atom );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetWMSizeHints';

    function XSetRegion( Display: PDisplay; _GC: GC; R: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetRegion';

    procedure XSetStandardColormap( Display: PDisplay; W: Window; Colormap: PXStandardColormap; _Property: Atom );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetStandardColormap';

    function XSetZoomHints( Display: PDisplay; W: Window; ZHints: PXSizeHints ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSetZoomHints';

    function XShrinkRegion( R: Region; Dx, Dy: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XShrinkRegion';

    function XStringListToTextProperty( Var List: PChar; Count: LongInt; Var Text_Prop_Return: XTextProperty ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XStringListToTextProperty';

    function XSubtractRegion( SrA, SrB, Dr_Return: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XSubtractRegion';

    function XmbTextListToTextProperty( Display: PDisplay; Var List: PChar; Count: LongInt;
                                        Style: XICCEncodingStyle; Var Text_prop_return: XTextProperty ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbTextListToTextProperty';

    function XwcTextListToTextProperty( Display: PDisplay; Var List: PWChar_t; Count: LongInt;
                                        Style: XICCEncodingStyle; Var Text_prop_return: XTextProperty ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcTextListToTextProperty';

    function Xutf8TextListToTextProperty( Display: PDisplay; Var List: PChar; Count: LongInt;
                                          Style: XICCEncodingStyle; Var Text_prop_return: XTextProperty ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8TextListToTextProperty';

    procedure XwcFreeStringList( Var List: PWChar_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcFreeStringList';

    function XTextPropertyToStringList( Text_Prop: PXTextProperty; Var List_Return: PPchar;
                                        Var Count_Return: LongInt ): Status;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XTextPropertyToStringList';

    function XmbTextPropertyToTextList( Display: PDisplay; Text_prop: PXTextProperty;
                                        Var List_return: PPChar; Var Count_return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XmbTextPropertyToTextList';

    function XwcTextPropertyToTextList( Display: PDisplay; Text_prop: PXTextProperty;
                                        Var List_return: PPWChar_t; Var Count_return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XwcTextPropertyToTextList';

    function Xutf8TextPropertyToTextList( Display: PDisplay; Text_prop: PXTextProperty;
                                          Var List_return: PPChar; Var Count_return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'Xutf8TextPropertyToTextList';

    function XUnionRectWithRegion( Rectangle: PXRectangle; Src_Region, Dest_Region_Return: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnionRectWithRegion';

    function XUnionRegion( SrA, SrB, Dr_Return: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XUnionRegion';

    Function XWMGeometry( Display: PDisplay; Screen_Number: LongInt; User_Geometry, Default_Geometry: PChar;
                          Border_Width: DWord; Hints: PXSizeHints;
                          Var X_Return, Y_Return, Width_Return, Height_Return, Gravity_Return: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XWMGeometry';

    function XXorRegion( SrA, SrB, Dr_Return: Region ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external LibX name 'XXorRegion';

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure verifies all the
    structure sizes are correct.

***************************************)

    Procedure Initialize;
      Const
       {$IfDef CPU64}
        XSizeHints_Size = 80;
        XWMHints_Size = 56;
        XTextProperty_Size = 32;
        XClassHint_Size = 16;
        XComposeStatus_Size = 16;
        XVisualInfo_Size = 64;
        XStandardColormap_Size = 80;
       {$Else}
        XSizeHints_Size = 72;
        XWMHints_Size = 36;
        XTextProperty_Size = 16;
        XClassHint_Size = 8;
        XComposeStatus_Size = 8;
        XVisualInfo_Size = 40;
        XStandardColormap_Size = 40;
       {$EndIf} {CPU64}
        XIconSize_Size = 24;
      Begin
       { Check size of all structures here }
        If SizeOf( XSizeHints ) <> XSizeHints_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XSizeHints size is ', SizeOf( XSizeHints ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XWMHints ) <> XWMHints_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XWMHints size is ', SizeOf( XWMHints ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XTextProperty ) <> XTextProperty_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XTextProperty size is ', SizeOf( XTextProperty ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XIconSize ) <> XIconSize_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XIconSize size is ', SizeOf( XIconSize ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XClassHint ) <> XClassHint_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XClassHint size is ', SizeOf( XClassHint ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XComposeStatus ) <> XComposeStatus_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XComposeStatus size is ', SizeOf( XComposeStatus ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XVisualInfo ) <> XVisualInfo_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XVisualInfo size is ', SizeOf( XVisualInfo ) );
              RunError( Invalid_Size );
            End;
        If SizeOf( XStandardColormap ) <> XStandardColormap_Size
          then
            Begin
              WriteLn( 'Error in X_Util: XStandardColormap size is ', SizeOf( XStandardColormap ) );
              RunError( Invalid_Size );
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Initialize the unit.

***************************************)


  Begin
    Initialize;
  End.




