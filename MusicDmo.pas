(*****************************************************************************

  Music system demo.
    Version 1.00

  This program demonstrates the abilities of the sound system to detect and
    use a sound card.   If a sound card is unavilable, this program
    automatically uses the system's speaker.

  Features:
    Will compile under Turbo Pascal versions 4.0 through 6.0.
    Automatic detection and setup of card system.

  Limitations:
    None encountered yet.

  Versions:
    1.0a - Removed code for multiple sound sources as they've all been
           intergrated into the one sound system unit.
    1.0b - Removed use of CRT's delay procedure because of complete
           unreliability when compiled under version 5.0 and run under MDOS.
    1.00 - Updated code for updated units.

  Authors:
    Paul Renaud - 2018, 2016, 1995, 1996,

  Compilers
    Turbo Pascal (R) versions 4.0 through 6.0.
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 2.1+
    Delphi versions 4+

  Systems
    IBM OS/2, EComStation
    Linux Arm(Untested), Intel(32/64-Unfinished)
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

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Program Music_System_Demo( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { Set up to generate console application }
  {$IfNDef TurboPascal}
   {$IfDef VirtualPascal}
    {$PMType VIO}
   {$Else}
    {$IfNDef SpeedPascal}
     {$AppType Console}
    {$EndIf} {SP}
   {$EndIf} {VP}
  {$EndIf} {TP}

 { This allows for generating additional tracing code }
  {$Undef Trace}
  {$Define noTrace}

 { This option allows for alternate program features }
  {$UnDef Reading}
  {$Define Reading}

  Uses
   {$IfDef Delphi}
    SimCRT,
   {$Else}
    CRT,
   {$EndIf} {Delphi}
    NoteCore,
    MusicRd,
   {$IfDef Trace}
    Trace,
   {$EndIf}
    MusicSys;

  Const
   { Defines the file used for the demonstration }
    Use_File = 'Music.mid';

  Var
   { Defines a pointer to the music structure }
    Music_Structure: Pointer;

   { Value used for counting }
    Counter,

   { Holds function results }
    My_Result: LongInt;

   {$IfDef Trace}
   { Defines the trace file if needed }
    Trace_File: Trace_File_Type;
   {$EndIf}

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'MusicDmo.Txt', 'Program starting' );
   {$EndIf}
    Music_Structure := Nil;

    ClrScr;
    TextColor( LightGreen );
    WriteLn( 'MusicSystem demonstration program.' );
    WriteLn( 'GNU General Public License.' );
   {$IfDef Linux}
    WriteLn( 'Portions copyright 1998, The Open Group' );
   {$EndIf}
    WriteLn( 'by P. Renaud.' );
    WriteLn;
    TextColor( LightBlue );
   {$IfDef BeOS}
    WriteLn( 'Compiled for the BeOS operating system' );
   {$Else}
   {$IfDef Linux}
    WriteLn( 'Compiled for the Linux operating system' );
   {$Else}
   {$IfDef MSDOS}
    WriteLn( 'Compiled for the PC-DOS operating sytem' );
   {$Else}
   {$IfDef OS2}
    WriteLn( 'Compiled for the OS/2 operating system' );
   {$Else}
   {$IfDef WindowsAll}
    WriteLn( 'Compiled for the Windows operating system' );
   {$Else}
    WriteLn( 'Compiled for unknown operating system' );
   {$EndIf} {Windows}
   {$EndIf} {OS2}
   {$EndIf} {DOS}
   {$EndIf} {Lx}
   {$EndIf} {BeOS}

   TextColor( LightGreen );
   {$IfDef VirtualPascal}
    WriteLn( 'Compiled with the Virtual Pascal compiler' );
   {$Else}
   {$IfDef FreePascal}
    WriteLn( 'Compiled with the Free Pascal compiler' );
   {$Else}
   {$IfDef SpeedPascal}
    WriteLn( 'Compiled with the SpeedPascal/2 compiler' );
   {$Else}
   {$IfDef TurboPascal}
    WriteLn( 'Compiled with the Turbo Pascal compiler' );
   {$Else}
   {$IfDef Delphi}
    WriteLn( 'Compiled with the Delphi compiler' );
   {$Else}
    WriteLn( 'Compiled with unknown compiler' );
   {$EndIf} {D}
   {$EndIf} {TP}
   {$EndIf} {SP}
   {$EndIf} {FP}
   {$EndIf} {VP}
    TextColor( LightBlue );
   {$IfDef Intel16}
    WriteLn( '16 bit version' );
   {$Else}
   {$IfDef Intel32}
    WriteLn( '32 bit version' );
   {$Else}
   {$IfDef AMD64}
    WriteLn( '64 bit version' );
   {$Else}
    TextColor( LightRed );
    WriteLn( 'Unknown version!' );
   {$EndIf} {A64}
   {$EndIf} {I32}
   {$EndIf} {I16}

    TextColor( White );
    WriteLn;
    WriteLn( 'This program attempts to demonstrate the abilites of the music system unit' );
    WriteLn( 'A series of notes will be programmed into the music queue.  These notes' );
    WriteLn( 'will be played automatically in the background while the program goes' );
    WriteLn( 'through a simple looping mechanism.' );
    WriteLn;
    WriteLn( 'Note:  This program runs longer on slower machines.' );
    WriteLn;
    TextColor( Yellow );
    WriteLn( 'Please press [enter] to start.' );
    ReadLn;
    TextColor( White );

   {$IfDef Reading}
    My_Result := Read_Music( Music_Structure, Use_File );
    If My_Result = 0
      then
        Begin
          WriteLn( 'Read successful' );
         {$IfDef Trace}
          TWriteLn( Trace_File, '---Read was successful' );
         {$EndIf}
        End
      else
        Begin
          WriteLn( 'Read failure, code is ', My_Result );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, '--- Read failed, result is', My_Result );
         {$EndIf}
          WriteLn( 'Using default note scale...' );
          Add_Note_To_Music( 1, D, 3, 9 );
          Add_Note_To_Music( 1, E, 3, 9 );
          Add_Note_To_Music( 1, F, 3, 9 );
          Add_Note_To_Music( 1, G, 3, 9 );
          Add_Note_To_Music( 1, A, 3, 9 );
          Add_Note_To_Music( 1, B, 3, 9 );
          Add_Note_To_Music( 1, C, 3, 9 );
        End;
    My_Result := Swap_Music( Music_Structure );
    If My_Result <> 0
      then
        Begin
          WriteLn( 'Swap_Music error', My_Result );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, '--- Swap_Error... ', My_Result );
         {$EndIf}
        End;
   {$Else}
     Add_Note_To_Music( 1, D, 3, 9 );
     Add_Note_To_Music( 1, E, 3, 9 );
     Add_Note_To_Music( 1, F, 3, 9 );
     Add_Note_To_Music( 1, G, 3, 9 );
     Add_Note_To_Music( 1, A, 3, 9 );
     Add_Note_To_Music( 1, B, 3, 9 );
     Add_Note_To_Music( 1, C, 3, 9 );
    {$IfDef Trace}
     TWriteLn( Trace_File, '--- Notes added successfully' );
    {$EndIf}
   {$EndIf} {Reading}

    Start_Music;

   {$IfDef Trace}
    TWriteLn( Trace_File, '--- Music started' );
   {$EndIf}

    Counter := 1;
    Repeat
      Inc( Counter );
      WriteLn( Counter );
    Until ( not Playing_Music ) or ( Counter > 1000000 );

   {$IfDef Trace}
    TWriteLn( Trace_File, '--- Count loop finished successfully' );
   {$EndIf}

    Stop_Music;
   {$IfDef Trace}
    TWriteLn( Trace_File, '--- Stop_Music finished' );
   {$EndIf}

   {$IfNDef Reading}
    Start_Voice_Time( 1, D, 3, 10 );
    Start_Voice_Time( 1, E, 3, 10 );
    Start_Voice_Time( 1, F, 3, 10 );
    Start_Voice_Time( 1, G, 3, 10 );
    Start_Voice_Time( 1, A, 3, 10 );
    Start_Voice_Time( 1, B, 3, 10 );
    Start_Voice_Time( 1, C, 3, 10 );
   {$IfDef Trace}
    TWriteLn( Trace_File, '--- Music voice notes played' );
   {$EndIf}
    Stop_Voice( 1 );
   {$IfDef Trace}
    TWriteLn( Trace_File, '--- Stop_Voice finished' );
   {$EndIf}
   {$EndIf} {Reading}

   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


