(*****************************************************************************

  Joy Stick Interface
    Unit version 1.01

  This unit contains an interface for the use of a joystick.

  Purpose:
    To make adding joystick support to a program easy.

  How it works:
    In DOS,
      the joystick interface can be accessed through the computer's BIOS.
    In Windows,
      the interface is called through the MMSystem DLL.
    In Linux,
      the interface is read directly through the drivers.
    In OS/2,
      Can't find any information on the interface.

  Features:
    None.

  Limitations:
    DOS:
      The BIOS service is not supported on the IBM-PC prior to 1-10-86 or the
        original PC/XT BIOS prior to 11-8-82.  In the event it is unsupported,
        this unit will not perform.
      DOS only has support for one Joystick.
      Using the BIOS restricts the unit to gathering only the first 4 buttons
        and only the first 4 axis on the controller.
    Linux:
      No limit on either axis or buttons, but we'll ignore any extra values.
      No reliable way to determine the POV as it's treated like another pair
        of Axis.
      The joysticks available can fluxuate during a program's run.  Currently
        the code only supports stable joysticks.
    OS/2:
      Unfinished.
    Windows:
      Limited to 6 axis on the controller and up to 32 buttons.

  Versions
    1.00 - Adopted from JoyStick unit in PPToolkit.
    1.01 - Change to code to reduce code size.

  Authors:
    Paul Renaud - 2021-2023, 2016-2019.

  Compilers:
    Turbo Pascal versions 4+
    Virtual Pascal versions 2.1
    Free Pascal versions 2.6+
    Delphi versions 4+
    Speed Pascal versions 1.5+

  Systems:
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows(32/64).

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

Unit JyStkInt;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

    Const
     { These are error codes returned by the system }
      Okay = 0;
      JoyStick_Not_Present = 100;

     { This defines the maximum number of supported buttons }
     {$IfDef MSDOS}
      Maximum_Buttons = 4;
     {$Else}
      Maximum_Buttons = 32;
     {$EndIf}

    Type
     { This defines the point-of-view possibilities }
      POV_Type = ( Center, Right, Up, Left, Down, UpLeft, UpRight, DownLeft, DownRight, Unknown );

     { This structure holds the returned controller data }
      Stick_Type = packed Record
                     X,
                     Y,
                     Z,
                     R,
                     U,
                     V: Integer_Type;
                     POV: POV_Type;
                     Buttons: packed Array[ 1 .. Maximum_Buttons ] of Boolean;
                     Total_Axis,
                     Total_Buttons: Word;
                   End;

(***************************************

  Function:  Get number of joysticks.

    This function returns the number of
    joysticks available.  If there isn't
    any, it will return zero.

***************************************)

  Function Get_Number_Of_JoySticks: Integer_Type;

(***************************************

  Function:  Read the joy stick.

    This function reads the status of
    the requested joystick and returns
    the results in the supplied data
    structures.
    It will automatically adjust the X,
    Y values that it reads in to make
    them integers.  A negative X value
    indicates that it was offset to the
    left while a positive value
    indicates it was offset to the
    right.
    Likewise, a negative Y values
    signifies up, while a positive Y
    value reflects down.
    Depending on Adjust, the values
    will take on a certain number of
    ranges having zero at the exact
    center.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Read_JoyStick( Number: Word; Var Data: Stick_Type ): Integer_Type;

(*************************************************

  Function:  Get the joystick specifications.

    This function returns the specifications of
    the joystick.  Particually the number of Axis
    it contains as well as the number of buttons.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Get_JoyStick_Specs( JoyStick_Number: Word; Var Number_Axis, Number_Buttons: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code }
    {$Undef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { This switch uses SVGAlib library }
    {$UnDef SVGAlib}
    {$Define noSVGAlib} {Untested}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef MSDOS}
      DOS,
      CRT,
     {$Else}
     {$IfDef OS2}
{Unfinished.}
     {$Else}
     {$IfDef Linux}
     {$IfDef SVGAlib}
      VGAJyStk,
     {$Else}
     {$IfDef SpeedPascal}
      LinuxAPI,
     {$Else}
      Linux,
     {$IfDef FreePascal}
      BaseUnix,
     {$EndIf} {FP}
     {$EndIf} {SP}
     {$EndIf} {SVGALib}
     {$IfDef VirtualPascal}
      LinuxAPI,
     {$EndIf} {VP}
     {$Else}
     {$IfDef WindowsAll}
      MMSystem,
     {$Else}
      Not yet supported.
     {$EndIf} {W-All}
     {$EndIf} {Linux}
     {$EndIf} {OS/2}
     {$EndIf} {MSDOS}
      Semaphor;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { This reduces the joystick's possible values and eliminates drift. }
     {$IfDef MSDOS}
      Adjust: Byte = 10;
     {$Else}
      Adjust: LongInt = 4000;
     {$EndIf}

     { This defines the maximum number of joysticks the unit will handle }
      Max_Joysticks = 4;

   {$IfDef Linux}
    Const
     { JoyStick event types }
      JS_Event_Button = $1;
      JS_Event_Axis = $2;
      Js_Event_Init = $80;
     {$IfDef VirtualPascal}
     { Read mode }
      O_NonBlock = O_NDelay;
     {$EndIf} {VP}
      JoyStick1_Name = '/dev/input/js0' + #0;
      JoyStick2_Name = '/dev/input/js1' + #0;
      JoyStick3_Name = '/dev/input/js2' + #0;
      JoyStick4_Name = '/dev/input/js3' + #0;
      JoyStick1_Alternative_Name = '/dev/js0' + #0;
      JoyStick2_Alternative_Name = '/dev/js1' + #0;
      JoyStick3_Alternative_Name = '/dev/js2' + #0;
      JoyStick4_Alternative_Name = '/dev/js3' + #0;

    Var
      JoyHandle: packed Array[ 0 .. Max_JoySticks ] of LongInt;

    Type
     { JoyStick event read structure }
      JS_Event_Type = packed Record
                        Time: LongInt;
                        Value: Integer;
                        EType: Byte;
                        Number: Byte;
                      End;
   {$EndIf} {Lnx}

   {$IfDef WindowsAll}
    Const
      Joy_POVForwardRight = 4500;
      Joy_POVBackwardRight = 13500;
      Joy_POVBackwardLeft = 22500;
      Joy_POVForwardLeft = 31500;
     {$IfDef SpeedPascal}
      MaxpNameLen = 32;
      MaxJoyStickOEMVXDName = 260;

     { Joystick error codes }
      JoyErr_NoError = 0;
     { Used the TJoyInfoEx }
      Joy_ReturnX = $1;
      Joy_ReturnY = $2;
      Joy_ReturnZ = $4;
      Joy_ReturnR = $8;
      Joy_ReturnU = $10;
      Joy_ReturnV = $20;
      Joy_ReturnPOV = $40;
      Joy_ReturnButtons = $80;
      Joy_ReturnRawData = $100;
      Joy_ReturnPOVCts = $200;
      Joy_ReturnCenter = $400;
      Joy_UseDeadZone = $800;
      Joy_ReturnAll = ( Joy_ReturnX or Joy_ReturnY or Joy_ReturnZ or Joy_ReturnR or
                        Joy_ReturnU or Joy_ReturnV or Joy_ReturnPOV or Joy_ReturnButtons );

     { JoyStick ID constants }
      JoyStickID1 = 0;
      JoyStickID2 = 1;

     { Constants used with YJoyInfoEx }
      Joy_POVCentered = -1;
      Joy_POVForward = 0;
      Joy_POVRight = 9000;
      Joy_POVBackward = 18000;
      Joy_POVLeft = 27000;

     { Constants used with TJoyInfo, TJoyInfoEX and MM_Joy* messages }
      Joy_Button1 = $1;
      Joy_Button2 = $2;
      Joy_Button3 = $4;
      Joy_Button4 = $8;
      Joy_Button5 = $10;
      Joy_Button6 = $20;
      Joy_Button7 = $40;
      Joy_Button8 = $80;
      Joy_Button9 = $100;
      Joy_Button10 = $200;
      Joy_Button11 = $400;
      Joy_Button12 = $800;
      Joy_Button13 = $1000;
      Joy_Button14 = $2000;
      Joy_Button15 = $4000;
      Joy_Button16 = $8000;
      Joy_Button17 = $10000;
      Joy_Button18 = $20000;
      Joy_Button19 = $40000;
      Joy_Button20 = $80000;
      Joy_Button21 = $100000;
      Joy_Button22 = $200000;
      Joy_Button23 = $400000;
      Joy_Button24 = $800000;
      Joy_Button25 = $1000000;
      Joy_Button26 = $2000000;
      Joy_Button27 = $4000000;
      Joy_Button28 = $8000000;
      Joy_Button29 = $10000000;
      Joy_Button30 = $20000000;
      Joy_Button31 = $40000000;
      Joy_Button32 = $80000000;

    Type
      PJoyInfoEx = ^TJoyInfoEx;
      TJoyInfoEX = Record
                     dwSize,
                     dwFlags,
                     wXPos,
                     wYPos,
                     wZPos,
                     dwRPos,
                     dwUPos,
                     dwVPos,
                     wButtons,
                     dwButtonNumber,
                     dwPOV,
                     dwReserved1,
                     dwReserved2: LongWord;
                   End;
      TJoyCaps = Record
                   wMID,
                   wPID: Word;
                   szPName: packed Array[ 1 .. MaxPNameLen ] of Char;
                   wXMin,
                   wXMax,
                   wYMin,
                   wYMax,
                   wZMin,
                   wZMax,
                   wNumButtons,
                   wPeriodMin,
                   wPeriodMax,
                   wRMin,
                   wRMax,
                   wUMin,
                   wUMax,
                   wVMin,
                   wVMax,
                   wCaps,
                   wMaxAxes,
                   wNumAxes,
                   wMaxButtons: UInt;
                   szRegKey: packed Array[ 1 .. MaxPNameLen ] of Char;
                   szOEMVxD: packed Array[ 1 .. MaxJoyStickOEMVXDName ] of Char;
                 End;

    Imports
      Function JoyGetPosEx( JoyID: LongWord; JoyReturn: PJoyInfoEX ): LongInt;
        APIEntry; 'Winmm' name 'joyGetPosEx';
    End;

    {$EndIf} {SP}

    Const
      Mask_Array: Array[ 1 .. 32 ] of LongInt =
          ( Joy_Button1, Joy_Button2, Joy_Button3, Joy_Button4,
            Joy_Button5, Joy_Button6, Joy_Button7, Joy_Button8,
            Joy_Button9, Joy_Button10, Joy_Button11, Joy_Button12,
            Joy_Button13, Joy_Button14, Joy_Button15, Joy_Button16,
            Joy_Button17, Joy_Button18, Joy_Button19, Joy_Button20,
            Joy_Button21, Joy_Button22, Joy_Button23, Joy_Button24,
            Joy_Button25, Joy_Button26, Joy_Button27, Joy_Button28,
            Joy_Button29, Joy_Button30, Joy_Button31, Joy_Button32 );

   {$EndIf} {Win}

    Var
     { This holds the exit procedure }
      Old_Exit_Procedure: Pointer;

     { Holds the initial values used to adjust the readings. }
      Adjustment: packed Array[ 1 .. Max_Joysticks ] of Stick_Type;

     { This holds the unit semaphore }
      Unit_Semaphore: Semaphore_Type;

     { This holds the number of joysticks available }
      Number_Of_JoySticks: Word;

     { Set to true if there is a joystick detected }
      System_Has_JoyStick: Boolean;

     {$IfDef Trace}
     { Holds the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read joystick buttons.

    This procedure only reads the
    joystick's buttons and returns them
    in the sticks variable.

***************************************)

    Procedure Read_JoyStick_Buttons( Var Data: Stick_Type );
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_JoyStick_Buttons starting' );
       {$EndIf}

       {$IfDef MSDOS}
        The_Registers.Ah := $84;
        The_Registers.Dx := 0;
        Intr( $15, The_Registers );
        Data.Buttons[ 1 ] := ( The_Registers.Al and $10 ) = 0;
        Data.Buttons[ 2 ] := ( The_Registers.Al and $20 ) = 0;
        Data.Buttons[ 3 ] := ( The_Registers.Al and $40 ) = 0;
        Data.Buttons[ 4 ] := ( The_Registers.Al and $80 ) = 0;
        Data.Total_Buttons := 4;
       {$EndIf}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_JoyStick_Buttons finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read joystick resistors.

    This procedure only reads the
    joystick's resistors which is the
    joystick itself.

***************************************)

    Procedure Read_JoyStick_Resistors( Var Data: Stick_type );
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_JoyStick_Resistors starting' );
       {$EndIf}

       {$IfDef MSDOS}
        The_Registers.Ah := $84;
        The_Registers.Dx := 1;
        Intr( $15, The_Registers );
        Data.X := The_Registers.Ax;
        Data.Y := The_Registers.Bx;
        Data.Z := The_Registers.Cx;
        Data.R := The_Registers.Dx;
        Data.Total_Axis := 4;
       {$EndIf}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_JoyStick_Resistors finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Initial JoyStick.

    This function reads the initial
    values for the joystick.

***************************************)

    Function Get_Initial_JoyStick( JoyNumber: LongInt; Var Adjustment: Stick_Type ): Integer_Type;
      Const
        Title = 'Get_Initial_JoyStick';
      Var
        My_Result: Integer_Type;
       {$IfDef Linux}
        JS_Event: JS_Event_Type;
        Number_Axes: Byte;
       {$EndIf}
       {$IfDef WindowsAll}
        JoyStickInfo: TJoyInfoEX;
        JoyStickCaps: TJoyCaps;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the return code }
        Get_Initial_JoyStick := 0;
       { Initialize the result }
        My_Result := Okay;

       {$IfDef Linux}
       {$IfDef SVGAlib}
{Untested alpha code}
        My_Result := JoyStick_Init( JoyNumber, Joy_Calib_StdOut );
        If My_Result < 0
          then
            My_Result := -My_Result
          else
            Begin
              JoyStick_Update;
              Number_Axes := JoyStick_GetNumAxes( JoyNumber );
              If Number_Axes > 0
                then
                  Adjustment.X := JoyStick_GetAxis( JoyNumber, 0 );
              If Number_Axes > 1
                then
                  Adjustment.Y := JoyStick_GetAxis( JoyNumber, 1 );
              If Number_Axes > 2
                then
                  Adjustment.Z := JoyStick_GetAxis( JoyNumber, 2 );
              If Number_Axes > 3
                then
                  Adjustment.R := JoyStick_GetAxis( JoyNumber, 3 );
              If Number_Axes > 4
                then
                  Adjustment.U := JoyStick_GetAxis( JoyNumber, 4 );
              If Number_Axes > 5
                then
                  Adjustment.V := JoyStick_GetAxis( JoyNumber, 5 );
             { Get the total number of buttons and Axis }
              Total_Axis := JoyStick_GetNumAxes( JoyNumber );
              Total_Buttons := JoyStick_GetNumButtons( JoyNumber );
              My_Result := 0;
            End;
       {$Else}
        Case JoyNumber of
          0:
            Begin
             {$IfDef VirtualPascal}
              My_Result := LnxOpen( JoyStick1_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPOpen( JoyStick1_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
              My_Result := FD_Open( JoyStick1_Name, O_RdOnly or O_NonBlock, 0 );
             {$EndIf} {FP}
             {$EndIf} {VP}
             If My_Result = -1
               then
                 Begin
                  {$IfDef VirtualPascal}
                   My_Result := LnxOpen( JoyStick1_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                  {$IfDef FreePascal}
                   My_Result := FPOpen( JoyStick1_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                   My_Result := FD_Open( JoyStick1_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$EndIf} {FP}
                  {$EndIf} {VP}
                 End;
            End;
          1:
            Begin
             {$IfDef VirtualPascal}
              My_Result := LnxOpen( JoyStick2_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPOpen( JoyStick2_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
              My_Result := FD_Open( JoyStick2_Name, O_RdOnly or O_NonBlock, 0 );
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result = -1
                then
                  Begin
                  {$IfDef VirtualPascal}
                   My_Result := LnxOpen( JoyStick2_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                  {$IfDef FreePascal}
                   My_Result := FPOpen( JoyStick2_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                   My_Result := FD_Open( JoyStick2_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$EndIf} {FP}
                  {$EndIf} {VP}
                  End;
            End;
          2:
            Begin
             {$IfDef VirtualPascal}
              My_Result := LnxOpen( JoyStick3_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPOpen( JoyStick3_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
              My_Result := FD_Open( JoyStick3_Name, O_RdOnly or O_NonBlock, 0 );
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result = -1
                then
                  Begin
                  {$IfDef VirtualPascal}
                   My_Result := LnxOpen( JoyStick3_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                  {$IfDef FreePascal}
                   My_Result := FPOpen( JoyStick3_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                   My_Result := FD_Open( JoyStick3_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$EndIf} {FP}
                  {$EndIf} {VP}
                  End;
            End;
          3:
            Begin
             {$IfDef VirtualPascal}
              My_Result := LnxOpen( JoyStick4_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPOpen( JoyStick4_Name, O_RdOnly or O_NonBlock, 0 );
             {$Else}
              My_Result := FD_Open( JoyStick4_Name, O_RdOnly or O_NonBlock, 0 );
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result = -1
                then
                  Begin
                  {$IfDef VirtualPascal}
                   My_Result := LnxOpen( JoyStick4_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                  {$IfDef FreePascal}
                   My_Result := FPOpen( JoyStick4_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$Else}
                   My_Result := FD_Open( JoyStick4_Alternative_Name, O_RdOnly or O_NonBlock, 0 );
                  {$EndIf} {FP}
                  {$EndIf} {VP}
                  End;
            End;
          else
            My_Result := -1;
        End; {case}
        If My_Result <> -1
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- LnxOpen returned value', My_Result );
             {$EndIf}
             { JoyStick exists, set the read handle }
              JoyHandle[ JoyNumber ] := My_Result;
             { Set the total numbers }
              Adjustment.Total_Buttons := 0;
              Adjustment.Total_Axis := 0;
              Repeat
               { Perform the device read }
               {$IfDef VirtualPascal}
                My_Result := LnxRead( JoyHandle[ JoyNumber ], JS_Event, SizeOf( JS_Event ) );
               {$Else}
               {$IfDef FreePascal}
                My_Result := FPRead( JoyHandle[ JoyNumber ], JS_Event, SizeOf( JS_Event ) );
               {$Else}
                My_Result := FD_Read( JoyHandle[ JoyNumber ], JS_Event, SizeOf( JS_Event ) );
               {$EndIf} {FP}
               {$EndIf} {VP}
               { Check for error }
                If My_Result > 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + '--- FD_Read returned value', My_Result );
                     {$EndIf}
                      My_Result := 0;
                     { Check the event type }
                      If ( JS_Event.EType and JS_Event_Button ) <> 0
                        then
                          Begin
                           { Event is a button press which we'll just count for now }
                            {$IfDef Trace}
                             TWriteLnInt( Trace_File, Title + '--- Value returned for Button', JS_Event.Number );
                             TWriteLnInt( Trace_File, Title + '      is ', JS_Event.Value );
                            {$EndIf}
                             Inc( Adjustment.Total_Buttons );
                          End;
                      If ( JS_Event.EType and JS_Event_Axis ) <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + '--- Value returned for Axis ', JS_Event.Number );
                            TWriteLnInt( Trace_File, Title + '      is ', JS_Event.Value );
                           {$EndIf}
                           { Event is an axis movement }
                            Case JS_Event.Number of
                              0:
                                Adjustment.X := JS_Event.Value div Adjust;
                              1:
                                Adjustment.Y := JS_Event.Value div Adjust;
                              2:
                                Adjustment.Z := JS_Event.Value div Adjust;
                              3:
                                Adjustment.R := JS_Event.Value div Adjust;
                              4:
                                Adjustment.U := JS_Event.Value div Adjust;
                              5:
                                Adjustment.V := JS_Event.Value div Adjust;
                              else
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + '---Value returned for Axis:', JS_Event.Number );
                                 {$EndIf}
                                End;
                            End; {case}
                            Inc( Adjustment.Total_Axis );
                          End;
                    End;
              Until ( My_Result <> 0 ) or ( My_Result = -1 );
              If My_Result = -1
                then
                  Begin
                   {$IfDef VirtualPascal}
                    My_Result := Get_ErrNo;
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPGetErrNo;
                   {$Else}
                    My_Result := ErrNo;
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                    Case My_Result of
                      11: {EAgain} { The data queue is currently empty, try later }
                        My_Result := Okay;
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Read error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'JyStkInt.' + Title + ': Read error', My_Result );
                         {$EndIf}
                        End;
                    End; {Case}
                  End;
              My_Result := Okay;
            End
          else
            My_Result := JoyStick_not_Present;
       {$EndIf} {SVGAlib}
       {$EndIf} {Lnx}

       {$IfDef OS2}
{Unfinished}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       { Initialize the structure for the read }
        FillChar( JoyStickCaps, SizeOf( JoyStickCaps ), #0 );
       { Attempt to get the info on the joystick }
        My_Result := JoyGetDevCaps( JoyNumber, @JoyStickCaps, SizeOf( JoyStickCaps ) );
        If My_Result <> JoyErr_NoError
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': JoyGetDevCaps error', My_Result );
             {$EndIf}
              Get_Initial_JoyStick := My_Result;
              Exit;
            End;
        Adjustment.Total_Buttons := JoyStickCaps.wNumButtons;
        Adjustment.Total_Axis := JoyStickCaps.wNumAxes;
       { Initialize the structure for the read }
        JoyStickInfo.dwSize := SizeOf( JoyStickInfo );
        JoyStickInfo.dwFlags := Joy_ReturnAll;
       { Attempt to get the data into the structure }
        My_Result := JoyGetPosEX( JoyNumber, @JoyStickInfo );
        If My_Result = JoyErr_NoError
          then
            With Adjustment do
              Begin
               { Convert the data to unit values }
                X := JoyStickInfo.wXPos;
                Y := JoyStickInfo.wYPos;
                Z := JoyStickInfo.wZPos;
                R := JoyStickInfo.dwRPos;
                U := JoyStickInfo.dwUPos;
                V := JoyStickInfo.dwVPos;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': JoyGetPosEx error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'JyStkInt.' + Title + ': JoyGetPosEx error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Win}

       { Set return value }
        Get_Initial_JoyStick := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get JoyStick.

    This function reads the joystick
    data and converts it using the
    Initial data.

***************************************)

    Function Get_JoyStick( JoyNumber: LongInt; Var Data, Adjustment: Stick_Type ): Integer_Type;
      Const
        Title = 'Get_JoyStick';
      Var
        My_Result: Integer_Type;
       {$IfDef Linux}
        JS_Event: JS_Event_Type;
        Indexer: LongInt;
        Number_Axis,
        Number_Buttons: Byte;
       {$EndIf}
       {$IfDef WindowsAll}
        JoyStickInfo: TJoyInfoEX;
        Indexer: Word;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
        My_Result := Okay;
       {$IfDef SVGAlib}
{Untested alpha code}
        JoyStick_Update;
        With Data do
          Begin
           { Read the appropriate axis }
            Number_Axis := JoyStick_GetNumAxes( JoyNumber );
            If Number_Axis > 0
              then
                X := ( JoyStick_GetAxis( JoyNumber, 0 ) - Adjustment.X ) div Adjust;
            If Number_Axis > 1
              then
                Y := ( JoyStick_GetAxis( JoyNumber, 1 ) - Adjustment.Y ) div Adjust;
            If Number_Axis > 2
              then
                Z := ( JoyStick_GetAxis( JoyNumber, 2 ) - Adjustment.Z ) div Adjust;
            If Number_Axis > 3
              then
                R := ( JoyStick_GetAxis( JoyNumber, 3 ) - Adjustment.R ) div Adjust;
            If Number_Axis > 4
              then
                U := ( JoyStick_GetAxis( JoyNumber, 4 ) - Adjustment.U ) div Adjust;
            If Number_Axis > 5
              then
                V := ( JoyStick_GetAxis( JoyNumber, 5 ) - Adjustment.V ) div Adjust;
           { Read the appropriate buttons }
            Number_Buttons := JoyStick_GetNumButtons( JoyNumber );
           { Clip the number to the maximum }
            If Number_Buttons > Maximum_Buttons
              then
                Number_Buttons := Maximum_Buttons;
           { Read the button values }
            For Indexer := 1 to Number_Buttons do
              Buttons[ Indexer ] := JoyStick_GetButton( JoyNumber, Pred( Indexer ) ) = 1;
          End;
       {$Else}
        If JoyNumber in [ 0 .. Max_JoySticks ]
          then
            If JoyHandle[ JoyNumber ] <> 0
              then
                Begin
                  Repeat
                   { Perform the device read }
                   {$IfDef VirtualPascal}
                    My_Result := LnxRead( JoyHandle[ JoyNumber ], JS_Event, SizeOf( JS_Event ) );
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPRead( JoyHandle[ JoyNumber ], JS_Event, SizeOf( JS_Event ) );
                   {$Else}
                    My_Result := FD_Read( JoyHandle[ JoyNumber ], JS_Event, SizeOf( JS_Event ) );
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                   { Check for error }
                    If My_Result > 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + '--- FD_Read returned value', My_Result );
                         {$EndIf}
                          My_Result := Okay;
                         { Check the event type }
                          If ( JS_Event.EType and JS_Event_Button ) <> 0
                            then
                              Begin
                               { Event is a button press }
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + '--- Value returned for Button', JS_Event.Number );
                                TWriteLnInt( Trace_File, Title + '      is ', JS_Event.Value );
                               {$EndIf}
                                If JS_Event.Number in [ 0 .. Pred( Maximum_Buttons ) ]
                                  then
                                    Begin
                                      Case JS_Event.Value of
                                        0:
                                          Adjustment.Buttons[ Succ( JS_Event.Number ) ] := False;
                                        1:
                                          Adjustment.Buttons[ Succ( JS_Event.Number ) ] := True;
                                        else
                                          Begin
                                           {$IfDef Trace}
                                            TWriteLn( Trace_File, Title + '--- Button value out of normal range!' );
                                           {$EndIf}
                                          End;
                                      End; {case}
                                    End
                                  else
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLn( Trace_File, Title + '--- Button out of normal range' );
                                     {$EndIf}
                                    End;
                              End;
                          If ( JS_Event.EType and JS_Event_Axis ) <> 0
                            then
                              Begin
                               { Event is an axis movement }
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + '--- Value returned for Axis ', JS_Event.Number );
                                TWriteLnInt( Trace_File, Title + '      is ', JS_Event.Value );
                               {$EndIf}
                                Case JS_Event.Number of
                                  0:
                                    Adjustment.X := JS_Event.Value div Adjust;
                                  1:
                                    Adjustment.Y := JS_Event.Value div Adjust;
                                  2:
                                    Adjustment.Z := JS_Event.Value div Adjust;
                                  3:
                                    Adjustment.R := JS_Event.Value div Adjust;
                                  4:
                                    Adjustment.U := JS_Event.Value div Adjust;
                                  5:
                                    Adjustment.V := JS_Event.Value div Adjust;
                                  else
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLn( Trace_File, Title + '--- Axis value out of normal range!' );
                                     {$EndIf}
                                    End;
                                End; {case}
                              End;
                        End;
                  Until ( My_Result <> 0 ) or ( My_Result = -1 );
                  If My_Result = -1
                    then
                      Begin
                       {$IfDef VirtualPascal}
                        My_Result := Get_ErrNo;
                       {$Else}
                       {$IfDef FreePascal}
                        My_Result := FPGetErrNo;
                       {$Else}
                        My_Result := ErrNo;
                       {$EndIf} {FP}
                       {$EndIf} {VP}
                        Case My_Result of
                          11: {EAgain} { The data queue is currently empty, try later }
                            My_Result := Okay;
                          else
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': Read error', My_Result );
                             {$EndIf}
                            End;
                        End; {Case}
                      End
                    else
                      My_Result := Okay;
                 { Copy the stored data to the return value }
                  Data := Adjustment;
                End;
       {$EndIf} {SVGALib}
       {$EndIf} {Lnx}

       {$IfDef OS2}
{Unfinished}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       { Initialize the structure for the read }
        JoyStickInfo.dwSize := SizeOf( JoyStickInfo );
        JoyStickInfo.dwFlags := Joy_ReturnAll;
       { Attempt to read the data into the structure }
        My_Result := JoyGetPosEX( JoyNumber, @JoyStickInfo );
        If My_Result = JoyErr_NoError
          then
            With Data do
              Begin
               { Convert the data into unit values }
               { Do first joystick }
                X := ( JoyStickInfo.wXPos - Adjustment.X ) div Adjust;
                Y := ( JoyStickInfo.wYPos - Adjustment.Y ) div Adjust;
                Z := ( JoyStickInfo.wZPos - Adjustment.Z ) div Adjust;
               { Do second joystick }
                R := ( JoyStickInfo.dwRPos - Adjustment.R ) div Adjust;
                U := ( JoyStickInfo.dwUPos - Adjustment.U ) div Adjust;
                V := ( JoyStickInfo.dwVPos - Adjustment.V ) div Adjust;
               { Do Point of View pad }
                Case LongInt( JoyStickInfo.dwPOV ) of
                  Joy_POVCentered:
                    POV := Center;
                  Joy_POVForward:
                    POV := Up;
                  Joy_POVRight:
                    POV := Right;
                  Joy_POVBackward:
                    POV := Down;
                  Joy_POVLeft:
                    POV := Left;
                  Joy_POVForwardLeft:
                    POV := UpLeft;
                  Joy_POVForwardRight:
                    POV := UpRight;
                  Joy_POVBackwardLeft:
                    POV := DownLeft;
                  Joy_POVBackwardRight:
                    POV := DownRight;
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + '*** POV Value is', JoyStickInfo.dwPOV );
                     {$EndIF}
                      POV := Unknown;
                    End;
                End; {Case}
               { Convert the buttons }
                For Indexer := 1 to 32 do
                  Buttons[ Indexer ] := ( JoyStickInfo.wButtons and Mask_Array[ Indexer ] ) <> 0;
                Total_Axis := Adjustment.Total_Axis;
                Total_Buttons := Adjustment.Total_Buttons;
              End;
       {$EndIf} {Win}

       { Set the return code }
        Get_JoyStick := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set the joy stick.

    This function sets up the adjustment
    values initially.  That way, since
    the values tend to float a little,
    they can be adjusted.  The value at
    the center can hover anywhere
    between 50 and 150.  Thus we can get
    a negative value by subtracting our
    initial values from the new ones.

    It is important that this function
      be called with the joystick in the
      exact center.

    This function returns false if it
      doesn't find any JoySticks.

***************************************)

    Function Set_JoyStick: Boolean;
      Var
        My_Result: Integer_Type;
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$EndIf}
        Hold: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_JoyStick starting' );
       {$EndIf}
       { Initialize return code }
        Hold := False;
       { Lock the unit }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_JoyStick: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'JyStkInt.Set_JoyStick: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_JoyStick := False;
              Exit;
            End;
       { Probe the hardware }

       {$IfDef Linux}
        My_Result := Get_Initial_JoyStick( 0, Adjustment[ 1 ] );
        If My_Result <> 0
          then
            Number_Of_JoySticks := 0
          else
            Begin
              Hold := True;
              My_Result := Get_Initial_JoyStick( 1, Adjustment[ 2 ] );
              If My_Result <> 0
                then
                  Number_Of_JoySticks := 1
                else
                  Begin
                    My_Result := Get_Initial_JoyStick( 2, Adjustment[ 3 ] );
                    If My_Result <> 0
                      then
                        Number_Of_JoySticks := 2
                      else
                        Begin
                          My_Result := Get_Initial_JoyStick( 3, Adjustment[ 4 ] );
                          If My_Result <> 0
                            then
                              Number_Of_JoySticks := 3
                            else
                              Number_Of_JoySticks := 4;
                        End;
                  End;
            End;
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
        The_Registers.Ah := $84;
        The_Registers.Dx := 1;
        Intr( $15, The_Registers );
        Adjustment[ 1 ].X := The_Registers.Ax;
        Adjustment[ 1 ].Y := The_Registers.Bx;
        Adjustment[ 1 ].Z := The_Registers.Cx;
        Adjustment[ 1 ].R := The_Registers.Dx;
        Hold := ( Adjustment[ 1 ].X <> 0 ) or ( Adjustment[ 1 ].Y <> 0 ) or ( Adjustment[ 1 ].Z <> 0 ) or
                ( Adjustment[ 1 ].R <> 0 );
        If Hold
          then
            Begin
              Number_Of_JoySticks := 1;
              Adjustment[ 1 ].Total_Buttons := 4;
              Adjustment[ 1 ].Total_Axis := 4;
            End;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
{Unfinished}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       { This code determines how many joysticks are here }
        My_Result := Get_Initial_JoyStick( JoyStickID1, Adjustment[ 1 ] );
        If My_Result = JoyErr_NoError
          then
            Begin
              Hold := True;
              Number_Of_JoySticks := 1;
              My_Result := Get_Initial_JoyStick( JoyStickID2, Adjustment[ 2 ] );
              If My_Result = JoyErr_NoError
                then
                  Begin
                    Number_Of_JoySticks := 2;
                    My_Result := Get_Initial_JoyStick( 2, Adjustment[ 3 ] );
                    If My_Result = JoyErr_NoError
                      then
                        Begin
                          Number_Of_JoySticks := 3;
                          My_Result := Get_Initial_JoyStick( 3, Adjustment[ 4 ] );
                          If My_Result = JoyErr_NoError
                            then
                              Number_Of_JoySticks := 4;
                        End;
                  End;
            End;
       {$EndIf} {Win}

       { Set the return code }
        Set_JoyStick := Hold;
       { Release the unit }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_JoyStick: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'JyStkInt.Set_JoyStick: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_JoyStick finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read joystick.

    As previously defined.

***************************************)

    Function Read_JoyStick( Number: Word; Var Data: Stick_Type ): Integer_Type;

     (* This sub-procedure clears the joystick data *)
      Procedure JoyStick_Clear;
        Const
          Title = 'Read_JoyStick.JoyStick_Clear';
        Var
          Indexer: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Clear all the buttons }
          For Indexer := 1 to Maximum_Buttons do
            Data.Buttons[ Indexer ] := False;
         { Clear all the joysticks }
          With Data do
            Begin
              X := 0;
              Y := 0;
              Z := 0;
              R := 0;
              U := 0;
              V := 0;
             { Clear the point of view pad }
              POV := Center;
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Read_JoyStick';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the return code }
        Read_JoyStick := Okay;
       { Lock the unit }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'JyStkInt.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Read_JoyStick := My_Result;
              Exit;
            End;
       { Initialize the data structure }
        JoyStick_Clear;

       {$IfDef Linux}
        If System_Has_JoyStick and ( Number_Of_JoySticks >= Number )
          then
            Begin
              Case Number of
                1:
                  My_Result := Get_JoyStick( 0, Data, Adjustment[ 1 ] );
                2:
                  My_Result := Get_JoyStick( 1, Data, Adjustment[ 2 ] );
                3:
                  My_Result := Get_JoyStick( 2, Data, Adjustment[ 3 ] );
                4:
                  My_Result := Get_JoyStick( 3, Data, Adjustment[ 4 ] );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' --- JoyStick not supported', Number );
                   {$EndIf}
                    My_Result := JoyStick_Not_Present;
                  End;
              End; {case}
              If My_Result <> 0
                then
                  Begin
{ If the user has disconnected the joystick, here we would get a certain
  error message and should attempt to reestablish a connection if possible }
                  End;
             { Convert the extra axis back to the POV }
              If Data.V < 0
                then
                  Begin  { Up }
                    If Data.U < 0
                      then
                        Data.POV := UpLeft
                      else
                        If Data.U > 0
                          then
                            Data.POV := UpRight
                          else
                            Data.POV := Up;
                  End
                else
                  If Data.V > 0
                    then
                      Begin { Down }
                        If Data.U < 0
                          then
                            Data.POV := DownLeft
                          else
                            If Data.U > 0
                              then
                                Data.POV := DownRight
                              else
                                Data.POV := Down;
                      End
                    else
                      If Data.U < 0
                        then
                          Data.POV := Left
                        else
                          If Data.U > 0
                            then
                              Data.POV := Right
                            else
                              Data.POV := Center;
              Read_JoyStick := My_Result;
            End;
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
       { Probe the hardware }
        If System_Has_Joystick and ( Number = 1 )
          then
            Begin
              Read_JoyStick_Buttons( Data );
              Read_JoyStick_Resistors( Data );
              With Data do
                Begin
                  X := ( X - Adjustment[ 1 ].X ) div Adjust;
                  Y := ( Y - Adjustment[ 1 ].Y ) div Adjust;
                  Z := ( Z - Adjustment[ 1 ].Z ) div Adjust;
                  R := ( R - Adjustment[ 1 ].R ) div Adjust;
                End;
           End
         else
           Begin
            {$IfDef Trace}
             TWriteLn( Trace_File, Title + ' --- no Joystick present' );
            {$EndIf}
             Read_JoyStick := JoyStick_Not_Present;
           End;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
{Unfinished}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       { Probe the requested hardware }
        If System_Has_JoyStick and ( Number_Of_JoySticks >= Number )
          then
            Begin
              Case Number of
                1:
                  My_Result := Get_JoyStick( JoyStickID1, Data, Adjustment[ 1 ] );
                2:
                  My_Result := Get_JoyStick( JoyStickID2, Data, Adjustment[ 2 ] );
                3:
                  My_Result := Get_JoyStick( 2, Data, Adjustment[ 3 ] );
                4:
                  My_Result := Get_JoyStick( 3, Data, Adjustment[ 4 ] );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' --- JoyStick not supported', Number );
                   {$EndIf}
                    My_Result := JoyStick_Not_Present;
                  End;
              End; {case}
              Read_JoyStick := My_Result;
            End;
       {$EndIf} {Win}

       { Release the unit }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'JyStkInt.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Read_JoyStick := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get Number of Joysticks.

    As previously defined.

***************************************)

    Function Get_Number_Of_JoySticks: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Number_Of_JoySticks starting' );
       {$EndIf}
       { Set the return value }
        Get_Number_Of_JoySticks := Number_Of_JoySticks;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Number_Of_JoySticks finished, result is', Number_Of_JoySticks );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Get the joystick specifications.

    As previously defined.

*************************************************)

    Function Get_JoyStick_Specs( JoyStick_Number: Word; Var Number_Axis, Number_Buttons: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_JoyStick_Specs starting' );
       {$EndIf}
       { Initialize the return value }
        Get_JoyStick_Specs := 0;
       { Initialize the variables }
        Number_Axis := 0;
        Number_Buttons := 0;
       { Exit if not a valid joystick number }
        If JoyStick_Number > Number_Of_JoySticks
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Get_JoyStick_Specs exiting, Invalid Joystick number' );
             {$EndIf}
              Get_JoyStick_Specs := Out_Of_Range;
              Exit;
            End;
        With Adjustment[ JoyStick_Number ] do
          Begin
            Number_Axis := Total_Axis;
            Number_Buttons := Total_Buttons;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_JoyStick_Specs finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure is cleans up any used
    resources.

***************************************)

    Procedure Uninitialize; Far;
      Var
       {$IfDef Linux}
        Indexer,
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'JyStkInt.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { Release the unit semaphore back to the system }
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'JyStkInt.Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;

       {$IfDef Linux}
        If Number_Of_JoySticks > 0
          then
            Begin
             {$IfDef SVGAlib}
              JoyStick_Close( -1 );
             {$Else}
              For Indexer := 0 to Max_JoySticks do
                If JoyHandle[ Indexer ] <> 0
                  then
                    Begin
                     {$IfDef VirtualPascal}
                      My_Result := LnxClose( JoyHandle[ Indexer ] );
                     {$Else}
                     {$IfDef FreePascal}
                      My_Result := FPClose( JoyHandle[ Indexer ] );
                     {$Else}
                      My_Result := FD_Close( JoyHandle[ Indexer ] );
                     {$EndIf} {FP}
                     {$EndIf} {VP}
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, '--- FD_Close result is', My_Result );
                     {$EndIf}
                    End;
             {$EndIf} {SVGALib}
            End;
       {$EndIf} {Lnx}

       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'JyStkInt.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure sets up any necessary
    resources.

***************************************)

    Procedure Initialize;
      Var
       {$IfDef Linux}
        Indexer,
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize unit variables }
        Number_Of_JoySticks := 0;
       { Allocate a unit semaphore }
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'JyStkInt.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;

       {$IfDef Linux}
        For Indexer := 1 to Max_JoySticks do
          JoyHandle[ Indexer ] := 0;
       {$EndIf}

       { Determine if there is a joystick attached }
        System_Has_Joystick := Set_JoyStick;

       { Put the new exit procedure in the exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'JyStkInt starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'JyStkInt.Txt', 'Unit starting' );
   {$EndIf}

   {$IfDef Windows32}
   {$IfDef SpeedPascal}
    If SizeOf( TJoyInfoEX ) <> 52
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Unit: TJoyInfoEX size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( JyStkInt: TJoyInfoEX size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TJoyCaps ) <> 404
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Unit: TJoyCaps size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( JyStkInt: TJoyCaps size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$EndIf} {SP}
   {$EndIf} {Win32}

    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'JyStkInt started' );
   {$EndIf}
  End.



