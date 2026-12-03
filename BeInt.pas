(*****************************************************************************

  Be Interface
    Unit version 1.1 {unfinished}

  This unit provides an interface to the Be Operating system.
    Free Pascal's version appears to be incomplete.

  How it works.
    Defines the external routines for the linker to use.

  Features:
    A port of the some of the interface files from BeOS

  Limitations:
    Not every routine has been tested properly.

  Notes:
    This translation was done manually as I ran into too many problems
      when I tried to write a translation program.
    I can't guarantee that the code was translated properly as I have very
      limited knowledge of C++
    Some of the problems that I encountered are like these...
      'void *itemname'
      can be translated into
        Var Itemname;
        or
        ItemName: Pointer;
    or take this example...
      'const char *itemname'
      can be translated into
        const Itemname: PChar;
        or
        ItemName PChar;
    And the list is endless.

  Warnings:
    Not completely tested.
    Integer size not yet determined, assuming 16 bits.

  Versions:
    1.0 - Original version - translated from the BeOS headers.
    1.1 - Updated unit for Heiku & Free Pascal versions 3+

  Copyright (portion) 1993-2000, all rights reserved
    BeOS Inc. { Note that Be Inc no longer exists }

  Compilers:
    Free Pascal versions 1.0.6+

  Systems:
    BeOS, Heiku(32).

*****************************************************************************)

Unit BeInt;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef FreePascal}
    {$Mode ObjFPC}  { Must be declared for the use of classes }
   {$EndIf} {FP}

   {$IfNDef FreePascal} {For debugging purposes only}
   {$IfNDef BeOS}
    This unit is not for this platform.
   {$EndIf} {BeOS}
   {$EndIf} {FP}

   { Note: I haven't tested the other platforms yet }
   {$Define Intel}   { This instructs the compiler to use the Intel code }
   {$UnDef PowerPC}  { This instructs the compiler to use the PowerPC code }

    Uses
      BeKernel;

    Const
      LinkLib = 'be.so';

{----------------}
{ My definitions }
{----------------}

    Type
      Int = LongInt;  {temp}
      Float = Single;
      Bool = LongBool;
      Long = LongInt;
      UChar = Byte;

{--------------------------------------}
{ Point.h - Copyright 1993-98, Be Inc. }
{--------------------------------------}

    Type
      BRect = Class;
      BPoint = Class
                public
                 X,
                 Y: Float;
                 Constructor BPoint; {inline}
                 Constructor BPoint( My_X, My_Y: Float ); {inline}
                 Constructor BPoint( Const Pt: BPoint ); {inline}
                 Function Assign( Const From: BPoint ): BPoint; { &/operator=} {inline}
                 Procedure _Set( My_X, My_Y: Float ); {inline}
                 Procedure ConstrainTo( Rect: BRect ); Cdecl;
                 Procedure PrintToStream; {const} Cdecl;
                { BPoint operator+(const BPoint&) const }
                { BPoint operator-(const BPoint&) const }
                { BPoint& operator+=(const BPoint&) }
                { BPoint& operator-=(const BPoint&) }
                { bool operator!=(const BPoint&) const }
                { bool operator==(const BPoint&) const }
               End;

{-------------------------------------}
{ Rect.h - copyright 1993-98, Be Inc. }
{-------------------------------------}

      BRect = Class
               public
                Left,
                Top,
                Right,
                Bottom: Float;
                Constructor BRect; {inline}
                Constructor BRect( Const R: BRect ); {inline}
                Constructor BRect( L, T, R, B: Float ); {inline}
                Constructor BRect( NewLeftTop, NewRightBottom: BPoint ); {inline}
                Function Assign( Const From: BRect ): BRect; { &operator=} {inline}
                Procedure _Set( L, T, R, B: Float ); {inline}
                Procedure PrintToStream; {const} Cdecl;
               { BPoint selectors }
                Function LeftTop: BPoint; {const} {inline}
                Function RightBottom: BPoint; {const} {inline}
                Function LeftBottom: BPoint; {const} {inline}
                Function RightTop: BPoint; {const} {inline}
               { BPoint setters }
                Procedure SetLeftTop( Const Data: BPoint ); Cdecl;
                Procedure SetRightBottom( Const Data: BPoint ); Cdecl;
                Procedure SetLeftBottom( Const Data: BPoint ); Cdecl;
                Procedure SetRightTop( Const Data: BPoint ); Cdecl;
               { transformation }
                Procedure InsetBy( Data: BPoint ); Cdecl;
                Procedure InsetBy( Dx, Dy: Float ); Cdecl;
                Procedure OffsetBy( Data: BPoint ); Cdecl;
                Procedure OffsetBy( Dx, Dy: Float ); Cdecl;
                Procedure OffsetTo( Data: BPoint ); Cdecl;
                Procedure OffsetTo( X, Y: Float ); Cdecl;
               { expression transformations }
                Function InsetBySelf( Data: BPoint ): BRect; { &} Cdecl;
                Function InsetBySelf( Dx, Dy: Float ): BRect; { &} Cdecl;
                Function InsetByCopy( Data: BPoint ): BRect; Cdecl;
                Function InsetByCopy( Dx, Dy: Float ): BRect; Cdecl;
                Function OffsetBySelf( Data: BPoint ): BRect; { &} Cdecl;
                Function OffsetBySelf( Dx, Dy: Float ): Brect; { &} Cdecl;
                Function OffsetByCopy( Data: BPoint ): BRect; Cdecl;
                Function OffsetByCopy( Dx, Dy: Float ): BRect; Cdecl;
                Function OffsetToSelf( Data: BPoint ): BRect; { &} Cdecl;
                Function OffsetToSelf( Dx, Dy: Float ): BRect; { &} Cdecl;
                Function OffsetToCopy( Data: BPoint ): BRect; Cdecl;
                Function OffsetToCopy( Dx, Dy: Float ): BRect; Cdecl;
               { comparison }
               { bool operator==(BRect) const }
               { bool operator!=(BRect) const }
               { intersection and union }
               { BRect operator&(BRect) const }
               { BRect operator|(BRect) const }
               { utilities }
                Function Intersects( R: BRect ): Bool; {const} Cdecl;
                Function IsValid: Bool; {const} {inline}
                Function Width: Float; {const} {inline}
                Function IntegerWidth: Int32; {const} {inline}
                Function Height: Float; {const} {inline}
                Function IntegerHeight: Int32; {const} {inline}
                Function Contains( Data: BPoint ): Bool; {const} Cdecl;
                Function Contains( Data: BRect ): Bool; {const} Cdecl;
              End;

{---------}
{ Point.h }
{---------}

    Var
     {$IfDef FreePascal}
      B_Origin: BPoint;
        external LinkLib name 'B_ORIGIN';
     {$Else}
      B_Origin: BPoint;
     {$EndIf}

{----------------------------------------}
{ Region.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Type
      Clipping_Rect = packed Record
                               Left,
                               Top,
                               Right,
                               Bottom: Int32;
                             End;
      BRegion = Class
                 public
                 {$IfDef FreePascal}
                  Procedure BRegion; Cdecl;
                  Procedure BRegion( Const Region: BRegion ); Cdecl;
                  Procedure BRegion( Const Rect: BRect ); Cdecl;
                  Procedure finishBRegion; virtual; Cdecl;
                 {$Else}
                  Constructor BRegion; Cdecl;
                  Constructor BRegion( Const Region: BRegion ); Cdecl;
                  Constructor BRegion( Const Rect: BRect ); Cdecl;
                  Destructor finishBRegion; virtual; Cdecl;
                 {$EndIf} {FP}
                  { BRegion &operator=(const BRegion &from) }
                  Function Frame: BRect; {const} Cdecl;
                  Function FrameInt: Clipping_Rect; {const} Cdecl;
                  Function RectAt( Index: Int32 ): BRect; Cdecl;
                  Function RectAtInt( Index: Int32 ): Clipping_Rect; Cdecl;
                  Function CountRects: Int32; Cdecl;
                  Procedure _Set( NewBounds: BRect ); Cdecl;
                  Procedure _Set( NewBounds: Clipping_Rect ); Cdecl;
                  Function Intersects( R: BRect ): Bool; {const} Cdecl;
                  Function Intersects( R: Clipping_Rect ): Bool; {const} Cdecl;
                  Function Contains( Pt: BPoint ): Bool; {const} Cdecl;
                  Function Contains( X, Y: Int32 ): Bool; {const} Cdecl;
                  Procedure PrintToStream; {const} Cdecl;
                  Procedure OffsetBy( Dh, Dv: Int32 ); Cdecl;
                  Procedure MakeEmpty; Cdecl;
                  Procedure Include( R: BRect ); Cdecl;
                  Procedure Include( R: Clipping_Rect ); Cdecl;
                  Procedure Include( Const Data1: BRegion ); Cdecl;
                  Procedure Exclude( R: BRect ); Cdecl;
                  Procedure Exclude( R: Clipping_Rect ); Cdecl;
                  Procedure Exclude( Const Data1: BRegion ); Cdecl;
                  Procedure IntersectWith( Const Data1: BRegion ); Cdecl;
                 private
                 { friend class BView }
                 { friend class BDirectWindow }
                 { friend void zero_region(BRegion *a_region) }
                 { friend void clear_region(BRegion *a_region) }
                 { friend void cleanup_region_1(BRegion *region_in) }
                 { friend void cleanup_region(BRegion *region_in) }
                 { friend void sort_rects(clipping_rect *rects, long count) }
                 { friend void sort_trans(long *lptr1, long *lptr2, long count) }
                 { friend void cleanup_region_horizontal(BRegion *region_in) }
                 { friend void copy_region(BRegion *src_region, BRegion *dst_region) }
                 { friend void copy_region_n(BRegion*, BRegion*, long) }
                 { friend void and_region_complex(BRegion*, BRegion*, BRegion*) }
                 { friend void and_region_1_to_n(BRegion*, BRegion*, BRegion*) }
                 { friend void and_region(BRegion*, BRegion*, BRegion*) }
                 { friend void append_region(BRegion*, BRegion*, BRegion*) }
                 { friend void r_or(long, long, BRegion*, BRegion*, BRegion*, long*, long *) }
                 { friend void or_region_complex(BRegion*, BRegion*, BRegion*) }
                 { friend void or_region_1_to_n(BRegion*, BRegion*, BRegion*) }
                 { friend void or_region_no_x(BRegion*, BRegion*, BRegion*) }
                 { friend void or_region(BRegion*, BRegion*, BRegion*) }
                 { friend void sub(long, long, BRegion*, BRegion*, BRegion*, long*, long*) }
                 { friend void sub_region_complex(BRegion*, BRegion*, BRegion*) }
                 { friend void r_sub(long , long, BRegion*, BRegion*, BRegion*, long*, long*) }
                 { friend void sub_region(BRegion*, BRegion*, BRegion*) }
                  Procedure _AddRect( R: Clipping_Rect ); Cdecl;
                  Procedure Set_Size( New_Size: LongInt ); Cdecl;
                  Function Find_Small_Bottom( Y1, Y2: LongInt; Var HInt, Where: LongInt ): LongInt; Cdecl;
                 private
                  Count,
                  Data_Size: LongInt;
                  Bound: Clipping_Rect;
                  Data: ^Clipping_Rect;
                End;

{-----------------------------------------}
{ Polygon.h - Copyright 1992-1998, Be Inc }
{-----------------------------------------}

    Type
      PBPoint = ^BPoint;
      BPolygon = Class
                  public
                  {$IfDef FreePascal}
                   Procedure BPolygon( Const PtArray: BPoint; NumPoints: Int32 ); Cdecl;
                   Procedure BPolygon; Cdecl;
                   Procedure BPolygon( Const Poly: BPolygon ); Cdecl;
                   Procedure finishBPolygon; virtual; Cdecl;
                  {$Else}
                   Constructor BPolygon( Const PtArray: BPoint; NumPoints: Int32 ); Cdecl;
                   Constructor BPolygon; Cdecl;
                   Constructor BPolygon( Const Poly: BPolygon ); Cdecl;
                   Destructor finishBPolygon; virtual; Cdecl;
                  {$EndIf} {FP}
                  { BPolygon &operator=(const BPolygon &from) }
                   Function Frame: BRect; {const} Cdecl;
                   Procedure AddPoints( Const PtArray: BPoint; NumPoints: Int32 ); Cdecl;
                   Function CountPoints: Int32; {const} Cdecl;
                   Procedure MapTo( SrcRect, DstRect: BRect ); Cdecl;
                   Procedure PrintToStream; {const} Cdecl;
                  private
                  { friend class BView }
                   Procedure Compute_Bounds; Cdecl;
                   Procedure Map_Pt( Var Data: BPoint; SrcRect, DstRect: BRect ); Cdecl;
                   Procedure Map_Rect( Var Data: BRect; SrcRect, DstRect: BRect ); Cdecl;
                  private
                   fBounds: BRect;
                   fCount: Int32;
                   fPts: PBPoint;
                 End;

{---------------------------------------------}
{ GraphicsDefs.h - Copyright 1992-98, Be Inc. }
{---------------------------------------------}

    Const
     { Enum color_space }
      B_No_Color_Space = 0; {byte in memory order, high bit first}
     { linear color space (little endian is the default) }
      B_RGB32 = $8;
      B_RGBA32 = $2008;
      B_RGB24 = $3;
      B_RGB16 = $5;
      B_RGB15 = $10;
      B_RGBA15 = $2010;
      B_CMAP8 = $4;
      B_GRAY8 = $2;
      B_GRAY1 = $1;
     { big endian version, when the encoding is not endianess independant }
      B_RGB32_Big = $1008;
      B_RGBA32_Big = $3008;
      B_RGB24_Big = $1003;
      B_RGB16_Big = $1005;
      B_RGB15_Big = $1010;
      B_RGBA15_Big = $3010;
     { little-endian declarations, for completness }
      B_RGB32_Little = B_RGB32;
      B_RGBA32_Little = B_RGBA32;
      B_RGB24_Little = B_RGB24;
      B_RGB16_Little = B_RGB16;
      B_RGB15_Little = B_RGB15;
      B_RGBA15_Little = B_RGBA15;
     { non linear color space -- note that these are here for exchange purposes;
       a BBitmap or BView may not necessarily support all these color spaces.
       Loss/Saturation points are Y 16-235 (absoulte); Cb/Cr 16-240 (center 128) }
      B_YCbCr422 = $4000;
      B_YCbCr411 = $4001;
      B_YCbCr444 = $4003;
      B_YCbCr420 = $4004;
     { Extrema points are Y 0 - 207 (absolute) U -91 - 91 (offset 128) V -127 - 127 (offset 128)
       note that YUV byte order is different from YCbCr
       USE YCbCr, not YUV, when that's what you mean! }
      B_YUV422 = $4020;
      B_YUV411 = $4021;
      B_YUV444 = $4023;
      B_YUV420 = $4024;
      B_YUV9 = $402C;
      B_YUV12 = $402D;
      B_UVL24 = $4030;
      B_UVL32 = $4031;
      B_UVLA32 = $6031;
      B_LAB24 = $4032;
      B_LAB32 = $4033;
      B_LABA32 = $6033;
     { red is at hue = 0 }
      B_HSI24 = $4040;
      B_HSI32 = $4041;
      B_HSIA32 = $6041;
      B_HSV24 = $4042;
      B_HSV32 = $4043;
      B_HSVA32 = $6043;
      B_HLS24 = $4044;
      B_HLS32 = $4045;
      B_HLSA32 = $6045;
      B_CMY24 = $C001;
      B_CMY32 = $C002;
      B_CMYA32 = $E002;
      B_CMYK32 = $C003;
     { compatibility declarations }
      B_Monochrome_1_Bit = B_Gray1;
      B_GrayScale_8_Bit = B_Gray8;
      B_Color_8_Bit = B_CMap8;
      B_RGB_32_Bit = B_RGB32;
      B_RGB_16_Bit = B_RGB15;
      B_BIG_RGB_32_Bit = B_RGB32_Big;
      B_BIG_RGB_16_Bit = B_RGB15_Big;
     { Find out whether a specific color space is supported by BBitmaps.
       Support_flags will be set to what kinds of support are available.
       If support_flags is set to 0, false will be returned. }
      B_Views_Support_Draw_Bitmap = 1;
      B_Bitmaps_Support_Attached_Views = 2;
     { enum buffer_orientation }
      B_Buffer_Top_To_Bottom = 0; {?unspecified} {temp}
      B_Buffer_Bottom_To_Top = Succ( B_Buffer_Top_To_Bottom );
     {enum buffer_layout}
      B_Buffer_NonInterleaved = 1;
     { enum drawing_mode }
      B_OP_Copy = 0;  {?Unspecified} {temp}
      B_OP_Over = Succ( B_Op_Copy );
      B_OP_Erase = Succ( B_Op_Over );
      B_OP_Invert = Succ( B_Op_Erase );
      B_OP_Add = Succ( B_Op_Invert );
      B_OP_Subtract = Succ( B_Op_Add );
      B_OP_Blend = Succ( B_Op_Subtract );
      B_OP_Min = Succ( B_Op_Blend );
      B_OP_Max = Succ( B_Op_Min );
      B_OP_Select = Succ( B_Op_Max );
      B_OP_Alpha = Succ( B_Op_Select );
     { enum source_alpha }
      B_Pixel_Alpha = 0;
      B_Constant_Alpha = 1;
     { enum alpha_function }
      B_Alpha_Overlay = 0;
      B_Alpha_Composite = 1;
     { enum }
      B_8_Bit_640x480 = $1;
      B_8_Bit_800x600 = $2;
      B_8_Bit_1024x768 = $4;
      B_8_Bit_1280x1024 = $8;
      B_8_Bit_1600x1200 = $10;
      B_16_Bit_640x480 = $20;
      B_16_Bit_800x600 = $40;
      B_16_Bit_1024x768 = $80;
      B_16_Bit_1280x1024 = $100;
      B_16_Bit_1600x1200 = $200;
      B_32_Bit_640x480 = $400;
      B_32_Bit_800x600 = $800;
      B_32_Bit_1024x768 = $1000;
      B_32_Bit_1280x1024 = $2000;
      B_32_Bit_1600x1200 = $4000;
      B_8_Bit_1152x900 = $8000;
      B_16_Bit_1152x900 = $10000;
      B_32_Bit_1152x900 = $20000;
      B_15_Bit_640x480 = $40000;
      B_15_Bit_800x600 = $80000;
      B_15_Bit_1024x768 = $100000;
      B_15_Bit_1280x1024 = $200000;
      B_15_Bit_1600x1200 = $400000;
      B_15_Bit_1152x900 = $800000;
     { do not use B_Fake_Device -- it will go away! }
      B_Fake_Device = $40000000;
      B_8_Bit_640x400 = $80000000;

    Type
      Pattern = packed Record
                         Data: packed array [ 1 .. 8 ] of UInt8;
                       End;
      Struct_Pattern = Pattern;
      RGB_Color = packed Record
                           Red,
                           Green,
                           Blue,
                           Alpha: Byte;
                         End;
      Color_Map = packed Record
                           Id: Int32;
                           Color_List: packed array [ 1.. 256 ] of RGB_Color;
                           Inversion_Map: packed array [ 1 .. 256 ] of UInt8;
                           Index_Map: packed array [ 1.. 32768 ] of UInt8;
                         End;
      Overlay_Rect_Limits = packed Record
                                     Horizontal_Alignment,
                                     Vertical_Alignment,
                                     Width_Alignment,
                                     Height_Alignment,
                                     Min_Width,
                                     Max_Width,
                                     Min_Height,
                                     Max_Height: UInt16;
                                     Reserved: packed array [ 1 .. 8 ] of UInt32;
                                   End;
      Overlay_Restrictions = packed Record
                                      Source,
                                      Destination: Overlay_Rect_Limits;
                                      Min_Width_Scale,
                                      Max_Width_Scale,
                                      Min_Height_Scale,
                                      Max_Height_Scale: Float;
                                      Reserved: packed array [ 1 .. 8 ] of UInt32;
                                    End;
      Screen_Id = packed Record
                           ID: Int32;
                         End;
      Color_Space = LongInt;
      Buffer_Orientation = LongInt;
      Buffer_Layout = LongInt;
      Drawing_Mode = LongInt;
      Source_Alpha = LongInt;
      Alpha_Function = LongInt;

    Var
     {$IfDef FreePascal}
      B_Solid_High: Pattern;
        external LinkLib name 'B_SOLID_HIGH';
      B_Mixed_Colors: Pattern;
        external  LinkLib name 'B_MIXED_COLORS';
      B_Solid_Low: Pattern;
        external LinkLib name 'B_SOLID_LOW';
      B_Transparent_Color: RGB_Color;
        external LinkLib name 'B_TRANSPARENT_COLOR';
      B_Transparent_Magic_CMap8: Byte;
        external LinkLib name 'B_TRANSPARENT_MAGIC_CMAP8';
      B_Transparent_Magic_RGBA15: Word;
        external LinkLib name 'B_TRANSPARENT_MAGIC_RGBA15';
      B_Transparent_Magic_RGBA15_Big: Word;
        external LinkLib name 'B_TRANSPARENT_MAGIC_RGBA15_BIG';
      B_Transparent_Magic_RGBA32: LongWord;
        external LinkLib name 'B_TRANSPARENT_MAGIC_RGBA32';
      B_Transparent_Magic_RGBA32_Big: LongWord;
        external LinkLib name 'B_TRANSPARENT_MAGIC_RGBA32_BIG';
      B_Transparent_8_Bit: Byte;
        external LinkLib name 'B_TRANSPARENT_8_BIT';
      B_Transparent_32_Bit: RGB_Color;
        external LinkLib name 'B_TRANSPARENT_32_BIT';
      B_Main_Screen_ID: Screen_Id;
        external LinkLib name 'B_MAIN_SCREEN_ID';
     {$Else}
      B_Solid_High: Pattern;
      B_Mixed_Colors: Pattern;
      B_Solid_Low: Pattern;
      B_Transparent_Color: RGB_Color;
      B_Transparent_Magic_CMap8: Byte;
      B_Transparent_Magic_RGBA15: Word;
      B_Transparent_Magic_RGBA15_Big: Word;
      B_Transparent_Magic_RGBA32: LongWord;
      B_Transparent_Magic_RGBA32_Big: LongWord;
      B_Transparent_8_Bit: Byte;
      B_Transparent_32_Bit: RGB_Color;
      B_Main_Screen_ID: Screen_Id;
     {$EndIf} {FP}

    Function Bitmaps_Support_Space( Space: Color_Space; Var Support_Flags: LongWord ): Bool; Cdecl;

     { "pixel_chunk" is the native increment from one pixel starting on an integral byte
       to the next. "row_alignment" is the native alignment for pixel scanline starts.
       "pixels_per_chunk" is the number of pixels in a pixel_chunk. For instance, B_GRAY1
       sets pixel_chunk to 1, row_alignment to 4 and pixels_per_chunk to 8, whereas
       B_RGB24 sets pixel_chunk to 3, row_alignment to 4 and pixels_per_chunk to 1. }

    Function Get_Pixel_Size_For( Space: Color_Space; Var Pixel_Chunk, Row_Alignment, Pixels_Per_Chunck: Size_T ): Status_T; Cdecl;

{---------------------------------------------}
{ InterfaceDefs.h - copyright 1992-98, Be Inc }
{---------------------------------------------}

    Const
      B_UTF8_Ellipsis = '$E2$80$A6';
      B_UTF8_Open_Quote = '$E2$80$9C';
      B_UTF8_Close_Quote = '$E2$80$9D';
      B_UTF8_CopyRight = '$C2$A9';
      B_UTF8_Registered = '$C2$AE';
      B_UTF8_TradeMark = '$E2$84$A2';
      B_UTF8_Smiling_Face = '$E2$98$BB';
      B_UTF8_Hiroshi = '$E5$BC$98';
     { Enum }
      B_BackSpace = $8;
      B_Return = $A;
      B_Enter = $A;
      B_Space = $20;
      B_Tab = $9;
      B_Escape = $1B;
      B_Substitute = $1A;
      B_Left_Arrow = $1C;
      B_Right_Arrow = $1D;
      B_Up_Arrow = $1E;
      B_Down_Arrow = $1F;
      B_Insert = $5;
      B_Delete = $7F;
      B_Home = $1;
      B_End = $4;
      B_Page_Up = $B;
      B_Page_Down = $C;
      B_Function_Key = $10;
     { enum }
      B_F1_Key = $2;
      B_F2_Key = $3;
      B_F3_Key = $4;
      B_F4_Key = $5;
      B_F5_Key = $6;
      B_F6_Key = $7;
      B_F7_Key = $8;
      B_F8_Key = $9;
      B_F9_Key = $A;
      B_F10_Key = $B;
      B_F11_Key = $C;
      B_F12_Key = $D;
      B_Print_Key = $E;
      B_Scroll_Key = $F;
      B_Pause_Key = $10;
     { enum border_style }
      B_Plain_Border = 0;
      B_Fancy_Border = 1;
      B_No_Border = 2;
     { enum orientation }
      B_Horizontal = 0;
      B_Vertical = 1;
     { enum Button_Width }
      B_Width_As_Usual = 0;
      B_Width_From_Widest = 1;
      B_Width_From_Label = 2;
     { enum join_mode }
      B_Round_Join = 0;
      B_Miter_Join = 1;
      B_Bevel_Join = 2;
      B_Butt_Join = 3;
      B_Square_Join = 4;
     { enum cap_mode }
      B_Round_Cap = B_Round_Join;
      B_Butt_Cap = B_Butt_Join;
      B_Square_Cap = B_Square_Join;
      B_Default_Miter_Limit: Float = 10;
     { enum alignment }
      B_Align_Left = 0;
      B_Align_Right = 1;
      B_Align_Center = 2;
     { enum vertical_alignment }
      B_Align_Top = $10;
      B_Align_Middle = $20;
      B_Align_Bottom = $30;
      B_Align_No_Verical = -1;
      B_Control_Table = $1;
      B_Option_Caps_Shift_Table = $2;
      B_Option_Caps_Table = $4;
      B_Option_Shift_Table = $8;
      B_Option_Table = $10;
      B_Caps_Shift_Table = $20;
      B_Caps_Table = $40;
      B_Shift_Table = $80;
      B_Normal_Table = $100;
      B_Shift_Key = $1;
      B_Command_Key = $2;
      B_Control_Key = $4;
      B_Caps_Lock = $8;
      B_Scroll_Lock = $10;
      B_Num_Lock = $20;
      B_Option_Key = $40;
      B_Menu_Key = $80;
      B_Left_Shift_Key = $100;
      B_Right_Shift_Key = $200;
      B_Left_Command_Key = $400;
      B_Right_Command_Key = $800;
      B_Left_Control_Key = $1000;
      B_Right_Control_Key = $2000;
      B_Left_Option_Key = $4000;
      B_Right_Option_Key = $8000;
     { enum bitmap_tiling }
      B_Tile_Bitmap_X = 1;
      B_Tile_Bitmap_Y = 2;
      B_Tile_Bitmap = 3;
     { enum overlay_options }
      B_Overlay_Filter_Horizontal = $10000;
      B_Overlay_Filter_Vertical = $20000;
      B_Overlay_Mirror = $40000;
      B_Overlay_Transfur_Channel = $80000;
     { enum mode_mouse }
      B_Normal_Mouse = 0;
      B_Focus_Follows_Mouse = 1;
      B_Warp_Mouse = 3;
      B_Instant_Warp_Mouse = 7;
     { enum color_which }
      B_Panel_Background_Color = 1;
      B_Menu_Background_Color = 2;
      B_Menu_Selection_Background_Color = 6;
      B_Menu_Item_Text_Color = 7;
      B_Menu_Selected_Item_Text_Color = 8;
      B_Window_Tab_Color = 3;
      B_Keyboard_Navigation_Color = 4;
      B_Desktop_Color = 5;
      B_Lighten_Max_Tint = 0.0;
      B_Lighten_2_Tint = 0.385;
      B_Lighten_1_Tint = 0.59;
      B_No_Tint = 1.0;
      B_Darken_1_Tint = 1.147;
      B_Darken_2_Tint = 1.295;
      B_Darken_3_Tint = 1.407;
      B_Darken_4_Tint = 1.555;
      B_Darken_Max_Tint = 2.0;
      B_Disable_Label_Tint = B_Darken_3_Tint;
      B_HighLight_Background_Tint = B_Darken_2_Tint;
      B_Disabled_Mark_Tint = B_Lighten_2_Tint;

    Type
      Border_Style = LongInt;
      Orientation = LongInt;
      Button_Width = LongInt;
      Join_Mode = LongInt;
      Cap_Mode = LongInt;
      Alignment = LongInt;
      Vertical_Alignment = LongInt;
      Bitmap_Tiling = LongInt;
      Overlay_Options = LongInt;
      Mode_Mouse = LongInt;
      Color_Which = LongInt;
      Key_Info = packed Record
                          Modifiers: UInt32;
                          Key_Stats: packed array [ 1 .. 16 ] of UInt8;
                        End;
      Key_Map = packed Record
                         Version,
                         Caps_Key,
                         Scroll_Key,
                         Num_Key,
                         Left_Shift_Key,
                         Right_Shift_Key,
                         Left_Command_Key,
                         Right_Command_Key,
                         Left_Control_Key,
                         Right_Control_Key,
                         Left_Option_Key,
                         Right_Option_Key,
                         Menu_Key,
                         Lock_Settings: LongWord;
                         Control_Map,
                         Option_Caps_Shift_Map,
                         Option_Caps_Map,
                         Option_Shift_Map,
                         Option_Map,
                         Caps_Shift_Map,
                         Caps_Map,
                         Shift_Map,
                         Normal_Map: packed array[ 1 .. 128 ] of LongInt;
                         Acute_Dead_Key,
                         Grave_Dead_Key,
                         CircumFlex_Dead_Key,
                         Dieresis_Dead_Key,
                         Tilde_Dead_Key: packed array[ 1 .. 32 ] of LongInt;
                         Acute_Tables,
                         Grave_Tables,
                         CircumFlex_Tables,
                         Dieresis_Tables,
                         Tilde_Tables: LongWord;
                       End;
      PKey_Map = ^Key_Map;
      Mouse_Map = packed Record
                           Left,
                           Right,
                           Middle: LongWord;
                         End;
      Scroll_Bar_Info = packed Record
                                 Proportional,
                                 Double_Arrows: Bool;
                                 Knob,
                                 Min_Knob_Size: LongInt;
                               End;

    Function Get_Deskbar_Frame( Var Frame: BRect ): Status_T; Cdecl;

    Function System_Colors: Color_Map; Cdecl;

    Function Set_Screen_Space( Index: LongInt; Res: LongWord; Stick: Bool ): Status_T; Cdecl;

    Function Get_Scroll_Bar_Info( Var Info: Scroll_bar_Info ): Status_T; Cdecl;

    Function Set_Scroll_Bar_Info( Var Info: Scroll_Bar_Info ): Status_T; Cdecl;

    Function Get_Mouse_Type( Var MType: LongInt ): Status_T; Cdecl;

    Function Set_Mouse_Type( MType: LongInt ): Status_T; Cdecl;

    Function Get_Mouse_Map( Var Map: Mouse_Map ): Status_T; Cdecl;

    Function Set_Mouse_Map( Var Map: Mouse_Map ): Status_T; Cdecl;

    Function Get_Click_Speed( Var Speed: BigTime_T ): Status_T; Cdecl;

    Function Set_Click_Speed( Speed: BigTime_T ): Status_T; Cdecl;

    Function Get_Mouse_Speed( Var Speed: Int32 ): Status_T; Cdecl;

    Function Set_Mouse_Speed( Speed: Int32 ): Status_T; Cdecl;

    Function Get_Mouse_Acceleration( Var Speed: Int32 ): Status_T; Cdecl;

    Function Set_Mouse_Acceleration( Speed: Int32 ): Status_T; Cdecl;

    Function Get_Key_Repeat_Rate( Var Rate: Int32 ): Status_T; Cdecl;

    Function Set_Key_Repeat_Rate( Rate: Int32 ): Status_T; Cdecl;

    Function Get_Key_Repeat_Delay( Var Delay: BigTime_T ): Status_T; Cdecl;

    Function Set_Key_Repeat_Delay( Delay: BigTime_T ): Status_T; Cdecl;

    Function Modifiers: LongWord; Cdecl;

    Function Get_Key_Info( Var Info: Key_Info ): Status_T; Cdecl;

    Procedure Get_Key_Map( Var Map: PKey_Map; Var KeyBuffer: PString ); Cdecl;

    Function Get_Keyboard_Id( Var Id: uInt16 ): Status_T; Cdecl;

    Procedure Get_Modifier_Key( Modifier, Key: LongWord ); Cdecl;

    Procedure Set_Keyboard_Locks( Modifiers: LongWord ); Cdecl;

    Function Keyboard_Navigation_Color: RGB_Color; Cdecl;

    Function Count_Workspaces: LongInt; Cdecl;

    Procedure Set_Workspace_Count( Count: LongInt ); Cdecl;

    Function Current_Workspace: LongInt; Cdecl;

    Procedure Activate_Workspace( Workspace: LongInt ); Cdecl;

    Function Idle_Time: BigTime_T; Cdecl;

    Procedure Run_Select_Printer_Panel; Cdecl;

    Procedure Run_Add_Printer_Panel; Cdecl;

    Procedure Run_Be_About; Cdecl;

    Procedure Set_Focus_Follows_Mouse( Follow: Bool ); Cdecl;

    Function Focus_Follows_Mouse: Bool; Cdecl;

    Procedure Set_Mouse_Mode( Mode: Mode_Mouse ); Cdecl;

    Function Mouse_Mode: Mode_Mouse; Cdecl;

    Function UI_Color( Which: Color_Which ): RGB_Color; CDecl;

    Function Tint_Color( Color: RGB_Color; Tint: Float ): RGB_Color; CDecl;

    Function _Init_Interface_Kit_: Status_T; CDecl;

{-----------------------------------------------------------------------------}

  Implementation

{-----------------------------------------------------------------------------}


{----------------}
{ GraphicsDefs.h }
{----------------}

    Function Bitmaps_Support_Space( Space: Color_Space; Var Support_Flags: LongWord ): Bool;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external LinkLib name 'bitmaps_support_space';

    Function Get_Pixel_Size_For( Space: Color_Space; Var Pixel_Chunk, Row_Alignment, Pixels_Per_Chunck: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_pixel_size_for';

{-----------------}
{ InterfaceDefs.h }
{-----------------}

    Function Get_Deskbar_Frame( Var Frame: BRect ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_deskbar_frame';

    Function System_Colors: Color_Map;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'system_colors';

    Function Set_Screen_Space( Index: LongInt; Res: LongWord; Stick: Bool ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_screen_space';

    Function Get_Scroll_Bar_Info( Var Info: Scroll_bar_Info ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_scroll_bar_info';

    Function Set_Scroll_Bar_Info( Var Info: Scroll_Bar_Info ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_scroll_bar_info';

    Function Get_Mouse_Type( Var MType: LongInt ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_mouse_type';

    Function Set_Mouse_Type( MType: LongInt ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_mouse_type';

    Function Get_Mouse_Map( Var Map: Mouse_Map ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_mouse_map';

    Function Set_Mouse_Map( Var Map: Mouse_Map ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_mouse_map';

    Function Get_Click_Speed( Var Speed: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_click_speed';

    Function Set_Click_Speed( Speed: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_click_speed';

    Function Get_Mouse_Speed( Var Speed: Int32 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_mouse_speed';

    Function Set_Mouse_Speed( Speed: Int32 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_mouse_speed';

    Function Get_Mouse_Acceleration( Var Speed: Int32 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_mouse_acceleration';

    Function Set_Mouse_Acceleration( Speed: Int32 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
       external LinkLib name 'set_mouse_acceleration';

    Function Get_Key_Repeat_Rate( Var Rate: Int32 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_key_repeat_rate';

    Function Set_Key_Repeat_Rate( Rate: Int32 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_key_repeat_rate';

    Function Get_Key_Repeat_Delay( Var Delay: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_key_repeat_delay';

    Function Set_Key_Repeat_Delay( Delay: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_key_repeat_delay';

    Function Modifiers: LongWord;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'modifiers';

    Function Get_Key_Info( Var Info: Key_Info ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_key_info';

    Procedure Get_Key_Map( Var Map: PKey_Map; Var KeyBuffer: PString );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_key_map';

    Function Get_Keyboard_Id( Var Id: uInt16 ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_keyboard_id';

    Procedure Get_Modifier_Key( Modifier, Key: LongWord );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_modifier_key';

    Procedure Set_Keyboard_Locks( Modifiers: LongWord );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_keyboard_locks';

    Function Keyboard_Navigation_Color: RGB_Color;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'keyboard_navigation_color';

    Function Count_Workspaces: LongInt;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'count_workspaces';

    Procedure Set_Workspace_Count( Count: LongInt );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_workspace_count';

    Function Current_Workspace: LongInt;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'current_workspace';

    Procedure Activate_Workspace( Workspace: LongInt );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'activate_workspace';

    Function Idle_Time: BigTime_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'idle_time';

    Procedure Run_Select_Printer_Panel;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'run_select_printer_panel';

    Procedure Run_Add_Printer_Panel;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'run_add_printer_panel';

    Procedure Run_Be_About;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'run_be_about';

    Procedure Set_Focus_Follows_Mouse( Follow: Bool );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_focus_follows_mouse';

    Function Focus_Follows_Mouse: Bool;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'focus_follows_mouse';

    Procedure Set_Mouse_Mode( Mode: Mode_Mouse );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_mouse_mode';

    Function Mouse_Mode: Mode_Mouse;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'mouse_mode';

    Function UI_Color( Which: Color_Which ): RGB_Color;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'ui_color';

    Function Tint_Color( Color: RGB_Color; Tint: Float ): RGB_Color;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'tint_color';

    Function _Init_Interface_Kit_: Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external 'C' name '_init_interface_kit_';

    Function Ceil( Value: Float ): LongInt;
      Var
        Hold: Float;
      Begin
        Hold := Frac( Value );
        If Hold = 0.0
          then
            Ceil := Trunc( Value )
          else
            Ceil := Trunc( Value + 1 );
      End;

{---------}
{ Point.h }
{---------}

    Constructor BPoint.BPoint;
      Begin
        X := 0; {self}
        Y := 0; {self}
      End;

    Constructor BPoint.BPoint( My_X, My_Y: Float );
      Begin
        X := My_X;
        Y := My_Y;
      End;

    Constructor BPoint.BPoint( Const Pt: BPoint );
      Begin
        X := Pt.X;
        Y := Pt.Y;
      End;

    Function BPoint.Assign( Const From: BPoint ): BPoint; { &operator=}
      Begin
        X := From.X;
        Y := From.Y;
        Assign := Self;
      End;

    Procedure BPoint._Set( My_X, My_Y: Float );
      Begin
        X := My_X;
        Y := My_Y;
      End;

    Procedure BPoint.ConstrainTo( Rect: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPoint$$ConstrainTo';

    Procedure BPoint.PrintToStream;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPoint$$PrintToStream';

{--------}
{ Rect.h }
{--------}

    Function BRect.LeftTop: BPoint;
      Begin
       { return(*((const BPoint*)&left)) }
        LeftTop.X := Left;
        LeftTop.Y := Top;
      End;

    Function BRect.RightBottom: BPoint;
      Begin
       { return(*((const BPoint*)&right)) }
        RightBottom.X := Right;
        RightBottom.Y := Bottom;
      End;

    Function BRect.LeftBottom: BPoint;
      Begin
       { return(BPoint(left, bottom)) }
        LeftBottom.X := Left;
        LeftBottom.Y := Bottom;
      End;

    Function BRect.RightTop: BPoint;
      Begin
       { return(BPoint(right, top)) }
        RightTop.X := Right;
        RightTop.Y := Top;
      End;

    Constructor BRect.BRect;
      Begin
        Top := 0;
        Left := 0;
        Bottom := -1;
        Right := -1;
      End;

    Constructor BRect.BRect( Const R: BRect );
      Begin
        Left := R.Left;
        Top := R.Top;
        Right := R.Right;
        Bottom := R.Bottom;
      End;

    Constructor BRect.BRect( L, T, R, B: Float );
      Begin
        Left := L;
        Top := T;
        Right := R;
        Bottom := B;
      End;

    Constructor BRect.BRect( NewLeftTop, NewRightBottom: BPoint );
      Begin
        Left := NewLeftTop.X;
        Top := NewLeftTop.Y;
        Right := NewRightBottom.X;
        Bottom := NewRightBottom.Y;
      End;

    Function BRect.Assign( Const From: BRect ): BRect; { &operator=}
      Begin
        Left := From.Left;
        Top := From.Top;
        Right := From.Right;
        Bottom := From.Bottom;
        Assign := Self;
      End;

    Procedure BRect._Set( L, T, R, B: Float );
      Begin
        Left := L;
        Top := T;
        Right := R;
        Bottom := B;
      End;

    Function BRect.IsValid: Bool;
      Begin
        IsValid := ( Left <= Right ) and ( Top <= Bottom );
      End;

    Function BRect.IntegerWidth: Int32;
      Begin
        IntegerWidth := Ceil( Right - Left );
      End;

    Function BRect.Width: Float;
      Begin
        Width := Right - Left;
      End;

    Function BRect.IntegerHeight: Int32;
      Begin
        IntegerHeight := Ceil( Bottom - Top );
      End;

    Function BRect.Height: Float;
      Begin
        Height := Bottom - Top;
      End;

    Procedure BRect.PrintToStream;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$PrintToStream';

    Procedure BRect.SetLeftTop( Const Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$SetLeftTop';

    Procedure BRect.SetRightBottom( Const Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$SetRightBottom';

    Procedure BRect.SetLeftBottom( Const Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$SetLeftBottom';

    Procedure BRect.SetRightTop( Const Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$SetRightTop';

    Procedure BRect.InsetBy( Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$InsetBy';

    Procedure BRect.InsetBy( Dx, Dy: Float );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$InsetBy';

    Procedure BRect.OffsetBy( Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetBy';

    Procedure BRect.OffsetBy( Dx, Dy: Float );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetBy';

    Procedure BRect.OffsetTo( Data: BPoint );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetTo';

    Procedure BRect.OffsetTo( X, Y: Float );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetTo';

    Function BRect.InsetBySelf( Data: BPoint ): BRect; { &}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$InsetBySelf';

    Function BRect.InsetBySelf( Dx, Dy: Float ): BRect; { &}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$InsetBySelf';

    Function BRect.InsetByCopy( Data: BPoint ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$InsetByCopy';

    Function BRect.InsetByCopy( Dx, Dy: Float ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$InsetByCopy';

    Function BRect.OffsetBySelf( Data: BPoint ): BRect; { &}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetBySelf';

    Function BRect.OffsetBySelf( Dx, Dy: Float ): Brect; { &}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetBySelf';

    Function BRect.OffsetByCopy( Data: BPoint ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetByCopy';

    Function BRect.OffsetByCopy( Dx, Dy: Float ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetByCopy';

    Function BRect.OffsetToSelf( Data: BPoint ): BRect; { &}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetToSelf';

    Function BRect.OffsetToSelf( Dx, Dy: Float ): BRect; { &}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetToSelf';

    Function BRect.OffsetToCopy( Data: BPoint ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$OffsetToCopy';

    Function BRect.OffsetToCopy( Dx, Dy: Float ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
     external LinkLib name 'BRect$$InsetToCopy';

    Function BRect.Intersects( R: BRect ): Bool;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$Intersects';

    Function BRect.Contains( Data: BPoint ): Bool;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$Contains';

    Function BRect.Contains( Data: BRect ): Bool;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRect$$Contains';

{----------}
{ Region.h }
{----------}

{$IfDef FreePascal}

    Procedure BRegion.BRegion;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$BRegion';

    Procedure BRegion.BRegion( Const Region: BRegion );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$BRegion';

    Procedure BRegion.BRegion( Const Rect: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$BRegion';

    Procedure BRegion.finishBRegion;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$~BRegion';

{$Else}

    Constructor BRegion.BRegion;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$BRegion';

    Constructor BRegion.BRegion( Const Region: BRegion );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$BRegion';

    Constructor BRegion.BRegion( Const Rect: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$BRegion';

    Destructor BRegion.finishBRegion;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$~BRegion';

{$EndIf} {FP}

    Function BRegion.Frame: BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Frame';

    Function BRegion.FrameInt: Clipping_Rect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$FrameInt';

    Function BRegion.RectAt( Index: Int32 ): BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$RectAt';

    Function BRegion.RectAtInt( Index: Int32 ): Clipping_Rect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$RectAtInt';

    Function BRegion.CountRects: Int32;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$CountRects';

    Procedure BRegion._Set( NewBounds: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Set';

    Procedure BRegion._Set( NewBounds: Clipping_Rect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Set';

    Function BRegion.Intersects( R: BRect ): Bool;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Intersects';

    Function BRegion.Intersects( R: Clipping_Rect ): Bool;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Intersects';

    Function BRegion.Contains( Pt: BPoint ): Bool; {const}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Contains';

    Function BRegion.Contains( X, Y: Int32 ): Bool; {const}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Contains';

    Procedure BRegion.PrintToStream; {const}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$PrintToStream';

    Procedure BRegion.OffsetBy( Dh, Dv: Int32 );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$OffsetBy';

    Procedure BRegion.MakeEmpty;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$MakeEmpty';

    Procedure BRegion.Include( R: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Include';

    Procedure BRegion.Include( R: Clipping_Rect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Include';

    Procedure BRegion.Include( Const Data1: BRegion );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Include';

    Procedure BRegion.Exclude( R: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Exclude';

    Procedure BRegion.Exclude( R: Clipping_Rect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Exclude';

    Procedure BRegion.Exclude( Const Data1: BRegion );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Exclude';

    Procedure BRegion.IntersectWith( Const Data1: BRegion );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$IntersectWith';

    Procedure BRegion._AddRect( R: Clipping_Rect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$_AddRect';

    Procedure BRegion.Set_Size( New_Size: LongInt );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Set_Size';

    Function BRegion.Find_Small_Bottom( Y1, Y2: LongInt; Var HInt, Where: LongInt ): LongInt;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BRegion$$Find_Small_Bottom';

{-----------}
{ Polygon.h }
{-----------}

    Procedure BPolygon.BPolygon( Const PtArray: BPoint; NumPoints: Int32 );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$BPolygon';

    Procedure BPolygon.BPolygon;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$BPolygon';

    Procedure BPolygon.BPolygon( Const Poly: BPolygon );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$BPolygon';

    Procedure BPolygon.finishBPolygon;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$~BPolygon';

    Function BPolygon.Frame: BRect;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$Frame';

    Procedure BPolygon.AddPoints( Const PtArray: BPoint; NumPoints: Int32 );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$AddPoints';

    Function BPolygon.CountPoints: Int32; {const}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$CountPoints';

    Procedure BPolygon.MapTo( SrcRect, DstRect: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$MapTo';

    Procedure BPolygon.PrintToStream; {const}
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$PrintToStream';

    Procedure BPolygon.Compute_Bounds;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$compute_bounds';

    Procedure BPolygon.Map_Pt( Var Data: BPoint; SrcRect, DstRect: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$map_pt';

    Procedure BPolygon.Map_Rect( Var Data: BRect; SrcRect, DstRect: BRect );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'BPolygon$$map_rect';

{-----------------------------------------------------------------------------}

  End.


