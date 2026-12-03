(*****************************************************************************

  Time
    Unit version 1.53

  Purpose:
    This unit is designed to initiate precise system timing routines for
    measuring processing time for certain routines.  It also allows for the
    Precise timing in time sensitive operations.

  Features:
    The code is thread safe.
    Returns accurate timing value in a real number in seconds.
    Includes procedure to calculate accuracy adjustment.
    The time exactly between the two procedures is
      End_Timer - Accuracy_Adjustment

  Limitations:
    Since these routines use the system clock, the accuracy decreases with
      faster processors.
    Note that under multi-tasking operating systems, the time loses some of
    it's meaning.  Periodic interrupts of the system can lengthen the amount
    of time to perform the code.  My advise is to do any testing on the bare
    minimum operating system.

  Versions:
    1.00 - Original code for DOS.
    1.20 - Modified the code to also compile under Speed Pascal/2.
    1.21 - Altered code to limit the amount of error under OS/2.
           (Thanks to John Werle)
    1.22 - Added code to get more accurate value in DOS
    1.30 - Modified code and routines for thread safety.
    1.31 - Slight modification for Free Pascal.
    1.32 - Updated code for Sibyl.
    1.33 - Updated code for Delphi.
    1.40 - Updated code for Linux.
    1.41 - Various internal fixes for smoother operation.
    1.42 - Minor change to use multiply instead of divide.
    1.50 - Added tracing code and other updates.
    1.51 - Added PTrace code.
    1.52 - Updated code to use FreePascal units.
    1.53 - Altered code to use Single instead of Real for speed.

  Authors:
    Paul Renaud - 2020-2023, 2018, 2015-2016, 2001, 1996, 1990.

  Dedication:
    To My Uncle Joe.

  Compilers:
    Turbo Pascal versions 4+
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.4+
    Sibyl version 2+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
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

Unit Time;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set unit up for overlays & numeric coprocessor }
   {$EndIf}

    Type
      Real_Type = Single;

(***************************************

  Function:  Start timer.

    This function returns the intial
    time.

***************************************)

    Function Start_Timer: LongInt;

(***************************************

  Function:  End timer.

    This function is called after
    Start_Timer to get the system time
    and calculate the amount of time
    lost between the interval.  Data
    must be the value returned by
    Start_Timer, The result is returned
    in seconds as a real number.

***************************************)

    Function End_Timer( Data: LongInt ): Real_Type;

(***************************************

  Function:  Accuracy adjustment.

    This function returns in seconds the
    amount of time it takes to perform
    the two functions.  By subtracting
    this value from the result of
    End_Timer, a more accurace measure
    of the amount of time can be
    determined to process the code
    between.

***************************************)

    Function Accuracy_Adjustment: Real_Type;

(***************************************

  Procedure:  Wait to.

    This procedure is called after
    Start_Timer to extend the required
    time of an operation, usually sand-
    wiched in between the two routines.
    This procedure polls the system
    until the alloted time has past
    beween the call to Start_Timer and
    Wait_To.  Data must be the value
    returned by Start_Timer; When is a
    Real number representing seconds.

***************************************)

    Procedure Wait_To( Data: LongInt; When: Real_Type );

(***************************************

  Procedure:  Wait.

    This procedure waits the specified
    amount of seconds.

***************************************)

    Procedure Wait( When: Real_Type );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code - Use with extreme caution }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
     {$IfDef PTrace}
      ECodes,
     {$EndIf}
     {$IfDef Linux}
      LinuxAPI,
     {$EndIf} {Lnx}
     {$IfDef OS2}
     {$IfDef VirtualPascal}
      OS2Base,
     {$EndIf} {VP}
     {$IfDef SpeedPascal}
      BseDOS,
     {$EndIf} {SP}
     {$IfDef FreePascal}
      DosCalls,
     {$EndIf} {FP}
     {$EndIf} {OS2}
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef WindowsAll}
     {$IfDef SpeedPascal}
      WinNT,
      WinBase,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$EndIf} {WindowsAll}
     {$IfDef Delphi}
      SimDOS;
     {$Else}
      Dos;
     {$EndIf}

    Const
     { Used to convert clock ticks into 100ths of a second. }
     {$IfDef Ver40}
      Adjustment = 5.4945;
     {$Else}
      Adjustment = 100.0 / 18.2;
     {$EndIf}

   {$IfDef Linux}
    Var
     { Holds the program start time }
      Start_Time: TimeSpec;
   {$EndIf} {Lnx}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get time.

    This function gets the time from the
    system and returns it in the form of
    hundreds of a second.

***************************************)

    Function Get_Time: LongInt;
     {$IfDef MSDOS}
      Var
        Register: Registers;
        Data: LongInt;
        Data2: packed Array[ 0 .. 1 ] of Word absolute Data;
      Begin
        Register.Ax := 0;
        Intr( $1A, Register );
        Data2[ 1 ] := Register.Cx;
        Data2[ 0 ] := Register.Dx;
        Get_Time := Round( Data * Adjustment );
      End;
     {$Else}
      Var
        Hold,
        My_Error_Code: LongInt;
       {$IfDef Linux}
        NSecond_Time: LongInt;
        Current_Time: TimeSpec;
       {$Else}
        Hold_Hour,
        Hold_Minute,
        Hold_Second,
        Hold_Second100: LongInt;
       {$EndIf} {Lnx}
       {$IfDef VirtualPascal}
        Hour,
        Minute,
        Second,
        Second100: LongInt;
       {$Else}
        Hour,
        Minute,
        Second,
        Second100: Word;
       {$EndIf} {VP}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Time starting' );
       {$EndIf}
       { Get the time from the system }
       {$IfDef Linux}
       {$IfDef FreePascal}
        GetTime( Hour, Minute, Second, Second100 );
       { Calculate the time as an integer }
        Hold := ( Hour * 360000 ) + ( Minute * 6000 ) + ( Second * 100 ) + Second100;
       {$Else}
       { For linux, we're not getting the 100th of seconds so we get those seperately }
        My_Error_Code := Clock_GetTime( Clock_RealTime, Current_Time );
        If My_Error_Code <> 0
          then
            My_Error_Code := Get_ErrNo;
        NSecond_Time := ( Current_Time.TV_NSec div 10000000 );
        Hold := ( ( Current_Time.TV_Sec - Start_Time.TV_Sec ) * 100 ) + NSecond_Time;
       {$EndIf} {FP}
       {$Else}
       {$IfDef SpeedPascal}
        My_Error_Code := GetTime( Hour, Minute, Second, Second100 );
       {$Else}
        GetTime( Hour, Minute, Second, Second100 );
       {$IfDef FreePascal}
        My_Error_Code := 0;
       {$Else}
        My_Error_Code := DosError;
       {$EndIf} {FP}
       {$EndIf} {SP}
       { Check for error }
        If My_Error_Code = 0
          then
            Begin
             { Convert words to long integers because Delphi & Sibyl don't do this right }
              Hold_Hour := Hour;
              Hold_Minute := Minute;
              Hold_Second := Second;
              Hold_Second100 := Second100;
             { Calculate the time as an integer }
              Hold := ( Hold_Hour * 360000 ) + ( Hold_Minute * 6000 ) +
                      ( Hold_Second * 100 ) + Hold_Second100;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Get_Time error', My_Error_Code );
             {$EndIf}
              Hold := 1;
            End;
       {$EndIf} {Lnx}
        Get_Time := Hold;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Time finished, result is', Hold );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert time to seconds.

    This function converts the given
    data to real seconds.

***************************************)

    Function Convert_Time_To_Seconds( Time: LongInt ): Real_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Convert_Time_To_Seconds';
      Var
        Value: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Do the conversion }
        Value := Abs( Time * 0.01 );
       { Set the return value }
        Convert_Time_To_Seconds := Value;
       {$IfDef Trace}
        TWriteLnReal( Trace_File, Title + ' finished, result is', Value );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start timer.

    As previously defined.

***************************************)

    Function Start_Timer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Timer starting' );
       {$EndIf}
        Start_Timer := Get_Time;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Timer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  End timer.

    As previously defined.

***************************************)

    Function End_Timer( Data: LongInt ): Real_Type;
      Var
        End_Time: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'End_Timer starting' );
       {$EndIf}
        End_Time := Get_Time - Data;
        End_Timer := Convert_Time_To_Seconds( End_Time );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'End_Timer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Accuracy adjustment.

    As previously defined.

***************************************)

    Function Accuracy_Adjustment: Real_Type;
      Const
        Title = 'Accuracy_Adjustment';
      Var
        Hold_Time: Real_Type;
        My_Time: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Time := Start_Timer;
        Hold_Time := End_Timer( My_Time );
       {$IfNDef MSDOS}
        If Hold_Time > 0.4
         then
           Hold_Time := 0.4;
       {$EndIf}
        Accuracy_Adjustment := Hold_Time;
       {$IfDef Trace}
        TWriteLnReal( Trace_File, Title + ' finished, result is', Hold_Time );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Do absolutely nothing.

    This procedure does absolutely
    nothing useful for the system.

***************************************)

    Procedure Do_Absolutely_Nothing;
      Const
        Title = 'Do_Absolutely_Nothing';
      Var
       {$IfDef Linux}
        My_Result: LongInt;
       {$Else}
       {$IfDef OS2}
        My_Result: LongInt;
       {$Else}
        Count: Byte;
       {$EndIf} {OS/2}
       {$EndIf} {Lnx}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_FIle, Title + ' starting' );
       {$EndIf}
       {$IfDef Linux}
        My_Result := USleep( 1 );
       {$Else}
       {$IfDef OS2}
       {$IfDef FreePascal}
        DosSleep( 1 );
       {$Else}
        My_Result := DosSleep( 1 );
       {$EndIf} {FP}
       {$Else}
       {$IfDef WindowsAll}
        Sleep( 1 );
       {$Else}
        For Count := 1 to 10 do
       {$EndIf} {WinAll}
       {$EndIf} {OS/2}
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_FIle, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Wait to.

    As previously defined.

***************************************)

    Procedure Wait_To( Data: LongInt; When: Real_Type );
      Var
        Calculation: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_FIle, 'Wait_To starting' );
       {$EndIf}
        When := Abs( When );
       {$IfDef Linux}
        Calculation := Convert_Time_To_Seconds( Get_Time - Data );
        If When > Calculation
          then
            Wait( When - Calculation );
       {$Else}
       {$IfDef OS2}
        Calculation := Convert_Time_To_Seconds( Get_Time - Data );
        If When > Calculation
          then
            Wait( When - Calculation );
       {$Else}
       {$IfDef WindowsAll}
        Calculation := Convert_Time_To_Seconds( Get_Time - Data );
        If When > Calculation
          then
            Wait( When - Calculation );
       {$Else}
        While When > Convert_Time_To_Seconds( Get_Time - Data ) do
          Do_Absolutely_Nothing;
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_FIle, 'Wait_To finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Wait.

    As previously defined.

***************************************)

    Procedure Wait( When: Real_Type );
      Var
       {$IfDef Linux}
        My_Result,
        Time_Length: LongInt;
       {$Else}
       {$IfDef OS2}
        My_Result: LongInt;
       {$Else}
        End_Time,
        Start_Time: LongInt;
       {$EndIf} {OS2}
       {$EndIf} {Lnx}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Wait starting' );
       {$EndIf}
       {$IfDef Linux}
        Time_Length := Trunc( When * 1000 );
       { Do the seconds }
        If Time_Length > 1000
          then
            My_Result := Sleep( Trunc( When ) );
       { Do the fractions of a seconds }
(*
        My_Result := USleep( ( Time_Length mod 1000 ) * 1000 );
*)
       {$Else}
       {$IfDef OS2}
       {$IfDef FreePascal}
        DosSleep( Trunc( When * 1000 ) );
       {$Else}
        My_Result := DosSleep( Trunc( When * 1000 ) );
       {$EndIf} {FP}
       {$Else}
       {$IfDef WindowsAll}
        Sleep( Trunc( When * 1000 ) );
       {$Else}
        Start_Time := Get_Time;
        Repeat
          Do_Absolutely_Nothing;
          End_Time := Get_Time;
        Until When <= Convert_Time_To_Seconds( End_Time - Start_Time );
       {$EndIf} {Win}
       {$EndIf} {OS2}
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Wait finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the start
    time so it can be used for adjusting
    the time.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       {$IfDef Linux}
       {$IfnDef FreePascal}
        My_Result := Clock_GetTime( Clock_RealTime, Start_Time );
        If My_Result <> 0
          then
            Begin
              My_Result := Get_ErrNo;
              RunError( My_Result );
            End;
       {$EndIf} {FP}
       {$EndIf} {Lnx}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Initialize the clock if needed.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Time starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'Time.txt', 'Unit starting' );
   {$EndIf}
   {$IfDef Linux}
    Initialize;
   {$EndIf}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Time started' );
   {$EndIf}
  End.


