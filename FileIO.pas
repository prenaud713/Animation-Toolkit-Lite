(*****************************************************************************

  File I/O
    Unit version 1.10

  This unit contains various supporting procedure for reading files.

  Purpose:
    This unit holds various file procedures that apparently aren't thread
    safe for the Delphi compiler.  It wraps the functions together in
    semaphores to prevent more than one thread accessing them at a time.

  Features:
    Eliminates the headache of the program issuing random exceptions when
    it's compiled with the Delphi compiler.

  Limitations:

  Versions
    1.00 - original version derived from PicRdCrC
    1.01 - Updated code for tracing.
    1.10 - Added new flush routine.

  Author:
    Paul Renaud - 2015-2023, 2001-2003, 1996-1999.

  Dedication:
    To St John.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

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

Unit FileIO;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  File Read.

    This function attempts to read data
    from the infile.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Read( Var Infile: File; Var Buffer; Amount: Word_Type ): Integer_Type;

(***************************************

  Function:  File Write.

    This function attempts to write data
    to the Outfile.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Write( Var Outfile: File; Var Buffer; Amount: Word_Type ): Integer_Type;

(***************************************

  Function:  File Seek.

    This function attempts to move the
    file pointer in the given file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function File_Seek( Var The_File: File; New_Position: LongInt ): Integer_Type;

(***************************************

  Function:  File Position.

    This function attempts to read the
    location of the file pointer in the
    given file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Position( Var The_File: File; Var Where: LongInt ): Integer_Type;

(***************************************

  Function:  File Size.

    This function attempts to return the
    size of the given file.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function File_Size( Var The_File: File; Var Size: LongInt ): Integer_Type;

(***************************************

  Function:  File Rewrite.

    This function attempts to open the
    given file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Rewrite( Var The_File: File ): Integer_Type;

(***************************************

  Function:  File Reset.

    This function attempts to reset the
    given file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Reset( Var The_File: File; Read_Only: Boolean ): Integer_Type;

(***************************************

  Function:  File Close.

    This function attempts to close the
    given file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Close( Var The_File: File ): Integer_Type;

(***************************************

  Function:  File Erase.

    This function attempts to erase the
    given file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Erase( Var The_File: File ): Integer_Type;

(***************************************

  Function:  File Truncate.

    This function attempts to truncate
    the given file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function File_Truncate( Var The_File: File ): Integer_Type;

(***************************************

  Function:  File Flush.

    This function attempts to flush out
    the file buffer to the given file.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function File_Flush( Var The_File: File ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Read.

    As previously defined.

***************************************)

    Function File_Read( Var Infile: File; Var Buffer; Amount: Word_Type ): Integer_Type;
      Var
        My_Result: Word_Type;
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Read starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       { Read data into the buffer }
       {$I-} { Disable I/O error checking }
        BlockRead( Infile, Buffer, Amount, My_Result );
       { Get the return code }
        My_Error_Code := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If ( My_Error_Code = 0 ) and ( My_Result <> Amount )
          then
            My_Error_Code := Disk_Read_Error;
       { Set the return code }
        File_Read := My_Error_Code;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'File_Read finished, result is', My_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Write.

    As previously defined.

***************************************)

    Function File_Write( Var Outfile: File; Var Buffer; Amount: Word_Type ): Integer_Type;
      Var
        My_Result: Word_Type;
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Write starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       { Write the block to the file }
       {$I-} { Disable I/O error checking }
        BlockWrite( Outfile, Buffer, Amount, My_Result );
       { Get the return code }
        My_Error_Code := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
        If ( My_Error_Code = 0 ) and ( My_Result <> Amount )
          then
            My_Error_Code := Disk_Write_Error;
       { Set the return code }
        File_Write := My_Error_Code;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'File_Write finished, result is', My_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Seek.

    As previously defined.

***************************************)

    Function File_Seek( Var The_File: File; New_Position: LongInt ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Seek starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
       { Move the file pointer }
        Seek( The_File, New_Position );
       { Set the return code }
        File_Seek := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Seek finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Position.

    As previously defined.

***************************************)

    Function File_Position( Var The_File: File; Var Where: LongInt ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Position starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
       { Get the file position }
        Where := FilePos( The_File );
       { Set the return code }
        File_Position := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Position finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Size.

    As previously defined.

***************************************)

    Function File_Size( Var The_File: File; Var Size: LongInt ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Size starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
       { Get the file size }
        Size := FileSize( The_File );
       { Set the return code }
        File_Size := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Size finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Rewrite.

    As previously defined.

***************************************)

    Function File_Rewrite( Var The_File: File ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Rewrite starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disble I/O error checking }
       { Reset the file for writing }
        Rewrite( The_File, 1 );
       { Set the return code }
        File_Rewrite := IOResult;
       {$I+} { Restore I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Rewrite finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Reset.

    As previously defined.

***************************************)

    Function File_Reset( Var The_File: File; Read_Only: Boolean ): Integer_Type;
      Var
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Reset starting' );
       {$EndIf}
       { Lock the system to prevent interference }
        Enter_Critical_Section;
       { Save the old fileMode }
        Hold := FileMode;
       { Set the new fileMode }
       {$IfDef VirtualPascal}
        If Read_Only
          then
            FileMode := $40
          else
            FileMode := $42;
       {$Else}
        If Read_Only
          then
            FileMode := 0
          else
            FileMode := 2;
       {$EndIf} {VP}
       {$I-} { Disble I/O error checking }
       { Reset the file }
        Reset( The_File, 1 );
       { Set the return code }
        File_Reset := IOResult;
       {$I+} { Restore I/O error checking }
       { Restore th old FileMode }
        FileMode := Hold;
       { Unlock the system }
        Exit_Critical_Section;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Reset finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Close.

    As previously defined.

***************************************)

    Function File_Close( Var The_File: File ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Close starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} {Disble I/O error checking }
       { Close the file }
        Close( The_File );
       { Set the return code }
        File_Close := IOResult;
       {$I+} {Restore I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Close finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Erase.

    As previously defined.

***************************************)

    Function File_Erase( Var The_File: File ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Erase starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} {Disble I/O error checking }
       { Erase the file }
        Erase( The_File );
       { Set the return code }
        File_Erase := IOResult;
       {$I+} {Restore I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Erase finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Truncate.

    As previously defined.

***************************************)


    Function File_Truncate( Var The_File: File ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Truncate starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
       { Truncate the file }
        Truncate( The_File );
       { Set the return code }
        File_Truncate := IOResult;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Truncate finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Flush.

    As previously defined.

***************************************)

    Function File_Flush( Var The_File: File ): Integer_Type;
      Var
        Where: LongInt;
        My_Result: Integer_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Flush starting' );
       {$EndIf}
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       { Save the old fileMode }
        Hold := FileMode;
       { Set the new fileMode }
       {$IfDef VirtualPascal}
        FileMode := $42;
       {$Else}
        FileMode := 2;
       {$EndIf} {VP}
       {$I-} { Disable I/O error checking }
       { Save current pointer location }
        Where := FilePos( The_File );
       { Save result }
        My_Result := IOResult;
       { Check the result }
        If My_Result = 0
          then
            Begin
             { Reset the file }
              Reset( The_File, 1 );
             { Save result }
              My_Result := IOResult;
             { Restore old FileMode }
              FileMode := Hold;
             { Check result }
              If My_Result = 0
                then
                  Begin
                   { Seek the old file location }
                    Seek( The_File, Where );
                   { Save result }
                    My_Result := IOResult;
                  End;
            End;
       { Set the return code }
        File_Flush := My_Result;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'File_Flush finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'FileIO.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'FileIO initialized' );
   {$EndIf}
  End.


