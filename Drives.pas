(*****************************************************************************

  Drives
    Unit version 1.41

  This unit contains a collection of drive accessing routines.

  Features:
    Use of characters as drive identifiers instead of the harder to remember
      drive number values.
    Use of the operating system where-ever possible instead of relying on
      lower level BIOS routines.
    Routines ensure the preservation of current system drive status.

  Limitations:
    Some-what limited error checking.
    Under Linux, there appears be a bug since the DOS unit won't recognize
      floppie drives that are mounted.
    Some invalid drives are flagged as good in Virtual Pascal due to bug with
      that compiler.

  Versions:
    1.00 - Created as a help unit for the install program.
    1.01 - Updated code to remember result of Check_System_Drives.
    1.10 - Updated code to compile via Speed Pascal/2 for OS/2.
    1.20 - Updated code to compile with Virtual Pascal
    1.30 - Updated code to fix bugs and for BeOS and Linux.
    1.31 - Updated code for Free Pascal and Delphi.
    1.32 - Updated code for Windows64.
    1.40 - Updated code to add trace code.
    1.41 - Updated code to bypass Delphi bug.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 4+
    Free Pascal versions 1.0.6+
    Sibyl versions 2+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    Haiku Intel(32/64)
    MS-DOS, MDOS, PC-DOS,
    Windows (32/64)

  Copyright 2018-2019, 2015-2016, 2002-2003, 1995-1996 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and
  it's documentation for any purpose is hereby granted without fee, provided
  that the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
  THE WRITER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
  AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit Drives;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set unit up for overlays }
   {$EndIf}

    Type
     { Defines the result type of the system census. }
      Drive_Set_Type = Set of 'A' .. 'Z';

(***************************************

  Procedure:  Check system drives.

    This function scans the entire
    system for existing drives and
    returns a set containing letters
    only for the drives that exist.  The
    procedure makes sure to return the
    system drive back to it's original
    directory.

***************************************)

    Procedure Check_System_Drives( Var Drives: Drive_Set_Type );

(***************************************

  Function:  Disk fixed?

    This function returns true if the
    specified disk is a fixed disk as
    opposed to removeable medium.

    ( Currently not supported with Speed
      Pascal/2 )

***************************************)

    Function Disk_Fixed( Drive: Char ): Boolean;

(***************************************

  Function:  Get current drive.

    This function returns the current
    system disk drive.

***************************************)

    Function Get_Current_Drive: Char;

(***************************************

  Procedure:  Set current drive.

    This procedure sets the default
    system drive to the given character
    value.

***************************************)

    Procedure Set_Current_Drive( New_Drive: Char );

(***************************************

  Procedure:  Call DOS about drive.

    This procedure inquires to the disk
    operating system about the existence
    about a particular disk drive in two
    steps.  First it attempts to set the
    default drive to the particular
    drive, then it polls the system to
    see if the operation was successful.
    Exist is returned as true if it
    exists, otherwise it is set to
    false.

***************************************)

    Procedure Call_DOS_About_Drive( Drive: Char; Var Exist: Boolean );

(***************************************

  Function:  Does this drive exist?

    This function returns true if the
    drive of the given character exists,
    otherwise it returns false.

***************************************)

    Function Does_This_Drive_Exist( Drive: Char ): Boolean;

(***************************************

  Function:  Convert drive to number.

    This function returns a byte value
    indicating the appropriate drive to
    the given character.

***************************************)

    Function Drive_Number( Drive: Char ): Byte;

{----------------------------------------------------------------------------}

  Implementation

   { Add additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfDef Delphi}
      SysUtils,
     {$Else}
      DOS,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

    Var
     { Used to hold the results of the system poll }
      Hold_System_Drives: Drive_Set_Type;

     {$IfDef Trace}
     { Defines trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert drive to number.

    As previously defined.

***************************************)

    Function Drive_Number( Drive: Char ): Byte;
      Var
        Number_Result: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Drive_Number starting' );
       {$EndIf}
        Drive := UpCase( Drive );
        Number_Result := Succ( Ord( Drive ) - Ord( 'A' ) );
       { Set the return value }
        Drive_Number := Number_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Drive_Number finished, result is ', Number_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert drive to letter.

    This function takes a drive as a
    number and converts it into a
    letter.

***************************************)

    Function Drive_Letter( Drive: Byte ): Char;
      Var
        Letter_Result: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Drive_Letter starting' );
       {$EndIf}
        Letter_Result := Chr( Pred( Drive + Ord( 'A' ) ) );
       { Set the return value }
        Drive_Letter := Letter_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Drive_Letter finished, result is ' + Letter_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get current drive.

    As previously defined.

***************************************)

    Function Get_Current_Drive: Char;
      Var
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$Else}
        Data: String;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Current_Drive starting' );
       {$EndIf}
       {$IfDef MSDOS}
        The_Registers.Ah := $19;
        MSDOS( The_Registers );
        Get_Current_Drive := Chr( The_Registers.Al + Ord( 'A' ) );
       {$Else}
       { Use the GetDir routine from the System unit }
       {$I-} { Disable I/O error checking }
        GetDir( 0, Data );
       {$I+} { Enable I/O error checking }
       {$IfDef BeOS}
        If Pos( 'boot/', Data ) <> 0
          then
            Get_Current_Drive := 'C'
          else
            Get_Current_Drive := '?';
       {$Else}
       {$IfDef Linux}
        If Pos( '/', Data ) = 1
          then
            Get_Current_Drive := 'C'
          else
            Get_Current_Drive := '?';
       {$Else}
        Get_Current_Drive := Data[ 1 ];
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Current_Drive finished, result is ' + Data[ 1 ] );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set current drive.

    As previously defined.

***************************************)

    Procedure Set_Current_Drive( New_Drive: Char );
      Var
        My_Result: Integer_Type;
        Directory: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Current_Drive starting' );
       {$EndIf}
        Enter_Critical_Section;
       {$I-} { Disable I/O error checking }
        GetDir( Drive_Number( New_Drive ), Directory );
        My_Result := IOResult;
        If My_Result = 0
          then
            Begin
              ChDir( Directory );
              My_Result := IOResult;
            End;
       {$I+} { Enable I/O error checking }
        Exit_Critical_Section;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Set_Current_Drive finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Call DOS about drive.

    As previously defined.

***************************************)

    Procedure Call_DOS_About_Drive( Drive: Char; Var Exist: Boolean );
      Var
       {$IfDef MSDOS}
        Hold: Byte;
        The_Registers: Registers;
       {$Else}
       {$IfDef FreePascal}
        My_Disk_Size: Int64;
       {$EndIf}
       {$IfDef Delphi}
        My_Disk_Size: Int64;
       {$EndIf}
       {$IfDef SpeedPascal}
        My_Disk_Size: LongWord;
       {$EndIf}
       {$IfDef VirtualPascal}
        My_Disk_Size: LongInt;
       {$EndIf}
        My_Error_Code: LongInt;
       {$EndIf} {MSDOS}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Call_DOS_About_Drive starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Hold := Ord( Drive ) - Ord( 'A' );
        The_Registers.Ah := $E;
        The_Registers.DL := Hold;
        MSDOS( The_Registers );
        The_Registers.Ah := $19;
        MSDOS( The_Registers );
        Exist := The_Registers.AL = Hold;
       {$Else}
        Enter_Critical_Section;
       {$I-} { Disable I/O error checking }
        My_Disk_Size := DiskSize( Drive_Number( Drive ) );
        My_Error_Code := IOResult;
       {$I+} { Enable I/O error checking }
        Exit_Critical_Section;
        Exist := ( My_Disk_Size <> -1 ) and ( My_Error_Code = 0 );
       {$EndIf}
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Call_DOS_About_Drive finished, result is ', Exist );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Disk fixed?

    As previously defined.

***************************************)

    Function Disk_Fixed( Drive: Char ): Boolean;
      Var
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$EndIf}
        Disk_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Disk_Fixed starting' );
       {$EndIf}
       {$IfDef MSDOS}
        The_Registers.AH := $15;
        The_Registers.DL := Ord( Drive ) - Ord( 'A' );
        Intr( $13, The_Registers );
        Disk_Result := The_Registers.AH = 3;
       {$Else}
        Disk_Result := Drive in [ 'C'..'Z' ];
       {$EndIf}
       { Set the return value }
        Disk_Fixed := Disk_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Disk_Fixed finished, result is ', Disk_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Does this drive exist?

    As previously defined.

***************************************)

    Function Does_This_Drive_Exist( Drive: Char ): Boolean;
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Does_This_Drive_Exist starting with ' + Drive );
       {$EndIf}
       { Check range }
        Okay := ( Drive >= 'A' ) and ( Drive <= 'Z' );
        If Okay
          then
            Call_DOS_About_Drive( Drive, Okay );
       { Set the return value }
        Does_This_Drive_Exist := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Does_This_Drive_Exist finished, result is ', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Check system drives.

    As previously defined.

***************************************)

    Procedure Check_System_Drives( Var Drives: Drive_Set_Type );
      Var
        Search_Drive: 'A' .. 'Z';
        Current_Drive: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Check_System_Drives starting' );
       {$EndIf}
        If Hold_System_Drives = []
          then
            Begin
              Current_Drive := Get_Current_Drive;
              Drives := [];
              For Search_Drive := 'A' to 'Z' do
                If Does_This_Drive_Exist( Search_Drive )
                  then
                    Drives := Drives + [ Search_Drive ];
              Set_Current_Drive( Current_Drive );
             {$IfNDef Linux}
              Hold_System_Drives := Drives;
             {$EndIf}
            End
          else
            Drives := Hold_System_Drives;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Check_System_Drives finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the drive holder.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Drives starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Drives.Txt', 'Unit starting' );
   {$EndIf}
    Hold_System_Drives := [];
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Drives started' );
   {$EndIf}
  End.



