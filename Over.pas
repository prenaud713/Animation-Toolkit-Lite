(*****************************************************************************

  Over.
    Unit version 1.52

  This unit was designed to make it easy to overlay units with
    implementation sections.

  Purpose:
    To gather all the overlay code into a single unit.

  How it works:
    Simply place it in the uses clause before any of the overlaid units
    and it will initialize the overlay manager before the overlaid units
    are called.

  Features:
    This unit will try to load the overlays into Expanded Memory if
      available, otherwise it will use the largest block of regular
      memory necessary or the default maximum size, whichever is larger.
    This unit writes the status of the overlay manager on the screen.
    The default overlay file is expected to be included at the end of
      the execute file, otherwise it is expected to have the same name.

  Limitations:
    Can't use an overlay file of a different name than the program.

  Versions:
    1.00 - Original version.
    1.50 - Updated code to use ECodes.
    1.51 - Updated code for tracing.
    1.52 - Updated code to work better with Turbo Pascal.

  Compilers:
    Turbo Pascal versions 5+
   { Overlays are not supported in Turbo Pascal version 4.0 }
    Virtual Pascal versions 2+
    Speed Pascal/2 versions 1.5+
    Free Pascal versions 2+
    Delphi versions 4+
    Sibyl versions 2+
   { Overlays not supported nor necessary with other operating systems }

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Intel(32/64)
    MS-DOS, MDOS, PC-DOS
    Windows (32/64).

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

Unit Over;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef MSDOS}
   {$IfDef Ver40}
    Error, this unit is not allowed with this compiler.
   {$EndIf} {Ver4}
   {$EndIf} {DOS}

    Const
     { This constant holds the minimum memory for which to increase buffer size. }
      Minimum_Memory_Allow = 100000;

     { This constant holds the default large overlay buffer increase amount. }
      Maximum_Overlay_Size = 50000;

(***************************************

  No procedures or functions are
  necessary for this unit because it is
  expected to perform entirely in it's
  initialization section.  This way, the
  overlaid units can call their
  initialization sections before the
  program starts.

***************************************)

{----------------------------------------------------------------------------}

  Implementation

    Uses
     {$IfDef MSDOS}
      Overlay,
     {$EndIf}
      ECodes;

{----------------------------------------------------------------------------}

(***************************************

  Procedure: Expand the buffer.

    This procedure tries to expand the
    normal memory buffer if there is
    enough memory to handle it.

***************************************)

    Procedure Expand_Buffer;
      Var
        Extra_Memory: LongInt;
      Begin
       {$IfDef PTrace}
        WriteOut( 'Over.Expand_Buffer starting' );
       {$EndIf}
(* Temp
       {$IfDef MSDOS}
        If MemAvail > Minimum_Memory_Allow
          then
            Begin
              Extra_Memory := MemAvail - Minimum_Memory_Allow;
              If Extra_Memory > Maximum_OverLay_Size
                then
                  OvrSetBuf( OvrGetBuf + Maximum_OverLay_Size )
                else
                  OvrSetBuf( OvrGetBuf + ( Extra_Memory div 4 ) );
            End;
       {$EndIf}
*)
       {$IfDef PTrace}
        WriteOut( 'Over.Expand_Buffer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Try extended memory system.

    This procedure tries to put the
    overlays into extended memory.  If
    it fails, it tries to expand the
    conventional memory buffer size to
    increase the program's speed.

***************************************)

    Procedure Try_EMS;
      Var
        My_Result: Integer;
      Begin
       {$IfDef PTrace}
        WriteOut( 'Over.Try_EMS starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { We'll try to use the expanded memory system }
        OvrInitEMS;
        My_Result := OvrResult;
       { Check the results.}
        Case My_Result of
          OvrOk:
            Begin
             {$IfDef PTrace}
              WriteOut( 'Over.Try_EMS: Success!' );
             {$EndIf}
              WriteLn( 'Using EMS memory for overlays.' );
            End;
          OvrIOError:
            Begin
             {$IfDef PTrace}
              WriteOut( 'Over.Try_EMS: I/O Error!' );
             {$EndIf}
              WriteLn( 'Input/Output Error in Overlay File.' );
             End;
          OvrNoEMSDriver:
            Begin
             {$IfDef PTrace}
              WriteOut( 'Over.Try_EMS: No EMS driver available, falling back to file mode' );
             {$EndIf}
              WriteLn( 'EMSDriver not installed.' );
              WriteLn( 'Using conventional memory for overlays.' );
              Expand_Buffer;
            End;
          OvrNoEMSMemory:
            Begin
             {$IfDef PTrace}
              WriteOut( 'Over.Try_EMS: No EMS memory available, falling back to file mode' );
             {$EndIf}
              WriteLn( 'EMS memory is unavailable.' );
              WriteLn( 'Using conventional memory for overlays.' );
              Expand_Buffer;
            End;
        End; {Case}
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Over.Try_EMS finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Over try again.

    This procedure is called if the
    first overlay file name fails.  This
    procedure will try and modify the
    first name, hoping to find a valid
    overlay file with the same name as
    that of the program.
    If it fails, the program is halted.

***************************************)

    Procedure Over_Try_Again( Var Current_File_Name: String );
      Var
        Point: Integer;
      Begin
       {$IfDef PTrace}
        WriteOut( 'Over.Over_Try_Again starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Next we'll check in the overlay file of the same name }
        Point := Pos( '.', Current_File_Name );
        If Point <> 0
          then
            Delete( Current_File_Name, Point, Length( Current_File_Name ) );
        Current_File_Name := Current_File_Name + '.OVR';
       { Initialize the overlay file. }
        OvrInit( Current_File_Name );
       { Check the result. }
        If OvrResult = OvrOk
          then
            Try_EMS
          else
            Begin
              WriteLn( 'Error:  Can''t find the overlay file: ' + Current_File_Name );
              RunError( File_Not_Found );
            End;
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Over.Over_Try_Again finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    Placing the main initialization
    section into a procedure allows
    default variables to be allocated
    temporarily on the stack instead of
    in the data section of the program.
    This frees up more memory for the
    program to use.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer;
        Overlay_File_Name: String;
      Begin
       {$IfDef MSDOS}
       { First we'll look in the back of the current program for the overlay }
        Overlay_File_Name := ParamStr( 0 );
       { Initialize the Overlay Manager }
        OvrInit( Overlay_File_Name );
        My_Result := OvrResult;
       { Next we'll check to see what happened. }
        Case My_Result of
          OvrOk:
            Begin
             {$IfDef PTrace}
              WriteOut( 'Over.Initialize: initial success, attempting EMS!' );
             {$EndIf}
             { Good! Everything is okay }
              Try_EMS;
            End;
          OvrError,
          OvrNotFound:
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'Over.Initialize: initial error', My_Result );
             {$EndIf}
             { We didn't find the overlay file }
              Over_Try_Again( Overlay_File_Name );
            End;
          OvrNoMemory:
            Begin
             {$IfDef PTrace}
              WriteOut( 'Over.Initialize: Out of memory!' );
             {$EndIf}
             { There wasn't enough memory for the overlay buffer }
              WriteLn( 'Error in main program:  Not enough memory for overlay buffer management!' );
              WriteLn( 'Please try to free up more memory and restart.' );
              RunError( Out_Of_Memory );
            End;
          else
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'Over.Initialize: OvrInit error', My_Result );
             {$EndIf}
             { Something else went wrong! }
              WriteLn( 'Error in overlay initialize sequence: ', My_Result );
              RunError( My_Result );
            End;
        End; {Case}
       {$EndIf} {MSDOS}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the overlays.

***************************************)

    Begin
     {$IfDef PTrace}
      WriteOut( 'Over starting' );
     {$EndIf}
      Initialize;
     {$IfDef PTrace}
      WriteOut( 'Over started' );
     {$EndIf}
    End.


