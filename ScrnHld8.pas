(*****************************************************************************

  Screen Hold 8
    Unit version 1.41

  This unit is designed to hold the screen information and initilize it.

  How it works:
    This unit holds a support structure for descendent units.

  Features:
    Initializes itself.

  Limitations:

  Warnings!

  Versions
    1.00 - Original version.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Trace unit and other enhancements.
    1.30 - Updated code for Delphi and Windows32.
    1.40 - Updated code for Linux.
    1.41 - Updated code for tracing.

  Authors:
    Paul Renaud - 2019-2022, 2015-2017, 2002-2003.

  Dedication:
    To my former girlfriend Donna.

  Compilers:
    Turbo Pascal versions 6+
    Speed Pascal/2 versions 1.5+
    Virtual Pascals version 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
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

Unit ScrnHld8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlays & Numeric Co-processor }
   {$EndIf}

    Uses
     {$IfNDef MSDOS}
      ScrnBufC,
      ScrnBuf8,
     {$EndIf}
     {$IfDef OS2}
     {$IfDef VirtualPascal}
      OS2Supp,
     {$EndIf} {VP}
     {$EndIf} {OS2}
      ScrnBse8,
      Semaphor;

    Type
     { Defines the screen holder type for this unit }
      Screen_Saver_Type = Object( Semaphore_Object_Type )
                            Hold: ^Screen_Type;
                           {$IfDef Linux}
                            Last_Mode: LongInt;
                           {$EndIf}
                           {$IfDef MSDOS}
                            Last_Mode: Byte;
                           {$EndIf}
                           {$IfDef OS2}
                            Last_Mode: Video_Mode_Info_Type;
                           {$EndIf}
                           {$IfDef WindowsAll}
                            Last_Mode: LongInt;
                           {$EndIf}
                          End;

    Var
     { This variable holds the screen pointer and old screen mode and is used
       to coordinate access to the procedures in this unit }
      Old_Screen: Screen_Saver_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Allows for generation of tracing code. }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

    Var
     { This holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef Trace}
     { Defines the tracing file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure disposes of the
    structures for this unit.

***************************************)

    Procedure Uninitialize; Far;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef PTrace}
        WriteOut( 'ScrnHld8.Uninitialize starting' );
       {$EndIf}
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfNDef SpeedPascal}
        If ErrorAddr <> Nil
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'ScrnHld8.Uninitialize dropping through', ExitCode );
             {$EndIf}
              Exit;
            End;
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}

       { Release the old screen resources }
       {$IfDef FreePascal}
        Old_Screen.Finish;
        My_Result := Old_Screen.Get_Error_Code;
       {$Else}
        Old_Screen.Uninitialize( My_Result );
       {$EndIf}
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, 'Uninitialize: Old_Screen.Finish/Uninitialize error', My_Result );
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'ScrnHld8.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the
    structures for this unit.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Set up the old screen resources }
        Old_Screen.Initialize( My_Result );
        If My_Result = 0
          then
            Begin
              Old_Screen.Hold := Nil;
             { Include uninitialize exit procedure }
              Old_Exit_Procedure := ExitProc;
              ExitProc := @Uninitialize;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Old_Screen.Initialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Initialize finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the system.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ScrnHld8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ScrnHld8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ScrnHld8 started' );
   {$EndIf}
  End.


