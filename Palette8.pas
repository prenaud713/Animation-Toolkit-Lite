(*****************************************************************************

  Palette 8
    Unit version 2.49

  This unit is designed to combine the palette routines together to remove
    redundant code.

  How it works:
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired result.

  Features:
    Extensive use of assembler code for maximum speed.

  Limitations:
    Some of this unit is written in assembly, as normal pascal programming
    can be very limited sometimes.

  Warning!
    Debugging and altering of the assembler code should only be attempted by
      experienced assembler programmers.

  Versions
    1.00 - Original version.
    1.10 - Added tracing code.
    1.20 - Added support for Windos95.
    1.30 - Updated code for compactness.
    1.40 - Updated debug/trace code.
    2.00 - Altered code for major system rewrite.
    2.10 - Moved data structures internal to the object.
    2.20 - Updated code to support Free Pascal compiler.
    2.30 - Updated to use Trace unit and to use new semaphore routines.
    2.40 - Updated unit for Delphi and Windows64.
    2.41 - Updated code for tracing.
    2.42 - altered Internal_Map_Color for additional speed.
    2.43 - Selected improvements to increase speed.
    2.44 - Still more tweaks for speed.
    2.45 - Added Arm 32-bit assembler code.
    2.46 - Minor alterations for faster performance.
    2.47 - Added Arm 64-bit assembler code.
    2.48 - Optimized Arm 64-bit assembler code.
    2.49 - Added Intel 16-bit assembler code.

  Authors:
    Paul Renaud - 2019-2025, 2015-2017, 2003-1999, 1997, 1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux ARM(32/64-Untested), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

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

Unit Palette8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlays & Numeric Co-processor }
    {$R-,S-}     { Turn off range checking & stack checking }
   {$EndIf}

    Uses
      ScrnBse8,
      Semaphor;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

(***************************************

  Search_start

    This byte defines where on the color
    table to start color searching in
    the adaptive palette state.

    Note that by default the first 16
    colors are not normally used because
    they aren't adjusted by the palette
    fading routines, but by changing
    this value to 1, the lower colors
    can be returned and can save
    additional palette entries.

***************************************)

    Const
      Search_Start: Byte = 17;

    Type
     { Holds the Palette map - DO NOT CHANGE! }
      Palette_Info_Type = packed Array[ 0 .. 5, 0 .. 5, 0 .. 5 ] of Byte;

     { This defines the DOS data structure used access the Palette. - DO NOT CHANGE! }
      Color_Info_Type = packed Array[ 1 .. 3 ] of Byte;
      Palette_Array_Type = packed Array[ 0 .. 255 ] of Color_Info_Type;

     { This type defines the new screen object for palette use }
      Palette_Screen_Type = Object( Screen_Type )
                              Constructor Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
                             {$IfDef FreePascal}
                              Destructor Finish; virtual;
                             {$Else}
                              Destructor Finish( Var My_Result: Integer_Type ); virtual;
                             {$EndIf}
                              Function  Fade_Screen_To_Color( Time, Color: LongInt ): Integer_Type; virtual;
                              Function  Find_Color( Color: LongInt ): LongInt; virtual;
                              Function  Internal_Map_Color( Red, Blue, Green: Byte ): LongInt; virtual;
                              Function  Map_Color( Red, Blue, Green: Byte ): LongInt; virtual;
                              Function  Release_Palette: Integer_Type; virtual;
                              Function  Reserve_Palette: Integer_Type; virtual;
                              Function  Reverse_Screen_Fade( Time: LongInt ): Integer_Type; virtual;
                              Function  Seperate_Color( Color: LongInt; Var Red, Blue, Green: Byte ): Integer_Type; virtual;
                              Function  Set_The_Palette( Adaptive: Boolean ): Integer_Type; virtual;
                             Private
                              Faded,
                              Adaptive_Palette: Boolean;
                              My_Palette: Palette_Info_Type;
                              Palette_Free: Word;
                              Internal_Palette: Palette_Array_Type;
                              Div_Array: Array[ 0 .. 255 ] of Byte;
                              Palette_Semaphore: Semaphore_Type;
                              Function  Adjust_Color( Var Color_Information, Target: Color_Info_Type ): Boolean;
                              Function  Adjust_Palette_Fade( Var Palette: Palette_Array_Type;
                                                             Var Target: Color_Info_Type ): Boolean;
                              Function  Adjust_Palette_Restore( Var Current, Target: Palette_Array_Type ): Boolean;
                              Procedure Generate_Palette( Var Palette: Palette_Array_Type; Var Data: Palette_Info_Type );
                              Function  Set_Palette( Var Palette: Palette_Array_Type ): Integer_Type;
                            End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { Generates quicker assembly code }
    {$UnDef Quicker}
    {$Define Quicker}

   { Generates optimized code for added speed }
    {$UnDef Optimize}
    {$Define Optimize}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef MSDOS}
      DOS,
     {$Else}
      ScrnBufC,
      ScrnBuf8,
     {$EndIf} {DOS}
      Time;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Used to define the allowable alternation in color matching }
      Tolerance = 2;

     { Used to map the expanded colors }
      Color_Width_N = 126;
      Color_Width_D = 10;
      Start_Palette = 16;

   {$IfDef Trace}
    Var
     { Holds the Trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Palette screen type - Start.

    This method sets up the palette screen system
    and initilizes it's internal values.

*************************************************)

    Constructor Palette_Screen_Type.Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
      Const
        Title = 'Palette_Screen_Type.Start';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Adaptive_Palette := False;
        Palette_Free := 0;
        FillChar( My_Palette, SizeOf( My_Palette ), #0 );
        FillChar( Internal_Palette, SizeOf( Internal_Palette ), #0 );
        For Indexer := 0 to 255 do
          Div_Array[ Indexer ] := Indexer div 43;
        Faded := True;
       { Start the semaphore }
        My_Result := Start_Mutex_Semaphore( Palette_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the core object }
        Screen_Type.Start( Width, Height, Data, My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Palette screen type - Finish.

    This method disposes of the palette screen
    type and cleans up the structure.

*************************************************)

    Destructor Palette_Screen_Type.Finish;
      Const
        Title = 'Palette_Screen_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Finish the base object }
       {$IfNDef FreePascal}
        Screen_Type.Finish( My_Result );
       {$Else}
        Screen_Type.Finish;
        My_Result := Screen_Type.Get_Error_Code;
       {$EndIf}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Palette screen type - Generate palette.

    This method generates a stepping palette and sets up
    the palette structure.

***********************************************************)

    Procedure Palette_Screen_Type.Generate_Palette( Var Palette: Palette_Array_Type; Var Data: Palette_Info_Type );
      Const
        Title = 'Palette_Screen_Type.Generate_Palette';
      Var
        Red,
        Blue,
        Green,
       {$IfDef StupidCompiler}
        My_Byte,
       {$EndIf}
        For_Red,
        For_Blue,
        For_Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       (* This method reduces the necessary calculations making it faster *)
        For Red := 0 to 5 do
          Begin
            For_Red := ( Red * Color_Width_N ) div Color_Width_D;
            For Blue := 0 to 5 do
              Begin
                For_Blue := ( Blue * Color_Width_N ) div Color_Width_D;
                For Green := 0 to 5 do
                  Begin
                    For_Green := ( Green * Color_Width_N ) div Color_Width_D;
                    Palette[ Palette_Free, 1 ] := For_Red;
                    Palette[ Palette_Free, 2 ] := For_Green;
                    Palette[ Palette_Free, 3 ] := For_Blue;
                   {$IfDef StupidCompiler}
                    My_Byte := Palette_Free;
                    Data[ Red, Blue, Green ] := My_Byte;
                   {$Else}
                    Data[ Red, Blue, Green ] := Palette_Free;
                   {$EndIf}
                    Inc( Palette_Free );
                  End;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Set palette.

    This function sets the actual system palette
    to match the internal palette.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Palette_Screen_Type.Set_Palette( Var Palette: Palette_Array_Type ): Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Set_Palette';
      Var
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$Else}
        My_Result: LongInt;
        Tries: Integer_Type;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef MSDOS}
        The_Registers.Ah := $10;  { Service }
        The_Registers.Al := $12;  { Subservice }
        The_Registers.Bx := 17;
        The_Registers.Cx := 239;
        The_Registers.Es := Seg( Palette[ 17 ] );
        The_Registers.Dx := Ofs( Palette[ 17 ] );
        Intr( $10, The_Registers );
       { Set the return code }
        Set_Palette := 0;
       {$Else}
        Tries := 5000;
        Repeat
          My_Result := Put_Color_Registers( 17, Palette[ 17 ] );
          Dec( Tries );
        Until ( Tries < 0 ) or ( My_Result = 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Put_Color_Registers error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Put_Color_Registers error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Palette := My_Result;
       {$EndIf} {DOS}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Adjust color.

    This function adjusts the given color value
    in the palette to match more closely with the
    target color for screen fades and such.  It
    returns true if successful, otherwise false.

*************************************************)

    Function Palette_Screen_Type.Adjust_Color( Var Color_Information, Target: Color_Info_Type ): Boolean;
     {$IfNDef Quicker}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Screen_Type.Adjust_Color starting' );
       {$EndIf}
       { Set default return value }
        Adjust_Color := False;
        If Color_Information[ 1 ] <> Target[ 1 ]
          then
            Begin
              If Color_Information[ 1 ] > Target[ 1 ]
                then
                  Dec( Color_Information[ 1 ] )
                else
                  Inc( Color_Information[ 1 ] );
              Adjust_Color := True;
            End;
        If Color_Information[ 2 ] <> Target[ 2 ]
          then
            Begin
              If Color_Information[ 2 ] > Target[ 2 ]
                then
                  Dec( Color_Information[ 2 ] )
                else
                  Inc( Color_Information[ 2 ] );
              Adjust_Color := True;
            End;
        If Color_Information[ 3 ] <> Target[ 3 ]
          then
            Begin
              If Color_Information[ 3 ] > Target[ 3 ]
                then
                  Dec( Color_Information[ 3 ] )
                else
                  Inc( Color_Information[ 3 ] );
              Adjust_Color := True;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Screen_Type.Adjust_Color finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Target
        Mov EDi, Color_Information
        XOr EAx, EAx
        CmpSB
        JE !Skip1
        Mov EAx, 1
        JL !Over1
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip1
        !Over1:
        Dec byte ptr [ EDi - 1 ]
        !Skip1:
        CmpSB
        JE !Skip2
        Mov EAx, 1
        JL !Over2
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip2
        !Over2:
        Dec byte ptr [ EDi - 1 ]
        !Skip2:
        CmpSB
        JE !Done
        Mov EAx, 1
        JL !Over3
        Inc byte ptr [ EDi - 1 ]
        Jmp !Done
        !Over3:
        Dec byte ptr [ EDi - 1 ]
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Screen_Type.Adjust_Color starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, Target
          Mov EDi, Color_Information
          Mov EAx, False
          CmpSB
          JE @Skip1
          Mov EAx, True
          JL @Over1
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip1
          @Over1:
          Dec byte ptr [ EDi - 1 ]
          @Skip1:
          CmpSB
          JE @Skip2
          Mov EAx, True
          JL @Over2
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip2
          @Over2:
          Dec byte ptr [ EDi - 1 ]
          @Skip2:
          CmpSB
          JE @Done
          Mov EAx, True
          JL @Over3
          Inc byte ptr [ EDi - 1 ]
          Jmp @Done
          @Over3:
          Dec byte ptr [ EDi - 1 ]
          @Done:
          Mov @Result, Al
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Screen_Type.Adjust_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, Color_Information
        LDs Si, Target
        XOr Bx, Bx
        CmpSB
        JE @Skip1
        Mov Bx, True
        JL @Over1
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip1
        @Over1:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip1:
        CmpSB
        JE @Skip2
        Mov Bx, True
        JL @Over2
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip2
        @Over2:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip2:
        CmpSB
        JE @Done
        Mov Bx, True
        JL @Over3
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Done
        @Over3:
        Dec byte ptr [ Es:Di - 1 ]
        @Done:
        Mov Ax, Bx
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Screen_Type.Adjust_Color starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Target
          Mov RDi, Color_Information
          Mov Al, False
          CmpSB
          JE @Skip1
          Mov Al, True
          JL @Over1
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip1
          @Over1:
          Dec byte ptr [ RDi - 1 ]
          @Skip1:
          CmpSB
          JE @Skip2
          Mov Al, True
          JL @Over2
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip2
          @Over2:
          Dec byte ptr [ RDi - 1 ]
          @Skip2:
          CmpSB
          JE @Done
          Mov Al, True
          JL @Over3
          Inc byte ptr [ RDi - 1 ]
          Jmp @Done
          @Over3:
          Dec byte ptr [ RDi - 1 ]
          @Done:
          Mov @Result, Al
        End [ 'RAx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Target
          LdR X1, Color_Information
          Mov W2, False
          LdRB W3, [ X0 ], #1
          LdRB W4, [ X1 ]
          Cmp W3, W4
          B.Eq .LSkip1
          Mov W2, True
          B.Lt .LOver1
          Add W4, W4, #1
          B .LSkip1
          .LOver1:
          Sub W4, W4, #1
          .LSkip1:
          StRB W4, [ X1 ], #1
          LdRB W3, [ X0 ], #1
          LdRB W4, [ X1 ]
          Cmp W3, W4
          B.Eq .LSkip2
          Mov W2, True
          B.Lt .LOver2
          Add W4, W4, #1
          B .LSkip2
          .LOver2:
          Sub W4, W4, #1
          .LSkip2:
          StRB W4, [ X1 ], #1
          LdRB W3, [ X0 ], #1
          LdRB W4, [ X1 ]
          Cmp W3, W4
          B.Eq .LSkip3
          Mov W2, True
          B.Lt .LOver3
          Add W4, W4, #1
          B .LSkip3
          .LOver3:
          Sub W4, W4, #1
          .LSkip3:
          StRB W4, [ X1 ], #1
          StRB W2, __Result
        End [ 'X0', 'X1', 'W2', 'W3', 'W4' ];
       {$Else}
        Adjust_Color := False;
        If Color_Information[ 1 ] <> Target[ 1 ]
          then
            Begin
              If Color_Information[ 1 ] > Target[ 1 ]
                then
                  Dec( Color_Information[ 1 ] )
                else
                  Inc( Color_Information[ 1 ] );
              Adjust_Color := True;
            End;
        If Color_Information[ 2 ] <> Target[ 2 ]
          then
            Begin
              If Color_Information[ 2 ] > Target[ 2 ]
                then
                  Dec( Color_Information[ 2 ] )
                else
                  Inc( Color_Information[ 2 ] );
              Adjust_Color := True;
            End;
        If Color_Information[ 3 ] <> Target[ 3 ]
          then
            Begin
              If Color_Information[ 3 ] > Target[ 3 ]
                then
                  Dec( Color_Information[ 3 ] )
                else
                  Inc( Color_Information[ 3 ] );
              Adjust_Color := True;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Screen_Type.Adjust_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Quicker}

(**********************************************************

  Function:  Palette screen type - Adjust palette fade.

    This function takes the whole palette and adjusts it
    toward the target palette.  It returns true if
    successful, otherwise false.

***********************************************************)

    Function Palette_Screen_Type.Adjust_Palette_Fade( Var Palette: Palette_Array_Type;
                                                      Var Target: Color_Info_Type ): Boolean;
     {$IfNDef Quicker}
      Const
        Title = 'Palette_Screen_Type.Adjust_Palette_Fade';
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Adjust_Palette_Fade := False;
        For Indexer := Succ( Start_Palette ) to 255 do
          If Adjust_Color( Palette[ Indexer ], Target )
            then
              Adjust_Palette_Fade := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Const
        My_Offset = 3 * Succ( Start_Palette );
        My_Length = 255 - Succ( Start_Palette );
      Asm
        ClD
        Mov EDi, Palette
        Mov ECx, My_Length
        Add EDi, My_Offset
        XOr EAx, EAx
        !Repeat_Loop:
        Mov ESi, Target
        CmpSB
        JE !Skip1
        Mov EAx, 1
        JL !Over1
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip1
        !Over1:
        Dec byte ptr [ EDi - 1 ]
        !Skip1:
        CmpSB
        JE !Skip2
        Mov EAx, 1
        JL !Over2
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip2
        !Over2:
        Dec byte ptr [ EDi - 1 ]
        !Skip2:
        CmpSB
        JE !Skip3
        Mov EAx, 1
        JL !Over3
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip3
        !Over3:
        Dec byte ptr [ EDi - 1 ]
        !Skip3:
        Loop !Repeat_Loop
      End;
     {$Else}
      Const
        Title = 'Palette_Screen_Type.Adjust_Palette_Fade';
        My_Offset = 3 * Succ( Start_Palette );
        My_Length = 255 - Succ( Start_Palette );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov EDi, Palette
          Mov ECx, My_Length
          Add EDi, My_Offset
          Mov EAx, False
          @Repeat_Loop:
          Mov ESi, Target
          CmpSB
          JE @Skip1
          Mov EAx, True
          JL @Over1
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip1
          @Over1:
          Dec byte ptr [ EDi - 1 ]
          @Skip1:
          CmpSB
          JE @Skip2
          Mov EAx, True
          JL @Over2
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip2
          @Over2:
          Dec byte ptr [ EDi - 1 ]
          @Skip2:
          CmpSB
          JE @Skip3
          Mov EAx, True
          JL @Over3
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip3
          @Over3:
          Dec byte ptr [ EDi - 1 ]
          @Skip3:
          Loop @Repeat_Loop
          Mov @Result, Al
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Const
        My_Offset = 3 * Succ( Start_Palette );
        My_Length = 255 - Succ( Start_Palette );
      Asm
        Push Ds
        ClD
        LEs Di, Palette
        Add Di, My_Offset
        Mov Cx, My_Length
        XOr Bx, Bx
        @Repeat_Loop:
        LDs Si, Target
        CmpSB
        JE @Skip1
        Mov Bx, True
        JL @Over1
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip1
        @Over1:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip1:
        CmpSB
        JE @Skip2
        Mov Bx, True
        JL @Over2
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip2
        @Over2:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip2:
        CmpSB
        JE @Skip3
        Mov Bx, True
        JL @Over3
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip3
        @Over3:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip3:
        Loop @Repeat_Loop
        Mov Ax, Bx
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'Palette_Screen_Type.Adjust_Palette_Fade';
        My_Offset = 3 * Succ( Start_Palette );
        My_Length = 255 - Succ( Start_Palette );
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov RDi, Palette
          Mov RCx, My_Length
          Add RDi, My_Offset
          Mov Al, False
          @Repeat_Loop:
          Mov RSi, Target
          CmpSB
          JE @Skip1
          Mov Al, True
          JL @Over1
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip1
          @Over1:
          Dec byte ptr [ RDi - 1 ]
          @Skip1:
          CmpSB
          JE @Skip2
          Mov Al, True
          JL @Over2
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip2
          @Over2:
          Dec byte ptr [ RDi - 1 ]
          @Skip2:
          CmpSB
          JE @Skip3
          Mov Al, True
          JL @Over3
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip3
          @Over3:
          Dec byte ptr [ RDi - 1 ]
          @Skip3:
          Loop @Repeat_Loop
          Mov @Result, Al
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          Mov R0, False
          LdR R1, Palette
          Mov R2, My_Offset
          Mov R3, My_Length
          Add R1, R1, R2
          .Loop:
          LdR R2, Target
         (* First value *)
          LdRB R5, [ R1 ]
          LdRB R6, [ R2 ], #1
          Cmp R5, R6
          AddLt R5, R5, #1
          SubGt R5, R5, #1
          StRBNE R5, [ R1 ]
          MovNE R0, True
          Add R1, R1, #1
         (* Second value *)
          LdRB R5, [ R1 ]
          LdRB R6, [ R2 ], #1
          Cmp R5, R6
          AddLt R5, R5, #1
          SubGt R5, R5, #1
          StRBNE R5, [ R1 ]
          MovNE R0, True
          Add R1, R1, #1
         (* Third value *)
          LdRB R5, [ R1 ]
          LdRB R6, [ R2 ], #1
          Cmp R5, R6
          AddLt R5, R5, #1
          SubGt R5, R5, #1
          StRBNE R5, [ R1 ]
          MovNE R0, True
          Add R1, R1, #1
         (* Repeat *)
          SubS R3, R3, #1
          BGt .Loop
          StrB R0, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          Mov W0, False
          LdR X1, Palette
          Mov X2, My_Offset
          Mov W3, My_Length
          Mov W4, True
          Add X1, X1, X2
          .Loop:
          LdR X2, Target
         (* First value *)
          LdRB W5, [ X1 ]
          LdRB W6, [ X2 ], #1
          Cmp W5, W6
          CInc W5, W5, Lt
          B.LE .LOver1
          Sub W5, W5, #1
          .LOver1:
          CSel W0, W4, W0, NE
          StRB W5, [ X1 ], #1
         (* Second value *)
          LdRB W5, [ X1 ]
          LdRB W6, [ X2 ], #1
          Cmp W5, W6
          CInc W5, W5, Lt
          B.LE .LOver2
          Sub W5, W5, #1
          .LOver2:
          CSel W0, W4, W0, NE
          StRB W5, [ X1 ], #1
         (* Third value *)
          LdRB W5, [ X1 ]
          LdRB W6, [ X2 ], #1
          Cmp W5, W6
          CInc W5, W5, Lt
          B.LE .LOver3
          Sub W5, W5, #1
          .LOver3:
          CSel W0, W4, W0, NE
          StRB W5, [ X1 ], #1
         (* Repeat *)
          SubS W3, W3, #1
          B.Gt .Loop
          StrB W0, __Result
        End [ 'W0', 'X1', 'X2', 'W3', 'W4', 'W5', 'W6' ];
       {$Else}
        Adjust_Palette_Fade := False;
        For Indexer := Succ( Start_Palette ) to 255 do
          If Adjust_Color( Palette[ Indexer ], Target )
            then
              Adjust_Palette_Fade := True;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Quicker}

(***********************************************************

  Function:  Palette screen type - Adjust palette restore.

    This function takes the palette and movesit toward the
    original color palette.  It returns true if successful,
    otherwise false.

***********************************************************)

    Function Palette_Screen_Type.Adjust_Palette_Restore( Var Current, Target: Palette_Array_Type ): Boolean;
     {$IfNDef Quicker}
      Const
        Title = 'Palette_Screen_Type.Adjust_Palette_Restore';
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Adjust_Palette_Restore := False;
        For Indexer := Succ( Start_Palette ) to 255 do
          If Adjust_Color( Current[ Indexer ], Target[ Indexer ] )
            then
              Adjust_Palette_Restore := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EDi, Current
        Mov ESi, Target
        Add EDi, 51
        Add ESi, 51
        Mov ECx, 238
        XOr EAx, EAx
        !Repeat_Loop:
        CmpSB
        JE !Skip1
        Mov EAx, 1
        JL !Over1
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip1
        !Over1:
        Dec byte ptr [ EDi - 1 ]
        !Skip1:
        CmpSB
        JE !Skip2
        Mov EAx, 1
        JL !Over2
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip2
        !Over2:
        Dec byte ptr [ EDi - 1 ]
        !Skip2:
        CmpSB
        JE !Skip3
        Mov EAx, 1
        JL !Over3
        Inc byte ptr [ EDi - 1 ]
        Jmp !Skip3
        !Over3:
        Dec byte ptr [ EDi - 1 ]
        !Skip3:
        Loop !Repeat_Loop
      End;
     {$Else}
      Const
        Title = 'Palette_Screen_Type.Adjust_Palette_Restore';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push EDi
          Push ESi
          ClD
          Mov EDi, Current
          Mov ESi, Target
          Add EDi, 51
          Add ESi, 51
          Mov ECx, 238
          Mov EAx, False
          @Repeat_Loop:
          CmpSB
          JE @Skip1
          Mov EAx, True
          JL @Over1
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip1
          @Over1:
          Dec byte ptr [ EDi - 1 ]
          @Skip1:
          CmpSB
          JE @Skip2
          Mov EAx, True
          JL @Over2
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip2
          @Over2:
          Dec byte ptr [ EDi - 1 ]
          @Skip2:
          CmpSB
          JE @Skip3
          Mov EAx, True
          JL @Over3
          Inc byte ptr [ EDi - 1 ]
          Jmp @Skip3
          @Over3:
          Dec byte ptr [ EDi - 1 ]
          @Skip3:
          Loop @Repeat_Loop
          Mov @Result, Al
          Pop ESi
          Pop EDi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        LEs Di, Current
        LDs Si, Target
        Add Di, 51
        Add Si, 51
        Mov Cx, 238
        XOr Bx, Bx
        @Repeat_Loop:
        CmpSB
        JE @Skip1
        Mov Bx, True
        JL @Over1
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip1
        @Over1:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip1:
        CmpSB
        JE @Skip2
        Mov Bx, True
        JL @Over2
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip2
        @Over2:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip2:
        CmpSB
        JE @Skip3
        Mov Bx, True
        JL @Over3
        Inc byte ptr [ Es:Di - 1 ]
        Jmp @Skip3
        @Over3:
        Dec byte ptr [ Es:Di - 1 ]
        @Skip3:
        Loop @Repeat_Loop
        Mov Ax, Bx
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'Palette_Screen_Type.Adjust_Palette_Restore';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov RDi, Current
          Mov RSi, Target
          Add RDi, 51
          Add RSi, 51
          Mov RCx, 238
          Mov Al, False
          @Repeat_Loop:
          CmpSB
          JE @Skip1
          Mov Al, True
          JL @Over1
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip1
          @Over1:
          Dec byte ptr [ RDi - 1 ]
          @Skip1:
          CmpSB
          JE @Skip2
          Mov Al, True
          JL @Over2
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip2
          @Over2:
          Dec byte ptr [ RDi - 1 ]
          @Skip2:
          CmpSB
          JE @Skip3
          Mov Al, True
          JL @Over3
          Inc byte ptr [ RDi - 1 ]
          Jmp @Skip3
          @Over3:
          Dec byte ptr [ RDi - 1 ]
          @Skip3:
          Loop @Repeat_Loop
          Mov @Result, Al
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
        Adjust_Palette_Restore := False;
        For Indexer := Succ( Start_Palette ) to 255 do
          If Adjust_Color( Current[ Indexer ], Target[ Indexer ] )
            then
              Adjust_Palette_Restore := True;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Quicker}

(***********************************************************

  Function:  Palette screen type - Fade screen to color.

    This function takes a given color and attempts to fade
    the entire palette to that given color.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function Palette_Screen_Type.Fade_Screen_To_Color( Time, Color: LongInt ): Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Fade_Screen_To_Color';
      Var
        My_Time: LongInt;
        Wait: Real_Type;
        My_Result: Integer_Type;
        Palette: Palette_Array_Type;
        Target_Color: Color_Info_Type;
        More: Boolean;
        Red,
        Blue,
        Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Time = 0
          then
            Begin
              My_Result := Seperate_Color( Color, Red, Blue, Green );
              If My_Result = 0
                then
                  Begin
                    Palette[ 0, 1 ] := byte( Red shr 2 );
                    Palette[ 0, 2 ] := byte( Green shr 2 );
                    Palette[ 0, 3 ] := byte( Blue shr 2 );
                    Faded := True;
                    Fast_Duplicate( Palette[ 0 ], Palette[ 1 ], SizeOf( Palette_Array_Type ) - SizeOf( Color_Info_Type ) );
                    My_Result := Set_Palette( Palette );
                  End;
            End
          else
            Begin
              My_Result := Seperate_Color( Color, Red, Blue, Green );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Seperate_Color error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Palette8.' + Title + ': Seperate_Color error', My_Result );
                   {$EndIf}
                    Fade_Screen_To_Color := My_Result;
                    Exit;
                  End;
              Target_Color[ 1 ] := byte( Red shr 2 );
              Target_Color[ 2 ] := byte( Green shr 2 );
              Target_Color[ 3 ] := byte( Blue shr 2 );
              Faded := True;
              Wait := Time / 255.0;
             { Lock the system }
              My_Result := Request_Mutex_Semaphore( Palette_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Palette8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                    Fade_Screen_To_Color := My_Result;
                    Exit;
                  End;
             { Set the palette }
              Palette := Internal_Palette;
             { Release the system }
              My_Result := Release_Mutex_Semaphore( Palette_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Palette8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                    Fade_Screen_To_Color := My_Result;
                    Exit;
                  End;
             { Loop for the fade }
              Repeat
                My_Time := Start_Timer;
                More := Adjust_Palette_Fade( Palette, Target_Color );
                My_Result := Set_Palette( Palette );
               {$IfNDef Linux}
                Wait_To( My_Time, Wait );
               {$EndIf}
              Until not More;
            End;
       { Set the return code }
        Fade_Screen_To_Color := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Palette screen type - Reverse screen fade.

    This function takes the screen palette and restores it
    to the original color palette.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Palette_Screen_Type.Reverse_Screen_Fade( Time: LongInt ): Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Reverse_Screen_Fade';
      Var
        My_Time: LongInt;
        Wait: Real_Type;
        My_Result: Integer_Type;
        Current_Color: Color_Info_Type;
        Target,
        Current: Palette_Array_Type;
        Count: Word_Type;
        Red,
        Blue,
        Green: Byte;
        More: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Wait := Time / 255.0;
        Faded := False;  { Don't remove }
        My_Result := Seperate_Color( 100, Red, Blue, Green );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Seperate_Color error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Seperate_Color error', My_Result );
             {$EndIf}
              Reverse_Screen_Fade := My_Result;
              Exit;
            End;
        Faded := True;   { Don't remove }
        Current_Color[ 1 ] := byte( Red shr 2 );
        Current_Color[ 2 ] := byte( Green shr 2 );
        Current_Color[ 3 ] := byte( Blue shr 2 );
        For Count := Succ( Start_Palette ) to 255 do
          Current[ Count ] := Current_Color;
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Reverse_Screen_Fade := My_Result;
              Exit;
            End;
       { Set the target }
        Target := Internal_Palette;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Reverse_Screen_Fade := My_Result;
              Exit;
            End;
       { Loop for the fade }
        Repeat
          My_Time := Start_Timer;
          More := Adjust_Palette_Restore( Current, Target );
          My_Result := Set_Palette( Current );
         {$IfNDef Linux}
          Wait_To( My_Time, Wait );
         {$EndIf}
        Until not More;
        Faded := False;
       { Set the return code }
        Reverse_Screen_Fade := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Palette screen type - Set the palette.

    This function sets up the screen palette to one of two
    possiblities.  Adaptive in which case the palette is
    able to match more the actual colors until it's extended
    (roughtly only 230 colors) or stepped base in which case
    approximate colors are used for a wider (but more
    limited) range of colors.  It returns zero if success-
    ful, otherwise an error code.

***********************************************************)

    Function Palette_Screen_Type.Set_The_Palette( Adaptive: Boolean ): Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Set_The_Palette';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_The_Palette := My_Result;
              Exit;
            End;
       { Default Clear }
        Internal_Palette[ 0, 1 ] := 0;
        Internal_Palette[ 0, 2 ] := 0;
        Internal_Palette[ 0, 3 ] := 0;
       { Default Blue }
        Internal_Palette[ 1, 1 ] := 0;
        Internal_Palette[ 1, 2 ] := 0;
        Internal_Palette[ 1, 3 ] := 42;
       { Default Green }
        Internal_Palette[ 2, 1 ] := 0;
        Internal_Palette[ 2, 2 ] := 42;
        Internal_Palette[ 2, 3 ] := 0;
       { Default Cyan }
        Internal_Palette[ 3, 1 ] := 0;
        Internal_Palette[ 3, 2 ] := 42;
        Internal_Palette[ 3, 3 ] := 42;
       { Default Red }
        Internal_Palette[ 4, 1 ] := 42;
        Internal_Palette[ 4, 2 ] := 0;
        Internal_Palette[ 4, 3 ] := 0;
       { Default Magenta }
        Internal_Palette[ 5, 1 ] := 42;
        Internal_Palette[ 5, 2 ] := 0;
        Internal_Palette[ 5, 3 ] := 42;
       { Default Brown }
        Internal_Palette[ 6, 1 ] := 42;
        Internal_Palette[ 6, 2 ] := 21;
        Internal_Palette[ 6, 3 ] := 0;
       { Default Light grey }
        Internal_Palette[ 7, 1 ] := 42;
        Internal_Palette[ 7, 2 ] := 42;
        Internal_Palette[ 7, 3 ] := 42;
       { Default Dark grey }
        Internal_Palette[ 8, 1 ] := 21;
        Internal_Palette[ 8, 2 ] := 21;
        Internal_Palette[ 8, 3 ] := 21;
       { Default Light blue }
        Internal_Palette[ 9, 1 ] := 21;
        Internal_Palette[ 9, 2 ] := 21;
        Internal_Palette[ 9, 3 ] := 63;
       { Default Light green }
        Internal_Palette[ 10, 1 ] := 21;
        Internal_Palette[ 10, 2 ] := 63;
        Internal_Palette[ 10, 3 ] := 21;
       { Default Light cyan }
        Internal_Palette[ 11, 1 ] := 21;
        Internal_Palette[ 11, 2 ] := 63;
        Internal_Palette[ 11, 3 ] := 63;
       { Default Light red }
        Internal_Palette[ 12, 1 ] := 63;
        Internal_Palette[ 12, 2 ] := 21;
        Internal_Palette[ 12, 3 ] := 21;
       { Default Light magenta }
        Internal_Palette[ 13, 1 ] := 63;
        Internal_Palette[ 13, 2 ] := 21;
        Internal_Palette[ 13, 3 ] := 63;
       { Default Yellow }
        Internal_Palette[ 14, 1 ] := 63;
        Internal_Palette[ 14, 2 ] := 63;
        Internal_Palette[ 14, 3 ] := 21;
       { Default White }
        Internal_Palette[ 15, 1 ] := 63;
        Internal_Palette[ 15, 2 ] := 63;
        Internal_Palette[ 15, 3 ] := 63;
       { Default Black }
        Internal_Palette[ 16, 1 ] := 0;
        Internal_Palette[ 16, 2 ] := 0;
        Internal_Palette[ 16, 3 ] := 0;
       { Define palatte handling }
        Adaptive_Palette := Adaptive;
        Palette_Free := Succ( Start_Palette );
        If not Adaptive
          then
            Generate_Palette( Internal_Palette, My_Palette );
       { Set the palette & Set return code }
        Set_The_Palette := Set_Palette( Internal_Palette );
        Faded := False;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_The_Palette := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Seperate color.

    This function takes a palette color and
    seperates it into is primary components.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Palette_Screen_Type.Seperate_Color( Color: LongInt; Var Red, Blue, Green: Byte ): Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Seperate_Color';
      Var
        My_Result: Integer_Type;
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting with', Color );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Seperate_Color := My_Result;
              Exit;
            End;
       { Get the color }
        If ( Color > Start_Palette ) and Faded
          then
            Begin
              Red := byte( Internal_Palette[ Color, 1 ] shl 2 );
              Green := byte( Internal_Palette[ Color, 2 ] shl 2 );
              Blue := byte( Internal_Palette[ Color, 3 ] shl 2 );
            End
          else
            Begin
             {$IfDef MSDOS}
              The_Registers.Ah := $10; { Service }
              The_Registers.Al := $15; { Subservice }
              The_Registers.Bx := Color;
              Intr( $10, The_Registers );
              Red := The_Registers.Dh shl 2;
              Green := The_Registers.Ch shl 2;
              Blue := The_Registers.Cl shl 2;
             {$Else}
              Get_Color_Register_Value( Color, Red, Blue, Green );
              Red := byte( Red shl 2 );
              Blue := byte( Blue shl 2 );
              Green := byte( Green shl 2 );
             {$EndIf}
            End;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Seperate_Color := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Palette screen type - Internal map color.

    This function takes the color's primary components and
    returns a palette entry that most closely matches the
    given colors.

***********************************************************)

    Function Palette_Screen_Type.Internal_Map_Color( Red, Blue, Green: Byte ): LongInt;
      Const
        Title = 'Palette_Screen_Type.Internal_Map_Color';
      Var
        My_Find_Color: LongInt;
        My_Result: Integer_Type;
        Count,
        My_Try: Word_Type;
        Red_Value,
        Blue_Value,
        Green_Value: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Adaptive_Palette
          then
            Begin
             { Shift the bits }
              Red := byte( Red shr 2 );
              Blue := byte( Blue shr 2 );
              Green := byte( Green shr 2 );
             { First look for the color in the system }
              My_Find_Color := 0;
             {$IfDef Quicker}
              Count := Search_Start;
              While ( Count < Pred( Palette_Free ) ) and ( My_Find_Color = 0 ) do
                Begin
                  If ( Abs( Internal_Palette[ Count, 1 ] - Red ) <= Tolerance ) and
                     ( Abs( Internal_Palette[ Count, 2 ] - Green ) <= Tolerance ) and
                     ( Abs( Internal_Palette[ Count, 3 ] - Blue ) <= Tolerance )
                    then
                      My_Find_Color := Count;
                  Inc( Count );
                End;
             {$Else}
              For Count := Search_Start to Pred( Palette_Free ) do
                If ( Abs( Internal_Palette[ Count, 1 ] - Red ) <= Tolerance ) and
                   ( Abs( Internal_Palette[ Count, 2 ] - Green ) <= Tolerance ) and
                   ( Abs( Internal_Palette[ Count, 3 ] - Blue ) <= Tolerance )
                  then
                    My_Find_Color := Count;
             {$EndIf}
             { If we found the matching color, we're done }
              If My_Find_Color = 0
                then
                  If Palette_Free < 256
                    then
                      Begin
                        My_Find_Color := Palette_Free;
                        Inc( Palette_Free );
                       { Create a new entry on the palette }
                        Internal_Palette[ My_Find_Color, 1 ] := Red;
                        Internal_Palette[ My_Find_Color, 2 ] := Green;
                        Internal_Palette[ My_Find_Color, 3 ] := Blue;
                        My_Result := Set_Palette( Internal_Palette );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Set_Palette error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'Palette8.' + Title + ': Set_Palette error', My_Result );
                             {$EndIf}
                              Internal_Map_Color := 0;
                              Exit;
                            End;
                      End
                    else
                      Begin
                       { Find closest match }
                        My_Try := Succ( Tolerance );
                        Repeat
                         {$IfDef Quicker}
                          Count := Search_Start;
                          While ( Count < 255 ) and ( My_Find_Color = 0 ) do
                            Begin
                              If ( Abs( Internal_Palette[ Count, 1 ] - Red ) <= My_Try ) and
                                 ( Abs( Internal_Palette[ Count, 2 ] - Green ) <= My_Try ) and
                                 ( Abs( Internal_Palette[ Count, 3 ] - Blue ) <= My_Try )
                                then
                                  My_Find_Color := Count;
                              Inc( Count );
                            End;
                         {$Else}
                          For Count := Search_Start to 255 do
                            If ( Abs( Internal_Palette[ Count, 1 ] - Red ) <= My_Try ) and
                               ( Abs( Internal_Palette[ Count, 2 ] - Green ) <= My_Try ) and
                               ( Abs( Internal_Palette[ Count, 3 ] - Blue ) <= My_Try )
                              then
                                My_Find_Color := Count;
                         {$EndIf}
                          Inc( My_Try );
                        Until ( My_Find_Color <> 0 ) or ( My_Try > 253 );
                      End;
            End
          else
            Begin
             {$IfNDef Optimize}
              Red_Value := Div_Array[ Red ];
              Blue_Value := Div_Array[ Blue ];
              Green_Value := Div_Array[ Green ];
             {$Else}
             {$IfDef AMD64}
              Asm
                Mov Bl, 43
               { Red_Value := Red div 43 }
                MovZX Ax, byte ptr Red
                Div Bl
                XOr Ah, Ah
                Mov Red_Value, Ax
               { Blue_Value := Blue div 43 }
                MovZX Ax, byte ptr Blue
                Div Bl
                XOr Ah, Ah
                Mov Blue_Value, Ax
               { Green_Value := Green div 43 }
                MovZX Ax, byte ptr Green
                Div Bl
                XOr Ah, Ah
                Mov Green_Value, Ax
              End [ 'RAx', 'RBx', 'RDx' ];
             {$Else}
             {$IfDef Intel32}
              Asm
                Push EAx
                Push EBx
                Push EDx
                Mov Bl, 43
               { Red_Value := Red div 43 }
                MovZX Ax, byte ptr Red
                Div Bl
                CBW
                Mov Red_Value, Ax
               { Blue_Value := Blue div 43 }
                MovZX Ax, byte ptr Blue
                Div Bl
                CBW
                Mov Blue_Value, Ax
               { Green_Value := Green div 43 }
                MovZX Ax, byte ptr Green
                Div Bl
                CBW
                Mov Green_Value, Ax
                Pop EDx
                Pop EBx
                Pop EAx
              End;
             {$Else}
             {$IfDef Arm64}
              Asm
                Mov W0, #43
               (* Red_Value := Div_Array[ Red ] *)
                LdRB W1, Red
               (* Blue_Value := Div_Array[ Blue ] *)
                LdRB W2, Blue
               (* Green_Value := Div_Array[ Green ] *)
                LdRB W3, Green
                UDiv W1, W1, W0
                UDiv W2, W2, W0
                UDiv W3, W3, W0
                StRH W1, Red_Value
                StRH W2, Blue_Value
                StRH W3, Green_Value
              End [ 'W0', 'W1', 'W2', 'W3' ];
             {$Else}
             {$IfDef Intel16}
              Asm
                XOr Ax, Ax
                Mov Bl, 43
               { Red_Value := Red div 43 }
                Mov Al, byte ptr Red
                Div Bl
                XOr Ah, Ah
                Mov Red_Value, Ax
               { Blue_Value := Blue div 43 }
                Mov Al, byte ptr Blue
                Div Bl
                XOr Ah, Ah
                Mov Blue_Value, Ax
               { Green_Value := Green div 43 }
                Mov Al, byte ptr Green
                Div Bl
                XOr Ah, Ah
                Mov Green_Value, Ax
              End;
             {$Else}
              Red_Value := Div_Array[ Red ];
              Blue_Value := Div_Array[ Blue ];
              Green_Value := Div_Array[ Green ];
             {$EndIf} {Intel16}
             {$EndIf} {Arm64}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$EndIf} {Optimize}
              My_Find_Color := My_Palette[ Red_Value, Blue_Value, Green_Value ];
            End;
       { Set the return code }
        Internal_Map_Color := byte( My_Find_Color );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, returning', My_Find_Color );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Map color.

    This function returns the palette entry that
    most closely matches the color primaries but
    locks the system as it does so to prevent
    color shifting.

*************************************************)

    Function Palette_Screen_Type.Map_Color( Red, Blue, Green: Byte ): LongInt;
      Const
        Title = 'Palette_Screen_Type.Map_Color';
      Var
        My_Color: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Map_Color := 0;
              Exit;
            End;
       { Get the color }
        My_Color := Internal_Map_Color( Red, Blue, Green );
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Map_Color := My_Color;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with', My_Color );
       {$EndIf}
      End;

(***********************************************************

  Function:  Palette screen type - Reserve palette.

    This function reserves the screen palette or locks it to
    speed up a series of color palette alternations.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Palette_Screen_Type.Reserve_Palette: Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Reserve_Palette';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Reserve_Palette := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Release palette.

    This function releases the screen palette
    after it was locked with Reserve_Palette.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Palette_Screen_Type.Release_Palette: Integer_Type;
      Const
        Title = 'Palette_Screen_Type.Release_Palette';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Palette_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Palette8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Release_Palette := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Find color.

    This function takes a color palette element
    and returns a new color palette element which
    matches itself, but is alterable with the
    fade routines.

*************************************************)

    Function Palette_Screen_Type.Find_Color( Color: LongInt ): LongInt;
      Const
        Title = 'Palette_Screen_Type.Find_Color';
      Var
        My_Result: Integer_Type;
        Red,
        Blue,
        Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Seperate elements of the color }
        My_Result := Seperate_Color( Color, Red, Blue, Green );
       { Set the return value }
        If My_Result = 0
          then
            Find_Color := Map_Color( Red, Blue, Green )
          else
            Find_Color := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Start the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'Palette8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Palette8 initialized' );
   {$EndIf}
  End.


