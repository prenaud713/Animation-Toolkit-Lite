(*****************************************************************************

  Unit OpenAL Sound.
    Version 1.22

  This unit encapulates a Sound System for supporting platforms that can work
    simularly to the WinSound, OS2Sound and LnxSound units.

  Purpose:
    Handles internal specifics for the OpenAL sound system.

  How it works:
    Uses OpenAL to allow playing of sounds.

  Features:
    Designed to mirror the other units, even though it doesn't support all the
      same features, to make cross coding easier.
    Supports 7.1 surround sound internally, but is limited by the ability of
      the sound driver to deliver full benefits.

  Limitations:
    OpenAL offically supports a very limited amount of channels for the sound
      samples...  Mono or Stereo.
    OpenAL offers minimal programmer control over playback Sample rate,
      Sample_Size,  Channels used, etc.
    OpenAL has no support for panning.

  Notes:
    OpenAL has much finer control of indivisual sound sources than the other
      units.

  Authors:
    Paul Renaud - 2018-2023.

  Versions:
     1.00 - Original version.
     1.10 - Updated code for sound overlapping. (Eliminates stutter when
             repeating same sound quickly)
     1.20 - Updated unit to use FileIO unit for file Input/Output.
     1.21 - Added minor improvements.
     1.22 - More minor improvements.

  Compilers:
    FreePascal versions 3+
    Virtual Pascal versions 2.1+

  Platforms:
    Linux Intel(32/64)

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

Unit OALSound;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   { Stop compiling for unsupported operating systems }
    {$IfNDef Linux}
     Not yet implemented.
    {$EndIf}

    Uses
     {$IfDef FreePascal}
      OpenAL,
     {$EndIf}
      Semaphor;

    Const
     { These are the mode values }
      DS3DMode_Normal = 0;
      DS3DMode_HeadRelative = 1;
      DS3DMode_Disable = 2;

     { This defines the maximum Sources }
      Max_Sources = 3;

    Type
     { This defined needed elements }
     {$IfDef FreePascal}
      HWnd = LongWord;
     {$EndIf}
     {$IfDef SpeedPascal}
      HWnd = LongInt;
      DWord = LongWord;
     {$EndIf}
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
      HWnd = LongInt;
      DWord = LongWord;
      ALuInt = LongWord;
      PALcDevice = Pointer;
      PALcContext = Pointer;
     {$EndIf}

     { This defines a point }
      Point_Type = packed Record
                     X,
                     Y,
                     Z: Single;
                   End;

     { This type defines the method of calculating distance volume }
      Distance_Calculation_Type = ( Linear, Exponent, Inverse );

     { This type defines the values returned by Get_Parameters }
      Data_3D_Type = packed Record
                       Position,
                       Velocity,
                       Orientation: Point_Type;
                       Minimum_Distance,
                       Maximum_Distance: Single;
                       Mode,
                       Inside_Cone_Angle,
                       Outside_Cone_Angle: LongWord;
                       Cone_Outside_Volume: LongInt;
                     End;

     { This is the data structure that stores the sound buffer }
      Buffer2 = Object( Semaphore_Object_Type )
                  Constructor Start( Var My_Result: LongInt );
                  Destructor Finish;
                 Private
                  Sample: Pointer;
                  Length: LongWord;
                  Length_In_MS,
                  Bits_Per_Sample,
                  Samples_Per_Second: LongInt;
                  Wave_Format: Word;
                  Channels,
                  Current_Source: Byte;
                  My_Buffer: ALuInt;
                  My_Sources: packed Array[ 1..Max_Sources ] of ALuInt;
                  Data3D: Data_3D_Type;
                  Function Create3DBuffer: LongInt;
                  Function CreateBuffer: LongInt;
                  Function DestroyBuffer: LongInt;
                  Function FillBuffer: LongInt;
                  Function Load_Wave_Internal( FileName: String ): LongInt;
                End;

     { This defines the sound medium }
      Sound_Medium_Type = ( Air, Water, Space );

     { This type defines the values returned by Get_Listener_Parameters }
      Data_Listener_Type = packed Record
                             Position,
                             Velocity,
                             Orientation_Top,
                             Orientation_Front: Point_Type;
                             Doppler_Factor,
                             Distance_Factor,
                             Roll_Off_Factor,
                             Sound_Velocity_In_Medium: Single;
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
    applications by the animation
    system.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Start_Primary_Sound_Buffer( Handle: Hwnd ): LongInt;

(***************************************

  Function:  Finish primary sound buffer.

    This function can be called at the
    conclusion of the program to close
    up the primary buffer.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Finish_Primary_Buffer: LongInt;

(***************************************

  Function:  Commit deferred settings.

    This function is included solely for
    the purpose of mirroring the Windows
    interface. It does nothing and
    returns zero.

    Deferred settings are not currently
    supported.

***************************************)

    Function Commit_Deferred_Settings: LongInt;

(***************************************

  Function:  Initialize sound.

    This is the constructor method of
    the sound buffer.  It initializes
    all the internal variables.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Initialize_Sound( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Uninitialize sound.

    This is the destructor method of the
    sound buffer.  It returns all the
    internal data blocks back to the
    system and decommissions the sound
    structure.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Uninitialize_Sound( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Load wave.

    This function is called to read in
    the data for the sound buffer from a
    wave file.  If the buffer3D flag is
    true, it's considered a 3-d sound
    object, otherwise it's a normal
    sound object.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Load_Wave( Var Sound: Buffer2; File_Name: String; Buffer3D: Boolean ): LongInt;

(***************************************

  Function:  Unload Wave.

    This function clears the wave so
    that it can be re-used. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Unload_Wave( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Start sound.

    This function starts the sound
    playing on the system.  If looping
    is set, the sound will immediately
    repeat after it's finished until
    it's called off by stop_sound or the
    sound system is decommissioned at
    program end.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;

(***************************************

  Function:  Stop sound.

    This function will stop the
    specified sound sample from playing
    if it's still playing.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Stop_Sound( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Set volume. (or Gain)

    This function sets the volume of the
    sound sample.  A negative volume is
    supposed to reduce the sound while a
    positive volumn will have no effect.
    Volume should range from -10000 to
    0.  The function returns zero if
    successful, otherwise an error code.

    This value does not work with 3-d
    sounds.

***************************************)

    Function Set_Volume( Var Sound: Buffer2; Volume: LongInt ): LongInt;

(***************************************

  Function:  Set frequency. (or Pitch)

    This function changes the frequency
    of the sound sample.  A frequency of
    0 is normal, otherwise it should be
    in the range of 100 to 10000.  Small
    values slow it down,  while large
    values speed it up.  It returns zero
    if successful, otherwise an error
    code.

    This value does not work with 3-d
    sounds.

***************************************)

    Function Set_Frequency( Var Sound: Buffer2; Frequency: DWord ): LongInt;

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
    that the sound is coming from the
    left side.  It returns zero if
    successful, otherwise an error code.

    This does not work with 3-d sounds.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): LongInt;

(***************************************

  Function:  Get parameters.

    This function returns the sound
    parameters as defined in the
    Data_3D_Type.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Get_Parameters( Var Sound: Buffer2; Var Data: Data_3D_Type ): LongInt;

(***************************************

  Function:  Set cone angles.

    This function sets the cone angle
    for the supplied sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Cone_Angles( Var Sound: Buffer2; InsideAngle, OutsideAngle: Dword; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set cone orientation.

    This function sets the orientation
    (direction) for the supplied sound
    sample.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Set_Cone_Orientation( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set cone outside volume.

    This function sets the outside
    volume level for the supplied sound
    sample.  The value should range from
    -10000 to 0.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Cone_Outside_Volume( Var Sound: Buffer2; Volume: LongInt; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set maximum distance.

    This function sets the maximum
    distance for the supplied sound
    sample.  If the distance is further
    than this, the sound is inaudible.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Set_Maximum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set minimum distance.

    This function sets the minimum
    distance for the supplied sound
    sample.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Set_Minimum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set 3-Dimensional Mode.

    This function sets the 3-D mode for
    the sound sample.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Set_3DMode( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set position.

    This function sets the position for
    the sound sample source.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Position( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set velocity.

    This function sets the velocity
    factor for the sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Velocity( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;

(***********************************************************

  Function:  Set Listener Distance Calculation method.

    This function sets the distance calculation method for
    the sound calculation.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Set_Listener_Distance_Calculation_Method( Method: Distance_Calculation_Type ): LongInt;

(*************************************************

  Function:  Set listener distance factor.

    This is unsupported as it doesn't exist in
      OpenAL.

*************************************************)

    Function Set_Listener_Distance_Factor( Factor: Single; Immediate: Boolean ): LongInt;

(*************************************************

  Function:  Set listener doppler factor.

    This function sets the listener doppler factor
    in the primary buffer.  The doppler factor
    effects the distortion in sound caused by it's
    movement towards or away from the listening
    subject.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Set_Listener_Doppler_Factor( Factor: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Get listener parameters.

    This function attempts to get the
    listener parameters from the primary
    buffer.  If the primary buffer
    doesn't support 3-D sounds, it
    returns an error code.

***************************************)

    Function Get_Listener_Parameters( Var Data: Data_Listener_Type ): LongInt;

(***************************************

  Function:  Set listener orientation.

    This function sets the orientation
    of the listener.  For most
    applications it won't be changed as
    it's usually defaulted to directly
    towards the front speakers.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set listener position.

    This function sets the listener
    position relative to the speakers.
    For most applications, it won't be
    changed as it's usually in front of
    the speakers.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Listener_Position( X, Y, Z: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set Roll-off factor.

    This function is unsupported as it
    doesn't exist in OpenAL.  However,
    there is a Roll-Off-Factor for the
    sound source.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Listener_RollOffFactor( Factor: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set listener velocity.

    This function changes the velocty of
    the listener as a vector.  The
    velocity of the listener can have an
    effect on the sound pitch as well as
    the velocity of the sound productor.

    See doppler effect.

    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Set_Listener_Velocity( X, Y, Z: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set sound medium.

    This function lets you change the
    sound medium and temperature which
    can have an effect on the doppler
    reading.  Temperature can vary from
    -100 to 100.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Sound_Medium( New_Medium: Sound_Medium_Type; Temperature: Integer ): LongInt;

(***************************************

  Function:  Set Roll-Off Factor.

   This function changes the roll-off
   factor of the sound source.  This
   value should be only between 0 and
   10.  It returns zero if successful,
   otherwise an error code.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    Const
     { additional error codes }
      Unavailable = 5;
      Memory_Array_Full = 1001;

     { This is used internally }
      Identity = 308534256;

     { This defines the speed of sound in air at 0 degrees Celcius }
      Speed_Of_Sound_In_Air = 331.3; {m/s}

     { This defines the speed of sound in water at 0 degrees Celcius }
      Speed_Of_Sound_In_Water = 1403.0; {m/s}

     { This defines the speed of sound in space at 0 degress Celcius }
      Speed_Of_Sound_In_Space = 0.0; {m/s}

     { These are predefined for use }
      Zero_Point: Point_Type = ( X:0.0; Y:0.0; Z:0.0 );
      Default_Position: Point_Type = ( X:0.0; Y:0.0; Z:1.0 );
      Default_Vector: Point_Type = ( X:0.0; Y:1.0; Z:0.0 );

    Type
     { This object takes care of the primary buffer }
      Buffer1_Pointer = ^Buffer1_Type;
      Buffer1_Type = Object( Semaphore_Object_Type )
                       Sound_Device: PALcDevice;
                       Device_Context: PALcContext;
                       Listener_Data: Data_Listener_Type;
                       Constructor Start( Var My_Result: LongInt );
                       Destructor Finish;
                       Function Invalid_Structure: Boolean;
                       Function Load_Wave( Var Sound: Buffer2; FileName: String; Buffer3D: Boolean ): LongInt;
                       Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;
                       Function Start_Sound_Internal( Var Sound: Buffer2; Looping: Boolean ): LongInt;
                       Function Stop_Sound( Var Sound: Buffer2 ): LongInt;
                       Function Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt;
                       Function Valid_Structure: Boolean;
                      Private
                       ID: LongInt;
                     End;

     { This defines the identifier of a chunk - DO NOT CHANGE! }
      ID_Type = packed Array[ 0 .. 3 ] of Char;

    Var
     { This pointer holds the old exit procedure address }
      Old_Exit_Procedure: Pointer;

     { This holds the primary buffer }
      Primary_Buffer: Buffer1_Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf} {Trace}

   {$IfDef VirtualPascal}
    Type
     { Defined for compiling purposes only.  NOT CORRECT! }
      ALSizeI = LongInt;
      ALFloat = Single;
      ALEnum = ( AL_Linear_Distance_Clamped, AL_Exponent_Distance_Clamped,
                 AL_Inverse_Distance_Clamped, AL_None, AL_Format_Mono8,
                 AL_Format_Stereo8, AL_Format_Quad8, AL_Format_51Chn8,
                 AL_Format_61Chn8, AL_Format_71Chn8, AL_Format_Mono16,
                 AL_Format_Stereo16, AL_Format_Quad16, AL_Format_51Chn16,
                 AL_Format_61Chn16, AL_Format_71Chn16, AL_Format_Quad32,
                 AL_Format_51Chn32, AL_Format_61Chn32, AL_Format_71Chn32 );

    Var
     { Defined for compiling purposes only.  NOT CORRECT! }
      ALGetError: Function: LongInt;
      ALDopplerFactor: Procedure( Value: ALFloat );
      ALListenerFv: Procedure( Value1: ALuInt; Value2: Pointer );
      ALListener3F: Procedure( Value1: ALuInt; Value2, Value3, Value4: ALFloat );
      ALSourceF: Procedure( Value1, Value2: ALuInt; Value3: ALFloat );
      ALSourceI: Procedure( Value1, Value2, Value3: ALuInt );
      ALSource3F: Procedure( Value1, Value2: ALuInt; Value3, Value4, Value5: ALFloat );
      ALDistanceModel: Procedure( Method: ALEnum );
      ALSpeedOfSound: Procedure( Value: ALFloat );
      ALcOpenDevice: Function( Value: Pointer ): Pointer;
      AlcCreateContext: Function( Value1, Value2: Pointer ): Pointer;
      ALcMakeContextCurrent: Function( Value: Pointer ): Boolean;
      ALcDestroyContext: Procedure( Value: Pointer );
      AlcCloseDevice: Function( Value: Pointer ): Boolean;
      ALSourcePlay: Procedure( Value: ALuInt );
      ALSourceStop: Procedure( Value: ALuInt );
      ALGenSources: Procedure( Value1: ALuInt; Value2: Pointer );
      ALDeleteSources: Procedure( Value1: ALuInt; Value2: Pointer );
      ALDeleteBuffers: Procedure( Value1: ALuInt; Value2: Pointer );
      ALBufferData: Procedure( Value1: ALuInt; Value2: ALEnum; Value3: Pointer; Value4: ALuInt; Value5: ALSizeI );
      ALGenBuffers: Procedure( Value: ALuInt; Value2: Pointer );

    Const
     { Defined for compiling purposes only.  NOT CORRECT! }
      AL_True = 1;
      AL_False = 0;
      AL_No_Error = 0;
      AL_Position = 1;
      AL_Velocity = 2;
      AL_Direction = 3;
      AL_Orientation = 4;
      AL_Gain = 5;
      AL_Pitch = 6;
      AL_Looping = 13;
      AL_Cone_Inner_Angle = 7;
      AL_Cone_Outer_Angle = 8;
      AL_Cone_Outer_Gain = 9;
      AL_Max_Distance = 10;
      AL_Source_Relative = 11;
      AL_RollOff_Factor = 12;
      AL_Buffer = 14;

   {$EndIf} {VP}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start primary sound buffer.

    As previously defined.

***************************************)

    Function Start_Primary_Sound_Buffer( Handle: Hwnd ): LongInt;
      Const
        Title = 'Start_Primary_Sound_Buffer';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for unallocated buffer }
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Error, Unallocated primary buffer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OALSound.' + Title + ': Primary_Buffer unallocated', Invalid_Parameter );
             {$EndIf}
              RunError( Invalid_Parameter );
            End;
       { If the primary buffer is already set, unset it }
       {$IfDef FreePascal}
        My_Result := Finish_Primary_Buffer();
       {$Else}
        My_Result := Finish_Primary_Buffer;
       {$EndIf}
       { Set up the new primary buffer }
        Primary_Buffer^.Start( My_Result );
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer^.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Primary_Buffer^.Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Start_Primary_Sound_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Finish primary buffer.

    As previously defined.

***************************************)

    Function Finish_Primary_Buffer: LongInt;
      Const
        Title = 'Finish_Primary_Buffer';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        My_Result := 0;
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Finish_Primary_Buffer := 0;
              Exit;
            End;
       { Finish the primary buffer }
        Primary_Buffer^.Finish;
       { Set the result }
        Finish_Primary_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start sound.

    As previously defined.

***************************************)

    Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;
      Const
        Title = 'Start_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Start_Sound := 0;
              Exit;
            End;
       { Start the sound playing }
        My_Result := Primary_Buffer^.Start_Sound( Sound, Looping );
       { Set the return code }
        Start_Sound := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Stop sound.

    As previously defined.

***************************************)

    Function Stop_Sound( Var Sound: Buffer2 ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Sound starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Stop_Sound exiting, Invalid structure' );
             {$EndIf}
              Stop_Sound := 0;
              Exit;
            End;
       { Stop the sound playing }
        My_Result := Primary_Buffer^.Stop_Sound( Sound );
       { Set the return code }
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

    Function Load_Wave( Var Sound: Buffer2; File_Name: String; Buffer3D: Boolean ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Load_Wave starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Load_Wave exiting, Invalid structure' );
             {$EndIf}
              Load_Wave := 0;
              Exit;
            End;
       { Load the wave file }
        My_Result := Primary_Buffer^.Load_Wave( Sound, File_Name, Buffer3D );
       { Set the return code }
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

    Function Commit_Deferred_Settings: LongInt;
      Const
        Title = 'Commit_Deferred_Settings';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check the parameters }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Commit_Deferred_Settings := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Reserve_Fast error', My_Result );
             {$EndIf}
              Commit_Deferred_Settings := My_Result;
              Exit;
            End;
{Unsupported}
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Commit_Deferred_Settings := My_Result;
            End;
       { Set return code }
        Commit_Deferred_Settings := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get listener parameters.

    As previously defined.

***************************************)

    Function Get_Listener_Parameters( Var Data: Data_Listener_Type ): LongInt;
      Const
        Title = 'Get_Listener_Parameters';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        FillChar( Data, SizeOf( Data ), #0 );
       { Check parameters }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
              Get_Listener_Parameters := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Listener_Parameters := My_Result;
              Exit;
            End;
       { Set the data }
        Data := Primary_Buffer^.Listener_Data;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Faster error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Get_Listener_Parameters := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener distance factor.

    As previously defined.

***************************************)

    Function Set_Listener_Distance_Factor( Factor: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Distance_Factor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the primary buffer isn't initialized }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Distance_Factor := Unavailable;
              Exit;
            End;
       { Adjust the distance factor }
        If Factor <= 0.0001
          then
            Factor := 0.0001;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Distance_Factor := My_Result;
              Exit;
            End;
       { Set the factor }
        Primary_Buffer^.Listener_Data.Distance_Factor := Factor;
{Unsupported}
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Distance_Factor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener doppler factor.

    As previously defined.

***************************************)

    Function Set_Listener_Doppler_Factor( Factor: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Doppler_Factor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Doppler_Factor := Unavailable;
              Exit;
            End;
       { Put factor withing the range of 0 to 10 }
        If Factor > 10.0
          then
            Factor := 10.0
          else
            If Factor < 0.0
              then
                Factor := 0.0;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Doppler_Factor := My_Result;
              Exit;
            End;
       { Set the global doppler factor }
        Primary_Buffer^.Listener_Data.Doppler_Factor := Factor;
        My_Result := ALGetError; { Purge the error stack }
        ALDopplerFactor( Factor );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALDopplerFactor error', My_Result );
             {$EndIf}
            End;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Doppler_Factor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener orientation.

    As previously defined.

***************************************)

    Function Set_Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top,
                                       Z_Top: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Orientation';
      Var
        My_Result: LongInt;
        ALList: packed Array[ 1..6 ] of ALFloat;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Orientation := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Orientation := My_Result;
              Exit;
            End;
       { Set the listener orientation }
        With Primary_Buffer^ do
          Begin
            Listener_Data.Orientation_Front.X := X_Front;
            Listener_Data.Orientation_Front.Y := Y_Front;
            Listener_Data.Orientation_Front.Z := Z_Front;
            Listener_Data.Orientation_Top.X := X_Top;
            Listener_Data.Orientation_Top.Y := Y_Top;
            Listener_Data.Orientation_Top.Z := Z_Top;
            If Device_Context <> Nil
              then
                Begin
                  ALList[ 1 ] := X_Front;
                  ALList[ 2 ] := Y_Front;
                  ALList[ 3 ] := Z_Front;
                  ALList[ 4 ] := X_Top;
                  ALList[ 5 ] := Y_Top;
                  ALList[ 6 ] := Z_Top;
                  ALListenerFv( AL_Orientation, @ALList );
                  My_Result := ALGetError;
                  If My_Result <> AL_No_Error
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': AlListener3F error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'OALSound.' + Title + ': AlListener3F error', My_Result );
                       {$EndIf}
                      End;
                End;
          End;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Orientation := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener position.

    As previously defined.

***************************************)

    Function Set_Listener_Position( X, Y, Z: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Position';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Position := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Position := My_Result;
              Exit;
            End;
       { Set the listener position }
        With Primary_Buffer^ do
          Begin
            Listener_Data.Position.X := X;
            Listener_Data.Position.Y := Y;
            Listener_Data.Position.Z := Z;
            If Device_Context <> Nil
              then
                Begin
                  ALListener3F( AL_Position, Listener_Data.Position.X,
                                Listener_Data.Position.Y, Listener_Data.Position.Z );
                  My_Result := ALGetError;
                  If My_Result <> AL_No_Error
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': AlListener3F error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'OALSound.' + Title + ': AlListener3F error', My_Result );
                       {$EndIf}
                      End;
                End;
          End;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Position := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener roll-off factor.

    As previously defined.

*************************************************)

    Function Set_Listener_RollOffFactor( Factor: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_RollOffFactor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_RollOffFactor := Unavailable;
              Exit;
            End;
       { Adjust parameters }
        If Factor < 0.0
          then
            Factor := 0.0
          else
            If Factor > 10.0
              then
                Factor := 10.0;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_RollOffFactor := My_Result;
              Exit;
            End;
        Primary_Buffer^.Listener_Data.Roll_Off_Factor := Factor;
{Unsupported}
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_RollOffFactor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener velocity.

    As previously defined.

***************************************)

    Function Set_Listener_Velocity( X, Y, Z: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Velocity';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Velocity := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Velocity := My_Result;
              Exit;
            End;
       { Set the listener velocity }
        With Primary_Buffer^ do
          Begin
            Listener_Data.Velocity.X := X;
            Listener_Data.Velocity.Y := Y;
            Listener_Data.Velocity.Z := Z;
            If Device_Context <> Nil
              then
                Begin
                  ALListener3F( AL_Velocity, Listener_Data.Velocity.X,
                                Listener_Data.Velocity.Y, Listener_Data.Velocity.Z );
                  My_Result := ALGetError;
                  If My_Result <> AL_No_Error
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': AlListener3F error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'OALSound.' + Title + ': AlListener3F error', My_Result );
                       {$EndIf}
                      End;
                End;
          End;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Velocity := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Initialize sound.

    As previously defined.

***************************************)

    Function Initialize_Sound( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Initialize_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Initialize_Sound := Unavailable;
              Exit;
            End;
       { Start the object }
        Sound.Start( My_Result );
       { Set the return code }
        Initialize_Sound := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Uninitialize sound.

    As previously defined.

***************************************)

    Function Uninitialize_Sound( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Uninitialize_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Uninitialize_Sound := Unavailable;
              Exit;
            End;
       { Stop primary sound buffer }
        My_Result := Primary_Buffer^.Stop_Sound( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Stop_Sound error', My_Result );
             {$EndIf}
            End;
       { Finish the sound object }
        Sound.Finish;
       { Set the return code }
        Uninitialize_Sound := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Unload wave.

    As previously defined.

***************************************)

    Function Unload_Wave( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Unload_Wave';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Unload_Wave := Unavailable;
              Exit;
            End;
       { Reserve the structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Unload_Wave := My_Result;
              Exit;
            End;
       { Stop the sound if it's playing }
        My_Result := Primary_Buffer^.Stop_Sound_Internal( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Stop_Sound_Internal error', My_Result );
             {$EndIf}
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Free up the buffer if using }
        My_Result := Sound.DestroyBuffer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DestroyBuffer error', My_Result );
             {$EndIf}
            End;
       { Free up the memory }
        If Sound.Sample <> Nil
          then
            Begin
              FreeMem_Lock( Sound.Sample, Sound.Length );
              Sound.Sample := Nil;
              Sound.Length := 0;
            End;
       { Set the return code }
        Unload_Wave := My_Result;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Fast error', My_Result );
             {$EndIf}
              Unload_Wave := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set volume.

    As previously defined.

***************************************)

    Function Set_Volume( Var Sound: Buffer2; Volume: LongInt ): LongInt;
      Const
        Title = 'Set_Volume';
      Var
        My_Result: LongInt;
        My_Gain: ALFloat;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Volume := Unavailable;
              Exit;
            End;
       { Adjust parameter }
        If Volume < -10000
          then
            Volume := -10000
          else
            If Volume > 0
              then
                Volume := 0;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Sound.Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Volume := My_Result;
              Exit;
            End;
       { Convert volume to gain }
        My_Gain := ( Volume + 10000 ) * ( 1.0 / 10000.0 );
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError; { purge the error stack }
            ALSourceF( Sound.My_Sources[ Count ], AL_Gain, My_Gain );  { Gain should be 0.0 to 1.0 }
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Volume := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set frequency.

    As previously defined.

***************************************)

    Function Set_Frequency( Var Sound: Buffer2; Frequency: DWord ): LongInt;
      Const
        Title = 'Set_Frequency';
      Var
        My_Result: LongInt;
        My_Pitch: ALFloat;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Frequency := Unavailable;
              Exit;
            End;
       { Adjust parameters }
        If Frequency <> 0
          then
            If Frequency < 100
              then
                Frequency := 100
              else
                If Frequency > 100000
                  then
                    Frequency := 100000;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Frequency := My_Result;
              Exit;
            End;
       { Convert frequency to pitch }
        If Frequency = 0
          then
            My_Pitch := 1.0
          else
            My_Pitch := Frequency / Sound.Samples_Per_Second;
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSourceF( Sound.My_Sources[ Count ], AL_Pitch, My_Pitch );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Frequency := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set pan.

    As previously defined.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Pan starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Pan exiting, System unavailable' );
             {$EndIf}
              Set_Pan := Unavailable;
              Exit;
            End;
       { Adjust parameters }
        If Factor < -10000
          then
            Factor := -10000
          else
            If Factor > 10000
              then
                Factor := 10000;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, ' --- Factor is', Factor );
       {$EndIf}
       { Lock the sound object }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Pan := My_Result;
              Exit;
            End;
{Unfinished}
       { Release the sound object }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan: Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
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

    Function Get_Parameters( Var Sound: Buffer2; Var Data: Data_3D_Type ): LongInt;
      Const
        Title = 'Get_Parameters';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Get_Parameters := Unavailable;
              Exit;
            End;
       { Lock the whole structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Parameters := My_Result;
              Exit;
            End;
       { Copy the data }
        Data := Sound.Data3D;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Get_Parameters := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone angles.

    As previously defined.

***************************************)

    Function Set_Cone_Angles( Var Sound: Buffer2; InsideAngle, OutsideAngle: Dword; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Cone_Angles';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Angles := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles := My_Result;
              Exit;
            End;
       { Set the variables }
        Sound.Data3D.Inside_Cone_Angle := InsideAngle;
        Sound.Data3D.Outside_Cone_Angle := OutsideAngle;
        For Count := 1 to Max_Sources do
          Begin
           { Set the inside angle }
            My_Result := ALGetError;  { Purge the error stack }
            ALSourceI( Sound.My_Sources[ Count ], AL_Cone_Inner_Angle, Sound.Data3D.Inside_Cone_Angle );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ':, ALSourceI error', My_Result );
                 {$EndIf}
                End;
           { Set the outside angle }
            My_Result := ALGetError;  { Purge the error stack }
            ALSourceI( Sound.My_Sources[ Count ], AL_Cone_Outer_Angle, Sound.Data3D.Outside_Cone_Angle );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ':, ALSourceI error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Cone_Angles := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone orientation.

    As previously defined.

***************************************)

    Function Set_Cone_Orientation( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Cone_Orientation';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Orientation := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation := My_Result;
              Exit;
            End;
       { Set the cone orientation }
        With Sound.Data3D do
          Begin
            Orientation.X := X;
            Orientation.Y := Y;
            Orientation.Z := Z;
          End;
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSource3F( Sound.My_Sources[ Count ], AL_Direction, Sound.Data3D.Orientation.X,
                        Sound.Data3D.Orientation.Y, Sound.Data3D.Orientation.Z );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ':, ALSource3F error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Cone_Orientation := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone outside volume.

    As previously defined.

***************************************)

    Function Set_Cone_Outside_Volume( Var Sound: Buffer2; Volume: LongInt; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Cone_Outside_Volume';
      Var
        My_Result: LongInt;
        My_Gain: ALFloat;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Outside_Volume := Unavailable;
              Exit;
            End;
       { Adjust the parameters }
        If Volume > 0
          then
            Volume := 0
          else
            If Volume < -10000
              then
                Volume := -10000;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume := My_Result;
              Exit;
            End;
       { Convert volume to gain }
        My_Gain := ( Volume + 10000 ) * ( 1.0 / 10000.0 );
        Sound.Data3D.Cone_Outside_Volume := Volume;
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSourceF( Sound.My_Sources[ Count ], AL_Cone_Outer_Gain, My_Gain ); { Gain should be 0.0 to 1.0 }
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Cone_Outside_Volume := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set maximum distance.

    As previously defined.

***************************************)

    Function Set_Maximum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Maximum_Distance';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Maximum_Distance := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance := My_Result;
              Exit;
            End;
       { Set the maximum distance }
        Sound.Data3D.Maximum_Distance := Distance;
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSourceF( Sound.My_Sources[ Count ], AL_Max_Distance, Sound.Data3D.Maximum_Distance );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Maximum_Distance := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set minimum distance.

    As previously defined.

***************************************)

    Function Set_Minimum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Minimum_Distance';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Minimum_Distance := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance := My_Result;
              Exit;
            End;
        Sound.Data3D.Minimum_Distance := Distance;
{Unsupported}
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Minimum_Distance := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set 3-Dimensional mode.

    As previously defined.

***************************************)

    Function Set_3DMode( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): LongInt;
      Var
        Relative,
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_3DMode starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_3DMode exiting, System unavailable' );
             {$EndIf}
              Set_3DMode := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_3DMode exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
              Exit;
            End;
       { Set the mode }
        Sound.Data3D.Mode := Mode;
        Case Mode of
           DS3DMode_HeadRelative:
             Relative := AL_True;
           else
             Relative := AL_False;
        End; {case}
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { Purge the error stack }
            ALSourceI( Sound.My_Sources[ Count ], AL_Source_Relative, Relative );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'Set_3DMode: ALSourceI error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_3DMode: Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_3DMode := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_3DMode finished' );
       {$EndIf}
      End;

{------------------------------------------------------------------------------}

(*************************************************

  Function:  Set position.

    As previously defined.

*************************************************)

    Function Set_Position( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Position';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Position := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Position := My_Result;
              Exit;
            End;
       { Set the position }
        Sound.Data3D.Position.X := X;
        Sound.Data3D.Position.Y := Y;
        Sound.Data3D.Position.Z := Z;
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSource3F( Sound.My_Sources[ Count ], AL_Position, Sound.Data3D.Position.X,
                        Sound.Data3D.Position.Y, Sound.Data3D.Position.Z );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSource3F error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Position := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set velocity.

    As previously defined.

***************************************)

    Function Set_Velocity( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Velocity';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Velocity := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Velocity := My_Result;
              Exit;
            End;
       { Set the velocity }
        With Sound.Data3D do
          Begin
            Velocity.X := X;
            Velocity.Y := Y;
            Velocity.Z := Z;
          End;
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSource3F( Sound.My_Sources[ Count ], AL_Velocity, Sound.Data3D.Velocity.X,
                        Sound.Data3D.Velocity.Y, Sound.Data3D.Velocity.Z );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSource3F error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Velocity := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set Roll-Off Factor.

    As previously defined.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): LongInt;
      Const
        Title = 'Set_RollOffFactor';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_RollOffFactor := Unavailable;
              Exit;
            End;
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Set_RollOffFactor := My_Result;
              Exit;
            End;
       { Set the Roll Off Factor }
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { purge the error stack }
            ALSourceF( Sound.My_Sources[ Count ], AL_RollOff_Factor, Factor );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
          End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_RollOffFactor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Set Listener Distance Calculation method.

    As previously defined.

***********************************************************)

    Function Set_Listener_Distance_Calculation_Method( Method: Distance_Calculation_Type ): LongInt;
      Const
        Title = 'Set_Listener_Distance_Calculation_Method';
      Var
        My_Result: LongInt;
        New_Method: ALEnum;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Listener_Distance_Calculation_Method := Unavailable;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
            If Invalid_Structure
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting; Structure invalid.' );
                 {$EndIf}
                  Set_Listener_Distance_Calculation_Method := Unavailable;
                  Exit;
                End;
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Distance_Calculation_Method := My_Result;
                  Exit;
                End;
           { Set the method }
            Listener_Data.Distance_Calculation := Method;
            Case Method of
              Linear:
                New_Method := AL_Linear_Distance_Clamped;  { AL_Linear_Distance }
              Exponent:
                New_Method := AL_Exponent_Distance_Clamped;  { AL_Exponent_Distance }
              Inverse:
                New_Method := AL_Inverse_Distance_Clamped;  { AL_Invers_Distanced }
              else
                New_Method := AL_None;
            End; {case}
            My_Result := ALGetError;  { Purge the error stack }
            ALDistanceModel( New_Method );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALDistanceModel error', My_Result );
                 {$EndIf}
                End;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_Distance_Calculation_Method := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set sound medium.

    As previously defined.

***************************************)

    Function Set_Sound_Medium( New_Medium: Sound_Medium_Type; Temperature: Integer ): LongInt;
      Const
        Title = 'Set_Sound_Medium';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Sound_Medium := Unavailable;
              Exit;
            End;
       { Check for valid temperatures }
        If ( Temperature < -100 ) or ( Temperature > 100 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid parameter' );
             {$EndIf}
              Set_Sound_Medium := Invalid_Parameter;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Check for valid sound system }
            If Invalid_Structure
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting; Structure invalid.' );
                 {$EndIf}
                  Set_Sound_Medium := Unavailable;
                  Exit;
                End;
           { Reserve the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Sound_Medium := My_Result;
                  Exit;
                End;
           { Perform the calculations and set variables }
            Case New_Medium of
              Air:
                Listener_Data.Sound_Velocity_In_Medium := Speed_Of_Sound_In_Air + ( 0.606 * Temperature );
              Water:
                Listener_Data.Sound_Velocity_In_Medium := Speed_Of_Sound_In_Water + ( 2.75 * Temperature );
              Space:
                Listener_Data.Sound_Velocity_In_Medium := Speed_Of_Sound_In_Space;
            End; {Case}
            Listener_Data.Sound_Medium := New_Medium;
            Listener_Data.Temperature := Temperature;
            My_Result := ALGetError;  { Purge the error stack }
            ALSpeedOfSound( Listener_Data.Sound_Velocity_In_Medium );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSpeedOfSound error', My_Result );
                 {$EndIf}
                End;
           { We're done, release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
           { Set the return code }
            Set_Sound_Medium := My_Result;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer1 type - Start.

    This method sets up the primary
    buffer structure for use.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Constructor Buffer1_Type.Start( Var My_Result: LongInt );
      Const
        Title = 'Buffer1_Type.Start';
      Var
        ALList: packed Array[ 1 .. 6 ] of ALFloat;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize internal variables }
        ID := Identity;
        Sound_Device := Nil;
        Device_Context := Nil;
        FillChar( Listener_Data, SizeOf( Listener_Data ), #0 );
       { Open the device }
        Sound_Device := ALcOpenDevice( Nil );
        If Sound_Device = Nil
          then
            Begin
              My_Result := ALGetError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALcOpenDevice unsuccessful!', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALcOpenDevice error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Open the device context }
        Device_Context := AlcCreateContext( Sound_Device, Nil );
        If Device_Context = Nil
          then
            Begin
              My_Result := ALGetError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALcCreateContext unsuccessful!', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALcCreateContext error', My_Result );
             {$EndIf}
              Exit;
            End;
        If not ALcMakeContextCurrent( Device_Context )
          then
            Begin
              My_Result := AlGetError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALcMakeContextCurrent error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALcMakeContextCurrent error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set default position }
        Listener_Data.Position := Default_Position;
        My_Result := ALGetError;  { Flush the error stack }
        ALListener3F( AL_Position, Listener_Data.Position.X, Listener_Data.Position.Y, Listener_Data.Position.Z );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALListener3F error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALListener3F error', My_Result );
             {$EndIf}
            End;
       { Set default velocity }
        Listener_Data.Velocity := Zero_Point;
        My_Result := ALGetError;  { Flush the error stack }
        ALListener3F( AL_Velocity, Listener_Data.Velocity.X, Listener_Data.Velocity.Y, Listener_Data.Velocity.Z );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALListener3F error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALListener3F error', My_Result );
             {$EndIf}
            End;
       { Set default orientation }
        Listener_Data.Orientation_Front := Default_Position;
        Listener_Data.Orientation_Top := Default_Vector;
        ALList[ 1 ] := Listener_Data.Orientation_Front.X;
        ALList[ 2 ] := Listener_Data.Orientation_Front.Y;
        ALList[ 3 ] := Listener_Data.Orientation_Front.Z;
        ALList[ 4 ] := Listener_Data.Orientation_Top.X;
        ALList[ 5 ] := Listener_Data.Orientation_Top.Y;
        ALList[ 6 ] := Listener_Data.Orientation_Top.Z;
        My_Result := ALGetError;  { Flush the error stack }
        ALListenerFv( AL_Orientation, @ALList );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALListenerFv error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALListenerFv error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

 Destructor:  Buffer1 Type - Finish.

    This method closes down the
    structure and frees up any memory
    it's using.

***************************************)

    Destructor Buffer1_Type.Finish;
      Const
        Title = 'Buffer1_Type.Finish';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Destroy the base object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
       { Signal that the object is invalid }
        Inc( ID );
       { Finally close the system }
        If Device_Context <> Nil
          then
            Begin
              If not ALcMakeContextCurrent( Nil )
                then
                  Begin
                    My_Result := ALGetError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': ALcMakeContextCurrent error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OALSound.' + Title + ': ALcMakeContextCurrent error', My_Result );
                   {$EndIf}
                  End;
              ALcDestroyContext( Device_Context );
              Device_Context := Nil;
            End;
        If Sound_Device <> Nil
          then
            Begin
              If not AlcCloseDevice( Sound_Device )
                then
                  Begin
                    My_Result := AlGetError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': ALcCloseDevice error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OALSound.' + Title + ': ALcCloseDevice error', My_Result );
                   {$EndIf}
                  End;
              Sound_Device := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 Type - Start sound.

   This function starts a sound playing
   on the system sound-system.  If
   looping is true, the sound will be
   continiously looped until stopped
   with Sound_Stop, otherwise it's only
   played once.  It returns zero if
   successful, otherwise an error code.

***************************************)

    Function Buffer1_Type.Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;
      Const
        Title = 'Buffer1_Type.Start_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the structure }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Start_Sound := My_Result;
              Exit;
            End;
       { Skip if the sound doesn't exist or it we would never hear it }
        If ( Sound.Sample <> Nil ) and ( Listener_Data.Sound_Medium <> Space )
          then
            My_Result := Start_Sound_Internal( Sound, Looping );
       { Set the return code }
        Start_Sound := My_Result;
       { Release the sound structures }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error ' , My_Result );
             {$EndIF}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ' , My_Result );
             {$EndIF}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 Type - Stop sound.

    This method stops the sound of the
    supplied buffer from playing.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Buffer1_Type.Stop_Sound( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1_Type.Stop_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the structures }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Stop_Sound := My_Result;
              Exit;
            End;
       { Stop the sound system }
        My_Result := Stop_Sound_Internal( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Stop_Sound_Internal error', My_Result );
             {$EndIf}
            End;
       { Release the structures }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ':  Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Stop_Sound := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 Type - Start sound internal.

   This function starts a sound playing on the
   system sound-system.  If looping is true,
   the sound will be continiously looped until
   stopped with Sound_Stop, otherwise it's only
   played once.  It returns zero if successful,
   otherwise an error code.

*************************************************)

    Function Buffer1_Type.Start_Sound_Internal( Var Sound: Buffer2; Looping: Boolean ): LongInt;
      Const
        Title = 'Buffer1_Type.Start_Sound_Internal';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit the function if device closed }
        If Sound_Device = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
             {$EndIf}
              Start_Sound_Internal := Unavailable;
              Exit;
            End;
       { Update the source }
        Inc( Sound.Current_Source );
        If Sound.Current_Source > Max_Sources
          then
            Sound.Current_Source := 1;
       { Exit if the sample is closed }
        If Sound.My_Sources[ Sound.Current_Source ] = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Source is uninitialized' );
             {$EndIf}
              Start_Sound_Internal := Unavailable;
              Exit;
            End;
       { Set up the default error code }
        Start_Sound_Internal := 0;
       { Set up looping here }
        My_Result := ALGetError;  { Flush out the error stack }
        Case Looping of
          True:
            ALSourceI( Sound.My_Sources[ Sound.Current_Source ], AL_Looping, AL_True );
          False:
            ALSourceI( Sound.My_Sources[ Sound.Current_Source ], AL_Looping, AL_False );
        End; {Case}
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALSourceI error', My_Result );
             {$EndIf}
              Start_Sound_Internal := My_Result;
            End;
       { Now play the sample }
        My_Result := ALGetError;  { Flush out the error stack }
        ALSourcePlay( Sound.My_Sources[ Sound.Current_Source ] );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALSourcePlay error', My_Result );
             {$EndIf}
              Start_Sound_Internal := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

 Function:  Buffer1 Type - Start Sound Internal.

   This function starts a sound playing on the
   system sound-system.  If looping is true, the
   sound will be continiously looped until
   stopped with Stop_Sound_Internal, otherwise
   it's only played once.  It returns zero if
   successful, otherwise an error code.

*************************************************)

    Function Buffer1_Type.Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1_Type.Stop_Sound_Internal';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWRiteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit the function if device closed }
        If Sound_Device = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
             {$EndIf}
              Stop_Sound_Internal := Unavailable;
              Exit;
            End;
       { Exit if the sample is closed }
        If Sound.My_Sources[ Sound.Current_Source ] = 0
          then
            Begin
             {$IfDEf Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Source is uninitialized' );
             {$EndIf}
              Stop_Sound_Internal := Unavailable;
              Exit;
            End;
       { Set default return code }
        Stop_Sound_Internal := 0;
        My_Result := ALGetError;  { Flush out the error stack }
        ALSourceStop( Sound.My_Sources[ Sound.Current_Source ] );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALSourceStop error', My_Result );
             {$EndIf}
              Stop_Sound_Internal := My_Result;
            End;
       {$IfDef Trace}
        TWRiteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 Type - Load Wave.

   This method reads in the file
   specified by the supplied filename,
   storing it in a sound buffer.  It
   returns zero if successful, other-
   wise an error code.

***************************************)

    Function Buffer1_Type.Load_Wave( Var Sound: Buffer2; FileName: String; Buffer3D: Boolean ): LongInt;
      Const
        Title = 'Buffer1_Type.Load_Wave';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the structures }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
              Exit;
            End;
       { Load the structure }
        My_Result := Sound.Load_Wave_Internal( FileName );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Sound.Load_Wave_Internal error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
            End
          else
            Begin
             { Set the return code }
              Load_Wave := 0;
             { Create the buffer }
              If Buffer3D
                then
                  My_Result := Sound.Create3DBuffer
                else
                  My_Result := Sound.CreateBuffer;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, CreateBuffer error', My_Result );
                   {$EndIf}
                    Load_Wave := My_Result;
                  End;
             { Fill the buffer }
              My_Result := Sound.FillBuffer;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Sound.FillBuffer error', My_Result );
                   {$EndIf}
                    Load_Wave := My_Result;
                  End;
            End;
       { Release the structures }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
            End;
        My_Result := Sound.Release_Fast;
        If My_REsult <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 Type - Valid structure?

    This method must returns true if the structure
    is valid, otherwise false.

*************************************************)

    Function Buffer1_Type.Valid_Structure: Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       { Set the return value }
        Valid_Structure := ID = Identity;
      End;

(*************************************************

  Function:  Buffer1 Type - Invalid structure?

    This method must returns true if the structure
    is invalid, otherwise false.

*************************************************)

    Function Buffer1_Type.Invalid_Structure: Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       { Set the return value }
        Invalid_Structure := ID <> Identity;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer2 - Start.

    This method starts the buffer
    object, initializing the most
    important internal variables.

***************************************)

    Constructor Buffer2.Start( Var My_Result: LongInt );
      Const
        Title = 'Buffer2.Start';
      Var
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        { Start up the object semaphore }
         My_Result := 0;
         Semaphore_Object_Type.Initialize( My_Result );
         If My_Result <> 0
           then
             Begin
              {$IfDef Trace}
               TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
              {$EndIf}
              {$IfDef ErrorDialog}
               Error_Dialog( 'OALSound.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
              {$EndIf}
               Exit;
             End;
        { Initialize variables }
         Sample := Nil;
         Length := 0;
         Length_In_MS := 0;
         Bits_Per_Sample := 0;
         Samples_Per_Second := 0;
         Wave_Format := 0;
         Channels := 0;
         For Count := 1 to Max_Sources do
           My_Sources[ Count ] := 0;
         My_Buffer := 0;
         Current_Source := 0;
         FillChar( Data3D, SizeOf( Data3D ), #0 );
         With Data3D do
           Begin
            { Set default values }
             Position := Zero_Point;
             Velocity := Zero_Point;
             Orientation := Default_Position;
             Minimum_Distance := 1.0;
             Maximum_Distance := 1.0e9;
             Mode := 0;
             Inside_Cone_Angle := 360;
             Outside_Cone_Angle := 360;
             Cone_Outside_Volume := 0;
           End;
       { Create object sound souce }
        My_Result := ALGetError;  { Clear the error buffer }
        ALGenSources( Max_Sources, @My_Sources );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALGenSources error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALGenSources error', My_Result );
             {$EndIf}
              Exit;
            End;
        For Count := 1 to Max_Sources do
          Begin
           { We need to set the defaults for these sources }
            My_Result := ALGetError;  { Clear the error buffer }
            ALSourceF( My_Sources[ Count ], AL_Pitch, 1 );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OALSound.' + Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
            ALSourceF( My_Sources[ Count ], AL_Gain, 1 );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OALSound.' + Title + ': ALSourceF error', My_Result );
                 {$EndIf}
                End;
            ALSource3F( My_Sources[ Count ], AL_Position, Data3D.Position.X, Data3D.Position.Y, Data3D.Position.Z );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSource3F error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OALSound.' + Title + ': ALSource3F error', My_Result );
                 {$EndIf}
                End;
            ALSource3F( My_Sources[ Count ], AL_Velocity,  Data3D.Velocity.X, Data3D.Velocity.Y, Data3D.Velocity.Z );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSource3F error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OALSound.' + Title + ': ALSource3F error', My_Result );
                 {$EndIf}
                End;
            ALSourceI( My_Sources[ Count ], AL_Looping, AL_False );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceI error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OALSound.' + Title + ': ALSourceI error', My_Result );
                 {$EndIf}
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Buffer2 - Finish.

    This method is called to end use of
    the buffer object.

***************************************)

    Destructor Buffer2.Finish;
      Const
        Title = 'Buffer2.Finish';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Stop the object semaphore }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf} {FP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': Uninitialize error', My_Result );
             {$EndIf}
            End;
       { Release the secondary buffers }
        If My_Sources[ 1 ]  <> 0
          then
            Begin
              My_Result := DestroyBuffer;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DestroyBuffer error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OALSound.' + Title + ': DestroyBuffer error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Dispose of sample here }
        If Sample <> Nil
          then
            Begin
              FreeMem_Lock( Sample, Length );
              Length := 0;
              Sample := Nil;
            End;
        { Reset variables }
         Length_In_MS := 0;
         Bits_Per_Sample := 0;
         Samples_Per_Second := 0;
         Wave_Format := 0;
         Channels := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Destroy Buffer.

    This method destroys the sound
    buffer, allowing it to be reused.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Buffer2.DestroyBuffer: LongInt;
      Const
        Title = 'Buffer2.DestroyBuffer';
      Var
        My_Result: LongInt;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        DestroyBuffer := 0;
       { destroy object sound source }
        If My_Sources[ 1 ] <> 0
          then
            Begin
              My_Result := ALGetError;  { Clear the error buffer }
              ALDeleteSources( Max_Sources, @My_Sources );
              My_Result := ALGetError;
              If My_Result <> AL_No_Error
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': ALGenSources error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OALSound.' + Title + ': ALGenSources error', My_Result );
                   {$EndIf}
                    DestroyBuffer := My_Result;
                    Exit;
                  End;
              For Count := 1 to Max_Sources do
                My_Sources[ Count ] := 0;
            End;
        If My_Buffer <> 0
          then
            Begin
              My_Result := ALGetError;  { Clear the error buffer }
              ALDeleteBuffers( 1, @My_Buffer );
              My_Result := ALGetError;
              If My_Result <> AL_No_Error
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': ALDeleteBuffers error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OALSound.' + Title + ': ALDeleteBuffers error', My_Result );
                   {$EndIf}
                    DestroyBuffer := My_Result;
                    Exit;
                  End;
              My_Buffer := 0;
            End;
{Unfinished}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Fill Buffer.

    This method copies the sound buffer
    data into the sound card hardware
    buffers. It returns true if success-
    ful, otherwise an error code.

***************************************)

    Function Buffer2.FillBuffer: LongInt;
      Const
        Title = 'Buffer2.FillBuffer';
      Var
        My_Result: LongInt;
        My_Format: ALenum;
        My_Frequency: ALSizeI;
        Hold: PChar;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check internal structure }
        If Sample = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Sample is nil' );
             {$EndIf}
              FillBuffer := Invalid_Pointer;
              Exit;
            End;
        If Length = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Length is zero' );
             {$EndIf}
              FillBuffer := Out_Of_Range;
              Exit;
            End;
        If My_Buffer = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Buffer uninitialized' );
             {$EndIf}
              FillBuffer := Invalid_Pointer;
              Exit;
            End;
       { Set default return code }
        FillBuffer := 0;
       { OpenAL has a very limited amount of formats it supports }
        Case Bits_Per_Sample of
          1 .. 8:
            Begin
              Case Channels of
                1:
                  My_Format := AL_Format_Mono8;
                2:
                  My_Format := AL_Format_Stereo8;
                4:
                  My_Format := AL_Format_Quad8;
                6:
                  My_Format := AL_Format_51Chn8;
                7:
                  My_Format := AL_Format_61Chn8;
                8:
                  My_Format := AL_Format_71Chn8;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Unsupported channels for system' );
                   {$EndIf}
                    Exit;
                  End;
              End; {Case}
            End;
          9 .. 16:
            Begin
              Case Channels of
                1:
                  My_Format := AL_Format_Mono16;
                2:
                  My_Format := AL_Format_Stereo16;
                4:
                  My_Format := AL_Format_Quad16;
                6:
                  My_Format := AL_Format_51Chn16;
                7:
                  My_Format := AL_Format_61Chn16;
                8:
                  My_Format := AL_Format_71Chn16;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Unsupported channels for system' );
                   {$EndIf}
                    Exit;
                  End;
              End; {case}
            End;
          17 .. 32:
            Begin
              Case Channels of
                4:
                  My_Format := AL_Format_Quad32;
                6:
                  My_Format := AL_Format_51Chn32;
                7:
                  My_Format := AL_Format_61Chn32;
                8:
                  My_Format := AL_Format_71Chn32;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Unsupported channels for system' );
                   {$EndIf}
                    Exit;
                  End;
              End; {case}
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Too many bits per sample for system' );
             {$EndIf}
              Exit;
            End;
        End; {case}
        My_Frequency := Samples_Per_Second;
       { Copy the data into the sound system buffer }
        My_Result := ALGetError;  { Clear the error stack }
        ALBufferData( My_Buffer, My_Format, Sample, Length, My_Frequency );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALBufferData error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALBufferData error', My_Result );
             {$EndIf}
            End;
       { Bind the sources to the buffer }
        For Count := 1 to Max_Sources do
          Begin
            My_Result := ALGetError;  { Clear the error stack }
            ALSourceI( My_Sources[ Count ], AL_Buffer, My_Buffer );
            My_Result := ALGetError;
            If My_Result <> AL_No_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': ALSourceI error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OALSound.' + Title + ': ALSourceI error', My_Result );
                {$EndIf}
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer2 - Load Wave Internal.

    This method reads in the file specified by the
    supplied filename, storing it in a sound
    buffer. It returns zero if successful,
    otherwise an error code.

*************************************************)

    Const
      Wave_Format_PCM = 1;
      Wave_Format_IEEE_Float = 3;
      Wave_Format_ALaw = 6;
      Wave_Format_MuLaw = 7;
      Wave_Format_Extensible = $FFFE;

      ValidID:     ID_Type = 'RIFF';
      ValidFormat: ID_Type = 'WAVE';
      ValidSubID:  ID_Type = 'fmt ';
      ValidSubID2: ID_Type = 'data';

    Type
     { These are used internally for file reading - DO NOT CHANGE! }
      File_Header_Type = packed Record
                           ChunkID: ID_Type;
                           ChunkSize: LongWord;
                           ChunkFormat: ID_Type;
                         End;
      Format_Sub_Type = packed Record
                          SubChunkID: ID_Type;
                          SubChunkSize: LongWord;
                          Audio_Format,
                          Channels: Word;
                          Sample_Rate,
                          Byte_Rate: LongWord;  { Average per second }
                          Block_Align,
                          Bits_Per_Sample: word;
                        End;
      Data_Header_Type = packed Record
                           SubChunkID: ID_Type;
                           SubChunkSize: LongWord;
                         End;

    Function Buffer2.Load_Wave_Internal( FileName: String ): LongInt;
      Const
        Title = 'Buffer2.Load_Wave_Internal';
      Var
        Count,
        My_Result: LongInt;
        Input_File: File;
       {$IfDef SpeedPascal}
        Read_Amount: LongWord;
       {$Else}
        Read_Amount: LongInt;
       {$EndIf}
        File_Header: File_Header_Type;
        Audio_Header: Format_Sub_Type;
        Data_Header: Data_Header_Type;
        Extra: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the variables }
        My_Result := 0;
       { Assign the file the filename }
        Assign( Input_File, FileName );
       { Open the file }
        My_Result := File_Reset( Input_File, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Reset error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              Exit;
            End;
       { Read in the header }
        FillChar( File_Header, SizeOf( File_Header ), #0 );
        My_Result := File_Read( Input_File, File_Header, SizeOf( File_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( File_Header ) error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := File_Close( Input_File );
              Exit;
            End;
        If ( File_Header.ChunkID <> ValidID ) or ( File_Header.ChunkFormat <> ValidFormat )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not a wave file' );
             {$EndIf}
              Load_Wave_Internal := Invalid_Format;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Read in the audio header }
        FillChar( Audio_Header, SizeOf( Audio_Header ), #0 );
        My_Result := File_Read( Input_File, Audio_Header, SizeOf( Audio_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Audio_Header ) error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := File_Close( Input_File );
              Exit;
            End;
        If Audio_Header.SubChunkID <> ValidSubID
          then
            Begin
             {$IfDef Trace}
             {$IfDef SpeedPascal}
              TWriteLn( Trace_File, Title + ' exiting, Wave file format error' );
             {$Else}
              TWriteLn( Trace_File, Title + ' exiting, Wave file format error: ' + Audio_Header.SubChunkID );
             {$EndIf} {SP}
             {$EndIf} {Trace}
              Load_Wave_Internal := Invalid_Format;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Check the format }
        If ( Audio_Header.Audio_Format <> Wave_Format_PCM )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Data compression is unsupported' );
             {$EndIf}
              Load_Wave_Internal := Invalid_Format;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Read in any extra data in the chunk }
        If Audio_Header.SubChunkSize > ( SizeOf( Format_Sub_type ) - 8 )
          then
            Begin
              Count := Audio_Header.SubChunkSize;
              While ( Count > ( SizeOf( Format_Sub_Type ) - 8 ) ) and ( My_Result = 0 ) do
                Begin
                  My_Result := File_Read( Input_File, Extra, 1 );
                  Dec( Count );
                End;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                   {$EndIf}
                    Load_Wave_Internal := My_Result;
                    My_Result := File_Close( Input_File );
                    Exit;
                  End;
            End;
       { Read in any extra chunks until we hit the data }
        Repeat
          FillChar( Data_Header, SizeOf( Data_Header ), #0 );
          My_Result := File_Read( Input_File, Data_Header, SizeOf( Data_Header ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Data_Header ) error', My_Result );
               {$EndIf}
                Load_Wave_Internal := My_Result;
                My_Result := File_Close( Input_File );
                Exit;
              End;
         {$IfDef Trace}
         {$IfNDef SpeedPascal}
          TWriteLn( Trace_File, Title + ': *** SubChunkId is ' + Data_Header.SubChunkID );
         {$EndIf} {SP}
         {$EndIf} {Trace}
          If Data_Header.SubChunkID <> ValidSubID2
            then
              Begin
               { Read and discard the extra data }
                Count := Data_Header.SubChunkSize;
                While ( Count > 0 ) and ( My_Result = 0 ) do
                  Begin
                    My_Result := File_Read( Input_File, Extra, 1 );
                    Dec( Count );
                  End;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                     {$EndIf}
                      Load_Wave_Internal := My_Result;
                      My_Result := File_Close( Input_File );
                      Exit;
                    End;
              End;
        Until Data_Header.SubChunkID = ValidSubID2;
       { everything checks out, lets get the specifics }
        Length := Data_Header.SubChunkSize;
        Samples_Per_Second := Audio_Header.Sample_Rate;
        Bits_Per_Sample := Audio_Header.Bits_Per_Sample;
        Length_in_MS := 0;
        Wave_Format := Audio_Header.Audio_Format;
        Channels := Audio_Header.Channels;
       { Allocate memory buffer for the sound }
        GetMem_Lock( Sample, Length );
        If Sample = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory allocation error' );
             {$EndIf}
              Load_Wave_Internal := Heap_Overflow;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Read in the sound }
        FillChar( Sample^, Length, #0 );
        My_Result := File_Read( Input_File, Sample^, Length );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Read( Sound.Sample ) error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Close the file }
        My_Result := File_Close( Input_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Load_Wave_Internal := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Create Buffer.

    This method creates a sound buffer.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Buffer2.CreateBuffer: LongInt;
      Const
        Title = 'Buffer2.CreateBuffer';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ' --- Channels:', Channels );
        TWriteLnInt( Trace_File, Title + ' --- Bits Per Sample:', Bits_Per_Sample );
        TWriteLnInt( Trace_File, Title + ' --- Samples Per Second:', Samples_Per_Second );
       {$EndIf}
       { Set default return code }
        CreateBuffer := 0;
       { Exit if buffer parameters are not logical }
        If ( Bits_Per_Sample < 2 ) or ( Channels < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid parameter' );
             {$EndIf}
              CreateBuffer := Invalid_Parameter;
              Exit;
            End;
        My_Result := ALGetError;  { Clear the error buffer }
        ALGenBuffers( 1, @My_Buffer );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALGenBuffers error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALGenBuffers error', My_Result );
             {$EndIf}
              CreateBuffer := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Create 3D Buffer.

    This method creates a sound 3-
    dimensional buffer.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Buffer2.Create3DBuffer: LongInt;
      Const
        Title = 'Buffer2.Create3DBuffer';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ' --- Channels:', Channels );
        TWriteLnInt( Trace_File, Title + ' --- Bits Per Sample:', Bits_Per_Sample );
        TWriteLnInt( Trace_File, Title + ' --- Samples Per Second:', Samples_Per_Second );
       {$EndIf}
       { Set default return code }
        Create3DBuffer := 0;
       { Exit if buffer parameters are not logical }
        If ( Bits_Per_Sample < 2 ) or ( Channels < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid parameter' );
             {$EndIf}
              Create3DBuffer := Invalid_Parameter;
              Exit;
            End;
        My_Result := ALGetError;  { Clear the error buffer }
        ALGenBuffers( 1, @My_Buffer );
        My_Result := ALGetError;
        If My_Result <> AL_No_Error
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ALGenBuffers error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.' + Title + ': ALGenBuffers error', My_Result );
             {$EndIf}
              Create3DBuffer := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure is called when the
    program is ending so that the unit
    can deallocate any of it's internal
    structures.

***************************************)

    Procedure Uninitialize; Far;
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'OALSound.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       {$IfDef FreePascal}
        My_Result := Finish_Primary_Buffer();
       {$Else}
        My_Result := Finish_Primary_Buffer;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: Finish_Primary_Buffer error', My_Result );
             {$EndIf}
            End;
       { Dispose of the primary buffer }
        If Primary_Buffer <> Nil
          then
            Begin
              Memory_Lock;
              Dispose( Primary_Buffer );
              Memory_Unlock;
              Primary_Buffer := Nil;
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'OALSound.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initialize all of the
    units internal data structures.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize variables }
        Primary_Buffer := Nil;
       { Allocate the primary buffer from the heap }
        Memory_Lock;
        New( Primary_Buffer );
        Memory_Unlock;
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: Primary_Buffer allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OALSound.Initialize: Primary_Buffer allocation error', Out_Of_Memory );
             {$EndIf}
              RunError( Out_Of_Memory );
            End;
       { Set up the new primary buffer }
        Primary_Buffer^.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Primary_Buffer^.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OALSound.Initialize: Primary_Buffer^.Start error', My_Result );
             {$EndIf}
            End;
       { Set up exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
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
    WriteOut( 'OALSound starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'OALSound.Txt', 'Unit starting' );
   {$IfDef Linux32}
    TWriteLn( Trace_File, '--- Compiled for Linux 32' );
   {$Else}
   {$IfDef Linux64}
    TWriteLn( Trace_File, '--- Compiled for Linux 64' );
   {$Else}
    TWriteLn( Trace_File, '--- Compiled for Linux unknown' );
   {$EndIf} {Lnx64}
   {$EndIf} {Lnx32}
   {$EndIf} {Trace}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'OALSound started' );
   {$EndIf}
  End.


