(*****************************************************************************

  EGA Low resolution 8
    Unit version 3.15

  This unit is designed to allow direct minupulation of regions of the
    graphic screen for use with Images, animation and such.

  How it works:
    This unit relies directly on Images as it's counterpart.
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired purpose.
    The screen is defined as Left side, X is 0; Right side, X is 319;
      Top, Y is 0; Bottom, Y is 199.

  Features:
    Screen images are always stored as arrays of bytes, one byte devoted to
      one pixel.  Although this takes up more space and decreases memory
      efficiency, the advantage is quicker data minipulation and extensive
      support for many different colors at the same time.
    Up to 255 colors are supported in the images, reserving one color,
      0, as the clear color.  (Clear doesn't show up on the screen like the
      other colors)
    Extensive use of assembly code for maximum speed.
    Works directly with graphic screen hardware for maximum speed.

  Limitations:
    As a great deal of this unit is written in assembly, normal pascal
      programming is very limited.

  Warning!
    Debugging and altering of this code should only be attempted by
      experienced assembler language programmers.

  Versions
    1.00 - Original unit.
    1.10 - Added additional code for bitmap checking.
    2.00 - Updated code
    2.10 - Eliminated initialization code.
    2.20 - Updated code to reduce memory errors.
    2.21 - Minor updates to improve code performance.
    2.30 - Updated code to support Free Pascal compiler.
    3.00 - Updated code to comply with other updates.
    3.10 - Updated code for Delphi.
    3.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    3.12 - Updated code for tracing.
    3.13 - Minor updates for consolidation.
    3.14 - Minor code changes for clarity.
    3.15 - Various updates.

  Authors:
    Paul Renaud - 2023, 2020-2021, 2015-2018, 2003, 2003, 2000, 1996.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    MS-DOS, MDOS, PC-DOS (ignored on all others)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit EGALow8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up for Overlays & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase;

    Const
     { These define the available colors to be used in the system. }
      EGA_Red = 18;
      EGA_Blue = 24;
      EGA_Cyan = 28;
      EGA_Grey = 17;
      EGA_Clear = 0;
      EGA_Black = 16;
      EGA_Green = 20;
      EGA_Brown = 22;
      EGA_White = 31;
      EGA_Yellow = 23;
      EGA_Orange = 22;
      EGA_Magenta = 26;
      EGA_Light_Red = 19;
      EGA_Dark_Grey = 17;
      EGA_Light_Cyan = 29;
      EGA_Light_Grey = 30;
      EGA_Light_Blue = 25;
      EGA_Light_Green = 21;
      EGA_Light_Magenta = 27;

     { These define the aspect ratio of the EGA low resolution screen. }
      EGA_Xasp = 8333;
      EGA_Yasp = 10000;

     { These define the limits of pixels in the EGA low resolution screen. }
      EGA_Max_Y = 199;
      EGA_Max_X = 319;

(***************************************

  Function:  EGA graphic mode.

    This function attemtps to change the
    graphic mode to the EGA low
    resolution screen.  The low
    resolution screen allows for sixteen
    colors on a grid of 0 to 199 by 0 to
    319 pixels.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function EGA_Graphic_Mode: Integer_Type;

(***************************************

  Function:  EGA restore mode.

    This function returns the screen
    mode to whichever one was being used
    before it was altered by
    EGA_Graphic_Mode.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function EGA_Restore_Mode: Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Quick allows generation of alternate assembler code for speed }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates alternate faster assembly code for increased speed }
    {$UnDef Faster}
    {$Define Faster}

   { Allows for generation of a trace file. }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgBase,
      ImgBase8,
      ImgCore8,
      ImgSprt8,
      MemLock,
      PPTCrt,
      ScrnBse8,
      ScrnHld8,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

    Const
     { Holds the lower limits of the screen }
      EGA_Min_Y = 0;
      EGA_Min_X = 0;

     { This defines the amount of bytes per line of graphic screen. }
      Line_Byte_Size = 40;

     { determines the location in memory of the beginning of the screen buffer. }
      Screen_Pointer = $A000;

     { These bit masks are necessary for placing the ends of the screen scroll. }
      Scroll_Mask1: Array[ 1 .. 8 ] of Byte = ( $0, $80, $C0, $E0, $F0, $F8, $FC, $FE );
      Scroll_Mask2: Array[ 1 .. 8 ] of Byte = ( $FF, $7F, $3F, $1F, $F, $7, $3, $1 );

     { These are used for map loops. }
      Start_Map = 0;
      End_Map = 3;

     { Used for mapping colors }
      Palette: Array[ 0 .. 2, 0 .. 2, 0 .. 2 ] of Byte = ( ( ( EGA_Black, EGA_Green, EGA_Light_Green ),
                                                             ( EGA_Blue, EGA_Grey, EGA_Light_Green ),
                                                             ( EGA_Light_Blue, EGA_Light_Blue, EGA_Cyan ) ),
                                                           ( ( EGA_Red, EGA_Brown, EGA_Grey ),
                                                             ( EGA_Magenta, EGA_Light_Grey, EGA_Grey ),
                                                             ( EGA_Light_Magenta, EGA_Grey, EGA_Light_Cyan ) ),
                                                           ( ( EGA_Light_Red, EGA_Orange, EGA_Yellow ),
                                                             ( EGA_Light_Magenta, EGA_Grey, EGA_Light_Grey ),
                                                             ( EGA_Light_Magenta, EGA_Light_Grey, EGA_White ) ) );

    Type
     { Defines the screen object type }
      EGA_Screen_Type = Object( Screen_Type )
                          Constructor Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
                         {$IfDef FreePascal}
                          Destructor Finish; virtual;
                         {$Else}
                          Destructor Finish( Var My_Result: Integer_Type ); virtual;
                         {$EndIf}
                          Function  Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type; virtual;
                          Procedure Internal_Fill_Image( Color: LongInt ); virtual;
                          Function  Internal_Map_Color( Red, Blue, Green: Byte ): LongInt; virtual;
                          Procedure Internal_Plot_Pixel( X, Y, Color: LongInt ); virtual;
                          Function  Seperate_Color( Color: LongInt; Var MRed, MBlue, MGreen: Byte ): Integer_Type; virtual;
                         Private
                          Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                             Var My_Data: Quick_Object ); virtual;
                          Procedure Internal_Fill_Horizontal_Line( Left, Top, Right: LongInt; Var Data ); virtual;
                          Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                          Function  Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type; virtual;
                          Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                          Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                        End;

      Line_Array = packed Array[ 0 .. 400 ] of Byte;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  EGA internal restore mode.

    This function restores the video
    mode internally for the system.

***************************************)

    Function EGA_Internal_Restore_Mode: Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'EGA_Internal_Restore_Mode';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Screen^.Finish;
        My_Result := Screen^.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Screen^.Finish( My_Result );
       {$EndIf}
        Memory_Lock;
        Dispose( Screen );
        Memory_Unlock;
        If My_Result = 0
          then
            Begin
             {$IfDef MSDOS}
              Asm
                XOr Ah, Ah
                Mov Al, Old_Screen.Last_Mode
                Int $10
              End;
             {$EndIf}
              Screen := Old_Screen.Hold;
              Old_Screen.Hold := Nil;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'EGALow8.' + Title + ': Screen.Finish error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        EGA_Internal_Restore_Mode := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  EGA graphic mode.

    As previously defined.

***************************************)

    Function EGA_Graphic_Mode: Integer_Type;
      Const
        Title = 'EGA_Graphic_Mode';
      Var
        My_Result: Integer_Type;
        EGA_Screen: ^EGA_Screen_Type absolute Screen;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Old_Screen.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'EGALow8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              EGA_Graphic_Mode := My_Result;
              Exit;
            End;
       { If the system is already in graphic mode then restore it to test mode }
        If Old_Screen.Hold <> Nil
          then
            Begin
              My_Result := EGA_Internal_Restore_Mode;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': EGA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'EGALow8.' + Title + ': EGA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                    EGA_Graphic_Mode := My_Result;
                    Exit;
                  End;
            End;
       { This code starts the DOS graphic system }
       {$IfDef MSDOS}
        Asm
          Mov My_Result, 1
         { Get the mode from the BIOS - Interrupt $10 }
          Mov Ah, $F
          Int $10
          Mov Old_Screen.Last_Mode, Al
         { Set the mode through the BIOS }
          XOr Ah, Ah
          Mov Al, 13
          Int $10
         { Test the mode once again }
          Mov Ah, $F
          Int $10
         { Check and see if it's correct }
          Cmp Al, 13
          JNE @Exit
          Mov My_Result, 0
          @Exit:
        End;
        Old_Screen.Hold := Screen;
        If SizeOf( EGA_Screen_Type ) <= PPT_MaxAvail
          then
            Begin
              EGA_Screen := Nil;
              Memory_Lock;
              New( EGA_Screen );
              Memory_Unlock;
              If EGA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                    EGA_Screen^.Start( Succ( EGA_Max_X ), Succ( EGA_Max_Y ), Ptr( $A000,0000 ), My_Result );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': EGA_Screen.Start error', My_Result );
                         {$EndIf}
                        End;
                  End;
            End
          else
            My_Result := Out_Of_Memory;
        If My_Result = 0
          then
            EGA_Screen^.Background_Color := EGA_Black;
       {$Else}
        My_Result := 1000;
       {$EndIf} {MSDOS}
       { Set the return code }
        EGA_Graphic_Mode := My_Result;
       { Release the structure }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'EGALow8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              EGA_Graphic_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  EGA restore mode.

    As previously defined.

***************************************)

    Function EGA_Restore_Mode: Integer_Type;
      Const
        Title = 'EGA_Restore_Mode';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Old_Screen.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'EGALow8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              EGA_Restore_Mode := My_Result;
              Exit;
            End;
       { Restore the video mode }
        EGA_Restore_Mode := EGA_Internal_Restore_Mode;
       { Release the structure }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'EGALow8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              EGA_Restore_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize get.

    This procedure initializes the data
    structure into which the get command
    will read.

***************************************)

    Procedure Initialize_Get( Var Area: BImage_Type; X_Area, Amount: Integer );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Get starting' );
       {$EndIf}
        FillChar( Area[ 1 ], X_Area * Succ( Amount ), #1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Get finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get address.

    This function calculates the address
    of the byte in which the screen
    pixel defined by Row and Column are.

***************************************)

    Function Get_Address( Row, Column: Word ): Pointer;
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Ax, Row
        Mov Bx, Line_Byte_Size
        Mul Bx
        Add Ax, Column
        Dec Ax
        Mov Dx, Screen_Pointer
      End;
     {$Else}
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Address starting' );
       {$EndIf}
        Get_Address := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Address finished' );
       {$EndIf}
      End;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get next address.

    This procedure calculates the
    address of the pixel byte directly
    under the current address in Where,
    assuming Where does hold a pixel
    byte address.

***************************************)

    Procedure Get_Next_Address( Var Where: Pointer );
     {$IfDef MSDOS}
      Assembler;
      Asm
        LEs Di, Where
        Add word ptr [ Es:Di ], Line_Byte_Size
      End;
     {$Else}
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Next_Address starting' );
       {$EndIf}
        Where := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read map.

    This procedure sets the bit plane of
    the EGA system for reading bytes.

***************************************)

    Procedure ReadMap( MapCode: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ReadMap starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Port[ $3CE ] := 4;
        Port[ $3CF ] := MapCode;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ReadMap finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Dx, $3CE
        Mov Al, 4
        Out Dx, Al
        Mov DX, $3CF
        Mov Al, MapCode;
        Out Dx, Al
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ReadMap called' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map Mask.

    This procedure sets the bit plane of
    the EGA system for writing bytes.

***************************************)

    Procedure MapMask( Plane: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MapMask starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Port[ $3C4 ] := 2;
        Port[ $3C5 ] := Plane;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MapMask finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Dx, $3C4
        Mov Al, 2
        Out Dx, Al
        Mov DX, $3C5
        Mov Al, Plane;
        Out Dx, Al
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MapMask called' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Write Map.

    This procedure sets the EGA system
    for writing bytes to the correct
    plane.

***************************************)

    Procedure WriteMap( Plane: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'WriteMap starting' );
       {$EndIf}
        Case Plane of
          0:
            MapMask( 1 );
          1:
            MapMask( 2 );
          2:
            MapMask( 4 );
          3:
            MapMask( 8 );
          else
            MapMask( $F );
        End; {Case}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'WriteMap finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Calculate.

    This procedure takes a number
    representing the pixel location in
    the line and returns two numbers
    representing; Number2, the byte
    location and Number3, the bit
    location.

***************************************)

    Procedure Calculate( Number: Word; Var Number2, Number3: Byte );
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Ax, Number
        Mov Bl, 8
        Div Bl
        LEs Di, Number2
        Inc Al
        StoSB
        LEs Di, Number3
        Mov [ Es:Di ], Ah
      End;
     {$Else}
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate starting' );
       {$EndIf}
        Number2 := Succ( Number div 8 );
        Number3 := Number mod 8;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate finished' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Calculate 2.

    This proceudure takes in the numbers
    representing two pixel locations and
    returns four numbers representing;
    Num3, the byte location of pixel
    Num1, and Num5, the bit location of
    pixel Num1; Num4, the byte location
    of pixel Num2, and Num6, the bit
    location of pixel Num2.

***************************************)

    Procedure Calculate2( Num1, Num2: Word; Var Num3, Num4, Num5, Num6: Byte );
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Bl, 8
        Mov Ax, Num1
        Div Bl
        LEs Di, Num3
        Inc Al
        StoSB
        LEs Di, Num5
        Mov [ Es:Di ], Ah
        Mov Ax, Num2
        Div Bl
        LEs Di, Num4
        Inc Al
        StoSB
        LEs Di, Num6
        Mov [ Es:Di ], Ah
      End;
     {$Else}
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate2 starting' );
       {$EndIf}
        Num3 := Succ( Num1 div 8 );
        Num5 := Num1 mod 8;
        Num4 := Succ( Num2 div 8 );
        Num6 := Num2 mod 8;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate2 finished' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get line.

    This procedure gets the data from
    the screen location provided in
    Source and returns it in
    Destination.  Length is taken in
    bytes and represents the size of
    the source in bytes.  Destination
    must be larger than Source by a
    factor of the pixels per byte.
    Point represents the preliminary
    amount of points to skip initially
    and Point2 represents the amount of
    points to skip retroactivly.

***************************************)

    Procedure Get_Line( Var Source, Destination; Length: Word; Point, Point2: Byte );
     {$IfDef MSDOS}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        LEs Di, Source
        LDs Si, Destination
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bx, 1
        Je @Over
        Add Cl, 8
        Jmp @Repeat2
        @Over:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Es:Di ]
        RoL Ax, 1
        StoSB
        Loop @Repeat2
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNE @Repeat1
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Line called' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal get.

    This procedure reads in the entire
    region of the screen pixels into the
    data structure defined by Area.  The
    screen address is defined by Hold.
    Number defines the number of bytes
    per line.  Position defines the
    location of the holding byte of
    Area.  X_Area defines the amount of
    bytes per row line.  Amount holds
    the amount of rows, Point defines
    the initial pixel location in the
    pixel byte and Point2 defines the
    final pixel position in the last
    pixel byte per line.

***************************************)

    Procedure Internal_Get( Var Area: BImage_Type; Hold: Pointer; Number: Word;
                            Position, X_Area, Amount: Integer; Point, Point2: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Get starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Get_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Get finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Cmp Amount, 0
        JE @Exit
        ClD
        Push Ds
        Dec Position
       { Repeat }
        @Bigloop:
       { Get_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov Bx, Number
        LEs Di, Area
        Add Di, Position
        LDs Si, Hold
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bx, 1
        Je @Over
        Add Cl, 8
        Jmp @Repeat2
        @Over:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Es:Di ]
        RoL Ax, 1
        StoSB
        Loop @Repeat2
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Repeat1
       { Get_Next_Address( Hold ) }
        Add word ptr Hold, Line_Byte_Size
       { Position := Position + X_Area }
        Mov Ax, X_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Bigloop;
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Get starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Get_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Get finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put line.

    This procedure gets the data from
    Source and puts it in the screen
    area defined by Destination.  Length
    is taken in bytes and represents the
    size of the source in bytes.  Source
    must be larger than Destination by a
    factor of the pixels per byte.
    Point represents the preliminary
    amount of points to skip initially
    and Point2 represents the amount of
    points to skip at the end.

***************************************)

    Procedure Put_Line( Var Source, Destination; Length: Word; Point, Point2: Byte; Last: Boolean );
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        Mov Dl, Last
        LDs Si, Source
        LEs Di, Destination
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bx, 1
        JE @Over2
        Add Cl, 8
        Jmp @Repeat2
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Ds:Si ]
        Test Al, Al
        JZ @Over
        RoR Al, 1
        Mov [ Ds:Si ], Al
        Cmp Dl, 0
        JE @OverAgain
        Push Cx
        Mov Cx, 4
        RoR byte ptr [ Ds:Si ], Cl
        Pop Cx
        @OverAgain:
        Inc Si
        RoL Ax, 1
        Loop @Repeat2
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Repeat1
        Jmp @Done
        @Over:
        Inc Si
        RoL Ah, 1
        Loop @Repeat2
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Repeat1
        @Done:
        Mov Cl, 8
        Sub Cl, Point2
        JCxZ @Split
        Dec Cl
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Split:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line called' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal put.

    This procedure writes out the entire
    region of the screen pixels from the
    data structure defined by Area.  The
    screen address is defined by Hold.
    Number defines the number of bytes
    per line.  Position defines the
    location of the holding byte of
    Area.  X_Area defines the amount of
    bytes per row line.  Amount holds
    the amount of rows, Point defines
    the initial pixel location in the
    pixel byte and Point2 defines the
    final pixel position in the last
    pixel byte per line.

***************************************)

    Procedure Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word;
                            X_Area, Amount: Integer; Point, Point2: Byte; Last: Boolean );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Put starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number, Point, Point2, Last );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Put finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Cmp Amount, 0
        JE @Exit
        ClD
        Push Ds
        Dec Position
       { Repeat }
        @Bigloop:
       { Put_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov Bx, Number
        Mov Dl, Last
        LDs Si, Area
        Add Si, Position
        LEs Di, Hold
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bl, 1
        JE @Over2
        Add Cl, 8
        Jmp @Repeat2
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Ds:Si ]
        Test Al, Al
        JZ @Over
        RoR Al, 1
        Mov [ Ds:Si ], Al
        Cmp Dl, 0
        JE @OverAgain
        Push CX
        Mov Cx, 4
        RoR byte ptr [ Ds:Si ], Cl
        Pop Cx
        @OverAgain:
        Inc Si
        RoL Ax, 1
        Loop @Repeat2
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Repeat1
        Jmp @Done
        @Over:
        Inc Si
        RoL Ah, 1
        Loop @Repeat2
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Repeat1
        @Done:
        Mov Cl, 8
        Sub Cl, Point2
        JCxZ @Split
        Dec Cl
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Split:
       { Get_Next_Address( Hold ) }
        Add word ptr Hold, Line_Byte_Size
       { Position := Position + X_Area }
        Mov Ax, X_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Bigloop;
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Put starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number, Point, Point2, Last );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exchange line.

    This procedure gets the data from
    the screen location provided in
    Source and exchanges it with the
    data in Destination.  Length is the
    size of the source in bytes.
    Source must be larger than
    Destination by a factor of the
    pixels per byte.  Point represents
    the preliminary amount of points to
    skip initially and Point2 represents
    the amount of points to skip at the
    end.

***************************************)

    Procedure Exchange_Line( Var Source, Destination; Length: Word; Point, Point2: Byte; Last: Boolean );
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        Mov Dl, 4
        LEs Di, Source
        LDs Si, Destination
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bx, 1
        JE @Over2
        Add Cl, 8
        Jmp @Repeat2
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Es:Di ]
        Test Al, Al
        JZ @Over
        RoR Al, 1
        RoL Ax, 1
        RoR Al, 1
        Cmp Last, 0
        JE @OverAgain
        XChg Cl, Dl
        RoL Al, Cl
        XChg Cl, Dl
        Or Al, $10
        @OverAgain:
        StoSB
        Loop @Repeat2
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Repeat1
        Jmp @Done
        @Over:
        RoL Ah, 1
        Inc Di
        Loop @Repeat2
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Repeat1
        @Done:
        Mov Cl, 8
        Sub Cl, Point2
        JCxZ @Split
        Dec Cl
        RoL byte ptr [ Ds:Si - 1 ], Cl
        @Split:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line called' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal exchange.

    This procedure exchanges the entire
    region of the screen pixels from the
    data structure defined by Area.  The
    screen address is defined by Hold.
    Number defines the number of bytes
    per line.  Position defines the
    location of the holding byte of
    Area.  X_Area defines the amount of
    bytes per row line.  Amount holds
    the amount of rows, Point defines
    the initial pixel location in the
    pixel byte and Point2 defines the
    final pixel position in the last
    pixel byte per line.

***************************************)

    Procedure Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word;
                                 X_Area, Amount: Integer; Point, Point2: Byte; Last: Boolean );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Exchange starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2, Last );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Exchange finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Cmp Amount, 0
        JE @Exit
        ClD
        Push Ds
        Dec Position
       { Repeat }
        @Bigloop:
       { Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2, Last ) }
        Mov Bx, Number
        Mov Dl, 4
        LEs Di, Area
        Add Di, Position
        LDs Si, Hold
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bx, 1
        JE @Over2
        Add Cl, 8
        Jmp @Repeat2
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Es:Di ]
        Test Al, Al
        JZ @Over
        RoR Al, 1
        RoL Ax, 1
        RoR Al, 1
        Cmp Last, 0
        JE @OverAgain
        XChg Cl, Dl
        RoL Al, Cl
        XChg Cl, Dl
        Or Al, $10
        @OverAgain:
        StoSB
        Loop @Repeat2
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Repeat1
        Jmp @Done
        @Over:
        RoL Ah, 1
        Inc Di
        Loop @Repeat2
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Repeat1
        @Done:
        Mov Cl, 8
        Sub Cl, Point2
        JCxZ @Split
        Dec Cl
        RoL byte ptr [ Ds:Si - 1 ], Cl
        @Split:
       { Get_Next_Address( Hold ) }
        Add word ptr Hold, Line_Byte_Size
       { Position := Position + X_Area }
        Mov Ax, X_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Bigloop;
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Exchange starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2, Last );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Move pixel.

    This procedure moves the string of
    bits from Source to Destination.
    The amount of bytes is determined by
    Length.  Start is a bitmap used to
    recover the beginning bits and
    Finish is a bitmap used to recover
    the trailing bits.

***************************************)

    Procedure Move_Pixel( Var Source, Destination; Length: Word; Start, Finish: Byte );
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Mov Cx, Length
        JCxZ @Exit
        LEs Di, Destination
        LDs Si, Source
        LodSB
        Mov Bl, Start
        And Al, Bl
        Not Bl
        And Bl, [ Es:Di ]
        Or Al, Bl
        StoSB
        Dec Cx
        Dec Cx
       {$IfNDef Faster}
        Rep
          MovSB
       {$Else}
        ShR Cx, 1
        JNC @Do_Words
        MovSB
        JCxZ @Done
        @Do_Words:
        Rep
          MovSW
        @Done:
       {$EndIf}
        LodSB
        Pop Ds
        Mov Bl, Finish
        And Al, Bl
        Not Bl
        And Bl, [ Es:Di ]
        Or Al, Bl
        StoSB
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Move_Pixel called' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set line.

    This procedure gets the data from
    Source and puts it in the screen
    area defined by Destination.  Length
    is taken in bytes and represents the
    size of the source in bytes.  Source
    must be larger than Destination by a
    factor of the pixels per byte.
    Point represents the preliminary
    amount of points to skip initially
    and Point2 represents the amount of
    points to skip at the end.

***************************************)

    Procedure Set_Line( Var Source, Destination; Length: Word; Point, Point2: Byte; Last: Boolean );
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        Mov Dl, Last
        LDs Si, Source
        LEs Di, Destination
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bx, 1
        JE @Over2
        Add Cl, 8
        Jmp @Repeat2
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Ds:Si ]
        RoR Al, 1
        Mov [ Ds:Si ], Al
        Cmp Dl, 0
        JE @OverAgain
        Push Cx
        Mov Cx, 4
        RoR byte ptr [ Ds:Si ], Cl
        Pop Cx
        @OverAgain:
        Inc Si
        RoL Ax, 1
        Loop @Repeat2
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Repeat1
        Mov Cl, 8
        Sub Cl, Point2
        JCxZ @Split
        Dec Cl
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Split:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Line called' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal Set.

    This procedure writes out the entire
    region of the screen pixels from the
    data structure defined by Area.  The
    screen address is defined by Hold.
    Number defines the number of bytes
    per line.  Position defines the
    location of the holding byte of
    Area.  X_Area defines the amount of
    bytes per row line.  Amount holds
    the amount of rows, Point defines
    the initial pixel location in the
    pixel byte and Point2 defines the
    final pixel position in the last
    pixel byte per line.

***************************************)

    Procedure Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word;
                            X_Area, Amount: Integer; Point, Point2: Byte; Last: Boolean );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Set starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number, Point, Point2, Last );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Set finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Cmp Amount, 0
        JE @Exit
        ClD
        Push Ds
        Dec Position
       { Repeat }
        @Bigloop:
       { Set_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov Bx, Number
        Mov Dl, Last
        LDs Si, Area
        Add Si, Position
        LEs Di, Hold
        XOr Ch, Ch
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        RoL Ah, Cl
        Neg Cl
        @Repeat1:
        Cmp Bl, 1
        JE @Over2
        Add Cl, 8
        Jmp @Repeat2
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Repeat2:
        Mov Al, [ Ds:Si ]
        RoR Al, 1
        Mov [ Ds:Si ], Al
        Cmp Dl, 0
        JE @OverAgain
        Push CX
        Mov Cx, 4
        RoR byte ptr [ Ds:Si ], Cl
        Pop Cx
        @OverAgain:
        Inc Si
        RoL Ax, 1
        Loop @Repeat2
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Repeat1
        Mov Cl, 8
        Sub Cl, Point2
        JCxZ @Split
        Dec Cl
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Split:
       { Get_Next_Address( Hold ) }
        Add word ptr Hold, Line_Byte_Size
       { Position := Position + X_Area }
        Mov Ax, X_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Bigloop;
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Set starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number, Point, Point2, Last );
            Get_Next_Address( Hold );
            Position := Position + X_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Set finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  EGA screen type - Start.

    This method sets up the EGA screen
    and initializes the internal
    structure.

***************************************)

    Constructor EGA_Screen_Type.Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'EGA_Screen_Type.Start starting' );
       {$EndIf}
        Screen_Type.Start( Width, Height, Data, My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'EGA_Screen_Type.Start finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  EGA screen type - Finish.

    This method disposes of the internal
    structure

***************************************)

    Destructor EGA_Screen_Type.Finish;
      Const
        Title = 'EGA_Screen_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the base object }
       {$IfDef FreePascal}
        Screen_Type.Finish;
        My_Result := Screen_Type.Get_Error_Code;
       {$Else}
        Screen_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'EGALow8.' + Title + ': Screen_Type.Finish error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  EGA screen type - Internal plot pixel.

    This procedure attempts to put the given color
    pixel on the screen at the specified
    coordinate.

*************************************************)

    Procedure EGA_Screen_Type.Internal_Plot_Pixel( X, Y, Color: LongInt );
      Const
        Title = 'EGA_Screen_Type.Internal_Plot_Pixel';
      Var
        Where: Pointer;
        Data: Line_Array;
        Map,
        First,
        Point: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Y > EGA_Max_Y ) or ( X > EGA_Max_X ) or ( Y < EGA_Min_Y ) or ( X < EGA_Min_X )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        FillChar( Data, SizeOf( Data ), Color );
        Calculate( X, First, Point );
        Where := Get_Address( Y, First );
        For Map := End_Map downto Start_Map do
          Begin
            ReadMap( Map );
            WriteMap( Map );
            Put_Line( Data, Where^, 1, Point, Point, ( Map = Start_Map ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  EGA screen type - Internal fill image.

    This procedure fills the entire screen with
    the specified color.

*************************************************)

    Procedure EGA_Screen_Type.Internal_Fill_Image( Color: LongInt );
      Const
        Title = 'EGA_Screen_Type.Internal_Fill_Image';
      Var
        My_Result: Integer_Type;
        Counter: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Counter := 0 to 199 do
          My_Result := Draw_Horizontal_Line( 0, Counter, 319, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  EGA screen type - Draw horizontal line.

    This function draws a horizontal line of the
    specified color on the screen at the given
    coordinates.  It returns zero if successful.

*************************************************)

    Function EGA_Screen_Type.Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type;
      Const
        Title = 'EGA_Screen_Type.Draw_Horizontal_Line';
      Var
        Where: Pointer;
        Temporary: LongInt;
        My_Result: Integer_Type;
        Data: Line_Array;
        Map,
        First,
        Second,
        Point1,
        Point2: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust parameters }
        My_Result := 0;
        If Left > EGA_Max_X
          then
            Dec( Left );
        If Right > EGA_Max_X
          then
            Dec( Right );
        If Right = Left
          then
            Begin
             { Plot the pixel }
              My_Result := Plot_Pixel( Left, Top, Color );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'EGALow8.' + Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
             { Plot the line }
              If Right < Left
                then
                  Begin
                    Temporary := Left;
                    Left := Right;
                    Right := Temporary;
                  End;
              FillChar( Data, SizeOf( Data ), Color );
              Calculate( Left, First, Point1 );
              Calculate( Right, Second, Point2 );
              Where := Get_Address( Top, First );
              For Map := End_Map downto Start_Map do
                Begin
                  ReadMap( Map );
                  WriteMap( Map );
                  Put_Line( Data, Where^, Succ( Second - First ), Point1, Point2, ( Map = Start_Map ) );
                End;
            End;
       { Set the return code }
        Draw_Horizontal_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  EGA screen type - Internal quick replace image.

    This function does a quick exchange of the image with
    the screen using the calculated values that were done
    with the last exchange.

***********************************************************)

    Function EGA_Screen_Type.Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type;
      Const
        Title = 'EGA_Screen_Type.Internal_Quick_Replace_Image';
      Var
        Map: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Last_Data do
          For Map := End_Map downto Start_Map do
            Begin
              ReadMap( Map );
              WriteMap( Map );
              Internal_Exchange( BImage_Type( Area^ ), Hold, Length, Position, Last_Data.X_Area,
                                 Height, Point1, Point2, ( Map = Start_Map ) );
            End;
       { Set the return code }
        Internal_Quick_Replace_Image := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  EGA screen type - Internal fill horizontal line.

    This procedure puts a string of values on the screen in
    a horizontal line at the given coordinates.

***********************************************************)

    Procedure EGA_Screen_Type.Internal_Fill_Horizontal_Line( Left, Top, Right: LongInt; Var Data );
      Const
        Title = 'EGA_Screen_Type.Internal_Fill_Horizontal_Line';
      Var
        Where: Pointer;
        First,
        Second,
        Point1,
        Point2: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Calculate( Left, First, Point1 );
        Calculate( Right, Second, Point2 );
        Where := Get_Address( Top, First );
        Move_Pixel( Data, Where^, Succ( Second - First ), Scroll_Mask2[ Point1 ], Scroll_Mask1[ Point2 ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  EGA screen type - Internal get image.

    This method reads the image off of the
    screen and stores it in the given image
    location.

*************************************************)

    Procedure EGA_Screen_Type.Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'EGA_Screen_Type.Internal_Get_Image';
      Var
        Hold: Pointer;
        Right,
        Bottom,
        Temporary: LongInt;
        Map,
        Point,
        Point2,
        My_Start,
        My_Finish: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the parameters }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Left > Right
          then
            Begin
              Temporary := Left;
              Left := Right;
              Right := Temporary;
            End;
        If Top > Bottom
          then
            Begin
              Temporary := Top;
              Top := Bottom;
              Bottom := Temporary;
            End;
        Calculate2( Left, Right, My_Start, My_Finish, Point, Point2 );
        Initialize_Get( Image.Image_Area^, Image.X_Area, Bottom - Top );
        Hold := Get_Address( Top, My_Start );
       { Copy the image }
        For Map := Start_Map to End_Map do
          Begin
            ReadMap( Map );
            Internal_Get( Image.Image_Area^, Hold, Succ( My_Finish - My_Start ),
                          1, Image.X_Area, Bottom - Top, Point, Point2 );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  EGA screen type - Internal put image.

    This procedure writes the given image onto the
    screen at the given coordinates taking
    transparency into account.

*************************************************)

    Procedure EGA_Screen_Type.Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'EGA_Screen_Type.Internal_Put_Image';
      Var
        Hold: Pointer;
        Right,
        Width,
        Length,
        Bottom,
        Height: LongInt;
        First: Word;
        Map,
        Point,
        Point2,
        My_Start,
        My_Finish: Byte;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the parameters }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > EGA_Max_X
          then
            Right := EGA_Max_X;
        Adjustment := Left < EGA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := EGA_Min_X;
            End
          else
            First := 1;
        If Bottom > EGA_Max_Y
          then
            Bottom := EGA_Max_Y;
        If Top < EGA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              Width := Image.X_Area;
              Dec( First, ( Width * Pred( Top ) ) );
              Top := EGA_Min_Y;
            End
          else
            Height := Bottom - Top;
        Calculate2( Left, Right, My_Start, My_Finish, Point, Point2 );
        Length := Succ( My_Finish - My_Start );
        If Adjustment
          then
            Dec( Length );
        If ( Height > 0 ) and ( Length > 0 )
          then
            Begin
              Hold := Get_Address( Top, My_Start );
              For Map := End_Map downto Start_Map do
                Begin
                  ReadMap( Map );
                  WriteMap( Map );
                  Internal_Put( Image.Image_Area^, Hold, Length, First, Image.X_Area,
                                Height, Point, Point2, ( Map = Start_Map ) );
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

   Procedure:  EGA screen type - Internal exchange image.

     This method exchanges the image with the screen at the
     given coordinates taking transparency into account.

***********************************************************)

    Procedure EGA_Screen_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type; Var My_Data: Quick_Object );
      Const
        Title = 'EGA_Screen_Type.Internal_Exchange_Image';
      Var
        Right,
        Bottom: LongInt;
        Map,
        My_Start,
        My_Finish: Byte;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        My_Data.Area := Image.Image_Area;
        My_Data.X_Area := Image.X_Area;
        If Right > EGA_Max_X
          then
            Right := EGA_Max_X;
        Adjustment := Left < EGA_Min_X;
        If Adjustment
          then
            Begin
              My_Data.Position := 1 - Pred( Left );
              Left := EGA_Min_X;
            End
          else
            My_Data.Position := 1;
        If Bottom > EGA_Max_Y
          then
            Bottom := EGA_Max_Y;
        If Top < EGA_Min_Y
          then
            Begin
              My_Data.Height := Pred( Bottom );
              Dec( My_Data.Position, ( My_Data.X_Area * Pred( Top ) ) );
              Top := EGA_Min_Y;
            End
          else
            My_Data.Height := Bottom - Top;
        With My_Data do
          Calculate2( Left, Right, My_Start, My_Finish, Point1, Point2 );
        My_Data.Hold := Get_Address( Top, My_Start );
        My_Data.Length := Succ( My_Finish - My_Start );
{       If Adjustment
          then
            Dec( My_Data.Length );} {Possible EGA only bug}
        My_Data.Visible := True;
        With My_Data do
          If ( Height > 0 ) and ( Length > 0 )
            then
              For Map := End_Map downto Start_Map do
                Begin
                  ReadMap( Map );
                  WriteMap( Map );
                  Internal_Exchange( Image.Image_Area^, Hold, Length, Position, My_Data.X_Area,
                                     Height, Point1, Point2, ( Map = Start_Map ) );
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  EGA screen type - Internal set image.

    This procedure puts the given image onto the
    screen at the given coordinates.

*************************************************)

    Procedure EGA_Screen_Type.Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'EGA_Screen_Type.Internal_Set_Image';
      Var
        Hold: Pointer;
        Width,
        Right,
        Length,
        Bottom,
        Height: LongInt;
        First: Word;
        Map,
        Point,
        Point2,
        My_Start,
        My_Finish: Byte;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > EGA_Max_X
          then
            Right := EGA_Max_X;
        Adjustment := Left < EGA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := EGA_Min_X;
            End
          else
            First := 1;
        If Bottom > EGA_Max_Y
          then
            Bottom := EGA_Max_Y;
        If Top < EGA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              Width := Image.X_Area;
              Dec( First, ( Width * Pred( Top ) ) );
              Top := EGA_Min_Y;
            End
          else
            Height := Bottom - Top;
        Calculate2( Left, Right, My_Start, My_Finish, Point, Point2 );
        Length := Succ( My_Finish - My_Start );
        If Adjustment
          then
            Dec( Length );
        If ( Height > 0 ) and ( Length > 0 )
          then
            Begin
              Hold := Get_Address( Top, My_Start );
              For Map := End_Map downto Start_Map do
                Begin
                  ReadMap( Map );
                  WriteMap( Map );
                  Internal_Set( Image.Image_Area^, Hold, Length, First, Image.X_Area,
                                Height, Point, Point2, ( Map = Start_Map ) );
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  EGA screen type - Seperate color.

    This function seperates the given color into
    its basic component values.

*************************************************)

    Function EGA_Screen_Type.Seperate_Color( Color: LongInt; Var MRed, MBlue, MGreen: Byte ): Integer_Type;
      Const
        Title = 'EGA_Screen_Type.Seperate_Color';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Color := ( Color and $0F ) or $10;
        Case Color of
          EGA_White,
          EGA_Yellow,
          EGA_Light_Red,
          EGA_Light_Magenta:
            MRed := 255;
          EGA_Red,
          EGA_Brown,
          EGA_Magenta,
          EGA_Light_Grey:
            MRed := 170;
          EGA_Grey,
          EGA_Light_Blue,
          EGA_Light_Cyan,
          EGA_Light_Green:
            MRed := 85;
          else
            MRed := 0;
        End; {Case}
        Case Color of
          EGA_White,
          EGA_Light_Cyan,
          EGA_Light_Blue,
          EGA_Light_Magenta:
            MBlue := 255;
          EGA_Blue,
          EGA_Cyan,
          EGA_Magenta,
          EGA_Light_Grey:
            MBlue := 170;
          EGA_Grey,
          EGA_Yellow,
          EGA_Light_Red,
          EGA_Light_Green:
            MBlue := 85;
          else
            MBlue := 0;
        End; {Case}
        Case Color of
          EGA_White,
          EGA_Yellow,
          EGA_Light_Cyan,
          EGA_Light_Green:
            MGreen := 255;
          EGA_Cyan,
          EGA_Green,
          EGA_Light_Grey:
            MGreen := 170;
          EGA_Grey,
          EGA_Brown,
          EGA_Light_Red,
          EGA_Light_Blue,
          EGA_Light_Magenta:
            MGreen := 85;
          else
            MGreen := 0;
        End; {Case}
       { Set the return code }
        Seperate_Color := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  EGA screen type - Internal map color.

    This function returns a color that most
    closely maps to the given component values.

*************************************************)

    Function EGA_Screen_Type.Internal_Map_Color( Red, Blue, Green: Byte ): LongInt;
      Const
        Title = 'EGA_Screen_Type.Internal_Map_Color';
      Var
        Red_Value,
        Blue_Value,
        Green_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Red_Value := Red div 86;
        Blue_Value := Blue div 86;
        Green_Value := Green div 86;
        Internal_Map_Color := Palette[ Red_Value, Blue_Value, Green_Value ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Main initialization section.

    Start trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'EGALow8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'EGALow8 initialized' );
   {$EndIf}
  End.


