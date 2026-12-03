(*****************************************************************************

  Sim DOS
    version 1.13

  Purpose:
    This program simulates some of the various procedures and functions in the
    Turbo Pascal DOS unit for the benefit of Delphi.

  Features:
    Attempts to emulate the DOS unit, but has to deal with the extra elements
      of operating in Windows.
    Thread Safe.

  Limitations:
    In order to be thread safe, DOSError can't be implemented as a variable,
      instead it's implemented as a function that determines which thread is
      calling it and returning the appropriate error code.  Normally this
      doesn't require any change in the source code.

  Versions:
    1.00 - Original version.
    1.10 - Updated code to prevent errors from halting the program.
    1.11 - Minor code improvements.
    1.12 - Updated code for tracing.
    1,13 - Various updates for accuracy.

  Compilers:
    Virtual Pascal versions 2.1+
    Delphi versions 4+

  Systems:
    Windows (32/64)

  Copyright 2019-2021, 2016-2017 by Paul Renaud.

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

Unit SimDos;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef WindowsAll}
    Not supported.
   {$EndIf}

    Uses
      SysUtils;

    Const
     { These are duplicated as in the TP dos unit }
      Hidden = FAHidden;
      Archive = FAArchive;
      AnyFile = FAAnyFile;
      SysFile = FASysFile;
      VolumeID = FAVolumeID;
      ReadOnly = FAReadOnly;
      Directory = FADirectory;

    Type
     { As defined in Turbo Pascal DOS unit - DO NOT CHANGE! }
      DateTime = packed Record
                   Year,
                   Month,
                   Day,
                   Hour,
                   Min,
                   Sec: Word;
                 End;
      SearchRec = TSearchRec;
      TextRec = TTextRec;
      PathStr = String;  { String[79] in DOS }
      DirStr = String;   { String[67] in DOS }
      NameStr = String;  { String[8] in DOS }
      ExtStr = String;   { String[4] in DOS }

(***************************************

  Function:  DOS Error.

    This function returns the last unit
    error code for the calling thread.
    If it's a negative code, it's from
    the function itself.

***************************************)

    Function DOSError: LongInt;

(***************************************

  Function:  File Expand.

    As defined in the Turbo Pascal DOS
    unit.  with the exception of
    returning Error! for it's own error.

***************************************)

    Function FExpand( Current_Path: PathStr ): PathStr;

(***************************************

  Function:  Unpack Time.

    As defined in the Turbo Pascal DOS
    unit with the exception of returning
    a clear structure if an error
    occures.

***************************************)

    Procedure UnpackTime( Time: LongInt; Var DT: DateTime );

(***************************************

  Procedure:  Find First.

    As defined in the Turbo Pascal DOS
    unit.

***************************************)

    Procedure FindFirst( Path: String; Attr: Word; Var S: SearchRec );

(***************************************

  Procedure:  Find Next.

    As defined in the Turbo Pascal DOS
    unit.

***************************************)

    Procedure FindNext( Var S: SearchRec );

(***************************************

  Procedure:  Find Close.

    This procedure must be called after
    a file search to release the file
    search handle back to the operating
    system

***************************************)

    Procedure FindClose( Var S: SearchRec );

(***************************************

  Procedure:  Get Time.

    As defined in the Turbo Pascal DOS
    unit.
    Page 63.

***************************************)

    Procedure GetTime( Var Hour, Minute, Second, Sec100: Word );

(***************************************

  Procedure:  Get Date.

    As defined in the Turbo Pascal DOS
    unit.
    Page 46.

***************************************)

    Procedure GetDate( Var Year, Month, Day, DayOfWeek: Word );

(***************************************

  Function:  DOS version.

    As defined in the Turbo Pascal DOS
    unit.
    Page 24.

***************************************)

    Function DOSVersion: Word;

(***************************************

  Function:  Get Environment Variable.

    As defined in the Turbo Pascal DOS
    unit.
    Page 48.

***************************************)

    Function GetEnv( EnvVar: String ): String;

(***************************************

  Function:  Get Environment Count.

    As defined in the Turbo Pascal DOS
    unit.
    Page 27.

***************************************)

    Function EnvCount: Integer;

(***************************************

  Function:  Get Environment String.

    As defined in the Turbo Pascal DOS
    unit.
    Page 27.

***************************************)

    Function EnvStr( Count: Integer ): String;

(***************************************

  Function:  File Search.

    As defined in the Turbo Pascal DOS
    unit.
    Page 40.

***************************************)

    Function FSearch( Path: PathStr; DirList: String ): PathStr;

(***************************************

  Procedure:  File (name) Split.

    As defined in the Turbo Pascal DOS
    unit.
    Page 41.

***************************************)

    Procedure FSplit( Path: PathStr; Var Directory: DirStr; Var FileName: NameStr; Var Extention: ExtStr );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional traceing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
     {$IfDef VirtualPascal}
      DOS,
     {$Else}
     {$IfDef FreePascal}
      DOS,
     {$EndIf} {FP}
     {$EndIf} {VP}
      ECodes,
      Semaphor,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Windows;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf} {VP}

    Type
     {$IfDef Delphi}
      TChar = Char;
      LongWord = DWord;
     {$EndIf}
     {$IFDef VirtualPascal}
      LongWord = Cardinal;
     {$EndIf}
     {$IfDef FreePascal}
      Stuff = LongWord;
     {$EndIf}

    Var
     { This holds the error list }
      Error_List,

     { This holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     { This is the unit semaphore }
      Unit_Semaphore: Semaphore_Type;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  DOS Error.

    As previously defined.

***************************************)

    Function DOSError: LongInt;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DosError starting' );
       {$EndIf}
       { Request the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DosError: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              DOSError := -My_Error_Code;
              Exit;
            End;
       { Find the error code }
        DOSError := Error_Structure_Find( Error_List, Get_Thread_Identifier );
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DosError: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              DOSError := -My_Error_Code;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'DosError finished with ', My_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Unpack Time.

    As previously defined.

***************************************)

    Procedure UnpackTime( Time: LongInt; Var DT: DateTime );
      Var
        My_Error_Code: LongInt;
        MSecond: Word;
        Date_Time: TDateTime;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, ' UnpackTime starting' );
       {$EndIf}
       { Request the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnpackTime: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              FillChar( DT, SizeOf( DT ), #0 );
              Exit;
            End;
       { Using standard procedures }
        Date_Time := FileDateToDateTime( Time );
        DecodeDate( Date_Time, DT.Year, DT.Month, DT.Day );
        DecodeTime( Date_Time, DT.Hour, DT.Min, DT.Sec, MSecond );
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnpackTime: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, ' UnpackTime finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Expand.

    As previously defined.

***************************************)

    Function FExpand( Current_Path: PathStr ): PathStr;
      Const
        Buffer_Size = 400;
        Nul_Pointer: PChar = Nil;
      Var
        My_Error_Code: LongInt;
        My_Result,
        Buffer_Length: LongWord;
        Indexer,
        String_Length: Word;
        File_Name: packed Array[ 1 .. Buffer_Size ] of Char;
        Buffer: packed Array[ 1 .. Buffer_Size ] of TChar;
        Result_String: PathStr;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FExpand starting with '+ Current_Path );
       {$EndIf}
       { Lock the unit semaphore }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FExpand: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              FExpand := 'Error!';
              Exit;
            End;
       { Set up Buffer size to the correct value }
        Buffer_Length := Buffer_Size;
        If Current_Path <> ''
          then
            Begin
             { Copy Current_Path into null terminated string }
              String_Length := Length( Current_Path );
              For Indexer := 1 to String_Length do
                File_Name[ Indexer ] := Current_Path[ Indexer ];
              File_Name[ Succ( String_Length ) ] := #0;
             { Attempt to get the full path name }
              My_Result := GetFullPathName( @File_Name, Buffer_Length, @Buffer, Nul_Pointer );
            End
          else
            Begin
              My_Result := GetCurrentDirectory( Buffer_Length, @Buffer );
            End;
        If My_Result = 0
          then { Error result }
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FExpand: GetFullPathName/GetCurrentDirectory error ', My_Result );
             {$EndIf}
              FExpand := 'Error!';
              Exit;
            End;
        If My_Result > Buffer_Size
          then { Buffer too small }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'FExpand: GetFullPathName error: Buffer too small' );
             {$EndIf}
              FExpand := 'Error!';
              Exit;
            End;
       { Copy Buffer to Result_String }
        Result_String := '';
        For Indexer := 1 to My_Result do
          Result_String := Result_String + Buffer[ Indexer ];
       { Set the return value }
        FExpand := Result_String;
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FExpand: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FExpand finished with ' + Result_String );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Find First.

    As previously defined.

***************************************)

    Procedure FindFirst( Path: String; Attr: Word; Var S: SearchRec );
      Var
        The_Error,
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FindFirst starting' );
       {$EndIf}
       { Lock the unit semaphore }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindFirst: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              FillChar( S, SizeOf( S ), #0 );
              The_Error := Error_Structure_Add( Error_List, Get_Thread_Identifier, My_Error_Code );
              Exit;
            End;
       { Attempt the find }
        If Attr = 0
          then
            Attr := AnyFile;
        The_Error := SysUtils.FindFirst( Path, Attr, S );
       { Set the error code }
        My_Error_Code := Error_Structure_Add( Error_List, Get_Thread_Identifier, The_Error );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindFirst: Error_Structure_Add error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindFirst: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FindFirst finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Find Next.

    As previously defined.

***************************************)

    Procedure FindNext( Var S: SearchRec );
      Var
        The_Error,
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FindNext starting' );
       {$EndIf}
       { Lock the unit semaphore }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindNext: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              The_Error := Error_Structure_Add( Error_List, Get_Thread_Identifier, My_Error_Code );
              Exit;
            End;
       { Continue the search }
        The_Error := SysUtils.FindNext( S );
       { Save any error }
        My_Error_Code := Error_Structure_Add( Error_List, Get_Thread_Identifier, The_Error );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindNext: Error_Structure_Add error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindNext: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FindNext finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Find Close.

    As previously defined.

***************************************)

    Procedure FindClose( Var S: SearchRec );
      Var
        The_Error,
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FindClose starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindClose: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              The_Error := Error_Structure_Add( Error_List, Get_Thread_Identifier, My_Error_Code );
              Exit;
            End;
       { Close the search }
        SysUtils.FindClose( S );
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FindClose: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FindClose finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Time.

    As previously defined.

***************************************)

    Procedure GetTime( Var Hour, Minute, Second, Sec100: Word );
      Var
        Hold_Time: TDateTime;
        My_Error_Code: LongInt;
        Sec1000: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetTime starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetTime: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              My_Error_Code := Error_Structure_Add( Error_List, Get_Thread_Identifier, My_Error_Code );
              Hour := 0;
              Minute := 0;
              Second := 0;
              Sec100 := 0;
              Exit;
            End;
       { Get the time }
        Hold_Time := SysUtils.Time;
       { Decode the time }
        DecodeTime( Hold_Time, Hour, Minute, Second, Sec1000 );
        Sec100 := Sec1000 div 10;
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetTime: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
        My_Error_Code := Error_Structure_Add( Error_List, Get_Thread_Identifier, My_Error_Code );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, '---- Hour is', Hour );
        TWriteLnInt( Trace_File, '---- Minute is', Minute );
        TWriteLnInt( Trace_FIle, '---- Second is', Second );
        TWriteLnInt( Trace_FIle, '---- Sec100 is', Sec100 );
        TWriteLn( Trace_File, 'GetTime finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get Date.

    As previously defined.

***************************************)

    Procedure GetDate( Var Year, Month, Day, DayOfWeek: Word );
      Var
        My_Error_Code: LongInt;
        Hold_Date: TDateTime;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetDate starting' );
       {$EndIf}
       { lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetDate: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              Year := 0;
              Month := 0;
              Day := 0;
              DayOfWeek := 0;
              Exit;
            End;
       { Get the date }
        Hold_Date := Date;
       { Decode the date }
        DecodeDate( Hold_Date, Year, Month, Day );
        DayOfWeek := 0;
       {$IfDef VirtualPascal}
        DayOfWeek := SysUtils.DayOfWeek( Hold_Date );  { Returns value of 0..6 }
       {$EndIf}
       {$IfDef Delphi}
        DayOfWeek := Pred( SysUtils.DayOfWeek( Hold_Date ) ); { Returns value of 1..7 }
       {$EndIf}
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetDate: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetDate finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  DOS version.

    As previously defined.

***************************************)

    Function DOSVersion: Word;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DOSVersion starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DosVersion: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              DOSVersion := 0;
              Exit;
            End;
       { Get the version }
        DosVersion := GetVersion;
       { Release the semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'DosVersion: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DOSVersion finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Environment Variable.

    As previously defined.

***************************************)

    Function GetEnv( EnvVar: String ): String;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetEnv starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetEnv: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              GetEnv := 'Error!';
              Exit;
            End;
       { Get the environment string }
       {$IfDef Delphi}
{unfinished}
        GetEnv := '';
       {$Else}
        GetEnv := Dos.GetEnv( EnvVar );
       {$EndIf}
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetEnv: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetEnv finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Environment Count.

    As previously defined.

***************************************)

    Function EnvCount: Integer;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'EnvCount starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'EnvCount: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              EnvCount := 0;
              Exit;
            End;
       { Get the environment count }
       {$IfDef Delphi}
        EnvCount := ParamCount;
       {$Else}
        EnvCount := Dos.EnvCount;
       {$EndIf}
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'EnvCount: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'EnvCount finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Environment String

    As previously defined.

***************************************)

    Function EnvStr( Count: Integer ): String;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'EnvStr starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'EnvStr: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              EnvStr := 'Error!';
              Exit;
            End;
       { Get the environment string }
       {$IfDef Delphi}
        EnvStr := ParamStr( Count );
       {$Else}
        EnvStr := DOS.EnvStr( Count );
       {$EndIf}
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'EnvStr: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'EnvStr finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File Search.

    As previously defined.

***************************************)

    Function FSearch( Path: PathStr; DirList: String ): PathStr;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FSearch starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FSearch: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              FSearch := 'Error!';
              Exit;
            End;
       { Perform the file search }
       {$IfDef Delphi}
        FSearch := FileSearch( Path, DirList );
       {$Else}
        FSearch := Dos.FSearch( Path, DirList );
       {$EndIf}
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FSearch: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FSearch finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  File (name) Split.

    As previously defined.

***************************************)

    Procedure FSplit( Path: PathStr; Var Directory: DirStr; Var FileName: NameStr; Var Extention: ExtStr );
      Var
        Location,
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FSplit starting' );
       {$EndIf}
       { Lock the unit semaphore, as a precaution }
        My_Error_Code := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FSplit: Request_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
              Directory := 'Error!';
              FileName := 'Error!';
              Extention := '';
              Exit;
            End;
       { Perform the operation }
       {$IfDef Delphi}
        Directory := ExtractFilePath( Path );
        FileName := ExtractFileName( Path );
        Extention := ExtractFileExt( FileName );
        If Extention <> ''
          then
            Begin
              Location := Pos( Extention, FileName );
              Delete( FileName, Location, Length( Extention ) );
            End;
       {$Else}
        Dos.FSplit( Path, Directory, FileName, Extention );
       {$EndIf} {Delphi}
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FSplit: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
             { RunError( My_Error_Code ); }
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FSplit finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit Procedure.

    This procedure terminate of the unit
    semaphore and error handler.

***************************************)

    Procedure Exit_Procedure; Far;
      Var
        My_Error_Code: LongInt;
      Begin
       { Restore the original exit procedure }
        ExitProc := Old_Exit_Procedure;
       { Exit if not ending normally }
        If ErrorAddr <> Nil
          then
            Exit;
       {$IfDef PTrace}
        WriteOut( 'SimDos.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf} {Trace}
       { Stop the semaphore and return handle to system. }
        My_Error_Code := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: End_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf}
            End;
       { Dispose of the Error List }
        Error_Structure_Destroy( Error_List );
       {$IfDef Trace}
        TDone( Trace_File, 'Exit_Procedure finished' );
       {$EndIf} {Trace}
       {$IfDef PTrace}
        WriteOut( 'SimDos.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the unit
    semaphore and error system.

***************************************)

    Procedure Initialize;
      Var
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf} {Trace}
       { Start the unit semaphore }
        My_Error_Code := Start_Mutex_Semaphore( Unit_Semaphore, True );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf} {Trace}
              RunError( My_Error_Code );
            End;
       { Create structure to hold the errors }
        My_Error_Code := Error_Structure_Create( Error_List );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Error_Structure_Create error ', My_Error_Code );
             {$EndIf} {Trace}
              RunError( My_Error_Code );
            End;
       { Release the unit semaphore }
        My_Error_Code := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Release_Mutex_Semaphore error ', My_Error_Code );
             {$EndIf} {Trace}
              RunError( My_Error_Code );
            End;
       { Put new exit procedure in exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf} {Trace}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

**************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'SimDos starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'SimDOS.Txt', 'Unit starting' );
   {$EndIf} {Trace}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'SimDos started' );
   {$EndIf}
  End.


