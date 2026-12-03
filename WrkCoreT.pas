(*****************************************************************************

  Work Core TrueColor
    Unit version 1.62

  This unit holds the work structure definition.

  How it works:

  Features:
    Use of Semaphores and various multi-tasking support is included for use
      in concurrent programming situations.

  Limitations:
    As normal pascal is somewhat limited, a bit of this unit is written in
      assembler.
    For some unknown reasons, the filling routines don't operate completely
      reliably.  Sometimes they streak.
    For some strange reason, I found that certain code breaks in Turbo Pascal
      while working perfectly in Speed Pascal and vice versa this reflects in
      certain areas of my code.
    Speed Pascal/2 has Comp bugs so additional code to trap exceptions is
      necessary.

  Warning!
    Debugging and altering of this assembly code should only be attempted by
      experienced assembler programmers.

  Versions
    1.00 - derived from the images unit to reduce code complexity.
    1.10 - Updated code for alpha channel.
    1.20 - Updated code to support Free Pascal compiler.
    1.30 - Updated code to use Trace unit and other enhancements.
    1.40 - Updated code for Delphi and Windows64.
    1.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.42 - Updated code with additional 64bit assembler routine
    1.43 - Updated code for tracing.
    1.44 - various code updates and improvements.
    1.50 - Updated code to use Work core common unit.
    1.51 - Minor changes to 64bit assembler code.
    1.52 - altered code for updated Work Core unit.
    1.60 - Updated code for working with larger ellipses.
    1.61 - Added Arm 32-bit assembler code.
    1.62 - Added Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2015-2024, 2003-1996, 1992.

  Dedication:
    To my cousin Francisco.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit WrkCoreT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgCoreT,
      MiscBase,
      PixelsT,
      WrkCoreC;

    Type
     { Defined to hold the job information }
      Work_Type = Object( Work_Core_Type )
                    Constructor Start;
                    Destructor Finish;
                    Procedure Draw( Image: Pointer; Var Fill: Fill_Type );
                    Procedure Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word );
                    Procedure Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle,
                                              End_Angle, X_Radius, Y_Radius: Word );
                    Procedure Internal_Elliptical_Arc( Var Arc_Coordinate: Arc_Coordinates_Type; Image: Pointer;
                                                       CX, CY: LongInt; Start_Angle, End_Angle, X_Radius, Y_Radius: Word );
                    Procedure Line( Image: Pointer; X1, Y1, X2, Y2: LongInt; Var Fill: Fill_Type );
                   Private
                    Procedure Draw_Row( Image: Pointer; Y: Integer; Var Fill: Fill_Type );
                  End;

(*************************************************

  Procedure:  Dither 3-Dimensional Ellipse.

    This procedure draws the dittering pattern in
    the specified 3 dimensional ellipse.

*************************************************)

    Procedure Dither_3D_Ellipse( Image: Pointer; X, Y, Z: LongInt; X_Radius, Y_Radius: Word_Type; Color: Image_Element );

(***************************************

  Procedure:  Dither Ellipse.

    This procedure draws the dittering
    pattern in the specified ellipse.

***************************************)

    Procedure Dither_Ellipse( Image: Pointer; X, Y: LongInt; X_Radius, Y_Radius: Word_Type; Color: Image_Element );

(***************************************

  Procedure:  Dither fill Ellipse.

    This procedure fills the box with a
    dithered pattern.

***************************************)

    Procedure Dither_Fill_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word_Type; Color: Image_Element );

(***************************************

  Procedure:  Filled Line.

    This procedure draws a filled line
    in the filling list.

***************************************)

    Procedure Filled_Line( Var Data: Work_Type; Image: Pointer; X1, Y1, X2, Y2: LongInt; Var Fill: Fill_Type );

(***************************************

  Function:  Remap color.

    This function takes a color and
    remaps it to the color map.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Remap_Color( Var Color: Image_Element ): LongInt;

(***************************************

  Function:  Get changes.

    This function gets the difference in
    color changes from the starting
    color to the ending color. It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Get_Changes( Start_Color, Finish_Color: Image_Element; Var Red, Blue, Green,
                          Alpha, CRed, CBlue, CGreen, CAlpha: Real_Type ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates alternative assembly code for speed }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates faster code }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { Disable faster code for Delphi }
    {$IfDef Delphi}
     {$UnDef Faster}
    {$EndIf}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgBaseT,
      ImgSprtT,
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ScrnBseT,
      Semaphor;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { This defines a procedure variable type for various procedures. }
      Do_Pixel_Type = Procedure( Var Data: Work_Type; Image: Pointer; X, Y: LongInt; Var Fill: Fill_Type );

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get changes.

    As previously defined.

***************************************)

    Function Get_Changes( Start_Color, Finish_Color: Image_Element; Var Red, Blue, Green,
                          Alpha, CRed, CBlue, CGreen, CAlpha: Real_Type ): LongInt;
      Const
        Title = 'Get_Changes';
      Var
        Temp,
        Longest_Range: Real_Type;
        My_Result,
        Calc_Value: LongInt;
        New_Red,
        Old_Red,
        New_Blue,
        Old_Blue,
        New_Green,
        Old_Green,
        New_Alpha,
        Old_Alpha: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the color values }
        My_Result := Screen^.Seperate_Color( Start_Color, Old_Red, Old_Blue, Old_Green, Old_Alpha );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Seperate_Color(1) error', My_Result );
             {$EndIf}
              Get_Changes := My_Result;
              Exit;
            End;
       { Seperate the color elements }
        My_Result := Screen^.Seperate_Color( Finish_Color, New_Red, New_Blue, New_Green, New_Alpha );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Seperate_Color(2) error', My_Result );
             {$EndIf}
              Get_Changes := My_Result;
              Exit;
            End;
       { Calculate difference in Alpha }
        Calc_Value := New_Alpha;
        Dec( Calc_Value, Old_Alpha );
        CAlpha := Calc_Value;
        Longest_Range := Abs( CAlpha );
       { Calculate difference in Red }
        Calc_Value := New_Red;
        Dec( Calc_Value, Old_Red );
        CRed := Calc_Value;
        Temp := Abs( CRed );
        If Temp > Longest_Range
          then
            Longest_Range := Temp;
       { Calculate difference in Blue }
        Calc_Value := New_Blue;
        Dec( Calc_Value, Old_Blue );
        CBlue := Calc_Value;
        Temp := Abs( CBlue );
        If Temp > Longest_Range
          then
            Longest_Range := Temp;
       { Calculate difference in Green }
        Calc_Value := New_Green;
        Dec( Calc_Value, Old_Green );
        CGreen := Calc_Value;
        Temp := Abs( CGreen );
        If Temp > Longest_Range
          then
            Longest_Range := Temp;
       { Determine the changes }
        If Longest_Range <> 0.0
          then
            Begin
              CRed := CRed / Longest_Range;
              CBlue := CBlue / Longest_Range;
              CGreen := CGreen / Longest_Range;
              CAlpha := CAlpha / Longest_Range;
            End
          else
            Begin
              CRed := 0.0;
              CBlue := 0.0;
              CGreen := 0.0;
              CAlpha := 0.0;
            End;
       { Reassemble the color }
        Red := Old_Red;
        Blue := Old_Blue;
        Green := Old_Green;
        Alpha := Old_Alpha;
       { Set the return code }
        Get_Changes := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Remap color.

    As prevously defined.

***************************************)

    Function Remap_Color( Var Color: Image_Element ): LongInt;
      Var
        My_Result: LongInt;
        Red,
        Blue,
        Green,
        Alpha: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remap_Color starting' );
       {$EndIf}
       { Get the elements of the color }
        My_Result := Screen^.Seperate_Color( Color, Red, Blue, Green, Alpha );
       { Map the color }
        If My_Result = 0
          then
            Color := Screen^.Map_Color( Red, Blue, Green, Alpha )
          else
            Color := Zero_Pixel;
       { Set the return code }
        Remap_Color := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remap_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Line forward.

    This procedure draws the line in the
    forward fashion.  That is, the
    coordinates are increasing.

***************************************)

    Procedure Line_Forward( Var Data: Work_Type; Image: Pointer; X, Y, A, B: LongInt;
                            Plot: Do_Pixel_Type; Var Fill: Fill_Type );
     {$IfNDef Optimize}
      Var
        I,
        T,
        D: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Forward starting' );
       {$EndIf}
        If A > B
          then
            Begin
              Prepare_For_Line( T, D, A, B );
              Plot( Data, Image, X, Y, Fill );
              For I := 1 to A do
                Begin
                  Inc( X );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        Inc( Y );
                        Inc( D, T );
                        Plot( Data, Image, X, Y, Fill );
                      End;
                End;
            End
          else
            Begin
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Plot( Data, Image, X, Y, Fill );
                  Inc( Y );
                  Line_Calculate_Plus( X, D, A, T );
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Forward finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
       { A > B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { Prepare for Line }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Sub EDx, EAx
       { Plot }
        PushAD
        Push dword ptr Data
        Push dword ptr Image
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr Fill
        LEA EAx, Plot
        CallN32 [ EAx ]
        PopAD
       { I := 1 to A }
        Mov ECx, A
        JECxZ !OutShort
        !Big_Loop1:
       { Inc X }
        Inc dword ptr X
       { D < 0 }
        Cmp EDx, 0
        JGE !Over1
       { then add B to D }
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else Inc Y }
        !Over1:
        Inc dword ptr Y
       { and add T to D }
        Add EDx, EBx
       { Plot }
        PushAD
        Push dword ptr Data
        Push dword ptr Image
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr Fill
        LEA EAx, Plot
        CallN32 [ EAx ]
        PopAD
       { Repeat loop or end }
        Loop !Big_Loop1
        !OutShort:
        Jmp !Out
        !Part2:
       { else do calculations }
        XChg EBx, EAx
        Sub EBx, EAx
        Mov EDx, A
        SAR EAx, 1
        Sub EDx, EAx
       { For I := 0 to B }
        Mov ECx, B
        JECxZ !Out
        Inc ECX
        !Big_Loop2:
       { Plot }
        PushAD
        Push dword ptr Data
        Push dword ptr Image
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr Fill
        LEA EAx, Plot
        CallN32 [ EAx ]
        PopAD
       { Increment Y }
        Inc dword ptr Y
       { If D < 0 then }
        Cmp EDx, 0
        JGE !Over2
       { add A to D }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
        !Over2:
       { else increment X and Add T to D }
        Inc dword ptr X
        Add EDx, EBx
        Loop !Big_Loop2
       { Quit }
        !Out:
      End;
     {$Else}
      Var
        I,
        T,
        D: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Forward starting' );
       {$EndIf}
        If A > B
          then
            Begin
              Asm
                Push EAx
                Push EBx
                Push ECx
               { T := B - A }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EBx
                Sub ECx, EAx
                Mov T, ECx
               { D := B - ( A div 2 ) }
                SAR EAx, 1
                Sub EBx, EAx
                Mov D, EBx
                Pop ECx
                Pop EBx
                Pop EAx
              End;
              Plot( Data, Image, X, Y, Fill );
              For I := 1 to A do
                Begin
                  Asm
                   { Inc( X ) }
                    Inc X
                  End;
                  If D < 0
                    then
                      Asm
                        Push EAx
                       { D := D + B }
                        Mov EAx, B
                        Add D, EAx
                        Pop EAx
                      End
                    else
                      Begin
                        Asm
                          Push EAx
                         { Inc( Y ) }
                          Inc Y
                         { D := D + T }
                          Mov EAx, T
                          Add D, EAx
                          Pop EAx
                        End;
                        Plot( Data, Image, X, Y, Fill );
                      End;
                End;
            End
          else
            Begin
              Asm
                Push EAx
                Push EBx
                Push ECx
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EAx
                Sub ECx, EBx
                Mov T, ECx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Sub EAx, EBx
                Mov D, EAx
                Pop ECx
                Pop EBx
                Pop EAx
              End;
              For I := 0 to B do
                Begin
                  Plot( Data, Image, X, Y, Fill );
                  Asm
                    Push EAx
                   { Inc( Y ) }
                    Inc Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Done
                   { else }
                    @Skip:
                   { Inc( X ) }
                    Inc X
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Forward finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        I,
        T,
        D: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Forward starting' );
       {$EndIf}
        If A > B
          then
            Begin
             {$IfDef AMD64}
              Asm
               { T := B - A }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EBx
                Sub ECx, EAx
               { D := B - ( A div 2 ) }
                SAR EAx, 1
                Mov T, ECx
                Sub EBx, EAx
                Mov D, EBx
              End [ 'RAx', 'RBx', 'RCx' ];
             {$Else}
             {$IfDef Arm32}
              Asm
               (* T := B - A *)
                LdR R0, A
                LdR R1, B
                Sub R2, R1, R0
                StR R2, T
               (* D := B - ( A div 2 ) *)
                Sub R2, R1, R0, ASR #1
                StR R2, D
              End [ 'R0', 'R1', 'R2' ];
             {$Else}
             {$IfDef Arm64}
              Asm
               (* T := B - A *)
                LdR W0, A
                LdR W1, B
                Sub W2, W1, W0
               (* D := B - ( A div 2 ) *)
                Sub W3, W1, W0, ASR #1
                StR W2, T
                StR W3, D
              End [ 'W0', 'W1', 'W2', 'W3' ];
             {$Else}
              T := B - A;
              D := B - ( A div 2 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {AMD64}
              Plot( Data, Image, X, Y, Fill );
              For I := 1 to A do
                Begin
                 {$IfDef AMD64}
                  Asm
                   { Inc( X ) }
                    Inc X
                  End;
                 {$Else}
                 {$IfDef Arm32}
                  Asm
                    LdR R0, X
                    Add R0, R0, #1
                    StR R0, X
                  End [ 'R0' ];
                 {$Else}
                 {$IfDef Arm64}
                  Asm
                    LdR W0, X
                    Add W0, W0, #1
                    StR W0, X
                  End [ 'W0' ];
                 {$Else}
                  Inc( X );
                 {$EndIf} {Arm64}
                 {$EndIf} {Arm32}
                 {$EndIf} {AMD64}
                  If D < 0
                    then
                     {$IfDef AMD64}
                      Asm
                       { D := D + B }
                        Mov EAx, B
                        Add D, EAx
                      End [ 'RAx' ]
                     {$Else}
                     {$IfDef Arm32}
                      Asm
                        LdR R0, B
                        LdR R1, D
                        Add R1, R0, R1
                        StR R1, D
                      End [ 'R0', 'R1' ]
                     {$Else}
                     {$IfDef Arm64}
                      Asm
                        LdR W0, B
                        LdR W1, D
                        Add W1, W0, W1
                        StR W1, D
                      End [ 'W0', 'W1' ]
                     {$Else}
                      Inc( D, B )
                     {$EndIf} {Arm64}
                     {$EndIf} {Arm32}
                     {$EndIf} {AMD64}
                    else
                      Begin
                       {$IfDef AMD64}
                        Asm
                         { D := D + T }
                          Mov EAx, T
                         { Inc( Y ) }
                          Inc Y
                          Add D, EAx
                        End [ 'RAx' ];
                       {$Else}
                       {$IfDef Arm32}
                        Asm
                          LdR R0, Y
                          Add R0, R0, #1
                          StR R0, Y
                          LdR R1, T
                          LdR R0, D
                          Add R0, R0, R1
                          StR R0, D
                        End [ 'R0', 'R1' ];
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdR W0, Y
                          LdR W1, T
                          LdR W2, D
                          Add W0, W0, #1
                          Add W1, W1, W2
                          StR W0, Y
                          StR W1, D
                        End [ 'W0', 'W1', 'W2' ];
                       {$Else}
                        Inc( Y );
                        Inc( D, T );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {AMD64}
                        Plot( Data, Image, X, Y, Fill );
                      End;
                End;
            End
          else
            Begin
             {$IfDef AMD64}
              Asm
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EAx
                Sub ECx, EBx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Mov T, ECx
                Sub EAx, EBx
                Mov D, EAx
              End [ 'RAx', 'RBx', 'RCx' ];
             {$Else}
             {$IfDef Arm32}
              Asm
               (* T := A - B *)
                LdR R0, A
                LdR R1, B
                Sub R2, R0, R1
                StR R2, T
               (* D := A - ( B div 2 ) *)
                Sub R2, R0, R1, ASR #1
                StR R2, D
              End [ 'R0', 'R1', 'R2' ];
             {$Else}
             {$IfDef Arm64}
              Asm
               (* T := A - B *)
                LdR W0, A
                LdR W1, B
                Sub W2, W0, W1
               (* D := A - ( B div 2 ) *)
                Sub W3, W0, W1, ASR #1
                StR W2, T
                StR W3, D
              End [ 'W0', 'W1', 'W2', 'W3' ];
             {$Else}
              T := A - B;
              D := A - ( B div 2 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {AMD64}
              For I := 0 to B do
                Begin
                  Plot( Data, Image, X, Y, Fill );
                 {$IfDef AMD64}
                  Asm
                   { Inc( Y ) }
                    Inc Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Done
                   { else }
                    @Skip:
                   { Inc( X ) }
                    Inc X
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                  End [ 'RAx' ];
                 {$Else}
                 {$IfDef Arm32}
                  Asm
                   (* Inc( Y ) *)
                    LdR R1, Y
                    Add R1, R1, #1
                   (* If D < 0 then... *)
                    LdR R0, D
                    StR R1, Y
                    Cmp R0, #0
                    LdRGE R1, X
                    AddGE R1, R1, #1
                    StRGE R1, X
                    LdRGE R1, T
                    LdRLt R1, A
                    Add R0, R0, R1
                    StR R0, D
                  End [ 'R0', 'R1' ];
                 {$Else}
                 {$IfDef Arm64}
                  Asm
                   (* Inc( Y ) *)
                    LdR W1, Y
                   (* If D < 0 then... *)
                    LdR W0, D
                    Add W1, W1, #1
                    StR W1, Y
                    Cmp W0, WZR
                    B.GE .LSkip
                   (* D := D + A *)
                    LdR W1, A
                    B .LDone
                   (* else D := D + T *)
                    .LSkip:
                   (* Inc( X ) *)
                    LdR W2, X
                    LdR W1, T
                    Add W2, W2, #1
                    StR W2, X
                    .LDone:
                    Add W0, W0, W1
                    StR W0, D
                  End [ 'W0', 'W1', 'W2' ];
                 {$Else}
                  Inc( Y );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        Inc( X );
                        Inc( D, T );
                      End;
                 {$EndIf} {Arm64}
                 {$EndIf} {Arm32}
                 {$EndIf} {AMD64}
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Forward finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Line backward.

    This procedure draws the line in the
    backwards fashion.  This routine is
    called when the coordinates are
    decreasing.

***************************************)

    Procedure Line_Backward( Var Data: Work_Type; Image: Pointer; X, Y, A, B: LongInt;
                             Plot: Do_Pixel_Type; Var Fill: Fill_Type );
     {$IfNDef Optimize}
      Var
        I,
        T,
        D: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Backward starting' );
       {$EndIf}
        If A > B
          then
            Begin
              Prepare_For_Line( T, D, A, B );
              Plot( Data, Image, X, Y, Fill );
              For I := 1 to A do
                Begin
                  Inc( X );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        Dec( Y );
                        Inc( D, T );
                        Plot( Data, Image, X, Y, Fill );
                      End;
                End;
            End
          else
            Begin
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Plot( Data, Image, X, Y, Fill );
                  Dec( Y );
                  Line_Calculate_Plus( X, D, A, T );
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Backward finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
       { A > B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { Prepare for Line }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Sub EDx, EAx
       { Plot }
        PushAD
        Push dword ptr Data
        Push dword ptr Image
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr Fill
        LEA EAx, Plot
        CallN32 [ EAx ]
        PopAD
       { I := 1 to A }
        Mov ECx, A
        JECxZ !OutShort
        !Big_Loop1:
       { Inc X }
        Inc dword ptr X
       { D < 0 }
        Cmp EDx, 0
        JGE !Over1
       { then add B to D }
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else Decrement Y }
        !Over1:
        Dec dword ptr Y
       { and add T to D }
        Add EDx, EBx
       { Plot }
        PushAD
        Push dword ptr Data
        Push dword ptr Image
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr Fill
        LEA EAx, Plot
        CallN32 [ EAx ]
        PopAD
       { Repeat loop or end }
        Loop !Big_Loop1
        !OutShort:
        Jmp !Out
        !Part2:
       { else do calculations }
        XChg EBx, EAx
        Sub EBx, EAx
        Mov EDx, A
        SAR EAx, 1
        Sub EDx, EAx
       { For I := 0 to B }
        Mov ECx, B
        JECxZ !Out
        Inc ECX
        !Big_Loop2:
       { Plot }
        PushAD
        Push dword ptr Data
        Push dword ptr Image
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr Fill
        LEA EAx, Plot
        CallN32 [ EAx ]
        PopAD
       { Decrement Y }
        Dec dword ptr Y
       { If D < 0 then }
        Cmp EDx, 0
        JGE !Over2
       { add A to D }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
        !Over2:
       { else increment X and Add T to D }
        Inc dword ptr X
        Add EDx, EBx
        Loop !Big_Loop2
       { Quit }
        !Out:
      End;
     {$Else}
      Var
        I,
        T,
        D: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Backward starting' );
       {$EndIf}
        If A > B
          then
            Begin
              Asm
                Push EAx
                Push EBx
                Push ECx
               { T := B - A }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EBx
                Sub ECx, EAx
                Mov T, ECx
               { D := B - ( A div 2 ) }
                SAR EAx, 1
                Sub EBx, EAx
                Mov D, EBx
                Pop ECx
                Pop EBx
                Pop EAx
              End;
              Plot( Data, Image, X, Y, Fill );
              For I := 1 to A do
                Begin
                  Asm
                   { Inc( X ) }
                    Inc X
                  End;
                  If D < 0
                    then
                      Asm
                       { D := D + B }
                        Push EAx
                        Mov EAx, B
                        Add D, EAx
                        Pop EAx
                      End
                    else
                      Begin
                        Asm
                          Push EAx
                         { D := D + T }
                          Mov EAx, T
                         { Dec( Y ) }
                          Dec Y
                          Add D, EAx
                          Pop EAx
                        End;
                        Plot( Data, Image, X, Y, Fill );
                      End;
                End;
            End
          else
            Begin
              Asm
                Push EAx
                Push EBx
                Push ECx
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EAx
                Sub ECx, EBx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Mov T, ECx
                Sub EAx, EBx
                Mov D, EAx
                Pop ECx
                Pop EBx
                Pop EAx
              End;
              For I := 0 to B do
                Begin
                  Plot( Data, Image, X, Y, Fill );
                  Asm
                    Push EAx
                   { Dec( Y ) }
                    Dec Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Over
                   { else }
                    @Skip:
                   { Inc( X ) }
                    Inc X
                   { D := D + T }
                    Mov EAx, T
                    @Over:
                    Add D, EAx
                    Pop EAx
                  End;
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Backward finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        I,
        T,
        D: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Backward starting' );
       {$EndIf}
        If A > B
          then
            Begin
             {$IfDef AMD64}
              Asm
               { T := B - A }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EBx
                Sub ECx, EAx
               { D := B - ( A div 2 ) }
                SAR EAx, 1
                Mov T, ECx
                Sub EBx, EAx
                Mov D, EBx
              End [ 'RAx', 'RBx', 'RCx' ];
             {$Else}
             {$IfDef Arm32}
              Asm
               (* T := B - A *)
                LdR R0, A
                LdR R1, B
                Sub R2, R1, R0
                StR R2, T
               (* D := B - ( A div 2 ) *)
                Sub R2, R1, R0, ASR #1
                StR R2, D
              End [ 'R0', 'R1', 'R2' ];
             {$Else}
             {$IfDef Arm64}
              Asm
               (* T := B - A *)
                LdR W0, A
                LdR W1, B
                Sub W2, W1, W0
               (* D := B - ( A div 2 ) *)
                Sub W3, W1, W0, ASR #1
                StR W2, T
                StR W3, D
              End [ 'W0', 'W1', 'W2', 'W3' ];
             {$Else}
              T := B - A;
              D := B - ( A div 2 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {AMD64}
              Plot( Data, Image, X, Y, Fill );
              For I := 1 to A do
                Begin
                 {$IfDef AMD64}
                  Asm
                   { Inc( X ) }
                    Inc X
                  End;
                 {$Else}
                 {$IfDef Arm32}
                  Asm
                    LdR R0, X
                    Add R0, R0, #1
                    StR R0, X
                  End [ 'R0' ];
                 {$Else}
                 {$IfDef Arm64}
                  Asm
                    LdR W0, X
                    Add W0, W0, #1
                    StR W0, X
                  End [ 'W0' ];
                 {$Else}
                  Inc( X );
                 {$EndIf} {Arm64}
                 {$EndIf} {Arm32}
                 {$EndIf} {AMD64}
                  If D < 0
                    then
                     {$IfDef AMD64}
                      Asm
                       { D := D + B }
                        Mov EAx, B
                        Add D, EAx
                      End [ 'RAx' ]
                     {$Else}
                     {$IfDef Arm32}
                      Asm
                        LdR R0, B
                        LdR R1, D
                        Add R0, R0, R1
                        StR R0, D
                      End [ 'R0', 'R1' ]
                     {$Else}
                     {$IfDef Arm64}
                      Asm
                        LdR W0, B
                        LdR W1, D
                        Add W0, W0, W1
                        StR W0, D
                      End [ 'W0', 'W1' ]
                     {$Else}
                      Inc( D, B )
                     {$EndIf} {Arm64}
                     {$EndIf} {Arm32}
                     {$EndIf} {AMD64}
                    else
                      Begin
                       {$IfDef AMD64}
                        Asm
                         { D := D + T }
                          Mov EAx, T
                         { Dec( Y ) }
                          Dec Y
                          Add D, EAx
                        End [ 'RAx' ];
                       {$Else}
                       {$IfDef Arm32}
                        Asm
                          LdR R0, Y
                          Sub R0, R0, #1
                          StR R0, Y
                          LdR R1, T
                          LdR R0, D
                          Add R0, R0, R1
                          StR R0, D
                        End [ 'R0', 'R1' ];
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdR W0, Y
                          LdR W1, T
                          LdR W2, D
                          Sub W0, W0, #1
                          Add W1, W1, W2
                          StR W0, Y
                          StR W1, D
                        End [ 'W0', 'W1', 'W2' ];
                       {$Else}
                        Dec( Y );
                        Inc( D, T )
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {AMD64}
                        Plot( Data, Image, X, Y, Fill );
                      End;
                End;
            End
          else
            Begin
             {$IfDef AMD64}
              Asm
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EAx
                Sub ECx, EBx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Mov T, ECx
                Sub EAx, EBx
                Mov D, EAx
              End [ 'RAx', 'RBx', 'RCx' ];
             {$Else}
             {$IfDef Arm32}
              Asm
               (* T := A - B *)
                LdR R0, A
                LdR R1, B
                Sub R2, R0, R1
                StR R2, T
               (* D := A - ( B div 2 ) *)
                Sub R2, R0, R1, ASR #1
                StR R2, D
              End [ 'R0', 'R1', 'R2' ];
             {$Else}
             {$IfDef Arm64}
              Asm
               (* T := A - B *)
                LdR W0, A
                LdR W1, B
                Sub W2, W0, W1
               (* D := A - ( B div 2 ) *)
                Sub W3, W0, W1, ASR #1
                StR W2, T
                StR W3, D
              End [ 'W0', 'W1', 'W2', 'W3' ];
             {$Else}
              T := A - B;
              D := A - ( B div 2 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {AMD64}
              For I := 0 to B do
                Begin
                  Plot( Data, Image, X, Y, Fill );
                 {$IfDef AMD64}
                  Asm
                   { Dec( Y ) }
                    Dec Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Over
                   { else }
                    @Skip:
                   { Inc( X ) }
                    Inc X
                   { D := D + T }
                    Mov EAx, T
                    @Over:
                    Add D, EAx
                  End [ 'RAx' ];
                 {$Else}
                 {$IfDef Arm32}
                  Asm
                   (* Dec( Y ) *)
                    LdR R1, Y
                    Sub R1, R1, #1
                   (* If D < 0 then ... *)
                    LdR R0, D
                    StR R1, Y
                    Cmp R0, #0
                    LdRGE R1, X
                    AddGE R1, R1, #1
                    StRGE R1, X
                    LdRGE R1, T
                    LdRLt R1, A
                    Add R0, R0, R1
                    StR R0, D
                  End [ 'R0', 'R1' ];
                 {$Else}
                 {$IfDef Arm64}
                  Asm
                   (* Dec( Y ) *)
                    LdR W1, Y
                   (* If D < 0 then ... *)
                    LdR W0, D
                    Sub W1, W1, #1
                    StR W1, Y
                    Cmp W0, WZR
                    B.GE .LSkip
                   (* D := D + A *)
                    LdR W1, A
                    B .LOver
                   (* else D := D + T *)
                    .LSkip:
                   (* Inc( X ) *)
                    LdR W2, X
                    LdR W1, T
                    Add W2, W2, #1
                    StR W2, X
                    .LOver:
                    Add W0, W0, W1
                    StR W0, D
                  End [ 'W0', 'W1', 'W2' ];
                 {$Else}
                  Dec( Y );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        Inc( X );
                        Inc( D, T );
                      End;
                 {$EndIf} {Arm64}
                 {$EndIf} {Arm32}
                 {$EndIf} {AMD64}
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Backward finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Filled Pixel.

    This procedure puts a filled pixel
    in the pixel filling list.

***************************************)

    Procedure Filled_Pixel( Var Data: Work_Type; Image: Pointer; X, Y: LongInt; Var Fill: Fill_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Filled_Pixel starting' );
       {$EndIf}
        If X < 0
          then
            X := 0;
        With Data.Work_Area do
          If ( 0 <= Y ) and ( Y <= Y_Limit )
            then
              If Filling_List[ Y ] = -1
                then
                  Filling_List[ Y ] := X
                else
                  If Filling_List[ Y ] <> X
                    then
                      Begin
                        Pixeled_Type( Image^ ).Fill_Line( Filling_List[ Y ], X, Y, Fill );
                        Filling_List[ Y ] := -1;
                      End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Filled_Pixel finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Filled Line.

    As previously defined.

***************************************)

    Procedure Filled_Line( Var Data: Work_Type; Image: Pointer; X1, Y1, X2, Y2: LongInt; Var Fill: Fill_Type );
      Var
        Hold_Procedure: Do_Pixel_Type;
        A,
        B: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Filled_Line starting' );
       {$EndIf}
       { Initialize variables }
       {$IfDef FreePascal}
        Hold_Procedure := @Filled_Pixel;
       {$Else}
        Hold_Procedure := Filled_Pixel;
       {$EndIf}
       { Perform calculations }
        A := X2 - X1;
        B := Y2 - Y1;
       { Draw the line }
        If A > 0
          then
            If B > 0
              then
                Line_Forward( Data, Image, X1, Y1, A, B, Hold_Procedure, Fill )
              else
                If B < 0
                  then
                    Line_Backward( Data, Image, X1, Y1, A, -B, Hold_Procedure, Fill )
                  else
                    Begin
                      Filled_Pixel( Data, Image, X1, Y1, Fill );
                      Filled_Pixel( Data, Image, X2, Y2, Fill );
                    End
          else
            If B > 0
              then
                Line_Backward( Data, Image, X2, Y2, -A, B, Hold_Procedure, Fill )
              else
                If B < 0
                  then
                    Line_Forward( Data, Image, X2, Y2, -A, -B, Hold_Procedure, Fill )
                  else
                    Begin
                      Filled_Pixel( Data, Image, X1, Y1, Fill );
                      Filled_Pixel( Data, Image, X2, Y2, Fill );
                    End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Filled_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  My do pixel.

    This procedure is defined to allow
    passing the pixel method through a
    variable parameter.

***************************************)

    Procedure My_Do_Pixel( Var Data: Work_Type; Image: Pointer; X, Y: LongInt; Var Fill: Fill_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Do_Pixel starting' );
       {$EndIf}
        Data.Pixel( X, Y );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Do_Pixel finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Work type - Start.

    This constructor starts up the work
    object and initializes the
    structure.

***************************************)

    Constructor Work_Type.Start;
      Const
        Title = 'Work_Type.Start';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the sub-object }
        Create( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Create error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WrkCoreT.' + Title + ': Create error', My_Result );
             {$EndIf}
            End;
       { Initialize the structure }
        Clear;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Work type - Finish.

    This constructor cleans up the work
    type after it's done.

***************************************)

    Destructor Work_Type.Finish;
      Const
        Title = 'Work_Type.Finish';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of core object }
       {$IfDef FreePascal}
        Destroy;
        My_Result := Get_Error_Code;
       {$Else}
        Destroy( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Destroy error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WrkCoreT.' + Title + ': Destroy error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work type - Draw.

    This procedure goes through the
    entire work structure and draws all
    the row in it while releasing the
    data they hold.

***************************************)

    Procedure Work_Type.Draw( Image: Pointer; Var Fill: Fill_Type );
      Const
        Title = 'Work_Type.Draw';
      Var
        Image2: ^Image_Type absolute Image;
        My_Result: LongInt;
        Row_Data: List_Record;
        Current_Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
             { Lock the structure }
              My_Result := Image2^.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'WrkCoreT.' + Title + ': Reserve_Fast error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Get first element }
              My_Result := Find_First_In_Tree( Row_Data );
              While My_Result = 0 do
                Begin
                  Work_Area.Row.Amount := 0;
                  Current_Row := Row_Data.Y_;
                  Repeat
                   { Do the element }
                    If not Add_Row( Row_Data.Start, Row_Data.Finish )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Too many points in the row!' );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'WrkCoreT.' + Title + ' Too many points!', Out_Of_Range );
                         {$EndIf}
                        End;
                   { Get the next element }
                    My_Result := Find_Next_In_Tree( Row_Data );
                  Until ( Row_Data.Y_ <> Current_Row ) or ( My_Result <> 0 );
                 { Draw the row }
                  Draw_Row( Image, Current_Row, Fill );
                End;
             { Release the image }
              My_Result := Image2^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'WrkCoreT.' + Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid image error' );
             {$EndIf}
            End;
        Clear;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work type - Elliptical arc.

    This procedure draws an elliptical
    arc in the work area structure.

***************************************)

    Procedure Work_Type.Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle, X_Radius, Y_Radius: Word );
      Const
        Title = 'Work_Type.Elliptical_Arc';
      Var
        Arc_Coordinate: Arc_Coordinates_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Arc_Coordinate.Start;
       { Draw the arc }
        Internal_Elliptical_Arc( Arc_Coordinate, Image, CX, Cy, Start_Angle, End_Angle, X_Radius, Y_Radius );
        Arc_Coordinate.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work type - Draw row.

    This procedure draws the given row
    of the work area.

***************************************)

    Procedure Work_Type.Draw_Row( Image: Pointer; Y: Integer; Var Fill: Fill_Type );
      Const
        Title = 'Work_Type.Draw_Row';
      Var
        Point: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sort_And_Eliminate_Extras( Work_Area.Row );
        With Work_Area.Row do
          Begin
            Point := 1;
            While Point < Amount do
              Begin
                Pixeled_Type( Image^ ).Fill_Line( Values[ Point ], Values[ Succ( Point ) ], Y, Fill );
                Inc( Point, 2 );
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Work type - Internal elliptical arc.

    This procedure draws the outline of an
    elliptical arc in the work structure.

*************************************************)

    Procedure Work_Type.Internal_Elliptical_Arc( Var Arc_Coordinate: Arc_Coordinates_Type; Image: Pointer;
                                                 CX, CY: LongInt; Start_Angle, End_Angle, X_Radius, Y_Radius: Word );
      Var
        Quad1_End,
        Quad2_End,
        Quad3_End,
        Quad4_End,
        Quad1_Start,
        Quad2_Start,
        Quad3_Start,
        Quad4_Start: LongInt;
        Quad1,
        Quad2,
        Quad3,
        Quad4: Byte;

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Work_Type.Internal_Elliptical_Arc.Small';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          T: TType;
          D: DType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := Cx + X;
              CyPlus := Cy + Y;
              CxMinus := Cx - X;
              CyMinus := Cy - Y;
              If Y > 0
                then
                  Begin
                    If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                      then
                        Pixel( CxPlus, CyMinus );
                    If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                      then
                        Pixel( CxMinus, CyPlus );
                  End;
              If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                then
                  Pixel( CxMinus, CyMinus );
              If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                then
                  Pixel( CxPlus, CyPlus );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := Cx + X;
                  CyPlus := Cy + Y;
                  CxMinus := Cx - X;
                  CyMinus := Cy - Y;
                  If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                    then
                      Pixel( CxPlus, CyMinus );
                  If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                    then
                      Pixel( CxMinus, CyMinus );
                  If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                    then
                      Pixel( CxMinus, CyPlus );
                  If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                    then
                      Pixel( CxPlus, CyPlus );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a large ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Work_Type.Internal_Elliptical_Arc.Large';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          T: TXType;
          D: DXType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := Cx + X;
              CyPlus := Cy + Y;
              CxMinus := Cx - X;
              CyMinus := Cy - Y;
              If Y > 0
                then
                  Begin
                    If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                      then
                        Pixel( CxPlus, CyMinus );
                    If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                      then
                        Pixel( CxMinus, CyPlus );
                  End;
              If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                then
                  Pixel( CxMinus, CyMinus );
              If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                then
                  Pixel( CxPlus, CyPlus );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := Cx + X;
                  CyPlus := Cy + Y;
                  CxMinus := Cx - X;
                  CyMinus := Cy - Y;
                  If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                    then
                      Pixel( CxPlus, CyMinus );
                  If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                    then
                      Pixel( CxMinus, CyMinus );
                  If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                    then
                      Pixel( CxMinus, CyPlus );
                  If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                    then
                      Pixel( CxPlus, CyPlus );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Work_Type.Internal_Elliptical_Arc';
      Var
        Value: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
             { Adjust parameters }
              While Start_Angle > 360 do
                Dec( Start_Angle, 360 );
              While End_Angle > 360 do
                Dec( End_Angle, 360 );
              If End_Angle < Start_Angle
                then
                  Inc( End_Angle, 360 );
             { Perform calculations }
              Arc_Coordinate.Center_X_Coordinate := CX;
              Arc_Coordinate.Center_Y_Coordinate := CY;
              Value := Start_Angle * ( Pi / 180.0 );
              Arc_Coordinate.Start_X_Coordinate := Trunc( X_Radius * Cos( Value ) );
              Arc_Coordinate.Start_Y_Coordinate := -Trunc( Y_Radius * Sin( Value ) );
              Value := End_Angle * ( Pi / 180.0 );
              Arc_Coordinate.Finish_X_Coordinate := Trunc( X_Radius * Cos( Value ) );
              Arc_Coordinate.Finish_Y_Coordinate := -Trunc( Y_Radius * Sin( Value ) );
              Quad1_Start := 0;
              Quad1_End := Y_Radius;
              Quad2_Start := Y_Radius;
              Quad2_End := 0;
              Quad3_Start := 0;
              Quad3_End := -Y_Radius;
              Quad4_Start := -Y_Radius;
              Quad4_End := 0;
              Quad1 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 0, 90, Quad1_Start, Quad1_End );
              Quad2 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 90, 180, Quad2_Start, Quad2_End );
              Quad3 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 180, 270, Quad3_Start, Quad3_End );
              Quad4 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 270, 360, Quad4_Start, Quad4_End );
             { Draw the arc }
              Try
                If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
                  then
                    Small
                  else
                    Large;
              Except
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Exception occured!' );
               {$EndIf}
              End;
             { Adjust the result }
              With Arc_Coordinate do
                Begin
                  Inc( Start_X_Coordinate, CX );
                  Inc( Start_Y_Coordinate, CY );
                  Inc( Finish_X_Coordinate, CX );
                  Inc( Finish_Y_Coordinate, CY );
                End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid image error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work type - Line.

    This procedure draws a line in the
    structure.

***************************************)

    Procedure Work_Type.Line( Image: Pointer; X1, Y1, X2, Y2: LongInt; Var Fill: Fill_Type );
      Const
        Title = 'Work_Type.Line';
      Var
        Hold_Procedure: Do_Pixel_Type;
        A,
        B: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
       {$IfDef FreePascal}
        Hold_Procedure := @My_Do_Pixel;
       {$Else}
        Hold_Procedure := My_Do_Pixel;
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
              A := X2 - X1;
              B := Y2 - Y1;
              If A > 0
                then
                  If B > 0
                    then
                      Line_Forward( Self, Image, X1, Y1, A, B, Hold_Procedure, Fill )
                    else
                      If B < 0
                        then
                          Line_Backward( Self, Image, X1, Y1, A, -B, Hold_Procedure, Fill )
                        else
                          Begin
                            Pixel( X1, Y1 );
                            Pixel( X2, Y2 );
                          End
                else
                  If B > 0
                    then
                      Line_Backward( Self, Image, X2, Y2, -A, B, Hold_Procedure, Fill )
                    else
                      If B < 0
                        then
                          Line_Forward( Self, Image, X2, Y2, -A, -B, Hold_Procedure, Fill )
                        else
                          Begin
                            Pixel( X1, Y1 );
                            Pixel( X2, Y2 );
                          End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid image error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work type - Ellipse.

    This procedure draws an ellipse
    around the given point in the
    structure.

***************************************)

    Procedure Work_Type.Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word );

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Work_Type.Ellipse.Small';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          T: TType;
          D: DType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := Cx + X;
              CyPlus := Cy + Y;
              CxMinus := Cx - X;
              CyMinus := Cy - Y;
              If Y > 0
                then
                  Begin
                    Pixel( CxPlus, CyMinus );
                    Pixel( CxMinus, CyPlus );
                  End;
              Pixel( CxPlus, CyPlus );
              Pixel( CxMinus, CyMinus );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := Cx + X;
                  CyPlus := Cy + Y;
                  CxMinus := Cx - X;
                  CyMinus := Cy - Y;
                  Pixel( CxPlus, CyPlus );
                  Pixel( CxMinus, CyPlus );
                  Pixel( CxPlus, CyMinus );
                  Pixel( CxMinus, CyMinus );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a large ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Work_Type.Ellipse.Large';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          T: TXType;
          D: DXType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := Cx + X;
              CyPlus := Cy + Y;
              CxMinus := Cx - X;
              CyMinus := Cy - Y;
              If Y > 0
                then
                  Begin
                    Pixel( CxPlus, CyMinus );
                    Pixel( CxMinus, CyPlus );
                  End;
              Pixel( CxPlus, CyPlus );
              Pixel( CxMinus, CyMinus );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := Cx + X;
                  CyPlus := Cy + Y;
                  CxMinus := Cx - X;
                  CyMinus := Cy - Y;
                  Pixel( CxPlus, CyPlus );
                  Pixel( CxMinus, CyPlus );
                  Pixel( CxPlus, CyMinus );
                  Pixel( CxMinus, CyMinus );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Work_Type.Ellipse';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
         { Draw the arc }
          If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
            then
              Small
            else
              Large;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dither fill ellipse.

    As previously defined.

***************************************)

    Procedure Dither_Fill_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word_Type; Color: Image_Element );
      Var
        Image2: ^Pixeled_Type absolute Image;

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Dither_Fill_Ellipse.Small';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus,
          My_Result: LongInt;
          T: TType;
          D: DType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              My_Result := Image2^.Dither( CyPlus, CxPlus, CxMinus, Color );
              If CyPlus <> CyMinus
                then
                  My_Result := Image2^.Dither( CyMinus, CxPlus, CxMinus, Color );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  My_Result := Image2^.Dither( CyPlus, CxPlus, CxMinus, Color );
                  My_Result := Image2^.Dither( CyMinus, CxPlus, CxMinus, Color );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a large ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Dither_Fill_Ellipse.Large';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus,
          My_Result: LongInt;
          T: TXType;
          D: DXType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              My_Result := Image2^.Dither( CyPlus, CxPlus, CxMinus, Color );
              If CyPlus <> CyMinus
                then
                  My_Result := Image2^.Dither( CyMinus, CxPlus, CxMinus, Color );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  My_Result := Image2^.Dither( CyPlus, CxPlus, CxMinus, Color );
                  My_Result := Image2^.Dither( CyMinus, CxPlus, CxMinus, Color );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Dither_Fill_Ellipse';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Image2^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WrkCoreT.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Exit;
                End;
           { Draw the ellipse }
            Try
              If ( ( CX - X_Radius ) <= X_Area ) and ( ( CX + X_Radius ) > 0 )
                then
                  If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
                    then
                      Small
                    else
                      Large;
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception occured!' );
             {$EndIf}
            End;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WrkCoreT.' + Title + ': Release error', My_Result );
                 {$EndIf}
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Dither fill 3-dimensional Ellipse.

    This procedure fills the box with a dithered
    pattern.

*************************************************)

    Procedure Dither_Fill_3D_Ellipse( Image: Pointer; CX, CY, Z: LongInt; X_Radius, Y_Radius: Word; Color: Image_Element );
      Var
        Image2: ^Pixeled_Type absolute Image;

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Dither_Fill_3D_Ellipse.Small';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus,
          My_Result: LongInt;
          T: TType;
          D: DType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              My_Result := Image2^.Dither_3D( CyPlus, CxPlus, CxMinus, Z, Color );
              If CyPlus <> CyMinus
                then
                  My_Result := Image2^.Dither_3D( CyMinus, CxPlus, CxMinus, Z, Color );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  My_Result := Image2^.Dither_3D( CyPlus, CxPlus, CxMinus, Z, Color );
                  My_Result := Image2^.Dither_3D( CyMinus, CxPlus, CxMinus, Z, Color );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a larger ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Dither_Fill_3D_Ellipse.Large';
        Var
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus,
          My_Result: LongInt;
          T: TXType;
          D: DXType;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              My_Result := Image2^.Dither_3D( CyPlus, CxPlus, CxMinus, Z, Color );
              If CyPlus <> CyMinus
                then
                  My_Result := Image2^.Dither_3D( CyMinus, CxPlus, CxMinus, Z, Color );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  My_Result := Image2^.Dither_3D( CyPlus, CxPlus, CxMinus, Z, Color );
                  My_Result := Image2^.Dither_3D( CyMinus, CxPlus, CxMinus, Z, Color );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Dither_Fill_3D_Ellipse';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Image2^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WrkCoreT.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Exit;
                End;
           { Draw the ellipse }
            Try
              If ( ( CX - X_Radius ) <= X_Area ) and ( ( CX + X_Radius ) > 0 )
                then
                  If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
                    then
                      Small
                    else
                      Large;
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception occured!' );
             {$EndIf}
            End;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WrkCoreT.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dither Ellipse.

    As previously defined.

***************************************)

    Procedure Dither_Ellipse( Image: Pointer; X, Y: LongInt; X_Radius, Y_Radius: Word_Type; Color: Image_Element );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dither_Ellipse starting' );
       {$EndIf}
       { Draw the ellipse }
        Dither_Fill_Ellipse( Image, X, Y, X_Radius, Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dither_Ellipse finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Dither 3-Dimensional Ellipse.

    As previously defined.

*************************************************)

    Procedure Dither_3D_Ellipse( Image: Pointer; X, Y, Z: LongInt; X_Radius, Y_Radius: Word_Type; Color: Image_Element );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dither_3D_Ellipse starting' );
       {$EndIf}
       { Draw the ellipse }
        Dither_Fill_3D_Ellipse( Image, X, Y, Z, X_Radius, Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dither_3D_Ellipse finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'WrkCoreT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'WrkCoreT initialized' );
   {$EndIf}
  End.


