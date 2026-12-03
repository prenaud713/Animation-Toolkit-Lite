(*****************************************************************************

  Error Base
    Unit version 2.70.

  This unit is designed to allow the units to have a direct method of
  displaying an error message regardless of which graphic mode the program is
  running in.

  How it works:
    The procedure puts the system back into a graphic mode that can display
    an error message if necessary and then displays the error message.

  Features:
    Handles displaying error messages for multiple program types.

  Limitations:

  Warnings!
    Very basic error message system, but necessary for writing graphic
    programs.

  Versions
    1.00 - Original unit.
    2.00 - Added a universal error dialog routine.
    2.10 - Updated Error_Dialog code to prevent additional error in
           FullScreen mode.
    2.20 - Added tracing code.
    2.30 - Updated code to make it compatable with Free Pascal compiler.
    2.31 - Updated code to support BeOS.
    2.40 - Updated code to work better with virtual pascal.
    2.41 - Minor update to use the Trace unit.
    2.42 - Updated code to support Linux.
    2.50 - Updated code for Windows64 and Delphi.
    2.51 - Updated code for Virtual Pascal Linux.
    2.52 - Updated code for Linux 32/64.
    2.53 - Updated code for BeOS and Haiku(32)
    2.60 - Updated routine to eliminate last parameter.
    2.61 - Updated code for tracing.
    2.62 - Updated code for clarity.
    2.63 - Updated code for FreePascal Linux.
    2.70 - Added new severe error dialog routine & other enhancements.

  Authors:
    Paul Renaud - 2024, 2016-2022, 2003, 2002.

  Dedication:
    To Mary.

  Compilers:
    Speed Pascal/2 version 1.5+
    Virtual Pascal version 2.1+
    Turbo Pascal version 5+
    Free Pascal versions 1.0.4+
    Delphi versions 4+

  Systems:
    BeOS (unfinished)
    Haiku (unfinished)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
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

Unit ErrorBse;

 {Determine which compiler is building}
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set unit up for Overlays }
   {$EndIf}

   {$IfDef Linux}
    Uses
      LnXStart;
   {$EndIf}

   { Defines the application type for the compiler }
   {$IfDef BeOS}
    Const
      ApplicationType = 1;
   {$EndIf}
   {$IfDef MSDOS}
    Const
      ApplicationType = 0;
   {$EndIf}
   {$IfDef WindowsAll}
    Const
      ApplicationType = 1;
   {$EndIf}

    Type
      EString = String;

(*************************************************

  Virtual Procedure:  Restore Graphic Mode.

    When absolutely necessary, this procedure can
    be overridden to put the system back into a
    video mode that can display an error message.

*************************************************)

    Var
      Restore_Graphic_Mode: Procedure;

(***************************************

    Procedure:  Error dialog.

      This procedure displays a warning
      message to the user for errors.
      First it issues a warning beep,
      then it displays a dialog box if
      it's used in GUI applications.

***************************************)

    Procedure Error_Dialog( Error_Data: EString; Error_Code: LongInt );

(***************************************

    Procedure:  Severe error dialog.

      This procedure displays a warning
      message to the user for errors.
      First it issues a warning beep,
      then it displays a dialog box if
      it's used in GUI applications.

***************************************)

    Procedure Severe_Error_Dialog( Error_Data: EString; Error_Code: LongInt );

(***************************************

    Procedure:  RunError/Halt.

      These procedures overrides the
      standard unit for Speed-Pascal/2
      as RunError keeps generating
      additional errors indefinately.

***************************************)

   {$IfDef SpeedPascal}
    Procedure RunError( Error_Code: LongInt );

    Procedure Halt( Error_Code: LongInt );
   {$EndIf}

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$Undef Trace}
    {$Define noTrace}

    Uses
     {$IfDef BeOS}
      BeKernel,
(*                        Unfinished.
      BeInt,
      BeApp,
      MemLock,
*)
     {$Else}
     {$IfDef Linux}
      X_Lib,
      CRT,
     {$Else}
     {$IfDef MSDOS}
      CRT,
     {$Else}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      PMWin,
      BseSub,
      BseDos,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Def,
      OS2Base,
      OS2PMAPI,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      PMWin,
      VioCalls,
      DosCalls,
     {$EndIf} {FP}
      OS2Supp,
     {$Else}
     {$IfDef WindowsAll}
     {$IfDef SpeedPascal}
      WinUser,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$Else}
     {$IfDef Delphi}
      Windows,
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {Win}
     {$EndIf} {OS/2}
     {$EndIf} {MSDOS}
     {$EndIf} {Lnx}
     {$EndIf} {BeOS}
     {$IfDef Trace}
      Trace,
      StrngUtl,
     {$EndIf}
      ECodes;

   {$IfDef FreePascal}
    Type
      HMQ = LongInt;
      HAB = LongInt;
   {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}


{----------------------------------------------------------------------------}

(***************************************

    Procedure:  Error Console.

      This procedure handles a console
      mode error.

***************************************)

    Procedure Error_Console( Error_Data: EString; Error_Code: LongInt );
      Const
        Title = 'Error_Console';
      Var
        My_Result: LongInt;
        My_Data: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
        ClrScr;
       {$IfDef VirtualPascal}
        PlaySound( 2000, 500 );
       {$Else}
        Sound( 2000 );
        Delay( 500 );
        NoSound;
       {$EndIf}
        TextColor( LightRed );
        WriteLn( 'Error!' );
        TextColor( White );
        WriteLn;
        WriteLn( Error_Data, ' ', Error_Code );
        WriteLn;
        TextColor( LightGreen );
        WriteLn( 'Please press ENTER' );
        TextColor( White );
        ReadLn;
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
(* This doesn't work properly while in VESA graphic mode!
        DirectVideo := False;
        ClrScr;
        Sound( 500 );
        Delay( 100 );
        NoSound;
        TextColor( LightRed );
        WriteLn( 'Error!' );
        TextColor( White );
        WriteLn;
        WriteLn( Error_Data, ' ', Error_Code );
        WriteLn;
        TextColor( LightGreen );
        WriteLn( 'Please press ENTER' );
        TextColor( White );
        ReadLn;
*)
       {$EndIf} {MSDOS}

       {$IfDef OS2}
        My_Result := DosBeep( 500, 100 );
        My_Data := 1; { Non-Transparent mode and Wait for availability }
        My_Result := VioPopUp( My_Data, 0 );
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': VioPopUp enabled okay' );
             {$EndIf}
             {$I-}
              WriteLn( 'Error!' );
              WriteLn;
              WriteLn( Error_Data, ' ', Error_Code );
              WriteLn;
              WriteLn( 'Please press ENTER' );
              ReadLn;
             {$I+}
              My_Result := VioEndPopUp( 0 );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': VioEndPopUp enabled, result is ', My_Result );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': VioPopUp error ', My_Result );
             {$EndIf}
              My_Result := DosBeep( 1000, 10000 );
            End;
       {$EndIf} {OS/2}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

    Procedure:  Error GUI.

      This procedure handles a GUI
      mode error.

***************************************)

    Procedure Error_GUI( Error_Data: EString; Level, Error_Code: LongInt );
      Const
        Title = 'Error_GUI';
       {$IfDef SpeedPascal}
        Message_Heading: CString = 'Error';
       {$Else}
       {$IfDef VirtualPascal}
        Message_Heading: PChar = 'Error';
       {$Else}
        Message_Heading = 'Error';
       {$EndIf} {VP}
       {$EndIf} {SP}
      Var
        My_Result: LongInt;
       {$IfDef BeOS}
        My_Alert_Box: ^BAlert;
       {$EndIf} {BeOS}
       {$IfDef Linux}
        My_Window: TWindow;
        New_Event: TXEvent;
        The_Message: PChar;    {$H+}
        Use_Width,
        Use_Height,
        My_Input_Type: LongInt;
        My_Colormap: TColorMap;
        Use_Color,
        Close_Color: TXColor;
        My_Color,
        My_Black: LongInt;
        Leave: Boolean;
       {$EndIf} {Lnx}
       {$IfDef OS2}
        Style: LongInt;
        My_Anchor_Block: HAB;
        My_Message_Queue: HMQ;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Style: LongInt;
        Current_Window: HWnd;
       {$EndIf} {Win}
        My_Number,
        My_Message: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Str( Error_Code, My_Number );
        My_Message := Error_Data + ' ' + My_Number;

       {$IfDef BeOS}
(*
        Memory_Lock;
        New( My_Alert_Box );
        Memory_Unlock;
        If My_Alert_Box <> Nil
          then
            Begin
              My_Alert_Box^.Start( Message_Heading, My_Message, 'Okay', Nil, Nil,
                                   B_Width_As_Usual, B_Even_Spacing, B_Warning_Alert );
              My_Alert_Box^.SetShortCut( 0, B_Escape );
              My_Result := My_Alert_Box^.Go; { Show the message and delete }
              My_Alert_Box := Nil;
            End;
*)
       {$EndIf} {BeOS}

       {$IfDef Linux}
        If The_X_Display <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- The screen width is', X_Screen_Width );
              TWriteLnInt( Trace_File, Title + '--- The screen height is', X_Screen_Height );
             {$EndIf}
             { Ring the bell for a sound }
              XBell( The_X_Display, 95 );
             { Set up the color map to the default value }
              My_ColorMap := DefaultColormap( The_X_Display, The_X_Screen );
             { Poll for the black color }
              My_Result := XAllocNamedColor( The_X_Display, My_ColorMap, 'Black' + #0, Use_Color, Close_Color );
              My_Black := Use_Color.Pixel;
{new}
             { Poll for the background color }
              Case Level of
                0:
                  My_Result := XAllocNamedColor( The_X_Display, My_ColorMap, 'Yellow' + #0, Use_Color, Close_Color );
                1:
                  My_Result := XAllocNamedColor( The_X_Display, My_ColorMap, 'Orange' + #0, Use_Color, Close_Color );
                else
                  My_Result := XAllocNamedColor( The_X_Display, My_ColorMap, 'Red' + #0, Use_Color, Close_Color );
              End; {case}
              My_Color := Use_Color.Pixel;
{new}
             { We're doing a X display box }
              The_Message := PChar( My_Message );
             { Calculate the needed size for the window }
              Use_Width := Length( My_Message ) * 10;
              Use_Height := 100;
             { Clip the dimension to the sreeen width }
              If Use_Width > X_Screen_Width
                then
                  Use_Width := X_Screen_Width;
             { Create a window }
              My_Window := XCreateSimpleWindow( The_X_Display, RootWindow( The_X_Display, The_X_Screen ),
                                                ( X_Screen_Width - Use_Width ) div 2,
                                                ( X_Screen_Height - Use_Height ) div 2,
                                                Use_Width, Use_Height, 0, My_Black, My_Color );
             { Set up the input types }
              My_Input_Type := ExposureMask or KeyPressMask or KeymapStateMask or ButtonPressMask;
             { Select the kind of events we are seeking }
              XSelectInput( The_X_Display, My_Window, My_Input_Type );
             { Set the window name }
              XStoreName( The_X_Display, My_Window, Message_Heading );
             { Clear the window }
              XClearWindow( The_X_Display, My_Window );
             { Show the window }
              XMapRaised( The_X_Display, My_Window );
             { Do the event loop }
              Leave := False;
              Repeat
               { Get the event }
                XNextEvent( The_X_Display, New_Event );
               { Draw or redraw the window }
                Case New_Event._Type of
                  Expose:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '--- Expose event starting' );
                     {$EndIf}
                     { Draw the window text }
                      XDrawString( The_X_Display, My_Window, DefaultGC( The_X_Display, The_X_Screen ), 30, 50,
                                  {$IfDef FreePascal}
                                   The_Message, StrLen( The_Message ) );
                                  {$Else}
                                   The_Message, Length( My_Message ) );
                                  {$EndIf}
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '--- Expose event finished' );
                     {$EndIf}
                    End;
                  KeyMapNotify:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '--- KeyMapNotify event starting' );
                     {$EndIf}
                      XRefreshKeyboardMapping( @New_Event.XMapping );
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '--- KeyMapNotify event finished' );
                     {$EndIf}
                    End;
                  DestroyNotify:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '--- DestroyNotify event occured' );
                     {$EndIf}
                      Leave := True;
                    End;
                  LeaveNotify:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': LeaveNotify event occured' );
                     {$EndIf}
                    End;
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + '--- other event occured' );
                     {$EndIf}
                    End;
                End; {case}
              Until ( New_Event._Type in [ KeyPress, ButtonPress ] ) or Leave;
             { Destroy the window }
              XDestroyWindow( The_X_Display, My_Window );
            End
          else { An error happened!!! Somehow we got an ApplicationType of 1 with no display!! }
            Error_Console( Error_Data, Error_Code );
       {$EndIf} {Lnx}

       {$IfDef OS2}
       { Set up an anchor block; This is necessary for the internal error routines and to set up the message queue }
        My_Anchor_Block := WinInitialize( 0 );
        If My_Anchor_Block = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': WinInitialize error' );
             {$EndIf}
              WinAlarm( HWND_Desktop, Wa_Error );
              Exit;
            End;
       { Set up the message queue.  This is necessary for the message box to work.  It one already exists it will return
         a harmless error }
        My_Message_Queue := WinCreateMsgQueue( My_Anchor_Block, 0 );
        If My_Message_Queue = 0
          then
            Begin
              My_Result := WinGetLastError( My_Anchor_Block );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': WinCreateMsgQueue error ', My_Result and $FFFF );
             {$EndIf}
             { Don't draw attention to this error as its probable that one already existed }
            End;
        Case Level of
          0:
            Style := MB_Ok or MB_Warning;
          else
            Style := MB_Ok or MB_Error;
        End; {case}
       {$IfDef SpeedPascal}
        My_Result := WinMessageBox( HWND_Desktop, 0, My_Message, Message_Heading, 0, Style );
       {$Else}
        My_Message := My_Message + #0;
       {$IfDef VirtualPascal}
        My_Result := WinMessageBox( HWND_Desktop, 0, @My_Message[ 1 ], Message_Heading, 0, Style );
       {$Else}
       {$IfDef FreePascal}
        My_Result := WinMessageBox( HWND_Desktop, 0, PChar( @My_Message[ 1 ] ), Message_Heading, 0, Style );
       {$Else}
        Not yet implemented.
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$EndIf} {SP}
        If My_Result = MBID_Error
          then
            Begin
              My_Result := WinGetLastError( My_Anchor_Block );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': WinMessageBox error ', My_Result and $FFFF );
             {$EndIf}
             { Draw attention to this error as that's all possible at this point }
              WinAlarm( HWND_Desktop, WA_Error );
            End;
       { Destroy the message queue if one was created }
        If My_Message_Queue <> 0
          then
            If not WinDestroyMsgQueue( My_Message_Queue )
              then
                Begin
                  My_Result := WinGetLastError( My_Anchor_Block );
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': WinDestroyMsgQueue error ', My_Result and $FFFF );
                 {$EndIf}
                End;
       { May as well dispose of the anchor block as well }
        If not WinTerminate( My_Anchor_Block )
          then
            Begin
              WinAlarm( HWND_Desktop, Wa_Error );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': WinTerminate error' );
             {$EndIf}
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        Case Level of
          0:
            Style := MB_IconAsterisk;
          else
            Style := MB_IconHand;
        End; {case}
        Current_Window := GetActiveWindow;
        MessageBeep( Style );
       {$IfDef SpeedPascal}
        My_Result := MessageBox( Current_Window, My_Message, Message_Heading, Style );
       {$Else}
        My_Message := My_Message + #0;
       {$IfDef VirtualPascal}
        My_Result := MessageBox( HWND_Desktop, PChar( @My_Message[ 1 ] ), Message_Heading, Style );
       {$Else}
       {$IfDef FreePascal}
        My_Result := MessageBox( HWND_Desktop, PChar( @My_Message[ 1 ] ), Message_Heading, Style );
       {$Else}
       {$IfDef Delphi}
        My_Result := MessageBox( HWND_Desktop, @My_Message, Message_Heading, Style );
       {$Else}
        Not yet implemented.
       {$EndIf} {D}
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$EndIf} {SP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MessageBox error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

    Procedure:  Error dialog.

      As previously defined.

***************************************)

    Procedure Error_Dialog( Error_Data: EString; Error_Code: LongInt );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Dialog starting ( ' +  Error_Data + ' ' + ToStr( Error_Code ) + ' )' );
       {$EndIf}
        Restore_Graphic_Mode;
        Error_Code := Error_Code and $FFFF;
        If Error_Code = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Error_Dialog exiting, error code clear' );
             {$EndIf}
              Exit;
            End;
        If ApplicationType = 1
          then
            Error_GUI( Error_Data, 0, Error_Code )
          else
            Error_Console( Error_Data, Error_Code );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Dialog finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

    Procedure:  Severe error dialog.

      As previously defined.

***************************************)

    Procedure Severe_Error_Dialog( Error_Data: EString; Error_Code: LongInt );
      Const
        Title = 'Severe_Error_Dialog';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting ( ' +  Error_Data + ' ' + ToStr( Error_Code ) + ' )' );
       {$EndIf}
        Restore_Graphic_Mode;
        Error_Code := Error_Code and $FFFF;
        If Error_Code = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, error code clear' );
             {$EndIf}
              Exit;
            End;
        If ApplicationType = 1
          then
            Error_GUI( Error_Data, 1, Error_Code )
          else
            Error_Console( Error_Data, Error_Code );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef SpeedPascal}
{----------------------------------------------------------------------------}

(***************************************

    Procedure:  Run-Error.

      As previously defined.

***************************************)

    Procedure RunError( Error_Code: LongInt );
      Begin
       {$IfDef OS2}
        DOSExit( Exit_Process, Error_Code );
       {$Else}
        System.RunError( Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

    Procedure:  Halt.

      As previously defined.

***************************************)

    Procedure Halt( Error_Code: LongInt );
      Begin
       {$IfDef OS2}
        DOSExit( Exit_Process, Error_Code );
       {$Else}
        System.Halt( Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Default restore procedure.

    This procedure is called to restore
    the graphic screen to it's origional
    state if necessary.

***************************************)

    Procedure Default_Restore_Procedure;
     {$IfNDef TurboPascal} Far; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_Restore_Procedure called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ErrorBse starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ErrorBse.Txt', 'Unit starting' );
   {$EndIf}
   {$IfNDef FreePascal}
    Restore_Graphic_Mode := Default_Restore_Procedure;
   {$Else}
    Restore_Graphic_Mode := @Default_Restore_Procedure;
   {$EndIf}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ErrorBse started' );
   {$EndIf}
  End.


