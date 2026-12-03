(*****************************************************************************

  Shades True Color
    Unit version 2.35

  This unit holds special routines designed to rapidly draw images on a
    Z_buffered image plane.

  This unit was seperated from the panel unit so that it and the sphere unit
    could share these variables and functions.

  Versions:
    1.00 - original version.
    1.10 - Altered to support alpha channels.
    2.00 - Added additional color routine
    2.10 - Updated code to support Free Pascal compiler.
    2.20 - Updated code to use Trace unit and fixed other bugs.
    2.30 - Updated code for Delphi and Windows64.
    2.31 - Updated code for tracing.
    2.32 - revised code for more speed.
    2.33 - Added Arm 32-bit assembler code.
    2.34 - Updated AMD-64 bit code.
    2.35 - Added Arm 64-bit assembler code.

  Notes:
    Due to the lack of Packed Integer division instructions, doing a partially
    parallel version of Internal_Figure_Shade, while possible, takes far more
    instructions (and too much time) than any serial version.

  Authors:
    Paul Renaud - 2015-2024

  Dedication
    To the memory of St. Wenceslaus.

  Compilers
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64-untested), Intel(32/64)
    Windows (32/64)

  This software is free; you can redistribute it and/or modify it under the
  terms of the GNU General Public License as published by the Free Software
  Foundation; either version 2 of the License, or (at your option) any later
  version.

  This software is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit ShadesT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImagesT,
      ImgCoreT,
      MiscBase;

(***************************************

  Function:  Internal figure shade.

    This function returns a color that
    cooresponds to the current color and
    the far color related to the given
    depth value.

***************************************)

    Function Internal_Figure_Shade( Current_Color, Far_Color: Image_Element; Depth: Word_Type ): Image_Element;

(***************************************

  Function:  Internal calculate shade.

    This function returns a color that
    cooresponds to the current color at
    the given shade level.

***************************************)

    Function Internal_Calculate_Shade( Color: Image_Element; Shade: Byte ): Image_Element;

(***************************************

  Function:  Internal calculate color.

    This function returns a color that
    cooresponds to the current color at
    the given color level.

***************************************)

    Function Internal_Calculate_Color( Color, Shades: Image_Element ): Image_Element;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This generates faster code }
    {$UnDef Optimize}
    {$Define Optimize}

   { This generates alternative code turning a 128 bit division into a faster 64 bit division }
    {$UnDef Faster}
    {$Define Faster}

   { This generates alternative faster Arm64 assembler code }
    {$UnDef Faster2}
    {$Define Faster2}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal figure shade.

    As previously defined.

***************************************)

    Function Internal_Figure_Shade( Current_Color, Far_Color: Image_Element; Depth: Word_Type ): Image_Element;
      Const
        Title = 'Internal_Figure_Shade';
      Var
        Far_Color1: LongInt absolute Far_Color;
        Current_Color1: LongInt absolute Current_Color;
       {$IfDef Optimize}
       {$IfDef Arm}
        ODepth,
        New_Depth: Int64;
       {$Else}
        New_Depth: LongInt;
        Hold_Low,
        Hold_High: Word_Type;
       {$EndIf} {Arm}
       {$Else}
        FDepth,
        New_Depth: Double;
        New_Red,
        New_Blue,
        New_Green: Integer_Type;
        Red,
        Blue,
        Green,
        Alpha,
        Far_Red,
        Far_Blue,
        Far_Green,
        Far_Alpha: Byte;
       {$EndIf} {Optimize}
        Pixel: Image_Element;
        Pixel1: LongInt absolute Pixel;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
          MovSXD R8, Depth
         { New_Depth := $7FFFFFFF - Depth }
          Mov RCx, $7FFFFFFF
          Mov RBx, RCx
          Sub RCx, R8
         { Pixel.Red := ( ( Far_Color.Red * Depth ) + ( Current_Color.Red * New_Depth ) ) div $7FFFFFFF }
          MovZX R9, Far_Color.Red
          MovZX RAx, Current_Color.Red
          IMul R9, R8
          IMul RCx
          Add RAx, R9
         {$IfDef Faster}
          Mov RDx, RAx
          SAR RDx, 32
          IDiv EBx
         {$Else}
          CQO
          IDiv RBx
         {$EndIf}
          Mov Pixel.Red, Al
         { Pixel.Blue := ( ( Far_Color.Blue * Depth ) + ( Current_Color.Blue * New_Depth ) ) div $7FFFFFFF }
          MovZX R9, Far_Color.Blue
          MovZX RAx, Current_Color.Blue
          IMul R9, R8
          IMul RCx
          Add RAx, R9
         {$IfDef Faster}
          Mov RDx, RAx
          SAR RDx, 32
          IDiv EBx
         {$Else}
          CQO
          IDiv RBx
         {$EndIf}
          Mov Pixel.Blue, Al
         { Pixel.Green := ( ( Far_Color.Green * Depth ) + ( Current_Color.Green * New_Depth ) ) div $7FFFFFFF }
          MovZX R9, Far_Color.Green
          MovZX RAx, Current_Color.Green
          IMul R9, R8
          IMul RCx
          Add RAx, R9
         {$IfDef Faster}
          Mov RDx, RAx
          SAR RDx, 32
          IDiv EBx
         {$Else}
          CQO
          IDiv RBx
         {$EndIf}
         { Pixel.Alpha := Current_Color.Alpha }
          Mov Cl, Current_Color.Alpha
          Mov Pixel.Green, Al
          Mov Pixel.Alpha, Cl
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'R8', 'R9' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Depth := $7FFFFFFF - Depth }
          Mov ECx, $7FFFFFFF
          LEA ESi, Far_Color
          Mov EBx, ECx
          Sub ECx, Depth
          LEA EDi, Current_Color
         { Pixel.Red := ( ( Far_Color.Red * Depth ) + ( Current_Color.Red * New_Depth ) ) div $7FFFFFFF }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Red
          IMul dword ptr Depth
          Mov Hold_Low, EAx
          Mov Hold_High, EDx
          MovZX EAx, byte ptr [ EDi ].Image_Element.Red
          IMul ECx
          Add EAx, Hold_Low
          AdC EDx, Hold_High
          IDiv EBx
          Mov Pixel.Image_Element.Red, Al
         { Pixel.Blue := ( ( Far_Color.Blue * Depth ) + ( Current_Color.Blue * New_Depth ) ) div $7FFFFFFF }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Blue
          IMul dword ptr Depth
          Mov Hold_Low, EAx
          Mov Hold_High, EDx
          MovZX EAx, byte ptr [ EDi ].Image_Element.Blue
          IMul ECx
          Add EAx, Hold_Low
          AdC EDx, Hold_High
          IDiv EBx
          Mov Pixel.Image_Element.Blue, Al
         { Pixel.Green := ( ( Far_Color.Green * Depth ) + ( Current_Color.Green * New_Depth ) ) div $7FFFFFFF }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Green
          IMul dword ptr Depth
          Mov Hold_Low, EAx
          Mov Hold_High, EDx
          MovZX EAx, byte ptr [ EDi ].Image_Element.Green
          IMul ECx
         { Pixel.Alpha := Current_Color.Alpha }
          Add EAx, Hold_Low
          AdC EDx, Hold_High
          IDiv EBx
          Mov Cl, [ EDi ].Image_Element.Alpha
          Mov Pixel.Image_Element.Green, Al
          Mov Pixel.Image_Element.Alpha, Cl
        End;
       {$Else}
        Asm
          PushAD
         { New_Depth := $7FFFFFFF - Depth }
          Mov ECx, $7FFFFFFF
          LEA ESi, Far_Color
          Mov EBx, ECx
          Sub ECx, Depth
          LEA EDi, Current_Color
         { Pixel.Red := ( ( Far_Color.Red * Depth ) + ( Current_Color.Red * New_Depth ) ) div $7FFFFFFF }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Red
          IMul dword ptr Depth
          Mov Hold_Low, EAx
          Mov Hold_High, EDx
          MovZX EAx, byte ptr [ EDi ].Image_Element.Red
          IMul ECx
          Add EAx, Hold_Low
          AdC EDx, Hold_High
          IDiv EBx
          Mov Pixel.Red, Al
         { Pixel.Blue := ( ( Far_Color.Blue * Depth ) + ( Current_Color.Blue * New_Depth ) ) div $7FFFFFFF }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Blue
          IMul dword ptr Depth
          Mov Hold_Low, EAx
          Mov Hold_High, EDx
          MovZX EAx, byte ptr [ EDi ].Image_Element.Blue
          IMul ECx
          Add EAx, Hold_Low
          AdC EDx, Hold_High
          IDiv EBx
          Mov Pixel.Blue, Al
         { Pixel.Green := ( ( Far_Color.Green * Depth ) + ( Current_Color.Green * New_Depth ) ) div $7FFFFFFF }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Green
          IMul dword ptr Depth
          Mov Hold_Low, EAx
          Mov Hold_High, EDx
          MovZX EAx, byte ptr [ EDi ].Image_Element.Green
          IMul ECx
         { Pixel.Alpha := Current_Color.Alpha }
          Mov Cl, [ EDi ].Image_Element.Alpha
          Add EAx, Hold_Low
          AdC EDx, Hold_High
          IDiv EBx
          Mov Pixel.Alpha, Cl
          Mov Pixel.Green, Al
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
       { We must force the compiler to use 64-bit integers to get correct results }
        ODepth := Depth;
        New_Depth := $7FFFFFFF - Depth;
        Pixel.Alpha := Current_Color.Alpha;
        Pixel.Red := byte( ( ( Far_Color.Red * ODepth ) + ( Current_Color.Red * New_Depth ) ) div $7FFFFFFF );
        Pixel.Blue := byte( ( ( Far_Color.Blue * ODepth ) + ( Current_Color.Blue * New_Depth ) ) div $7FFFFFFF );
        Pixel.Green := byte( ( ( Far_Color.Green * ODepth ) + ( Current_Color.Green * New_Depth ) ) div $7FFFFFFF );
       {$Else}
       {$IfDef Arm64}
        ODepth := $7FFFFFFF;
        Asm
         (* New_Depth := $7FFFFFFF - Depth *)
          LdR X0, ODepth
          LdR W1, Depth
         (* Pixel.Red := byte( ( ( Far_Color.Red * Depth ) + ( Current_Color.Red * NDepth ) ) div $7FFFFFFF ) *)
          LdRB W3, Far_Color.Red
         (* Pixel.Blue := byte( ( ( Far_Color.Blue * Depth ) + ( Current_Color.Blue * NDepth ) ) div $7FFFFFFF ) *)
          LdRB W4, Far_Color.Blue
         (* Pixel.Green := byte( ( ( Far_Color.Green * Depth ) + ( Current_Color.Green * NDepth ) ) div $7FFFFFFF ) *)
          LdRB W5, Far_Color.Green
          LdRB W6, Current_Color.Red
          LdRB W7, Current_Color.Blue
          LdRB W8, Current_Color.Green
         (* Pixel.Alpha := Current_Color.Alpha *)
          LdRB W9, Current_Color.Alpha
          Sub X2, X0, X1
          UMulL X3, W3, W1
          UMulL X4, W4, W1
          UMulL X5, W5, W1
          MAdd X3, X6, X2, X3
          MAdd X4, X7, X2, X4
          MAdd X5, X8, X2, X5
          SDiv X3, X3, X0
          SDiv X4, X4, X0
          SDiv X5, X5, X0
          StRB W3, Pixel.Red
          StRB W4, Pixel.Blue
          StRB W5, Pixel.Green
          StRB W9, Pixel.Alpha
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
       {$Else}
        New_Depth := $7FFFFFFF - Depth;
        Pixel.Alpha := Current_Color.Alpha;
        Pixel.Red := byte( ( ( Far_Color.Red * Depth ) + ( Current_Color.Red * New_Depth ) ) div $7FFFFFFF );
        Pixel.Blue := byte( ( ( Far_Color.Blue * Depth ) + ( Current_Color.Blue * New_Depth ) ) div $7FFFFFFF );
        Pixel.Green := byte( ( ( Far_Color.Green * Depth ) + ( Current_Color.Green * New_Depth ) ) div $7FFFFFFF );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Seperate_Color( Far_Color1, Far_Red, Far_Blue, Far_Green, Far_Alpha );
        Seperate_Color( Current_Color1, Red, Blue, Green, Alpha );
        FDepth := Abs( Depth / 2147483647 );
        New_Depth := 1.0 - FDepth;
        New_Red := Trunc( ( Far_Red * Depth ) + ( Red * New_Depth ) );
        New_Blue := Trunc( ( Far_Blue * Depth ) + ( Blue * New_Depth ) );
        New_Green := Trunc( ( Far_Green * Depth ) + ( Green * New_Depth ) );
        Pixel1 := Internal_Map_Color( Byte( New_Red ), Byte( New_Blue ), Byte( New_Green ), Alpha );
       {$EndIf} {Optimize}
       { Set the return value }
        Internal_Figure_Shade := Pixel;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal calculate shade.

    As previously defined.

***************************************)

    Function Internal_Calculate_Shade( Color: Image_Element; Shade: Byte ): Image_Element;
      Const
        Title = 'Internal_Calculate_Shade';
      Var
        Color1: LongInt absolute Color;
        Pixel: Image_Element;
        Pixel1: LongInt absolute Pixel;
       {$IfNDef Optimize}
        Red,
        Blue,
        Green,
        Alpha: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        Seperate_Color( Color1, Red, Blue, Green, Alpha );
        Red := ( Red * Shade ) shr 8;
        Blue := ( Blue * Shade ) shr 8;
        Green := ( Green * Shade ) shr 8;
        Pixel1 := Internal_Map_Color( Red, Blue, Green, Alpha );
       {$Else}
       {$IfDef AMD64}
        Asm
         { Pixel.Red := ( Color.Red * Shade ) shr 8 }
         { Pixel.Blue := ( Color.Blue * Shade ) shr 8 }
         { Pixel.Green := ( Color.Green * Shade ) shr 8 }
          MovZX EAx, byte ptr Shade
          PMovZXBD Xmm0, Color
          MovD Xmm1, EAx
         { Pixel.Alpha := Color.Alpha }
          Mov Al, Color.Alpha
          PShufD Xmm1, Xmm1, 0
          PMulLD Xmm0, Xmm1
          Mov Pixel.Alpha, Al
          PExtrB Pixel.Blue, Xmm0, Blue_Byte
          PExtrB Pixel.Green, Xmm0, Green_byte
          PExtrB Pixel.Red, Xmm0, Red_Byte
        End [ 'RAx', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          LEA ESi, Color
          Mov Cl, Shade
         { Pixel.Red := ( Color.Red * Shade ) shr 8 }
          Mov Al, [ ESi ].Image_Element.Red
          Mul Cl
          Mov Pixel.Image_Element.Red, Ah
         { Pixel.Blue := ( Color.Blue * Shade ) shr 8 }
          Mov Al, [ ESi ].Image_Element.Blue
          Mul Cl
          Mov Pixel.Image_Element.Blue, Ah
         { Pixel.Green := ( Color.Green * Shade ) shr 8 }
          Mov Al, [ ESi ].Image_Element.Green
          Mul Cl
          Mov Pixel.Image_Element.Green, Ah
         { Pixel.Alpha := Color.Alpha }
          Mov Al, [ ESi ].Image_Element.Alpha
          Mov Pixel.Image_Element.Alpha, Al
        End;
       {$Else}
        Asm
          Push EAx
          Push ECx
          Push EDx
          Mov Cl, Shade
         { Pixel.Red := ( Color.Red * Shade ) shr 8 }
          Mov Al, Color.Red
          Mul Cl
          Mov Pixel.Red, Ah
         { Pixel.Blue := ( Color.Blue * Shade ) shr 8 }
          Mov Al, Color.Blue
          Mul Cl
          Mov Pixel.Blue, Ah
         { Pixel.Green := ( Color.Green * Shade ) shr 8 }
          Mov Al, Color.Green
          Mul Cl
         { Pixel.Alpha := Color.Alpha }
          Mov Cl, Color.Alpha
          Mov Pixel.Green, Ah
          Mov Pixel.Alpha, Cl
          Pop EDx
          Pop ECx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRB R0, Shade
          LdRB R1, Color.Red
          LdRB R2, Color.Blue
          LdRB R3, Color.Green
          LdRB R4, Color.Alpha
          Mul R1, R1, R0
          Mul R2, R2, R0
          Mul R3, R3, R0
          LSR R1, R1, #8
          LSR R2, R2, #8
          LSR R3, R3, #8
          StRB R1, Pixel.Red
          StRB R2, Pixel.Blue
          StRB R3, Pixel.Green
          StRB R4, Pixel.Alpha
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef Faster2}
        Asm
          LdRB W0, Shade
          LdR S0, Color
         {$IfDef Neon}
          Dup V1.8B, W0
          LdRB W1, Color.Alpha
          UMulL V0.8H, V0.8B, V1.8B
          ShRN V0.8B, V0.8H, #8
         {$Else}
          .Long 0x0E010C01  (* Dup V1.8B,W0 *)
          LdRB W1, Color.Alpha
          .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
          .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
         {$EndIf}
          StR S0, Pixel
          StRB W1, Pixel.Alpha
        End [ 'W0', 'W1', 'S0', 'Q0', 'Q1' ];
       {$Else}
        Asm
          LdRB W0, Shade
          LdRB W1, Color.Red
          LdRB W2, Color.Blue
          LdRB W3, Color.Green
          LdRB W4, Color.Alpha
          UMulL X1, W1, W0
          UMulL X2, W2, W0
          UMulL X3, W3, W0
          LSR X1, X1, #8
          LSR X2, X2, #8
          LSR X3, X3, #8
          StRB W1, Pixel.Red
          StRB W2, Pixel.Blue
          StRB W3, Pixel.Green
          StRB W4, Pixel.Alpha
        End [ 'W0', 'X1', 'X2', 'X3', 'W4' ];
       {$EndIf} {Faster2}
       {$Else}
        Pixel.Red := ( Color.Red * Shade ) shr 8;
        Pixel.Blue := ( Color.Blue * Shade ) shr 8;
        Pixel.Green := ( Color.Green * Shade ) shr 8;
        Pixel.Alpha := Color.Alpha;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$EndIf} {Optimize}
       { Set the return value }
        Internal_Calculate_Shade := Pixel;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal calculate color.

    As previously defined.

***************************************)

    Function Internal_Calculate_Color( Color, Shades: Image_Element ): Image_Element;
      Const
        Title = 'Internal_Calculate_Color';
      Var
        Pixel: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          PMovZXBD Xmm0, Color
          PMovZXBD Xmm1, Shades
          Mov Al, Color.Alpha
          PMulLD Xmm0, Xmm1
          Mov Pixel.Alpha, Al
          PExtrB Pixel.Blue, Xmm0, Blue_Byte
          PExtrB Pixel.Green, Xmm0, Green_Byte
          PExtrB Pixel.Red, Xmm0, Red_Byte
        End [ 'RAx', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov Al, Color.Image_Element.Red
          Mul byte ptr Shades.Image_Element.Red
          Mov Pixel.Image_Element.Red, Ah
          Mov Al, Color.Image_Element.Blue
          Mul byte ptr Shades.Image_Element.Blue
          Mov Pixel.Image_Element.Blue, Ah
          Mov Al, Color.Image_Element.Green
          Mul byte ptr Shades.Image_Element.Green
          Mov Pixel.Image_Element.Green, Ah
          Mov Al, Color.Image_Element.Alpha
          Mov Pixel.Image_Element.Alpha, Al
        End;
       {$Else}
        Asm
          Push EAx
          Mov Al, Color.Red
          Mul Shades.Red
          Mov Pixel.Red, Ah
          Mov Al, Color.Blue
          Mul Shades.Blue
          Mov Pixel.Blue, Ah
          Mov Al, Color.Green
          Mul Shades.Green
          Mov Pixel.Green, Ah
          Mov Al, Color.Alpha
          Mov Pixel.Alpha, Al
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRB R0, Color.Red
          LdRB R1, Color.Blue
          LdRB R2, Color.Green
          LdRB R3, Color.Alpha
          LdRB R4, Shades.Red
          LdRB R5, Shades.Blue
          LdRB R6, Shades.Green
          Mul R0, R0, R4
          Mul R1, R1, R5
          Mul R2, R2, R6
          LSR R0, R0, #8
          LSR R1, R1, #8
          LSR R2, R2, #8
          StRB R0, Pixel.Red
          StRB R1, Pixel.Blue
          StRB R2, Pixel.Green
          StRB R3, Pixel.Alpha
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
{Untested alpha code}
Write( 'ShadesT-c ' );
       {$IfDef Faster2}
        Asm
          LdR S0, Color
          LdR S1, Shades
          LdRB W0, Color.Alpha
         {$IfDef Neon}
          UMulL V0.8H, V0.8B, V1.8B
          ShRN V0.8B, V0.8H, #8
         {$Else}
          .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
          .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
         {$EndIf}
          StR S0, Pixel
          StRB W0, Pixel.Alpha
        End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
       {$Else}
        Asm
          LdRB W0, Color.Red
          LdRB W1, Color.Blue
          LdRB W2, Color.Green
          LdRB W3, Color.Alpha
          LdRB W4, Shades.Red
          LdRB W5, Shades.Blue
          LdRB W6, Shades.Green
          UMulL X0, W0, W4
          UMulL X1, W1, W5
          UMulL X2, W2, W6
          LSR X0, X0, #8
          LSR X1, X1, #8
          LSR X2, X2, #8
          StRB W0, Pixel.Red
          StRB W1, Pixel.Blue
          StRB W2, Pixel.Green
          StRB W3, Pixel.Alpha
        End [ 'X0', 'X1', 'X2', 'W3', 'W4', 'W5', 'W6' ];
       {$EndIf} {Faster2}
       {$Else}
        Pixel.Red := ( Color.Red * Shades.Red ) shr 8;
        Pixel.Blue := ( Color.Blue * Shades.Blue ) shr 8;
        Pixel.Green := ( Color.Green * Shades.Green ) shr 8;
        Pixel.Alpha := Color.Alpha;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       { Set the return value }
        Internal_Calculate_Color := Pixel;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ShadesT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ShadesT initialized' );
   {$EndIf}
  End.


