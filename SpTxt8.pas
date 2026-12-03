(*****************************************************************************

  Spheres Texture 8
    Unit version 2.02

  This unit holds special routines designed to rapidly draw 3-dimensional
  spheres on a Z_buffered image plane.

  Purpose:
    3d graphics require very fast rendering routines that can quickly produce
    the needed display.  This unit attempts to render the given 3d spheres as
    quickly as possible while still maintaining accuracy and versitility.

  How it works:
    This unit draws spheres on the given image plane by rendering them from
    top to bottom.  The spheres are produced as quickly as possible to avoid
    any unnecessary delay caused by having to re-draw points already rendered.

  Features:
    As normal, image locking and unlocking is supported for multi-threading.
    Uses preinitialized variables to increase speed.
    Makes use of floating point variables and fixed point variables for the
      best compromise of speed and accuracy.
    Uses perspective correction for the best compromise of imaging accuracy
      versus speed.
    Depth shading and light-source shading supported.
    Full support for transparency in texture maps.

  Versions:
    1.00 - original version derived from Spheres 8.
    1.10 - Updated code for Linux.
    1.20 - Updated code for exception codes.
    1.30 - Changed code to for large spheres.
    1.31 - Updated code for tracing.
    1.32 - Minor updates for speed.
    1.33 - Additional tweaks for faster performance.
    1.40 - Updated code for updated SPCore8 unit.
    1.41 - Minor changes to reduce code size.
    1.42 - Added Arm 32-bit assembler code.
    1.43 - Improved Arm32 code for better performance.
    1.44 - Adjusted AMD 64-bit code for faster speed.
    1.45 - Added Arm 64-bit assembler code.
    2.00 - Altered code to use shading type object.
    2.01 - Optimized Intel-32 bit code.
    2.02 - Optimizations for Amd 64 bit code.

  Authors:
    Paul Renaud - 2016-2024, 2002-2003, 1999-2000.

  Dedication:
    In memory of St. Elizabeth.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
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

Unit SpTxt8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlay & Numeric co-processor }
   {$EndIf}

    Uses
      ImgBase8,
      MiscBase,
      SpCore8;

    Type
     { This defines the extention to the image type for drawing spheres }
      Sphere_Texture_Type = Object( Image_Type )
                              Function Draw_Bitmap_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                           Var Bitmap: Image_Type ): Integer_Type;
                              Function Draw_Depth_Bitmap_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                                        Z_Radius: LongInt; Var Bitmap: Image_Type;
                                                                        Var Data: Shading_Type ): Integer_Type;
                              Function Draw_Depth_Bitmap_Colored_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                                                Z_Radius: LongInt; Var Bitmap: Image_Type;
                                                                                Var Data: Shading_Type ): Integer_Type;
                             Private
                              Procedure Double_Bow_Bitmap_Line( C_X, C_Y1, C_Z, C_Y2, X_Radius, Z_Radius,
                                                                My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                Var Bitmap: Image_Type; Convex: Boolean );
                              Procedure Double_Bow_Depth_Bitmap_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Z, C_Y2, X_Radius,
                                                                             Z_Radius, My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                             Var Bitmap: Image_Type;
                                                                             Var Data: Shading_Type; Convex: Boolean );
                              Procedure Double_Bow_Depth_Bitmap_Colored_Line( Y1, Y2, C_X, C_Y1, C_Z, C_Y2, X_Radius,
                                                                              Z_Radius, My_YBottom, My_YTop,
                                                                              My_MaxY: LongInt; Var Bitmap: Image_Type;
                                                                              Var Data: Shading_Type; Convex: Boolean );
                              Function Internal_Bitmap_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                               Var Bitmap: Image_Type; Convex: Boolean ): Integer_Type;
                              Function Internal_Depth_Bitmap_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                                            Z_Radius: LongInt; Var Bitmap: Image_Type;
                                                                            Var Data: Shading_Type;
                                                                            Convex: Boolean ): Integer_Type;
                              Function Internal_Depth_Bitmap_Colored_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius,
                                                                                    Y_Radius, Z_Radius: LongInt;
                                                                                    Var Bitmap: Image_Type;
                                                                                    Var Data: Shading_Type;
                                                                                    Convex: Boolean ): Integer_Type;
                            End;

{----------------------------------------------------------------------------}

  Implementation

   { This generates alternative faster code }
    {$UnDef Optimize}
    {$Define Optimize}

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ColorBse,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FastMath,
      Images8,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Shades8;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}   { Align data on appropiate boundaries }
     {&AlignCode+}   { Align code on double word boundaries }
     {&Speed+}       { Optimize for speed }
    {$EndIf}

    Const
     { This defines the maximum amount to allow for the loop }
      Max_Loops = 30000;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Sphere type - Double bow bitmap line.

    This procedure draws two bitmapped bowed lines
    across the z-buffered image area horizontally
    while extending the depth towards the
    viewpoint.

*************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Bitmap_Line( C_X, C_Y1, C_Z, C_Y2, X_Radius, Z_Radius, My_YBottom, My_YTop,
                                                          My_MaxY: LongInt; Var Bitmap: Image_Type; Convex: Boolean );
      Var
        X,
        My_MaxX,
        My_XLeft,
        My_XRight,
        Bitmap_J_Top,
        Bitmap_J_Bottom: LongInt;
       {$IfDef Optimize}
        Precalc_J_Top,
        Precalc_J_Bottom: LongInt;
       {$EndIf}

     (* This sub-procedure draws the pixels *)
      Procedure Draw( CzValue: LongInt );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Bitmap_Line.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer,
          Texture_Pointer: BImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Hold_Top_Row,
          Hold_Bottom_Row: LongInt;
          Hold,
          Hold2,
          Hold_XArea,
          Hold_YArea,
          Bitmap_XArea,
          Bitmap_YArea: Word_Type;
         {$EndIf} {Optimize}
          Color,
          CxPlus,
          CxMinus,
          Bitmap_I_Left,
          Bitmap_I_Right: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If CzValue > 0
            then
              Begin
               { Do precalculations }
                CxPlus := C_X + X;
                CxMinus := C_X - X;
                Bitmap_I_Left := ( My_XLeft * Bitmap.X_Area ) div My_MaxX;
                Bitmap_I_Right := ( My_XRight * Bitmap.X_Area ) div My_MaxX;
               {$IfDef Optimize}
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Bitmap_XArea := Bitmap.X_Area;
                Bitmap_YArea := Bitmap.Y_Area;
                Texture_Pointer := Bitmap.Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
               { Draw the pixels }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea ) and
                   ( Bitmap_J_Bottom > 0 ) and ( Bitmap_J_Bottom <= Bitmap_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Left;
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    MovSXD RDx, Hold2
                                    Mov R8, Texture_Pointer
                                    Mov Al, byte ptr [ R8 + RDx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov R9d, Hold
                                    Mov RDx, Area_Pointer
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov R8, ZBuffer_Pointer
                                    Mov ECx, CzValue
                                    LEA R9, [ R9d - 1 ]
                                    Mov [ RDx + R9 ], Al
                                    Mov [ R8 + R9 * 2 ], Cx
                                    @Skip:
                                  End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EDx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Dec EDx
                                    MovZX EAx, byte ptr [ ESi + EDx ]
                                    Test EAx, EAx
                                    JZ !Skip
                                    Mov EDi, Hold
                                    Mov EDx, Area_Pointer
                                    Dec EDi
                                    Mov [ EDi + EDx ], Al
                                    Mov EDx, ZBuffer_Pointer
                                    Mov EBx, CzValue
                                    Mov [ EDi * 2 + EDx ], Bx
                                    !Skip:
                                  End;
                                 {$Else}
                                  Asm
                                    Push EAx
                                    Push EBx
                                    Push ESi
                                    Push EDi
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov EBx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Mov Al, byte ptr [ ESi + EBx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov EBx, Hold
                                    Mov EDi, Area_Pointer
                                    Dec EBx
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov ESi, ZBuffer_Pointer
                                    Mov [ EDi + EBx ], Al
                                    Mov EAx, CzValue
                                    Mov [ ESi + EBx * 2 ], Ax
                                    @Skip:
                                    Pop EDi
                                    Pop ESi
                                    Pop EBx
                                    Pop EAx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR R1, Hold2
                                    LdR R2, Texture_Pointer
                                    Sub R1, R1, #1
                                    LdRB R0, [ R2, R1 ]
                                   (* If Color <> Clear then *)
                                    Cmp R0, #0
                                    BEq .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR R2, Hold
                                    LdR R1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR R3, ZBuffer_Pointer
                                    LdR R4, CzValue
                                    Sub R2, R2, #1
                                    StRB R0, [ R2, R1 ]
                                    LSL R2, R2, #1
                                    StRH R4, [ R3, R2 ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                 {$Else}
                                 {$IfDef Arm64}
{revised}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR W1, Hold2
                                    LdR X2, Texture_Pointer
                                    Sub W1, W1, #1
                                    LdRB W0, [ X2, X1 ]
                                   (* If Color <> Clear then *)
                                    CBZ W0, .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR W2, Hold
                                    LdR X1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR X3, ZBuffer_Pointer
                                    LdR W4, CzValue
                                    Sub X2, X2, #1
                                    LSL X5, X2, #1
                                    StRB W0, [ X1, X2 ]
                                    StRH W4, [ X3, X5 ]
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
{revised}
                                 {$Else}
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Area_Pointer^[ Hold ] := Color;
                                      End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Right;
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    MovSXD RDx, Hold2
                                    Mov R8, Texture_Pointer
                                    Mov Al, byte ptr [ R8 + RDx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov R9d, Hold
                                    Mov RDx, Area_Pointer
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov R8, ZBuffer_Pointer
                                    Mov ECx, CzValue
                                    LEA R9, [ R9d - 1 ]
                                    Mov [ RDx + R9 ], Al
                                    Mov [ R8 + R9 * 2 ], Cx
                                    @Skip:
                                  End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EDx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Dec EDx
                                    MovZX EAx, byte ptr [ ESi + EDx ]
                                    Test EAx, EAx
                                    JZ !Skip
                                    Mov EDi, Hold
                                    Mov EDx, Area_Pointer
                                    Dec EDi
                                    Mov [ EDi + EDx ], Al
                                    Mov EDx, ZBuffer_Pointer
                                    Mov EAx, CzValue
                                    Mov [ EDi * 2 + EDx ], Ax
                                    !Skip:
                                  End;
                                 {$Else}
                                  Asm
                                    Push EAx
                                    Push EBx
                                    Push ESi
                                    Push EDi
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov EBx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Mov Al, byte ptr [ ESi + EBx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov EBx, Hold
                                    Mov EDi, Area_Pointer
                                    Dec EBx
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov ESi, ZBuffer_Pointer
                                    Mov [ EDi + EBx ], Al
                                    Mov EAx, CzValue
                                    Mov [ ESi + EBx * 2 ], Ax
                                    @Skip:
                                    Pop EDi
                                    Pop ESi
                                    Pop EBx
                                    Pop EAx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR R1, Hold2
                                    LdR R2, Texture_Pointer
                                    Sub R1, R1, #1
                                    LdRB R0, [ R2, R1 ]
                                   (* If Color <> Clear then *)
                                    Cmp R0, #0
                                    BEq .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR R2, Hold
                                    LdR R1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR R3, ZBuffer_Pointer
                                    LdR R4, CzValue
                                    Sub R2, R2, #1
                                    StRB R0, [ R2, R1 ]
                                    LSL R2, R2, #1
                                    StRH R4, [ R3, R2 ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                 {$Else}
                                 {$IfDef Arm64}
{revised}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR W1, Hold2
                                    LdR X2, Texture_Pointer
                                    Sub W1, W1, #1
                                    LdRB W0, [ X2, X1 ]
                                   (* If Color <> Clear then *)
                                    CBZ W0, .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR W2, Hold
                                    LdR X1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR X3, ZBuffer_Pointer
                                    LdR W4, CzValue
                                    Sub X2, X2, #1
                                    LSL X5, X2, #1
                                    StRB W0, [ X1, X2 ]
                                    StRH W4, [ X3, X5 ]
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
{revised}
                                 {$Else}
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Area_Pointer^[ Hold ] := Color;
                                      End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea ) and
                   ( Bitmap_J_Top > 0 ) and ( Bitmap_J_Top <= Bitmap_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Top + Bitmap_I_Left;
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    MovSXD RDx, Hold2
                                    Mov R8, Texture_Pointer
                                    Mov Al, byte ptr [ R8 + RDx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov R9d, Hold
                                    Mov RDx, Area_Pointer
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov R8, ZBuffer_Pointer
                                    Mov ECx, CzValue
                                    LEA R9, [ R9d - 1 ]
                                    Mov [ RDx + R9 ], Al
                                    Mov [ R8 + R9 * 2 ], Cx
                                    @Skip:
                                  End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EDx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Dec EDx
                                    MovZX EAx, byte ptr [ ESi + EDx ]
                                    Test EAx, EAx
                                    JZ !Skip
                                    Mov EDi, Hold
                                    Mov EDx, Area_Pointer
                                    Dec EDi
                                    Mov [ EDi + EDx ], Al
                                    Mov EDx, ZBuffer_Pointer
                                    Mov EAx, CzValue
                                    Mov [ EDi * 2 + EDx ], Ax
                                    !Skip:
                                  End;
                                 {$Else}
                                  Asm
                                    Push EAx
                                    Push EBx
                                    Push ESi
                                    Push EDi
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov EBx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Mov Al, byte ptr [ ESi + EBx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov EBx, Hold
                                    Mov EDi, Area_Pointer
                                    Dec EBx
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov ESi, ZBuffer_Pointer
                                    Mov [ EDi + EBx ], Al
                                    Mov EAx, CzValue
                                    Mov [ ESi + EBx * 2 ], Ax
                                    @Skip:
                                    Pop EDi
                                    Pop ESi
                                    Pop EBx
                                    Pop EAx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR R1, Hold2
                                    LdR R2, Texture_Pointer
                                    Sub R1, R1, #1
                                    LdRB R0, [ R2, R1 ]
                                   (* If Color <> Clear then *)
                                    Cmp R0, #0
                                    BEq .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR R2, Hold
                                    LdR R1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR R3, ZBuffer_Pointer
                                    LdR R4, CzValue
                                    Sub R2, R2, #1
                                    StRB R0, [ R2, R1 ]
                                    LSL R2, R2, #1
                                    StRH R4, [ R3, R2 ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                 {$Else}
                                 {$IfDef Arm64}
{revised}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR W1, Hold2
                                    LdR X2, Texture_Pointer
                                    Sub W1, W1, #1
                                    LdRB W0, [ X2, X1 ]
                                   (* If Color <> Clear then *)
                                    CBZ W0, .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR W2, Hold
                                    LdR X1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR X3, ZBuffer_Pointer
                                    LdR W4, CzValue
                                    Sub X2, X2, #1
                                    LSL X5, X2, #1
                                    StRB W0, [ X1, X2 ]
                                    StRH W4, [ X3, X5 ]
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
{revised}
                                 {$Else}
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Area_Pointer^[ Hold ] := Color;
                                      End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Top + Bitmap_I_Right;
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    MovSXD RDx, Hold2
                                    Mov R8, Texture_Pointer
                                    Mov Al, byte ptr [ R8 + RDx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov R9d, Hold
                                    Mov RDx, Area_Pointer
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov R8, ZBuffer_Pointer
                                    Mov ECx, CzValue
                                    LEA R9, [ R9d - 1 ]
                                    Mov [ RDx + R9 ], Al
                                    Mov [ R8 + R9 * 2 ], Cx
                                    @Skip:
                                  End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EDx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Dec EDx
                                    MovZX EAx, byte ptr [ ESi + EDx ]
                                    Test EAx, EAx
                                    JZ !Skip
                                    Mov EDi, Hold
                                    Mov EDx, Area_Pointer
                                    Dec EDi
                                    Mov [ EDi + EDx ], Al
                                    Mov EDx, ZBuffer_Pointer
                                    Mov EAx, CzValue
                                    Mov [ EDi * 2 + EDx ], Ax
                                    !Skip:
                                  End;
                                 {$Else}
                                  Asm
                                    Push EAx
                                    Push EBx
                                    Push ESi
                                    Push EDi
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov EBx, Hold2
                                    Mov ESi, Texture_Pointer
                                    Mov Al, byte ptr [ ESi + EBx - 1 ]
                                   { If Color <> Clear then }
                                    Test Al, Al
                                    JZ @Skip
                                   { Area_Pointer^[ Hold ] := Color }
                                    Mov EBx, Hold
                                    Mov EDi, Area_Pointer
                                    Dec EBx
                                   { ZBuffer_Pointer^[ Hold ] := CzValue }
                                    Mov ESi, ZBuffer_Pointer
                                    Mov [ EDi + EBx ], Al
                                    Mov EAx, CzValue
                                    Mov [ ESi + EBx * 2 ], Ax
                                    @Skip:
                                    Pop EDi
                                    Pop ESi
                                    Pop EBx
                                    Pop EAx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR R1, Hold2
                                    LdR R2, Texture_Pointer
                                    Sub R1, R1, #1
                                    LdRB R0, [ R2, R1 ]
                                   (* If Color <> Clear then *)
                                    Cmp R0, #0
                                    BEq .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR R2, Hold
                                    LdR R1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR R3, ZBuffer_Pointer
                                    LdR R4, CzValue
                                    Sub R2, R2, #1
                                    StRB R0, [ R2, R1 ]
                                    LSL R2, R2, #1
                                    StRH R4, [ R3, R2 ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                 {$Else}
                                 {$IfDef Arm64}
{revised}
                                  Asm
                                   (* Color := Texture_Pointer^[ Hold2 ] *)
                                    LdR W1, Hold2
                                    LdR X2, Texture_Pointer
                                    Sub W1, W1, #1
                                    LdRB W0, [ X2, X1 ]
                                   (* If Color <> Clear then *)
                                    CBZ W0, .LSkip
                                   (* Area_Pointer^[ Hold ] := Color *)
                                    LdR W2, Hold
                                    LdR X1, Area_Pointer
                                   (* ZBuffer_Pointer^[ Hold ] := CzValue *)
                                    LdR X3, ZBuffer_Pointer
                                    LdR W4, CzValue
                                    Sub X2, X2, #1
                                    LSL X5, X2, #1
                                    StRB W0, [ X1, X2 ]
                                    StRH W4, [ X3, X5 ]
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
{revised}
                                 {$Else}
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Area_Pointer^[ Hold ] := Color;
                                      End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                    End;
               {$Else}
               { Outside bottom left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Bottom );
                Internal_Put_3d_Pixel( CxMinus, C_Y1, CzValue, Color );
               { Outside bottom right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Bottom );
                Internal_Put_3d_Pixel( CxPlus, C_Y1, CzValue, Color );
               { Outside top left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Top );
                Internal_Put_3d_Pixel( CxMinus, C_Y2, CzValue, Color );
               { Outside top right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Top );
                Internal_Put_3d_Pixel( CxPlus, C_Y2, CzValue, Color );
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Bitmap_Line';
      Var
        T: TXType;
        D: DXType;
        Z: LongInt;
        Loop_Limit: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up bitmap coordinates }
        My_MaxX := X_Radius * 2;
        My_XLeft := 0;
        My_XRight := My_MaxX;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Bitmap_J_Top := ( My_YTop * Bitmap.Y_Area ) div My_MaxY;
        Bitmap_J_Bottom := ( My_YBottom * Bitmap.Y_Area ) div My_MaxY;
       {$IfDef Optimize}
        Precalc_J_Top := Pred( Bitmap_J_Top ) * Bitmap.X_Area;
        Precalc_J_Bottom := Pred( Bitmap_J_Bottom ) * Bitmap.X_Area;
       {$EndIf}
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( C_Z + Z );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( C_Z - Z );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                  Inc( My_XLeft );
                  Dec( My_XRight );
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( C_Z - Z )
            else
              Draw( C_Z + Z );
          Dec( X );
          Inc( My_XLeft );
          Dec( My_XRight );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere type - Double bow depth bitmap shaded line.

    This procedure draws two bitmapped depth shaded bowed
    lines across the z-buffered image area horizontally
    while extending the depth toward the viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Z, C_Y2, X_Radius,
                                                                       Z_Radius, My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                       Var Bitmap: Image_Type;
                                                                       Var Data: Shading_Type; Convex: Boolean );
      Var
        X,
        My_MaxX,
        My_XLeft,
        My_XRight,
        Bitmap_J_Top,
        Precalc_J_Top,
        Bitmap_J_Bottom,
        Precalc_J_Bottom: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( ZValue: LongInt );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Shaded_Line.Draw';
        Var
          Area_Pointer,
          Texture_Pointer: BImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
         {$IfDef AMD64}
          Shade_Table_Pointer,
          Color_Table_Pointer: Pointer;
         {$EndIf}
         {$IfDef Arm}
          Shade_Table_Pointer,
          Color_Table_Pointer: Pointer;
         {$EndIf}
          Surface_Point,
          Surface_Normal: Vector_3D_Type;
          CxPlus,
          CxMinus,
          CzValue,
          Intensity,
          Hold_Top_Row,
          Bitmap_I_Left,
          Bitmap_I_Right,
          Hold_Bottom_Row: LongInt;
          Hold,
          Hold2,
          Hold_XArea,
          Hold_YArea,
          Bitmap_XArea,
          Bitmap_YArea: Word_Type;
          Color,
          Depth_Shade,
          Color_Shade: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          CzValue := C_Z + ZValue;
          If CzValue > 0
            then
              Begin
               { Do precalculations }
                CxPlus := C_X + X;
                CxMinus := C_X - X;
                Bitmap_I_Left := ( My_XLeft * Bitmap.X_Area ) div My_MaxX;
                Bitmap_I_Right := ( My_XRight * Bitmap.X_Area ) div My_MaxX;
                Depth_Shade := ( CzValue shr Shift_Amount ) and Max_Depth;
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Bitmap_XArea := Bitmap.X_Area;
                Bitmap_YArea := Bitmap.Y_Area;
                Texture_Pointer := Bitmap.Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
               {$IfDef AMD64}
                Shade_Table_Pointer := @Shade_Table;
                Color_Table_Pointer := @Color_Table;
               {$EndIf}
               {$IfDef Arm}
                Shade_Table_Pointer := @Shade_Table;
                Color_Table_Pointer := @Color_Table;
               {$EndIf}
                Surface_Point.Z := CzValue;
                Surface_Point.W := 0.0;
                Surface_Normal.Z := ZValue;
                Surface_Normal.W := 0.0;
               { Inside bottom left }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea ) and
                   ( Bitmap_J_Bottom > 0 ) and ( Bitmap_J_Bottom <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.Y := Y1;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Intensity := Data.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX RAx, byte ptr Intensity
                                          IMul RAx, Max_Intensity
                                          Mov R8, Shade_Table_Pointer
                                          Mov Al, byte ptr Color
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          MovSXD R9, Hold
                                          MovZX RCx, byte ptr [ R8 + RAx ]
                                          Add R9, Area_Pointer
                                          ShL RCx, Max_Depth_Bits
                                          MovSXD RDx, Depth_Shade
                                          Mov R8, Color_Table_Pointer
                                          Add RCx, RDx
                                          Mov Al, [ R8 + RCx ]
                                          Mov [ R9 - 1 ], Al
                                        End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX EAx, byte ptr Intensity
                                          Mov EDx, Max_Intensity
                                          Mul EDx
                                          Mov Al, Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EDi, Hold
                                          LEA ESi, Color_Table
                                          Add EAx, Depth_Shade
                                          Mov Al, [ ESi + EAx ]
                                          Mov [ EDi - 1 ], Al
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX EAx, byte ptr Intensity
                                          IMul EAx, Max_Intensity
                                          Mov Al, byte ptr Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          ShL EAx, Max_Depth_Bits
                                          Mov EDi, Area_Pointer
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov R0, Max_Intensity
                                          LdRB R1, Intensity
                                          LdRB R2, Color
                                          Mul R0, R0, R1
                                          LdR R3, Shade_Table_Pointer
                                          BIC R0, R0, #255
                                          OrR R0, R0, R2
                                          LdRB R1, [ R3, R0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov W0, Max_Intensity
                                          LdRB W1, Intensity
                                          LdRB W2, Color
                                          Mul W0, W0, W1
                                          Mov X4, #255
                                          LdR X3, Shade_Table_Pointer
                                         {$IfDef CompilerBug}
                                          BIC X0, X0, X4
                                         {$Else}
                                          .Long 0x8A240000
                                         {$EndIf}
                                          OrR X0, X0, X2
                                          LdRB W1, [ X3, X0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdRSW X4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add X1, X1, X4
                                          Sub X2, X2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ];
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Intensity := Data.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX RAx, byte ptr Intensity
                                          IMul RAx, Max_Intensity
                                          Mov R8, Shade_Table_Pointer
                                          Mov Al, byte ptr Color
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          MovSXD R9, Hold
                                          MovZX RCx, byte ptr [ R8 + RAx ]
                                          Add R9, Area_Pointer
                                          ShL RCx, Max_Depth_Bits
                                          MovSXD RDx, Depth_Shade
                                          Mov R8, Color_Table_Pointer
                                          Add RCx, RDx
                                          Mov Al, [ R8 + RCx ]
                                          Mov [ R9 - 1 ], Al
                                        End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX EAx, byte ptr Intensity
                                          Mov EDx, Max_Intensity
                                          Mul EDx
                                          Mov Al, Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EDi, Hold
                                          LEA ESi, Color_Table
                                          Add EAx, Depth_Shade
                                          Mov Al, [ ESi + EAx ]
                                          Mov [ EDi - 1 ], Al
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX EAx, byte ptr Intensity
                                          IMul EAx, Max_Intensity
                                          Mov Al, byte ptr Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          ShL EAx, Max_Depth_Bits
                                          Mov EDi, Area_Pointer
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov R0, Max_Intensity
                                          LdRB R1, Intensity
                                          LdRB R2, Color
                                          Mul R0, R0, R1
                                          LdR R3, Shade_Table_Pointer
                                          BIC R0, R0, #255
                                          OrR R0, R0, R2
                                          LdRB R1, [ R3, R0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov W0, Max_Intensity
                                          LdRB W1, Intensity
                                          LdRB W2, Color
                                          Mul W0, W0, W1
                                          Mov X4, #255
                                          LdR X3, Shade_Table_Pointer
                                         {$IfDef CompilerBug}
                                          BIC X0, X0, X4
                                         {$Else}
                                          .Long 0x8A240000
                                         {$EndIf}
                                          OrR X0, X0, X2
                                          LdRB W1, [ X3, X0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdRSW X4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add X1, X1, X4
                                          Sub X2, X2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ];
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea ) and ( Bitmap_J_Top > 0 ) and ( Bitmap_J_Top <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.Y := Y2;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Top + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Intensity := Data.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX RAx, byte ptr Intensity
                                          IMul RAx, Max_Intensity
                                          Mov R8, Shade_Table_Pointer
                                          Mov Al, byte ptr Color
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          MovSXD R9, Hold
                                          MovZX RCx, byte ptr [ R8 + RAx ]
                                          Add R9, Area_Pointer
                                          ShL RCx, Max_Depth_Bits
                                          MovSXD RDx, Depth_Shade
                                          Mov R8, Color_Table_Pointer
                                          Add RCx, RDx
                                          Mov Al, [ R8 + RCx ]
                                          Mov [ R9 - 1 ], Al
                                        End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX EAx, byte ptr Intensity
                                          Mov EDx, Max_Intensity
                                          Mul EDx
                                          Mov Al, Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EDi, Hold
                                          LEA ESi, Color_Table
                                          Add EAx, Depth_Shade
                                          Mov Al, [ ESi + EAx ]
                                          Mov [ EDi - 1 ], Al
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX EAx, byte ptr Intensity
                                          IMul EAx, Max_Intensity
                                          Mov Al, byte ptr Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          ShL EAx, Max_Depth_Bits
                                          Mov EDi, Area_Pointer
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov R0, Max_Intensity
                                          LdRB R1, Intensity
                                          LdRB R2, Color
                                          Mul R0, R0, R1
                                          LdR R3, Shade_Table_Pointer
                                          BIC R0, R0, #255
                                          OrR R0, R0, R2
                                          LdRB R1, [ R3, R0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov W0, Max_Intensity
                                          LdRB W1, Intensity
                                          LdRB W2, Color
                                          Mul W0, W0, W1
                                          Mov X4, #255
                                          LdR X3, Shade_Table_Pointer
                                         {$IfDef CompilerBug}
                                          BIC X0, X0, X4
                                         {$Else}
                                          .Long 0x8A240000
                                         {$EndIf}
                                          OrR X0, X0, X2
                                          LdRB W1, [ X3, X0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdRSW X4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add X1, X1, X4
                                          Sub X2, X2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ];
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  Hold2 := Precalc_J_Top + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ Hold2 ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Intensity := Data.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX RAx, byte ptr Intensity
                                          IMul RAx, Max_Intensity
                                          Mov R8, Shade_Table_Pointer
                                          Mov Al, byte ptr Color
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          MovSXD R9, Hold
                                          MovZX RCx, byte ptr [ R8 + RAx ]
                                          Add R9, Area_Pointer
                                          ShL RCx, Max_Depth_Bits
                                          MovSXD RDx, Depth_Shade
                                          Mov R8, Color_Table_Pointer
                                          Add RCx, RDx
                                          Mov Al, [ R8 + RCx ]
                                          Mov [ R9 - 1 ], Al
                                        End [ 'RAx', 'RCx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX EAx, byte ptr Intensity
                                          Mov EDx, Max_Intensity
                                          Mul EDx
                                          Mov Al, Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EDi, Hold
                                          LEA ESi, Color_Table
                                          Add EAx, Depth_Shade
                                          Mov Al, [ ESi + EAx ]
                                          Mov [ EDi - 1 ], Al
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] }
                                          MovZX EAx, byte ptr Intensity
                                          IMul EAx, Max_Intensity
                                          Mov Al, byte ptr Color
                                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          ShL EAx, Max_Depth_Bits
                                          Mov EDi, Area_Pointer
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov R0, Max_Intensity
                                          LdRB R1, Intensity
                                          LdRB R2, Color
                                          Mul R0, R0, R1
                                          LdR R3, Shade_Table_Pointer
                                          BIC R0, R0, #255
                                          OrR R0, R0, R2
                                          LdRB R1, [ R3, R0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ] *)
                                          Mov W0, Max_Intensity
                                          LdRB W1, Intensity
                                          LdRB W2, Color
                                          Mul W0, W0, W1
                                          Mov X4, #255
                                          LdR X3, Shade_Table_Pointer
                                         {$IfDef CompilerBug}
                                          BIC X0, X0, X4
                                         {$Else}
                                          .Long 0x8A240000
                                         {$EndIf}
                                          OrR X0, X0, X2
                                          LdRB W1, [ X3, X0 ]
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdRSW X4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add X1, X1, X4
                                          Sub X2, X2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Color_Shade := Shade_Table[ ( Intensity * Max_Intensity ) div 256, Color ];
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Shaded_Line';
      Var
        T: TXType;
        D: DXType;
        Z: LongInt;
        Loop_Limit: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up bitmap coordinates }
        My_MaxX := X_Radius * 2;
        My_XLeft := 0;
        My_XRight := My_MaxX;
       { Draw the lines }
        Bitmap_J_Top := ( My_YTop * Bitmap.Y_Area ) div My_MaxY;
        Bitmap_J_Bottom := ( My_YBottom * Bitmap.Y_Area ) div My_MaxY;
        Precalc_J_Top := Pred( Bitmap_J_Top ) * Bitmap.X_Area;
        Precalc_J_Bottom := Pred( Bitmap_J_Bottom ) * Bitmap.X_Area;
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( Z );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( -Z );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                  Inc( My_XLeft );
                  Dec( My_XRight );
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( -Z )
            else
              Draw( Z );
          Dec( X );
          Inc( My_XLeft );
          Dec( My_XRight );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere type - Double bow depth bitmap colored shaded line.

    This procedure draws two bitmapped depth shaded bowed
    lines across the z-buffered image area horizontally
    while extending the depth toward the viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Colored_Line( Y1, Y2, C_X, C_Y1, C_Z, C_Y2, X_Radius,
                                                                        Z_Radius, My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                        Var Bitmap: Image_Type; Var Data: Shading_Type;
                                                                        Convex: Boolean );
      Var
        X,
        My_MaxX,
        My_XLeft,
        My_XRight,
        Bitmap_J_Top,
        Precalc_J_Top,
        Bitmap_J_Bottom,
        Precalc_J_Bottom: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( ZValue: LongInt );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Colored_Line.Draw';
        Var
          Area_Pointer,
          Texture_Pointer: BImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
         {$IfDef AMD64}
          Color_Table_Pointer: Pointer;
         {$EndIf}
         {$IfDef Arm}
          Color_Table_Pointer: Pointer;
         {$EndIf}
          Surface_Point,
          Surface_Normal: Vector_3D_Type;
          CxPlus,
          CxMinus,
          CzValue,
          Hold_Top_Row,
          Bitmap_I_Left,
          Bitmap_I_Right,
          Hold_Bottom_Row: LongInt;
          Hold,
          MOffset,
          Hold_XArea,
          Hold_YArea,
          Bitmap_XArea,
          Bitmap_YArea: Word_Type;
          Color,
          My_Red,
          My_Blue,
          My_Green,
          Color_Shade,
          Depth_Shade: Integer_Type;
          Work_Color,
          Current_Color: Color_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          CzValue := C_Z + ZValue;
          If CzValue > 0
            then
              Begin
                CxPlus := C_X + X;
                CxMinus := C_X - X;
               { Do precalculations }
                Bitmap_I_Left := ( My_XLeft * Bitmap.X_Area ) div My_MaxX;
                Bitmap_I_Right := ( My_XRight * Bitmap.X_Area ) div My_MaxX;
                Depth_Shade := ( CzValue shr Shift_Amount ) and Max_Depth;
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Bitmap_XArea := Bitmap.X_Area;
                Bitmap_YArea := Bitmap.Y_Area;
                Texture_Pointer := Bitmap.Image_Area;
               {$IfDef AMD64}
                Color_Table_Pointer := @Color_Table;
               {$EndIf}
               {$IfDef Arm}
                Color_Table_Pointer := @Color_Table;
               {$EndIf}
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
                Surface_Point.W := 0.0;
                Surface_Point.Z := CzValue;
                Surface_Normal.W := 0.0;
                Surface_Normal.Z := ZValue;
               { Draw the pixels }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea ) and
                   ( Bitmap_J_Bottom > 0 ) and ( Bitmap_J_Bottom <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.Y := Y1;
                     { Outside bottom left }
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  MOffset := PreCalc_J_Bottom + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ MOffset ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Data.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                        Seperate_Color( Color, Work_Color.Red, Work_Color.Blue, Work_Color.Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          PMovZXBD Xmm0, Current_Color
                                          PMovZXBD Xmm1, Work_Color
                                          PMulLD Xmm0, Xmm1
                                          PSRAD Xmm0, 8
                                          PExtrD My_Blue, Xmm0, 0
                                          PExtrD My_Green, Xmm0, 1
                                          PExtrD My_Red, Xmm0, 2
                                        End [ 'Xmm0', 'Xmm1' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov Al, Current_Color.Color_Type.Red
                                          Mul byte ptr Work_Color.Color_Type.Red
                                          Mov Al, Current_Color.Color_Type.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Blue
                                          Mov My_Red, EBx
                                          Mov Al, Current_Color.Color_Type.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EBx
                                          Push EDx
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          Mov Al, Current_Color.Red
                                          Mul byte ptr Work_Color.Red
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                          Mov Al, Current_Color.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Blue
                                          Mov My_Red, EBx
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                          Mov Al, Current_Color.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                          Pop EDx
                                          Pop EBx
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB R0, Current_Color.Red
                                          LdRB R1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB R2, Current_Color.Blue
                                          LdRB R3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB R4, Current_Color.Green
                                          LdRB R5, Work_Color.Green
                                          Mul R0, R0, R1
                                          Mul R2, R2, R3
                                          Mul R4, R4, R5
                                          LSR R0, R0, #8
                                          LSR R2, R2, #8
                                          LSR R4, R4, #8
                                          StR R0, My_Red
                                          StR R2, My_Blue
                                          StR R4, My_Green
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB W0, Current_Color.Red
                                          LdRB W1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB W2, Current_Color.Blue
                                          LdRB W3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB W4, Current_Color.Green
                                          LdRB W5, Work_Color.Green
                                          Mul W0, W0, W1
                                          Mul W2, W2, W3
                                          Mul W4, W4, W5
                                          LSR W0, W0, #8
                                          LSR W2, W2, #8
                                          LSR W4, W4, #8
                                          StR W0, My_Red
                                          StR W2, My_Blue
                                          StR W4, My_Green
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                       {$Else}
                                        My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8;
                                        My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8;
                                        My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8;
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Color_Shade := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          MovSXD R8, Hold
                                          Mov EDx, Depth_Shade
                                          ShL EAx, Max_Depth_Bits
                                          Mov R9, Color_Table_Pointer
                                          Add R8, Area_Pointer
                                          LEA RAx, [ EAx + EDx ]
                                          Mov Al, [ R9 + RAx ]
                                          Mov [ R8 - 1 ], Al
                                        End [ 'RAx', 'RBx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R1, Color_Shade
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W1, Color_Shade
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdR W4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add W1, W1, W4
                                          Sub W2, W2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                     { Outside bottom right }
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  MOffset := PreCalc_J_Bottom + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ MOffset ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Data.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                        Seperate_Color( Color, Work_Color.Red, Work_Color.Blue, Work_Color.Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          PMovZXBD Xmm0, Current_Color
                                          PMovZXBD Xmm1, Work_Color
                                          PMulLD Xmm0, Xmm1
                                          PSRAD Xmm0, 8
                                          PExtrD My_Blue, Xmm0, 0
                                          PExtrD My_Green, Xmm0, 1
                                          PExtrD My_Red, Xmm0, 2
                                        End [ 'Xmm0', 'Xmm1' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov Al, Current_Color.Color_Type.Red
                                          Mul byte ptr Work_Color.Color_Type.Red
                                          Mov Al, Current_Color.Color_Type.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Blue
                                          Mov My_Red, EBx
                                          Mov Al, Current_Color.Color_Type.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EBx
                                          Push EDx
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          Mov Al, Current_Color.Red
                                          Mul byte ptr Work_Color.Red
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                          Mov Al, Current_Color.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Blue
                                          Mov My_Red, EBx
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                          Mov Al, Current_Color.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                          Pop EDx
                                          Pop EBx
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB R0, Current_Color.Red
                                          LdRB R1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB R2, Current_Color.Blue
                                          LdRB R3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB R4, Current_Color.Green
                                          LdRB R5, Work_Color.Green
                                          Mul R0, R0, R1
                                          Mul R2, R2, R3
                                          Mul R4, R4, R5
                                          LSR R0, R0, #8
                                          LSR R2, R2, #8
                                          LSR R4, R4, #8
                                          StR R0, My_Red
                                          StR R2, My_Blue
                                          StR R4, My_Green
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB W0, Current_Color.Red
                                          LdRB W1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB W2, Current_Color.Blue
                                          LdRB W3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB W4, Current_Color.Green
                                          LdRB W5, Work_Color.Green
                                          Mul W0, W0, W1
                                          Mul W2, W2, W3
                                          Mul W4, W4, W5
                                          LSR W0, W0, #8
                                          LSR W2, W2, #8
                                          LSR W4, W4, #8
                                          StR W0, My_Red
                                          StR W2, My_Blue
                                          StR W4, My_Green
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                       {$Else}
                                        My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8;
                                        My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8;
                                        My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8;
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Color_Shade := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          MovSXD R8, Hold
                                          Mov EDx, Depth_Shade
                                          ShL EAx, Max_Depth_Bits
                                          Mov R9, Color_Table_Pointer
                                          Add R8, Area_Pointer
                                          LEA RAx, [ EAx + EDx ]
                                          Mov Al, [ R9 + RAx ]
                                          Mov [ R8 - 1 ], Al
                                        End [ 'RAx', 'RBx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R1, Color_Shade
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W1, Color_Shade
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdR W4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add W1, W1, W4
                                          Sub W2, W2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea )  and ( Bitmap_J_Top > 0 ) and ( Bitmap_J_Top <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.Y := Y2;
                     { Outside top left }
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  MOffset := PreCalc_J_Top + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ MOffset ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Data.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                        Seperate_Color( Color, Work_Color.Red, Work_Color.Blue, Work_Color.Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          PMovZXBD Xmm0, Current_Color
                                          PMovZXBD Xmm1, Work_Color
                                          PMulLD Xmm0, Xmm1
                                          PSRAD Xmm0, 8
                                          PExtrD My_Blue, Xmm0, 0
                                          PExtrD My_Green, Xmm0, 1
                                          PExtrD My_Red, Xmm0, 2
                                        End [ 'Xmm0', 'Xmm1' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov Al, Current_Color.Color_Type.Red
                                          Mul byte ptr Work_Color.Color_Type.Red
                                          Mov Al, Current_Color.Color_Type.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Blue
                                          Mov My_Red, EBx
                                          Mov Al, Current_Color.Color_Type.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EBx
                                          Push EDx
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          Mov Al, Current_Color.Red
                                          Mul byte ptr Work_Color.Red
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                          Mov Al, Current_Color.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Blue
                                          Mov My_Red, EBx
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                          Mov Al, Current_Color.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                          Pop EDx
                                          Pop EBx
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB R0, Current_Color.Red
                                          LdRB R1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB R2, Current_Color.Blue
                                          LdRB R3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB R4, Current_Color.Green
                                          LdRB R5, Work_Color.Green
                                          Mul R0, R0, R1
                                          Mul R2, R2, R3
                                          Mul R4, R4, R5
                                          LSR R0, R0, #8
                                          LSR R2, R2, #8
                                          LSR R4, R4, #8
                                          StR R0, My_Red
                                          StR R2, My_Blue
                                          StR R4, My_Green
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB W0, Current_Color.Red
                                          LdRB W1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB W2, Current_Color.Blue
                                          LdRB W3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB W4, Current_Color.Green
                                          LdRB W5, Work_Color.Green
                                          Mul W0, W0, W1
                                          Mul W2, W2, W3
                                          Mul W4, W4, W5
                                          LSR W0, W0, #8
                                          LSR W2, W2, #8
                                          LSR W4, W4, #8
                                          StR W0, My_Red
                                          StR W2, My_Blue
                                          StR W4, My_Green
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                       {$Else}
                                        My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8;
                                        My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8;
                                        My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8;
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Color_Shade := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          MovSXD R8, Hold
                                          Mov EDx, Depth_Shade
                                          ShL EAx, Max_Depth_Bits
                                          Mov R9, Color_Table_Pointer
                                          Add R8, Area_Pointer
                                          LEA RAx, [ EAx + EDx ]
                                          Mov Al, [ R9 + RAx ]
                                          Mov [ R8 - 1 ], Al
                                        End [ 'RAx', 'RBx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R1, Color_Shade
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W1, Color_Shade
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdR W4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add W1, W1, W4
                                          Sub W2, W2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                     { Outside top right }
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Hold := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Hold ] > CzValue
                              then
                                Begin
                                  MOffset := PreCalc_J_Top + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ MOffset ];
                                  If Color <> Clear
                                    then
                                      Begin
                                        ZBuffer_Pointer^[ Hold ] := CzValue;
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Data.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                        Seperate_Color( Color, Work_Color.Red, Work_Color.Blue, Work_Color.Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          PMovZXBD Xmm0, Current_Color
                                          PMovZXBD Xmm1, Work_Color
                                          PMulLD Xmm0, Xmm1
                                          PSRAD Xmm0, 8
                                          PExtrD My_Blue, Xmm0, 0
                                          PExtrD My_Green, Xmm0, 1
                                          PExtrD My_Red, Xmm0, 2
                                        End [ 'Xmm0', 'Xmm1' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov Al, Current_Color.Color_Type.Red
                                          Mul byte ptr Work_Color.Color_Type.Red
                                          Mov Al, Current_Color.Color_Type.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Blue
                                          Mov My_Red, EBx
                                          Mov Al, Current_Color.Color_Type.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Color_Type.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                        End;
                                       {$Else}
                                        Asm
                                          Push EAx
                                          Push EBx
                                          Push EDx
                                         { My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 }
                                          Mov Al, Current_Color.Red
                                          Mul byte ptr Work_Color.Red
                                         { My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 }
                                          Mov Al, Current_Color.Blue
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Blue
                                          Mov My_Red, EBx
                                         { My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 }
                                          Mov Al, Current_Color.Green
                                          MovZX EBx, Ah
                                          Mul byte ptr Work_Color.Green
                                          Mov My_Blue, EBx
                                          MovZX EBx, Ah
                                          Mov My_Green, EBx
                                          Pop EDx
                                          Pop EBx
                                          Pop EAx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB R0, Current_Color.Red
                                          LdRB R1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB R2, Current_Color.Blue
                                          LdRB R3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB R4, Current_Color.Green
                                          LdRB R5, Work_Color.Green
                                          Mul R0, R0, R1
                                          Mul R2, R2, R3
                                          Mul R4, R4, R5
                                          LSR R0, R0, #8
                                          LSR R2, R2, #8
                                          LSR R4, R4, #8
                                          StR R0, My_Red
                                          StR R2, My_Blue
                                          StR R4, My_Green
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8 *)
                                          LdRB W0, Current_Color.Red
                                          LdRB W1, Work_Color.Red
                                         (* My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8 *)
                                          LdRB W2, Current_Color.Blue
                                          LdRB W3, Work_Color.Blue
                                         (* My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8 *)
                                          LdRB W4, Current_Color.Green
                                          LdRB W5, Work_Color.Green
                                          Mul W0, W0, W1
                                          Mul W2, W2, W3
                                          Mul W4, W4, W5
                                          LSR W0, W0, #8
                                          LSR W2, W2, #8
                                          LSR W4, W4, #8
                                          StR W0, My_Red
                                          StR W2, My_Blue
                                          StR W4, My_Green
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                       {$Else}
                                        My_Red := ( Current_Color.Red * Work_Color.Red ) shr 8;
                                        My_Blue := ( Current_Color.Blue * Work_Color.Blue ) shr 8;
                                        My_Green := ( Current_Color.Green * Work_Color.Green ) shr 8;
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Color_Shade := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                       {$IfDef AMD64}
                                        Asm
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          MovSXD R8, Hold
                                          Mov EDx, Depth_Shade
                                          ShL EAx, Max_Depth_Bits
                                          Mov R9, Color_Table_Pointer
                                          Add R8, Area_Pointer
                                          LEA RAx, [ EAx + EDx ]
                                          Mov Al, [ R9 + RAx ]
                                          Mov [ R8 - 1 ], Al
                                        End [ 'RAx', 'RBx', 'RDx', 'R8', 'R9' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        Asm
                                          Push EAx
                                          Push EDi
                                         { Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] }
                                          Mov EAx, Color_Shade
                                          Mov EDi, Area_Pointer
                                          ShL EAx, Max_Depth_Bits
                                          Add EAx, Depth_Shade
                                          Add EDi, Hold
                                          Mov Al, byte ptr Color_Table[ EAx ]
                                          Mov [ EDi - 1 ], Al
                                          Pop EDi
                                          Pop EAx
                                        End;
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR R1, Color_Shade
                                          LdR R2, Hold
                                          LdR R3, Area_Pointer
                                          LdR R4, Depth_Shade
                                          LSL R1, R1, Max_Depth_Bits
                                          LdR R5, Color_Table_Pointer
                                          Add R1, R1, R4
                                          Sub R2, R2, #1
                                          LdRB R0, [ R5, R1 ]
                                          StRB R0, [ R3, R2 ]
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ] *)
                                          LdR W1, Color_Shade
                                          LdR W2, Hold
                                          LdR X3, Area_Pointer
                                          LdR W4, Depth_Shade
                                          LSL W1, W1, Max_Depth_Bits
                                          LdR X5, Color_Table_Pointer
                                          Add W1, W1, W4
                                          Sub W2, W2, #1
                                          LdRB W0, [ X5, X1 ]
                                          StRB W0, [ X3, X2 ]
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
                                       {$Else}
                                        Area_Pointer^[ Hold ] := Color_Table[ Color_Shade, Depth_Shade ];
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Colored_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up bitmap coordinates }
        My_MaxX := X_Radius * 2;
        My_XLeft := 0;
        My_XRight := My_MaxX;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Bitmap_J_Top := ( My_YTop * Bitmap.Y_Area ) div My_MaxY;
        Bitmap_J_Bottom := ( My_YBottom * Bitmap.Y_Area ) div My_MaxY;
        Precalc_J_Top := Pred( Bitmap_J_Top ) * Bitmap.X_Area;
        Precalc_J_Bottom := Pred( Bitmap_J_Bottom ) * Bitmap.X_Area;
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( Z );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( -Z );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                  Inc( My_XLeft );
                  Dec( My_XRight );
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( -Z )
            else
              Draw( Z );
          Dec( X );
          Inc( My_XLeft );
          Dec( My_XRight );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Sphere type - Internal bitmap sphere.

    This function renders a bitmapped bubble
    like sphere in the Z-buffered image area at
    the given coordinates.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Sphere_Texture_Type.Internal_Bitmap_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                         Var Bitmap: Image_Type; Convex: Boolean ): Integer_Type;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;

     (* This procedure draws the sphere's lines *)
      Procedure Draw;
       {$IfDef FreePascal} {Inline;} {$EndIf} { Crashes Arm64 }
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         { Perform calculations }
          CyPlus := C_Y + Y;
          CyMinus := C_Y - Y;
          ZPlus := X * Delta_Z;
         { Draw the line }
          Double_Bow_Bitmap_Line( C_X, CyPlus, C_Z, CyMinus, X, Trunc( ZPlus ),
                                  My_YBottom, My_YTop, My_MaxY, Bitmap, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Internal_Bitmap_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: Integer_Type;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Internal_Bitmap_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         { Draw the spheres }
          My_YTop := Y_Radius;
          My_YBottom := Y_Radius;
          My_MaxY := Y_Radius * 2;
          Delta_Z := Z_Radius / X_Radius;
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          Loop_Limit := Max_Loops;
          While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
            Begin
              Draw;
              Circle_Calculate1X( X, Y, T, D );
              Dec( My_YTop );
              Inc( My_YBottom );
              Dec( Loop_Limit );
            End;
          Draw_Pixel := True;
          Loop_Limit := Max_Loops;
          Repeat
            If Draw_Pixel
              then
                Begin
                  Draw;
                  Draw_Pixel := False;
                End;
            Dec( X );
            T[ 8 ] := T[ 8 ] - T[ 6 ];
            If D[ 2 ] < 0
              then
                Begin
                  Inc( Y );
                  T[ 9 ] := T[ 9 ] + T[ 3 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                  Dec( My_YTop );
                  Inc( My_YBottom );
                  Draw_Pixel := True;
                End
              else
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
            Dec( Loop_Limit );
          Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'SpTxt8.' + Title + ': Exception occured!', Exception_Occured );
         {$EndIf}
          Internal_Bitmap_Sphere := Exception_Occured;
        End;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere type - Internal depth Bitmap shaded sphere.

    This function renders a depth shaded and light shaded
    bitmapped bubble like sphere in the Z-buffered image
    area at the given coordinates.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Internal_Depth_Bitmap_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                      Var Bitmap: Image_Type; Var Data: Shading_Type;
                                                                      Convex: Boolean ): Integer_Type;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;

     (* This procedure draws the sphere's lines *)
      Procedure Draw;
       {$IfDef FreePascal} {Inline;} {$EndIf} { Crashes Arm64 }
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         { Perform Calculations }
          CyPlus := C_Y + Y;
          CyMinus := C_Y - Y;
          ZPlus := X * Delta_Z;
         { Draw the line }
          Double_Bow_Depth_Bitmap_Shaded_Line( Y, -Y, C_X, CyPlus, C_Z, CyMinus, X, Trunc( ZPlus ),
                                               My_YBottom, My_YTop, My_MaxY, Bitmap, Data, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Internal_Depth_Bitmap_Shaded_Sphere';
      Var
        T: TXType;
        D: DXType;
        My_Result,
        Loop_Limit: Integer_Type;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Internal_Depth_Bitmap_Shaded_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Perform calculations }
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        My_MaxY := Y_Radius * 2;
        Delta_Z := Z_Radius / X_Radius;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
       { Lock the colors }
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Depth_Bitmap_Shaded_Sphere := My_Result;
              Exit;
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         { Draw the sphere }
          Loop_Limit := Max_Loops;
          While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
            Begin
              Draw;
              Circle_Calculate1X( X, Y, T, D );
              Dec( My_YTop );
              Inc( My_YBottom );
              Dec( Loop_Limit );
            End;
          Draw_Pixel := True;
          Loop_Limit := Max_Loops;
          Repeat
            If Draw_Pixel
              then
                Begin
                  Draw;
                  Draw_Pixel := False;
                End;
            Dec( X );
            T[ 8 ] := T[ 8 ] - T[ 6 ];
            If D[ 2 ] < 0
              then
                Begin
                  Inc( Y );
                  T[ 9 ] := T[ 9 ] + T[ 3 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                  Dec( My_YTop );
                  Inc( My_YBottom );
                  Draw_Pixel := True;
                End
              else
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
            Dec( Loop_Limit );
          Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'SpTxt8.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
          Internal_Depth_Bitmap_Shaded_Sphere := Exception_Occured;
        End;
       {$EndIf} {MSDOS}
       { Release the colors }
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Depth_Bitmap_Shaded_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere type - Depth Bitmap colored shaded sphere.

    This function renders a depth shaded and light shaded
    bitmapped bubble like sphere in the Z-buffered image
    area at the given coordinates.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Internal_Depth_Bitmap_Colored_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                                              Z_Radius: LongInt; Var Bitmap: Image_Type;
                                                                              Var Data: Shading_Type;
                                                                              Convex: Boolean ): Integer_Type;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;

     (* This procedure draws the sphere's lines *)
      Procedure Draw;
       {$IfDef FreePascal} {Inline;} {$EndIf} { Crashes Arm64 }
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         { Perform calculations }
          CyPlus := C_Y + Y;
          CyMinus := C_Y - Y;
          ZPlus := X * Delta_Z;
         { Draw the line }
          Double_Bow_Depth_Bitmap_Colored_Line( Y, -Y, C_X, CyPlus, C_Z, CyMinus, X, Trunc( ZPlus ), My_YBottom,
                                                My_YTop, My_MaxY, Bitmap, Data, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Internal_Depth_Bitmap_Colored_Shaded_Sphere';
      Var
        T: TXType;
        D: DXType;
        My_Result,
        Loop_Limit: Integer_Type;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Internal_Depth_Bitmap_Colored_Shaded_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Perform calculations }
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        My_MaxY := Y_Radius * 2;
        Delta_Z := Z_Radius / X_Radius;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
       { Lock the colors }
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Depth_Bitmap_Colored_Shaded_Sphere := My_Result;
              Exit;
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         { Draw the sphere }
          Loop_Limit := Max_Loops;
          While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
            Begin
              Draw;
              Circle_Calculate1X( X, Y, T, D );
              Dec( My_YTop );
              Inc( My_YBottom );
              Dec( Loop_Limit );
            End;
          Draw_Pixel := True;
          Loop_Limit := Max_Loops;
          Repeat
            If Draw_Pixel
              then
                Begin
                  Draw;
                  Draw_Pixel := False;
                End;
            Dec( X );
            T[ 8 ] := T[ 8 ] - T[ 6 ];
            If D[ 2 ] < 0
              then
                Begin
                  Inc( Y );
                  T[ 9 ] := T[ 9 ] + T[ 3 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                  Dec( My_YTop );
                  Inc( My_YBottom );
                  Draw_Pixel := True;
                End
              else
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
            Dec( Loop_Limit );
          Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'SpTxt8.' + Title + ': Exception occured!', Exception_Occured );
         {$EndIf}
          Internal_Depth_Bitmap_Colored_Shaded_Sphere := Exception_Occured;
        End;
       {$EndIf} {MSDOS}
       { Release the colors }
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Depth_Bitmap_Colored_Shaded_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Sphere type - Draw bitmap sphere.

    This function draws a bitmapped sphere at the
    specified coordinates.  The Z_Radius
    determines if it's an inside or outside
    sphere.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Sphere_Texture_Type.Draw_Bitmap_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                     Var Bitmap: Image_Type ): Integer_Type;
      Const
        Title = 'Sphere_Texture_Type.Draw_Bitmap_Sphere';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + 'starting' );
       {$EndIf}
       { Verify parameters }
        If ( ( C_X + X_Radius ) < 0 ) or ( ( C_X - X_Radius ) > X_Area ) or
           ( ( C_Y + Y_Radius ) < 0 ) or ( ( C_Y - Y_Radius ) > Y_Area )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Draw_Bitmap_Sphere := 0;
              Exit;
            End;
       { Lock the structures }
        My_Result := Reserve_With_Fast( Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Bitmap_Sphere := My_Result;
              Exit;
            End;
       { Draw the sphere }
        My_Result := Internal_Bitmap_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Abs( Z_Radius ), Bitmap, Z_Radius > 0 );
       { Set the return code }
        Draw_Bitmap_Sphere := My_Result;
       { Release the structures }
        My_Result := Bitmap.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
              Draw_Bitmap_Sphere := My_Result;
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Bitmap_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere type - Draw depth bitmap shaded sphere.

    This function draws a depth and light shaded bitmapped
    sphere at the specified coordinates.  The Z_Radius
    determines if it's an inside or outside sphere.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Draw_Depth_Bitmap_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                  Var Bitmap: Image_Type;
                                                                  Var Data: Shading_Type ): Integer_Type;
      Const
        Title = 'Sphere_Texture_Type.Draw_Depth_Bitmap_Shaded_Sphere';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the parameters }
        If ( ( C_X + X_Radius ) < 0 ) or ( ( C_X - X_Radius ) > X_Area ) or
           ( ( C_Y + Y_Radius ) < 0 ) or ( ( C_Y - Y_Radius ) > Y_Area )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Draw_Depth_Bitmap_Shaded_Sphere := 0;
              Exit;
            End;
       { Lock the structures }
        My_Result := Reserve_With_Fast( Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Depth_Bitmap_Shaded_Sphere := My_Result;
              Exit;
            End;
       { Draw the spheres }
        My_Result := Internal_Depth_Bitmap_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                          Abs( Z_Radius ), Bitmap, Data, Z_Radius > 0 );
       { Set the return code }
        Draw_Depth_Bitmap_Shaded_Sphere := My_Result;
       { Release the structures }
        My_Result := Bitmap.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
              Draw_Depth_Bitmap_Shaded_Sphere := My_Result;
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Depth_Bitmap_Shaded_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere type - Draw depth bitmap colored shaded sphere.

    This function draws a depth and light shaded bitmapped
    sphere at the specified coordinates.  The Z_Radius
    determines if it's an inside or outside sphere.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Draw_Depth_Bitmap_Colored_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                                          Z_Radius: LongInt; Var Bitmap: Image_Type;
                                                                          Var Data: Shading_Type ): Integer_Type;
      Const
        Title = 'Sphere_Texture_Type.Draw_Depth_Bitmap_Colored_Shaded_Sphere';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the parameters }
        If ( ( C_X + X_Radius ) < 0 ) or ( ( C_X - X_Radius ) > X_Area ) or
           ( ( C_Y + Y_Radius ) < 0 ) or ( ( C_Y - Y_Radius ) > Y_Area )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Draw_Depth_Bitmap_Colored_Shaded_Sphere := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Reserve_With_Fast( Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Depth_Bitmap_Colored_Shaded_Sphere := My_Result;
              Exit;
            End;
       { Draw the spheres }
        My_Result := Internal_Depth_Bitmap_Colored_Shaded_Sphere( C_X, C_Y, C_Z, X_Radius, Y_Radius,
                                                                  Abs( Z_Radius ), Bitmap, Data, Z_Radius > 0 );
       { Set the return code }
        Draw_Depth_Bitmap_Colored_Shaded_Sphere := My_Result;
       { Relese both structures }
        My_Result := Bitmap.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
              Draw_Depth_Bitmap_Colored_Shaded_Sphere := My_Result;
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SpTxt8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Depth_Bitmap_Colored_Shaded_Sphere := My_Result;
            End;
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
    TSetup( Trace_File, 'SpTxt8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'SpTxt8 initialized' );
   {$EndIf}
  End.


