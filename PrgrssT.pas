(*****************************************************************************

  Progress Displayer TrueColor
    Unit version 1.02

  Purpose:
    To display the progress dialog.

  Features:
    The progress dialog runs in it's seperate thread.

  Limitations:
    As currently designed, must use the defined progress values.
    Not thread safe on a unit level.

  Versions:
    1.00 - Original version.
    1.10 - Updated code to deal with OS/2 stack issue.
    1.01 - Updated code for tracing.
    1.02 - Minor changes.

  Authors:
    Paul Renaud - 2018-2022

  Dedication:
    To my grandnephew Kreigen.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64-untested), Intel(32/64)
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

Unit PrgrssT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef MSDOS}
    Unsupported operating system.
   {$EndIf}

    Var
      Progress,
      Minor_Progress: Word;

(***************************************

  Procedure:  Start progress dialog.

    This procedure starts the thread
    that displays a progress dialog.

***************************************)

    Procedure Start_Progress_Dialog( Const Display_String: String );

(***************************************

  Procedure:  Start progress 2 dialog.

    This procedure starts the thread
    that displays a duel progress
    dialog.

***************************************)

    Procedure Start_Progress2_Dialog( Const Display_String: String );

(***************************************

  Procedure:  Wait progress finished.

    This procedure waits until the
    progress dialog is finished.

***************************************)

    Procedure Wait_Progress_Finished;

(***************************************

  Procedure:  Show Error Message.

    This procedure displays an error
    message on the graphical screen.

***************************************)

    Procedure Show_Error_Message( Const Message_Title, Error_Message: String; Error_Code: LongInt );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional code for tracing purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MemLock,
      MyDlgT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Threads,
      ThrdMng,
     {$IfNDef SpeedPascal}
      SysUtils,  { Needed for exception management }
     {$EndIf}
      StrngUtl;

    Const
     { This defines the size of the thread's stacks }
     {$IfDef CPU64}
      Thread_Stack_Size = 256000;
     {$Else}
      Thread_Stack_Size = 86000;  { need larger stack for OS/2 }
     {$EndIf}

    Var
     { This holds old the exit procedure }
      Old_Exit_Procedure: Pointer;

     { These are used to manage the progress indicator thread }
      Thread_Manager: Thread_Manager_Structure;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Progress Thread.

    This simple function is runs as a
    seperate thread and displays the
    progress as the file is read in.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Progress_Thread( Point: Pointer ): LongInt;
      Const
        Title = 'Progress_Thread';
      Var
        My_String: ^String absolute Point;
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'ProgressThread' );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
         { Start the progress dialog }
          Show_Progress( My_String^, My_String^, Progress, False, True );
         { Set return value }
          Progress_Thread := 0;
        Except
         {$IfDef SpeedPascal}
          On EGPFault do
            Raise;
          On EPageFault do
            Raise;
          On EStackFault do
            Raise;
         {$Else}
          On EAccessViolation do
            Raise;
          On EStackOverflow do
            Raise;
         {$EndIf} {SP}
          else
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'PrgrssT.' + Title + ': Exception occured', Exception_Occured );
             {$EndIf}
              Progress_Thread := Exception_Occured;
            End;
        End;
       { Dispose of memory }
        Memory_Lock;
        Dispose( My_String );
        Memory_Unlock;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Progress 2 Thread.

    This simple function is runs as a
    seperate thread and displays the
    progress as the file is read in.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Progress_2_Thread( Point: Pointer ): LongInt;
      Const
        Title = 'Progress_2_Thread';
      Var
        My_String: ^String absolute Point;
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'Progress2Thread' );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
         { Start the progress dialog }
          Show_Progress2( My_String^, My_String^, Progress, Minor_Progress, False, True );
         { Set the return code }
          Progress_2_Thread := 0;
        Except
         {$IfDef SpeedPascal}
          On EGPFault do
            Raise;
          On EPageFault do
            Raise;
          On EStackFault do
            Raise;
         {$Else}
          On EAccessViolation do
            Raise;
          On EStackOverflow do
            Raise;
         {$EndIf} {SP}
          else
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'PrgrssT.' + Title + ': Exception occured', Exception_Occured );
             {$EndIf}
              Progress_2_Thread := Exception_Occured;
            End;
        End;
       { Dispose of memory }
        Memory_Lock;
        Dispose( My_String );
        Memory_Unlock;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start progress dialog.

    As previously defined.

***************************************)

    Procedure Start_Progress_Dialog( Const Display_String: String );
      Const
        Title = 'Start_Progress_Dialog';
      Var
        My_Result: LongInt;
        Hold: ^String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Progress := 0;
       { Allocate memory }
        Memory_Lock;
        New( Hold );
        Memory_Unlock;
       { Copy string }
        Hold^ := Display_String;
       {$IfDef FreePascal}
        My_Result := Thread_Manager.Start_Task( @Progress_Thread, Hold, False );
       {$Else}
        My_Result := Thread_Manager.Start_Task( Progress_Thread, Hold, False );
       {$EndIf} {FP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Task error ', My_Result );
             {$EndIf}
              Show_Error_Message( Title, 'Start_Task error ', My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start progress 2 dialog.

    As previously defined.

***************************************)

    Procedure Start_Progress2_Dialog( Const Display_String: String );
      Const
        Title = 'Start_Progress2_Dialog';
      Var
        My_Result: LongInt;
        Hold: ^String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Progress := 0;
       { Allocate memory }
        Memory_Lock;
        New( Hold );
        Memory_Unlock;
       { Copy string }
        Hold^ := Display_String;
       {$IfDef FreePascal}
        My_Result := Thread_Manager.Start_Task( @Progress_2_Thread, Hold, False );
       {$Else}
        My_Result := Thread_Manager.Start_Task( Progress_2_Thread, Hold, False );
       {$EndIf} {FP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Task error ', My_Result );
             {$EndIf}
              Show_Error_Message( Title, 'Start_Task error ', My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Wait progress finished.

    As previously defined.

***************************************)

    Procedure Wait_Progress_Finished;
      Const
        Title = 'Wait_Progress_Finished';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { If thread not already done, signal progress dialog to exit }
        Progress := $FFFF;
       { Wait until the thread is finished }
        My_Result := Thread_Manager.Wait_Until_Done( 200 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Until_Done error ', My_Result );
             {$EndIf}
              Show_Error_Message( Title, 'Wait_Until_Done error ', My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Show Error Message.

    As previously defined.

***************************************)

    Procedure Show_Error_Message( Const Message_Title, Error_Message: String; Error_Code: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Show_Error_Message starting' );
       {$EndIf}
        Show_Information( Message_Title, Error_Message + ToStr( Error_Code ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Show_Error_Message finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This routine is called at the end of
    the program to stop the thread.

***************************************)

    Procedure Uninitialize;
      Var
        My_Result: LongInt;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfNDef SpeedPascal}
       { Exit if not ending normally }
        If ErrorAddr <> Nil
          then
            Exit;
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'PrgrssT.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { End the progress thread }
       {$IfDef FreePascal}
        Thread_Manager.Finish;
        My_Result := Thread_Manager.Get_Error_Code;
       {$Else}
        Thread_Manager.Finish( My_Result );
       {$EndIf} {FP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: Thread_Manager.Finish error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PrgrssT.Uninitialize: Thread_Manager.Finish error ', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'PrgrssT.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This routine is called at the start
    of the program to begin the thread.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize variables }
        Progress := 0;
        My_Result := 0;
       { Start the progress thread }
        Thread_Manager.Start( Thread_Stack_Size, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Thread_Manager.Start error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PrgrssT.Initialize: Thread_Manager.Start error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set the exit procedure in the exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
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
    WriteOut( 'PrgrssT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PrgrssT.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PrgrssT started' );
   {$EndIf}
  End.




