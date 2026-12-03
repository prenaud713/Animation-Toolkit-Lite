(*****************************************************************************

  Cursor 8bit
    Unit version 1.01

  This unit holds the cursor making routine that's common to various other
    units.

  How it works:
    Simply makes a cursor sprite and returns a pointer to it.

  Features:
    Thread safe.

  Limitations:
    No error indicators.

  Warnings:

  Versions
    1.0  - Original version seperated from DlgCore8 unit.
    1.01 - Updated code for tracing.

  Authors:
    Paul Renaud - 2016-2020, 2003, 2002, 2000, 1999, 1993, 1989.

  Dedication:
    To my niece Maddy.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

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

Unit Cursor8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up unit for overlays }
   {$EndIf}

(***************************************

  Function:  Make cursor arrow.

    This function makes a cursor arrow
    sprite that the system uses to
    direct it's dialog box system.

***************************************)

    Function Make_Cursor_Arrow: Pointer;

{----------------------------------------------------------------------------}

  Implementation

   { This switch allows the compiler to generate additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Images8;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make cursor arrow.

    As previously defined.

***************************************)

    Function Make_Cursor_Arrow: Pointer;
      Var
        Cursor: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Cursor_Arrow starting' );
       {$EndIf}
       { Create the cursor box }
        Cursor := Image_Create( 10, 10 );
        If Cursor <> Nil
          then
            Begin
             { Draw the cursor }
              Image_Fill( Cursor, Images8.Clear );
              Image_Draw_Line( Cursor, 1, 1, 1, 10, Images8.Red );
              Image_Draw_Line( Cursor, 1, 1, 8, 7, Images8.Red );
              Image_Draw_Line( Cursor, 1, 9, 7, 7, Images8.Red );
            End;
       { Set the return value }
        Make_Cursor_Arrow := Cursor;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Cursor_Arrow finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Start the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'Cursor8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Cursor8 initialized' );
   {$EndIf}
  End.


