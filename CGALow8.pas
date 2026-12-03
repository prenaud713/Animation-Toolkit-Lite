(*****************************************************************************

  CGA Low resolution 8
    Unit version 3.27

  This unit is designed to allow direct minupulation of regions of the
    graphic screen for use with images, animation and such.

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
      efficiency, the advantage is faster data minipulation and extensive
      support for many different colors at the same time.
    Up to 255 colors are supported in the images, reserving one color,
      0, as the clear color.  (Clear doesn't show up on the screen like the
      other colors)
    Extensive use of assembler code for maximum speed.
    Works directly with graphic screen hardware for maximum speed.

  Limitations:
    As a great deal of this unit is written in assembler, normal pascal
      programming is very limited.
    Unnecessary for Windows operating system.
    Unnecessary for Linux operating system.

  Warning!
    Debugging and altering of this code should only be attempted by
      experienced assembler programmers.

  Versions
    1.0  - Original unit.
    1.1  - Added OS/2 support code.
    1.2  - Added additional code for multitasking.
    1.3  - Updated code for better debugging.
    1.4  - Added support for VirtualPascal
    2.0  - Updated code to work with new image unit.
    2.1  - Fixed initialization code to provide cleaner entry.
    2.2  - Updated code for better intergration.
    2.3  - Altered code to eliminate memory errors.
    2.31 - Minor updates to improve code performance.
    2.4  - Updated code to support Free Pascal compiler.
    3.0  - Updated unit to use new Trace unit and other enhancements
    3.1  - Updated code to support Delphi.
    3.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    3.2  - Updated code for Linux.
    3.21 - Performed Minor improvements.
    3.22 - Updated code for tracing.
    3.23 - Minor updates for Windows64.
    3.24 - Updated code for consolidation.
    3.25 - Minor updates.
    3.26 - Minor alterations for improved performance.
    3.27 - Tweaks for faster performance.

  Authors:
    Paul Renaud - 2025, 2023, 2020-2021, 2015-2018, 2003, 2002,
                  1999, 1997, 1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux ??
    MDOS, MS-DOS, PC-DOS,
    Windows (32/64)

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

Unit CGALow8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   { Set up for Overlays & Numeric coprocessor in Turbo Pascal }
    {$IfDef MSDOS}
     {$O+,F+,N+,E+}
    {$EndIf}

    Uses
      MiscBase,
      ImgSprt8;

    Const
     { These define the available colors or
       combinations to be used in the system. }
      CGA_Red = 11;
      CGA_Blue = 13;
      CGA_Cyan = 2;
      CGA_Grey = 5;
      CGA_Clear = 0;
      CGA_Black = 1;
      CGA_Green = 14;
      CGA_Brown = 16;
      CGA_White = 4;
      CGA_Yellow = 8;
      CGA_Orange = 16;
      CGA_Magenta = 3;
      CGA_Light_Red = 15;
      CGA_Dark_Grey = 5;
      CGA_Light_Cyan = 6;
      CGA_Light_Grey = 12;
      CGA_Light_Blue = 9;
      CGA_Light_Green = 10;
      CGA_Light_Magenta = 7;

     { These define the arrays for dithering purposes. }
      CGA_Dither_Clear: Dither_Type = ( ( CGA_Clear, CGA_Clear, CGA_Clear, CGA_Clear ),
                                        ( CGA_Clear, CGA_Clear, CGA_Clear, CGA_Clear ),
                                        ( CGA_Clear, CGA_Clear, CGA_Clear, CGA_Clear ),
                                        ( CGA_Clear, CGA_Clear, CGA_Clear, CGA_Clear ) );
      CGA_Dither_White: Dither_Type = ( ( CGA_White, CGA_White, CGA_White, CGA_White ),
                                        ( CGA_White, CGA_White, CGA_White, CGA_White ),
                                        ( CGA_White, CGA_White, CGA_White, CGA_White ),
                                        ( CGA_White, CGA_White, CGA_White, CGA_White ) );
      CGA_Dither_Cyan: Dither_Type = ( ( CGA_Cyan, CGA_Cyan, CGA_Cyan, CGA_Cyan ),
                                       ( CGA_Cyan, CGA_Cyan, CGA_Cyan, CGA_Cyan ),
                                       ( CGA_Cyan, CGA_Cyan, CGA_Cyan, CGA_Cyan ),
                                       ( CGA_Cyan, CGA_Cyan, CGA_Cyan, CGA_Cyan ) );
      CGA_Dither_Black: Dither_Type = ( ( CGA_Black, CGA_Black, CGA_Black, CGA_Black ),
                                        ( CGA_Black, CGA_Black, CGA_Black, CGA_Black ),
                                        ( CGA_Black, CGA_Black, CGA_Black, CGA_Black ),
                                        ( CGA_Black, CGA_Black, CGA_Black, CGA_Black ) );
      CGA_Dither_Magenta: Dither_Type = ( ( CGA_Magenta, CGA_Magenta, CGA_Magenta, CGA_Magenta ),
                                          ( CGA_Magenta, CGA_Magenta, CGA_Magenta, CGA_Magenta ),
                                          ( CGA_Magenta, CGA_Magenta, CGA_Magenta, CGA_Magenta ),
                                          ( CGA_Magenta, CGA_Magenta, CGA_Magenta, CGA_Magenta ) );
      CGA_Dither_Light_Cyan: Dither_Type = ( ( CGA_Cyan, CGA_White, CGA_Cyan, CGA_White ),
                                             ( CGA_White, CGA_Cyan, CGA_White, CGA_Cyan ),
                                             ( CGA_Cyan, CGA_White, CGA_Cyan, CGA_White ),
                                             ( CGA_White, CGA_Cyan, CGA_White, CGA_Cyan ) );
      CGA_Dither_Light_Grey: Dither_Type = ( ( CGA_Black, CGA_White, CGA_Black, CGA_White ),
                                             ( CGA_White, CGA_Black, CGA_White, CGA_Black ),
                                             ( CGA_Black, CGA_White, CGA_Black, CGA_White ),
                                             ( CGA_White, CGA_Black, CGA_White, CGA_Black ) );
      CGA_Dither_Grey: Dither_Type = ( ( CGA_White, CGA_Black, CGA_White, CGA_Black ),
                                       ( CGA_Black, CGA_White, CGA_Black, CGA_White ),
                                       ( CGA_White, CGA_Black, CGA_White, CGA_Black ),
                                       ( CGA_Black, CGA_White, CGA_Black, CGA_White ) );
      CGA_Dither_Light_Magenta: Dither_Type = ( ( CGA_Magenta, CGA_White, CGA_Magenta, CGA_White ),
                                                ( CGA_White, CGA_Magenta, CGA_White, CGA_Magenta ),
                                                ( CGA_Magenta, CGA_White, CGA_Magenta, CGA_White ),
                                                ( CGA_White, CGA_Magenta, CGA_White, CGA_Magenta ) );
      CGA_Dither_Light_Red: Dither_Type = ( ( CGA_Magenta, CGA_Cyan, CGA_Magenta, CGA_Cyan ),
                                            ( CGA_Cyan, CGA_Magenta, CGA_Cyan, CGA_Magenta ),
                                            ( CGA_Magenta, CGA_Cyan, CGA_Magenta, CGA_Cyan ),
                                            ( CGA_Cyan, CGA_Magenta, CGA_Cyan, CGA_Magenta ) );
      CGA_Dither_Red: Dither_Type = ( ( CGA_Magenta, CGA_Black, CGA_Magenta, CGA_Black ),
                                      ( CGA_Black, CGA_Magenta, CGA_Black, CGA_Magenta ),
                                      ( CGA_Magenta, CGA_Black, CGA_Magenta, CGA_Black ),
                                      ( CGA_Black, CGA_Magenta, CGA_Black, CGA_Magenta ) );
      CGA_Dither_Blue: Dither_Type = ( ( CGA_Cyan, CGA_Black, CGA_Cyan, CGA_Black ),
                                       ( CGA_Black, CGA_Cyan, CGA_Black, CGA_Cyan ),
                                       ( CGA_Cyan, CGA_Black, CGA_Cyan, CGA_Black ),
                                       ( CGA_Black, CGA_Cyan, CGA_Black, CGA_Cyan ) );
      CGA_Dither_Brown: Dither_Type = ( ( CGA_Magenta, CGA_Black, CGA_Magenta, CGA_Black ),
                                        ( CGA_Black, CGA_Black, CGA_Black, CGA_Black ),
                                        ( CGA_Magenta, CGA_Black, CGA_Magenta, CGA_Black ),
                                        ( CGA_Black, CGA_Black, CGA_Black, CGA_Black ) );

     { These define the aspect ratio of the CGA low resolution screen. }
      CGA_XAsp = 8333;
      CGA_YAsp = 10000;

     { These define the limits of pixels in the CGA low resolution screen. }
      CGA_Max_Y = 199;
      CGA_Max_X = 319;

(***************************************

  Function:  CGA graphic mode.

    This function attempts to change the
    graphic mode to the CGA low
    resolution screen.  The low
    resolution screen allows four screen
    colors on a grid of 0 to 199 by 0 to
    319 pixels.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function CGA_Graphic_Mode: Integer_Type;

(***************************************

  Function:  CGA restore mode.

    This function returns the screen
    mode to which-ever one was being
    used before it was altered by
    Graphic_Mode.  It returns zero if
    successful, otherwise an error code.

***************************************)

   Function CGA_Restore_Mode: Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates even faster code in assembly when defined. }
    {$UnDef Optimize}
    {$Define Optimize}

   { This switch generates additional code for debugging purposes. }
    {$UnDef Trace }
    {$Define noTrace}

   { This switch generates additional code for debugging }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef OS2}
      OS2Supp,
     {$EndIf}
     {$IfNDef MSDOS}
      ScrnBufC,
      ScrnBuf8,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ImgBase,
      ImgBase8,
      ImgCore8,
      MemLock,
      ScrnBse8,
      ScrnHld8,
      Semaphor;

   { This switch bypasses unsupported assembler code in SpeedPascal/2}
   {$IfDef SpeedPascal}
    {$Define StupidCompiler}
   {$Else}
    {$UnDef StupidCompiler}
   {$EndIf}

    Const
     { Current internal definitions }
      CGA_Min_X = 0;
      CGA_Min_Y = 0;

     { This bit mask is necessary for getting a single byte from the data. }
      Get_Mask: Array[ 1 .. 4 ] of Byte = ( $C0, $30, $0C, $03 );

     { These bit masks are necessary for placing the ends of the screen scroll. }
      Scroll_Mask1: Array[ 1 .. 4 ] of Byte = ( $0, $C0, $F0, $FC );
      Scroll_Mask2: Array[ 1 .. 4 ] of Byte = ( $FF, $3F, $0F, $03 );

     { Used for mapping colors }
      Palette: Array[ 0 .. 2, 0 .. 2, 0 .. 2 ] of Byte = ( ( ( CGA_Black, CGA_Green, CGA_Light_Green ),
                                                             ( CGA_Blue, CGA_Grey, CGA_Light_Green ),
                                                             ( CGA_Light_Blue, CGA_Light_Blue, CGA_Cyan ) ),
                                                           ( ( CGA_Red, CGA_Brown, CGA_Grey ),
                                                             ( CGA_Magenta, CGA_Light_Grey, CGA_Grey ),
                                                             ( CGA_Light_Magenta, CGA_Grey, CGA_Light_Cyan ) ),
                                                           ( ( CGA_Light_Red, CGA_Orange, CGA_Yellow ),
                                                             ( CGA_Light_Magenta, CGA_Grey, CGA_Light_Grey ),
                                                             ( CGA_Light_Magenta, CGA_Light_Grey, CGA_White ) ) );

     { These define error codes }
      Other_Error = 1000;

    Type
     { Defines a short byte array - DO NOT CHANGE! }
      Array_Type = packed Array[ 1 .. 80 ] of Byte;
      Data_Type = ^Array_Type;

     { Defines the CGA screen type }
      CGA_Screen_Type = Object( Screen_Type )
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
                          Extra_Data: Data_Type;
                         {$IfDef OS2}
                          Interlace_Pointer: LongWord;
                         {$EndIf} {OS2}
                         {$IfDef WindowsAll}
                         {$IfDef SpeedPascal}
                          Interlace_Pointer: LongWord;
                         {$Else}
                          Interlace_Pointer: LongInt;
                         {$EndIf} {SP}
                         {$EndIf} {Win}
                         {$IfDef Linux}
                          Interlace_Pointer: LongInt;
                         {$EndIf} {Lnx}
                          Function  Get_Address( Row, Column: Word_Type ): Pointer;
                          Procedure Get_Next_Address( Var Where: Pointer );
                          Procedure Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                       NX_Area, Amount: Integer_Type; Point, Point2: Byte );
                          Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                             Var My_Data: Quick_Object ); virtual;
                          Procedure Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data ); virtual;
                          Procedure Internal_Get( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                  NX_Area, Amount: Integer_Type; Point, Point2: Byte );
                          Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                          Procedure Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                  NX_Area, Amount: Integer_Type; Point, Point2: Byte );
                          Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                          Function  Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type; virtual;
                          Procedure Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                  NX_Area, Amount: Integer_Type; Point, Point2: Byte );
                          Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                        End;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  CGA internal restore mode.

    This function restores the video
    mode internally for the system.

***************************************)

    Function CGA_Internal_Restore_Mode: Integer_Type;
      Const
        Title = 'CGA_Internal_Restore_Mode';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef FreePascal}
        Screen^.Finish( My_Result );
       {$Else}
        Screen^.Finish;
        My_Result := Screen^.Get_Error_Code;
       {$EndIf}
       { Dispose of the screen buffer }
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
             {$EndIf} {MSDOS}
             {$IfDef OS2}
              If not My_Video_Set_Mode( Old_Screen.Last_Mode )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': My_Video_Set_Mode( Last_Mode ) error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'CGALow8.' + Title + ': My_Video_Set_Mode( Last_Mode ) error', 1 );
                   {$EndIf}
                  End;
             {$EndIf} {OS/2}
              Screen := Old_Screen.Hold;
              Old_Screen.Hold := Nil;
             {$IfDef OS2}
              Drop_Screen_Buffer;
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'CGALow8.' + Title + ': Screen.Finish error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        CGA_Internal_Restore_Mode := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  CGA graphic mode.

    As previously defined.

***************************************)

    Function CGA_Graphic_Mode: Integer_Type;
      Const
        Title = 'CGA_Graphic_Mode';
      Var
        CGA_Screen: ^CGA_Screen_Type absolute Screen;
        My_Result: Integer_Type;
       {$IfDef OS2}
        Mode_Information: Video_Mode_Info_Type;
        Buffer_Information: Buffer_Information_Type;
       {$EndIf}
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
              Error_Dialog( 'CGALow8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              CGA_Graphic_Mode := My_Result;
              Exit;
            End;
       { If the system is already in graphic mode then restore it to text mode }
        If Old_Screen.Hold <> Nil
          then
            Begin
              My_Result := CGA_Internal_Restore_Mode;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': CGA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'CGALow8.' + Title + ': CGA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                    CGA_Graphic_Mode := My_Result;
                    Exit;
                  End;
            End;

       {$IfDef Linux}
        My_Result := 1;
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
       { This code starts the DOS graphic system }
        Asm
          Mov Ah, $F
          Int $10
          Mov Old_Screen.Last_Mode, Al
          Mov Ax, 4
          Int $10
          Mov Ah, $F
          Int $10
          Cmp Al, 4
          Mov word ptr My_Result, 1
          JNE @Exit
          Mov word ptr My_Result, 0
          @Exit:
        End;
        Old_Screen.Hold := Screen;
        If SizeOf( CGA_Screen_Type ) <= BlockAvail
          then
            Begin
             { Allocate the screen structure }
              CGA_Screen := Nil;
              Memory_Lock;
              New( CGA_Screen );
              Memory_Unlock;
              CGA_Screen^.Start( Succ( CGA_Max_X ), Succ( CGA_Max_Y ), Ptr( $B800,0000 ), My_Result );
              If CGA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': CGA_Screen.Start error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'CGALow8.' + Title + ': CGA_Screen.Start error', My_Result );
                       {$EndIf}
                      End;
            End
          else
            My_Result := Out_Of_Memory;
        If My_Result = 0
          then
            CGA_Screen^.Background_Color := CGA_Black;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       { This code starts the OS/2 graphic system }
        Screen_Buffer_Size := 16384;
        If My_Video_Get_Mode( Old_Screen.Last_Mode )
          then
            Begin
              With Mode_Information do
                Begin
                  Type_Mask := 3;
                  Bits_Per_Pixel := 2;
                  Text_Rows := 25;
                  Text_Columns := 40;
                  Attribute_Format := 0;
                  Attribute_Number := 0;
                  Vertical_Resolution := Succ( CGA_Max_Y );
                  Horizontal_Resolution := Succ( CGA_Max_X );
                  Buffer_Address := Pointer( $B8000 );
                  Buffer_Length := Screen_Buffer_Size;
                  Full_Buffer_Size := Buffer_Length;
                  Partual_Buffer_Size := Buffer_Length;
                  Extended_Pointer := Nil;
                End;
              If My_Video_Set_Mode( Mode_Information )
                then
                  Begin
                    If not My_Video_Get_Mode( Mode_Information )
                      then
                        My_Result := Other_Error;
                  End
                else
                  Begin
                    My_Result := Other_Error;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': My_Video_Set_Mode error 1' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'CGALow8.' + Title + ': My_Video_Set_Mode error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              My_Result := Other_Error;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': My_Video_Get_Mode error' );
             {$EndIf}
            End;
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FullScreen buffer acquire starting' );
             {$EndIf}
              FillChar( Buffer_Information, SizeOf( Buffer_Information ), #0 );
              Buffer_Information.Core.CB := 16000;
              Buffer_Information.Core.PBuf := Pointer( $B8000 );
              My_Result := Get_Screen_Buffer( Buffer_Information );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': screen buffer location error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'CGALow8.' + Title + ': screen buffer location error', My_Result );
                   {$EndIf}
                    CGA_Graphic_Mode := My_Result;
                    Exit;
                  End;
              Old_Screen.Hold := CGA_Screen;
              If SizeOf( CGA_Screen_Type ) <= BlockAvail
                then
                  Begin
                   { Allocate the screen structure }
                    CGA_Screen := Nil;
                    Memory_Lock;
                    New( CGA_Screen );
                    Memory_Unlock;
                    If CGA_Screen = Nil
                      then
                        My_Result := Out_Of_Memory
                      else
                        Begin
                          CGA_Screen^.Start( Succ( CGA_Max_X ), Succ( CGA_Max_Y ), Screen_Buffer, My_Result );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': CGA_Screen.Start error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'CGALow8.' + Title + ': CGA_Screen.Start error', My_Result );
                               {$EndIf}
                              End;
                        End;
                  End
                else
                  My_Result := Out_Of_Memory;
              If My_Result = 0
                then
                  Begin
                   { Set the background color and clear the screen }
                    CGA_Screen^.Interlace_Pointer := LongWord( Screen_Buffer ) + $2000;
                    CGA_Screen^.Background_Color := CGA_Black;
                    My_Result := CGA_Screen^.Clear_Screen;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': CGA_Screen.Clear_Screen error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'CGALow8.' + Title + ': CGA_Screen.Clear_Screen error', My_Result );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': New( CGA_Screen ) or CGA_Screen.Start error' );
                   {$EndIf}
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FullScreen buffer acquire finished' );
             {$EndIf}
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        My_Result := 1;
       {$EndIf} {Win}

       { Set the return code }
        CGA_Graphic_Mode := My_Result;
       { Unlock the structure }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'CGALow8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              CGA_Graphic_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  CGA restore mode.

    As previously defined.

***************************************)

    Function CGA_Restore_Mode: Integer_Type;
      Const
        Title = 'CGA_Restore_Mode';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Old_Screen.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'CGALow8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              CGA_Restore_Mode := My_Result;
              Exit;
            End;
       { Restore video mode }
        CGA_Restore_Mode := CGA_Internal_Restore_Mode;
       { Release the system }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'CGALow8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              CGA_Restore_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
{$IfDef Old}
      Asm
        Mov Ax, Number
        Mov Bl, 4
        Div Bl
        Mov EDi, Number2
        Inc Al
        StoSB
        Mov EDi, Number3
        Inc Ah
        Mov [ EDi ], Ah
      End;
{$Else}
      Asm
        Mov Ax, Number
        Mov EDi, Number2
        Mov EBx, EAx
        SAR Ax, 2
        And Bx, 3
        Inc Al
        Inc Bl
        Mov [ EDi ], Al
        Mov EDi, Number3
        Mov [ EDi ], Bl
     End;
{$EndIf}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov Ax, Number
          Mov EDi, Number2
          Mov EBx, EAx
          SAR Ax, 2
          And Bx, 3
          Inc Al
          Inc Bl
          Mov [ EDi ], Al
          Mov EDi, Number3
          Mov [ EDi ], Bl
          Pop EDi
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Ax, Number
        Mov Bl, 4
        Div Bl
        LEs Di, Number2
        Inc Al
        StoSB
        LEs Di, Number3
        Inc Ah
        Mov [ Es:Di ], Ah
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate starting' );
       {$EndIf}
        Number2 := Succ( Number div 4 );
        Number3 := Succ( Number mod 4 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Calculate 2.

    This procedure takes in the numbers
    representing two pixel locations and
    returns four numbers representing;
    Num3, the byte location of pixel
    Num1, and Num5, the bit location of
    pixel Num1; Num4, the byte location
    of pixel Num2, and Num6, the bit
    location of pixel Num2.

***************************************)

    Procedure Calculate2( Num1, Num2: Word; Var Num3, Num4, Num5, Num6: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
{$IfDef Old}
      Asm
        Mov Ax, Num1
        Mov Bl, 4
        Div Bl
        Mov EDi, Num3
        Inc Al
        StoSB
        Mov EDi, Num5
        Mov [ EDi ], Ah
        Mov Ax, Num2
        Div Bl
        Mov EDi, Num4
        Inc Al
        StoSB
        Mov EDi, Num6
        Mov [ EDi ], Ah
      End;
{$Else}
      Asm
        Mov Ax, Num1
        Mov EDi, Num3
        Mov EBx, EAx
        SAR Ax, 2
        And Bx, 3
        Inc Al
        Mov [ EDi ], Al
        Mov EDi, Num5
        Mov Ax, Num2
        Mov [ EDi ], Bl
        Mov EDi, Num4
        Mov EBx, EAx
        SAR Ax, 2
        And Bx, 3
        Inc Al
        Mov [ EDi ], Al
        Mov EDi, Num6
        Mov [ EDi ], Bl
      End;
{$EndIf}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate2 starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov Ax, Num1
          Mov EDi, Num3
          Mov EBx, EAx
          SAR Ax, 2
          And Bx, 3
          Inc Al
          Mov [ EDi ], Al
          Mov EDi, Num5
          Mov Ax, Num2
          Mov [ EDi ], Bl
          Mov EDi, Num4
          Mov EBx, EAx
          SAR Ax, 2
          And Bx, 3
          Inc Al
          Mov [ EDi ], Al
          Mov EDi, Num6
          Mov [ EDi ], Bl
          Pop EDi
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate2 finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Ax, Num1
        Mov Bl, 4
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate2 starting' );
       {$EndIf}
        Num3 := Succ( Num1 div 4 );
        Num5 := Num1 mod 4;
        Num4 := Succ( Num2 div 4 );
        Num6 := Num2 mod 4;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate2 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get line.

    This procedure gets the data from
    the screen location provided in
    Source and returns it in
    Destination.  Length is taken in
    bytes and represents the size of the
    source in bytes.  Destination must
    be larger than Source by a factor of
    the pixels per byte.  Point
    represents the preliminary amount of
    points to skip initially and Point2
    represents the amount of points to
    skip retroactivly.

***************************************)

    Procedure Get_Line( Var Source, Destination; Length: Word_Type; Point, Point2: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EBx, Length
        Mov ESi, Destination
        Mov EDi, Source
        MovZX ECx, byte ptr Point
        Mov Ah, [ ESi ]
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Main_Loop:
        Cmp EBx, 1
        JE !Over
        Add Cl, 4
        Jmp !Bit_Loop
        !Over:
        Add Cl, Point2
        Inc Cl
        !Bit_Loop:
        XOr Al, Al
        RoL Ax, 2
        Inc Al
        StoSB
        Loop !Bit_Loop
        Inc ESi
        Mov Ah, [ ESi ]
        Dec EBx
        JNZ !Main_Loop
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Line starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov EBx, Length
          Mov ESi, Destination
          Mov EDi, Source
          MovZX ECx, Point
          Mov Ah, [ ESi ]
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Main_Loop:
          Cmp EBx, 1
          JE @Over
          Add Cl, 4
          Jmp @Bit_Loop
          @Over:
          Add Cl, Point2
          Inc Cl
          @Bit_Loop:
          XOr Al, Al
          RoL Ax, 2
          Inc Al
          StoSB
          Loop @Bit_Loop
          Inc ESi
          Mov Ah, [ ESi ]
          Dec EBx
          JNZ @Main_Loop
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        LDs Si, Destination
        LEs Di, Source
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Main_Loop:
        Cmp Bx, 1
        JE @Over
        Add Cl, 4
        Jmp @Bit_Loop
        @Over:
        Add Cl, Point2
        Inc Cl
        @Bit_Loop:
        Xor Al, Al
        RoL Ax, 1
        RoL Ax, 1
        Inc Al
        StoSB
        Loop @Bit_Loop
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Main_Loop
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Line starting' );
       {$EndIf}
       {$IfNDef WindowsAll}
       {$IfNDef Linux}
        not yet implemented.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put line.

    This procedure gets the data from
    Source and puts it in the screen
    area defined by Destination.  Length
    is taken in bytes and represents the
    size of the source in bytes. Source
    must be larger than Destination by a
    factor of the pixels per byte.
    Point represents the preliminary
    amount of points to skip initially
    and Point2 represents the amount of
    points to skip at the end.

***************************************)

    Procedure Put_Line( Var Source, Destination; Length: Word_Type; Point, Point2: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EDi, Destination
        MovZX ECx, byte ptr Point
        Mov Ah, [ EDi ]
        Mov ESi, Source
        Mov EBx, Length
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Main_Loop:
        Cmp EBx, 1
        JE !Over1
        Add Cl, 4
        Jmp !Source_Loop
        !Over1:
        Add Cl, Point2
        Inc Cl
        !Source_Loop:
        LodSB
        Test Al, Al
        JZ !Over2
        Dec Al
        RoR Al, 2
        RoL Ax, 2
        Loop !Source_Loop
        Mov [ EDi ], Ah
        Inc EDi
        Mov Ah, [ EDi ]
        Dec EBx
        JNZ !Main_Loop
        Jmp !Done
        !Over2:
        RoL Ah, 2
        Loop !Source_Loop
        Mov [ EDi ], Ah
        Inc EDi
        Mov Ah, [ EDi ]
        Dec EBx
        JNZ !Main_Loop
        !Done:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ !Exit
        Dec Cl
        SAL Cl, 1
       {$IfNDef StupidCompiler}
        RoL byte ptr [ EDi - 1 ], Cl
       {$Else}
        Db $D2, $47, $FF  { RoL byte ptr [ EDi - 1 ], Cl }
       {$EndIf}
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov EDi, Destination
          MovZX ECx, Point
          Mov Ah, [ EDi ]
          Mov ESi, Source
          Mov EBx, Length
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Main_Loop:
          Cmp EBx, 1
          JE @Over1
          Add Cl, 4
          Jmp @Source_Loop
          @Over1:
          Add Cl, Point2
          Inc Cl
          @Source_Loop:
          LodSB
          Test Al, Al
          JZ @Over2
          Dec Al
          RoR Al, 2
          RoL Ax, 2
          Loop @Source_Loop
          Mov [ EDi ], Ah
          Inc EDi
          Mov Ah, [ EDi ]
          Dec EBx
          JNZ @Main_Loop
          Jmp @Done
          @Over2:
          RoL Ah, 2
          Loop @Source_Loop
          Mov [ EDi ], Ah
          Inc EDi
          Mov Ah, [ EDi ]
          Dec EBx
          JNZ @Main_Loop
          @Done:
          Mov Cl, 4
          Sub Cl, Point2
          JCxZ @Exit
          Dec Cl
          SAL Cl, 1
          RoL byte ptr [ EDi - 1 ], Cl
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        XOr Ch, Ch
        LEs Di, Destination
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        LDs Si, Source
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Main_Loop:
        Cmp Bx, 1
        JE @Over1
        Add Cl, 4
        Jmp @Source_Loop
        @Over1:
        Add Cl, Point2
        Inc Cl
        @Source_Loop:
        LodSB
        Test Al, Al
        JZ @Over2
        Dec Al
        RoR Al, 1
        RoR Al, 1
        RoL Ax, 1
        RoL Ax, 1
        Loop @Source_Loop
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Main_Loop
        Jmp @Done
        @Over2:
        RoL Ah, 1
        RoL Ah, 1
        Loop @Source_Loop
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Main_Loop
        @Done:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ @Exit
        Dec Cl
        SAL Cl, 1
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Exit:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
       {$IfNDef WindowsAll}
       {$IfNDef Linux}
        Not yet implemented.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exchange line.

    This procedure gets the data from
    the screen location provided in
    Source and exchanges it with the
    data in Destination.  Length is the
    size of the source in bytes.  Source
    must be larger than Destination by a
    factor of the pixels per byte.
    Point represents the preliminary
    amount of points to skip initially
    and Point2 represents the amount of
    points to skip at the end.

*************************************************)

    Procedure Exchange_Line( Var Source, Destination; Length: Word_Type; Point, Point2: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EBx, Length
        Mov EDi, Source
        Mov ESi, Destination
        MovZX ECx, byte ptr Point
        Mov Ah, [ ESi ]
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Main_Loop:
        Cmp EBx, 1
        JE !Over1
        Add Cl, 4
        Jmp !Source_Loop
        !Over1:
        Add Cl, Point2
        Inc Cl
        !Source_Loop:
        Mov Al, [ EDi ]
        Test Al, Al
        JZ !Over2
        Dec Al
        RoR Al, 2
        RoL Ax, 2
        Inc Al
        StoSB
        Loop !Source_Loop
        Mov [ ESi ], Ah
        Inc ESi
        Mov Ah, [ ESi ]
        Dec EBx
        JNZ !Main_Loop
        Jmp !Done
        !Over2:
        RoL Ah, 2
        Inc EDi
        Loop !Source_Loop
        Mov [ ESi ], Ah
        Inc ESi
        Mov Ah, [ ESi ]
        Dec EBx
        JNZ !Main_Loop
        !Done:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ !Exit
        Dec Cl
        SAL Cl, 1
       {$IfNDef StupidCompiler}
        RoL byte ptr [ ESi - 1 ], Cl
       {$Else}
        Db $D2, $46, $FF  { RoL byte ptr [ ESi - 1 ], Cl }
       {$EndIf}
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov EBx, Length
          Mov EDi, Source
          Mov ESi, Destination
          MovZX ECx, Point
          Mov Ah, [ ESi ]
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Main_Loop:
          Cmp EBx, 1
          JE @Over1
          Add Cl, 4
          Jmp @Source_Loop
          @Over1:
          Add Cl, Point2
          Inc Cl
          @Source_Loop:
          Mov Al, [ EDi ]
          Test Al, Al
          JZ @Over2
          Dec Al
          RoR Al, 2
          RoL Ax, 2
          Inc Al
          StoSB
          Loop @Source_Loop
          Mov [ ESi ], Ah
          Inc ESi
          Mov Ah, [ ESi ]
          Dec EBx
          JNZ @Main_Loop
          Jmp @Done
          @Over2:
          RoL Ah, 2
          Inc EDi
          Loop @Source_Loop
          Mov [ ESi ], Ah
          Inc ESi
          Mov Ah, [ ESi ]
          Dec EBx
          JNZ @Main_Loop
          @Done:
          Mov Cl, 4
          Sub Cl, Point2
          JCxZ @Exit
          Dec Cl
          SAL Cl, 1
          RoL byte ptr [ ESi - 1 ], Cl
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Length
        LEs Di, Source
        LDs Si, Destination
        XOr Cx, Cx
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Main_Loop:
        Cmp Bx, 1
        JE @Over1
        Add Cl, 4
        Jmp @Source_Loop
        @Over1:
        Add Cl, Point2
        Inc Cl
        @Source_Loop:
        Mov Al, [ Es:Di ]
        Test Al, Al
        JZ @Over2
        Dec Al
        RoR Al, 1
        RoR Al, 1
        RoL Ax, 1
        RoL Ax, 1
        Inc Al
        StoSB
        Loop @Source_Loop
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Main_Loop
        Jmp @Done
        @Over2:
        RoL Ah, 1
        RoL Ah, 1
        Inc Di
        Loop @Source_Loop
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Main_Loop
        @Done:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ @Exit
        Dec Cl
        SAL Cl, 1
        RoL byte ptr [ Ds:Si - 1 ], Cl
        @Exit:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
       {$IfNDef WindowsAll}
       {$IfNDef Linux}
        Not yet implemented.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  CGA Map color.

    This function maps the color for the
    system.

***************************************)

    Function CGA_Map_Color( Color: LongInt ): Byte;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'CGA_Map_Color';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Color := Pred( Color ) and $3;
        CGA_Map_Color := Color or ( Color shl 2 ) or ( Color shl 4 ) or ( Color shl 6 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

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

    Procedure Move_Pixel( Var Source, Destination; Length: Word_Type; Start, Finish: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov ECx, Length
        Mov EDi, Destination
        Mov ESi, Source
        Mov Bl, Start
        LodSB
        And Al, Bl
        Not Bl
        And Bl, [ EDi ]
        Or Al, Bl
        StoSB
        Sub ECx, 2
        JLE !Over
        Rep
          MovSB
        !Over:
        LodSB
        Mov Bl, Finish
        And Al, Bl
        Not Bl
        And Bl, [ EDi ]
        Or Al, Bl
        StoSB
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Move_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov ECx, Length
          Mov EDi, Destination
          Mov ESi, Source
          Mov Bl, Start
          LodSB
          And Al, Bl
          Not Bl
          And Bl, [ EDi ]
          Or Al, Bl
          StoSB
          Sub ECx, 2
          JLE @Over
          Rep
            MovSB
          @Over:
          LodSB
          Mov Bl, Finish
          And Al, Bl
          Not Bl
          And Bl, [ EDi ]
          Or Al, Bl
          StoSB
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Move_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Mov Cx, Length
        LEs Di, Destination
        LDs Si, Source
        Mov Bl, Start
        LodSB
        And Al, Bl
        Not Bl
        And Bl, [ Es:Di ]
        Or Al, Bl
        StoSB
        Sub Cx, 2
        JLE @Over
        Rep
          MovSB
        @Over:
        LodSB
        Mov Bl, Finish
        And Al, Bl
        Not Bl
        And Bl, [ Es:Di ]
        Or Al, Bl
        StoSB
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Move_Pixel starting' );
       {$EndIf}
       {$IfNDef WindowsAll}
       {$IfNDef Linux}
        not yet implemented.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Move_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put pixel.

    This routine puts the pixel in the
    given data array using the value and
    it's mask.

***************************************)

    Procedure Put_Pixel( Var Destination; Mask, Value: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov Al, Value
        Mov Bl, Mask
        Mov EDi, Destination
        And Al, Bl
        Not Bl
        And Bl, [ EDi ]
        Or Al, Bl
        StoSB
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
          Mov Al, Value
          Mov Bl, Mask
          Mov EDi, Destination
          And Al, Bl
          Not Bl
          And Bl, [ EDi ]
          Or Al, Bl
          StoSB
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Al, Value
        Mov Bl, Mask
        LEs Di, Destination
        And Al, Bl
        Not Bl
        And Bl, [ Es:Di ]
        Or Al, Bl
        StoSB
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Pixel starting' );
       {$EndIf}
       {$IfNDef WindowsAll}
       {$IfNDef Linux}
        not yet implemented.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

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

    Procedure Set_Line( Var Source, Destination; Length: Word_Type; Point, Point2: Byte );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov ESi, Source
        Mov EDi, Destination
        MovZx ECx, byte ptr Point
        Mov Ah, [ EDi ]
        Mov EBx, Length
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Main_Loop:
        Cmp EBx, 1
        JE !Over1
        Add Cl, 4
        Jmp !Source_Loop
        !Over1:
        Add Cl, Point2
        Inc Cl
        !Source_Loop:
        LodSB
        Dec Al
        RoR Al, 2
        RoL Ax, 2
        Loop !Source_Loop
        Mov [ EDi ], Ah
        Inc EDi
        Mov Ah, [ EDi ]
        Dec EBx
        JNZ !Main_Loop
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ !Exit
        Dec Cl
        SAL Cl, 1
       {$IfNDef StupidCompiler}
        RoL byte ptr [ EDi - 1 ], Cl
       {$Else}
        Db $D2, $47, $FF  { RoL byte ptr [ EDi - 1 ], Cl }
       {$EndIf}
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Line starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov ESi, Source
          Mov EDi, Destination
          MovZx ECx, Point
          Mov Ah, [ EDi ]
          Mov EBx, Length
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Main_Loop:
          Cmp EBx, 1
          JE @Over1
          Add Cl, 4
          Jmp @Source_Loop
          @Over1:
          Add Cl, Point2
          Inc Cl
          @Source_Loop:
          LodSB
          Dec Al
          RoR Al, 2
          RoL Ax, 2
          Loop @Source_Loop
          Mov [ EDi ], Ah
          Inc EDi
          Mov Ah, [ EDi ]
          Dec EBx
          JNZ @Main_Loop
          Mov Cl, 4
          Sub Cl, Point2
          JCxZ @Exit
          Dec Cl
          SAL Cl, 1
          RoL byte ptr [ EDi - 1 ], Cl
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        LDs Si, Source
        XOr Cx, Cx
        LEs Di, Destination
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        Mov Bx, Length
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Main_Loop:
        Cmp Bx, 1
        JE @Over1
        Add Cl, 4
        Jmp @Source_Loop
        @Over1:
        Add Cl, Point2
        Inc Cl
        @Source_Loop:
        LodSB
        Dec Al
        RoR Al, 1
        RoR Al, 1
        RoL Ax, 1
        RoL Ax, 1
        Loop @Source_Loop
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Main_Loop
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ @Exit
        Dec Cl
        SAL Cl, 1
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Exit:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Line starting' );
       {$EndIf}
       {$IfNDef WindowsAll}
       {$IfNDef Linux}
        Not yet implemented.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  CGA screen type - Start.

    This method sets up the CGA screen
    type for use.  It returns zero if it
    succeeds, otherwise an error code.

***************************************)

    Constructor CGA_Screen_Type.Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
      Const
        Title = 'CGA_Screen_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the core element }
        Screen_Type.Start( Width, Height, Data, My_Result );
        If My_Result = 0
          then
            Begin
             { Initialize structure elements }
              If BlockAvail < SizeOf( Array_Type )
                then
                  Extra_Data := Nil
                else
                  Begin
                   { Allocate the extra data }
                    Memory_Lock;
                    New( Extra_Data );
                    Memory_Unlock;
                  End;
              If Extra_Data = Nil
                then
                  My_Result := Out_Of_Memory;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  CGA screen type - Finish.

    This method disposes of the screen
    type and it's memory.

***************************************)

    Destructor CGA_Screen_Type.Finish;
      Const
        Title = 'CGA_Screen_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { End the core element }
       {$IfDef FreePascal}
        Screen_Type.Finish;
        My_Result := Screen_Type.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Screen_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'CGALow8.' + Title + ': Screen_Type.Finish error', My_Result );
             {$EndIf}
            End;
        If Extra_Data <> Nil
          then
            Begin
             { Dispose of the extra data }
              Memory_Lock;
              Dispose( Extra_Data );
              Memory_Unlock;
              Extra_Data := Nil;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  CGA screen type - Internal plot pixel.

    This procedure attempts to plot the pixel at
    the given location, otherwise it does nothing.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Plot_Pixel( X, Y, Color: LongInt );
      Const
        Title = 'CGA_Screen_Type.Internal_Plot_Pixel';
      Var
        Where: Pointer;
        First,
        Point: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if parameters out of range }
        If ( Y > CGA_Max_Y ) or ( X > CGA_Max_X ) or ( Y < CGA_Min_Y ) or ( X < CGA_Min_X )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
       { Plot the pixel }
        Calculate( X, First, Point );
        Where := Get_Address( Y, First );
        Put_Pixel( Where^, Get_Mask[ Point ], CGA_Map_Color( Color ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  CGA screen type - Internal fill image.

    This procedure fills the screen with the
    specified color.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Fill_Image( Color: LongInt );
      Const
        Title = 'CGA_Screen_Type.Internal_Fill_Image';
      Var
        Hold: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Hold := Get_Address( 0, 0 );
        FillChar( Hold^, 8000, CGA_Map_Color( Color ) );
        Get_Next_Address( Hold );
        FillChar( Hold^, 8000, CGA_Map_Color( Color ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  CGA screen type - Internal set.

    This procedure attempts to put the given image
    into the screen at the requested location.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                            NX_Area, Amount: Integer_Type; Point, Point2: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Temporary_Interlace_Pointer: LongInt;
      Asm
        Cmp Amount, 0
        JE !Exit
        Mov ESi, Self
        ClD
        Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
        Dec dword ptr Position
        Mov Temporary_Interlace_Pointer, EAx
       { Repeat }
        !Big_Loop:
       { Set_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov ESi, Area
        Mov EDi, Hold
        Add ESi, Position
        MovZx ECx, byte ptr Point
        Mov Ah, [ EDi ]
        Mov EBx, Number
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Destination_Loop:
        Cmp EBx, 1
        JE !Over2
        Add Cl, 4
        Jmp !Source_Loop
        !Over2:
        Add Cl, Point2
        Inc Cl
        !Source_Loop:
        LodSB
        Dec Al
        RoR Al, 2
        RoL Ax, 2
        Loop !Source_Loop
        Mov [ EDi ], Ah
        Inc EDi
        Dec EBx
        Mov Ah, [ EDi ]
        JNZ !Destination_Loop
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ !Done
        Dec Cl
        SAL Cl, 1
       {$IfNDef StupidCompiler }
        RoL byte ptr [ EDi - 1 ], Cl
       {$Else}
        Db $D2, $47, $FF  { RoL byte ptr [ EDi - 1 ], Cl }
       {$EndIf}
        !Done:
       { Get_Next_Address( Hold ) }
        Mov EAx, Temporary_Interlace_Pointer
        Cmp Hold, EAx
        JGE !Over3
        Add dword ptr Hold, 8192
        Jmp !Over4
        !Over3:
        Sub dword ptr Hold, 8112
        !Over4:
       { Position := Position + NX_Area }
        Mov EAx, NX_Area
        Add Position, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount < 0 }
        JGE !Big_Loop
        !Exit:
      End;
     {$Else}
      Var
        Temporary_Interlace_Pointer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
        Asm
          PushAD
          Cmp Amount, 0
          JE @Exit
          Mov ESi, Self
          ClD
          Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
          Dec Position
          Mov Temporary_Interlace_Pointer, EAx
         { Repeat }
          @Big_Loop:
         { Set_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
          Mov ESi, Area
          Mov EDi, Hold
          Add ESi, Position
          MovZx ECx, Point
          Mov Ah, [ EDi ]
          Mov EBx, Number
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Destination_Loop:
          Cmp EBx, 1
          JE @Over2
          Add Cl, 4
          Jmp @Source_Loop
          @Over2:
          Add Cl, Point2
          Inc Cl
          @Source_Loop:
          LodSB
          Dec Al
          RoR Al, 2
          RoL Ax, 2
          Loop @Source_Loop
          Mov [ EDi ], Ah
          Inc EDi
          Dec EBx
          Mov Ah, [ EDi ]
          JNZ @Destination_Loop
          Mov Cl, 4
          Sub Cl, Point2
          JCxZ @Done
          Dec Cl
          SAL Cl, 1
          RoL byte ptr [ EDi - 1 ], Cl
          @Done:
         { Get_Next_Address( Hold ) }
          Mov EAx, Temporary_Interlace_Pointer
          Cmp Hold, EAx
          JGE @Over3
          Add Hold, 8192
          Jmp @Over4
          @Over3:
          Sub Hold, 8112
          @Over4:
         { Position := Position + NX_Area }
          Mov EAx, NX_Area
          Add Position, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount < 0 }
          JGE @Big_Loop
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
      End;
     {$EndIf} {SP}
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
        @Big_Loop:
       { Set_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        LDs Si, Area
        XOr Cx, Cx
        Add Si, Position
        LEs Di, Hold
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        Mov Bx, Number
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Source_Loop:
        Cmp Bx, 1
        JE @Over2
        Add Cl, 4
        Jmp @Destination_Loop
        @Over2:
        Add Cl, Point2
        Inc Cl
        @Destination_Loop:
        LodSB
        Dec Al
        RoR Al, 1
        RoR Al, 1
        RoL Ax, 1
        RoL Ax, 1
        Loop @Destination_Loop
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Source_Loop
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ @Done
        Dec Cl
        SAL Cl, 1
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Done:
       { Get_Next_Address( Hold ) }
        Mov Ax, word ptr Hold
        Cmp Ax, $2000
        JGE @Over3
        Add Ah, $20
        Jmp @Over4
        @Over3:
        Sub Ax, 8112
        @Over4:
        Mov word ptr Hold, Ax
       { Position := Position + NX_Area }
        Mov Ax, NX_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Big_Loop
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  CGA screen type - Internal set image.

    This procedure attempts to set the given image
    on the screen at the given coordinates.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'CGA_Screen_Type.Internal_Set_Image';
      Var
        Hold: Pointer;
        Width,
        Right,
        Number,
        Bottom,
        Height: LongInt;
        First: Word_Type;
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
        If Right > CGA_Max_X
          then
            Right := CGA_Max_X;
        Adjustment := Left < CGA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := CGA_Min_X;
            End
          else
            First := 1;
        If Bottom > CGA_Max_Y
          then
            Bottom := CGA_Max_Y;
        If Top < CGA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              Width := Image.X_Area;
              Dec( First, ( Width * Pred( Top ) ) );
              Top := CGA_Min_Y;
            End
          else
            Height := Bottom - Top;
        Calculate2( Left, Right, My_Start, My_Finish, Point, Point2 );
        Number := Succ( My_Finish - My_Start );
        If Adjustment
          then
            Dec( Number );
        If ( Height > 0 ) and ( Number > 0 )
          then
            Begin
              Hold := Get_Address( Top, My_Start );
              Internal_Set( Image.Image_Area^, Hold, Number, First, Image.X_Area, Height, Point, Point2 );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  CGA screen type - Internal get.

    This procedure attemtps to read the image off
    the screen at the given location.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Get( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                            NX_Area, Amount: Integer_Type; Point, Point2: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Get starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Get_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Get finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Temporary_Interlace_Pointer: LongInt;
      Asm
        Cmp Amount, 0
        JE !Exit
        Mov ESi, Self
        ClD
        Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
        Dec dword ptr Position
        Mov Temporary_Interlace_Pointer, EAx
       { Repeat }
        !Big_Loop:
       { Get_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov EDi, Area
        Mov EBx, Number
        Mov ESi, Hold
        Add EDi, Position
        Mov Ah, [ ESi ]
        MovZx ECx, byte ptr Point
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Source_Loop:
        Cmp EBx, 1
        JE !Over1
        Add Cl, 4
        Jmp !Destination_Loop
        !Over1:
        Add Cl, Point2
        Inc Cl
        !Destination_Loop:
        XOr Al, Al
        RoL Ax, 2
        Inc Al
        StoSB
        Loop !Destination_Loop
        Inc ESi
        Mov Ah, [ ESi ]
        Dec EBx
        JNZ !Source_Loop
       { Get_Next_Address( Hold ) }
        Mov EAx, Temporary_Interlace_Pointer
        Cmp Hold, EAx
        JGE !Over2
        Add dword ptr Hold, 8192
        Jmp !Over3
        !Over2:
        Sub dword ptr Hold, 8112
        !Over3:
       { Position := Position + NX_Area }
        Mov EAx, NX_Area
        Add Position, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount < 0 }
        JGE !Big_Loop
        !Exit:
      End;
     {$Else}
      Var
        Temporary_Interlace_Pointer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Get starting' );
       {$EndIf}
        Asm
          PushAD
          Cmp Amount, 0
          JE @Exit
          Mov ESi, Screen
          ClD
          Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
          Dec Position
          Mov Temporary_Interlace_Pointer, EAx
         { Repeat }
          @Big_Loop:
         { Get_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
          Mov EDi, Area
          Mov EBx, Number
          Mov ESi, Hold
          Add EDi, Position
          Mov Ah, [ ESi ]
          MovZx ECx, Point
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Source_Loop:
          Cmp EBx, 1
          JE @Over1
          Add Cl, 4
          Jmp @Destination_Loop
          @Over1:
          Add Cl, Point2
          Inc Cl
          @Destination_Loop:
          XOr Al, Al
          RoL Ax, 2
          Inc Al
          StoSB
          Loop @Destination_Loop
          Inc ESi
          Mov Ah, [ ESi ]
          Dec EBx
          JNZ @Source_Loop
         { Get_Next_Address( Hold ) }
          Mov EAx, Temporary_Interlace_Pointer
          Cmp Hold, EAx
          JGE @Over2
          Add Hold, 8192
          Jmp @Over3
          @Over2:
          Sub Hold, 8112
          @Over3:
         { Position := Position + NX_Area }
          Mov EAx, NX_Area
          Add Position, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount < 0 }
          JGE @Big_Loop
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Get finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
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
        @Big_Loop:
       { Get_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        LEs Di, Area
        Mov Bx, Number
        Add Di, Position
        LDs Si, Hold
        XOr Cx, Cx
        Mov Ah, [ Ds:Si ]
        Mov Cl, Point
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Source_Loop:
        Cmp Bx, 1
        JE @Over1
        Add Cl, 4
        Jmp @Destination_Loop
        @Over1:
        Add Cl, Point2
        Inc Cl
        @Destination_Loop:
        Xor Al, Al
        RoL Ax, 1
        RoL Ax, 1
        Inc Al
        StoSB
        Loop @Destination_Loop
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Source_Loop
       { Get_Next_Address( Hold ) }
        Mov Ax, word ptr Hold
        Cmp Ax, $2000
        JGE @Over2
        Add Ah, $20
        Jmp @Over3
        @Over2:
        Sub Ax, 8112
        @Over3:
        Mov word ptr Hold, Ax
       { Position := Position + NX_Area }
        Mov Ax, NX_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Big_Loop
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Get starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Get_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Get finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  CGA screen type - Internal get image.

    This method attempts to get a copy of the
    screen at the given coordinates.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'CGA_Screen_Type.Internal_Get_Image';
      Var
        Hold: Pointer;
        Right,
        Bottom: LongInt;
        Point,
        Point2,
        My_Start,
        My_Finish: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Left > Right
          then
            SwapLongIntegers( Left, Right );
        If Top > Bottom
          then
            SwapLongIntegers( Top, Bottom );
        Calculate2( Left, Right, My_Start, My_Finish, Point, Point2 );
        Hold := Get_Address( Top, My_Start );
        Internal_Get( Image.Image_Area^, Hold, Succ( My_Finish - My_Start ),
                      1, Image.X_Area, Bottom - Top, Point, Point2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  CGA screen type - Internal put.

    This procedure attempts to put a copy of the
    given image at the given location.  However,
    it doesn't put clear pixels on the screen.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                            NX_Area, Amount: Integer_Type; Point, Point2: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Temporary_Interlace_Pointer: LongInt;
      Asm
        Cmp Amount, 0
        JE !Exit
        Mov ESi, Self
        ClD
        Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
        Dec dword ptr Position
        Mov Temporary_Interlace_Pointer, EAx
       { Repeat }
        !Big_Loop:
       { Put_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov EDi, Hold
        Mov ESi, Area
        MovZx ECx, byte ptr Point
        Mov Ah, [ EDi ]
        Add ESi, Position
        RoL Ah, Cl
        Mov EBx, Number
        RoL Ah, Cl
        Neg Cl
        !Destination_Loop:
        Cmp EBx, 1
        JE !Over1
        Add Cl, 4
        Jmp !Source_Loop
        !Over1:
        Add Cl, Point2
        Inc Cl
        !Source_Loop:
        LodSB
        Test Al, Al
        JZ !Over2
        Dec Al
        RoR Al, 2
        RoL Ax, 2
        Loop !Source_Loop
        Mov [ EDi ], Ah
        Inc EDi
        Mov Ah, [ EDi ]
        Dec EBx
        JNZ !Destination_Loop
        Jmp !Done
        !Over2:
        RoL Ah, 2
        Loop !Source_Loop
        Mov [ EDi ], Ah
        Inc EDi
        Mov Ah, [ EDi ]
        Dec EBx
        JNZ !Destination_Loop
        !Done:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ !Over3
        Dec Cl
        SAL Cl, 1
       {$IfNDef StupidCompiler }
        RoL byte ptr [ EDi - 1 ], Cl
       {$Else}
        Db $D2, $47, $FF  { RoL byte ptr [ EDi - 1 ], Cl }
       {$EndIf}
        !Over3:
       { Get_Next_Address( Hold ) }
        Mov EAx, Temporary_Interlace_Pointer
        Cmp Hold, EAx
        JGE !Over4
        Add dword ptr Hold, 8192
        Jmp !Over5
        !Over4:
        Sub dword ptr Hold, 8112
        !Over5:
       { Position := Position + NX_Area }
        Mov EAx, NX_Area
        Add Position, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount < 0 }
        JGE !Big_Loop
        !Exit:
      End;
     {$Else}
      Var
        Temporary_Interlace_Pointer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        Asm
          PushAD
          Cmp Amount, 0
          JE @Exit
          Mov ESi, Self
          ClD
          Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
          Dec Position
          Mov Temporary_Interlace_Pointer, EAx
         { Repeat }
          @Big_Loop:
         { Put_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
          Mov EDi, Hold
          Mov ESi, Area
          MovZx ECx, Point
          Mov Ah, [ EDi ]
          Add ESi, Position
          RoL Ah, Cl
          Mov EBx, Number
          RoL Ah, Cl
          Neg Cl
          @Destination_Loop:
          Cmp EBx, 1
          JE @Over1
          Add Cl, 4
          Jmp @Source_Loop
          @Over1:
          Add Cl, Point2
          Inc Cl
          @Source_Loop:
          LodSB
          Test Al, Al
          JZ @Over2
          Dec Al
          RoR Al, 2
          RoL Ax, 2
          Loop @Source_Loop
          Mov [ EDi ], Ah
          Inc EDi
          Mov Ah, [ EDi ]
          Dec EBx
          JNZ @Destination_Loop
          Jmp @Done
          @Over2:
          RoL Ah, 2
          Loop @Source_Loop
          Mov [ EDi ], Ah
          Inc EDi
          Mov Ah, [ EDi ]
          Dec EBx
          JNZ @Destination_Loop
          @Done:
          Mov Cl, 4
          Sub Cl, Point2
          JCxZ @Over3
          Dec Cl
          SAL Cl, 1
          RoL byte ptr [ EDi - 1 ], Cl
          @Over3:
         { Get_Next_Address( Hold ) }
          Mov EAx, Temporary_Interlace_Pointer
          Cmp Hold, EAx
          JGE @Over4
          Add Hold, 8192
          Jmp @Over5
          @Over4:
          Sub Hold, 8112
          @Over5:
         { Position := Position + NX_Area }
          Mov EAx, NX_Area
          Add Position, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount < 0 }
          JGE @Big_Loop
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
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
        @Big_Loop:
       { Put_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        LEs Di, Hold
        XOr Cx, Cx
        LDs Si, Area
        Mov Cl, Point
        Mov Ah, [ Es:Di ]
        Add Si, Position
        RoL Ah, Cl
        Mov Bx, Number
        RoL Ah, Cl
        Neg Cl
        @Destination_Loop:
        Cmp Bx, 1
        JE @Over1
        Add Cl, 4
        Jmp @Source_Loop
        @Over1:
        Add Cl, Point2
        Inc Cl
        @Source_Loop:
        LodSB
        Test Al, Al
        JZ @Over2
        Dec Al
        RoR Al, 1
        RoR Al, 1
        RoL Ax, 1
        RoL Ax, 1
        Loop @Source_Loop
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Destination_Loop
        Jmp @Over3
        @Over2:
        RoL Ah, 1
        RoL Ah, 1
        Loop @Source_Loop
        Mov [ Es:Di ], Ah
        Inc Di
        Mov Ah, [ Es:Di ]
        Dec Bx
        JNZ @Destination_Loop
        @Over3:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ @Over4
        Dec Cl
        SAL Cl, 1
        RoL byte ptr [ Es:Di - 1 ], Cl
        @Over4:
       { Get_Next_Address( Hold ) }
        Mov Ax, word ptr Hold
        Cmp Ax, $2000
        JGE @Over5
        Add Ah, $20
        Jmp @Over6
        @Over5:
        Sub Ax, 8112
        @Over6:
        Mov word ptr Hold, Ax
       { Position := Position + NX_Area }
        Mov Ax, NX_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Big_Loop
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  CGA screen type - Internal put image.

    This procedure attempts to put a copy of the
    given image on the screen at the given
    coordinates, but takes transparency into
    account.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'CGA_Screen_Type.Internal_Put_Image';
      Var
        Hold: Pointer;
        Right,
        Width,
        Number,
        Bottom,
        Height: LongInt;
        First: Word_Type;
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
        If Right > CGA_Max_X
          then
            Right := CGA_Max_X;
        Adjustment := Left < CGA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := CGA_Min_X;
            End
          else
            First := 1;
        If Bottom > CGA_Max_Y
          then
            Bottom := CGA_Max_Y;
        If Top < CGA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              Width := Image.X_Area;
              Dec( First, ( Width * Pred( Top ) ) );
              Top := CGA_Min_Y;
            End
          else
            Height := Bottom - Top;
        Calculate2( Left, Right, My_Start, My_Finish, Point, Point2 );
        Number := Succ( My_Finish - My_Start );
        If Adjustment
          then
            Dec( Number );
        If ( Height > 0 ) and ( Number > 0 )
          then
            Begin
              Hold := Get_Address( Top, My_Start );
              Internal_Put( Image.Image_Area^, Hold, Number, First, Image.X_Area, Height, Point, Point2 );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  CGA screen type - Internal exchange.

    This procedure attempts to exchange the given
    image with the one on the screen and takes
    transparency into account.

*************************************************)

    Procedure CGA_Screen_Type.Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                 NX_Area, Amount: Integer_Type; Point, Point2: Byte );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Temporary_Interlace_Pointer: LongInt;
      Asm
        Cmp Amount, 0
        JE !Exit
        Mov ESi, Self
        ClD
        Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
        Dec dword ptr Position
        Mov Temporary_Interlace_Pointer, EAx
       { Repeat }
        !Big_Loop:
       { Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov EBx, Number
        Mov EDi, Area
        Add EDi, Position
        Mov ESi, Hold
        MovZx ECx, byte ptr Point
        Mov Ah, [ ESi ]
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        !Byte_Loop:
        Cmp EBx, 1
        JE !Over1
        Add Cl, 4
        Jmp !Bit_Loop
        !Over1:
        Add Cl, Point2
        Inc Cl
        !Bit_Loop:
        Mov Al, [ EDi ]
        Test Al, Al
        JZ !Over2
        Dec Al
        RoR Al, 2
        RoL Ax, 2
        Inc Al
        StoSB
        Loop !Bit_Loop
        Mov [ ESi ], Ah
        Inc ESi
        Mov Ah, [ ESi ]
        Dec EBx
        JNZ !Byte_Loop
        Jmp !Over3
        !Over2:
        RoL Ah, 2
        Inc EDi
        Loop !Bit_Loop
        Mov [ ESi ], Ah
        Inc ESi
        Mov Ah, [ ESi ]
        Dec EBx
        JNZ !Byte_Loop
        !Over3:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ !Over4
        Dec Cl
        SAL Cl, 1
       {$IfNDef StupidCompiler}
        RoL byte ptr [ ESi - 1 ], Cl
       {$Else}
        Db $D2, $46, $FF  { RoL byte ptr [ ESi - 1 ], Cl }
       {$EndIf}
        !Over4:
       { Get_Next_Address( Hold ) }
        Mov EAx, Temporary_Interlace_Pointer
        Cmp Hold, EAx
        JGE !Over5
        Add dword ptr Hold, 8192
        Jmp !Over6
        !Over5:
        Sub dword ptr Hold, 8112
        !Over6:
       { Position := Position + NX_Area }
        Mov EAx, NX_Area
        Add Position, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount < 0 }
        JGE !Big_Loop
        !Exit:
      End;
     {$Else}
      Var
        Temporary_Interlace_Pointer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        Asm
          PushAD
          Cmp Amount, 0
          JE @Exit
          Mov ESi, Self
          ClD
          Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
          Dec Position
          Mov Temporary_Interlace_Pointer, EAx
         { Repeat }
          @Big_Loop:
         { Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
          Mov EBx, Number
          Mov EDi, Area
          Add EDi, Position
          Mov ESi, Hold
          MovZx ECx, Point
          Mov Ah, [ ESi ]
          RoL Ah, Cl
          RoL Ah, Cl
          Neg Cl
          @Byte_Loop:
          Cmp EBx, 1
          JE @Over1
          Add Cl, 4
          Jmp @Bit_Loop
          @Over1:
          Add Cl, Point2
          Inc Cl
          @Bit_Loop:
          Mov Al, [ EDi ]
          Test Al, Al
          JZ @Over2
          Dec Al
          RoR Al, 2
          RoL Ax, 2
          Inc Al
          StoSB
          Loop @Bit_Loop
          Mov [ ESi ], Ah
          Inc ESi
          Mov Ah, [ ESi ]
          Dec EBx
          JNZ @Byte_Loop
          Jmp @Over3
          @Over2:
          RoL Ah, 2
          Inc EDi
          Loop @Bit_Loop
          Mov [ ESi ], Ah
          Inc ESi
          Mov Ah, [ ESi ]
          Dec EBx
          JNZ @Byte_Loop
          @Over3:
          Mov Cl, 4
          Sub Cl, Point2
          JCxZ @Over4
          Dec Cl
          SAL Cl, 1
          RoL byte ptr [ ESi - 1 ], Cl
          @Over4:
         { Get_Next_Address( Hold ) }
          Mov EAx, Temporary_Interlace_Pointer
          Cmp Hold, EAx
          JGE @Over5
          Add Hold, 8192
          Jmp @Over6
          @Over5:
          Sub Hold, 8112
          @Over6:
         { Position := Position + NX_Area }
          Mov EAx, NX_Area
          Add Position, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount < 0 }
          JGE @Big_Loop
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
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
        @Big_Loop:
       { Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2 ) }
        Mov Bx, Number
        LEs Di, Area
        Add Di, Position
        LDs Si, Hold
        XOr Cx, Cx
        Mov Cl, Point
        Mov Ah, [ Ds:Si ]
        RoL Ah, Cl
        RoL Ah, Cl
        Neg Cl
        @Byte_Loop:
        Cmp Bx, 1
        JE @Over1
        Add Cl, 4
        Jmp @Bit_Loop
        @Over1:
        Add Cl, Point2
        Inc Cl
        @Bit_Loop:
        Mov Al, [ Es:Di ]
        Test Al, Al
        JZ @Over2
        Dec Al
        RoR Al, 1
        RoR Al, 1
        RoL Ax, 1
        RoL Ax, 1
        Inc Al
        StoSB
        Loop @Bit_Loop
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Byte_Loop
        Jmp @Over3
        @Over2:
        RoL Ah, 1
        RoL Ah, 1
        Inc Di
        Loop @Bit_Loop
        Mov [ Ds:Si ], Ah
        Inc Si
        Mov Ah, [ Ds:Si ]
        Dec Bx
        JNZ @Byte_Loop
        @Over3:
        Mov Cl, 4
        Sub Cl, Point2
        JCxZ @Over4
        Dec Cl
        SAL Cl, 1
        RoL byte ptr [ Ds:Si - 1 ], Cl
        @Over4:
       { Get_Next_Address( Hold ) }
        Mov Ax, word ptr Hold
        Cmp Ax, $2000
        JGE @Over5
        Add Ah, $20
        Jmp @Over6
        @Over5:
        Sub Ax, 8112
        @Over6:
        Mov word ptr Hold, Ax
       { Position := Position + NX_Area }
        Mov Ax, NX_Area
        Add Position, Ax
       { Dec( Amount ) }
        Dec Amount
       { Until Amount < 0 }
        JGE @Big_Loop
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number, Point, Point2 );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(***********************************************************

  Procedure:  CGA screen type - Internal exchange image.

    This method attempts to exchange the given image with
    that on the screen at the given coordinates, but takes
    transparency into account.  It returns false if it
    fails.

***********************************************************)

    Procedure CGA_Screen_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type; Var My_Data: Quick_Object );
      Const
        Title = 'CGA_Screen_Type.Internal_Exchange_Image';
      Var
        Right,
        Bottom: LongInt;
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
        If Right > CGA_Max_X
          then
            Right := CGA_Max_X;
        Adjustment := Left < CGA_Min_X;
        If Adjustment
          then
            Begin
              My_Data.Position := 1 - Pred( Left );
              Left := CGA_Min_X;
            End
          else
            My_Data.Position := 1;
        If Bottom > CGA_Max_Y
          then
            Bottom := CGA_Max_Y;
        If Top < CGA_Min_Y
          then
            Begin
              My_Data.Height := Pred( Bottom );
              Dec( My_Data.Position, ( LongInt( My_Data.X_Area ) * Pred( Top ) ) );
              Top := CGA_Min_Y;
            End
          else
            My_Data.Height := Bottom - Top;
        With My_Data do
          Calculate2( Left, Right, My_Start, My_Finish, Point1, Point2 );
        My_Data.Hold := Get_Address( Top, My_Start );
        My_Data.Length := Succ( My_Finish - My_Start );
        If Adjustment
          then
            Dec( My_Data.Length );
        My_Data.Visible := True;
        With My_Data do
          If ( Height > 0 ) and ( Length > 0 )
            then
              Internal_Exchange( Image.Image_Area^, Hold, Length, Position,
                                 My_Data.X_Area, Height, Point1, Point2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  CGA screen type - Get address.

    This function returns the byte address of the
    given pixel location.

*************************************************)

    Function CGA_Screen_Type.Get_Address( Row, Column: Word_Type ): Pointer;
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EDi, Self
        Mov EAx, Row
        Mov EBx, 80
        ShR EAx, 1
        JC !Over1
        Mov ECx, 0
        Jmp !Over2
        !Over1:
        Mov ECx, $2000
        !Over2:
        Mul EBx
        Add EAx, Column
        Add EAx, ECx
        JZ !Over3
        Dec EAx
        !Over3:
        Add EAx, [ EDi ].CGA_Screen_Type.Image_Area
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Get_Address starting' );
       {$EndIf}
        Asm
          PushAD
          Mov EDi, Self
          Mov EAx, Row
          Mov EBx, 80
          ShR EAx, 1
          JC @Over1
          XOr ECx, ECx
          Jmp @Over2
          @Over1:
          Mov ECx, $2000
          @Over2:
          Mul EBx
          Add EAx, Column
          Add EAx, ECx
          JZ @Over3
          Dec EAx
          @Over3:
          Add EAx, [ EDi ].CGA_Screen_Type.Image_Area
         {$IfDef FreePascal}
          Mov @Result, EAx
         {$Else}
          Mov Result, EAx
         {$EndIf}
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Get_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Ax, Row
        Mov Bx, 80
        ShR Ax, 1
        JC @Over1
        Mov Cx, 0
        Jmp @Over2
        @Over1:
        Mov Cx, $20
        @Over2:
        Mul Bx
        LEs Di, Self
        Mov Dx, word ptr [ Es:Di ].CGA_Screen_Type.Image_Area + 2
        Add Ax, Column
        Add Ah, Cl
        Dec Ax
      End;
     {$Else}
     {$IfDef AMD64}
      Var
        Hold: Pointer;
      Begin
        Hold := Image_Area;
        Asm
          XOr RAx, RAx
          Mov EAx, Row
          Mov RBx, 80
          ShR RAx, 1
          JC @Over1
          XOr RCx, RCx
          Jmp @Over2
          @Over1:
          Mov RCx, $2000
          @Over2:
          Mul RBx
          XOr RBx, RBx
          Mov EBx, Column
          Add RAx, RBx
          Add RAx, RCx
          JZ @Over3
          Dec RAx
          @Over3:
          Add Hold, RAx
        End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
        Get_Address := Hold;
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Get_Address starting' );
       {$EndIf}
        If Odd( Row )
          then
            Get_Address := Pointer( Image_Area + Pred( ( ( Row div 2 ) * 80 ) + Column ) )
          else
            Get_Address := Pointer( Image_Area + $2000 + Pred( ( ( Row div 2 ) * 80 ) + Column ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Get_Address finished' );
       {$EndIf}
      End;
     {$EndIF} {AMD64}
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

(*************************************************

  Procedure:  CGA screen type - Get next address.

    This procedure takes the current location
    address and returns the location on the line
    directly below it.

*************************************************)

    Procedure CGA_Screen_Type.Get_Next_Address( Var Where: Pointer );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
        Mov EDi, Where
        Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
        Cmp [ EDi ], EAx
        JGE !Over1
        Add dword ptr [ EDi ], 8192
        Jmp !Over2
        !Over1:
        Sub dword ptr [ EDi ], 8112
        !Over2:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, Self
          Mov EDi, Where
          Mov EAx, [ ESi ].CGA_Screen_Type.Interlace_Pointer
          Cmp [ EDi ], EAx
          JGE @Over1
          Add dword ptr [ EDi ], 8192
          Jmp @Over2
          @Over1:
          Sub dword ptr [ EDi ], 8112
          @Over2:
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Where
        Mov Bx, 8192
        Mov Ax, [ Es:Di ]
        Cmp Ax, Bx
        JGE @Over1
        Add Ah, Bh
        Jmp @Over2
        @Over1:
        Sub Ax, 8112
        @Over2:
        StoSW
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
       {$IfDef AMD64}
        If QWord( Where ) < Interlace_Pointer
       {$Else}
        If LongWord( Where ) < Interlace_Pointer
       {$EndIf}
          then
            Inc( Where, 8192 )
          else
            Dec( Where, 8112 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CGA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

(*************************************************

  Function:  CGA screen type - Draw horizontal line.

    This function draws a horizontal line on the
    screen of the given color at the given
    coordinates.  It returns zero if successful.

*************************************************)

    Function CGA_Screen_Type.Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type;
      Const
        Title = 'CGA_Screen_Type.Draw_Horizontal_Line';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If ( Right = Left ) or ( Right = Succ( Left ) ) or ( Right = Pred( Left ) )
          then
            Begin
              My_Result := Plot_Pixel( Left, Top, Color );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'CGALow8.' + Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            If Extra_Data <> Nil
              then
                Begin
                  FillChar( Extra_Data^, SizeOf( Array_Type ), CGA_Map_Color( Color ) );
                  If Right > Left
                    then
                      Fill_Horizontal_Line( Left, Top, Right, Extra_Data^ )
                    else
                      Fill_Horizontal_Line( Right, Top, Left, Extra_Data^ );
                End;
       { Set the return code }
        Draw_Horizontal_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  CGA screen type - Internal quick replace image.

    This function quickly replaces the image in the screen
    as it was exchanged before.  This helps to reduce the
    amount of calculations necessary with two standard
    exchanges.

***********************************************************)

    Function CGA_Screen_Type.Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type;
      Const
        Title = 'CGA_Screen_Type.Internal_Quick_Replace_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Last_Data do
          Internal_Exchange( BImage_Type( Area^ ), Hold, Length, Position, Last_Data.X_Area, Height, Point1, Point2 );
       { Set the return code }
        Internal_Quick_Replace_Image := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  CGA screen type - Internal fill horizontal line.

    This procedure copies a string of pixel locations to the
    screen on a horizontal line.

***********************************************************)

    Procedure CGA_Screen_Type.Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data );
      Const
        Title = 'CGA_Screen_Type.Internal_Fill_Horizontal_Line';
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
        Where := Get_Address( Row, First );
        Move_Pixel( Data, Where^, Succ( Second - First ), Scroll_Mask2[ Point1 ], Scroll_Mask1[ Point2 ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  CGA screen type - Seperate color.

    This function seperates a color element into
    it's primary components and returns them.

*************************************************)

    Function CGA_Screen_Type.Seperate_Color( Color: LongInt; Var MRed, MBlue, MGreen: Byte ): Integer_Type;
      Const
        Title = 'CGA_Screen_Type.Seperate_Color';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Color := Succ( Pred( Color ) and $F );
        Case Color of
          CGA_White,
          CGA_Yellow,
          CGA_Light_Red,
          CGA_Light_Magenta:
            MRed := 255;
          CGA_Red,
          CGA_Brown,
          CGA_Magenta,
          CGA_Light_Grey:
            MRed := 170;
          CGA_Grey,
          CGA_Light_Blue,
          CGA_Light_Cyan,
          CGA_Light_Green:
            MRed := 85;
          else
            MRed := 0;
        End; {Case}
        Case Color of
          CGA_White,
          CGA_Light_Cyan,
          CGA_Light_Blue,
          CGA_Light_Magenta:
            MBlue := 255;
          CGA_Blue,
          CGA_Cyan,
          CGA_Magenta,
          CGA_Light_Grey:
            MBlue := 170;
          CGA_Grey,
          CGA_Yellow,
          CGA_Light_Red,
          CGA_Light_Green:
            MBlue := 85;
          else
            MBlue := 0;
        End; {Case}
        Case Color of
          CGA_White,
          CGA_Yellow,
          CGA_Light_Cyan,
          CGA_Light_Green:
            MGreen := 255;
          CGA_Cyan,
          CGA_Green,
          CGA_Light_Grey:
            MGreen := 170;
          CGA_Red,
          CGA_Grey,
          CGA_Brown,
          CGA_Light_Blue,
          CGA_Light_Magenta:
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

  Function:  CGA screen type - Internal map color.

    this function returns the closest color that
    can be returned to match the given color
    values.

*************************************************)

    Function CGA_Screen_Type.Internal_Map_Color( Red, Blue, Green: Byte ): LongInt;
      Const
        Title = 'CGA_Screen_Type.Internal_Map_Color';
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

  Unit main.

    Set up the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'CGALow8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'CGALow8 initialized' );
   {$EndIf}
  End.


