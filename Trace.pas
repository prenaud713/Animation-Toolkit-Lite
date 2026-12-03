(*****************************************************************************

  Trace
    Unit version 2.21

  Purpose:
    This unit is defined for internal tracing in a multi-threaded
    environments.

  How it works:
    Tracing is accomplished by writing information to a file.  This unit
    does so in a way so that information is not lost if the program
    crashes and the thread that wrote the information is shown.

  Features:
    Designed to save information in the event of a program crash.
    Starts the line with a unique thread identifier.
    Includes various support routines for data conversion.

  Limitations:
    Does not provide time stamps.

  Warnings:
    Be careful when using to Trace Semaphore as the two units depend on each
    other then.

  Versions:
    1.00 - Original version.
    1.01 - Updated code to fix errors.
    1.10 - Updated code for better error recovery.
    1.20 - Updated code for Linux64.
    1.30 - Updated code with new ToHexStr routine.
    1.40 - Moved string functions to String_U.
    1.41 - Updated code to eliminate Delphi bug.
    1.42 - Updated code for tracing.
    2.00 - Updated code to use thread names if possible.
    2.10 - Updated code to leave compiler info at start.
    2.11 - fixed code for early versions of turbo pascal.
    2.12 - Updated code for better Linux structure.
    2.20 - Added code to identify processor type.
    2.21 - Added code for identifying run time and date.

  Authors:
    Paul Renaud - 2023-2024, 2015-2021, 2003.

  Dedication:
    To my cousin Litta.

  Compilers:
    Turbo Pascal versions 5+
    Speed Pascal/2 version 1.5+
    Virtual Pascal version 2.1+
    Free Pascal versions 1.0.4+
    Sibyl version 2+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux ARM(32), Intel(32/64)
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

Unit Trace;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$IfNDef Ver40}
     {$N+}  { Set up Numerical coprocessor }
    {$EndIf}
   {$EndIf} {TP}

    Uses
      Semaphor;

    Type
     { This is the type used for the trace structure }
      Trace_File_Type = Record
                          Trace_File: Text;
                          Semaphore: Semaphore_Type;
                        End;

(***************************************

  Procedure:  Trace Setup.

    This procedure must be called first
    to set up the trace file.  It names
    the file what-ever is sent through
    File_Name and writes Data to it as
    the first line.

***************************************)

    Procedure TSetUp( Var Tracer: Trace_File_Type; File_Name, Data: String );

(***************************************

  Procedure:  Trace Write.

    This procedure writes the string to
    the trace file.

***************************************)

    Procedure TWrite( Var Tracer: Trace_File_Type; Data: String );

(***************************************

  Procedure:  Trace Write Line.

    This procedure writes the string to
    the trace file and moves the cursor
    to the next line of the file.

***************************************)

    Procedure TWriteLn( Var Tracer: Trace_File_Type; Data: String );

(*************************************************

  Procedure:  Trace Write Line with Integer.

    This procedure writes the string to the trace
    file, writes out the integer, then moves the
    cursor to the next line of the file.

*************************************************)

    Procedure TWriteLnInt( Var Tracer: Trace_File_Type; Data: String; Value: LongInt );

(*************************************************

  Procedure:  Trace Write Line with Boolean.

    This procedure writes the string to the trace
    file, writes out the boolean value, then moves
    the cursor to the next line of the file.

*************************************************)

    Procedure TWriteLnBoolean( Var Tracer: Trace_File_Type; Data: String; Value: Boolean );

(***************************************

  Procedure:  Trace Write Line with Real.

    This procedure writes the string to
    the trace file, writes out the real
    (floating point) value, then moves
    the cursor to the next line of the
    file.

***************************************)

    Procedure TWriteLnReal( Var Tracer: Trace_File_Type; Data: String; Value: Real );

(*************************************************

  Procedure:  Trace Write Line with Single.

    This procedure writes the string to the trace
    file, writes out the single percision floating
    point value (4 byte), then moves the cursor to
    the next line of the file.

*************************************************)

    Procedure TWriteLnSingle( Var Tracer: Trace_File_Type; Data: String; Value: Single );

(*************************************************

  Procedure:  Trace Write Line with Double.

    This procedure writes the string to the trace
    file, writes out the double percision floating
    point value (8 byte), then moves the cursor to
    the next line of the file.

*************************************************)

    Procedure TWriteLnDouble( Var Tracer: Trace_File_Type; Data: String; Value: Double );

(***************************************

  Procedure:  Trace Done.

    This procedure writes the string to
    the trace file and closes the trace
    file and element.

***************************************)

    Procedure TDone( Var Tracer: Trace_File_Type; Data: String );

(***************************************

  Procedure:  Trace Done with Integer.

    This procedure writes the string to
    the trace file, writes out the
    integer, then closes the trace file
    and element.

***************************************)

    Procedure TDoneInt( Var Tracer: Trace_File_Type; Data: String; Value: LongInt );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional debugging code --- For textmode only }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfNDef TurboPascal}
      TName,
     {$EndIf}
      StrngUtl;

{----------------------------------------------------------------------------}
{$IfDef TurboPascal}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Get thread name.

    This function returns the thread
    name for the Turbo Pascal compiler.

***************************************)


    Function Get_Thread_Name( Var Thread_Name: String ): Integer;
      Begin
        Thread_Name := 'MainThread';
        Get_Thread_Name := 0;
      End;

(***************************************

  Function:  Get thread Identifier.

    This function returns the thread
    identification number for the Turbo
    Pascal compiler.

***************************************)

    Function Get_Thread_Identifier: Integer;
      Begin
        Get_Thread_Identifier := 1;
      End;

{----------------------------------------------------------------------------}
{$EndIf} {TP}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace Set up.

    As previously defined.

***************************************)

    Procedure TSetUp( Var Tracer: Trace_File_Type; File_Name, Data: String );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Date_String,
        Time_String,
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Start_Mutex_Semaphore( Tracer.Semaphore, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TSetUp: Start_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Assign a file name }
        Assign( Tracer.Trace_File, File_Name );
       { Clear the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Rewrite( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
        If My_Result <> 0
          then
            Begin
             {$IfDef Delphi}
              Exit_Critical_Section;
             {$EndIf}
             {$IfDef Trace}
              WriteLn( 'TSetUp: Rewrite error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Write to file }
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
        If My_Result <> 0
          then
            Begin
             {$IfDef Delphi}
              Exit_Critical_Section;
             {$EndIf}
             {$IfDef Trace}
              WriteLn( 'TSetUp: WriteLn error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;

       { Write the operating system - listed in alphabetical order }
       {$I-} { Disable I/O error checking }
       {$IfDef BeOS}
        Write( Tracer.Trace_File, ' --- Operating system is BeOS/Haiku', #13, #10 );
       {$EndIf}
       {$IfDef Linux32}
        Write( Tracer.Trace_File, ' --- Operating system is Linux32', #13, #10 );
       {$EndIf}
       {$IfDef Linux64}
        Write( Tracer.Trace_File, ' --- Operating system is Linux64', #13, #10 );
       {$EndIf}
       {$IfDef MSDOS}
        WriteLn( Tracer.Trace_File, ' --- Operating system is MS-DOS/PC-DOS' );
       {$EndIf}
       {$IfDef OS2}
        WriteLn( Tracer.Trace_File, ' --- Operating system is OS/2' );
       {$EndIf}
       {$IfDef Windows32}
        WriteLn( Tracer.Trace_File, ' --- Operating system is Windows32' );
       {$EndIf}
       {$IfDef Windows64}
        WriteLn( Tracer.Trace_File, ' --- Operating system is Windows64' );
       {$EndIf}
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
        If My_Result <> 0
          then
            Begin
             {$IfDef Delphi}
              Exit_Critical_Section;
             {$EndIf}
             {$IfDef Trace}
              WriteLn( 'TSetUp: WriteLn error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;

       { Write the processor type }
       {$I-} { Disable I/O error checking }
       {$IfDef Intel16}
        WriteLn( Tracer.Trace_File, ' --- Processor is x86 16-bit' );
       {$Else}
       {$IfDef Intel32}
        WriteLn( Tracer.Trace_File, ' --- Processor is x86 32-bit' );
       {$Else}
       {$IfDef AMD64}
        WriteLn( Tracer.Trace_File, ' --- Processor is x86 64-bit' );
       {$Else}
       {$IfDef Arm32}
        WriteLn( Tracer.Trace_File, ' --- Processor is Arm 32-bit' );
       {$Else}
       {$IfDef Arm64}
        WriteLn( Tracer.Trace_File, ' --- Processor is Arm 64-bit' );
       {$Else}
        WriteLn( Tracer,Trace_File, ' --- Unknown processor' );
       {$EndIf} {Arm32}
       {$EndIf} {Arm64}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Intel16}
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
        If My_Result <> 0
          then
            Begin
             {$IfDef Delphi}
              Exit_Critical_Section;
             {$EndIf}
             {$IfDef Trace}
              WriteLn( 'TSetUp: WriteLn error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;

       { Write the compiler - listed in alphabetical order }
       {$I-} { Disable I/O error checking }
       {$IfDef Delphi}
        Write( Tracer.Trace_File, ' --- Compiler is Delphi', #13, #10 );
       {$EndIf}
       {$IfDef FreePascal}
        Write( Tracer.Trace_File, ' --- Compiler is Free Pascal', #13, #10 );
       {$EndIf}
       {$IfDef SpeedPascal}
        Write( Tracer.Trace_File, ' --- Compiler is Speed Pascal 2/Sibyl', #13, #10 );
       {$EndIf}
       {$IfDef TurboPascal}
        WriteLn( Tracer.Trace_File, ' --- Compiler is Turbo Pascal' );
       {$EndIf}
       {$IfDef VirtualPascal}
        Write( Tracer.Trace_File, ' --- Compiler is Virtual Pascal', #13, #10 );
       {$EndIf}
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
        If My_Result <> 0
          then
            Begin
             {$IfDef Delphi}
              Exit_Critical_Section;
             {$EndIf}
             {$IfDef Trace}
              WriteLn( 'TSetUp: WriteLn error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        Get_Date( Date_String );
        Get_Time2( Time_String );
        Write( Tracer.Trace_File, ' --- Start date is: ', Date_String, #13, #10 );
        Write( Tracer.Trace_File, ' --- Start time is: ', Time_String, #13, #10 );

       { Close the file }
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TSetUp: Close error ', My_Result );
             {$EndIf}
            End;
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TSetUp: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace Write.

    As previously defined.

***************************************)

    Procedure TWrite( Var Tracer: Trace_File_Type; Data: String );
      Var
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWrite: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWrite: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Write the line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Write( Tracer.Trace_File, Data );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWrite: Write error ', My_REsult );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWrite: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace Write Line.

    As previously defined.

***************************************)

    Procedure TWriteLn( Var Tracer: Trace_File_Type; Data: String );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLn: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLn: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add a line to the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLn: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLn: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Trace Write Line with Integer.

    As previously defined.

*************************************************)

    Procedure TWriteLnInt( Var Tracer: Trace_File_Type; Data: String; Value: LongInt );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnInt: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnInt: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Write the line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, ' ', Value, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, ' ', Value, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnInt: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnInt: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace Write Line with Real.

    As previously defined.

***************************************)

    Procedure TWriteLnReal( Var Tracer: Trace_File_Type; Data: String; Value: Real );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnReal: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnReal: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add the line to the end of the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, ' ', Value:10:5, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, ' ', Value:10:5, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnReal: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnReal: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Trace Write Line with Single.

    As previously defined.

*************************************************)

    Procedure TWriteLnSingle( Var Tracer: Trace_File_Type; Data: String; Value: Single );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnSingle: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnSingle: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add the line to the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, ' ', Value:10:5, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, ' ', Value:10:5, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnSingle: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnSingle: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Trace Write Line with Double.

    As previously defined.

*************************************************)

    Procedure TWriteLnDouble( Var Tracer: Trace_File_Type; Data: String; Value: Double );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnDouble: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnDouble: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add a line to the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, ' ', Value:15:8, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, ' ', Value:15:8, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnDouble: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnDouble: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Trace Write Line with Boolean.

    As previously defined.

*************************************************)

    Procedure TWriteLnBoolean( Var Tracer: Trace_File_Type; Data: String; Value: Boolean );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnBoolean: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnBoolean: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add the line to the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, ' ', Value, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, ' ', Value, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnBoolean: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TWriteLnBoolean: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace Done.

    As previously defined.

***************************************)

    Procedure TDone( Var Tracer: Trace_File_Type; Data: String );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDone: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDone: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add a line to the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDone: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDone: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
       { Destroy the semaphore }
        My_Result := End_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDone: End_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace Done with Integer.

    As previously defined.

***************************************)

    Procedure TDoneInt( Var Tracer: Trace_File_Type; Data: String; Value: LongInt );
      Var
        My_Result,
        Thread_Result: Integer_Type;
        Thread_Name: String;
      Begin
        Thread_Result := Get_Thread_Name( Thread_Name );
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDoneInt: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the file for adding a line }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Append( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDoneInt: Append error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Add a line to the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        If Thread_Result = 0
          then
            Write( Tracer.Trace_File, '[', Thread_Name, '] ', Data, ' ', Value, #13, #10 )
          else
            Write( Tracer.Trace_File, '[', Get_Thread_Identifier, '] ', Data, ' ', Value, #13, #10 );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDoneInt: WriteLn error ', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
              Exit;
            End;
       { Close and save the file }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Tracer.Trace_File );
        My_Result := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDoneInt: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
       { Dispose of the semaphore }
        My_Result := End_Mutex_Semaphore( Tracer.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              WriteLn( 'TDoneInt: End_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the P trace if needed.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Trace initialized' );
   {$EndIf}
  End.


