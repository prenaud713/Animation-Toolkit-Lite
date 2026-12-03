(*****************************************************************************

  SimCRT
    Unit version 1.23

    This unit holds a simulated CRT unit to remedy the lack of a CRT unit
    for the Delphi compiler.

  Purpose:
    Strangely Delphi is the only Object Pascal compiler,
      I've come across, that lacks a CRT unit.

  Features:
    Mostly thread safe.  Which is very important but often overlooked.
    Simulates most of the CRT unit for the benefit of Delphi.
    Works with the current console system, not attempting to override it
      unless necessary.
    Corrects for the line input bug in Turbo Pascal where as if the user
      attempts to enter data longer than the current window size allows,
      the code would wrap around to the next line, but not allow for
      backspacing back up to the previous line for editing.
    Also corrects for the Turbo Pascal bug where if the line is wrapped
      around, Ctrl D or Ctrl F won't work properly.
    Adds additional input line editing features that should have been
      included in Turbo Pascal but weren't.
    Corrects the problem with Read( String ) in Turbo Pascal.
    Function SimIOResult returns the the correct error code for the calling
      thread which is much better than using IOResult due to the fact that
      IOResult does not take into account which thread did the last
      operation.
    Adds tones to signal invalid keys, or hitting line limits.
    Adds support for ANSI escape codes, putting them in a windowed context.
    Also includes ANSI support functions making it easier to write ANSI
      codes to the unit.

  Limitations:
    Doesn't recover from all errors, for some it stops the program.
    While IO errors are passed to the compiler code to be placed in
      it's IOResult, the correctness of the values the program may get
      depends on how the compiler maker ensured the code is thread
      compatible.  Passing any value back and forth through a unit
      variable can generate invalid results in a multi-threaded program.
    Windows forces some limitations due to operating system.
      -  Sound works differently, it must have a duration. I attempted to
         use a seperate thread for playing notes more like in DOS, but
         stopping those notes or alterning them when you want to, proved
         impossible.  NoSound doen't really do anything.
      -  Doesn't support Black/White text modes.

  Versions:
    1.00 - Original version.
    1.10 - Attempted update for Speed Pascal, but failed due to TextRec
           difference.
    1.20 - Minor updates
    1.21 - Updated code for tracing.
    1.22 - Minor changes for speed.
    1.23 - Minor tweaks for clarity.

  Compilers:
    Delphi version 4+ - Target compiler.
    Virtual Pascal 2.1+
    Free Pascal version 2.6+

  Systems:
    Windows (32/64)

  Copyright 2019-2023, 2015-2017 by Paul R. Renaud.

  Permission to use, copy, modify, distribute, and sell this software and
  it's documentation for any purpose is hereby granted without fee, provided
  that the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
  THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
  IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit SimCRT;

 { Determine which compiler is building the code }
  {$I Compiler}

  Interface

   {$IfDef SpeedPascal}
    Not compatible enough to work due to TextRec.
   {$EndIf}

    Const
     { These constants are defined as in the CRT unit
       for use with the TextMode procedure }
      BW40 = 0;
      BW80 = 2;
      Mono = 7;
      Co40 = 1;
      Co80 = 3;
      Font8x8 = 256;
      C40 = Co40;
      C80 = Co80;
{}    C80x60 = 264;
      C132x25 = 265;
      C132x43 = 266;
      C132x50 = 267;
      C132x60 = 268;

     { These constants are defined as in the CRT unit
       for use with TextColor and TextBackground procedures }
      Black = 0;
      Blue = 1;
      Green = 2;
      Cyan = 3;
      Red = 4;
      Magenta = 5;
      Brown = 6;
      LightGrey = 7;
      LightGray = 7;
      DarkGrey = 8;
      DarkGray = 8;
      LightBlue = 9;
      LightGreen = 10;
      LightCyan = 11;
      LightRed = 12;
      LightMagenta = 13;
      Yellow = 14;
      White = 15;
      Blink = 128;

     { These are some ANSI string constants }
      ANSI_ClrEOL = #27 + '[K';           { Clear to End of Line }
      ANSI_ClrSOL = #27 + '[1K';          { Clear to Start of Line }
      ANSI_ClrBOL = #27 + '[1K';          { Clear to Beginning of Line }
      ANSI_ClrLine = #27 + '[2K';         { Clear entire line }
      ANSI_ClrDown = #27 + '[J';          { Clear from cursor down }
      ANSI_ClrUp = #27 + '[1J';           { Clear from cursor up }
      ANSI_ClrScr = #27 + '[2J';          { Clear entire window }
      ANSI_SavePosition = #27 + '[s';     { Save cursor position }
      ANSI_RestorePosition = #27 + '[u';  { Restore saved cursor position }

   {$IfDef VirtualPascal}
    Type
      LongWord = LongInt;
   {$EndIf}
   {$IfDef FreePascal}
    Type
      LongWord = Cardinal;
   {$EndIf}

    Var
     { Defined for completeness }
      SaveInt1B: Pointer;

     { These variables are defined as they are in the CRT unit. }
      WindMin,
      WindMax,
      LastMode,

     { Defines the length of the note that Sound generates }
      Sound_Duration: Word;

     { These variables are defined as they are in the CRT unit. }
      TextAttr: Byte;
      CheckEOF,
      CheckSnow,
      CheckBreak,
      DirectVideo: Boolean;

(***************************************

  Procedure:  Text Color.

    As defined in the CRT unit.
    Page 155.

***************************************)

    Procedure TextColor( Color: Byte );

(***************************************

  Procedure:  Text Background.

    As defined in the CRT unit.
    Page 155.

***************************************)

    Procedure TextBackground( Color: Byte );

(***************************************

  Procedure:  Goto X & Y.

    As defined in the CRT unit with the
    exception of the cursor postion
    being clipped to the limits if
    exceeded, instead of being ignored.
    Page 67.

***************************************)

    Procedure GotoXY( X, Y: Byte );

(***************************************

  Function:  Where X.

    As defined in the CRT unit.
    Page 162.

***************************************)

    Function WhereX: Byte;

(***************************************

  Function:  Where Y.

    As defined in the CRT unit.
    Page 163.

***************************************)

    Function WhereY: Byte;

(***************************************

  Function:  Key Pressed.

    As defined in the CRT unit.
    Page 82.

***************************************)

    Function KeyPressed: Boolean;

(***************************************

  Function:  Read Key.

    As defined in the CRT unit.
    Page 109.

    Note, this is an unsafe way to get
    input from the unit because it's
    possible that two threads can each
    call this function, one after
    another and get invalid results or
    worst block the wrong thread as it
    waits for the the next keystroke.
    Be sure that only one thread uses
    ReadKey to prevent such a event.

***************************************)

    Function ReadKey: Char;

(***************************************

  Procedure:  Clear Screen.

    As defined in the CRT unit.
    Page 17.

***************************************)

    Procedure ClrScr;

(***************************************

  Procedure:  Clear End of Line.

    As defined in the CRT unit.
    Page 16.

***************************************)

    Procedure CLREoL;

(***************************************

  Procedure:  Sound.

    As defined in the CRT unit.
    Page 151.
    The only difference being, the sound
    has a duration that's either
    provided or as defined in the unit's
      Sound_Duration variable.
    The duration is defined in 1/100 of
    a second and the procedure may not
    return until the note is finished,
    depending on the version of Windows
    it's run on.
    Also please note that unlike Sound
    in the Original CRT unit, there
    isn't any way of interrupting notes
    once they're sent, so they may queue
    up and continue playing ever after
    your thread or program finishes.
    Also note that in early versions of
    Windows, the tone may not be
    generated properly and instead some
    other system sound may be produced.

***************************************)

    Procedure Sound( HZ: LongWord ); {$IfNDef VirtualPascal}{$IfNDef SpeedPascal} overload;
    Procedure Sound( HZ: LongWord; Duration: Word ); overload; {$EndIf} {$EndIf}

(***************************************

  Procedure:  No Sound.

    As defined in the CRT unit.
    Page 92.
    Not useful in Windows environment,
    but provided for backwards
    compatibility.

***************************************)

    Procedure NoSound;

(***************************************

  Procedure:  Delay.

    As defined in the CRT unit.
    Page 20.

***************************************)

    Procedure Delay( MS: Word );

(***************************************

  Procedure:  Delete Line.

    As defined in the CRT unit.
    Page 20.

***************************************)

    Procedure DelLine;

(***************************************

  Procedure:  Insert Line.

    As defined in the CRT unit.
    Page 75.

***************************************)

    Procedure InsLine;

(***************************************

  Procedure:  High Video.

    As defined in the CRT unit.
    Page 71.

***************************************)

    Procedure HighVideo;

(***************************************

  Procedure:  Low Video.

    As defined in the CRT unit.
    Page 86.

***************************************)

    Procedure LowVideo;

(***************************************

  Procedure:  Normal Video.

    As defined in the CRT unit.
    Page 92.

***************************************)

    Procedure NormVideo;

(***************************************

  Procedure:  Window.

    As defined in the CRT unit.
    Page 163.

***************************************)

    Procedure Window( X1, Y1, X2, Y2: Byte );

(***************************************

  Procedure:  Text Mode.

    As defined in the CRT unit.
    Page 157.
    The exception begin that in Windows,
    this procedure can only change the
    Console and not the actual video
    hardware.  Because of this, Black/
    White modes don't have any meaning
    to the operating system and will
    work exactly like the color modes.

***************************************)

    Procedure TextMode( Mode: Word );

(***************************************

  Procedure:  Assign CRT.

    As defined in the CRT unit.
    Page 8.

***************************************)

    Procedure AssignCRT( Var My_File: Text );

(***************************************

  Function:  Sim IO Result.

    This function returns the error code
    much like IOResult, only it's
    expanded for most of the routines
    here, where as they didn't generate
    errors in DOS, they can in a multi-
    threaded environment.

***************************************)

    Function SimIOResult: LongInt;

(***************************************

  Function:  ANSI Cursor Up.

    This function returns a string
    containing the ANSI code required to
    move the cursor up the specified
    amount of rows.

***************************************)

    Function ANSI_CursorUp( Amount: Byte ): String;

(***************************************

  Function:  ANSI Cursor Down.

    This function returns a string
    containing the ANSI code required to
    move the cursor down the specified
    amount of rows.

***************************************)

    Function ANSI_CursorDown( Amount: Byte ): String;

(***************************************

  Function:  ANSI Cursor Left.

    This function returns a string
    containing the ANSI code required to
    move the cursor left the specified
    amount of columns.

***************************************)

    Function ANSI_CursorLeft( Amount: Byte ): String;

(***************************************

  Function:  ANSI Cursor Right.

    This function returns a string
    containing the ANSI code required to
    move the cursor right the specified
    amount of columns.

***************************************)

    Function ANSI_CursorRight( Amount: Byte ): String;

(***************************************

  Function:  ANSI Goto X & Y.

    This function returns a string
    containing the ANSI code required to
    move the cursor to the specified
    position on the screen.  Note that
    it takes the coordinates in the same
    fashion the regular gotoXY does.

***************************************)

    Function ANSI_GotoXY( X, Y: Byte ): String;

(***************************************

  Function:  ANSI Text Color.

    This function returns a string
    containing the ANSI code required to
    set the text color the requested
    color.

***************************************)

    Function ANSI_TextColor( Color: Byte ): String;

(***************************************

  Function:  ANSI Text Background.

    This function returns a string
    containing the ANSI code required to
    set the text background to the
    requested color.

***************************************)

    Function ANSI_TextBackground( Color: Byte ): String;

(***************************************

  Function:  ANSI Text Mode.

    This function returns a string
    containing the ANSI code required to
    set the text mode to the requested
    state.
    See TextMode.

***************************************)

    Function ANSI_TextMode( Mode: Word ): String;

(***************************************

  Function:  ANSI Scroll Up.

    This function returns a string
    containing the ANSI code required to
    scroll the window up.  The cursor
    stays in the same place.

***************************************)

    Function ANSI_ScrollUp( Amount: Byte ): String;

(***************************************

  Function:  ANSI Text Mode.

    This function returns a string
    containing the ANSI code required to
    scroll the window down.  The cursor
    stays in the same place.

***************************************)

    Function ANSI_ScrollDown( Amount: Byte ): String;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
   {$Undef Trace}
   {$Define noTrace}

   { Generates additional code to support ANSI escape sequences }
   {$Undef ANSI}
   {$Define ANSI}

   { Generates alternative error signal instead of RunError }
   {$UnDef Beep}
   {$Define Beep}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef WindowsAll}
     {$IfDef VirtualPascal}
      DOS,
      Windows,
     {$Else}
     {$IfDef SpeedPascal}
      DOS,
      WinCon,
      WinCRT,
      WinDef,
      WinGDI,
      WinNT,
      WinUser,
      WinBase,
     {$Else}
      SysUtils,
      Windows,
     {$EndIf} {SP}
     {$EndIf} {VP}
     {$EndIf} {Win}
      Semaphor;

    Const
      Ignore_Value = 193;

     { Defines the space for tabbing }
      Tab_Amount = 8;

     { Defines the filling for black spaces }
      Space_Filler = ' ';

     { For some strange reason, not defined in Delphi }
      Enable_Insert_Mode = $20;
      Enable_Quick_Edit_Mode = $40;
      Change_Mode = Enable_Processed_Input;

     { Defines a maximum size for the text buffer }
      Maximum_Buffer_Size = 10000;

     { Standard codes returned for ReadKey }
      F1_Key = #59;
      F2_Key = #60;
      F3_Key = #61;
      F4_Key = #62;
      F5_Key = #63;
      F6_Key = #64;
      F7_Key = #65;
      F8_Key = #66;
      F9_Key = #67;
      F10_Key = #68;
      F11_Key = #133;
      F12_Key = #134;
      Nul_Key = #3;
      End_Key = #79;
      Tab_Key = #9;
      Home_Key = #71;
      Enter_Key = #13;
      Delete_Key = #83;
      Insert_Key = #82;
      Escape_Key = #27;
      Function_Key = #0;
      Page_Up_Key = #73;
      Up_Arrow_Key = #72;
      Shift_F1_Key = #84;
      Shift_F2_Key = #85;
      Shift_F3_Key = #86;
      Shift_F4_Key = #87;
      Shift_F5_Key = #88;
      Shift_F6_Key = #89;
      Shift_F7_Key = #90;
      Shift_F8_Key = #91;
      Shift_F9_Key = #92;
      Backspace_Key = #8;
      Control_A_Key = #1;
      Control_B_Key = #2;
      Control_C_Key = #3;
      Control_D_Key = #4;
      Control_E_Key = #5;
      Control_F_Key = #6;
      Control_G_Key = #7;
      Control_H_Key = #8;
      Control_I_Key = #9;
      Control_J_Key = #10;
      Control_K_Key = #11;
      Control_L_Key = #12;
      Control_M_Key = #13;
      Control_N_Key = #14;
      Control_O_Key = #15;
      Control_P_Key = #16;
      Control_Q_Key = #17;
      Control_R_Key = #18;
      Control_S_Key = #19;
      Control_T_Key = #20;
      Control_U_Key = #21;
      Control_V_Key = #22;
      Control_W_Key = #23;
      Control_X_Key = #24;
      Control_Y_Key = #25;
      Control_Z_Key = #26;
      Shift_F10_Key = #93;
      Shift_F11_Key = #135;
      Shift_F12_Key = #136;
      Page_Down_Key = #81;
      Shift_Tab_Key = #15;
      Down_Arrow_Key = #80;
      Left_Arrow_Key = #75;
      Control_F1_Key = #94;
      Control_F2_Key = #95;
      Control_F3_Key = #96;
      Control_F4_Key = #97;
      Control_F5_Key = #98;
      Control_F6_Key = #99;
      Control_F7_Key = #100;
      Control_F8_Key = #101;
      Control_F9_Key = #102;
      Control_F10_Key = #103;
      Control_F11_Key = #137;
      Control_F12_Key = #138;
      Right_Arrow_Key = #77;
      Control_End_Key = #117;
      Alternate_0_Key = #129;
      Alternate_1_Key = #120;
      Alternate_2_Key = #121;
      Alternate_3_Key = #122;
      Alternate_4_Key = #123;
      Alternate_5_Key = #124;
      Alternate_6_Key = #125;
      Alternate_7_Key = #126;
      Alternate_8_Key = #127;
      Alternate_9_Key = #128;
      Alternate_A_Key = #30;
      Alternate_B_Key = #48;
      Alternate_C_Key = #46;
      Alternate_D_Key = #32;
      Alternate_E_Key = #18;
      Alternate_F_Key = #33;
      Alternate_G_Key = #34;
      Alternate_H_Key = #35;
      Alternate_I_Key = #23;
      Alternate_J_Key = #36;
      Alternate_K_Key = #37;
      Alternate_L_Key = #38;
      Alternate_M_Key = #50;
      Alternate_N_Key = #49;
      Alternate_O_Key = #24;
      Alternate_P_Key = #25;
      Alternate_Q_Key = #16;
      Alternate_R_Key = #19;
      Alternate_S_Key = #31;
      Alternate_T_Key = #20;
      Alternate_U_Key = #22;
      Alternate_V_Key = #47;
      Alternate_W_Key = #17;
      Alternate_X_Key = #45;
      Alternate_Y_Key = #21;
      Alternate_Z_Key = #44;
      Delete_Arrow_Key = #8;
      Control_Home_Key = #119;
      Alternate_F1_Key = #104;
      Alternate_F2_Key = #105;
      Alternate_F3_Key = #106;
      Alternate_F4_Key = #107;
      Alternate_F5_Key = #108;
      Alternate_F6_Key = #109;
      Alternate_F7_Key = #110;
      Alternate_F8_Key = #111;
      Alternate_F9_Key = #112;
      Alternate_F10_Key = #113;
      Alternate_F11_Key = #139;
      Alternate_F12_Key = #140;
      Control_Page_Up_Key = #132;
      Control_Page_Down_Key = #118;
      Control_Left_Arrow_Key = #115;
      Control_Right_Arrow_Key = #116;
      Control_Print_Screen_Key = #114;
      Control_Letter_Array: packed Array[ 0 .. 25 ] of Char = ( Control_A_Key, Control_B_Key, Control_C_Key,
                                                                Control_D_Key, Control_E_Key, Control_F_Key,
                                                                Control_G_Key, Control_H_Key, Control_I_Key,
                                                                Control_J_Key, Control_K_Key, Control_L_Key,
                                                                Control_M_Key, Control_N_Key, Control_O_Key,
                                                                Control_P_Key, Control_Q_Key, Control_R_Key,
                                                                Control_S_Key, Control_T_Key, Control_U_Key,
                                                                Control_V_Key, Control_W_Key, Control_X_Key,
                                                                Control_Y_Key, Control_Z_Key );
      Alternate_Number_Array: packed Array[ 0 .. 9 ] of Char = ( Alternate_0_Key, Alternate_1_Key,
                                                                 Alternate_2_Key, Alternate_3_Key,
                                                                 Alternate_4_Key, Alternate_5_Key,
                                                                 Alternate_6_Key, Alternate_7_Key,
                                                                 Alternate_8_Key, Alternate_9_Key );
      Alternate_Letter_Array: packed Array[ 0 .. 25 ] of Char = ( Alternate_A_Key, Alternate_B_Key, Alternate_C_Key,
                                                                  Alternate_D_Key, Alternate_E_Key, Alternate_F_Key,
                                                                  Alternate_G_Key, Alternate_H_Key, Alternate_I_Key,
                                                                  Alternate_J_Key, Alternate_K_Key, Alternate_L_Key,
                                                                  Alternate_M_Key, Alternate_N_Key, Alternate_O_Key,
                                                                  Alternate_P_Key, Alternate_Q_Key, Alternate_R_Key,
                                                                  Alternate_S_Key, Alternate_T_Key, Alternate_U_Key,
                                                                  Alternate_V_Key, Alternate_W_Key, Alternate_X_Key,
                                                                  Alternate_Y_Key, Alternate_Z_Key );
     { This definition is defined for use with FreePascal }
     {$IfDef WindowsAll}
     {$IfDef FreePascal}
      Nil_Rect: ^Small_Rect = Nil;
     {$EndIf} {FP}
     {$EndIf} {Win}

     { This defines the possible ANSI escape codes }
      ANSI_Code = [ 'a' .. 'z', 'A' .. 'Z' ];

     { These are ANSI string constants }
      ANSI_ClrEOL2 = #27 + '[0K';
      ANSI_ClrDown2 = #27 + '[0J';

    Type
     { Defines a type used for reading the text buffer}
      TextBuf = packed Array[ 0 .. Maximum_Buffer_Size ] of Char;
      TextBufPointer = ^TextBuf;

     { These are defined to make code portable from the different compilers }
     {$IfDef WindowsAll}
     {$IfDef VirtualPascal}
      Coord = TCoord;
      Char_Info = TCharInfo;
      Input_Record = TInputRecord;
      Small_Rect = TSmallRect;
      Console_Cursor_Info = TConsoleCursorInfo;
     {$EndIf} {VP}
     {$IfDef SpeedPascal}
      TConsoleScreenBufferInfo = Console_Screen_Buffer_Info;
     {$EndIf} {SP}
     {$IfDef Delphi}
      TextRec = TTextRec;
     {$EndIf} {D}
     {$EndIf} {Win}

     { This defines the main window object }
      Window_Type = Object( Semaphore_Object_Type )
                     { Holds the windows console handles }
                     {$IfDef Windows32}
                      WinCon_Input,
                      WinCon_Output: LongInt;
                     {$EndIf} {Win32}
                     {$IfDef Windows64}
                      WinCon_Input,
                      WinCon_Output: Int64;
                     {$EndIf} {Win64}
                     { Holds the initial TextAttr when the program is started }
                      Start_TextAttr: Word;
                      Constructor StartIt( Var My_Error_Code: LongInt );
                      Destructor FinishIt;
                      Function  Clear_Window: LongInt;
                      Function  Get_Error: LongInt;
                      Function  GotoXY( X, Y: Byte ): LongInt;
                      Function  WhereX( Var X: Byte ): LongInt;
                      Function  WhereY( Var Y: Byte ): LongInt;
                      Function  Window( X1, Y1, X2, Y2: Byte ): LongInt;
                     Private
                     { Holds the window's actual coordinates }
                      Top,
                      Left,
                      Right,
                      Bottom,
                      SaveRow,
                      SaveColumn: Byte;
                     { Holds the current video mode }
                      Current_Mode: Word;
                     { Holds the character that's returned for the second call to ReadKey }
                      Return_Value2: Char;
                     { These values hold the status of the alteration keys across calls to GetKey }
                      Shift_On,
                      Control_On,
                      CapLock_On,
                      NumLock_On,
                      Alternate_On,
                     { Set to true if the current Key input mode isn't what we need for Keypressed or ReadKey }
                      Need_To_Change_Mode: Boolean;
                     { Holds the Original screen size }
                      Original_Size: Coord;
                     { Holds the last input line }
                      Last_String: String;
                      Last_Error: Pointer;
                     { Internal functions don't lock the structure }
                      Function  Internal_Backspace: LongInt;
                      Function  Internal_CarriageReturn: LongInt;
                      Function  Internal_Change_Cursor( Way: Boolean ): longInt;
                      Function  Internal_Clear_Beginning_Of_Line: LongInt;
                      Function  Internal_Clear_End_Of_Line: LongInt;
                      Function  Internal_Clear_Window: LongInt;
                      Function  Internal_ClrBOL( X, Y: Byte; Attribute: Word ): LongInt;
                      Function  Internal_ClrEOL( X, Y: Byte; Attribute: Word ): LongInt;
                      Function  Internal_DelLine: LongInt;
                      Function  Internal_Get_Error: LongInt;
                      Function  Internal_GetKey( Var Value1, Value2: Char ): LongInt;
                      Function  Internal_GetXY( Var X, Y: Byte ): LongInt;
                      Function  Internal_GetString( Var Return_String: String ): LongInt;
                      Function  Internal_GotoXY( X, Y: Byte ): LongInt;
                      Function  Internal_InsLine: LongInt;
                      Function  Internal_KeyPressed: Boolean;
                      Function  Internal_LineFeed: LongInt;
                      Function  Internal_ReadKey: Char;
                      Function  Internal_ResetWindow( Mode: Word ): LongInt;
                      Function  Internal_ScrollDown( Y: Byte ): LongInt;
                      Function  Internal_ScrollUp( Y: Byte ): LongInt;
                      Function  Internal_SetAttribute( New_Attribute: Word ): LongInt;
                      Function  Internal_Set_BackgroundColor( Color: Byte ): LongInt;
                      Procedure Internal_Set_Error( Error_Code: LongInt );
                      Function  Internal_Set_TextColor( Color: Byte ): LongInt;
                      Function  Internal_WriteChar( Character: Char ): LongInt;
                      Function  Internal_WriteString( Column, Row: Byte; My_String: String; Do_Attribute: Boolean ): LongInt;
                    End;

    Var
     { Holds a pointer to the original exit procedure }
      Old_Exit_Procedure: Pointer;

     { Holds the Window information structure }
      CRT_Window: Window_Type;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Clean Trailing Blanks.

    This procedure cleans off the
    trailing blanks from a string.

***************************************)

    Procedure CleanTrailingBlanks( Var My_String: String );
      Var
        Pointer: Byte;
        Continue: Boolean;
      Begin
        Pointer := Length( My_String );
        Continue := True;
        While ( Pointer > 0 ) and Continue do
          Begin
            If My_String[ Pointer ] = ' '
              then
                Delete( My_String, Pointer, 1 )
              else
                Continue := False;
            Pointer := Length( My_String );
          End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal beep.

    This procedure sounds a beep.

***************************************)

    Procedure Internal_Beep( Tone, Length: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef SpeedPascal}
        WinBase.Beep( Tone, Length );
       {$Else}
        Windows.Beep( Tone, Length );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Window type - Start it.

    This constructor sets up the whole
    Window type object and initializes
    everything.

***************************************)

    Constructor Window_Type.StartIt( Var My_Error_Code: LongInt );
      Const
        Title = 'Window_Type.StartIt';
      Var
        Look_Mode: LongWord;
        Hold_X,
        Hold_Y: Word;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Error_Code := 0;
        Semaphore_Object_Type.Initialize( My_Error_Code );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Initialiize error ', My_Error_Code );
             {$EndIf}
              Exit;
            End;
        Last_Error := Nil;
        My_Error_Code := Error_Structure_Create( Last_Error );
        If ( My_Error_Code <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Error_Structure_Create error ', My_Error_Code );
             {$EndIf}
              Exit;
            End;
       { Extra precaution }
        If Last_Error = Nil
          then
            Begin
              My_Error_Code := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Error_Structure_Create error ', My_Error_Code );
             {$EndIf}
              Exit;
            End;
       { We need the handles to do things in Windows }
        WinCon_Output := GetStdHandle( Std_Output_Handle );
        WinCon_Input := GetStdHandle( Std_Input_Handle );
       { Initialize other fields }
        Shift_On := False;
        Control_On := False;
        CapLock_On := False;
        NumLock_On := False;
        Alternate_On := False;
        Return_Value2 := #0;
        Start_TextAttr := 0;
        Current_Mode := LastMode;
        Need_To_Change_Mode := False;
        Last_String := 'To be or not to be';
        Look_Mode := 0;
        If not GetConsoleMode( WinCon_Output, Look_Mode )
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleMode1 error ', My_Error_Code );
             {$EndIf}
              Exit;
            End;
       {$IfDef Trace}
        If ( Look_Mode and Enable_Quick_Edit_Mode ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode1: Enable_Quick_Edit_Mode' );
        If ( Look_Mode and Enable_Window_Input ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode1: Enable_Window_Input' );
       {$EndIf}
       { Let's take a look at the console input mode information }
        If not GetConsoleMode( WinCon_Input, Look_Mode )
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleMode2 error ', My_Error_Code );
             {$EndIf}
              Exit;
            End;
       {$IfDef Trace}
        If ( Look_Mode and Enable_Echo_Input ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Echo_Input' );
        If ( Look_Mode and Enable_Insert_Mode ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Insert_Mode' );
        If ( Look_Mode and Enable_Line_Input ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Line_Input' );
        If ( Look_Mode and Enable_Mouse_Input ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Mouse_Input' );
        If ( Look_Mode and Enable_Processed_Input ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Processed_Input' );
        If ( Look_Mode and Enable_Quick_Edit_Mode ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Quick_Edit_Mode' );
        If ( Look_Mode and Enable_Window_Input ) <> 0
          then
            TWriteLn( Trace_File, Title + ': GetConsoleMode2: Enable_Window_Input' );
       {$EndIf} {Trace}
        CheckBreak := ( Look_Mode and Enable_Processed_Input ) <> 0;
        Need_To_Change_Mode := ( Look_Mode and Enable_Line_Input ) <> 0;
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Error_Code );
             {$EndIf}
              Exit;
            End;
       { Store the Original Screen size for later }
        Original_Size := Information.dwSize;
       { Store the default text attribute for later }
        Start_TextAttr := Information.wAttributes;
        TextAttr := Start_TextAttr and $FF;
       { Get the real size of the screen buffer}
        Hold_X := Pred( Information.dwSize.X );
        Hold_Y := Pred( Information.dwSize.Y );
       { Clip the window sizes to what's possible with bytes }
        If Hold_X > $FE
          then
            Hold_X := $FE;
        If Hold_Y > $FE
          then
            Hold_Y := $FE;
       { These will hold the window coordinates }
        Top := 0;
        Left := 0;
        Right := Hold_X;
        Bottom := Hold_Y;
        SaveRow := 0;
        SaveColumn := 0;
       { Set WindMin and WindMax to reflect internal values }
        WindMin := 0;
        WindMax := ( Hold_Y shl 8 ) or Hold_X;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Console Row height is ', Hold_Y );
        TWriteLnInt( Trace_File, Title + ': Console Column width is ', Hold_X );
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Error_Code );
       {$EndIf}
      End;

(***************************************

  Destructor:  Window type - Finish it.

    This destructor clears up the Window
    structure and returns everything
    back to the operating system that
    needs to go back.

***************************************)

    Destructor Window_Type.FinishIt;
      Const
        Title = 'Window_Type.FinishIt';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Finish;
        My_Result := 0;
       {$Else}
        Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Uninitialize error ', My_Result );
             {$EndIf}
            End;
        Error_Structure_Destroy( Last_Error );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Error_Structure_Destroy error ', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Window type - Internal set error.

    This procedure adds the error code to the
    window structure.

*************************************************)

    Procedure Window_Type.Internal_Set_Error( Error_Code: LongInt );
      Const
        Title = 'Window_Type.Internal_Set_Error';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting with ', Error_Code );
       {$EndIf}
        If Last_Error = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' Nil Pointer' );
             {$EndIf}
              Exit;
            End;
        My_Result := Error_Structure_Add( Last_Error, Get_Thread_Identifier, Error_Code );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Error_Structure_Add error ', My_Result );
             {$EndIf}
              Internal_Beep( 1000, 1000 );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal get error.

    This function retrieves an error code from the
    window structure.

*************************************************)

    Function Window_Type.Internal_Get_Error: LongInt;
      Const
        Title = 'Window_Type.Internal_Get_Error';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Internal_Get_Error := Error_Structure_Find( Last_Error, Get_Thread_Identifier );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Window type - Get Error.

    This function retrieves the last
    error that was generated with any of
    the window routines.

***************************************)

    Function Window_Type.Get_Error: LongInt;
      Const
        Title = 'Window_Type.Get_Error';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              Get_Error := My_Result;
              Exit;
            End;
       { Get the error code }
        Get_Error := Internal_Get_Error;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             { Can't think of anything else to do but add the error }
              Internal_Set_Error( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal clear window.

    This function clears the window on the screen.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Window_Type.Internal_Clear_Window: LongInt;
      Const
        Title = 'Window_Type.Internal_Clear_Window';
      Var
        My_Result: LongInt;
        Width,
        Number_Written: LongWord;
        Information: TConsoleScreenBufferInfo;
        Cursor_Position,
        Destination_Origin: Coord;
        Row: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Get console information from the system }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_Clear_Window := My_Result;
              Exit;
            End;
       { Calculate Width }
        Width := Succ( Right - Left );
        For Row := Top to Bottom do
          Begin
           { Set things up }
            Destination_Origin.X := Left;
            Destination_Origin.Y := Row;
           { Clear the Row }
            If not FillConsoleOutputCharacter( WinCon_Output, Space_Filler, Width,
                                              {$IfDef SpeedPascal}
                                               LongInt( Destination_Origin ), Number_Written )
                                              {$Else}
                                               Destination_Origin, Number_Written )
                                              {$EndIf}
              then
                Begin
                  My_Result := GetLastError;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': FillConsoleOutputCharacter error ', My_Result );
                 {$EndIf}
                  Internal_Clear_Window := My_Result;
                  Exit;
                End;
            If not FillConsoleOutputAttribute( WinCon_Output, Information.wAttributes, Width,
                                              {$IfDef SpeedPascal}
                                               LongInt( Destination_Origin ), Number_Written )
                                              {$Else}
                                               Destination_Origin, Number_Written )
                                              {$EndIf}
              then
                Begin
                  My_Result := GetLastError;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': FillConsoleOutputAttribute error ', My_Result );
                 {$EndIf}
                  Internal_Clear_Window := My_Result;
                  Exit;
                End;
          End;
       { Move Cursor to the top corner }
        Cursor_Position.X := Left;
        Cursor_Position.Y := Top;
        If not SetConsoleCursorPosition( WinCon_Output,
                                        {$IfDef SpeedPascal}
                                         LongWord( Cursor_Position ) )
                                        {$Else}
                                         Cursor_Position )
                                        {$EndIf}
          then
            Begin
             {Don't halt, could just be out of range }
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleCursorPosition error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_Clear_Window := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Window type - Clear window.

    This function clears the window on
    the screen.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Window_Type.Clear_Window: LongInt;
      Const
        Title = 'Window_Type.Clear_Window';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the default return code }
        Clear_Window := 0;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              Clear_Window := My_Result;
              Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the text attribute just in case it was changed }
        My_Result := Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_SetAttribute error ', My_Result );
             {$EndIf}
              Clear_Window := My_Result;
              My_Result := Release_Fast;
              Internal_Set_Error( My_Result );
              Exit;
            End;
       { Call the internal procedure }
        My_Result := Internal_Clear_Window;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Clear_Window error ', My_Result );
             {$EndIf}
              Clear_Window := My_Result;
            End;
        Internal_Set_Error( My_Result );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Clear_Window := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Goto X & Y.

    This function moves the cursor to the
    screen's absolute location regardless of any
    defined screen window.   It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_GotoXY( X, Y: Byte ): LongInt;
      Const
        Title = 'Window_Type.Internal_GotoXY';
      Var
        My_Result: LongInt;
        Cursor_Position: Coord;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        My_Result := 0;
       { Get the cursor information from the system }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_GotoXY := My_Result;
              Exit;
            End;
       { Absolute coordinates }
         If X > Pred( Information.dwSize.X )
           then
             Cursor_Position.X := Pred( Information.dwSize.X )
           else
             Cursor_Position.X := X;
        If Y > Pred( Information.dwSize.Y )
          then
            Cursor_Position.Y := Pred( Information.dwSize.Y )
          else
            Cursor_Position.Y := Y;
       { Move the cursor }
        If not SetConsoleCursorPosition( WinCon_Output,
                                        {$IfDef SpeedPascal}
                                         LongWord( Cursor_Position ) )
                                        {$Else}
                                         Cursor_Position )
                                        {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleCursorPosition error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_GotoXY := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Window type - Goto X & Y.

    This function moves the cursor to
    the screen's absolute location
    regardless of any defined screen
    window.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Window_Type.GotoXY( X, Y: Byte ): LongInt;
      Const
        Title = 'Window_Type.GotoXY';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check the range of X }
        If ( X < 1 ) or ( Y < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Range check error' );
             {$EndIf}
              GotoXY := Range_Check_Error;
              Internal_Set_Error( Range_Check_Error );
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              GotoXY := My_Result;
              Internal_Set_Error( My_Result );
              Exit;
            End;
       { Move the cursor }
        My_Result := Internal_GotoXY( Pred( Left + X ), Pred( Top + Y ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        GotoXY := My_Result;
        Internal_Set_Error( My_Result );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              GotoXY := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal get X & Y.

    This function reads the cursor location of the
    screen cursor in relative coordinates.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Window_Type.Internal_GetXY( Var X, Y: Byte ): LongInt;
      Const
        Title = 'Window_Type.Internal_GetXY';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        My_Result := 0;
       { Get the cursor information from the system }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_GetXY := My_Result;
              Exit;
            End;
       { Calculate cursor coordinate }
        X := Information.dwCursorPosition.X - Left;
        Y := Information.dwCursorPosition.Y - Top;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '  absolute X is ', Information.dwCursorPosition.X );
        TWriteLnInt( Trace_File, Title + '  relative X is ', X );
        TWriteLnInt( Trace_File, Title + '  absolute Y is ', Information.dwCursorPosition.Y );
        TWriteLnInt( Trace_File, Title + '  relative Y is ', Y );
       {$EndIf}
       { Set the return code }
        Internal_GetXY := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal scroll up.

    This function scrolls the window up from the
    bottom to the given line.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_ScrollUp( Y: Byte ): LongInt;
      Const
        Title = 'Window_Type.Internal_ScrollUp';
      Var
        My_Result: LongInt;
        Fill: Char_Info;
        Scroll_Rectangle: Small_Rect;
        Destination_Origin: Coord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Y < Top ) or ( Y > Bottom )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Row out of range.' );
             {$EndIf}
              Internal_ScrollUp := Range_Check_Error;
              Exit;
            End;
       { Initialize the variable }
        My_Result := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '  Left is ', Left );
        TWriteLnInt( Trace_File, Title + '  Top is ', Y );
        TWriteLnInt( Trace_File, Title + '  Right is ', Right );
        TWriteLnInt( Trace_File, Title + '  Bottom is ', Bottom );
       {$EndIf}
        Scroll_Rectangle.Top := Succ( Y );
        Scroll_Rectangle.Left := Left;
        Scroll_Rectangle.Right := Right;
        Scroll_Rectangle.Bottom := Bottom;
        Destination_Origin.X := Left;
        Destination_Origin.Y := Y;
       {$IfDef SpeedPascal}
        Fill.Char.AsciiChar := ' ';
       {$Else}
        Fill.AsciiChar := ' ';
       {$EndIf} {SP}
        Fill.Attributes := TextAttr;
        If not ScrollConsoleScreenBuffer( WinCon_Output, Scroll_Rectangle,
                                         {$IfDef FreePascal}
                                          Nil_Rect^, Destination_Origin, Fill )
                                         {$Else}
                                         {$IfDef SpeedPascal}
                                          Nil, LongWord( Destination_Origin ), Fill )
                                         {$Else}
                                          Nil, Destination_Origin, Fill )
                                         {$EndIf} {SP}
                                         {$EndIf} {FP}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ScrollConsoleScreeenBuffer error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_ScrollUp := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal scroll down.

    This function scrolls the window down from the
    given line to the bottom.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_ScrollDown( Y: Byte ): LongInt;
      Const
        Title = 'Window_Type.Internal_ScrollDown';
      Var
        My_Result: LongInt;
        Fill: Char_Info;
        Scroll_Rectangle: Small_Rect;
        Destination_Origin: Coord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Y < Top ) or ( Y > Bottom )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Row out of range.' );
             {$EndIf}
              Internal_ScrollDown := Range_Check_Error;
              Exit;
            End;
       { Initialize variable }
        My_Result := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '  Left is ', Left );
        TWriteLnInt( Trace_File, Title + '  Top is ', Y );
        TWriteLnInt( Trace_File, Title + '  Right is ', Right );
        TWriteLnInt( Trace_File, Title + '  Bottom is ', Bottom );
       {$EndIf}
        Scroll_Rectangle.Top := Y;
        Scroll_Rectangle.Left := Left;
        Scroll_Rectangle.Right := Right;
        Scroll_Rectangle.Bottom := Pred( Bottom );
        Destination_Origin.X := Left;
        Destination_Origin.Y := Succ( Y );
       {$IfDef SpeedPascal}
        Fill.Char.AsciiChar := ' ';
       {$Else}
        Fill.AsciiChar := ' ';
       {$EndIf} {SP}
        Fill.Attributes := TextAttr;
        If not ScrollConsoleScreenBuffer( WinCon_Output, Scroll_Rectangle,
                                         {$IfDef FreePascal}
                                          Nil_Rect^, Destination_Origin, Fill )
                                         {$Else}
                                         {$IfDef SpeedPascal}
                                          Nil, LongWord( Destination_Origin ), Fill )
                                         {$Else}
                                          Nil, Destination_Origin, Fill )
                                         {$EndIf} {SP}
                                         {$EndIf} {FP}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ScrollConsoleScreeenBuffer error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_ScrollDown := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Window type - Internal clear to end of Line.

    This function clears the row in the window to the end of
    the line from the given location.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Window_Type.Internal_ClrEOL( X, Y: Byte; Attribute: Word ): LongInt;
      Const
        Title = 'Window_Type.Internal_ClrEOL';
      Var
        Number_Written,
        Amount_To_Write: LongWord;
        My_Result: LongInt;
        Destination_Origin: Coord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        My_Result := 0;
       { Set things up }
        If ( X < Left ) or ( X > Right ) or ( Y < Top ) or ( Y > Bottom )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Location out of range.' );
             {$EndIf}
              Internal_ClrEoL := Range_Check_Error;
              Exit;
            End;
        Destination_Origin.X := X;
        Destination_Origin.Y := Y;
       { Calculate Width }
        Amount_To_Write := Succ( Right - X );
       { Clear the line }
        If not FillConsoleOutputCharacter( WinCon_Output, Space_Filler, Amount_To_Write,
                                          {$IfDef SpeedPascal}
                                           LongWord( Destination_Origin ), Number_Written )
                                          {$Else}
                                           Destination_Origin, Number_Written )
                                          {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': FillConsoleOutputCharacter error ', My_Result );
             {$EndIf}
            End;
        If not FillConsoleOutputAttribute( WinCon_Output, Attribute, Amount_To_Write,
                                          {$IfDef SpeedPascal}
                                           LongWord( Destination_Origin ), Number_Written )
                                          {$Else}
                                           Destination_Origin, Number_Written )
                                          {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': FillConsoleOutputAttribute error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_ClrEoL := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Clear Beginning of Line.

    This function clears the row in the window to
    the beginning of the line from the given
    location.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Window_Type.Internal_ClrBOL( X, Y: Byte; Attribute: Word ): LongInt;
      Const
        Title = 'Window_Type.Internal_ClrBOL';
      Var
        Number_Written,
        Amount_To_Write: LongWord;
        My_Result: LongInt;
        Destination_Origin: Coord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        My_Result := 0;
       { Set things up }
        If ( X < Left ) or ( X > Right ) or ( Y < Top ) or ( Y > Bottom )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Location out of range.' );
             {$EndIf}
              Internal_ClrBoL := Range_Check_Error;
              Exit;
            End;
        Destination_Origin.X := Left;
        Destination_Origin.Y := Y;
       { Calculate Width }
        Amount_To_Write := Succ( X - Left );
       { Clear the line }
        If not FillConsoleOutputCharacter( WinCon_Output, Space_Filler, Amount_To_Write,
                                          {$IfDef SpeedPascal}
                                           LongWord( Destination_Origin ), Number_Written )
                                          {$Else}
                                           Destination_Origin, Number_Written )
                                          {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': FillConsoleOutputCharacter error ', My_Result );
             {$EndIf}
            End;
        If not FillConsoleOutputAttribute( WinCon_Output, Attribute, Amount_To_Write,
                                          {$IfDef SpeedPascal}
                                           LongWord( Destination_Origin ), Number_Written )
                                          {$Else}
                                           Destination_Origin, Number_Written )
                                          {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': FillConsoleOutputAttribute error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_ClrBoL := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Delete Line.

    This function basically scrolls the window up
    to the line the cursor is on.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_DelLine: LongInt;
      Const
        Title = 'Window_Type.Internal_DelLine';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_DelLine := My_Result;
              Exit;
            End;
       { Do the scrolling }
        My_Result := Internal_ScrollUp( Information.dwCursorPosition.Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_ScrollUp error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_DelLine := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Insert Line.

    This function basically scrolls the window
    down from the line the cursor is on.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Window_Type.Internal_InsLine: LongInt;
      Const
        Title = 'Window_Type.Internal_InsLine';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_InsLine := My_Result;
              Exit;
            End;
       { Do the scrolling }
        My_Result := Internal_ScrollDown( Information.dwCursorPosition.Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_ScrollDown error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_InsLine := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Window type - Where X.

    This function returns the X
    coordinate of the cursor in the
    window.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Window_Type.WhereX( Var X: Byte ): LongInt;
      Const
        Title = 'Window_Type.WhereX';
      Var
        My_Result: LongInt;
        Y: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              WhereX := My_Result;
              Internal_Set_Error( My_Result );
              Exit;
            End;
       { Get the cursor information from the system }
        My_Result := Internal_GetXY( X, Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', My_Result );
             {$EndIf}
            End;
       { Adjust X to what's expected by program }
        Inc( X );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' is ', X );
       {$EndIf}
       { Set the return code }
        WhereX := My_Result;
        Internal_Set_Error( My_Result );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              WhereX := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Window type - Where Y.

    This function returns the Y
    coordinate of the cursor in the
    window.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Window_Type.WhereY( Var Y: Byte ): LongInt;
      Const
        Title = 'Window_Type.WhereY';
      Var
        My_Result: LongInt;
        X: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              WhereY := My_Result;
              Internal_Set_Error( My_Result );
              Exit;
            End;
       { Get the cursor information from the system }
        My_Result := Internal_GetXY( X, Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', My_Result );
             {$EndIf}
            End;
       { Adjust Y to what's expected by program }
        Inc( Y );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' is ', Y );
       {$EndIf}
       { Set the return code }
        WhereY := My_Result;
        Internal_Set_Error( My_Result );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              WhereY := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Window type - Window.

    This function sets the working
    window in the screen to the defined
    location.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Window_Type.Window( X1, Y1, X2, Y2: Byte ): LongInt;
      Const
        Title = 'Window_Type.Window';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Window := 0;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              Window := My_Result;
              Internal_Set_Error( My_Result );
              Exit;
            End;
       { Get Screen buffer information }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Window := My_Result;
              Internal_Set_Error( My_Result );
              My_Result := Release_Fast;
              Exit;
            End;
       { Clip the parameters to screen size }
        Dec( X1 );
        Dec( Y1 );
        If X2 >= Information.dwSize.X
          then
            X2 := Pred( Information.dwSize.X )
          else
            Dec( X2 );
        If Y2 >= Information.dwSize.Y
          then
            Y2 := Pred( Information.dwSize.Y )
          else
            Dec( Y2 );
       { One final check }
        If ( X2 >= X1 ) and ( Y2 >= Y1 )
          then
            Begin
             { We're good to go }
              Top := Y1;
              Left := X1;
              Right := X2;
              Bottom := Y2;
              WindMin := ( Y1 shl 8 ) or X1;
              WindMax := ( Y2 shl 8 ) or X2;
             { Set cursor to top left of window }
              My_Result := Internal_GotoXY( Left, Top );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
                   {$EndIf}
                  End
            End;
       { Set the return code }
        Window := My_Result;
        Internal_Set_Error( My_Result );
       { Done, release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Window := My_Result;
              Internal_Set_Error( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Window type - Internal write character.

    This function puts a character in the current window at
    the current cursor position, and moves the cursor to the
    next available space.  If it's at the bottom of the
    screen, it scrolls the screen up and makes a new line.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function Window_Type.Internal_WriteChar( Character: Char ): LongInt;
      Const
        Title = 'Window_Type.Internal_WriteChar';
      Var
        My_Result: LongInt;
        Number_Written: LongWord;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Get Screen buffer information }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_WriteChar := My_Result;
              Exit;
            End;
       { Write the character on the screen }
        If ( Information.dwCursorPosition.X < Right )
          then
            Begin
             { Let the system do it and adjust the cursor }
              If not WriteConsole( WinCon_Output,
                                  {$IfDef SpeedPascal}
                                   Character, 1, Number_Written, Nil )
                                  {$Else}
                                   @Character, 1, Number_Written, Nil )
                                  {$EndIf}
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': WriteConsole error ', My_Result );
                   {$EndIf}
                    Internal_WriteChar := My_Result;
                    Exit;
                  End;
            End
          else
            Begin
             { We're at the end of the line, we'll write out the output without cursor control }
              If not WriteConsoleOutputCharacter( WinCon_Output,
                                                 {$IfDef SpeedPascal}
                                                  Character, 1, LongWord( Information.dwCursorPosition ), Number_Written )
                                                 {$Else}
                                                  @Character, 1, Information.dwCursorPosition, Number_Written )
                                                 {$EndIf}
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': WriteConsoleOutputCharacter error ', My_Result );
                   {$EndIf}
                    Internal_WriteChar := My_Result;
                    Exit;
                  End;
              If not WriteConsoleOutputAttribute( WinCon_Output,
                                                 {$IfDef SpeedPascal}
                                                  Information.wAttributes, 1, LongWord( Information.dwCursorPosition ), Number_Written )
                                                 {$Else}
                                                  @Information.wAttributes, 1, Information.dwCursorPosition, Number_Written )
                                                 {$EndIf}
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': WriteConsoleOutputAttribute error ', My_Result );
                   {$EndIf}
                    Internal_WriteChar := My_Result;
                    Exit;
                  End;
            End;
        Inc( Information.dwCursorPosition.X );
       { Move the cursor for the next position }
        If Information.dwCursorPosition.X > Right
          then
            Begin
             { We're at the last position in the Row }
              If Information.dwCursorPosition.Y >= Bottom
                then
                  Begin
                   { If we're not at the end of the Screen line, scroll up, otherwise WriteConsole already did it }
                    My_Result := Internal_ScrollUp( Top );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Internal_ScrollUp error ', My_Result );
                         {$EndIf}
                          Internal_WriteChar := My_Result;
                          Exit;
                        End;
                  End
                else
                  Inc( Information.dwCursorPosition.Y );
             { Move cursor to the beginning of the row }
              My_Result := Internal_GotoXY( Left, Information.dwCursorPosition.Y );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Internal_WriteChar := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Carriage Return.

    This function moves the cursor back to the
    beginning of the current line.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_CarriageReturn: LongInt;
      Const
        Title = 'Window_Type.Internal_CarriageReturn';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_CarriageReturn := My_Result;
              Exit;
            End;
       { Move cursor back to beginning of line }
        My_Result := Internal_GotoXY( Left, Information.dwCursorPosition.Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_CarriageReturn := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Backspace.

    This function moves the cursor back towards
    the beginning of the current line unless it's
    already there in which case it exits.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Window_Type.Internal_BackSpace: LongInt;
      Const
        Title = 'Window_Type.Internal_BackSpace';
      Var
        My_Result: LongInt;
        Fill: Char_Info;
        Scroll_Rectangle: Small_Rect;
        Destination_Origin: Coord;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_BackSpace := My_Result;
              Exit;
            End;
       { If Cursor's not at the beginning of the line }
        If Information.dwCursorPosition.X > Left
          then
            Begin
             { Scroll the line leftward }
              Scroll_Rectangle.Top := Information.dwCursorPosition.Y;
              Scroll_Rectangle.Left := Succ( Information.dwCursorPosition.X );
              Scroll_Rectangle.Right := Right;
              Scroll_Rectangle.Bottom := Information.dwCursorPosition.Y;
              Destination_Origin.X := Information.dwCursorPosition.X;
              Destination_Origin.Y := Information.dwCursorPosition.Y;
             {$IfDef SpeedPascal}
              Fill.Char.AsciiChar := ' ';
             {$Else}
              Fill.AsciiChar := ' ';
             {$EndIf} {SP}
              Fill.Attributes := Information.wAttributes;
              If not ScrollConsoleScreenBuffer( WinCon_Output, Scroll_Rectangle,
                                               {$IfDef FreePascal}
                                                Nil_Rect^, Destination_Origin, Fill )
                                               {$Else}
                                               {$IfDef SpeedPascal}
                                                Nil, LongWord( Destination_Origin ), Fill )
                                               {$Else}
                                                Nil, Destination_Origin, Fill )
                                               {$EndIf} {SP}
                                               {$EndIf} {FP}
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': ScrollConsoleScreeenBuffer error ', My_Result );
                   {$EndIf}
                    Internal_BackSpace := My_Result;
                    Exit;
                  End;
             { Move cursor back towards the beginning of line }
              Dec( Information.dwCursorPosition.X );
              My_Result := Internal_GotoXY( Information.dwCursorPosition.X, Information.dwCursorPosition.Y );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Internal_BackSpace := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Line Feed.

    This function moves the cursor down one line
    but scolls the window if it's at the bottom.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Window_Type.Internal_LineFeed: LongInt;
      Const
        Title = 'Window_Type.Internal_LineFeed';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_LineFeed := My_Result;
              Exit;
            End;
       { If not at the bottom of window, }
        If Information.dwCursorPosition.Y < Bottom
          then
            Begin
             { Move the cursor down one line }
              Inc( Information.dwCursorPosition. Y );
              My_Result := Internal_GotoXY( Information.dwCursorPosition.X, Information.dwCursorPosition.Y );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
             { Simply scoll the window up one line }
              My_Result := Internal_ScrollUp( Top );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
                   {$EndIf}
                  End;
             { Just to be sure }
              If Information.dwCursorPosition.Y > Bottom
                then
                  My_Result := Internal_GotoXY( Information.dwCursorPosition.X, Bottom );
            End;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_LineFeed := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Reset Window.

    This function resets the window to the given
    mode. As defined in the CRT unit, it also
    resizes the Window, Moves the cursor and
    clears the screen.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_ResetWindow( Mode: Word ): LongInt;
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
        New_Window: Small_Rect;
        New_Size: Coord;
        Hold_X,
        Hold_Y: Word;

     (* This function fixes the size if the system doesn't support it *)
      Function Fix_Size: LongInt;
        Const
          Title = 'Window_Type.Internal_ResetWindow.Fix_Size';
        Var
          Error_Code: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
            then
              Begin
                Error_Code := GetLastError;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', Error_Code );
               {$EndIf}
                Fix_Size := Error_Code;
                Exit;
              End;
          If New_Window.Right > Information.dwMaximumWindowSize.X
            then
              New_Window.Right := Information.dwMaximumWindowSize.X;
          If New_Window.Bottom > Information.dwMaximumWindowSize.Y
            then
              New_Window.Bottom := Information.dwMaximumWindowSize.Y;
         { Set return code }
          Fix_Size := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Window_Type.Internal_ResetWindow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { The top and right will be zero }
        New_Window.Top := 0;
        New_Window.Left := 0;
       { Process the Byte size Modes }
        Case ( Mode and $FF ) of
          CO40:
            Begin {40x25 color}
             { Define the window size on the screen }
              New_Window.Right := 39;
              New_Window.Bottom := 24;
             { As defined in the CRT documentation }
              CheckSnow := True;
            End;
          BW40:
            Begin {40x25 bw}
             { Define the window size on the screen }
              New_Window.Right := 39;
              New_Window.Bottom := 24;
             { As defined in the CRT documentation }
              CheckSnow := False;
            End;
          Mono,
          BW80:
            Begin {80x25 bw}
             { Define the window size on the screen }
              New_Window.Right := 79;
              New_Window.Bottom := 24;
             { As defined in the CRT documentation }
              CheckSnow := False;
            End;
          CO80:
            Begin
             { Define the window size on the screen }
              New_Window.Right := 79;
             { Define the buffer size for the window }
              New_Size.X := 80;
              If ( Mode and $FF00 ) <> 0
                then
                  Begin {80x43, 80x50 color }
                    New_Window.Bottom := 49;
                  End
                else
                  Begin {80x25 color }
                   { Define the window size on the screen }
                    New_Window.Bottom := 24;
                  End;
             { As defined in the CRT documentation }
              CheckSnow := True;
            End;
          else
            Begin
             { Define the window size on the screen }
              New_Window.Right := 79;
              New_Window.Bottom := 24;
             { As defined in the CRT documentation }
              CheckSnow := False;
            End;
        End; {Case}
       { Process the WORD size modes }
        Case Mode of
          C80x60:
            Begin
              New_Window.Right := 79;
              New_Window.Bottom := 59;
              CheckSnow := True;
              My_Result := Fix_Size;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FixSize error ', My_Result );
                   {$EndIf}
                    Internal_ResetWindow := My_Result;
                    Exit;
                  End;
            End;
          C132x25:
            Begin
              New_Window.Right := 131;
              New_Window.Bottom := 24;
              CheckSnow := True;
              My_Result := Fix_Size;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FixSize error ', My_Result );
                   {$EndIf}
                    Internal_ResetWindow := My_Result;
                    Exit;
                  End;
            End;
          C132x43:
            Begin
              New_Window.Right := 131;
              New_Window.Bottom := 42;
              CheckSnow := True;
              My_Result := Fix_Size;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FixSize error ', My_Result );
                   {$EndIf}
                    Internal_ResetWindow := My_Result;
                    Exit;
                  End;
            End;
          C132x50:
            Begin
              New_Window.Right := 131;
              New_Window.Bottom := 49;
              CheckSnow := True;
              My_Result := Fix_Size;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FixSize error ', My_Result );
                   {$EndIf}
                    Internal_ResetWindow := My_Result;
                    Exit;
                  End;
            End;
          C132x60:
            Begin
              New_Window.Right := 131;
              New_Window.Bottom := 59;
              CheckSnow := True;
              My_Result := Fix_Size;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FixSize error ', My_Result );
                   {$EndIf}
                    Internal_ResetWindow := My_Result;
                    Exit;
                  End;
            End;
        End; {case}
       { Let's set the screen buffer to the size we started with }
        If not SetConsoleScreenBufferSize( WinCon_Output,
                                          {$IfDef SpeedPascal}
                                           LongInt( Original_Size ) )
                                          {$Else}
                                           Original_Size  )
                                          {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleScreenBufferSize error ', My_Result );
             {$EndIf}
              Internal_ResetWindow := My_Result;
              Exit;
            End;
       { Then we can set the window size }
        If not SetConsoleWindowInfo( WinCon_Output, True, New_Window )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleWindowInfo error ', My_Result );
             {$EndIf}
              Internal_ResetWindow := My_Result;
              Exit;
            End;
       { Finally we're allowed to reset the buffer dimensions }
        New_Size.X := Succ( New_Window.Right );
        New_Size.Y := Succ( New_Window.Bottom );
        If not SetConsoleScreenBufferSize( WinCon_Output,
                                          {$IfDef SpeedPascal}
                                           LongWord( New_Size ) )
                                          {$Else}
                                           New_Size )
                                          {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleScreenBuffer_Size error ', My_Result );
             {$EndIf}
              Internal_ResetWindow := My_Result;
              Exit;
            End;
       { Set up LastMode to work like as defined in the CRT Unit }
        LastMode := Current_Mode;
        Current_Mode := Mode;
       { Reset the window to the whole screen buffer }
       { Read console Information, just to be sure it's right }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_ResetWindow := My_Result;
              Exit;
            End;
       { Get the real size of the screen buffer}
        Hold_X := Pred( Information.dwSize.X );
        Hold_Y := Pred( Information.dwSize.Y );
       { Clip the window sizes to what's possible with bytes }
        If Hold_X > $FF
          then
            Hold_X := $FF;
        If Hold_Y > $FF
          then
            Hold_Y := $FF;
       { These will hold the window coordinates }
        Top := 0;
        Left := 0;
        Right := Hold_X;
        Bottom := Hold_Y;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ':  New Top is ', Top );
        TWriteLnInt( Trace_File, Title + ':  New Left is ', Left );
        TWriteLnInt( Trace_File, Title + ':  New Right is ', Right );
        TWriteLnInt( Trace_File, Title + ':  New Bottom is ', Bottom );
       {$EndIf}
       { Set WindMin and WindMax to reflect internal values }
        WindMin := 0;
        WindMax := ( Hold_Y shl 8 ) or Hold_X;
       { Reset the attribute value }
        TextAttr := Start_TextAttr and $FF;
       { Now set the hardware }
        If not SetConsoleTextAttribute( WinCon_Output, Start_TextAttr )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleTextAttribute error ', My_Result );
             {$EndIf}
              Internal_ResetWindow := My_Result;
              Exit;
            End;
       { Move the cursor to the top left position in the window }
        My_Result := Internal_GotoXY( Left, Top );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_ResetWindow := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal KeyPressed.

    This function returns true if there is a key-
    stroke waiting in the console input queue,
    otherwise it returns False.

*************************************************)

    Function Window_Type.Internal_KeyPressed: Boolean;
      Const
        Title = 'Window_Type.Internal_KeyPressed';
        Max_Records = 50;
      Var
        Number,
        Indexer,
        NewMode,
        SaveMode: LongWord;
        My_Result: LongInt;
        My_Records: packed Array[ 1 .. Max_Records ] of Input_Record;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { See if we need to change the input mode }
        If Need_To_Change_Mode
          then
            Begin
             { Save the current Input_Mode }
              If not GetConsoleMode( WinCon_Input, SaveMode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': GetConsoleMode error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Set_Error( My_Result );
                    Internal_KeyPressed := False;
                    Internal_Beep( 1000, 1000 );
                    Exit;
                   {$EndIf} {Beep}
                    RunError( My_Result );
                  End;
             { We're changing the input mode so that we can read characters }
              NewMode := Change_Mode;
             { Set the mode for immediate buffer read }
              If not SetConsoleMode( WinCon_Input, NewMode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SetConsoleMode error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Set_Error( My_Result );
                    Internal_KeyPressed := False;
                    Internal_Beep( 1000, 1000 );
                    Exit;
                   {$EndIf} {Beep}
                    RunError( My_Result );
                  End;
            End;
       { Now try to look at the input buffer }
        If not GetNumberOfConsoleInputEvents( WinCon_Input, Number )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetNumberOfConsoleInputEvents error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              Internal_Set_Error( My_Result );
              Internal_KeyPressed := False;
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': GetNumberOfConsoleInputEvents result is ', Number );
       {$EndIf}
        Internal_KeyPressed := False;
        If Number > 0
          then
            Begin
             { There's input in the buffer, let's have a peek inside }
              If Number > Max_Records
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Exceeded Max_Records...', Number );
                   {$EndIf}
                  End;
              If not PeekConsoleInput( WinCon_Input, My_Records[ 1 ], Max_Records, Number )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': PeekConsoleInput error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Set_Error( My_Result );
                    Internal_KeyPressed := False;
                    Internal_Beep( 1000, 1000 );
                    Exit;
                   {$EndIf} {Beep}
                    RunError( My_Result );
                  End;
             { Scan through the buffer for a keypress event }
              Indexer := 1;
              While Indexer <= Number do
                Begin
                  If My_Records[ Indexer ].EventType = Key_Event
                    then
                     {$IfDef VirtualPascal}
                      With My_Records[ Indexer ].KeyEvent do
                     {$Else}
                      With My_Records[ Indexer ].Event.KeyEvent do
                     {$EndIf}
                        If BKeyDown { Currently, only goes downs, not ups }
                          then
                            Begin
                              Internal_KeyPressed := True;
                              Indexer := Succ( Number );
                            End;
                  Inc( Indexer );
                End;
            End;
       { Change the mode back again to Original mode }
        If Need_To_Change_Mode
          then
            Begin
             { Set the mode back to what it was }
              If not SetConsoleMode( WinCon_Input, SaveMode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SetConsoleMode2 error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Set_Error( My_Result );
                    Internal_KeyPressed := False;
                    Internal_Beep( 1000, 1000 );
                    Exit;
                   {$EndIf} {Beep}
                    RunError( My_Result );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Get Key.

    This function reads one keystroke from the
    input buffer.  The normal keystrokes are
    returned in the first value, but if it's an
    extended code, it returns the value in the
    second value.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Window_Type.Internal_GetKey( Var Value1, Value2: Char ): LongInt;
      Const
        Title = 'Window_Type.Internal_GetKey';
      Var
        Number,
        NewMode,
        SaveMode: LongWord;
        My_Result: LongInt;
        My_Record: Input_Record;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { See if we need to change the input mode }
        If Need_To_Change_Mode
          then
            Begin
             { Save the current Input_Mode }
              If not GetConsoleMode( WinCon_Input, SaveMode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': GetConsoleMode error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Beep( 1000, 1000 );
                   {$EndIf} {Beep}
                    Internal_GetKey := My_Result;
                    Exit;
                  End;
             { We're changing the input mode so that we can read characters }
              NewMode := Change_Mode;
             { Set the mode for immediate buffer read }
              If not SetConsoleMode( WinCon_Input, NewMode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SetConsoleMode error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Beep( 1000, 1000 );
                   {$EndIf} {Beep}
                    Internal_GetKey := My_Result;
                    Exit;
                  End;
            End;
       { Initialize our internal variables }
        Value1 := #0;
        Value2 := #0;
       { Here we start looking through the input buffer, until we get a keystroke }
        While ( Value1 = #0 ) and ( Value2 = #0 ) do
          Begin
            If not ReadConsoleInput( WinCon_Input, My_Record, 1, Number )
              then
                Begin
                  My_Result := GetLastError;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ReadConsoleInput error ', My_Result );
                 {$EndIf}
                 {$IfDef Beep}
                  Internal_Beep( 1000, 1000 );
                 {$EndIf} {Beep}
                  Internal_GetKey := My_Result;
                  Exit;
                End;
            Case My_Record.EventType of
              Key_Event:
               {$IfDef VirtualPascal}
                With My_Record.KeyEvent do
               {$Else}
                With My_Record.Event.KeyEvent do
               {$EndIf} {VP}
                  Begin
                   { Currently only count down strokes not up }
                   {$IfDef SpeedPascal}
                    If BKeyDown and ( UChar.AsciiChar <> #0 )
                      then
                        Value1 := UChar.AsciiChar;
                   {$Else}
                    If BKeyDown and ( AsciiChar <> #0 )
                      then
                        Value1 := AsciiChar;
                   {$EndIf} {SP}
                   { Now lets check the function keys }
                    If BkeyDown
                      then
                        Case wVirtualKeyCode of
                          Vk_Back:
                            Value1 := Delete_Arrow_Key;
                          Vk_Tab:
                            Begin
                              Value1 := Tab_Key;
                              If Shift_On
                                then
                                  Begin
                                    Value1 := #0;
                                    Value2 := Shift_Tab_Key;
                                  End;
                            End;
                          Vk_Return:
                            Value1 := Enter_Key;
                         {Vk_Clear: Value2 := ? }
                         {Vk_Cancel: Value2 := Control/Break }
                         {Vk_Pause: Value2 := Pause/Break? }
                          vk_Escape:
                            Value1 := Escape_Key;
                          Vk_Prior:
                            Begin
                              Value2 := Page_Up_Key;
                              If Control_On
                                then
                                  Value2 := Control_Page_Up_Key;
                            End;
                          Vk_Next:
                            Begin
                              Value2 := Page_Down_Key;
                              If Control_On
                                then
                                  Value2 := Control_Page_Down_Key;
                            End;
                          Vk_End:
                            Begin
                              Value2 := End_Key;
                              If Control_On
                                then
                                  Value2 := Control_End_Key;
                            End;
                          Vk_Home:
                            Begin
                              Value2 := Home_Key;
                              If Control_On
                                then
                                  Value2 := Control_Home_Key;
                            End;
                          Vk_Left:
                            Begin
                              Value2 := Left_Arrow_Key;
                              If Control_On
                                then
                                  Value2 := Control_Left_Arrow_Key;
                            End;
                          Vk_Right:
                            Begin
                              Value2 := Right_Arrow_Key;
                              If Control_On
                                then
                                  Value2 := Control_Right_Arrow_Key;
                            End;
                          Vk_Up:
                            Value2 := Up_Arrow_Key;
                          Vk_Down:
                            Value2 := Down_Arrow_Key;
                         { Vk_Select: Return_Value := Select_Key; }
                          Vk_Print:
                            Value2 := Control_P_Key;
                         { Vk_Execute: Return_Value := Execute_Key; }
                          Vk_Snapshot:
                            Begin
                             { Value2 := Print_Screen_Key; }
                              If Control_On
                                then
                                  Value2 := Control_Print_Screen_Key;
                            End;
                          Vk_Insert:
                            Value2 := Insert_Key;
                          Vk_Delete:
                            Value2 := Delete_Key;
                          $41 .. $5A: {A..Z}
                            Begin
                              If Control_On
                                then
                                  Value2 := Control_Letter_Array[ wVirtualKeyCode - $41 ];
                              If Alternate_On
                                then
                                  Value2 := Alternate_Letter_Array[ wVirtualKeyCode - $41 ];
                            End;
                          $30 .. $39: {0..9}
                            Begin
                              If Alternate_On
                                then
                                  Value2 := Alternate_Number_Array[ wVirtualKeyCode - $30 ];
                            End;
                          Vk_F1,
                          Vk_Help:
                            Begin
                              Value2 := F1_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F1_Key;
                              If Control_On
                                then
                                  Value2 := Control_F1_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F1_Key;
                            End;
                          Vk_F2:
                            Begin
                              Value2 := F2_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F2_Key;
                              If Control_On
                                then
                                  Value2 := Control_F2_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F2_Key;
                            End;
                          Vk_F3:
                            Begin
                              Value2 := F3_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F3_Key;
                              If Control_On
                                then
                                  Value2 := Control_F3_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F3_Key;
                            End;
                          Vk_F4:
                            Begin
                              Value2 := F4_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F4_Key;
                              If Control_On
                                then
                                  Value2 := Control_F4_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F4_Key;
                            End;
                          Vk_F5:
                            Begin
                              Value2 := F5_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F5_Key;
                              If Control_On
                                then
                                  Value2 := Control_F5_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F5_Key;
                            End;
                          Vk_F6:
                            Begin
                              Value2 := F6_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F6_Key;
                              If Control_On
                                then
                                  Value2 := Control_F6_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F6_Key;
                            End;
                          Vk_F7:
                            Begin
                              Value2 := F7_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F7_Key;
                              If Control_On
                                then
                                  Value2 := Control_F7_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F7_Key;
                            End;
                          Vk_F8:
                            Begin
                              Value2 := F8_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F8_Key;
                              If Control_On
                                then
                                  Value2 := Control_F8_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F8_Key;
                            End;
                          Vk_F9:
                            Begin
                              Value2 := F9_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F9_Key;
                              If Control_On
                                then
                                  Value2 := Control_F9_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F9_Key;
                            End;
                          Vk_F10:
                            Begin
                              Value2 := F10_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F10_Key;
                              If Control_On
                                then
                                  Value2 := Control_F10_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F10_Key;
                            End;
                          Vk_F11:
                            Begin
                              Value2 := F11_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F11_Key;
                              If Control_On
                                then
                                  Value2 := Control_F11_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F11_Key;
                            End;
                          Vk_F12:
                            Begin
                              Value2 := F12_Key;
                              If Shift_On
                                then
                                  Value2 := Shift_F12_Key;
                              If Control_On
                                then
                                  Value2 := Control_F12_Key;
                              If Alternate_On
                                then
                                  Value2 := Alternate_F12_Key;
                            End;
                        End; {Case}
                   { These we need to determine which state the key is in }
                    Case wVirtualKeyCode of
                      Vk_Capital:
                        Caplock_On := BKeyDown;
                      Vk_Menu:
                        Alternate_On := BKeyDown;
                      Vk_Shift,
                      Vk_LShift,
                      Vk_RShift:
                        Shift_On := BKeyDown;
                      Vk_Control,
                      Vk_LControl,
                      Vk_RControl:
                        Control_On := BKeyDown;
                      Vk_NumLock:
                        NumLock_On := BKeyDown;
                    End; {case}
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': ReadConsoleInput returned Key_Event ' + AsciiChar );
                   {$EndIf}
                  End;
              Focus_Event:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': ReadConsoleInput returned Focus_Event' );
                 {$EndIf}
                End;
              Menu_Event:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': ReadConsoleInput returned Menu_Event' );
                 {$EndIf}
                End;
             {$IfDef SpeedPascal}
              Mouse_Event:
             {$Else}
              _Mouse_Event:
             {$EndIf} {SP}
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': ReadConsoleInput returned Mouse_Event' );
                 {$EndIf}
                End;
              Window_Buffer_Size_Event:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': ReadConsoleInput returned Window_Buffer_Size_Event' );
                 {$EndIf}
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ReadConsoleInput returned other event ', My_Record.EventType );
                 {$EndIf}
                End;
            End; {case}
          End;
        If Value2 <> #0
          then
            Value1 := #0;
       { Change the mode back again to Original mode }
        If Need_To_Change_Mode
          then
            Begin
             { Set the mode back to what it was }
              If not SetConsoleMode( WinCon_Input, SaveMode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SetConsoleMode2 error ', My_Result );
                   {$EndIf}
                   {$IfDef Beep}
                    Internal_Beep( 1000, 1000 );
                   {$EndIf} {Beep}
                  End;
            End;
       { Set the return code }
        Internal_GetKey := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Read Key.

    This function reads one keystroke from the
    input buffer. If it's a function key, it
    returns #0 and sets up to return the function
    key on the next call to it as necessary to
    emulate the ReadKey function from TP's CRT
    unit.

*************************************************)

    Function Window_Type.Internal_ReadKey: Char;
      Const
        Title = 'Window_Type.Internal_ReadKey';
      Var
        My_Result: LongInt;
        Value1,
        Value2: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { First See if we're susposed to return an extended character}
        If Return_Value2 <> #0
          then
            Begin
              Internal_ReadKey := Return_Value2;
              Return_Value2 := #0;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' finished' );
             {$EndIf}
              Exit;
            End;
        My_Result := Internal_GetKey( Value1, Value2 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GetKey error ', My_Result );
             {$EndIf}
              Internal_ReadKey := ' ';
             {$IfDef Beep}
              Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
        If Value2 = #0
          then
            Internal_ReadKey := Value1
          else
            Begin
              Internal_ReadKey := #0;
              Return_Value2 := Value2;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Write String.

    This function writes a string into the window,
    at the given coordinates without effecting the
    cursor.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Window_Type.Internal_WriteString( Column, Row: Byte; My_String: String; Do_Attribute: Boolean ): LongInt;
      Const
        Title = 'Window_Type.Internal_WriteString';
      Var
        Number_Written: LongWord;
        My_Result: LongInt;
        Destination: Coord;
        String_Length,
        Screen_Length: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Get the length of both the string and the amount of screen available }
        String_Length := Length( My_String );
        Screen_Length := Succ( Right - Column );
       { If the string is empty, or we're out of the window, exit }
        If ( String_Length < 1 ) or ( Screen_Length < 1 ) or ( Row < Top ) or ( Row > Bottom ) or ( Column < Left )
          then
            Begin
              Internal_WriteString := Range_Check_Error;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { If the string is longer than the screen, only write the screen amount }
        If String_Length > Screen_Length
          then
            String_Length := Screen_Length;
       { Set up where to write to }
        Destination.X := Column;
        Destination.Y := Row;
       { Write out the string without cursor control }
        If not WriteConsoleOutputCharacter( WinCon_Output,
                                           {$IfDef SpeedPascal}
                                            CString( My_String[ 1 ] ), String_Length, LongWord( Destination ), Number_Written )
                                           {$Else}
                                            @My_String[ 1 ], String_Length, Destination, Number_Written )
                                           {$EndIf}
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': WriteConsoleOutputCharacter error ', My_Result );
             {$EndIf}
              Internal_WriteString := My_Result;
              Exit;
            End;
       { Write out the string attibutes without cursor control if requested }
        If Do_Attribute
          then
            If not FillConsoleOutputAttribute( WinCon_Output, TextAttr, String_Length,
                                              {$IfDef SpeedPascal}
                                               LongWord( Destination ), Number_Written )
                                              {$Else}
                                               Destination, Number_Written )
                                              {$EndIf}
              then
                Begin
                  My_Result := GetLastError;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': FillConsoleOutputAttribute error ', My_Result );
                 {$EndIf}
                End;
       { Set the return code }
        Internal_WriteString := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Get String.

    This function attempts to read in a string
    from the screen.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_GetString( Var Return_String: String ): LongInt;
      Const
        End_Keys = [ Enter_Key, Control_Z_Key ];
        CarriageReturn = #13;
        LineFeed = #10;
        EndOfFile = #4;
        MaximumStringLength = 250;
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
        Work_String: String;
        Value1,
        Value2,
        Value3,
        Value4: Char;
        CursorRow,
        CursorColumn,
        BeginningRow,
        Display_Start,
        Display_Length,
        BeginningColumn,
        CharacterPosition: Byte;
        Done,
        Insert_Mode: Boolean;

     (* This procedure clears the working string to full size *)
      Procedure Clear_String;
        Const
          Title = 'Window_Type.Internal_GetString.Clear_String';
        Var
          Counter: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Work_String := '';
          For Counter := 1 to MaximumStringLength do
            Work_String := Work_String + ' ';
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure puts the cursor where it should be *)
      Procedure Do_Cursor;
        Const
          Title = 'Window_Type.Internal_GetString.Do_Cursor';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := Internal_GotoXY( CursorColumn, CursorRow );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Internal_GotoXY error ', My_Result );
               {$EndIf}
               {$IfDef Beep}
                Internal_Set_Error( My_Result );
                Internal_Beep( 1000, 1000 );
                Exit;
               {$EndIf} {Beep}
                RunError( My_Result );
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure truncates the working string and writes it on the screen *)
      Procedure Write_Screen;
        Const
          Title = 'Window_Type.Internal_GetString.Write_Screen';
        Var
          Display_String: String;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Display_String := Copy( Work_String, Display_Start, Display_Length );
         { Display the display string on the screen }
          My_Result := Internal_WriteString( BeginningColumn, BeginningRow, Display_String, False );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Internal_WriteString error ', My_Result );
               {$EndIf}
               {$IfDef Beep}
                Internal_Set_Error( My_Result );
                Internal_Beep( 1000, 1000 );
                Exit;
               {$EndIf} {Beep}
                RunError( My_Result );
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure processes a backspace character in the string *)
      Procedure Inside_BackSpace;
        Const
          Title = 'Window_Type.Internal_GetString.Inside_BackSpace';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { If we're not at the beginning of the string }
          If CharacterPosition > 1
            then
              Begin
               { Delete the previous character from string }
                Delete( Work_String, Pred( CharacterPosition ), 1 );
               { Add a character to the back just to keep length the same }
                Work_String := Work_String + ' ';
               { Move the internal work position }
                Dec( CharacterPosition );
               { Adjust the cursor column }
                If CursorColumn > Left
                  then
                    Dec( CursorColumn )
                  else
                    If Display_Start > 1
                      then
                        Dec( Display_Start );
                Write_Screen;
               { Put cursor in proper position }
                Do_Cursor;
              End
            else {otherwise do nothing }
              Internal_Beep( 800, 100 );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure processes a delete character in the string *)
      Procedure Inside_Delete;
        Const
          Title = 'Window_Type.Internal_GetString.Inside_Delete';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Delete( Work_String, CharacterPosition, 1 );
          Work_String := Work_String + ' ';
          Write_Screen;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure moves the working cursor to the left, and updates the screen if needed *)
      Procedure Move_Left;
        Const
          Title = 'Window_Type.Internal_GetString.Move_Left';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Ensure that we don't go past the beginnng of the string }
          If CharacterPosition > 1
            then
              Begin
               { Adjust the string cursor }
                Dec( CharacterPosition );
               { Adjust the screen cursor if necessary }
                If CursorColumn > Left
                  then
                    Dec( CursorColumn )
                  else
                    If Display_Start > 1
                      then
                        Begin
                         { Update the screen if necessary }
                          Dec( Display_Start );
                          Write_Screen;
                        End;
                Do_Cursor;
              End
            else
              Internal_Beep( 800, 100 );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure moves the working cursor to the right, and updates the screen *)
      Procedure Move_Right;
        Const
          Title = 'Window_Type.Internal_GetString.Move_Right';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Ensure we don't go past the end of the string }
          If CharacterPosition < MaximumStringLength
            then
              Inc( CharacterPosition )
            else
              Internal_Beep( 800, 100 );
         { Set up the Display location for the screen }
          If CharacterPosition > Pred( Display_Start + Display_Length )
            then
              Inc( Display_Start );
         { Updates the screen }
          Write_Screen;
         { Put cursor in proper position if necessary }
          If CursorColumn < Right
            then
              Begin
                Inc( CursorColumn );
                Do_Cursor;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure process an escape in the string which restores everything to initial condition *)
      Procedure Inside_Escape;
        Const
          Title = 'Window_Type.Internal_GetString.Inside_Escape';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {Need to delete entire line and reset everything to start values }
          Display_Start := 1;
         { Set the work string to entire width }
          Clear_String;
         { Clear the input line on the screen }
          My_Result := Internal_ClrEOL( BeginningColumn, BeginningRow, TextAttr );
         { Set up where we're going to insert characters into the string }
          CharacterPosition := 1;
         { Reset the cursor location }
          CursorColumn := BeginningColumn;
          Do_Cursor;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure moves the cursor to the beginning of the line *)
      Procedure Move_Home;
        Const
          Title = 'Window_Type.Internal_GetString.Move_Home';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move cursor to the beginning of the line }
          Display_Start := 1;
          CharacterPosition := 1;
         { Display the string }
          Write_Screen;
         { Reset the cursor location }
          CursorColumn := BeginningColumn;
          Do_Cursor;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure moves the cursor to the end of the line *)
      Procedure Move_End;
        Const
          Title = 'Window_Type.Internal_GetString.Move_End';
        Var
          Look: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Start search at end of line }
          Look := Length( Work_String );
         { Scan the line until we get to a non-blank character }
          While ( Look > 0 ) and ( Work_String[ Look ] = ' ' ) do
            Dec( Look );
          If Look > 0
            then
              Begin
               { Set up look to the next character if possible }
                If Look < MaximumStringLength
                  then
                    Inc( Look );
               { Here we move the cursor to the end of the string }
                While ( CharacterPosition < Look ) and ( CharacterPosition < MaximumStringLength ) do
                  Begin
                   { Ensure we don't go past the end of the string }
                    Inc( CharacterPosition );
                   { Set up the Display location for the screen }
                    If CharacterPosition > Pred( Display_Start + Display_Length )
                      then
                        Inc( Display_Start );
                   { Put cursor in proper position if necessary }
                    If CursorColumn < Right
                      then
                        Inc( CursorColumn );
                  End;
               { Finally, update the screen and the cursor }
                Write_Screen;
                Do_Cursor;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* Goto the beginning of the next word, or end of line if no more words *)
      Procedure Internal_Word_Right;
        Const
          Title = 'Window_Type.Internal_GetString.Internal_World_Right';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { First goto the end of the current word, if any }
          While ( CharacterPosition < MaximumStringLength ) and ( Work_String[ CharacterPosition ] <> ' ' ) do
            Move_Right;
         { Then skip the spaces until the next word or end of line }
          While ( CharacterPosition < MaximumStringLength ) and ( Work_String[ CharacterPosition ] = ' ' ) do
            Move_Right;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* Goto the beginning of the current word, or the previous word if already there, or the beginning of line if no more words *)
      Procedure Internal_Word_Left;
        Const
          Title = 'Window_Type.Internal_GetString.Internal_World_Left';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Can't do anything if at beginning of line }
          If CharacterPosition = 1
            then
              Exit;
         { Figure out if we're at beginning of word }
          If ( Work_String[ Pred( CharacterPosition ) ] = ' ' ) and ( Work_String[ CharacterPosition ] <> ' ' )
            then
              Begin
               { We're at beginning of word, we're moving to beginning of next word }
                While ( CharacterPosition > 1 ) and ( Work_String[ Pred( CharacterPosition ) ] = ' ' ) do
                  Move_Left;
                While ( CharacterPosition > 1 ) and ( Work_String[ Pred( CharacterPosition ) ] <> ' ' ) do
                  Move_Left;
              End
            else
              If ( Work_String[ Pred( CharacterPosition ) ] <> ' ' ) and ( Work_String[ CharacterPosition ] <> ' ' )
                then
                  Begin
                   { We're in the middle of a word, we're moving to the beginning of the word and stopping }
                    While ( CharacterPosition > 1 ) and ( Work_String[ Pred( CharacterPosition ) ] <> ' ' ) do
                      Move_Left;
                  End
                else
                  Begin
                   { We're in the middle of a blank space, so we move until we're at the end of a word or at the beginning of the line }
                    While ( CharacterPosition > 1 ) and ( Work_String[ Pred( CharacterPosition ) ] = ' ' ) do
                      Move_Left;
                   { Next we skip the word until we get to the beginning of the word or the line }
                    While ( CharacterPosition > 1 ) and ( Work_String[ Pred( CharacterPosition ) ] <> ' ' ) do
                      Move_Left;
                  End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure toggles the insert mode and changes the cursor to reflect it *)
      Procedure Internal_Insert;
        Const
          Title = 'Window_Type.Internal_GetString.Internal_Insert';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { We're merely going to toggle insert mode off and on }
          Insert_Mode := not Insert_Mode;
         { Change the cursor shape, or not.  Don't bother with errors }
          Internal_Change_Cursor( Insert_Mode );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure deletes the line to the end. *)
      Procedure Internal_DeleteEOL;
        Const
          Title = 'Window_Type.Internal_GetString.Internal_DeleteEOL';
        Var
          Indexer: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          For Indexer := CharacterPosition to MaximumStringLength do
            Work_String[ Indexer ] := ' ';
          Write_Screen;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure behaves exactly like Control T does in Turbo Pascal *)
       Procedure Internal_DeleteWordRight;
        Const
          Title = 'Window_Type.Internal_GetString.Internal_DeleteWordRight';
         Var
           Counter: Byte;
         Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          { This is defined as a maximum interations so we don't head off into an infinite loop }
           Counter := MaximumStringLength - CharacterPosition;
          { See if we're in the middle of a word or between them }
           If Work_String[ CharacterPosition ] <> ' '
             then
              { We're inside of a word so we delete it untill it's gone }
               While ( Work_String[ CharacterPosition ] <> ' ' ) and ( Counter > 0 ) do
                 Begin
                   Delete( Work_String, CharacterPosition, 1 );
                   Work_String := Work_String + ' ';
                   Dec( Counter );
                 End;
          { Now we're between words so we merely delete blanks until we get to another word or loop out }
           While ( Work_String[ CharacterPosition ] = ' ' ) and ( Counter > 0 ) do
             Begin
               Delete( Work_String, CharacterPosition, 1 );
               Work_String := Work_String + ' ';
               Dec( Counter );
             End;
          { Update the screen }
           Write_Screen;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
         End;

     (* This procedure processes the tab character either in insert or normal mode *)
      Procedure Internal_Tab;
        Const
          Title = 'Window_Type.Internal_GetString.Internal_Tab';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Tab - If insert mode, insert spaces to next tab stop.  Otherwise, just go to next tab stop }
          If CharacterPosition < MaximumStringLength
            then
              Repeat
                If Insert_Mode
                  then
                    Begin
                     { We shift the back of the string rightwards }
                      Insert( ' ', Work_String, CharacterPosition );
                     { and delete the tail end of the string }
                      Delete( Work_String, MaximumStringLength, 1 );
                    End;
               { Move cursor right and update the screen }
                Move_Right;
              Until ( ( CharacterPosition mod Tab_Amount ) = 0 ) or ( CharacterPosition >= MaximumStringLength );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Window_Type.Internal_GetString';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get console information from the system }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_GetString := My_Result;
              Exit;
            End;
       { Set the return code }
        Internal_GetString := 0;
       { Determine where we're going to be displaying }
        BeginningRow := Information.dwCursorPosition.Y;
        BeginningColumn := Information.dwCursorPosition.X;
        CursorRow := BeginningRow;
        CursorColumn := BeginningColumn;
       { Set up the values for displaying the string }
        Display_Length := Succ( Right - CursorColumn );
        Display_Start := 1;
        Insert_Mode := True;
        Internal_Change_Cursor( Insert_Mode );
       { Set the work string to entire width }
        Clear_String;
       { Clear the input line on the screen }
        My_Result := Internal_ClrEOL( BeginningColumn, BeginningRow, TextAttr );
       { Set up where we're going to insert characters into the string }
        CharacterPosition := 1;
       { Set up exit flag and start the input loop }
        Done := False;
        Repeat
         { Read from the keyboard }
          My_Result := Internal_GetKey( Value1, Value2 );
          Case Value1 of
            ' ' .. #175,
            #224 .. #245:
              Begin
                If Insert_Mode and ( CharacterPosition < MaximumStringLength )
                  then
                    Begin
                     { We shift the back of the string rightwards }
                      Insert( '*', Work_String, CharacterPosition );
                     { and delete the tail end of the string }
                      Delete( Work_String, MaximumStringLength, 1 );
                    End;
               { Store the character in the string }
                Work_String[ CharacterPosition ] := Value1;
               { Move the cursor to the right }
                Move_Right;
              End;
            BackSpace_Key:
              Inside_BackSpace;
            Tab_Key:
              Internal_Tab;
            #0:
              Begin
                Case Value2 of
                  Home_Key:
                    Move_Home;
                  Control_A_Key,
                  Control_Y_Key:
                    Inside_Escape;
                  Control_S_Key:
                    Inside_BackSpace;
                  Right_Arrow_Key:
                    Move_Right;
                  Left_Arrow_Key:
                    Move_Left;
                  Delete_Key,
                  Control_G_Key:
                    Inside_Delete;
                  End_Key:
                    Move_End;
                  Control_H_Key:
                    Inside_BackSpace;
                  Control_D_Key:
                    Begin
                     { Recalls one character from last input line }
                      If CharacterPosition <= Length( Last_String )
                        then
                          Begin
                            Work_String[ CharacterPosition ] := Last_String[ CharacterPosition ];
                            Move_Right;
                          End;
                    End;
                  Control_F_Key:
                    Begin
                     { Recalls the last input string into work string. }
                      Work_String := Last_String;
                      While Length( Work_String ) < MaximumStringLength do
                        Work_String := Work_String + ' ';
                      Move_End;
                    End;
                  Insert_Key:
                    Internal_Insert;
                  Control_Z_Key:
                    Begin
                     { If we're checking for EOF, then exit the input loop }
                      If CheckEOF
                        then
                          Done := True;
                    End;
                  Control_Right_Arrow_Key:
                    Internal_Word_Right;
                  Control_Left_Arrow_Key:
                    Internal_Word_Left;
                  Control_T_Key:
                    Internal_DeleteWordRight;
                  Control_Q_Key: { I just couldn't leave out these shortcuts from Turbo Pascal }
                    Begin
                      My_Result := Internal_GetKey( Value3, Value4 );
                      Case Value3 of
                        'D', 'd':
                          Move_End;
                        'S', 's':
                          Move_Home;
                        'V', 'v':
                          Internal_Insert;
                        'Y', 'y':
                          Internal_DeleteEOL;
                        #0:
                          Case Value4 of
                            Control_D_Key:
                              Move_End;
                            Control_V_Key:
                              Internal_Insert;
                            Control_S_Key:
                              Move_Home;
                            Control_Y_Key:
                              Internal_DeleteEOL;
                            else
                              Internal_Beep( 800, 100 );
                          End; {Case}
                        else
                          Internal_Beep( 800, 100 );
                      End; {case}
                    End;
                  else
                    Internal_Beep( 800, 100 );
                End; {case}
              End;
            Escape_Key:
              Inside_Escape;
            Enter_Key:
              Done := True;
            else
              Internal_Beep( 1800, 100 );
          End; {case}
        Until Done;
        If Value1 = Enter_Key
          then
            Begin
             { We need to clear the end spaces from Work string }
              CleanTrailingBlanks( Work_String );
             { Put a Carriage Return/Line Feed marker at end of string. }
              Return_String := Work_String + CarriageReturn + LineFeed;
             { To make it work closer to Turbo Pascal, perform a screen carriage return }
              Internal_CarriageReturn;
              Internal_LineFeed;
            End
          else
            If Value2 = Control_Z_Key
              then
                Begin
                 { We need to clear the end spaces from Work string }
                  CleanTrailingBlanks( Work_String );
                 { put and ( end of file ) marker at end of string. }
                  Return_String := Work_String + EndOfFile + CarriageReturn;
                End;
       { Save the new input line for next time. }
        Last_String := Work_String;
       { Set the return code }
        Internal_GetString := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, return value is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal change cursor.

    This function changes the shape of the cursor.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Window_Type.Internal_Change_Cursor( Way: Boolean ): LongInt;
      Const
        Title = 'Window_Type.Internal_Change_Cursor';
      Var
        My_Result: LongInt;
        Cursor_Information: Console_Cursor_Info;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Poll the operating system for cursor information }
        If not GetConsoleCursorInfo( WinCon_Output, Cursor_Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' GetConsoleCursorInfo ', My_Result );
             {$EndIf}
            End;
       { Windows defines the cursor size as a percentage from 0 to 100 }
        If Way
          then
            Cursor_Information.dwSize := 10
          else
            Cursor_Information.dwSize := 100;
        Cursor_Information.bVisible := True;
       { Set the cursor size }
        If not SetConsoleCursorInfo( WinCon_Output, Cursor_Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' SetConsoleCursorInfo ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_Change_Cursor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Set Attribute.

    This function changes the text Attribute.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Window_Type.Internal_SetAttribute( New_Attribute: Word ): LongInt;
      Const
        Title = 'Window_Type.Internal_SetAttribute';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Now set the hardware }
        If not SetConsoleTextAttribute( WinCon_Output, New_Attribute )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetConsoleTextAttribute error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_SetAttribute := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Window type - Internal Clear End of Line.

    This function clears the current line in the window to
    the end.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Window_Type.Internal_Clear_End_Of_Line: LongInt;
      Const
        Title = 'Window_Type.Internal_Clear_End_Of_Line';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get console information from the system }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_Clear_End_Of_Line := My_Result;
              Exit;
            End;
       { Clear to the end of the line }
        My_Result := Internal_ClrEoL( Information.dwCursorPosition.X, Information.dwCursorPosition.Y, Information.wAttributes );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_ClrEoL error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_Clear_End_Of_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Window type - Internal Clear Beginning of Line.

    This function clears the current line in the window to
    the end.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Window_Type.Internal_Clear_Beginning_Of_Line: LongInt;
      Const
        Title = 'Window_Type.Internal_Clear_Beginning_Of_Line';
      Var
        My_Result: LongInt;
        Information: TConsoleScreenBufferInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get console information from the system }
        If not GetConsoleScreenBufferInfo( WinCon_Output, Information )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetConsoleScreenBufferInfo error ', My_Result );
             {$EndIf}
              Internal_Clear_Beginning_Of_Line := My_Result;
              Exit;
            End;
       { Clear to the end of the line }
        My_Result := Internal_ClrBoL( Information.dwCursorPosition.X, Information.dwCursorPosition.Y, Information.wAttributes );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_ClrEoL error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Internal_Clear_Beginning_Of_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Window type - Internal Set Text Color.

    This function changes the text color to the
    specified value.  It returns zero if success-
    ful, otherwise an error code.

*************************************************)

    Function Window_Type.Internal_Set_TextColor( Color: Byte ): LongInt;
      Const
        Title = 'Window_Type.Internal_Set_TextColor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Make color blink as define in the Turbo Pascal CRT documentation }
        If Color > 15
          then
            Color := Color or Blink;
       { Set the attribute value }
        TextAttr := ( TextAttr and $F0 ) or ( Color and $0F );
       { Set the attribute }
        My_Result := Internal_SetAttribute( TextAttr );
       { Set the return code }
        Internal_Set_TextColor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Window type - Internal Set Background Color.

    This function changes the background color to the
    specified value. It returns zero if successful, other-
    wise an error code.

***********************************************************)

    Function Window_Type.Internal_Set_BackgroundColor( Color: Byte ): LongInt;
      Const
        Title = 'Window_Type.Internal_Set_BackgroundColor';
      Var
        My_Result: LongInt;
        Blink: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the blink attribute }
        Blink := Color and $80;
       { Set the attribute value }
        TextAttr := ( TextAttr and $0F ) or ( ( Color shl 4 ) and $70 ) or Blink;
       { Set the attribute }
        My_Result := Internal_SetAttribute( TextAttr );
       { Set the return code }
        Internal_Set_BackgroundColor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Text Color.

    As previously defined.

***************************************)

    Procedure TextColor( Color: Byte );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TextColor starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'TextColor: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the text color }
        My_Result := CRT_Window.Internal_Set_TextColor( Color );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'TextColor: Internal_Set_TextColor error ', My_Result );
             {$EndIf}
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the structure }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'TextColor: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TextColor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Text Background.

    As previously defined.

***************************************)

    Procedure TextBackground( Color: Byte );
      Const
        Title = 'TextBackground';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the color }
        My_Result := CRT_Window.Internal_Set_BackgroundColor( Color );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Set_BackgroundColor error ', My_Result );
             {$EndIf}
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the structure }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  High Video.

    As previously defined.

***************************************)

    Procedure HighVideo;
      Const
        Title = 'HighVideo';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the attribute value }
        TextAttr := TextAttr or $08;
       { Now set the hardware }
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_SetAttribute error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Low Video.

    As previously defined.

***************************************)

    Procedure LowVideo;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'LowVideo starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'LowVideo: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the attribute value }
        TextAttr := TextAttr and $F7;
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'LowVideo: Internal_SetAttribute error ', My_Result );
             {$EndIf}
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'LowVideo: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'LowVideo finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Normal Video.

    As previously defined.

***************************************)

    Procedure NormVideo;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'NormVideo starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'NormVideo: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the attribute value }
        TextAttr := CRT_Window.Start_TextAttr and $FF;
        My_Result := CRT_Window.Internal_SetAttribute( CRT_Window.Start_TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'NormVideo: Internal_SetAttribute error ', My_Result );
             {$EndIf}
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'NormVideo: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'NormVideo finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Goto X & Y.

    As previously defined.

***************************************)

    Procedure GotoXY( X, Y: Byte );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GotoXY starting' );
       {$EndIf}
       { Move the cursor }
        My_Result := CRT_Window.GotoXY( X, Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GotoXY: CRT_Window.GotoXY error ', My_Result );
             {$EndIf}
              Internal_Beep( 1000, 1000 );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GotoXY finished' );
       {$EndIf}
      End;


{----------------------------------------------------------------------------}

(***************************************

  Function:  Where X.

    As previously defined.

***************************************)

    Function WhereX: Byte;
      Var
        My_Result: LongInt;
        X: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'WhereX starting' );
       {$EndIf}
       { Get the data }
        My_Result := CRT_Window.WhereX( X );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'WhereX: CRT_Window.WhereX error ', My_Result );
             {$EndIf}
              Internal_Beep( 1000, 1000 );
              X := 255;
            End;
       { Set the result }
        WhereX := X;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'WhereX finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  Where Y.

    As previously defined.

**************************************)

    Function WhereY: Byte;
      Var
        My_Result: LongInt;
        Y: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'WhereY starting' );
       {$EndIf}
       { Get the data }
        My_Result := CRT_Window.WhereY( Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'WhereY: CRT_Window.WhereY error ', My_Result );
             {$EndIf}
              Internal_Beep( 1000, 1000 );
              Y := 255;
            End;
       { Set the result }
        WhereY := Y;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'WhereY finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Key Pressed.

    As previously defined.

***************************************)

    Function KeyPressed: Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'KeyPressed starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'KeyPressed: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              KeyPressed := False;
              Exit;
            End;
       { Check the input buffer }
        KeyPressed := CRT_Window.Internal_KeyPressed;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'KeyPressed: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'KeyPressed finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  Read Key.

    As previously defined.

***************************************)

    Function ReadKey: Char;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ReadKey starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ReadKey: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              ReadKey := ' ';
              Exit;
            End;
       { Get the data }
        ReadKey := CRT_Window.Internal_ReadKey;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ReadKey: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ReadKey finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Procedure:  Clear Screen.

    As previously defined.

**************************************)

    Procedure ClrScr;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ClrScr starting' );
       {$EndIf}
       { Clear the screen }
        My_Result := CRT_Window.Clear_Window;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ClrScr: Clear_Window error ', My_Result );
             {$EndIf}
              Internal_Beep( 1000, 1000 );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ClrScr finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Clear End of Line.

    As previously defined.

***************************************)

    Procedure ClrEoL;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ClrEoL starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ClrEoL: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the text attribute just in case it was changed }
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ClrEoL: Internal_SetAttribute error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              My_Result := CRT_Window.Release_Fast;
              Exit;
            End;
       { Clear to the end of the line }
        My_Result := CRT_Window.Internal_Clear_End_Of_Line;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ClrEoL: Crt_Window.Internal_Clear_End_Of_Line error ', My_Result );
             {$EndIf}
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'ClrEoL: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ClrEoL finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure(s):  Sound.

    As previously defined.

***************************************)

    Procedure Sound( HZ: LongWord );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound starting' );
       {$EndIf}
       { Play the sound }
       {$IfDef SpeedPascal}
        WinBase.Beep( HZ, Sound_Duration );
       {$Else}
        Windows.Beep( HZ, Sound_Duration );
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound finished' );
       {$EndIf}
      End;

   {$IfNDef VirtualPascal}
   {$IfNDef SpeedPascal}
    Procedure Sound( HZ: LongWord; Duration: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound starting' );
       {$EndIf}
       { Play the sound }
        Windows.Beep( HZ, Duration );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound finished' );
       {$EndIf}
      End;
   {$EndIf} {SP}
   {$EndIf} {VP}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  No Sound.

    As previously defined.

***************************************)

    Procedure NoSound;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'NoSound starting' );
       {$EndIf}
       { Play a high tone }
       {$IfDef SpeedPascal}
        WinBase.Beep( 32000, 1 );
       {$Else}
        Windows.Beep( 32000, 1 );
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'NoSound finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Delay.

    As previously defined.

***************************************)

    Procedure Delay( MS: Word );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Delay starting' );
       {$EndIf}
       { Delay the thread }
        Semaphor.Delay( MS );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Delay finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Delete Line.

    As previously defined.

***************************************)

    Procedure DelLine;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DelLine starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DelLine: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the text attribute just in case it was changed }
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DelLine: Internal_SetAttribute error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              My_Result := CRT_Window.Release_Fast;
              Exit;
            End;
       { Delete the line }
        My_Result := CRT_Window.Internal_DelLine;
       { Set the return code }
        CRT_Window.Internal_Set_Error( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DelLine: CRT_Window.Internal_DelLine error ', My_Result );
             {$EndIf}
            End;
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DelLine: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DelLine finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Insert Line.

    As previously defined.

***************************************)

    Procedure InsLine;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'InsLine starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'InsLine: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the text attribute just in case it was changed }
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'InsLine: Internal_SetAttribute error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              My_Result := CRT_Window.Release_Fast;
              Exit;
            End;
       { Add the line }
        My_Result := CRT_Window.Internal_InsLine;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'InsLine: CRT_Window.Internal_InsLine error ', My_Result );
             {$EndIf}
            End;
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'InsLine: Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef Beep}
              CRT_Window.Internal_Set_Error( My_Result );
              Internal_Beep( 1000, 1000 );
              Exit;
             {$EndIf} {Beep}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'InsLine finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File output.

    This function takes the output to
    the file and transfers it to the
    current screen window.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function File_Output( Var The_File: TextRec ): Integer; Far;
      Var
        My_Result: LongInt;
        Point: Word;
        Buffer_Character: Char;

     (* This sub function interprets and executes an ASCI code *)
      Function Decode_ANSI( ANSI_String: String ): LongInt;
        Var
          Error_Code: LongInt;
          Look,
          Count,
          Number,
          Number2: Word;
          Part_String: String;
          Temp_Row,
          Temp_Column: Byte;
          Enable: Boolean;

       (* This sub function removes the front code of the ANSI code *)
        Function Remove_Front_Code: LongInt;
          Const
            Title = 'File_Output.Decode_ANSI.Remove_Front_Code';
          Var
            My_Result: LongInt;
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
           { Remove the first two characters of the string, ESC[ }
            Look := Pos( #27 + '[', ANSI_String );
            If Look = 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Remove_Code: Pos error' );
                 {$EndIf}
                  My_Result := Range_Check_Error;
                End
              else
                Begin
                  Delete( ANSI_String, Look, 2 );
                  My_Result := 0;
                End;
           { Set the return code }
            Remove_Front_Code := My_Result;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

       (* This sub function gets a number from the string *)
        Function Get_Number( Var Number: Word ): LongInt;
          Const
            Title = 'File_Output.Decode_ANSI.Get_Number';
          Var
           {$IfDef SpeedPascal}
            My_Result: Integer;
           {$Else}
            My_Result: LongInt;
           {$EndIf}
            Part_String: String;
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Look > 0
              then
                Begin
                 { Get the number }
                  Part_String := Copy( ANSI_String, 1, Pred( Look ) );
                 { Remove the number from string }
                  Delete( ANSI_String, 1, Look );
                 { Convert number to internal value }
                  Val( Part_String, Number, My_Result );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Val error ' + Part_String, My_Result );
                       {$EndIf}
                        My_Result := Invalid_Numeric_Format;
                      End;
                End
              else
                Begin
                 { get the last number in the string }
                  Part_String := ANSI_String;
                 { Delete number from the string }
                  ANSI_String := '';
                 { Convert number to internal value }
                  Val( Part_String, Number, My_Result );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Val error ' + Part_String, My_Result );
                       {$EndIf}
                        My_Result := Invalid_Numeric_Format;
                      End;
                End;
           { Set the return code }
            Get_Number := My_Result;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'File_Output.Decode_ANSI';
       {$IfDef SpeedPascal}
        Var
          Temp_Code: Integer;
       {$EndIf}
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize assorted variables }
          Error_Code := 0;
          Number := 0;
          Number2 := 0;
         { Check for invalid length string }
          If Length( ANSI_String ) = 0
            then
              Begin {Something must be wrong}
                Decode_ANSI := Range_Check_Error;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, String Length error' );
               {$EndIf}
                Exit;
              End;
          Decode_ANSI := 0;
         { The last character is the command code }
          Case ANSI_String[ Length( ANSI_String ) ] of
            'A': { Move Cursor Up }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' - Move cursor up starting' );
               {$EndIf}
               { Get the cursor location }
                Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Remove the front code from the ANSI String }
                Error_Code := Remove_Front_Code;
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Delete the last character of the string, A }
                Look := Pos( 'A', ANSI_String );
                If Look = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Pos error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                Delete( ANSI_String, Look, 1 );
               { If there's no number, we default to 1 }
                If Length( ANSI_String ) > 0
                  then
                    Begin
                     { We should be left with only 1 number }
                     {$IfDef SpeedPascal}
                      Val( ANSI_String, Number, Temp_Code );
                      Error_Code := Temp_Code;
                     {$Else}
                      Val( ANSI_String, Number, Error_Code );
                     {$EndIf} {SP}
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Val error ' + ANSI_String, Error_Code );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                    End
                  else
                    Number := 1;
               { Move up the specified number of rows }
                For Count := 1 to Number do
                  If Temp_Row > 0
                    then
                      Dec( Temp_Row );
               { Move the cursor }
                Error_Code := CRT_Window.Internal_GotoXY( CRT_Window.Left + Temp_Column, CRT_Window.Top + Temp_Row );
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
                     {$EndIf}
                    End;
                Decode_ANSI := Error_Code;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor up finished' );
               {$EndIf}
              End;
            'B': { Move Cursor Down } {Similar to linefeed, but no scrolling at bottom }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor down starting' );
               {$EndIf}
               { Get the cursor location }
                Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Remove the front code from the ANSI String }
                Error_Code := Remove_Front_Code;
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Delete the last character of the string, B }
                Look := Pos( 'B', ANSI_String );
                If Look = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Pos error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                Delete( ANSI_String, Look, 1 );
               { If there's no number, we default to 1 }
                If Length( ANSI_String ) > 0
                  then
                    Begin
                     { We should be left with only 1 number }
                     {$IfDef SpeedPascal}
                      Val( ANSI_String, Number, Temp_Code );
                      Error_Code := Temp_Code;
                     {$Else}
                      Val( ANSI_String, Number, Error_Code );
                     {$EndIf} {SP}
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Val error ' + ANSI_String, Error_Code );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                    End
                  else
                    Number := 1;
               { Move down the specified number of rows }
                For Count := 1 to Number do
                  If Temp_Row < ( CRT_Window.Bottom - CRT_Window.Top )
                    then
                      Inc( Temp_Row );
               { Move the cursor }
                Error_Code := CRT_Window.Internal_GotoXY( CRT_Window.Left + Temp_Column, CRT_Window.Top + Temp_Row );
               {$IfDef Trace}
                If Error_Code <> 0
                  then
                    TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
               {$EndIf}
                Decode_ANSI := Error_Code;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor down finished' );
               {$EndIf}
              End;
            'C': { Move Cursor Right }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor right starting' );
               {$EndIf}
               { Get the cursor location }
                Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Remove the front code from the ANSI String }
                Error_Code := Remove_Front_Code;
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Delete the last character of the string, B }
                Look := Pos( 'C', ANSI_String );
                If Look = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Pos error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                Delete( ANSI_String, Look, 1 );
               { If there's no number, we default to 1 }
                If Length( ANSI_String ) > 0
                  then
                    Begin
                     { We should be left with only 1 number }
                     {$IfDef SpeedPascal}
                      Val( ANSI_String, Number, Temp_Code );
                      Error_Code := Temp_Code;
                     {$Else}
                      Val( ANSI_String, Number, Error_Code );
                     {$EndIf} {SP}
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Val error ' + ANSI_String, Error_Code );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                    End
                  else
                    Number := 1;
               { Move down the specified number of rows }
                For Count := 1 to Number do
                  If Temp_Column < ( CRT_Window.Right - CRT_Window.Left )
                    then
                      Inc( Temp_Column );
               { Move the cursor }
                Error_Code := CRT_Window.Internal_GotoXY( CRT_Window.Left + Temp_Column, CRT_Window.Top + Temp_Row );
               {$IfDef Trace}
                If Error_Code <> 0
                  then
                    TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
               {$EndIf}
                Decode_ANSI := Error_Code;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor Right finished' );
               {$EndIf}
              End;
            'D': { Move Cursor Left }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor Left starting' );
               {$EndIf}
               { Get the cursor location }
                Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Remove the front code from the ANSI String }
                Error_Code := Remove_Front_Code;
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Delete the last character of the string, A }
                Look := Pos( 'D', ANSI_String );
                If Look = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Pos error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                Delete( ANSI_String, Look, 1 );
               { If there's no number, we default to 1 }
                If Length( ANSI_String ) > 0
                  then
                    Begin
                     { We should be left with only 1 number }
                     {$IfDef SpeedPascal}
                      Val( ANSI_String, Number, Temp_Code );
                      Error_Code := Temp_Code;
                     {$Else}
                      Val( ANSI_String, Number, Error_Code );
                     {$EndIf} {SP}
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Val error ' + ANSI_String, Error_Code );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                    End
                  else
                    Number := 1;
               { Move Left the specified number of columns }
                For Count := 1 to Number do
                  If Temp_Column > 0
                    then
                      Dec( Temp_Column );
               { Move the cursor }
                Error_Code := CRT_Window.Internal_GotoXY( CRT_Window.Left + Temp_Column, CRT_Window.Top + Temp_Row );
               {$IfDef Trace}
                If Error_Code <> 0
                  then
                    TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
               {$EndIf}
                Decode_ANSI := Error_Code;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor left finished' );
               {$EndIf}
              End;
            'H', 'f': { Move Cursor to }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor to starting' );
               {$EndIf}
                If ( ANSI_String = #27 + '[H' ) or ( ANSI_String = #27 + '[f' )
                  then { Cursor position with no parameters }
                    Error_Code := CRT_Window.Internal_GotoXY( CRT_Window.Left, CRT_Window.Top )
                  else { Must have parameters, need to decode where to go }
                    Begin
                     { Remove the front code from the ANSI String }
                      Error_Code := Remove_Front_Code;
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                     { Delete the last character of the string, H or f }
                      Look := Length( ANSI_String );
                      If Look = 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Length error' );
                           {$EndIf}
                            Decode_ANSI := Range_Check_Error;
                            Exit;
                          End;
                      Case ANSI_String[ Look ] of
                        'H', 'f':
                          Delete( ANSI_String, Look, 1 );
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Case error' );
                           {$EndIf}
                            Decode_ANSI := Range_Check_Error;
                            Exit;
                          End;
                      End; {case}
                     { We should be left with 2 numbers }
                      Look := Pos( ';', ANSI_String );
                      If Look = 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': seperator error' );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                     { Get the first number }
                      Part_String := Copy( ANSI_String, 1, Pred( Look ) );
                     { Remove the first number from string }
                      Delete( ANSI_String, 1, Look );
                     { Convert first number to internal value }
                     {$IfDef SpeedPascal}
                      Val( Part_String, Number, Temp_Code );
                      Error_Code := Temp_Code;
                     {$Else}
                      Val( Part_String, Number, Error_Code );
                     {$EndIf} {SP}
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Val error ' + Part_String, Error_Code );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                     { We should be left with only one number }
                     {$IfDef SpeedPascal}
                      Val( ANSI_String, Number2, Temp_Code );
                      Error_Code := Temp_Code;
                     {$Else}
                      Val( ANSI_String, Number2, Error_Code );
                     {$EndIf} {SP}
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Val 2 error ' + ANSI_String, Error_Code );
                           {$EndIf}
                            Decode_ANSI := Invalid_Numeric_Format;
                            Exit;
                          End;
                      Error_Code := CRT_Window.Internal_GotoXY( Number2, Number );
                    End;
                Decode_ANSI := Error_Code;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Move cursor to finished' );
               {$EndIf}
              End;
            'J': { Clear Window }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Clear Window starting' );
               {$EndIf}
               {Clear entire window?}
                If ANSI_String = ANSI_ClrScr
                  then
                    Decode_ANSI := CRT_Window.Internal_Clear_Window;
               { Clear to bottom of window?}
                If ( ANSI_String = ANSI_ClrDown ) or ( ANSI_String = ANSI_ClrDown2 )
                  then
                    Begin
                      Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Internal_GetXY Error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                      Error_Code := CRT_Window.Internal_ClrEOL( Temp_Column, Temp_Row, TextAttr );
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Internal_ClrEOL Error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                      For Number := Succ( Temp_Row ) to CRT_Window.Bottom do
                        Begin
                          Error_Code := CRT_Window.Internal_ClrEOL( CRT_Window.Left, Number, TextAttr );
                          If Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Internal_ClrEOL Error ', Error_Code );
                               {$EndIf}
                                Decode_ANSI := Error_Code;
                                Exit;
                              End;
                        End;
                      Decode_ANSI := Error_Code;
                    End;
               { Clear to top of window }
                If ANSI_String = ANSI_ClrUp
                  then
                    Begin
                      Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Internal_GetXY Error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                      Error_Code := CRT_Window.Internal_ClrBOL( Temp_Column, Temp_Row, TextAttr );
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Internal_ClrBOL Error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                      For Number := CRT_Window.Top to Pred( Temp_Row ) do
                        Begin
                          Error_Code := CRT_Window.Internal_ClrEOL( CRT_Window.Left, Number, TextATtr );
                          If Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Internal_ClrEOL Error ', Error_Code );
                               {$EndIf}
                                Decode_ANSI := Error_Code;
                                Exit;
                              End;
                        End;
                      Decode_ANSI := Error_Code;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Clear Window finished' );
               {$EndIf}
              End;
            'K': { Clear Line }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Clear Line starting' );
               {$EndIf}
               {Clear to End of Line?}
                If ( ANSI_String = ANSI_ClrEOL ) or ( ANSI_String = ANSI_ClrEOL2 )
                  then
                    Decode_ANSI := CRT_Window.Internal_Clear_End_Of_Line;
               {Clear to Beginning of line of Line?}
                If ANSI_String = ANSI_ClrSOL
                  then
                    Decode_ANSI := CRT_Window.Internal_Clear_Beginning_Of_Line;
               {Clear entire line?}
                If ANSI_String = ANSI_ClrLine
                  then
                    Begin
                      Error_Code := CRT_Window.Internal_GetXY( Temp_Column, Temp_Row );
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Internal_GetXY error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                      Decode_ANSI := CRT_Window.Internal_ClrEOL( CRT_Window.Left, Temp_Row, TextAttr );
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Clear Line finished' );
               {$EndIf}
              End;
            'm': { Set Text Attribute Colors }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Set Text Attribute starting' );
               {$EndIf}
               { Remove the front code from the ANSI String }
                Error_Code := Remove_Front_Code;
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Delete the last character of the string, m }
                Look := Pos( 'm', ANSI_String );
                If Look = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Pos error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                Delete( ANSI_String, Look, 1 );
               { The next values should be the numbers, which can be any number }
                Look := Pos( ';', ANSI_String );
                While ( Look > 0 ) or ( Length( ANSI_String ) > 0 ) do
                  Begin
                   { Get the number }
                    Error_Code := Get_Number( Number );
                    If Error_Code <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Get_Number error ', Error_Code );
                         {$EndIf}
                          Decode_ANSI := Error_Code;
                          Exit;
                        End;
                   { Simply decode the number }
                    Case Number of
                      0: {Normal}
                        TextAttr := TextAttr and $F7;
                      1: {Bold}
                        TextAttr := TextAttr or $8;
                      4: {Underline}  {Does not work with Windows}
                        TextAttr := TextAttr;
                      5: {Blink}      {Does not work with Windows}
                        TextAttr := TextAttr {or $80};
                      7: {Reverse video}
                        TextAttr := TextAttr xor $FF;
                      8: {Invisible}
                        TextAttr := ( TextAttr and $F0 ) or ( TextAttr shr 4 );
                      30: {Black Character}
                        TextAttr := ( TextAttr and $F8 ) or Black;
                      31: {Red Character}
                        TextAttr := ( TextAttr and $F8 ) or Red;
                      32: {Green Character}
                        TextAttr := ( TextAttr and $F8 ) or Green;
                      33: {Brown Character}
                        TextAttr := ( TextAttr and $F8 ) or Brown;
                      34: {Blue character}
                        TextAttr := ( TextAttr and $F8 ) or Blue;
                      35: {Magenta character}
                        TextAttr := ( TextAttr and $F8 ) or Magenta;
                      36: {Cyan Character}
                        TextAttr := ( TextAttr and $F8 ) or Cyan;
                      37: {LightGrey Character}
                        TextAttr := ( TextAttr and $F8 ) or LightGrey;
                      40: {Black background}
                        TextAttr := ( TextAttr and $8F ) or ( Black shl 4 );
                      41: {Red Background}
                        TextAttr := ( TextAttr and $8F ) or ( Red shl 4 );
                      42: {Green Background}
                        TextAttr := ( TextAttr and $8F ) or ( Green shl 4 );
                      43: {Brown Background}
                        TextAttr := ( TextAttr and $8F ) or ( Brown shl 4 );
                      44: {Blue Background}
                        TextAttr := ( TextAttr and $8F ) or ( Blue shl 4 );
                      45: {Magenta Background}
                        TextAttr := ( TextAttr and $8F ) or ( Magenta shl 4 );
                      46: {Cyan Background}
                        TextAttr := ( TextAttr and $8F ) or ( Cyan shl 4 );
                      47: {LightGrey Background}
                        TextAttr := ( TextAttr and $8F ) or ( LightGrey shl 4 );
                    End; {case}
                    Look := Pos( ';', ANSI_String );
                  End;
               { Finally, Set the text attribute }
                Error_Code := CRT_Window.Internal_SetAttribute( TextAttr );
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Internal_SetAttribute error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Set Text Attribute finished' );
               {$EndIf}
              End;
            'T': { Scroll Down } {default 1}
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Scroll Down starting' );
               {$EndIf}
                If ANSI_String = #27 + '[T'
                  then
                    Decode_ANSI := CRT_Window.Internal_ScrollDown( CRT_Window.Top )
                  else
                    Begin
                     { Remove the front code from the ANSI String }
                      Error_Code := Remove_Front_Code;
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                     { Delete the last character of the string, T }
                      Look := Pos( 'T', ANSI_String );
                      If Look = 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Pos error' );
                           {$EndIf}
                            Decode_ANSI := Range_Check_Error;
                            Exit;
                          End;
                      Delete( ANSI_String, Look, 1 );
                     { The next values should be the number }
                     { If there's no number, we default to 1 }
                      If Length( ANSI_String ) > 0
                        then
                          Begin
                           { We should be left with only 1 number }
                           {$IfDef SpeedPascal}
                            Val( ANSI_String, Number, Temp_Code );
                            Error_Code := Temp_Code;
                           {$Else}
                            Val( ANSI_String, Number, Error_Code );
                           {$EndIf} {SP}
                            If Error_Code <> 0
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': Val error ' + ANSI_String, Error_Code );
                                 {$EndIf}
                                  Decode_ANSI := Invalid_Numeric_Format;
                                  Exit;
                                End;
                          End
                        else
                          Number := 1;
                     { Scroll the specified number }
                      For Count := 1 to Number do
                        Begin
                          Error_Code := CRT_Window.Internal_ScrollDown( CRT_Window.Top );
                          If Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Internal_ScrollDown error ', Error_Code );
                               {$EndIf}
                                Decode_ANSI := Error_Code;
                                Exit;
                              End;
                        End;
                      Decode_ANSI := Error_Code;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Scroll Down finished' );
               {$EndIf}
              End;
            'S': { Scroll Up } {default 1}
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Scroll Up starting' );
               {$EndIf}
                If ANSI_String = #27 + '[S'
                  then
                    Decode_ANSI := CRT_Window.Internal_ScrollUp( CRT_Window.Top )
                  else
                    Begin
                     { Remove the front code from the ANSI String }
                      Error_Code := Remove_Front_Code;
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                     { Delete the last character of the string, S }
                      Look := Pos( 'S', ANSI_String );
                      If Look = 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Pos error' );
                           {$EndIf}
                            Decode_ANSI := Range_Check_Error;
                            Exit;
                          End;
                      Delete( ANSI_String, Look, 1 );
                     { The next values should be the number }
                     { If there's no number, we default to 1 }
                      If Length( ANSI_String ) > 0
                        then
                          Begin
                           { We should be left with only 1 number }
                           {$IfDef SpeedPascal}
                            Val( ANSI_String, Number, Temp_Code );
                            Error_Code := Temp_Code;
                           {$Else}
                            Val( ANSI_String, Number, Error_Code );
                           {$EndIf} {SP}
                            If Error_Code <> 0
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': Val error ' + ANSI_String, Error_Code );
                                 {$EndIf}
                                  Decode_ANSI := Invalid_Numeric_Format;
                                  Exit;
                                End;
                          End
                        else
                          Number := 1;
                     { Scroll the specified number }
                      For Count := 1 to Number do
                        Begin
                          Error_Code := CRT_Window.Internal_ScrollUp( CRT_Window.Top );
                          If Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Internal_ScrollUp error ', Error_Code );
                               {$EndIf}
                                Decode_ANSI := Error_Code;
                                Exit;
                              End;
                        End;
                      Decode_ANSI := Error_Code;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Scroll Up finished' );
               {$EndIf}
              End;
            's': { Save Cursor Position }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Save Cursor Position starting' );
               {$EndIf}
                If ANSI_String = ANSI_SavePosition
                  then
                    Decode_ANSI := CRT_Window.Internal_GetXY( CRT_Window.SaveColumn, CRT_Window.SaveRow );
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Save Cursor Position finished' );
               {$EndIf}
              End;
            'u': { Restore Cursor Position }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Restore Cursor Position starting' );
               {$EndIf}
                If ANSI_String = ANSI_RestorePosition
                  then
                    Decode_ANSI := CRT_Window.Internal_GotoXY( CRT_Window.Left + CRT_Window.SaveColumn, CRT_Window.Top + CRT_Window.SaveRow );
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Restore Cursor Position finished' );
               {$EndIf}
              End;
            'h', 'l': { Set Mode }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Set Mode starting' );
               {$EndIf}
               { Remove the front code from the ANSI String }
                Error_Code := Remove_Front_Code;
                If Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remove_Front_Code error ', Error_Code );
                     {$EndIf}
                      Decode_ANSI := Error_Code;
                      Exit;
                    End;
               { Delete the last character of the string, h or l }
                Look := Length( ANSI_String );
                If Look = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Length error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                Case ANSI_String[ Look ] of
                  'h': { Set Mode with Line Wrap }
                    Begin
                      Enable := True;
                      Delete( ANSI_String, Look, 1 );
                    End;
                  'l': { Set Mode with no line wrap }
                    Begin
                      Enable := False;
                      Delete( ANSI_String, Look, 1 );
                    End;
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Character error' );
                     {$EndIf}
                      Decode_ANSI := Range_Check_Error;
                      Exit;
                    End;
                End; {case}
                Error_Code := 0;
               { The next values should be the numbers }
                Look := Pos( ';', ANSI_String );
                While ( Look > 0 ) or ( Length( ANSI_String ) > 0 ) do
                  Begin
                    Error_Code := Get_Number( Number );
                    If Error_Code <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Get_Number error ', Error_Code );
                         {$EndIf}
                          Decode_ANSI := Error_Code;
                          Exit;
                        End;
                   { Simply decode the number }
                    Case Number of
                      0: { 40x25 B/W mode }
                        Number2 := BW40;
                      1: { 40x25 Color mode }
                        Number2 := Co40;
                      2: { 80x25 B/W mode }
                        Number2 := BW80;
                      3: { 80x25 Color mode }
                        Number2 := CO80;
                      4, { 320x200 Color graphics }
                      5, { 320x200 B/W graphics }
                      6: { 640x200 B/W graphics }
                        Begin
                         { Ignore }
                          Number2 := Ignore_Value;
                        End;
                      7: { Line Wrap }
                        Begin
                         { Basically ignore either way }
                          If Enable
                            then
                              Number2 := Ignore_Value
                            else
                              Number2 := Ignore_Value;
                        End;
                      else
                        Number2 := Number;
                    End; {case}
                    Look := Pos( ';', ANSI_String );
                  End;
               { Change the mode if needed }
                If Number2 <> Ignore_Value
                  then
                    Begin
                      Error_Code := CRT_Window.Internal_ResetWindow( Number2 );
                      If Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Internal_ResetWindow error ', Error_Code );
                           {$EndIf}
                            Decode_ANSI := Error_Code;
                            Exit;
                          End;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '- Set Mode finished' );
               {$EndIf}
              End;
            else
              Begin
                Decode_ANSI := 0;
              End;
          End; {case}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This function retrieves an ANSI code from the buffer and executes it *)
      Function Process_ANSI: LongInt;
        Const
          Title = 'File_Output.Process_ANSI';
        Var
          ANSI_String: String;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Set default return code }
          Process_ANSI := 0;
         { See if it's an ASCI escape sequence }
          Inc( Point );
         {$IfDef SpeedPascal}
          If ( Point < The_File.BufferPosition ) and
         {$Else}
          If ( Point < The_File.BufPos ) and
         {$EndIf}
             ( Point < Maximum_Buffer_Size )
            then
              Begin
                ANSI_String := Buffer_Character;
               {$IfDef Delphi}
                Buffer_Character := TextBufPointer( The_File.BufPtr )^[ Point ];
               {$Else}
                Buffer_Character := The_File.BufPtr^[ Point ];
               {$EndIf}
                If Buffer_Character = '['
                  then { Since it is, copy the sequence into the string }
                    Begin
                      While ( Point < The_File.BufPos ) and ( Point < Maximum_Buffer_Size ) and not ( Buffer_Character in ANSI_Code ) do
                        Begin
                         {$IfDef Delphi}
                          Buffer_Character := TextBufPointer( The_File.BufPtr )^[ Point ];
                         {$Else}
                          Buffer_Character := The_File.BufPtr^[ Point ];
                         {$EndIf}
                          ANSI_String := ANSI_String + Buffer_Character;
                          Inc( Point );
                        End;
                     { Here we decode the escape sequence }
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '  ANSI Code encountered is ' + ANSI_String );
                     {$EndIf}
                      Process_ANSI := Decode_ANSI( ANSI_String );
                    End
                  else { Otherwise we have to let it fall back }
                    Process_ANSI := CRT_Window.Internal_WriteChar( ANSI_String[ 1 ] );
              End
            else { Otherwise just display the escape character }
              Process_ANSI := CRT_Window.Internal_WriteChar( Buffer_Character );
          Dec( Point );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'File_Output';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        File_Output := 0;
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              File_Output := My_Result;
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the text attribute just in case it was changed }
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_SetAttribute error ', My_Result );
             {$EndIf}
              File_Output := My_Result;
              CRT_Window.Internal_Set_Error( My_Result );
              My_Result := CRT_Window.Release_Fast;
              Exit;
            End;
        With The_File do
          Begin
            My_Result := 0;
            Point := 0;
            While ( Point < BufPos ) and ( Point < Maximum_Buffer_Size ) do
              Begin
               {$IfDef Delphi}
                Buffer_Character := TextBufPointer( BufPtr )^[ Point ];
               {$Else}
                Buffer_Character := BufPtr^[ Point ];
               {$EndIf} {Delphi}
                Case Buffer_Character of
                  #7: { Bell }
                    Internal_Beep( 800, 100 );
                  #8: { Backspace }
                    My_Result := CRT_Window.Internal_BackSpace;
                  #10: { LineFeed - Move down a line }
                    My_Result := CRT_Window.Internal_LineFeed;
                  #13: { CarriageReturn - Return to first column }
                    My_Result := CRT_Window.Internal_CarriageReturn;
                 {$IfDef ANSI}
                  #27: { Escape }
                    My_Result := Process_ANSI;
                 {$EndIf} {ANSI}
                  else
                    My_Result := CRT_Window.Internal_WriteChar( Buffer_Character );
                End; { Case }
                Inc( Point );
                If My_Result <> 0
                  then
                    Begin
                      File_Output := My_Result;
                      CRT_Window.Internal_Set_Error( My_Result );
                      My_Result := CRT_Window.Release_Fast;
                      Exit;
                    End;
              End;
            BufPos := 0;
          End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              File_Output := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File flush.

    This function flushes the text-file
    for input.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Flush( Var The_File: TextRec ): Integer; Far;
      Const
        Title = 'File_Flush';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        File_Flush := 0;
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              File_Flush := My_Result;
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the file buffer to starting place }
        The_File.BufEnd := 0; { number of characters read in }
        The_File.BufPos := 0; { Indicates end of file }
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              File_Flush := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Input.

    This function reads data from the
    screen.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function File_Input( Var The_File: TextRec ): Integer; Far;
      Const
        Title = 'File_Input';
      Var
        My_Result: LongInt;
        Indexer: Word;
        My_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              File_Input := My_Result;
              Exit;
            End;
       { Set up the buffer for reading }
        The_File.BufEnd := 0; {number of characters read in }
        The_File.BufPos := 0; {Indicates end of file }
       { Set the text attribute just in case it was changed }
        My_Result := CRT_Window.Internal_SetAttribute( TextAttr );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_SetAttribute error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              File_Input := My_Result;
              My_Result := CRT_Window.Release_Fast;
              Exit;
            End;
       { Call the line reader to get new input line }
        My_Result := CRT_Window.Internal_GetString( My_String );
        If My_Result = 0
          then
            Begin
              Indexer := 1;
              While ( Indexer <= Length( My_String ) ) and ( The_File.BufPos < The_File.BufSize ) do
                Begin
                 {$IfDef Delphi}
                  TextBufPointer( The_File.Bufptr )^[ The_File.BufPos ] := My_String[ Indexer ];
                 {$Else}
                  The_File.Bufptr^[ The_File.BufPos ] := My_String[ Indexer ];
                 {$EndIf}
                  Inc( Indexer );
                  Inc( The_File.BufPos );
                End;
             { Return the number of characters put in the buffer }
              The_File.BufEnd := The_File.BufPos;
             { Position the buffer position back to the beginning, or it will keep calling back }
              The_File.BufPos := 0;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_GetString error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        File_Input := My_Result;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              File_Input := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File close.

    This function closes the ANSI screen
    file. It returns zero if successful,
    otherwise an error code.

***************************************)

    Function File_Close( Var The_File: TextRec ): Integer; Far;
      Const
        Title = 'File_Close';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              File_Close := My_Result;
            End;
       { Simply close the file }
        The_File.Mode := FmClosed;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        File_Close := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File open.

    This function initializes the file
    variables so that writes are
    directed to the ANSI window screen.
    It returns zero if successful, other
    wise an error code.

***************************************)

    Function File_Open( Var The_File: TextRec ): Integer; Far;
      Const
        Title = 'File_Open';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              File_Open := My_Result;
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Depending on the mode... }
        Case The_File.Mode of
          FmInput:
            Begin
             { Set the file for input }
              The_File.Mode := FmInput;
              The_File.InOutFunc := @File_Input;
              The_File.FlushFunc := @File_Flush;
              The_File.CloseFunc := @File_Close;
            End;
          FmInOut,
          FmOutput:
            Begin
             { Set the file for input/output }
              The_File.Mode := FmOutput;
              The_File.InOutFunc := @File_Output;
              The_File.FlushFunc := @File_Output;
              The_File.CloseFunc := @File_Close;
            End;
        End; {case}
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
       {$EndIf}
       { Set the return code }
        File_Open := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal Assign CRT.

    This procedure sets up the file to
    be used by the CRT unit.

***************************************)

    Procedure Internal_AssignCRT( Var My_File: Text );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_AssignCRT starting' );
       {$EndIf}
       { Set up the file for output to the CRT window }
        With TextRec( My_File ) do
          Begin
            Mode := FmClosed;
            BufSize := SizeOf( Buffer );
            BufPtr := @Buffer;
            OpenFunc := @File_Open;
            Name[ 0 ] := #0;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_AssignCRT finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Assign CRT.

    As previously defined.

***************************************)

    Procedure AssignCRT( Var My_File: Text );
      Const
        Title = 'AssignCRT';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Set the file }
        Internal_AssignCRT( My_File );
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Text Mode.

    As previously defined.

***************************************)

    Procedure TextMode( Mode: Word );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TextMode starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := CRT_Window.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'TextMode: Reserve_Fast error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              Exit;
            End;
       { Change the mode if needed }
        My_Result := CRT_Window.Internal_ResetWindow( Mode );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'TextMode: CRT_Window.Internal_ResetWindow error ', My_Result );
             {$EndIf}
              CRT_Window.Internal_Set_Error( My_Result );
              My_Result := CRT_Window.Release_Fast;
              Exit;
            End;
       { Set the error code }
        CRT_Window.Internal_Set_Error( My_Result );
       { Release the screen }
        My_Result := CRT_Window.Release_Fast;
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, 'TextMode: Release_Fast error ', My_Result );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TextMode finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Window.

    As previously defined.

***************************************)

    Procedure Window( X1, Y1, X2, Y2: Byte );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Window starting' );
       {$EndIf}
       { Make sure the given window is valid, otherwise ignore as in the TP handlbook }
        If ( X2 < X1 ) or ( Y2 < Y1 ) or ( X1 < 1 ) or ( X2 < 1 ) or ( Y1 < 1 ) or (Y2 < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Window: X1 is ', X1 );
              TWriteLnInt( Trace_File, 'Window: X2 is ', X2 );
              TWriteLnInt( Trace_File, 'Window: Y1 is ', Y1 );
              TWriteLnInt( Trace_File, 'Window: Y2 is ', Y2 );
              TWriteLn( Trace_File, 'Window exiting' );
             {$EndIf}
              Exit;
            End;
       { Set the screen }
        My_Result := CRT_Window.Window( X1, Y1, X2, Y2 );
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, 'Window: CRT_Window.Window error ', My_Result );
        TWriteLn( Trace_File, 'Window finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sim IO Result.

    As previously defined.

***************************************)

    Function SimIOResult: LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SimIOResult starting' );
       {$EndIf}
       { Get the error code }
        SimIOResult := CRT_Window.Get_Error;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SimIOResult finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  ANSI Cursor Up.

    As previously defined.

***************************************)

    Function ANSI_CursorUp( Amount: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorUp starting' );
       {$EndIf}
        Str( Amount, Internal_String );
        Internal_String := #27 + '[' + Internal_String + 'A';
       { Set the return value }
        ANSI_CursorUp := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorUp finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Cursor Down.

    As previously defined.

***************************************)

    Function ANSI_CursorDown( Amount: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorDown starting' );
       {$EndIf}
        Str( Amount, Internal_String );
        Internal_String := #27 + '[' + Internal_String + 'B';
       { Set the return value }
        ANSI_CursorDown := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorDown finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Cursor Left.

    As previously defined.

***************************************)

    Function ANSI_CursorLeft( Amount: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorLeft starting' );
       {$EndIf}
        Str( Amount, Internal_String );
        Internal_String := #27 + '[' + Internal_String + 'D';
       { Set the return value }
        ANSI_CursorLeft := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorLeft finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Cursor Right.

    As previously defined.

***************************************)

    Function ANSI_CursorRight( Amount: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorRight starting' );
       {$EndIf}
        Str( Amount, Internal_String );
        Internal_String := #27 + '[' + Internal_String + 'C';
       { Set the return value }
        ANSI_CursorRight := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_CursorRight finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Goto X & Y.

    As previously defined.

***************************************)

    Function ANSI_GotoXY( X, Y: Byte ): String;
      Var
        Internal_X,
        Internal_Y,
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_GotoXY starting' );
       {$EndIf}
        If X > 0
          then
            Dec( X );
        If Y > 0
          then
            Dec( Y );
        Str( X, Internal_X );
        Str( Y, Internal_Y );
        If ( X = 0 ) and ( Y = 0 )
          then
            Internal_String := #27 + '[H'
          else
            Internal_String := #27 + '[' + Internal_Y + ';' + Internal_X + 'H';
       { Set the return value }
        ANSI_GotoXY := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_GotoXY finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI TextColor.

    As previously defined.

***************************************)

    Function ANSI_TextColor( Color: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_TextColor starting' );
       {$EndIf}
        Internal_String := #27 + '[';
        If Color > 15
          then
            Begin
             { Turn on the blink }
              Internal_String := Internal_String + '5;';
             { Mask the high part }
              Color := Color and $0F;
            End;
        Case Color of
          Black:
            Internal_String := Internal_String + '0;30m';
          Red:
            Internal_String := Internal_String + '0;31m';
          Green:
            Internal_String := Internal_String + '0;32m';
          Brown:
            Internal_String := Internal_String + '0;33m';
          Blue:
            Internal_String := Internal_String + '0;34m';
          LightMagenta:
            Internal_String := Internal_String + '0;35m';
          Cyan:
            Internal_String := Internal_String + '0;36m';
          LightGrey:
            Internal_String := Internal_String + '0;37m';
          DarkGrey:
            Internal_String := Internal_String + '1;30m';
          LightRed:
            Internal_String := Internal_String + '1;31m';
          LightGreen:
            Internal_String := Internal_String + '1;32m';
          Yellow:
            Internal_String := Internal_String + '1;33m';
          LightBlue:
            Internal_String := Internal_String + '1;34m';
          Magenta:
            Internal_String := Internal_String + '1;35m';
          LightCyan:
            Internal_String := Internal_String + '1;36m';
          White:
            Internal_String := Internal_String + '1;37m';
          else
            Internal_String := Internal_String + '0m';
        End; {case}
       { Set the return value }
        ANSI_TextColor := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_TextColor finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Text Background.

    As previously defined.

***************************************)

    Function ANSI_TextBackground( Color: Byte ): String;
      Var
        Internal_String: String;
        Blink: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_TextBackground starting' );
       {$EndIf}
       { Get the blink attribute }
        Blink := Color and $80;
       { Set the attribute value }
        Internal_String := #27 + '[';
        If Blink <> 0
          then {Turn on the blink}
            Internal_String := Internal_String + '5;';
       { Mask the high part }
        Color := Color and $0F;
        Case Color of
          Black:
            Internal_String := Internal_String + '40m';
          Red:
            Internal_String := Internal_String + '41m';
          Green:
            Internal_String := Internal_String + '42m';
          Brown:
            Internal_String := Internal_String + '43m';
          Blue:
            Internal_String := Internal_String + '44m';
          LightMagenta:
            Internal_String := Internal_String + '45m';
          Cyan:
            Internal_String := Internal_String + '46m';
          LightGrey:
            Internal_String := Internal_String + '47m';
          DarkGrey:
            Internal_String := Internal_String + '40m';
          LightRed:
            Internal_String := Internal_String + '41m';
          LightGreen:
            Internal_String := Internal_String + '42m';
          Yellow:
            Internal_String := Internal_String + '43m';
          LightBlue:
            Internal_String := Internal_String + '44m';
          Magenta:
            Internal_String := Internal_String + '45m';
          LightCyan:
            Internal_String := Internal_String + '46m';
          White:
            Internal_String := Internal_String + '47m';
          else
            Internal_String := Internal_String + '0m';
        End; {case}
       { Set the return value }
        ANSI_TextBackground := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_TextBackground finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Text Mode.

    As previously defined.

***************************************)

    Function ANSI_TextMode( Mode: Word ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_TextMode starting' );
       {$EndIf}
        Case Mode of
          BW40:
            Internal_String := #27 + '[0h';
          Co40:
            Internal_String := #27 + '[1h';
          BW80:
            Internal_String := #27 + '[2h';
          Mono:
            Internal_String := #27 + '[2h';
          Co80:
            Internal_String := #27 + '[3h';
          Font8x8:
            Internal_String := #27 + '[21h';
          else
            Begin
              Str( Mode, Internal_String );
              Internal_String := #27 + '[' + Internal_String + 'h';
            End;
        End; {Case}
       { Set the return value }
        ANSI_TextMode := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_TextMode finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Scroll Up.

    As previously defined.

***************************************)

    Function ANSI_ScrollUp( Amount: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_ScrollUp starting' );
       {$EndIf}
        Str( Amount, Internal_String );
        Internal_String := #27 + '[' + Internal_String + 'S';
       { Set the return value }
        ANSI_ScrollUp := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_ScrollUp finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANSI Scroll Down.

    As previously defined.

***************************************)

    Function ANSI_ScrollDown( Amount: Byte ): String;
      Var
        Internal_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_ScrollDown starting' );
       {$EndIf}
        Str( Amount, Internal_String );
        Internal_String := #27 + '[' + Internal_String + 'T';
       { Set the return value }
        ANSI_ScrollDown := Internal_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANSI_ScrollDown finished, result is ' + Internal_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit Procedure.

    This procedure is called at the end
    of the program or when the program
    is halting due to an error code so
    that the unit can release handles
    and close files.

***************************************)

    Procedure Exit_Procedure; Far;
      Begin
       { Restore old exit procedure to the exit chain }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'SimCRT.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}
       { If open, then let's close the file and reassign it back to normal }
       {$I-} { Disable I/O error checking }
        Close( Input );
        Close( Output );
        Assign( Input, '' );
        Assign( Output, '' );
        ReSet( Input );
        Rewrite( Output );
       {$I+} { Enable I/O error checking }
       { We should try to release system semaphores back to the OS}
        CRT_Window.FinishIt;
       {$IfDef Trace}
        TDone( Trace_File,'Exit_Procedure finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'SimCRT.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the CRT
    variables.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Define the CRT unit variables }
        DirectVideo := False;
        CheckSnow := True;
        CheckBreak := True;
        CheckEOF := False;
        WindMin := $0000;
        WindMax := $0000;
        TextAttr := 0;
        LastMode := CO80 + Font8x8;
        SaveInt1B := Nil;
        Sound_Duration := 2000; {two seconds}
       { Set up the CRT unit window object }
        CRT_Window.StartIt( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize halting, CRT_Window.StartIt error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the new exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit.
    Set up the input and output files.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'SimCRT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'SimCRT.Txt', 'Unit starting' );
   {$EndIf}
   { Set things up }
    Initialize;
   { Open the files for input/output}
    AssignCRT( Input );
    AssignCRT( Output );
    ReSet( Input );
    ReWrite( Output );
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'SimCRT started' );
   {$EndIf}
  End.


