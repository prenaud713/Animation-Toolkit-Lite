(*****************************************************************************

  Linux X Start
    Unit version 1.01

  This unit is designed to start up the Xlib the right way so that it can
    be shared with the other units.

  How it works:
    This unit opens up the X-Display if possible, otherwise it signals
      that it isn't availble through ApplicationType.

  Features:
    Opens up the X Display and makes the pointer available to dependent
      units.
    Also closes down the X display when the program ends.
    Determines ApplicationType.
    Querys the display's dimensions.

  Limitations:
    Not much available in error handling.

  Warnings!
    Best to use ApplicationType and then check if The_X_Display is
      a valid pointer.

  Versions
    1.00 - Original version.
    1.01 - Updated code for tracing.

  Authors:
    Paul Renaud - 2017-2021.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3.0.0+

  Systems:
    Linux ARM(32/64), Intel(32/64)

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

Unit LnXStart;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      X_Lib;

    Var
     { This holds the base of the display for the entire program }
      The_X_Display: PDisplay;

     { This holds the default screen number }
      The_X_Screen: LongInt;

     { These hold the screen dimensions }
      X_Screen_Width,
      X_Screen_Height: LongInt; {CInt}

     { This holds the application type for linux }
      ApplicationType: Byte;

{----------------------------------------------------------------------------}

  Implementation

    Uses
      ECodes;

    Var
     { This variable holds the stored exit pointer }
      My_Exit_Pointer: Pointer;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure shuts down the
    X-Display, returning the resources
    back to the system.

***************************************)

    Procedure Uninitialize;
      Var
        My_Result: LongInt;
      Begin
       { Restore the original exit procedure }
        ExitProc := My_Exit_Pointer;
       {$IfDef PTrace}
        WriteOut( 'LnXStart.Uninitialize starting' );
       {$EndIf}
       { Verify that the x-server is running }
        If The_X_Display <> Nil
          then
            Begin
             { Close the connection with the X-Server }
              My_Result := XCloseDisplay( The_X_Display );
              If My_Result <> 0
                then
                  Begin
                   { Not much we can do since the program's ending }
                    {$IfDef PTrace}
                     WriteOutInt( 'LnXStart.Uninitialize: XCloseDisplay error', My_Result );
                    {$EndIf}
                  End;
              The_X_Display := Nil;
            End;
       {$IfDef PTrace}
        WriteOut( 'LnXStart.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the
    variables and sets up the X-Display
    system for use.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       { Initialize the variables }
        ApplicationType := 0;
        The_X_Display := Nil;
        The_X_Screen := $FFFF;
        X_Screen_Width := 0;
        X_Screen_Height := 0;
       { Substitute our exit procedure in the exit chain }
        My_Exit_Pointer := ExitProc;
        ExitProc := @Uninitialize;
       { Set up the X window system for multi-threaded use }
        My_Result := XInitThreads;
        If My_Result = 0
          then
            Begin
              WriteLn( 'XInitThread error', #13 );
             {$IfDef PTrace}
              WriteOut( 'LnXStart.Initialize: XInitThreads error' );
             {$EndIf}
              RunError( Unavailable );
            End;
       { Attempt to open a connection with the X-Server }
        The_X_Display := XOpenDisplay( Nil );
        If The_X_Display <> Nil
          then
            Begin
              ApplicationType := 1;
             { Get the current screen number }
              The_X_Screen := DefaultScreen( The_X_Display );
             { Get Screen dimensions }
              X_Screen_Width := DisplayWidth( The_X_Display, The_X_Screen );
              X_Screen_Height := DisplayHeight( The_X_Display, The_X_Screen );
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main

    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'LnXStart starting' );
   {$EndIf}
   { Initiialize the variables and system }
    Initialize;
   {$IfDef PTrace}
    WriteOut( 'LnXStart started' );
   {$EndIf}
  End.


