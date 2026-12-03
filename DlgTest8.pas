(*****************************************************************************

  Dialog Test 8 bit
    Program version 1.22

  Purpose:
    A simple program to test the dialog system.

  Features:
    Simple dialog system tester.

  Versions:
    1.00 - Original version.
    1.10 - Updated code for additional Edit tests.
    1.20 - Updated code for updated DlgCore unit.
    1.21 - Updated code for Turbo Pascal.
    1.22 - Updated code to use Prgrss unit.

  Authors:
    Paul Renaud - 2022-2023, 2018, 2016, 2015, 2002, 2000, 1996-1998, 1992.

  Dedication:
    To my cousin Crissy.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+
    Turbo Pascal versions 6+

  Systems:
    IBM OS/2, EcomStation
    Linux Arm(32/64-untested), Intel(32/64)
    MDOS, MS-DOS, PC-DOS,
    Windows (32/64).

  This program is free software; you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation; either version 2 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Program DlgTest8( Intput, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { Generates additional code for tracing purposes }
  {$UnDef Trace}
  {$Define noTrace}

 { These compilers have no equivilent to GUI, so it must be emulated }
  {$IfDef VirtualPascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Virtual Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf} {W}
   {$IfDef GUI}
    {&PMType PM}
   {$Else}
    {&PMType NoVIO}
   {$EndIf} {GUI}
   {$M 128000}
  {$EndIf} {VP}
  {$IfDef FreePascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Free Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf} {W}
   {$IfDef GUI}
    {$AppType GUI}
   {$Else}
    {$AppType Console}
   {$EndIf} {GUI}
  {$EndIf} {FP}
  {$IfNDef Linux}
   {$IfDef GUI}
    {$Define SkipWrite}
   {$EndIf} {GUI}
  {$EndIf} {Linux}

  { Set up to use overlays for Turbo Pascal }
  {$IfDef TurboPascal}
    {$Define OverLay}
    {$F+,N+,E+}              { Enable numeric co-processor or Emulation }
    {$M 65520,65520,655360}  { And use the biggest stack and heap possible }
  {$EndIf} {TP}

  Uses
   {$IfDef OverLay}
    Over,  { This unit must be loaded first or program will crash }
   {$EndIf}
    DlgSys8,
    ErrorBse,
    Images8,
   {$IfDef Trace}
    Trace,
   {$EndIf}
   {$IfNDef MSDOS}
    Semaphor,
    Threads,
   {$EndIf} {MSDOS}
    MyDlg8,
    Prgrss;

  {$IfDef OverLay}
   { Puts the following units into overlays }
   {$O CGALow8}
   {$O Cursor8}
   {$O DlgCore}
   {$O DlgCore8}
   {$O DlgSys8}
   {$O Drives}
   {$O EGALow8}
   {$O ErrorBse}
   {$O Images8}
   {$O ImgBase}
   {$O ImgBase8}
   {$O ImgCore8}
   {$O ImgDef8}
   {$O ImgSprt8}
   {$O ListCore}
   {$O MemLock}
   {$O MiscBase}
   {$O MyDlg8}
   {$O Palette8}
   {$O PPTCRT}
   {$O Pixels8}
   {$O PointSys}
   {$O Prgrss}
   {$O ScrnBse8}
   {$O ScrnHld8}
   {$O Semaphor}
   {$O Time}
   {$O VESA8}
   {$O VGALow8}
   {$O WrkCoreC}
   {$O WrkCore8}
  {$EndIf} {OverLay}

 Const
  {$IfDef CPU64}
   Thread_Stack_Size = 128000;
  {$Else}
   Thread_Stack_Size = 64000;
  {$EndIf}

  Var
   { These are used to test the edit routines }
    Editing_Real: Extended;
    Editing_Integer: LongInt;
    Percent_Read: Word;
    Editing_String: String;
   {$IfDef Trace}
    Trace_File: Trace_File_Type;
   {$EndIf}
   { These are used to test the toggle routines }
    Toggle1,
    Toggle2,
    Toggle3: Boolean;

{----------------------------------------------------------------------------}
{$IfNDef MSDOS}
{----------------------------------------------------------------------------}

  Var
    Thread_Signal: Signal_Semaphore_Type;
    Thread_Handle: Thread_Handle_Type;

(***************************************

  Function:  Thread function.

    This simple function is intended to
    run as a seperate thread and merely
    changes the percent read.

***************************************)

  Function Thread_Function( Point: Pointer ): LongInt; Far;
    Var
      My_Value: LongInt;
    Begin
      My_Value := Register_Thread_Name( 'ThreadFunction' );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Thread_Function starting' );
     {$EndIf}
      Thread_Function := 0;
      Repeat
        Update_Progress( Percent_Read, 40 );
        If Percent_Read >= $FFFF
          then
            Percent_Read := 0;
        Semaphor.Delay( 1 );
      Until Check_Signal_Semaphore( Thread_Signal ) = 0;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Thread_Function finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}
{$EndIf} {MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Test button.

    This procedure makes a dialog to
    test the toggle buttons.

***************************************)

  Procedure Test_Button;
    Const
      Title = 'Test_Button';
    Var
      My_Dialog: Element_Type_Pointer;
      My_Button: Toggle_Element_Type_Pointer;
      My_Result,
      Event_Code,
      Element_Number: LongInt;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Make the dialog box }
      My_Dialog := Make_Dialog_Box( 150, 60, 'Test the button' );
      If My_Dialog = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, dialog allocation failed' );
           {$EndIf}
            Exit;
          End;
      My_Result := My_Dialog^.Set_Position( 10, 20 );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
           {$EndIf}
            Exit;
          End;
     { Make the first toggle button }
      My_Button := Make_Toggle_Button( 0, 0, 'Toggle this', nil, Toggle1 );
      If My_Button = Nil
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Button 1 allocation failed' );
           {$EndIf}
            Exit;
          End;
      My_Result := My_Button^.Set_Position( 10, 20 );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
           {$EndIf}
            Exit;
          End;
      My_Result := My_Dialog^.Add_Sub_Element( My_Button );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
           {$EndIf}
            Exit;
          End;
     { Make the second toggle button }
      My_Button := Make_Toggle_Button( 0, 0, 'Toggle that', nil, Toggle2 );
      If My_Button = Nil
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Button 2 allocation failed' );
           {$EndIf}
            Exit
          End;
      My_Result := My_Button^.Set_Position( 10, 29 );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
           {$EndIf}
            Exit;
          End;
     { Change the look of the button for testing purposes }
      My_Button^.Alter_Button( #177+#219+#178, Green, #178+#219+#177, Red );
      My_Result := My_Dialog^.Add_Sub_Element( My_Button );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
           {$EndIf}
            Exit;
          End;
     { Make the third toggle button }
      My_Button := Make_Toggle_Button( 0, 0, 'Toggle me', nil, Toggle3 );
      If My_Button = Nil
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Button 3 allocation failed' );
           {$EndIf}
            Exit;
          End;
      My_Result := My_Button^.Set_Position( 10, 38 );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
           {$EndIf}
            Exit;
          End;
     { Change the look of the button for testing purposes }
      My_Button^.Alter_Button( '(*)', Blue, '( )', Yellow );
      My_Result := My_Dialog^.Add_Sub_Element( My_Button );
      If My_Result <> 0
        then
          Begin
            Dispose_Resources( My_Dialog );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
           {$EndIf}
            Exit;
          End;
     { Show the dialog box }
      My_Dialog^.Show( Event_Code, Element_Number, My_Result, Nil, True );
     { Clean up }
      Dispose_Resources( My_Dialog );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Test Edits.

    This procedure makes a dialog to
    test the editor routines.

***************************************)

    Procedure Test_Edits;
      Const
        Dialog_Width = 150;
        Dialog_Height = 100;
      Var
        My_Box,
        Edit_Box,
        Done_Button: Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Element_Number: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Test_Edits starting' );
       {$EndIf}
       { Make dialog box }
        My_Box := Make_Dialog_Box( Dialog_Width, Dialog_Height, 'Test Editor' );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Test_Edits exiting, Dialog allocation error' );
             {$EndIf}
              Exit;
            End;
       { Make done button }
       {$IfDef FreePascal}
        Done_Button := Make_Button( 0, 0, ' Done ', Nil, @My_Okay_Action );
       {$Else}
        Done_Button := Make_Button( 0, 0, ' Done ', Nil, My_Okay_Action );
       {$EndIf} {FP}
        If Done_Button = Nil
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Test_Edits exiting, Button allocation error' );
             {$EndIf}
              Exit;
            End;
       { Put done button in dialog box }
        New_X := ( My_Box^.Get_Width - Done_Button^.Get_Width ) div 2;
        New_Y := My_Box^.Get_Height - 20;
        My_Result := Done_Button^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Done_Button );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the string edit box }
        Edit_Box := Make_String_Edit_Box( 120, 12, Editing_String, True );
        If Edit_Box = Nil
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Test_Edits exiting, String_Edit_Box allocation error' );
             {$EndIf}
              Exit;
            End;
       { Put the edit box in the dialog box }
        My_Result := Edit_Box^.Set_Position( 10, 20 );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Edit_Box );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the Real edit box }
        Edit_Box := Make_Real_Edit_Box( 120, 12, Editing_Real, True );
        If Edit_Box = Nil
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Test_Edits exiting, Real_Edit_Box allocation error' );
             {$EndIf}
              Exit;
            End;
       { Put the edit box in the dialog box }
        My_Result := Edit_Box^.Set_Position( 10, 40 );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Edit_Box );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the Integer edit box }
        Edit_Box := Make_Integer_Edit_Box( 120, 12, Editing_Integer, True );
        If Edit_Box = Nil
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Test_Edits exiting, Integer_Edit_Box allocation error' );
             {$EndIf}
              Exit;
            End;
       { Put the edit box in the dialog box }
        My_Result := Edit_Box^.Set_Position( 10, 60 );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Edit_Box );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set dialog box position to center of screen }
        Hold := Maximum_X;
        New_X := ( Hold - Dialog_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - Dialog_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
              Dispose_Resources( My_Box );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Test_Edits exiting, Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Show the dialog box }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Dispose of the resources }
        Dispose_Resources( My_Box );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Test_Edits finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Menu test.

    This procedure runs through a series
    of dialog boxes to check the dialog
    system.

***************************************)

  Procedure Menu_Test;
    Var
      Options,
      Thread_Result,
      My_Error_Code: LongInt;
      File_Result: String;
      Red,
      Blue,
      Green: Byte;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Menu_Test starting' );
     {$EndIf} {Trace}
     { Initialize variables }
      Okay := False;
      Done := False;
      Red := 0;
      Blue := 0;
      Green := 0;
      File_Result := '';
     { Set the window name }
      Name_Window( 'Dialog System Test 8bit', 'Dialog Program' );
     { Set the color graphic mode }
     {$IfDef WindowsAll}
      Options := GraphicMode_UseDirectDraw {or GraphicMode_UseFullScreen};
     {$Else}
      Options := 0;
     {$EndIf} {Windows}
      If not Graphic_Mode( High_Colors, Options )
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Menu_Test exiting, Graphic_Mode error' );
           {$EndIf}
            Error_Dialog( 'DlgTest8.Menu_Test: Graphic_Mode error' , 1 );
            Exit;
          End;
     { Start a seperate thread to simulate reading the file }
     {$IfNDef MSDOS}
      My_Error_Code := Start_Signal_Semaphore( Thread_Signal, False );
      If My_Error_Code <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Menu_Test exiting, Start_Signal_Semapore error ', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'DlgTest8.Menu_Test: Start_Signal_Semaphore', My_Error_Code );
            Exit;
          End;
      My_Error_Code := Spawn_Thread( Thread_Handle,
                                    {$IfDef FreePascal}
                                     @Thread_Function,
                                    {$Else}
                                     Thread_Function,
                                    {$EndIf}
                                     Nil, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Error_Code <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Menu_Test exiting, Spawn_Thread error ', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'DlgTest8.Menu_Test: Spawn_Thread', My_Error_Code );
            Exit;
          End;
     {$EndIf} {MSDOS}
      Repeat
       { Initialize variables }
        Toggle1 := False;
        Toggle2 := True;
        Toggle3 := False;
        Editing_String := 'This is a string to edit';
        Editing_Real := 3.1415926;
        Editing_Integer := 100;
       { Test toggles }
        Screen_Clear;
        Test_Button;
       { Perform other tests here }
        Screen_Clear;
        Okay := Confirm_Decision( 'Decision Title', 'Decision' );
        Screen_Clear;
        Okay := Choose_Color( Red, Blue, Green );
        Screen_Clear;
        Choose_File( 'Pick-A-File', '', '', File_Result );
        Screen_Clear;
        Show_Information( 'Picked File', File_Result );
        Screen_Clear;
        Show_Progress( 'Reading File', 'Reading file', Percent_Read, True, False );
        Screen_Clear;
        Edit_String( 'Edit String', File_Result );
        Screen_Clear;
        Show_Information( 'Edited string', File_Result );
Screen_Clear;
Test_Edits;
        Done := Ask_Question( 'Quit', 'Do you wish to exit?' );
      Until Done;
     {$IfNDef MSDOS}
      My_Error_Code := Post_Signal_Semaphore( Thread_Signal );
      If My_Error_Code <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Menu_Test exiting, Post_Signal_Semaphore error ', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'DlgTest8.Menu_Test: Post_Signal_Semaphore', My_Error_Code );
            Exit;
          End;
      My_Error_Code := Wait_Thread_Done( Thread_Handle, Thread_Result );
      If My_Error_Code <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Menu_Test exiting, Wait_Thread_Done error ', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'DlgTest8.Menu_Test: Wait_Thread_Done', My_Error_Code );
            Exit;
          End;
      My_Error_Code := End_Signal_Semaphore( Thread_Signal );
      If My_Error_Code <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Menu_Test exiting, End_Signal_Semaphore error ', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'DlgTest8.Menu_Test: End_Signal_Semaphore', My_Error_Code );
            Exit;
          End;
     {$EndIf} {MSDOS}
      Restore_Mode;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Menu_Test finished' );
     {$EndIf} {Trace}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Main.

    Set up for trace if necessary.
    Run the main menu test procedure.
    Close the trace system and exit.

****************************************)

  Begin
   {$IfDef Trace}
    TSetUp( Trace_File, 'DlgTest8.Txt', 'Program starting' );
   {$EndIf} {Trace}
    Percent_Read := 0;
   {$IfDef MSDOS}
    Alter_Memory_Mode( True );
   {$EndIf} {MSDOS}
    Menu_Test;
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


