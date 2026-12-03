(*****************************************************************************

  Generate file name
    Unit version 1.33

  This unit is designed to simply generate a unique file name for temporary
    working files.

  Purpose:
    To generate a unique file name particularly in the system temporary
      file directory.

  How it works:
    The program checks the system environment for a temporary file directory
      then attempts to generate a unique file name in that directory.

  Features:
    Will not overwrite a file name that is currently in existence.
    Thread safe.

  Limitations:
    Does not verify the validity of the environmental directory name.
    When compiled under Turbo Pascal version 4.0, the system environment isn't
      accessed, the current directory is used for the result.

  Versions:
    1.00 - First version.
    1.10 - Added code to identify the drive in use.
    1.11 - Added code to allow compiling under Speed Pascal/2.
    1.12 - Altered code to compile and run properly under Free Pascal.
    1.20 - Altered code to work under BeOS and Linux.
    1.21 - Updated code for new Free Pascal compilers.
    1.22 - Updated code for Delphi.
    1.30 - Updated code for random element in file name.
    1.32 - Updated code for tracing.
    1.33 - Minor code change for speed.

  Compilers:
    Turbo Pascal versions 4+
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.4+
    Sibyl versions 2+
    Delphi versions 4+

  Systems:
    BeOS, Haiku Intel(32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
    Windows (32/64).

  Dedication:
    To my Grandmother May.

  Copyright 2018-2022, 2015, 2003, 2002, 1995 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and
  it's documentation for any purpose is hereby granted without fee, provided
  that the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included
  in  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
  THE WRITER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
  AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit Generate;

 { Determine which compiler is building. }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
     {$IfDef Delphi}
      SimDos;
     {$Else}
      DOS;
     {$EndIf}

    Var
     { This value identifies the drive in use for the temporary file.
        0 = No path found, 1 = A, 2 = B, 3 = C, etc.}
      Unique_File_Drive: Byte;

(***************************************

  Function:  Generate unique filename.

    This function attempts to find a
    unique file name that can be
    generated in the temporary file
    directory.

***************************************)

    Function Generate_Unique_FileName: String;

(*************************************************

  Function:  Generate unique filename and reserve.

    This function attempts to find a unique file
    name that can be generated in the temporary
    file directory.  It also opens and closes the
    filename to reserve it.

*************************************************)

    Function Generate_Unique_FileName_and_Reserve: String;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional debugging code }
    {$UnDef Trace}
    {$Define noTrace}

   { Adds additional debugging code }
    {$UnDef Debug}
    {$Define noDebug}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef Delphi}
      Semaphor,
     {$EndIf}
      ECodes;

    Const
     { This defines the system path seperator }
     {$IfDef BeOS}
      Path_Seperator = '/';
     {$Else}
     {$IfDef Linux}
      Path_Seperator = '/';
     {$Else}
      Path_Seperator = '\';
     {$EndIf} {Lnx}
     {$EndIf} {BeOS}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Zero string.

    This procedure takes a string and
    replaces all the spaces in it with
    the zero character.

***************************************)

    Procedure Zero_String( Var Data: String );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Zero_String starting' );
       {$EndIf}
        For Indexer := 1 to Length( Data ) do
          If Data[ Indexer ] = ' '
            then
              Data[ Indexer ] := '0';
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Zero_String finished, result is ' + Data );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Generate file name.

    This function attempts to find a
    file name in the specified path that
    does not exist.  It returns the null
    string if it fails.

***************************************)

    Function Generate_File_Name( Path: String ): String;
      Const
        Title = 'Generate_File_Name';
      Var
        My_Error_Code: LongInt;
        Number,
        Search_Attributes: Word;
        Search_Record: SearchRec;
        My_Result: String;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Search_Attributes := ReadOnly or Hidden or SysFile or Archive;
        If Length( Path ) > 1
          then
            If Path[ 2 ] = ':'
              then
                Unique_File_Drive := Succ( Ord( UpCase( Path[ 1 ] ) ) - Ord( 'A' ) )
              else
                Unique_File_Drive := 0;
        Done := False;
        Number := 32000 + Random( 32000 );
        Repeat
          Str( Number: 5, My_Result );
          Zero_String( My_Result );
          My_Result := Path + Path_Seperator + 'Tmp' + My_Result + '.$$$';
          FindFirst( My_Result, Search_Attributes, Search_Record );
          My_Error_Code := DosError;
          Case My_Error_Code of
           {$IfDef BeOS}
            3:
              Done := True;
           {$Else}
           {$IfDef Linux}
            3:
              Done := True;
           {$Else}
            3:
              Path := '';
           {$EndIf} {Lnx}
           {$EndIf} {BeOS}
            2,
           {$IfDef FreePascal}
            87,
           {$EndIf}
            18:
              Done := True;
            else
              Begin
               {$IfDef Debug}
                WriteLn( 'FindFirst result is ', My_Error_Code );
               {$EndIf}
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': FindFirst result is', My_Error_Code );
               {$EndIf}
              End;
          End; { Case }
         {$IfNDef MSDOS}
          FindClose( Search_Record );
         {$EndIf}
          Dec( Number );
        Until ( Number < 1 ) or Done;
       { Set the return value }
        If Done
          then
            Generate_File_Name := My_Result
          else
            Generate_File_Name := '';
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Done );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Generate unique file name.

    As previously defined.

***************************************)

    Function Generate_Unique_FileName: String;
      Const
        Title = 'Generate_Unique_FileName';
      Var
        Path,
        File_Result: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Ver40}
        Path := '';
       {$Else}
       {$IfDef BeOS}
        GetDir( 0, Path );
       {$Else}
       {$IfDef Linux}
        GetDir( 0, Path );
       {$Else}
       {$IfDef Delphi}
        GetDir( 0, Path );
       {$Else}
        Path := GetEnv( 'Temp' );  { For MS-DOS }
        If Path = ''
          then
            Path := GetEnv( 'Tmp' );  { For MDOS }
       {$EndIf} {D}
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       {$EndIf} {TP Ver 4 }
        File_Result := Generate_File_Name( Path );
       { Set the return value }
        Generate_Unique_FileName := File_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished, result is: ' + File_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Generate unique file name and reserve.

    As previously defined.

*************************************************)

    Function Generate_Unique_FileName_And_Reserve: String;
      Const
        Title = 'Generate_Unique_FileName_And_Reserve';
      Var
        My_Error_Code: LongInt;
        Path,
        File_Result: String;
        My_File: File;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Ver40}
        Path := '';
       {$Else}
       {$IfDef BeOS}
        GetDir( 0, Path );
       {$Else}
       {$IfDef Linux}
        GetDir( 0, Path );
       {$Else}
       {$IfDef Delphi}
        GetDir( 0, Path );
       {$Else}
        Path := GetEnv( 'Temp' );  { For MS-DOS }
        If Path = ''
          then
            Path := GetEnv( 'Tmp' );  { For MDOS }
       {$EndIf} {D}
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       {$EndIf} {TP Ver 4 }
        File_Result := Generate_File_Name( Path );
        If File_Result <> ''
          then
            Begin
              Assign( My_File, File_Result );
             {$IfDef Delphi}
              Enter_Critical_Section;
             {$EndIf}
             {$I-} { Disable I/O error checking }
              ReWrite( My_File );
              My_Error_Code := IOResult;
              Close( My_File );
              My_Error_Code := IOResult;
             {$I+} { Restore I/O error checking }
             {$IfDef Delphi}
              Exit_Critical_Section;
             {$EndIf}
            End;
       { Set the return value }
        Generate_Unique_FileName_And_Reserve := File_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished, result is: ' + File_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetUp( Trace_File, 'Generate.txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Generate initialized' );
   {$EndIf}
  End.


