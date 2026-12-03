(*****************************************************************************

  Error Demonstration
    Program version 1.10

  Purpose:
    Tests the error dialog system.

  Features:

  Written by
    Paul Renaud.

  Versions:
    1.00 - Original version.
    1.10 - Added test for severe dialog box.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Turbo Pascal versions 6+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.4+
    Delphi versions 4+

  Systems:
    BeOS  - Unfinished
    Haiku - unfinished
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
  more details.

  You should have received a copy of the GNU General Public License
  along with this program; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Program Error_Demonstration;

 { Determine which compiler is building }
  {$I Compiler}

  { VirtualPascal has no equivilent to GUI, so I must emulate it }
   {$IfNDef GUI}
    {$UnDef GUI}  { change this line only }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$IfDef GUI}
     {&PMType PM}
    {$Else}
     {&PMType VIO}
    {$EndIf} {GUI}
   {$EndIf} {VP}
   {$IfDef FreePascal}
    {$IfDef GUI}
     {$AppType GUI}
    {$Else}
     {$AppType Console}
    {$EndIf} {GUI}
   {$EndIf} {FP}
   {$IfDef Delphi}
    {$IfDef GUI}
     {$AppType GUI}
    {$Else}
     {$AppType Console}
    {$EndIf} {GUI}
   {$EndIf} {D}

  Uses
    ErrorBse;

(***************************************

  Program main.

    Test the error dialog system.

***************************************)

  Begin
   { Do the first test }
    Error_Dialog( 'This is a test dialog', 1 );
   { Do the second test }
    Severe_Error_Dialog( 'This is a severe error dialog', 2 );
  End.


