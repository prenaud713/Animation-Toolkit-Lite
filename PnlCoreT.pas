(*****************************************************************************

  Panel Core TrueColor.
    Unit version 3.15.

  Purpose:
    This unit holds the base panel type and procedures for drawing the lines
    of the panels.

  Features:
    Uses preinitialized variables to increase speed.
    Makes use of floating point variables and fixed point variables for the
      best compromise of speed and accuracy.
    Uses perspective correction for the best compromise of imaging accuracy
      versus speed.
    Depth shading and light-source shading supported.
    Full support for transparency in texture maps.
    Uses assember where posible for speed.

  Versions:
    1.00 - Original version designed for Threaded Panel units.
    1.01 - Updated code for faster performance.
    2.00 - Moved several routines into this unit to reduce code
           size & complexity.
    2.01 - Minor updates to improve speed.
    2.10 - Added additional routines & Code improvements.
    2.20 - Various revisions for faster speed.
    2.30 - Updated some routines for faster performance.
    3.00 - Revised unit routines to reduce parameter passing.
    3.01 - Minor updates for faster processing.
    3.02 - Added AMD 64-bit assembler code for faster processing.
    3.10 - Added Arm 32-bit assembler code and other enhancements.
    3.11 - Updated the AMD 64-bit code for faster performance.
    3.12 - Tweaked AMD 64-bit code for increased speed.
    3.13 - Added Arm 64-bit assembler code and fixed bugs.
    3.14 - Optimized Intel/AMD assembler code for 5% better performance.
    3.15 - More optimizations.

  Warnings:
    Be sure to deactivate multiple threads if single
      stepping through the assembler code.

  Authors:
    Paul Renaud - 2016-2025, 1999-2003.

  Dedication:
    In the memory of St. Francis

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 3.2.2+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64-partually optimized), Intel(32/64)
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

Unit PnlCoreT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgBaseT,
      ImgCoreT,
      PnlCore,
      PnlSort;

    Type
     { This object defines the base of the panel drawing object }
      Panel_Core_Type = Object( Image_Type )
                          Function  Outline( Const X_Array, Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                             Points: ShortInt; Color: Image_Element ): LongInt;
                          Function  Get_Panel_Height( Const Y_Array: Pass_Integer_Type; Points: Byte ): LongInt;
                          Procedure Internal_OutLine( Const X_Array, Y_Array: Pass_Integer_Type;
                                                      Const Z_Array: Pass_Real_Type;
                                                      Points: ShortInt; Color: Image_Element );
                          Function  Outline2( Const Point_Array: Pass_Points_Type;
                                              Points: ShortInt; Color: Image_Element ): LongInt;
                        End;

     { This structure is used to pass data to the line routines }
      Pass_Data_Type = Record
                         Our_Left,
                         Our_Right: Side_Record_Type;
                         My_LeftT,
                         My_RightT: Texture_Record_Type;
                         Area,
                         Texture: DImage_Type_Pointer;
                         ZBuffer: ZBuffer_Type_Pointer;
                         My_CLeft,
                         My_CRight: Single_Color_Array;
                         My_S_Left,
                         My_S_Right: Single;
                         My_Left_Color,
                         My_Right_Color: Integer_Color_Array;
                         My_Index,
                         Image_Width,
                         Image_Height,
                         Texture_Width,
                         Texture_Height: LongInt;
                         Color,
                         Far_Color: Image_Element;
                       End;

(***************************************

  Procedure:  Draw Color line.

    This procedure draws a color line
    for a panel.

***************************************)

    Procedure Draw_Color_Line( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw color line depth.

    This procedure draws a color line
    with depth for a panel.

***************************************)

    Procedure Draw_Color_Line_Depth( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw Gouraud line.

    This procedure draws a Gouraud line
    for a panel.

***************************************)

    Procedure Draw_Gouraud_Line( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw Gouraud line depth.

    This procedure draws a Gouraud line
    with depth for a  panel.

***************************************)

    Procedure Draw_Gouraud_Line_Depth( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw gouraud color line.

    This procedure draws a Gouraud color
    line for a  panel.

***************************************)

    Procedure Draw_Gouraud_Color_Line( Data: Pass_Data_Type );

(*************************************************

  Procedure:  Draw gouraud color line depth.

    This procedure draws a Gouraud color line
    with depth for a  panel.

*************************************************)

    Procedure Draw_Gouraud_Color_Line_Depth( Data: Pass_Data_Type );

(*************************************************

  Procedure:  Draw gouraud full color line.

    This procedure draws a Gouraud full color line
    for a  panel.

*************************************************)

    Procedure Draw_Gouraud_Full_Color_Line( Data: Pass_Data_Type );

(*************************************************

  Procedure:  Draw gouraud full color line depth.

    This procedure draws a Gouraud full color line
    with depth for a  panel.

*************************************************)

    Procedure Draw_Gouraud_Full_Color_Line_Depth( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw Texture Line.

    This procedure draws a perspective
    corrected line for the panel.

***************************************)

    Procedure Draw_Texture_Line( Data: Pass_Data_Type );

(*************************************************

  Procedure:  Draw Texture Line with Depth.

    This procedure draws a perspective corrected
    line with depth for the panel.

*************************************************)

    Procedure Draw_Texture_Line_Depth( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw Shaded Textured Line.

    This procedure draws a perspective
    corrected shaded line for the panel.

***************************************)

    Procedure Draw_Shaded_Texture_Line( Data: Pass_Data_Type );

(*************************************************

  Procedure:  Draw Shaded Textured Line with depth.

    This procedure draws a perspective corrected
    shaded line with depth for the panel.

*************************************************)

    Procedure Draw_Shaded_Texture_Depth_Line( Data: Pass_Data_Type );

(***************************************

  Procedure:  Draw Colored Texture Line.

    This procedure draws a perspective
    corrected texture line for the
    panel.

***************************************)

    Procedure Draw_Colored_Texture_Line( Data: Pass_Data_Type );

(*************************************************

  Procedure:  Draw Colored Texture Line with Depth.

    This procedure draws a perspective corrected
    texture line with depth shading for the panel.

*************************************************)

    Procedure Draw_Colored_Texture_Depth_Line( Data: Pass_Data_Type );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates faster assembler code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional code for speedier processing }
    {$UnDef Faster}
    {$Define Faster}

   { Generates AVX AMD64 assembler code that should perform faster }
    {$UnDef Faster2}
    {$Define Faster2}

   { Generates alternative AMD64 code that should perform faster }
    {$UnDef Faster3}
    {$Define Faster3}

   { Generates alternative faster Arm64 assembler code }
    {$UnDef Faster4}
    {$Define Faster4}

   { Generates alternative faster Arm64 assembler code }
    {$UnDef Faster5}
    {$Define Faster5}    { Some questionable workarounds are used }

   { Generates additional code that may improve performance }
    {$Define PreFetch}

   { Used for generating additional tracing information. }
    {$UnDef Trace}
    {$Define noTrace}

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
      ImagesT,
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ShadesT;

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Don't change any of these values without re-writing all the assembler code }
     { These are the offsets for Integer_Color_Array }
      Red_Offset = 1;
      Blue_Offset = 5;
      Green_Offset = 9;
     { These are used for shading }
      Shift_Value = 16;
      Shift_Control: LongInt = $10000;
      Big_Value: LongInt = $7FFFFFFF;

   {$IfDef Trace}
    Var
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Panel Core Type - Panel Height.

    This function returns the height of the panel.

*************************************************)

    Function Panel_Core_Type.Get_Panel_Height( Const Y_Array: Pass_Integer_Type; Points: Byte ): LongInt;
      Const
        Title = 'Panel_Core_Type.Get_Panel_Height';
      Var
        Value,
        Value2,
        Indexer,
        Low_Value,
        High_Value: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
          Mov RSi, Y_Array
          MovZX RCx, Points
          MovD Xmm1, [ RSi ]
          LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
          MovDQA Xmm2, Xmm1
          Dec RCx
          JLE @Out
          @Repeat1:
          MovD Xmm0, [ RSi ]
          LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
          PMinSD Xmm1, Xmm0
          PMaxSD Xmm2, Xmm0
          Loop @Repeat1
          @Out:
          PSubD Xmm2, Xmm1
          MovD Value, Xmm2
        End [ 'RCx', 'RSi', 'Xmm0', 'Xmm1', 'Xmm2' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          MovZX ECx, byte ptr Points
          Mov ESi, Y_Array
          LodSD
          Mov EBx, EAx
          Mov EDx, EAx
          Dec ECx
          JLE !Out
          !Repeat1:
          LodSD
          Cmp EAx, EBx
          JGE !Over1
          Mov EBx, EAx
          Jmp !Over2
          !Over1:
          Cmp EAx, EDx
          JLE !Over2
          Mov EDx, EAx
          !Over2:
          Loop !Repeat1
          !Out:
          Sub EDx, EBx
          Mov Value, EDx
        End;
       {$Else}
        Asm
          PushAD
          MovZX ECx, Points
          Mov ESi, Y_Array
          LodSD
          Mov EBx, EAx
          Mov EDx, EAx
          Dec ECx
          JLE @Out
          @Repeat1:
          LodSD
          Cmp EAx, EBx
          JGE @Over1
          Mov EBx, EAx
          Jmp @Over2
          @Over1:
          Cmp EAx, EDx
          JLE @Over2
          Mov EDx, EAx
          @Over2:
          Loop @Repeat1
          @Out:
          Sub EDx, EBx
          Mov Value, EDx
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRB R1, Points
          LdR R2, Y_Array
          SubS R1, R1, #1
          BLE .LOut
          LdR R3, [ R2 ], #4
          Mov R4, R3
          .LRepeat:
          LdR R0, [ R2 ], #4
          Cmp R0, R3
          MovLt R3, R0
          BLt .LOver
          Cmp R0, R4
          MovGt R4, R0
          .LOver:
          SubS R1, R1, #1
          BGt .LRepeat
          .LOut:
          Sub R0, R4, R3
          StR R0, Value
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
          LdRB W1, Points
          LdR X2, Y_Array
          SubS W1, W1, #1
          B.LE .LOut
          LdR W3, [ X2 ], #4
          Mov W4, W3
          .LRepeat:
          LdR W0, [ X2 ], #4
          Cmp W0, W3
          B.GE .LOver1
          Mov W3, W0
          B .LOver2
          .LOver1:
          Cmp W0, W4
          B.LE .LOver2
          Mov W4, W0
          .LOver2:
          SubS W1, W1, #1
          B.Gt .LRepeat
          .LOut:
          Sub W0, W4, W3
          Str W0, Value
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
{$Else}
        Asm
          LdR X2, Y_Array
          LdRB W1, Points
          LdR W3, [ X2 ], #4
          Mov W4, W3
          SubS W1, W1, #1
          B.LE .LOut
          .LRepeat:
          LdR W0, [ X2 ], #4
          Cmp W0, W3
          CSel W3, W0, W3, Lt
          Cmp W0, W4
          CSel W4, W0, W4, Gt
          .LOver:
          SubS W1, W1, #1
          B.Gt .LRepeat
          .LOut:
          Sub W0, W4, W3
          Str W0, Value
        End [ 'W0', 'W1', 'X2', 'W3', 'W4' ];
{$EndIf}
       {$Else}
       { Start at the first point }
        Low_Value := Y_Array[ 0 ];
        High_Value := Low_Value;
       { Go through the points getting the highest & lowest values }
        For Indexer := 1 to Pred( Points ) do
          Begin
            Value := Y_Array[ Indexer ];
            If Value < Low_Value
              then
                Low_Value := Value
              else
                If Value > High_Value
                  then
                    High_Value := Value;
          End;
       { Calculate the height }
        Value := High_Value - Low_Value;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
       { Start at the first point }
        Low_Value := Y_Array[ 0 ];
        High_Value := Low_Value;
       { Go through the points getting the highest & lowest values }
        For Indexer := 1 to Pred( Points ) do
          Begin
            Value := Y_Array[ Indexer ];
            If Value < Low_Value
              then
                Low_Value := Value
              else
                If Value > High_Value
                  then
                    High_Value := Value;
          End;
       { Calculate the height }
        Value := High_Value - Low_Value;
       {$EndIf} {Optimize}

       {$IfDef Test}
       { This code is for testing purposes only }
        Low_Value := Y_Array[ 0 ];
        High_Value := Low_Value;
        For Indexer := 1 to Pred( Points ) do
          Begin
            Value2 := Y_Array[ Indexer ];
            If Value2 < Low_Value
              then
                Low_Value := Value2
              else
                If Value2 > High_Value
                  then
                    High_Value := Value2;
          End;
        Value2 := High_Value - Low_Value;
        If Value <> Value2
          then
            Begin
              WriteLn( Title + ': Value is ', Value );
              WriteLn( Title + ': Value2 is ', Value2 );
            End;
       {$EndIf} {Test}

       { Set the return value }
        Get_Panel_Height := Value;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', Value );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Panel core type - Internal draw color outline.

    This procedure draws a colored outline.

***********************************************************)

    Procedure Panel_Core_Type.Internal_OutLine( Const X_Array, Y_Array: Pass_Integer_Type;
                                                Const Z_Array: Pass_Real_Type; Points: ShortInt; Color: Image_Element );
      Const
        Title = 'Panel_Core_Type.Internal_OutLine';
      Var
        Start_Pointer,
        Finish_Pointer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Start_Pointer := Pred( Points );
        For Finish_Pointer := 0 to Pred( Points ) do
          Begin
            Internal_Draw_3D_Line( X_Array[ Start_Pointer ], Y_Array[ Start_Pointer ],
                                   Trunc( Z_Array[ Start_Pointer ] ), X_Array[ Finish_Pointer ],
                                   Y_Array[ Finish_Pointer ], Trunc( Z_Array[ Finish_Pointer ] ), Color );
            Start_Pointer := Finish_Pointer;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Panel core type - Outline.

    This procedure draws the panel out-
    line on the image.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Panel_Core_Type.Outline( Const X_Array, Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                      Points: ShortInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Panel_Core_Type.Outline';
      Var
        My_Result: LongInt;
       {$IfDef Faster}
        Start_Pointer,
        Finish_Pointer: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the image }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Outline := My_Result;
              Exit;
            End;
       { Draw the outline }
       {$IfDef Faster}
        Start_Pointer := Pred( Points );
        For Finish_Pointer := 0 to Pred( Points ) do
          Begin
            Internal_Draw_3D_Line( X_Array[ Start_Pointer ], Y_Array[ Start_Pointer ],
                                   Z_Array[ Start_Pointer ], X_Array[ Finish_Pointer ],
                                   Y_Array[ Finish_Pointer ], Z_Array[ Finish_Pointer ], Color );
            Start_Pointer := Finish_Pointer;
          End;
       {$Else}
        Internal_OutLine( X_Array, Y_Array, Z_Array, Points, Color );
       {$EndIf} {Faster}
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Outline := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Panel core type - Outline 2.

    This procedure draws the panel outline on the
    image.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Panel_Core_Type.Outline2( Const Point_Array: Pass_Points_Type; Points: ShortInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Panel_Core_Type.Outline2';
      Var
        My_Result,
        Start_Pointer,
        Finish_Pointer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the image }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Outline2 := My_Result;
              Exit;
            End;
       { Draw the outline }
        Start_Pointer := Pred( Points );
        For Finish_Pointer := 0 to Pred( Points ) do
          Begin
            Internal_Draw_3D_Line( Trunc( Point_Array[ Start_Pointer ].X ), Trunc( Point_Array[ Start_Pointer ].Y ),
                                   Point_Array[ Start_Pointer ].Z, Trunc( Point_Array[ Finish_Pointer ].X ),
                                   Trunc( Point_Array[ Finish_Pointer ].Y ), Point_Array[ Finish_Pointer ].Z, Color );
            Start_Pointer := Finish_Pointer;
          End;
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Outline2 := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw color line.

    As previously defined.

***************************************)

    Procedure Draw_Color_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Color_Line';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_Color: Image_Element;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right: LongInt;
        Check_Z: Single;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if necessary }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
            End;
       { Draw the line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 ) and ( Data.Color.Alpha <> 0 )
          then
            Begin
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Asm
                ClD
                MovSD Xmm0, My_V_Right
                MovSD Xmm1, My_V_Left
                MovSXD R10, Where_X
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Right
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                SubSD Xmm0, Xmm1
                Sub EAx, My_X_Left
                Inc EAx
                CvtSI2SD Xmm1, EAx
                Mov Amount, EAx
                DivSD Xmm0, Xmm1
               { MOffset := Data.My_Index + My_X_Left }
                MovSXD RDi, Data.My_Index
                MovSXD R8, My_X_Left
                MovSD Delta_V, Xmm0
               { Where_V := My_V_Left }
                MovSD Xmm5, My_V_Left
                LEA RDi, [ RDi + R8 - 1 ]
               {$IfDef Faster}
               { If Where_X < 0 then }
                Test R10d, R10d
                JGE @Skip
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                CvtSI2SD Xmm0, R10
               { Inc( Amount, Where_X ); }
                Add Amount, R10d
                MulSD Xmm0, Delta_V
               { Dec( MOffset, Where_X ) }
                Sub RDi, R10
                SubSD Xmm5, Xmm0
               { Where_X := 0 }
                XOr R10, R10
                @Skip:
               {$EndIf} {Faster}
               { Repeat }
                Mov RBx, Data.ZBuffer
                Mov RSi, Data.Area
                MovSXD RCx, Amount
                LEA R9, [ RDi * 4 + RBx ]
                MovSD Xmm6, Delta_V
                MovSD Xmm7, Hold1
                LEA RDi, [ RDi * 4 + RSi ]
               {$IfDef PreFetch}
                PreFetch [ R9 ]
               {$EndIf}
                Mov R11d, Data.Image_Width
               {$IfDef Faster2}
                PMovZXBW Xmm8, Data.Color
               {$EndIf}
                @Repeat1:
               { If Where_X > 0 then }
                Test R10d, R10d
                JLE @Over
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm1, Xmm7, Xmm5
               {$IfDef PreFetch}
                PreFetch [ R9 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm1
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm0, [ R9  ]
                JNBE @Over
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ R9 ], Xmm0
               {$IfDef Prefetch}
                PrefetchW [ RDi ]
               {$EndIf}
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX RAx, Data.Color.Alpha
                Cmp Al, $FF
                JNE @Skip2
                Mov EAx, Data.Color
                Mov [ RDi ], EAx
                Jmp @Over
                @Skip2:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm2, [ RDi ]
                Sub EBx, EAx
                MovD Xmm0, EAx
                MovD Xmm3, EBx
                PShufLW Xmm0, Xmm0, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm8
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ RDi ], Xmm0
               {$Else}
                Push RCx
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov RCx, RAx
               { Destination.Alpha := Source.Alpha }
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Data.Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Data.Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Data.Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
                Pop RCx
               {$EndIf} {Faster2}
                @Over:
               { Inc( Where_X ) }
                Inc R10
               { Inc( MOffset ) }
                LEA R9, [ R9 + 4 ]    { Add R9, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where_V := Where_V + Delta_V }
                AddSD Xmm5, Xmm6
               { Dec( Amount ) }
                Dec RCx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp R10d, R11d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm5
                Mov Where_X, R10d
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Right
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Sub EAx, My_X_Left
                FLd My_V_Left
                FSub
                Inc EAx
                Mov Amount, EAx
                FIDiv Amount
               { MOffset := Data.My_Index + My_X_Left }
                Mov EDi, Data.Pass_Data_Type.My_Index
                FStP Delta_V
                Add EDi, My_X_Left
               { Where_V := My_V_Left }
                FLd My_V_Left
                Dec EDi
               {$IfDef Faster}
               { If Where_X < 0 then }
                Cmp Where_X, 0
                JGE !Skip
                Mov EAx, Where_X
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Inc( Amount, Where_X ); }
                Add Amount, EAx
                FIMul Where_X
               { Dec( MOffset, Where_X ) }
                Sub EDi, EAx
                FSub
               { Where_X := 0 }
                Mov Where_X, 0
                !Skip:
               {$EndIf} {Faster}
               { Repeat }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov EDx, Where_X
                Mov ESi, Data.Pass_Data_Type.Area
                Mov ECx, Amount
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                Mov EDx, Check_Z
                Mov [ EDi * 4 + EBx ], EDx
               { Internal_Blend_Color( Data.Area^[ MOffset ], Color ) }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Color.Alpha
                Cmp Al, $FF
                JNE !Skip2
                Mov EAx, Data.Pass_Data_Type.Color
                Mov [ EDi * 4 + ESi ], EAx
                Jmp !Skip1
                !Skip2:
                PushAD
                LEA EDi, [ EDi * 4 + ESi ]
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov ESi, EBx
                Mov Al, Data.Pass_Data_Type.Color.Red
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Red
                Mul Si
                Add Bx, Ax
                Mov Al, Data.Pass_Data_Type.Color.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Blue
                Mul Si
                Add Bx, Ax
                Mov Al, Data.Pass_Data_Type.Color.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Green
                Mul Si
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                PopAD
                !Skip1:
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Inc( Where_X ) }
                Inc dword ptr Where_X
               { Inc( MOffset ) }
                Inc EDi
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Mov EDx, Where_X
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Right
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Sub EAx, My_X_Left
                FSub My_V_Left
                Inc EAx
                Mov Amount, EAx
                FIDiv Amount
               { MOffset := Data.My_Index + My_X_Left }
                Mov EDi, Data.My_Index
                FStP Delta_V
                Add EDi, My_X_Left
               { Where_V := My_V_Left }
                FLd My_V_Left
                Dec EDi
               {$IfDef Faster}
               { If Where_X < 0 then }
                Cmp Where_X, 0
                JGE @Skip
                Mov EAx, Where_X
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Inc( Amount, Where_X ); }
                Add Amount, EAx
                FIMul Where_X
               { Dec( MOffset, Where_X ) }
                Sub EDi, EAx
                FSub
               { Where_X := 0 }
                Mov Where_X, 0
                @Skip:
               {$EndIf} {Faster}
               { Repeat }
                Mov EBx, Data.ZBuffer
                Mov EDx, Where_X
                Mov ESi, Data.Area
                Mov ECx, Amount
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                Mov EDx, Check_Z
                Mov [ EDi * 4 + EBx ], EDx
               { Internal_Blend_Color( Data.Area^[ MOffset ], Color ) }
                MovZX EAx, Data.Color.Alpha
                Cmp Al, $FF
                JNE @Skip2
                Mov EAx, Data.Color
                Mov [ EDi * 4 + ESi ], EAx
                Jmp @Skip1
                @Skip2:
                PushAD
                LEA EDi, [ EDi * 4 + ESi ]
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Data.Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Data.Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Data.Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                PopAD
                @Skip1:
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Inc( Where_X ) }
                Inc Where_X
               { Inc( MOffset ) }
                Inc EDi
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Mov EDx, Where_X
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              Where_V := My_V_Left;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D0
                Add R2, R1, R7, LSL #2
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Data.Color ) *)
                LdR R1, Data.Area
                LdRB R4, Data.Color.Alpha
                Add R2, R1, R7, LSL #2
                Cmp R4, #0
                BEq .LSkip
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, Data.Color
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, Data.Color.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, Data.Color.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, Data.Color.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Internal_Blend_Color( Data.Area^[ MOffset ], Data.Color );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Color := Data.Color;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                Sub X7, X7, #1
                LdR D6, Hold1
                LdR D7, Where_V
                LdR D8, Delta_V
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
                LdR W13, Local_Color
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D6, D7
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Data.Color ) *)
                LdRB W4, Local_Color.Alpha
                Add X2, X11, X7, LSL #2
                CBZ W4, .LSkip
                Cmp W4, #0xFF
                B.NE .LOver
                StR W13, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, Local_Color        (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, Local_Color.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, Local_Color.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, Local_Color.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Where_V := Where_V + Delta_V *)
                FAdd D7, D7, D8
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11',
                    'W12', 'W13', 'S0', 'S1', 'D0', 'D6', 'D7', 'D8', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Internal_Blend_Color( Data.Area^[ MOffset ], Data.Color );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Internal_Blend_Color( Data.Area^[ MOffset ], Data.Color );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw color line depth.

    As previously defined.

***************************************)

    Procedure Draw_Color_Line_Depth( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Color_Line_Depth';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: LongInt;
       {$EndIf}
        Where,
        Delta: Integer_Color_Array;
        Left_Pixel,
        Right_Pixel: Image_Element;
       {$EndIf} {Optimize}
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right,
        TemporaryL: LongInt;
        Check_Z: Single;
        My_Pixel: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if necessary }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
            End;
       { Draw the line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 ) and ( Data.Color.Alpha <> 0 )
          then
            Begin
             {$IfDef Optimize}
              My_Pixel.Alpha := Data.Color.Alpha;
              Delta.Alpha := 0;
              Where.Alpha := 0;
             {$IfDef AMD64}
              Hold1 := 1.0;
              Local_Shift_Control := Shift_Control;
              Asm
                ClD
               { TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) ) }
                Mov RAx, $7FFFfFFFfFFFfFFF
                MovSD Xmm1, Hold1
                MovQ Xmm0, RAx
                DivSD Xmm1, My_V_Left
                AndPD Xmm1, Xmm0
                CvtSD2SI R8, Xmm1
               { Left_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, TemporaryL ) }
               { New_Depth := $7FFFFFFF - TemporaryL }
                Mov RCx, $7FFFFFFF
                Mov RBx, RCx
                Sub RCx, R8
               { Left_Pixel.Red := ( ( Data.Far_Color.Red * TemporaryL ) + ( Data.Color.Red * New_Depth ) ) div $7FFFFFFF }
                MovZX R9, Data.Far_Color.Red
                MovZX RAx, Data.Color.Red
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
                Mov Left_Pixel.Red, Al
               { Left_Pixel.Blue := ( ( Data.Far_Color.Blue * TemporaryL ) + ( Data.Color.Blue * New_Depth ) ) div $7FFFFFFF }
                MovZX R9, Data.Far_Color.Blue
                MovZX RAx, Data.Color.Blue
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
                Mov Left_Pixel.Blue, Al
               { Left_Pixel.Green := ( ( Data.Far_Color.Green * TemporaryL ) + ( Data.Color.Green * New_Depth ) ) div $7FFFFFFF }
                MovZX R9, Data.Far_Color.Green
                MovZX RAx, Data.Color.Green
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
               { Left_Pixel.Alpha := Data.Color.Alpha }
                Mov Cl, Data.Color.Alpha
                Mov Left_Pixel.Green, Al
                Mov Left_Pixel.Alpha, Cl
               { TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) ) }
                Mov RAx, $7FFFfFFFfFFFfFFF
                MovSD Xmm1, Hold1
                MovQ Xmm0, RAx
                DivSD Xmm1, My_V_Right
                AndPD Xmm1, Xmm0
                CvtSD2SI R8, Xmm1
               { Right_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, TemporaryL ) }
               { New_Depth := $7FFFFFFF - TemporaryL }
                Mov RCx, $7FFFFFFF
                Mov RBx, RCx
                Sub RCx, R8
               { Right_Pixel.Red := ( ( Data.Far_Color.Red * TemporaryL ) + ( Data.Color.Red * New_Depth ) ) div $7FFFFFFF }
                MovZX R9, Data.Far_Color.Red
                MovZX RAx, Data.Color.Red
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
                Mov Right_Pixel.Red, Al
               { Right_Pixel.Blue := ( ( Data.Far_Color.Blue * TemporaryL ) + ( Data.Color.Blue * New_Depth ) ) div $7FFFFFFF }
                MovZX R9, Data.Far_Color.Blue
                MovZX RAx, Data.Color.Blue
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
                Mov Right_Pixel.Blue, Al
               { Right_Pixel.Green := ( ( Data.Far_Color.Green * TemporaryL ) + ( Data.Color.Green * New_Depth ) ) div $7FFFFFFF }
                MovZX R9, Data.Far_Color.Green
                MovZX RAx, Data.Color.Green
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
               { Right_Pixel.Alpha := Data.Color.Alpha }
                Mov Cl, Data.Color.Alpha
                Mov Right_Pixel.Green, Al
                Mov Right_Pixel.Alpha, Cl
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Right
                Mov EBx, My_X_Left
                Sub EAx, EBx
                Inc EAx
               { MOffset := Data.My_Index + My_X_Left }
                Add EBx, Data.My_Index
                Mov Amount, EAx
                Mov MOffset, EBx
                CvtSI2SD Xmm0, EAx
               { Where_V := My_V_Left }
                MovSD Xmm6, My_V_Left
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                MovSD Xmm7, My_V_Right
                SubSD Xmm7, Xmm6
                DivSD Xmm7, Xmm0
               { Where.Red := Left_Pixel.Red * Shift_Control }
                Mov ECx, Local_Shift_Control
                MovZX EAx, Left_Pixel.Red
                Mul ECx
                Mov Where.Red, EAx
               { Where.Blue := Left_Pixel.Blue * Shift_Control }
                MovZX EAx, Left_Pixel.Blue
                Mul ECx
                Mov Where.Blue, EAx
               { Where.Green := Left_Pixel.Green * Shift_Control }
                MovZX EAx, Left_Pixel.Green
                Mul ECx
                Mov Where.Green, EAx
               { Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) / Amount ) * Shift_Control }
                MovZX EBx, Left_Pixel.Red
                MovZX EAx, Right_Pixel.Red
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) / Amount ) * Shift_Control }
                MovZX EBx, Left_Pixel.Blue
                Mov Delta.Red, EAx
                MovZX EAx, Right_Pixel.Blue
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) / Amount ) * Shift_Control }
                MovZX EBx, Left_Pixel.Green
                Mov Delta.Blue, EAx
                MovZX EAx, Right_Pixel.Green
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
                Mov Delta.Green, EAx
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                CvtSI2SD Xmm0, EBx
               { Inc( MOffset, -Where_X ) }
                Sub MOffset, EBx
                MulSD Xmm0, Delta_V
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                SubSD Xmm6, Xmm0
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Green, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                MovSXD RSi, MOffset
                Mov RBx, Data.Area
                Dec RSi
                MovSXD RCx, Amount
                LEA RDi, [ RSi * 4 + RBx ]
                Mov RBx, Data.ZBuffer
                Mov EDx, Where_X
                LEA RSi, [ RSi * 4 + RBx ]
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                MovDQU Xmm8, Delta
                MovDQU Xmm5, Where
                MovSD Xmm4, Hold1
                Mov R11d, Data.Image_Width
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Over
               { Check_Z := Trunc( 1.0 / Where_V ) }
                VDivSD Xmm1, Xmm4, Xmm6
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm1
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm0, [ RSi ]
                JNBE @Over
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm0
               {$IfDef Prefetch}
                PrefetchW [ RDi ]
               {$EndIf}
               { Pixel.Red := Where.Red shr Shift_Value } {16}
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                PExtrB My_Pixel.Blue, Xmm5, Blue_Offset + 1
                PExtrB My_Pixel.Green, Xmm5, Green_Offset + 1
                PExtrB My_Pixel.Red, Xmm5, Red_Offset + 1
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) }
                MovZX RAx, My_Pixel.Alpha
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Pixel
                Mov [ RDi ], EAx
                Jmp @Over
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Pixel
                PMovZXBW Xmm2, [ RDi ]
                Sub EBx, EAx
                MovD Xmm1, EAx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ RDi ], Xmm0
               {$Else}
                Push RCx
                Push RDx
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov RCx, RAx
               { Destination.Alpha := Source.Alpha }
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Data.Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Data.Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Data.Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
                Pop RDx
                Pop RCx
               {$EndIf} {Faster2}
                @Over:
               { Inc( MOffset ) }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where := Where + Delta }
                PAddD Xmm5, Xmm8
               { Inc( Where_X ) }
                Inc EDx
               { Where_V := Where_V + Delta_V }
                AddSD Xmm6, Xmm7
                MovDQU Where, Xmm5
               { Dec( Amount ) }
                Dec RCx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, R11d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm6
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11',
                    'Xmm0', 'Xmm1','Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, Word_Type( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Right_Pixel.Red - Left_Pixel.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Right_Pixel.Blue - Left_Pixel.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Right_Pixel.Green - Left_Pixel.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
                FLd Where_V
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov ECx, Amount
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov EDx, Where_X
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := Trunc( 1.0 / Where_V ) }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EBx, Check_Z
               { My_Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Red
                ShR EAx, 16
                Mov [ ESi ], EBx
                Mov My_Pixel.Image_Element.Red, Al
               { My_Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Blue
                ShR EBx, 16
               { My_Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Green
                ShR EAx, 16
                Mov My_Pixel.Image_Element.Blue, Bl
                Mov My_Pixel.Image_Element.Green, Al
               { Internal_Blend_Color( Area^[ MOffset ], My_Pixel ) }
                MovZX EAx, byte ptr My_Pixel.Image_Element.Alpha
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, My_Pixel
                Mov [ EDi ], EAx
                Jmp !Skip1
                !Skip:
                PushAD
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov ESi, EBx
                Mov Al, My_Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Red
                Mul Si
                Add Bx, Ax
                Mov Al, My_Pixel.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Blue
                Mul Si
                Add Bx, Ax
                Mov Al, My_Pixel.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Green
                Mul Si
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                PopAD
                !Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Integer_Color_Array.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Integer_Color_Array.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Integer_Color_Array.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Integer_Color_Array.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Integer_Color_Array.Green
                Add EDi, 4
                Add Where.Integer_Color_Array.Green, EAx
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Right
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Sub EAx, My_X_Left
                Inc EAx
                FSub My_V_Left
                Mov Amount, EAx
                FIDiv Amount
               { MOffset := Data.My_Index + My_X_Left }
                Mov EBx, Data.My_Index
                FStP Delta_V
               { Left_Pixel := Internal_Figure_Shade( Color, Data.Far_Color, Trunc( Abs( 1.0 / My_V_Left ) ) ) }
                FLd1
                Add EBx, My_X_Left
               { Where_V := My_V_Left }
                FLd My_V_Left
                Mov MOffset, EBx
                FSt Where_V
                FDiv
                Mov Left_Pixel.Alpha, $FF
                FAbs
                FIStP TemporaryL
                Mov ECx, $7FFFFFFF
                FWait
                Mov EBx, ECx
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                Mov EDi, EDx
                MovZX EAx, Data.Color.Red
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                Mov EDi, EDx
                MovZX EAx, Data.Color.Blue
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                Mov EDi, EDx
                MovZX EAx, Data.Color.Green
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Green, Al
               { Right_Pixel := Internal_Figure_Shade( Color, Data.Far_Color, Trunc( Abs( 1.0 / My_V_Right ) ) ) }
                FLd1
                FDiv My_V_Right
                Mov Right_Pixel.Alpha, $FF
                FAbs
                FIStP TemporaryL
                Mov ECx, $7FFFFFFF
                FWait
                Mov EBx, ECx
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                Mov EDi, EDx
                MovZX EAx, Data.Color.Red
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                Mov EDi, EDx
                MovZX EAx, Data.Color.Blue
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                Mov EDi, EDx
                MovZX EAx, Data.Color.Green
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Green, Al
               { Where.Red := Left_Pixel.Red * Shift_Control }
                Mov ECx, Shift_Control
                MovZX EAx, Left_Pixel.Red
                Mul ECx
                Mov Where.Red, EAx
               { Where.Blue := Left_Pixel.Blue * Shift_Control }
                MovZX EAx, Left_Pixel.Blue
                Mul ECx
                Mov Where.Blue, EAx
               { Where.Green := Left_Pixel.Green * Shift_Control }
                MovZX EAx, Left_Pixel.Green
                Mul ECx
               { Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) / Amount ) * Shift_Control }
                MovZX EBx, Left_Pixel.Red
                Mov Where.Green, EAx
                MovZX EAx, Right_Pixel.Red
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) / Amount ) * Shift_Control }
                MovZX EBx, Left_Pixel.Blue
                Mov Delta.Red, EAx
                MovZX EAx, Right_Pixel.Blue
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) / Amount ) * Shift_Control }
                MovZX EBx, Left_Pixel.Green
                Mov Delta.Blue, EAx
                MovZX EAx, Right_Pixel.Green
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
                FLd Where_V
                Mov Delta.Green, EAx
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Inc( MOffset, -Where_X ) }
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Green, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Mov ECx, Amount
                LEA EDi, [ ESi * 4 + EBx - 4 ]
                Mov EBx, Data.ZBuffer
                Mov EDx, Where_X
                LEA ESi, [ ESi * 4 + EBx - 4 ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := Trunc( 1.0 / Where_V ) }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EBx, Check_Z
               { My_Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov Ax, word ptr Where.Red + 2
                Mov [ ESi ], EBx
                Mov My_Pixel.Red, Al
               { My_Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov Bx, word ptr Where.Blue + 2
               { My_Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov Ax, word ptr Where.Green + 2
                Mov My_Pixel.Blue, Bl
                Mov My_Pixel.Green, Al
               { Internal_Blend_Color( Area^[ MOffset ], My_Pixel ) }
                MovZX EAx, My_Pixel.Alpha
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Pixel
                Mov [ EDi ], EAx
                Jmp @Skip1
                @Skip:
                PushAD
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                PopAD
                @Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Green
                Add EDi, 4
                Add Where.Green, EAx
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, Word_Type( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Right_Pixel.Red - Left_Pixel.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Right_Pixel.Blue - Left_Pixel.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Right_Pixel.Green - Left_Pixel.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D0
                Add R2, R1, R7, LSL #2
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* My_Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR R1, Where.Red
               (* My_Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR R2, Where.Blue
               (* My_Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR R3, Where.Green
                LSR R1, R1, Shift_Value
                LSR R2, R2, Shift_Value
                LSR R3, R3, Shift_Value
                StRB R1, My_Pixel.Red
                StRB R2, My_Pixel.Blue
                StRB R3, My_Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) *)
                LdR R1, Data.Area
                LdRB R4, My_Pixel.Alpha
                Add R2, R1, R7, LSL #2
                Cmp R4, #0
                BEq .LSkip
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, My_Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, My_Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, My_Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, My_Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Inc( Where.Red, Delta.Red ) *)
                LdR R0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR R1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR R2, Where.Green
                LdR R3, Delta.Red
                LdR R4, Delta.Blue
                LdR R5, Delta.Green
                Add R0, R0, R3
                Add R1, R1, R4
                Add R2, R2, R5
                StR R0, Where.Red
                StR R1, Where.Blue
                StR R2, Where.Green
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            My_Pixel.Red := byte( Where.Red shr Shift_Value );
                            My_Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            My_Pixel.Green := byte( Where.Green shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                Sub X7, X7, #1
                LdR D7, Hold1
                LdR D8, Where_V
                LdR D9, Delta_V
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D7, D8
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* My_Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR W1, Where.Red
               (* My_Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR W2, Where.Blue
               (* My_Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR W3, Where.Green
                LSR W1, W1, Shift_Value
                LSR W2, W2, Shift_Value
                LSR W3, W3, Shift_Value
                StRB W1, My_Pixel.Red
                StRB W2, My_Pixel.Blue
                StRB W3, My_Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) *)
                LdRB W4, My_Pixel.Alpha
                Add X2, X11, X7, LSL #2
                CBZ W4, .LSkip
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, My_Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, My_Pixel           (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, My_Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, My_Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, My_Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               {$IfDef Faster5}
               (* Where := Where + Delta ) *)
                LdR Q0, Where
                LdR Q1, Delta
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$IfDef Neon}
                Add V0.4S, V0.4S, V1.4S
               {$Else}
                .Long 0x4EA18400  (* Add V0.4S,V0.4S,V1.4S *)
               {$EndIf}
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
                StR Q0, Where
               {$Else}
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Inc( Where.Red, Delta.Red ) *)
                LdR W0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR W1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR W2, Where.Green
                LdR W3, Delta.Red
                LdR W4, Delta.Blue
                LdR W5, Delta.Green
                Add W0, W0, W3
                Add W1, W1, W4
                Add W2, W2, W5
                StR W0, Where.Red
                StR W1, Where.Blue
                StR W2, Where.Green
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
               {$EndIf}
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'W12',
                    'S0', 'S1', 'D0', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            My_Pixel.Red := byte( Where.Red shr Shift_Value );
                            My_Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            My_Pixel.Green := byte( Where.Green shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            TemporaryL := Trunc( Check_Z );
                            My_Pixel := Internal_Figure_Shade( Data.Color, Data.Far_Color, Abs( TemporaryL ) );
                            Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw Gouraud line.

    As previously defined.

***************************************)

    Procedure Draw_Gouraud_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Gouraud_Line';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_Color: Image_Element;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        Check_Z: Single;
        Amount,
        Calc_S,
        MOffset,
        Where_S,
        Delta_S,
        Where_X,
        My_X_Left,
        My_X_Right: LongInt;
        Pixel: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
              Exchange( Data.My_S_Left, Data.My_S_Right, SizeOf( Data.My_S_Left ) );
            End;
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 ) and ( Data.Color.Alpha <> 0 )
          then
            Begin
             { Now draw the scan line }
              Pixel.Alpha := Data.Color.Alpha;
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Where_S is a fixed point value }
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
             { Delta_S is a fixed point value }
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_S := Where_S - ( Delta_S * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
               { Repeat }
                MovSXD RBx, MOffset
                Mov RSi, Data.ZBuffer
                Mov RDi, Data.Area
                MovSD Xmm4, Where_V
                MovSD Xmm5, Delta_V
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                MovSD Xmm6, Hold1
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                Mov R9d, Delta_S
                Mov R10d, Where_X
                Mov R11d, Data.Image_Width
                MovSXD R12, Amount
               {$IfDef Faster3}
                PMovZXBD Xmm7, Data.Color
               {$EndIf}
                ClD
                @Repeat1:
               { If Where_X > 0 then }
                Test R10d, R10d
                JLE @Over
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm0, Xmm6, Xmm4
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm1, Xmm0
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComiSS Xmm1, [ RSi ]
                JNBE @Over
               { Calc_S := Where_S shr Shift_Value } {16}
                MovZX EBx, word ptr Where_S + 2
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm1
               {$IfDef Prefetch}
                PrefetchW [ RDi ]
               {$EndIf}
               {$IfDef Faster3}
               { Pixel.Red := ( Data.Color.Red * Calc_S ) shr 8 }
               { Pixel.Blue := ( Data.Color.Blue * Calc_S ) shr 8 }
               { Pixel.Green := ( Data.Color.Green * Calc_S ) shr 8 }
                MovD Xmm0, EBx
                PShufD Xmm0, Xmm0, 0
                PMulLD Xmm0, Xmm7
                PExtrB Pixel.Blue, Xmm0, Blue_Offset
                PExtrB Pixel.Green, Xmm0, Green_Offset
                PExtrB Pixel.Red, Xmm0, Red_Offset
               {$Else}
               { Pixel.Red := ( Color.Red * Calc_S ) shr 8 }
                MovZX EAx, Data.Color.Red
                Mul Bx
                Mov Pixel.Red, Ah
               { Pixel.Blue := ( Color.Blue * Calc_S ) shr 8 }
                MovZX EAx, Data.Color.Blue
                Mul Bx
                Mov Pixel.Blue, Ah
               { Pixel.Green := ( Color.Green * Calc_S ) shr 8 }
                MovZX EAx, Data.Color.Green
                Mul Bx
                Mov Pixel.Green, Ah
               {$EndIf} {Faster3}
               { Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) }
                MovZX RCx, Pixel.Alpha
                Cmp Cl, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ RDi ], EAx
                Jmp @Over
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, Pixel
                PMovZXBW Xmm2, [ RDi ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ RDi ], Xmm0
               {$Else}
               { Blend_Source := Source.Alpha }
                Mov EBx, $100
               { Destination.Alpha := Source.Alpha }
                Mov [ RDi ].Image_Element.Alpha, Cl
                Sub EBx, ECx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Over:
               { Inc( MOffset ) }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
               { Inc( Where_X ) }
                Inc R10d
               { Inc( Where_S, Delta_S ) }
                Add Where_S, R9d
               { Where_V := Where_V + Delta_V }
                AddSD Xmm4, Xmm5
               { Dec( Amount ) }
                Dec R12
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp R10d, R11d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm4
                Mov Where_X, R10d
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Amount := Succ( My_X_Right - My_X_Left );
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              Where_V := My_V_Left;
              MOffset := Data.My_Index + My_X_Left;
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
              Asm
               {$IfDef Faster}
               { If Where_X < 0 then }
                Cmp Where_X, 0
                JGE !Skip3
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Where_V
               { Dec( MOffset, Where_X ) }
                Mov EAx, Where_X
                FLd Delta_V
                Sub MOffset, EAx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EAx
                FSub
               { Where_S := Where_S - ( Delta_S * Where_X ) }
                IMul dword ptr Delta_S
                FStP Where_V
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where_S, EAx
                !Skip3:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov EAx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd Where_V
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EDx, Check_Z
                Mov [ ESi ], EDx
               { Calc_S := Where_S shr Shift_Value } {16}
                Mov EBx, Where_S
                ShR EBx, 16
               { Pixel.Red := ( Color.Red * Calc_S ) shr 8 }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Color.Red
                Mul Bx
                Mov Pixel.Image_ELement.Red, Ah
               { Pixel.Blue := ( Color.Blue * Calc_S ) shr 8 }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Color.Blue
                Mul Bx
                Mov Pixel.Image_Element.Blue, Ah
               { Pixel.Green := ( Color.Green * Calc_S ) shr 8 }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Color.Green
                Mul Bx
                Mov Pixel.Image_Element.Green, Ah
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                MovZX EAx, byte ptr Pixel.Image_Element.Alpha
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp !Skip1
                !Skip:
                PushAD
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov ESi, EBx
                Mov Al, Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Red
                Mul Si
                Add Bx, Ax
                Mov Al, Pixel.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Blue
                Mul Si
                Add Bx, Ax
                Mov Al, Pixel.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Green
                Mul Si
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                PopAD
                !Skip1:
               { Inc( Where_S, Delta_S ) }
                Mov EAx, Delta_S
               { Inc( Where_X ) }
                Inc dword ptr Where_X
                Add Where_S, EAx
               { Inc( MOffset ) }
                Add EDi, 4
                Add ESi, 4
               { Dec( Amount ) }
                Dec dword ptr Amount
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Left
               { Where_S := Trunc( Data.My_S_Left * Shift_Control ) }
                FLd Data.My_S_Left
                FIMul Shift_Control
                Mov EBx, My_X_Right
                FIStP Where_S
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Sub EBx, EAx
               { Where_V := My_V_Left }
                FLd My_V_Left
                FSt Where_V
                Inc EBx
                FSub
                Mov Amount, EBx
                FIDiv Amount
               { MOffset := Data.My_Index + My_X_Left }
                Add EAx, Data.My_Index
                FStP Delta_V
               { Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control ) }
                Fld Data.My_S_Right
                FSub Data.My_S_Left
                FIDiv Amount
                Mov MOffset, EAx
                FIMul Shift_Control
                FIStP Delta_S
               {$IfDef Faster}
               { If Where_X < 0 then }
                Cmp Where_X, 0
                JGE @Skip3
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Where_V
               { Dec( MOffset, Where_X ) }
                Mov EAx, Where_X
                FLd Delta_V
                Sub MOffset, EAx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EAx
                FSub
               { Where_S := Where_S - ( Delta_S * Where_X ) }
                IMul Delta_S
                FStP Where_V
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where_S, EAx
                @Skip3:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Mov EAx, Where_X
                LEA EDi, [ ESi * 4 + EBx - 4 ]
                Mov EBx, Data.ZBuffer
                FLd Where_V
                LEA ESi, [ ESi * 4 + EBx - 4 ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EDx, Check_Z
                Mov [ ESi ], EDx
               { Calc_S := Where_S shr Shift_Value } {16}
                Mov Bx, word ptr Where_S + 2
               { Pixel.Red := ( Color.Red * Calc_S ) shr 8 }
                MovZX EAx, Data.Color.Red
                Mul Bx
                Mov Pixel.Red, Ah
               { Pixel.Blue := ( Color.Blue * Calc_S ) shr 8 }
                MovZX EAx, Data.Color.Blue
                Mul Bx
                Mov Pixel.Blue, Ah
               { Pixel.Green := ( Color.Green * Calc_S ) shr 8 }
                MovZX EAx, Data.Color.Green
                Mul Bx
                Mov Pixel.Green, Ah
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                MovZX EAx, Pixel.Alpha
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp @Skip1
                @Skip:
                PushAD
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                PopAD
                @Skip1:
               { Inc( Where_S, Delta_S ) }
                Mov EAx, Delta_S
               { Inc( Where_X ) }
                Inc Where_X
                Add Where_S, EAx
               { Inc( MOffset ) }
                Add EDi, 4
                Add ESi, 4
               { Dec( Amount ) }
                Dec Amount
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Where_S is a fixed point value }
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Delta_S is a fixed point value }
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_S := Where_S - ( Delta_S * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D0
                Add R2, R1, R7, LSL #2
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* Calc_S := byte( Where_S shr Shift_Value ) *)
                LdR R0, Where_S
                LSR R0, R0, Shift_Value
                And R0, R0, #0xFF
               (* Pixel.Red := byte( ( Data.Color.Red * Calc_S ) shr 8 ) *)
                LdRB R1, Data.Color.Red
               (* Pixel.Blue := byte( ( Data.Color.Blue * Calc_S ) shr 8 ) *)
                LdRB R2, Data.Color.Blue
               (* Pixel.Green := byte( ( Data.Color.Green * Calc_S ) shr 8 ) *)
                LdRB R3, Data.Color.Green
                Mul R1, R1, R0
                Mul R2, R2, R0
                Mul R3, R3, R0
                LSR R1, R1, #8
                LSR R2, R2, #8
                LSR R3, R3, #8
                StRB R1, Pixel.Red
                StRB R2, Pixel.Blue
                StRB R3, Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) *)
                LdRB R4, Pixel.Alpha
                LdR R1, Data.Area
                Cmp R4, #0
                BEq .LSkip
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* Inc( Where_S, Delta_S ) *)
                LdR R0, Where_S
                LdR R1, Delta_S
               (* Inc( Where_X ) *)
                Add R9, R9, #1
                Add R0, R0, R1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
                StR R0, Where_S
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Calc_S := byte( Where_S shr Shift_Value );
                            Pixel.Red := byte( ( Data.Color.Red * Calc_S ) shr 8 );
                            Pixel.Blue := byte( ( Data.Color.Blue * Calc_S ) shr 8 );
                            Pixel.Green := byte( ( Data.Color.Green * Calc_S ) shr 8 );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where_S, Delta_S );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Color := Data.Color;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                LdR D7, Hold1
                LdR D8, Where_V
                LdR D9, Delta_V
                Sub X7, X7, #1
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
                LdR W13, Delta_S
                LdR W14, Where_S
                LdRB W15, Local_Color.Red
                LdRB W16, Local_Color.Blue
                LdRB W17, Local_Color.Green
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D7, D8
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* Calc_S := byte( Where_S shr Shift_Value ) *)
                LSR W0, W14, Shift_Value
                And W0, W0, #0xFF
               (* Pixel.Red := byte( ( Data.Color.Red * Calc_S ) shr 8 ) *)
                Mul W1, W15, W0
               (* Pixel.Blue := byte( ( Data.Color.Blue * Calc_S ) shr 8 ) *)
                Mul W2, W16, W0
               (* Pixel.Green := byte( ( Data.Color.Green * Calc_S ) shr 8 ) *)
                Mul W3, W17, W0
                LSR W1, W1, #8
                LSR W2, W2, #8
                LSR W3, W3, #8
                StRB W1, Pixel.Red
                StRB W2, Pixel.Blue
                StRB W3, Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) *)
                LdRB W4, Pixel.Alpha
                CBZ W4, .LSkip
                Add X2, X11, X7, LSL #2
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, Pixel              (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( Where_S, Delta_S ) *)
                Add W14, W14, W13
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'W12', 'W13',
                    'W14', 'W15', 'W16', 'W17', 'S0', 'S1', 'D0', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Calc_S := byte( Where_S shr Shift_Value );
                            Pixel.Red := byte( ( Data.Color.Red * Calc_S ) shr 8 );
                            Pixel.Blue := byte( ( Data.Color.Blue * Calc_S ) shr 8 );
                            Pixel.Green := byte( ( Data.Color.Green * Calc_S ) shr 8 );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where_S, Delta_S );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Where_S is a fixed point value }
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Delta_S is a fixed point value }
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_S := Where_S - ( Delta_S * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Calc_S := byte( Where_S shr Shift_Value );
                            Pixel := Internal_Calculate_Shade( Data.Color, Calc_S );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where_S, Delta_S );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw Gouraud line depth.

    As previously defined.

***************************************)

    Procedure Draw_Gouraud_Line_Depth( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Gouraud_Line_Depth';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf} {Intel32}
        Left_Pixel,
        Right_Pixel: Image_Element;
       {$Else}
        Calc_S,
        Where_S,
        Delta_S: LongInt;
       {$EndIf} {Optimize}
        Check_Z: Single;
        Amount,
        Where_X,
        MOffset,
        My_X_Left,
        My_X_Right,
        TemporaryL: LongInt;
        Pixel,
        My_Shade: Image_Element;
        Where,
        Delta: Integer_Color_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
              Exchange( Data.My_S_Left, Data.My_S_Right, SizeOf( Data.My_S_Left ) );
            End;
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 ) and ( Data.Color.Alpha <> 0 )
          then
            Begin
             { Now draw the scan line }
              Pixel.Alpha := Data.Color.Alpha;
              Where.Alpha := Data.Color.Alpha;
              Delta.Alpha := 0;
             {$IfDef Optimize}
             {$IfDef AMD64}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              Local_Shift_Control := Shift_Control;
              TemporaryL := Trunc( Abs( Data.My_S_Left ) );
              My_Shade := Internal_Calculate_Shade( Data.Color, Byte( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
              TemporaryL := Trunc( Abs( Data.My_S_Right ) );
              My_Shade := Internal_Calculate_Shade( Data.Color, Byte( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Local_Shift_Control;
              Where.Blue := Left_Pixel.Blue * Local_Shift_Control;
              Where.Green := Left_Pixel.Green * Local_Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Local_Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Local_Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Local_Shift_Control ) div Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
              Hold1 := 1.0;
              Asm
               { Repeat }
                MovSXD RSi, MOffset
                Mov EDx, Where_X
                Mov RAx, Data.Area
                Dec RSi
                LEA RDx, [ EDx ]
                Mov RBx, Data.ZBuffer
                LEA RDi, [ RSi * 4 + RAx ]
                MovSXD RCx, Amount
                LEA RSi, [ RSi * 4 + RBx ]
                MovSD Xmm4, Where_V
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                MovDQU Xmm5, Where
                MovDQU Xmm6, Delta
                MovSD Xmm7, Delta_V
                MovSD Xmm8, Hold1
                Mov R9d, Data.Image_Width
                ClD
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Over
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm1, Xmm8, Xmm4
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm1
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm0, [ RSi ]
                JNBE @Over
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm0
               {$IfDef PreFetch}
                PreFetchW [ RDi ]
               {$EndIf}
               { Pixel.Red := Where.Red shr Shift_Value } {16}
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                PExtrB Pixel.Blue, Xmm5, Blue_Offset + 1
                PExtrB Pixel.Green, Xmm5, Green_Offset + 1
                PExtrB Pixel.Red, Xmm5, Red_Offset + 1
               { Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) }
                MovZX EAx, Pixel.Alpha
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ RDi ], EAx
                Jmp @Over
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, Pixel
                PMovZXBW Xmm2, [ RDi ]
                Sub EBx, EAx
                MovD Xmm1, EAx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ RDi ], Xmm0
               {$Else}
                Push RCx
                Push RDx
               { Blend_Source := Source.Alpha }
                Mov RCx, RAx
                Mov EBx, $100
               { Destination.Alpha := Source.Alpha }
                Mov [ RDi ].Image_Element.Alpha, Cl
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
                Pop RDx
                Pop RCx
               {$EndIf} {Faster2}
                @Over:
               { Inc( MOffset ) }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where := Where + Delta }
                PAddD Xmm5, Xmm6
               { Inc( Where_X ) }
                Inc EDx
               { Where_V := Where_V + Delta_V }
                AddSD Xmm4, Xmm7
                MovDQU Where, Xmm5
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, R9d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm4
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0',
                    'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              TemporaryL := Trunc( Abs( Data.My_S_Left ) );
              My_Shade := Internal_Calculate_Shade( Data.Color, Byte( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
              TemporaryL := Trunc( Abs( Data.My_S_Right ) );
              My_Shade := Internal_Calculate_Shade( Data.Color, Byte( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
              Asm
                FLd Where_V
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Red
                ShR EAx, 16
                Mov [ ESi ], EBx
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Blue
                ShR EBx, 16
                Mov Pixel.Image_Element.Red, Al
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Green
                ShR EAx, 16
                Mov Pixel.Image_Element.Blue, Bl
                Mov Pixel.Image_Element.Green, Al
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                MovZX EAx, byte ptr Pixel.Image_Element.Alpha
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp !Skip1
                !Skip:
                PushAD
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov ESi, EBx
                Mov Al, Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Red
                Mul Si
                Add Bx, Ax
                Mov Al, Pixel.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Blue
                Mul Si
                Add Bx, Ax
                Mov Al, Pixel.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                MovZX Ax, byte ptr [ EDi ].Image_Element.Green
                Mul Si
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                PopAD
                !Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Integer_Color_Array.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Integer_Color_Array.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Integer_Color_Array.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Integer_Color_Array.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Integer_Color_Array.Green
                Add EDi, 4
                Add Where.Integer_Color_Array.Green, EAx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
                Mov EBx, My_X_Left
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EDx, My_X_Right
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Sub EDx, EBx
               { Where_V := My_V_Left }
                FLd My_V_Left
                Inc EDx
                FSt Where_V
                Mov Amount, EDx
                FSub
               { MOffset := Data.My_Index + My_X_Left }
                Add EBx, Data.My_Index
                FIDiv Amount
                Mov MOffset, EBx
                FStP Delta_V
               { My_Shade := Internal_Calculate_Shade( Color, Trunc( Data.My_S_Left ) ) }
                FLd Data.My_S_Left
                FIStP TemporaryL
                Mov My_Shade.Alpha, $FF
                FWait
                Mov ECx, TemporaryL
                MovZX EAx, Data.Color.Red
                Mul ECx
                Mov My_Shade.Red, Ah
                MovZX EAx, Data.Color.Blue
                Mul ECx
                Mov My_Shade.Blue, Ah
                MovZX EAx, Data.Color.Green
               { Left_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Trunc( Abs( 1.0 / My_V_Left ) ) ) }
                FLd1
                Mul ECx
                FDiv My_V_Left
                Mov My_Shade.Green, Ah
                FABS
                Mov Left_Pixel.Alpha, $FF
                FIStP TemporaryL
                Mov ECx, $7FFFFFFF
                FWait
                Mov EBx, ECx
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                MovZX EAx, My_Shade.Red
                Mov EDi, EDx
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                MovZX EAx, My_Shade.Blue
                Mov EDi, EDx
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                MovZX EAx, My_Shade.Green
                Mov EDi, EDx
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Green, Al
               { My_Shade := Internal_Calculate_Shade( Color, Trunc( Data.My_S_Right ) ) }
                FLd Data.My_S_Right
                FIStP TemporaryL
                Mov My_Shade.Alpha, $FF
                FWait
                Mov ECx, TemporaryL
                MovZX EAx, Data.Color.Red
                Mul ECx
                Mov My_Shade.Red, Ah
                MovZX EAx, Data.Color.Blue
                Mul ECx
                Mov My_Shade.Blue, Ah
                MovZX EAx, Data.Color.Green
               { Right_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Trunc( Abs( 1.0 / My_V_Right ) ) ) }
                FLd1
                Mul ECx
                FDiv My_V_Right
                Mov My_Shade.Green, Ah
                FABS
                Mov Right_Pixel.Alpha, $FF
                FIStP TemporaryL
                Mov ECx, $7FFFFFFF
                FWait
                Mov EBx, ECx
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                MovZX EAx, My_Shade.Red
                Mov EDi, EDx
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                MovZX EAx, My_Shade.Blue
                Mov EDi, EDx
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                MovZX EAx, My_Shade.Green
                Mov EDi, EDx
                IMul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                FLd Where_V
                Mov Right_Pixel.Green, Al
               { Where.Red := Left_Pixel.Red * Shift_Control }
                Mov ECx, Shift_Control
                MovZX EAx, Left_Pixel.Red
                Mul ECx
                Mov Where.Red, EAx
               { Where.Blue := Left_Pixel.Blue * Shift_Control }
                MovZX EAx, Left_Pixel.Blue
                Mul ECx
                Mov Where.Blue, EAx
               { Where.Green := Left_Pixel.Green * Shift_Control }
                MovZX EAx, Left_Pixel.Green
                Mul ECx
               { Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Red
                Mov Where.Green, EAx
                MovZX EAx, Right_Pixel.Red
                Sub EAx, EBx
                IMul Shift_Control
                IDiv Amount
               { Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Blue
                Mov Delta.Red, EAx
                MovZX EAx, Right_Pixel.Blue
                Sub EAx, EBx
                IMul Shift_Control
                IDiv Amount
               { Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Green
                Mov Delta.Blue, EAx
                MovZX EAx, Right_Pixel.Green
                Sub EAx, EBx
                IMul Shift_Control
                IDiv Amount
                Mov Delta.Green, EAx
               {$IfDef Faster}
               { If Where_X < 0 then }
                Cmp Where_X, 0
                JGE @Skip2
                Mov EBx, Where_X
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Dec( MOffset, Where_X ) }
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Green, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov Ax, word ptr Where.Red + 2
                Mov [ ESi ], EBx
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov Bx, word ptr Where.Blue + 2
                Mov Pixel.Red, Al
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov Ax, word ptr Where.Green + 2
                Mov Pixel.Blue, Bl
                Mov Pixel.Green, Al
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                MovZX EAx, Pixel.Alpha
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp @Skip1
                @Skip:
                PushAD
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                PopAD
                @Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Green
                Add EDi, 4
                Add Where.Green, EAx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              TemporaryL := Trunc( Abs( Data.My_S_Left ) );
              My_Shade := Internal_Calculate_Shade( Data.Color, Byte( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
              TemporaryL := Trunc( Abs( Data.My_S_Right ) );
              My_Shade := Internal_Calculate_Shade( Data.Color, Byte( TemporaryL ) );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D0
                Add R2, R1, R7, LSL #2
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR R1, Where.Red
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR R2, Where.Blue
               (* Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR R3, Where.Green
                LSR R1, R1, Shift_Value
                LSR R2, R2, Shift_Value
                LSR R3, R3, Shift_Value
                StRB R1, Pixel.Red
                StRB R2, Pixel.Blue
                StRB R3, Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) *)
                LdRB R4, Pixel.Alpha
                LdR R1, Data.Area
                Cmp R4, #0
                BEq .LSkip
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                LdR R0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR R1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR R2, Where.Green
                LdR R3, Delta.Red
                LdR R4, Delta.Blue
                LdR R5, Delta.Green
                Add R0, R0, R3
                Add R1, R1, R4
                Add R2, R2, R5
                StR R0, Where.Red
                StR R1, Where.Blue
                StR R2, Where.Green
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                LdR R0, Data.Image_Width
                BLE .LOut
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                LdR D7, Hold1
                LdR D8, Where_V
                LdR D9, Delta_V
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
                Sub X7, X7, #1
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D7, D8
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR W1, Where.Red
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR W2, Where.Blue
               (* Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR W3, Where.Green
                LSR W1, W1, Shift_Value
                LSR W2, W2, Shift_Value
                LSR W3, W3, Shift_Value
                StRB W1, Pixel.Red
                StRB W2, Pixel.Blue
                StRB W3, Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) *)
                LdRB W4, Pixel.Alpha
                CBZ W4, .LSkip
                Add X2, X11, X7, LSL #2
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, Pixel              (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               {$IfDef Faster5}
               (* Where := Where + Delta *)
                LdR Q0, Where
                LdR Q1, Delta
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$IfDef Neon}
                Add V0.4S, V0.4S, V1.4S
               {$Else}
                .Long 0x4EA18400  (* Add V0.4S,V0.4S,V1.4S *)
               {$EndIf}
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
                StR Q0, Where
               {$Else}
               (* Inc( Where.Red, Delta.Red ) *)
                LdR W0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR W1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR W2, Where.Green
                LdR W3, Delta.Red
                LdR W4, Delta.Blue
                LdR W5, Delta.Green
                Add W0, W0, W3
                Add W1, W1, W4
                Add W2, W2, W5
                StR W0, Where.Red
                StR W1, Where.Blue
                StR W2, Where.Green
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$EndIf}
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11',
                    'W12', 'S0', 'S1', 'D0', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Where_S is a fixed point value }
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Delta_S is a fixed point value }
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where_S := Where_S - ( Delta_S * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Calc_S := byte( Where_S shr Shift_Value );
                            My_Shade := Internal_Calculate_Shade( Data.Color, Calc_S );
                            TemporaryL := Trunc( ABS( Check_Z ) );
                            Pixel := Internal_Figure_Shade( My_Shade, Data.Far_Color, Word_Type( TemporaryL ) );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where_S, Delta_S );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw gouraud color line.

    As previously defined.

***************************************)

    Procedure Draw_Gouraud_Color_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Gouraud_Color_Line';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$Else}
        Calc_Red,
        Calc_Blue,
        Calc_Green: LongInt;
       {$EndIf} {Optimize}
        Where,
        Delta: Integer_Color_Array;
        Check_Z: Single;
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right: LongInt;
        Pixel: Image_Element;
        Pixel2: LongInt absolute Pixel;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Now draw the scan line }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
              Exchange( Data.My_Left_Color, Data.My_Right_Color, SizeOf( Data.My_Left_Color ) );
            End;
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
          then
            Begin
              Pixel.Alpha := $FF;
              Delta.Alpha := 0;
              Where.Alpha := 0;
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Local_Shift_Control := Shift_Control;
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Local_Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Local_Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Local_Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) *
                                  Local_Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) *
                                   Local_Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) *
                                    Local_Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
               { Repeat }
                MovSXD RSi, MOffset
                MovSD Xmm2, Where_V
                Mov RAx, Data.Area
                Dec RSi
                MovSXD RDx, Where_X
                Mov RBx, Data.ZBuffer
                LEA RDi, [ RSi * 4 + RAx ]
                MovSXD RCx, Amount
                LEA RSi, [ RSi * 4 + RBx ]
                MovDQU Xmm3, Delta
                MovDQU Xmm4, Where
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                MovSD Xmm6, Delta_V
                MovSD Xmm7, Hold1
                Mov R8d, Data.Image_Width
                ClD
                @Repeat1:
               { If Where_X > 0 then }
                Test RDx, RDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm5, Xmm7, Xmm2
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm5
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm0, [ RSi ]
                JNBE @Skip1
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm0
               { Pixel.Red := Where.Red shr Shift_Value } {16}
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                PExtrB [ RDi ].Image_Element.Blue, Xmm4, Blue_Offset + 1
                PExtrB [ RDi ].Image_Element.Green, Xmm4, Green_Offset + 1
                PExtrB [ RDi ].Image_Element.Red, Xmm4, Red_Offset + 1
               { Pixel.Alpha := $FF }
                Mov [ RDi ].Image_Element.Alpha, $FF
               { Data.Area^[ MOffset ] := Pixel }
                @Skip1:
               { Inc( MOffset ) }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where := Where + Delta }
                PAddD Xmm4, Xmm3
               { Inc( Where_X ) }
                Inc EDx
               { Where_V := Where_V + Delta_V }
                AddSD Xmm2, Xmm6
                MovDQU Where, Xmm4
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, R8d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm2
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
                    'Xmm0', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
                FLd Where_V
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Red
                ShR EAx, 16
               { ZBuffer^[ MOffset ] := Check_Z }
                Mov [ ESi ], EBx
               { Pixel.Alpha := $FF }
                Mov [ EDi ].Image_Element.Alpha, $FF
                Mov [ EDi ].Image_Element.Red, Al
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Blue
                ShR EBx, 16
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Green
                ShR EAx, 16
                Mov [ EDi ].Image_Element.Blue, Bl
                Mov [ EDi ].Image_Element.Green, Al
               { Area^[ MOffset ] := Pixel }
                !Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Integer_Color_Array.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Integer_Color_Array.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Integer_Color_Array.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Integer_Color_Array.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Integer_Color_Array.Green
                Add EDi, 4
                Add Where.Integer_Color_Array.Green, EAx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Left
                Mov EBx, My_X_Right
                Sub EBx, EAx
               { MOffset := Data.My_Index + My_X_Left }
                Add EAx, Data.My_Index
                Inc EBx
                Mov MOffset, EAx
                Mov Amount, EBx
               { Where.Red := My_Left_Color.Red * Shift_Control }
                Mov EAx, Data.My_Left_Color.Red
                Mov EBx, Shift_Control
                IMul EBx
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Mov Where.Red, EAx
               { Where.Blue := My_Left_Color.Blue * Shift_Control }
                Mov EAx, Data.My_Left_Color.Blue
               { Where_V := My_V_Left }
                FLd My_V_Left
                FSt Where_V
                IMul EBx
                FSub
                Mov Where.Blue, EAx
               { Where.Green := My_Left_Color.Green * Shift_Control }
                Mov EAx, Data.My_Left_Color.Green
                FIDiv Amount
                IMul EBx
                FStP Delta_V
                Mov Where.Green, EAx
               { Delta.Red := Trunc( ( ( My_Right_Color.Red - My_Left_Color.Red ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Red
                Mov ECx, Amount
                Sub EAx, Data.My_Left_Color.Red
                IMul EBx
                IDiv ECx
                Mov Delta.Red, EAx
               { Delta.Blue := Trunc( ( ( My_Right_Color.Blue - My_Left_Color.Blue ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Blue
                Sub EAx, Data.My_Left_Color.Blue
                IMul EBx
                IDiv ECx
                Mov Delta.Blue, EAx
               { Delta.Green := Trunc( ( ( My_Right_Color.Green - My_Left_Color.Green ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Green
                Sub EAx, Data.My_Left_Color.Green
                IMul EBx
                IDiv ECx
               { Start of next part }
                FLd Where_V
                Mov Delta.Green, EAx
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Inc( MOffset, -Where_X ) }
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Green, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov Ax, word ptr Where.Red + 2
               { ZBuffer^[ MOffset ] := Check_Z }
                Mov [ ESi ], EBx
               { Pixel.Alpha := $FF }
                Mov [ EDi ].Image_Element.Alpha, $FF
                Mov [ EDi ].Image_Element.Red, Al
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov Bx, word ptr Where.Blue + 2
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov Ax, word ptr Where.Green + 2
                Mov [ EDi ].Image_Element.Blue, Bl
                Mov [ EDi ].Image_Element.Green, Al
               { Area^[ MOffset ] := My_Pixel }
                @Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Green
                Add EDi, 4
                Add Where.Green, EAx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R4, Where.Red
                LdR R5, Where.Blue
                LdR R6, Where.Green
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D0
                Add R2, R1, R7, LSL #2
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LSR R1, R4, Shift_Value
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LSR R2, R5, Shift_Value
               (* Pixel.Green := byte ( Where.Green shr Shift_Value ) *)
                LSR R3, R6, Shift_Value
                StRB R1, Pixel.Red
                StRB R2, Pixel.Blue
                StRB R3, Pixel.Green
               (* Data.Area^[ MOffset ] := Image_Element( Pixel ) *)
                LdR R1, Data.Area
                LdR R0, Pixel
                StR R0, [ R1, R7, LSL #2 ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                LdR R0, Delta.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR R1, Delta.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR R2, Delta.Green
                Add R4, R4, R0
                Add R5, R5, R1
                Add R6, R6, R2
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Data.Area^[ MOffset ] := Image_Element( Pixel );
                          End;
                    End;
                Where_V := Where_V + Delta_V;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdR W4, Where.Red
                LdR W5, Where.Blue
                LdR W6, Where.Green
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                LdR D2, Hold1
                LdR D3, Where_V
                LdR D4, Delta_V
                Sub X7, X7, #1
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
                LdR W13, Delta.Red
                LdR W14, Delta.Blue
                LdR W15, Delta.Green
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LSR W1, W4, Shift_Value
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LSR W2, W5, Shift_Value
               (* Pixel.Green := byte ( Where.Green shr Shift_Value ) *)
                LSR W3, W6, Shift_Value
                StRB W1, Pixel.Red
                StRB W2, Pixel.Blue
                StRB W3, Pixel.Green
               (* Data.Area^[ MOffset ] := Image_Element( Pixel ) *)
                LdR W0, Pixel
                StR W0, [ X11, X7, LSL #2 ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                Add W4, W4, W13
               (* Inc( Where.Blue, Delta.Blue ) *)
                Add W5, W5, W14
               (* Inc( Where.Green, Delta.Green ) *)
                Add W6, W6, W15
               (* Where_V := Where_V + Delta_V *)
                FAdd D3, D3, D4
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10',
                    'X11', 'W12', 'W13', 'W14', 'W15', 'S0', 'S1', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Data.Area^[ MOffset ] := Image_Element( Pixel );
                          End;
                    End;
                Where_V := Where_V + Delta_V;
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Calc_Red := byte( Where.Red shr Shift_Value );
                            Calc_Blue := byte( Where.Blue shr Shift_Value );
                            Calc_Green := byte( Where.Green shr Shift_Value );
                            Pixel2 := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green, 255 );
                            Data.Area^[ MOffset ] := Pixel;
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw gouraud color line depth.

    As previously defined.

*************************************************)

    Procedure Draw_Gouraud_Color_Line_Depth( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Gouraud_Color_Line_Depth';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
       {$EndIf}
        Left_Pixel,
        Left_Color,
        Right_Pixel,
        Right_Color: Image_Element;
       {$EndIf} {Optimize}
        Where,
        Delta: Integer_Color_Array;
        Check_Z: Single;
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right,
        TemporaryL: LongInt;
        My_Pixel: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sizes if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
              Exchange( Data.My_Left_Color, Data.My_Right_Color, SizeOf( Data.My_Left_Color ) );
            End;
       { Now draw the scan line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
          then
            Begin
              My_Pixel.Alpha := $FF;
              Where.Alpha := 0;
              Delta.Alpha := 0;
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Local_Shift_Control := Shift_Control;
              MOffset := Data.My_Index + My_X_Left;
              Amount := Succ( My_X_Right - My_X_Left );
              Where_V := My_V_Left;
             { Determine the shade color }
              Left_Color.Alpha := $FF;
              Left_Color.Red := byte( Data.My_Left_Color.Red );
              Left_Color.Blue := byte( Data.My_Left_Color.Blue );
              Left_Color.Green := byte( Data.My_Left_Color.Green );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Word_Type( TemporaryL ) );
              Right_Color.Alpha := $FF;
              Right_Color.Red := byte( Data.My_Right_Color.Red );
              Right_Color.Blue := byte( Data.My_Right_Color.Blue );
              Right_Color.Green := byte( Data.My_Right_Color.Green );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Local_Shift_Control;
              Where.Blue := Left_Pixel.Blue * Local_Shift_Control;
              Where.Green := Left_Pixel.Green * Local_Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Local_Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Local_Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Local_Shift_Control ) div Amount;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
                MovSD Xmm2, Where_V
               { Repeat }
                MovSXD RSi, MOffset
                Mov RAx, Data.Area
                Dec RSi
                MovSXD RDx, Where_X
                Mov RBx, Data.ZBuffer
                LEA RDi, [ RSi * 4 + RAx ]
                MovSXD RCx, Amount
                LEA RSi, [ RSi * 4 + RBx ]
                MovSD Xmm3, Delta_V
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                MovDQU Xmm4, Delta
                MovDQU Xmm5, Where
                MovSD Xmm6, Hold1
                Mov R8d, Data.Image_Width
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm1, Xmm6, Xmm2
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm1
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm0, [ RSi ]
                JNBE @Skip1
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm0
               { Data.Area^[ MOffset ].Red := Where.Red shr Shift_Value } {16}
               { Data.Area^[ MOffset ].Blue := Where.Blue shr Shift_Value } {16}
               { Data.Area^[ MOffset ].Green := Where.Green shr Shift_Value } {16}
                PExtrB [ RDi ].Image_Element.Blue, Xmm5, Blue_Offset + 1
                PExtrB [ RDi ].Image_Element.Green, Xmm5, Green_Offset + 1
                PExtrB [ RDi ].Image_Element.Red, Xmm5, Red_Offset + 1
               { Data.Area^.[ MOffset ].Alpha := $FF }
                Mov [ RDi ].Image_Element.Alpha, $FF
                @Skip1:
               { Inc( MOffset ) }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where := Where + Delta }
                PAddD Xmm5, Xmm4
               { Inc( Where_X ) }
                Inc EDx
               { Where_V := Where_V + Delta_V }
                AddSD Xmm2, Xmm3
                MovDQU Where, Xmm5
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, R8d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm2
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              MOffset := Data.My_Index + My_X_Left;
              Amount := Succ( My_X_Right - My_X_Left );
              Where_V := My_V_Left;
             { Determine the shade color }
              Left_Color.Alpha := $FF;
              Left_Color.Red := byte( Data.My_Left_Color.Red );
              Left_Color.Blue := byte( Data.My_Left_Color.Blue );
              Left_Color.Green := byte( Data.My_Left_Color.Green );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Word_Type( TemporaryL ) );
              Right_Color.Alpha := $FF;
              Right_Color.Red := byte( Data.My_Right_Color.Red );
              Right_Color.Blue := byte( Data.My_Right_Color.Blue );
              Right_Color.Green := byte( Data.My_Right_Color.Green );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
              Asm
                FLd Where_V
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE !Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Dec( MOffset, Where_X ) }
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Integer_Color_Array.Red
                IMul EBx
                Sub Where.Integer_Color_Array.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Integer_Color_Array.Blue
                IMul EBx
                Sub Where.Integer_Color_Array.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Integer_Color_Array.Green
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Integer_Color_Array.Green, EAx
                !Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
                FWait
                Mov EBx, Check_Z
               { Area^[ MOffset ].Red := Where.Red shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Red
               { ZBuffer^[ MOffset ] := Check_Z }
                Mov [ ESi ], EBx
                ShR EAx, 16
               { Area^[ MOffset ].Alpha := $FF }
                Mov [ EDi ].Image_Element.Alpha, $FF
                Mov [ EDi ].Image_Element.Red, Al
               { Area^[ MOffset ].Blue := Where.Blue shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Blue
               { Area^[ MOffset ].Green := Where.Green shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Green
                ShR EBx, 16
                ShR EAx, 16
                Mov [ EDi ].Image_Element.Blue, Bl
                Mov [ EDi ].Image_Element.Green, Al
                !Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Integer_Color_Array.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Integer_COlor_Array.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Integer_Color_Array.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Integer_Color_Array.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Integer_Color_Array.Green
                Add EDi, 4
                Add Where.Integer_Color_Array.Green, EAx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Left
                Mov EBx, My_X_Right
                Sub EBx, EAx
               { MOffset := Data.My_Index + My_X_Left }
                Add EAx, Data.My_Index
                Inc EBx
                Mov MOffset, EAx
                Mov Amount, EBx
               { Left_Color.Red := My_Left_Color.Red }
               { Left_Color.Blue := My_Left_Color.Blue }
               { Left_Color.Green := My_Left_Color.Green }
               { Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Trunc( ABS( 1.0 / My_V_Left ) ) ) }
                FLd1
               { Where_V := My_V_Left }
                FLd My_V_Left
                FSt Where_V
                FDiv
                Mov ECx, $7FFFFFFF
                FABS
                Mov EBx, ECx
                FIStP TemporaryL
                FWait
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Left_Color.Red
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Red, Al
               { Where.Red := Left_Pixel.Red * Shift_Control }
                Mul Shift_Control
                Mov Where.Red, EAx
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Left_Color.Blue
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Blue, Al
               { Where.Blue := Left_Pixel.Blue * Shift_Control }
                Mul Shift_Control
                Mov Where.Blue, EAx
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Left_Color.Green
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Green, Al
               { Where.Green := Left_Pixel.Green * Shift_Control }
                Mul Shift_Control
                Mov Where.Green, EAx
               { Right_Color.Red := My_Right_Color.Red }
               { Right_Color.Blue := My_Right_Color.Blue }
               { Right_Color.Green := My_Right_Color.Green }
               { Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Trunc( ABS( 1.0 / My_V_Right ) ) ) }
                FLd1
                FDiv My_V_Right
                Mov ECx, $7FFFFFFF
                FABS
                Mov EBx, ECx
                FIStP TemporaryL
                FWait
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Right_Color.Red
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Right_Color.Blue
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Right_Color.Green
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
               { Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Red
                Mov Right_Pixel.Green, Al
                MovZX EAx, Right_Pixel.Red
                Sub EAx, EBx
                IMul Shift_Control
                IDiv Amount
               { Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Blue
                Mov Delta.Red, EAx
                MovZX EAx, Right_Pixel.Blue
                Sub EAx, EBx
                IMul Shift_Control
                IDiv Amount
               { Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Green
                Mov Delta.Blue, EAx
                MovZX EAx, Right_Pixel.Green
                Sub EAx, EBx
                IMul Shift_Control
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                IDiv Amount
                FSub My_V_Left
                FIDiv Amount
                Mov Delta.Green, EAx
                FStP Delta_V
               { Start of next part }
                FLd Where_V
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Dec( MOffset, Where_X ) }
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Green, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
                FWait
                Mov EBx, Check_Z
               { Area^[ MOffset ].Red := Where.Red shr Shift_Value } {16}
                Mov Ax, word ptr Where.Red + 2
               { ZBuffer^[ MOffset ] := Check_Z }
                Mov [ ESi ], EBx
               { Area^[ MOffset ].Alpha := $FF }
                Mov [ EDi ].Image_Element.Alpha, $FF
                Mov [ EDi ].Image_Element.Red, Al
               { Area^[ MOffset ].Blue := Where.Blue shr Shift_Value } {16}
                Mov Bx, word ptr Where.Blue + 2
               { Area^[ MOffset ].Green := Where.Green shr Shift_Value } {16}
                Mov Ax, word ptr Where.Green + 2
                Mov [ EDi ].Image_Element.Blue, Bl
                Mov [ EDi ].Image_Element.Green, Al
                @Skip1:
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Red
               { Inc( Where_X ) }
                Inc EDx
                Add Where.Red, EAx
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Blue
               { Inc( MOffset ) }
                Add ESi, 4
                Add Where.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Green
                Add EDi, 4
                Add Where.Green, EAx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              MOffset := Data.My_Index + My_X_Left;
              Amount := Succ( My_X_Right - My_X_Left );
              Where_V := My_V_Left;
             { Determine the shade color }
              Left_Color.Alpha := $FF;
              Left_Color.Red := byte( Data.My_Left_Color.Red );
              Left_Color.Blue := byte( Data.My_Left_Color.Blue );
              Left_Color.Green := byte( Data.My_Left_Color.Green );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Word_Type( TemporaryL ) );
              Right_Color.Alpha := $FF;
              Right_Color.Red := byte( Data.My_Right_Color.Red );
              Right_Color.Blue := byte( Data.My_Right_Color.Blue );
              Right_Color.Green := byte( Data.My_Right_Color.Green );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R4, Where.Red
                LdR R5, Where.Blue
                LdR R6, Where.Green
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D0
                Add R2, R1, R7, LSL #2
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* My_Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LSR R1, R4, Shift_Value
               (* My_Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LSR R2, R5, Shift_Value
               (* My_Pixel.Green := byte ( Where.Green shr Shift_Value ) *)
                LSR R3, R6, Shift_Value
                StRB R1, My_Pixel.Red
                StRB R2, My_Pixel.Blue
                StRB R3, My_Pixel.Green
               (* Data.Area^[ MOffset ] := My_Pixel *)
                LdR R1, Data.Area
                LdR R0, My_Pixel
                StR R0, [ R1, R7, LSL #2 ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                LdR R0, Delta.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR R1, Delta.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR R2, Delta.Green
                Add R4, R4, R0
                Add R5, R5, R1
                Add R6, R6, R2
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            My_Pixel.Red := byte( Where.Red shr Shift_Value );
                            My_Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            My_Pixel.Green := byte( Where.Green shr Shift_Value );
                            Data.Area^[ MOffset ] := My_Pixel;
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdR W4, Where.Red
                LdR W5, Where.Blue
                LdR W6, Where.Green
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                LdR D2, Hold1
                LdR D3, Where_V
                LdR D4, Delta_V
                Sub X7, X7, #1
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Delta.Red
                LdR W13, Delta.Blue
                LdR W14, Delta.Green
                LdR W15, Local_ImageWidth
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* My_Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LSR W1, W4, Shift_Value
               (* My_Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LSR W2, W5, Shift_Value
               (* My_Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LSR W3, W6, Shift_Value
                StRB W1, My_Pixel.Red
                StRB W2, My_Pixel.Blue
                StRB W3, My_Pixel.Green
               (* Data.Area^[ MOffset ] := My_Pixel *)
                LdR W0, My_Pixel
                StR W0, [ X11, X7, LSL #2 ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                Add W4, W4, W12
               (* Inc( Where.Blue, Delta.Blue ) *)
                Add W5, W5, W13
               (* Inc( Where.Green, Delta.Green ) *)
                Add W6, W6, W14
               (* Where_V := Where_V + Delta_V *)
                FAdd D3, D3, D4
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W15
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11',
                    'W12', 'W13', 'W14', 'W15', 'S0', 'S1', 'D0', 'D1', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            My_Pixel.Red := byte( Where.Red shr Shift_Value );
                            My_Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            My_Pixel.Green := byte( Where.Green shr Shift_Value );
                            Data.Area^[ MOffset ] := My_Pixel;
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            My_Pixel.Red := byte( Where.Red shr Shift_Value );
                            My_Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            My_Pixel.Green := byte( Where.Green shr Shift_Value );
                            TemporaryL := Trunc( Abs( Check_Z ) );
                            Data.Area^[ MOffset ] := Internal_Figure_Shade( My_Pixel, Data.Far_Color,
                                                                            Word_Type( TemporaryL ) );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw gouraud full color line.

    As previously defined.

*************************************************)

    Procedure Draw_Gouraud_Full_Color_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Gouraud_Full_Color_Line';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
       {$Else}
        Calc_Red,
        Calc_Blue,
        Calc_Green,
        Calc_Alpha: LongInt;
       {$EndIf} {Optimize}
        Check_Z: Single;
        Where,
        Delta: Integer_Color_Array;
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right: LongInt;
        Pixel: Image_Element;
        Pixel2: LongInt absolute Pixel;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap the sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
              Exchange( Data.My_Left_Color, Data.My_Right_Color, SizeOf( Data.My_Left_Color ) );
            End;
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
          then
            Begin
             { Now draw the scan line }
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Local_Shift_Control := Shift_Control;
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Local_Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Local_Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Local_Shift_Control;
              Where.Alpha := Data.My_Left_Color.Alpha * Local_Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) *
                                  Local_Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) *
                                   Local_Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) *
                                    Local_Shift_Control );
              Delta.Alpha := Trunc( ( ( Data.My_Right_Color.Alpha - Data.My_Left_Color.Alpha ) / Amount ) *
                                    Local_Shift_Control );
              Asm
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                MovSD Xmm0, Where_V
                CvtSI2SD Xmm1, EBx
               { Dec( MOffset, Where_X ) }
                Sub MOffset, EBx
                MulSD Xmm1, Delta_V
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                SubSD Xmm0, Xmm1
               { Where.? := Where.? - ( Delta.? * Where_X ) }
                MovD Xmm3, EBX
                MovSD Where_V, Xmm0
                MovDQU Xmm1, Delta
                PShufD Xmm3, Xmm3, 0
                MovDQU Xmm2, Where
                PMulLD Xmm1, Xmm3
               { Where_X := 0 }
                Mov Where_X, 0
                PSubD Xmm2, Xmm1
                MovDQU Where, Xmm2
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                MovSXD RSi, MOffset
                Mov RAx, Data.Area
                MovSD Xmm4, Where_V
                Dec RSi
                MovSXD RDx, Where_X
                Mov RBx, Data.ZBuffer
                LEA RDi, [ RSi * 4 + RAx ]
                MovSXD RCx, Amount
                LEA RSi, [ RSi * 4 + RBx ]
                MovSD Xmm5, Delta_V
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                MovDQU Xmm8, Delta
                MovDQU Xmm9, Where
                MovSD Xmm10, Hold1
                Mov R9d, Data.Image_Width
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm6, Xmm10, Xmm4
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm7, Xmm6
               { If Data.ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm7, [ RSi ]
                JNBE @Skip1
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm7
               {$IfDef PreFetch}
                PreFetchW [ RDi ]
               {$EndIf}
               { Pixel.Alpha := Where.Alpha shr Shift_Value } {16}
                MovZX EAx, word ptr Where.Alpha + 2
               { Pixel.Red := Where.Red shr Shift_Value } {16}
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                PExtrB Pixel.Blue, Xmm9, Blue_Offset + 1
                PExtrB Pixel.Green, Xmm9, Green_Offset + 1
                PExtrB Pixel.Red, Xmm9, Red_Offset + 1
                Mov Pixel.Alpha, Al
               { Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) }
                Test EAx, EAx
                JZ @Skip1
                Cmp Al, $FF
                JNE @Over2
                Mov EAx, Pixel
                Mov [ RDi ], EAx
                Jmp @Skip1
                @Over2:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, Pixel
                PMovZXBW Xmm2, [ RDi ]
                Sub EBx, EAx
                MovD Xmm1, EAx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ RDi ], Xmm0
               {$Else}
                Push RCx
                Push RDx
               { Blend_Source := Source.Alpha }
                Mov RCx, RAx
                Mov EBx, $100
               { Destination.Alpha := Source.Alpha }
                Mov [ RDi ].Image_Element.Alpha, Cl
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
                Pop RDx
                Pop RCx
               {$EndIf} {Faster2}
                @Skip1:
               { Inc( MOffset ) }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where := Where + Delta }
                PAddD Xmm9, Xmm8
               { Inc( Where_X ) }
                Inc EDx
               { Where_V := Where_V + Delta_V }
                AddSD Xmm4, Xmm5
                MovDQU Where, Xmm9
               { Dec( Amount ) }
                Dec ECx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, R9d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm4
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0', 'Xmm1',
                    'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9', 'Xmm10' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Where.Alpha := Data.My_Left_Color.Alpha * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
              Delta.Alpha := Trunc( ( ( Data.My_Right_Color.Alpha - Data.My_Left_Color.Alpha ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
                FLd Where_V
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_DAta_Type.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Red
                ShR EAx, 16
                Mov [ ESi ], EBx
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Blue
                Mov Pixel.Image_Element.Red, Al
                ShR EBx, 16
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Green
                Mov Pixel.Image_Element.Blue, Bl
                ShR EAx, 16
               { Pixel.Alpha := Where.Alpha shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Alpha
                Mov Pixel.Image_Element.Green, Al
                ShR EBx, 16
                Mov Pixel.Image_Element.Alpha, Bl
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                Test Bl, Bl
                JZ !Skip1
                Cmp Bl, $FF
                JNE !Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp !Skip1
                !Skip:
                Push ECx
                Push EDx
               { Blend_Destination := $100 - Blend_Source }
                MovZX EAx, Bl
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
                Sub EBx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                Mov Al, Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                Mov Al, Pixel.Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                Mov Al, Pixel.Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDx
                Pop ECx
                !Skip1:
               { Inc( Where_X ) }
                Inc EDx
               { Inc( MOffset ) }
                Add ESi, 4
                Add EDi, 4
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Integer_Color_Array.Red
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Integer_Color_Array.Blue
                Add Where.Integer_Color_Array.Red, EAx
                Add Where.Integer_Color_Array.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Integer_Color_Array.Green
               { Inc( Where.Alpha, Delta.Alpha ) }
                Mov EBx, Delta.Integer_Color_Array.Alpha
                Add Where.Integer_Color_Array.Green, EAx
                Add Where.Integer_Color_Array.Alpha, EBx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Left
                Mov EBx, My_X_Right
                Mov ECx, Shift_Control { Get ready for multiplications }
                Sub EBx, EAx
               { MOffset := Data.My_Index + My_X_Left }
                Add EAx, Data.My_Index
                Inc EBx
                Mov MOffset, EAx
                Mov Amount, EBx
               { Where.Red := My_Left_Color.Red * Shift_Control }
                Mov EAx, Data.My_Left_Color.Red
                IMul ECx
                Mov Where.Red, EAx
               { Where.Blue := My_Left_Color.Blue * Shift_Control }
                Mov EAx, Data.My_Left_Color.Blue
                IMul ECx
                Mov Where.Blue, EAx
               { Where.Green := My_Left_Color.Green * Shift_Control }
                Mov EAx, Data.My_Left_Color.Green
                IMul ECx
                Mov Where.Green, EAx
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
               { Where_V := My_V_Left }
                FLd My_V_Left
                FSt Where_V
               { Where.Alpha := My_Left_Color.Alpha * Shift_Control }
                Mov EAx, Data.My_Left_Color.Alpha
                FSub
                IMul ECx
                FIDiv Amount
                Mov Where.Alpha, EAx
                FStP Delta_V
               { Delta.Red := Trunc( ( ( My_Right_Color.Red - My_Left_Color.Red ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Red
                Mov EBx, Amount
                Sub EAx, Data.My_Left_Color.Red
                IMul ECx
                IDiv EBx
                Mov Delta.Red, EAx
               { Delta.Blue := Trunc( ( ( My_Right_Color.Blue - My_Left_Color.Blue ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Blue
                Sub EAx, Data.My_Left_Color.Blue
                IMul ECx
                IDiv EBx
                Mov Delta.Blue, EAx
               { Delta.Green := Trunc( ( ( My_Right_Color.Green - My_Left_Color.Green ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Green
                Sub EAx, Data.My_Left_Color.Green
                IMul ECx
                IDiv EBx
                Mov Delta.Green, EAx
               { Delta.Alpha := Trunc( ( ( My_Right_Color.Alpha - My_Left_Color.Alpha ) / Amount ) * Shift_Control ) }
                Mov EAx, Data.My_Right_Color.Alpha
                Sub EAx, Data.My_Left_Color.Alpha
                IMul ECx
                IDiv EBx
                Mov Delta.Alpha, EAx
               { Start of next part }
                FLd Where_V
               {$IfDef Faster}
               { If Where_X < 0 then }
                Cmp Where_X, 0
                JGE @Skip2
               { Dec( MOffset, Where_X ) }
                Mov EBx, Where_X
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
                Sub Where.Green, EAx
               { Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X ) }
                Mov EAx, Delta.Alpha
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Alpha, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { ZBuffer^[ MOffset ] := Check_Z }
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov Ax, word ptr Where.Red + 2
                Mov [ ESi ], EBx
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov Bx, word ptr Where.Blue + 2
                Mov Pixel.Red, Al
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov Ax, word ptr Where.Green + 2
                Mov Pixel.Blue, Bl
               { Pixel.Alpha := Where.Alpha shr Shift_Value } {16}
                MovZX EBx, word ptr Where.Alpha + 2
                Mov Pixel.Green, Al
                Mov Pixel.Alpha, Bl
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                Test EBx, EBx
                JZ @Skip1
                Cmp Bl, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp @Skip1
                @Skip:
                Push ECx
                Push EDx
               { Blend_Destination := $100 - Blend_Source }
                MovZX EAx, Bl
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDx
                Pop ECx
                @Skip1:
               { Inc( Where_X ) }
                Inc EDx
               { Inc( MOffset ) }
                Add ESi, 4
                Add EDi, 4
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Red
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Blue
                Add Where.Red, EAx
                Add Where.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Green
               { Inc( Where.Alpha, Delta.Alpha ) }
                Mov EBx, Delta.Alpha
                Add Where.Green, EAx
                Add Where.Alpha, EBx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Where.Alpha := Data.My_Left_Color.Alpha * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
              Delta.Alpha := Trunc( ( ( Data.My_Right_Color.Alpha - Data.My_Left_Color.Alpha ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                LdR R1, Data.ZBuffer
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add R2, R1, R7, LSL #2
                FCvtSD S0, D0
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR R1, Where.Red
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR R2, Where.Blue
               (* Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR R3, Where.Green
               (* Pixel.Alpha := byte( Where.Alpha shr Shift_Value ) *)
                LdR R4, Where.Alpha
                LSR R1, R1, Shift_Value
                LSR R2, R2, Shift_Value
                LSR R3, R3, Shift_Value
                LSR R4, R4, Shift_Value
                StRB R1, Pixel.Red
                StRB R2, Pixel.Blue
                StRB R3, Pixel.Green
                StRB R4, Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Image_Element( Pixel ) ) *)
                Cmp R4, #0
                BEq .LSkip
                LdR R1, Data.Area
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                LdR R0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR R1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR R2, Where.Green
                LdR R3, Delta.Red
                LdR R4, Delta.Blue
                LdR R5, Delta.Green
                Add R0, R0, R3
                Add R1, R1, R4
                Add R2, R2, R5
                StR R0, Where.Red
                StR R1, Where.Blue
                StR R2, Where.Green
               (* Inc( Where.Alpha, Delta.Alpha ) *)
                LdR R0, Where.Alpha
                LdR R1, Delta.Alpha
                Add R0, R0, R1
                StR R0, Where.Alpha
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Pixel.Alpha := byte( Where.Alpha shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Image_Element( Pixel ) );
                          End;
                    End;
                Where_V := Where_V + Delta_V;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where.Alpha, Delta.Alpha );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdR D7, Hold1
                LdR D8, Where_V
                LdR D9, Delta_V
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                Sub X7, X7, #1
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D7, D8
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR W1, Where.Red
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR W2, Where.Blue
               (* Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR W3, Where.Green
               (* Pixel.Alpha := byte( Where.Alpha shr Shift_Value ) *)
                LdR W4, Where.Alpha
                LSR W1, W1, Shift_Value
                LSR W2, W2, Shift_Value
                LSR W3, W3, Shift_Value
                LSR W4, W4, Shift_Value
                StRB W1, Pixel.Red
                StRB W2, Pixel.Blue
                StRB W3, Pixel.Green
                StRB W4, Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Image_Element( Pixel ) ) *)
                CBZ W4, .LSkip
                Add X2, X11, X7, LSL #2
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, Pixel              (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               {$IfDef Faster5}
               (* Where := Where + Delta *)
                LdR Q0, Where
                LdR Q1, Delta
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$IfDef Neon}
                Add V0.4S, V0.4S, V1.4S
               {$Else}
                .Long 0x4EA18400  (* Add V0.4S,V0.4S,V1.4S *)
               {$EndIf}
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
                StR Q0, Where
               {$Else}
               (* Inc( Where.Red, Delta.Red ) *)
                LdR W0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR W1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR W2, Where.Green
                LdR W3, Delta.Red
                LdR W4, Delta.Blue
                LdR W5, Delta.Green
                Add W0, W0, W3
                Add W1, W1, W4
                Add W2, W2, W5
                StR W0, Where.Red
                StR W1, Where.Blue
                StR W2, Where.Green
               (* Inc( Where.Alpha, Delta.Alpha ) *)
                LdR W0, Where.Alpha
                LdR W1, Delta.Alpha
                Add W0, W0, W1
                StR W0, Where.Alpha
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$EndIf}
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'W12',
                    'S0', 'S1', 'D0', 'D1', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Pixel.Alpha := byte( Where.Alpha shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Image_Element( Pixel ) );
                          End;
                    End;
                Where_V := Where_V + Delta_V;
                Inc( Where_X );
                Inc( MOffset );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where.Alpha, Delta.Alpha );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Where.Alpha := Data.My_Left_Color.Alpha * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
              Delta.Alpha := Trunc( ( ( Data.My_Right_Color.Alpha - Data.My_Left_Color.Alpha ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Calc_Red := byte( Where.Red shr Shift_Value );
                            Calc_Blue := byte( Where.Blue shr Shift_Value );
                            Calc_Green := byte( Where.Green shr Shift_Value );
                            Calc_Alpha := byte( Where.Alpha shr Shift_Value );
                            Pixel2 := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green, Calc_Alpha );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where.Alpha, Delta.Alpha );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw gouraud full color line depth.

    As previously defined.

*************************************************)

    Procedure Draw_Gouraud_Full_Color_Line_Depth( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Gouraud_Full_Color_Line_Depth';
      Var
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
        Temporary2L,
        Local_Shift_Control: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_Color: Image_Element;
        Local_ImageWidth: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
        Left_Pixel,
        Left_Color,
        Right_Pixel,
        Right_Color: Image_Element;
       {$Else}
        Calc_Red,
        Calc_Blue,
        Calc_Green,
        Calc_Alpha: LongInt;
        Shade: Image_Element;
       {$EndIf} {Optimize}
        Check_Z: Single;
        Where,
        Delta: Integer_Color_Array;
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right,
        TemporaryL: LongInt;
        Pixel: Image_Element;
        Pixel2: LongInt absolute Pixel;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
        My_V_Left := Data.Our_Left.V;
        My_V_Right := Data.Our_Right.V;
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( My_V_Left, My_V_Right, SizeOf( My_V_Left ) );
              Exchange( Data.My_Left_Color, Data.My_Right_Color, SizeOf( Data.My_Left_Color ) );
            End;
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
          then
            Begin
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              TemporaryL := Trunc( 1.0 / My_V_Left );
              Temporary2L := Trunc( 1.0 / My_V_Right );
              Local_Shift_Control := Shift_Control;
             { Determine the shade color }
              Asm
               { Where_V := My_V_Left }
                MovSD Xmm0, My_V_Left
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Left
                Mov EBx, My_X_Right
                MovSD Where_V, Xmm0
                Sub EBx, EAx
               { MOffset := Data.My_Index + My_X_Left }
                Add EAx, Data.My_Index
                Inc EBx
                Mov MOffset, EAx
                Mov Amount, EBx
               { Left_Color.? := My_Left_Color.? }
               { Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, TemporaryL ) }
                Mov ECx, $7FFFFFFF
                Mov R11d, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                Mov EBx, ECx
                Sub ECx, R11d
                IMul R11d
                Mov R8d, EAx
                MovZX EAx, byte ptr Data.My_Left_Color.Red
                Mov R9d, EDx
                Mul ECx
                Add EAx, R8d
                AdC EDx, R9d
                IDiv EBx
                Mov Left_Pixel.Red, Al
               { Where.Red := Left_Pixel.Red * Shift_Control }
                Mul Local_Shift_Control
                Mov Where.Red, EAx
                MovZX EAx, Data.Far_Color.Blue
                IMul R11d
                Mov R8d, EAx
                MovZX EAx, byte ptr Data.My_Left_Color.Blue
                Mov R9d, EDx
                Mul ECx
                Add EAx, R8d
                AdC EDx, R9d
                IDiv EBx
                Mov Left_Pixel.Blue, Al
               { Where.Blue := Left_Pixel.Blue * Shift_Control }
                Mul Local_Shift_Control
                Mov Where.Blue, EAx
                MovZX EAx, Data.Far_Color.Green
                IMul R11d
                Mov R8d, EAx
                MovZX EAx, byte ptr Data.My_Left_Color.Green
                Mov R9d, EDx
                Mul ECx
                Add EAx, R8d
                AdC EDx, R9d
                IDiv EBx
                Mov Left_Pixel.Green, Al
               { Where.Green := Left_Pixel.Green * Shift_Control }
                Mul Local_Shift_Control
                Mov Where.Green, EAx
                MovZX EAx, byte ptr Data.My_Left_Color.Alpha
                Mov Left_Pixel.Alpha, Al
               { Where.Alpha := Left_Pixel.Alpha * Shift_Control }
                Mul Local_Shift_Control
               { Right_Color.? := My_Right_Color.? }
               { Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Temporary2L ) }
                Mov ECx, $7FFFFFFF
                Mov Where.Alpha, EAx
                Mov R11d, Temporary2L
                MovZX EAx, Data.Far_Color.Red
                Mov EBx, ECx
                Sub ECx, R11d
                IMul R11d
                Mov R8d, EAx
                MovZX EAx, byte ptr Data.My_Right_Color.Red
                Mov R9d, EDx
                Mul ECx
                Add EAx, R8d
                AdC EDx, R9d
                IDiv EBx
                Mov Right_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul R11d
                Mov R8d, EAx
                MovZX EAx, byte ptr Data.My_Right_Color.Blue
                Mov R9d, EDx
                Mul ECx
                Add EAx, R8d
                AdC EDx, R9d
                IDiv EBx
                Mov Right_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul R11d
                Mov R8d, EAx
                MovZX EAx, byte ptr Data.My_Right_Color.Green
                Mov R9d, EDx
                Mul ECx
                Add EAx, R8d
                AdC EDx, R9d
                IDiv EBx
                MovZX EBx, byte ptr Data.My_Right_Color.Alpha
                Mov Right_Pixel.Green, Al
                Mov Right_Pixel.Alpha, Bl
               { Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Red
                MovZX EAx, Right_Pixel.Red
                Mov ECx, Local_Shift_Control
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Blue
                Mov Delta.Red, EAx
                MovZX EAx, Right_Pixel.Blue
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Green
                Mov Delta.Blue, EAx
                MovZX EAx, Right_Pixel.Green
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Alpha := ( ( Right_Pixel.Alpha - Left_Pixel.Alpha ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Alpha
                Mov Delta.Green, EAx
                MovZX EAx, Right_Pixel.Alpha
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                MovSD Xmm4, My_V_Right
                Sub EAx, EBx
                SubSD Xmm4, My_V_Left
                IMul ECx
               {$IfDef ErrorOverride}
                Mov R8d, Amount
                CvtSI2SD Xmm5, R8d
               {$Else}
                CvtSI2SD Xmm5, Amount
               {$EndIf}
                DivSD Xmm4, Xmm5
                IDiv Amount
                MovSD Delta_V, Xmm4
                Mov Delta.Alpha, EAx
               { Start of next part }
                MovSD Xmm9, Where_V
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                CvtSI2SD Xmm6, EBx
               { Dec( MOffset, Where_X ) }
                Sub MOffset, EBx
                MulSD Xmm6, Delta_V
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                SubSD Xmm9, Xmm6
               { Where.? := Where.? - ( Delta.? * Where_X ) }
                MovD Xmm0, EBX
                MovDQU Xmm1, Delta
                PShufD Xmm0, Xmm0, 0
                MovDQU Xmm2, Where
                PMulLD Xmm1, Xmm0
               { Where_X := 0 }
                Mov Where_X, 0
                PSubD Xmm2, Xmm1
                MovDQU Where, Xmm2
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                MovSXD RSi, MOffset
                Mov RAx, Data.Area
                Dec RSi
                Mov EDx, Where_X
                Mov RBx, Data.ZBuffer
                LEA RDi, [ RSi * 4 + RAx ]
                MovSXD RCx, Amount
                LEA RSi, [ RSi * 4 + RBx ]
               {$IfDef PreFetch}
                PreFetch [ RSi ]
               {$EndIf}
                MovDQU Xmm10, Where
                MovDQU Xmm11, Delta
                MovSD Xmm12, Delta_V
                MovSD Xmm13, Hold1
                Mov R10d, Data.Image_Width
                @Repeat1:
               { If Where_X > 0 }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                VDivSD Xmm7, Xmm13, Xmm9
               {$IfDef PreFetch}
                PreFetch [ RSi + 4 ]
               {$EndIf}
                CvtSD2SS Xmm8, Xmm7
               { If ZBuffer^[ MOffset ] > Check_Z then }
                ComISS Xmm8, [ RSi ]
                JNBE @Skip1
               { Data.ZBuffer^[ MOffset ] := Check_Z }
                MovSS [ RSi ], Xmm8
               {$IfDef PreFetch}
                PreFetchW [ RDi ]
               {$EndIf}
               { Pixel.Alpha := Where.Alpha shr Shift_Value } {16}
                MovZX EAx, word ptr Where.Alpha + 2
               { Pixel.Red := Where.Red shr Shift_Value } {16}
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                PExtrB Pixel.Blue, Xmm10, Blue_Offset + 1
                PExtrB Pixel.Green, Xmm10, Green_Offset + 1
                PExtrB Pixel.Red, Xmm10, Red_Offset + 1
                Mov Pixel.Alpha, Al
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                Test EAx, EAx
                JZ @Skip1
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ RDi ], EAx
                Jmp @Skip1
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, Pixel
                PMovZXBW Xmm2, [ RDi ]
                Sub EBx, EAx
                MovD Xmm1, EAx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ RDi ], Xmm0
               {$Else}
                Push RCx
                Push RDx
               { Blend_Source := Source.Alpha }
                Mov RCx, RAx
                Mov EBx, $100
               { Destination.Alpha := Source.Alpha }
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
                Pop RDx
                Pop RCx
               {$EndIf} {Faster2}
                @Skip1:
               { Inc( MOffset ) }
                LEA RSi, [ RSi + 4 ]  { Add RSi, 4 }
                LEA RDi, [ RDi + 4 ]  { Add RDi, 4 }
               { Where := Where + Delta }
                PAddD Xmm10, Xmm11
               { Inc( Where_X ) }
                Inc EDx
               { Where_V := Where_V + Delta_V }
                AddSD Xmm9, Xmm12
                MovDQU Where, Xmm10
               { Dec( Amount ) }
                Dec RCx
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, R10d
                JLE @Repeat1
                @Out1:
                MovSD Where_V, Xmm9
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'Xmm0', 'Xmm1', 'Xmm2',
                    'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9', 'Xmm10', 'Xmm11', 'Xmm12', 'Xmm13' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              MOffset := Data.My_Index + My_X_Left;
              Amount := Succ( My_X_Right - My_X_Left );
              Where_V := My_V_Left;
             { Determine the shade color }
              Left_Color.Red := byte( Data.My_Left_Color.Red );
              Left_Color.Blue := byte Data.My_Left_Color.Blue );
              Left_Color.Green := byte( Data.My_Left_Color.Green );
              Left_Color.Alpha := byte( Data.My_Left_Color.Alpha );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Word_Type( TemporaryL ) );
              Right_Color.Red := byte( Data.My_Right_Color.Red );
              Right_Color.Blue := byte( Data.My_Right_Color.Blue );
              Right_Color.Green := byte( Data.My_Right_Color.Green );
              Right_Color.Alpha := byte( Data.My_Right_Color.Alpha );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
              Where.Alpha := Left_Pixel.Alpha * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount;
              Delta.Alpha := ( ( Right_Pixel.Alpha - Left_Pixel.Alpha ) * Shift_Control ) div Amount;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Asm
                FLd Where_V
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Pass_Data_Type.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                !Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE !Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Red
               { ZBuffer^[ MOffset ] := Check_Z }
                Mov [ ESi ], EBx
                ShR EAx, 16
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Blue
                Mov Pixel.Image_Element.Red, Al
                ShR EBx, 16
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov EAx, Where.Integer_Color_Array.Green
                Mov Pixel.Image_Element.Blue, Bl
                ShR EAx, 16
               { Pixel.Alpha := Where.Alpha shr Shift_Value } {16}
                Mov EBx, Where.Integer_Color_Array.Alpha
                Mov Pixel.Image_Element.Green, Al
                ShR EBx, 16
                Mov Pixel.Image_Element.Alpha, Bl
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                Test Bl, Bl
                JZ !Skip1
                Cmp Bl, $FF
                JNE !Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp !Skip1
                !Skip:
                Push ECx
                Push EDx
               { Blend_Destination := $100 - Blend_Source }
                MovZX EAx, Bl
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
                Sub EBx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                Mov Al, Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                Mov Al, Pixel.Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                Mov Al, Pixel.Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDx
                Pop ECx
                !Skip1:
               { Inc( Where_X ) }
                Inc EDx
               { Inc( MOffset ) }
                Add ESi, 4
                Add EDi, 4
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Integer_Color_Array.Red
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Integer_Color_Array.Blue
                Add Where.Integer_Color_Array.Red, EAx
                Add Where.Integer_Color_Array.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Integer_Color_Array.Green
               { Inc( Where.Alpha, Delta.Alpha ) }
                Mov EBx, Delta.Integer_Color_Array.Alpha
                Add Where.Integer_Color_Array.Green, EAx
                Add Where.Integer_Color_Array.Alpha, EBx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FLd Delta_V
                FAdd
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Out1
                Cmp EDx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Out1:
                FStP Where_V
              End;
             {$Else}
              Asm
                PushAD
               { Amount := Succ( My_X_Right - My_X_Left ) }
                Mov EAx, My_X_Left
                Mov EBx, My_X_Right
                Sub EBx, EAx
               { MOffset := Data.My_Index + My_X_Left }
                Add EAx, Data.My_Index
                Inc EBx
                Mov MOffset, EAx
                Mov Amount, EBx
               { Left_Color.Red := My_Left_Color.Red }
               { Left_Color.Blue := My_Left_Color.Blue }
               { Left_Color.Green := My_Left_Color.Green }
               { Left_Color.Alpha := My_Left_Color.Alpha }
               { Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Trunc( ABS( 1.0 / My_V_Left ) ) ) }
                FLd1
               { Where_V := My_V_Left }
                FLd My_V_Left
                FSt Where_V
                FDiv
                Mov ECx, $7FFFFFFF
                FABS
                Mov EBx, ECx
                FIStP TemporaryL
                FWait
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Left_Color.Red
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Red, Al
               { Where.Red := Left_Pixel.Red * Shift_Control }
                Mul Shift_Control
                Mov Where.Red, EAx
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Left_Color.Blue
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Blue, Al
               { Where.Blue := Left_Pixel.Blue * Shift_Control }
                Mul Shift_Control
                Mov Where.Blue, EAx
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Left_Color.Green
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Left_Pixel.Green, Al
               { Where.Green := Left_Pixel.Green * Shift_Control }
                Mul Shift_Control
                Mov Where.Green, EAx
                Mov EAx, Data.My_Left_Color.Alpha
                Mov Left_Pixel.Alpha, Al
               { Where.Alpha := Left_Pixel.Alpha * Shift_Control }
                Mul Shift_Control
                Mov Where.Alpha, EAx
               { Right_Color.Red := My_Right_Color.Red }
               { Right_Color.Blue := My_Right_Color.Blue }
               { Right_Color.Green := My_Right_Color.Green }
               { Right_Color.Alpha := My_Right_Color.Alpha }
               { Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Trunc( ABS( 1.0 / My_V_Right ) ) ) }
                FLd1
                FDiv My_V_Right
                Mov ECx, $7FFFFFFF
                FABS
                Mov EBx, ECx
                FIStP TemporaryL
                FWait
                Sub ECx, TemporaryL
                MovZX EAx, Data.Far_Color.Red
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Right_Color.Red
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Red, Al
                MovZX EAx, Data.Far_Color.Blue
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Right_Color.Blue
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov Right_Pixel.Blue, Al
                MovZX EAx, Data.Far_Color.Green
                IMul TemporaryL
                Mov ESi, EAx
                Mov EAx, Data.My_Right_Color.Green
                Mov EDi, EDx
                Mul ECx
                Add EAx, ESi
                AdC EDx, EDi
                IDiv EBx
                Mov EBx, Data.My_Right_Color.Alpha
                Mov Right_Pixel.Green, Al
                Mov Right_Pixel.Alpha, Bl
               { Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Red
                MovZX EAx, Right_Pixel.Red
                Mov ECx, Shift_Control
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Blue
                Mov Delta.Red, EAx
                MovZX EAx, Right_Pixel.Blue
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Green
                Mov Delta.Blue, EAx
                MovZX EAx, Right_Pixel.Green
                Sub EAx, EBx
                IMul ECx
                IDiv Amount
               { Delta.Alpha := ( ( Right_Pixel.Alpha - Left_Pixel.Alpha ) * Shift_Control ) div Amount }
                MovZX EBx, Left_Pixel.Alpha
                Mov Delta.Green, EAx
                MovZX EAx, Right_Pixel.Alpha
               { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                FLd My_V_Right
                Sub EAx, EBx
                FLd My_V_Left
                FSub
                IMul ECx
                FIDiv Amount
                IDiv Amount
                FStP Delta_V
                Mov Delta.Alpha, EAx
               { Start of next part }
                FLd Where_V
               {$IfDef Faster}
               { If Where_X < 0 then }
                Mov EBx, Where_X
                Test EBx, EBx
                JGE @Skip2
               { Where_V := Where_V - ( Delta_V * Where_X ) }
                FLd Delta_V
               { Dec( MOffset, Where_X ) }
                Sub MOffset, EBx
                FIMul Where_X
               { Inc( Amount, Where_X ) }
                Add Amount, EBx
                FSub
               { Where.Red := Where.Red - ( Delta.Red * Where_X ) }
                Mov EAx, Delta.Red
                IMul EBx
                Sub Where.Red, EAx
               { Where.Blue := Where.Blue - ( Delta.Blue * Where_X ) }
                Mov EAx, Delta.Blue
                IMul EBx
                Sub Where.Blue, EAx
               { Where.Green := Where.Green - ( Delta.Green * Where_X ) }
                Mov EAx, Delta.Green
                IMul EBx
                Sub Where.Green, EAx
               { Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X ) }
                Mov EAx, Delta.Alpha
                IMul EBx
               { Where_X := 0 }
                Mov Where_X, 0
                Sub Where.Alpha, EAx
                @Skip2:
               {$EndIf} {Faster}
               { Repeat }
                Mov ESi, MOffset
                Mov EBx, Data.Area
                Dec ESi
                Mov EDx, Where_X
                LEA EDi, [ ESi * 4 + EBx ]
                Mov EBx, Data.ZBuffer
                Mov ECx, Amount
                LEA ESi, [ ESi * 4 + EBx ]
                @Repeat1:
               { If Where_X > 0 then }
                Test EDx, EDx
                JLE @Skip1
               { Check_Z := 1.0 / Where_V }
                FLd1
                FDiv St(0), St(1)
                FSt Check_Z
               { If ZBuffer^[ MOffset ] > Check_Z then }
                FLd dword ptr [ ESi ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
                FWait
                Mov EBx, Check_Z
               { Pixel.Red := Where.Red shr Shift_Value } {16}
                Mov Ax, word ptr Where.Red + 2
               { ZBuffer^[ MOffset ] := Check_Z }
                Mov [ ESi ], EBx
               { Pixel.Blue := Where.Blue shr Shift_Value } {16}
                Mov Bx, word ptr Where.Blue + 2
                Mov Pixel.Red, Al
               { Pixel.Green := Where.Green shr Shift_Value } {16}
                Mov Ax, word ptr Where.Green + 2
                Mov Pixel.Blue, Bl
               { Pixel.Alpha := Where.Alpha shr Shift_Value } {16}
                MovZX EBx, word ptr Where.Alpha + 2
                Mov Pixel.Green, Al
                Mov Pixel.Alpha, Bl
               { Internal_Blend_Color( Area^[ MOffset ], Pixel ) }
                Test Bl, Bl
                JZ @Skip1
                Cmp Bl, $FF
                JNE @Skip
                Mov EAx, Pixel
                Mov [ EDi ], EAx
                Jmp @Skip1
                @Skip:
                Push ECx
                Push EDx
               { Blend_Destination := $100 - Blend_Source }
                MovZX EAx, Bl
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDx
                Pop ECx
                @Skip1:
               { Inc( Where_X ) }
                Inc EDx
               { Inc( MOffset ) }
                Add ESi, 4
                Add EDi, 4
               { Inc( Where.Red, Delta.Red ) }
                Mov EAx, Delta.Red
               { Inc( Where.Blue, Delta.Blue ) }
                Mov EBx, Delta.Blue
                Add Where.Red, EAx
                Add Where.Blue, EBx
               { Inc( Where.Green, Delta.Green ) }
                Mov EAx, Delta.Green
               { Inc( Where.Alpha, Delta.Alpha ) }
                Mov EBx, Delta.Alpha
                Add Where.Green, EAx
                Add Where.Alpha, EBx
               { Dec( Amount ) }
                Dec ECx
               { Where_V := Where_V + Delta_V }
                FAdd Delta_V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp EDx, Data.Image_Width
                JLE @Repeat1
                @Out1:
                FStP Where_V
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
              MOffset := Data.My_Index + My_X_Left;
              Amount := Succ( My_X_Right - My_X_Left );
              Where_V := My_V_Left;
             { Determine the shade color }
              Left_Color.Red := byte( Data.My_Left_Color.Red );
              Left_Color.Blue := byte( Data.My_Left_Color.Blue );
              Left_Color.Green := byte( Data.My_Left_Color.Green );
              Left_Color.Alpha := byte( Data.My_Left_Color.Alpha );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Left ) );
              Left_Pixel := Internal_Figure_Shade( Left_Color, Data.Far_Color, Word_Type( TemporaryL ) );
              Right_Color.Red := byte( Data.My_Right_Color.Red );
              Right_Color.Blue := byte( Data.My_Right_Color.Blue );
              Right_Color.Green := byte( Data.My_Right_Color.Green );
              Right_Color.Alpha := byte( Data.My_Right_Color.Alpha );
              TemporaryL := Trunc( Abs( 1.0 / My_V_Right ) );
              Right_Pixel := Internal_Figure_Shade( Right_Color, Data.Far_Color, Word_Type( TemporaryL ) );
             { Colors will be fixed point values }
              Where.Red := Left_Pixel.Red * Shift_Control;
              Where.Blue := Left_Pixel.Blue * Shift_Control;
              Where.Green := Left_Pixel.Green * Shift_Control;
              Where.Alpha := Left_Pixel.Alpha * Shift_Control;
             { Deltas for colors are fixed point values }
              Delta.Red := ( ( Right_Pixel.Red - Left_Pixel.Red ) * Shift_Control ) div Amount;
              Delta.Blue := ( ( Right_Pixel.Blue - Left_Pixel.Blue ) * Shift_Control ) div Amount;
              Delta.Green := ( ( Right_Pixel.Green - Left_Pixel.Green ) * Shift_Control ) div Amount;
              Delta.Alpha := ( ( Right_Pixel.Alpha - Left_Pixel.Alpha ) * Shift_Control ) div Amount;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where_V
                FLdD D4, Delta_V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                LdR R1, Data.ZBuffer
                FDivD D0, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add R2, R1, R7, LSL #2
                FCvtSD S0, D0
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                FStS S0, [ R2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR R1, Where.Red
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR R2, Where.Blue
               (* Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR R3, Where.Green
               (* Pixel.Alpha := byte( Where.Alpha shr Shift_Value ) *)
                LdR R4, Where.Alpha
                LSR R1, R1, Shift_Value
                LSR R2, R2, Shift_Value
                LSR R3, R3, Shift_Value
                LSR R4, R4, Shift_Value
                StRB R1, Pixel.Red
                StRB R2, Pixel.Blue
                StRB R3, Pixel.Green
                StRB R4, Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) *)
                LdR R1, Data.Area
                Cmp R4, #0
                BEq .LSkip
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* Inc( Where.Red, Delta.Red ) *)
                LdR R0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR R1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR R2, Where.Green
                LdR R3, Delta.Red
                LdR R4, Delta.Blue
                LdR R5, Delta.Green
                Add R0, R0, R3
                Add R1, R1, R4
                Add R2, R2, R5
                StR R0, Where.Red
                StR R1, Where.Blue
                StR R2, Where.Green
               (* Inc( Where.Alpha, Delta.Alpha ) *)
                LdR R0, Where.Alpha
                LdR R1, Delta.Alpha
                Add R0, R0, R1
                StR R0, Where.Alpha
               (* Where_V := Where_V + Delta_V *)
                FAddD D3, D3, D4
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D1', 'D2', 'D3', 'D4' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := Hold1 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Pixel.Alpha := byte( Where.Alpha shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where.Alpha, Delta.Alpha );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                LdR D7, Hold1
                LdR D8, Where_V
                LdR D9, Delta_V
                Sub X7, X7, #1
                LdR X10, Local_ZBuffer
                LdR X11, Local_Area
                LdR W12, Local_ImageWidth
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Check_Z := Hold1 / Where_V *)
                FDiv D0, D7, D8
               (* If Data.ZBuffer^[ MOffset ] > Check_Z then *)
                Add X2, X10, X7, LSL #2
                FCvt S0, D0
                LdR S1, [ X2 ]
                FCmp S1, S0
                B.LE .LSkip
               (* Data.ZBuffer^[ MOffset ] := Check_Z *)
                StR S0, [ X2 ]
               (* Pixel.Red := byte( Where.Red shr Shift_Value ) *)
                LdR W1, Where.Red
               (* Pixel.Blue := byte( Where.Blue shr Shift_Value ) *)
                LdR W2, Where.Blue
               (* Pixel.Green := byte( Where.Green shr Shift_Value ) *)
                LdR W3, Where.Green
               (* Pixel.Alpha := byte( Where.Alpha shr Shift_Value ) *)
                LdR W4, Where.Alpha
                LSR W1, W1, Shift_Value
                LSR W2, W2, Shift_Value
                LSR W3, W3, Shift_Value
                LSR W4, W4, Shift_Value
                StRB W1, Pixel.Red
                StRB W2, Pixel.Blue
                StRB W3, Pixel.Green
                StRB W4, Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) *)
                CBZ X4, .LSkip
                Add X2, X11, X7, LSL #2
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, Pixel              (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               {$IfDef Faster5}
               (* Where := Where + Delta *)
                LdR Q0, Where
                LdR Q1, Delta
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$IfDef Neon}
                Add V0.4S, V0.4S, V1.4S
               {$Else}
                .Long 0x4EA18400  (* Add V0.4S,V0.4S,V1.4S *)
               {$EndIf}
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
                StR Q0, Where
               {$Else}
               (* Inc( Where.Red, Delta.Red ) *)
                LdR W0, Where.Red
               (* Inc( Where.Blue, Delta.Blue ) *)
                LdR W1, Where.Blue
               (* Inc( Where.Green, Delta.Green ) *)
                LdR W2, Where.Green
                LdR W3, Delta.Red
                LdR W4, Delta.Blue
                LdR W5, Delta.Green
                Add W0, W0, W3
                Add W1, W1, W4
                Add W2, W2, W5
                StR W0, Where.Red
                StR W1, Where.Blue
                StR W2, Where.Green
               (* Inc( Where.Alpha, Delta.Alpha ) *)
                LdR W0, Where.Alpha
                LdR W1, Delta.Alpha
                Add W0, W0, W1
                StR W0, Where.Alpha
               (* Where_V := Where_V + Delta_V *)
                FAdd D8, D8, D9
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$EndIf}
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W12
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11',
                    'W12', 'S0', 'S1', 'D0', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Pixel.Alpha := byte( Where.Alpha shr Shift_Value );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Pixel );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where.Alpha, Delta.Alpha );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Amount := Succ( My_X_Right - My_X_Left );
              MOffset := Data.My_Index + My_X_Left;
              Where_V := My_V_Left;
             { Colors will be fixed point values }
              Where.Red := Data.My_Left_Color.Red * Shift_Control;
              Where.Blue := Data.My_Left_Color.Blue * Shift_Control;
              Where.Green := Data.My_Left_Color.Green * Shift_Control;
              Where.Alpha := Data.My_Left_Color.Alpha * Shift_Control;
              Delta_V := ( My_V_Right - My_V_Left ) / Amount;
             { Deltas for colors are fixed point values }
              Delta.Red := Trunc( ( ( Data.My_Right_Color.Red - Data.My_Left_Color.Red ) / Amount ) * Shift_Control );
              Delta.Blue := Trunc( ( ( Data.My_Right_Color.Blue - Data.My_Left_Color.Blue ) / Amount ) * Shift_Control );
              Delta.Green := Trunc( ( ( Data.My_Right_Color.Green - Data.My_Left_Color.Green ) / Amount ) * Shift_Control );
              Delta.Alpha := Trunc( ( ( Data.My_Right_Color.Alpha - Data.My_Left_Color.Alpha ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    Where_V := Where_V - ( Delta_V * Where_X );
                    Where.Red := Where.Red - ( Delta.Red * Where_X );
                    Where.Blue := Where.Blue - ( Delta.Blue * Where_X );
                    Where.Green := Where.Green - ( Delta.Green * Where_X );
                    Where.Alpha := Where.Alpha - ( Delta.Alpha * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Check_Z := 1.0 / Where_V;
                      If Data.ZBuffer^[ MOffset ] > Check_Z
                        then
                          Begin
                            Data.ZBuffer^[ MOffset ] := Check_Z;
                            Pixel.Red := byte( Where.Red shr Shift_Value );
                            Pixel.Blue := byte( Where.Blue shr Shift_Value );
                            Pixel.Green := byte( Where.Green shr Shift_Value );
                            Pixel.Alpha := byte( Where.Alpha shr Shift_Value );
                            TemporaryL := Trunc( Abs( Check_Z ) );
                            Shade := Internal_Figure_Shade( Pixel, Data.Far_Color, Word_Type( TemporaryL ) );
                            Internal_Blend_Color( Data.Area^[ MOffset ], Shade );
                          End;
                    End;
                Inc( Where_X );
                Inc( Where.Red, Delta.Red );
                Inc( Where.Blue, Delta.Blue );
                Inc( Where.Green, Delta.Green );
                Inc( Where.Alpha, Delta.Alpha );
                Inc( MOffset );
                Where_V := Where_V + Delta_V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw Texture Line.

    As previously defined.

***************************************)

    Procedure Draw_Texture_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Texture_Line';
      Var
        Delta,
        Where: Side_Record_Type;
        DeltaT,
        WhereT: Texture_Record_Type;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area,
        Local_Texture: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth,
        Local_TextureWidth,
        Local_TextureHeight: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        Where_A: Single;
        Calc_I,
        Calc_J,
        Amount,
        MOffset,
        Where_X,
        My_X_Left,
        My_X_Right,
        Texture_Offset: LongInt;
        My_Color: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( Data.My_LeftT, Data.My_RightT, SizeOf( Data.My_LeftT ) );
              Exchange( Data.Our_Left, Data.Our_Right, SizeOf( Data.Our_Left ) );
            End;
        Where_X := My_X_Left;
       { Now draw the scan line }
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( Data.Our_Left.V > 0.0 ) and ( Data.Our_Right.V > 0.0 )
          then
            Begin
              MOffset := Data.My_Index + My_X_Left;
              WhereT := Data.My_LeftT;
              Where.V := Data.Our_Left.V;
              Amount := Succ( My_X_Right - My_X_Left );
              DeltaT.I := ( Data.My_RightT.I - Data.My_LeftT.I ) / Amount;
              DeltaT.J := ( Data.My_RightT.J - Data.My_LeftT.J ) / Amount;
              Delta.V := ( Data.Our_Right.V - Data.Our_Left.V ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                    WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                    Where.V := Where.V - ( Delta.V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Asm
                ClD
               { Repeat }
                MovSXD RDi, MOffset
                Mov RAx, Data.ZBuffer
                Mov RBx, Data.Area
                Dec RDi
                MovUPD Xmm4, DeltaT
                MovSD Xmm5, Delta.V
                MovSD Xmm6, Where.V
                LEA R10, [ RDi * 4 + RAx ]
                LEA R11, [ RDi * 4 + RBx ]
               {$IfDef PreFetch}
                PreFetch [ R10 ]
               {$EndIf}
                MovSD Xmm8, Hold1
                MovSXD R9, Where_X
                MovUPD Xmm9, WhereT
                Mov R12d, Data.Image_Width
                MovSXD R13, Amount
                @Repeat1:
               { If Where_X > 0  then }
                Test R9d, R9d
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                VDivSD Xmm7, Xmm8, Xmm6
               {$IfDef PreFetch}
                PreFetch [ R10 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm7
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                ComISS Xmm0, [ R10 ]
                JNBE @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                MovSD Xmm1, WhereT.I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                MovSD Xmm2, WhereT.J
                MulSD Xmm1, Xmm7
                MulSD Xmm2, Xmm7
                CvtSD2SI EBx, Xmm1
                CvtSD2SI EAx, Xmm2
               { If ( Calc_I < Data.Texture_Width ) & ( Calc_I >= 0 ) &
                    ( Calc_J < Data.Texture_Height ) & ( Calc_J >= 0 ) then }
                Test EBx, EBx
                JL @Skip1
                Test EAx, EAx
                JL @Skip1
                Mov EDx, Data.Texture_Width
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
                Cmp EBx, EDx
                JGE @Skip1
                MovSXD RSi, EBx
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul EDx
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov RBx, Data.Texture
                Add RSi, RAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ RSi * 4 + RBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ RSi * 4 + RBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov My_Color, EAx
                MovSS [ R10 ], Xmm0
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX RCx, My_Color.Alpha
                Test Cx, Cx
                JZ @Skip1
                Cmp Cl, $FF
                JNE @Skip
                Mov [ R11 ], EAx
                Jmp @Skip1
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Color
                PMovZXBW Xmm2, [ R11 ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ R11 ], Xmm0
               {$Else}
                Mov R8d, $100
                Mov [ R11 ].Image_Element.Alpha, Cl
                Mov RDi, R11
                Sub R8d, ECx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, My_Color.Red
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, My_Color.Blue
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Color.Green
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Skip1:
               { Inc( MOffset ) }
                LEA R10, [ R10 + 4 ]  { Add R10, 4 }
                LEA R11, [ R11 + 4 ]  { Add R11, 4 }
               { WhereT := WhereT + DeltaT }
                AddPD Xmm9, Xmm4
               { Inc( Where_X ) }
                Inc R9
               { Where.V := Where.V + Delta.V }
                AddSD Xmm6, Xmm5
                MovUPD WhereT, Xmm9
               { Dec( Amount ) }
                Dec R13
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Cmp R9d, R12d
                JLE @Repeat1
                @Skip4:
                MovSD Where.V, Xmm6
                Mov Where_X, R9d
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FLd qword ptr Where.Side_Record_Type.V
                FDiv
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd Where_A
                FMul
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd Where_A
                FMul
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL !Skip1
                Cmp ESi, Data.Pass_Data_Type.Texture_Width
                JGE !Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL !Skip1
                Cmp EAx, Data.Pass_Data_Type.Texture_Height
                JGE !Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul dword ptr Data.Pass_Data_Type.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Pass_Data_Type.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE !Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov ECx, Where_A
                Mov My_Color, EAx
                Mov [ EDi * 4 + EBx ], ECx
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX ECx, byte ptr My_Color.Image_Element.Alpha
                Test ECx, ECx
                JZ !Skip1
                Mov EBx, Data.Pass_Data_Type.Area
                Cmp Cl, $FF
                JNE !Skip
                Mov [ EDi * 4 + EBx ], EAx
                Jmp !Skip1
                !Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EAx, ECx
                Mov EBx, $100
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
                Mov Al, My_Color.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Color.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Color.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDi
                !Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd qword ptr DeltaT.Texture_Record_Type.I
                FAdd
               { Inc( Where_X ) }
                Inc dword ptr Where_X
                FStP qword ptr WhereT.Texture_Record_Type.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd qword ptr DeltaT.Texture_Record_Type.J
                FAdd
               { Inc( MOffset ) }
                Inc EDi
                FStP qword ptr WhereT.Texture_Record_Type.J
               { Where.V := Where.V + Delta.V }
                FLd qword ptr Where.Side_Record_Type.V
                FLd qword ptr Delta.Side_Record_Type.V
                FAdd
               { Dec( Amount ) }
                Dec dword ptr Amount
                FStP qword ptr Where.Side_Record_Type.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Skip4:
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FDiv Where.V
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd WhereT.I
                FMul Where_A
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd WhereT.J
                FMul Where_A
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL @Skip1
                Cmp ESi, Data.Texture_Width
                JGE @Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL @Skip1
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul Data.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.ZBuffer
                Mov ECx, Where_A
                Mov My_Color, EAx
                Mov [ EDi * 4 + EBx ], ECx
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX ECx, My_Color.Alpha
                Test ECx, ECx
                JZ @Skip1
                Mov EBx, Data.Area
                Cmp Cl, $FF
                JNE @Skip
                Mov [ EDi * 4 + EBx ], EAx
                Jmp @Skip1
                @Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Cl
               { Blend_Source := Source.Alpha }
                Sub EBx, ECx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDi
                @Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd WhereT.I
                FAdd DeltaT.I
               { Inc( Where_X ) }
                Inc Where_X
                FStP WhereT.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd WhereT.J
                FAdd DeltaT.J
               { Inc( MOffset ) }
                Inc EDi
                FStP WhereT.J
               { Where.V := Where.V + Delta.V }
                FLd Where.V
                FAdd Delta.V
               { Dec( Amount ) }
                Dec Amount
                FStP Where.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Skip4:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where.V
                FLdD D4, Delta.V
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Where_A := Hold1 / Where.V *)
                FDivD D5, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Where_A then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D5
                Add R2, R1, R7, LSL #2
                FStS S0, Where_A
                FLdS S1, [ R2 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                FLdD D1, WhereT.J
               (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                FLdD D0, WhereT.I
                FMulD D1, D1, D5
                FMulD D0, D0, D5
                FtoSID S2, D1
                FtoSID S0, D0
                FMRS R1, S2 (* R1 gets Calc_J *)
                FMRS R2, S0 (* R2 gets Calc_I *)
               (* If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                     ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then *)
                Cmp R1, #0
                BLt .LSkip
                Cmp R2, #0
                BLt .LSkip
                LdR R0, Data.Texture_Width
                LdR R3, Data.Texture_Height
                Cmp R2, R0
                BGE .LSkip
                Cmp R1, R3
                BGE .LSkip
               (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
               (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                LdR R3, Data.Texture
                MlA R0, R0, R1, R2
                LdR R0, [ R3, R0, LSL #2 ]
                StR R0, My_Color
               (* If My_Color.Alpha <> 0 then *)
                LdRB R4, My_Color.Alpha
                Cmp R4, #0
                BEq .LSkip
               (* Data.ZBuffer^[ MOffset ] := Where_A *)
                LdR R1, Data.ZBuffer
                FLdS S0, Where_A
                Add R2, R1, R7, LSL #2
                FStS S0, [ R2 ]
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) *)
                LdR R1, Data.Area
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, My_Color
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, My_Color.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, My_Color.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, My_Color.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* WhereT.I := WhereT.I + DeltaT.I *)
                FLdD D1, DeltaT.I
                FLdD D0, WhereT.I
                FAddD D0, D0, D1
                FStD D0, WhereT.I
               (* WhereT.J := WhereT.J + DeltaT.J *)
                FLdD D1, DeltaT.J
                FLdD D0, WhereT.J
                FAddD D0, D0, D1
                FStD D0, WhereT.J
               (* Where.V := Where.V + Delta.V *)
                FAddD D3, D3, D4
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := Hold1 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Color );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( Where_X );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( MOffset );
                Where.V := Where.V + Delta.V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Texture := Data.Texture;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Local_TextureWidth := Data.Texture_Width;
              Local_TextureHeight := Data.Texture_Height;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                Sub X7, X7, #1
                LdR D7, Hold1
                LdR D8, Where.V
                LdR D9, Delta.V
                LdR X10, Local_ZBuffer
                LdR X11, Local_Texture
                LdR X13, Local_Area
                LdR W14, Local_ImageWidth
                LdR W15, Local_TextureWidth
                LdR W16, Local_TextureHeight
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Where_A := Hold1 / Where.V *)
                FDiv D6, D7, D8
               (* If Data.ZBuffer^[ MOffset ] > Where_A then *)
                Add X12, X10, X7, LSL #2
                FCvt S0, D6
                LdR S1, [ X12 ]
                StR S0, Where_A
                FCmp S1, S0
                B.LE .LSkip
               (* Calc_I := Trunc( WhereT.I * Where_A ) *)
               (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                LdP D0, D1, WhereT
                FMul D0, D0, D6
                FMul D1, D1, D6
                FCvTZS W2, D0
                FCvTZS W1, D1
               (* If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                     ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then *)
                Cmp W2, WZR
                B.Lt .LSkip
                Cmp W1, WZR
                B.Lt .LSkip
                Cmp W2, W15
                B.GE .LSkip
                Cmp W1, W16
                B.GE .LSkip
               (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
               (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                MAdd X0, X15, X1, X2
                LdR W0, [ X11, X0, LSL #2 ]
                StR W0, My_Color
               (* If My_Color.Alpha <> 0 then *)
                LdRB W4, My_Color.Alpha
                CBZ W4, .LSkip
               (* Data.ZBuffer^[ MOffset ] := Where_A *)
                LdR S0, Where_A
                StR S0, [ X12 ]
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) *)
                Add X2, X13, X7, LSL #2
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, My_Color
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, My_Color           (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, My_Color.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, My_Color.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, My_Color.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
               {$IfDef Faster5}
               (* WhereT := WhereT + DeltaT *)
                LdR Q0, DeltaT
                LdR Q1, WhereT
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               {$IfDef Neon}
                FAdd V0.2D, V0.2D, V1.2D
               {$Else}
                .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
               {$EndIf}
               (* Where.V := Where.V + Delta.V *)
                FAdd D8, D8, D9
                StR Q0, WhereT
               {$Else}
               (* WhereT := WhereT + DeltaT *)
                LdP D0, D1, DeltaT
                LdP D2, D3, WhereT
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Inc( Where_X ) *)
                Add W9, W9, #1
                FAdd D0, D0, D2
                FAdd D1, D1, D3
               (* Where.V := Where.V + Delta.V *)
                FAdd D8, D8, D9
                StP D0, D1, WhereT
               {$EndIf}
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W14
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'X12', 'X13', 'W14',
                    'W15', 'W16', 'S0', 'S1', 'D0', 'D1', 'D2', 'D3', 'D6', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Color );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( Where_X );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( MOffset );
                Where.V := Where.V + Delta.V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Color );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw Texture Line with Depth.

    As previously defined.

*************************************************)

    Procedure Draw_Texture_Line_Depth( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Texture_Line_Depth';
      Var
        Delta,
        Where: Side_Record_Type;
        DeltaT,
        WhereT: Texture_Record_Type;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold0,
        Hold1: Double;
        Local_Big_Value: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1,
        WhereADouble: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area,
        Local_Texture: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth,
        Local_TextureWidth,
        Local_TextureHeight: LongInt;
       {$EndIf}
        New_Depth: LongInt;
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        Where_A: Single;
        Calc_I,
        Calc_J,
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        My_X_Left,
        My_X_Right,
        Texture_Offset: LongInt;
        My_Shade,
        My_Color: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if necessary }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( Data.My_LeftT, Data.My_RightT, SizeOf( Data.My_LeftT ) );
              Exchange( Data.Our_Left, Data.Our_Right, SizeOf( Data.Our_Left ) );
            End;
       { Now draw the scan line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and ( Data.Our_Left.V > 0.0 ) and
           ( Data.Our_Right.V > 0.0 )
          then
            Begin
              MOffset := Data.My_Index + My_X_Left;
              WhereT := Data.My_LeftT;
              Where.V := Data.Our_Left.V;
              Amount := Succ( My_X_Right - My_X_Left );
              DeltaT.I := ( Data.My_RightT.I - Data.My_LeftT.I ) / Amount;
              DeltaT.J := ( Data.My_RightT.J - Data.My_LeftT.J ) / Amount;
              Delta.V := ( Data.Our_Right.V - Data.Our_Left.V ) / Amount;
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                    WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                    Where.V := Where.V - ( Delta.V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold0 := 0.0;
              Hold1 := 1.0;
              Local_Big_Value := Big_Value;
              Asm
                ClD
               { Repeat }
                MovSXD RDi, MOffset
                MovUPD Xmm5, WhereT
                MovUPD Xmm6, DeltaT
                Dec RDi
                Mov RAx, Data.ZBuffer
                Mov RBx, Data.Area
                LEA R10, [ RDi * 4 + RAx ]
                LEA R11, [ RDi * 4 + RBx ]
               {$IfDef PreFetch}
                PreFetch [ R10 ]
               {$EndIf}
                MovSD Xmm7, Where.V
                MovSD Xmm8, Delta.V
                MovSD Xmm9, Hold1
                MovSXD R12, Where_X
                Mov R15d, Data.Image_Width
                @Repeat1:
               { If ( Where_X > 0 ) and ( Where.V > 0.0 ) then }
                Test R12d, R12d
                JLE @Skip1
                ComISD Xmm7, Hold0
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                VDivSD Xmm1, Xmm9, Xmm7
               {$IfDef PreFetch}
                PreFetch [ R10 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm2, Xmm1
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                ComISS Xmm2, [ R10 ]
                JNBE @Skip1
               { Check_Z := Trunc( Where_A ) }
                CvtSD2SI EDx, Xmm1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                MovSD Xmm3, WhereT.I
                MovSD Xmm4, WhereT.J
                MulSD Xmm3, Xmm1
                MulSD Xmm4, Xmm1
                CvtSD2SI EBx, Xmm3
                CvtSD2SI EAx, Xmm4
                Mov Check_Z, EDx
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                Test EBx, EBx
                JL @Skip1
                Test EAx, EAx
                JL @Skip1
                Mov EDx, Data.Texture_Width
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
                Cmp EBx, EDx
                JGE @Skip1
                MovSXD RSi, EBx
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul EDx
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov RBx, Data.Texture
                Add RSi, RAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ RSi * 4 + RBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ RSi * 4 + RBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov My_Color, EAx
                MovSS [ R10 ], Xmm2
               { My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z ) }
               { New_Depth := Big_Value - Check_Z }
                MovSXD R14, Local_Big_Value
                MovSXD R13, Check_Z
                Mov RCx, R14
                Sub RCx, R13
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( My_Color.Red * New_Depth ) ) div Big_Value }
                MovZX RBx, Data.Far_Color.Red
                Mov New_Depth, ECx
                MovZX RAx, My_Color.Red
                IMul RBx, R13
                IMul RCx
                Add RAx, RBx
                CQO
                IDiv R14
                PrefetchW [ R11 ]
                Mov My_Shade.Red, Al
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( My_Color.Blue * New_Depth ) ) div Big_Value }
                MovZX RBx, Data.Far_Color.Blue
                MovZX RAx, My_Color.Blue
                IMul RBx, R13
                IMul RCx
                Add RAx, RBx
                CQO
                IDiv R14
                PrefetchW [ R11 + 4 ]
                Mov My_Shade.Blue, Al
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) + ( My_Color.Green * New_Depth ) ) div Big_Value }
                MovZX RBx, Data.Far_Color.Green
                MovZX RAx, My_Color.Green
                IMul RBx, R13
                IMul RCx
                Add RAx, RBx
                CQO
                IDiv R14
                Mov My_Shade.Green, Al
               { My_Shade.Alpha := My_Color.Alpha }
                MovZX RCx, My_Color.Alpha
                Mov My_Shade.Alpha, Cl
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) }
                Test Cx, Cx
                JZ @Skip1
                Cmp Cl, $FF
                JNE @Skip
                Mov EAx, My_Shade
                Mov [ R11 ], EAx
                Jmp @Skip1
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Shade
                PMovZXBW Xmm2, [ R11 ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ R11 ], Xmm0
               {$Else}
                Mov R8d, $100
                Mov [ R11 ].Image_Element.Alpha, Cl
                Sub R8d, ECx
                Mov RDi, R11
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, My_Shade.Red
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, My_Shade.Blue
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Shade.Green
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Skip1:
               { Inc( MOffset ) }
                LEA R10, [ R10 + 4 ]  { Add R10, 4 }
                LEA R11, [ R11 + 4 ]  { Add R11, 4 }
               { WhereT := WhereT + DeltaT }
                AddPD Xmm5, Xmm6
               { Where.V := Where.V + Delta.V }
                AddSD Xmm7, Xmm8
               { Inc( Where_X ) }
                Inc R12
                MovUPD WhereT, Xmm5
                MovSD Where.V, Xmm7
               { Dec( Amount ) }
                Dec Amount
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Cmp R12d, R15d
                JLE @Repeat1
                @Skip4:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FLd qword ptr Where.Side_Record_Type.V
                FDiv
               { Check_Z := Trunc( Where_A ) }
                FISt Check_Z
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.I
                Fld dword ptr Where_A
                FMul
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd dword ptr Where_A
                FMul
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL !Skip1
                Cmp ESi, Data.Pass_Data_Type.Texture_Width
                JGE !Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL !Skip1
                Cmp EAx, Data.Pass_Data_Type.Texture_Height
                JGE !Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul dword ptr Data.Pass_Data_Type.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Pass_Data_Type.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE !Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov My_Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z ) }
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Big_Value
                Sub ECx, Check_Z
                Mov New_Depth, ECx
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( My_Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Red
                IMul dword ptr Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, byte ptr My_Color.Image_Element.Red
                IMul dword ptr New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Red, Al
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( My_Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Blue
                IMul dword ptr Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, byte ptr My_Color.Image_Element.Blue
                IMul dword ptr New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Blue, Al
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) +
                                     ( My_Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Green
                IMul dword ptr Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, byte ptr My_Color.Image_ELement.Green
                IMul dword ptr New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Green, Al
               { My_Shade.Alpha := My_Color.Alpha }
                MovZX EAx, byte ptr My_Color.Image_Element.Alpha
                Mov My_Shade.Image_Element.Alpha, Al
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) }
                Test EAx, EAx
                JZ !Skip1
                Mov EBx, Data.Pass_Data_Type.Area
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, My_Shade
                Mov [ EDi * 4 + EBx ], EAx
                Jmp !Skip1
                !Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
                Mov Al, My_Shade.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Shade.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Shade.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDi
                !Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd qword ptr DeltaT.Texture_Record_Type.I
                FAdd
               { Inc( Where_X ) }
                Inc dword ptr Where_X
                FStP qword ptr WhereT.Texture_Record_Type.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd qword ptr DeltaT.Texture_Record_Type.J
                FAdd
               { Inc( MOffset ) }
                Inc EDi
                FStP qword ptr WhereT.Texture_Record_Type.J
               { Where.V := Where.V + Delta.V }
                FLd qword ptr Where.Side_Record_Type.V
                Fld qword ptr Delta.Side_Record_Type.V
                FAdd
               { Dec( Amount ) }
                Dec dword ptr Amount
                FStP qword ptr Where.Side_Record_Type.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Skip4:
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FDiv Where.V
               { Check_Z := Trunc( Where_A ) }
                FISt Check_Z
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd WhereT.I
                FMul Where_A
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd WhereT.J
                FMul Where_A
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL @Skip1
                Cmp ESi, Data.Texture_Width
                JGE @Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL @Skip1
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul Data.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.ZBuffer
                Mov My_Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z ) }
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Big_Value
                Sub ECx, Check_Z
                Mov New_Depth, ECx
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( My_Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Red
                IMul Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, My_Color.Red
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv Big_Value
                Mov My_Shade.Red, Al
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( My_Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Blue
                IMul Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, My_Color.Blue
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv Big_Value
                Mov My_Shade.Blue, Al
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) +
                                     ( My_Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Green
                IMul Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, My_Color.Green
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv Big_Value
                Mov My_Shade.Green, Al
               { My_Shade.Alpha := My_Color.Alpha }
                MovZX EAx, My_Color.Alpha
                Mov My_Shade.Alpha, Al
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) }
                Test EAx, EAx
                JZ @Skip1
                Mov EBx, Data.Area
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Shade
                Mov [ EDi * 4 + EBx ], EAx
                Jmp @Skip1
                @Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Shade.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Shade.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Shade.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDi
                @Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd WhereT.I
                FAdd DeltaT.I
               { Inc( Where_X ) }
                Inc Where_X
                FStP WhereT.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd WhereT.J
                FAdd DeltaT.J
               { Inc( MOffset ) }
                Inc EDi
                FStP WhereT.J
               { Where.V := Where.V + Delta.V }
                FLd Where.V
                FAdd Delta.V
               { Dec( Amount ) }
                Dec Amount
                FStP Where.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Skip4:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Asm
                       (* Where_A := Hold1 / Where.V *)
                        FLdD D2, Hold1
                        FLdD D3, Where.V
                        FDivD D5, D2, D3
                        FStD D5, WhereADouble
                        FCvtSD S0, D5
                       (* Check_Z := Trunc( Where_A ) *)
                        FtoSID S1, D5
                        FStS S0, Where_A
                        FStS S1, Check_Z
                      End [ 'S0', 'S1', 'D2', 'D3', 'D5' ];
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Asm
                              FLdD D5, WhereADouble
                             (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                              FLdD D0, WhereT.I
                             (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                              FLdD D1, WhereT.J
                              FMulD D0, D0, D5
                              FMulD D1, D1, D5
                              FtoSID S0, D0
                              FtoSID S2, D1
                              FStS S0, Calc_I
                              FStS S2, Calc_J
                            End [ 'R1', 'R2', 'S0', 'S2', 'D0', 'D1', 'D5' ];
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Asm
                                   (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
                                    LdR R1, Calc_J
                                    LdR R2, Calc_I
                                    LdR R0, Data.Texture_Width
                                   (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                                    LdR R3, Data.Texture
                                    MlA R0, R0, R1, R2
                                    LdR R0, [ R3, R0, LSL #2 ]
                                    StR R0, My_Color
                                  End [ 'R0', 'R1', 'R2', 'R3' ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Asm
                                         (* Data.ZBuffer^[ MOffset ] := Where_A *)
                                          LdR R7, MOffset
                                          LdR R1, Data.ZBuffer
                                          Sub R7, R7, #1
                                          FLdS S0, Where_A
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                        End [ 'R1', 'R2', 'R7', 'S0' ];
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Asm
                                          LdR R7, MOffset
                                          LdR R1, Data.Area
                                          Sub R7, R7, #1
                                         (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) *)
                                          LdRB R4, My_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, My_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, My_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, My_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, My_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                      End;
                                End;
                          End;
                    End;
                Asm
                  LdR R7, MOffset
                  LdR R8, Amount
                  LdR R9, Where_X
                  FLdD D0, WhereT.I
                  FLdD D1, WhereT.J
                  FLdD D3, Where.V
                  FLdD D4, Delta.V
                  FLdD D6, DeltaT.I
                  FLdD D7, DeltaT.J
                 (* WhereT.I := WhereT.I + DeltaT.I *)
                  FAddD D0, D0, D6
                 (* WhereT.J := WhereT.J + DeltaT.J *)
                  FAddD D1, D1, D7
                 (* Where.V := Where.V + Delta.V *)
                  FAddD D3, D3, D4
                 (* Inc( Where_X ) *)
                  Add R9, R9, #1
                 (* Inc( MOffset ) *)
                  Add R7, R7, #1
                 (* Dec( Amount ) *)
                  SubS R8, R8, #1
                  StR R7, MOffset
                  StR R8, Amount
                  StR R9, Where_X
                  FStD D0, WhereT.I
                  FStD D1, WhereT.J
                  FStD D3, Where.V
                End [ 'R7', 'R8', 'R9', 'D0', 'D1', 'D3', 'D4', 'D6', 'D7' ];
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := Hold1 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Texture := Data.Texture;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Local_TextureWidth := Data.Texture_Width;
              Local_TextureHeight := Data.Texture_Height;
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Asm
                       (* Where_A := Hold1 / Where.V *)
                        LdR D2, Hold1
                        LdR D3, Where.V
                        FDiv D4, D2, D3
                        FCvt S0, D4
                        StR D4, WhereADouble
                       (* Check_Z := Trunc( Where_A ) *)
                        FCvTZS W0, D4
                        StR S0, Where_A
                        StR W0, Check_Z
                      End [ 'W0', 'S0', 'D2', 'D3', 'D4' ];
                      If Local_ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Asm
                             (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                             (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                              LdP D0, D1, WhereT
                              LdR D2, WhereADouble
                              FMul D0, D0, D2
                              FMul D1, D1, D2
                              FCvTZS W0, D0
                              FCvTZS W1, D1
                              StR W0, Calc_I
                              StR W1, Calc_J
                            End [ 'W0', 'W1', 'D0', 'D1', 'D2' ];
                            If ( Calc_I < Local_TextureWidth ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Local_TextureHeight ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Asm
                                   (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
                                    LdR W0, Local_TextureWidth
                                    LdR W1, Calc_J
                                    LdR W2, Calc_I
                                   (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                                    LdR X3, Local_Texture
                                    MAdd W0, W0, W1, W2
                                    LdR W0, [ X3, X0, LSL #2 ]
                                    StR W0, My_Color
                                  End [ 'X0', 'W1', 'W2', 'X3' ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Asm
                                         (* Data.ZBuffer^[ MOffset ] := Where_A *)
                                          LdRSW X0, MOffset
                                          LdR X1, Local_ZBuffer
                                          Sub X0, X0, #1
                                          LdR S0, Where_A
                                          Add X2, X1, X0, LSL #2
                                          StR S0, [ X2 ]
                                        End [ 'X0', 'X1', 'X2', 'S0' ];
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Asm
                                          LdRSW X7, MOffset
                                          LdR X1, Local_Area
                                          Sub X7, X7, #1
                                         (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) *)
                                          LdRB W4, My_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, My_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster4}
                                          LdR S0, My_Shade           (* Source *)
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]             (* Destination *)
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dup V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                          Sub W5, W5, W4
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, My_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, My_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, My_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7',
                                              'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                      End;
                                End;
                          End;
                    End;
               {$IfDef Faster5}
                Asm
                 (* Where.V := Where.V + Delta.V *)
                  LdR D0, Where.V
                  LdR D1, Delta.V
                 (* WhereT := WhereT + DeltaT *)
                  LdR Q2, WhereT
                  LdR Q3, DeltaT
                 (* Inc( MOffset ) *)
                  LdR W1, MOffset
                 (* Dec( Amount ) *)
                  LdR W2, Amount
                 (* Inc( Where_X ) *)
                  LdR W3, Where_X
                  FAdd D0, D0, D1
                 {$IfDef Neon}
                  FAdd V2.2D, V2.2D, V3.2D
                 {$Else}
                  .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
                 {$EndIf}
                  StR D0, Where.V
                  StR Q2, WhereT
                  Add W1, W1, #1
                  Sub W2, W2, #1
                  Add W3, W3, #1
                  StR W1, MOffset
                  StR W2, Amount
                  StR W3, Where_X
                End [ 'W1', 'W2', 'W3', 'X4', 'X5', 'D0', 'D1', 'Q2', 'Q3' ];
               {$Else}
                Asm
                 (* WhereT := WhereT + DeltaT *)
                  LdP D0, D1, WhereT
                  LdP D2, D3, DeltaT
                 (* Where.V := Where.V + Delta.V *)
                  LdR D4, Where.V
                  LdR D5, Delta.V
                  LdR W0, MOffset
                  LdR W1, Amount
                  LdR W2, Where_X
                  FAdd D0, D0, D2
                  FAdd D1, D1, D3
                  FAdd D4, D4, D5
                 (* Inc( MOffset ) *)
                  Add W0, W0, #1
                 (* Dec( Amount ) *)
                  Sub W1, W1, #1
                 (* Inc( Where_X ) *)
                  Add W2, W2, #1
                  StR W0, MOffset
                  StR W1, Amount
                  StR W2, Where_X
                  StP D0, D1, WhereT
                  StR D4, Where.V
                End [ 'W0', 'W1', 'W2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5' ];
               {$EndIf} {Faster5}
              Until ( Amount <= 0 ) or ( Where_X > Local_ImageWidth );
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw Shaded Textured Line.

    As previously defined.

***************************************)

    Procedure Draw_Shaded_Texture_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Shaded_Texture_Line';
      Var
        Delta,
        Where: Side_Record_Type;
        DeltaT,
        WhereT: Texture_Record_Type;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area,
        Local_Texture: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth,
        Local_TextureWidth,
        Local_TextureHeight: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        Where_A: Single;
        Calc_I,
        Calc_J,
        Amount,
        Where_S,
        Delta_S,
        MOffset,
        Where_X,
        My_Shade,
        My_X_Left,
        My_X_Right,
        Texture_Offset: LongInt;
        My_Pixel,
        My_Color: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sizes if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( Data.My_S_Left, Data.My_S_Right, SizeOf( Data.My_S_Left ) );
              Exchange( Data.My_LeftT, Data.My_RightT, SizeOf( Data.My_LeftT ) );
              Exchange( Data.Our_Left, Data.Our_Right, SizeOf( Data.Our_Left ) );
            End;
       { Draw the line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and ( Data.Our_Left.V > 0.0 ) and
           ( Data.Our_Right.V > 0.0 )
          then
            Begin
              MOffset := Data.My_Index + My_X_Left;
              WhereT := Data.My_LeftT;
              Where.V := Data.Our_Left.V;
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
              Amount := Succ( My_X_Right - My_X_Left );
              DeltaT.I := ( Data.My_RightT.I - Data.My_LeftT.I ) / Amount;
              DeltaT.J := ( Data.My_RightT.J - Data.My_LeftT.J ) / Amount;
              Delta.V := ( Data.Our_Right.V - Data.Our_Left.V ) / Amount;
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                    WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                    Where_S := Where_S - ( Delta_S * Where_X );
                    Where.V := Where.V - ( Delta.V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Asm
                ClD
               { Repeat }
                MovSXD RDi, MOffset
                MovUPD Xmm4, WhereT
                MovUPD Xmm5, DeltaT
                Dec RDi
                Mov RAx, Data.ZBuffer
                Mov RBx, Data.Area
                LEA R10, [ RDi * 4 + RAx ]
                LEA R9, [ RDi * 4 + RBx ]
                MovSXD R11, Where_X
               {$IfDef PreFetch}
                PreFetch [ R10 ]
               {$EndIf}
                MovSD Xmm6, Where.V
                MovSD Xmm8, Hold1
                MovSD Xmm9, Delta.V
                MovSXD R12, Delta_S
                Mov R13d, Data.Image_Width
                @Repeat1:
               { If Where_X > 0 then }
                Test R11d, R11d
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                VDivSD Xmm7, Xmm8, Xmm6
               {$IfDef PreFetch}
                PreFetch [ R10 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm7
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                ComISS Xmm0, [ R10 ]
                JNBE @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                MovSD Xmm2, WhereT.I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                MovSD Xmm3, WhereT.J
                MulSD Xmm2, Xmm7
                MulSD Xmm3, Xmm7
                PrefetchW [ R9 ]
                CvtSD2SI EBx, Xmm2
                CvtSD2SI EAx, Xmm3
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                Test EBx, EBx
                JL @Skip1
                Test EAx, EAx
                JL @Skip1
                Mov EDx, Data.Texture_Width
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
                Cmp EBx, EDx
                JGE @Skip1
                MovSXD RSi, EBx
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul EDx
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov RBx, Data.Texture
                Add RSi, RAx
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ RSi * 4 + RBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ RSi * 4 + RBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                MovSS [ R10 ], Xmm0
                Mov My_Color, EAx
               { My_Shade := Where_S shr Shift_Value } {16}
                MovZX ECx, word ptr Where_S + 2
               {$IfDef Faster3}
               { My_Pixel.Red := ( My_Color.Red * My_Shade ) shr 8 }
               { My_Pixel.Blue := ( My_Color.Blue * My_Shade ) shr 8 }
               { My_Pixel.Green := ( My_Color.Green * My_Shade ) shr 8 }
                PMovZXBD Xmm0, My_Color
                MovD Xmm1, ECx
                PShufD Xmm1, Xmm1, 0
                PMulLD Xmm0, Xmm1
                PExtrB My_Pixel.Blue, Xmm0, 1
                PExtrB My_Pixel.Green, Xmm0, 5
                PExtrB My_Pixel.Red, Xmm0, 9
               {$Else}
               { My_Pixel.Red := ( My_Color.Red * My_Shade ) shr 8 }
                MovZX EAx, My_Color.Red
                Mul Cx
                Mov My_Pixel.Red, Ah
               { My_Pixel.Blue := ( My_Color.Blue * My_Shade ) shr 8 }
                MovZX EAx, My_Color.Blue
                Mul Cx
                Mov My_Pixel.Blue, Ah
               { My_Pixel.Green := ( My_Color.Green * My_Shade ) shr 8 }
                MovZX EAx, My_Color.Green
                Mul Cx
                Mov My_Pixel.Green, Ah
               {$EndIf} {Faster3}
               { My_Pixel.Alpha := My_Color.Alpha }
                MovZX RCx, My_Color.Alpha
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) }
                Mov My_Pixel.Alpha, Cl
                Test Cx, Cx
                JZ @Skip1
                Cmp Cl, $FF
                JNE @Skip
                Mov EAx, My_Pixel
                Mov [ R9 ], EAx
                Jmp @Skip1
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Pixel
                PMovZXBW Xmm2, [ R9 ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ R9 ], Xmm0
               {$Else}
                Mov R8d, $100
                Mov [ R9 ].Image_Element.Alpha, Cl
                Sub R8d, ECx
                Mov RDi, R9
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, My_Pixel.Red
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, My_Pixel.Blue
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Pixel.Green
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Skip1:
               { Inc( MOffset ) }
                LEA R9, [ R9 + 4 ]    { Add R9, 4 }
                LEA R10, [ R10 + 4 ]  { Add R10, 4 }
               { Inc( Where_S, Delta_S ) }
                Add Where_S, R12d
               { WhereT := WhereT + DeltaT }
                AddPD Xmm4, Xmm5
               { Where.V := Where.V + Delta.V }
                AddSD Xmm6, Xmm9
                MovUPD WhereT, Xmm4
               { Inc( Where_X ) }
                Inc R11
               { Dec( Amount ) }
                Dec Amount
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Cmp R11d, R13d
                JLE @Repeat1
                @Skip4:
                MovSD Where.V, Xmm6
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13',
                     'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FLd qword ptr Where.Side_Record_Type.V
                FDiv
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd Where_A
                FMul
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd Where_A
                FMul
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL !Skip1
                Cmp ESi, Data.Pass_Data_Type.Texture_Width
                JGE !Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL !Skip1
                Cmp EAx, Data.Pass_Data_Type.Texture_Height
                JGE !Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul dword ptr Data.Pass_Data_Type.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Pass_Data_Type.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE !Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov My_Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { My_Shade := Where_S shr Shift_Value } {16}
                Mov ECx, Where_S
                SAR ECx, Shift_Value
               { My_Pixel.Red := ( My_Color.Red * My_Shade ) shr 8 }
                MovZX EAx, byte ptr My_Color.Image_Element.Red
                Mul Cx
                Mov My_Pixel.Image_Element.Red, Ah
               { My_Pixel.Blue := ( My_Color.Blue * My_Shade ) shr 8 }
                MovZX EAx, byte ptr My_Color.Image_Element.Blue
                Mul Cx
                Mov My_Pixel.Image_Element.Blue, Ah
               { My_Pixel.Green := ( My_Color.Green * My_Shade ) shr 8 }
                MovZX EAx, byte ptr My_Color.Image_Element.Green
                Mul Cx
                Mov My_Pixel.Image_Element.Green, Ah
               { My_Pixel.Alpha := My_Color.Alpha }
                MovZX EAx, byte ptr My_Color.Image_Element.Alpha
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) }
                Mov EBx, Data.Pass_Data_Type.Area
                Mov My_Pixel.Image_Element.Alpha, Al
                Test EAx, EAx
                JZ !Skip1
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, My_Pixel
                Mov [ EDi * 4 + EBx ], EAx
                Jmp !Skip1
                !Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
                Mov Al, My_Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Pixel.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Pixel.Image_ELement.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDi
                !Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd qword ptr DeltaT.Texture_Record_Type.I
                FAdd
               { Inc( Where_S, Delta_S ) }
                Mov EAx, Delta_S
                FStP qword ptr WhereT.Texture_Record_Type.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd qword ptr DeltaT.Texture_Record_Type.J
                FAdd
                Add Where_S, EAx
               { Inc( Where_X ) }
                Inc dword ptr Where_X
                FStP qword ptr WhereT.Texture_Record_Type.J
               { Where.V := Where.V + Delta.V }
                FLd qword ptr Where.Side_Record_Type.V
               { Inc( MOffset ) }
                Inc EDi
                FLd qword ptr Delta.Side_Record_TYpe.V
                FAdd
               { Dec( Amount ) }
                Dec dword ptr Amount
                FStP qword ptr Where.Side_Record_Type.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Skip4:
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FDiv Where.V
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd WhereT.I
                FMul Where_A
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd WhereT.J
                FMul Where_A
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL @Skip1
                Cmp ESi, Data.Texture_Width
                JGE @Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL @Skip1
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul Data.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.ZBuffer
                Mov My_Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { My_Shade := Where_S shr Shift_Value } {16}
                Mov Cx, word ptr Where_S + 2
               { My_Pixel.Red := ( My_Color.Red * My_Shade ) shr 8 }
                MovZX EAx, My_Color.Red
                Mul Cx
                Mov My_Pixel.Red, Ah
               { My_Pixel.Blue := ( My_Color.Blue * My_Shade ) shr 8 }
                MovZX EAx, My_Color.Blue
                Mul Cx
                Mov My_Pixel.Blue, Ah
               { My_Pixel.Green := ( My_Color.Green * My_Shade ) shr 8 }
                MovZX EAx, My_Color.Green
                Mul Cx
                Mov My_Pixel.Green, Ah
               { My_Pixel.Alpha := My_Color.Alpha }
                MovZX EAx, My_Color.Alpha
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) }
                Mov EBx, Data.Area
                Mov My_Pixel.Alpha, Al
                Test EAx, EAx
                JZ @Skip1
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Pixel
                Mov [ EDi * 4 + EBx ], EAx
                Jmp @Skip1
                @Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDi
                @Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd WhereT.I
                FAdd DeltaT.I
               { Inc( Where_S, Delta_S ) }
                Mov EAx, Delta_S
                FStP WhereT.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd WhereT.J
                FAdd DeltaT.J
                Add Where_S, EAx
               { Inc( Where_X ) }
                Inc Where_X
                FStP WhereT.J
               { Where.V := Where.V + Delta.V }
                FLd Where.V
               { Inc( MOffset ) }
                Inc EDi
                FAdd Delta.V
               { Dec( Amount ) }
                Dec Amount
                FStP Where.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Skip4:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where.V
                FLdD D4, Delta.V
                FLdD D6, DeltaT.I
                FLdD D7, DeltaT.J
                FLdD D8, WhereT.I
                FLdD D9, WhereT.J
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Where_A := Hold1 / Where.V *)
                FDivD D5, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Where_A then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D5
                Add R6, R1, R7, LSL #2
                FStS S0, Where_A
                FLdS S1, [ R6 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                FMulD D0, D8, D5
               (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                FMulD D1, D9, D5
                FtoSID S0, D0
                FtoSID S2, D1
                FMRS R2, S0 (* R2 gets Calc_I *)
                FMRS R1, S2 (* R1 gets Calc_J *)
               (* If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                     ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then *)
                Cmp R1, #0
                BLt .LSkip
                Cmp R2, #0
                BLt .LSkip
                LdR R0, Data.Texture_Width
                LdR R3, Data.Texture_Height
                Cmp R2, R0
                BGE .LSkip
                Cmp R1, R3
                BGE .LSkip
               (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
               (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                LdR R3, Data.Texture
                MlA R0, R0, R1, R2
                LdR R0, [ R3, R0, LSL #2 ]
                StR R0, My_Color
               (* If My_Color.Alpha <> 0 then *)
                LdRB R4, My_Color.Alpha
                Cmp R4, #0
                BEq .LSkip
               (* Data.ZBuffer^[ MOffset ] := Where_A *)
                FLdS S0, Where_A
                FStS S0, [ R6 ]
               (* My_Shade := byte( Where_S shr Shift_Value ) *)
                LdR R0, Where_S
               (* My_Pixel := Internal_Calculate_Shade( My_Color, My_Shade ) *)
                LdRB R1, My_Color.Red
                LSR R0, R0, Shift_Value
                LdRB R2, My_Color.Blue
                And R0, R0, #0xFF
                LdRB R3, My_Color.Green
                Mul R1, R1, R0
                Mul R2, R2, R0
                Mul R3, R3, R0
                LSR R1, R1, #8
                LSR R2, R2, #8
                LSR R3, R3, #8
                StRB R1, My_Pixel.Red
                StRB R2, My_Pixel.Blue
                StRB R3, My_Pixel.Green
                StRB R4, My_Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) *)
                LdR R1, Data.Area
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, My_Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, My_Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, My_Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, My_Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
                LdR R0, Where_S
                LdR R1, Delta_S
               (* WhereT.I := WhereT.I + DeltaT.I *)
                FAddD D0, D8, D6
               (* WhereT.J := WhereT.J + DeltaT.J *)
                FAddD D1, D9, D7
                FCpyD D8, D0 (* In case of vector mode *)
                FCpyD D9, D1 (* In case of vector mode *)
               (* Inc( Where_S, Delta_S ) *)
                Add R0, R0, R1
               (* Where.V := Where.V + Delta.V *)
                FAddD D3, D3, D4
               (* Inc( Where_X ) *)
                Add R9, R9, #1
                StR R0, Where_S
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9',
                    'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := Hold1 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := byte( Where_S shr Shift_Value );
                                        My_Pixel := Internal_Calculate_Shade( My_Color, My_Shade );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                                      End;
                                End;
                          End;
                    End;
                Inc( Where_S, Delta_S );
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( Where_X );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( MOffset );
                Where.V := Where.V + Delta.V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Texture := Data.Texture;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Local_TextureWidth := Data.Texture_Width;
              Local_TextureHeight := Data.Texture_Height;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                Sub X7, X7, #1
                LdR D4, Delta.V
                LdR D6, Where.V
                LdR D7, Hold1
                LdP D8, D9, WhereT
                LdR X10, Local_ZBuffer
                LdR W11, Where_S
                LdR W12, Delta_S
                LdR W13, Local_ImageWidth
                LdRSW X14, Local_TextureWidth
                LdRSW X15, Local_TextureHeight
                LdR X16, Local_Texture
                LdR X17, Local_Area
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Where_A := Hold1 / Where.V *)
                FDiv D5, D7, D6
               (* If Data.ZBuffer^[ MOffset ] > Where_A then *)
                Add X6, X10, X7, LSL #2
                FCvt S0, D5
                LdR S1, [ X6 ]
                StR S0, Where_A
                FCmp S1, S0
                B.LE .LSkip
               (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                FMul D0, D8, D5
               (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                FMul D1, D9, D5
                FCvTZS X2, D0
                FCvTZS X1, D1
               (* If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                     ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then *)
                Cmp X1, XZR
                B.Lt .LSkip
                Cmp X2, XZR
                B.Lt .LSkip
                Cmp X2, X14
                B.GE .LSkip
                Cmp X1, X15
                B.GE .LSkip
               (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
               (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                MAdd X0, X14, X1, X2
                LdR W0, [ X16, X0, LSL #2 ]
                StR W0, My_Color
               (* If My_Color.Alpha <> 0 then *)
                LdRB W4, My_Color.Alpha
                CBZ W4, .LSkip
               (* Data.ZBuffer^[ MOffset ] := Where_A *)
                LdR S0, Where_A
                StR S0, [ X6 ]
               (* My_Shade := byte( Where_S shr Shift_Value ) *)
                LSR W0, W11, Shift_Value
               (* My_Pixel := Internal_Calculate_Shade( My_Color, My_Shade ) *)
                LdRB W1, My_Color.Red
                LdRB W2, My_Color.Blue
                LdRB W3, My_Color.Green
                And W0, W0, #0xFF
                Mul W1, W1, W0
                Mul W2, W2, W0
                Mul W3, W3, W0
                LSR W1, W1, #8
                LSR W2, W2, #8
                LSR W3, W3, #8
                StRB W1, My_Pixel.Red
                StRB W2, My_Pixel.Blue
                StRB W3, My_Pixel.Green
                StRB W4, My_Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) *)
                Add X2, X17, X7, LSL #2
                Cmp W4, #0xFF
                B.NE .LOver
                LdR W0, My_Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
               {$IfDef Faster4}
                LdR S0, My_Pixel           (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, My_Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, My_Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, My_Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
                LdP D0, D1, DeltaT
               (* WhereT.I := WhereT.I + DeltaT.I *)
                FAdd D8, D8, D0
               (* WhereT.J := WhereT.J + DeltaT.J *)
                FAdd D9, D9, D1
               (* Inc( Where_S, Delta_S ) *)
                Add W11, W11, W12
               (* Where.V := Where.V + Delta.V *)
                FAdd D6, D6, D4
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W13
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'W11', 'W12', 'W13', 'X14', 'X15',
                    'X16', 'X17', 'S0', 'S1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9',
                    'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := byte( Where_S shr Shift_Value );
                                        My_Pixel := Internal_Calculate_Shade( My_Color, My_Shade );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                                      End;
                                End;
                          End;
                    End;
                Inc( Where_S, Delta_S );
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( Where_X );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( MOffset );
                Where.V := Where.V + Delta.V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := byte( Where_S shr Shift_Value );
                                        My_Pixel := Internal_Calculate_Shade( My_Color, My_Shade );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( Where_S, Delta_S );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw Shaded Textured Line with depth.

    As previously defined.

*************************************************)

    Procedure Draw_Shaded_Texture_Depth_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Shaded_Texture_Depth_Line';
      Var
        Delta,
        Where: Side_Record_Type;
        DeltaT,
        WhereT: Texture_Record_Type;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
        Local_Big_Value: LongInt;
       {$EndIf}
       {$IfDef Arm}
        Hold1,
        WhereADouble: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area,
        Local_Texture: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
        Local_TextureWidth,
        Local_TextureHeight: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
        New_Depth: LongInt;
       {$EndIf} {Optimize}
        Where_A: Single;
        Calc_I,
        Calc_J,
        Calc_S,
        Amount,
        Where_S,
        Delta_S,
        MOffset,
        Where_X,
        Check_Z,
        My_X_Left,
        My_X_Right,
        Texture_Offset: LongInt;
        Color,
        My_Pixel,
        My_Shade,
        My_Color: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if necessary }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( Data.My_S_Left, Data.My_S_Right, SizeOf( Data.My_S_Left ) );
              Exchange( Data.My_LeftT, Data.My_RightT, SizeOf( Data.My_LeftT ) );
              Exchange( Data.Our_Left, Data.Our_Right, SizeOf( Data.Our_Left ) );
            End;
       { Now draw the scan line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and ( Data.Our_Left.V > 0.0 ) and
           ( Data.Our_Right.V > 0.0 )
          then
            Begin
              MOffset := Data.My_Index + My_X_Left;
              WhereT := Data.My_LeftT;
              Where.V := Data.Our_Left.V;
              Where_S := Trunc( Data.My_S_Left * Shift_Control );
              Amount := Succ( My_X_Right - My_X_Left );
              DeltaT.I := ( Data.My_RightT.I - Data.My_LeftT.I ) / Amount;
              DeltaT.J := ( Data.My_RightT.J - Data.My_LeftT.J ) / Amount;
              Delta.V := ( Data.Our_Right.V - Data.Our_Left.V ) / Amount;
              Delta_S := Trunc( ( ( Data.My_S_Right - Data.My_S_Left ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                    WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                    Where_S := Where_S - ( Delta_S * Where_X );
                    Where.V := Where.V - ( Delta.V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Local_Big_Value := Big_Value;
              Asm
                ClD
               { Repeat }
                MovSXD RDi, MOffset
                MovUPD Xmm4, DeltaT
                MovSD Xmm5, Where.V
                Dec RDi
                Mov RAx, Data.ZBuffer
                Mov RBx, Data.Area
                LEA R11, [ RDi * 4 + RAx ]
                LEA R10, [ RDi * 4 + RBx ]
               {$IfDef PreFetch}
                PreFetch [ R11 ]
               {$EndIf}
                MovSD Xmm6, Hold1
                MovUPD Xmm7, WhereT
                MovSD Xmm8, Delta.V
                MovSXD R12, Delta_S
                MovSXD R13, Where_X
                Mov R14d, Data.Image_Width
                @Repeat1:
               { If Where_X > 0 then }
                Test R13d, R13d
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                VDivSD Xmm1, Xmm6, Xmm5
               {$IfDef PreFetch}
                PreFetch [ R11 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm1
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                ComISS Xmm0, [ R11 ]
                JNBE @Skip1
               { Check_Z := Trunc( Where_A ) }
                CvtSD2SI EDx, Xmm1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                MovSD Xmm2, WhereT.I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                MovSD Xmm3, WhereT.J
                MulSD Xmm2, Xmm1
                MulSD Xmm3, Xmm1
                CvtSD2SI EBx, Xmm2
                CvtSD2SI EAx, Xmm3
                Mov Check_Z, EDx
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                Test EBx, EBx
                JL @Skip1
                Test EAx, EAx
                JL @Skip1
                Mov EDx, Data.Texture_Width
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
                Cmp EBx, EDx
                JGE @Skip1
                MovSXD RSi, EBx
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul EDx
               { Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov RBx, Data.Texture
                Add RSi, RAx
               { If Color.Alpha <> 0 then }
                Cmp [ RSi * 4 + RBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ RSi * 4 + RBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov Color, EAx
                MovSS [ R11 ], Xmm0
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Local_Big_Value
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Red
                Sub ECx, Check_Z
                IMul Check_Z
                Mov New_Depth, ECx
                Mov RBx, RAx
                Mov RCx, RDx
                MovZX EAx, Color.Red
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
               { Calc_S := Where_S shr Shift_Value } {16}
                MovZX ECx, word ptr Where_S + 2
                IDiv Local_Big_Value
                PrefetchW [ R10 ]
                Mov Calc_S, ECx
                Mov My_Shade.Red, Al
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Blue
                IMul Check_Z
                Mov RBx, RAx
                Mov RCx, RDx
                MovZX EAx, Color.Blue
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
               { My_Color.Alpha := Color.Alpha }
                Mov Bl, Color.Alpha
                IDiv Local_Big_Value
                PrefetchW [ R10 + 4 ]
                Mov My_Color.Alpha, Bl
                Mov My_Shade.Blue, Al
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) + ( Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Green
                IMul Check_Z
                Mov RBx, RAx
                Mov RCx, RDx
                MovZX EAx, Color.Green
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv Local_Big_Value
                Mov My_Shade.Green, Al
               {$IfDef Faster3}
               { My_Color.Red := ( My_Shade.Red * Calc_S ) shr 8 }
               { My_Color.Blue := ( My_Shade.Blue * Calc_S ) shr 8 }
               { My_Color.Green := ( My_Shade.Green * Calc_S ) shr 8 }
                MovD Xmm1, Calc_S
                PMovZXBD Xmm0, My_Shade
                PShufD Xmm1, Xmm1, 0
                PMulLD Xmm0, Xmm1
                PExtrB My_Color.Blue, Xmm0, 1
                PExtrB My_Color.Green, Xmm0, 5
                PExtrB My_Color.Red, Xmm0, 9
               {$Else}
                Mov EBx, Calc_S
               { My_Color.Red := ( My_Shade.Red * Calc_S ) shr 8 }
                MovZX EAx, My_Shade.Red
                Mul Bx
                Mov My_Color.Red, Ah
               { My_Color.Blue := ( My_Shade.Blue * Calc_S ) shr 8 }
                MovZX EAx, My_Shade.Blue
                Mul Bx
                Mov My_Color.Blue, Ah
               { My_Color.Green := ( My_Shade.Green * Calc_S ) shr 8 }
                MovZX EAx, My_Shade.Green
                Mul Bx
                Mov My_Color.Green, Ah
               {$EndIf} {Faster3}
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX RCx, My_Color.Alpha
                Test Cx, Cx
                JZ @Skip1
                Cmp Cl, $FF
                JNE @Skip
                Mov EAx, My_Color
                Mov [ R10 ], EAx
                Jmp @Skip1
                @Skip:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Color
                PMovZXBW Xmm2, [ R10 ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ R10 ], Xmm0
               {$Else}
                Mov R8d, $100
                Mov [ R10 ].Image_Element.Alpha, Cl
                Sub R8d, ECx
                Mov RDi, R10
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, My_Color.Red
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, My_Color.Blue
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Color.Green
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Skip1:
               { Inc( MOffset ) }
                LEA R11, [ R11 + 4 ]  { Add R11, 4 }
                LEA R10, [ R10 + 4 ]  { Add R10, 4 }
               { Inc( Where_S, Delta_S ) }
                Add Where_S, R12d
               { WhereT := WhereT + DeltaT }
                AddPD Xmm7, Xmm4
               { Where.V := Where.V + Delta.V }
                AddSD Xmm5, Xmm8
               { Inc( Where_X ) }
                Inc R13
                MovUPD WhereT, Xmm7
                MovSD Where.V, Xmm5
               { Dec( Amount ) }
                Dec Amount
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Cmp R13d, R14d
                JLE @Repeat1
                @Skip4:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FLd qword ptr Where.Side_Record_Type.V
                FDiv
               { Check_Z := Trunc( Where_A ) }
                FISt Check_Z
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd dword ptr Where_A
                FMul
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd dword ptr Where_A
                FMul
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL !Skip1
                Cmp ESi, Data.Pass_Data_Type.Texture_Width
                JGE !Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL !Skip1
                Cmp EAx, Data.Pass_Data_Type.Texture_Height
                JGE !Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul dword ptr Data.Pass_Data_Type.Texture_Width
               { Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Pass_Data_Type.Texture
                Add ESi, EAx
               { If Color.Alpha <> 0 then }
                Cmp byte ptr [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE !Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Big_Value
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Red
                Sub ECx, Check_Z
                IMul dword ptr Check_Z
                Mov New_Depth, ECx
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, byte ptr Color.Image_Element.Red
                IMul dword ptr New_Depth
                Add EAx, EBx
                AdC EDx, ECx
               { Calc_S := Where_S shr Shift_Value } {16}
                Mov ECx, Where_S
                SAR ECx, Shift_Value
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Red, Al
                Mov Calc_S, ECx
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Blue
                IMul dword ptr Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, byte ptr Color.Image_ELement.Blue
                IMul dword ptr New_Depth
                Add EAx, EBx
                AdC EDx, ECx
               { My_Color.Alpha := Color.Alpha }
                Mov Bl, Color.Image_Element.Alpha
                IDiv dword ptr Big_Value
                Mov My_Color.Image_Element.Alpha, Bl
                Mov My_Shade.Image_Element.Blue, Al
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) + ( Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Green
                IMul dword ptr Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, byte ptr Color.Image_Element.Green
                IMul dword ptr New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv dword ptr Big_Value
                Mov EBx, Data.Pass_Data_Type.Area
                Mov My_Shade.Image_Element.Green, Al
               { My_Color.Red := ( My_Shade.Red * Calc_S ) shr 8 }
                MovZX EAx, byte ptr My_Shade.Image_Element.Red
                Mul word ptr Calc_S
                Mov My_Color.Image_Element.Red, Ah
               { My_Color.Blue := ( My_Shade.Blue * Calc_S ) shr 8 }
                MovZX EAx, byte ptr My_Shade.Image_Element.Blue
                Mul word ptr Calc_S
                Mov My_Color.Image_ELement.Blue, Ah
               { My_Color.Green := ( My_Shade.Green * Calc_S ) shr 8 }
                MovZX EAx, byte ptr My_Shade.Image_Element.Green
                Mul word ptr Calc_S
                Mov My_Color.Image_Element.Green, Ah
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX EAx, byte ptr My_Color.Image_Element.Alpha
                Test EAx, EAx
                JZ !Skip1
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, My_Color
                Mov [ EDi * 4 + EBx ], EAx
                Jmp !Skip1
                !Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
                Mov Al, My_Color.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Color.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Color.Image_ELement.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDi
                !Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd qword ptr WhereT.Texture_Record_Type.I
               { Inc( MOffset ) }
                FLd qword ptr DeltaT.Texture_Record_Type.I
                Inc EDi
                FAdd
               { Inc( Where_S, Delta_S ) }
                Mov EAx, Delta_S
                FStP qword ptr WhereT.Texture_Record_Type.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd qword ptr DeltaT.Texture_Record_Type.J
                FAdd
                Add Where_S, EAx
                FStP qword ptr WhereT.Texture_Record_Type.J
               { Where.V := Where.V + Delta.V }
                FLd qword ptr Where.Side_Record_Type.V
                FLd qword ptr Delta.Side_Record_Type.V
               { Inc( Where_X ) }
                Inc dword ptr Where_X
                FAdd
               { Dec( Amount ) }
                Dec dword ptr Amount
                FStP qword ptr Where.Side_Record_Type.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Skip4:
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FDiv Where.V
               { Check_Z := Trunc( Where_A ) }
                FISt Check_Z
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd WhereT.I
                FMul Where_A
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd WhereT.J
                FMul Where_A
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL @Skip1
                Cmp ESi, Data.Texture_Width
                JGE @Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL @Skip1
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul Data.Texture_Width
               { Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Texture
                Add ESi, EAx
               { If Color.Alpha <> 0 then }
                Cmp byte ptr [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.ZBuffer
                Mov Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Big_Value
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Red
                Sub ECx, Check_Z
                IMul Check_Z
                Mov New_Depth, ECx
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, Color.Red
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
               { Calc_S := Where_S shr Shift_Value } {16}
                MovZX ECx, word ptr Where_S + 2
                IDiv Big_Value
                Mov My_Shade.Red, Al
                Mov Calc_S, ECx
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Blue
                IMul Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, Color.Blue
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
               { My_Color.Alpha := Color.Alpha }
                Mov Bl, Color.Alpha
                IDiv Big_Value
                Mov My_Color.Alpha, Bl
                Mov My_Shade.Blue, Al
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) + ( Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Green
                IMul Check_Z
                Mov EBx, EAx
                Mov ECx, EDx
                MovZX EAx, Color.Green
                IMul New_Depth
                Add EAx, EBx
                AdC EDx, ECx
                IDiv Big_Value
                Mov EBx, Data.Area
                Mov My_Shade.Green, Al
               { My_Color.Red := ( My_Shade.Red * Calc_S ) shr 8 }
                MovZX EAx, My_Shade.Red
                Mul word ptr Calc_S
                Mov My_Color.Red, Ah
               { My_Color.Blue := ( My_Shade.Blue * Calc_S ) shr 8 }
                MovZX EAx, My_Shade.Blue
                Mul word ptr Calc_S
                Mov My_Color.Blue, Ah
               { My_Color.Green := ( My_Shade.Green * Calc_S ) shr 8 }
                MovZX EAx, My_Shade.Green
                Mul word ptr Calc_S
                Mov My_Color.Green, Ah
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) }
                MovZX EAx, My_Color.Alpha
                Test EAx, EAx
                JZ @Skip1
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Color
                Mov [ EDi * 4 + EBx ], EAx
                Jmp @Skip1
                @Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDi
                @Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd WhereT.I
               { Inc( MOffset ) }
                Inc EDi
                FAdd DeltaT.I
               { Inc( Where_S, Delta_S ) }
                Mov EAx, Delta_S
                FStP WhereT.I
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd WhereT.J
                FAdd DeltaT.J
                Add Where_S, EAx
                FStP WhereT.J
               { Where.V := Where.V + Delta.V }
                FLd Where.V
               { Inc( Where_X ) }
                Inc Where_X
                FAdd Delta.V
               { Dec( Amount ) }
                Dec Amount
                FStP Where.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Skip4:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Asm
                       (* Where_A := Hold1 / Where.V *)
                        FLdD D2, Hold1
                        FLdD D3, Where.V
                        FDivD D5, D2, D3
                        FStD D5, WhereADouble
                        FCvtSD S0, D5
                       (* Check_Z := Trunc( Where_A ) *)
                        FtoSID S1, D5
                        FStS S0, Where_A
                        FStS S1, Check_Z
                      End [ 'D0', 'D2', 'D3', 'D5' ];
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Asm
                             (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                              FLdD D5, WhereADouble
                              FLdD D0, WhereT.I
                             (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                              FLdD D1, WhereT.J
                              FMulD D0, D0, D5
                              FMulD D1, D1, D5
                              FtoSID S0, D0
                              FtoSID S2, D1
                              FStS S0, Calc_I
                              FStS S2, Calc_J
                            End [ 'D0', 'D1', 'D5' ];
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Asm
                                   (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
                                    LdR R1, Calc_J
                                    LdR R2, Calc_I
                                    LdR R0, Data.Texture_Width
                                   (* Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                                    LdR R3, Data.Texture
                                    MlA R0, R0, R1, R2
                                    LdR R0, [ R3, R0, LSL #2 ]
                                    StR R0, Color
                                  End [ 'R0', 'R1', 'R2', 'R3' ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                        Asm
                                         (* Data.ZBuffer^[ MOffset ] := Where_A *)
                                          LdR R7, MOffset
                                          LdR R1, Data.ZBuffer
                                          Sub R7, R7, #1
                                          FLdS S0, Where_A
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                        End [ 'R1', 'R2', 'R7', 'S0' ];
                                        My_Shade := Internal_Figure_Shade( Color, Data.Far_Color, Check_Z );
                                        Asm
                                         (* Calc_S := Where_S shr Shift_Value *)
                                          LdR R0, Where_S
                                         (* My_Color.Red := byte( ( My_Shade.Red * Calc_S ) shr 8 ) *)
                                          LdRB R1, My_Shade.Red
                                          LSR R0, R0, Shift_Value
                                         (* My_Color.Blue := byte( ( My_Shade.Blue * Calc_S ) shr 8 ) *)
                                          LdRB R2, My_Shade.Blue
                                         (* My_Color.Green := byte( ( My_Shade.Green * Calc_S ) shr 8 ) *)
                                          LdRB R3, My_Shade.Green
                                         (* My_Color.Alpha := My_Shade.Alpha *)
                                          LdRB R4, My_Shade.Alpha
                                          Mul R1, R1, R0
                                          Mul R2, R2, R0
                                          Mul R3, R3, R0
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          LSR R3, R3, #8
                                          StRB R1, My_Color.Red
                                          StRB R2, My_Color.Blue
                                          StRB R3, My_Color.Green
                                          StRB R4, My_Color.Alpha
                                         (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) *)
                                          LdR R7, MOffset
                                          LdR R1, Data.Area
                                          Sub R7, R7, #1
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, My_Color
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, My_Color.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, My_Color.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, My_Color.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                      End;
                                End;
                          End;
                    End;
                Asm
                  LdR R0, Where_S
                  LdR R1, Delta_S
                  LdR R7, MOffset
                  LdR R8, Amount
                  LdR R9, Where_X
                  FLdD D3, Where.V
                  FLdD D4, Delta.V
                  FLdD D6, DeltaT.I
                  FLdD D7, DeltaT.J
                  FLdD D8, WhereT.I
                  FLdD D9, WhereT.J
                 (* Where.V := Where.V + Delta.V *)
                  FAddD D3, D3, D4
                 (* WhereT.I := WhereT.I + DeltaT.I *)
                  FAddD D8, D8, D6
                 (* WhereT.J := WhereT.J + DeltaT.J *)
                  FAddD D9, D9, D7
                 (* Inc( Where_S, Delta_S ) *)
                  Add R0, R0, R1
                 (* Inc( Where_X ) *)
                  Add R9, R9, #1
                 (* Inc( MOffset ) *)
                  Add R7, R7, #1
                 (* Dec( Amount ) *)
                  Sub R8, R8, #1
                  FStD D3, Where.V
                  FStD D8, WhereT.I
                  FStD D9, WhereT.J
                  StR R0, Where_S
                  StR R7, MOffset
                  StR R8, Amount
                  StR R9, Where_X
                End [ 'R0', 'R1', 'R7', 'R8', 'R9', 'D0', 'D1', 'D3', 'D4', 'D6', 'D7', 'D8', 'D9' ];
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := Hold1 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := Internal_Figure_Shade( Color, Data.Far_Color, Check_Z );
                                        Calc_S := Where_S shr Shift_Value;
                                        My_Color.Red := byte( ( My_Shade.Red * Calc_S ) shr 8 );
                                        My_Color.Blue := byte( ( My_Shade.Blue * Calc_S ) shr 8 );
                                        My_Color.Green := byte( ( My_Shade.Green * Calc_S ) shr 8 );
                                        My_Color.Alpha := My_Shade.Alpha;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Color );
                                      End;
                                End;
                          End;
                    End;
                Inc( Where_S, Delta_S );
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( Where_X );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( MOffset );
                Where.V := Where.V + Delta.V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Texture := Data.Texture;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Local_TextureWidth := Data.Texture_Width;
              Local_TextureHeight := Data.Texture_Height;
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Asm
                       (* Where_A := Hold1 / Where.V *)
                        LdR D2, Hold1
                        LdR D3, Where.V
                        FDiv D4, D2, D3
                        StR D4, WhereADouble
                        FCvt S0, D4
                       (* Check_Z := Trunc( Where_A ) *)
                        FCvTZS W0, D4
                        StR S0, Where_A
                        StR W0, Check_Z
                      End [ 'W0', 'S0', 'D2', 'D3', 'D4' ];
                      If Local_ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Asm
                             (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                             (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                              LdP D0, D1, WhereT
                              LdR D2, WhereADouble
                              FMul D0, D0, D2
                              FMul D1, D1, D2
                              FCvTZS W0, D0
                              FCvTZS W1, D1
                              StR W0, Calc_I
                              StR W1, Calc_J
                            End [ 'W0', 'W1', 'D0', 'D1', 'D2' ];
                            If ( Calc_I < Local_TextureWidth ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Local_TextureHeight ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Asm
                                   (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
                                    LdR W0, Local_TextureWidth
                                    LdR W1, Calc_J
                                    LdR W2, Calc_I
                                   (* Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                                    LdR X3, Local_Texture
                                    MAdd W0, W0, W1, W2
                                    LdR W0, [ X3, X0, LSL #2 ]
                                    StR W0, Color
                                  End [ 'X0', 'X1', 'X2', 'X3' ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                        Asm
                                         (* Data.ZBuffer^[ MOffset ] := Where_A *)
                                          LdRSW X7, MOffset
                                          LdR X1, Local_ZBuffer
                                          Sub X7, X7, #1
                                          LdR S0, Where_A
                                          Add X2, X1, X7, LSL #2
                                          StR S0, [ X2 ]
                                        End [ 'X1', 'X2', 'X7', 'S0' ];
                                        My_Shade := Internal_Figure_Shade( Color, Data.Far_Color, Check_Z );
                                        Asm
                                         (* Calc_S := Where_S shr Shift_Value *)
                                          LdR W0, Where_S
                                         (* My_Color.Red := byte( ( My_Shade.Red * Calc_S ) shr 8 ) *)
                                          LdRB W1, My_Shade.Red
                                          LSR W0, W0, Shift_Value
                                         (* My_Color.Blue := byte( ( My_Shade.Blue * Calc_S ) shr 8 ) *)
                                          LdRB W2, My_Shade.Blue
                                         (* My_Color.Green := byte( ( My_Shade.Green * Calc_S ) shr 8 ) *)
                                          LdRB W3, My_Shade.Green
                                         (* My_Color.Alpha := My_Shade.Alpha *)
                                          LdRB W4, My_Shade.Alpha
                                          Mul W1, W1, W0
                                          Mul W2, W2, W0
                                          Mul W3, W3, W0
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          LSR W3, W3, #8
                                          StRB W1, My_Color.Red
                                          StRB W2, My_Color.Blue
                                          StRB W3, My_Color.Green
                                          StRB W4, My_Color.Alpha
                                         (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Color ) *)
                                          LdRSW X7, MOffset
                                          LdR X1, Local_Area
                                          Sub X7, X7, #1
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, My_Color
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster4}
                                          LdR S0, My_Color           (* Source *)
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]             (* Destination *)
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dup V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, My_Color.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, My_Color.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, My_Color.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7',
                                              'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                      End;
                                End;
                          End;
                    End;
               {$IfDef Faster5}
                Asm
                 (* Inc( Where_S, Delta_S ) *)
                  LdR W0, Where_S
                  LdR W1, Delta_S
                 (* Inc( MOffset ) *)
                  LdR W2, MOffset
                 (* Dec( Amount ) *)
                  LdR W3, Amount
                 (* Inc( Where_X ) *)
                  LdR W4, Where_X
                 (* Where.V := Where.V + Delta.V *)
                  LdR D0, Where.V
                  LdR D1, Delta.V
                 (* WhereT.? := WhereT.? + DeltaT.? *)
                  LdR Q2, WhereT
                  LdR Q3, DeltaT
                  Add W0, W0, W1
                  Add W2, W2, #1
                  Sub W3, W3, #1
                  Add W4, W4, #1
                  FAdd D0, D0, D1
                 {$IFDef Neon}
                  FAdd V2.2D, V2.2D, V3.2D
                 {$Else}
                  .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
                 {$EndIf}
                  StR W0, Where_S
                  StR W2, MOffset
                  StR W3, Amount
                  StR W4, Where_X
                  StR D0, Where.V
                  StR Q2, WhereT
                End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'D0', 'D1', 'Q2', 'Q3' ];
               {$Else}
                Asm
                  LdR W0, Where_S
                  LdR W1, Delta_S
                  LdR W7, MOffset
                  LdR W8, Amount
                  LdR W9, Where_X
                  LdR D3, Where.V
                  LdR D4, Delta.V
                  LdP D6, D7, DeltaT
                  LdP D8, D9, WhereT
                 (* Where.V := Where.V + Delta.V *)
                  FAdd D3, D3, D4
                 (* WhereT.I := WhereT.I + DeltaT.I *)
                  FAdd D8, D8, D6
                 (* WhereT.J := WhereT.J + DeltaT.J *)
                  FAdd D9, D9, D7
                 (* Inc( Where_S, Delta_S ) *)
                  Add W0, W0, W1
                 (* Inc( Where_X ) *)
                  Add W9, W9, #1
                 (* Inc( MOffset ) *)
                  Add W7, W7, #1
                 (* Dec( Amount ) *)
                  Sub W8, W8, #1
                  StR D3, Where.V
                  StP D8, D9, WhereT
                  StR W0, Where_S
                  StR W7, MOffset
                  StR W8, Amount
                  StR W9, Where_X
                End [ 'X0', 'X1', 'X7', 'X8', 'X9', 'D0', 'D1', 'D3', 'D4', 'D6', 'D7', 'D8', 'D9' ];
               {$EndIf} {Faster5}
              Until ( Amount <= 0 ) or ( Where_X > Local_ImageWidth );
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := Internal_Figure_Shade( Color, Data.Far_Color, Check_Z );
                                        Calc_S := Where_S shr Shift_Value;
                                        My_Color.Red := byte( ( My_Shade.Red * Calc_S ) shr 8 );
                                        My_Color.Blue := byte( ( My_Shade.Blue * Calc_S ) shr 8 );
                                        My_Color.Green := byte( ( My_Shade.Green * Calc_S ) shr 8 );
                                        My_Color.Alpha := My_Shade.Alpha;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Color );
                                      End;
                                End;
                          End;
                    End;
                Inc( Where_S, Delta_S );
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( Where_X );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( MOffset );
                Where.V := Where.V + Delta.V;
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Shade := Internal_Figure_Shade( Color, Data.Far_Color, Check_Z );
                                        Calc_S := byte( Where_S shr Shift_Value );
                                        My_Color := Internal_Calculate_Shade( My_Shade, Calc_S );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Color );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( Where_S, Delta_S );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw Colored Texture Line.

    As previously defined.

***************************************)

    Procedure Draw_Colored_Texture_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Colored_Texture_Line';
      Var
        Delta,
        Where: Side_Record_Type;
        DeltaT,
        WhereT: Texture_Record_Type;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area,
        Local_Texture: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
        Local_TextureWidth,
        Local_TextureHeight: LongInt;
       {$EndIf}
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        CalcC,
        DeltaC,
        WhereC: Integer_Color_Array;
        Where_A: Single;
        Calc_I,
        Calc_J,
        Amount,
        My_Red,
        My_Blue,
        Where_S,
        MOffset,
        Where_X,
        My_Green,
        My_X_Left,
        My_X_Right,
        Texture_Offset: LongInt;
        My_Pixel,
        My_Color: Image_Element;
        My_Pixel1: LongInt absolute My_Pixel;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( Data.My_CLeft, Data.My_CRight, SizeOf( Data.My_CLeft ) );
              Exchange( Data.My_LeftT, Data.My_RightT, SizeOf( Data.My_LeftT ) );
              Exchange( Data.Our_Left, Data.Our_Right, SizeOf( Data.Our_Left ) );
            End;
       { Now draw the scan line }
        Where_X := My_X_Left;
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( Data.Our_Left.V > 0.0 ) and ( Data.Our_Right.V > 0.0 )
          then
            Begin
              MOffset := Data.My_Index + My_X_Left;
              WhereT := Data.My_LeftT;
              Where.V := Data.Our_Left.V;
              Amount := Succ( My_X_Right - My_X_Left );
              DeltaT.I := ( Data.My_RightT.I - Data.My_LeftT.I ) / Amount;
              DeltaT.J := ( Data.My_RightT.J - Data.My_LeftT.J ) / Amount;
              Delta.V := ( Data.Our_Right.V - Data.Our_Left.V ) / Amount;
              WhereC.Red := Trunc( Data.My_CLeft.Red * Shift_Control );
              WhereC.Blue := Trunc( Data.My_CLeft.Blue * Shift_Control );
              WhereC.Green := Trunc( Data.My_CLeft.Green * Shift_Control );
              DeltaC.Red := Trunc( ( ( Data.My_CRight.Red - Data.My_CLeft.Red ) / Amount ) * Shift_Control );
              DeltaC.Blue := Trunc( ( ( Data.My_CRight.Blue - Data.My_CLeft.Blue ) / Amount ) * Shift_Control );
              DeltaC.Green := Trunc( ( ( Data.My_CRight.Green - Data.My_CLeft.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                    WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                    WhereC.Red := WhereC.Red - ( DeltaC.Red * Where_X );
                    WhereC.Blue := WhereC.Blue - ( DeltaC.Blue * Where_X );
                    WhereC.Green := WhereC.Green - ( DeltaC.Green * Where_X );
                    Where.V := Where.V - ( Delta.V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf} {Faster}
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Asm
                ClD
               { Repeat }
                MovSXD RBx, MOffset
                Mov R9, Data.ZBuffer
                Mov R10, Data.Area
                MovSXD R11, Where_X
                LEA R9, [ R9 + RBx * 4 - 4 ]
                LEA R10, [ R10 + RBx * 4 - 4 ]
               {$IfDef PreFetch}
                PreFetch [ R9 ]
               {$EndIf}
                MovUPD Xmm4, WhereT
                MovUPD Xmm5, DeltaT
                MovDQU Xmm6, WhereC
                MovDQU Xmm7, DeltaC
                MovSD Xmm8, Where.V
                MovSD Xmm9, Delta.V
                MovSD Xmm10, Hold1
                Mov R12d, Data.Image_Width
                MovSXD R13, Amount
                @Repeat1:
               { If Where_X > 0 then }
                Test R11d, R11d
                JNG @Over1
               { Where_A := 1.0 / Where.V }
                VDivSD Xmm3, Xmm10, Xmm8
               {$IfDef PreFetch}
                PreFetch [ R9 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm3
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                ComISS Xmm0, [ R9 ]
                JNBE @Over1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                MovSD Xmm1, WhereT.I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                MovSD Xmm2, WhereT.J
                MulSD Xmm1, Xmm3
                MulSD Xmm2, Xmm3
                CvtSD2SI EBx, Xmm1
                CvtSD2SI EAx, Xmm2
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                Test EAx, EAx
                JL @Over1
                Test EBx, EBx
                JL @Over1
                Mov EDx, Data.Texture_Width
                Cmp EAx, Data.Texture_Height
                JGE @Over1
                Cmp EBx, EDx
                JGE @Over1
                MovSXD RBx, EBx
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul EDx
                Add RBx, RAx
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov RSi, Data.Texture
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ RSi + RBx * 4 ].Image_Element.Alpha, 0
                JE @Over1
                Mov EAx, [ RSi + RBx * 4 ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                MovSS [ R9 ], Xmm0
                Mov My_Color,  EAx
               {$IfDef Faster3}
               { CalcC.Red := WhereC.Red shr Shift_Value }
               { CalcC.Blue := WhereC.Blue shr Shift_Value }
               { CalcC.Green := WhereC.Green shr Shift_Value }
                MovDQA Xmm0, Xmm6
               { My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) shr 8 ) }
               { My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) shr 8 ) }
               { My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) shr 8 ) }
                PMovZXBD Xmm1, My_Color
                PSRLD Xmm0, Shift_Value
                PMulLD Xmm0, Xmm1
                PrefetchW [ R10 ]
                PExtrB My_Pixel.Blue, Xmm0, 1
                PExtrB My_Pixel.Green, Xmm0, 5
                PExtrB My_Pixel.Red, Xmm0, 9
               {$Else}
                MovDQU WhereC, Xmm6
               { CalcC.Red := WhereC.Red shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Red + 2
               { My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) shr 8 ) }
                MovZX EAx, My_Color.Red
                Mul EDx
                Mov My_Pixel.Red, Ah
               { CalcC.Blue := WhereC.Blue shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Blue + 2
               { My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) shr 8 ) }
                MovZX EAx, My_Color.Blue
                Mul EDx
                Mov My_Pixel.Blue, Ah
               { CalcC.Green := WhereC.Green shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Green + 2
               { My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) shr 8 ) }
                MovZX EAx, My_Color.Green
                Mul EDx
                Mov My_Pixel.Green, Ah
               {$EndIf} {Faster3}
               { My_Pixel.Alpha := My_Color.Alpha }
                MovZX RCx, My_Color.Alpha
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) }
                Mov My_Pixel.Alpha, Cl
                Test Cx, Cx
                JZ @Over1
                Cmp Cl, $FF
                JNE @Skip1
                Mov EAx, My_Pixel
                Mov [ R10 ], EAx
                Jmp @Over1
                @Skip1:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Pixel
                PMovZXBW Xmm2, [ R10 ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ R10 ], Xmm0
               {$Else}
                Mov R8d, $100
                Mov [ R10 ].Image_Element.Alpha, Cl
                Sub R8d, ECx
                Mov RDi, R10
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, My_Pixel.Red
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, My_Pixel.Blue
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Pixel.Green
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Over1:
               { Inc( MOffset ) }
                LEA R9, [ R9 + 4 ]    { Add R9, 4 }
                LEA R10, [ R10 + 4 ]  { Add R10, 4 }
               { WhereC := WhereX + DeltaC }
                PAddD Xmm6, Xmm7
               { WhereT := WhereT + DeltaT }
                AddPD Xmm4, Xmm5
               { Where.V := Where.V + Delta.V }
                AddSD Xmm8, Xmm9
                MovDQU WhereC, Xmm6
                MovUPD WhereT, Xmm4
               { Inc( Where_X ) }
                Inc R11
               { Dec( Amount ) }
                Dec R13
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp R11d, R12d
                JLE @Repeat1
                @Out1:
                MovSD Where.V, Xmm8
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9', 'Xmm10' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FLd qword ptr Where.Side_Record_Type.V
                FDiv
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.I
                Fld dword ptr Where_A
                FMul
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.J
                Fld dword ptr Where_A
                FMul
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL !Skip1
                Cmp ESi, Data.Pass_Data_Type.Texture_Width
                JGE !Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL !Skip1
                Cmp EAx, Data.Pass_Data_Type.Texture_Height
                JGE !Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul dword ptr Data.Pass_Data_Type.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Pass_Data_Type.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE !Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov My_Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { CalcC.Red := WhereC.Red shr Shift_Value } {16}
                Mov EDx, WhereC.Integer_Color_Array.Red
                SAR EDx, Shift_Value
               { Pixel.Red := ( CalcC.Red * My_Color.Red ) div 256 }
                MovZX EAx, byte ptr My_Color.Image_Element.Red
                Mul EDx
               { CalcC.Blue := WhereC.Blue shr Shift_Value } {16}
                Mov EDx, WhereC.Integer_Color_Array.Blue
                SAR EDx, Shift_Value
                Mov My_Pixel.Image_Element.Red, Ah
               { Pixel.Blue := ( CalcC.Blue * My_Color.Blue ) div 256 }
                MovZX EAx, byte ptr My_Color.Image_Element.Blue
                Mul EDx
               { CalcC.Green := WhereC.Green shr Shift_Value } {16}
                Mov EDx, WhereC.Integer_Color_Array.Green
                SAR EDx, Shift_Value
                Mov My_Pixel.Image_Element.Blue, Ah
               { Pixel.Green := ( CalcC.Green * My_Color.Green ) div 256 }
                MovZX EAx, byte ptr My_Color.Image_Element.Green
                Mul EDx
               { Pixel.Alpha := My_Color.Alpha }
                MovZX EBx, byte ptr My_Color.Image_Element.Alpha
                Mov My_Pixel.Image_Element.Green, Ah
                Mov My_Pixel.Image_Element.Alpha, Bl
               { Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) }
                MovZX EAx, Bl
                Mov EBx, Data.Pass_Data_Type.Area
                Test EAx, EAx
                JZ !Skip1
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, My_Pixel
                Mov [ EDi * 4 + EBx ], EAx
                Jmp !Skip1
                !Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
                Mov Al, My_Pixel.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Pixel.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al,[ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Pixel.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDi
                !Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd qword ptr DeltaT.Texture_Record_Type.I
               { Inc( MOffset ) }
                Inc EDi
                FAdd
               { Inc( WhereC.Red, DeltaC.Red ) }
                Mov EAx, DeltaC.Integer_Color_Array.Red
                FStP qword ptr WhereT.Texture_Record_Type.I
                Add WhereC.Integer_Color_Array.Red, EAx
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd qword ptr DeltaT.Texture_Record_Type.J
               { Inc( Where_X ) }
                Inc dword ptr Where_X
                FAdd
               { Inc( WhereC.Blue, DeltaC.Blue ) }
                Mov EBx, DeltaC.Integer_Color_Array.Blue
                FStP qword ptr WhereT.Texture_Record_Type.J
                Add WhereC.Integer_Color_Array.Blue, EBx
               { Where.V := Where.V + Delta.V }
                FLd qword ptr Where.Side_Record_Type.V
                FLd qword ptr Delta.Side_Record_Type.V
               { Inc( WhereC.Green, DeltaC.Green ) }
                Mov EAx, DeltaC.Integer_Color_Array.Green
                FAdd
                Add WhereC.Integer_Color_Array.Green, EAx
               { Dec( Amount ) }
                Dec dword ptr Amount
                FStP qword ptr Where.Side_Record_Type.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Skip4:
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FDiv Where.V
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd WhereT.I
                FMul Where_A
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd WhereT.J
                FMul Where_A
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Test ESi, ESi
                JL @Skip1
                Cmp ESi, Data.Texture_Width
                JGE @Skip1
                Mov EAx, Calc_J
                Test EAx, EAx
                JL @Skip1
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul Data.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.ZBuffer
                Mov My_Color, EAx
                Mov ECx, Where_A
                Mov [ EDi * 4 + EBx ], ECx
               { CalcC.Red := WhereC.Red shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Red + 2
               { Pixel.Red := ( CalcC.Red * My_Color.Red ) div 256 }
                MovZX EAx, My_Color.Red
                Mul EDx
               { CalcC.Blue := WhereC.Blue shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Blue + 2
                Mov My_Pixel.Red, Ah
               { Pixel.Blue := ( CalcC.Blue * My_Color.Blue ) div 256 }
                MovZX EAx, My_Color.Blue
                Mul EDx
               { CalcC.Green := WhereC.Green shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Green + 2
                Mov My_Pixel.Blue, Ah
               { Pixel.Green := ( CalcC.Green * My_Color.Green ) div 256 }
                MovZX EAx, My_Color.Green
                Mul EDx
               { Pixel.Alpha := My_Color.Alpha }
                MovZX EBx, My_Color.Alpha
                Mov My_Pixel.Green, Ah
                Mov My_Pixel.Alpha, Bl
               { Internal_Blend_Color( Data.Area^[ MOffset ], Pixel ) }
                MovZX EAx, Bl
                Mov EBx, Data.Area
                Test EAx, EAx
                JZ @Skip1
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Pixel
                Mov [ EDi * 4 + EBx ], EAx
                Jmp @Skip1
                @Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Pixel.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Pixel.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Pixel.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDi
                @Skip1:
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd WhereT.I
               { Inc( MOffset ) }
                Inc EDi
                FAdd DeltaT.I
               { Inc( WhereC.Red, DeltaC.Red ) }
                Mov EAx, DeltaC.Red
                FStP WhereT.I
                Add WhereC.Red, EAx
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd WhereT.J
               { Inc( Where_X ) }
                Inc Where_X
                FAdd DeltaT.J
               { Inc( WhereC.Blue, DeltaC.Blue ) }
                Mov EBx, DeltaC.Blue
                FStP WhereT.J
                Add WhereC.Blue, EBx
               { Where.V := Where.V + Delta.V }
                FLd Where.V
               { Inc( WhereC.Green, DeltaC.Green ) }
                Mov EAx, DeltaC.Green
                FAdd Delta.V
                Add WhereC.Green, EAx
               { Dec( Amount ) }
                Dec Amount
                FStP Where.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Skip4:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Asm
                LdR R7, MOffset
                LdR R8, Amount
                LdR R9, Where_X
                Sub R7, R7, #1
                FLdD D2, Hold1
                FLdD D3, Where.V
                FLdD D4, Delta.V
                FLdD D6, DeltaT.I
                FLdD D7, DeltaT.J
                FLdD D8, WhereT.I
                FLdD D9, WhereT.J
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp R9, #0
                BLE .LSkip
               (* Where_A := Hold1 / Where.V *)
                FDivD D5, D2, D3
               (* If Data.ZBuffer^[ MOffset ] > Where_A then *)
                LdR R1, Data.ZBuffer
                FCvtSD S0, D5
                Add R5, R1, R7, LSL #2
                FStS S0, Where_A
                FLdS S1, [ R5 ]
                FCmpS S1, S0
                FMStat
                BLE .LSkip
               (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                FMulD D0, D8, D5
               (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                FMulD D1, D9, D5
                FtoSID S0, D0
                FtoSID S2, D1
                FMRS R2, S0 (* R2 gets Calc_I *)
                FMRS R1, S2 (* R1 gets Calc_J *)
               (* If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                     ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then *)
                Cmp R1, #0
                BLt .LSkip
                Cmp R2, #0
                BLt .LSkip
                LdR R0, Data.Texture_Width
                LdR R3, Data.Texture_Height
                Cmp R2, R0
                BGE .LSkip
                Cmp R1, R3
                BGE .LSkip
               (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
               (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                LdR R3, Data.Texture
                MlA R0, R0, R1, R2
                LdR R0, [ R3, R0, LSL #2 ]
                StR R0, My_Color
               (* If My_Color.Alpha <> 0 then *)
                LdRB R0, My_Color.Alpha
                Cmp R0, #0
                BEq .LSkip
               (* Data.ZBuffer^[ MOffset ] := Where_A *)
                FLdS S0, Where_A
                FStS S0, [ R5 ]
               (* CalcC.Red := WhereC.Red shr Shift_Value *)
                LdR R1, WhereC.Red
               (* CalcC.Blue := WhereC.Blue shr Shift_Value *)
                LdR R2, WhereC.Blue
               (* CalcC.Green := WhereC.Green shr Shift_Value *)
                LdR R3, WhereC.Green
               (* My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) div 256 ) *)
                LdRB R4, My_Color.Red
               (* My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) div 256 ) *)
                LdRB R5, My_Color.Blue
               (* My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) div 256 ) *)
                LdRB R6, My_Color.Green
                LSR R1, R1, Shift_Value
                LSR R2, R2, Shift_Value
                LSR R3, R3, Shift_Value
                Mul R1, R1, R4
                Mul R2, R2, R5
                Mul R3, R3, R6
                LdRB R4, My_Color.Alpha
                LSR R1, R1, #8
                LSR R2, R2, #8
                LSR R3, R3, #8
                StRB R1, My_Pixel.Red
                StRB R2, My_Pixel.Blue
                StRB R3, My_Pixel.Green
                StRB R4, My_Pixel.Alpha
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) *)
                LdR R1, Data.Area
                Add R2, R1, R7, LSL #2
                Cmp R4, #0xFF
                BNE .LOver
                LdR R0, My_Pixel
                StR R0, [ R2 ]
                B .LSkip
                .LOver:
               (* Blend_Destination := $100 - Blend_Source *)
                RSb R5, R4, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB R4, [ R2, Image_Element.Alpha ]
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB R0, My_Pixel.Red
                LdRB R6, [ R2, Image_Element.Red ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB R0, My_Pixel.Blue
                LdRB R6, [ R2, Image_Element.Blue ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB R0, My_Pixel.Green
                LdRB R6, [ R2, Image_Element.Green ]
                Mul R3, R0, R4
                MlA R3, R6, R5, R3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR R3, R3, #8
                StRB R3, [ R2, Image_Element.Green ]
                .LSkip:
               (* WhereT.I := WhereT.I + DeltaT.I *)
                FAddD D0, D8, D6
               (* WhereT.J := WhereT.J + DeltaT.J *)
                FAddD D1, D9, D7
                FCpyD D8, D0 (* In case of vector mode *)
                FCpyD D9, D1 (* In case of vector mode *)
               (* Where.V := Where.V + Delta.V *)
                FAddD D3, D3, D4
               (* Inc( WhereC.Red, DeltaC.Red ) *)
                LdR R0, WhereC.Red
               (* Inc( WhereC.Blue, DeltaC.Blue ) *)
                LdR R1, WhereC.Blue
               (* Inc( WhereC.Green, DeltaC.Green ) *)
                LdR R2, WhereC.Green
                LdR R3, DeltaC.Red
                LdR R4, DeltaC.Blue
                LdR R5, DeltaC.Green
                Add R0, R0, R3
                Add R1, R1, R4
                Add R2, R2, R5
                StR R0, WhereC.Red
                StR R1, WhereC.Blue
                StR R2, WhereC.Green
               (* Inc( Where_X ) *)
                Add R9, R9, #1
               (* Inc( MOffset ) *)
                Add R7, R7, #1
               (* Dec( Amount ) *)
                SubS R8, R8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                BLE .LOut
                LdR R0, Data.Image_Width
                Cmp R9, R0
                BLE .LRepeat
                .LOut:
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9',
                    'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := Hold1 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        CalcC.Red := WhereC.Red shr Shift_Value;
                                        My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) div 256 );
                                        CalcC.Blue := WhereC.Blue shr Shift_Value;
                                        My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) div 256 );
                                        CalcC.Green := WhereC.Green shr Shift_Value;
                                        My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) div 256 );
                                        My_Pixel.Alpha := My_Color.Alpha;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                                      End;
                                End;
                          End;
                    End;
                Inc( WhereC.Red, DeltaC.Red );
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( WhereC.Blue, DeltaC.Blue );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( WhereC.Green, DeltaC.Green );
                Where.V := Where.V + Delta.V;
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Texture := Data.Texture;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Local_TextureWidth := Data.Texture_Width;
              Local_TextureHeight := Data.Texture_Height;
              Asm
                LdRSW X7, MOffset
                LdR W8, Amount
                LdR W9, Where_X
                Sub X7, X7, #1
                LdR D6, Where.V
                LdR D4, Delta.V
                LdR D7, Hold1
                LdP D8, D9, WhereT
                LdR X10, Local_ZBuffer
                LdR X11, Local_Texture
                LdR X12, Local_Area
                LdR W13, Local_ImageWidth
                LdR W14, Local_TextureWidth
                LdR W15, Local_TextureHeight
               (* Repeat *)
                .LRepeat:
               (* If Where_X > 0 then *)
                Cmp W9, WZR
                B.LE .LSkip
               (* Where_A := Hold1 / Where.V *)
                FDiv D5, D7, D6
               (* If Data.ZBuffer^[ MOffset ] > Where_A then *)
                Add X5, X10, X7, LSL #2
                FCvt S0, D5
                LdR S1, [ X5 ]
                StR S0, Where_A
                FCmp S1, S0
                B.LE .LSkip
               (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                FMul D0, D8, D5
               (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                FMul D1, D9, D5
                FCvTZS X2, D0
                FCvTZS X1, D1
               (* If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                     ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then *)
                Cmp X1, XZR
                B.Lt .LSkip
                Cmp X2, XZR
                B.Lt .LSkip
                Cmp X2, X14
                B.GE .LSkip
                Cmp X1, X15
                B.GE .LSkip
               (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
               (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                MAdd W0, W14, W1, W2
                LdR W0, [ X11, X0, LSL #2 ]
                StR W0, My_Color
               (* If My_Color.Alpha <> 0 then *)
                LdRB W0, My_Color.Alpha
                CBZ W0, .LSkip
               (* Data.ZBuffer^[ MOffset ] := Where_A *)
                LdR S0, Where_A
                StR S0, [ X5 ]
               (* CalcC.Red := WhereC.Red shr Shift_Value *)
                LdR W1, WhereC.Red
               (* CalcC.Blue := WhereC.Blue shr Shift_Value *)
                LdR W2, WhereC.Blue
               (* CalcC.Green := WhereC.Green shr Shift_Value *)
                LdR W3, WhereC.Green
               (* My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) div 256 ) *)
                LdRB W4, My_Color.Red
               (* My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) div 256 ) *)
                LdRB W5, My_Color.Blue
               (* My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) div 256 ) *)
                LdRB W6, My_Color.Green
                LSR W1, W1, Shift_Value
                LSR W2, W2, Shift_Value
                LSR W3, W3, Shift_Value
                Mul W1, W1, W4
                Mul W2, W2, W5
                Mul W3, W3, W6
                LSR W1, W1, #8
                LSR W2, W2, #8
                LSR W3, W3, #8
                StRB W0, My_Pixel.Alpha
                StRB W1, My_Pixel.Red
                StRB W2, My_Pixel.Blue
                StRB W3, My_Pixel.Green
               (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel ) *)
                Add X2, X12, X7, LSL #2
                Cmp W0, #0xFF
                B.NE .LOver
                LdR W0, My_Pixel
                StR W0, [ X2 ]
                B .LSkip
                .LOver:
                Mov X4, X0
               {$IfDef Faster4}
                LdR S0, My_Pixel           (* Source *)
                Mov W5, #0x100
                LdR S1, [ X2 ]             (* Destination *)
                Sub W5, W5, W4
               {$IfDef Neon}
                Dup V2.8B, W4              (* Blend_Source *)
                Dup V3.8B, W5              (* Blend_Destination *)
                UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
               {$Else}
                .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
               {$EndIf} (*Neon*)
                StR S0, [ X2 ]
               {$Else}
               (* Blend_Destination := $100 - Blend_Source *)
                Mov W5, #0x100
               (* Destination.Alpha := Source.Alpha *)
                StRB W4, [ X2, Image_Element.Alpha ]
                Sub W5, W5, W4
               (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                LdRB W0, My_Pixel.Red
                LdRB W6, [ X2, Image_Element.Red ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Red ]
               (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                LdRB W0, My_Pixel.Blue
                LdRB W6, [ X2, Image_Element.Blue ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Blue ]
               (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                LdRB W0, My_Pixel.Green
                LdRB W6, [ X2, Image_Element.Green ]
                Mul W3, W0, W4
                MAdd W3, W6, W5, W3
               (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                LSR W3, W3, #8
                StRB W3, [ X2, Image_Element.Green ]
               {$EndIf}
                .LSkip:
                LdP D0, D1, DeltaT
               (* Where.V := Where.V + Delta.V *)
                FAdd D6, D6, D4
               (* WhereT.I := WhereT.I + DeltaT.I *)
                FAdd D8, D8, D0
               (* WhereT.J := WhereT.J + DeltaT.J *)
                FAdd D9, D9, D1
               {$IfDef Faster5}
               (* WhereC := WhereC + DeltaC *)
                LdR Q0, WhereC
                LdR Q1, DeltaC
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               {$IfDef Neon}
                Add V0.4S, V0.4S, V1.4S
               {$Else}
                .Long 0x4EA18400  (* Add V0.4S, V0.4S, V1.4S *)
               {$EndIf}
               (* Inc( MOffset ) *)
                Add X7, X7, #1
                StR Q0, WhereC
               {$Else}
               (* Inc( WhereC.Red, DeltaC.Red ) *)
                LdR W0, WhereC.Red
               (* Inc( WhereC.Blue, DeltaC.Blue ) *)
                LdR W1, WhereC.Blue
               (* Inc( WhereC.Green, DeltaC.Green ) *)
                LdR W2, WhereC.Green
                LdR W3, DeltaC.Red
                LdR W4, DeltaC.Blue
                LdR W5, DeltaC.Green
                Add W0, W0, W3
                Add W1, W1, W4
                Add W2, W2, W5
                StR W0, WhereC.Red
                StR W1, WhereC.Blue
                StR W2, WhereC.Green
               (* Inc( Where_X ) *)
                Add W9, W9, #1
               (* Inc( MOffset ) *)
                Add X7, X7, #1
               {$EndIf}
               (* Dec( Amount ) *)
                SubS W8, W8, #1
               (* Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) *)
                B.LE .LOut
                Cmp W9, W13
                B.LE .LRepeat
                .LOut:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'X12', 'W13', 'W14', 'W15',
                    'S0', 'S1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'Q0', 'Q1', 'Q2', 'Q3' ];
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        CalcC.Red := WhereC.Red shr Shift_Value;
                                        My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) div 256 );
                                        CalcC.Blue := WhereC.Blue shr Shift_Value;
                                        My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) div 256 );
                                        CalcC.Green := WhereC.Green shr Shift_Value;
                                        My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) div 256 );
                                        My_Pixel.Alpha := My_Color.Alpha;
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                                      End;
                                End;
                          End;
                    End;
                Inc( WhereC.Red, DeltaC.Red );
                WhereT.I := WhereT.I + DeltaT.I;
                Inc( WhereC.Blue, DeltaC.Blue );
                WhereT.J := WhereT.J + DeltaT.J;
                Inc( WhereC.Green, DeltaC.Green );
                Where.V := Where.V + Delta.V;
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Red := My_Color.Red;
                                        My_Blue := My_Color.Blue;
                                        My_Green := My_Color.Green;
                                        CalcC.Red := WhereC.Red shr Shift_Value;
                                        CalcC.Blue := WhereC.Blue shr Shift_Value;
                                        CalcC.Green := WhereC.Green shr Shift_Value;
                                        My_Pixel1 := Internal_Map_Color( byte( ( CalcC.Red * My_Red ) div 256 ),
                                                                         byte( ( CalcC.Blue * My_Blue ) div 256 ),
                                                                         byte( ( CalcC.Green * My_Green ) div 256 ),
                                                                         My_Color.Alpha );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Pixel );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( WhereC.Red, DeltaC.Red );
                Inc( WhereC.Blue, DeltaC.Blue );
                Inc( WhereC.Green, DeltaC.Green );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw Colored Texture Line with Depth.

    As previously defined.

*************************************************)

    Procedure Draw_Colored_Texture_Depth_Line( Data: Pass_Data_Type );
      Const
        Title = 'Draw_Colored_Texture_Depth_Line';
      Var
        Delta,
        Where: Side_Record_Type;
        DeltaT,
        WhereT: Texture_Record_Type;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1,
        WhereADouble: Double;
       {$EndIf}
       {$IfDef Arm64}
        Local_Area,
        Local_Texture: DImage_Type_Pointer;
        Local_ZBuffer: ZBuffer_Type_Pointer;
        Local_ImageWidth: LongInt;
        Local_TextureWidth,
        Local_TextureHeight: LongInt;
       {$EndIf}
        Hold_Low,
        Hold_High,
        New_Depth: LongInt;
       {$IfDef Intel32}
        Blend_Destination: LongInt;
       {$EndIf}
       {$EndIf} {Optimize}
        CalcC,
        DeltaC,
        WhereC: Integer_Color_Array;
        Where_A: Single;
        Pixel,
        Calc_I,
        Calc_J,
        Amount,
        My_Red,
        Check_Z,
        My_Blue,
        Where_S,
        MOffset,
        Where_X,
        My_Green,
        My_X_Left,
        My_X_Right,
        Texture_Offset: LongInt;
        My_Pixel,
        My_Shade,
        My_Color: Image_Element;
        My_Pixel1: LongInt absolute My_Pixel;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize local variables }
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$Else}
        Asm
          FInit
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          FLd Data.Our_Left.X
          FIStP My_X_Left
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          FLd Data.Our_Right.X
          FIStP My_X_Right
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { My_X_Left := Trunc( Data.Our_Left.X ) }
          LEA RAx, Data.Our_Left.X
         { My_X_Right := Trunc( Data.Our_Right.X ) }
          LEA RBx, Data.Our_Right.X
          CvtTSD2SI EAx, [ RAx ]
          CvtTSD2SI EBx, [ RBx ]
          Mov My_X_Left, EAx
          Mov My_X_Right, EBx
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          FLdD D0, Data.Our_Left.X
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          FLdD D1, Data.Our_Right.X
          FtoSID S0, D0
          FtoSID S3, D1
          FStS S0, My_X_Left
          FStS S3, My_X_Right
        End [ 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
         (* My_X_Left := Trunc( Data.Our_Left.X ) *)
          LdR D0, [ X0, Pass_Data_Type.Our_Left.X ]
         (* My_X_Right := Trunc( Data.Our_Right.X ) *)
          LdR D1, [ X0, Pass_Data_Type.Our_Right.X ]
          FCvTZS W1, D0
          FCvTZS W2, D1
          StR W1, My_X_Left
          StR W2, My_X_Right
        End [ 'X0', 'W1', 'W2', 'D0', 'D1' ];
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$Else}
        My_X_Left := Trunc( Data.Our_Left.X );
        My_X_Right := Trunc( Data.Our_Right.X );
       {$EndIf} {Optimize}
       { Swap sides if needed }
        If My_X_Right < My_X_Left
          then
            Begin
              SwapLongIntegers( My_X_Left, My_X_Right );
              Exchange( Data.My_CLeft, Data.My_CRight, SizeOf( Data.My_CLeft ) );
              Exchange( Data.My_LeftT, Data.My_RightT, SizeOf( Data.My_LeftT ) );
              Exchange( Data.Our_Left, Data.Our_Right, SizeOf( Data.Our_Left ) );
            End;
        Where_X := My_X_Left;
       { Now draw the line }
        If ( Where_X <= Data.Image_Width ) and ( My_X_Right >= 0 ) and
           ( Data.Our_Left.V > 0.0 ) and ( Data.Our_Right.V > 0.0 )
          then
            Begin
              MOffset := Data.My_Index + My_X_Left;
              WhereT := Data.My_LeftT;
              Where.V := Data.Our_Left.V;
              Amount := Succ( My_X_Right - My_X_Left );
              DeltaT.I := ( Data.My_RightT.I - Data.My_LeftT.I ) / Amount;
              DeltaT.J := ( Data.My_RightT.J - Data.My_LeftT.J ) / Amount;
              Delta.V := ( Data.Our_Right.V - Data.Our_Left.V ) / Amount;
              WhereC.Red := Trunc( Data.My_CLeft.Red * Shift_Control );
              WhereC.Blue := Trunc( Data.My_CLeft.Blue * Shift_Control );
              WhereC.Green := Trunc( Data.My_CLeft.Green * Shift_Control );
              DeltaC.Red := Trunc( ( ( Data.My_CRight.Red - Data.My_CLeft.Red ) / Amount ) * Shift_Control );
              DeltaC.Blue := Trunc( ( ( Data.My_CRight.Blue - Data.My_CLeft.Blue ) / Amount ) * Shift_Control );
              DeltaC.Green := Trunc( ( ( Data.My_CRight.Green - Data.My_CLeft.Green ) / Amount ) * Shift_Control );
             {$IfDef Faster}
              If Where_X < 0
                then
                  Begin
                    Dec( MOffset, Where_X );
                    Inc( Amount, Where_X );
                    WhereT.I := WhereT.I - ( DeltaT.I * Where_X );
                    WhereT.J := WhereT.J - ( DeltaT.J * Where_X );
                    WhereC.Red := WhereC.Red - ( DeltaC.Red * Where_X );
                    WhereC.Blue := WhereC.Blue - ( DeltaC.Blue * Where_X );
                    WhereC.Green := WhereC.Green - ( DeltaC.Green * Where_X );
                    Where.V := Where.V - ( Delta.V * Where_X );
                    Where_X := 0;
                  End;
             {$EndIf}
             {$IfDef Optimize}
             {$IfDef AMD64}
              Hold1 := 1.0;
              Asm
                ClD
               { Repeat }
                MovSXD RBx, MOffset
                Mov R11, Data.ZBuffer
                Mov R12, Data.Area
                MovSXD R13, Where_X
                LEA R11, [ R11 + RBx * 4 - 4 ]
                LEA R12, [ R12 + RBx * 4 - 4 ]
               {$IfDef PreFetch}
                PreFetch [ R11 ]
               {$EndIf}
                MovUPD Xmm4, WhereT
                MovUPD Xmm5, DeltaT
                MovDQU Xmm6, WhereC
                MovDQU Xmm7, DeltaC
                MovSD Xmm8, Where.V
                MovSD Xmm9, Hold1
                MovSD Xmm10, Delta.V
                Mov R14d, Data.Image_Width
                MovSXD R15, Amount
                @Repeat1:
               { If Where_X > 0 then }
                Test R13d, R13d
                JNG @Over1
               { Where_A := 1.0 / Where.V }
                VDivSD Xmm3, Xmm9, Xmm8
               {$IfDef PreFetch}
                PreFetch [ R11 + 4 ]
               {$EndIf}
                CvtSD2SS Xmm0, Xmm3
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                ComISS Xmm0, [ R11 ]
                JNBE @Over1
               { Check_Z := Trunc( Where_A ) }
                CvtSD2SI EDx, Xmm3
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                MovSD Xmm1, WhereT.I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                MovSD Xmm2, WhereT.J
                MulSD Xmm1, Xmm3
                MulSD Xmm2, Xmm3
                CvtSD2SI EBx, Xmm1
                CvtSD2SI EAx, Xmm2
                Mov Check_Z, EDx
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                Test EBx, EBx
                JL @Over1
                Test EAx, EAx
                JL @Over1
                Mov EDx, Data.Texture_Width
                Cmp EAx, Data.Texture_Height
                JGE @Over1
                Cmp EBx, EDx
                JGE @Over1
                MovSXD RBx, EBx
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul EDx
                Add RBx, RAx
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov RSi, Data.Texture
               { If My_Color.Alpha <> 0 then }
                Cmp byte ptr [ RSi + RBx * 4 ].Image_Element.Alpha, 0
                JE @Over1
                Mov EAx, [ RSi + RBx * 4 ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                MovSS [ R11 ], Xmm0
                Mov My_Color,  EAx
               {$IfDef Faster3}
               { CalcC.Red := WhereC.Red shr Shift_Value }
               { CalcC.Blue := WhereC.Blue shr Shift_Value }
               { CalcC.Green := WhereC.Green shr Shift_Value }
                MovDQA Xmm0, Xmm6
               { My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) shr 8 ) }
               { My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) shr 8 ) }
               { My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) shr 8 ) }
                PMovZXBD Xmm1, My_Color
                PSRLD Xmm0, Shift_Value
                PMulLD Xmm0, Xmm1
                PExtrB My_Pixel.Blue, Xmm0, 1
                PExtrB My_Pixel.Green, Xmm0, 5
                PExtrB My_Pixel.Red, Xmm0, 9
               {$Else}
                MovDQU WhereC, Xmm6
               { CalcC.Red := WhereC.Red shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Red + 2
               { My_Pixel.Red := byte( ( CalcC.Red * My_Color.Red ) shr 8 ) }
                MovZX EAx, My_Color.Red
                Mul EDx
                Mov My_Pixel.Red, Ah
               { CalcC.Blue := WhereC.Blue shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Blue + 2
               { My_Pixel.Blue := byte( ( CalcC.Blue * My_Color.Blue ) shr 8 ) }
                MovZX EAx, My_Color.Blue
                Mul EDx
                Mov My_Pixel.Blue, Ah
               { CalcC.Green := WhereC.Green shr Shift_Value } {16}
                MovZX EDx, word ptr WhereC.Green + 2
               { My_Pixel.Green := byte( ( CalcC.Green * My_Color.Green ) shr 8 ) }
                MovZX EAx, My_Color.Green
                Mul EDx
                Mov My_Pixel.Green, Ah
               {$EndIf} {Faster3}
               { My_Shade := Internal_Figure_Shade( My_Pixel, Data.Far_Color, Check_Z ) }
                MovSXD R10, Check_Z
                Mov RCx, $7FFFFFFF
                Mov RBx, RCx
                Sub RCx, R10
                MovZX R9, Data.Far_Color.Red
                MovZX RAx, My_Pixel.Red
                IMul R9, R10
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
                PrefetchW [ R12 ]
                Mov My_Shade.Red, Al
                MovZX R9, Data.Far_Color.Blue
                MovZX RAx, My_Pixel.Blue
                IMul R9, R10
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
                PrefetchW [ R12 + 4 ]
                Mov My_Shade.Blue, Al
                MovZX R9, Data.Far_Color.Green
                MovZX RAx, My_Pixel.Green
                IMul R9, R10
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
                Mov My_Shade.Green, Al
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) }
                MovZX RCx, My_Color.Alpha
                Mov My_Shade.Alpha, Cl
                Test Cx, Cx
                JZ @Skip1
                Cmp Cl, $FF
                JNE @Skip1
                Mov EAx, My_Shade
                Mov [ R12 ], EAx
                Jmp @Over1
                @Skip1:
               {$IfDef Faster2}
                Mov EBx, $100
                PMovZXBW Xmm0, My_Shade
                PMovZXBW Xmm2, [ R12 ]
                Sub EBx, ECx
                MovD Xmm1, ECx
                MovD Xmm3, EBx
                PShufLW Xmm1, Xmm1, 0
                PShufLW Xmm3, Xmm3, 0
                PMulLW Xmm0, Xmm1
                PMulLW Xmm2, Xmm3
                PAddUSW Xmm0, Xmm2
                PSRLW Xmm0, 8
                PBlendW Xmm0, Xmm1, 8
                PackUSWB Xmm0, Xmm0
                MovD [ R12 ], Xmm0
               {$Else}
                Mov R8d, $100
                Mov [ R12 ].Image_Element.Alpha, Cl
                Sub R8d, ECx
                Mov RDi, R12
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, My_Shade.Red
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, My_Shade.Blue
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ RDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Shade.Green
                IMul EDx, R8d
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Over1:
               { Inc( MOffset ) }
                LEA R11, [ R11 + 4 ]  { Add R11, 4 }
                LEA R12, [ R12 + 4 ]  { Add R12, 4 }
               { WhereC := WhereX + DeltaC }
                PAddD Xmm6, Xmm7
               { WhereT := WhereT + DeltaT }
                AddPD Xmm4, Xmm5
               { Where.V := Where.V + Delta.V }
                AddSD Xmm8, Xmm10
               { Inc( Where_X ) }
                Inc R13
                MovDQU WhereC, Xmm6
                MovUPD WhereT, Xmm4
               { Dec( Amount ) }
                Dec R15
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Out1
                Cmp R13d, R14d
                JLE @Repeat1
                @Out1:
                MovSD Where.V, Xmm8
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15',
                    'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9', 'Xmm10' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                !Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE !Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FLd qword ptr Where.Side_Record_Type.V
                FDiv
               { Check_Z := Trunc( Where_A ) }
                FISt Check_Z
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA !Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd dword ptr Where_A
                FMul
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd dword ptr Where_A
                FMul
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Mov EAx, Calc_J
                Test ESi, ESi
                JL !Skip1
                Cmp ESi, Data.Pass_Data_Type.Texture_Width
                JGE !Skip1
                Test EAx, EAx
                JL !Skip1
                Cmp EAx, Data.Pass_Data_Type.Texture_Height
                JGE !Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul dword ptr Data.Pass_Data_Type.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Pass_Data_Type.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE !Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.Pass_Data_Type.ZBuffer
                Mov ECx, Where_A
                Mov My_Color, EAx
                Mov [ EDi * 4 + EBx ], ECx
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Big_Value
               { My_Shade.Alpha := My_Color.Alpha }
                Mov Bl, My_Color.Image_Element.Alpha
                Sub ECx, Check_Z
                Mov My_Shade.Image_Element.Alpha, Bl
                Mov New_Depth, ECx
               { CalcC.Red := WhereC.Red shr Shift_Value } {16}
                Mov EBx, WhereC.Integer_Color_Array.Red
                SAR EBx, Shift_Value
               { My_Color.Red := ( CalcC.Red * My_Color.Red ) shr 8 }
                MovZX EAx, byte ptr My_Color.Image_Element.Red
                Mul Bx
                Mov My_Color.Image_ELement.Red, Ah
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( My_Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Red
                IMul dword ptr Check_Z
                Mov Hold_Low, EAx
                Mov Hold_High, EDx
                MovZX EAx, byte ptr My_Color.Image_Element.Red
                IMul ECx {New_Depth}
               { CalcC.Blue := WhereC.Blue shr Shift_Value } {16}
                Mov EBx, WhereC.Integer_Color_Array.Blue
                SAR EBx, Shift_Value
                Add EAx, Hold_Low
                AdC EDx, Hold_High
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Red, Al
               { My_Color.Blue := ( CalcC.Blue * My_Color.Blue ) shr 8 }
                MovZX EAx, byte ptr My_Color.Image_Element.Blue
                Mul Bx
                Mov My_Color.Image_Element.Blue, Ah
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( My_Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Blue
                IMul dword ptr Check_Z
                Mov Hold_Low, EAx
                Mov Hold_High, EDx
                MovZX EAx, byte ptr My_Color.Image_Element.Blue
                IMul ECx {New_Depth}
               { CalcC.Green := WhereC.Green shr Shift_Value } {16}
                Mov EBx, WhereC.Integer_Color_Array.Green
                SAR EBx, Shift_Value
                Add EAx, Hold_Low
                AdC EDx, Hold_High
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Blue, Al
               { My_Color.Green := ( CalcC.Green * My_Color.Green ) shr 8 }
                MovZX EAx, byte ptr My_Color.Image_Element.Green
                Mul Bx
                Mov My_Color.Image_Element.Green, Ah
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) +
                                     ( My_Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, byte ptr Data.Pass_Data_Type.Far_Color.Green
                IMul dword ptr Check_Z
                Mov Hold_Low, EAx
                Mov Hold_High, EDx
                MovZX EAx, byte ptr My_Color.Image_Element.Green
                IMul ECx {New_Depth}
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) }
                Mov EBx, Data.Pass_Data_Type.Area
                Add EAx, Hold_Low
                AdC EDx, Hold_High
                IDiv dword ptr Big_Value
                Mov My_Shade.Image_Element.Green, Al
                MovZX EAx, byte ptr My_Shade.Image_Element.Alpha
                Test EAx, EAx
                JZ !Skip1
                Cmp Al, $FF
                JNE !Skip
                Mov EAx, My_Shade
                Mov [ EDi * 4 + EBx ], EAx
                Jmp !Skip1
                !Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
                Mov ECx, EAx
                Sub EBx, EAx
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Blend_Destination, EBx
                Mov Al, My_Shade.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Shade.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov Al, My_Shade.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul byte ptr Blend_Destination
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                Pop EDi
                !Skip1:
               { Inc( WhereC.Red, DeltaC.Red ) }
                Mov EAx, DeltaC.Integer_Color_Array.Red
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd qword ptr WhereT.Texture_Record_Type.I
                FLd qword ptr DeltaT.Texture_Record_Type.I
                Add WhereC.Integer_Color_Array.Red, EAx
                FAdd
               { Inc( WhereC.Blue, DeltaC.Blue ) }
                Mov EBx, DeltaC.Integer_Color_Array.Blue
                FStP qword ptr WhereT.Texture_Record_Type.I
                Add WhereC.Integer_Color_Array.Blue, EBx
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd qword ptr WhereT.Texture_Record_Type.J
                FLd qword ptr DeltaT.Texture_Record_Type.J
               { Inc( WhereC.Green, DeltaC.Green ) }
                Mov EAx, DeltaC.Integer_Color_Array.Green
                FAdd
                Add WhereC.Integer_Color_Array.Green, EAx
                FStP qword ptr WhereT.Texture_Record_Type.J
               { Inc( Where_X ) }
                Inc dword ptr Where_X
               { Where.V := Where.V + Delta.V }
                FLd qword ptr Where.Side_Record_Type.V
                FLd qword ptr Delta.Side_Record_Type.V
               { Inc( MOffset ) }
                Inc EDi
                FAdd
               { Dec( Amount ) }
                Dec dword ptr Amount
                FStP qword ptr Where.Side_Record_Type.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE !Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Pass_Data_Type.Image_Width
                JLE !Repeat1
                !Skip4:
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov EDi, MOffset
               { Repeat }
                Mov EAx, Where_X
                Dec EDi
                @Repeat1:
               { If Where_X > 0 then }
                Test EAx, EAx
                JLE @Skip1
               { Where_A := 1.0 / Where.V }
                FLd1
                FDiv Where.V
               { Check_Z := Trunc( Where_A ) }
                FISt Check_Z
                FSt Where_A
               { If Data.ZBuffer^[ MOffset ] > Where_A then }
                Mov EBx, Data.ZBuffer
                FLd dword ptr [ EDi * 4 + EBx ]
                FComPP
                FStSW Ax
                FWait
                SAHF
                JNA @Skip1
               { Calc_I := Trunc( WhereT.I * Where_A ) }
                FLd WhereT.I
                FMul Where_A
                FIStP Calc_I
               { Calc_J := Trunc( WhereT.J * Where_A ) }
                FLd WhereT.J
                FMul Where_A
                FIStP Calc_J
               { If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                    ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 ) then }
                FWait
                Mov ESi, Calc_I
                Mov EAx, Calc_J
                Test ESi, ESi
                JL @Skip1
                Cmp ESi, Data.Texture_Width
                JGE @Skip1
                Test EAx, EAx
                JL @Skip1
                Cmp EAx, Data.Texture_Height
                JGE @Skip1
               { Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I }
                Mul Data.Texture_Width
               { My_Color := Data.Texture^[ Succ( Texture_Offset ) ] }
                Mov EBx, Data.Texture
                Add ESi, EAx
               { If My_Color.Alpha <> 0 then }
                Cmp [ ESi * 4 + EBx ].Image_Element.Alpha, 0
                JE @Skip1
                Mov EAx, [ ESi * 4 + EBx ]
               { Data.ZBuffer^[ MOffset ] := Where_A }
                Mov EBx, Data.ZBuffer
                Mov ECx, Where_A
                Mov My_Color, EAx
                Mov [ EDi * 4 + EBx ], ECx
               { New_Depth := Big_Value - Check_Z }
                Mov ECx, Big_Value
                Sub ECx, Check_Z
                Mov New_Depth, ECx
               { CalcC.Red := WhereC.Red shr Shift_Value } {16}
                MovZX EBx, word ptr WhereC.Red + 2
               { My_Color.Red := ( CalcC.Red * My_Color.Red ) shr 8 }
                MovZX EAx, My_Color.Red
                Mul Bx
                Mov My_Color.Red, Ah
               { My_Shade.Red := ( ( Data.Far_Color.Red * Check_Z ) + ( My_Color.Red * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Red
                IMul Check_Z
                Mov Hold_Low, EAx
                Mov Hold_High, EDx
                MovZX EAx, My_Color.Red
                IMul ECx
               { CalcC.Blue := WhereC.Blue shr Shift_Value } {16}
                MovZX EBx, word ptr WhereC.Blue + 2
                Add EAx, Hold_Low
                AdC EDx, Hold_High
                IDiv Big_Value
                Mov My_Shade.Red, Al
               { My_Color.Blue := ( CalcC.Blue * My_Color.Blue ) shr 8 }
                MovZX EAx, My_Color.Blue
                Mul Bx
                Mov My_Color.Blue, Ah
               { My_Shade.Blue := ( ( Data.Far_Color.Blue * Check_Z ) + ( My_Color.Blue * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Blue
                IMul Check_Z
                Mov Hold_Low, EAx
                Mov Hold_High, EDx
                MovZX EAx, My_Color.Blue
                IMul ECx
               { CalcC.Green := WhereC.Green shr Shift_Value } {16}
                MovZX EBx, word ptr WhereC.Green + 2
                Add EAx, Hold_Low
                AdC EDx, Hold_High
                IDiv Big_Value
                Mov My_Shade.Blue, Al
               { My_Color.Green := ( CalcC.Green * My_Color.Green ) shr 8 }
                MovZX EAx, My_Color.Green
                Mul Bx
                Mov My_Color.Green, Ah
               { My_Shade.Green := ( ( Data.Far_Color.Green * Check_Z ) +
                                     ( My_Color.Green * New_Depth ) ) div Big_Value }
                MovZX EAx, Data.Far_Color.Green
                IMul Check_Z
                Mov Hold_Low, EAx
                Mov Hold_High, EDx
                MovZX EAx, My_Color.Green
                IMul ECx
               { Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) }
                Mov EBx, Data.Area
                Add EAx, Hold_Low
                AdC EDx, Hold_High
                IDiv Big_Value
                Mov My_Shade.Green, Al
               { My_Shade.Alpha := My_Color.Alpha }
                MovZX EAx, My_Color.Alpha
                Mov My_Shade.Alpha, Al
                Test EAx, EAx
                JZ @Skip1
                Cmp Al, $FF
                JNE @Skip
                Mov EAx, My_Shade
                Mov [ EDi * 4 + EBx ], EAx
                Jmp @Skip1
                @Skip:
                Push EDi
                LEA EDi, [ EDi * 4 + EBx ]
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, My_Shade.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, My_Shade.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, My_Shade.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                Pop EDi
                @Skip1:
               { Inc( WhereC.Red, DeltaC.Red ) }
                Mov EAx, DeltaC.Red
               { WhereT.I := WhereT.I + DeltaT.I }
                FLd WhereT.I
                Add WhereC.Red, EAx
                FAdd DeltaT.I
               { Inc( WhereC.Blue, DeltaC.Blue ) }
                Mov EBx, DeltaC.Blue
                FStP WhereT.I
                Add WhereC.Blue, EBx
               { WhereT.J := WhereT.J + DeltaT.J }
                FLd WhereT.J
               { Inc( WhereC.Green, DeltaC.Green ) }
                Mov EAx, DeltaC.Green
                FAdd DeltaT.J
                Add WhereC.Green, EAx
                FStP WhereT.J
               { Inc( Where_X ) }
                Inc Where_X
               { Where.V := Where.V + Delta.V }
                FLd Where.V
               { Inc( MOffset ) }
                Inc EDi
                FAdd Delta.V
               { Dec( Amount ) }
                Dec Amount
                FStP Where.V
               { Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width ) }
                JLE @Skip4
                Mov EAx, Where_X
                Cmp EAx, Data.Image_Width
                JLE @Repeat1
                @Skip4:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Hold1 := 1.0;
             {$IfDef VFP}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Asm
                       (* Where_A := Hold1 / Where.V *)
                        FLdD D2, Hold1
                        FLdD D3, Where.V
                        FDivD D5, D2, D3
                        FStD D5, WhereADouble
                        FCvtSD S0, D5
                       (* Check_Z := Trunc( Where_A ) *)
                        FtoSID S1, D5
                        FStS S0, Where_A
                        FStS S1, Check_Z
                      End [ 'D0', 'D2', 'D3', 'D5' ];
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Asm
                              FLdD D5, WhereADouble
                             (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                              FLdD D0, WhereT.I
                             (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                              FLdD D1, WhereT.J
                              FMulD D0, D0, D5
                              FMulD D1, D1, D5
                              FtoSID S0, D0
                              FtoSID S2, D1
                              FStS S0, Calc_I
                              FStS S2, Calc_J
                            End [ 'R1', 'R2', 'D0', 'D1', 'D5' ];
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Asm
                                   (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
                                    LdR R1, Calc_J
                                    LdR R2, Calc_I
                                    LdR R0, Data.Texture_Width
                                   (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                                    LdR R3, Data.Texture
                                    MlA R0, R0, R1, R2
                                    LdR R0, [ R3, R0, LSL #2 ]
                                    StR R0, My_Color
                                  End [ 'R0', 'R1', 'R2', 'R3' ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Asm
                                         (* Data.ZBuffer^[ MOffset ] := Where_A *)
                                          FLdS S0, Where_A
                                          LdR R7, MOffset
                                          LdR R1, Data.ZBuffer
                                          Sub R7, R7, #1
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                         (* CalcC.Red := WhereC.Red shr Shift_Value *)
                                          LdR R1, WhereC.Red
                                         (* CalcC.Blue := WhereC.Blue shr Shift_Value *)
                                          LdR R2, WhereC.Blue
                                         (* CalcC.Green := WhereC.Green shr Shift_Value *)
                                          LdR R3, WhereC.Green
                                         (* My_Color.Red := byte( ( CalcC.Red * My_Color.Red ) div 256 ) *)
                                          LdRB R4, My_Color.Red
                                         (* My_Color.Blue := byte( ( CalcC.Blue * My_Color.Blue ) div 256 ) *)
                                          LdRB R5, My_Color.Blue
                                         (* My_Color.Green := byte( ( CalcC.Green * My_Color.Green ) div 256 ) *)
                                          LdRB R6, My_Color.Green
                                          LSR R1, R1, Shift_Value
                                          LSR R2, R2, Shift_Value
                                          LSR R3, R3, Shift_Value
                                          Mul R1, R1, R4
                                          Mul R2, R2, R5
                                          Mul R3, R3, R6
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          LSR R3, R3, #8
                                          StRB R1, My_Color.Red
                                          StRB R2, My_Color.Blue
                                          StRB R3, My_Color.Green
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'D0' ];
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Asm
                                          LdR R7, MOffset
                                          LdR R1, Data.Area
                                          Sub R7, R7, #1
                                         (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) *)
                                          LdRB R4, My_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0
                                          BEq .LSkip
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, My_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, My_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, My_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, My_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                      End;
                                End;
                          End;
                    End;
                Asm
                  LdR R0, WhereC.Red
                  LdR R1, WhereC.Blue
                  LdR R2, WhereC.Green
                  LdR R3, DeltaC.Red
                  LdR R4, DeltaC.Blue
                  LdR R5, DeltaC.Green
                  LdR R7, MOffset
                  LdR R8, Amount
                  LdR R9, Where_X
                  FLdD D0, WhereT.I
                  FLdD D1, WhereT.J
                  FLdD D3, Where.V
                  FLdD D4, Delta.V
                  FLdD D6, DeltaT.I
                  FLdD D7, DeltaT.J
                 (* WhereT.I := WhereT.I + DeltaT.I *)
                  FAddD D0, D0, D6
                 (* WhereT.J := WhereT.J + DeltaT.J *)
                  FAddD D1, D1, D7
                 (* Where.V := Where.V + Delta.V *)
                  FAddD D3, D3, D4
                 (* Inc( WhereC.Red, DeltaC.Red ) *)
                  Add R0, R0, R3
                 (* Inc( WhereC.Blue, DeltaC.Blue ) *)
                  Add R1, R1, R4
                 (* Inc( WhereC.Green, DeltaC.Green ) *)
                  Add R2, R2, R5
                 (* Inc( Where_X ) *)
                  Add R9, R9, #1
                 (* Inc( MOffset ) *)
                  Add R7, R7, #1
                 (* Dec( Amount ) *)
                  SubS R8, R8, #1
                  StR R0, WhereC.Red
                  StR R1, WhereC.Blue
                  StR R2, WhereC.Green
                  StR R7, MOffset
                  StR R8, Amount
                  StR R9, Where_X
                  FStD D0, WhereT.I
                  FStD D1, WhereT.J
                  FStD D3, Where.V
                End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R7', 'R8', 'R9', 'D0', 'D1', 'D3', 'D4', 'D6', 'D7' ];
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := Hold1 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Check_Z := Trunc( Where_A );
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        CalcC.Red := WhereC.Red shr Shift_Value;
                                        CalcC.Blue := WhereC.Blue shr Shift_Value;
                                        CalcC.Green := WhereC.Green shr Shift_Value;
                                        My_Color.Red := byte( ( CalcC.Red * My_Color.Red ) shr 8 );
                                        My_Color.Blue := byte( ( CalcC.Blue * My_Color.Blue ) shr 8 );
                                        My_Color.Green := byte( ( CalcC.Green * My_Color.Green ) shr 8 );
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( WhereC.Red, DeltaC.Red );
                Inc( WhereC.Blue, DeltaC.Blue );
                Inc( WhereC.Green, DeltaC.Green );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {VFP}
             {$Else}
             {$IfDef Arm64}
              Hold1 := 1.0;
              Local_Area := Data.Area;
              Local_Texture := Data.Texture;
              Local_ZBuffer := Data.ZBuffer;
              Local_ImageWidth := Data.Image_Width;
              Local_TextureWidth := Data.Texture_Width;
              Local_TextureHeight := Data.Texture_Height;
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Asm
                       (* Where_A := Hold1 / Where.V *)
                        LdR D2, Hold1
                        LdR D3, Where.V
                        FDiv D4, D2, D3
                        FCvt S0, D4
                        StR D4, WhereADouble
                       (* Check_Z := Trunc( Where_A ) *)
                        StR S0, Where_A
                        FCvTZS W0, D4
                        StR W0, Check_Z
                      End [ 'W0', 'S0', 'D2', 'D3', 'D5' ];
                      If Local_ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Asm
                             (* Calc_I := Trunc( WhereT.I * Where_A ) *)
                             (* Calc_J := Trunc( WhereT.J * Where_A ) *)
                              LdP D0, D1, WhereT
                              LdR D2, WhereADouble
                              FMul D0, D0, D2
                              FMul D1, D1, D2
                              FCvTZS W0, D0
                              FCvtZS W1, D1
                              StR W0, Calc_I
                              StR W1, Calc_J
                            End [ 'W0', 'W1', 'D0', 'D1', 'D2' ];
                            If ( Calc_I < Local_TextureWidth ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Local_TextureHeight ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Asm
                                   (* Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I *)
                                    LdR W0, Local_TextureWidth
                                    LdR W1, Calc_J
                                    LdR W2, Calc_I
                                   (* My_Color := Data.Texture^[ Succ( Texture_Offset ) ] *)
                                    LdR X3, Local_Texture
                                    MAdd W0, W0, W1, W2
                                    LdR W0, [ X3, X0, LSL #2 ]
                                    StR W0, My_Color
                                  End [ 'X0', 'W1', 'W2', 'X3' ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Asm
                                         (* Data.ZBuffer^[ MOffset ] := Where_A *)
                                          LdR S0, Where_A
                                          LdRSW X7, MOffset
                                          LdR X1, Local_ZBuffer
                                          Sub X7, X7, #1
                                          Add X2, X1, X7, LSL #2
                                          StR S0, [ X2 ]
                                         (* CalcC.Red := WhereC.Red shr Shift_Value *)
                                          LdR W1, WhereC.Red
                                         (* CalcC.Blue := WhereC.Blue shr Shift_Value *)
                                          LdR W2, WhereC.Blue
                                         (* CalcC.Green := WhereC.Green shr Shift_Value *)
                                          LdR W3, WhereC.Green
                                         (* My_Color.Red := byte( ( CalcC.Red * My_Color.Red ) div 256 ) *)
                                          LdRB W4, My_Color.Red
                                         (* My_Color.Blue := byte( ( CalcC.Blue * My_Color.Blue ) div 256 ) *)
                                          LdRB W5, My_Color.Blue
                                         (* My_Color.Green := byte( ( CalcC.Green * My_Color.Green ) div 256 ) *)
                                          LdRB W6, My_Color.Green
                                          LSR W1, W1, Shift_Value
                                          LSR W2, W2, Shift_Value
                                          LSR W3, W3, Shift_Value
                                          Mul W1, W1, W4
                                          Mul W2, W2, W5
                                          Mul W3, W3, W6
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          LSR W3, W3, #8
                                          StRB W1, My_Color.Red
                                          StRB W2, My_Color.Blue
                                          StRB W3, My_Color.Green
                                        End [  'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0' ];
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Asm
                                          LdRSW X7, MOffset
                                          LdR X1, Local_Area
                                          Sub X7, X7, #1
                                         (* Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade ) *)
                                          LdRB W4, My_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          CBZ W4, .LSkip
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, My_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster4}
                                          LdR S0, My_Shade           (* Source *)
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]             (* Destination *)
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dup V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dup V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                          Sub W5, W5, W4
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, My_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, My_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, My_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7',
                                              'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                      End;
                                End;
                          End;
                    End;
               {$IfDef Faster5}
                Asm
                 (* Where.V := Where.V + Delta.V *)
                  LdR D0, Where.V
                  LdR D1, Delta.V
                 (* WhereC := WhereC + DeltaC *)
                  LdR Q2, WhereC
                  LdR Q3, DeltaC
                 (* WhereT := WhereT + DeltaT *)
                  LdR Q4, WhereT
                  LdR Q5, DeltaT
                  FAdd D0, D0, D1
                 {$IfDef Neon}
                  Add V2.4S, V2.4S, V3.4S
                  FAdd V4.2D, V4.2D, V5.2D
                 {$Else}
                  .Long 0x4EA38442  (* Add V2.4S,V2.4S,V3.4S *)
                  .Long 0x4E65D484  (* FAdd V4.2D,V4.2D,V5.2D *)
                 {$EndIf}
                  StR D0, Where.V
                  StR Q2, WhereC
                  StR Q4, WhereT
                 (* Inc( MOffset ) *)
                  LdR W0, MOffset
                 (* Dec( Amount ) *)
                  LdR W1, Amount
                 (* Inc( Where_X ) *)
                  LdR W2, Where_X
                  Add W0, W0, #1
                  Sub W1, W1, #1
                  Add W2, W2, #1
                  StR W0, MOffset
                  StR W1, Amount
                  StR W2, Where_X
                End [ 'X0', 'X1', 'X2', 'X3', 'D0', 'D1', 'Q2', 'Q3', 'Q4', 'Q5' ];
               {$Else}
                Asm
                 (* Inc( WhereC.Red, DeltaC.Red ) *)
                  LdR W0, WhereC.Red
                 (* Inc( WhereC.Blue, DeltaC.Blue ) *)
                  LdR W1, WhereC.Blue
                 (* Inc( WhereC.Green, DeltaC.Green ) *)
                  LdR W2, WhereC.Green
                  LdR W3, DeltaC.Red
                  LdR W4, DeltaC.Blue
                  LdR W5, DeltaC.Green
                 (* Inc( MOffset ) *)
                  LdR W7, MOffset
                 (* Dec( Amount ) *)
                  LdR W8, Amount
                 (* Inc( Where_X ) *)
                  LdR W9, Where_X
                 (* WhereT := WhereT + DeltaT *)
                  LdP D0, D1, WhereT
                  LdP D4, D5, DeltaT
                 (* Where.V := Where.V + Delta.V *)
                  LdR D2, Where.V
                  LdR D3, Delta.V
                  FAdd D0, D0, D4
                  FAdd D1, D1, D5
                  FAdd D2, D2, D3
                  Add W0, W0, W3
                  Add W2, W2, W5
                  Add W1, W1, W4
                  Add W7, W7, #1
                  Sub W8, W8, #1
                  Add W9, W9, #1
                  StR W0, WhereC.Red
                  StR W1, WhereC.Blue
                  StR W2, WhereC.Green
                  StR W7, MOffset
                  StR W8, Amount
                  StR W9, Where_X
                  StP D0, D1, WhereT
                  StR D2, Where.V
                End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W7', 'W8', 'W9', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5' ];
               {$EndIf} {Faster5}
              Until ( Amount <= 0 ) or ( Where_X > Local_ImageWidth );
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Check_Z := Trunc( Where_A );
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        CalcC.Red := WhereC.Red shr Shift_Value;
                                        CalcC.Blue := WhereC.Blue shr Shift_Value;
                                        CalcC.Green := WhereC.Green shr Shift_Value;
                                        My_Color.Red := byte( ( CalcC.Red * My_Color.Red ) shr 8 );
                                        My_Color.Blue := byte( ( CalcC.Blue * My_Color.Blue ) shr 8 );
                                        My_Color.Green := byte( ( CalcC.Green * My_Color.Green ) shr 8 );
                                        My_Shade := Internal_Figure_Shade( My_Color, Data.Far_Color, Check_Z );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( WhereC.Red, DeltaC.Red );
                Inc( WhereC.Blue, DeltaC.Blue );
                Inc( WhereC.Green, DeltaC.Green );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              Repeat
                If Where_X > 0
                  then
                    Begin
                      Where_A := 1.0 / Where.V;
                      Check_Z := Trunc( Where_A );
                      If Data.ZBuffer^[ MOffset ] > Where_A
                        then
                          Begin
                            Calc_I := Trunc( WhereT.I * Where_A );
                            Calc_J := Trunc( WhereT.J * Where_A );
                            If ( Calc_I < Data.Texture_Width ) and ( Calc_I >= 0 ) and
                               ( Calc_J < Data.Texture_Height ) and ( Calc_J >= 0 )
                              then
                                Begin
                                  Texture_Offset := ( Calc_J * Data.Texture_Width ) + Calc_I;
                                  My_Color := Data.Texture^[ Succ( Texture_Offset ) ];
                                  If My_Color.Alpha <> 0
                                    then
                                      Begin
                                        Data.ZBuffer^[ MOffset ] := Where_A;
                                        My_Red := My_Color.Red;
                                        My_Blue := My_Color.Blue;
                                        My_Green := My_Color.Green;
                                        CalcC.Red := WhereC.Red shr Shift_Value;
                                        CalcC.Blue := WhereC.Blue shr Shift_Value;
                                        CalcC.Green := WhereC.Green shr Shift_Value;
                                        Pixel := Internal_Map_Color( byte( ( CalcC.Red * My_Red ) div 256 ),
                                                                     byte( ( CalcC.Blue * My_Blue ) div 256 ),
                                                                     byte( ( CalcC.Green * My_Green ) div 256 ),
                                                                     My_Color.Alpha );
                                        My_Shade := Internal_Figure_Shade( Image_Element( Pixel ),
                                                                           Data.Far_Color, Check_Z );
                                        Internal_Blend_Color( Data.Area^[ MOffset ], My_Shade );
                                      End;
                                End;
                          End;
                    End;
                WhereT.I := WhereT.I + DeltaT.I;
                WhereT.J := WhereT.J + DeltaT.J;
                Where.V := Where.V + Delta.V;
                Inc( WhereC.Red, DeltaC.Red );
                Inc( WhereC.Blue, DeltaC.Blue );
                Inc( WhereC.Green, DeltaC.Green );
                Inc( Where_X );
                Inc( MOffset );
                Dec( Amount );
              Until ( Amount <= 0 ) or ( Where_X > Data.Image_Width );
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PnlCoreT.txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PnlCoreT initialized' );
   {$EndIf}
  End.



