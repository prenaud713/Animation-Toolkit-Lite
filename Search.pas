(*****************************************************************************

  Search
    Unit version 3.13

  This unit holds procedures designed to perform system searches for files.

  Purpose:
    These function are designed to find the file on the given drive.  They
    are especially useful, for when supporting program files are not in the
    current directory.

  How it works:
    The procedures use the standard DOS unit function calls to perform
    searches throughout the file directory structure.

  Features:
    Can search every directory in the current disk drive for the specified
      files.
    Superfind can perform the search across the multiple disk drives.
    The procedures and functions are thread safe.

  Limitations:
    Note that when compiled with Speed Pascal/2, Find_Location may
      not always find the file.  This is a compiler error, not any fault with
      My code.
    Also note that under DOS, Super_Find will not generate any error
      messages on empty diskette drives, it may generate error windows
      under the other operating systems which should then be set to return
      the error code to the program.

  Versions:
    1.10 - Added the superfind function to increase power and functions.
    1.11 - Updated superfind to include multiple drives.
    1.12 - Added the superfind with date function.
    1.20 - Added support for other compilers.
    1.30 - Altered code to support BeOS.
    1.31 - Added code to support Delphi compiler.
    1.32 - Updated code to address bug in OS/2 version.
    2.00 - Altered code to support Linux.
    3.00 - Updated code to support longer filenames and option to ignore
           letter case in newer operating systems (Linux and Windows7+).
    3.01 - Attempted to reduce stack needed for DOS, to prevent possible
           crash, but not entirely successful.
    3.10 - Updated code to deal with Delphi bug.
    3.11 - fixed memory drain bug.
    3.12 - Updated code for tracing.
    3.13 - Updated code for Haiku.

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
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  Copyright 2023, 2017-2021, 2015, 2002, 1995, 1989 by Paul R. Renaud.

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

Unit Search;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlays }
   {$EndIf}

    Uses
     {$IfDef Delphi}
      SimDos,
     {$Else}
      DOS,
     {$EndIf}
     {$IfDef OS2}
      OS2Supp,
     {$EndIf}
      MemLock;

(*************************************************

  Function:  Find location (of file in drive).

    This function will search all the directories
    for the first location of a file with the
    specified name.  Then it will return the path.
    If the value passed is '', then it looks in
    the current path.
    Drive_Path is the specified path to begin the
      search.
      'A:\'           => looks in the specified
                         drive.
      'A:\Path_Name\  => looks in the specified
                         drive and  path.
    File_Name is the specified name of the file to
    look for.  Question marks act as wild cards.

*************************************************)

    Function Find_Location( Drive_Path, File_Name: String; Ignore_Case: Boolean ): String;

(***************************************

  Function:  Find file (in the drive).

    This function will search all the
    drive directories for the first
    location of a file with the
    specified name.  Then it will
    return the filename and the path.
    If the value  passed is '' then it
    looks in the current path.
    Drive_Path is the specified path to
      begin the search.
      'A:\'           => looks in the
                         specified
                         drive.
      'A:\Path_Name\  => looks in the
                         specified drive
                         and  path.
    File_Name is the specified name of
      the file to look for.
    Question marks act as wild cards.

***************************************)

    Function Find_File( Drive_Path, File_Name: String; Ignore_Case: Boolean ): String;

(***************************************

  Function:  Super find.

    This function will search for the
    specified file across the whole
    drive structure. If the file is
    found, the path-name combination is
    returned or the path depending on
    the value of the switch.

    First, the current path is searched.
    If the file isn't found, then the
    current drive is completely
    searched.
    If that doesn't work, all available
    drives are each searched in alpha-
    betical order.
    File_Name is the specified name of
    the file to look for.
    Question marks act as wild cards.

***************************************)

    Function Super_Find( File_Name: String; Return_Path_Only, Ignore_Case: Boolean ): String;

(***************************************

  Function:  Super find with date.

    This function will search for the
    specified file with the given date
    across the whole drive system. If
    the file is found, the path-name
    combination is returned or the path
    depending on the value of the
    switch.

    First, the current path is searched.
    If the file isn't found, then the
    current drive is completely
    searched.
    If that doesn't work, all available
    drives are each searched in alpha-
    betical order.
    File_Name is the specified name of
    the file to look for.
    Month is the month from the file's
    attributes.
    Day is the day of the month from
    the file's attributes.
    Year is the year from the file's
    attributes.
    Question marks act as wild cards.

***************************************)

    Function Super_Find_With_Date( File_Name: String; Month, Day: Byte; Year: Word;
                                   Return_Path_Only, Ignore_Case: Boolean ): String;

(***************************************

  Procedure:  Linuxize.

    This procedure alters a file name so
    that the path is legit in Linux.

***************************************)

    Procedure Linuxize( Var File_Name: String );

(***************************************

  Procedure:  MSDOSize.

    This procedure alters a file name so
    that the path is legit in MS-DOS and
    it's derivitives.

***************************************)

    Procedure MSDOSize( Var File_Name: String );

{----------------------------------------------------------------------------}

  Implementation

   { Allows the generation of tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { Allows for the generation of additional tracing code }
    {$UnDef Trace2}
    {$Define Trace2}

   { Don't allow trace2 to be used if Trace isn't used }
   {$IfNDef Trace}
    {$UnDef Trace2}
   {$EndIf}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef Delphi}
      Semaphor,
     {$EndIf}
      StrngUtl;

    Const
     { This defines the Separator used for system paths }
     {$IfDef BeOS}
      Path_Separator = '/';
     {$Else}
     {$IfDef Linux}
      Path_Separator = '/';
     {$Else}
      Path_Separator = '\';
     {$EndIf} {Linux}
     {$EndIf} {BeOS}

     { This defines the attributes for file searches }
      Search_Attributes = ReadOnly or Hidden or SysFile or Directory or Archive;

    Type
     {$IfDef MSDOS}
      Integer_Type = Integer;
     {$Else}
      Integer_Type = LongInt;
     {$EndIf}

     { This defines the structure to hold the system drives }
      Drive_Map_Type = Set of Char;

     { This is defined for use in allocating data on the heap instead of the stack }
      Block_Type = Record
                     Search_Record: SearchRec;
                     Find_Time: DateTime;
                     Temp_Path: String;
                   End;
      Block_Pointer = ^Block_Type;

     { This is defined for use in allocating data on the heap instead of the stack }
      Find_Data = Record
                    Path,
                    Real_Name: String;
                  End;
      Find_Pointer = ^Find_Data;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Stretch.

    This procedure takes the name and
    stretches it in the Long_Name
    variable.  Spaces are added normally
    before the extension.  Name is now
    passed as a variable to conserve
    stack space.

***************************************)

    Procedure Stretch( Var Name, Long_Name: String; Need_Size: Byte );
      Var
        Where: Byte;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, 'Stretch starting with ' + Name );
       {$EndIf}
       { Initialize the long name }
        Long_Name := Name;
       { Look for a period in the name }
        Where := Pos( '.', Long_Name );
       { If a period is found... }
        If Where <> 0
          then
            Begin
             { Expand the name until it's the size we need }
              While ( Length( Long_Name ) < Need_Size ) and ( Where < ( Need_Size - 2 ) ) do
                Begin
                 { Insert a space in the name }
                  Insert( ' ', Long_Name, Where );
                 { Find the new period position }
                  Where := Pos( '.', Long_Name );
                End
            End;
       { Expand the name until it's the right size }
        While Length( Long_Name ) < Need_Size do
          Long_Name := Long_Name + ' ';
       {$IfDef Trace2}
        TWriteLn( Trace_File, 'Stretch finished with ' + Long_Name );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Identical.

    This function returns true only if
    the given look file name matched the
    find file name.  Find_Name is now
    passed as a variable to conserve
    stack space.

***************************************)

    Function Identical( Look_Name: String; Var Find_Name: String; Consider_Case: Boolean ): Boolean;
      Var
        Indexer,
        Need_Size: Byte;
        Same: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Identical starting with ' + Look_Name + ' and ' + Find_Name );
       {$EndIf}
       { Initialize the variables }
        Same := True;
       { Figure out the size we need }
        If Length( Look_Name ) > Length( Find_Name )
          then
            Need_Size := Length( Look_Name )
          else
            Need_Size := Length( Find_Name );
       { Make the name the right size }
        Stretch( Look_Name, Look_Name, Need_Size );
       { Repeat for all the characters in the two strings }
        Indexer := 1;
        If Consider_Case
          then
            Begin
              Repeat
               { Compare the characters }
                If ( Find_Name[ Indexer ] <> '?' ) and ( Look_Name[ Indexer ] <> Find_Name[ Indexer ] )
                  then
                    Same := False
                  else
                    Inc( Indexer );
               { Until either we find a mismatch or we get to the end of the name }
              Until ( not Same ) or ( Indexer > Need_Size );
            End
          else
            Begin
              Repeat
               { Compare the characters }
                If ( Find_Name[ Indexer ] <> '?' ) and ( UpCase( Look_Name[ Indexer ] ) <> Find_Name[ Indexer ] )
                  then
                    Same := False
                  else
                    Inc( Indexer );
               { Until either we find a mismatch or we get to the end of the name }
              Until ( not Same ) or ( Indexer > Need_Size );
            End;
       { Return the result of the comparison }
        Identical := Same;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Identical finished, result is', Same );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Identical with Date.

    This function returns true only if
    the given look file name matched
    the find file name and the dates
    match.  Find_Name and the DateTime
    parameters are now passed as
    variables for the sake of conserving
    stack space.

***************************************)

    Function Identical_With_Date( Look_Name: String; Var Find_Name: String; Var Look_Date,
                                  Find_Date: DateTime; Consider_Case: Boolean ): Boolean;
      Const
        Title = 'Identical_With_Date';
      Var
        Indexer,
        Need_Size: Byte;
        Same: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting with ' + Look_Name + ' and ' + Find_Name );
       {$EndIf}
        If ( Look_Date.Day <> Find_Date.Day ) or ( Look_Date.Month <> Find_Date.Month ) or
           ( Look_Date.Year <> Find_Date.Year )
           then
             Begin
              {$IfDef Trace}
               TWriteLn( Trace_File, Title + ' exiting, date does not match' );
              {$EndIf}
               Identical_With_Date := False;
               Exit;
             End;
       { Initialize the variables }
        Same := True;
       { Figure out the size we need }
        If Length( Look_Name ) > Length( Find_Name )
          then
            Need_Size := Length( Look_Name )
          else
            Need_Size := Length( Find_Name );
       { Make the names the same size }
        Stretch( Look_Name, Look_Name, Need_Size );
       { For each characters in the two strings }
        Indexer := 1;
        If Consider_Case
          then
            Begin
              Repeat
               { Compare the characters }
                If ( Find_Name[ Indexer ] <> '?' ) and ( Look_Name[ Indexer ] <> Find_Name[ Indexer ] )
                  then
                    Same := False
                  else
                    Inc( Indexer );
               { Until either a mismatch or we get to the end }
              Until ( not Same ) or ( Indexer > Need_Size );
            End
          else
            Begin
              Repeat
               { Compare the characters }
                If ( Find_Name[ Indexer ] <> '?' ) and ( Upcase( Look_Name[ Indexer ] ) <> Find_Name[ Indexer ] )
                  then
                    Same := False
                  else
                    Inc( Indexer );
               { Until either a mismatch or we get to the end }
              Until ( not Same ) or ( Indexer > Need_Size );
            End;
       { Return the results }
        Identical_With_Date := Same;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is ', Same );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Search for location.

    This function tries to find the
    location of a file matching the
    given file name in the  path allowed
    by Real_Path.  The path is returned
    in the Real_Name variable.  It
    returns true if successful, other-
    wise false.

***************************************)

    Function Search_For_Location( Var Real_Path, File_Name, Real_Name: String; Consider_Case: Boolean ): Boolean;
      Const
        Title = 'Search_For_Location';
      Var
        Data: Block_Pointer;
        My_Error_Code: Integer_Type;
        Need_Size: Byte;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + '--- Looking for ' + File_Name + ' in ' + Real_Path );
       {$EndIf}
       {$EndIf} {Trace}
       { Allocate heap memory }
        Data := Nil;
        Memory_Lock;
        New( Data );
        Memory_Unlock;
       { Check for valid memory }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
             {$EndIf}
              Search_For_Location := False;
              Exit;
            End;
       { Initialize the variables }
        My_Error_Code := 0;
        FillChar( Data^.Search_Record, SizeOf( Data^.Search_Record ), #0 );
        Data^.Temp_Path := '';
        Done := False;
       { Get the first name of the path }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        FindFirst( Real_Path + '*.*', Search_Attributes, Data^.Search_Record );
        My_Error_Code := DosError;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        If My_Error_Code <> 0
          then
            TWriteLnInt( Trace_File, Title + ': FindFirst error', My_Error_Code );
       {$EndIf}
       { Make the names identical in length }
        If Length( File_Name ) > 12
          then
            Need_Size := Length( File_Name )
          else
            Need_Size := 12;
        Stretch( File_Name, File_Name, Need_Size );
       { Repeat the loop for all the files in the directory }
        While ( My_Error_Code = 0 ) and ( not Done ) do
          Begin
           {$IfDef Trace2}
            TWriteLn( Trace_File, Title + '  Checking ' + Data^.Search_Record.Name );
           {$EndIf}
           { Check and see if we found a directory }
            If ( ( Data^.Search_Record.Attr and Directory ) <> 0 ) and ( Data^.Search_Record.Name <> '.' ) and
               ( Data^.Search_Record.Name <> '..' )
              then
                Begin
                 { Set up a temporary looking name for within the found directory }
                  Data^.Temp_Path := Real_Path + Data^.Search_Record.Name + Path_Separator;
                 { Recursively, search for the file in the directory }
                  If Search_For_Location( Data^.Temp_Path, File_Name, Real_Name, Consider_Case )
                    then
                      Begin
                       { We found it! }
                        Done := True;
                        Real_Path := Data^.Temp_Path;
                      End;
                End
              else { Otherwise we found a file name }
                If Identical( Data^.Search_Record.Name, File_Name, Consider_Case )
                  then
                    Begin { We found a match! }
                     {$IfDef Trace2}
                      TWriteLn( Trace_File, Title + '  Match found ' + Data^.Search_Record.Name );
                     {$EndIf}
                     { Set up the return results }
                      Real_Name := Data^.Search_Record.Name;
                     { Set done to true to get us out of the loop }
                      Done := True;
                    End;
           { Get the next directory record in case we haven't found anything }
           {$IfDef Delphi}
            Enter_Critical_Section;
           {$EndIf}
           {$I-} { Disable I/O error checking }
            FindNext( Data^.Search_Record );
            My_Error_Code := DosError;
           {$I+} { Enable I/O error checking }
           {$IfDef Delphi}
            Exit_Critical_Section;
           {$EndIf}
           {$IfDef Trace}
            If My_Error_Code <> 0
              then
                TWriteLnInt( Trace_File, Title + ': FindNext error', My_Error_Code );
           {$EndIf}
          End;
       { We're out of the loop, set up the results }
        Search_For_Location := Done;
       {$IfNDef MSDOS}
       { Close the find system }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        FindClose( Data^.Search_Record );
        My_Error_Code := DosError;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        If My_Error_Code <> 0
          then
            TWriteLnInt( Trace_File, Title + ': FindClose error', My_Error_Code );
       {$EndIf} {Trace}
       {$EndIf} {MSDOS}
       { Release memory back to the heap }
        Memory_Lock;
        Dispose( Data );
        Memory_Unlock;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Done );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Search for location with date.

    This function tries to find the location of
    a file matching the given file name and date
    in the path allowed by Real_Path.  The path is
    returned in the Real_Name variable.  It
    returns True if successful, otherwise False.

*************************************************)

    Function Search_For_Location_With_Date( Var Real_Path, File_Name, Real_Name: String;
                                            Var Date: DateTime; Consider_Case: Boolean ): Boolean;
      Const
        Title = 'Search_For_Location_With_Date';
      Var
        Data: Block_Pointer;
        My_Error_Code: Integer_Type;
        Need_Size: Byte;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + '  Looking for ' + File_Name + ' in ' + Real_Path );
       {$EndIf}
       {$EndIf} {Trace}
       { Allocate heap memory }
        Data := Nil;
        Memory_Lock;
        New( Data );
        Memory_Unlock;
       { Check for valid memory }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
             {$EndIf}
              Search_For_Location_With_Date := False;
              Exit;
            End;
       { Initialize the variables }
        My_Error_Code := 0;
        FillChar( Data^.Search_Record, SizeOf( Data^.Search_Record ), #0 );
        FillChar( Data^.Find_Time, SizeOf( Data^.Find_Time ), #0 );
        Data^.Temp_Path := '';
        Done := False;
       { Get the first record in the directory }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        FindFirst( Real_Path + '*.*', Search_Attributes, Data^.Search_Record );
        My_Error_Code := DosError;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        If My_Error_Code <> 0
          then
            TWriteLnInt( Trace_File, Title + ': FindFirst error', My_Error_Code );
       {$EndIf}
       { Make the search name the right size for comparing }
        If Length( File_Name ) > 12
          then
            Need_Size := Length( File_Name )
          else
            Need_Size := 12;
        Stretch( File_Name, File_Name, Need_Size );
       { Repeat this loop until we're done or have an error message }
        While ( My_Error_Code = 0 ) and ( not Done ) do
          Begin
           {$IfDef Trace2}
            TWriteLn( Trace_File, Title + ': Checking ' + Data^.Search_Record.Name );
           {$EndIf}
           { Unpack the time for comparison }
            UnpackTime( Data^.Search_Record.Time, Data^.Find_Time );
           { See if the record is a directory }
            If ( ( Data^.Search_Record.Attr and Directory ) <> 0 ) and ( Data^.Search_Record.Name <> '.' ) and
               ( Data^.Search_Record.Name <> '..' )
              then
                Begin
                 { Yes, it's a directory, set up the search path with it }
                  Data^.Temp_Path := Real_Path + Data^.Search_Record.Name + Path_Separator;
                 { Search for the file name recursively within the new path }
                  If Search_For_Location_With_Date( Data^.Temp_Path, File_Name, Real_Name, Date, Consider_Case )
                    then
                      Begin
                       { We found the file, return the path name }
                        Done := True;
                        Real_Path := Data^.Temp_Path;
                      End;
                End
              else { Not a directory, must be a file.  Compare the names }
                If Identical_With_Date( Data^.Search_Record.Name, File_Name, Date, Data^.Find_Time, Consider_Case )
                  then
                    Begin
                     { Names match! }
                     {$IfDef Trace2}
                      TWriteLn( Trace_File, Title + ': Match found ' + Data^.Search_Record.Name );
                     {$EndIf}
                     { Set the results }
                      Real_Name := Data^.Search_Record.Name;
                      Done := True;
                    End;
           { Get the next element of the directory }
           {$IfDef Delphi}
            Enter_Critical_Section;
           {$EndIf}
           {$I-} { Disable I/O error checking }
            FindNext( Data^.Search_Record );
            My_Error_Code := DosError;
           {$I+} { Enable I/O error checking }
           {$IfDef Delphi}
            Exit_Critical_Section;
           {$EndIf}
           {$IfDef Trace}
            If My_Error_Code <> 0
              then
                TWriteLnInt( Trace_File, Title + ': FindNext error', My_Error_Code );
           {$EndIf}
          End;
       { We're out of the loop, return the result }
        Search_For_Location_With_Date := Done;
       {$IfNDef MSDOS}
       { We must close the search directory for the operating system }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        FindClose( Data^.Search_Record );
        My_Error_Code := DosError;
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace}
        If My_Error_Code <> 0
          then
            TWriteLnInt( Trace_File, Title + ': FindClose error', My_Error_Code );
       {$EndIf} {Trace}
       {$EndIf} {MSDOS}
       { Release memory back to the heap }
        Memory_Lock;
        Dispose( Data );
        Memory_Unlock;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Done );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Find location.

    As previously defined.

***************************************)

    Function Find_Location( Drive_Path, File_Name: String; Ignore_Case: Boolean ): String;
      Const
        Title = 'Find_Location';
      Var
        Data: Find_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Find_Location := '';
       { Allocate work memory }
        Data := Nil;
        Memory_Lock;
        New( Data );
        Memory_Unlock;
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Data^.Path := '';
        Data^.Real_Name := '';
       { Check the drive path }
        If Drive_Path = ''
          then
            Begin
             { Get current directory }
              GetDir( 0, Data^.Path );
             { Add Path Separator to directory }
              Data^.Path := Data^.Path + Path_Separator;
            End
          else
            Data^.Path := Drive_Path;
       {$IfDef BeOS}
        Linuxize( Data^.Path );
        Linuxize( File_Name );
       {$Else}
       {$IfDef Linux}
        Linuxize( Data^.Path );
        Linuxize( File_Name );
       {$Else}
        MSDOSize( Data^.Path );
        MSDOSize( File_Name );
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       { Capitalize the file name if ignoring the case }
        If Ignore_Case
          then
            Capitalize( File_Name );
       { Search for the location }
        If Search_For_Location( Data^.Path, File_Name, Data^.Real_Name, Not Ignore_Case )
          then { Set the result }
            Find_Location := Data^.Path;
       { Dispose of the work memory }
        Memory_Lock;
        Dispose( Data );
        Memory_Unlock;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Find file.

    As previously defined.

***************************************)

    Function Find_File( Drive_Path, File_Name: String; Ignore_Case: Boolean ): String;
      Var
        Data: Find_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Find_File starting' );
       {$EndIf}
       { Set default return code }
        Find_File := '';
       { Allocate work memory }
        Data := Nil;
        Memory_Lock;
        New( Data );
        Memory_Unlock;
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Find_File exiting, Memory allocation error!' );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Data^.Path := '';
        Data^.Real_Name := '';
       { If the drive path is empty... }
        If Drive_Path = ''
          then
            Begin
             { Use the current directory }
              GetDir( 0, Data^.Path );
              Data^.Path := Data^.Path + Path_Separator;
            End
          else { Otherwise use the given path }
            Data^.Path := Drive_Path;
       {$IfDef BeOS}
        Linuxize( Data^.Path );
        Linuxize( File_Name );
       {$Else}
       {$IfDef Linux}
        Linuxize( Data^.Path );
        Linuxize( File_Name );
       {$Else}
        MSDOSize( Data^.Path );
        MSDOSize( File_Name );
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       { Capitialize the file name if ignoring case }
        If Ignore_Case
          then
            Capitalize( File_Name );
       { Search for the file name }
        If Search_For_Location( Data^.Path, File_Name, Data^.Real_Name, Not Ignore_Case )
          then
            Find_File := Data^.Path + Data^.Real_Name;
       { Release memory back to the heap }
        Memory_Lock;
        Dispose( Data );
        Memory_Unlock;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Find_File finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map drives.

    This procedure scans the entire
    drive spectum and notes where the
    drives exist and are ready to use.

***************************************)

    Procedure Map_Drives( Var Map: Drive_Map_Type );
      Var
        My_Error_Code: Integer_Type;
        Current_Path: String;
        Character: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Drives starting' );
       {$EndIf}
       { Initialize the variables }
        My_Error_Code := 0;
        Current_Path := '';
       { Save the current directory and path }
        GetDir( 0, Current_Path );
       { Set the map to empty to start }
        Map := [];
       {$IfNDef BeOS}
       {$IfNDef Linux}
       { For all the possible drive names }
        For Character := 'A' to 'Z' do
          Begin
           { Attempt to change current path to the drive }
           {$IfDef OS2}
            Change_Error_Handling( True, False );
           {$EndIf}
           {$IfDef Delphi}
            Enter_Critical_Section;
           {$EndIf}
           {$I-} { Disable I/O error checking }
            ChDir( Character + ':' + Path_Separator );
            My_Error_Code := IOResult;
           {$I+} { Enable I/O error checking }
           {$IfDef Delphi}
            Exit_Critical_Section;
           {$EndIf}
           {$IfDef OS2}
            Change_Error_Handling( True, True );
           {$EndIf}
           { Compare the results }
            Case My_Error_Code of
              0: { No error, drive must be valid }
                Map := Map + [ Character ];
             {$IfNDef MSDOS}
              3: { Drive valid with this error code as well }
                Map := Map + [ Character ];
             {$EndIf}
              else { Drive must be invalid }
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'Map_Drives: ChDir error ', My_Error_Code );
                 {$EndIf}
                End;
            End; { Case }
          End;
       { Of course, return current path back to where it was }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
        ChDir( Current_Path );
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$EndIf} {Linux}
       {$EndIf} {BeOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Drives finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Search other drives.

    This procedure searches the other
    drives in the drive map for the
    first file of the given file name.
    It returns the file name and path if
    successful.

***************************************)

    Function Search_Other_Drives( Var Drive_Map: Drive_Map_Type; Var File_Name,
                                  Real_Name: String; Consider_Case: Boolean ): String;
      Const
        Title = 'Search_Other_Drives';
      Var
        Path: String;
        Drive: Char;
        Found: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the variables }
        Found := False;
        Drive := 'Z';
        Path := '';
       { Start the loop from the last drive }
        Repeat
         { If the drive is in the drive map... }
          If Drive in Drive_Map
            then
              Begin { ...We're going to search the drive }
               { Start the search in this drive }
                Path := Drive + ':' + Path_Separator;
               { Search for the file }
                Found := Search_For_Location( Path, File_Name, Real_Name, Consider_Case );
               { Remove the drive from the map }
                Drive_Map := Drive_Map - [ Drive ];
              End;
         { Goto the next drive }
          Drive := Pred( Drive );
         { Stop if there are no more drives, we finished the first drive or the file was found }
        Until Found or ( Drive_Map = [] ) or ( Drive < 'A' );
       { If the file was found, return the path otherwise an empty result }
        If Found
          then
            Search_Other_Drives := Path
          else
            Search_Other_Drives := '';
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Search other drives with date.

    This function searches the other drives in
    the drive map for the first file of the given
    file name and the given date.  It returns the
    name and path if successful.

*************************************************)

    Function Search_Other_Drives_With_Date( Var Drive_Map: Drive_Map_Type; Var File_Name, Real_Name: String;
                                            Var Date: DateTime; Consider_Case: Boolean ): String;
      Const
        Title = 'Search_Other_Drives_With_Date';
      Var
        Path: String;
        Drive: Char;
        Found: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the variables }
        Path := '';
        Found := False;
        Drive := 'Z';
       { Start the search loop beginning at the last drive }
        Repeat
         { Check to see if the drive is in the drive map }
          If Drive in Drive_Map
            then
              Begin
               { It is, set up to search the drive }
                Path := Drive + ':' + Path_Separator;
               { Search for the file in the drive }
                Found := Search_For_Location_With_Date( Path, File_Name, Real_Name, Date, Consider_Case );
               { Remove the drive from the drive map }
                Drive_Map := Drive_Map - [ Drive ];
              End;
         { Go to the next drive, in case not found }
          Drive := Pred( Drive );
         { Exit the loop if found, the drive map is empty or we finished the first drive }
        Until Found or ( Drive_Map = [] ) or ( Drive < 'A' );
       { Set the return values }
        If Found
          then
            Search_Other_Drives_With_Date := Path
          else
            Search_Other_Drives_With_Date := '';
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Isolate.

    This procedure seperates the file
    name from any part of the string
    related to the path.

***************************************)

    Procedure Isolate( Var File_Name: String );
      Var
        Use_Name: PathStr;
        Directory: DirStr;
        Extention: ExtStr;
        Name_String: NameStr;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Isolate starting' );
       {$EndIf}
        Use_Name := File_Name;
        FSplit( Use_Name, Directory, Name_String, Extention );
        File_Name := Name_String + Extention;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Isolate finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Super find.

    As previously defined.

***************************************)

    Function Super_Find( File_Name: String; Return_Path_Only, Ignore_Case : Boolean ): String;
      Var
        Drive_Map: Drive_Map_Type;
        Path,
        Real_Name: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Super_Find starting: looking for ' + File_Name );
       {$EndIf}
       { Initialize variables }
        Path := '';
        Real_Name := '';
        Drive_Map := [];
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       { Get the current path }
        GetDir( 0, Path );
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef BeOS}
        Linuxize( File_Name );
       {$Else}
       {$IfDef Linux}
        Linuxize( File_Name );
       {$Else}
        MSDOSize( File_Name );
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       { Add the Separator }
        Path := Path + Path_Separator;
       { We need to isolate the file name from any path }
        Isolate( File_Name );
       { Capitalize the path name if ignoring case }
        If Ignore_Case
          then
            Capitalize( File_Name );
       { Perform a simple search }
        If Search_For_Location( Path, File_Name, Real_Name, Not Ignore_Case )
          then
            Begin
             { File found, return the Path or the whole path + Name }
              If Return_Path_Only
                then
                  Super_Find := Path
                else
                  Super_Find := Path + Real_Name;
            End
          else { File not found, must perform a more comprehensive search of current drive }
            Begin
             { Get the drive value from the path name }
              Path := Copy( Path, 1, 3 );
             { Perform a search across the whole drive }
              If Search_For_Location( Path, File_Name, Real_Name, Not Ignore_Case )
                then
                  Begin
                   { File found, return the path or the whole path + Name }
                    If Return_Path_Only
                      then
                        Super_Find := Path
                      else
                        Super_Find := Path + Real_Name;
                  End
                else { File still not found, now we're going to search all the drives }
                  Begin
                   { Map all the available drives }
                    Map_Drives( Drive_Map );
                   { Remove the searched path from the drive list since we already searched it and found nothing }
                    Drive_Map := Drive_Map - [ Path[ 1 ] ];
                   { Now we search all the other drives for the file name }
                    Path := Search_Other_Drives( Drive_Map, File_Name, Real_Name, Not Ignore_Case );
                   { Process the results }
                    If Path = ''
                      then
                        Super_Find := ''
                      else
                        If Return_Path_Only
                          then
                            Super_Find := Path
                          else
                            Super_Find := Path + Real_Name;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Super_Find finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Super find with date.

    As previously defined.

***************************************)

    Function Super_Find_With_Date( File_Name: String; Month, Day: Byte; Year: Word;
                                   Return_Path_Only, Ignore_Case: Boolean ): String;
      Var
        Date: DateTime;
        Drive_Map: Drive_Map_Type;
        Path,
        Real_Name: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Super_Find_With_Date starting' );
       {$EndIf}
       { Initialize variables }
        Path := '';
        FillChar( Date, SizeOf( DateTime ), #0 );
        Drive_Map := [];
        Real_Name := '';
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       { Get the current path }
        GetDir( 0, Path );
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef BeOS}
        Linuxize( File_Name );
       {$Else}
       {$IfDef Linux}
        Linuxize( File_Name );
       {$Else}
        MSDOSize( File_Name );
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
        Date.Day := Day;
        Date.Month := Month;
        Date.Year := Year;
       { Set up to start with the current directory }
        Path := Path + Path_Separator;
       { We need to isolate the file name from any path }
        Isolate( File_Name );
       { Capitalize the path name if ignoring case }
        If Ignore_Case
          then
           Capitalize( File_Name );
       { Perform the search }
        If Search_For_Location_With_Date( Path, File_Name, Real_Name, Date, Not Ignore_Case )
          then
            Begin
             { File found, Set up the return results }
              If Return_Path_Only
                then
                  Super_Find_With_Date := Path
                else
                  Super_Find_With_Date := Path + Real_Name;
            End
          else
            Begin { File not found, let's search the current drive }
             { Get the current drive }
              Path := Copy( Path, 1, 3 );
             { Search the whole drive for the file }
              If Search_For_Location_With_Date( Path, File_Name, Real_Name, Date, Not Ignore_Case )
                then
                  Begin
                   { File found, set the rturn results }
                    If Return_Path_Only
                      then
                        Super_Find_With_Date := Path
                      else
                        Super_Find_With_Date := Path + Real_Name;
                  End
                else
                  Begin { File not found, let's search the whole system }
                   { Get the valid drives }
                    Map_Drives( Drive_Map );
                   { Remove the current drive from the list since it was already searched }
                    Drive_Map := Drive_Map - [ Path[ 1 ] ];
                   { Search all the other drives for the file }
                    Path := Search_Other_Drives_With_Date( Drive_Map, File_Name, Real_Name, Date, Not Ignore_Case );
                   { Set up the results }
                    If Path = ''
                      then
                        Super_Find_With_Date := ''
                      else
                        If Return_Path_Only
                          then
                            Super_Find_With_Date := Path
                          else
                            Super_Find_With_Date := Path + Real_Name;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Super_Find_With_Date finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Linuxize.

    As previously defined.

***************************************)

    Procedure Linuxize( Var File_Name: String );
      Var
        My_Index: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Linuxize staring' );
       {$EndIf}
        My_Index := Pos( '\', File_Name );
        While My_Index <> 0 do
          Begin
            File_Name[ My_Index ] := '/';
            My_Index := Pos( '\', File_Name );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Linuxize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  MSDOSize.

    As previously defined.

***************************************)

    Procedure MSDOSize( Var File_Name: String );
      Var
        My_Index: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MSDOSize staring' );
       {$EndIf}
        My_Index := Pos( '/', File_Name );
        While My_Index <> 0 do
          Begin
            File_Name[ My_Index ] := '\';
            My_Index := Pos( '/', File_Name );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MSDOSize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Start the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetUp( Trace_File, 'Search.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Search initialized' );
   {$EndIf}
  End.


