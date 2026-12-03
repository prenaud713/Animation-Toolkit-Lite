(*****************************************************************************

  Panel Texture 8
    Unit version 1.50

  This unit holds special routines designed to rapidly draw perspective
  corrected textured 3d-panels on Z_buffered image planes.

  Purpose:
    3d graphics require very fast rendering routines to quickly produce
    images.
    This unit attempts to render the given 3d panels as quickly as possible
    while still maintaining accuracy and versitility.

  How it works:
    This unit draws panels on the given image plane by rendering them from top
    to bottom.  The panels are produced as quickly as possible to avoid any
    unnecessary delay caused by having to re-draw points already rendered.
    To increase speed, the routines are as completely self contained as
    possible.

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
    1.00 - original version derived from Panels.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to correct Z-Depth rendering errors.  Now the code
           must reject panels with Z-depths less or equal to zero.
    1.21 - Updated code to use Trace unit.
    1.30 - Updated code for Delphi and Windows64.
    1.31 - Modified code to compile with new versions of Free Pascal. (3+)
    1.40 - Extensive modifications for Linux 64.
    1.41 - Updated code for tracing.
    1.42 - Alterations for additional speed.
    1.43 - Minor alterations for faster speed & smaller size.
    1.44 - Bug fixes and Additional enhancements for faster code.
    1.45 - Added Arm 32-bit assembler code and various fixes.
    1.46 - Minor tweaks to AMD 64 bit code.
    1.47 - Added Arm 64-bit assembler code.
    1.48 - Optimized Arm 64-bit assembler code.
    1.49 - Optimizations for AMD 64-bit assembler code.
    1.50 - More optimizations.

  Authors:
    Paul Renaud - 2015-2025, 1999-2003.

  Dedication:
    In the memory of St. Agnes.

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

Unit PnlTxt8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlays & Numeric co-processor }
    {$R-,S-}     { Turn off range checking & stack checking }
   {$EndIf}

    Uses
      ImgBase8,
      ImgCore8,
      PnlSort;

    Type
     { Defines the texture panel object type }
      Texture_Panel_Type = Object( Image_Type )
                             Procedure Internal_Draw_Texture_Panel( Texture: Image_Type; Var X_Array, Y_Array, Z_Array,
                                                                    I_Array, J_Array: Pass_Integer_Type; Points: Word );
                             Procedure Internal_Draw_Texture_Panel_Depth( Texture: Image_Type; Var X_Array, Y_Array, Z_Array,
                                                                          I_Array, J_Array: Pass_Integer_Type; Points: Word );
                             Procedure Internal_Draw_Shaded_Texture_Panel( Texture: Image_Type; Var X_Array, Y_Array,
                                                                           Z_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                           Var S_Array: Pass_Byte_Type; Points: Word );
                             Procedure Internal_Draw_Shaded_Texture_Panel_Depth( Texture: Image_Type; Var X_Array, Y_Array,
                                                                                 Z_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                                 Var S_Array: Pass_Byte_Type; Points: Word );
                             Procedure Internal_Draw_Colored_Texture_Panel( Texture: Image_Type; Var X_Array, Y_Array, Z_Array,
                                                                            I_Array, J_Array: Pass_Integer_Type; Var R_Array,
                                                                            B_Array, G_Array: Pass_Byte_Type; Points: Word );
                             Procedure Internal_Draw_Colored_Texture_Panel_Depth( Texture: Image_Type; Var X_Array, Y_Array,
                                                                                  Z_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                                  Var R_Array, B_Array,
                                                                                  G_Array: Pass_Byte_Type; Points: Word );
                           End;

{----------------------------------------------------------------------------}

  Implementation

    { This switch generates assembler code }
     {$UnDef Optimize}
     {$Define Optimize}

    { This switch alters the code for speedier processing }
     {$UnDef Faster}
     {$Define Faster}

    { This switch generates alternative AMD 64-bit assembler code }
     {$UnDef Vector}
     {$Define Vector}

    { This switch uses Arm 64-bit neon assembler code }
     {$UnDef Vector2}
     {$Define Vector2}

    { This switch adds additional debugging information. }
     {$UnDef Trace}
     {$Define noTrace}

    { This switch generates additional debugging code }
     {$UnDef Debug}
     {$Define noDebug}

   { This switch adds additional prefetching code with AMD 64-bit assembler }
    {$Define PreFetch}

    { This switch generates additional debugging code }
     {$Define ErrorDialog}

   { Bug in verions 3+ of Free Pascal will not compile AMD64 assembler properly }
    {$UnDef ErrorOverride}
    {$IfDef FreePascal}
     {$IfDef AMD64}
      {$IfDef Ver3}
       {$Define ErrorOverride}
      {$EndIf}
     {$EndIf} {AMD64}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf} {FP}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Images8,
      ImgSprt8,
      MiscBase,
      PnlCore,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Shades8;

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Don't change any of these values without re-writing the assembler code }
      Shift_Control: LongInt = $10000;
      Shift_Value = 16;
      My_Max_Intensity: LongInt = Max_Intensity;
      My_Change: LongInt = 256;

      Shade_Level_Size = SizeOf( Shade_Level_Type );

     { Used for checking values }
      Million = 1000000;

    Type
     { This is used for remapping the palette - DO NOT CHANGE! }
      Byte_Array = packed Array[ 0 .. 255 ] of Byte;

     { This holds the array points - DO NOT CHANGE! }
      Points_Array = packed Array[ 1 .. Max_Points ] of Word_Type;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***********************************************************

  Procedure:  Texture panel type - Internal draw texture panel.

    This procedure draws a perspective corrected textured
    color panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Internal_Draw_Texture_Panel( Texture: Image_Type; Var X_Array, Y_Array, Z_Array,
                                                              I_Array, J_Array: Pass_Integer_Type; Points: Word );
      Const
        Title = 'Texture_Panel_Type.Internal_Draw_Texture_Panel';
      Var
        D_Left,
        D_Right,
        Top_LeftS,
        Top_RightS: Side_Record_Type;
       {$IfDef Arm}
        Hold1,
       {$EndIf}
       {$IfDef AMD64}
        Hold1,
       {$EndIf}
        Where_A,
        Delta_V,
        Where_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Top_Left_Z,
        Top_Right_Z,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        Area_Pointer,
        Texture_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DeltaT,
        WhereT,
        DLeftT,
        DRightT,
        My_LeftT,
        My_RightT,
        Top_LeftT,
        Top_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Calc_I,
        Calc_J,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Shade,
        My_Color,
        My_X_Left,
        TemporaryL,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Texture_Width,
        Image_Height,
        Texture_Height,
        Texture_Offset,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_Z,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_Z,
        Shade_Level_Type_Size: LongInt;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Points,
        Right_Points: Points_Array;
        Left_Edges,
        Right_Edges: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Set up predefined texture limits }
          Texture_Width := Texture.X_Area;
          Texture_Height := Texture.Y_Area;
         { Clamp the texture points to the limits }
          For MIndex := 0 to Pred( Points ) do
            Begin
              If I_Array[ MIndex ] >= Texture_Width
                then
                  I_Array[ MIndex ] := Pred( Texture_Width )
                else
                  If I_Array[ MIndex ] < 0
                    then
                      I_Array[ MIndex ] := 0;
              If J_Array[ MIndex ] >= Texture_Height
                then
                  J_Array[ MIndex ] := Pred( Texture_Height )
                else
                  If J_Array[ MIndex ] < 0
                    then
                      J_Array[ MIndex ] := 0;
            End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_LeftS.X := X_Array[ 0 ];
          Top_RightS.X := Top_LeftS.X;
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left_Z := Z_Array[ 0 ];
          Top_Right_Z := Top_Left_Z;
          Top_LeftT.I := I_Array[ 0 ];
          Top_LeftT.J := J_Array[ 0 ];
          Top_RightT := Top_LeftT;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_RightS.X
                then
                  Begin
                    Top_RightS.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right_Z := Z_Array[ TIndex ];
                    Top_RightT.I := I_Array[ TIndex ];
                    Top_RightT.J := J_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_LeftS.X
                    then
                      Begin
                        Top_LeftS.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left_Z := Z_Array[ TIndex ];
                        Top_LeftT.I := I_Array[ TIndex ];
                        Top_LeftT.J := J_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_Z := Z_Array[ BIndex ];
          Bottom_Right_Z := Bottom_Left_Z;
          Bottom_LeftT.I := I_Array[ BIndex ];
          Bottom_LeftT.J := J_Array[ BIndex ];
          Bottom_RightT := Bottom_LeftT;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_LeftS.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_RightS.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_Z := Z_Array[ MIndex ];
                Bottom_LeftT.I := I_Array[ MIndex ];
                Bottom_LeftT.J := J_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_Z := Z_Array[ MIndex ];
                Bottom_RightT.I := I_Array[ MIndex ];
                Bottom_RightT.J := J_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 ) or ( Top_Left_Z = 0 ) or
             ( Top_Right_Z = 0 ) or ( Bottom_Left_Z = 0 ) or ( Bottom_Right_Z = 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Top_LeftS.V := 1.0 / Top_Left_Z;
          Top_RightS.V := 1.0 / Top_Right_Z;
          Bottom_Left_V := 1.0 / Bottom_Left_Z;
          Bottom_Right_V := 1.0 / Bottom_Right_Z;
          Top_LeftT.I := Top_LeftT.I * Top_LeftS.V;
          Top_LeftT.J := Top_LeftT.J * Top_LeftS.V;
          Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left_V;
          Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left_V;
          Top_RightT.I := Top_RightT.I * Top_RightS.V;
          Top_RightT.J := Top_RightT.J * Top_RightS.V;
          Bottom_RightT.I := Bottom_RightT.I * Bottom_Right_V;
          Bottom_RightT.J := Bottom_RightT.J * Bottom_Right_V;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
          DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
          DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
          DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
          DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
          Shade_Level_Type_Size := Shade_Level_Size;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
          Texture_Pointer := Texture.Image_Area;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  Area_Pointer^[ MOffset ] := My_Color;
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRight.I;
            Top_RightT.J := Top_RightT.J + DRight.J;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right;
                              DRight.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right;
                              DRight.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef AMD64}
                        Asm
                         { Repeat }
                          Mov RDi, Area_Pointer
                          MovSXD RBx, MOffset
                          Mov RSi, ZBuffer_Pointer
                          MovSD Xmm7, Where_V
                          MovSD Xmm8, WhereT.I
                          LEA RDi, [ RDi + RBx - 1 ]
                          MovSD Xmm9, WhereT.J
                          LEA RSi, [ RSi + RBx * 2 - 2 ]
                         {$IfDef Prefetch}
                          Prefetch [ RSi ]
                         {$EndIf}
                          MovSD Xmm6, DeltaT.I
                          MovSD Xmm5, DeltaT.J
                          MovSD Xmm4, Delta_V
                          MovSD Xmm3, Hold1
                          Mov R8, Texture_Pointer
                          Mov R9d, Where_X
                          Mov R10d, Amount
                          Mov R11d, Image_Width
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test R9d, R9d
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                          VDivSD Xmm0, Xmm3, Xmm7
                         {$IfDef Prefetch}
                          Prefetch [ RSi + 2 ]
                         {$EndIf}
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX EAx, word ptr [ RSi ]
                         { Check_Z := Trunc( Where_A ) }
                          CvtSD2SI ECx, Xmm0
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          VMulSD Xmm1, Xmm9, Xmm0
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          VMulSD Xmm2, Xmm8, Xmm0
                          CvtTSD2SI RAx, Xmm1
                          CvtTSD2SI RBx, Xmm2
                         { If ( Calc_I < Texture_Width ) & ( Calc_I >= 0 ) &
                              ( Calc_J < Texture_Height ) & ( Calc_J >= 0 ) then }
                          Test EAx, EAx
                          JL @Over3
                          Test EBx, EBx
                          JL @Over3
                          MovSXD RDx, Texture_Width
                          Cmp EAx, Texture_Height
                          JGE @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul RDx
                          Add RBx, RAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          Mov Al, [ R8 + RBx ]
                         { If My_Color <> Clear then }
                          Test Al, Al
                          JZ @Over3
                         { ZBuffer_Pointer^[ MOffset ] := Check_Z }
                          Mov [ RSi ], Cx
                         { Area_Pointer^[ MOffset ] := My_Color }
                          Mov [ RDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm7, Xmm4
                         { WhereT.J := WhereT.J + DeltaT.J }
                          AddSD Xmm9, Xmm5
                         { WhereT.I := WhereT.I + DeltaT.I }
                          AddSD Xmm8, Xmm6
                         { Inc( Where_X ) }
                          Inc R9d
                         { Inc( MOffset ) }
                          Inc RDi
                          LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                         { Dec( Amount ) }
                          Dec R10d
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Cmp R9d, R11d
                          JLE @Inner_Loop
                          @Exit:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11',
                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  Area_Pointer^[ MOffset ] := My_Color;
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Asm
                          PushAD
                          FInit
                         { Repeat }
                          Mov EBx, MOffset
                          Mov EDi, Area_Pointer
                          Mov ESi, ZBuffer_Pointer
                          LEA EDi, [ EDi + EBx - 1 ]
                          LEA ESi, [ ESi + EBx * 2 - 2 ]
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp Where_X, 0
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FLd1
                          FDiv Where_V
                          MovZX EAx, word ptr [ ESi ]
                          FISt Check_Z
                          FWait
                          Mov ECx, Check_Z
                          FStP Where_A
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          Mov EDx, Texture_Width
                          FIStP Calc_J
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Mov EAx, Calc_J
                          FMul Where_A
                          Test EAx, EAx
                          FIStP Calc_I
                          JL @Over3
                          Cmp EAx, Texture_Height
                          FWait
                          Mov EBx, Calc_I
                          JGE @Over3
                          Test EBx, EBx
                          JL @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Push EDi
                          Mul EDx
                          Mov EDi, Texture_Pointer
                          Add EBx, EAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX EAx, byte ptr [ EDi + EBx ]
                          Pop EDi
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over3
                         { ZBuffer_Pointer^[ MOffset ] := Check_Z }
                          Mov [ ESi ], Cx
                         { Area_Pointer^[ MOffset ] := My_Color }
                          Mov [ EDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                          FAdd Delta_V
                         { Inc( Where_X ) }
                          Inc Where_X
                          FStP Where_V
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          FAdd DeltaT.J
                         { Inc( MOffset ) }
                          Inc EDi
                          FStP WhereT.J
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                          Add ESi, 2
                          FAdd DeltaT.I
                         { Dec( Amount ) }
                          Dec Amount
                          FStP WhereT.I
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          Mov EAx, Where_X
                          JLE @Exit
                          Cmp EAx, Image_Width
                          JLE @Inner_Loop
                          @Exit:
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          Dec Bx
                          LEs Si, ZBuffer_Pointer
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over1
                          JG @Okay
                          Test Ax, Ax
                          JBE @Over1
                          @Okay:
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                          FLd1
                          FDiv Where_V
                          FISt Check_Z
                          FStP Where_A
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over1
                          Mov Cx, word ptr Check_Z
                          Cmp [ Es:Si ], Cx
                          JBE @Over1
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                          FMul Where_A
                          FIStP Calc_I
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          FIStP Calc_J
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Cmp word ptr Calc_I + 2, 0
                          JNE @Over1
                          Mov Bx, word ptr Calc_I
                          Test Bx, Bx
                          JB @Over1
                          Cmp Bx, word ptr Texture_Width
                          JAE @Over1
                          Cmp word ptr Calc_J + 2, 0
                          JNE @Over1
                          Mov Ax, word ptr Calc_J
                          Test Ax, Ax
                          JB @Over1
                          Cmp Ax, word ptr Texture_Height
                          JAE @Over1
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Push Es
                          Mul word ptr Texture_Width
                          Add Bx, Ax
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          LEs Di, Texture_Pointer
                          XOr Ah, Ah
                          Mov Al, byte ptr [ Es:Di + Bx ]
                          Pop Es
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                         { Area_Pointer^[ MOffset ] := My_Color }
                          Push Es
                          LEs Di, Area_Pointer
                          Mov Bx, word ptr MOffset
                          Mov [ Es:Di + Bx ], Al
                          Pop Es
                          @Over1:
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          FAdd DeltaT.I
                          AdC word ptr Where_X + 2, 0
                          FStP WhereT.I
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          AdC word ptr MOffset + 2, 0
                          FAdd DeltaT.J
                          Add Si, 2
                          FStP WhereT.J
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          FAdd Delta_V
                          SbB word ptr Amount + 2, 0
                          FStP Where_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @Okay2
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @Okay2:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          JL @Inner_Loop
                          Cmp Ax, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                         (* Repeat *)
                          LdR R2, MOffset
                          LdR R5, ZBuffer_Pointer
                          LdR R6, Area_Pointer
                          Sub R2, R2, #1
                          Add R5, R5, R2, LSL #1
                          Add R6, R6, R2
                          LdR R7, Where_X
                          LdR R8, Amount
                          LdR R9, Image_Width
                          FLdD D2, Where_V
                          FLdD D3, WhereT.J
                          FLdD D5, DeltaT.I
                          FLdD D6, DeltaT.J
                          FLdD D7, Delta_V
                          FLdD D8, WhereT.I
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp R7, #0
                          BLE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FLdD D1, Hold1
                          FDivD D4, D1, D2
                         (* Check_Z := Trunc( Where_A ) *)
                          FToSID S0, D4
                          FMRS R3, S0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH R1, [ R5 ]
                          Cmp R1, R3
                          BLE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FMulD D0, D3, D4
                          FtoSID S0, D0
                          FMRS R1, S0
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FMulD D1, D8, D4
                          FtoSID S0, D1
                          FMRS R2, S0
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp R1, #0
                          BLt .LOver
                          Cmp R2, #0
                          BLt .LOver
                          LdR R0, Texture_Height
                          Cmp R1, R0
                          BGE .LOver
                          LdR R4, Texture_Width
                          Cmp R2, R4
                          BGE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          LdR R0, Texture_Pointer
                          MlA R2, R1, R4, R2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB R1, [ R0, R2 ]
                         (* If My_Color <> Clear then *)
                          Cmp R1, #0
                          BEq .LOver
                         (* ZBuffer_Pointer^[ MOffset ] := Check_Z *)
                          StRH R3, [ R5 ]
                         (* Area_Pointer^[ MOffset ] := My_Color *)
                          StRB R1, [ R6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D7
                         (* Inc( Where_X ) *)
                          Add R7, R7, #1
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FAddD D0, D8, D5
                          FCpyD D8, D0     (* This avoids amy problems in vector mode *)
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FAddD D3, D3, D6
                         (* Inc( MOffset ) *)
                          Add R6, R6, #1
                          Add R5, R5, #2
                         (* Dec( Amount ) *)
                          SubS R8, R8, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LExit
                          Cmp R7, R9
                          BLE .LInnerLoop
                          .LExit:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  Area_Pointer^[ MOffset ] := My_Color;
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdRSW X2, MOffset
                          LdR X5, ZBuffer_Pointer
                          LdR X6, Area_Pointer
                          Sub X2, X2, #1
                          LdR W7, Where_X
                          LdR W8, Amount
                          Add X5, X5, X2, LSL #1
                          Add X6, X6, X2
                          LdR W9, Image_Width
                          LdR X10, Texture_Pointer
                          LdR W11, Texture_Height
                          LdR W12, Texture_Width
                          LdR D2, Where_V
                          LdR D3, Delta_V
                          LdP D5, D6, DeltaT
                          LdP D7, D8, WhereT
                          LdR D9, Hold1
                         (* Repeat *)
                          .Loop:
                         (* If Where_X > 0 then *)
                          Cmp W7, WZR
                          B.LE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDiv D4, D9, D2
                         (* Check_Z := Trunc( Where_A ) *)
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH W1, [ X5 ]
{$IfDef Old}
PrFM PLdL1Strm, [ X5, #2 ]
{$EndIf}
                          FCvTZS W3, D4
                          Cmp W1, W3
                          B.LE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FMul D0, D8, D4
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FMul D1, D7, D4
                          FCvTZS W1, D0
                          FCvTZS W2, D1
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp W1, WZR
                          B.Lt .LOver
                          Cmp W2, WZR
                          B.Lt .LOver
                          Cmp W1, W11
                          B.GE .LOver
                          Cmp W2, W12
                          B.GE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          MAdd W4, W1, W12, W2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB W1, [ X10, X4 ]
                         (* If My_Color <> Clear then *)
                          CBZ W1, .LOver
                         (* ZBuffer_Pointer^[ MOffset ] := Check_Z *)
                          StRH W3, [ X5 ]
                         (* Area_Pointer^[ MOffset ] := My_Color *)
                          StRB W1, [ X6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D3
                         (* Inc( Where_X ) *)
                          Add W7, W7, #1
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FAdd D7, D7, D5
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FAdd D8, D8, D6
                         (* Inc( MOffset ) *)
                          Add X6, X6, #1
                          Add X5, X5, #2
                         (* Dec( Amount ) *)
                          SubS W8, W8, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LExit
                          Cmp W7, W9
                          B.LE .Loop
                          .LExit:
                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'W11', 'W12',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  Area_Pointer^[ MOffset ] := My_Color;
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
             { Top_LeftT.? := Top_LeftT.? + DLeftT.? }
              MovUPD Xmm0, Top_LeftT
              MovUPD Xmm1, DLeftT
             { Top_LeftS.? := Top_LeftS.? + D_Left.? }
              MovUPD Xmm2, Top_LeftS
              MovUPD Xmm3, D_Left
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_LeftT, Xmm0
              MovUPD Top_LeftS, Xmm2
             { Top_RightT.? := Top_RightT.? + DRightT.? }
              MovUPD Xmm0, Top_RightT
              MovUPD Xmm1, DRightT
             { Top_RightS.? := Top_RightS.? + D_Right.? }
              MovUPD Xmm2, Top_RightS
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_RightT, Xmm0
              MovUPD Top_RightS, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef Vector2}
            Asm
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdR Q0, Top_LeftT
              LdR Q1, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdR Q2, Top_RightT
              LdR Q3, DRightT
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdR Q4, Top_LeftS
              LdR Q5, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdR Q6, Top_RightS
              LdR Q7, D_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.2D, V4.2D, V5.2D
              FAdd V6.2D, V6.2D, V7.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
              .Long 0x4E67D4C6  (* FAdd V6.2D,V6.2D,V7.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_LeftT
              StR Q2, Top_RightT
              StR Q4, Top_LeftS
              StR Q6, Top_RightS
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdP D0, D1, Top_LeftT
              LdP D2, D3, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdP D4, D5, Top_RightT
              LdP D6, D7, DRightT
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftT
              StP D4, D5, Top_RightT
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdP D0, D1, Top_LeftS
              LdP D2, D3, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdP D4, D5, Top_RightS
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftS
              StP D4, D5, Top_RightS
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Vector2}
           {$Else}
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Internal draw texture panel depth.

    This procedure draws a perspective corrected textured
    color panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Internal_Draw_Texture_Panel_Depth( Texture: Image_Type; Var X_Array, Y_Array, Z_Array,
                                                                    I_Array, J_Array: Pass_Integer_Type; Points: Word );
      Const
        Title = 'Texture_Panel_Type.Internal_Draw_Texture_Panel_Depth';
      Var
        Where_A,
        Delta_V,
        Where_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Top_Left_Z,
        Top_Right_Z,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        D_Left,
        D_Right,
        Top_LeftS,
        Top_RightS: Side_Record_Type;
       {$IfDef AMD64}
        Hold1: Double;
        Color_Table_Pointer: Pointer;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
        Color_Table_Pointer: Pointer;
       {$EndIf}
        Area_Pointer,
        Texture_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DeltaT,
        WhereT,
        DLeftT,
        DRightT,
        My_LeftT,
        My_RightT,
        Top_LeftT,
        Top_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Calc_I,
        Calc_J,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Shade,
        My_Color,
        My_X_Left,
        TemporaryL,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Texture_Width,
        Texture_Height,
        Texture_Offset,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_Z,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_Z,
        Shade_Level_Type_Size: LongInt;
        My_Result,
        Left_Edges,
        Right_Edges: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Points,
        Right_Points: Points_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Set up predefined texture limits }
          Texture_Width := Texture.X_Area;
          Texture_Height := Texture.Y_Area;
         { Clamp the texture points to the limits }
          For MIndex := 0 to Pred( Points ) do
            Begin
              If I_Array[ MIndex ] >= Texture_Width
                then
                  I_Array[ MIndex ] := Pred( Texture_Width )
                else
                  If I_Array[ MIndex ] < 0
                    then
                      I_Array[ MIndex ] := 0;
              If J_Array[ MIndex ] >= Texture_Height
                then
                  J_Array[ MIndex ] := Pred( Texture_Height )
                else
                  If J_Array[ MIndex ] < 0
                    then
                      J_Array[ MIndex ] := 0;
            End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_LeftS.X := X_Array[ 0 ];
          Top_RightS.X := Top_LeftS.X;
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left_Z := Z_Array[ 0 ];
          Top_Right_Z := Top_Left_Z;
          Top_LeftT.I := I_Array[ 0 ];
          Top_LeftT.J := J_Array[ 0 ];
          Top_RightT := Top_LeftT;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_RightS.X
                then
                  Begin
                    Top_RightS.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right_Z := Z_Array[ TIndex ];
                    Top_RightT.I := I_Array[ TIndex ];
                    Top_RightT.J := J_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_LeftS.X
                    then
                      Begin
                        Top_LeftS.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left_Z := Z_Array[ TIndex ];
                        Top_LeftT.I := I_Array[ TIndex ];
                        Top_LeftT.J := J_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_Z := Z_Array[ BIndex ];
          Bottom_Right_Z := Bottom_Left_Z;
          Bottom_LeftT.I := I_Array[ BIndex ];
          Bottom_LeftT.J := J_Array[ BIndex ];
          Bottom_RightT := Bottom_LeftT;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_LeftS.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_RightS.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_Z := Z_Array[ MIndex ];
                Bottom_LeftT.I := I_Array[ MIndex ];
                Bottom_LeftT.J := J_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_Z := Z_Array[ MIndex ];
                Bottom_RightT.I := I_Array[ MIndex ];
                Bottom_RightT.J := J_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 ) or ( Top_Left_Z = 0 ) or
             ( Top_Right_Z = 0 ) or ( Bottom_Left_Z = 0 ) or ( Bottom_Right_Z = 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Top_LeftS.V := 1.0 / Top_Left_Z;
          Top_RightS.V := 1.0 / Top_Right_Z;
          Bottom_Left_V := 1.0 / Bottom_Left_Z;
          Bottom_Right_V := 1.0 / Bottom_Right_Z;
          Top_LeftT.I := Top_LeftT.I * Top_LeftS.V;
          Top_LeftT.J := Top_LeftT.J * Top_LeftS.V;
          Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left_V;
          Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left_V;
          Top_RightT.I := Top_RightT.I * Top_RightS.V;
          Top_RightT.J := Top_RightT.J * Top_RightS.V;
          Bottom_RightT.I := Bottom_RightT.I * Bottom_Right_V;
          Bottom_RightT.J := Bottom_RightT.J * Bottom_Right_V;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
          DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
          DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
          DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
          DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Shade_Level_Type_Size := Shade_Level_Size;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
          Texture_Pointer := Texture.Image_Area;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_V_Right := Top_RightS.V;
                  My_LeftT := Top_LeftT;
                  My_RightT := Top_RightT;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
          Color_Table_Pointer := @Color_Table;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
          Color_Table_Pointer := @Color_Table;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_V_Right := Top_RightS.V;
                  My_LeftT := Top_LeftT;
                  My_RightT := Top_RightT;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Amount := Succ( My_X_Right - My_X_Left );
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef AMD64}
                        Asm
                         { Repeat }
                          Mov RDi, Area_Pointer
                          MovSXD RBx, MOffset
                          Mov RSi, ZBuffer_Pointer
                          MovSD Xmm7, Where_V
                          LEA RDi, [ RDi + RBx - 1 ]
                          MovSD Xmm8, WhereT.I
                          LEA RSi, [ RSi + RBX * 2 - 2 ]
                         {$IfDef Prefetch}
                          Prefetch [ RSi ]
                         {$EndIf}
                          MovSD Xmm6, WhereT.J
                          MovSD Xmm5, DeltaT.I
                          MovSD Xmm4, DeltaT.J
                          MovSD Xmm3, Delta_V
                          Mov R8, Texture_Pointer
                          Mov R9d, Where_X
                          Mov R10d, Amount
                          MovSD Xmm9, Hold1
                          Mov R11d, Image_Width
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test R9d, R9d
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                          VDivSD Xmm0, Xmm9, Xmm7
                         {$IfDef Prefetch}
                          Prefetch [ RSi + 2 ]
                         {$EndIf}
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX EAx, word ptr [ RSi ]
                         { Check_Z := Trunc( Where_A ) }
                          CvtSD2SI ECx, Xmm0
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          VMulSD Xmm1, Xmm6, Xmm0
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          VMulSD Xmm2, Xmm8, Xmm0
                          CvtTSD2SI RAx, Xmm1
                          CvtTSD2SI RBx, Xmm2
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          Test EAx, EAx
                          JL @Over3
                          Test EBx, EBx
                          JL @Over3
                          MovSXD RDx, Texture_Width
                          Cmp EAx, Texture_Height
                          JGE @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul RDx
                          Add RBx, RAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX RAx, byte ptr [ R8 + RBx ]
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over3
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RSi ], Cx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR RCx, Shift_Amount
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Color, Shade ] }
                          And RCx, Max_Depth
                          ShL RAx, Max_Depth_Bits
                          Add RCx, Color_Table_Pointer
                          Mov Al, byte ptr [ RAx + RCx ]
                          Mov [ RDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm7, Xmm3
                         { Inc( Where_X ) }
                          Inc R9d
                         { WhereT.J := WhereT.J + DeltaT.J }
                          AddSD Xmm6, Xmm4
                         { Inc( MOffset ) }
                          Inc RDi
                         { WhereT.I := WhereT.I + DeltaT.I }
                          LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                          AddSD Xmm8, Xmm5
                         { Dec( Amount ) }
                          Dec R10d
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Cmp R9d, R11d
                          JLE @Inner_Loop
                          @Exit:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11',
                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Asm
                          PushAD
                          FInit
                         { Repeat }
                          Mov EBx, MOffset
                          Mov EDi, Area_Pointer
                          Mov ESi, ZBuffer_Pointer
                          LEA EDi, [ EDi + EBx - 1 ]
                          LEA ESi, [ ESi + EBx * 2 - 2 ]
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp Where_X, 0
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FLd1
                          FDiv Where_V
                          MovZX EAx, word ptr [ ESi ]
                          FISt Check_Z
                          FWait
                          Mov ECx, Check_Z
                          FStP Where_A
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          Mov EDx, Texture_Width
                          FIStP Calc_J
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Mov EAx, Calc_J
                          FMul Where_A
                          Test EAx, EAx
                          FIStP Calc_I
                          JL @Over3
                          Cmp EAx, Texture_Height
                          FWait
                          Mov EBx, Calc_I
                          JGE @Over3
                          Test EBx, EBx
                          JL @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Push EDi
                          Mul EDx
                          Mov EDi, Texture_Pointer
                          Add EBx, EAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX EAx, byte ptr [ EDi + EBx ]
                          Pop EDi
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over3
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Cx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR ECx, Shift_Amount
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Color, Shade ] }
                          And ECx, Max_Depth
                          ShL EAx, Max_Depth_Bits
                          Mov Al, byte ptr Color_Table[ EAx + ECx ]
                          Mov [ EDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                          FAdd Delta_V
                         { Inc( Where_X ) }
                          Inc Where_X
                          FStP Where_V
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          FAdd DeltaT.J
                         { Inc( MOffset ) }
                          Inc EDi
                          FStP WhereT.J
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                          Add ESi, 2
                          FAdd DeltaT.I
                         { Dec( Amount ) }
                          Dec Amount
                          FStP WhereT.I
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Mov EAx, Where_X
                          Cmp EAx, Image_Width
                          JLE @Inner_Loop
                          @Exit:
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                          FInit
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          Dec Bx
                          LEs Si, ZBuffer_Pointer
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over1
                          JG @Okay
                          Test Ax, Ax
                          JBE @Over1
                          @Okay:
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                          FLd1
                          FDiv Where_V
                          FISt Check_Z
                          FStP Where_A
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over1
                          Mov Cx, word ptr Check_Z
                          Cmp [ Es:Si ], Cx
                          JBE @Over1
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                          FMul Where_A
                          FIStP Calc_I
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          FIStP Calc_J
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Cmp word ptr Calc_I + 2, 0
                          JNE @Over1
                          Mov Bx, word ptr Calc_I
                          Test Bx, Bx
                          JB @Over1
                          Cmp Bx, word ptr Texture_Width
                          JAE @Over1
                          Cmp word ptr Calc_J + 2, 0
                          JNE @Over1
                          Mov Ax, word ptr Calc_J
                          Test Ax, Ax
                          JB @Over1
                          Cmp Ax, word ptr Texture_Height
                          JAE @Over1
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Push Es
                          Mul word ptr Texture_Width
                          Add Bx, Ax
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          LEs Di, Texture_Pointer
                          XOr Ah, Ah
                          Mov Dx, Cx
                          Mov Al, byte ptr [ Es:Di + Bx ]
                         { And Cx, $7FFF }
                          Pop Es
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov Cl, Shift_Amount
                          ShR Dx, Cl
                          And Dx, Max_Depth
                         { Area_Pointer^[ MOffset ] := Color_Table[ Shade_Level[ My_Color ], Shade ] }
                          Push Es
                          Mov Cl, Max_Depth_Bits
                          Mov Bx, Ax
                          ShL Bx, Cl
                          LEA Di, Color_Table
                          Add Bx, Dx
                          Mov Al, [ Ds: Di + Bx ]
                          LEs Di, Area_Pointer
                          Mov Bx, word ptr MOffset
                          Mov [ Es:Di + Bx ], Al
                          Pop Es
                          @Over1:
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          FAdd DeltaT.I
                          AdC word ptr Where_X + 2, 0
                          FStP WhereT.I
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          AdC word ptr MOffset + 2, 0
                          FAdd DeltaT.J
                          Add Si, 2
                          FStP WhereT.J
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          FAdd Delta_V
                          SbB word ptr Amount + 2, 0
                          FStP Where_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @Okay2
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @Okay2:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          JL @Inner_Loop
                          Cmp Ax, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                         (* Repeat *)
                          LdR R2, MOffset
                          LdR R5, ZBuffer_Pointer
                          LdR R6, Area_Pointer
                          Sub R2, R2, #1
                          Add R5, R5, R2, LSL #1
                          Add R6, R6, R2
                          LdR R7, Where_X
                          LdR R8, Amount
                          LdR R9, Image_Width
                          FLdD D2, Where_V
                          FLDD D4, Delta_V
                          FLdD D5, DeltaT.I
                          FLdD D6, DeltaT.J
                          FLdD D7, Hold1
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp R7, #0
                          BLE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDivD D3, D7, D2
                         (* Check_Z := Trunc( Where_A ) *)
                          FtoSID S0, D3
                          FMRS R3, S0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH R1, [ R5 ]
                          Cmp R1, R3
                          BLE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FLdD D1, WhereT.J
                          FMulD D0, D1, D3
                          FtoSID S0, D0
                          FMRS R1, S0
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FLdD D1, WhereT.I
                          FMulD D0, D1, D3
                          FtoSID S0, D0
                          FMRS R2, S0
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp R1, #0
                          BLt .LOver
                          Cmp R2, #0
                          BLt .LOver
                          LdR R0, Texture_Height
                          Cmp R1, R0
                          BGE .LOver
                          LdR R4, Texture_Width
                          Cmp R2, R4
                          BGE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          MlA R2, R1, R4, R2
                          LdR R0, Texture_Pointer
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB R1, [ R0, R2 ]
                         (* If My_Color <> Clear then *)
                          Cmp R1, #0
                          BEq .LOver
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R3, [ R5 ]
                         (* Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                          LSR R3, R3, Shift_Amount
                          And R3, R3, Max_Depth
                         (* Area_Pointer^[ MOffset ] := Color_Table[ My_Color, Shade ] *)
                          LSL R1, R1, Max_Depth_Bits
                          LdR R0, Color_Table_Pointer
                          Add R1, R1, R3
                          LdRB R1, [ R0, R1 ]
                          StRB R1, [ R6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D4
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FLdD D1, WhereT.I
                          FAddD D0, D1, D5
                          FStD D0, WhereT.I
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FLdD D1, WhereT.J
                          FAddD D0, D1, D6
                          FStD D0, WhereT.J
                         (* Inc( Where_X ) *)
                          Add R7, R7, #1
                         (* Inc( MOffset ) *)
                          Add R6, R6, #1
                          Add R5, R5, #2
                         (* Dec( Amount ) *)
                          SubS R8, R8, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LExit
                          Cmp R7, R9
                          BLE .LInnerLoop
                          .LExit:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdRSW X2, MOffset
                          LdR X5, ZBuffer_Pointer
                          LdR X6, Area_Pointer
                          Sub X2, X2, #1
                          LdR W7, Where_X
                          LdR W8, Amount
                          Add X5, X5, X2, LSL #1
                          Add X6, X6, X2
                          LdR W9, Image_Width
                          LdR X10, Texture_Pointer
                          LdR X11, Color_Table_Pointer
                          LdR W12, Texture_Height
                          LdR W13, Texture_Width
                          LdR D2, Where_V
                          LdR D4, Delta_V
                          LdP D5, D6, DeltaT
                          LdR D7, Hold1
                          LdP D8, D9, WhereT
                         (* Repeat *)
                          .Loop:
                         (* If Where_X > 0 then *)
                          Cmp W7, WZR
                          B.LE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDiv D3, D7, D2
                         (* Check_Z := Trunc( Where_A ) *)
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH W1, [ X5 ]
                          FCvTZS W3, D3
                          Cmp W1, W3
                          B.LE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FMul D1, D9, D3
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FMul D0, D8, D3
                          FCvTZS W1, D1
                          FCvTZS W2, D0
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp W1, WZR
                          B.Lt .LOver
                          Cmp W2, WZR
                          B.Lt .LOver
                          Cmp W1, W12
                          B.GE .LOver
                          Cmp W2, W13
                          B.GE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          MAdd W2, W1, W13, W2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB W1, [ X10, X2 ]
                         (* If My_Color <> Clear then *)
                          CBZ W1, .LOver
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH W3, [ X5 ]
                         (* Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                          LSR W3, W3, Shift_Amount
                          And X3, X3, Max_Depth
                         (* Area_Pointer^[ MOffset ] := Color_Table[ My_Color, Shade ] *)
                         {$IfDef SmartCompiler}
                          Add X1, X3, X1, LSL Max_Depth_Bits
                         {$Else}
                          LSL X1, X1, Max_Depth_Bits
                          Add X1, X3, X1
                         {$EndIf}
                          LdRB W1, [ X11, X1 ]
                          StRB W1, [ X6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D4
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FAdd D8, D8, D5
                          FAdd D9, D9, D6
                         (* Inc( Where_X ) *)
                          Add W7, W7, #1
                         (* Inc( MOffset ) *)
                          Add X6, X6, #1
                          Add X5, X5, #2
                         (* Dec( Amount ) *)
                          SubS W8, W8, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LExit
                          Cmp W7, W9
                          B.LE .Loop
                          .LExit:
                          StP D8, D9, WhereT
                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'W12', 'W13', 'X14',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
             { Top_LeftT.? := Top_LeftT.? + DLeftT.? }
              MovUPD Xmm0, Top_LeftT
              MovUPD Xmm1, DLeftT
             { Top_LeftS.? := Top_LeftS.? + D_Left.? }
              MovUPD Xmm2, Top_LeftS
              MovUPD Xmm3, D_Left
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_LeftT, Xmm0
              MovUPD Top_LeftS, Xmm2
             { Top_RightT.? := Top_RightT.? + DRightT.? }
              MovUPD Xmm0, Top_RightT
              MovUPD Xmm1, DRightT
             { Top_RightS.? := Top_RightS.? + D_Right.? }
              MovUPD Xmm2, Top_RightS
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_RightT, Xmm0
              MovUPD Top_RightS, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef uVector2}
{Untested beta code - due to assembler range problems}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdR Q0, Top_LeftS
              LdR Q1, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdR Q2, Top_RightS
              LdR Q3, D_Right
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdR Q4, Top_LeftT
              LdR Q5, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdR Q6, Top_RightT
              LdR Q7, DRightT
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.2D, V4.2D, V5.2D
              FAdd V6.2D, V6.2D, V7.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
              .Long 0x4E67D4C6  (* FAdd V6.2D,V6.2D,V7.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_LeftS
              StR Q2, Top_RightS
              StR Q4, Top_LeftT
              StR Q6, Top_RightT
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdP D0, D1, Top_LeftS
              LdP D2, D3, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdP D4, D5, Top_RightS
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftS
              StP D4, D5, Top_RightS
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdP D0, D1, Top_LeftT
              LdP D2, D3, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdP D4, D5, Top_RightT
              LdP D6, D7, DRightT
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftT
              StP D4, D5, Top_RightT
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Vector2}
           {$Else}
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Internal draw shaded texture panel.

    This procedure draws a perspective corrected textured
    color panel with shading on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Internal_Draw_Shaded_Texture_Panel( Texture: Image_Type; Var X_Array, Y_Array,
                                                                     Z_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                     Var S_Array: Pass_Byte_Type; Points: Word );
      Const
        Title = 'Texture_Panel_Type.Internal_Draw_Shaded_Texture_Panel';
      Var
        D_Left,
        D_Right,
        Top_LeftS,
        Top_RightS: Side_Record_Type;
        Where_A,
        Delta_V,
        Where_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Top_Left_Z,
        Top_Right_Z,
        Bottom_Left_V,
        Bottom_Right_V: Double;
       {$IfDef Arm}
        Hold1: Double;
        Shade_Table_Pointer: Pointer;
       {$EndIf}
        Area_Pointer,
        Texture_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DeltaT,
        WhereT,
        DLeftT,
        DRightT,
        My_LeftT,
        My_RightT,
        Top_LeftT,
        Top_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
       {$IfDef AMD64}
        Shade_Table_Pointer: Pointer;
        Hold1: Double;
        Local_Change,
        Local_Max_Intensity,
        Local_Shift_Control: Single;
       {$EndIf}
        Ds_Left,
        Ds_Right,
        My_S_Left,
        My_S_Right,
        Top_Left_S,
        Top_Right_S: Single;
        Calc_I,
        Calc_J,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Where_S,
        Delta_S,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Shade,
        My_Color,
        My_X_Left,
        TemporaryL,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Texture_Width,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_S,
        Bottom_Left_Z,
        Texture_Height,
        Texture_Offset,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S,
        Bottom_Right_Z,
        Shade_Level_Type_Size: LongInt;
        My_Result,
        Left_Edges,
        Right_Edges: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Points,
        Right_Points: Points_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Set up predefined texture limits }
          Texture_Width := Texture.X_Area;
          Texture_Height := Texture.Y_Area;
         { Clamp the texture points to the limits }
          For MIndex := 0 to Pred( Points ) do
            Begin
              If I_Array[ MIndex ] >= Texture_Width
                then
                  I_Array[ MIndex ] := Pred( Texture_Width )
                else
                  If I_Array[ MIndex ] < 0
                    then
                      I_Array[ MIndex ] := 0;
              If J_Array[ MIndex ] >= Texture_Height
                then
                  J_Array[ MIndex ] := Pred( Texture_Height )
                else
                  If J_Array[ MIndex ] < 0
                    then
                      J_Array[ MIndex ] := 0;
            End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_LeftS.X := X_Array[ 0 ];
          Top_RightS.X := Top_LeftS.X;
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left_Z := Z_Array[ 0 ];
          Top_Right_Z := Top_Left_Z;
          Top_Left_S := S_Array[ 0 ];
          Top_Right_S := Top_Left_S;
          Top_LeftT.I := I_Array[ 0 ];
          Top_LeftT.J := J_Array[ 0 ];
          Top_RightT := Top_LeftT;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_RightS.X
                then
                  Begin
                    Top_RightS.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right_Z := Z_Array[ TIndex ];
                    Top_Right_S := S_Array[ TIndex ];
                    Top_RightT.I := I_Array[ TIndex ];
                    Top_RightT.J := J_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_LeftS.X
                    then
                      Begin
                        Top_LeftS.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left_Z := Z_Array[ TIndex ];
                        Top_Left_S := S_Array[ TIndex ];
                        Top_LeftT.I := I_Array[ TIndex ];
                        Top_LeftT.J := J_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_Z := Z_Array[ BIndex ];
          Bottom_Right_Z := Bottom_Left_Z;
          Bottom_Left_S := S_Array[ BIndex ];
          Bottom_Right_S := Bottom_Left_S;
          Bottom_LeftT.I := I_Array[ BIndex ];
          Bottom_LeftT.J := J_Array[ BIndex ];
          Bottom_RightT := Bottom_LeftT;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_LeftS.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_RightS.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_S := S_Array[ MIndex ];
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_Z := Z_Array[ MIndex ];
                Bottom_LeftT.I := I_Array[ MIndex ];
                Bottom_LeftT.J := J_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_S := S_Array[ MIndex ];
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_Z := Z_Array[ MIndex ];
                Bottom_RightT.I := I_Array[ MIndex ];
                Bottom_RightT.J := J_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 ) or ( Top_Left_Z = 0 ) or ( Top_Right_Z = 0 ) or
             ( Bottom_Left_Z = 0 ) or ( Bottom_Right_Z = 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Top_LeftS.V := 1.0 / Top_Left_Z;
          Top_RightS.V := 1.0 / Top_Right_Z;
          Bottom_Left_V := 1.0 / Bottom_Left_Z;
          Bottom_Right_V := 1.0 / Bottom_Right_Z;
          Top_LeftT.I := Top_LeftT.I * Top_LeftS.V;
          Top_LeftT.J := Top_LeftT.J * Top_LeftS.V;
          Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left_V;
          Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left_V;
          Top_RightT.I := Top_RightT.I * Top_RightS.V;
          Top_RightT.J := Top_RightT.J * Top_RightS.V;
          Bottom_RightT.I := Bottom_RightT.I * Bottom_Right_V;
          Bottom_RightT.J := Bottom_RightT.J * Bottom_Right_V;
          TemporaryD := 1.0 / Dy_Left;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
          D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
          DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
          DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
          D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
          DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
          DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Shade_Level_Type_Size := Shade_Level_Size;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
          Texture_Pointer := Texture.Image_Area;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / My_Change;
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / My_Change;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_S := Trunc( My_S_Left * Shift_Control );
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_S := Where_S - ( Delta_S * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  Area_Pointer^[ MOffset ] := Shade_Table[ My_Shade, My_Color ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
          Local_Change := My_Change;
          Local_Shift_Control := Shift_Control;
          Local_Max_Intensity := Max_Intensity;
          Shade_Table_Pointer := @Shade_Table;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
          Shade_Table_Pointer := @Shade_Table;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / My_Change;
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / My_Change;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_S := Trunc( My_S_Left * Shift_Control );
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_S := Where_S - ( Delta_S * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef AMD64}
                        Asm
                         { Repeat }
                          Mov RDi, Area_Pointer
                          MovSD Xmm3, Delta_V
                          MovSXD RBx, MOffset
                          MovSD Xmm4, DeltaT.J
                          Mov RSi, ZBuffer_Pointer
                          MovSD Xmm5, DeltaT.I
                          MovSD Xmm6, WhereT.J
                          LEA RDi, [ RDi + RBx - 1 ]
                          MovSD Xmm8, WhereT.I
                          LEA RSi, [ RSi + RBx * 2 - 2 ]
                         {$IfDef Prefetch}
                          Prefetch [ RSi ]
                         {$EndIf}
                          MovSD Xmm7, Where_V
                          Mov R10d, Where_X
                          Mov R11d, Amount
                          MovSD Xmm9, Hold1
                          Mov R12d, Image_Width
                          Mov R13d, Delta_S
                          Mov R8, Texture_Pointer
                          Mov R9, Shade_Table_Pointer
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test R10d, R10d
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                          VDivSD Xmm0, Xmm9, Xmm7
                         {$IfDef Prefetch}
                          Prefetch [ RSi + 2 ]
                         {$EndIf}
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX EAx, word ptr [ RSi ]
                         { Check_Z := Trunc( Where_A ) }
                          CvtSD2SI RCx, Xmm0
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          VMulSD Xmm1, Xmm6, Xmm0
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          VMulSD Xmm2, Xmm8, Xmm0
                          CvtTSD2SI EAx, Xmm1
                          CvtTSD2SI EBx, Xmm2
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          Test EAx, EAx
                          JL @Over3
                          Test EBx, Ebx
                          JL @Over3
                          Mov EDx, Texture_Width
                          Cmp EAx, Texture_Height
                          JGE @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul EDx
                          LEA RBx, [ EBx + EAx ]
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX RBx, byte ptr [ R8 + RBx ]
                         { If My_Color <> Clear then }
                          Test Bx, Bx
                          JZ @Over3
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          MovZX RAx, word ptr Where_S + 2
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RSi ], Cx
                          And EAx, Max_Intensity
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, My_Color ] }
                          Mul Shade_Level_Type_Size
                          Add RAx, R9
                          Mov Al, [ RBx + RAx ]
                          Mov [ RDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm7, Xmm3
                         { WhereT.J := WhereT.J + DeltaT.J }
                          AddSD Xmm6, Xmm4
                         { WhereT.I := WhereT.I + DeltaT.I }
                          AddSD Xmm8, Xmm5
                         { Inc( Where_X ) }
                          Inc R10d
                         { Inc( Where_S, Delta_S }
                          Add Where_S, R13d
                         { Inc( MOffset ) }
                          Inc RDi
                          LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                         { Dec( Amount ) }
                          Dec R11d
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Cmp R10d, R12d
                          JLE @Inner_Loop
                          @Exit:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13',
                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  Area_Pointer^[ MOffset ] := Shade_Table[ My_Shade, My_Color ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Asm
                          PushAD
                         { Repeat }
                          Mov EBx, MOffset
                          Mov EDi, Area_Pointer
                          Mov ESi, ZBuffer_Pointer
                          LEA EDi, [ EDi + EBx - 1 ]
                          LEA ESi, [ ESi + EBx * 2 - 2 ]
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp Where_X, 0
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FLd1
                          FDiv Where_V
                          MovZX EAx, word ptr [ ESi ]
                          FISt Check_Z
                          FWait
                          Mov ECx, Check_Z
                          FStP Where_A
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          Mov EDx, Texture_Width
                          FIStP Calc_J
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Mov EAx, Calc_J
                          FMul Where_A
                          Test EAx, EAx
                          FIStP Calc_I
                          JL @Over3
                          Cmp EAx, Texture_Height
                          FWait
                          Mov EBx, Calc_I
                          JGE @Over3
                          Test EBx, EBx
                          JL @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Push EDi
                          Mul EDx
                          Mov EDi, Texture_Pointer
                          Add EBx, EAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX EBx, byte ptr [ EDi + EBx ]
                          Pop EDi
                         { If My_Color <> Clear then }
                          Test Bx, Bx
                          JZ @Over3
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          MovZX EAx, word ptr Where_S + 2
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Cx
                          And EAx, Max_Intensity
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, My_Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          Mov Al, byte ptr Shade_Table[ EBx + EAx ]
                          Mov [ EDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Inc( Where_X ) }
                          Inc Where_X
                          FAdd Delta_V
                         { Inc( Where_S, Delta_S }
                          Mov EBx, Delta_S
                          FStP Where_V
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          Add Where_S, EBx
                          FAdd DeltaT.J
                         { Inc( MOffset ) }
                          Inc EDi
                          FStP WhereT.J
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                          Add ESi, 2
                          FAdd DeltaT.I
                         { Dec( Amount ) }
                          Dec Amount
                          FStP WhereT.I
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Mov EAx, Where_X
                          Cmp EAx, Image_Width
                          JLE @Inner_Loop
                          @Exit:
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          LEs Si, ZBuffer_Pointer
                          Dec Bx
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over1
                          JG @Okay
                          Test Ax, Ax
                          JBE @Over1
                          @Okay:
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                          FLd1
                          FDiv Where_V
                          FISt Check_Z
                          FStP Where_A
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over1
                          Mov Cx, word ptr Check_Z
                          Cmp [ Es:Si ], Cx
                          JBE @Over1
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                          FMul Where_A
                          FIStP Calc_I
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          FIStP Calc_J
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Cmp word ptr Calc_I + 2, 0
                          JNE @Over1
                          Mov Bx, word ptr Calc_I
                          Test Bx, Bx
                          JB @Over1
                          Cmp Bx, word ptr Texture_Width
                          JAE @Over1
                          Cmp word ptr Calc_J + 2, 0
                          JNE @Over1
                          Mov Ax, word ptr Calc_J
                          Test Ax, Ax
                          JB @Over1
                          Cmp Ax, word ptr Texture_Height
                          JAE @Over1
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul word ptr Texture_Width
                          Push Es
                          Add Bx, Ax
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          LEs Di, Texture_Pointer
                          XOr Ah, Ah
                          Mov Dx, Cx
                          Mov Al, byte ptr [ Es:Di + Bx ]
                          Pop Es
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over1
                          Mov Bx, Ax
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          Mov Ax, word ptr Where_S + 2
                          And Ax, Max_Intensity
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, My_Color ] }
                          Mul word ptr Shade_Level_Type_Size
                          LEA Di, Shade_Table
                          Add Bx, Ax
                          Push Es
                          Mov Al, [ Ds: Di + Bx ]
                          LEs Di, Area_Pointer
                          Mov Bx, word ptr MOffset
                          Mov [ Es:Di + Bx ], Al
                          Pop Es
                          @Over1:
                         { Inc( Where_S, Delta_S ) }
                          Mov Ax, word ptr Delta_S
                          Mov Dx, word ptr Delta_S + 2;
                          Add word ptr Where_S, Ax
                          AdC word ptr Where_S + 2, Dx
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          FAdd DeltaT.I
                          AdC word ptr Where_X + 2, 0
                          FStP WhereT.I
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          AdC word ptr MOffset + 2, 0
                          FAdd DeltaT.J
                          Add Si, 2
                          FStP WhereT.J
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          FAdd Delta_V
                          SbB word ptr Amount + 2, 0
                          FStP Where_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @Okay2
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @Okay2:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          JL @Inner_Loop
                          Cmp Ax, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                         (* Repeat *)
                          LdR R2, MOffset
                          LdR R5, ZBuffer_Pointer
                          Sub R2, R2, #1
                          LdR R6, Area_Pointer
                          Add R5, R5, R2, LSL #1
                          Add R6, R6, R2
                          LdR R7, Where_X
                          LdR R8, Amount
                          LdR R9, Where_S
                          FLdD D3, Where_V
                          FLdD D4, Delta_V
                          FLdD D5, Hold1
                          FLdD D6, DeltaT.I
                          FLDD D7, DeltaT.J
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp R7, #0
                          BLE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDivD D2, D5, D3
                         (* Check_Z := Trunc( Where_A ) *)
                          FToSID S0, D2
                          FMRS R3, S0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH R1, [ R5 ]
                          Cmp R1, R3
                          BLE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FLdD D1, WhereT.J
                          FMulD D0, D1, D2
                          FToSID S0, D0
                          FMRS R1, S0
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FLdD D1, WhereT.I
                          FMulD D0, D1, D2
                          FToSID S0, D0
                          FMRS R2, S0
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp R1, #0
                          BLt .LOver
                          Cmp R2, #0
                          BLt .LOver
                          LdR R0, Texture_Height
                          Cmp R1, R0
                          BGE .LOver
                          LdR R4, Texture_Width
                          Cmp R2, R4
                          BGE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          LdR R0, Texture_Pointer
                          MlA R2, R1, R4, R2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB R2, [ R0, R2 ]
                         (* If My_Color <> Clear then *)
                          Cmp R2, #0
                          BEq .LOver
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR R1, R9, Shift_Value
                          And R1, R1, Max_Intensity
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R3, [ R5 ]
                         (* Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, My_Color ] *)
                          Mov R0, Shade_Level_Size
                          MlA R1, R1, R0, R2
                          LDR R0, Shade_Table_Pointer
                          LdRB R1, [ R0, R1 ]
                          StRB R1, [ R6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D3, D3, D4
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FLdD D0, WhereT.J
                          FAddD D0, D0, D7
                          FStD D0, WhereT.J
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FLdD D0, WhereT.I
                          FAddD D0, D0, D6
                          FStD D0, WhereT.I
                         (* Inc( Where_X ) *)
                          Add R7, R7, #1
                         (* Inc( Where_S, Delta_S *)
                          LdR R2, Delta_S
                          Add R9, R9, R2
                         (* Inc( MOffset ) *)
                          Add R6, R6, #1
                          Add R5, R5, #2
                         (* Dec( Amount ) *)
                          SubS R8, R8, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LExit
                          LdR R0, Image_Width
                          Cmp R7, R0
                          BLE .LInnerLoop
                          .LExit:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  Area_Pointer^[ MOffset ] := Shade_Table[ My_Shade, My_Color ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                         (* Repeat *)
                          LdRSW X2, MOffset
                          LdR X5, ZBuffer_Pointer
                          LdR X6, Area_Pointer
                          Sub X2, X2, #1
                          LdR W7, Where_X
                          LdR W8, Amount
                          LdR W9, Where_S
                          Add X5, X5, X2, LSL #1
                          Add X6, X6, X2
                          LdR W10, Image_Width
                          LdR W11, Texture_Height
                          LdR W12, Texture_Width
                          LdR X13, Texture_Pointer
                          LdR X14, Shade_Table_Pointer
                          LdR D3, Where_V
                          LdR D4, Delta_V
                          LdR D5, Hold1
                          LdP D6, D7, DeltaT
                          LdP D8, D9, WhereT
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp W7, WZR
                          B.LE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDiv D2, D5, D3
                         (* Check_Z := Trunc( Where_A ) *)
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH W1, [ X5 ]
                          FCvTZS W3, D2
                          Cmp W1, W3
                          B.LE .LOver
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FMul D0, D8, D2
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FMul D1, D9, D2
                          FCvTZS W2, D0
                          FCvTZS W1, D1
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp W2, WZR
                          B.Lt .LOver
                          Cmp W2, W12
                          B.GE .LOver
                          Cmp W1, WZR
                          B.Lt .LOver
                          Cmp W1, W11
                          B.GE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          MAdd W2, W1, W12, W2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB W2, [ X13, X2 ]
                         (* If My_Color <> Clear then *)
                          CBZ W2, .LOver
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR X1, X9, Shift_Value
                          And X1, X1, Max_Intensity
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH W3, [ X5 ]
                         (* Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, My_Color ] *)
                          Mov X0, Shade_Level_Size
                          MAdd X1, X1, X0, X2
                          LdRB W1, [ X14, X1 ]
                          StRB W1, [ X6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D3, D3, D4
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FAdd D8, D8, D6
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FAdd D9, D9, D7
                         (* Inc( Where_S, Delta_S *)
                          LdR W2, Delta_S
                         (* Inc( Where_X ) *)
                          Add W7, W7, #1
                          Add W9, W9, W2
                         (* Inc( MOffset ) *)
                          Add X6, X6, #1
                          Add X5, X5, #2
                         (* Dec( Amount ) *)
                          SubS W8, W8, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LExit
                          Cmp W7, W10
                          B.LE .LInnerLoop
                          .LExit:
                          StP D8, D9, WhereT
                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7',
                              'X8', 'X9', 'W10', 'W11', 'W12', 'X13', 'X14',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  Area_Pointer^[ MOffset ] := Shade_Table[ My_Shade, My_Color ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
             { Top_LeftT.? := Top_LeftT.? + DLeftT.? }
              MovUPD Xmm0, Top_LeftT
              MovUPD Xmm1, DLeftT
             { Top_LeftS.? := Top_LeftS.? + D_Left.? }
              MovUPD Xmm2, Top_LeftS
              MovUPD Xmm3, D_Left
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_LeftT, Xmm0
              MovUPD Top_LeftS, Xmm2
             { Top_RightT.? := Top_RightT.? + DRightT.? }
              MovUPD Xmm0, Top_RightT
              MovUPD Xmm1, DRightT
             { Top_RightS.? := Top_RightS.? + D_Right.? }
              MovUPD Xmm2, Top_RightS
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_RightT, Xmm0
              MovUPD Top_RightS, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef uVector2}
{Untested beta code - due to assembler range problems}
            Asm
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdR Q0, Top_LeftT
              LdR Q1, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdR Q2, Top_RightT
              LdR Q3, DRightT
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdR Q4, Top_LeftS
              LdR Q5, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdR Q6, Top_RightS
              LdR Q7, D_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.2D, V4.2D, V5.2D
              FAdd V6.2D, V6.2D, V7.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
              .Long 0x4E67D4C6  (* FAdd V6.2D,V6.2D,V7.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_LeftT
              StR Q2, Top_RightT
              StR Q4, Top_LeftS
              StR Q6, Top_RightS
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdP D0, D1, Top_LeftS
              LdP D2, D3, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdP D4, D5, Top_RightS
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftS
              StP D4, D5, Top_RightS
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdP D0, D1, Top_LeftT
              LdP D2, D3, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdP D4, D5, Top_RightT
              LdP D6, D7, DRightT
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftT
              StP D4, D5, Top_RightT
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Vector2}
           {$Else}
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Internal draw shaded texture panel depth.

    This procedure draws a perspective corrected textured
    color panel with shading and depth on the image

***********************************************************)

    Procedure Texture_Panel_Type.Internal_Draw_Shaded_Texture_Panel_Depth( Texture: Image_Type; Var X_Array, Y_Array,
                                                                           Z_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                           Var S_Array: Pass_Byte_Type; Points: Word );
      Const
        Title = 'Texture_Panel_Type.Internal_Draw_Shaded_Texture_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Top_LeftS,
        Top_RightS: Side_Record_Type;
        Where_A,
        Delta_V,
        Where_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Top_Left_Z,
        Top_Right_Z,
        Bottom_Left_V,
        Bottom_Right_V: Double;
       {$IfDef Arm}
        Hold1: Double;
        Shade_Table_Pointer,
        Color_Table_Pointer: Pointer;
       {$EndIf}
        Area_Pointer,
        Texture_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
       {$IfDef AMD64}
        Hold1: Double;
        Shade_Table_Pointer,
        Color_Table_Pointer: Pointer;
        Local_Change,
        Local_Shift_Control,
        Local_Max_Intensity: Single;
       {$EndIf}
        DeltaT,
        WhereT,
        DLeftT,
        DRightT,
        My_LeftT,
        My_RightT,
        Top_LeftT,
        Top_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Ds_Left,
        Ds_Right,
        My_S_Left,
        My_S_Right,
        Top_Left_S,
        Top_Right_S: Single;
        Calc_I,
        Calc_J,
        Calc_S,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Where_S,
        Delta_S,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Shade,
        My_Color,
        My_X_Left,
        TemporaryL,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Texture_Width,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_S,
        Bottom_Left_Z,
        Texture_Height,
        Texture_Offset,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S,
        Bottom_Right_Z,
        Shade_Level_Type_Size: LongInt;
        My_Result,
        Left_Edges,
        Right_Edges: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Points,
        Right_Points: Points_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Set up predefined texture limits }
          Texture_Width := Texture.X_Area;
          Texture_Height := Texture.Y_Area;
         { Clamp the texture points to the limits }
          For MIndex := 0 to Pred( Points ) do
            Begin
              If I_Array[ MIndex ] >= Texture_Width
                then
                  I_Array[ MIndex ] := Pred( Texture_Width )
                else
                  If I_Array[ MIndex ] < 0
                    then
                      I_Array[ MIndex ] := 0;
              If J_Array[ MIndex ] >= Texture_Height
                then
                  J_Array[ MIndex ] := Pred( Texture_Height )
                else
                  If J_Array[ MIndex ] < 0
                    then
                      J_Array[ MIndex ] := 0;
            End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_LeftS.X := X_Array[ 0 ];
          Top_RightS.X := Top_LeftS.X;
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left_Z := Z_Array[ 0 ];
          Top_Right_Z := Top_Left_Z;
          Top_Left_S := S_Array[ 0 ];
          Top_Right_S := Top_Left_S;
          Top_LeftT.I := I_Array[ 0 ];
          Top_LeftT.J := J_Array[ 0 ];
          Top_RightT := Top_LeftT;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_RightS.X
                then
                  Begin
                    Top_RightS.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right_Z := Z_Array[ TIndex ];
                    Top_Right_S := S_Array[ TIndex ];
                    Top_RightT.I := I_Array[ TIndex ];
                    Top_RightT.J := J_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_LeftS.X
                    then
                      Begin
                        Top_LeftS.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left_Z := Z_Array[ TIndex ];
                        Top_Left_S := S_Array[ TIndex ];
                        Top_LeftT.I := I_Array[ TIndex ];
                        Top_LeftT.J := J_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_Z := Z_Array[ BIndex ];
          Bottom_Right_Z := Bottom_Left_Z;
          Bottom_Left_S := S_Array[ BIndex ];
          Bottom_Right_S := Bottom_Left_S;
          Bottom_LeftT.I := I_Array[ BIndex ];
          Bottom_LeftT.J := J_Array[ BIndex ];
          Bottom_RightT := Bottom_LeftT;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_LeftS.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_RightS.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_S := S_Array[ MIndex ];
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_Z := Z_Array[ MIndex ];
                Bottom_LeftT.I := I_Array[ MIndex ];
                Bottom_LeftT.J := J_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_S := S_Array[ MIndex ];
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_Z := Z_Array[ MIndex ];
                Bottom_RightT.I := I_Array[ MIndex ];
                Bottom_RightT.J := J_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 ) or ( Top_Left_Z = 0 ) or
             ( Top_Right_Z = 0 ) or ( Bottom_Left_Z = 0 ) or ( Bottom_Right_Z = 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Top_LeftS.V := 1.0 / Top_Left_Z;
          Top_RightS.V := 1.0 / Top_Right_Z;
          Bottom_Left_V := 1.0 / Bottom_Left_Z;
          Bottom_Right_V := 1.0 / Bottom_Right_Z;
          Top_LeftT.I := Top_LeftT.I * Top_LeftS.V;
          Top_LeftT.J := Top_LeftT.J * Top_LeftS.V;
          Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left_V;
          Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left_V;
          Top_RightT.I := Top_RightT.I * Top_RightS.V;
          Top_RightT.J := Top_RightT.J * Top_RightS.V;
          Bottom_RightT.I := Bottom_RightT.I * Bottom_Right_V;
          Bottom_RightT.J := Bottom_RightT.J * Bottom_Right_V;
          TemporaryD := 1.0 / Dy_Left;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
          D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
          DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
          DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
          D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
          DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
          DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Shade_Level_Type_Size := Shade_Level_Size;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
          Texture_Pointer := Texture.Image_Area;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / My_Change;
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / My_Change;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_S := Trunc( My_S_Left * Shift_Control );
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Inc( Amount, Where_X );
                              Where_S := Where_S - ( Delta_S * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  My_Color := Shade_Table[ Calc_S, My_Color ];
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right_S := Top_Right_S + Ds_Right;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) / Dy_Right;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
          Local_Change := My_Change;
          Local_Shift_Control := Shift_Control;
          Local_Max_Intensity := Max_Intensity;
          Shade_Table_Pointer := @Shade_Table;
          Color_Table_Pointer := @Color_Table;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
          Shade_Table_Pointer := @Shade_Table;
          Color_Table_Pointer := @Color_Table;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / My_Change;
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / My_Change;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_S := Trunc( My_S_Left * Shift_Control );
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Where_S := Where_S - ( Delta_S * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef AMD64}
                        Asm
                         { Repeat }
                          Mov RDi, Area_Pointer
                          MovSXD RBx, MOffset
                          Mov RSi, ZBuffer_Pointer
                          MovSD Xmm6, DeltaT.J
                          MovSD Xmm9, WhereT.J
                          LEA RDi, [ RDi + RBx - 1 ]
                          MovSD Xmm8, Delta_V
                          LEA RSi, [ RSi + RBx * 2 - 2 ]
                         {$IfDef Prefetch}
                          Prefetch [ RSi ]
                         {$EndIf}
                          MovSD Xmm7, Where_V
                          MovSD Xmm5, WhereT.I
                          MovSD Xmm4, DeltaT.I
                          Mov R11d, Where_X
                          Mov R12d, Amount
                          Mov R13d, Delta_S
                          MovSD Xmm3, Hold1
                          Mov R14d, Image_Width
                          Mov R8, Texture_Pointer
                          Mov R9, Shade_Table_Pointer
                          Mov R10, Color_Table_Pointer
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test R11d, R11d
                          JLE @Over3
                         { Where_A := Hold1 / Where_V }
                          VDivSD Xmm0, Xmm3, Xmm7
                         {$IfDef Prefetch}
                          Prefetch [ RSi + 2 ]
                         {$EndIf}
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX EAx, word ptr [ RSi ]
                         { Check_Z := Trunc( Where_A ) }
                          CvtSD2SI RCx, Xmm0
                          Cmp RAx, RCx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          VMulSD Xmm1, Xmm9, Xmm0
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          VMulSD Xmm2, Xmm5, Xmm0
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          CvtTSD2SI RAx, Xmm1
                          CvtTSD2SI RBx, Xmm2
                          Test EAx, EAx
                          JL @Over3
                          Test EBx, EBx
                          JL @Over3
                          MovSXD RDx, Texture_Width
                          Cmp EAx, Texture_Height
                          JGE @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul RDx
                          Add RBx, RAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX RBx, byte ptr [ R8 + RBx ]
                         { If My_Color <> Clear then }
                          Test Bx, Bx
                          JZ @Over3
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          MovZX RAx, word ptr Where_S + 2
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RSi ], Cx
                          And EAx, Max_Intensity
                         { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR RCx, Shift_Amount
                         { My_Color := Shade_Table[ Calc_S, My_Color ] }
                          Mul Shade_Level_Type_Size
                          Add RBx, R9
                          And RCx, Max_Depth
                          MovZX RBx, byte ptr [ RBx + RAx ]
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ] }
                          Add RCx, R10
                          ShL RBx, Max_Depth_Bits
                          Mov Al, byte ptr [ RCx + RBx ]
                          Mov [ RDi ], Al
                          @Over3:
                         { Inc( Where_S, Delta_S }
                          Add Where_S, R13d
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm7, Xmm8
                         { WhereT.J := WhereT.J + DeltaT.J }
                          AddSD Xmm9, Xmm6
                         { WhereT.I := WhereT.I + DeltaT.I }
                          AddSD Xmm5, Xmm4
                         { Inc( MOffset ) }
                          Inc RDi
                          LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                         { Inc( Where_X ) }
                          Inc R11d
                         { Dec( Amount ) }
                          Dec R12d
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Cmp R11d, R14d
                          JLE @Inner_Loop
                          @Exit:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14',
                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  My_Color := Shade_Table[ Calc_S, My_Color ];
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Asm
                          PushAD
                          FInit
                         { Repeat }
                          Mov EBx, MOffset
                          Mov EDi, Area_Pointer
                          Mov ESi, ZBuffer_Pointer
                          LEA EDi, [ EDi + EBx - 1 ]
                          LEA ESi, [ ESi + EBx * 2 - 2 ]
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp Where_X, 0
                          JLE @Over3
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FLd1
                          FDiv Where_V
                          MovZX EAx, word ptr [ ESi ]
                          FISt Check_Z
                          FWait
                          Mov ECx, Check_Z
                          FStP Where_A
                          Cmp EAx, ECx
                          JBE @Over3
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          Mov EDx, Texture_Width
                          FIStP Calc_J
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Mov EAx, Calc_J
                          FMul Where_A
                          Test EAx, EAx
                          FIStP Calc_I
                          JL @Over3
                          Cmp EAx, Texture_Height
                          FWait
                          Mov EBx, Calc_I
                          JGE @Over3
                          Test EBx, EBx
                          JL @Over3
                          Cmp EBx, EDx
                          JGE @Over3
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Push EDi
                          Mul EDx
                          Mov EDi, Texture_Pointer
                          Add EBx, EAx
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          MovZX EBx, byte ptr [ EDi + EBx ]
                          Pop EDi
                         { If My_Color <> Clear then }
                          Test Bx, Bx
                          JZ @Over3
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          MovZX EAx, word ptr Where_S + 2
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Cx
                          And EAx, Max_Intensity
                         { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR ECx, Shift_Amount
                         { My_Color := Shade_Table[ Calc_S, My_Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          And ECx, Max_Depth
                          MovZX EBx, byte ptr Shade_Table[ EBx + EAx ]
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ] }
                          ShL EBx, Max_Depth_Bits
                          Mov Al, byte ptr Color_Table[ ECx + EBx ]
                          Mov [ EDi ], Al
                          @Over3:
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Inc( Where_S, Delta_S }
                          Mov EBx, Delta_S
                          FAdd Delta_V
                          Add Where_S, EBx
                          FStP Where_V
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                         { Inc( MOffset ) }
                          Inc EDi
                          FAdd DeltaT.J
                         { Inc( Where_X ) }
                          Inc Where_X
                          FStP WhereT.J
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                          Add ESi, 2
                          FAdd DeltaT.I
                         { Dec( Amount ) }
                          Dec Amount
                          FStP WhereT.I
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Exit
                          Mov EAx, Where_X
                          Cmp EAx, Image_Width
                          JLE @Inner_Loop
                          @Exit:
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                          FInit
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          Dec Bx
                          LEs Si, ZBuffer_Pointer
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over1
                          JG @Okay
                          Test Ax, Ax
                          JBE @Over1
                          @Okay:
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                          FLd1
                          FDiv Where_V
                          FISt Check_Z
                          FStP Where_A
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over1
                          Mov Cx, word ptr Check_Z
                          Cmp [ Es:Si ], Cx
                          JBE @Over1
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                          FMul Where_A
                          FIStP Calc_I
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          FIStP Calc_J
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Cmp word ptr Calc_I + 2, 0
                          JNE @Over1
                          Cmp word ptr Calc_J + 2, 0
                          JNE @Over1
                          Mov Ax, word ptr Calc_J
                          Mov Bx, word ptr Calc_I
                          Test Ax, Ax
                          JB @Over1
                          Test Bx, Bx
                          JB @Over1
                          Cmp Ax, word ptr Texture_Height
                          JAE @Over1
                          Cmp Bx, word ptr Texture_Width
                          JAE @Over1
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul word ptr Texture_Width
                          Push Es
                          Add Bx, Ax
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          LEs Di, Texture_Pointer
                          XOr Ah, Ah
                          Mov Dx, Cx
                          Mov Al, byte ptr [ Es:Di + Bx ]
                          Pop Es
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over1
                          Mov Bx, Ax
                         { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov Dx, Cx
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                          Mov Cl, Shift_Amount
                          ShR Dx, Cl
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          Mov Ax, word ptr Where_S + 2
                          And Dx, Max_Depth
                          And Ax, Max_Intensity
                          Mov word ptr My_Shade, Dx
                         { My_Color := Shade_Table[ Calc_S, My_Color ] }
                          Mul word ptr Shade_Level_Type_Size
                          LEA Di, Shade_Table
                          Add Bx, Ax
                          Push Es
                          Mov Bl, [ Ds: Di + Bx ]
                          Mov Cx, Max_Depth_Bits
                          Mov Bh, 0
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ] }
                          ShL Bx, Cl
                          LEA Di, Color_Table
                          Add Bx, word ptr My_Shade
                          Mov Al, [ Ds: Di + Bx ]
                          LEs Di, Area_Pointer
                          Mov Bx, word ptr MOffset
                          Mov [ Es:Di + Bx ], Al
                          Pop Es
                          @Over1:
                         { Inc( Where_S, Delta_S ) }
                          Mov Ax, word ptr Delta_S
                          Mov Dx, word ptr Delta_S + 2;
                          Add word ptr Where_S, Ax
                          AdC word ptr Where_S + 2, Dx
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          FAdd DeltaT.I
                          AdC word ptr Where_X + 2, 0
                          FStP WhereT.I
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          AdC word ptr MOffset + 2, 0
                          FAdd DeltaT.J
                          Add Si, 2
                          FStP WhereT.J
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          FAdd Delta_V
                          SbB word ptr Amount + 2, 0
                          FStP Where_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @Okay2
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @Okay2:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          JL @Inner_Loop
                          Cmp Ax, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                         (* Repeat *)
                          LdR R2, MOffset
                          LdR R5, ZBuffer_Pointer
                          Sub R2, R2, #1
                          LdR R6, Area_Pointer
                          Add R5, R5, R2, LSL #1
                          Add R6, R6, R2
                          LdR R7, Where_X
                          LdR R8, Where_S
                          LdR R9, Amount
                          FLdD D2, Where_V
                          FLdD D4, DeltaT.J
                          FLdD D5, DeltaT.I
                          FLdD D6, Delta_V
                          FLdD D7, Hold1
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp R7, #0
                          BLE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDivD D1, D7, D2
                         (* Check_Z := Trunc( Where_A ) *)
                          FToSID S0, D1
                          FMRS R3, S0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH R1, [ R5 ]
                          Cmp R1, R3
                          BLE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FLdD D0, WhereT.J
                          FMulD D0, D0, D1
                          FToSID S0, D0
                          FMRS R1, S0
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FLdD D0, WhereT.I
                          FMulD D0, D0, D1
                          FtoSID S0, D0
                          FMRS R2, S0
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp R1, #0
                          BLt .LOver
                          Cmp R2, #0
                          BLt .LOver
                          LdR R4, Texture_Width
                          LdR R0, Texture_Height
                          Cmp R2, R4
                          BGE .LOver
                          Cmp R1, R0
                          BGE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          LdR R0, Texture_Pointer
                          MlA R2, R1, R4, R2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB R2, [ R0, R2 ]
                         (* If My_Color <> Clear then *)
                          Cmp R2, #0
                          BEq .LOver
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR R1, R8, #16
                          And R1, R1, Max_Intensity
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R3, [ R5 ]
                         (* My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                          LSR R3, R3, Shift_Amount
                          And R3, R3, Max_Depth
                         (* My_Color := Shade_Table[ Calc_S, My_Color ] *)
                          Mov R0, Shade_Level_Size
                          MlA R2, R1, R0, R2
                          LdR R0, Shade_Table_Pointer
                          LdRB R2, [ R0, R2 ]
                         (* Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ] *)
                          Mov R0, Max_Depth_Bits
                          Add R1, R3, R2, LSL R0
                          LdR R0, Color_Table_Pointer
                          LdRB R1, [ R0, R1 ]
                          StRB R1, [ R6 ]
                          .LOver:
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D6
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FLdD D0, WhereT.J
                          FAddD D1, D0, D4
                          FStD D1, WhereT.J
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FLdD D0, WhereT.I
                          FAddD D1, D0, D5
                          FStD D1, WhereT.I
                         (* Inc( Where_S, Delta_S *)
                          LdR R2, Delta_S
                          Add R8, R8, R2
                         (* Inc( MOffset ) *)
                          Add R6, R6, #1
                          Add R5, R5, #2
                         (* Inc( Where_X ) *)
                          Add R7, R7, #1
                         (* Dec( Amount ) *)
                          SubS R9, R9, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LExit
                          LdR R0, Image_Width
                          Cmp R7, R0
                          BLE .LInnerLoop
                          .LExit:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9',
                              'D0', 'D1', 'D2', 'D4', 'D5', 'D6', 'D7' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  My_Color := Shade_Table[ Calc_S, My_Color ];
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdRSW X0, MOffset
                          LdR W4, Delta_S
                          LdR X5, ZBuffer_Pointer
                          LdR X6, Area_Pointer
                          Sub X0, X0, #1
                          LdR W7, Where_X
                          LdR W8, Where_S
                          LdR W9, Amount
                          Add X5, X5, X0, LSL #1
                          Add X6, X6, X0
                          LdR W10, Texture_Height
                          LdR W11, Texture_Width
                          LdR W12, Image_Width
                          LdR X13, Texture_Pointer
                          LdR X14, Shade_Table_Pointer
                          LdR X15, Color_Table_Pointer
                          LdR D2, Where_V
                          LdP D4, D5, WhereT
                          LdR D6, Delta_V
                          LdR D7, Hold1
                          LdP D8, D9, DeltaT
                         (* Repeat *)
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp W7, WZR
                          B.LE .LOver
                         (* Where_A := 1.0 / Where_V *)
                          FDiv D3, D7, D2
                         (* Check_Z := Trunc( Where_A ) *)
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LdRSH W1, [ X5 ]
                          FCvTZS W3, D3
                          Cmp W1, W3
                          B.LE .LOver
                         (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                          FMul D0, D5, D3
                         (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                          FMul D1, D4, D3
                          FCvTZS W1, D0
                          FCvTZS W2, D1
                         (* If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then *)
                          Cmp W1, WZR
                          B.Lt .LOver
                          Cmp W2, WZR
                          B.Lt .LOver
                          Cmp W1, W10
                          B.GE .LOver
                          Cmp W2, W11
                          B.GE .LOver
                         (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                          MAdd W2, W1, W11, W2
                         (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                          LdRB W2, [ X13, X2 ]
                         (* If My_Color <> Clear then *)
                          CBZ W2, .LOver
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR X1, X8, #16
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH W3, [ X5 ]
                          And X1, X1, Max_Intensity
                         (* My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                          LSR X3, X3, Shift_Amount
                         (* My_Color := Shade_Table[ Calc_S, My_Color ] *)
                          Mov X0, Shade_Level_Size
                          And X3, X3, Max_Depth
                          MAdd X2, X1, X0, X2
                          LdRB W2, [ X14, X2 ]
                         (* Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ] *)
                         {$IfDef SmartCompiler}
                          Add X1, X3, X2, LSL Max_Depth_Bits
                         {$Else}
                          LSL X1, X2, Max_Depth_Bits
                          Add X1, X3, X1
                         {$EndIf}
                          LdRB W1, [ X15, X1 ]
                          StRB W1, [ X6 ]
                          .LOver:
                         (* Inc( Where_S, Delta_S *)
                          Add W8, W8, W4
                         (* WhereT.I := WhereT.I + DeltaT.I *)
                          FAdd D4, D4, D8
                         (* WhereT.J := WhereT.J + DeltaT.J *)
                          FAdd D5, D5, D9
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D6
                         (* Inc( MOffset ) *)
                          Add X6, X6, #1
                          Add X5, X5, #2
                         (* Inc( Where_X ) *)
                          Add W7, W7, #1
                         (* Dec( Amount ) *)
                          SubS W9, W9, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LExit
                          Cmp W7, W12
                          B.LE .LInnerLoop
                          .LExit:
                          StP D4, D5, WhereT
                        End [ 'X0', 'X1', 'X2', 'X3', 'W4', 'X5', 'X6', 'X7', 'X8', 'X9',
                              'W10', 'W11', 'W12', 'X13', 'X14', 'X15',
                              'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                                  My_Color := Shade_Table[ Calc_S, My_Color ];
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_S, Delta_S );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
             { Top_LeftT.? := Top_LeftT.? + DLeftT.? }
              MovUPD Xmm0, Top_LeftT
              MovUPD Xmm1, DLeftT
             { Top_LeftS.? := Top_LeftS.? + D_Left.? }
              MovUPD Xmm2, Top_LeftS
              MovUPD Xmm3, D_Left
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_LeftT, Xmm0
              MovUPD Top_LeftS, Xmm2
             { Top_RightT.? := Top_RightT.? + DRightT.? }
              MovUPD Xmm0, Top_RightT
              MovUPD Xmm1, DRightT
             { Top_RightS.? := Top_RightS.? + D_Right.? }
              MovUPD Xmm2, Top_RightS
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_RightT, Xmm0
              MovUPD Top_RightS, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef Vector2}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdR Q0, Top_LeftS
              LdR Q1, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdR Q2, Top_RightS
              LdR Q3, D_Right
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdR Q4, Top_LeftT
              LdR Q5, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdR Q6, Top_RightT
              LdR Q7, DRightT
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.2D, V4.2D, V5.2D
              FAdd V6.2D, V6.2D, V7.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
              .Long 0x4E67D4C6  (* FAdd V6.2D,V6.2D,V7.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_LeftS
              StR Q2, Top_RightS
              StR Q4, Top_LeftT
              StR Q6, Top_RightT
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdP D0, D1, Top_LeftS
              LdP D2, D3, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdP D4, D5, Top_RightS
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftS
              StP D4, D5, Top_RightS
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdP D0, D1, Top_LeftT
              LdP D2, D3, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdP D4, D5, Top_RightT
              LdP D6, D7, DRightT
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftT
              StP D4, D5, Top_RightT
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Vector2}
           {$Else}
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Internal draw colored texture panel.

    This procedure draws a perspective corrected textured
    colored panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Internal_Draw_Colored_Texture_Panel( Texture: Image_Type; Var X_Array, Y_Array, Z_Array,
                                                                      I_Array, J_Array: Pass_Integer_Type; Var R_Array,
                                                                      B_Array, G_Array: Pass_Byte_Type; Points: Word );
      Const
        Title = 'Texture_Panel_Type.Internal_Draw_Colored_Texture_Panel';
      Var
        D_Left,
        D_Right,
        Top_LeftS,
        Top_RightS: Side_Record_Type;
       {$IfDef Arm}
        Hold0,
        Hold1: Double;
       {$EndIf}
        Where_A,
        Delta_V,
        Where_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Top_Left_Z,
        Top_Right_Z,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        Area_Pointer,
        Texture_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DeltaT,
        WhereT,
        DLeftT,
        DRightT,
        My_LeftT,
        My_RightT,
        Top_LeftT,
        Top_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        DC_Left,
        DC_Right,
        My_CLeft,
        My_CRight,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
       {$IfDef AMD64}
        Hold0,
        Hold1: Double;
        Local_Shift_Control: Single;
       {$IfDef Vector}
        WhereC,
        DeltaC: Single_Color_Array;
       {$EndIf} {Vector}
       {$EndIf} {AMD64}
        Calc_I,
        Calc_J,
        Calc_R,
        Calc_B,
        Calc_G,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Where_R,
        Where_B,
        Where_G,
        Delta_R,
        Delta_B,
        Delta_G,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Color,
        My_X_Left,
        TemporaryL,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Texture_Width,
        Texture_Height,
        Texture_Offset,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_R,
        Bottom_Left_B,
        Bottom_Left_G,
        Bottom_Left_Z,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_R,
        Bottom_Right_B,
        Bottom_Right_G,
        Bottom_Right_Z,
        Shade_Level_Type_Size: LongInt;
        My_Red,
        My_Blue,
        My_Green,
        My_Result,
        Left_Edges,
        Right_Edges: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max: Word_Type;
        Left_Points,
        Right_Points: Points_Array;
        Where_Left,
        Where_Right: Word;
        Red_Hold,
        Blue_Hold,
        Green_Hold: Byte_Array;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Set up predefined texture limits }
          Texture_Width := Texture.X_Area;
          Texture_Height := Texture.Y_Area;
         { Clamp the texture points to the limits }
          For MIndex := 0 to Pred( Points ) do
            Begin
              If I_Array[ MIndex ] >= Texture_Width
                then
                  I_Array[ MIndex ] := Pred( Texture_Width )
                else
                  If I_Array[ MIndex ] < 0
                    then
                      I_Array[ MIndex ] := 0;
              If J_Array[ MIndex ] >= Texture_Height
                then
                  J_Array[ MIndex ] := Pred( Texture_Height )
                else
                  If J_Array[ MIndex ] < 0
                    then
                      J_Array[ MIndex ] := 0;
            End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_LeftS.X := X_Array[ 0 ];
          Top_RightS.X := Top_LeftS.X;
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left_Z := Z_Array[ 0 ];
          Top_Right_Z := Top_Left_Z;
          Top_LeftC.Red := R_Array[ 0 ];
          Top_LeftC.Blue := B_Array[ 0 ];
          Top_LeftC.Green := G_Array[ 0 ];
          Top_LeftT.I := I_Array[ 0 ];
          Top_LeftT.J := J_Array[ 0 ];
          Top_RightC := Top_LeftC;
          Top_RightT := Top_LeftT;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_RightS.X
                then
                  Begin
                    Top_RightS.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right_Z := Z_Array[ TIndex ];
                    Top_RightC.Red := R_Array[ TIndex ];
                    Top_RightC.Blue := B_Array[ TIndex ];
                    Top_RightC.Green := G_Array[ TIndex ];
                    Top_RightT.I := I_Array[ TIndex ];
                    Top_RightT.J := J_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_LeftS.X
                    then
                      Begin
                        Top_LeftS.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left_Z := Z_Array[ TIndex ];
                        Top_LeftC.Red := R_Array[ TIndex ];
                        Top_LeftC.Blue := B_Array[ TIndex ];
                        Top_LeftC.Green := G_Array[ TIndex ];
                        Top_LeftT.I := I_Array[ TIndex ];
                        Top_LeftT.J := J_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_Z := Z_Array[ BIndex ];
          Bottom_Right_Z := Bottom_Left_Z;
          Bottom_Left_R := R_Array[ BIndex ];
          Bottom_Right_R := Bottom_Left_R;
          Bottom_Left_B := B_Array[ BIndex ];
          Bottom_Right_B := Bottom_Left_B;
          Bottom_Left_G := G_Array[ BIndex ];
          Bottom_Right_G := Bottom_Left_G;
          Bottom_LeftT.I := I_Array[ BIndex ];
          Bottom_LeftT.J := J_Array[ BIndex ];
          Bottom_RightT := Bottom_LeftT;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_LeftS.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_RightS.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_R := R_Array[ MIndex ];
                Bottom_Left_B := B_Array[ MIndex ];
                Bottom_Left_G := G_Array[ MIndex ];
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_Z := Z_Array[ MIndex ];
                Bottom_LeftT.I := I_Array[ MIndex ];
                Bottom_LeftT.J := J_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_R := R_Array[ MIndex ];
                Bottom_Right_B := B_Array[ MIndex ];
                Bottom_Right_G := G_Array[ MIndex ];
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_Z := Z_Array[ MIndex ];
                Bottom_RightT.I := I_Array[ MIndex ];
                Bottom_RightT.J := J_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 ) or ( Top_Left_Z = 0 ) or
             ( Top_Right_Z = 0 ) or ( Bottom_Left_Z = 0 ) or ( Bottom_Right_Z = 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Top_LeftS.V := 1.0 / Top_Left_Z;
          Top_RightS.V := 1.0 / Top_Right_Z;
          Bottom_Left_V := 1.0 / Bottom_Left_Z;
          Bottom_Right_V := 1.0 / Bottom_Right_Z;
          Top_LeftT.I := Top_LeftT.I * Top_LeftS.V;
          Top_LeftT.J := Top_LeftT.J * Top_LeftS.V;
          Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left_V;
          Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left_V;
          Top_RightT.I := Top_RightT.I * Top_RightS.V;
          Top_RightT.J := Top_RightT.J * Top_RightS.V;
          Bottom_RightT.I := Bottom_RightT.I * Bottom_Right_V;
          Bottom_RightT.J := Bottom_RightT.J * Bottom_Right_V;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
          DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
          DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
          DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
          DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
          DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
          DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
          DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
          DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
          DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
          DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Unbind the color values }
        For MIndex := 0 to 255 do
          Seperate_Color( MIndex, Red_Hold[ MIndex ], Blue_Hold[ MIndex ], Green_Hold[ MIndex ] );
        Shade_Level_Type_Size := Shade_Level_Size;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                My_Index := -Million
              else
                My_Index := Pred( Top_Left_Y ) * Image_Width;
        Area_Pointer := Image_Area;
        ZBuffer_Pointer := ZBuffer;
        Texture_Pointer := Texture.Image_Area;
        My_Result := Palette_Reserve;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_CLeft.Red := Abs( Top_LeftC.Red );
                  My_CLeft.Blue := Abs( Top_LeftC.Blue );
                  My_CLeft.Green := Abs( Top_LeftC.Green );
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_CRight.Red := Abs( Top_RightC.Red );
                  My_CRight.Blue := Abs( Top_RightC.Blue );
                  My_CRight.Green := Abs( Top_RightC.Green );
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_CLeft.Red;
                        My_CLeft.Red := My_CRight.Red;
                        My_CRight.Red := TemporaryD;
                        TemporaryD := My_CLeft.Blue;
                        My_CLeft.Blue := My_CRight.Blue;
                        My_CRight.Blue := TemporaryD;
                        TemporaryD := My_CLeft.Green;
                        My_CLeft.Green := My_CRight.Green;
                        My_CRight.Green := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Where_R := Trunc( My_CLeft.Red * Shift_Control );
                        Where_B := Trunc( My_CLeft.Blue * Shift_Control );
                        Where_G := Trunc( My_CLeft.Green * Shift_Control );
                        Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control );
                        Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control );
                        Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If  Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_R := Where_R - ( Delta_R * Where_X );
                              Where_B := Where_B - ( Delta_B * Where_X );
                              Where_G := Where_G - ( Delta_G * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Calc_R := Where_R shr Shift_Value;
                                                  Calc_B := Where_B shr Shift_Value;
                                                  Calc_G := Where_G shr Shift_Value;
                                                  My_Color := Internal_Map_Color( ( Calc_R * My_Red ) div 256,
                                                                                  ( Calc_B * My_Blue ) div 256,
                                                                                  ( Calc_G * My_Green ) div 256 );
                                                  Area_Pointer^[ MOffset ] := My_Color;
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          Inc( Where_B, Delta_B );
                          Inc( Where_G, Delta_G );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Intel32}
          Asm
            FInit
          End;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef SpeedPascal}
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_X_Right := Trunc( Top_RightS.X );
                  My_LeftT := Top_LeftT;
                  My_RightT := Top_RightT;
                  My_V_Left := Top_LeftS.V;
                  My_V_Right := Top_RightS.V;
                  My_CLeft.Red := Abs( Top_LeftC.Red );
                  My_CLeft.Blue := Abs( Top_LeftC.Blue );
                  My_CLeft.Green := Abs( Top_LeftC.Green );
                  My_CRight.Red := Abs( Top_RightC.Red );
                  My_CRight.Blue := Abs( Top_RightC.Blue );
                  My_CRight.Green := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_CLeft.Red;
                        My_CLeft.Red := My_CRight.Red;
                        My_CRight.Red := TemporaryD;
                        TemporaryD := My_CLeft.Blue;
                        My_CLeft.Blue := My_CRight.Blue;
                        My_CRight.Blue := TemporaryD;
                        TemporaryD := My_CLeft.Green;
                        My_CLeft.Green := My_CRight.Green;
                        My_CRight.Green := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                 {$Else}
                  Asm
                    Push EAx
                    Push EBx
                   { My_X_Left := Trunc( Top_LeftS.X ) }
                    FLd Top_LeftS.X
                    FIStP My_X_Left
                   { My_X_Right := Trunc( Top_RightS.X ) }
                    FLd Top_RightS.X
                    FIStP My_X_Right
                   { My_LeftT.I := Top_LeftT.I }
                    FLd Top_LeftT.I
                    FStP My_LeftT.I
                   { My_RightT.I := Top_RightT.I }
                    FLd Top_RightT.I
                    FStP My_RightT.I
                   { My_LeftT.J := Top_LeftT.J }
                    FLd Top_LeftT.J
                    FStP My_LeftT.J
                   { My_RightT.J := Top_RightT.J }
                    FLd Top_RightT.J
                    FStP My_RightT.J
                   { My_V_Left := Top_LeftS.V }
                    FLd Top_LeftS.V
                    FStP My_V_Left
                   { My_V_Right := Top_RightS.V }
                    FLd Top_RightS.V
                    FStP My_V_Right
                   { My_CLeft.Red := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_CLeft.Red
                   { My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_CLeft.Blue
                   { My_CLeft.Green := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_CLeft.Green
                   { My_CRight.Red := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_CRight.Red
                   { My_CRight.Blue := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_CRight.Blue
                   { My_CRight.Green := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                   { If Top_RightS.X < Top_LeftS.X then }
                    Mov EAx, My_X_Right
                    FAbs
                    Cmp EAx, My_X_Left
                    FStP My_CRight.Green
                    JGE @Over1
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov EBx, My_X_Left
                    Mov My_X_Left, EAx
                    Mov My_X_Right, EBx
                   { Swap My_RightT.I & My_LeftT.I }
                    FLd My_LeftT.I
                    FLd My_RightT.I
                    FStP My_LeftT.I
                    FStP My_RightT.I
                   { Swap My_LeftT.J & My_RightT.J }
                    FLd My_LeftT.J
                    FLd My_RightT.J
                    FStP My_LeftT.J
                    FStP My_RightT.J
                   { Swap My_V_Left & My_V_Right }
                    FLd My_V_Left
                    FLd My_V_Right
                    FStP My_V_Left
                    FStP My_V_Right
                   { Swap My_CLeft.Red & My_CRight.Red }
                    FLd My_CLeft.Red
                    FLd My_CRight.Red
                    FStP My_CLeft.Red
                    FStP My_CRight.Red
                   { Swap My_CLeft.Blue & My_CRight.Blue }
                    FLd My_CLeft.Blue
                    FLd My_CRight.Blue
                    FStP My_CLeft.Blue
                    FStP My_CRight.Blue
                   { Swap My_CLeft.Green & My_CRight.Green }
                    FLd My_CLeft.Green
                    FLd My_CRight.Green
                    FStP My_CLeft.Green
                    FStP My_CRight.Green
                    @Over1:
                   { Where_X := My_X_Left }
                    Mov EBx, My_X_Left
                    Mov Where_X, EBx
                    Pop EBx
                    Pop EAx
                    FWait
                  End;
                 {$EndIf} {SP}
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef SpeedPascal}
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_R := Trunc( My_CLeft.Red * Shift_Control );
                        Where_B := Trunc( My_CLeft.Blue * Shift_Control );
                        Where_G := Trunc( My_CLeft.Green * Shift_Control );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control );
                        Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control );
                        Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If  Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Inc( Amount, Where_X );
                              Where_R := Where_R - ( Delta_R * Where_X );
                              Where_B := Where_B - ( Delta_B * Where_X );
                              Where_G := Where_G - ( Delta_G * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$Else}
                        Asm
                          Push EAx
                          Push EBx
                          Push EDx
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov EAx, My_X_Right
                         { MOffset := My_Index + My_X_Left }
                          Mov EBx, My_Index
                          Sub EAx, My_X_Left
                          Add EBx, My_X_Left
                          Inc EAx
                          Mov MOffset, EBx
                          Mov Amount, EAx
                         { DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount }
                          FLd My_RightT.I
                         { WhereT.I := My_LeftT.I }
                          FLd My_LeftT.I
                          FSt WhereT.I
                          FSub
                          FIDiv Amount
                          FStP DeltaT.I
                         { DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount }
                          FLd My_RightT.J
                         { WhereT.J := My_LeftT.J }
                          FLd My_LeftT.J
                          FSt WhereT.J
                          FSub
                          FIDiv Amount
                          FStP DeltaT.J
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          FLd My_V_Right
                         { Where_V := My_V_Left }
                          FLd My_V_Left
                          FSt Where_V
                          FSub
                          FIDiv Amount
                          FStP Delta_V
                         { Where_R := Trunc( My_CLeft.Red * Shift_Control ) }
                          FLd My_CLeft.Red
                          FIMul Shift_Control
                          FIStP Where_R
                         { Where_B := Trunc( My_CLeft.Blue * Shift_Control ) }
                          FLd My_CLeft.Blue
                          FIMul Shift_Control
                          FIStP Where_B
                         { Where_G := Trunc( My_CLeft.Green * Shift_Control ) }
                          FLd My_CLeft.Green
                          FIMul Shift_Control
                          FIStP Where_G
                         { Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Red
                          FSub My_CLeft.Red
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_R
                         { Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Blue
                          FSub My_CLeft.Blue
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_B
                         { Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Green
                          FSub My_CLeft.Green
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_G
                         {$IfDef Faster}
                         { If Where_X < 0 then }
                          Cmp Where_X, 0
                          JGE @Over1
                         { WhereT.I := WhereT.I - ( DeltaT.I * Where_X ) }
                          FLd WhereT.I
                          FLd DeltaT.I
                         { Dec( MOffset, Where_X ) }
                          Mov EBx, Where_X
                          FIMul Where_X
                          Sub MOffset, EBx
                          FSub
                         { Inc( Amount, Where_X ) }
                          Add Amount, EBx
                          FStP WhereT.I
                         { WhereT.J := WhereT.J - ( DeltaT.J * Where_X ) }
                          FLd WhereT.J
                          FLd DeltaT.J
                         { Where_R := Where_R - ( Delta_R * Where_X ) }
                          Mov EAx, Delta_R
                          FIMul Where_X
                          IMul EBx
                          FSub
                          Sub Where_R, EAx
                          FStP WhereT.J
                         { Where_B := Where_B - ( Delta_B * Where_X ) }
                          Mov EAx, Delta_B
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          FLd Where_V
                          IMul EBx
                          FLd Delta_V
                          Sub Where_B, EAx
                          FIMul Where_X
                         { Where_G := Where_G - ( Delta_G * Where_X ) }
                          Mov EAx, Delta_G
                          FSub
                          IMul EBx
                          FStP Where_V
                          Sub Where_G, EAx
                         { Where_X := 0 }
                          Mov Where_X, 0
                          @Over1:
                         {$EndIf} {Faster}
                          Pop EDx
                          Pop EBx
                          Pop EAx
                          FWait
                        End;
                       {$EndIf} {SP}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                               {$IfDef SpeedPascal}
                                Asm
                                  Push ESi
                                 { Where_A := 1.0 / Where_V }
                                  FLd1
                                  FLd Where_V
                                  FDiv
                                 { Check_Z := Trunc( Where_A ) }
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov EDx, MOffset
                                  FISt Check_Z
                                  Mov ESi, ZBuffer_Pointer
                                  FStP Where_A
                                  Dec EDx
                                  FWait
                                  Mov EAx, Check_Z
                                  And EAx, $7FFF
                                  Mov Okay, 1
                                  Cmp [ ESi + EDx * 2 ], Ax
                                  JA !Skip
                                  Mov Okay, 0
                                  !Skip:
                                  Pop ESi
                                End;
                               {$Else}
                                Asm
                                  Push EAx
                                  Push EDx
                                  Push ESi
                                 { Where_A := 1.0 / Where_V }
                                  FLd1
                                  FDiv Where_V
                                 { Check_Z := Trunc( Where_A ) }
                                  FISt Check_Z
                                  FStP Where_A
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov ESi, ZBuffer_Pointer
                                  Mov EDx, MOffset
                                  FWait
                                  Mov EAx, Check_Z
                                  And EAx, $7FFF
                                  Cmp [ ESi + EDx * 2 - 2 ], Ax
                                  SetNBE Okay
                                  Pop ESi
                                  Pop EDx
                                  Pop EAx
                                End;
                               {$EndIf} {SP}
                                If Okay
                                  then
                                    Begin
                                     {$IfDef SpeedPascal}
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                     {$Else}
                                      Asm
                                       { Calc_I := Trunc( WhereT.I * Where_A ) }
                                        FLd WhereT.I
                                        FMul Where_A
                                        FIStP Calc_I
                                       { Calc_J := Trunc( WhereT.J * Where_A ) }
                                        FLd WhereT.J
                                        FMul Where_A
                                        FIStP Calc_J
                                        FWait
                                      End;
                                     {$EndIf} {SP}
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                           {$IfDef SpeedPascal}
                                            Asm
                                              Push EDi
                                             { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                                              Mov EAx, Calc_J
                                              Mul dword ptr Texture_Width
                                             { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                                              Mov EDi, Texture_Pointer
                                              Add EAx, Calc_I
                                              Mov Texture_Offset, EAx
                                              MovZX EAx, byte ptr [ EDi + EAx ]
                                              Mov My_Color, EAx
                                              Pop EDi
                                            End;
                                           {$Else}
                                            Asm
                                              Push EAx
                                              Push EDx
                                              Push EDi
                                             { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                                              Mov EAx, Calc_J
                                              Mul Texture_Width
                                             { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                                              Mov EDi, Texture_Pointer
                                              Add EAx, Calc_I
                                              Mov Texture_Offset, EAx
                                              MovZX EAx, byte ptr [ EDi + EAx ]
                                              Mov My_Color, EAx
                                              Pop EDi
                                              Pop EDx
                                              Pop EAx
                                            End;
                                           {$EndIf} {SP}
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                 {$IfDef SpeedPascal}
                                                  Asm
                                                   { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                                    Mov EAx, Check_Z
                                                    Mov EDi, ZBuffer_Pointer
                                                    Mov EBx, MOffset
                                                    And EAx, $7FFF
                                                    Dec EBx
                                                    Mov [ EDi + EBx * 2 ], Ax
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    Mov EBx, My_Color
                                                   { Calc_R := Where_R shr Shift_Value } {16}
                                                    Mov EAx, Where_R
                                                    LEA ESi, Red_Hold
                                                    ShR EAx, 16
                                                    MovZX Dx, byte ptr [ ESi + EBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Red, ECx
                                                   { My_Blue := Blue_Hold[ My_Color ] }
                                                   { Calc_B := Where_B shr Shift_Value } {16}
                                                    Mov EAx, Where_B
                                                    LEA ESi, Blue_Hold
                                                    ShR EAx, 16
                                                    MovZX Dx, byte ptr [ ESi + EBx ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Blue, ECx
                                                   { My_Green := Green_Hold[ My_Color ] }
                                                   { Calc_G := Where_G shr Shift_Value } {16}
                                                    Mov EAx, Where_G
                                                    LEA ESi, Green_Hold
                                                    ShR EAx, 16
                                                    MovZX Dx, byte ptr [ ESi + EBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                  End;
                                                 {$Else}
                                                  Asm
                                                    PushAD
                                                   { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                                    Mov EAx, Check_Z
                                                    Mov EDi, ZBuffer_Pointer
                                                    And EAx, $7FFF
                                                    Mov EBx, MOffset
                                                    Mov [ EDi + EBx * 2 - 2 ], Ax
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    Mov EBx, My_Color
                                                   { Calc_R := Where_R shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_R + 2
                                                    MovZX Dx, byte ptr Red_Hold[ EBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Red, ECx
                                                   { My_Blue := Blue_Hold[ My_Color ] }
                                                   { Calc_B := Where_B shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_B + 2
                                                    MovZX Dx, byte ptr Blue_Hold[ EBx ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Blue, ECx
                                                   { My_Green := Green_Hold[ My_Color ] }
                                                   { Calc_G := Where_G shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_G + 2
                                                    MovZX Dx, byte ptr Green_Hold[ EBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                    PopAD
                                                  End;
                                                 {$EndIf} {SP}
                                                  Area_Pointer^[ MOffset ] := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                                End;
                                          End;
                                    End;
                              End;
                         {$IfDef SpeedPascal}
                          Inc( Where_R, Delta_R );
                          Where_V := Where_V + Delta_V;
                          Inc( Where_B, Delta_B );
                          WhereT.J := WhereT.J + DeltaT.J;
                          Inc( Where_G, Delta_G );
                          WhereT.I := WhereT.I + DeltaT.I;
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                         {$Else}
                          Asm
                            Push EAx
                            Push EBx
                           { Inc( Where_R, Delta_R }
                            Mov EAx, Delta_R
                           { Inc( Where_X ) }
                            Inc Where_X
                            Add Where_R, EAx
                           { Inc( Where_B, Delta_B }
                            Mov EBx, Delta_B
                           { Where_V := Where_V + Delta_V }
                            FLd Where_V
                            Add Where_B, EBx
                            FAdd Delta_V
                           { Inc( Where_G, Delta_G }
                            Mov EAx, Delta_G
                            FStP Where_V
                            Add Where_G, EAx
                           { WhereT.J := WhereT.J + DeltaT.J }
                            FLd WhereT.J
                            FAdd DeltaT.J
                           { Inc( MOffset ) }
                            Inc MOffset
                            FStP WhereT.J
                           { WhereT.I := WhereT.I + DeltaT.I }
                            FLd WhereT.I
                            FAdd DeltaT.I
                           { Dec( Amount ) }
                            Dec Amount
                            FStP WhereT.I
                            Pop EBx
                            Pop EAx
                          End;
                         {$EndIf} {SP}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
           {$IfDef SpeedPascal}
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Inc( My_Index, Image_Width );
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIF}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
           {$Else}
            Asm
              PushAD
             { Top_LeftS.X := Top_LeftS.X + D_Left.X }
              FLd Top_LeftS.X
              FAdd D_Left.X
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
              FStP Top_LeftS.X
              Add My_Index, EAx
             { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
              FLd Top_LeftC.Red
              FAdd DC_Left.Red
              FStP Top_LeftC.Red
             { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
              FLd Top_LeftC.Blue
              FAdd DC_Left.Blue
              FStP Top_LeftC.Blue
             { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
              FLd Top_LeftC.Green
              FAdd DC_Left.Green
              FStP Top_LeftC.Green
             { Top_LeftT.I := Top_LeftT.I + DLeftT.I }
              FLd Top_LeftT.I
              FAdd DLeftT.I
              FStP Top_LeftT.I
             { Inc( Top_Left_Y ) }
              Inc Top_Left_Y
             { Top_LeftT.J := Top_LeftT.J + DLeftT.J }
              FLd Top_LeftT.J
              FAdd DLeftT.J
              FStP Top_LeftT.J
             { Inc( Top_Right_Y ) }
              Inc Top_Right_Y
             { Top_LeftS.V := Top_LeftS.V + D_Left.V }
              FLd Top_LeftS.V
              FAdd D_Left.V
              FStP Top_LeftS.V
             { Top_RightS.X := Top_RightS.X + D_Right.X }
              FLd Top_RightS.X
              FAdd D_Right.X
              FStP Top_RightS.X
             { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
              FLd Top_RightC.Red
              FAdd DC_Right.Red
              FStP Top_RightC.Red
             { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
              FLd Top_RightC.Blue
              FAdd DC_Right.Blue
              FStP Top_RightC.Blue
             { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
              FLd Top_RightC.Green
              FAdd DC_Right.Green
              FStP Top_RightC.Green
             { Top_RightT.I := Top_RightT.I + DRightT.I }
              FLd Top_RightT.I
              FAdd DRightT.I
              FStP Top_RightT.I
             { Top_RightT.J := Top_RightT.J + DRightT.J }
              FLd Top_RightT.J
              FAdd DRightT.J
              FStP Top_RightT.J
             { Top_RightS.V := Top_RightS.V + D_Right.V }
              FLd Top_RightS.V
              FAdd D_Right.V
              FStP Top_RightS.V
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip1
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip1
             { MIndex := Left_Points[ Where_Left ] }
              MovZX EAx, word ptr Where_Left
              LEA EAx, [ EAx * 2 - 2 ]
              MovZX EBx, word ptr Left_Points[ EAx ]
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov ESi, R_Array
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov ESi, B_Array
              Mov Bottom_Left_R, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov ESi, G_Array
              Mov Bottom_Left_B, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
              ShL EBx, 2
             { Bottom_Left_Z := Z_Array[ MIndex ] }
              Mov ESi, Z_Array
              Mov Bottom_Left_G, EAx
              Mov EAx, [ ESi + EBx ]
             { Bottom_Left_V := 1.0 / Bottom_Left_Z }
              FLd1
              Mov Bottom_Left_Z, EAx
              FIDiv Bottom_Left_Z
             { Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V }
              Mov ESi, I_Array
              FStP Bottom_Left_V
              FILd dword ptr [ ESi + EBx ]
              FMul Bottom_Left_V
             { Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V }
              Mov ESi, J_Array
              FStP Bottom_LeftT.I
              FILd dword ptr [ ESi + EBx ]
              FMul Bottom_Left_V
             { Bottom_Left_X := X_Array[ MIndex ] }
              Mov ESi, X_Array
              FStP Bottom_LeftT.J
              Mov EAx, [ ESi + EBx ]
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov ESi, Y_Array
              Mov Bottom_Left_X, EAx
              Mov EAx, [ ESi + EBx ]
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip2
             { D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left }
              FILd Bottom_Left_X
              FSub Top_LeftS.X
              FIDiv Dy_Left
              FStP D_Left.X
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
              FILd Bottom_Left_R
              FSub Top_LeftC.Red
              FIDiv Dy_Left
              FStP DC_Left.Red
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
              FILd Bottom_Left_B
              FSub Top_LeftC.Blue
              FIDiv Dy_Left
              FStP DC_Left.Blue
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
              FILd Bottom_Left_G
              FSub Top_LeftC.Green
              FIDiv Dy_Left
              FStP DC_Left.Green
             { DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left }
              FLd Bottom_LeftT.I
              FSub Top_LeftT.I
              FIDiv Dy_Left
              FStP DLeftT.I
             { DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left }
              FLd Bottom_LeftT.J
              FSub Top_LeftT.J
              FIDiv Dy_Left
              FStP DLeftT.J
             { D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left }
              FLd Bottom_Left_V
              FSub Top_LeftS.V
              FIDiv Dy_Left
              FStP D_Left.V
              @Skip2:
             { Inc( Where_Left ) }
              Inc Where_Left
              @Skip1:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0 then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX EAx, word ptr Where_Right
              LEA EAx, [ EAx * 2 - 2 ]
              MovZX EBx, word ptr Right_Points[ EAx ]
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov ESi, R_Array
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov ESi, B_Array
              Mov Bottom_Right_R, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov ESi, G_Array
              Mov Bottom_Right_B, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
              ShL EBx, 2
             { Bottom_Right_Z := Z_Array[ MIndex ] }
              Mov ESi, Z_Array
              Mov Bottom_Right_G, EAx
              Mov EAx, [ ESi + EBx ]
             { Bottom_Right_V := 1.0 / Bottom_Right_Z }
              FLd1
              Mov Bottom_Right_Z, EAx
              FIDiv Bottom_Right_Z
             { Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V }
              Mov ESi, I_Array
              FStP Bottom_Right_V
              FILd dword ptr [ ESi + EBx ]
              FMul Bottom_Right_V
             { Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V }
              Mov ESi, J_Array
              FStP Bottom_RightT.I
              FILd dword ptr [ ESi + EBx ]
              FMul Bottom_Right_V
             { Bottom_Right_X := X_Array[ MIndex ] }
              Mov ESi, X_Array
              FStP Bottom_RightT.J
              Mov EAx, [ ESi + EBx ]
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov ESi, Y_Array
              Mov Bottom_Right_X, EAx
              Mov EAx, [ ESi + EBx ]
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
             { D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right }
              FILd Bottom_Right_X
              FSub Top_RightS.X
              FIDiv Dy_Right
              FStP D_Right.X
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
              FILd Bottom_Right_R
              FSub Top_RightC.Red
              FIDiv Dy_Right
              FStP DC_Right.Red
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
              FILd Bottom_Right_B
              FSub Top_RightC.Blue
              FIDiv Dy_Right
              FStP DC_Right.Blue
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
              FILd Bottom_Right_G
              FSub Top_RightC.Green
              FIDiv Dy_Right
              FStP DC_Right.Green
             { DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right }
              FLd Bottom_RightT.I
              FSub Top_RightT.I
              FIDiv Dy_Right
              FStP DRightT.I
             { DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right }
              FLd Bottom_RightT.J
              FSub Top_RightT.J
              FIDiv Dy_Right
              FStP DRightT.J
             { D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right }
              FLd Bottom_Right_V
              FSub Top_RightS.V
              FIDiv Dy_Right
              FStP D_Right.V
              @Skip4:
             { Inc( Where_Right ) }
              Inc Where_Right
              @Skip3:
              PopAD
            End;
           {$EndIf} {SP}
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Asm
            FInit
          End;
          Hold1 := 1.0;
          Local_Shift_Control := Shift_Control;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  Asm
                   { My_X_Left := Trunc( Top_LeftS.X ) }
                   { My_X_Right := Trunc( Top_RightS.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_LeftS.X
                    LEA R9, Top_RightS.X
                    CvtTSD2SI EBx, [ R8 ]
                    CvtTSD2SI EAx, [ R9 ]
                   {$Else}
                    CvtTSD2SI EBx, Top_LeftS.X
                    CvtTSD2SI EAx, Top_RightS.X
                   {$EndIf}
                    Mov My_X_Left, EBx
                    Mov My_X_Right, EAx
                   { My_LeftT.? := Top_LeftT.? }
                    MovUPD Xmm0, Top_LeftT
                   { My_RightT.? := Top_RightT.? }
                    MovUPD Xmm1, Top_RightT
                    MovUPD My_LeftT, Xmm0
                    MovUPD My_RightT, Xmm1
                   { My_V_Left := Top_LeftS.V }
                    MovSD Xmm0, Top_LeftS.V
                   { My_V_Right := Top_RightS.V }
                    MovSD Xmm1, Top_RightS.V
                    MovSD My_V_Left, Xmm0
                    MovSD My_V_Right, Xmm1
                   { My_CLeft.Red := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_CLeft.Red
                   { My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_CLeft.Blue
                   { My_CLeft.Green := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_CLeft.Green
                   { My_CRight.Red := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_CRight.Red
                   { My_CRight.Blue := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_CRight.Blue
                   { My_CRight.Green := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_CRight.Green
                   { If My_X_Right < My_X_Left then }
                    Cmp EAx, EBx
                    FWait
                    JGE @Over1
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Left, EAx
                   { Swap My_LeftT.? & My_RightT.? }
                    MovUPD Xmm0, My_LeftT
                    Mov My_X_Right, EBx
                    MovUPD Xmm1, My_RightT
                    MovUPD My_RightT, Xmm0
                   { Swap My_V_Left & My_V_Right }
                    MovSD Xmm0, My_V_Left
                    MovUPD My_LeftT, Xmm1
                    MovSD Xmm1, My_V_Right
                    MovSD My_V_Right, Xmm0
                   { Swap My_CLeft.? & My_CRight.? }
                    MovUPS Xmm0, My_CLeft
                    MovSD My_V_Left, Xmm1
                    MovUPS Xmm1, My_CRight
                    MovUPS My_CRight, Xmm0
                    MovUPS My_CLeft, Xmm1
                    @Over1:
                   { Where_X := My_X_Left }
                    Mov EBx, My_X_Left
                    Mov Where_X, EBx
                  End [ 'RAx', 'RBx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'St(0)' ];
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
{revised}
                       {$IfDef Vector}
                        Asm
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov EAx, My_X_Right
                         { MOffset := My_Index + My_X_Left }
                          Mov EBx, My_Index
                          Sub EAx, My_X_Left
                          Add EBx, My_X_Left
                          Inc EAx
                          Mov MOffset, EBx
                          CvtSI2SD Xmm2, EAx
                         { DeltaT.? := ( My_RightT.? - My_LeftT.? ) / Amount }
                          MovUPD Xmm0, My_RightT
                          MovUPD Xmm1, My_LeftT
                          MovDDup Xmm2, Xmm2
                         { WhereT.? := My_LeftT.? }
                          MovUPD WhereT, Xmm1
                          SubPD Xmm0, Xmm1
                          Mov Amount, EAx
                          DivPD Xmm0, Xmm2
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          MovSD Xmm4, My_V_Right
                          MovSD Xmm5, My_V_Left
                          MovUPD DeltaT, Xmm0
                         { Where_V := My_V_Left }
                          SubSD Xmm4, Xmm5
                          MovSD Where_V, Xmm5
                          DivSD Xmm4, Xmm2
                         { WhereC.? := My_CLeft.? }
                          MovUPS Xmm6, My_CLeft
                          MovSD Delta_V, Xmm4
                         { WhereC.Alpha := 0 }
                          XOr R8, R8
                          MovUPS WhereC, Xmm6
                          CvtSI2SS Xmm0, EAx
                          Mov WhereC.Alpha, R8d
                         { DeltaC.Red := ( My_CRight.Red - My_CLeft.Red ) / Amount }
                         { DeltaC.Blue :=  ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) }
                         { DeltaC.Green := ( My_CRight.Green - My_CLeft.Green ) / Amount }
                          MovUPS Xmm1, My_CRight
                          MovUPS Xmm3, My_CLeft
                          ShufPS Xmm0, Xmm0, 0
                          SubPS Xmm1, Xmm3
                          XOrPS Xmm4, Xmm4
                          DivPS Xmm1, Xmm0
                         { DeltaC.Alpha := 0 }
                          BlendPS Xmm1, Xmm4, 8
                          MovUPS DeltaC, Xmm1
                         {$IfDef Faster}
                         { If Where_X < 0 then Begin }
                          Cmp Where_X, R8d
                          JGE @Over1
                         { Dec( MOffset, Where_X ) }
                          Mov EBx, Where_X
                          Sub MOffset, EBx
                         { Inc( Amount, Where_X ) }
                          CvtSI2SS Xmm7, EBx
                          Add Amount, EBx
                         { WhereC.? := WhereC.? - ( DeltaC.? * Where_X ) }
                          MovUPS Xmm6, WhereC
                          ShufPS Xmm7, Xmm7, 0
                          MovUPS Xmm5, DeltaC
                          MulPS Xmm5, Xmm7
                          CvtSI2SD Xmm7, EBx
                          SubPS Xmm6, Xmm5
                         { WhereT.? := WhereT.? - ( DeltaT.? * Where_X ) }
                          MovUPD Xmm0, WhereT
                          MovUPS WhereC, Xmm6
                          MovUPD Xmm1, DeltaT
                          MovDDup Xmm2, Xmm7
                          MulPD Xmm1, Xmm2
                          SubPD Xmm0, Xmm1
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          MovSD Xmm3, Where_V
                          MovUPD WhereT, Xmm0
                          MovSD Xmm4, Delta_V
                          MulSD Xmm4, Xmm7
                          SubSD Xmm3, Xmm4
                         { Where_X := 0 }
                          Mov Where_X, R8d
                          MovSD Where_V, Xmm3
                          @Over1:
                         {$EndIf} {Faster}
                        End [ 'RAx', 'RBx', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
                       {$Else}
                        Asm
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov EAx, My_X_Right
                         { MOffset := My_Index + My_X_Left }
                          Mov EBx, My_Index
                          Sub EAx, My_X_Left
                          Add EBx, My_X_Left
                          Inc EAx
                          Mov MOffset, EBx
                          Mov Amount, EAx
                         { DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount }
                          MovSD Xmm0, My_RightT.I
                          CvtSI2SD Xmm2, EAx
                          MovSD Xmm1, My_LeftT.I
                         { WhereT.I := My_LeftT.I }
                          MovSD WhereT.I, Xmm1
                          SubSD Xmm0, Xmm1
                          DivSD Xmm0, Xmm2
                          MovSD DeltaT.I, Xmm0
                         { DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount }
                          MovSD Xmm3, My_RightT.J
                          MovSD Xmm4, My_LeftT.J
                         { WhereT.J := My_LeftT.J }
                          MovSD WhereT.J, Xmm4
                          SubSD Xmm3, Xmm4
                          DivSD Xmm3, Xmm2
                          MovSD DeltaT.J, Xmm3
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          MovSD Xmm4, My_V_Right
                          MovSD Xmm5, My_V_Left
                         { Where_V := My_V_Left }
                          MovSD Where_V, Xmm5
                          SubSD Xmm4, Xmm5
                          DivSD Xmm4, Xmm2
                          MovSD Delta_V, Xmm4
                         { Where_R := Trunc( My_CLeft.Red * Shift_Control ) }
                          MovSS Xmm5, My_CLeft.Red
                          MulSS Xmm5, Local_Shift_Control
                          CvtSI2SS Xmm0, EAx
                          CvtTSS2SI EAx, Xmm5
                         { Where_B := Trunc( My_CLeft.Blue * Shift_Control ) }
                          MovSS Xmm6, My_CLeft.Blue
                          Mov Where_R, EAx
                          MulSS Xmm6, Local_Shift_Control
                          CvtTSS2SI EBx, Xmm6
                         { Where_G := Trunc( My_CLeft.Green * Shift_Control ) }
                          MovSS Xmm7, My_CLeft.Green
                          Mov Where_B, EBx
                          MulSS Xmm7, Local_Shift_Control
                          CvtTSS2SI ECx, Xmm7
                         { Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control ) }
                          MovSS Xmm8, My_CRight.Red
                          Mov Where_G, ECx
                          SubSS Xmm8, My_CLeft.Red
                          DivSS Xmm8, Xmm0
                          MulSS Xmm8, Local_Shift_Control
                          CvtTSS2SI EAx, Xmm8
                         { Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control ) }
                          MovSS Xmm9, My_CRight.Blue
                          Mov Delta_R, EAx
                          SubSS Xmm9, My_CLeft.Blue
                          DivSS Xmm9, Xmm0
                          MulSS Xmm9, Local_Shift_Control
                          CvtTSS2SI EBx, Xmm9
                         { Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control ) }
                          MovSS Xmm10, My_CRight.Green
                          Mov Delta_B, EBx
                          SubSS Xmm10, My_CLeft.Green
                          DivSS Xmm10, Xmm0
                          MulSS Xmm10, Local_Shift_Control
                          CvtTSS2SI ECx, Xmm10
                          Mov Delta_G, ECx
                         {$IfDef Faster}
                         { If Where_X < 0 then Begin }
                          Cmp Where_X, 0
                          JGE @Over1
                         { WhereT.I := WhereT.I - ( DeltaT.I * Where_X ) }
                          MovSD Xmm0, WhereT.I
                          MovSD Xmm1, DeltaT.I
                         { Dec( MOffset, Where_X ) }
                          Mov EBx, Where_X
                          CvtSI2SD Xmm7, EBx
                          MulSD Xmm1, Xmm7
                          Sub MOffset, EBx
                          SubSD Xmm0, Xmm1
                         { Inc( Amount, Where_X ) }
                          Add Amount, EBx
                         { WhereT.J := WhereT.J - ( DeltaT.J * Where_X ) }
                          MovSD Xmm2, WhereT.J
                          MovSD WhereT.I, Xmm0
                          MovSD Xmm3, DeltaT.J
                         { Where_R := Where_R - ( Delta_R * Where_X ) }
                          Mov EAx, Delta_R
                          MulSD Xmm3, Xmm7
                          IMul EBx
                          SubSD Xmm2, Xmm3
                          Sub Where_R, EAx
                          MovSD WhereT.J, Xmm2
                         { Where_B := Where_B - ( Delta_B * Where_X ) }
                          Mov EAx, Delta_B
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          MovSD Xmm3, Where_V
                          IMul EBx
                          MovSD Xmm4, Delta_V
                          Sub Where_B, EAx
                          MulSD Xmm4, Xmm7
                         { Where_G := Where_G - ( Delta_G * Where_X ) }
                          Mov EAx, Delta_G
                          SubSD Xmm3, Xmm4
                          IMul EBx
                          MovSD Where_V, Xmm3
                          Sub Where_G, EAx
                         { Where_X := 0 }
                          Mov Where_X, 0
                         { End }
                          @Over1:
                         {$EndIf} {Faster}
                        End [ 'RAx', 'RBx', 'RDx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4',
                              'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9', 'Xmm10' ];
                       {$EndIf} {Vector}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Asm
                                 { Where_A := Hold1 / Where_V }
                                  MovSD Xmm0, Hold1
                                  Mov R8, ZBuffer_Pointer
                                  DivSD Xmm0, Where_V
                                 { Check_Z := Trunc( Where_A ); Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z }
                                  MovSXD R9, MOffset
                                  CvtSD2SI EAx, Xmm0
                                  MovSD Where_A, Xmm0
                                  Mov Check_Z, EAx
                                  Cmp [ R8 + R9 * 2 - 2 ], Ax
                                  SetNBE Okay
                                End [ 'RAx', 'R8', 'R9', 'Xmm0' ];
                                If Okay
                                  then
                                    Begin
                                      Asm
                                        MovSD Xmm0, Where_A
                                       { Calc_I := Trunc( WhereT.I * Where_A ) }
                                        MovSD Xmm1, WhereT.I
                                       { Calc_J := Trunc( WhereT.J * Where_A ) }
                                        MovSD Xmm2, WhereT.J
                                        MulSD Xmm1, Xmm0
                                        MulSD Xmm2, Xmm0
                                        CvtTSD2SI R8d, Xmm1
                                        CvtTSD2SI R9d, Xmm2
                                        Mov Calc_I, R8d
                                        Mov Calc_J, R9d
                                      End [ 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2' ];
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Asm
                                             { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                                              Mov EAx, Calc_J
                                             { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                                              MovSXD R8, Calc_I
                                              Mul Texture_Width
                                              Mov R9, Texture_Pointer
                                              Add R8, RAx
                                              Mov Texture_Offset, R8d
                                              MovZX EAx, byte ptr [ R9 + R8 ]
                                              Mov My_Color, EAx
                                            End [ 'RAx', 'RDx', 'R8', 'R9' ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                 {$IfDef Vector}
                                                  Asm
                                                   { ZBuffer_Pointer^[ MOffset ] := Check_Z and $FFFF }
                                                    Mov EAx, Check_Z
                                                    Mov R8, ZBuffer_Pointer
                                                    MovSXD RBx, MOffset
                                                    Mov [ R8 + RBx * 2 - 2 ], Ax
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    MovZX RBx, byte ptr My_Color
                                                   { Calc_R := Where_R }
                                                    LEA RSi, Red_Hold
                                                    CvtTSS2SI EAx, WhereC.Red
                                                    MovZX EDx, byte ptr [ RSi + RBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                   { My_Blue := Blue_Hold[ My_Color ]; Calc_B := Where_B }
                                                    LEA RSi, Blue_Hold
                                                    MovZX ECx, Ah
                                                    CvtTSS2SI EAx, WhereC.Blue
                                                    MovZX EDx, byte ptr [ RSi + RBx ]
                                                    Mov My_Red, ECx
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                   { My_Green := Green_Hold[ My_Color ]; Calc_G := Where_G }
                                                    LEA RSi, Green_Hold
                                                    MovZX ECx, Ah
                                                    CvtTSS2SI EAx, WhereC.Green
                                                    Mov My_Blue, ECx
                                                    MovZX EDx, byte ptr [ RSi + RBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8' ];
                                                 {$Else}
                                                  Asm
                                                   { ZBuffer_Pointer^[ MOffset ] := Check_Z and $FFFF }
                                                    Mov EAx, Check_Z
                                                    Mov RDi, ZBuffer_Pointer
                                                    And EAx, $FFFF
                                                    MovSXD RBx, MOffset
                                                    Mov [ RDi + RBx * 2 - 2 ], Ax
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    MovZX RBx, byte ptr My_Color
                                                   { Calc_R := Where_R shr Shift_Value } {16}
                                                    LEA RSi, Red_Hold
                                                    Mov Ax, word ptr Where_R + 2
                                                    MovZX Dx, byte ptr [ RSi + RBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Red, ECx
                                                   { My_Blue := Blue_Hold[ My_Color ] }
                                                   { Calc_B := Where_B shr Shift_Value } {16}
                                                    LEA RSi, Blue_Hold
                                                    Mov Ax, word ptr Where_B + 2
                                                    MovZX Dx, byte ptr [ RSi + RBx ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Blue, ECx
                                                   { My_Green := Green_Hold[ My_Color ] }
                                                   { Calc_G := Where_G shr Shift_Value } {16}
                                                    LEA RSi, Green_Hold
                                                    Mov Ax, word ptr Where_G + 2
                                                    MovZX Dx, byte ptr [ RSi + RBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi' ];
                                                 {$EndIf} {Vector}
                                                  Area_Pointer^[ MOffset ] := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                                End;
                                          End;
                                    End;
                              End;
                         {$IfDef Vector}
                          Asm
                           { WhereC.? := WhereC.? + DeltaC.? }
                            MovUPS Xmm0, WhereC
                            MovUPS Xmm1, DeltaC
                           { WhereT.? := WhereT.? + DeltaT.? }
                            MovUPD Xmm2, WhereT
                            MovUPD Xmm3, DeltaT
                            AddPS Xmm0, Xmm1
                            AddPD Xmm2, Xmm3
                            MovUPS WhereC, Xmm0
                            MovUPD WhereT, Xmm2
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm1, Where_V
                            AddSD Xmm1, Delta_V
                           { Dec( Amount ) }
                            Dec Amount
                            MovSD Where_V, Xmm1
                           { Inc( MOffset ) }
                            Inc MOffset
                          End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                         {$Else}
                          Asm
                           { Inc( Where_R, Delta_R }
                            Mov EAx, Delta_R
                           { Inc( Where_X ) }
                            Inc Where_X
                            Add Where_R, EAx
                           { Inc( Where_B, Delta_B }
                            Mov EBx, Delta_B
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm0, Where_V
                            Add Where_B, EBx
                            AddSD Xmm0, Delta_V
                           { Inc( Where_G, Delta_G }
                            Mov EAx, Delta_G
                            MovSD Where_V, Xmm0
                            Add Where_G, EAx
                           { WhereT.J := WhereT.J + DeltaT.J }
                            MovSD Xmm1, WhereT.J
                            AddSD Xmm1, DeltaT.J
                           { Inc( MOffset ) }
                            Inc MOffset
                           { WhereT.I := WhereT.I + DeltaT.I }
                            MovSD Xmm0, WhereT.I
                            MovSD WhereT.J, Xmm1
                            AddSD Xmm0, DeltaT.I
                           { Dec( Amount ) }
                            Dec Amount
                            MovSD WhereT.I, Xmm0
                          End [ 'RAx', 'RBx', 'Xmm0', 'Xmm1' ];
                         {$EndIf} {Vector}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Asm
             { Top_LeftS.? := Top_LeftS.? + D_Left.? }
              MovUPD Xmm0, Top_LeftS
              MovUPD Xmm1, D_Left
             { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
              MovUPS Xmm2, Top_LeftC
              MovUPS Xmm3, DC_Left
              AddPD Xmm0, Xmm1
              AddPS Xmm2, Xmm3
              MovUPD Top_LeftS, Xmm0
              MovUPS Top_LeftC, Xmm2
             { Top_LeftT.? := Top_LeftT.? + DLeftT.? }
              MovUPD Xmm0, Top_LeftT
              MovUPD Xmm1, DLeftT
             { Top_RightS.? := Top_RightS.? + D_Right.? }
              MovUPD Xmm2, Top_RightS
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_LeftT, Xmm0
              MovUPD Top_RightS, Xmm2
             { Top_RightC.? := Top_RightC.? + DC_Right.? }
              MovUPS Xmm0, Top_RightC
              MovUPS Xmm1, DC_Right
             { Top_RightT.? := Top_RightT.? + DRightT.? }
              MovUPD Xmm2, Top_RightT
              MovUPD Xmm3, DRightT
              AddPS Xmm0, Xmm1
              AddPD Xmm2, Xmm3
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
              MovUPS Top_RightC, Xmm0
              MovUPD Top_RightT, Xmm2
              Add My_Index, EAx
             { Inc( Top_Left_Y ) }
              Inc Top_Left_Y
             { Inc( Top_Right_Y ) }
              Inc Top_Right_Y
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip1
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip1
             { MIndex := Left_Points[ Where_Left ] }
              MovZX RAx, Where_Left
              MovZX RBx, word ptr Left_Points[ RAx * 2 - 2 ]
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov RSi, R_Array
              MovZX RAx, byte ptr [ RSi + RBx ]
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov RSi, B_Array
              Mov Bottom_Left_R, EAx
              MovZX RAx, byte ptr [ RSi + RBx ]
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov RSi, G_Array
              Mov Bottom_Left_B, EAx
              MovZX RAx, byte ptr [ RSi + RBx ]
             { Bottom_Left_Z := Z_Array[ MIndex ] }
              Mov RSi, Z_Array
              Mov Bottom_Left_G, EAx
              Mov EAx, [ RSi + RBx * 4 ]
             { Bottom_Left_V := 1.0 / Bottom_Left_Z }
              MovSD Xmm0, Hold1
              CvtSI2SD Xmm1, EAx
              Mov Bottom_Left_Z, EAx
              DivSD Xmm0, Xmm1
             { Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V }
              Mov RSi, I_Array
              MovSD Bottom_Left_V, Xmm0
              CvtSI2SD Xmm2, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm2, Xmm0
             { Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V }
              Mov RSi, J_Array
              MovSD Bottom_LeftT.I, Xmm2
              CvtSI2SD Xmm1, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm1, Xmm0
             { Bottom_Left_X := X_Array[ MIndex ] }
              Mov RSi, X_Array
              MovSD Bottom_LeftT.J, Xmm1
              Mov EAx, [ RSi + RBx * 4 ]
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              Mov Bottom_Left_X, EAx
              CvtSI2SD Xmm2, EAx
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip2
             { D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left }
              CvtSI2SD Xmm4, EAx
              SubSD Xmm2, Top_LeftS.X
              DivSD Xmm2, Xmm4
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Left_R
              CvtSI2SS Xmm1, [ R8 ]
             {$Else}
              CvtSI2SS Xmm1, Bottom_Left_R
             {$EndIf}
              MovSD D_Left.X, Xmm2
              SubSS Xmm1, Top_LeftC.Red
              CvtSI2SS Xmm0, EAx
              DivSS Xmm1, Xmm0
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Left_B
              CvtSI2SS Xmm2, [ R8 ]
             {$Else}
              CvtSI2SS Xmm2, Bottom_Left_B
             {$EndIf}
              MovSS DC_Left.Red, Xmm1
              SubSS Xmm2, Top_LeftC.Blue
              DivSS Xmm2, Xmm0
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Left_G
              CvtSI2SS Xmm1, [ R8 ]
             {$Else}
              CvtSI2SS Xmm1, Bottom_Left_G
             {$EndIf}
              MovSS DC_Left.Blue, Xmm2
              SubSS Xmm1, Top_LeftC.Green
              DivSS Xmm1, Xmm0
             { DLeftT.? := ( Bottom_LeftT.? - Top_LeftT.? ) / Dy_Left }
              MovUPD Xmm7, Bottom_LeftT
              MovUPD Xmm8, Top_LeftT
              MovSS DC_Left.Green, Xmm1
              MovDDup Xmm4, Xmm4
              SubPD Xmm7, Xmm8
             { D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left }
              MovSD Xmm2, Bottom_Left_V
              DivPD Xmm7, Xmm4
              SubSD Xmm2, Top_LeftS.V
              DivSD Xmm2, Xmm4
              MovUPD DLeftT, Xmm7
              MovSD D_Left.V, Xmm2
              @Skip2:
             { Inc( Where_Left ) }
              Inc Where_Left
              @Skip1:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0 then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX RAx, Where_Right
              MovZX RBx, word ptr Right_Points[ RAx * 2 - 2 ]
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov RSi, R_Array
              MovZX RAx, byte ptr [ RSi + RBx ]
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov RSi, B_Array
              Mov Bottom_Right_R, EAx
              MovZX RAx, byte ptr [ RSi + RBx ]
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov RSi, G_Array
              Mov Bottom_Right_B, EAx
              MovZX RAx, byte ptr [ RSi + RBx ]
             { Bottom_Right_Z := Z_Array[ MIndex ] }
              Mov RSi, Z_Array
              Mov Bottom_Right_G, EAx
              Mov EAx, [ RSi + RBx * 4 ]
             { Bottom_Right_V := 1.0 / Bottom_Right_Z }
              MovSD Xmm0, Hold1
              CvtSI2SD Xmm1, EAx
              Mov Bottom_Right_Z, EAx
              DivSD Xmm0, Xmm1
              MovSD Bottom_Right_V, Xmm0
             { Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V }
              Mov RSi, I_Array
              CvtSI2SD Xmm2, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm2, Xmm0
              MovSD Bottom_RightT.I, Xmm2
             { Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V }
              Mov RSi, J_Array
              CvtSI2SD Xmm3, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm3, Xmm0
              MovSD Bottom_RightT.J, Xmm3
             { Bottom_Right_X := X_Array[ MIndex ] }
              Mov RSi, X_Array
              Mov EAx, [ RSi + RBx * 4 ]
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              Mov Bottom_Right_X, EAx
              CvtSI2SD Xmm0, EAx
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
             { D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right }
              CvtSI2SD Xmm4, EAx
              SubSD Xmm0, Top_RightS.X
              DivSD Xmm0, Xmm4
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
              CvtSI2SS Xmm5, EAx
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Right_R
              CvtSI2SS Xmm1, [ R8 ]
             {$Else}
              CvtSI2SS Xmm1, Bottom_Right_R
             {$EndIf}
              MovSD D_Right.X, Xmm0
              SubSS Xmm1, Top_RightC.Red
              DivSS Xmm1, Xmm5
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Right_B
              CvtSI2SS Xmm0, [ R8 ]
             {$Else}
              CvtSI2SS Xmm0, Bottom_Right_B
             {$EndIf}
              MovSS DC_Right.Red, Xmm1
              SubSS Xmm0, Top_RightC.Blue
              DivSS Xmm0, Xmm5
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Right_G
              CvtSI2SS Xmm1, [ R8 ]
             {$Else}
              CvtSI2SS Xmm1, Bottom_Right_G
             {$EndIf}
              MovSS DC_Right.Blue, Xmm0
              SubSS Xmm1, Top_RightC.Green
              DivSS Xmm1, Xmm5
             { DRightT.? := ( Bottom_RightT.? - Top_RightT.? ) / Dy_Right }
              MovUPD Xmm7, Bottom_RightT
              MovUPD Xmm8, Top_RightT
              MovSS DC_Right.Green, Xmm1
              MovDDup Xmm4, Xmm4
              SubPD Xmm7, Xmm8
             { D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right }
              MovSD Xmm0, Bottom_Right_V
              DivPD Xmm7, Xmm4
              SubSD Xmm0, Top_RightS.V
              DivSD Xmm0, Xmm4
              MovUPD DRightT, Xmm7
              MovSD D_Right.V, Xmm0
              @Skip4:
             { Inc( Where_Right ) }
              Inc Where_Right
              @Skip3:
            End [ 'RAx', 'RBx', 'RSi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm7', 'Xmm8' ];
{revised}
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Arm}
          Hold1 := 1.0;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef Intel16}
                  Asm
                    FInit
                   { My_X_Left := Trunc( Top_LeftS.X ) }
                    FLd Top_LeftS.X
                    FIStP My_X_Left
                   { My_X_Right := Trunc( Top_RightS.X ) }
                    FLd Top_RightS.X
                    FIStP My_X_Right
                   { My_LeftT.I := Top_LeftT.I }
                    FLd Top_LeftT.I
                    FStP My_LeftT.I
                   { My_RightT.I := Top_RightT.I }
                    FLd Top_RightT.I
                    FStP My_RightT.I
                   { My_LeftT.J := Top_LeftT.J }
                    FLd Top_LeftT.J
                    FStP My_LeftT.J
                   { My_RightT.J := Top_RightT.J }
                    FLd Top_RightT.J
                    FStP My_RightT.J
                   { My_CLeft.Red := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_CLeft.Red
                   { My_CRight.Red := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_CRight.Red
                   { My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_CLeft.Blue
                   { My_CRight.Blue := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_CRight.Blue
                   { My_CLeft.Green := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_CLeft.Green
                   { My_CRight.Green := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_CRight.Green
                   { My_V_Left := Top_LeftS.V }
                    FLd Top_LeftS.V
                    FStP My_V_Left
                   { My_V_Right := Top_RightS.V }
                    FLd Top_RightS.V
                    FStP My_V_Right
                   { If Top_RightS.X < Top_LeftS.X then }
                    FWait
                    Mov Dx, word ptr My_X_Left + 2
                    Mov Ax, word ptr My_X_Left
                    Cmp word ptr My_X_Right + 2, Dx
                    JG @Skip
                    JL @DoIt
                    Cmp word ptr My_X_Right, Ax
                    JAE @Skip
                    @DoIt:
                   { Swap My_X_Left & My_X_Right }
                    XChg word ptr My_X_Right, Ax
                    XChg word ptr My_X_Right + 2, Dx
                    Mov word ptr My_X_Left, Ax
                    Mov word ptr My_X_Left + 2, Dx
                   { Swap My_CLeft.Red & My_CRight.Red }
                    FLd My_CLeft.Red
                    FLd My_CRight.Red
                    FStP My_CLeft.Red
                    FStP My_CRight.Red
                   { Swap My_CLeft.Blue & My_CRight.Blue }
                    FLd My_CLeft.Blue
                    FLd My_CRight.Blue
                    FStP My_CLeft.Blue
                    FStP My_CRight.Blue
                   { Swap My_CLeft.Green & My_CRight.Green }
                    FLd My_CLeft.Green
                    FLd My_CRight.Green
                    FStP My_CLeft.Green
                    FStP My_CRight.Green
                   { Swap My_LeftT.I & My_RightT.I }
                    FLd My_LeftT.I
                    FLd My_RightT.I
                    FStP My_LeftT.I
                    FStP My_RightT.I
                   { Swap My_LeftT.J & My_RightT.J }
                    FLd My_LeftT.J
                    FLd My_RightT.J
                    FStP My_LeftT.J
                    FStP My_RightT.J
                   { Swap My_V_Left & My_V_Right }
                    FLd My_V_Left
                    FLd My_V_Right
                    FStP My_V_Left
                    FStP My_V_Right
                    @Skip:
                   { Where_X := My_X_Left }
                    Mov word ptr Where_X, Ax
                    Mov word ptr Where_X + 2, Dx
                  End;
                 {$Else}
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_CLeft.Red := Abs( Top_LeftC.Red );
                  My_CLeft.Blue := Abs( Top_LeftC.Blue );
                  My_CLeft.Green := Abs( Top_LeftC.Green );
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_CRight.Red := Abs( Top_RightC.Red );
                  My_CRight.Blue := Abs( Top_RightC.Blue );
                  My_CRight.Green := Abs( Top_RightC.Green );
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_CLeft.Red;
                        My_CLeft.Red := My_CRight.Red;
                        My_CRight.Red := TemporaryD;
                        TemporaryD := My_CLeft.Blue;
                        My_CLeft.Blue := My_CRight.Blue;
                        My_CRight.Blue := TemporaryD;
                        TemporaryD := My_CLeft.Green;
                        My_CLeft.Green := My_CRight.Green;
                        My_CRight.Green := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                 {$EndIf} {Intel16}
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef Intel16}
                        Asm
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov Ax, word ptr My_X_Right
                          Mov Dx, word ptr My_X_Right + 2
                          Sub Ax, word ptr My_X_Left
                          SbB Dx, word ptr My_X_Left + 2
                          Add Ax, 1
                          AdC Dx, 0
                          Mov word ptr Amount, Ax
                         { MOffset := Pred( My_Index + My_X_Left ) }
                          Mov Bx, word ptr My_Index
                          Mov word ptr Amount + 2, Dx
                          Mov Cx, word ptr My_Index + 2
                          Add Bx, word ptr My_X_Left
                          AdC Cx, word ptr My_X_Left + 2
                          Sub Bx, 1
                          SbB Cx, 0
                          Mov word ptr MOffset, Bx
                         { DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount }
                          FLd My_RightT.I
                          Mov word ptr MOffset + 2, Cx
                         { WhereT.I := My_LeftT.I }
                          FLd My_LeftT.I
                          FSt WhereT.I
                          FSub
                          FIDiv Amount
                          FStP DeltaT.I
                         { DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount }
                          FLd My_RightT.J
                         { WhereT.J := My_LeftT.J }
                          FLd My_LeftT.J
                          FSt WhereT.J
                          FSub
                          FIDiv Amount
                          FStP DeltaT.J
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          FLd My_V_Right
                         { Where_V := My_V_Left }
                          FLd My_V_Left
                          FSt Where_V
                          FSub
                          FIDiv Amount
                          FStP Delta_V
                         { Where_R := Trunc( My_CLeft.Red * Shift_Control ) }
                          FLd My_CLeft.Red
                          FIMul Shift_Control
                          FIStP Where_R
                         { Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Red
                          FSub My_CLeft.Red
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_R
                         { Where_B := Trunc( My_CLeft.Blue * Shift_Control ) }
                          FLd My_CLeft.Blue
                          FIMul Shift_Control
                          FIStP Where_B
                         { Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Blue
                          FSub My_CLeft.Blue
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_B
                         { Where_G := Trunc( My_CLeft.Green * Shift_Control ) }
                          FLd My_CLeft.Green
                          FIMul Shift_Control
                          FIStP Where_G
                         { Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Green
                          FSub My_CLeft.Green
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_G
                         {$IfDef Faster}
                         { If Where_X < 0 then }
                          Cmp word ptr Where_X + 2, 0
                          JGE @Over0
                         { WhereT.I := WhereT.I - ( DeltaT.I * Where_X ) }
                          FLd WhereT.I
                          FLd DeltaT.I
                          FIMul Where_X
                          FSub
                         { Dec( MOffset, Where_X ) }
                          Mov Ax, word ptr Where_X
                          FStP WhereT.I
                          Mov Dx, word ptr Where_X + 2
                          Sub word ptr MOffset, Ax
                         { WhereT.J := WhereT.J - ( DeltaT.J * Where_X ) }
                          FLd WhereT.J
                          SbB word ptr MOffset + 2, Dx
                          FLd DeltaT.J
                          FIMul Where_X
                          FSub
                         { Inc( Amount, Where_X ) }
                          Mov Ax, word ptr Where_X
                          FStP WhereT.J
                          Mov Dx, word ptr Where_X + 2
                          Add word ptr Amount, Ax
                          AdC word ptr Amount + 2, Dx
                         { Where_R := Where_R - ( Delta_R * Where_X ) }
                          FILd Where_R { This method is fastest }
                          FILd Delta_R
                          FIMul Where_X
                          FSub
                          FIStP Where_R
                         { Where_B := Where_B - ( Delta_B * Where_X ) }
                          FILd Where_B { This method is fastest }
                          FILd Delta_B
                          FIMul Where_X
                          FSub
                          FIStP Where_B
                         { Where_G := Where_G - ( Delta_G * Where_X ) }
                          FILd Where_G { This method is fastest }
                          FILd Delta_G
                          FIMul Where_X
                          FSub
                          FIStP Where_G
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          FLd Where_V
                          FLd Delta_V
                          FIMul Where_X
                          FSub
                         { Where_X := 0 }
                          Mov word ptr Where_X, 0
                          FStP Where_V
                          Mov word ptr Where_X + 2, 0
                          @Over0:
                         {$EndIf} {Faster}
                          FWait
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          Dec Bx
                          LEs Si, ZBuffer_Pointer
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over1
                          JG @Okay
                          Test Ax, Ax
                          JBE @Over1
                          @Okay:
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                          FLd1
                          FDiv Where_V
                          FISt Check_Z
                          FStP Where_A
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over1
                          Mov Cx, word ptr Check_Z
                          Cmp [ Es:Si ], Cx
                          JBE @Over1
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                          FMul Where_A
                          FIStP Calc_I
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          FIStP Calc_J
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                              ( Calc_J < Texture_Height ) and ( Calc_J >= 0 ) then }
                          FWait
                          Cmp word ptr Calc_I + 2, 0
                          JNE @Over1
                          Mov Bx, word ptr Calc_I
                          Test Bx, Bx
                          JB @Over1
                          Cmp Bx, word ptr Texture_Width
                          JAE @Over1
                          Cmp word ptr Calc_J + 2, 0
                          JNE @Over1
                          Mov Ax, word ptr Calc_J
                          Test Ax, Ax
                          JB @Over1
                          Cmp Ax, word ptr Texture_Height
                          JAE @Over1
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul word ptr Texture_Width
                          Push Es
                          Add Bx, Ax
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          LEs Di, Texture_Pointer
                          XOr Ah, Ah
                          Mov Dx, Cx
                          Mov Al, byte ptr [ Es:Di + Bx ]
                          Pop Es
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over1
                          Mov word ptr My_Color, Ax
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                          Push Es
                          Push Si
                         { My_Red := Red_Hold[ My_Color ] }
                         { My_Blue := Blue_Hold[ My_Color ] }
                         { My_Green := Green_Hold[ My_Color ] }
                         { Calc_R := Where_R shr Shift_Value } {16}
                         { Calc_B := Where_B shr Shift_Value } {16}
                         { Calc_G := Where_G shr Shift_Value } {16}
                         { My_Color := Internal_Map_Color( ( Calc_R * My_Red ) div 256, ( Calc_B * My_Blue ) div 256,
                                                           ( Calc_G * My_Green ) div 256 ) }
                          Mov Ax, word ptr Where_R + 2
                          LEA Si, Red_Hold
                          Mov Bx, word ptr My_Color
                          Mov Cl, 8
                          Mul byte ptr [ Ss: Si + Bx ]
                          ShR Ax, Cl
                          Push Ax
                          Mov Ax, word ptr Where_B + 2
                          LEA Si, Blue_Hold
                          Mov Bx, word ptr My_Color
                          Mov Cl, 8
                          Mul byte ptr [ Ss: Si + Bx ]
                          ShR Ax, Cl
                          Push Ax
                          Mov Ax, word ptr Where_G + 2
                          LEA Si, Green_Hold
                          Mov Bx, word ptr My_Color
                          Mov Cl, 8
                          Mul byte ptr [ Ss: Si + Bx ]
                          ShR Ax, Cl
                          Push Ax
                          Call Internal_Map_Color
                         { Area_Pointer^[ MOffset ] := My_Color }
                          LEs Di, Area_Pointer
                          Add Di, word ptr MOffset
                          StoSB
                          Pop Si
                          Pop Es
                          @Over1:
                         { Inc( Where_R, Delta_R ) }
                          Mov Ax, word ptr Delta_R
                          Mov Dx, word ptr Delta_R + 2;
                          Add word ptr Where_R, Ax
                          AdC word ptr Where_R + 2, Dx
                         { Inc( Where_B, Delta_B ) }
                          Mov Ax, word ptr Delta_B
                          Mov Dx, word ptr Delta_B + 2;
                          Add word ptr Where_B, Ax
                          AdC word ptr Where_B + 2, Dx
                         { Inc( Where_G, Delta_G ) }
                          Mov Ax, word ptr Delta_G
                          Mov Dx, word ptr Delta_G + 2;
                          Add word ptr Where_G, Ax
                          AdC word ptr Where_G + 2, Dx
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          FAdd DeltaT.I
                          AdC word ptr Where_X + 2, 0
                          FStP WhereT.I
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          AdC word ptr MOffset + 2, 0
                          FAdd DeltaT.J
                          Add Si, 2
                          FStP WhereT.J
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          FAdd Delta_V
                          SbB word ptr Amount + 2, 0
                          FStP Where_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @Okay2
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @Okay2:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          JL @Inner_Loop
                          Cmp Ax, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                        End;
                       {$Else}
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_R := Trunc( My_CLeft.Red * Shift_Control );
                        Where_B := Trunc( My_CLeft.Blue * Shift_Control );
                        Where_G := Trunc( My_CLeft.Green * Shift_Control );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control );
                        Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control );
                        Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_R := Where_R - ( Delta_R * Where_X );
                              Where_B := Where_B - ( Delta_B * Where_X );
                              Where_G := Where_G - ( Delta_G * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Asm
                                 (* Where_A := Hold1 / Where_V *)
                                  FLdD D1, Hold1
                                  FLdD D2, Where_V
                                  FDivD D0, D1, D2
                                  FStD D0, Where_A
                                 (* Check_Z := Trunc( Where_A ) *)
                                  FToSID S0, D0
                                  FStS S0, Check_Z
                                End [ 'D0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                        FLdD D2, Where_A
                                       (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                                        FLdD D1, WhereT.I
                                        FMulD D0, D1, D2
                                        FToSID S0, D0
                                        FStS S0, Calc_I
                                       (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                                        FLdD D1, WhereT.J
                                        FMulD D0, D1, D2
                                        FtoSID S0, D0
                                        FStS S0, Calc_J
                                      End [ 'D0', 'D1', 'D2' ];
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Asm
                                             (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                                              LdR R0, Calc_I
                                              LdR R1, Calc_J
                                              LdR R2, Texture_Width
                                              MlA R1, R1, R2, R0
                                             (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                                              LdR R0, Texture_Pointer
                                              LdRB R0, [ R0, R1 ]
                                              StR R0, My_Color
                                            End [ 'R0', 'R1', 'R2' ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element (Check_Z );
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Asm
                                                   (* Calc_R := ( ( Where_R shr Shift_Value ) * My_Red ) div 256 *)
                                                    LdR R1, Where_R
                                                    LdR R2, My_Red
                                                    LSR R1, R1, Shift_Value
                                                    Mul R1, R2, R1
                                                    LSR R2, R1, #8
                                                    Str R2, Calc_R
                                                   (* Calc_B := ( ( Where_B shr Shift_Value ) * My_Blue ) div 256 *)
                                                    LdR R1, Where_B
                                                    LdR R2, My_Blue
                                                    LSR R1, R1, Shift_Value
                                                    Mul R1, R2, R1
                                                    LSR R2, R1, #8
                                                    StR R2, Calc_B
                                                   (* Calc_G := ( ( Where_G shr Shift_Value ) * My_Green ) div 256 *)
                                                    LdR R1, Where_G
                                                    LdR R2, My_Green
                                                    LSR R1, R1, Shift_Value
                                                    Mul R1, R2, R1
                                                    LSR R2, R1, #8
                                                    StR R2, Calc_G
                                                  End [ 'R0', 'R1', 'R2' ];
                                                  Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_R, Calc_B, Calc_G );
                                                End;
                                          End;
                                    End;
                              End;
                          Asm
                           (* WhereT.I := WhereT.I + DeltaT.I *)
                            FLdD D1, DeltaT.I
                            FLdD D2, WhereT.I
                            FAddD D0, D1, D2
                            FStD D0, WhereT.I
                           (* WhereT.J := WhereT.J + DeltaT.J *)
                            FLdD D1, DeltaT.J
                            FLdD D2, WhereT.J
                            FAddD D0, D1, D2
                            FStD D0, WhereT.J
                           (* Where_V := Where_V + Delta_V *)
                            FLdD D1, Delta_V
                            FLdD D2, Where_V
                            FAddD D0, D1, D2
                            FStD D0, Where_V
                           (* Inc( Where_R, Delta_R ) *)
                            LdR R1, Delta_R
                            LdR R2, Where_R
                            Add R0, R1, R2
                            StR R0, Where_R
                           (* Inc( Where_B, Delta_B ) *)
                            LdR R1, Delta_B
                            LdR R2, Where_B
                            Add R0, R1, R2
                            StR R0, Where_B
                           (* Inc( Where_G, Delta_G ) *)
                            LdR R1, Delta_G
                            LdR R2, Where_G
                            Add R0, R1, R2
                            StR R0, Where_G
                           (* Inc( Where_X ) *)
                            LdR R1, Where_X
                            Add R0, R1, #1
                            StR R0, Where_X
                           (* Inc( MOffset ) *)
                            LdR R1, MOffset
                            Add R0, R1, #1
                            StR R0, MOffset
                           (* Dec( Amount ) *)
                            LdR R1, Amount
                            Sub R0, R1, #1
                            StR R0, Amount
                          End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := Hold1 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element (Check_Z );
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Calc_R := ( ( Where_R shr Shift_Value ) * My_Red ) div 256;
                                                  Calc_B := ( ( Where_B shr Shift_Value ) * My_Blue ) div 256;
                                                  Calc_G := ( ( Where_G shr Shift_Value ) * My_Green ) div 256;
                                                  Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_R, Calc_B, Calc_G );
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          Inc( Where_B, Delta_B );
                          Inc( Where_G, Delta_G );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Asm
                                 (* Where_A := Hold1 / Where_V *)
                                  LdR D1, Hold1
                                  LdR D2, Where_V
                                  FDiv D0, D1, D2
                                  StR D0, Where_A
                                 (* Check_Z := Trunc( Where_A ) *)
                                  FCvTZS W0, D0
                                  StR W0, Check_Z
                                End [ 'X0', 'D0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                       (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                                        LdR D0, Where_A
                                        LdP D1, D2, WhereT
                                       (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                                        FMul D1, D1, D0
                                        FMul D2, D2, D0
                                        FCvTZS W0, D1
                                        FCvTZS W1, D2
                                        StR W0, Calc_I
                                        StR W1, Calc_J
                                      End [  'X0', 'X1', 'D0', 'D1', 'D2' ];
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Asm
                                             (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                                              LdRSW X0, Calc_I
                                              LdRSW X1, Calc_J
                                              LdRSW X2, Texture_Width
                                              MAdd X1, X1, X2, X0
                                             (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                                              LdR X0, Texture_Pointer
                                              LdRB W0, [ X0, X1 ]
                                              StR W0, My_Color
                                            End [ 'X0', 'X1', 'X2' ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element (Check_Z );
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Asm
                                                   (* Calc_R := ( ( Where_R shr Shift_Value ) * My_Red ) div 256 *)
                                                    LdR W1, Where_R
                                                    LdR W2, My_Red
                                                    LSR W1, W1, Shift_Value
                                                    Mul W1, W2, W1
                                                    LSR W2, W1, #8
                                                    StR W2, Calc_R
                                                   (* Calc_B := ( ( Where_B shr Shift_Value ) * My_Blue ) div 256 *)
                                                    LdR W1, Where_B
                                                    LdR W2, My_Blue
                                                    LSR W1, W1, Shift_Value
                                                    Mul W1, W2, W1
                                                    LSR W2, W1, #8
                                                    StR W2, Calc_B
                                                   (* Calc_G := ( ( Where_G shr Shift_Value ) * My_Green ) div 256 *)
                                                    LdR W1, Where_G
                                                    LdR W2, My_Green
                                                    LSR W1, W1, Shift_Value
                                                    Mul W1, W2, W1
                                                    LSR W2, W1, #8
                                                    StR W2, Calc_G
                                                  End [ 'X0', 'X1', 'X2' ];
                                                  Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_R, Calc_B, Calc_G );
                                                End;
                                          End;
                                    End;
                              End;
                          Asm
                           (* WhereT := WhereT + DeltaT *)
                            LdP D0, D1, DeltaT
                            LdP D2, D3, WhereT
                            FAdd D0, D0, D2
                            FAdd D1, D1, D3
                            StP D0, D1, WhereT
                           (* Where_V := Where_V + Delta_V *)
                            LdR D1, Delta_V
                            LdR D2, Where_V
                            FAdd D0, D1, D2
                            StR D0, Where_V
                           (* Inc( Where_R, Delta_R ) *)
                            LdR W1, Delta_R
                            LdR W2, Where_R
                            Add W0, W1, W2
                            StR W0, Where_R
                           (* Inc( Where_B, Delta_B ) *)
                            LdR W1, Delta_B
                            LdR W2, Where_B
                            Add W0, W1, W2
                            StR W0, Where_B
                           (* Inc( Where_G, Delta_G ) *)
                            LdR W1, Delta_G
                            LdR W2, Where_G
                            Add W0, W1, W2
                            StR W0, Where_G
                           (* Inc( Where_X ) *)
                            LdR W0, Where_X
                           (* Inc( MOffset ) *)
                            LdR W1, MOffset
                           (* Dec( Amount ) *)
                            LdR W2, Amount
                            Add W0, W0, #1
                            Add W1, W1, #1
                            Sub W2, W2, #1
                            StR W0, Where_X
                            StR W1, MOffset
                            StR W2, Amount
                          End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element (Check_Z );
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Calc_R := Where_R shr Shift_Value;
                                                  Calc_B := Where_B shr Shift_Value;
                                                  Calc_G := Where_G shr Shift_Value;
                                                  My_Color := Internal_Map_Color( ( Calc_R * My_Red ) div 256,
                                                                                  ( Calc_B * My_Blue ) div 256,
                                                                                  ( Calc_G * My_Green ) div 256 );
                                                  Area_Pointer^[ MOffset ] := My_Color;
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          Inc( Where_B, Delta_B );
                          Inc( Where_G, Delta_G );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                      End;
                End;
           {$IfDef Intel16}
            Asm
             { Inc( My_Index, Image_Width ) }
              Mov Ax, word ptr Image_Width
              Mov Dx, word ptr Image_Width + 2
              Add word ptr My_Index, Ax
              AdC word ptr My_Index + 2, Dx
             { Top_LeftS.X := Top_LeftS.X + D_Left.X }
              FLd Top_LeftS.X
              FAdd D_Left.X
              FStP Top_LeftS.X
             { Top_LeftT.I := Top_LeftT.I + DLeftT.I }
              FLd Top_LeftT.I
              FAdd DLeftT.I
              FStP Top_LeftT.I
             { Top_LeftT.J := Top_LeftT.J + DLeftT.J }
              FLd Top_LeftT.J
              FAdd DLeftT.J
              FStP Top_LeftT.J
             { Top_LeftS.V := Top_LeftS.V + D_Left.V }
              FLd Top_LeftS.V
              FAdd D_Left.V
              FStP Top_LeftS.V
             { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
              FLd Top_LeftC.Red
              FAdd DC_Left.Red
              FStP Top_LeftC.Red
             { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
              FLd Top_LeftC.Blue
              FAdd DC_Left.Blue
              FStP Top_LeftC.Blue
             { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
              FLd Top_LeftC.Green
              FAdd DC_Left.Green
              FStP Top_LeftC.Green
             { Top_RightS.X := Top_RightS.X + D_Right.X }
              FLd Top_RightS.X
              FAdd D_Right.X
              FStP Top_RightS.X
             { Top_RightT.I := Top_RightT.I + DRightT.I }
              FLd Top_RightT.I
              FAdd DRightT.I
              FStP Top_RightT.I
             { Top_RightT.J := Top_RightT.J + DRightT.J }
              FLd Top_RightT.J
              FAdd DRightT.J
              FStP Top_RightT.J
             { Top_RightS.V := Top_RightS.V + D_Right.V }
              FLd Top_RightS.V
              FAdd D_Right.V
              FStP Top_RightS.V
             { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
              FLd Top_RightC.Red
              FAdd DC_Right.Red
              FStP Top_RightC.Red
             { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
              FLd Top_RightC.Blue
              FAdd DC_Right.Blue
              FStP Top_RightC.Blue
             { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
              FLd Top_RightC.Green
              FAdd DC_Right.Green
              FStP Top_RightC.Green
             { Inc( Top_Left_Y ) }
              Add word ptr Top_Left_Y, 1
              AdC word ptr Top_Left_Y + 2, 0
             { Inc( Top_Right_Y ) }
              Add word ptr Top_Right_Y, 1
              AdC word ptr Top_Right_Y + 2, 0
              FWait
            End;
           {$Else}
            Inc( My_Index, Image_Width );
           {$IfDef Arm64}
           {$IfDef uVector2}
{Untested beta code - due to assembler range problems}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdR Q0, Top_LeftS
              LdR Q1, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdR Q2, Top_RightS
              LdR Q3, D_Right
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdR Q4, Top_LeftT
              LdR Q5, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdR Q6, Top_RightT
              LdR Q7, DRightT
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.2D, V4.2D, V5.2D
              FAdd V6.2D, V6.2D, V7.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
              .Long 0x4E67D4C6  (* FAdd V6.2D,V6.2D,V7.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_LeftS
              StR Q2, Top_RightS
              StR Q4, Top_LeftT
              StR Q6, Top_RightT
             (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
              LdR Q0, Top_LeftC
              LdR Q1, DC_Left
             (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
              LdR Q2, Top_RightC
              LdR Q3, DC_Right
             {$IfDef Neon}
              FAdd V0.4S, V0.4S, V1.4S
              FAdd V2.4S, V2.4S, V3.4S
             {$Else}
              .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
              .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
             {$EndIf}
              StR Q0, Top_LeftC
              StR Q2, Top_RightC
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdP D0, D1, Top_LeftS
              LdP D2, D3, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdP D4, D5, Top_RightS
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftS
              StP D4, D5, Top_RightS
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdP D0, D1, Top_LeftT
              LdP D2, D3, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdP D4, D5, Top_RightT
              LdP D6, D7, DRightT
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftT
              StP D4, D5, Top_RightT
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
           {$EndIf} {Vector2}
           {$Else}
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
           {$EndIf} {Arm64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
           {$EndIf} {Intel16}
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIF}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {AMD64}
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Palette_Release;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Release error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Palette_Release error', My_Result );
             {$EndIf}
            End;
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Internal draw colored texture panel depth.

    This procedure draws a perspective corrected textured
    colored panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Internal_Draw_Colored_Texture_Panel_Depth( Texture: Image_Type; Var X_Array, Y_Array,
                                                                            Z_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                            Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                                            Points: Word );
      Const
        Title = 'Texture_Panel_Type.Internal_Draw_Colored_Texture_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Top_LeftS,
        Top_RightS: Side_Record_Type;
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
        Where_A,
        Delta_V,
        Where_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Top_Left_Z,
        Top_Right_Z,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        Area_Pointer,
        Texture_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DeltaT,
        WhereT,
        DLeftT,
        DRightT,
        My_LeftT,
        My_RightT,
        Top_LeftT,
        Top_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        DC_Left,
        DC_Right,
        My_CLeft,
        My_CRight,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: Single;
       {$IfDef Vector}
        WhereC,
        DeltaC: Single_Color_Array;
       {$EndIf} {Vector}
       {$EndIf} {AMD64}
        Calc_I,
        Calc_J,
        Calc_R,
        Calc_B,
        Calc_G,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Where_R,
        Where_B,
        Where_G,
        Delta_R,
        Delta_B,
        Delta_G,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Shade,
        My_Color,
        My_X_Left,
        TemporaryL,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Texture_Width,
        Texture_Height,
        Texture_Offset,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_Z,
        Bottom_Left_R,
        Bottom_Left_B,
        Bottom_Left_G,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_Z,
        Bottom_Right_R,
        Bottom_Right_B,
        Bottom_Right_G,
        Shade_Level_Type_Size: LongInt;
        My_Red,
        My_Blue,
        My_Green,
        My_Result,
        Left_Edges,
        Right_Edges: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max: Word_Type;
        Left_Points,
        Right_Points: Points_Array;
        Where_Left,
        Where_Right: Word;
        Red_Hold,
        Blue_Hold,
        Green_Hold: Byte_Array;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Set up predefined texture limits }
          Texture_Width := Texture.X_Area;
          Texture_Height := Texture.Y_Area;
         { Clamp the texture points to the limits }
          For MIndex := 0 to Pred( Points ) do
            Begin
              If I_Array[ MIndex ] >= Texture_Width
                then
                  I_Array[ MIndex ] := Pred( Texture_Width )
                else
                  If I_Array[ MIndex ] < 0
                    then
                      I_Array[ MIndex ] := 0;
              If J_Array[ MIndex ] >= Texture_Height
                then
                  J_Array[ MIndex ] := Pred( Texture_Height )
                else
                  If J_Array[ MIndex ] < 0
                    then
                      J_Array[ MIndex ] := 0;
            End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_LeftS.X := X_Array[ 0 ];
          Top_RightS.X := Top_LeftS.X;
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left_Z := Z_Array[ 0 ];
          Top_Right_Z := Top_Left_Z;
          Top_LeftT.I := I_Array[ 0 ];
          Top_LeftT.J := J_Array[ 0 ];
          Top_LeftC.Red := R_Array[ 0 ];
          Top_LeftC.Blue := B_Array[ 0 ];
          Top_LeftC.Green := G_Array[ 0 ];
          Top_RightT := Top_LeftT;
          Top_RightC := Top_LeftC;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_RightS.X
                then
                  Begin
                    Top_RightC.Red := R_Array[ TIndex ];
                    Top_RightC.Blue := B_Array[ TIndex ];
                    Top_RightC.Green := G_Array[ TIndex ];
                    Top_RightS.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right_Z := Z_Array[ TIndex ];
                    Top_RightT.I := I_Array[ TIndex ];
                    Top_RightT.J := J_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_LeftS.X
                    then
                      Begin
                        Top_LeftC.Red := R_Array[ TIndex ];
                        Top_LeftC.Blue := B_Array[ TIndex ];
                        Top_LeftC.Green := G_Array[ TIndex ];
                        Top_LeftS.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left_Z := Z_Array[ TIndex ];
                        Top_LeftT.I := I_Array[ TIndex ];
                        Top_LeftT.J := J_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_R := R_Array[ BIndex ];
          Bottom_Right_R := Bottom_Left_R;
          Bottom_Left_B := B_Array[ BIndex ];
          Bottom_Right_B := Bottom_Left_B;
          Bottom_Left_G := G_Array[ BIndex ];
          Bottom_Right_G := Bottom_Left_G;
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_Z := Z_Array[ BIndex ];
          Bottom_Right_Z := Bottom_Left_Z;
          Bottom_LeftT.I := I_Array[ BIndex ];
          Bottom_LeftT.J := J_Array[ BIndex ];
          Bottom_RightT := Bottom_LeftT;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_LeftS.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_RightS.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_R := R_Array[ MIndex ];
                Bottom_Left_B := B_Array[ MIndex ];
                Bottom_Left_G := G_Array[ MIndex ];
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_Z := Z_Array[ MIndex ];
                Bottom_LeftT.I := I_Array[ MIndex ];
                Bottom_LeftT.J := J_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_R := R_Array[ MIndex ];
                Bottom_Right_B := B_Array[ MIndex ];
                Bottom_Right_G := G_Array[ MIndex ];
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_Z := Z_Array[ MIndex ];
                Bottom_RightT.I := I_Array[ MIndex ];
                Bottom_RightT.J := J_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 ) or ( Top_Left_Z = 0 ) or ( Top_Right_Z = 0 ) or
             ( Bottom_Left_Z = 0 ) or ( Bottom_Right_Z = 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Top_LeftS.V := 1.0 / Top_Left_Z;
          Top_RightS.V := 1.0 / Top_Right_Z;
          Bottom_Left_V := 1.0 / Bottom_Left_Z;
          Bottom_Right_V := 1.0 / Bottom_Right_Z;
          Top_LeftT.I := Top_LeftT.I * Top_LeftS.V;
          Top_LeftT.J := Top_LeftT.J * Top_LeftS.V;
          Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left_V;
          Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left_V;
          Top_RightT.I := Top_RightT.I * Top_RightS.V;
          Top_RightT.J := Top_RightT.J * Top_RightS.V;
          Bottom_RightT.I := Bottom_RightT.I * Bottom_Right_V;
          Bottom_RightT.J := Bottom_RightT.J * Bottom_Right_V;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
          DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
          DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
          DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
          DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
          DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
          DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
          DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
          DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
          DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
          DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Unbind the color values }
        For MIndex := 0 to 255 do
          Seperate_Color( MIndex, Red_Hold[ MIndex ], Blue_Hold[ MIndex ], Green_Hold[ MIndex ] );
        Shade_Level_Type_Size := Shade_Level_Size;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                My_Index := -Million
              else
                My_Index := Pred( Top_Left_Y ) * Image_Width;
        Area_Pointer := Image_Area;
        ZBuffer_Pointer := ZBuffer;
        Texture_Pointer := Texture.Image_Area;
        My_Result := Palette_Reserve;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_CLeft.Red := Abs( Top_LeftC.Red );
                  My_CLeft.Blue := Abs( Top_LeftC.Blue );
                  My_CLeft.Green := Abs( Top_LeftC.Green );
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_CRight.Red := Abs( Top_RightC.Red );
                  My_CRight.Blue := Abs( Top_RightC.Blue );
                  My_CRight.Green := Abs( Top_RightC.Green );
                  My_LeftT := Top_LeftT;
                  My_RightT := Top_RightT;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_CLeft.Red;
                        My_CLeft.Red := My_CRight.Red;
                        My_CRight.Red := TemporaryD;
                        TemporaryD := My_CLeft.Blue;
                        My_CLeft.Blue := My_CRight.Blue;
                        My_CRight.Blue := TemporaryD;
                        TemporaryD := My_CLeft.Green;
                        My_CLeft.Green := My_CRight.Green;
                        My_CRight.Green := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_R := Trunc( My_CLeft.Red * Shift_Control );
                        Where_B := Trunc( My_CLeft.Blue * Shift_Control );
                        Where_G := Trunc( My_CLeft.Green * Shift_Control );
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control );
                        Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control );
                        Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_R := Where_R - ( Delta_R * Where_X );
                              Where_B := Where_B - ( Delta_B * Where_X );
                              Where_G := Where_G - ( Delta_G * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Calc_R := Where_R shr Shift_Value;
                                                  Calc_B := Where_B shr Shift_Value;
                                                  Calc_G := Where_G shr Shift_Value;
                                                  My_Color := Internal_Map_Color( ( Calc_R * My_Red ) div 256,
                                                                                  ( Calc_B * My_Blue ) div 256,
                                                                                  ( Calc_G * My_Green ) div 256 );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          Inc( Where_B, Delta_B );
                          Inc( Where_G, Delta_G );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) / Dy_Left;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) / Dy_Right;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Intel32}
          Asm
            FInit
          End;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef SpeedPascal}
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_X_Right := Trunc( Top_RightS.X );
                  My_LeftT := Top_LeftT;
                  My_RightT := Top_RightT;
                  My_CLeft.Red := Abs( Top_LeftC.Red );
                  My_CLeft.Blue := Abs( Top_LeftC.Blue );
                  My_CLeft.Green := Abs( Top_LeftC.Green );
                  My_CRight.Red := Abs( Top_RightC.Red );
                  My_CRight.Blue := Abs( Top_RightC.Blue );
                  My_CRight.Green := Abs( Top_RightC.Green );
                  My_V_Left := Top_LeftS.V;
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_CLeft.Red;
                        My_CLeft.Red := My_CRight.Red;
                        My_CRight.Red := TemporaryD;
                        TemporaryD := My_CLeft.Blue;
                        My_CLeft.Blue := My_CRight.Blue;
                        My_CRight.Blue := TemporaryD;
                        TemporaryD := My_CLeft.Green;
                        My_CLeft.Green := My_CRight.Green;
                        My_CRight.Green := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                 {$Else}
                  Asm
                    Push EAx
                    Push EBx
                   { My_X_Left := Trunc( Top_LeftS.X ) }
                    FLd Top_LeftS.X
                    FIStP My_X_Left
                   { My_X_Right := Trunc( Top_RightS.X ) }
                    FLd Top_RightS.X
                    FIStP My_X_Right
                   { My_LeftT.I := Top_LeftT.I }
                    FLd Top_LeftT.I
                    FStP My_LeftT.I
                   { My_RightT.I := Top_RightT.I }
                    FLd Top_RightT.I
                    FStP My_RightT.I
                   { My_LeftT.J := Top_LeftT.J }
                    FLd Top_LeftT.J
                    FStP My_LeftT.J
                   { My_RightT.J := Top_RightT.J }
                    FLd Top_RightT.J
                    FStP My_RightT.J
                   { My_V_Left := Top_LeftS.V }
                    FLd Top_LeftS.V
                    FStP My_V_Left
                   { My_V_Right := Top_RightS.V }
                    FLd Top_RightS.V
                    FStP My_V_Right
                   { My_CLeft.Red := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_CLeft.Red
                   { My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_CLeft.Blue
                   { My_CLeft.Green := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_CLeft.Green
                   { My_CRight.Red := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_CRight.Red
                   { My_CRight.Blue := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_CRight.Blue
                   { My_CRight.Green := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                   { If Top_RightS.X < Top_LeftS.X then }
                    Mov EAx, My_X_Right
                    FAbs
                    Cmp EAx, My_X_Left
                    FStP My_CRight.Green
                    JGE @Over1
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov EBx, My_X_Left
                    Mov My_X_Left, EAx
                    Mov My_X_Right, EBx
                   { Swap My_RightT.I & My_LeftT.I }
                    FLd My_LeftT.I
                    FLd My_RightT.I
                    FStP My_LeftT.I
                    FStP My_RightT.I
                   { Swap My_LeftT.J & My_RightT.J }
                    FLd My_LeftT.J
                    FLd My_RightT.J
                    FStP My_LeftT.J
                    FStP My_RightT.J
                   { Swap My_V_Left & My_V_Right }
                    FLd My_V_Left
                    FLd My_V_Right
                    FStP My_V_Left
                    FStP My_V_Right
                   { Swap My_CLeft.Red & My_CRight.Red }
                    FLd My_CLeft.Red
                    FLd My_CRight.Red
                    FStP My_CLeft.Red
                    FStP My_CRight.Red
                   { Swap My_CLeft.Blue & My_CRight.Blue }
                    FLd My_CLeft.Blue
                    FLd My_CRight.Blue
                    FStP My_CLeft.Blue
                    FStP My_CRight.Blue
                   { Swap My_CLeft.Green & My_CRight.Green }
                    FLd My_CLeft.Green
                    FLd My_CRight.Green
                    FStP My_CLeft.Green
                    FStP My_CRight.Green
                    @Over1:
                   { Where_X := My_X_Left }
                    Mov EBx, My_X_Left
                    Mov Where_X, EBx
                    Pop EAx
                    Pop EBx
                  End;
                 {$EndIf} {SP}
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef SpeedPascal}
                        Amount := Succ( My_X_Right - My_X_Left );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Where_V := My_V_Left;
                        Where_R := Trunc( My_CLeft.Red * Shift_Control );
                        Where_B := Trunc( My_CLeft.Blue * Shift_Control );
                        Where_G := Trunc( My_CLeft.Green * Shift_Control );
                        Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control );
                        Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control );
                        Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Where_R := Where_R - ( Delta_R * Where_X );
                              Where_B := Where_B - ( Delta_B * Where_X );
                              Where_G := Where_G - ( Delta_G * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$Else}
                        Asm
                          Push EAx
                          Push EBx
                          Push EDx
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov EAx, My_X_Right
                         { DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount }
                          FLd My_RightT.I
                          Sub EAx, My_X_Left
                         { WhereT.I := My_LeftT.I }
                          FLd My_LeftT.I
                          Inc EAx
                          FSt WhereT.I
                          Mov Amount, EAx
                          FSub
                          FIDiv Amount
                         { MOffset := My_Index + My_X_Left }
                          Mov EBx, My_Index
                          FStP DeltaT.I
                         { DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount }
                          FLd My_RightT.J
                         { WhereT.J := My_LeftT.J }
                          FLd My_LeftT.J
                          FSt WhereT.J
                          FSub
                          FIDiv Amount
                          Add EBx, My_X_Left
                          FStP DeltaT.J
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          FLd My_V_Right
                         { Where_V := My_V_Left }
                          FLd My_V_Left
                          FSt Where_V
                          FSub
                          FIDiv Amount
                          Mov MOffset, EBx
                          FStP Delta_V
                         { Where_R := Trunc( My_CLeft.Red * Shift_Control ) }
                          FLd My_CLeft.Red
                          FIMul Shift_Control
                          FIStP Where_R
                         { Where_B := Trunc( My_CLeft.Blue * Shift_Control ) }
                          FLd My_CLeft.Blue
                          FIMul Shift_Control
                          FIStP Where_B
                         { Where_G := Trunc( My_CLeft.Green * Shift_Control ) }
                          FLd My_CLeft.Green
                          FIMul Shift_Control
                          FIStP Where_G
                         { Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Red
                          FSub My_CLeft.Red
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_R
                         { Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Blue
                          FSub My_CLeft.Blue
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_B
                         { Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Green
                          FSub My_CLeft.Green
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_G
                         {$IfDef Faster}
                         { If Where_X < 0 then }
                          Cmp Where_X, 0
                          JGE @Over2
                         { Begin }
                         { Dec( MOffset, Where_X ) }
                          Mov EBx, Where_X
                         { WhereT.I := WhereT.I - ( DeltaT.I * Where_X ) }
                          FLd WhereT.I
                          FLd DeltaT.I
                          FIMul Where_X
                          Sub MOffset, EBx
                          FSub
                         { Inc( Amount, Where_X ) }
                          Add Amount, EBx
                          FStP WhereT.I
                         { WhereT.J := WhereT.J - ( DeltaT.J * Where_X ) }
                          FLd WhereT.J
                          FLd DeltaT.J
                          FIMul Where_X
                         { Where_R := Where_R - ( Delta_R * Where_X ) }
                          Mov EAx, Delta_R
                          FSub
                          IMul EBx
                          FStP WhereT.J
                          Sub Where_R, EAx
                         { Where_B := Where_B - ( Delta_B * Where_X ) }
                          Mov EAx, Delta_B
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          FLd Where_V
                          IMul EBx
                          FLd Delta_V
                          Sub Where_B, EAx
                          FIMul Where_X
                         { Where_G := Where_G - ( Delta_G * Where_X ) }
                          Mov EAx, Delta_G
                          FSub
                          IMul EBx
                          FStP Where_V
                          Sub Where_G, EAx
                         { Where_X := 0 }
                          Mov Where_X, 0
                         { End }
                          @Over2:
                         {$EndIf} {Faster}
                          Pop EDx
                          Pop EBx
                          Pop EAx
                        End;
                       {$EndIf} {SP}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                               {$IfDef SpeedPascal}
                                Asm
                                  Push ESi
                                 { Where_A := 1.0 / Where_V }
                                  FLd1
                                  FLd Where_V
                                  FDiv
                                 { Check_Z := Trunc( Where_A ) }
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov EDx, MOffset
                                  FISt Check_Z
                                  Mov ESi, ZBuffer_Pointer
                                  FStP Where_A
                                  Dec EDx
                                  FWait
                                  Mov EAx, Check_Z
                                  And EAx, $7FFF
                                  Mov Okay, 1
                                  Cmp [ ESi + EDx * 2 ], Ax
                                  JA !Skip
                                  Mov Okay, 0
                                  !Skip:
                                  Pop ESi
                                End;
                               {$Else}
                                Asm
                                  Push EAx
                                  Push EDx
                                  Push ESi
                                 { Where_A := 1.0 / Where_V }
                                  FLd1
                                  FDiv Where_V
                                 { Check_Z := Trunc( Where_A ) }
                                  FISt Check_Z
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov ESi, ZBuffer_Pointer
                                  FStP Where_A
                                  Mov EDx, MOffset
                                  FWAit
                                  Mov EAx, Check_Z
                                  Cmp [ ESi + EDx * 2 - 2 ], Ax
                                  SetNBE Okay
                                  Pop ESi
                                  Pop EDx
                                  Pop EAx
                                End;
                               {$EndIf} {SP}
                                If Okay
                                  then
                                    Begin
                                     {$IfDef SpeedPascal}
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                     {$Else}
                                      Asm
                                       { Calc_I := Trunc( WhereT.I * Where_A ) }
                                        FLd WhereT.I
                                        FMul Where_A
                                        FIStP Calc_I
                                       { Calc_J := Trunc( WhereT.J * Where_A ) }
                                        FLd WhereT.J
                                        FMul Where_A
                                        FIStP Calc_J
                                        FWait
                                      End;
                                     {$EndIf} {SP}
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                           {$IfDef SpeedPascal}
                                            Asm
                                              Push EDi
                                             { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                                              Mov EAx, Calc_J
                                              Mul dword ptr Texture_Width
                                             { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                                              Mov EDi, Texture_Pointer
                                              Add EAx, Calc_I
                                              Mov Texture_Offset, EAx
                                              MovZX EAx, byte ptr [ EDi + EAx ]
                                              Mov My_Color, EAx
                                              Pop EDi
                                            End;
                                           {$Else}
                                            Asm
                                              Push EAx
                                              Push EDx
                                              Push EDi
                                             { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                                              Mov EAx, Calc_J
                                              Mul Texture_Width
                                              Mov EDi, Texture_Pointer
                                              Add EAx, Calc_I
                                             { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                                              Mov Texture_Offset, EAx
                                              MovZX EAx, byte ptr [ EDi + EAx ]
                                              Mov My_Color, EAx
                                              Pop EDi
                                              Pop EDx
                                              Pop EAx
                                            End;
                                           {$EndIf} {SP}
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                 {$IfDef SpeedPascal}
                                                  Asm
                                                   { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                                    Mov EAx, Check_Z
                                                    Mov EBx, MOffset
                                                    Mov EDi, ZBuffer_Pointer
                                                    Dec EBx
                                                    And EAx, $7FFF
                                                    Mov [ EDi + EBx * 2 ], Ax
                                                   { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                                    ShR EAx, Shift_Amount
                                                    And EAx, Max_Depth
                                                    Mov My_Shade, EAx
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    Mov EBx, My_Color
                                                   { Calc_R := Where_R shr Shift_Value } {16}
                                                    Mov EAx, Where_R
                                                    LEA ESi, Red_Hold
                                                    ShR EAx, Shift_Value
                                                    MovZX Dx, byte ptr [ ESi + EBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Red, ECx
                                                   { My_Blue := Blue_Hold[ My_Color ] }
                                                   { Mov EBx, My_Color }
                                                   { Calc_B := Where_B shr Shift_Value } {16}
                                                    Mov EAx, Where_B
                                                    LEA ESi, Blue_Hold
                                                    ShR EAx, Shift_Value
                                                    MovZX Dx, byte ptr [ ESi + EBx ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Blue, ECx
                                                   { My_Green := Green_Hold[ My_Color ] }
                                                   { Mov EBx, My_Color }
                                                   { Calc_G := Where_G shr Shift_Value } {16}
                                                    Mov EAx, Where_G
                                                    LEA ESi, Green_Hold
                                                    ShR EAx, Shift_Value
                                                    MovZX Dx, byte ptr [ ESi + EBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                  End;
                                                 {$Else}
                                                  Asm
                                                    PushAD
                                                   { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                                    Mov EAx, Check_Z
                                                    Mov EDi, ZBuffer_Pointer
                                                    And EAx, $7FFF
                                                    Mov EBx, MOffset
                                                    Mov [ EDi + EBx * 2 - 2 ], Ax
                                                   { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                                    ShR EAx, Shift_Amount
                                                    And EAx, Max_Depth
                                                    Mov My_Shade, EAx
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    Mov EBx, My_Color
                                                   { Calc_R := Where_R shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_R + 2
                                                    MovZX Dx, byte ptr Red_Hold[ EBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Red, ECx
                                                   { My_Blue := Blue_Hold[ My_Color ] }
                                                   { Mov EBx, My_Color }
                                                   { Calc_B := Where_B shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_B + 2
                                                    MovZX Dx, byte ptr Blue_Hold[ EBx ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Blue, ECx
                                                   { My_Green := Green_Hold[ My_Color ] }
                                                   { Mov EBx, My_Color }
                                                   { Calc_G := Where_G shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_G + 2
                                                    MovZX Dx, byte ptr Green_Hold[ EBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                    PopAD
                                                  End;
                                                 {$EndIf} {SP}
                                                  My_Color := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                         {$IfDef SpeedPascal}
                          Inc( Where_X );
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          WhereT.J := WhereT.J + DeltaT.J;
                          Inc( Where_B, Delta_B );
                          WhereT.I := WhereT.I + DeltaT.I;
                          Inc( Where_G, Delta_G );
                          Inc( MOffset );
                          Dec( Amount );
                         {$Else}
                          Asm
                            Push EAx
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( Where_R, Delta_R }
                            Mov EAx, Delta_R
                           { Where_V := Where_V + Delta_V }
                            FLd Where_V
                            Add Where_R, EAx
                            FAdd Delta_V
                           { Inc( Where_B, Delta_B }
                            Mov EAx, Delta_B
                            FStP Where_V
                            Add Where_B, EAx
                           { WhereT.J := WhereT.J + DeltaT.J }
                            FLd WhereT.J
                           { Inc( Where_G, Delta_G }
                            Mov EAx, Delta_G
                            FAdd DeltaT.J
                            Add Where_G, EAx
                            FStP WhereT.J
                           { WhereT.I := WhereT.I + DeltaT.I }
                            FLd WhereT.I
                           { Inc( MOffset ) }
                            Inc MOffset
                            FAdd DeltaT.I
                           { Dec( Amount ) }
                            Dec Amount
                            FStP WhereT.I
                            Pop EAx
                          End;
                         {$EndIf} {SP}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Asm
            FInit
          End;
          Hold1 := 1.0;
          Local_Shift_Control := Shift_Control;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
{revised}
                  Asm
                   { My_X_Right := Trunc( Top_RightS.X ) }
                   { My_X_Left := Trunc( Top_LeftS.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_RightS.X
                    LEA R9, Top_LeftS.X
                    CvtTSD2SI EAx, [ R8 ]
                    CvtTSD2SI EBx, [ R9 ]
                   {$Else}
                    CvtTSD2SI EAx, Top_RightS.X
                    CvtTSD2SI EBx, Top_LeftS.X
                   {$EndIf}
                    Mov My_X_Right, EAx
                    Mov My_X_Left, EBx
                   { My_LeftT.? := Top_LeftT.? }
                    MovUPD Xmm0, Top_LeftT
                   { My_RightT.? := Top_RightT.? }
                    MovUPD Xmm1, Top_RightT
                   { My_V_Left := Top_LeftS.V }
                    MovSD Xmm2, Top_LeftS.V
                   { My_V_Right := Top_RightS.V }
                    MovSD Xmm3, Top_RightS.V
                    MovUPD My_LeftT, Xmm0
                    MovUPD My_RightT, Xmm1
                    MovSD My_V_Left, Xmm2
                    MovSD My_V_Right, Xmm3
                   { My_CLeft.Red := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_CLeft.Red
                   { My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_CLeft.Blue
                   { My_CLeft.Green := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_CLeft.Green
                   { My_CRight.Red := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_CRight.Red
                   { My_CRight.Blue := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_CRight.Blue
                   { My_CRight.Green := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_CRight.Green
                   { If My_X_Right < My_X_Left then }
                    Cmp EAx, EBx
                    JGE @Over1
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Left, EAx
                   { Swap My_LeftT.? & My_RightT.? }
                    MovUPD Xmm0, My_LeftT
                    Mov My_X_Right, EBx
                    MovUPD Xmm1, My_RightT
                    MovUPD My_RightT, Xmm0
                   { Swap My_V_Left & My_V_Right }
                    MovSD Xmm0, My_V_Left
                    MovUPD My_LeftT, Xmm1
                    MovSD Xmm1, My_V_Right
                    MovSD My_V_Right, Xmm0
                    FWait
                   { Swap My_CLeft.? & My_CRight.? }
                    MovUPS Xmm0, My_CLeft
                    MovSD My_V_Left, Xmm1
                    MovUPS Xmm2, My_CRight
                    MovUPS My_CRight, Xmm0
                    MovUPS My_CLeft, Xmm2
                    @Over1:
                   { Where_X := My_X_Left }
                    Mov EBx, My_X_Left
                    Mov Where_X, EBx
                  End [ 'RAx', 'RBx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef Vector}
                        Asm
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov EAx, My_X_Right
                         { MOffset := My_Index + My_X_Left }
                          Mov EBx, My_Index
                          Sub EAx, My_X_Left
                          Add EBx, My_X_Left
                          Inc EAx
                          Mov MOffset, EBx
                          CvtSI2SD Xmm4, EAx
                         { DeltaT.? := ( My_RightT.? - My_LeftT.? ) / Amount }
                          MovUPD Xmm1, My_LeftT
                          MovUPD Xmm0, My_RightT
                          MovDDup Xmm4, Xmm4
                         { WhereT.? := My_LeftT.? }
                          MovUPD WhereT, Xmm1
                          SubPD Xmm0, Xmm1
                          Mov Amount, EAx
                          DivPD Xmm0, Xmm4
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          MovSD Xmm2, My_V_Right
                          MovSD Xmm3, My_V_Left
                          MovUPD DeltaT, Xmm0
                         { Where_V := My_V_Left }
                          SubSD Xmm2, Xmm3
                          MovSD Where_V, Xmm3
                          DivSD Xmm2, Xmm4
                         { WhereC.? := My_CLeft.? }
                          MovUPS Xmm0, My_CLeft
                          MovSD Delta_V, Xmm2
                          MovUPS WhereC, Xmm0
                          CvtSI2SS Xmm4, EAx
                         { DeltaC.? := ( My_CRight.? - My_CLeft.? ) / Amount }
                          MovUPS Xmm2, My_CRight
                          MovUPS Xmm3, My_CLeft
                          ShufPS Xmm4, Xmm4, 0
                          SubPS Xmm2, Xmm3
                          XOrPS Xmm0, Xmm0
                          DivPS Xmm2, Xmm4
                         { WhereC.Alpha := 0 }
                          Mov WhereC.Alpha, 0
                         { DeltaC.Alpha := 0 }
                          BlendPS Xmm2, Xmm0, 8
                          MovUPS DeltaC, Xmm2
                         {$IfDef Faster}
                         { If Where_X < 0 then Begin }
                          Cmp Where_X, 0
                          JGE @Over2
                         { Dec( MOffset, Where_X ) }
                          Mov EBx, Where_X
                          Sub MOffset, EBx
                         { Inc( Amount, Where_X ) }
                          Add Amount, EBx
                          CvtSI2SS Xmm2, EBx
                          CvtSI2SD Xmm4, EBx
                          ShufPS Xmm2, Xmm2, 0
                          MovDDup Xmm4, Xmm4
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          MovSD Xmm1, Delta_V
                          MovSD Xmm0, Where_V
                          MulSD Xmm1, Xmm4
                         { WhereT.? := WhereT.? - ( DeltaT.? * Where_X ) }
                          MovUPD Xmm5, WhereT
                          MovUPD Xmm6, DeltaT
                          SubSD Xmm0, Xmm1
                          MulPD Xmm6, Xmm4
                          MovSD Where_V, Xmm0
                          SubPD Xmm5, Xmm6
                         { WhereC.? := WhereC.? - ( DeltaC.? * Where_X ) }
                          MovUPS Xmm0, WhereC
                          MovUPS Xmm1, DeltaC
                          MovUPD WhereT, Xmm5
                          MulPS Xmm1, Xmm2
                          SubPS Xmm0, Xmm1
                         { Where_X := 0 }
                          Mov Where_X, 0
                          MovUPS WhereC, Xmm0
                         { End }
                          @Over2:
                         {$EndIf} {Faster}
                        End [ 'RAx', 'RBx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6' ];
                       {$Else}
                        Asm
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov EAx, My_X_Right
                          Sub EAx, My_X_Left
                          Inc EAx
                         { MOffset := My_Index + My_X_Left }
                          Mov EBx, My_Index
                          Mov Amount, EAx
                          Add EBx, My_X_Left
                         { DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount }
                          CvtSI2SD Xmm15, EAx
                          MovSD Xmm0, My_RightT.I
                          Mov MOffset, EBx
                          MovSD Xmm1, My_LeftT.I
                         { WhereT.I := My_LeftT.I }
                          MovSD WhereT.I, Xmm1
                          SubSD Xmm0, Xmm1
                          DivSD Xmm0, Xmm15
                         { DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount }
                          MovSD Xmm2, My_RightT.J
                          MovSD DeltaT.I, Xmm0
                          MovSD Xmm3, My_LeftT.J
                         { WhereT.J := My_LeftT.J }
                          MovSD WhereT.J, Xmm3
                          SubSD Xmm2, Xmm3
                          DivSD Xmm2, Xmm15
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          MovSD Xmm4, My_V_Right
                          MovSD DeltaT.J, Xmm2
                          MovSD Xmm5, My_V_Left
                         { Where_V := My_V_Left }
                          MovSD Where_V, Xmm5
                          SubSD Xmm4, Xmm5
                          DivSD Xmm4, Xmm15
                         { Where_R := Trunc( My_CLeft.Red * Shift_Control ) }
                          MovSS Xmm6, My_CLeft.Red
                          MovSD Delta_V, Xmm4
                          MulSS Xmm6, Local_Shift_Control
                          CvtSI2SS Xmm15, EAx
                          CvtTSS2SI EAx, Xmm6
                         { Where_B := Trunc( My_CLeft.Blue * Shift_Control ) }
                          MovSS Xmm7, My_CLeft.Blue
                          Mov Where_R, EAx
                          MulSS Xmm7, Local_Shift_Control
                          CvtTSS2SI EBx, Xmm7
                         { Where_G := Trunc( My_CLeft.Green * Shift_Control ) }
                          MovSS Xmm8, My_CLeft.Green
                          Mov Where_B, EBx
                          MulSS Xmm8, Local_Shift_Control
                          CvtTSS2SI EDx, Xmm8
                         { Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control ) }
                          MovSS Xmm9, My_CRight.Red
                          Mov Where_G, EDx
                          SubSS Xmm9, My_CLeft.Red
                          DivSS Xmm9, Xmm15
                          MulSS Xmm9, Local_Shift_Control
                          CvtTSS2SI EAx, Xmm9
                         { Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control ) }
                          MovSS Xmm10, My_CRight.Blue
                          Mov Delta_R, EAx
                          SubSS Xmm10, My_CLeft.Blue
                          DivSS Xmm10, Xmm15
                          MulSS Xmm10, Local_Shift_Control
                          CvtTSS2SI EBx, Xmm10
                         { Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control ) }
                          MovSS Xmm11, My_CRight.Green
                          Mov Delta_B, EBx
                          SubSS Xmm11, My_CLeft.Green
                          DivSS Xmm11, Xmm15
                          MulSS Xmm11, Local_Shift_Control
                          CvtTSS2SI EDx, Xmm11
                          Mov Delta_G, EDx
                         {$IfDef Faster}
                         { If Where_X < 0 then }
                          Cmp Where_X, 0
                          JGE @Over2
                         { Begin }
                         { Dec( MOffset, Where_X ) }
                          Mov EBx, Where_X
                          Sub MOffset, EBx
                         { Inc( Amount, Where_X ) }
                          Add Amount, EBx
                         { WhereT.I := WhereT.I - ( DeltaT.I * Where_X ) }
                          MovSD Xmm0, WhereT.I
                          CvtSI2SD Xmm15, EBx
                          MovSD Xmm1, DeltaT.I
                          MulSD Xmm1, Xmm15
                          SubSD Xmm0, Xmm1
                         { WhereT.J := WhereT.J - ( DeltaT.J * Where_X ) }
                          MovSD Xmm2, WhereT.J
                          MovSD WhereT.I, Xmm0
                          MovSD Xmm3, DeltaT.J
                          MulSD Xmm3, Xmm15
                          SubSD Xmm2, Xmm3
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          MovSD Xmm4, Where_V
                          MovSD WhereT.J, Xmm2
                          MovSD Xmm5, Delta_V
                          MulSD Xmm5, Xmm15
                          SubSD Xmm4, Xmm5
                         { Where_R := Where_R - ( Delta_R * Where_X ) }
                          Mov EAx, Delta_R
                          MovSD Where_V, Xmm4
                          IMul EBx
                          Sub Where_R, EAx
                         { Where_B := Where_B - ( Delta_B * Where_X ) }
                          Mov EAx, Delta_B
                          IMul EBx
                          Sub Where_B, EAx
                         { Where_G := Where_G - ( Delta_G * Where_X ) }
                          Mov EAx, Delta_G
                          IMul EBx
                          Sub Where_G, EAx
                         { Where_X := 0 }
                          Mov Where_X, 0
                         { End }
                          @Over2:
                         {$EndIf} {Faster}
                        End [ 'RAx', 'RBx', 'RDx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5',
                              'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9', 'Xmm10', 'Xmm11', 'Xmm15' ];
                       {$EndIf} {Vector}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Asm
                                 { Where_A := Hold1 / Where_V }
                                  MovSD Xmm0, Hold1
                                  Mov R8, ZBuffer_Pointer
                                  DivSD Xmm0, Where_V
                                 { Check_Z := Trunc( Where_A ); Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z }
                                  MovSXD R9, MOffset
                                  CvtSD2SI EAx, Xmm0
                                  MovSD Where_A, Xmm0
                                  Mov Check_Z, EAx
                                  Cmp [ R8 + R9 * 2 - 2 ], Ax
                                  SetNBE Okay
                                End [ 'RAx', 'R8', 'R9', 'Xmm0' ];
                                If Okay
                                  then
                                    Begin
                                      Asm
                                        MovSD Xmm0, Where_A
                                       { Calc_I := Trunc( WhereT.I * Where_A ) }
                                        MovSD Xmm1, WhereT.I
                                       { Calc_J := Trunc( WhereT.J * Where_A ) }
                                        MovSD Xmm2, WhereT.J
                                        MulSD Xmm1, Xmm0
                                        MulSD Xmm2, Xmm0
                                        CvtTSD2SI R8d, Xmm1
                                        CvtTSD2SI R9d, Xmm2
                                        Mov Calc_I, R8d
                                        Mov Calc_J, R9d
                                      End [ 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2' ];
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Asm
                                             { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                                              Mov EAx, Calc_J
                                             { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                                              MovSXD R8, Calc_I
                                              Mul Texture_Width
                                              Mov R9, Texture_Pointer
                                              Add R8, RAx
                                              Mov Texture_Offset, R8d
                                              MovZX EAx, byte ptr [ R9 + R8 ]
                                              Mov My_Color, EAx
                                            End [ 'RAx', 'RDx', 'R8', 'R9' ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                 {$IfDef Vector}
                                                  Asm
                                                   { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                                    Mov EAx, Check_Z
                                                    Mov R8, ZBuffer_Pointer
                                                    MovSXD RBx, MOffset
                                                    And EAx, $FFFF
                                                    Mov [ R8 + RBx * 2 - 2 ], Ax
                                                   { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                                    ShR EAx, Shift_Amount
                                                    And EAx, Max_Depth
                                                    Mov My_Shade, EAx
                                                   { My_Red := Red_Hold[ My_Color ]; Calc_R := Trunc( WhereC.Red ) }
                                                   { My_Blue := Blue_Hold[ My_Color ]; Calc_B := Trunc( WhereC.Blue ) }
                                                   { My_Green := Green_Hold[ My_Color ]; Calc_G := Trunc( WhereC.Green ) }
                                                    MovZX R8, byte ptr My_Color
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    CvtTSS2SI EAx, WhereC.Red
                                                    MovZX R9, byte ptr Red_Hold[ R8 ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    CvtTSS2SI EBx, WhereC.Blue
                                                    MovZX R10, byte ptr Blue_Hold[ R8 ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    CvtTSS2SI ECx, WhereC.Green
                                                    MovZX R11, byte ptr Green_Hold[ R8 ]
                                                    IMul EAx, R9d
                                                    IMul EBx, R10d
                                                    IMul ECx, R11d
                                                    MovZX EAx, Ah
                                                    MovZX EBx, Bh
                                                    MovZX ECx, Ch
                                                    Mov My_Red, EAx
                                                    Mov My_Blue, EBx
                                                    Mov My_Green, ECx
                                                  End [ 'RAx', 'RBx', 'RCx', 'R8', 'R9', 'R10', 'R11' ];
                                                 {$Else}
                                                  Asm
                                                   { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                                    Mov EAx, Check_Z
                                                    Mov RDi, ZBuffer_Pointer
                                                    And RAx, $FFFF
                                                    MovSXD RBx, MOffset
                                                    Mov [ RDi + RBx * 2 - 2 ], Ax
                                                   { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                                    ShR EAx, Shift_Amount
                                                    And EAx, Max_Depth
                                                    Mov My_Shade, EAx
                                                   { My_Red := Red_Hold[ My_Color ] }
                                                    MovZX RBx, byte ptr My_Color
                                                   { Calc_R := Where_R shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_R + 2
                                                    MovZX Dx, byte ptr Red_Hold[ RBx ]
                                                   { My_Red := ( Calc_R * My_Red ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Red, ECx
                                                   { My_Blue := Blue_Hold[ My_Color ] }
                                                   { Calc_B := Where_B shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_B + 2
                                                    MovZX Dx, byte ptr Blue_Hold[ RBx ]
                                                   { My_Blue := ( Calc_B * My_Blue ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Blue, ECx
                                                   { My_Green := Green_Hold[ My_Color ] }
                                                   { Calc_G := Where_G shr Shift_Value } {16}
                                                    Mov Ax, word ptr Where_G + 2
                                                    MovZX Dx, byte ptr Green_Hold[ RBx ]
                                                   { My_Green := ( Calc_G * My_Green ) div 256 }
                                                    Mul Dx
                                                    MovZX ECx, Ah
                                                    Mov My_Green, ECx
                                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RDi' ];
                                                 {$EndIf} {Vector}
                                                  My_Color := Internal_Map_Color( My_Red, My_Blue, My_Green );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                         {$IfDef Vector}
                          Asm
                           { WhereC.? := WhereC.? + DeltaC.? }
                            MovUPS Xmm0, WhereC
                            MovUPS Xmm1, DeltaC
                           { WhereT.? := WhereT.? + DeltaT.? }
                            MovUPD Xmm2, WhereT
                            MovUPD Xmm3, DeltaT
                            AddPS Xmm0, Xmm1
                            AddPD Xmm2, Xmm3
                            MovUPS WhereC, Xmm0
                            MovUPD WhereT, Xmm2
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm1, Where_V
                            AddSD Xmm1, Delta_V
                           { Dec( Amount ) }
                            Dec Amount
                            MovSD Where_V, Xmm1
                           { Inc( MOffset ) }
                            Inc MOffset
                          End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                         {$Else}
                          Asm
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( MOffset ) }
                            Inc MOffset
                           { Dec( Amount ) }
                            Dec Amount
                           { Inc( Where_R, Delta_R }
                            Mov EAx, Delta_R
                            Add Where_R, EAx
                           { Inc( Where_B, Delta_B }
                            Mov EAx, Delta_B
                            Add Where_B, EAx
                           { Inc( Where_G, Delta_G }
                            Mov EAx, Delta_G
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm0, Where_V
                            Add Where_G, EAx
                            AddSD Xmm0, Delta_V
                           { WhereT.J := WhereT.J + DeltaT.J }
                            MovSD Xmm1, WhereT.J
                            MovSD Where_V, Xmm0
                            AddSD Xmm1, DeltaT.J
                           { WhereT.I := WhereT.I + DeltaT.I }
                            MovSD Xmm0, WhereT.I
                            MovSD WhereT.J, Xmm1
                            AddSD Xmm0, DeltaT.I
                            MovSD WhereT.I, Xmm0
                          End [ 'RAx', 'Xmm0', 'Xmm1' ];
                         {$EndIf} {Vector}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                      End;
                End;
            Asm
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
             { Top_LeftS.? := Top_LeftS.? + D_Left.? }
              MovUPD Xmm0, Top_LeftS
              MovUPD Xmm1, D_Left
             { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
              MovUPS Xmm2, Top_LeftC
              MovUPS Xmm3, DC_Left
              Add My_Index, EAx
              AddPD Xmm0, Xmm1
              AddPS Xmm2, Xmm3
              MovUPD Top_LeftS, Xmm0
              MovUPS Top_LeftC, Xmm2
             { Top_LeftT.? := Top_LeftT.? + DLeftT.? }
              MovUPD Xmm0, Top_LeftT
              MovUPD Xmm1, DLeftT
             { Top_RightS.? := Top_RightS.? + D_Right.? }
              MovUPD Xmm2, Top_RightS
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_LeftT, Xmm0
              MovUPD Top_RightS, Xmm2
             { Top_RightC.? := Top_RightC.? + DC_Right.? }
              MovUPS Xmm0, Top_RightC
              MovUPS Xmm1, DC_Right
             { Top_RightT.? := Top_RightT.? + DRightT.? }
              MovUPD Xmm2, Top_RightT
              MovUPD Xmm3, DRightT
              AddPS Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPS Top_RightC, Xmm0
              MovUPD Top_RightT, Xmm2
             { Inc( Top_Left_Y ) }
              Inc Top_Left_Y
             { Inc( Top_Right_Y ) }
              Inc Top_Right_Y
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip1
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip1
             { MIndex := Left_Points[ Where_Left ] }
              MovZX RAx, Where_Left
              MovZX RBx, word ptr Left_Points[ RAx * 2 - 2 ]
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov RSi, R_Array
              MovZX EAx, byte ptr [ RSi + RBx ]
              Mov Bottom_Left_R, EAx
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov RSi, B_Array
              MovZX EAx, byte ptr [ RSi + RBx ]
              Mov Bottom_Left_B, EAx
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov RSi, G_Array
              MovZX EAx, byte ptr [ RSi + RBx ]
              Mov Bottom_Left_G, EAx
             { Bottom_Left_Z := Z_Array[ MIndex ] }
              Mov RSi, Z_Array
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Left_Z, EAx
             { Bottom_Left_V := 1.0 / Bottom_Left_Z }
              CvtSI2SD Xmm1, EAx
              MovSD Xmm0, Hold1
              DivSD Xmm0, Xmm1
              MovSD Bottom_Left_V, Xmm0
             { Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V }
              Mov RSi, I_Array
              CvtSI2SD Xmm1, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm1, Xmm0
             { Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V }
              Mov RSi, J_Array
              MovSD Bottom_LeftT.I, Xmm1
              CvtSI2SD Xmm1, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm1, Xmm0
              MovSD Bottom_LeftT.J, Xmm1
             { Bottom_Left_X := X_Array[ MIndex ] }
              Mov RSi, X_Array
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Left_X, EAx
              CvtSI2SD Xmm0, EAx
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip2
             { D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) / Dy_Left }
              CvtSI2SD Xmm3, EAx
              SubSD Xmm0, Top_LeftS.X
              CvtSI2SS Xmm2, EAx
              DivSD Xmm0, Xmm3
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Left_R
              CvtSI2SS Xmm1, R8d
             {$Else}
              CvtSI2SS Xmm1, Bottom_Left_R
             {$EndIf}
              MovSD D_Left.X, Xmm0
              SubSS Xmm1, Top_LeftC.Red
              DivSS Xmm1, Xmm2
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Left_B
              CvtSI2SS Xmm0, R8d
             {$Else}
              CvtSI2SS Xmm0, Bottom_Left_B
             {$EndIf}
              SubSS Xmm0, Top_LeftC.Blue
              MovSS DC_Left.Red, Xmm1
              DivSS Xmm0, Xmm2
              MovSS DC_Left.Blue, Xmm0
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Left_G
              CvtSI2SS Xmm1, R8d
             {$Else}
              CvtSI2SS Xmm1, Bottom_Left_G
             {$EndIf}
              SubSS Xmm1, Top_LeftC.Green
              DivSS Xmm1, Xmm2
             { DLeftT.? := ( Bottom_LeftT.? - Top_LeftT.? ) / Dy_Left }
              MovUPD Xmm4, Bottom_LeftT
              MovUPD Xmm5, Top_LeftT
              MovSS DC_Left.Green, Xmm1
              MovDDup Xmm3, Xmm3
              SubPD Xmm4, Xmm5
             { D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) / Dy_Left }
              MovSD Xmm0, Bottom_Left_V
              DivPD Xmm4, Xmm3
              SubSD Xmm0, Top_LeftS.V
              DivSD Xmm0, Xmm3
              MovUPD DLeftT, Xmm4
              MovSD D_Left.V, Xmm0
              @Skip2:
             { Inc( Where_Left ) }
              Inc Where_Left
              @Skip1:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0  then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX RAx, Where_Right
              MovZX RBx, word ptr Right_Points[ RAx * 2 - 2 ]
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov RSi, R_Array
              MovZX EAx, byte ptr [ RSi + RBx ]
              Mov Bottom_Right_R, EAx
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov RSi, B_Array
              MovZX EAx, byte ptr [ RSi + RBx ]
              Mov Bottom_Right_B, EAx
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov RSi, G_Array
              MovZX EAx, byte ptr [ RSi + RBx ]
              Mov Bottom_Right_G, EAx
             { Bottom_Right_Z := Z_Array[ MIndex ] }
              Mov RSi, Z_Array
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Right_Z, EAx
             { Bottom_Right_V := 1.0 / Bottom_Right_Z }
              CvtSI2SD Xmm1, EAx
              MovSD Xmm0, Hold1
              DivSD Xmm0, Xmm1
              MovSD Bottom_Right_V, Xmm0
             { Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V }
              Mov RSi, I_Array
              CvtSI2SD Xmm1, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm1, Xmm0
              MovSD Bottom_RightT.I, Xmm1
             { Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V }
              Mov RSi, J_Array
              CvtSI2SD Xmm1, dword ptr [ RSi + RBx * 4 ]
              MulSD Xmm1, Xmm0
              MovSD Bottom_RightT.J, Xmm1
             { Bottom_Right_X := X_Array[ MIndex ] }
              Mov RSi, X_Array
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Right_X, EAx
              CvtSI2SD Xmm0, EAx
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              Mov EAx, [ RSi + RBx * 4 ]
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
             { D_Right.X := ( Bottom_Right_X - Top_RightS.X ) / Dy_Right }
              CvtSI2SD Xmm3, EAx
              SubSD Xmm0, Top_RightS.X
              CvtSI2SS Xmm2, EAx
              DivSD Xmm0, Xmm3
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Right_R
              CvtSI2SS Xmm1, R8d
             {$Else}
              CvtSI2SS Xmm1, Bottom_Right_R
             {$EndIf}
              SubSS Xmm1, Top_RightC.Red
              MovSD D_Right.X, Xmm0
              DivSS Xmm1, Xmm2
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Right_B
              CvtSI2SS Xmm0, R8d
             {$Else}
              CvtSI2SS Xmm0, Bottom_Right_B
             {$EndIf}
              SubSS Xmm0, Top_RightC.Blue
              MovSS DC_Right.Red, Xmm1
              DivSS Xmm0, Xmm2
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Right_G
              CvtSI2SS Xmm1, R8d
             {$Else}
              CvtSI2SS Xmm1, Bottom_Right_G
             {$EndIf}
              MovSS DC_Right.Blue, Xmm0
              SubSS Xmm1, Top_RightC.Green
              DivSS Xmm1, Xmm2
             { DRightT.? := ( Bottom_RightT.? - Top_RightT.? ) / Dy_Right }
              MovUPD Xmm4, Bottom_RightT
              MovUPD Xmm5, Top_RightT
              MovSS DC_Right.Green, Xmm1
              MovDDup Xmm3, Xmm3
              SubPD Xmm4, Xmm5
             { D_Right.V := ( Bottom_Right_V - Top_RightS.V ) / Dy_Right }
              MovSD Xmm0, Bottom_Right_V
              DivPD Xmm4, Xmm3
              SubSD Xmm0, Top_RightS.V
              DivSD Xmm0, Xmm3
              MovUPD DRightT, Xmm4
              MovSD D_Right.V, Xmm0
              @Skip4:
             { Inc( Where_Right ) }
              Inc Where_Right
              @Skip3:
            End [ 'RAx', 'RBx', 'RSi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5' ];
{revised}
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Arm}
          Hold1 := 1.0;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef Intel16}
                  Asm
                    FInit
                   { My_X_Left := Trunc( Top_LeftS.X ) }
                    FLd Top_LeftS.X
                    FIStP My_X_Left
                   { My_X_Right := Trunc( Top_RightS.X ) }
                    FLd Top_RightS.X
                    FIStP My_X_Right
                   { My_LeftT.I := Top_LeftT.I }
                    FLd Top_LeftT.I
                    FStP My_LeftT.I
                   { My_RightT.I := Top_RightT.I }
                    FLd Top_RightT.I
                    FStP My_RightT.I
                   { My_LeftT.J := Top_LeftT.J }
                    FLd Top_LeftT.J
                    FStP My_LeftT.J
                   { My_RightT.J := Top_RightT.J }
                    FLd Top_RightT.J
                    FStP My_RightT.J
                   { My_CLeft.Red := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_CLeft.Red
                   { My_CRight.Red := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_CRight.Red
                   { My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_CLeft.Blue
                   { My_CRight.Blue := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_CRight.Blue
                   { My_CLeft.Green := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_CLeft.Green
                   { My_CRight.Green := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_CRight.Green
                   { My_V_Left := Top_LeftS.V }
                    FLd Top_LeftS.V
                    FStP My_V_Left
                   { My_V_Right := Top_RightS.V }
                    FLd Top_RightS.V
                    FStP My_V_Right
                   { If Top_RightS.X < Top_LeftS.X then }
                    FWait
                    Mov Dx, word ptr My_X_Left + 2
                    Mov Ax, word ptr My_X_Left
                    Cmp word ptr My_X_Right + 2, Dx
                    JG @Skip
                    JL @DoIt
                    Cmp word ptr My_X_Right, Ax
                    JAE @Skip
                    @DoIt:
                   { Swap My_X_Left & My_X_Right }
                    XChg word ptr My_X_Right, Ax
                    XChg word ptr My_X_Right + 2, Dx
                    Mov word ptr My_X_Left, Ax
                    Mov word ptr My_X_Left + 2, Dx
                   { Swap My_CLeft.Red & My_CRight.Red }
                    FLd My_CLeft.Red
                    FLd My_CRight.Red
                    FStP My_CLeft.Red
                    FStP My_CRight.Red
                   { Swap My_CLeft.Blue & My_CRight.Blue }
                    FLd My_CLeft.Blue
                    FLd My_CRight.Blue
                    FStP My_CLeft.Blue
                    FStP My_CRight.Blue
                   { Swap My_CLeft.Green & My_CRight.Green }
                    FLd My_CLeft.Green
                    FLd My_CRight.Green
                    FStP My_CLeft.Green
                    FStP My_CRight.Green
                   { Swap My_LeftT.I & My_RightT.I }
                    FLd My_LeftT.I
                    FLd My_RightT.I
                    FStP My_LeftT.I
                    FStP My_RightT.I
                   { Swap My_LeftT.J & My_RightT.J }
                    FLd My_LeftT.J
                    FLd My_RightT.J
                    FStP My_LeftT.J
                    FStP My_RightT.J
                   { Swap My_V_Left & My_V_Right }
                    FLd My_V_Left
                    FLd My_V_Right
                    FStP My_V_Left
                    FStP My_V_Right
                    @Skip:
                   { Where_X := My_X_Left }
                    Mov word ptr Where_X, Ax
                    Mov word ptr Where_X + 2, Dx
                  End;
                 {$Else}
                  My_X_Left := Trunc( Top_LeftS.X );
                  My_LeftT := Top_LeftT;
                  My_CLeft.Red := Abs( Top_LeftC.Red );
                  My_CLeft.Blue := Abs( Top_LeftC.Blue );
                  My_CLeft.Green := Abs( Top_LeftC.Green );
                  My_V_Left := Top_LeftS.V;
                  My_X_Right := Trunc( Top_RightS.X );
                  My_RightT := Top_RightT;
                  My_CRight.Red := Abs( Top_RightC.Red );
                  My_CRight.Blue := Abs( Top_RightC.Blue );
                  My_CRight.Green := Abs( Top_RightC.Green );
                  My_V_Right := Top_RightS.V;
                 { Now draw the scan line }
                  If Top_RightS.X < Top_LeftS.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_CLeft.Red;
                        My_CLeft.Red := My_CRight.Red;
                        My_CRight.Red := TemporaryD;
                        TemporaryD := My_CLeft.Blue;
                        My_CLeft.Blue := My_CRight.Blue;
                        My_CRight.Blue := TemporaryD;
                        TemporaryD := My_CLeft.Green;
                        My_CLeft.Green := My_CRight.Green;
                        My_CRight.Green := TemporaryD;
                        TemporaryD := My_LeftT.I;
                        My_LeftT.I := My_RightT.I;
                        My_RightT.I := TemporaryD;
                        TemporaryD := My_LeftT.J;
                        My_LeftT.J := My_RightT.J;
                        My_RightT.J := TemporaryD;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                 {$EndIf} {Intel16}
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef Intel16}
                        Asm
                         { Amount := Succ( My_X_Right - My_X_Left ) }
                          Mov Ax, word ptr My_X_Right
                          Mov Dx, word ptr My_X_Right + 2
                          Sub Ax, word ptr My_X_Left
                          SbB Dx, word ptr My_X_Left + 2
                          Add Ax, 1
                          AdC Dx, 0
                          Mov word ptr Amount, Ax
                         { MOffset := Pred( My_Index + My_X_Left ) }
                          Mov Bx, word ptr My_Index
                          Mov word ptr Amount + 2, Dx
                          Mov Cx, word ptr My_Index + 2
                          Add Bx, word ptr My_X_Left
                          AdC Cx, word ptr My_X_Left + 2
                          Sub Bx, 1
                          SbB Cx, 0
                          Mov word ptr MOffset, Bx
                         { DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount }
                          FLd My_RightT.I
                          Mov word ptr MOffset + 2, Cx
                         { WhereT.I := My_LeftT.I }
                          FLd My_LeftT.I
                          FSt WhereT.I
                          FSub
                          FIDiv Amount
                          FStP DeltaT.I
                         { DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount }
                          FLd My_RightT.J
                         { WhereT.J := My_LeftT.J }
                          FLd My_LeftT.J
                          FSt WhereT.J
                          FSub
                          FIDiv Amount
                          FStP DeltaT.J
                         { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                          FLd My_V_Right
                         { Where_V := My_V_Left }
                          FLd My_V_Left
                          FSt Where_V
                          FSub
                          FIDiv Amount
                          FStP Delta_V
                         { Where_R := Trunc( My_CLeft.Red * Shift_Control ) }
                          FLd My_CLeft.Red
                          FIMul Shift_Control
                          FIStP Where_R
                         { Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Red
                          FSub My_CLeft.Red
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_R
                         { Where_B := Trunc( My_CLeft.Blue * Shift_Control ) }
                          FLd My_CLeft.Blue
                          FIMul Shift_Control
                          FIStP Where_B
                         { Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Blue
                          FSub My_CLeft.Blue
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_B
                         { Where_G := Trunc( My_CLeft.Green * Shift_Control ) }
                          FLd My_CLeft.Green
                          FIMul Shift_Control
                          FIStP Where_G
                         { Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control ) }
                          FLd My_CRight.Green
                          FSub My_CLeft.Green
                          FIDiv Amount
                          FIMul Shift_Control
                          FIStP Delta_G
                         {$IfDef Faster}
                         { If Where_X < 0 then }
                          Cmp word ptr Where_X + 2, 0
                          JGE @Over0
                         { WhereT.I := WhereT.I - ( DeltaT.I * Where_X ) }
                          FLd WhereT.I
                          FLd DeltaT.I
                          FIMul Where_X
                          FSub
                         { Dec( MOffset, Where_X ) }
                          Mov Ax, word ptr Where_X
                          FStP WhereT.I
                          Mov Dx, word ptr Where_X + 2
                          Sub word ptr MOffset, Ax
                         { WhereT.J := WhereT.J - ( DeltaT.J * Where_X ) }
                          FLd WhereT.J
                          SbB word ptr MOffset + 2, Dx
                          FLd DeltaT.J
                          FIMul Where_X
                          FSub
                         { Inc( Amount, Where_X ) }
                          Mov Ax, word ptr Where_X
                          FStP WhereT.J
                          Mov Dx, word ptr Where_X + 2
                          Add word ptr Amount, Ax
                          AdC word ptr Amount + 2, Dx
                         { Where_R := Where_R - ( Delta_R * Where_X ) }
                          FILd Where_R { This method is fastest }
                          FILd Delta_R
                          FIMul Where_X
                          FSub
                          FIStP Where_R
                         { Where_B := Where_B - ( Delta_B * Where_X ) }
                          FILd Where_B { This method is fastest }
                          FILd Delta_B
                          FIMul Where_X
                          FSub
                          FIStP Where_B
                         { Where_G := Where_G - ( Delta_G * Where_X ) }
                          FILd Where_G { This method is fastest }
                          FILd Delta_G
                          FIMul Where_X
                          FSub
                          FIStP Where_G
                         { Where_V := Where_V - ( Delta_V * Where_X ) }
                          FLd Where_V
                          FLd Delta_V
                          FIMul Where_X
                          FSub
                         { Where_X := 0 }
                          Mov word ptr Where_X, 0
                          FStP Where_V
                          Mov word ptr Where_X + 2, 0
                          @Over0:
                         {$EndIf} {Faster}
                          FWait
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          Dec Bx
                          LEs Si, ZBuffer_Pointer
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over1
                          JG @Okay
                          Test Ax, Ax
                          JBE @Over1
                          @Okay:
                         { Where_A := 1.0 / Where_V }
                         { Check_Z := Trunc( Where_A ) }
                          FLd1
                          FDiv Where_V
                          FISt Check_Z
                          FStP Where_A
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over1
                          Mov Cx, word ptr Check_Z
                          Cmp [ Es:Si ], Cx
                          JBE @Over1
                         { Calc_I := Trunc( WhereT.I * Where_A ) }
                          FLd WhereT.I
                          FMul Where_A
                          FIStP Calc_I
                         { Calc_J := Trunc( WhereT.J * Where_A ) }
                          FLd WhereT.J
                          FMul Where_A
                          FIStP Calc_J
                         { If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and ( Calc_J < Texture_Height ) and
                              ( Calc_J >= 0 ) then }
                          FWait
                          Cmp word ptr Calc_I + 2, 0
                          JNE @Over1
                          Cmp word ptr Calc_J + 2, 0
                          JNE @Over1
                          Mov Ax, word ptr Calc_J
                          Mov Bx, word ptr Calc_I
                          Test Ax, Ax
                          JB @Over1
                          Test Bx, Bx
                          JB @Over1
                          Cmp Ax, word ptr Texture_Height
                          JAE @Over1
                          Cmp Bx, word ptr Texture_Width
                          JAE @Over1
                         { Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I }
                          Mul word ptr Texture_Width
                          Push Es
                          Add Bx, Ax
                         { My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] }
                          LEs Di, Texture_Pointer
                          XOr Ah, Ah
                          Mov Dx, Cx
                          Mov Al, byte ptr [ Es:Di + Bx ]
                          Pop Es
                         { If My_Color <> Clear then }
                          Test Ax, Ax
                          JZ @Over1
                          Mov word ptr My_Color, Ax
                         { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov Dx, Cx
                         { ZBuffer_Pointer^[ MOffset ] := Zbuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                          Mov Cx, Shift_Amount
                          ShR Dx, Cl
                          Push Es
                          And Dx, Max_Depth
                          Push Si
                          Mov word ptr My_Shade, Dx
                         { My_Red := Red_Hold[ My_Color ] }
                         { My_Blue := Blue_Hold[ My_Color ] }
                         { My_Green := Green_Hold[ My_Color ] }
                         { Calc_R := Where_R shr Shift_Value } {16}
                         { Calc_B := Where_B shr Shift_Value } {16}
                         { Calc_G := Where_G shr Shift_Value } {16}
                         { My_Color := Internal_Map_Color( ( Calc_R * My_Red ) div 256, ( Calc_B * My_Blue ) div 256,
                                                           ( Calc_G * My_Green ) div 256 ) }
                          Mov Ax, word ptr Where_R + 2
                          LEA Si, Red_Hold
                          Mov Bx, word ptr My_Color
                          Mov Cl, 8
                          Mul byte ptr [ Ss: Si + Bx ]
                          ShR Ax, Cl
                          Push Ax
                          Mov Ax, word ptr Where_B + 2
                          LEA Si, Blue_Hold
                          Mov Bx, word ptr My_Color
                          Mov Cl, 8
                          Mul byte ptr [ Ss: Si + Bx ]
                          ShR Ax, Cl
                          Push Ax
                          Mov Ax, word ptr Where_G + 2
                          LEA Si, Green_Hold
                          Mov Bx, word ptr My_Color
                          Mov Cl, 8
                          Mul byte ptr [ Ss: Si + Bx ]
                          ShR Ax, Cl
                          Push Ax
                          Call Internal_Map_Color
                         { Area_Pointer^[ MOffset ] :=
                             Color_Table[ My_Color, My_Shade ] }
                          Mov Cl, Max_Depth_Bits
                          LEs Di, Area_Pointer
                          ShL Ax, Cl
                          LEA Si, Color_Table
                          Add Ax, word ptr My_Shade
                          Add Di, word ptr MOffset
                          Add Si, Ax
                          MovSB
                          Pop Si
                          Pop Es
                          @Over1:
                         { Inc( Where_R, Delta_R ) }
                          Mov Ax, word ptr Delta_R
                          Mov Dx, word ptr Delta_R + 2;
                          Add word ptr Where_R, Ax
                          AdC word ptr Where_R + 2, Dx
                         { Inc( Where_B, Delta_B ) }
                          Mov Ax, word ptr Delta_B
                          Mov Dx, word ptr Delta_B + 2;
                          Add word ptr Where_B, Ax
                          AdC word ptr Where_B + 2, Dx
                         { Inc( Where_G, Delta_G ) }
                          Mov Ax, word ptr Delta_G
                          Mov Dx, word ptr Delta_G + 2;
                          Add word ptr Where_G, Ax
                          AdC word ptr Where_G + 2, Dx
                         { WhereT.I := WhereT.I + DeltaT.I }
                          FLd WhereT.I
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          FAdd DeltaT.I
                          AdC word ptr Where_X + 2, 0
                          FStP WhereT.I
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                         { WhereT.J := WhereT.J + DeltaT.J }
                          FLd WhereT.J
                          AdC word ptr MOffset + 2, 0
                          FAdd DeltaT.J
                          Add Si, 2
                          FStP WhereT.J
                         { Where_V := Where_V + Delta_V }
                          FLd Where_V
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          FAdd Delta_V
                          SbB word ptr Amount + 2, 0
                          FStP Where_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @Okay2
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @Okay2:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          JL @Inner_Loop
                          Cmp Ax, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                        End;
                       {$Else}
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        WhereT := My_LeftT;
                        Where_V := My_V_Left;
                        Where_R := Trunc( My_CLeft.Red * Shift_Control );
                        Where_B := Trunc( My_CLeft.Blue * Shift_Control );
                        Where_G := Trunc( My_CLeft.Green * Shift_Control );
                        DeltaT.I := ( My_RightT.I - My_LeftT.I ) / Amount;
                        DeltaT.J := ( My_RightT.J - My_LeftT.J ) / Amount;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                        Delta_R := Trunc( ( ( My_CRight.Red - My_CLeft.Red ) / Amount ) * Shift_Control );
                        Delta_B := Trunc( ( ( My_CRight.Blue - My_CLeft.Blue ) / Amount ) * Shift_Control );
                        Delta_G := Trunc( ( ( My_CRight.Green - My_CLeft.Green ) / Amount ) * Shift_Control );
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                              WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_R := Where_R - ( Delta_R * Where_X );
                              Where_B := Where_B - ( Delta_B * Where_X );
                              Where_G := Where_G - ( Delta_G * Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Asm
                                 (* Where_A := Hold1 / Where_V *)
                                  FLdD D1, Hold1
                                  FLdD D2, Where_V
                                  FDivD D0, D1, D2
                                  FStD D0, Where_A
                                 (* Check_Z := Trunc( Where_A ) *)
                                  FToSID S0, D0
                                  FStS S0, Check_Z
                                End [ 'D0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                        FLdD D2, Where_A
                                       (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                                        FLdD D1, WhereT.I
                                        FMulD D0, D1, D2
                                        FToSID S0, D0
                                        FStS S0, Calc_I
                                       (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                                        FLdD D1, WhereT.J
                                        FMulD D0, D1, D2
                                        FtoSID S0, D0
                                        FStS S0, Calc_J
                                      End [ 'D0', 'D1', 'D2' ];
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Asm
                                             (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                                              LdR R0, Calc_I
                                              LdR R1, Calc_J
                                              LdR R2, Texture_Width
                                              MlA R1, R1, R2, R0
                                             (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                                              LdR R0, Texture_Pointer
                                              LdRB R0, [ R0, R1 ]
                                              StR R0, My_Color
                                            End [ 'R0', 'R1', 'R2' ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Asm
                                                   (* Calc_R := ( ( Where_R shr Shift_Value ) * My_Red ) div 256 *)
                                                    LdR R1, Where_R
                                                    LdR R2, My_Red
                                                    LSR R1, R1, Shift_Value
                                                    Mul R1, R2, R1
                                                    LSR R2, R1, #8
                                                    Str R2, Calc_R
                                                   (* Calc_B := ( ( Where_B shr Shift_Value ) * My_Blue ) div 256 *)
                                                    LdR R1, Where_B
                                                    LdR R2, My_Blue
                                                    LSR R1, R1, Shift_Value
                                                    Mul R1, R2, R1
                                                    LSR R2, R1, #8
                                                    StR R2, Calc_B
                                                   (* Calc_G := ( ( Where_G shr Shift_Value ) * My_Green ) div 256 *)
                                                    LdR R1, Where_G
                                                    LdR R2, My_Green
                                                    LSR R1, R1, Shift_Value
                                                    Mul R1, R2, R1
                                                    LSR R2, R1, #8
                                                    StR R2, Calc_G
                                                  End [ 'R0', 'R1', 'R2' ];
                                                  My_Color := Internal_Map_Color( Calc_R, Calc_B, Calc_G );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          Asm
                           (* WhereT.I := WhereT.I + DeltaT.I *)
                            FLdD D1, DeltaT.I
                            FLdD D2, WhereT.I
                            FAddD D0, D1, D2
                            FStD D0, WhereT.I
                           (* WhereT.J := WhereT.J + DeltaT.J *)
                            FLdD D1, DeltaT.J
                            FLdD D2, WhereT.J
                            FAddD D0, D1, D2
                            FStD D0, WhereT.J
                           (* Where_V := Where_V + Delta_V *)
                            FLdD D1, Where_V
                            FLdD D2, Delta_V
                            FAddD D0, D1, D2
                            FStD D0, Where_V
                           (* Inc( Where_R, Delta_R ) *)
                            LdR R1, Delta_R
                            LdR R2, Where_R
                            Add R0, R1, R2
                            StR R0, Where_R
                           (* Inc( Where_B, Delta_B ) *)
                            LdR R1, Delta_B
                            LdR R2, Where_B
                            Add R0, R1, R2
                            StR R0, Where_B
                           (* Inc( Where_G, Delta_G ) *)
                            LdR R1, Delta_G
                            LdR R2, Where_G
                            Add R0, R1, R2
                            StR R0, Where_G
                           (* Inc( Where_X ) *)
                            LdR R1, Where_X
                            Add R0, R1, #1
                            StR R0, Where_X
                           (* Inc( MOffset ) *)
                            LdR R1, MOffset
                            Add R0, R1, #1
                            StR R0, MOffset
                           (* Dec( Amount ) *)
                            LdR R1, Amount
                            Sub R0, R1, #1
                            StR R0, Amount
                          End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := Hold1 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Calc_R := ( ( Where_R shr Shift_Value ) * My_Red ) div 256;
                                                  Calc_B := ( ( Where_B shr Shift_Value ) * My_Blue ) div 256;
                                                  Calc_G := ( ( Where_G shr Shift_Value ) * My_Green ) div 256;
                                                  My_Color := Internal_Map_Color( Calc_R, Calc_B, Calc_G );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          Inc( Where_B, Delta_B );
                          Inc( Where_G, Delta_G );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Asm
                                 (* Where_A := Hold1 / Where_V *)
                                  LdR D1, Hold1
                                  LdR D2, Where_V
                                  FDiv D0, D1, D2
                                  StR D0, Where_A
                                 (* Check_Z := Trunc( Where_A ) *)
                                  FCvTZS W0, D0
                                  StR W0, Check_Z
                                End [ 'X0', 'D0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                       (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                                        LdR D0, Where_A
                                        LdP D1, D2, WhereT
                                       (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                                        FMul D1, D1, D0
                                        FMul D2, D2, D0
                                        FCvTZS W0, D1
                                        FCvTZS W1, D2
                                        StR W0, Calc_I
                                        StR W1, Calc_J
                                      End [ 'X0', 'X1', 'D0', 'D1', 'D2' ];
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Asm
                                             (* Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I *)
                                              LdRSW X0, Calc_I
                                              LdRSW X1, Calc_J
                                              LdRSW X2, Texture_Width
                                              MAdd X1, X1, X2, X0
                                             (* My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ] *)
                                              LdR X0, Texture_Pointer
                                              LdRB W0, [ X0, X1 ]
                                              StR W0, My_Color
                                            End [ 'X0', 'X1', 'X2' ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Asm
                                                   (* Calc_R := ( ( Where_R shr Shift_Value ) * My_Red ) div 256 *)
                                                    LdR W1, Where_R
                                                    LdR W2, My_Red
                                                    LSR W1, W1, Shift_Value
                                                    Mul W1, W2, W1
                                                    LSR W2, W1, #8
                                                    Str W2, Calc_R
                                                   (* Calc_B := ( ( Where_B shr Shift_Value ) * My_Blue ) div 256 *)
                                                    LdR W1, Where_B
                                                    LdR W2, My_Blue
                                                    LSR W1, W1, Shift_Value
                                                    Mul W1, W2, W1
                                                    LSR W2, W1, #8
                                                    StR W2, Calc_B
                                                   (* Calc_G := ( ( Where_G shr Shift_Value ) * My_Green ) div 256 *)
                                                    LdR W1, Where_G
                                                    LdR W2, My_Green
                                                    LSR W1, W1, Shift_Value
                                                    Mul W1, W2, W1
                                                    LSR W2, W1, #8
                                                    StR W2, Calc_G
                                                  End [ 'X0', 'X1', 'X2' ];
                                                  My_Color := Internal_Map_Color( Calc_R, Calc_B, Calc_G );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          Asm
                           (* WhereT.I := WhereT.I + DeltaT.I *)
                           (* WhereT.J := WhereT.J + DeltaT.J *)
                            LdP D0, D1, DeltaT
                            LdP D2, D3, WhereT
                            FAdd D0, D0, D2
                            FAdd D1, D1, D3
                            StP D0, D1, WhereT
                           (* Where_V := Where_V + Delta_V *)
                            LdR D1, Where_V
                            LdR D2, Delta_V
                            FAdd D0, D1, D2
                            StR D0, Where_V
                           (* Inc( Where_R, Delta_R ) *)
                            LdR W1, Delta_R
                            LdR W2, Where_R
                            Add W0, W1, W2
                            StR W0, Where_R
                           (* Inc( Where_B, Delta_B ) *)
                            LdR W1, Delta_B
                            LdR W2, Where_B
                            Add W0, W1, W2
                            StR W0, Where_B
                           (* Inc( Where_G, Delta_G ) *)
                            LdR W1, Delta_G
                            LdR W2, Where_G
                            Add W0, W1, W2
                            StR W0, Where_G
                           (* Inc( Where_X ) *)
                            LdR W1, Where_X
                            Add W0, W1, #1
                            StR W0, Where_X
                           (* Inc( MOffset ) *)
                            LdR W1, MOffset
                            Add W0, W1, #1
                            StR W0, MOffset
                           (* Dec( Amount ) *)
                            LdR W1, Amount
                            Sub W0, W1, #1
                            StR W0, Amount
                          End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( MOffset <= Array_Max )
                            then
                              Begin
                                Where_A := 1.0 / Where_V;
                                Check_Z := Trunc( Where_A );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Calc_I := Trunc( WhereT.I * Where_A );
                                      Calc_J := Trunc( WhereT.J * Where_A );
                                      If ( Calc_I < Texture_Width ) and ( Calc_I >= 0 ) and
                                         ( Calc_J < Texture_Height ) and ( Calc_J >= 0 )
                                        then
                                          Begin
                                            Texture_Offset := ( Calc_J * Texture_Width ) + Calc_I;
                                            My_Color := Texture_Pointer^[ Succ( Texture_Offset ) ];
                                            If My_Color <> Clear
                                              then
                                                Begin
                                                  ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                                  My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                                  My_Red := Red_Hold[ My_Color ];
                                                  My_Blue := Blue_Hold[ My_Color ];
                                                  My_Green := Green_Hold[ My_Color ];
                                                  Calc_R := Where_R shr Shift_Value;
                                                  Calc_B := Where_B shr Shift_Value;
                                                  Calc_G := Where_G shr Shift_Value;
                                                  My_Color := Internal_Map_Color( ( Calc_R * My_Red ) div 256,
                                                                                  ( Calc_B * My_Blue ) div 256,
                                                                                  ( Calc_G * My_Green ) div 256 );
                                                  Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                                End;
                                          End;
                                    End;
                              End;
                          WhereT.I := WhereT.I + DeltaT.I;
                          WhereT.J := WhereT.J + DeltaT.J;
                          Where_V := Where_V + Delta_V;
                          Inc( Where_R, Delta_R );
                          Inc( Where_B, Delta_B );
                          Inc( Where_G, Delta_G );
                          Inc( Where_X );
                          Inc( MOffset );
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                      End;
                End;
           {$IfDef Intel16}
            Asm
             { Inc( My_Index, Image_Width ) }
              Mov Ax, word ptr Image_Width
              Mov Dx, word ptr Image_Width + 2
              Add word ptr My_Index, Ax
              AdC word ptr My_Index + 2, Dx
             { Top_LeftS.X := Top_LeftS.X + D_Left.X }
              FLd Top_LeftS.X
              FAdd D_Left.X
              FStP Top_LeftS.X
             { Top_LeftT.I := Top_LeftT.I + DLeftT.I }
              FLd Top_LeftT.I
              FAdd DLeftT.I
              FStP Top_LeftT.I
             { Top_LeftT.J := Top_LeftT.J + DLeftT.J }
              FLd Top_LeftT.J
              FAdd DLeftT.J
              FStP Top_LeftT.J
             { Top_LeftS.V := Top_LeftS.V + D_Left.V }
              FLd Top_LeftS.V
              FAdd D_Left.V
              FStP Top_LeftS.V
             { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
              FLd Top_LeftC.Red
              FAdd DC_Left.Red
              FStP Top_LeftC.Red
             { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
              FLd Top_LeftC.Blue
              FAdd DC_Left.Blue
              FStP Top_LeftC.Blue
             { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
              FLd Top_LeftC.Green
              FAdd DC_Left.Green
              FStP Top_LeftC.Green
             { Top_RightS.X := Top_RightS.X + D_Right.X }
              FLd Top_RightS.X
              FAdd D_Right.X
              FStP Top_RightS.X
             { Top_RightT.I := Top_RightT.I + DRightT.I }
              FLd Top_RightT.I
              FAdd DRightT.I
              FStP Top_RightT.I
             { Top_RightT.J := Top_RightT.J + DRightT.J }
              FLd Top_RightT.J
              FAdd DRightT.J
              FStP Top_RightT.J
             { Top_RightS.V := Top_RightS.V + D_Right.V }
              FLd Top_RightS.V
              FAdd D_Right.V
              FStP Top_RightS.V
             { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
              FLd Top_RightC.Red
              FAdd DC_Right.Red
              FStP Top_RightC.Red
             { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
              FLd Top_RightC.Blue
              FAdd DC_Right.Blue
              FStP Top_RightC.Blue
             { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
              FLd Top_RightC.Green
              FAdd DC_Right.Green
              FStP Top_RightC.Green
             { Inc( Top_Left_Y ) }
              Add word ptr Top_Left_Y, 1
              AdC word ptr Top_Left_Y + 2, 0
             { Inc( Top_Right_Y ) }
              Add word ptr Top_Right_Y, 1
              AdC word ptr Top_Right_Y + 2, 0
              FWait
            End;
           {$Else}
            Inc( My_Index, Image_Width );
           {$IfDef Arm64}
           {$IfDef Vector2}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdR Q0, Top_LeftS
              LdR Q1, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdR Q2, Top_RightS
              LdR Q3, D_Right
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdR Q4, Top_LeftT
              LdR Q5, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdR Q6, Top_RightT
              LdR Q7, DRightT
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.2D, V4.2D, V5.2D
              FAdd V6.2D, V6.2D, V7.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
              .Long 0x4E67D4C6  (* FAdd V6.2D,V6.2D,V7.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_LeftS
              StR Q2, Top_RightS
              StR Q4, Top_LeftT
              StR Q6, Top_RightT
             (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
              LdR Q0, Top_LeftC
              LdR Q1, DC_Left
             (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
              LdR Q2, Top_RightC
              LdR Q3, DC_Right
             {$IfDef Neon}
              FAdd V0.4S, V0.4S, V1.4S
              FAdd V2.4S, V2.4S, V3.4S
             {$Else}
              .Long 0x4E21D400  (* FAdd V0.4S, V0.4S, V1.4S *)
              .Long 0x4E23D442  (* FAdd V2.4S, V2.4S, V3.4S *)
             {$EndIf}
              StR Q0, Top_LeftC
              StR Q2, Top_RightC
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
             (* Top_LeftS := Top_LeftS + D_Left *)
              LdP D0, D1, Top_LeftS
              LdP D2, D3, D_Left
             (* Top_RightS := Top_RightS + D_Right *)
              LdP D4, D5, Top_RightS
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftS
              StP D4, D5, Top_RightS
             (* Top_LeftT := Top_LeftT + DLeftT *)
              LdP D0, D1, Top_LeftT
              LdP D2, D3, DLeftT
             (* Top_RightT := Top_RightT + DRightT *)
              LdP D4, D5, Top_RightT
              LdP D6, D7, DRightT
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_LeftT
              StP D4, D5, Top_RightT
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
           {$EndIf} {Vector2}
           {$Else}
            Top_LeftS.X := Top_LeftS.X + D_Left.X;
            Top_LeftS.V := Top_LeftS.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_LeftT.I := Top_LeftT.I + DLeftT.I;
            Top_LeftT.J := Top_LeftT.J + DLeftT.J;
            Top_RightS.X := Top_RightS.X + D_Right.X;
            Top_RightS.V := Top_RightS.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Top_RightT.I := Top_RightT.I + DRightT.I;
            Top_RightT.J := Top_RightT.J + DRightT.J;
           {$EndIf} {Arm64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
           {$EndIf} {Intel16}
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_Z := Z_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Bottom_Left_Z;
                        Bottom_LeftT.I := I_Array[ MIndex ] * Bottom_Left_V;
                        Bottom_LeftT.J := J_Array[ MIndex ] * Bottom_Left_V;
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_LeftS.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_LeftS.V ) * TemporaryD;
                              DLeftT.I := ( Bottom_LeftT.I - Top_LeftT.I ) * TemporaryD;
                              DLeftT.J := ( Bottom_LeftT.J - Top_LeftT.J ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlTxt8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_Z := Z_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Bottom_Right_Z;
                        Bottom_RightT.I := I_Array[ MIndex ] * Bottom_Right_V;
                        Bottom_RightT.J := J_Array[ MIndex ] * Bottom_Right_V;
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_RightS.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_RightS.V ) * TemporaryD;
                              DRightT.I := ( Bottom_RightT.I - Top_RightT.I ) * TemporaryD;
                              DRightT.J := ( Bottom_RightT.J - Top_RightT.J ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {AMD64}
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Palette_Release;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Release error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Palette_Release error', My_Result );
             {$EndIf}
            End;
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlTxt8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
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
    TSetup( Trace_File, 'PnlTxt8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PnlTxt8 initialized' );
   {$EndIf}
  End.


