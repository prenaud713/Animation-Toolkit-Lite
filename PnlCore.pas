(******************************************************************************

  Panel Core
    Unit version 1.22

  This unit holds a minor object type used for drawing panels in a multi-
    threaded system.

  Purpose:
    Holds the core panel type for the panel drawing unit.

  How it works:
    Not much to tell, it simply incorporates the semaphores into the object
    type.

  Features:
    Has error checking.

  Limitations:
    No error recovery code.

  Versions:
    1.00 - original version derived from Panels
    1.10 - updated code to support Turbo Pascal overlay.
    1.11 - Updated code to use Trace unit and other enhancements.
    1.20 - Updated unit for Delphi and Windows64.
    1.21 - Updated code for tracing.
    1.22 - Added routine for thread.

  Authors:
    Paul Renaud - 2019-2022, 2015-2017, 2002-2003.

  Dedication:
    To St. Marianne.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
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

Unit PnlCore;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlay & Numeric co-processor }
   {$EndIf}

    Uses
      Semaphor;

    Type
     { defines record types for vector operations }
      Side_Record_Type = packed Record  { DO NOT CHANGE! }
                           X,
                           V: Double;
                         End;

      Texture_Record_Type = packed Record  { DO NOT CHANGE! }
                              I,
                              J: Double;
                            End;

      Single_Color_Array = packed Record  { DO NOT CHANGE! }
                             Red,
                             Blue,
                             Green,
                             Alpha: Single;
                           End;

      Integer_Color_Array = packed Record  { DO NOT CHANGE! }
                              Red,
                              Blue,
                              Green,
                              Alpha: LongInt;
                            End;

     { This defines the panel core type }
      Panel_Draw_Type = Object( Semaphore_Object_Type )
                          Draw_Start,
                          Draw_Finish: Event_Semaphore_Type;
                          Constructor Start( Var My_Result: Integer_Type );
                         {$IfDef FreePascal}
                          Destructor Finish;
                         {$Else}
                          Destructor Finish( Var My_Result: Integer_Type );
                         {$EndIf}
                          Procedure Do_Thread;
                        End;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Panel draw type - Start.

    This method initializes the
    structure and sets up the
    semaphores.

***************************************)

    Constructor Panel_Draw_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Panel_Draw_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the default object type }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the object semaphores }
        My_Result := Start_Signal_Semaphore( Draw_Start, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Draw_Start ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Start_Signal_Semaphore( Draw_Start ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Start_Signal_Semaphore( Draw_Finish, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Draw_Finish ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Start_Event_Semaphore( Draw_Finish ) error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Panel draw type - Finish.

    This method un-initializes the structure and
    sets the semaphores

*************************************************)

    Destructor Panel_Draw_Type.Finish;
      Const
        Title = 'Panel_Draw_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish the core object type }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Semaphore_Object_Type.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Semaphore_Object_Type.Uninitialize error', My_Result );
             {$EndIf}
            End;
       { End the object semaphores }
        My_Result := End_Signal_Semaphore( Draw_Start );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Draw_Start ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': End_Signal_Semaphore( Draw_Start ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Draw_Finish );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Draw_Finish ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': End_Signal_Semaphore( Draw_Finish ) error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Panel draw type - Do Thread.

    This method is used in some descendent
    structures to communicate with threads.

*************************************************)

    Procedure Panel_Draw_Type.Do_Thread;
      Const
        Title = 'Panel_Draw_Type.Do_Thread';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reset the semaphore }
        My_Result := Reset_Signal_Semaphore( Draw_Finish );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Finish ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Reset_Signal_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Post a signal to the thread }
        My_Result := Post_Signal_Semaphore( Draw_Start );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Draw_Start ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Wait for thread to reply }
        My_Result := Wait_Signal_Semaphore( Draw_Finish );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Finish ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlCore.' + Title + ': Wait_Signal_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PnlCore.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PnlCore initialized' );
   {$EndIf}
  End.



