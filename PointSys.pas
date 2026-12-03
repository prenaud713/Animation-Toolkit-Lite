(*****************************************************************************

  Pointer System
    Unit version 2.00

  This unit contains an interface for the use of the systems pointer device.
    The standard system pointer device is accessed through the operating
    system and the device driver.

  Purpose:
    To make adding the pointer to any program easier.

  How it works:
    The unit handles the pointer operations, or the program can call the
      procedures directly.
    In GUI mode, the pointer data is retreived from the ScrnBufC unit.

  Features:
    This pointer interface is designed to gather input from mice,
      trackballs and light pens.

  Limitations:
    The system service is assumed to interlink with the standard basic
      input output system pointer device link.
    To avoid messing the screen up, the pointer should first be turned off
      while writing to the screen, then should be turned back on.
    This unit does not compile under Turbo Pascal version 4.0

  Notes:
    SVGAlib version remains unfinished due to the unavailability of the
      library for Linux64
    OS/2 support for the scroll wheel translates its movement into keyboard
      keystrokes instead of using the pointer interface!

  Versions
    1.00 - Unit derived from PointInt unit.
    1.10 - Updated unit to include support for mouse in Linux.
    1.11 - Updated code for tracing.
    1.12 - Minor updates of unneeded code.
    1.13 - Minor update to reduce code size.
    2.00 - Restructuring and added scroll wheel support.

  Authors:
    Paul Renaud - 2023-2024, 2015-2021, 2003, 1998-2000.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 5+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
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

Unit PointSys;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlays }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { Amount of hundredths of a second in which to register a double click. }
      Time_Delay: Word = 75;

     { Used to simulate the delay time for a keystroke from the keyboard. }
      Wait_Time: Word = 150;

    Type
     {$IfDef Delphi}
      Integer = SmallInt;
     {$EndIf}

     { This is the basic data return record. }
      Pointer_Data_Type = packed Record
                            X,
                            Y: Word;
                            HWheel,
                            VWheel: Integer; {new}
                            Row,
                            Column: Byte;
                            Button1,
                            Button2,
                            Button3,
                            Button4,
                            Button5: Boolean;
                          End;

    Var
     { These values determine the last location of the cursor. }
      Last_Row,
      Last_Column: Byte;

     { This flag is set to true only if the pointer was detected. }
      Find_Pointer: Boolean;

(***************************************

  Procedure:  Read position and buttons.

    This procedure reads the values of
    the pointer's X and Y screen
    coordinates and the buttons using
    the pointer device driver interface.

***************************************)

    Procedure Read_Position_And_Buttons( Var X, Y: Word; Var Button1, Button2, Button3: Boolean );

(***************************************

  Procedure:  Display pointer.

    This procedure puts the pointer on
    the screen.

***************************************)

    Procedure Display_Pointer;

(***************************************

  Procedure:  Hide pointer.

    This procedure removes the graphical
    pointer from the screen.

***************************************)

    Procedure Hide_Pointer;

(***************************************

  Procedure:  Set for pointer.

    This procedure sets up the system
    for the pointer.

***************************************)

    Procedure Set_For_Pointer;

(***************************************

  Function:  Reset pointer.

    This function performs a pointer
    reset.  It returns true if every-
    thing is fine, otherwise false.

***************************************)

    Function Reset_Pointer: Boolean;

(***************************************

  Function:  Check for pointer.

    This function returns true if the pointer is
    detected.  It works much quicker than using
    Reset_Pointer.

***************************************)

    Function Check_For_Pointer: Boolean;

(***************************************

  Procedure:  Read the pointer.

    This procedure reads the status of
    the pointer and returns the results
    in the supplied data structures.  X
    and Y return the value of the
    pointer in screen pixels while Row
    and Column returns the location in
    terms of cursor coordinates.

***************************************)

    Procedure Read_Pointer( Var Data: Pointer_Data_Type );

{----------------------------------------------------------------------------}


  Implementation

(*****************************************************************************

    Useful Information:

      For DOS, The pointer device driver is accessed through interrupt 33h.
        Initialize the pointer - set AX to 0, returns AX <> 0 if successful.
        Turn the pointer on - set AX to 1
        Turn the pointer off - set AX to 2
        Get the pointer position - set AX to 3, returns CX with horizontal
                                   position, DX with the vertical position,
                                   and the buttons in BX
        Move the pointer - set AX to 4, CX to horizontal position, DX to
                           vertical position
        Redefine the cursor - set Ax to 9, BX,CX define the hotspot, ES:DX
                              points to bitmapped data of 64 bytes in length.
                              The first 32 bytes define the mask  ( the cursor
                              is a 16x16 bit map )

*****************************************************************************)

   { Generates tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch uses the SVGAlib library }
    {$UnDef SVGALib}
    {$Define noSVGALib} {Untested}

   { Generates additional debugging code }
    {$Define ErrorDialog}

    Uses
     {$IfDef MSDOS}
      DOS,
     {$EndIf}
      ECodes,
     {$IfDef OS2}
      OS2Supp,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef WindowsAll}
      ScrnBufC,
     {$IfDef SpeedPascal}
      WinCon,
      WinBase,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$EndIf} {Win}
     {$IfDef Linux}
      LnXStart,
      ScrnBufC,
     {$IfDef SVGAlib}
     {$IfDef FreePascal}
      SVGALib,
      VGAMouse,
     {$Else}
      LnxVGA,
     {$EndIf} {FP}
     {$Else}
      LinuxAPI,
      Linux,
     {$IfDef FreePascal}
      BaseUnix,
     {$EndIf} {FP}
     {$EndIf} {SVGAlib}
     {$EndIf} {Linux}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Semaphor;

   Const
     {$IfDef WindowsAll}
     {$IfNDef SpeedPascal}
      Mouse_Event = _Mouse_Event;
     {$EndIf} {SP}
      Mouse_Wheeled = 4;
      Mouse_Hwheeled = 8;
     {$EndIf} {Win}

     { This variable determines if we're in a GUI or console mode }
     {$IfDef BeOS}
      ApplicationType: Byte = 1;
     {$Else}
     {$IfDef Linux}
     {$IfDef SVGAlib}
{Unfinished.}
     {$Else}
     { This defines how many file tries to attempt }
      Max_Tries = 100;
     { These are the standard names through which the mouse interface is usually accessed }
      Max_Names = 6;
      Name_Array: packed array[ 0 .. Max_Names ] of PChar =
                  ( '/dev/mice' + #0,
                    '/dev/mouse' + #0,
                    '/dev/mouse0' + #0,
                    '/dev/input/mice' + #0,
                    '/dev/input/mouse0' + #0,
                    '/dev/input/mouse1' + #0,
                    '/dev/input/mouse2' + #0 );
      Left_Button_Offset = 1;
      Right_Button_Offset = 2;
      Middle_Button_Offset = 4;
     {$IfDef VirtualPascal}
     { Read mode }
      O_NonBlock = O_NDelay;
     {$EndIf} {VP}
     {$EndIf} {SVGALib}
     {$Else}
     {$IfDef MSDOS}
      ApplicationType: Byte = 0;
     {$Else}
     {$IfDef WindowsAll}
      ApplicationType: Byte = 1;
     {$Else}
     {$IfNDef OS2}
      ApplicationType = ?;
     {$EndIf} {OS/2}
     {$EndIf} {Win}
     {$EndIf} {MSDOS}
     {$EndIf} {Lnx}
     {$EndIf} {BeOS}

     { Used for clipping a word to a byte size value }
      Clip_Value = 254;

    Type
     {$IfDef MSDOS}
      Pointer_Procedure_Type = Procedure( Var Pointer_Data: Pointer_Data_Type );
     {$EndIf}

     {$IfDef VirtualPascal}
     {$IfDef Windows32}
      Input_Record = TInputRecord;
      LongWord = DWord;
     {$EndIf} {Win}
     {$EndIf} {VP}

     {$IfDef Linux}
     { Mouse input structure - DO NOT CHANGE! }
      Mouse_Input_Type = packed Record
                           Buttons: Byte;
                           X_Change,
                           Y_Change: ShortInt;
                           Extra: Byte;
                         End;
     {$EndIf} {Lnx}
      Stuff_Type = Integer;

    Var
     { Holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef MSDOS}
      Internal_Read_Pointer: Pointer_Procedure_Type;
     {$EndIf}

     {$IfDef WindowsAll}
     {$IfDef Windows32}
      Input_Handle: LongWord;
     {$EndIf} {Win32}
     {$IfDef Windows64}
      Input_Handle: Int64;
     {$EndIf} {Win64}
     {$EndIf} {Win}

     {$IfDef Linux}
     {$IfDef SVGAlib}
{Unfinished.}
     {$Else}
      Pointer_Handle: LongInt;
     {$EndIf} {SVGAlib}
     {$EndIf} {Lnx}

     { Holds a pointer to the unit data }
      Unit_Data: Pointer_Data_Type;

     { Used for the internal semaphore }
      Unit_Semaphore: Semaphore_Type;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read console.

    This procedure reads the pointer
    information from the from the .

***************************************)

    Procedure Read_Console( Var Data: Pointer_Data_Type );
      Const
        Title = 'Read_Console';
      Var
        Hold,
        Tries,
        My_Result: LongInt;
       {$IfDef Linux}
        Pt_Event: Mouse_Input_Type;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
       { Set limit to amount of tries }
        Tries := Max_Tries;
        Repeat
         { Perform device read }
         {$IfDef VirtualPascal}
          My_Result := LnxRead( Pointer_Handle, Pt_Event, SizeOf( Pt_Event ) );
         {$Else}
         {$IfDef FreePascal}
          My_Result := FPRead( Pointer_Handle, Pt_Event, SizeOf( Pt_Event ) );
         {$Else}
          My_Result := FD_Read( Pointer_Handle, Pt_Event, SizeOf( Pt_Event ) );
         {$EndIf} {FP}
         {$EndIf} {VP}
         { Check for error }
          If My_Result > 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': FD_Read successful, bytes returned is', My_Result );
                TWriteLnInt( Trace_File, Title + ': Buttons returned', Pt_Event.Buttons );
                TWriteLnInt( Trace_File, Title + ': X_Change is', Pt_Event.X_Change );
                TWriteLnInt( Trace_File, Title + ': Y_Change is', Pt_Event.Y_Change );
               {$EndIf}
               { Retrieve button's status }
                Data.Button1 := ( Pt_Event.Buttons and Left_Button_Offset ) <> 0;
                Data.Button2 := ( Pt_Event.Buttons and Right_Button_Offset ) <> 0;
                Data.Button3 := ( Pt_Event.Buttons and Middle_Button_Offset ) <> 0;
               { Calculate pointer location }
                Hold := Data.X + Pt_Event.X_Change;
                If Hold < 0
                  then
                    Data.X := 0
                  else
                    Data.X := Hold;
                Hold := Data.Y - Pt_Event.Y_Change;
                If Hold < 0
                  then
                    Data.Y := 0
                  else
                    Data.Y := Hold;
{New}
                Data.HWheel := 0; {Unfinished}
                Data.VWheel := 0; {Unfinished}
                If My_Result > 3
                  then
                    Begin
                     { We got extra data, probally the scroll wheel info }
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Extra is ', Pt_Event.Extra );
                     {$EndIf}
                    End;
{New}

               {$IfDef Trace}
                TWriteLnBoolean( Trace_File, Title + '--- Button 1 is', Data.Button1 );
                TWriteLnBoolean( Trace_File, Title + '--- Button 2 is', Data.Button2 );
                TWriteLnBoolean( Trace_File, Title + '--- Button 3 is', Data.Button3 );
                TWriteLnInt( Trace_File, Title + 'X is', Data.X );
                TWriteLnInt( Trace_File, Title + 'Y is', Data.Y );
               {$EndIf}
                My_Result := 0;
              End;
          Dec( Tries );
        Until ( My_Result <> 0 ) or ( My_Result = -1 ) or ( Tries < 0 );
       { Check the error }
        If My_Result = -1
          then
            Begin
             {$IfDef FreePascal}
              My_Result := ErrNo;
             {$Else}
              My_Result := Get_ErrNo;
             {$EndIf}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': FD_Read error, returned value', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal read.

    This procedure reads the pointer in
    mouse mode or gets the information
    from the ScrnBufC unit in GUI mode
    for windows.

***************************************)

    Procedure Internal_Read( Var Data: Pointer_Data_Type );

     (* This sub-procedure reads the console pointer values *)
      Procedure Get_Console;
        Const
          Title = 'Interal_Read.Get_Console';
        Var
         {$IfDef Linux}
         {$IfDef SVGALib}
          Buttons: LongInt;
         {$EndIf} {SVGAlib}
         {$EndIf} {Lnx}
         {$IfDef WindowsAll}
          Count,
          Number,
          Number_Of_Console_Events: LongWord;
          Info: Input_Record;
         {$EndIf} {Win}
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}

         {$IfDef Linux}
         {$IfDef SVGAlib}
{Untested alpha code}
          My_Result := Mouse_Update;
          Data.X := Mouse_GetX;
          Data.Y := Mouse_GetY;
          Buttons := Mouse_GetButton;
          Data.Button1 := ( Buttons and Mouse_LeftButton ) <> 0;
          Data.Button2 := ( Buttons and Mouse_RightButton ) <> 0;
          Data.Button3 := ( Buttons and Mouse_MiddleButton ) <> 0;
          Data.Button4 := ( Buttons and Mouse_FourthButton ) <> 0;
          Data.Button5 := ( Buttons and Mouse_FifthButton ) <> 0;
{new}
          Data.HWheel := 0; {Unfinished}
          Data.VWheel := 0; {Unfinished}
{new}
         {$Else}
          If Pointer_Handle <> 0
            then
              Read_Console( Data );
         {$EndIf} {SVGAlib}
         {$EndIf} {Lnx}

         {$IfDef WindowsAll}
         { Determine number of events to process }
          Number_Of_Console_Events := 0;
          If not GetNumberOfConsoleInputEvents( Input_Handle, Number_Of_Console_Events )
            then
              Begin
                My_Result := GetLastError;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GetNumberOfConsoleInputEvents error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'PointSys.' + Title + ': GetNumberOfConsoleInputEvents error', My_Result );
               {$EndIf}
                Exit;
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + '--- Number of console events is', Number_Of_Console_Events );
         {$EndIf}
         { Initialize wheel values }
          Data.HWheel := 0;
          Data.VWheel := 0;
          For Count := 1 to Number_Of_Console_Events do
            Begin
              If not ReadConsoleInput( Input_Handle, Info, 1, Number )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': ReadConsoleInput error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Severe_Error_Dialog( 'PointSys.' + Title + ': ReadConsoleInput error', My_Result );
                   {$EndIf}
                    Halt( My_Result );
                  End;
              If Number <> 1
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': ReadConsoleInput number error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Severe_Error_Dialog( 'PointSys.' + Title + ': ReadConsoleInput number error', Range_Check_Error );
                   {$EndIf}
                    Halt( Range_Check_Error );
                  End;
              If Info.EventType = Mouse_Event
                then
                  Begin
                   {$IfDef VirtualPascal}
                    If Info.MouseEvent.dwEventFlags = 0
                      then
                        With Info.MouseEvent do
                          Begin
                           { Mouse button was pressed/released }
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Button pressed' );
                           {$EndIf}
                            Data.Button1 := ( dwButtonState and 1 ) <> 0;
                            Data.Button2 := ( dwButtonState and 2 ) <> 0;
                            Data.Button3 := ( dwButtonState and 4 ) <> 0;
                            Data.Button4 := ( dwButtonState and 8 ) <> 0;
                            Data.Button5 := ( dwButtonState and 16 ) <> 0;
                          End;
                    If ( Info.MouseEvent.dwEventFlags and Mouse_Moved ) = Mouse_Moved
                      then
                        With Info.MouseEvent do
                          Begin
                           { Mouse was moved }
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Location altered' );
                           {$EndIf}
                            Data.X := dwMousePosition.X;
                            Data.Y := dwMousePosition.Y;
                           { Also get the button states }
                            Data.Button1 := ( dwButtonState and 1 ) <> 0;
                            Data.Button2 := ( dwButtonState and 2 ) <> 0;
                            Data.Button3 := ( dwButtonState and 4 ) <> 0;
                            Data.Button4 := ( dwButtonState and 8 ) <> 0;
                            Data.Button5 := ( dwButtonState and 16 ) <> 0;
                          End;
                    If ( Info.MouseEvent.dwEventFlags and Double_Click ) = Double_Click
                      then
                        Begin
                         { Mouse was double clicked }
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Double click detected' );
                         {$EndIf}
                        End;
                    If ( Info.MouseEvent.dwEventFlags and Mouse_HWheeled ) = Mouse_HWheeled
                      then
                        Begin
                         { Mouse horizontal wheel was rotated }
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Horizontal wheel altered ',
                                       Info.MouseEvent.dwButtonState );
                         {$EndIf}
                          If Info.MouseEvent.dwButtonState > 0
                            then
                              Inc( Data.HWheel ) { rotated right }
                            else
                              Dec( Data.HWheel ); { rotated left }
                        End;
                    If ( Info.MouseEvent.dwEventFlags and Mouse_Wheeled ) = Mouse_Wheeled
                      then
                        Begin
                         { Mouse vertical wheel was rotated }
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Vertical wheel altered ',
                                       Info.MouseEvent.dwButtonState );
                         {$EndIf}
                          If Info.MouseEvent.dwButtonState > 0
                            then
                              Inc( Data.VWheel ) { rotated forward }
                            else
                              Dec( Data.VWheel ); { rotated backwards }
                        End;
                   {$Else}
                    If Info.Event.MouseEvent.dwEventFlags = 0
                      then
                        With Info.Event.MouseEvent do
                          Begin
                           { Mouse button was pressed/released }
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Button pressed' );
                           {$EndIf}
                            Data.Button1 := ( dwButtonState and 1 ) <> 0;
                            Data.Button2 := ( dwButtonState and 2 ) <> 0;
                            Data.Button3 := ( dwButtonState and 4 ) <> 0;
                            Data.Button4 := ( dwButtonState and 8 ) <> 0;
                            Data.Button5 := ( dwButtonState and 16 ) <> 0;
                          End;
                    If ( Info.Event.MouseEvent.dwEventFlags and Mouse_Moved ) = Mouse_Moved
                      then
                        With Info.Event.MouseEvent do
                          Begin
                           { Mouse was moved }
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Location altered' );
                           {$EndIf}
                            Data.X := dwMousePosition.X;
                            Data.Y := dwMousePosition.Y;
                           { Also get the button states }
                            Data.Button1 := ( dwButtonState and 1 ) <> 0;
                            Data.Button2 := ( dwButtonState and 2 ) <> 0;
                            Data.Button3 := ( dwButtonState and 4 ) <> 0;
                            Data.Button4 := ( dwButtonState and 8 ) <> 0;
                            Data.Button5 := ( dwButtonState and 16 ) <> 0;
                          End;
                    If ( Info.Event.MouseEvent.dwEventFlags and Double_Click ) = Double_Click
                      then
                        Begin
                         { Mouse was double clicked }
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Double click detected' );
                         {$EndIf}
                        End;
                    If ( Info.Event.MouseEvent.dwEventFlags and Mouse_HWheeled ) = Mouse_HWheeled
                      then
                        Begin
                         { Mouse horizontal wheel was rotated }
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Horizontal wheel altered ',
                                       Info.Event.MouseEvent.dwButtonState );
                         {$EndIf}
                          If Info.Event.MouseEvent.dwButtonState > 0
                            then
                              Inc( Data.HWheel ) { rotated right }
                            else
                              Dec( Data.HWheel ); { rotated left }
                        End;
                    If ( Info.Event.MouseEvent.dwEventFlags and Mouse_Wheeled ) = Mouse_Wheeled
                      then
                        Begin
                         { Mouse vertical wheel was rotated }
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Vertical wheel altered ',
                                       Info.Event.MouseEvent.dwButtonState );
                         {$EndIf}
                          If Info.Event.MouseEvent.dwButtonState > 0
                            then
                              Inc( Data.VWheel ) { rotated forward }
                            else
                              Dec( Data.VWheel ); { rotated backwards }
                        End;
                   {$EndIf} {VP}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Non mouse event, putting back in queue' );
                    Case Info.EventType of
                      Key_Event:
                        TWriteLn( Trace_File, Title + ': Event was Key_Event' );
                      Mouse_Event:
                        TWriteLn( Trace_File, Title + ': Event was Mouse_Event' );
                      Window_Buffer_Size_Event:
                        TWriteLn( Trace_File, Title + ': Event was Window_Buffer_Size_Event' );
                      Menu_Event:
                        TWriteLn( Trace_File, Title + ': Event was Menu_Event' );
                      Focus_Event:
                        TWriteLn( Trace_File, Title + ': Event was Focus_Event' );
                      else
                        TWriteLnInt( Trace_File, Title + ': Event was unknown: ', Info.EventType );
                    End; {case}
                   {$EndIf}
                    If not WriteConsoleInput( Input_Handle, Info, 1, Number )
                      then
                        Begin
                          My_Result := GetLastError;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': WriteConsoleInput error ', My_Result );
                         {$EndIf}
                          Halt( My_Result );
                        End;
                    If Number <> 1
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': WriteConsoleInput number error ' );
                         {$EndIf}
                          Halt( Range_Check_Error );
                        End;
                  End;
            End;
         {$EndIf} {Win}

         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Internal_Read';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case ApplicationType of
          0:
            Get_Console;
          1:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '--- ApplicationType is 1: graphical interface' );
             {$EndIf}
             {$IfDef Linux}
              With Data do
                Get_Pointer_Information( X, Y, Button1, Button3, Button2, HWheel, VWheel );
             {$EndIf}
             {$IfDef WindowsAll}
              With Data do
                Get_Pointer_Information( X, Y, Button1, Button3, Button2, HWheel, VWheel );
             {$EndIf}
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ApplicationType out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PointSys.' + Title + ': ApplicationType out of range', Range_Check_Error );
             {$EndIf}
            End;
        End; {case}
       {$IfDef Linux}
       { Since a program can be both types, we can change the type here }
        If Mouse_Change
          then
            ApplicationType := 1
          else
            ApplicationType := 0;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{Revised}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read buttons.

    This procedure reads the button
    values using the standard pointer
    interface.

***************************************)

    Procedure Read_Buttons( Var Button1, Button2, Button3: Boolean );
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Buttons starting' );
       {$EndIf}
       {$IfDef Linux}
        Internal_Read( Unit_Data );
        Button1 := Unit_Data.Button1;
        Button2 := Unit_Data.Button3;
        Button3 := Unit_Data.Button2;
       {$Else}
       {$IfDef OS2}
        Case Mouse_Buttons of
          1, 2:
            Mouse_Poll_Queue( Unit_Data.Y, Unit_Data.X, Button1, Button2, Button3 );
          3:
            Mouse_Poll_Queue( Unit_Data.Y, Unit_Data.X, Button1, Button3, Button2 );
        End; {Case}
       {$Else}
       {$IfDef MSDOS}
        The_Registers.AX := 3;
        Intr( $33, The_Registers );
        Button1 := ( The_Registers.BX and 1 ) <> 0;
        Button2 := ( The_Registers.BX and 2 ) <> 0;
        Button3 := False;
       {$Else}
       {$IfDef WindowsAll}
        Internal_Read( Unit_Data );
        Button1 := Unit_Data.Button1;
        Button2 := Unit_Data.Button3;
        Button3 := Unit_Data.Button2;
       {$Else}
        Unfinished.
       {$EndIf} {Win}
       {$EndIf} {MSDOS}
       {$EndIf} {OS/2 }
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Buttons finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure: Read position and buttons.

    As previously defined.

***************************************)

    Procedure Read_Position_And_Buttons( Var X, Y: Word; Var Button1, Button2, Button3: Boolean );
      Const
        Title = 'Read_Position_And_Buttons';
      Var
        My_Result: Integer_Type;
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Request the semaphore }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       {$IfDef Linux}
        Internal_Read( Unit_Data );
        X := Unit_Data.X;
        Y := Unit_Data.Y;
        Button1 := Unit_Data.Button1;
        Button2 := Unit_Data.Button3;
        Button3 := Unit_Data.Button2;
       {$Else}
       {$IfDef OS2}
        Case Mouse_Buttons of
          1, 2:
            Mouse_Poll_Queue( Y, X, Button1, Button2, Button3 );
          3:
            Mouse_Poll_Queue( Y, X, Button1, Button3, Button2 );
        End; {Case}
       {$Else}
       {$IfDef MSDOS}
        The_Registers.AX := 3;
        Intr( $33, The_Registers );
        X := The_Registers.CX;
        Y := The_Registers.DX;
        Button1 := ( The_Registers.BX and 1 ) <> 0;
        Button2 := ( The_Registers.BX and 2 ) <> 0;
        Button3 := False;
       {$Else}
       {$IfDef WindowsAll}
        Internal_Read( Unit_Data );
        X := Unit_Data.X;
        Y := Unit_Data.Y;
        Button1 := Unit_Data.Button1;
        Button2 := Unit_Data.Button3;
        Button3 := Unit_Data.Button2;
       {$Else}
        Unfinished.
       {$EndIf} {Win}
       {$EndIf} {MSDOS}
       {$EndIf} {OS/2}
       {$EndIf} {Lnx}
       { Release the semaphore }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Display pointer.

    As previously defined.

***************************************)

    Procedure Display_Pointer;
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Display_Pointer starting' );
       {$EndIf}
       {$IfDef OS2}
        Mouse_Display_Pointer;
       {$EndIf}
       {$IfDef MSDOS}
        The_Registers.AX := 1;
        Intr( $33, The_Registers );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Display_Pointer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Hide pointer.

    As previously defined.

***************************************)

    Procedure Hide_Pointer;
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Hide_Pointer starting' );
       {$EndIf}
       {$IfDef OS2}
        Mouse_Hide_Pointer;
       {$EndIf}
       {$IfDef MSDOS}
        The_Registers.AX := 2;
        Intr( $33, The_Registers );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Hide_Pointer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Ver50} {$F+} {$EndIf}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read pointer short.

    This procedure reads the pointer
    from the system using the short
    method.  In certain video modes, the
    values for Y are returned in a byte
    instead of a word.

***************************************)

    Procedure Read_Pointer_Short( Var Pointer_Data: Pointer_Data_Type );
     {$IfDef MSDOS}
     {$IfNDef Ver50} Far; {$EndIf}
      Var
        The_Registers: Registers;
      Begin
        With The_Registers, Pointer_Data do
          Begin
           { Use the BIOS to read the position. }
            Ah := $04;
            Intr( $10, The_Registers );
            Row := Dh;
            Column := Dl;
            Y := Ch;
            X := Bx;
            Read_Buttons( Button1, Button2, Button3 );
          End;
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Pointer_Short error should not be called' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read pointer long.

    This procedure reads the pointer
    from the system using the long
    method.  In certain video modes, the
    values for Y are returned in a word
    instead of a byte.

***************************************)

    Procedure Read_Pointer_Long( Var Pointer_Data: Pointer_Data_Type );
     {$IfDef MSDOS}
     {$IfNDef Ver50} Far; {$EndIf}
      Var
        The_Registers: Registers;
      Begin
        With The_Registers, Pointer_Data do
          Begin
           { Use the BIOS to read the position. }
            Ah := $04;
            Intr( $10, The_Registers );
            Row := Dh;
            Column := Dl;
            Y := Cx;
            X := Bx;
            Read_Buttons( Button1, Button2, Button3 );
          End;
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Pointer_Long error should not be called' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set for pointer.

    As previously defined.

***************************************)

    Procedure Set_for_Pointer;
      Const
        Title = 'Set_for_Pointer';
      Var
       {$IfDef WindowsAll}
        Console_Mode: LongWord;
       {$EndIf}
       {$IfDef Linux}
       {$IfDef SVGAlib}
        Buttons: LongInt;
       {$Else}
        Indexer,
        Display_Result: LongInt;
       {$EndIf} {SVGALib}
       {$EndIf} {Lnx}
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Request the semaphore }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       { Pre-initialize entire structure }
        FillChar( Unit_Data, SizeOf( Unit_Data ), #0 );
       {$IfDef Linux}
       {$IfDef SVGAlib}
        My_Result := Mouse_Update;
        Unit_Data.X := Mouse_GetX;
        Unit_Data.Y := Mouse_GetY;
        Buttons := Mouse_GetButton;
        Unit_Data.Button1 := ( Buttons and Mouse_LeftButton ) <> 0;
        Unit_Data.Button2 := ( Buttons and Mouse_RightButton ) <> 0;
        Unit_Data.Button3 := ( Buttons and Mouse_MiddleButton ) <> 0;
        Unit_Data.Button4 := ( Buttons and Mouse_FourthButton ) <> 0;
        Unit_Data.Button5 := ( Buttons and Mouse_FifthButton ) <> 0;
{new}
        Unit_Data.HWheel := 0;
        Unit_Data.VWheel := 0;
{new}
       {$Else}
{altered}
       { Attempt to open input device }
        Indexer := 0;
        Repeat
         {$IfDef VirtualPascal}
          My_Result := LnxOpen( Name_Array[ Indexer ], O_RdOnly or O_NonBlock, 0 );
         {$Else}
         {$IfDef FreePascal}
          My_Result := FPOpen( Name_Array[ Indexer ], O_RdOnly or O_NonBlock, 0 );
         {$Else}
          My_Result := FD_Open( Name_Array[ Indexer ], O_RdOnly or O_NonBlock, 0 );
         {$EndIf} {FP}
         {$EndIf} {VP}
         {$IfDef Trace}
          If My_Result = -1
            then
              Begin
               {$IfDef FreePascal}
                Display_Result := ErrNo;
               {$Else}
                Display_Result := Get_ErrNo;
               {$EndIf}
                TWriteLnInt( Trace_File, Title + ': Open failed, result is', Display_Result );
              End;
         {$EndIf} {trace}
          Inc( Indexer );
        Until ( My_Result <> -1 ) or ( Indexer > Max_Names );
{altered}
        If My_Result <> -1
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Open successful, returned value is', My_Result );
             {$EndIf}
              Pointer_Handle := My_Result;
             { Read the data }
              Read_Console( Unit_Data );
            End;
       {$EndIf} {SVGAlib}
       {$Else}
       {$IfDef MSDOS}
       { Use the BIOS to get the Video Mode. }
        The_Registers.Ah := $0F;
        Intr( $10, The_Registers );
        Case The_Registers.Al of
          0 .. 8,
          13 .. 19:
            Internal_Read_Pointer := Read_Pointer_Short;
          else
            Internal_Read_Pointer := Read_Pointer_Long;
        End; {Case}
       {$EndIf} {MSDOS}
       {$IfDef WindowsAll}
        Case ApplicationType of
          0: { Console mode }
            Begin
             { Get an input handle for windows }
              Input_Handle := GetStdHandle( Std_Input_Handle );
             { Find the input method }
              If not GetConsoleMode( Input_Handle, Console_Mode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': GetConsoleMode error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PointSys.' + Title + ': GetConsoleMode error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set the input method to get mouse input too }
              Console_Mode := Console_Mode or Enable_Mouse_Input;
             { And reset the input method }
              If not SetConsoleMode( Input_Handle, Console_Mode )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SetConsoleMode error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PointSys.' + Title + ': SetConsoleMode error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
            End;
          1:
            Begin
             { GUI mode }
            End;
          else
            Begin
             { We're in uncharted territory }
             {$IfDef Trace}
              TWriteLn( Trace_File, 'PointSys.' + Title + ': ApplicationType out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PointSys.' + Title + ': ApplicationType out of range', Range_Check_Error );
             {$EndIf}
            End;
        End; {case}
       {$EndIf} {Win}
       {$EndIf} {Lnx}
       { Release the semaphore }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Reset pointer.

    As previously defined.

***************************************)

    Function Reset_Pointer: Boolean;
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reset_Pointer starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Use the device interface to reset the pointer. }
        The_Registers.AX := 0;
        Intr( $33, The_Registers );
        Reset_Pointer := The_Registers.AX <> 0;
       {$Else}
        Reset_Pointer := True;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reset_Pointer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Check for pointer.

    As previously defined.

***************************************)

    Function Check_For_Pointer: Boolean;
      Const
        Title = 'Check_For_Pointer';
      Var
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$EndIf}
       {$IfDef WindowsAll}
        Number_Of_Buttons: LongWord;
       {$EndIf} {windowsAll}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Check_For_Pointer := False;
       {$IfDef Linux}
       {$IfDef SVGAlib}
        My_Result := Mouse_Update;
        Check_For_Pointer := True;
       {$Else}
        Case ApplicationType of
          0:
            Begin
             { Depends if we got the driver to respond }
              Check_For_Pointer := Pointer_Handle <> 0;
            End;
          1:
            Begin
             { We'll let the X-Window system handle it }
              Check_For_Pointer := True;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ApplicationType out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PointSys.' + Title + ': ApplicationType out of range', Range_Check_Error );
             {$EndIf}
            End;
        End; {Case}
       {$EndIf} {SVGAlib}
       {$Else}
       {$IfDef OS2}
        Check_For_Pointer := Mouse_Available;
       {$Else}
       {$IfDef MSDOS}
       { Use the device interface to read the position. }
        The_Registers.AX := 3;
        The_Registers.CX := $FFFF;
        The_Registers.DX := $FFFF;
        Intr( $33, The_Registers );
        Check_For_Pointer := ( The_Registers.CX <> $FFFF ) or ( The_Registers.DX <> $FFFF );
       {$Else}
       {$IfDef WindowsAll}
        Case ApplicationType of
          0:
            Begin
              If GetNumberOfConsoleMouseButtons( Number_Of_Buttons )
                then
                  Check_For_Pointer := Number_Of_Buttons > 0
                else
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': GetNumberOfConsoleMouseButtons error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PointSys.' + Title + ': GetNumberOfConsoleMouseButtons error', My_Result );
                   {$EndIf}
                  End;
            End;
          1:
            Begin
             { Let the GUI handle it }
              Check_For_Pointer := True;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ApplicationType out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PointSys.' + Title + ': ApplicationType out of range', Range_Check_Error );
             {$EndIf}
            End;
        End; {case}
       {$Else}
        Unfinished.
       {$EndIf} {Win}
       {$EndIf} {MSDOS}
       {$EndIf} {OS/2}
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read pointer.

    As previously defined.

***************************************)

    Procedure Read_Pointer( Var Data: Pointer_Data_Type );
      Const
        Title = 'Read_Pointer';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Request the semaphore }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       { Pre-initialize structure }
        FillChar( Data, SizeOf( Data ), #0 );
       {$IfDef Linux}
        Internal_Read( Unit_Data );
        Data := Unit_Data;
        If Data.Y < Clip_Value
          then
            Data.Row := Data.Y
          else
            Data.Row := Clip_Value;
        If Data.X < Clip_Value
          then
            Data.Column := Data.X
          else
            Data.Column := Clip_Value;
       {$Else}
       {$IfDef OS2}
        Mouse_Poll_Queue( Data.Y, Data.X, Data.Button1, Data.Button2, Data.Button3 );
        If Data.Y < Clip_Value
          then
            Data.Row := Data.Y
          else
            Data.Row := Clip_Value;
        If Data.X < Clip_Value
          then
            Data.Column := Data.X
          else
            Data.Column := Clip_Value;
       {$Else}
       {$IfDef MSDOS}
        Internal_Read_Pointer( Data );
       {$Else}
       {$IfDef WindowsAll}
        Internal_Read( Unit_Data );
        Data := Unit_Data;
        If Data.Y < Clip_Value
          then
            Data.Row := Data.Y
          else
            Data.Row := Clip_Value;
        If Data.X < Clip_Value
          then
            Data.Column := Data.X
          else
            Data.Column := Clip_Value;
       {$Else}
        Unfinished.
       {$EndIf} {Win}
       {$EndIf} {MSDOS}
       {$EndIf} {OS/2}
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- X is', Data.X );
        TWriteLnInt( Trace_File, Title + '--- Y is', Data.Y );
        TWriteLnBoolean( Trace_File, Title + '--- Button1 is', Data.Button1 );
        TWriteLnBoolean( Trace_File, Title + '--- Button2 is', Data.Button2 );
        TWriteLnBoolean( Trace_File, Title + '--- Button3 is', Data.Button3 );
        TWriteLnBoolean( Trace_File, Title + '--- Button4 is', Data.Button4 );
        TWriteLnBoolean( Trace_File, Title + '--- Button5 is', Data.Button5 );
        TWriteLnInt( Trace_File, Title + '--- Vertical Scroll wheel is ', Data.VWheel );
        TWriteLnInt( Trace_File, Title + '--- Horizontal Scroll wheel is ', Data.HWheel );
       {$EndIf}
       { Release the semaphore }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf} {Trace}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure destroys the unit
    semaphore and closes the pointer
    system if needed.

***************************************)

   {$F+} {DO NOT CHANGE!}
    Procedure Uninitialize;
      Var
        My_Result: Integer_Type;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'PointSys.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { End use of the semaphore }
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;

       {$IfDef Linux}
       {$IfDef SVGAlib}
{Unfinished.}
       {$Else}
        If Pointer_Handle <> 0
          then
            Begin
             { Attempt to close input device }
             {$IfDef VirtualPascal}
              My_Result := LnxClose( Pointer_Handle );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPClose( Pointer_Handle );
             {$Else}
              My_Result := Close( Pointer_Handle );
             {$EndIf} {FP}
             {$EndIf} {VP}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, '--- LnxClose result is', My_Result );
             {$EndIf}
            End;
       {$EndIf} {SVGAlib}
       {$EndIf} {Lnx}

       {$IfDef Trace}
        TDoneInt( Trace_File, 'Uninitialize finished, result is', My_Result );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'PointSys.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This program initializes the pointer
    system.

***************************************)

    Procedure Initialize;
      Var
       {$IfDef WindowsAll}
        NumberOfButtons: LongWord;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
        Unit_Data.X := 0;
        Unit_Data.Y := 0;
        Unit_Data.Button1 := False;
        Unit_Data.Button2 := False;
        Unit_Data.Button3 := False;
        Unit_Data.Button4 := False;
        Unit_Data.Button5 := False;

       {$IfDef WindowsAll}
       {$IfDef FreePascal}
        If IsConsole
          then
            ApplicationType := 0
          else
            ApplicationType := 1;
       {$Else}
        If GetNumberOfConsoleMouseButtons( NumberOfButtons )
          then
            ApplicationType := 0
          else
            ApplicationType := 1;
       {$EndIf} {FP}
       {$EndIf} {Win}

       { Start up the unit semaphore }
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PointSys.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       { Put new exit procedure in the exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;

       {$IfDef Linux}
       {$IfDef SVGAlib}
        VGA_SetMouseSupport( 1 );
       {$Else}
        Pointer_Handle := 0;
        If SizeOf( Mouse_Input_Type ) <> 4
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Structure size error!', SizeOf( Mouse_Input_Type ) );
             {$EndIf}
            End;
       {$EndIf} {SVGAlib}
       {$EndIf} {Lnx}

       { Set up the pointer mechanism }
        Set_for_Pointer;
        Find_Pointer := Check_For_Pointer;
        If Find_Pointer
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize: Pointer found, setting up' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PointSys starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PointSys.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PointSys started' );
   {$EndIf}
  End.


