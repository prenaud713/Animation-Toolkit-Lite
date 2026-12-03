(*****************************************************************************

  Unit Dos Sound.
    Version 0.11

  This unit encapulates a Sound System for the DOS platform that mirrors the
    procedures of OS2Sound, LnxSound, WinSound and OALSound.

  Purpose:
    Handles internal specifics for the sound card.

  How it works:
    Currently unfinished and most likely never will be.

  Features:
    Unfinished.

  Limitations:
    Unfinished.

  Authors:
    Paul Renaud - 2020, 2017-2018.

  Versions:
     0.10 - Original version.
     0.11 - Updated code for tracing.

  Compilers:
    Turbo Pascal versions 6+

  Platforms:
    MS-DOS, MDOS, PC-DOS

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

Unit DOSSound;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    {$IfDef TurboPascal}
     {$O+,F+,N+}  { Set up unit for overlay & Numeric co-processor }
    {$Else}
     For DOS operating system only.
    {$EndIf}

    Uses
      FastMath,
      Semaphor;

    Const
     { This value represented the desired number of channels }
      Default_Channels = 8;  { This value shouldn't be greater than 8 }

     { This value defines the sample size: currently 8 or 16 bits are supported }
      Default_Bits_Per_Sample = 16;

     { This value determines the requested sample rate }
      Default_Sample_Rate = 46100;

     { These are the mode values }
      DS3DMode_Normal = 0;
      DS3DMode_HeadRelative = 1;
      DS3DMode_Disable = 2;

     { These values help with the sound channel calculations }
        { Note that for headset mode, it should be 70, 120 }
        { While with speaker mode, it should be more like 60, 90 }
      Direction_Inside_Cone = 70;  { This value is Degrees, it must be between 0 and Direction_Outside_Cone }
      Direction_Outside_Cone = 120;  { This value is in Degrees, it must be between 0 and 180 }

    Type
      HWnd = LongInt;
      DWord = LongInt;

     { This type defines the method of calculating distance volume }
      Distance_Calculation_Type = ( Linear, Inverse, Exponent );

     { This type defines the values returned by Get_Parameters }
      Data_3D_Type = packed Record
                       Position,
                       Velocity,
                       Orientation: Vector_3D_Type;
                       Minimum_Distance,
                       Maximum_Distance: My_Real_Type;
                       Mode,
                       Inside_Cone_Angle,
                       Outside_Cone_Angle,
                       Cone_Outside_Volume: LongInt;
                     End;

     { This structure holds any resample info }
      Resample_Record_Type = Record
                               Sample: ^Byte;
                               Length: Word;
                               Bits_Per_Sample,
                               Samples_Per_Second: LongInt;
                               Channels: Byte;
                             End;

     { This holds the volume levels for the channels }
      Volume_Array_Type = Array[ 1 .. Default_Channels ] of Byte;
      Volume_Array_Pointer = ^Volume_Array_Type;

     { This is the data structure that stores the sound buffer }
      Buffer2 = Object( Semaphore_Object_Type )
                  Sample: ^Byte;
                  Length: Word;
                  Bits_Per_Sample,
                  Samples_Per_Second: LongInt;
                  Length_In_MS: LongInt;
                  Wave_Format: Word;
                  Channels: Byte;
                  Type3D: Boolean;
                  Data3D: Data_3D_Type;
                  Frequency_Value: LongInt;
                  Resample: Resample_Record_Type;
                  Volume_Array: Volume_Array_Type;
                 Private
                  Constructor Start( Var My_Result: Integer_Type );
                  Destructor Finish;
                  Function  DestroyBuffer: Integer_Type;
                End;

     { This defines the sound medium }
      Sound_Medium_Type = ( Air, Water, Space );

     { This type defines the values returned by Get_Listener_Parameters }
      Data_Listener_Type = packed Record
                             Doppler_Factor,
                             Distance_Factor,
                             Roll_Off_Factor,
                             Sound_Velocity_In_Medium: My_Real_Type;
                             Position,
                             Velocity,
                             Orientation_Top,
                             Orientation_Front: Vector_3D_Type;
                             Distance_Calculation: Distance_Calculation_Type;
                             Sound_Medium: Sound_Medium_Type;
                             Temperature: Integer;
                           End;

(***************************************

  Function:  Start primary sound buffer.

    This function sets things up for the
    sound system to work.  It's only
    necessary to call this function with
    a non-console application as it's
    automatically set up for console
    applications.

***************************************)

    Function Start_Primary_Sound_Buffer( Handle: Hwnd ): Integer_Type;

(***************************************

  Function:  Finish primary sound buffer.

    This function can be called at the
    conclusion of the program to close
    up the primary buffer.

***************************************)

    Function Finish_Primary_Buffer: Integer_Type;

(***************************************

  Function:  Commit deferred settings.

    Currently does nothing and is
    included solely for the purpose of
    mirroring the Windows interface.
    Deferred setting not currently
    supported.

***************************************)

    Function Commit_Deferred_Settings: Integer_Type;

(***************************************

  Function:  Initialize sound.

    This is the constructor method of
    the sound buffer.  It initializes
    all it's internal variables.

***************************************)

    Function Initialize_Sound( Var Sound: Buffer2 ): Integer_Type;

(***************************************

  Function:  Uninitialize sound.

    This is the destructor method of the
    sound buffer.  It returns all the
    internal data back to the system and
    decommissions the sound structure.

***************************************)

    Function Uninitialize_Sound( Var Sound: Buffer2 ): Integer_Type;

(***************************************

  Function:  Load wave.

    This function is called to read in
    the data for the sound buffer from a
    wave file.  If the buffer3D flag is
    true, it's considered a 3-
    Dimensional sound object, otherwise
    it's a normal sound object.

***************************************)

    Function Load_Wave( Var Sound: Buffer2; File_Name: String; Buffer3D: Boolean ): Integer_Type;

(***************************************

  Function:  Unload Wave.

    This function clears the wave so
    that it can be re-used. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Unload_Wave( Var Sound: Buffer2 ): Integer_Type;

(***************************************

  Function:  Start sound.

    This function starts the sound
    playing on the system.  If looping
    is set, the sound will immediately
    repeat after it's finished until
    it's called off by stop_sound or the
    sound system is decommissioned at
    program end.

***************************************)

    Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): Integer_Type;

(***************************************

  Function:  Stop sound.

    This function will stop the
    specified sound sample from playing
    if it's still playing.

***************************************)

    Function Stop_Sound( Var Sound: Buffer2 ): Integer_Type;

(***************************************

  Function:  Set volume.

    This function sets the volume of
    Sound sample.  A negative volume is
    supposed to reduce the sound while a
    positive volumn will have no effect.
    Volume should range from -10000 to
    0.  The function returns zero if
    successful, otherwise an error code.

    This value does not work with 3-
    Dimensional sounds.

***************************************)

    Function Set_Volume( Var Sound: Buffer2; Volume: LongInt ): Integer_Type;

(***************************************

  Function:  Set frequency.

    This function changes the frequency
    of the sound sample.  A frequency of
    0 is normal, otherwise it should be
    in the range of 100 to 10000.  Small
    values slow it down,  while large
    values speed it up.  It returns zero
    if successful, otherwise an error
    code.

    This value does not work with 3-
    Dimensional sounds.

***************************************)

    Function Set_Frequency( Var Sound: Buffer2; Frequency: DWord ): Integer_Type;

(***************************************

  Function:  Set Pan.

    This function adjusts the speaker in
    which the sound is loudest.  A
    negative value decreases the sound
    in the left speaker giving the
    impression the sound is coming from
    the right side, while a positive
    value decreases the sound in the
    right speaker, giving the impression
    the sound is coming from the left
    side.  It returns zero if success-
    ful, otherwise an error code.

    This does not work with 3D sounds.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): Integer_Type;

(***************************************

  Function:  Get parameters.

    This function returns the 3-
    Dimensional parameters if the sound
    sample is a 3D type.  If not, it
    will return with an error code and
    the data structure remains un-
    effected.

***************************************)

    Function Get_Parameters( Var Sound: Buffer2; Var Data: Data_3D_Type ): Integer_Type;

(***************************************

  Function:  Set cone angles.

    This function sets the cone angle
    for the  supplied sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Cone_Angles( Var Sound: Buffer2; InsideAngle, OutsideAngle: Dword; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set cone orientation.

    This function sets the orientation
    (direction) for the supplied sound
    sample.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Cone_Orientation( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set cone outside volume.

    This function sets the outside
    volume level for the supplied sound
    sample.  The value should range from
    -10000 to 0.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Cone_Outside_Volume( Var Sound: Buffer2; Volume: LongInt; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set maximum distance.

    This function sets the maximum
    distance for the supplied sound
    sample.  If the distance is further
    than this, the sound is inaudible.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Set_Maximum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set minimum distance.

    This function sets the minimum
    distance for the supplied sound
    sample.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Set_Minimum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set 3-Dimensional Mode.

    This function sets the 3-D mode for
    the sound sample.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Set_3DMode( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set position.

    This function sets the position for
    the sound sample source.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Position( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set velocity.

    This function sets the velocity
    factor for the sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Velocity( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): Integer_Type;

(*************************************************

  Function:  Set Listener Distance Calculation method.

    This function sets the distance calculation
    method for the sound calculation.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Set_Listener_Distance_Calculation_Method( Method: Distance_Calculation_Type ): Integer_Type;

(*************************************************

  Function:  Set listener distance factor.

    This function sets the listener distance
    factor in the primary buffer.  This is the
    volume drop that occures with greater distance
    between the sound source and the listener.

*************************************************)

    Function Set_Listener_Distance_Factor( Factor: Single; Immediate: Boolean ): Integer_Type;

(*************************************************

  Function:  Set listener doppler factor.

    This function sets the listener doppler factor
    in the primary buffer.  The doppler factor
    effects the distortion in sound caused by it's
    movement towards or away from the listening
    subject.

*************************************************)

    Function Set_Listener_Doppler_Factor( Factor: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Get listener parameters.

    This function attempts to get the
    listener parameters from the primary
    buffer.  If the primary buffer
    doesn't support 3-D sounds,  it
    returns an error code.

***************************************)

    Function Get_Listener_Parameters( Var Data: Data_Listener_Type ): Integer_Type;

(***************************************

  Function:  Set listener orientation.

    This function sets the orientation
    of the listener.  For most
    applications it won't be changed as
    it's usually defaulted to directly
    towards the front speakers.

***************************************)

    Function Set_Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top: Single;
                                       Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set listener position.

    This function sets the listener
    position relative to the speakers.
    For most applications, it won't be
    changed as it's usually in front of
    the speakers.

***************************************)

    Function Set_Listener_Position( X, Y, Z: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set roll-off factor.

    This function changes the roll off
    factor of the primary buffer.  This
    value should be only between 0 and
    10.  It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Set_Listener_RollOffFactor( Factor: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set listener velocity.

    This function changes the velocty of
    the listener as a vector.  The
    velocity of the listener can have an
    effect on the sound pitch as well as
    the velocity of the sound productor.

    See doppler effect.

***************************************)

    Function Set_Listener_Velocity( X, Y, Z: Single; Immediate: Boolean ): Integer_Type;

(***************************************

  Function:  Set sound medium.

    This function lets you change the
    sound medium and temperature which
    can have an effect on the doppler
    reading.  Temperature can vary from
    -100 to 100.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Sound_Medium( New_Medium: Sound_Medium_Type; Temperature: Integer ): Integer_Type;

(***************************************

  Function:  Set Roll-Off Factor.

   This function does nothing and is
   only included for compatability with
   the other sound systems.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ErrorBse;

    Const
     { This defines the speed of sound in air at 0 degrees Celcius }
      Speed_Of_Sound_In_Air = 331.3;  {m/s}

     { This defines the speed of sound in water at 0 degrees Celcius }
      Speed_Of_Sound_In_Water = 1403.0;  {m/s}

     { This defines the speed of sound in space at 0 degress Celcius }
      Speed_Of_Sound_In_Space = 0.0;  {m/s}

    Var
     { Holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     { Holds the current sound velocity }
      Sound_Velocity_In_Medium: My_Real_Type;

     {$IfDef Trace}
     { Defines a trace file if needed }
      Trace_file: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer2 - Start.

    This method starts the buffer
    object, initializing it's most
    important internal variables.

***************************************)

    Constructor Buffer2.Start( Var My_Result: Integer_Type );
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Buffer2.Start starting' );
       {$EndIf}
        My_Result := 0;
        Semaphore_Object_Type.Initialize( My_Result );
       { Initialize internal variables }
        Sample := Nil;
        Length := 0;
        Bits_Per_Sample := 0;
        Samples_Per_Second := 0;
        Length_In_MS := 0;
        Wave_Format := 0;
        Channels := 0;
        Frequency_Value := 0;
        Type3D := False;
        FillChar( Resample, SizeOf( Resample ), #0 );
        Data3D.Position := Zero_Vector;
        Data3D.Velocity := Zero_Vector;
        Data3D.Orientation.X := 0.0;
        Data3D.Orientation.Y := 0.0;
        Data3D.Orientation.Z := 1.0;
        Data3D.Orientation.W := 0.0;
        Normalize( Data3D.Orientation );
        Data3D.Minimum_Distance := 1.0;
        Data3D.Maximum_Distance := 1.0e9;
        Data3D.Mode := 0;
        Data3D.Inside_Cone_Angle := 360;
        Data3D.Outside_Cone_Angle := 360;
        Data3D.Cone_Outside_Volume := 0;
        For Indexer := 1 to Default_Channels do
          Volume_Array[ Indexer ] := 255;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Buffer2.Start finished with ', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  Buffer2 - Finish.

    This method is called to end use of
    the buffer object.

***************************************)

    Destructor Buffer2.Finish;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Buffer2.Finish starting' );
       {$EndIf}
        My_Result := 0;
        Semaphore_Object_Type.Uninitialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Buffer2.Finish:  Uninitialize error ', My_Result );
             {$EndIf}
            End;
       { Free any internal memory that's being used }
        If Sample <> Nil
          then
            FreeMem( Sample, Length );
        Sample := Nil;
        Length := 0;
        Bits_Per_Sample := 0;
        Samples_Per_Second := 0;
        Length_In_MS := 0;
        Wave_Format := 0;
        Channels := 0;
        Type3D := False;
        If Resample.Sample <> Nil
          then
            Begin
              FreeMem( Resample.Sample, Resample.Length );
              Resample.Sample := Nil;
              Resample.Length := 0;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Buffer2.Finish finished with ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Destroy Buffer.

    This method destroys the sound
    buffer, allowing it to be reused. It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Buffer2.DestroyBuffer: Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Buffer2.DestroyBuffer starting' );
       {$EndIf}
        My_Result := 0;
        If Resample.Sample <> Nil
          then
            Begin
              FreeMem( Resample.Sample, Resample.Length );
              Resample.Sample := Nil;
              Resample.Length := 0;
            End;
        DestroyBuffer := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Buffer2.DestroyBuffer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Finish primary buffer.

    As previously defined.

***************************************)

    Function Finish_Primary_Buffer: Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Finish_Primary_Buffer starting' );
       {$EndIf}
        My_Result := 0;

{ Unfinished }

        Finish_Primary_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Finish_Primary_Buffer finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start sound.

    As previously defined.

***************************************)

    Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Sound starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Start_Sound := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Start_Sound finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Stop sound.

    As previously defined.

***************************************)

    Function Stop_Sound( Var Sound: Buffer2 ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Sound starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Stop_Sound := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Stop_Sound finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Load wave.

    As previously defined.

***************************************)

    Function Load_Wave( Var Sound: Buffer2; File_Name: String; Buffer3D: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Load_Wave starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Load_Wave := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Load_Wave finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Commit deferred settings.

    As previously defined.

***************************************)

    Function Commit_Deferred_Settings: Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Commit_Deferred_Settings starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Commit_Deferred_Settings := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Commit_Deferred_Settings finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get listener parameters.

    As previously defined.

***************************************)

    Function Get_Listener_Parameters( Var Data: Data_Listener_Type ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Listener_Parameters starting' );
       {$EndIf}
        My_Result := 0;
        FillChar( Data, SizeOf( Data ), #0 );

{Unfinished}

        Get_Listener_Parameters := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Listener_Parameters finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener distance factor.

    As previously defined.

***************************************)

    Function Set_Listener_Distance_Factor( Factor: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Distance_Factor starting' );
       {$EndIf}
        My_Result := 0;
        If Factor <= 0.0001
          then
            Factor := 0.0001;

{Unfinished}

        Set_Listener_Distance_Factor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Distance_Factor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener doppler factor.

    As previously defined.

***************************************)

    Function Set_Listener_Doppler_Factor( Factor: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Doppler_Factor starting' );
       {$EndIf}
        My_Result := 0;
       { Put factor withing the range of 0 to 10 }
        If Factor > 10.0
          then
            Factor := 10.0
          else
            If Factor < 0.0
              then
                Factor := 0.0;

{Unfinished}

        Set_Listener_Doppler_Factor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Doppler_Factor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener orientation.

    As previously defined.

***************************************)

    Function Set_Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top: Single;
                                       Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Orientation starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Set_Listener_Orientation := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Orientation finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener position.

    As previously defined.

***************************************)

    Function Set_Listener_Position( X, Y, Z: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Position starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Set_Listener_Position := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Position finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener roll-off factor.

    As previously defined.

***************************************)

    Function Set_Listener_RollOffFactor( Factor: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_RolloffFactor starting' );
       {$EndIf}
        My_Result := 0;
        If Factor < 0.0
          then
            Factor := 0.0
          else
            If Factor > 10.0
              then
                Factor := 10.0;

{Unfinished}

        Set_Listener_RollOffFactor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_RolloffFactor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener velocity.

    As previously defined.

***************************************)

    Function Set_Listener_Velocity( X, Y, Z: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Velocity starting' );
       {$EndIf}
        My_Result := 0;

{Unfinished}

        Set_Listener_Velocity := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Velocity finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Initialize sound.

    As previously defined.

***************************************)

    Function Initialize_Sound( Var Sound: Buffer2 ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Sound starting' );
       {$EndIf}
        My_Result := 0;
        Sound.Start( My_Result );

{Unfinished}

        Initialize_Sound := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Sound finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Uninitialize sound.

    As previously defined.

***************************************)

    Function Uninitialize_Sound( Var Sound: Buffer2 ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize_Sound starting' );
       {$EndIf}
        Sound.Finish;

{Unfinished}

        Uninitialize_Sound := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize_Sound finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Unload wave.

    As previously defined.

***************************************)

    Function Unload_Wave( Var Sound: Buffer2 ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Unload_Wave starting' );
       {$EndIf}
       { Free up the buffer if using }
        My_Result := Sound.DestroyBuffer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnLoad_Wave: DestroyBuffer error ', My_Result );
             {$EndIf}
            End;
       { Free up the memory }
        If Sound.Sample <> Nil
          then
            Begin
              FreeMem( Sound.Sample, Sound.Length );
              Sound.Sample := Nil;
              Sound.Length := 0;
            End;
        Unload_Wave := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Unload_Wave finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set volume.

    As previously defined.

***************************************)

    Function Set_Volume( Var Sound: Buffer2; Volume: LongInt ): Integer_Type;
      Var
        My_Result: Integer_Type;
        Hold,
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Volume starting' );
       {$EndIf}
        My_Result := 0;
        If Volume < -10000
          then
            Volume := -10000
          else
            If Volume > 0
              then
                Volume := 0;
        If not Sound.Type3D
          then
            Begin
             { Set set the same volume level across all the channels }
              Hold := Byte( ( ( 10000 + Volume ) * 255 ) div 10000 );
              For Indexer := 1 to Default_Channels do
                Sound.Volume_Array[ Indexer ] := Hold;
            End
          else
            FillChar( Sound.Volume_Array, SizeOf( Sound.Volume_Array ), #0 );
        Set_Volume := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Volume finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set frequency.

    As previously defined.

***************************************)

    Function Set_Frequency( Var Sound: Buffer2; Frequency: DWord ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Frequency starting' );
       {$EndIf}
        My_Result := 0;
        If Frequency <> 0
          then
            If Frequency < 100
              then
                Frequency := 100
              else
                If Frequency > 100000
                  then
                    Frequency := 100000;
        If not Sound.Type3D
          then
            Sound.Frequency_Value := Frequency;
        Set_Frequency := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Frequency finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set pan.

    As previously defined.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): Integer_Type;
      Var
        Left_Hold,
        Right_Hold,
        Center_Hold: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Pan starting' );
       {$EndIf}
        My_Result := 0;
        If Factor < -10000
          then
            Factor := -10000
          else
            If Factor > 10000
              then
                Factor := 10000;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, ' --- Factor is ', Factor );
       {$EndIf}
        If not Sound.Type3D
          then
            Begin
             { Se calculate the sound for the front 3 channels }
              Right_Hold := ( ( ( 10000 + Factor ) * 255 ) div 20000 );
              Left_Hold := 255 - Byte( Right_Hold );
              Center_Hold := ( ( ( 10000 - Abs( Factor ) ) * 255 ) div 10000 );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, ' --- Left volume is ', Left_Hold );
              TWriteLnInt( Trace_File, ' --- Right volume is ', Right_Hold );
              TWriteLnInt( Trace_File, ' --- Center volume is ', Center_Hold );
             {$EndIf}
             { Then assign the values for the various possiblities }
             { Front Left }
              Sound.Volume_Array[ 1 ] := Byte( Left_Hold );
             { Front Right }
              Sound.Volume_Array[ 2 ] := Byte( Right_Hold );
             { Center Front }
              Sound.Volume_Array[ 3 ] := Byte( Center_Hold );
             { Low frequency }
              Sound.Volume_Array[ 4 ] := Byte( Center_Hold );
             { Side Left }
              Sound.Volume_Array[ 5 ] := Byte( Left_Hold );
             { Side Right }
              Sound.Volume_Array[ 6 ] := Byte( Right_Hold );
             { Back Left }
              Sound.Volume_Array[ 7 ] := Byte( Left_Hold shr 1 );
             { Back Right }
              Sound.Volume_Array[ 8 ] := Byte( Right_Hold shr 1 );
            End;
        Set_Pan := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Pan finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get parameters.

    As previously defined.

***************************************)

    Function Get_Parameters( Var Sound: Buffer2; Var Data: Data_3D_Type ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Parameters starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            Data := Sound.Data3D;
        Get_Parameters := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Parameters finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone angles.

    As previously defined.

***************************************)

    Function Set_Cone_Angles( Var Sound: Buffer2; InsideAngle, OutsideAngle: Dword; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Cone_Angles starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            With Sound.Data3D do
              Begin
                Inside_Cone_Angle := InsideAngle;
                Outside_Cone_Angle := OutsideAngle;
              End;
        Set_Cone_Angles := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Cone_Angles finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone orientation.

    As previously defined.

***************************************)

    Function Set_Cone_Orientation( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Cone_Orientation starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            With Sound.Data3D do
              Begin
                Orientation.X := X;
                Orientation.Y := Y;
                Orientation.Z := Z;
                Orientation.W := 0;
                Normalize( Orientation );
              End;
        Set_Cone_Orientation := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Cone_Orientation finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone outside volume.

    As previously defined.

***************************************)

    Function Set_Cone_Outside_Volume( Var Sound: Buffer2; Volume: LongInt; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Cone_Outside_Volume starting' );
       {$EndIf}
        My_Result := 0;
        If Volume > 0
          then
            Volume := 0
          else
            If Volume < -10000
              then
                Volume := -10000;
        If Sound.Type3D
          then
            Sound.Data3D.Cone_Outside_Volume := Volume;
        Set_Cone_Outside_Volume := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Cone_Outside_Volume finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set maximum distance.

    As previously defined.

***************************************)

    Function Set_Maximum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Maximum_Distance starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            Sound.Data3D.Maximum_Distance := Distance;
        Set_Maximum_Distance := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Maximum_Distance finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set minimum distance.

    As previously defined.

***************************************)

    Function Set_Minimum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Minimum_Distance starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            Sound.Data3D.Minimum_Distance := Distance;
        Set_Minimum_Distance := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Minimum_Distance finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set 3-Dimensional mode.

    As previously defined.

***************************************)

    Function Set_3DMode( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_3DMode starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            Sound.Data3D.Mode := Mode;
        Set_3DMode := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_3DMode finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set position.

    As previously defined.

***************************************)

    Function Set_Position( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Position starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            With Sound.Data3D do
              Begin
                Position.X := X;
                Position.Y := Y;
                Position.Z := Z;
                Position.W := 0.0;
              End;
        Set_Position := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Position finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set velocity.

    As previously defined.

***************************************)

    Function Set_Velocity( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Velocity starting' );
       {$EndIf}
        My_Result := 0;
        If Sound.Type3D
          then
            With Sound.Data3D do
              Begin
                Velocity.X := X;
                Velocity.Y := Y;
                Velocity.Z := Z;
                Velocity.W := 0.0;
              End;
        Set_Velocity := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Velocity finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Set Listener Distance Calculation method.

    As previously defined.

***********************************************************)

    Function Set_Listener_Distance_Calculation_Method( Method: Distance_Calculation_Type ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Distance_Calculation_Method starting' );
       {$EndIf}
        My_Result := 0;

{ Unfinished }

        Set_Listener_Distance_Calculation_Method := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Listener_Distance_Calculation_Method finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set sound medium.

    As previously defined.

***************************************)

    Function Set_Sound_Medium( New_Medium: Sound_Medium_Type; Temperature: Integer ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Sound_Medium starting' );
       {$EndIf}
        My_Result := 0;
       { Check for valid temperatures }
        If ( Temperature < -100 ) or ( Temperature > 100 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Sound_Medium exiting, invalid parameter' );
             {$EndIf}
              Set_Sound_Medium := Invalid_Parameter;
              Exit;
            End;
       { Perform the calculations and set variables }
        Case New_Medium of
          Air:
            Sound_Velocity_In_Medium := Speed_Of_Sound_In_Air + ( 0.606 * Temperature );
          Water:
            Sound_Velocity_In_Medium := Speed_Of_Sound_In_Water + ( 2.75 * Temperature );
          Space:
            Sound_Velocity_In_Medium := Speed_Of_Sound_In_Space;
        End; {Case}
(*
        Sound_Medium := New_Medium;
        Temperature := Temperature;
*)
        Set_Sound_Medium := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Sound_Medium finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start primary sound buffer.

    As previously defined.

***************************************)

    Function Start_Primary_Sound_Buffer( Handle: Hwnd ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Primary_Sound_Buffer starting' );
       {$EndIf}
        My_Result := 0;

{ Unfinished }

        Start_Primary_Sound_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Start_Primary_Sound_Buffer finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set Roll-Off Factor.

    As previously defined.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_RolloffFactor starting' );
       {$EndIf}
        Set_RolloffFactor := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_RolloffFactor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure deallocates the
    unit's internal structures.

***************************************)

    Procedure Exit_Procedure; Far;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'DosSound.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'DosSound.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initialize all of the
    Unit's internal data structures.

***************************************)

    Procedure Initialize;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Set up exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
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
    WriteOut( 'DosSound starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'DOSSound.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'DosSound started' );
   {$EndIf}
  End.


