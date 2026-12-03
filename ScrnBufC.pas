(*****************************************************************************

  Screen Buffer Common
    Unit version 5.01

    This unit care of updating the real screen under the operating system so
    that my device independent code can go about it's business as if nothing
    is different.   This code is designed solely for the PPToolKit animation
    library and may produce unpredictable results if used seperately.

  Features:
    -  Useable in both OS/2 full screen mode and Presentation manager.
    -  Useable in both graphic mode and DirectDraw mode in Windows.
    -  Currently useful only in an X-Window with Linux.
    -  Creates a screen buffer for use in graphics mode to make programming
       and debugging easy.
    -  Uses a screen buffer to keep updates while the program is in the
       background.
    -  Uses additional threads for added stability and security.
    -  Extensive error correction code built in to handle improper conditions.
    -  The system runs an independent window with it's own thread, and passes
       the relevant input back to the original program.  This increases the
       program's stability greatly.

  Limitations:
    -  The code has major system dependent routines which means the whole
       system must be used entirely for the screen system or unfortuanate
       circumstances can result.

  Versions:
    1.00 - Code seperated from ScrnBuffer8 & TrueColor to make it easier to
           keep portions current.
    2.00 - Updated code to use DirectDraw under Windows.
    2.10 - Updated code to compile under Free Pascal.
    3.00 - Updated code with new functions that are needed for ScreenBuffer.
    4.00 - Major update to code to use Trace unit and return Error codes.
    4.10 - Updated code to support Delphi and Windows64.
    4.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    4.20 - Updated code to support Linux.
    4.21 - updated code to handle exceptions.
    4.22 - Minor code improvments.
    4.23 - Updated code for tracing.
    4.24 - Updated code for DirectDraw Windows64.
    4.25 - Added Arm friendly alterations.
    5.00 - Added support for pointer device scroll wheels.
    5.01 - Minor code changes.

  Authors:
    Paul Renaud - 2017-2025, 2015, 2001-2003, 1997-1999.

  Dedication:
    To God: The holy spirit.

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

Unit ScrnBufC;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
     {$IfDef OS2}
      DIVE,
     {$IfDef SpeedPascal}
      PMWin,
      BseSub,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base,
      OS2PMAPI,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      PMWin,
      PMGPI,
      VioCalls,
      DosCalls,
     {$EndIf} {FP}
      OS2Supp,
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      DDraw,
     {$IfDef SpeedPascal}
      WinGDI,
      WinUser,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$IfDef Delphi}
      Messages,
     {$EndIf} {D}
     {$EndIf} {Win}
      MiscBase,
      Semaphor,
      Threads;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     {$IfDef Linux}
      WM_User = $0F0000;
     {$EndIf}

     { Defines the low limit for video banks }
      Extra_Start = 1;

     { Defines the high limit for video banks }
      Extra_End = 63;

     { Defines the DIVE Wake code }
      WM_Wake = WM_User + 2;

     {$IfNDef MSDOS}
     { Defines the name used by the system to access the DIVE window. }
      Window_Title: String = '  PPToolKit DIVE window' + #0;

     { Defines the name given internally by the DIVE window }
      Window_Name: String = 'My DIVE Window' + #0;
     {$EndIf}

    Type
     {$IfDef Linux}
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
     {$EndIf} {VP}
      Video_Mode_Info_Type = LongInt;
      Buffer_Information_Type = LongInt;
      System_Palette_Type = packed Array[ 0 .. 255 ] of LongWord;
     {$EndIf} {Lnx}

     {$IfnDef MSDOS}
      Integer = SmallInt; { In case the integer type get's reassigned }
     {$EndIf}

     {$IfDef OS2}
      Video_Mode_Info_Type = Mode_Information_Type;

     { Defines the operating system record type used to request the screen address. }
      Buffer_Information_Type = packed Record
                                  Core: VioPhysBuf;
                                  Extra: packed Array[ Extra_Start .. Extra_End ] of Word;
                                End;
      System_Palette_Type = packed Array[ 0 .. 255 ] of FourCC;
     {$EndIf} {OS/2}

     {$IfDef WindowsAll}
      Video_Mode_Info_Type = LongInt;
      Buffer_Information_Type = LongInt;
     {$IfDef SpeedPascal}
      System_Palette_Type = packed Array[ 0 .. 255 ] of PaletteEntry;
     {$Else}
      System_Palette_Type = packed Array[ 0 .. 255 ] of TPaletteEntry;
     {$EndIf}
      Bitmap_Information_Type = packed Record
                                 {$IfDef SpeedPascal}
                                  Header: BitMapInfoHeader;
                                  Colors: packed Array[ 0 .. 255 ] of RGBQuad
                                 {$Else}
                                  Header: TBitMapInfoHeader;
                                  Colors: packed Array[ 0 .. 255 ] of TRGBQuad
                                 {$EndIf}
                                End;
      Logical_Palette_Information_Type = packed Record
                                           Version: Word;
                                           Number: Word;
                                          {$IfDef SpeedPascal}
                                           Colors: packed Array[ 0 .. 255 ] of PaletteEntry;
                                          {$Else}
                                           Colors: packed Array[ 0 .. 255 ] of TPaletteEntry;
                                          {$EndIf}
                                         End;
     {$EndIf} {Win}

     { Defines the register record form used to update the palette }
      Color_Register_Type = packed Record
                              Red,
                              Green,
                              Blue: Byte;
                            End;

     { Defines the virtual palette }
      Color_Register_Array_Type = packed Array[ 0 .. 256 ] of Color_Register_Type;

   Var
     { Holds the pointer to the virtual screen buffer.  Not the real screen. }
      Screen_Buffer,

     { Holds a pointer to the DIVE information }
      DIVEPalette_Pointer: Pointer;

     { Holds the pointer to the real video screen(s) }
      Real_Screen: packed Array[ 0 .. Extra_End ] of Pointer;

     { Holds DIVE pointer location values }
      DIVE_Pointer_X,
      DIVE_Pointer_Y,

     { Holds the size of the screen window. }
      Screen_Window_Size,

     { Defines the size of the screen buffer. }
      Screen_Buffer_Size,

     { Holds the handle of the DIVE window }
      DIVE_Window_Handle,

     { Holds the buffer size of the virtual screen }
      Last_Screen_Buffer_Size: LongInt;

     { Used by the dive supervisor thread }
      DIVE_Supervisor_ID: Thread_Handle_Type;

     { Tells the DIVE thread that the DIVE system is running }
      DIVE_Running,

     { Tells the system that the screen is ready }
      Screen_Started,

     { Signals to the system to suspend buffer flushes }
      Buffer_Suspend,

     { This tells the DIVE supervisor to stop }
      Supervisor_Stop,

     { Used by the thread supervisors }
      DIVE_Thread_Status,

     { Used to signal the main service thread has started }
      DIVE_Buffer_Thread_Started: Signal_Semaphore_Type;

     { Holds the virtual screen palette }
      Screen_Palette: Color_Register_Array_Type;

     { Holds the last mode changed by the code }
      Current_Mode: Video_Mode_Info_Type;

     { Used to store the last buffer change try }
      Last_Buffer_Try: Buffer_Information_Type;

     { Holds the DIVE palette information }
      DIVEPalette: System_Palette_Type;

     {$IfDef OS2}
     { Holds the pointer for the DIVE instance }
      DIVE_Instance: HDIVE;
     {$EndIf}

     {$IfDef WindowsAll}

     { DirectDraw object }
      DirectDraw_System: IDirectDraw4;

     { DirectDraw primary surface }
      DirectDraw_MainBuffer: IDirectDrawSurface4;

     { DirectDraw back surface }
      DirectDraw_BackBuffer: IDirectDrawSurface4;

     { DirectDraw clipper structure }
      DirectDraw_Clipper: IDirectDrawClipper;

     { Defines the dimensions of the backbuffer }
      DirectDraw_BackBuffer_Width,
      DirectDraw_BackBuffer_Height: LongInt;

     { Defines the supported hardware features }
      Hardware_3d,
      Hardware_AGP,
      Hardware_None,
      Hardware_Blits,
      Hardware_ColorFills,
      Hardware_BankSwitched,
      Hardware_Stretch_Blits,
      Hardware_Asynchronous_Blits,
      Hardware_ColorConversion_Blit: Boolean;

      Window_Active,

     { Signals to use the direct draw system }
      Use_DirectDraw,

     { Signals to use direct-draw in fullscreen }
      DirectDraw_FullScreen: Boolean;
     {$EndIf} {Win}

     { Keeps track of the total amount of video banks used }
      Total_Banks: Word;

     { Holds scroll wheel values }
      DIVE_HWheel,
      DIVE_VWheel: Integer;

     { This is altered if the mouse status changed }
      Mouse_Change: Boolean;

     { This signals to the system that DIVE is to be tried }
      Use_DIVE,

     { Defines if the process is in the foreground or background }
      ForeGround,

     { Holds DIVE pointer button values }
      DIVE_Button1,
      DIVE_Button2,
      DIVE_Button3,

     { Signals the use of the palatte in the program }
      Use_Palette,

     { This defines if the system is in graphic mode but also is used to
       prevent the restoration thread from trying to update the screen when
       the program first starts }
      Graphic_Mode,

     { Used to alternate the palette mechanism }
      DIVE_Explicit: Boolean;

(***************************************

  Function: Set color registers.

    This function sets the requested
    color registers for the VGA system.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Set_Color_Registers( Start_Color: Word ): LongInt;

(***************************************

  Procedure:  Do selector conversion.

    This procedure does the translation
    of the given selectors to 32 bit
    addresses.

***************************************)

    Procedure Do_Selector_Conversions( Buffer_Information: Buffer_Information_Type );

(***************************************

  Function:  My video get mode.

    This function gets the video mode
    information from the operating
    system.  It returns true if success-
    ful, otherwise false.

***************************************)

    Function My_Video_Get_Mode( Var Mode_Information: Video_Mode_Info_Type ): Boolean;

(***************************************

  Function:  My video set mode.

    This function tries to set the
    system's video mode.  It returns
    true if successful, otherwise false.

***************************************)

    Function My_Video_Set_Mode( Var Mode_Information: Video_Mode_Info_Type ): Boolean;

(***************************************

  Function:  Get screen buffer.

    This function gets the screen buffer
    information from the system and
    allocates a program video buffer.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Get_Screen_Buffer( Var Buffer_Information: Buffer_Information_Type ): LongInt;

(***************************************

  Procedure:  Drop screen buffer.

    This procedure disposes of the
    memory used by the screen buffer.

***************************************)

    Procedure Drop_Screen_Buffer;

(***************************************

  Procedure:  Do screen.

    This procedure attempts to write out
    the screen onto the display memory.

***************************************)

    Procedure Do_Screen( Var Buffer; Screen_Buffer_Size: LongInt; Window_Size: LongInt );

(***************************************

  Procedure:  Translate palette buffer.

    This function translates the buffer
    for setting the system.

***************************************)

    Procedure Translate_Palette_Buffer( Do_Explicit: Boolean );

(***************************************

  Function:  DIVE supervisor.

    This function has the task of
    ensuring that the video procedure is
    running properly.  It periodically
    sends a message to the video
    procedure and waits for the answer.
    If the answer fails to come in a
    certain time, this procedure shuts
    down the whole program.  This
    technique proved very useful for
    debugging purposes, plus it's
    reliable enough for use in a
    finished application.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function DIVE_Supervisor( P: Pointer ): LongInt;

(***************************************

  Function:  Put color register value.

    This function attempts to put the
    given data in the VGA palette over-
    riding the default value.  It
    returns zero if successful. other-
    wise an error code.

***************************************)

    Function Put_Color_Register_Value( My_Index, Red, Blue, Green: Byte ): LongInt;

(***************************************

  Function:  Put color registers.

    This function attempts to put the
    given data in the VGA palette.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Put_Color_Registers( Start_Color: Byte; Var Data ): LongInt;

(***************************************

  Procedure:  Get color register value.

    This procedure returns the basic
    color components for the given
    palette color.

***************************************)

    Procedure Get_Color_Register_Value( Color: Byte; Var Red, Blue, Green: Byte );

(***************************************

  Procedure:  Get pointer information.

    This procedure returns the current
    values for the on screen pointer.

***************************************)

    Procedure Get_Pointer_Information( Var X, Y: Word; Var Button1, Button2, Button3: Boolean;
                                       Var HWheel, VWheel: Integer );

(***************************************

  Procedure:  Suspend buffer write.

    This procedure suspends buffer
    writes to the screen for an undeter-
    mined amount of time.

***************************************)

    Procedure Suspend_Buffer_Write;

(***************************************

  Procedure:  Resume buffer write.

    This procedure eleminates the buffer
    suspension created by
    Suspend_Buffer_Write.

***************************************)

    Procedure Resume_Buffer_Write;

(***************************************

  Procedure:  Drop Direct Draw.

    This routine stops the direct-draw
    system and resets the video mode.
   { Windows platform only }

***************************************)

    Procedure Drop_DirectDraw;

(***************************************

  Function:  Ex Char ? from MP.

    These two functions are defined here
    because for some strange reason,
    Free Pascal doesn't include them.
    They derive the characters from the
    message.

***************************************)

    Function Ex_Char1FromMP( The_Message: LongInt ): Char;

    Function Ex_Char2FromMP( The_Message: LongInt ): Char;

(***************************************

  Function:  Internal name window.

    This routine sets the window name.

***************************************)

    Procedure Internal_Name_Window( New_Title, New_Name: String );

{----------------------------------------------------------------------------}

  Implementation

   { Used to generate faster alternative code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Used to generate additional code that writes a trace file }
    {$UnDef Trace}
    {$Define noTrace}

   { Used to generate additional tracing code }
    {$UnDef Trace2}
    {$Define noTrace2}

   { Used to generate thread tracing code }
    {$UnDef ThreadTrace}
    {$Define noThreadTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MemLock,
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      PmGpi,
      BseDOS,
     {$EndIf} {SP}
      OS2Def,
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
     {$IfDef SpeedPascal}
      WinBase,
     {$EndIf} {SP}
     {$EndIf} {Win}
     {$IfDef Linux}
      X_Lib,
      LnXStart,
      LinuxAPI,
     {$EndIf} {Lnx}
     {$IfDef Trace}
      Trace,
      StrngUtl,
     {$Else}
     {$IfDef ThreadTrace}
      Trace,
      StrngUtl,
     {$EndIf} {ThrdTrace}
     {$EndIf} {Trace}
      PPTCrt;

    Const
     { Defines the maximum amount of sleep intervals to accept }
      Supervisor_Sleep_Max = 30;

     { Defines the supervisor thread sleep interval }
      Supervisor_Sleep_Time = 1000;  { 1000=1 second }

     { Extra error codes }
      Unsupported = 1001;

    Type
     { Defines the internal FCCFormat system }
      DIVEPalette_Override = packed Record
                               Blue,
                               Green,
                               Red,
                               Extra: Byte;
                             End;

    Var
     { This holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}
{$IfDef SpeedPascal}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Flat to Sel.

    This procedure converts a flat 32
    bit address into a selector 16 bit
    segment and 16 bit offset address.

***************************************)

    Procedure FlatToSel( Var Flat_Pointer: Pointer );
      Assembler;
      Asm
        Mov EDi, Flat_Pointer
        Mov Ax, [ EDi + 2 ]
        ShL Ax, 3
        Add Ax, 7
        Mov [ EDi + 2 ], Ax
      End;

{----------------------------------------------------------------------------}
{$EndIf} {SP}
{----------------------------------------------------------------------------}

(***************************************

  Function: Set color registers.

    As previously defined.

***************************************)

    Function Set_Color_Registers( Start_Color: Word ): LongInt;
      Const
        Title = 'Set_Color_Registers';
      Var
       {$IfDef Linux}
        My_Result: LongInt;
       {$EndIF} {Lnx}
       {$IfDef OS2}
        My_Result: LongInt;
        Data: VioColorReg;
        Tries: Integer;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        ActiveWindow: HWnd;
        ScreenDC: HDC;
        PalHan: HPalette;
        PalInfo: Logical_Palette_Information_Type;
        Colors: Word;
       {$IfDef SpeedPascal}
        My_PalInfo: LogPalette absolute PalInfo;
       {$Else}
        My_PalInfo: TLogPalette absolute PalInfo;
       {$EndIf} {SP}
       {$EndIf} {Win}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
        My_Result := 0;
        Set_Color_Registers := My_Result;
       {$EndIf} {Lnx}

       {$IfDef OS2}
       { Set up the call record }
        Data.CB := SizeOf( VioColorReg );
       {$IfDef SpeedPascal}
        Data.AType := 3;
       {$Else}
        Data.rType := 3;
       {$EndIf} {SP}
        Data.FirstColorReg := Start_Color;
        Data.NumColorRegs := 256 - Start_Color;
       {$IfDef FreePascal}
        Data.ColorRegAddr := Addr( Screen_Palette[ Start_Color ] );
        Data.ColorRegAddr := Pointer( FlatToSel( Data.ColorRegAddr ) );
       {$Else}
        Data.ColorRegAddr := Addr( Screen_Palette[ Start_Color ] );
        FlatToSel( Data.ColorRegAddr );
       {$EndIf} {FP}
       { Attempt to change the VGA color registers }
        Tries := Maximum_Tries;
        Repeat
          My_Result := VioSetState( Data, 0 );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': VioSetState result is', My_Result );
         {$EndIf}
          Dec( Tries );
        Until ( Tries < 0 ) or ( My_Result = 0 );
        Use_Palette := True;
       { Set the return code }
        Set_Color_Registers := My_Result;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        PalInfo.Version := $300;
        PalInfo.Number := 256 - Start_Color;
        Colors := 0;
        While Colors < PalInfo.Number do
          Begin
            With PalInfo.Colors[ Colors ], Screen_Palette[ Start_Color ] do
              Begin
                PeRed := Red;
                PeBlue := Blue;
                PeGreen := Green;
                PeFlags := Pc_Reserved;
              End;
            Inc( Colors );
            Inc( Start_Color );
          End;
        PalHan := CreatePalette( My_PalInfo );
        ActiveWindow := GetActiveWindow;
        ScreenDC := GetDC( ActiveWindow );
        SelectPalette( ScreenDC, PalHan, False );
        RealizePalette( ScreenDC );
        DeleteObject( PalHan );
       { Set the return code }
        Set_Color_Registers := 0;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert selector to pointer.

    This function converts a word
    selector to a 32 bit pointer.

***************************************)

    Function Convert_Selector_To_Pointer( Selector: Word ): Pointer;
      Const
        Title = 'Convert_Selector_To_Pointer';
      Var
        Hold: Pointer;
        Screen_Long: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting with', Selector );
       {$EndIf}

       {$IfDef OS2}
       {$IfDef FreePascal}
        Hold := Pointer( Selector shl 16 );
        Hold := SelToFlat( TFarPtr( Hold ) );
       {$Else}
        Screen_Long := Selector;
        Hold := Pointer( Screen_Long shl 16 );
        SelToFlat( Hold );
       {$EndIf} {FP}
       {$Else}
        Hold := Nil;
       {$EndIf} {OS/2}

       { Set the return value }
        Convert_Selector_To_Pointer := Hold;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', LongInt( Hold ) );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Do selector conversions.

    As previously defined.

***************************************)

    Procedure Do_Selector_Conversions( Buffer_Information: Buffer_Information_Type );
      Const
        Title = 'Do_Selector_Conversions';
      Var
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
       {$IfDef Trace}
       {$IfDef SpeedPascal}
        TWriteLnInt( Trace_File, Title + ': Converting', Buffer_Information.Core.aSel );
       {$Else}
        TWriteLnInt( Trace_File, Title + ': Converting', Buffer_Information.Core.Sel );
       {$EndIf} {SP}
       {$EndIf} {Trace}
       {$IfDef SpeedPascal}
        Real_Screen[ 0 ] := Convert_Selector_To_Pointer( Buffer_Information.Core.aSel );
       {$Else}
        Real_Screen[ 0 ] := Convert_Selector_To_Pointer( Buffer_Information.Core.Sel );
       {$EndIf}
        Total_Banks := 1;
        Count := 1;
        While ( Count <= Extra_End ) and ( Buffer_Information.Extra[ Count ] <> 0 ) do
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': Converted', Buffer_Information.Extra[ Count ] );
           {$EndIf}
            Real_Screen[ Count ] := Convert_Selector_To_Pointer( Buffer_Information.Extra[ Count ] );
{altered}
            { Real_Screen[ Count ] := Real_Screen[ 0 ]; }
{altered}
            Inc( Total_Banks );
            Inc( Count )
          End;
       {$EndIf} {OS/2}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  My video get mode.

    As previously defined.

***************************************)

    Function My_Video_Get_Mode( Var Mode_Information: Video_Mode_Info_Type ): Boolean;
      Const
        Title = 'My_Video_Get_Mode';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
        Okay := Video_Get_Mode( Mode_Information );
        If Okay
          then
            Graphic_Mode := ( Mode_Information.Type_Mask and $2 ) <> 0;
       {$Else}
        Okay := False;
       {$EndIf}

       { Set the return value }
        My_Video_Get_Mode := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  My video set mode.

    As previously defined.

***************************************)

    Function My_Video_Set_Mode( Var Mode_Information: Video_Mode_Info_Type ): Boolean;
      Const
        Title = 'My_Video_Set_Mode';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
        Okay := Video_Set_Mode( Mode_Information );
        If Okay
          then
            Begin
              Graphic_Mode := ( Mode_Information.Type_Mask and $2 ) <> 0;
              Current_Mode := Mode_Information;
            End;
       {$Else}
        Okay := False;
       {$EndIf}

       { Set the return value }
        My_Video_Set_Mode := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get screen buffer.

    As previously defined.

***************************************)

    Function Get_Screen_Buffer( Var Buffer_Information: Buffer_Information_Type ): LongInt;
      Const
        Title = 'Get_Screen_Buffer';
      Var
        My_Result: LongInt;
        Tries: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
       {$IfDef Trace}
        FillChar( Buffer_Information.Extra, SizeOf( Buffer_Information.Extra ), #0 );
       {$EndIf}
        My_Result := 0;
        If Screen_Buffer <> Nil
          then
            Begin
              FreeMem_Lock( Screen_Buffer, Last_Screen_Buffer_Size );
              Screen_Buffer := Nil;
              Last_Screen_Buffer_Size := 0;
            End;
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, Title + ': starting attempt to allocate screen buffer of size:', Screen_Buffer_Size );
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
              Last_Screen_Buffer_Size := Screen_Buffer_Size;
              If PPT_MaxAvail < Last_Screen_Buffer_Size
                then
                  Screen_Buffer := Nil
                else
                  GetMem_Lock( Screen_Buffer, Last_Screen_Buffer_Size );
             {$IfDef SpeedPascal}
              Buffer_Information.Core.aSel := 0;
             {$Else}
              Buffer_Information.Core.Sel := 0;
             {$EndIf} {SP}
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, Title + ': Screen_Buffer result is', LongInt( Screen_Buffer ) );
              With Buffer_Information do
                Begin
                  TWriteLn( Trace_File, Title + ': Calling VioGetPhysBuf with...' );
                  TWriteLnInt( Trace_File, Title + ':  Display Buffer Address:', LongInt( Core.PBuf ) );
                  TWriteLnInt( Trace_File, Title + ':  Display Buffer Length:', LongInt( Core.CB ) );
                End;
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
              Screen_Window_Size := Buffer_Information.Core.CB;
              Tries := Maximum_Tries;
              Repeat
               {$IfNDef FreePascal}
                My_Result := VioGetPhysBuf( Buffer_Information.Core, 0 );
               {$Else}
                My_Result := VioGetPhysBuf( TVioPhysBuf( Buffer_Information.Core ), 0 );
               {$EndIf} {FP}
                Dec( Tries );
              Until ( Tries < 0 ) or ( My_Result = 0 );
              Last_Buffer_Try := Buffer_Information;
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, Title + ': VioGetPhysBuf result is', My_Result );
              With Buffer_Information do
                Begin
                  TWriteLnInt( Trace_File, Title + ':  Display Buffer Address:', LongInt( Core.PBuf ) );
                  TWriteLnInt( Trace_File, Title + ':  Display Buffer Length:', LongInt( Core.CB ) );
                 {$IfDef SpeedPascal}
                  TWriteLnInt( Trace_File, Title + ':  Display Buffer Selector[0]:', Core.ASel );
                 {$Else}
                  TWriteLnInt( Trace_File, Title + ':  Display Buffer Selector[0]:', Core.Sel );
                 {$EndIf} {SP}
                  Tries := Extra_Start;
                  While ( Tries <= Extra_End ) and ( Extra[ Tries ] <> 0 ) do
                    Begin
                      TWriteLnInt( Trace_File, Title + ':  Display Buffer Selector[' +
                                   ToStr( Tries ) + ']:', Extra[ Tries ] );
                      Inc( Tries );
                    End;
                End;
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
            End;
        If My_Result = 0
          then
            Begin
              Do_Selector_Conversions( Buffer_Information );
              ForeGround := True;
              If Screen_Buffer = Nil
                then
                  My_Result := Invalid_Pointer;
            End;
       { Set the return value }
        Get_Screen_Buffer := My_Result;
       {$Else}
        My_Result := 0;
        Last_Screen_Buffer_Size := 0;
        Screen_Window_Size := 0;
       { Set the return value }
        Get_Screen_Buffer := Unsupported;
       {$EndIf} {OS/2}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Drop screen buffer.

    As previously defined.

***************************************)

    Procedure Drop_Screen_Buffer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Drop_Screen_Buffer starting' );
       {$EndIf}

       {$IfDef OS2}
        If ( Screen_Buffer <> Nil ) and ( Last_Screen_Buffer_Size > 0 )
          then
            Begin
              FreeMem_Lock( Screen_Buffer, Last_Screen_Buffer_Size );
              Screen_Buffer := Nil;
              Last_Screen_Buffer_Size := 0;
            End;
       {$Else}
        Last_Screen_Buffer_Size := 0;
        Screen_Window_Size := 0;
       {$EndIf}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Drop_Screen_Buffer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Do screen.

    As previously defined.

***************************************)

    Procedure Do_Screen( Var Buffer; Screen_Buffer_Size: LongInt; Window_Size: LongInt );
      Var
        Internal_Buffer: packed Array[ 0 .. 400000000 ] of Byte absolute Buffer;
        Buffer_Where,
        Current_Buffer_Write: LongInt;
        Screen_Bank: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Do_Screen starting' );
        TWriteLnInt( Trace_File, 'Do_Screen: Screen_Buffer_Size is', Screen_Buffer_Size );
        TWriteLnInt( Trace_File, 'Do_Screen: Window_Size is', Window_Size );
       {$EndIf}
        Screen_Bank := 0;
        Buffer_Where := 0;
        Window_Size := 65535;
        Repeat
          If Screen_Buffer_Size >= Window_Size
            then
              Current_Buffer_Write := Window_Size
            else
              Current_Buffer_Write := Screen_Buffer_Size;
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, 'Do_Screen: Starting Pass number ' + ToStr( Screen_Bank ) +
                       ' with block size of', Current_Buffer_Write );
          TWriteLnInt( Trace_File, 'Do_Screen:  Buffer_Location :=', Buffer_Where );
          TWriteLnInt( Trace_File, 'Do_Screen:  Real_Screen :=', LongInt( Real_Screen[ 0 ] ) );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
          Move( Internal_Buffer[ Buffer_Where ], Real_Screen[ 0 ]^, Current_Buffer_Write );
          Dec( Screen_Buffer_Size, Current_Buffer_Write );
          Inc( Buffer_Where, Current_Buffer_Write );
          Inc( Screen_Bank );
        Until ( Screen_Bank >= Total_Banks ) or ( Screen_Buffer_Size <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Do_Screen finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Translate palette buffer.

    As previously defined.

***************************************)

    Procedure Translate_Palette_Buffer( Do_Explicit: Boolean );
      Const
        Title = 'Translate_Palette_Buffer';
      Var
       {$IfDef Linux}
        My_Color: TXColor;
        My_ColorMap: TColorMap;
        Hold,
        My_Result: LongInt;
       {$EndIf}
        Indexer: LongInt;
        Value: Byte;
      Begin
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}

       {$IfDef Linux}
        My_ColorMap := XDefaultColormap( The_X_Display, The_X_Screen );
        FillChar( My_Color, SizeOf( My_Color ), #0 );
        Indexer := 0;
        While Indexer <= 255 do
          Begin
            With Screen_Palette[ Indexer ] do
              Begin
                Hold := Red;
                My_Color.Red := Hold shl 10;
                Hold := Blue;
                My_Color.Blue := Hold shl 10;
                Hold := Green;
                My_Color.Green := Hold shl 10;
              End;
            My_Color.Flags := DoRed or DoBlue or DoGreen;
            My_Result := XAllocColor( The_X_Display, My_ColorMap, @My_Color );
            DIVEPalette[ Indexer ] := My_Color.Pixel;
            Inc( Indexer );
          End;
       {$EndIf} {Lnx}

       {$IfDef OS2}
        If Do_Explicit
          then
            Value := PC_Explicit
          else
            Value := 0;
        For Indexer := 0 to 15 do
          With Screen_Palette[ Indexer ] do
            Begin
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Red := ( Red shl 2 ) and $FF;
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Blue := ( Blue shl 2 ) and $FF;
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Green := ( Green shl 2 ) and $FF;
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Extra := Value;
            End;
        For Indexer := 16 to 255 do
          With Screen_Palette[ Indexer ] do
            Begin
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Red := ( Red shl 2 ) and $FF;
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Blue := ( Blue shl 2 ) and $FF;
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Green := ( Green shl 2 ) and $FF;
              DIVEPalette_Override( DIVEPalette[ Indexer ] ).Extra := PC_Reserved;
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        If Do_Explicit
          then
            Value := PC_Explicit
          else
            Value := 0;
        For Indexer := 0 to 15 do
          With DivePalette[ Indexer ], Screen_Palette[ Indexer ] do
            Begin
              PeRed := ( Red shl 2 ) and $FF;
              PeBlue := ( Blue shl 2 ) and $FF;
              PeGreen := ( Green shl 2 ) and $FF;
              PeFlags := Value;
            End;
        For Indexer := 16 to 255 do
          With DivePalette[ Indexer ], Screen_Palette[ Indexer ] do
            Begin
              PeRed := ( Red shl 2 ) and $FF;
              PeBlue := ( Blue shl 2 ) and $FF;
              PeGreen := ( Green shl 2 ) and $FF;
              PeFlags := PC_Reserved;
            End;
       {$EndIf} {Win}

       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Suervisor problem.

    This procedure gets called when the
    supervisor doens't get any response.
    This works exceptionally well in
    OS/2 as a means to regain control if
    the input queue backs up for any
    reason.

***************************************)

    Procedure Supervisor_Problem;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
        Sound( 1000, 1000 );
       {$IfDef OS2}
        RunError( TimeOut_Error );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  DIVE supervisor.

    As previously defined.

***************************************)

    Function DIVE_Supervisor( P: Pointer ): LongInt;
      Const
        Title = 'DIVE_Supervisor';
      Var
        My_Result,
        Wait_Count,
        Stop_Result,
        Status_Result,
        My_Error_Code: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
       {$IfDef Linux}
        New_Event: TXEvent;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'Supervisor' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'DIVESupr.Txt', Title + ' starting' );
       {$EndIf}
       { Set default return code }
        DIVE_Supervisor := 0;
       { Set the thread priority to higher level }
        My_Error_Code := Change_Thread_Priority( DIVE_Supervisor_ID, High, 127 );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef ThreadTrace}
              TWriteLnInt( My_Trace_File, 'Change_Thread_Priority error', My_Error_Code );
             {$EndIf}
             { This error isn't important enough to stop the supervisor thread }
              My_Error_Code := 0;
            End;
       { Wait until the thread we're supervising is operational }
        My_Error_Code := Wait_Signal_Semaphore( DIVE_Buffer_Thread_Started );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef ThreadTrace}
              TWriteLnInt( My_Trace_File, 'Wait_Signal_Semaphore( DIVE_BUffer_Thread_Started ) error', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': Wait_Signal_Semaphore( ) error', My_Error_Code );
             {$EndIf}
              DIVE_Supervisor := My_Error_Code;
              Exit;
            End;

       {$IfDef Linux}
        Repeat
         { Reset the dive signal }
          My_Error_Code := Post_Signal_Semaphore( DIVE_Thread_Status );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( My_Trace_File, 'Post_Signal_Semaphore( DIVE_Thread_Status ) error', My_Error_Code );
               {$EndIf}
              End;
         { Send a wake up call to the window thread }
          If DIVE_Window_Handle <> 0
            then
              Begin
               { We're going to use a update window call }
               {$IfDef ThreadTrace}
                TWriteLn( My_Trace_File, '--- Sending wake up call to the X-Window' );
               {$EndIf}
                FillChar( New_Event, SizeOf( New_Event ), #0 );
               { We're telling the system that an expose occured, but this is on a rectangle of no size }
                With New_Event.XExpose do
                  Begin
                    _Type := Expose;
                    Serial := 0;
                    Send_Event := True;
                    Display := The_X_Display;
                    Window := DIVE_Window_Handle;
                    X := 0;
                    Y := 0;
                    Width := 0;
                    Height := 0;
                    Count := 0;
                  End;
                My_Error_Code := XSendEvent( The_X_Display, DIVE_Window_Handle, False, ExposureMask, @New_Event );
               {$IfDef ThreadTrace}
                If My_Error_Code = 0
                  then
                    TWriteLn( My_Trace_File, '--- XSendEvent failure' );
               {$EndIf}
               { This extra call makes the update immediate }
                My_Error_Code := XFlush( The_X_Display );
               {$IfDef ThreadTrace}
                If My_Error_Code = 0
                  then
                    TWriteLn( My_Trace_File, '--- XFlush failure' );
               {$EndIf}
              End;
         {$IfDef ThreadTrace}
          TWriteLn( My_Trace_File, '--- Checking Thread / Starting inner loop' );
         {$EndIf}
          Wait_Count := Supervisor_Sleep_Max;
          Repeat
           My_Error_Code := Sleep( 1 ); {Sleep for a full second }
           {$IfDef ThreadTrace}
            If My_Error_Code <> 0
              then
                TWriteLnInt( My_Trace_File, 'Sleep error', My_Error_Code );
           {$EndIf}
            Dec( Wait_Count );
            Stop_Result := Check_Signal_Semaphore( Supervisor_Stop );
            Status_Result := Check_Signal_Semaphore( DIVE_Thread_Status );
          Until ( Wait_Count < 0 ) or ( Status_Result <> 0 ) or ( Stop_Result = 0 );
         {$IfDef ThreadTrace}
          If Wait_Count < 0
            then
              TWriteLn( My_Trace_File, '--- Loop timed out' )
            else
              If Stop_Result = 0
                then
                  TWriteLn( My_Trace_File, '--- Loop stopped due to Supervisor_Stop signal' )
                else
                  If Status_Result <> 0
                    then
                      TWriteLn( My_Trace_File, '--- Thread test successful' )
                    else
                      TWriteLnInt( My_Trace_File, '--- Status_Result is', Status_Result );
         {$EndIf}
          Stop_Result := Check_Signal_Semaphore( Supervisor_Stop );
          Status_Result := Check_Signal_Semaphore( DIVE_Thread_Status );
        Until ( Status_Result = 0 ) or ( My_Error_Code <> 0 ) or ( Stop_Result = 0 );
       {$EndIf} {Lnx}

       {$IfDef OS2}
        Repeat
          My_Error_Code := Post_Signal_Semaphore( DIVE_Thread_Status );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( My_Trace_File, 'Post_Signal_Semaphore( DIVE_Thread_Status ) error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBufC.'+ Title + ': Post_Signal_Semaphore( ) error', My_Error_Code );
               {$EndIf}
              End;
         {$IfDef FreePascal}
          WinPostMsg( DIVE_Window_Handle, WM_Wake, Nil, Nil );
         {$Else}
          WinPostMsg( DIVE_Window_Handle, WM_Wake, 0, 0 );
         {$EndIf} {FP}
         {$IfDef ThreadTrace}
          TWriteLn( My_Trace_File, ' * Checking thread' );
         {$EndIf}
          Wait_Count := Supervisor_Sleep_Max;
          Repeat
           {$IfNDef FreePascal}
            My_Error_Code := DosSleep( Supervisor_Sleep_Time );
           {$Else}
            DosSleep( Supervisor_Sleep_Time );
            My_Error_Code := 0;
           {$EndIf} {FP}
            Dec( Wait_Count );
            Stop_Result := Check_Signal_Semaphore( Supervisor_Stop );
            Status_Result := Check_Signal_Semaphore( DIVE_Thread_Status );
          Until ( Wait_Count < 0 ) or ( My_Error_Code <> 0 ) or ( Status_Result <> 0 ) or ( Stop_Result = 0 );
         {$IfDef ThreadTrace}
          My_Result := DOSBeep( 100, 5 );
          TWriteLn( My_Trace_File, ' * Thread test successful' );
         {$EndIf}
          Stop_Result := Check_Signal_Semaphore( Supervisor_Stop );
          Status_Result := Check_Signal_Semaphore( DIVE_Thread_Status );
        Until ( Status_Result = 0 ) or ( My_Error_Code <> 0 ) or ( Stop_Result = 0 );
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        Repeat
          My_Error_Code := Post_Signal_Semaphore( DIVE_Thread_Status );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( My_Trace_File, 'Post_Signal_Semaphore( DIVE_Thread_Status ) error', My_Error_Code );
               {$EndIf}
              End;
          PostMessage( DIVE_Window_Handle, WM_Wake, 0, 0 );
         {$IfDef ThreadTrace}
          TWriteLn( My_Trace_File, ' * Checking thread' );
         {$EndIf}
          Wait_Count := Supervisor_Sleep_Max;
          Repeat
            Sleep( Supervisor_Sleep_Time );
            Dec( Wait_Count );
            Stop_Result := Check_Signal_Semaphore( Supervisor_Stop );
            Status_Result := Check_Signal_Semaphore( Dive_Thread_Status );
          Until ( Wait_Count < 0 ) or ( Status_Result <> 0 ) or ( Stop_Result = 0 );
         {$IfDef ThreadTrace}
          TWriteLn( My_Trace_File, ' * Thread test successful' );
         {$EndIf}
          Stop_Result := Check_Signal_Semaphore( Supervisor_Stop );
          Status_Result := Check_Signal_Semaphore( DIVE_Thread_Status );
        Until ( Status_Result = 0 ) or ( Stop_Result = 0 );
       {$EndIf} {Win}

        If Stop_Result <> 0
          then
            Begin
             {$IfDef ThreadTrace}
              TWriteLnInt( My_Trace_File, Title + ' stopping, no response', Stop_Result );
             {$EndIf}
             { Call Supervisor problem to handle the status }
              SuperVisor_Problem;
              My_Error_Code := TimeOut_Error;
            End
          else
            Begin
              My_Error_Code := Reset_Signal_Semaphore( Supervisor_Stop );
              If My_Error_Code <> 0
                then
                  Begin
                   {$IfDef ThreadTrace}
                   TWriteLnInt( My_Trace_File, ': Reset_Signal_Semaphore( Supervisor_Stop ) error', My_Error_Code );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBufC.' + Title + ': Reset_Signal_Semaphore( ) error', My_Error_Code );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        DIVE_Supervisor := My_Error_Code;
       {$IfDef ThreadTrace}
        TDone( My_Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Put color register value.

    As previously defined.

***************************************)

    Function Put_Color_Register_Value( My_Index, Red, Blue, Green: Byte ): LongInt;
      Const
        Title = 'Put_Color_Register_Value';
      Var
        My_Result,
        Check_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Here we make a copy of all the palette changes }
        Screen_Palette[ My_Index ].Red := Red;
        Screen_Palette[ My_Index ].Blue := Blue;
        Screen_Palette[ My_Index ].Green := Green;
       { Check to see which system we're using }
        If Use_DIVE
          then
            Begin
              Translate_Palette_Buffer( DIVE_Explicit );

             {$IfDef Linux}
              My_Result := 0;
             { Check if the system is active }
              Check_Result := Check_Signal_Semaphore( DIVE_Running );
              Put_Color_Register_Value := My_Result;
             {$Else}
             {$IfDef OS2}
             { Set DIVE Palette }
              My_Result := DIVESetSourcePalette( DIVE_Instance, 0, 256, DIVEPalette_Pointer );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DIVESetSourcePalette error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBufC.' + Title + ': DIVESetSourcePalette error', My_Result );
                   {$EndIf}
                  End;
             { If the DIVE system is active }
              Check_Result := Check_Signal_Semaphore( DIVE_Running );
              If Check_Result = 0
                then
                  Begin
                   { Notify system of palette changes }
                   {$IfDef FreePascal}
                    WinPostMsg( DIVE_Window_Handle, WM_RealizePalette, Nil, Nil );
                   {$Else}
                    WinPostMsg( DIVE_Window_Handle, WM_RealizePalette, 0, 0 );
                   {$EndIf} {FP}
                   { Force window to redraw itself }
                    WinInvalidateRect( DIVE_Window_Handle, Nil, True );
                    WinUpdateWindow( DIVE_Window_Handle );
                  End;
              Put_Color_Register_Value := My_Result;
             { Sleep the system for the other threads to work }
              DOSSleep( 0 );
             {$Else}
             {$IfDef WindowsAll}
              My_Result := 0;
             { If the DIVE system is active }
              Check_Result := Check_Signal_Semaphore( DIVE_Running );
              If Check_Result = 0
                then
                  Begin
                   { Notify system of palette changes }
                    PostMessage( DIVE_Window_Handle, WM_QueryNewPalette, 0, 0 );
                   { Give system time to change palette }
                    Sleep( 10 );
                   { Set up the window for refresh }
                    InvalidateRect( DIVE_Window_Handle, Nil, False );
                   { Refresh the window }
                    UpdateWindow( DIVE_Window_Handle );
                  End;
              Put_Color_Register_Value := My_Result;
             {$Else}
              Unfinished.
             {$EndIf} {Win}
             {$EndIf} {OS/2}
             {$EndIf} {Lnx}

            End
          else
            Begin
             { Hand the new palette to the system }
              Put_Color_Register_Value := Set_Color_Registers( My_Index );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Put color registers.

    As previously defined.

***************************************)

    Function Put_Color_Registers( Start_Color: Byte; Var Data ): LongInt;
      Const
        Title = 'Put_Color_Registers';
      Var
        My_Result,
        Check_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Here we make a copy of all the palette changes }
        Move( Data, Screen_Palette[ Start_Color ], ( 256 - Start_Color ) * SizeOf( Color_Register_Type ) );
       { Check to see which system we're using }
        If Use_DIVE
          then
            Begin
             { Translate palette to DIVE formatp }
              Translate_Palette_Buffer( DIVE_Explicit );

             {$IfDef Linux}
              My_Result := 0;
             { Set the return code }
              Put_Color_Registers := My_Result;
             {$Else}
             {$IfDef OS2}
             { Set DIVE Palette }
              My_Result := DIVESetSourcePalette( DIVE_Instance, 0, 256, DIVEPalette_Pointer );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DIVESetSourcePalette error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBufC.' + Title + ': DIVESetSourcePalette error', My_Result );
                   {$EndIf}
                  End;
             { If the DIVE system is active }
              Check_Result := Check_Signal_Semaphore( DIVE_Running );
              If Check_Result = 0
                then
                  Begin
                   { Notify system of palette changes }
                   {$IfDef FreePascal}
                    WinPostMsg( DIVE_Window_Handle, WM_RealizePalette, Nil, Nil );
                   {$Else}
                    WinPostMsg( DIVE_Window_Handle, WM_RealizePalette, 0, 0 );
                   {$EndIf} {FP}
                   { Force window to redraw itself }
                    WinInvalidateRect( DIVE_Window_Handle, Nil, True );
                    WinUpdateWindow( DIVE_Window_Handle );
                  End;
             { Set the return code }
              Put_Color_Registers := My_Result;
             { Sleep the system for the other threads to work }
              DOSSleep( 0 );
             {$Else}
             {$IfDef WindowsAll}
              My_Result := 0;
             { If the DIVE system is active }
              Check_Result := Check_Signal_Semaphore( DIVE_Running );
              If Check_Result = 0
                then
                  Begin
                   { Notify system of palette changes }
                    PostMessage( DIVE_Window_Handle, WM_QueryNewPalette, 0, 0 );
                   { Give system time to change palette }
                    Sleep( 10 );
                   { Set up the window for refresh }
                    InvalidateRect( DIVE_Window_Handle, Nil, False );
                   { Refresh the window }
                    UpdateWindow( DIVE_Window_Handle );
                  End;
             { set the return code }
              Put_Color_Registers := My_Result;
             {$Else}
              Unfinished.
             {$EndIf} {Win}
             {$EndIf} {OS/2}
             {$EndIf} {Lnx}

            End
          else
            Begin
             { Hand the new palette to the system }
              Put_Color_Registers := Set_Color_Registers( Start_Color );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get color register value.

    As previously defined.

***************************************)

    Procedure Get_Color_Register_Value( Color: Byte; Var Red, Blue, Green: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color_Register_Value starting' );
       {$EndIf}
        Red := Screen_Palette[ Color ].Red;
        Blue := Screen_Palette[ Color ].Blue;
        Green := Screen_Palette[ Color ].Green;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color_Register_Value finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get pointer information.

    As previously defined.

***************************************)

    Procedure Get_Pointer_Information( Var X, Y: Word; Var Button1, Button2, Button3: Boolean;
                                       Var HWheel, VWheel: Integer );
      Const
        Title = 'Get_Pointer_Information';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If DIVE_Pointer_X > 0
          then
            X := DIVE_Pointer_X
          else
            X := 0;
        If DIVE_Pointer_Y > 0
          then
            Y := DIVE_Pointer_Y
          else
            Y := 0;
        Button1 := DIVE_Button1;
        Button2 := DIVE_Button2;
        Button3 := DIVE_Button3;
{new}
        HWheel := DIVE_HWheel;
        VWheel := DIVE_VWheel;
       { Reset the wheel values }
        DIVE_HWheel := 0;
        DIVE_VWheel := 0;
{new}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Suspend Buffer Write.

    As previously defined.

***************************************)

    Procedure Suspend_Buffer_Write;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Suspend_Buffer_Write';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Post_Signal_Semaphore( Buffer_Suspend );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Buffer_Suspend ) error', My_Result );
             {$EndIf}
             { This is not an important error }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Resume Buffer Write.

    As previously defined.

***************************************)

    Procedure Resume_Buffer_Write;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Resume_Buffer_Write';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Reset_Signal_Semaphore( Buffer_Suspend );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Buffer_Suspend ) error', My_Result );
             {$EndIf}
             { This is not an important error }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump Direct Draw.

    As previously defined.

***************************************)

    Procedure Drop_DirectDraw;
      Const
        Title = 'Drop_DirectDraw';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef WindowsAll}
       { Release the backbuffer first }
        If DirectDraw_BackBuffer <> Nil
          then
            Begin
              My_Result := DirectDraw_BackBuffer^^.Release( DirectDraw_BackBuffer );
             {$IfDef Trace}
              If My_Result <> DD_Okay
                then
                  Begin
                    TWriteLnInt( Trace_File, Title + ': DirectDraw_BackBuffer^^.Release error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                  End;
             {$EndIf}
              DirectDraw_BackBuffer := Nil;
            End;
       { Next release the clipper to the front buffer }
        If DirectDraw_Clipper <> Nil
          then
            Begin
              My_Result := DirectDraw_Clipper^^.Release( DirectDraw_Clipper );
             {$IfDef Trace}
              If My_Result <> DD_Okay
                then
                  Begin
                    TWriteLnInt( Trace_File, Title + ': DirectDraw_Clipper^^.Release error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                  End;
             {$EndIf}
              DirectDraw_Clipper := Nil;
            End;
       { finally release the front buffer }
        If DirectDraw_MainBuffer <> Nil
          then
            Begin
              My_Result := DirectDraw_MainBuffer^^.Release( DirectDraw_MainBuffer );
             {$IfDef Trace}
              If My_Result <> DD_Okay
                then
                  Begin
                    TWriteLnInt( Trace_File, Title + ': DirectDraw_MainBuffer^^.Release error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                  End;
             {$EndIf}
              DirectDraw_MainBuffer := Nil;
            End;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Functions:  Char ? from MP.

    As previously defined.

***************************************)

    Function Ex_Char1FromMP( The_Message: LongInt ): Char;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Ex_Char1FromMP starting' );
       {$EndIf}
        Hold := The_Message and $FF;
        Ex_Char1FromMP := Char( Hold );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Ex_Char1FromMP finished' );
       {$EndIf}
      End;

    Function Ex_Char2FromMP( The_Message: LongInt ): Char;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Ex_Char2FromMP starting' );
       {$EndIf}
        Hold := ( The_Message shr 8 ) and $FF;
        Ex_Char2FromMP := Char( Hold );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Ex_Char2FromMP finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal Name Window.

    As previously defined.

***************************************)

    Procedure Internal_Name_Window( New_Title, New_Name: String );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Name_Window starting' );
       {$EndIf}

       {$IfDef MSDOS}
       { Nothing necessary }
       {$Else}
        Window_Name := New_Name + #0;
        Window_Title := New_Title + #0;
       {$EndIf}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Name_Window finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure de-allocates any
    system memory taken up by the
    semaphores & releases DirectDraw in
    the case of windows.

***************************************)

    Procedure Exit_Procedure; Far;
      Const
        Title = 'Exit_Procedure';
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'ScrnBufC.' + Title + ' started' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef WindowsAll}
       { Release the directdraw objects just to be sure }
        Drop_DirectDraw;
       { and then release the directdraw system itself }
        If DirectDraw_System <> Nil
          then
            Begin
              My_Result := DirectDraw_System^^.Release( DirectDraw_System );
             {$IfDef Trace}
              If My_Result <> DD_Okay
                then
                  Begin
                    TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.Release error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' +  DDErrorString( My_Result ) );
                  End;
             {$EndIf}
              DirectDraw_System := Nil
            End;
       {$EndIf} {Win}

       { Dispose of the semaphores }
        My_Result := End_Signal_Semaphore( DIVE_Running );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( DIVE_Running ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': End_Signal_Semaphore( DIVE_Running ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Buffer_Suspend );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Buffer_Suspend ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': End_Signal_Semaphore( Buffer_Suspend ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( DIVE_Thread_Status );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': End_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Supervisor_Stop );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Supervisor_Stop ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': End_Signal_Semaphore( Supervisor_Stop ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Screen_Started );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': End_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( DIVE_Buffer_Thread_Started );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( DIVE_Buffer_Thread_Started ) error',
                           My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBufC.' + Title + ': End_Signal_Semaphore( DIVE_Buffer_Thread_Started ) error', My_Result );
             {$EndIf}
            End;

       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'ScrnBufC.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes all the
    variables and starts up the
    semaphores for the unit.

***************************************)

    Procedure Initialize;
      Const
        Title = 'Initialize';
      Var
        Count,
        My_Result: LongInt;
       {$IfDef WindowsAll}
        DirectDraw_HalCaps,
        DirectDraw_HelCaps: TDDCaps;
        DirectDraw_Core: IDirectDraw;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the variables }

       {$IfDef OS2}
        DIVE_Instance := 0;
       {$EndIf}

       {$IfDef WindowsAll}
        Window_Active := False;
        Use_DirectDraw := False;
        DirectDraw_System := Nil;
        DirectDraw_Clipper := Nil;
        DirectDraw_MainBuffer := Nil;
        DirectDraw_BackBuffer := Nil;
        DirectDraw_BackBuffer_Width := 0;
        DirectDraw_BackBuffer_Height := 0;
        Hardware_3d := False;
        Hardware_AGP := False;
        Hardware_None := False;
        Hardware_Blits := False;
        Hardware_ColorFills := False;
        Hardware_BankSwitched := False;
        Hardware_Stretch_Blits := False;
        Hardware_Asynchronous_Blits := False;
        Hardware_ColorConversion_Blit := False;
       {$EndIf}

        Total_Banks := 0;
        Use_DIVE := False;
        Screen_Buffer := Nil;
        DIVEPalette_Pointer := Nil;
        DIVE_Button1 := False;
        DIVE_Button2 := False;
        DIVE_Button3 := False;
        DIVE_Pointer_X := 0;
        DIVE_Pointer_Y := 0;
        DIVE_HWheel := 0;
        DIVE_VWheel := 0;
        Mouse_Change := False;
        DIVE_Supervisor_Id := Nil;
        Graphic_Mode := False;
        ForeGround := False;
        Use_Palette := False;
        DIVE_Explicit := False;
        Screen_Buffer_Size := 4000;
        Screen_Window_Size := 0;
        Dive_Window_Handle := 0;
        Last_Screen_Buffer_Size := 0;
        For Count := 0 to Extra_End do
          Real_Screen[ Count ] := Nil;
        FillChar( Current_Mode, SizeOf( Current_Mode ), 0 );
        FillChar( Last_Buffer_Try, SizeOf( Last_Buffer_Try ), 0 );
        FillChar( DIVEPalette, SizeOf( DIVEPalette ), 0 );
       { Initialize the screen palette holder }
        FillChar( Screen_Palette, SizeOf( Screen_Palette ), 0 );

        Screen_Palette[ 0 ].Red := 0;
        Screen_Palette[ 0 ].Blue := 0;
        Screen_Palette[ 0 ].Green := 0;

        Screen_Palette[ 1 ].Red := 0;
        Screen_Palette[ 1 ].Blue := 42;
        Screen_Palette[ 1 ].Green := 0;

        Screen_Palette[ 2 ].Red := 0;
        Screen_Palette[ 2 ].Blue := 0;
        Screen_Palette[ 2 ].Green := 42;

        Screen_Palette[ 3 ].Red := 0;
        Screen_Palette[ 3 ].Blue := 42;
        Screen_Palette[ 3 ].Green := 42;

        Screen_Palette[ 4 ].Red := 42;
        Screen_Palette[ 4 ].Blue := 0;
        Screen_Palette[ 4 ].Green := 0;

        Screen_Palette[ 5 ].Red := 42;
        Screen_Palette[ 5 ].Blue := 42;
        Screen_Palette[ 5 ].Green := 0;

        Screen_Palette[ 6 ].Red := 42;
        Screen_Palette[ 6 ].Blue := 0;
        Screen_Palette[ 6 ].Green := 21;

        Screen_Palette[ 7 ].Red := 42;
        Screen_Palette[ 7 ].Blue := 42;
        Screen_Palette[ 7 ].Green := 42;

        Screen_Palette[ 8 ].Red := 21;
        Screen_Palette[ 8 ].Blue := 21;
        Screen_Palette[ 8 ].Green := 21;

        Screen_Palette[ 9 ].Red := 21;
        Screen_Palette[ 9 ].Blue := 63;
        Screen_Palette[ 9 ].Green := 21;

        Screen_Palette[ 10 ].Red := 21;
        Screen_Palette[ 10 ].Blue := 21;
        Screen_Palette[ 10 ].Green := 63;

        Screen_Palette[ 11 ].Red := 21;
        Screen_Palette[ 11 ].Blue := 63;
        Screen_Palette[ 11 ].Green := 63;

        Screen_Palette[ 12 ].Red := 63;
        Screen_Palette[ 12 ].Blue := 21;
        Screen_Palette[ 12 ].Green := 21;

        Screen_Palette[ 13 ].Red := 63;
        Screen_Palette[ 13 ].Blue := 63;
        Screen_Palette[ 13 ].Green := 21;

        Screen_Palette[ 14 ].Red := 63;
        Screen_Palette[ 14 ].Blue := 21;
        Screen_Palette[ 14 ].Green := 63;

        Screen_Palette[ 15 ].Red := 63;
        Screen_Palette[ 15 ].Blue := 63;
        Screen_Palette[ 15 ].Green := 63;

        Screen_Palette[ 16 ].Red := 0;
        Screen_Palette[ 16 ].Blue := 0;
        Screen_Palette[ 16 ].Green := 0;

       { Set up the semaphores }
        My_Result := Start_Signal_Semaphore( DIVE_Running, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( DIVE_Running ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBufC.Initialize: Start_Signal_Semaphore( DIVE_Running ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( Buffer_Suspend, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( Buffer_Suspend ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBufC.Initialize: Start_Signal_Semaphore( Buffer_Suspend ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( DIVE_Thread_Status, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( DIVE_Thread_status ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBufC.Initialize: Start_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( Supervisor_Stop, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( Supervisor_Stop ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBufC.Initialize: Start_Signal_Semaphore( Supervisor_Stop ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( Screen_Started, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBufC.Initialize: Start_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( DIVE_Buffer_Thread_Started, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( DIVE_Buffer_Thread_Started ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBufC.Initialize: Start_Signal_Semaphore( DIVE_Buffer_Thread_Started ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Insert exit procedure into exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;

       {$IfDef WindowsAll}
       { Try to start the DirectDraw system if possible }
        If DirectDrawAvailable
          then
            Begin
              DirectDraw_Core := Nil;
              My_Result := DirectDrawCreate( Nil, DirectDraw_Core, Nil );
              If My_Result <> DD_Okay
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DirectDrawCreate error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBufC.Initialize: DirectDrawCreate error', My_Result );
                   {$EndIf}
                    DirectDrawAvailable := False;
                  End;
            End;
        If DirectDrawAvailable
          then
            Begin
              DirectDraw_System := Nil;
              My_Result := DirectDraw_Core^^.QueryInterface( DirectDraw_Core, IID_IDirectDraw4, DirectDraw_System );
              If My_Result <> DD_Okay
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DirectDraw_Core^^.QueryInterface error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBufC.Initialize: DirectDraw_Core^^.QueryInterface error', My_Result );
                   {$EndIf}
                    DirectDrawAvailable := False;
                  End;
              My_Result := DirectDraw_Core^^.Release( DirectDraw_Core );
              If My_Result <> DD_Okay
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DirectDraw_Core^^.Release error', My_Result );
                    TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBufC.Initialize: DirectDraw_Core^^.Release error', My_Result );
                   {$EndIf}
                  End;
              DirectDraw_Core := Nil;
            End;
       { If we have directdraw available, find out what it can do }
        If DirectDrawAvailable
          then
            Begin
              FillChar( DirectDraw_HalCaps, SizeOf( TDDCaps ), #0 );
              DirectDraw_HalCaps.dwSize := SizeOf( TDDCaps );
              FillChar( DirectDraw_HelCaps, SizeOf( TDDCaps ), #0 );
              DirectDraw_HelCaps.dwSize := SizeOf( TDDCaps );
              My_Result := DirectDraw_System^^.GetCaps( DirectDraw_System, @DirectDraw_HalCaps, @DirectDraw_HelCaps );
              If My_Result = DD_Okay
                then
                  Begin
                    Hardware_3d := ( DirectDraw_HalCaps.dwCaps and DDCaps_3D ) <> 0;
                    Hardware_AGP := ( DirectDraw_HalCaps.dwCaps2 and DDCaps2_NonLocalVidMem ) <> 0;
                    Hardware_None := ( DirectDraw_HalCaps.dwCaps and DDCaps_NoHardware ) <> 0;
                    Hardware_Blits := ( DirectDraw_HalCaps.dwCaps and DDCaps_Blt ) <> 0;
                    Hardware_ColorFills := ( DirectDraw_HalCaps.dwCaps and DDCaps_BltColorFill ) <> 0;
                    Hardware_BankSwitched := ( DirectDraw_HalCaps.dwCaps and DDCaps_BankSwitched ) <> 0;
                    Hardware_Stretch_Blits := ( DirectDraw_HalCaps.dwCaps and DDCaps_BltStretch ) <> 0;
                    Hardware_Asynchronous_Blits := ( DirectDraw_HalCaps.dwCaps and DDCaps_BltQueue ) <> 0;
                    Hardware_ColorConversion_Blit := ( DirectDraw_HalCaps.dwCaps and DDCaps_BltFourCC ) <> 0;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': DirectDraw capabilities' );
                    TWriteLn( Trace_File, Title + ': - Video Memory: ' +
                              ToStr( DirectDraw_HalCaps.dwVidMemTotal ) + ' bytes' );
                    If Hardware_Blits
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware accelerated blits' );
                    If Hardware_ColorFills
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware accelerated color fills' );
                    If Hardware_Asynchronous_Blits
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware managed asynchronous blits' );
                    If Hardware_Stretch_Blits
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware accelerated stretch blits' );
                    If Hardware_AGP
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware AGP video' );
                    If Hardware_3d
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware accelerated 3d support' );
                    If Hardware_None
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware supports nothing' );
                    If Hardware_BankSwitched
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware is Bank switched' );
                    If Hardware_ColorConversion_Blit
                      then
                        TWriteLn( Trace_File, Title + ': - Hardware supports Color conversion blits ' );
                   {$EndIf} {Trace}
                  End;
            End;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ScrnBufC starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ScrnBufC.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ScrnBufC started' );
   {$EndIf}
  End.


