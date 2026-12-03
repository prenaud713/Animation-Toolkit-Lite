(*****************************************************************************

  Unit Linux Sound.
    Version 1.16

  This unit encapulates a sound system for the Linux platform that can work
    simularly to WinSound, OS2Sound and OALSound.

  Purpose:
    Handles internal specifics for the ALSA Linux sound system.

  How it works:
    First it determine if there is a working sound system.  If so, it set up
    the system for use, having a high priority thread taking care of feeding
    the sound buffer.

  Features:
    Designed to mirror the other units to make cross coding easier.
    Uses a small buffer to reduce latency.
    Not limited to playing a single instance of a sound sample at a time.
      ( This is an improvement on DirectSound )
    Supports 7.1 surround sound internally, but is limited by the ability of
      the sound driver to deliver full benefits.
    Has support for doppler variations due to temperature and transmission
      mediums. (water, air, space)
    Uses ALSA.

  Limitations:
    Commit_Deferred_Settings has no effect.
    Does not currently have provisions for arrival offset between the closest
      ear and the furthest. (applicable only for headset mode)
    Does not currently have provisions for sound muffling in the furthest ear.
      (applicable only for headset mode)
    Does not currently have provisions for arrival delay. (Delay due to
      distance of object from viewer)

  Problems:
    fixed.

  Authors:
    Paul Renaud - 2026, 2017-2023.

  Versions:
     1.00 - Original version.
     1.10 - Updated code to provide immediate results.
     1.11 - Added minor improvements.
     1.12 - Minor code changes to correct problems.
     1.13 - Updated code for tracing.
     1.14 - Various minor improvements.
     1.15 - minor change for Arm64.
     1.16 - More changes for faster performance.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Speed Pascal/2 versions 1.5+

  Platforms:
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

Unit LnxSound;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   { Stop compiling for other operating systems }
    {$IfNDef Linux}
     This unit for Linux operating system only!
    {$EndIf}

    Uses
      SoundBse;

    Const
     { This value defines the sample size: currently 8 or 16 bits are supported }
      Default_Bits_Per_Sample = 16;

     { This value determines the requested sample rate }
      Default_Sample_Rate = 46100;

     { This value overrides the desired number of channels }
      Default_Channels = 4;  { This value shouldn't be greater than 8 }

     { These are the mode values }
      DS3DMode_Normal = SoundBse.DS3DMode_Normal;
      DS3DMode_HeadRelative = SoundBse.DS3DMode_HeadRelative;
      DS3DMode_Disable = SoundBse.DS3DMode_Disable;

    Type
     {$IfDef FreePascal}
      HWnd = LongWord;
     {$EndIf}
     {$IfDef SpeedPascal}
      HWnd = LongInt;
      DWord = LongWord;
     {$EndIf}
     {$IfDef VirtualPascal}
      HWnd = LongInt;
      DWord = LongWord;
     {$EndIf}

     { This defines the normal sound buffers }
      Buffer2 = Buffer2_Type;

(***************************************

  Function:  Start primary sound buffer.

    This function sets things up for the
    sound system to work.  It's only
    necessary to call this function with
    a non-console application as it's
    automatically set up for console
    applications.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Start_Primary_Sound_Buffer( Handle: Hwnd ): LongInt;

(***************************************

  Function:  Finish primary sound buffer.

    This function can be called at the
    conclusion of the program to close
    up the primary buffer. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Finish_Primary_Buffer: LongInt;

(***************************************

  Function:  Commit deferred settings.

    Currently does nothing and is
    included solely for the purpose of
    mirroring the Windows interface.  It
    returns zero if successful, other-
    wise an error code.

    Deferred setting not currently
      supported.

***************************************)

    Function Commit_Deferred_Settings: LongInt;

(***************************************

  Function:  Initialize sound.

    This is the constructor method of
    the sound buffer.  It initializes
    all it's internal variables.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Initialize_Sound( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Uninitialize sound.

    This is the destructor method of the
    sound buffer.  It returns all the
    internal data back to the system and
    decommissions the sound structure.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Uninitialize_Sound( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Load wave.

    This function is called to read in
    the data for the sound buffer from a
    wave file.  If the buffer3D flag is
    true, it's considered a 3D sound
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
    repeat after it's finished and  will
    continue doing so until it's called
    off by stop_sound or the sound
    system is decommissioned at program
    end.  It returns zero if successful,
    otherwise an error code.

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

  Function:  Set volume.

    This function sets the volume of
    Sound sample.  A negative volume is
    supposed to reduce the sound while
    a positive volumn will have no
    effect.  Volume should range from
    -10000 to 0.  The function returns
    zero if successful, otherwise an
    error code.

    This value does not work with 3D
      sounds.

***************************************)

    Function Set_Volume( Var Sound: Buffer2; Volume: LongInt ): LongInt;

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

    This value does not work with 3D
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
    the sound is coming from the left
    side.  It returns zero if success-
    ful, otherwise an error code.

    This does not work with 3D sounds.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): LongInt;

(***************************************

  Function:  Get parameters.

    This function returns the 3-
    dimensional parameters if the sound
    sample is a 3D type.  If not, it
    will return with an error code and
    the data structure remains un-
    effected.

***************************************)

    Function Get_Parameters( Var Sound: Buffer2; Var Data: Data_3D_Type ): LongInt;

(***************************************

  Function:  Set cone angles.

    This function sets the cone angle
    for the supplied sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Cone_Angles( Var Sound: Buffer2; InsideAngle, OutsideAngle: DWord; Immediate: Boolean ): LongInt;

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
    sample.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Minimum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set 3-Dimensional Mode.

    This function sets the 3D mode for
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

    This function sets the listener distance
    factor in the primary buffer.  This is the
    volume drop that occures with greater distance
    between the sound source and the listener. It
    returns zero if successful, otherwise an error
    code.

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
    doesn't support 3D sounds, it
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

  Function:  Set roll-off factor.

    This function changes the roll-off
    factor of the primary buffer.  This
    value should be only between 0 and
    10.  It returns zero if successful,
    otherwise an error code.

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
    {$Define ErrorDialog}

    Uses
      aSoundLib,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FastMath,
      LinuxAPI,
      MemLock,
      Semaphor,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Threads;

    Const
     { This defines the stack size of the mixing thread }
     {$IfDef CPU64}
      Stack_Size = 128000;
     {$Else}
      Stack_Size = 64000;
     {$EndIf}

     { This is the priority number given the mixing thread }
      Thread_Priority_Number = 30;  { Max = 31 }

    Type
     { This object takes care of the primary buffer }
      Buffer1_Type = Object( Primary_Buffer_Type )
                       Buffer_Pointer: Pointer;                 { This points to the memory buffer }
                       Buffer_Length: LongWord;                 { This holds the length of the buffer }
                       Thread_Handle: Thread_Handle_Type;       { This holds the thread handle }
                       Thread_Semaphore: Signal_Semaphore_Type; { This holds the semaphore used for signalling the thread }
                       SoundSys_Handle: PSnd_PCM_T;             { This holds the sound system handle }
                       Frames: Snd_PCM_UFrames_T;               { This holds the frames for the soundsystem buffer }
                       Current_Bytes_Per_Sample: Byte;
                       Constructor Start( Var My_Result: LongInt );
                       Destructor Finish;
                       Function Update_Sound_Buffers: LongInt;
                       Function Update_Sound_Internal( Var Sound: Buffer2 ): LongInt;
                      { These are the only functions that need to be overridden }
                       Function Start_Sound_Internal( Var Sound: Buffer2; Looping: Boolean ): LongInt; virtual;
                       Function Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt; virtual;
                     End;

     { Define a pointer to the primary buffer type }
      Buffer1_Pointer = ^Buffer1_Type;

    Var
     { This pointer holds the old exit procedure address }
      Old_Exit_Procedure: Pointer;

     { This holds the primary buffer }
      Primary_Buffer: Buffer1_Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert.

    This function converts one string
    type to the other type.

***************************************)

    Function Convert( Value: PChar ): String;
      Begin
       {$IfDef VirtualPascal}
        Convert :=  ShortString( Value );
       {$Else}
        Convert := Value;
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfOpt R+}       (* Turn off Range checking for next routines *)
 {$UnDef Temp_R_1}
{$Else}
 {$Define Temp_R_1}
 {$R-}
{$EndIf}
{$IfOpt Q+}       (* Turn off Overflow checking for next routines *)
 {$UnDef Temp_Q_1}
{$Else}
 {$Define Temp_Q_1}
 {$Q-}
{$EndIf}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Mixer thread.

    This function operates as a seperate
    thread, filling the system sound
    buffer continuously until it's told
    to leave.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Mixer_Thread( Parameter: Pointer ): LongInt;
      Const
        Title = 'Mixer_Thread';
      Var
        My_Result: LongInt;
        Data: Buffer1_Pointer absolute Parameter;
      Begin
       { Register the thread name }
        My_Result := Register_Thread_Name( Title );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Nil parameter!' );
             {$EndIf}
              Mixer_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Exit if the structure is invalid }
            If Invalid_Structure
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid Structure!' );
                 {$EndIf}
                  Mixer_Thread := Invalid_Parameter;
                  Exit;
                End;
           { Signal the sound system to prepare }
            My_Result := Snd_PCM_Prepare( SoundSys_Handle );
            If My_Result < 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Snd_PCM_Prepare error', My_Result );
                  TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
                 {$EndIf}
                  Mixer_Thread := -My_Result;
                  Exit;
                End;
           { Wait until the sound system is ready }
            My_Result := Snd_PCM_Wait( SoundSys_Handle, 1000 );
            If My_Result < 1
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Snd_PCM_Wait error', My_Result );
                  TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
                 {$EndIf}
                  Mixer_Thread := -My_Result;
                  Exit;
                End;
            Try
             { Set default return code }
              Mixer_Thread := 0;
             { Start the loop }
              Repeat
               { fill the buffer now }
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': --- Starting buffer mix' );
               {$EndIf}
                Case Current_Bytes_Per_Sample of
                  1:
                    Mix_It8( Buffer_Pointer, Buffer_Length, Mixer, Current_Channels );
                  2:
                    Mix_It16( Buffer_Pointer, Buffer_Length, Mixer, Current_Channels );
                  else
                    Begin
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'LnxSound.' + Title + ': Invalid_Bytes_Per_Sample', Invalid_Parameter );
                     {$EndIf}
                      Mixer_Thread := Invalid_Parameter;
                      Exit;
                    End;
                End; {case}
               { Retry this part until the buffer is available }
                Repeat
                  My_Result := Snd_PCM_WriteI( SoundSys_Handle, Buffer_Pointer, Frames );
                Until ( My_Result <> EAgain );
                If My_Result = -EPipe { Underrun }
                  then
                    Snd_PCM_Prepare( SoundSys_Handle )
                  else
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Snd_PCM_Write( 0 ) error', -My_Result );
                          TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
                         {$EndIf}
                        End
                      else
                        If My_Result <> Frames
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Snd_PCM_Write( 0 ) Short write', My_Result );
                             {$EndIf}
                            End;
               { Start the sound sample playing }
                My_Result := Snd_PCM_Start( SoundSys_Handle );
                If My_Result < 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Snd_PCM_Start error', My_Result );
                      TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
                     {$EndIf} {Trace}
                    end;
               { Check for the signal to end the program }
                My_Result := Check_Signal_Semaphore( Thread_Semaphore );
              Until My_Result = 0;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Out of loop' );
             {$EndIf}
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception occured!' );
             {$EndIf}
              Mixer_Thread := Exception_Occured;
              Raise;
            End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Temp_R_1} (* Turn Range checking back on if switched off *)
 {$R+}
{$EndIf}
{$UnDef Temp_R_1}
{$IfDef Temp_Q_1} (* Turn Overflow checking back on if switched off *)
 {$Q+}
{$EndIf}
{$UnDef Temp_Q_1}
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
        Data,
        Indexer,
        Bits_Per_Sample_Attempt: LongInt;
        Channel_Attempt: LongWord;
       {$IfDef VirtualPascal}
        Final_Rate,
        Period_Time,
        Buffer_Time,
        Buffer_Periods,
        Final_Channels,
        Sample_Rate_Attempt: LongInt;
       {$Else}
        Final_Rate,
        Period_Time,
        Buffer_Time,
        Buffer_Periods,
        Final_Channels,
        Sample_Rate_Attempt: LongWord;
       {$EndIf}
        Hardware_Parameters: PSnd_PCM_Hw_Params_T; { This holds the hardware parameters }
        Buffer_Size: Snd_PCM_UFrames_T;
       {$IfDef Trace}
        Access_Data: Snd_PCM_Access_T;
        Format_Data: Snd_PCM_Format_T;
        SubFormat_Data: Snd_PCM_Subformat_T;
       {$EndIf} {Trace}
        Retry: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the object }
        My_Result := 0;
        Primary_Buffer_Type.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Primary_Buffer_Type.Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize internal variables }
        Buffer_Pointer := Nil;
        Buffer_Length := 0;
       { Initialize variables }
        SoundSys_Handle := Nil;
        Hardware_Parameters := Nil;
       { This code gives a glance at what's available }
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '-- Using ALSA library version ' +  Snd_Lib_Version_Str );
        TWriteLn( Trace_File, Title + '--- PCM stream types are...' );
        For Indexer := 0 to Snd_PCM_Stream_Last do
          TWriteLn( Trace_File, Title + '---- ' + Convert( Snd_PCM_Stream_Name( Indexer ) ) );
        TWriteLn( Trace_File, Title + '--- PCM access types are...' );
        For Indexer := 0 to Snd_PCM_Access_Last do
          TWriteLn( Trace_File, Title + '---- ' + Convert( Snd_PCM_Access_Name( Indexer ) ) );
        TWriteLn( Trace_File, Title + '--- PCM formats are...' );
        For Indexer := 0 to Snd_PCM_Format_Last do
          If Snd_PCM_Format_Name( Indexer ) <> Nil
            then
              TWriteLn( Trace_File, Title + '---- ' + Convert( Snd_PCM_Format_Name( Indexer ) ) +
                        ' : ' + Convert( Snd_PCM_Format_Description( Indexer ) ) );
        TWriteLn( Trace_File, Title + '--- PCM subformats are...' );
        For Indexer := 0 to Snd_PCM_SubFormat_Last do
          TWriteLn( Trace_File, Title + '---- ' + Convert( Snd_PCM_SubFormat_Name( Indexer ) ) +
                    ' : ' + Convert( Snd_PCM_SubFormat_Description( Indexer ) ) );
        TWriteLn( Trace_File, Title + '--- PCM States are...' );
        For Indexer := 0 to Snd_PCM_State_Last do
          TWriteLn( Trace_File, Title + '---- ' + Convert( Snd_PCM_State_Name( Indexer ) ) );
       {$EndIf} {Trace}
       { Open the sound system for use }
        My_Result := Snd_PCM_Open( SoundSys_Handle, 'default', Snd_PCM_Stream_Playback, 0{Snd_PCM_NonBlock} );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Snd_PCM_Open error', -My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Open error', -My_Result );
             {$EndIf}
             { Sound system unavailable, return with error code }
              My_Result := -My_Result;
              Exit;
            End;
       { Allocate memory for the hardware parameters }
        Hardware_Parameters := Nil;
        My_Result := Snd_PCM_HW_Params_MAlloc( Hardware_Parameters );
        If ( My_Result < 0 ) or ( Hardware_Parameters = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_file, Title + ': Snd_PCM_HW_Params_MAlloc error', -My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_HW_Params_MAlloc error', -My_Result );
             {$EndIf}
             { Memory allocation error, return with error code }
              My_Result := -My_Result;
              Exit;
            End;
       { Get current sound device parameters }
        My_Result := Snd_PCM_Hw_Params_Any( SoundSys_Handle, Hardware_Parameters );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Snd_PCM_HW_Params_Any error', -My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params_Any error', -My_Result );
             {$EndIf}
             { Retreive data error, return with error code }
              My_Result := -My_Result;
              Exit;
            End;
       { Set up for Interleaved mode }
        My_Result := Snd_PCM_Hw_Params_Set_Access( SoundSys_Handle, Hardware_Parameters, Snd_PCM_Access_RW_Interleaved );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting; Snd_PCM_HW_Params_Set_Access error', -My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params_Set_Access error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
       { Okay, we're going to attempt to get the most channels possible }
        Channel_Attempt := Default_Channels;
        Repeat
          Retry := False;
         { Set up the channel mode }
          My_Result := Snd_PCM_Hw_Params_Set_Channels( SoundSys_Handle, Hardware_Parameters, Channel_Attempt );
          If My_Result < 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' Snd_PCM_HW_Params_Set_Channels error', -My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params_Set_Channels error', -My_Result );
               {$EndIf}
             End;
          If ( My_Result < 0 ) and ( Channel_Attempt > 1 )
            then
               Begin
                Dec( Channel_Attempt );
                Retry := True;
              End;
        Until ( not Retry );
       { Next we're going to attempt to get the sample rate }
        Sample_Rate_Attempt := Default_Sample_Rate;
        Repeat
          Retry := False;
         { Set up the sampling rate }
          My_Result := Snd_PCM_HW_Params_Set_Rate_Near( SoundSys_Handle, Hardware_Parameters, Sample_Rate_Attempt, Data );
          If My_Result < 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting; Snd_PCM_HW_Params_Set_Rate_Near error', -My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params_Set_Rate_Near error', -My_Result );
               {$EndIf}
              End;
          If ( My_Result < 0 ) and ( Sample_Rate_Attempt > 1000 )
            then
              Begin
                Dec( Sample_Rate_Attempt );
                Retry := True;
              End;
        Until ( not Retry );
       { Next we attempt to get the bits per sample }
        Case Default_Bits_Per_Sample of
          33 .. 64:
            Bits_Per_Sample_Attempt := Snd_PCM_Format_Unknown;
          17 .. 32:
            Bits_Per_Sample_Attempt := Snd_PCM_Format_S32_LE;
          9 .. 16:
            Bits_Per_Sample_Attempt := Snd_PCM_Format_S16_LE;
          0 .. 8:
            Bits_Per_Sample_Attempt := Snd_PCM_Format_U8;
          else
            Bits_Per_Sample_Attempt := Snd_PCM_Format_Unknown;
        End;
        Repeat
          Retry := False;
          My_Result := Snd_PCM_HW_Params_Set_Format( SoundSys_Handle, Hardware_Parameters, Bits_Per_Sample_Attempt );
          If My_Result < 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting; Snd_PCM_HW_Params_Set_Format error', -My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params_Set_Format error', -My_Result );
               {$EndIf}
                Case Bits_Per_Sample_Attempt of
                  Snd_PCM_Format_Unknown:
                    Begin
                      My_Result := -My_Result;
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Snd_PCM_Format_Unknown error' );
                     {$EndIf}
                      Exit;
                    End;
                  Snd_PCM_Format_S32_LE:
                    Bits_Per_Sample_Attempt := Snd_PCM_Format_S16_LE;
                  Snd_PCM_Format_S16_LE:
                    Bits_PEr_Sample_Attempt := Snd_PCM_Format_U8;
                  else
                    Bits_Per_Sample_Attempt := Snd_PCM_Format_Unknown;
                End; {case}
                Retry := True;
              End;
        Until ( not Retry );
        Case Bits_Per_Sample_Attempt of
          Snd_PCM_Format_S32_LE:
            Current_Bits_Per_Sample := 32;
          Snd_PCM_Format_S16_LE:
            Current_Bits_Per_Sample := 16;
          Snd_PCM_Format_U8:
            Current_Bits_Per_Sample := 8;
          else
            Current_Bits_Per_Sample := 0;
        End; {case}
       { Okay, we must set a smaller buffer size to reduce latency to a manageable level }
        Buffer_Size := 2048;
        My_Result := Snd_PCM_HW_Params_Set_Buffer_Size_Near( SoundSys_Handle, Hardware_Parameters, Buffer_Size );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Snd_PCM_HW_Params_Set_Buffer_Size_Near error', -My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params_Set_Buffer_Size_Near error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
       { Finally set up the hardware }
        My_Result := Snd_PCM_HW_Params( SoundSys_Handle, Hardware_Parameters );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting; Snd_PCM_HW_Params error', -My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Hw_Params error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
       { Verify information }
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '*** PCM handle name is ' + Convert( Snd_PCM_Name( SoundSys_Handle ) ) );
        TWriteLn( Trace_File, Title + '*** PCM state is ' +
                  Convert( Snd_PCM_State_Name( Snd_PCM_State( SoundSys_Handle ) ) ) );
        My_Result := Snd_PCM_HW_Params_Get_Access( Hardware_Parameters, Access_Data );
        If My_Result >= 0
          then
            TWriteLn( Trace_File, Title + '*** PCM access type is ' + Convert( Snd_PCM_Access_Name( Access_Data ) ) );
        My_Result := Snd_PCM_HW_Params_Get_Format( Hardware_Parameters, Format_Data );
        If My_Result >= 0
          then
            TWriteLn( Trace_File, Title + '*** PCM format type is ' + Convert( Snd_PCM_Format_Name( Format_Data ) ) +
                      ' ... ' +  Convert( Snd_PCM_Format_Description( Format_Data ) ) );
        My_Result := Snd_PCM_HW_Params_Get_SubFormat( Hardware_Parameters, SubFormat_Data );
        If My_Result >= 0
          then
            TWriteLn( Trace_File, Title + '*** PCM subformat type is ' + Convert( Snd_PCM_SubFormat_Name( SubFormat_Data ) ) +
                      ' ... ' + Convert( Snd_PCM_SubFormat_Description( SubFormat_Data ) ) );
       {$EndIf}
        My_Result := Snd_PCM_HW_Params_Get_Channels( HardWare_Parameters, Final_Channels );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Snd_PCM_HW_Params_Get_Channels error', -My_Result );
              TWriteLn( Trace_file, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_HW_Params_Get_Channels error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
        Current_Channels := Final_Channels;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '*** PCM channels is', Final_Channels );
       {$EndIf}
        My_Result := Snd_PCM_HW_Params_Get_Rate( HardWare_Parameters, Final_Rate, Data );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Snd_PCM_HW_Params_Get_Rate error', -My_Result );
              TWriteLn( Trace_file, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_HW_Params_Get_Rate error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
        Current_Samples_Per_Second := Final_Rate;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '*** PCM Rate is', Final_Rate );
        My_Result := Snd_PCM_Hw_Params_Get_Period_Time( Hardware_Parameters, Period_Time, Data );
        If My_Result >= 0
          then
            TWriteLnInt( Trace_file, Title + '*** Period time is', Period_Time );
       {$EndIf}
        My_Result := Snd_PCM_Hw_Params_Get_Period_Size( Hardware_Parameters, Frames, Data );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Snd_PCM_HW_Params_Get_Period_Size error', -My_Result );
              TWriteLn( Trace_file, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_HW_Params_Get_Period_Size error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '*** Period size is', Frames );
       {$EndIf}
       { Okay, we must set a smaller buffer size to reduce latency }
        Buffer_Size := Frames * 100;
        My_Result := Snd_PCM_HW_Params_Set_Buffer_Size_Near( SoundSys_Handle, Hardware_Parameters, Buffer_Size );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Buffer size is ', Buffer_Size );
             {$EndIf}
            End;
       {$IfDef Trace}
        My_Result := Snd_PCM_HW_Params_Get_Buffer_Time( Hardware_Parameters, Buffer_Time, Data );
        If My_Result >= 0
          then
            TWriteLnInt( Trace_File, Title + '*** Buffer time is', Buffer_Time );
        My_Result := Snd_PCM_Hw_Params_Get_Buffer_Size( HardWare_Parameters, Buffer_Size );
        If My_Result >= 0
          then
            TWriteLnInt( Trace_File, Title + '*** Buffer Size is', Buffer_Size );
        My_Result := Snd_PCM_HW_Params_Get_Periods( HardWare_Parameters, Buffer_Periods, Data );
        If My_Result >= 0
          then
            TWriteLnInt( Trace_File, Title + '*** Periods per buffer is', Buffer_Periods );
        TWriteLnInt( Trace_File, Title + ' *** Final Bits Per Sample is: ', Current_Bits_Per_Sample );
       {$EndIf}
        My_Result := Snd_PCM_Prepare( SoundSys_Handle );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TwriteLnInt( Trace_File, Title + ': Snd_PCM_Prepare error', -My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Prepare error', -My_Result );
             {$EndIf}
              My_Result := -My_Result;
              Exit;
            End;
       { Calculate the size of our buffers.  They must be large enough to hold one period }
        Current_Bytes_Per_Sample := Calculate_Bytes_Per_Sample( Current_Bits_Per_Sample );
        Buffer_Length := ( Frames * Current_Bytes_Per_Sample * Final_Channels );
       { Allocate the memory buffer }
        GetMem_Lock( Buffer_Pointer, Buffer_Length );
        If Buffer_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' stopping, Buffer allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'LnxSound.' + Title + ': Buffer allocation error', Out_Of_Memory );
             {$EndIf}
              RunError( Out_Of_Memory );
            End;
       { Fill the buffer with silence }
        FillChar( Buffer_Pointer^, Buffer_Length, #0 );
       { Set up the mixer thread semaphore }
        My_Result := Start_Signal_Semaphore( Thread_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Start_Signal_Semaphore error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the mixer thread }
        My_Result := Spawn_Thread( Thread_Handle,
                                  {$IfDef FreePascal}
                                   @Mixer_Thread,
                                  {$Else}
                                   Mixer_Thread,
                                  {$EndIf}
                                   Primary_Buffer, 0, Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Spawn_Thread error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Spawn_Thread error', My_Result );
             {$EndIf}
              Exit;
            End;
       { The mixer thread needs a high priority }
        My_Result := Change_Thread_Priority( Thread_Handle, High, Thread_Priority_Number );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Change_Thread_Priority error', My_Result );
             {$EndIf}

             {$IfnDef CPU64}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Change_Thread_Priority error', My_Result );
             {$EndIf}
             {$EndIf} {CPU64}
              My_Result := 0;
            End;
       { Dispose of the params structure }
        If Hardware_Parameters <> Nil
          then
            Begin
              Snd_PCM_Hw_Params_Free( Hardware_Parameters );
              Hardware_Parameters := Nil;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

 Destructor:  Buffer1 - Finish.

    This method closes down the Buffer1
    structure and frees up any memory
    it's using.

***************************************)

    Destructor Buffer1_Type.Finish;
      Const
        Title = 'Buffer1_Type.Finish';
      Var
        My_Result,
        Thread_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Thread_Handle <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '*** Attempting to stop the thread' );
             {$EndIf}
             { Signal the thread to stop }
              My_Result := Post_Signal_Semaphore( Thread_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Post_Signal_Semaphore error', My_Result );
                   {$EndIf}
                  End;
             { Wait until the thread is finished }
              My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Wait_Thread_Done error', My_Result );
                   {$EndIf}
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '*** Finished attempt to stop thread, Thread result is', Thread_Result );
             {$EndIf}
             { Close down the semaphore }
              My_Result := End_Signal_Semaphore( Thread_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': End_Signal_Semaphore error', My_Result );
                   {$EndIf}
                  End;
              Thread_Handle := Nil;
            End;
       { Destroy the base object }
        Primary_Buffer_Type.Finish;
       { Close down the sound system }
        If SoundSys_Handle <> Nil
          then
            Begin
              My_Result := Snd_PCM_Drop( SoundSys_Handle ); {Snd_PCM_Drain}
              If My_Result < 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Snd_PCM_Drop error', -My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Drop error', -My_Result );
                   {$EndIf}
                  End;
             { Close the sound system }
              My_Result := Snd_PCM_Close( SoundSys_Handle );
              If My_Result < 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Snd_PCM_Close error', -My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Convert( Snd_StrError( My_Result ) ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Snd_PCM_Close error', -My_Result );
                   {$EndIf}
                    Exit;
                  End;
              SoundSys_Handle := Nil;
            End;
       { Dispose of the memory buffer }
        If ( Buffer_Pointer <> Nil ) and ( Buffer_Length > 0 )
          then
            Begin
              FreeMem_Lock( Buffer_Pointer, Buffer_Length );
              Buffer_Pointer := Nil;
            End;
        Buffer_Length := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit the function if device closed }
        If SoundSys_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
             {$EndIf}
              Start_Sound_Internal := Unavailable;
              Exit;
            End;
       { This is the return code if there isn't any array spaces available }
        My_Result := Memory_Array_Full;
       { Search through the mixing structure for the first empty slot }
        For Indexer := 0 to Max_Mixes do
          With Mixer[ Indexer ] do
            If Status = Empty
              then
                Begin
                  My_Result := 0;
                 { Set up the empty slot for the mixer }
                  Buffer := Sound.Resample.Samples;
                  Size := Sound.Resample.Length;
                  Loop := Looping;
                  Where := Buffer;
                  Amount_Left := Size;
                  Sample_Offset := 0.0;
                  Originator := Addr( Sound );
                  If Sound.Type3D
                    then
                      Begin
                       { Here we would calculate the volume array for a 3-Dimensional sound }
                        My_Result := Calculate_3D_Sound( Sound );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Calculate_3D_Sound error ', My_Result );
                             {$EndIf}
                            End;
                       { Here we calculate the doppler shift for a 3-Dimensional sound }
                        Sound.Frequency_Value := 0;
                        Frequency_Ratio := 0.0;
                        My_Result := Calculate_Doppler_Effect( Sound, Frequency_Ratio );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Calculate_Doppler_Effect error ', My_Result );
                             {$EndIf}
                            End;
                      End
                    else
                      Begin
                       { Here we set the frequency ratio for normal sounds }
                        If Sound.Frequency_Value = 0
                          then
                            Frequency_Ratio := 0.0
                          else
                            Frequency_Ratio := Sound.Frequency_Value / Current_Samples_Per_Second;
                      End;
                  Volume := Addr( Sound.Volume_Array );
                  Status := Mixing;
                 { Here we get out the loop }
                  Break;
                End;
       { Set the return code }
        Start_Sound_Internal := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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
        Max_Loop = 10000;
      Var
        My_Result,
        Emergency_Exit: LongInt;
        Indexer: LongWord;
        Clear: Boolean;
      Begin
       {$IfDef Trace}
        TWRiteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Of course if the sample is nil, it's already stopped }
        If ( Sound.Samples <> Nil )
          then
            Begin
             { Exit the function if device closed }
              If SoundSys_Handle = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
                   {$EndIf}
                    Stop_Sound_Internal := Unavailable;
                    Exit;
                  End;
             { Search through the mixing structure for the matches, they may be more than one }
              Indexer := 0;
              While Indexer <= Max_Mixes do
                Begin
                 { If there is a structure being used, signal for it to be purged }
                  With Mixer[ Indexer ] do
                    If ( Status = Mixing ) and ( Buffer = Sound.Resample.Samples )
                      then
                        Status := Purging;
                  Inc( Indexer );
                End;
             { This is to make sure we don't get stuck in the loop forever }
              Emergency_Exit := Max_Loop;
              Repeat
               { Give the thread some time to start the purging }
                My_Result := USleep( 100 );
               { Now we must verify that the purge happened before releasing the structure }
                Clear := True;
                For Indexer := 0 to Max_Mixes do
                  With Mixer[ Indexer ] do
                    If ( Buffer = Sound.Resample.Samples ) and ( Status <> Empty )
                      then
                        Begin
                          Clear := False;
                          Break;
                        End;
               { Let's check our emergency exit variable to ensure we never get stuck in an infinite loop...
                 This can happen if for some reason the mixing thread dies or can't purge the sound }
                Dec( Emergency_Exit );
              Until Clear or ( My_Result <> 0 ) or ( Emergency_Exit <= 0 );
              If Emergency_Exit <= 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Wait loop overflow, program stopping' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Loop overflow', Arithmetic_Overflow );
                   {$EndIf}
                    My_Result := Out_Of_Range;
                  End;
            End;
       { Set the return code }
        Stop_Sound_Internal := My_Result;
       {$IfDef Trace}
        TWRiteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 Type - Update Sound Internal.

   This function updates a sound thats playing on
   the system sound-system.  It returns zero if
   successful, otherwise an error code.

*************************************************)

    Function Buffer1_Type.Update_Sound_Internal( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1_Type.Update_Sound_Internal';
      Var
        My_Result: LongInt;
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWRiteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Of course if the sample is nil, there's nothing to do }
        If ( Sound.Samples <> Nil )
          then
            Begin
             { Exit the function if device closed }
              If SoundSys_Handle = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
                   {$EndIf}
                    Update_Sound_Internal := Unavailable;
                    Exit;
                  End;
             { Search through the mixing structure for the matches, they may be more than one }
              Indexer := 0;
              While Indexer <= Max_Mixes do
                Begin
                  With Mixer[ Indexer ] do
                    If ( Status = Mixing ) and ( Buffer = Sound.Resample.Samples ) and ( Originator = Addr( Sound ) )
                      then
                        Begin
                         { We found the right sample to update }
                          If Sound.Type3D
                            then
                              Begin
                               { We must calculate the updated volume array for the sound }
                                My_Result := Calculate_3D_Sound( Sound );
                                If My_Result <> 0
                                  then
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLnInt( Trace_File, Title + ': Calculate_3D_Sound error', My_Result );
                                     {$EndIf}
                                    End;
                               { Here we calculate the new doppler shift for a 3-Dimensional sound }
                                Sound.Frequency_Value := 0;
                                Frequency_Ratio := 0.0;
                                My_Result := Calculate_Doppler_Effect( Sound, Frequency_Ratio );
                                If My_Result <> 0
                                  then
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLnInt( Trace_File, Title + ': Calculate_Doppler_Effect error', My_Result );
                                     {$EndIf}
                                    End;
                              End;
                         { Here we get out the loop }
                          Break;
                        End;
                  Inc( Indexer );
                End;
            End;
       { Set the return code }
        Update_Sound_Internal := My_Result;
       {$IfDef Trace}
        TWRiteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
     End;

(*************************************************

  Function:  Buffer1 Type - Update Sound Buffers.

   This function updates all the sound buffers
   following a change to the listener parameters.
   It returns zero if successful, otherwise an
   error code.

*************************************************)

    Function Buffer1_Type.Update_Sound_Buffers: LongInt;
      Const
        Title = 'Buffer1_Type.Update_Sound_Buffers';
      Var
        My_Result: LongInt;
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWRiteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Exit the function if device closed }
        If SoundSys_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
             {$EndIf}
              Update_Sound_Buffers := Unavailable;
              Exit;
            End;
       { Search through the mixing structure for all the 3-Dimensional sounds }
        Indexer := 0;
        While Indexer <= Max_Mixes do
          Begin
            With Mixer[ Indexer ] do
              If ( Status = Mixing ) and ( Originator <> Nil )
                then
                  Begin
                   { We must calculate the updated volume array for the sound }
                    My_Result := Calculate_3D_Sound( Originator^ );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Calculate_3D_Sound error', My_Result );
                         {$EndIf}
                        End;
                   { Here we calculate the new doppler shift for a 3-Dimensional sound }
                    Originator^.Frequency_Value := 0;
                    Frequency_Ratio := 0.0;
                    My_Result := Calculate_Doppler_Effect( Originator^, Frequency_Ratio );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Calculate_Doppler_Effect error', My_Result );
                         {$EndIf}
                        End;
                  End;
            Inc( Indexer );
          End;
       { Set the return code }
        Update_Sound_Buffers := My_Result;
       {$IfDef Trace}
        TWRiteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
     End;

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
       { Exit if the primary buffer isn't set up yet }
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Error, Unallocated primary buffer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'LnxSound.' + Title + ': Primary_Buffer unallocated', Invalid_Parameter );
             {$EndIf}
              RunError( Invalid_Parameter );
            End;
       { If the primary buffer is already set, unset it }
       {$IfDef FreePascal}
        My_Result := Finish_Primary_Buffer();
       {$Else}
        My_Result := Finish_Primary_Buffer;
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Primary_Buffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Finish_Primary_Buffer error', My_Result );
             {$EndIf}
            End;
       { Set up the new primary buffer }
        My_Result := 0;
        Primary_Buffer^.Start( My_Result );
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer^.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Primary_Buffer^.Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Start_Primary_Sound_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Finish_Primary_Buffer := 0;
       { Exit if the buffer isn't available or is invalid }
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no buffer!' );
             {$EndIf}
              Exit;
            End;
        If Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Finish_Primary_Buffer := Invalid_Structure;
              Exit;
            End;
       { Finish the primary buffer }
        Primary_Buffer^.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start sound.

    As previously defined.

***************************************)

    Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Sound starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Start_Sound exiting, Invalid structure' );
             {$EndIf}
              Start_Sound := 0;
              Exit;
            End;
       { Start the sound }
        My_Result := Primary_Buffer^.Start_Sound( Sound, Looping );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Start_Sound: Primary_Buffer.Start_Sound error', My_Result );
             {$EndIf}
(*
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.Start_Sound: Primary_Buffer.Start_Sound error', My_Result );
             {$EndIf}
*)
            End;
       { Set the return code }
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

    Function Stop_Sound( Var Sound: Buffer2 ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Sound starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Stop_Sound exiting, Invalid structure' );
             {$EndIf}
              Stop_Sound := 0;
              Exit;
            End;
       { Stop the sound }
        My_Result := Primary_Buffer^.Stop_Sound( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Stop_Sound: Primary_Buffer.Stop_Sound error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.Stop_Sound: Primary_Buffer.Stop_Sound error', My_Result );
             {$EndIf}
            End;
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
       { Exit if the buffer isn't available or is invalid }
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
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Load_Wave: Primary_Buffer.Load_Wave error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.Load_Wave: Primary_Buffer.Load_Wave error', My_Result );
             {$EndIf}
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Commit_Deferred_Settings := 0;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Reserve_Fast error ', My_Result );
             {$EndIf}
              Commit_Deferred_Settings := My_Result;
              Exit;
            End;
{Unsupported}
        Commit_Deferred_Settings := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Commit_Deferred_Settings := My_Result;
            End;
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
        FillChar( Data, SizeOf( Data ), #0 );
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
              Get_Listener_Parameters := 0;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Get_Listener_Parameters := My_Result;
              Exit;
            End;
       { Get the data }
        Data := Primary_Buffer^.Listener_Data;
       { Set the return code }
        Get_Listener_Parameters := 0;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Faster error ', My_Result );
             {$EndIf}
              Get_Listener_Parameters := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener distance factor.

    As previously defined.

*************************************************)

    Function Set_Listener_Distance_Factor( Factor: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Distance_Factor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Distance_Factor := 0;
              Exit;
            End;
       { Adjust the factor }
        If Factor <= 0.0001
          then
            Factor := 0.0001;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Distance_Factor := My_Result;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Set the value }
            Listener_Data.Distance_Factor := Factor;
           { Update immediately if directed }
            If Immediate
              then
                 My_Result := Update_Sound_Buffers;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Buffer error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_Distance_Factor := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Distance_Factor := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener doppler factor.

    As previously defined.

*************************************************)

    Function Set_Listener_Doppler_Factor( Factor: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Doppler_Factor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Doppler_Factor := 0;
              Exit;
            End;
       { Put factor within the range of 0.0 to 10.0 }
        If Factor > 10.0
          then
            Factor := 10.0
          else
            If Factor < 0.0
              then
                Factor := 0.0;
       { Lock the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Doppler_Factor := My_Result;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Set the factor }
            Listener_Data.Doppler_Factor := Factor;
           { Update immediately if directed }
            If Immediate
              then
                 My_Result := Update_Sound_Buffers;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Buffer error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_Doppler_Factor := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Doppler_Factor := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener orientation.

    As previously defined.

***************************************)

    Function Set_Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_Orientation';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Orientation := 0;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Orientation := My_Result;
              Exit;
            End;
       { Set the data }
        With Primary_Buffer^ do
          Begin
            With Listener_Data do
              Begin
                Orientation_Front.X := X_Front;
                Orientation_Front.Y := Y_Front;
                Orientation_Front.Z := Z_Front;
                Orientation_Front.W := 0.0;
                Normalize( Orientation_Front );
                Orientation_Top.X := X_Top;
                Orientation_Top.Y := Y_Top;
                Orientation_Top.Z := Z_Top;
                Orientation_Top.W := 0.0;
                Normalize( Orientation_Top );
              End;
           { Update immediately if directed }
            If Immediate
              then
                 My_Result := Update_Sound_Buffers;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Buffer error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_Orientation := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Orientation := My_Result;
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Position := 0;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Position := My_Result;
              Exit;
            End;
       { Set the position }
        With Primary_Buffer^ do
          Begin
            With Listener_Data do
              Begin
                Position.X := X;
                Position.Y := Y;
                Position.Z := Z;
                Position.W := 0.0;
              End;
           { Update immediately if directed }
            If Immediate
              then
                 My_Result := Update_Sound_Buffers;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Buffer error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_Position := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Position := My_Result;
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_RollOffFactor := 0;
              Exit;
            End;
       { Put the value within range }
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_RollOffFactor := My_Result;
              Exit;
            End;
        With Primary_Buffer^ Do
          Begin
           { Set the factor }
            Listener_Data.Roll_Off_Factor := Factor;
           { Update immediately if directed }
            If Immediate
              then
                 My_Result := Update_Sound_Buffers;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Buffer error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_RollOffFactor := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_RollOffFactor := My_Result;
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Velocity := 0;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Velocity := My_Result;
              Exit;
            End;
       { Set the data }
        With Primary_Buffer^ do
          Begin
            With Listener_Data do
              Begin
                Velocity.X := X;
                Velocity.Y := Y;
                Velocity.Z := Z;
                Velocity.W := 0.0;
              End;
           { Update immediately if directed }
            If Immediate
              then
                My_Result := Update_Sound_Buffers;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Buffer error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Listener_Velocity := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Listener_Velocity := My_Result;
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Initialize_Sound := 0;
              Exit;
            End;
       { Start the sound }
        My_Result := 0;
        Sound.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'LnxSound.' + Title + ': Sound.Start error', My_Result );
             {$EndIf}
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Uninitialize_Sound := 0;
              Exit;
            End;
       { Stop the sound }
        My_Result := Primary_Buffer^.Stop_Sound( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Stop_Sound error ', My_Result );
             {$EndIf}
            End;
       { Decommision the structure }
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
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Unload_Wave starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Unload_Wave exiting, System unavailable' );
             {$EndIf}
              Unload_Wave := 0;
              Exit;
            End;
       { Reserve the structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnLoad_Wave exiting, Reserve_With_Fast error ', My_Result );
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
              TWriteLnInt( Trace_File, 'UnLoad_Wave: Stop_Sound_Internal error ', My_Result );
             {$EndIf}
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnLoad_Wave: Release_Fast error ', My_Result );
             {$EndIf}
            End;
        With Sound do
          Begin
           { Free up the buffer if using }
            My_Result := DestroyBuffer;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'UnLoad_Wave: DestroyBuffer error ', My_Result );
                 {$EndIf}
                End;
           { Free up the memory }
            If Samples <> Nil
              then
                Begin
                  FreeMem_Lock( Samples, Length );
                  Samples := Nil;
                  Length := 0;
                End;
           { Set the return code }
            Unload_Wave := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
          End;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnLoad_Wave exiting, Release_Fast error ', My_Result );
             {$EndIf}
              Unload_Wave := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Unload_Wave finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set volume.

    As previously defined.

***************************************)

    Function Set_Volume( Var Sound: Buffer2; Volume: LongInt ): LongInt;
      Var
        My_Result: LongInt;
        Hold,
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Volume starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Volume exiting, System unavailable' );
             {$EndIf}
              Set_Volume := 0;
              Exit;
            End;
       { Put the volume within range }
        If Volume < -10000
          then
            Volume := -10000
          else
            If Volume > 0
              then
                Volume := 0;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Volume exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Volume := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Volume := Invalid_Parameter;
       { Change the values }
        If not Sound.Type3D
          then
            Begin
             { Set set the same volume level across all the channels }
              Hold := Byte( ( ( 10000 + Volume ) * 255 ) div 10000 );
              For Indexer := 1 to Default_Channels do
                Sound.Volume_Array[ Indexer ] := Hold;
             { Update immediately }
              My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Set_Volume: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.Set_Voluem: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the result }
              Set_Volume := My_Result;
            End
          else
            FillChar( Sound.Volume_Array, SizeOf( Sound.Volume_Array ), #0 );
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Volume: Release_Fast error', My_Result );
             {$EndIf}
              Set_Volume := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Volume: Sound.Release_Fast error ', My_Result );
             {$EndIf}
              Set_Volume := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Volume finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set frequency.

    As previously defined.

***************************************)

    Function Set_Frequency( Var Sound: Buffer2; Frequency: DWord ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Frequency starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Frequency exiting, System unavailable' );
             {$EndIf}
              Set_Frequency := 0;
              Exit;
            End;
       { Put frequency withing acceptable range }
        If Frequency <> 0
          then
            If Frequency < 100
              then
                Frequency := 100
              else
                If Frequency > 100000
                  then
                    Frequency := 100000;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Frequency exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Frequency := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Frequency := Invalid_Parameter;
       { Change the values }
        If not Sound.Type3D
          then
            Begin
             { Set the frequency }
              Sound.Frequency_Value := Frequency;
             { Update immediately }
              My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Set_Frequency: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.Set_Frequency: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Frequency := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Frequency: Release_Fast error', My_Result );
             {$EndIf}
              Set_Frequency := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Frequency: Release_Fast error ', My_Result );
             {$EndIf}
              Set_Frequency := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Frequency finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set pan.

    As previously defined.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): LongInt;
      Var
        My_Result,
        Left_Hold,
        Right_Hold,
        Center_Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Pan starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Pan exiting, System unavailable' );
             {$EndIf}
              Set_Pan := 0;
              Exit;
            End;
       { Adjust the factor }
        If Factor < -10000
          then
            Factor := -10000
          else
            If Factor > 10000
              then
                Factor := 10000;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Set_Pan: --- Factor is ', Factor );
       {$EndIf}
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Pan := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Pan := Invalid_Parameter;
       { Set the values }
        If not Sound.Type3D
          then
            Begin
             { Se calculate the sound for the front 3 channels }
              Right_Hold := ( ( ( 10000 + Factor ) * 255 ) div 20000 );
              Left_Hold := 255 - Byte( Right_Hold );
              Center_Hold := ( ( ( 10000 - Abs( Factor ) ) * 255 ) div 10000 );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan: --- Left volume is ', Left_Hold );
              TWriteLnInt( Trace_File, 'Set_Pan: --- Right volume is ', Right_Hold );
              TWriteLnInt( Trace_File, 'Set_Pan: --- Center volume is ', Center_Hold );
             {$EndIf}
             { Then assign the values for the various possiblities }
              Case Primary_Buffer^.Current_Channels of
                1:
                  Begin
                    Sound.Volume_Array[ 1 ] := Byte( Center_Hold );
                  End;
                2:
                  Begin
                   { Front Left }
                    Sound.Volume_Array[ 1 ] := Byte( Left_Hold );
                   { Front Right }
                    Sound.Volume_Array[ 2 ] := Byte( Right_Hold );
                  End;
                3:
                  Begin
                   { Front Left }
                    Sound.Volume_Array[ 1 ] := Byte( Left_Hold );
                   { Front Right }
                    Sound.Volume_Array[ 2 ] := Byte( Right_Hold );
                   { Center Front }
                    Sound.Volume_Array[ 3 ] := Byte( Center_Hold );
                  End;
                4:
                  Begin
                   { Front Left }
                    Sound.Volume_Array[ 1 ] := Byte( Left_Hold );
                   { Front Right }
                    Sound.Volume_Array[ 2 ] := Byte( Right_Hold );
                   { Center Front }
                    Sound.Volume_Array[ 3 ] := Byte( Center_Hold );
                   { Low frequency }
                    Sound.Volume_Array[ 4 ] := Byte( Center_Hold );
                  End;
                5:
                  Begin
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
                  End;
                6:
                  Begin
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
                  End;
                7:
                  Begin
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
                  End;
                else
                  Begin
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
              End; {case}
             { Update immediately }
              My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Set_Pan: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.Set_Pan: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Pan := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan: Release_Fast error', My_Result );
             {$EndIf}
              Set_Pan := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan: Release_Fast error ', My_Result );
             {$EndIf}
              Set_Pan := My_Result;
            End;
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
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Parameters starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Get_Parameters exiting, System unavailable' );
             {$EndIf}
              Get_Parameters := 0;
              Exit;
            End;
       { Lock the whole structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Get_Parameters exiting, Reserve_Fast error ', My_Result );
             {$EndIf}
              Get_Parameters := My_Result;
              Exit;
            End;
       { Set the return value }
        Get_Parameters := Invalid_Parameter;
       { Get the data }
        If Sound.Type3D
          then
            Begin
              Data := Sound.Data3D;
              Get_Parameters := 0;
            End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Get_Parameters: Release_Fast error ', My_Result );
             {$EndIf}
              Get_Parameters := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Parameters finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone angles.

    As previously defined.

***************************************)

    Function Set_Cone_Angles( Var Sound: Buffer2; InsideAngle, OutsideAngle: DWord; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Cone_Angles';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Angles := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Cone_Angles := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
             { Set the angles }
              Sound.Data3D.Inside_Cone_Angle := InsideAngle;
              Sound.Data3D.Outside_Cone_Angle := OutsideAngle;
             { Update the sound immediately if directed }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Cone_Angles := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Cone_Angles := My_Result;
            End;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Orientation := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Cone_Orientation := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
              With Sound.Data3D do
                Begin
                 { Set the orientation }
                  Orientation.X := X;
                  Orientation.Y := Y;
                  Orientation.Z := Z;
                  Orientation.W := 0.0;
                 { Normalize the value }
                  Normalize( Orientation );
                End;
             { If directed, update the buffer immediately }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Cone_Orientation := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Cone_Orientation := My_Result;
            End;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Outside_Volume := 0;
              Exit;
            End;
       { Adjust the value to the range }
        If Volume > 0
          then
            Volume := 0
          else
            If Volume < -10000
              then
                Volume := -10000;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Cone_Outside_Volume := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
             { Update the volume }
              Sound.Data3D.Cone_Outside_Volume := Volume;
             { If directed, update the primary buffer immediately }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Cone_Outside_Volume := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume := My_Result;
            End;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Maximum_Distance := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance := My_Result;
              Exit;
            End;
       { Set the default return value }
        Set_Maximum_Distance := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
             { Change the distance }
              Sound.Data3D.Maximum_Distance := Distance;
             { If directed, update the primary buffer immediately }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
              { Set the return code }
              Set_Maximum_Distance := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Maximum_Distance := My_Result;
            End;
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
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Minimum_Distance := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance := My_Result;
              Exit;
            End;
       { Set default return value }
        Set_Minimum_Distance := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
             { Set the distance }
              Sound.Data3D.Minimum_Distance := Distance;
             { If directed, update the sound immediately }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return value }
              Set_Minimum_Distance := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Minimum_Distance := My_Result;
            End;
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
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_3DMode starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_3DMode exiting, System unavailable' );
             {$EndIf}
              Set_3DMode := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_3DMode exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
              Exit;
            End;
       { Set default return value }
        Set_3DMode := Invalid_Parameter;
       { Set the value }
        If Sound.Type3D
          then
            Begin
             { Set the mode for the sound }
              Sound.Data3D.Mode := Mode;
             { If directed, update the primary buffer }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Set_3DMode: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.Set_3DMode: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_3DMode := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_3DMode: Release_Fast error', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_3DMode: Release_Fast error ', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_3DMode finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set position.

    As previously defined.

***************************************)

    Function Set_Position( Var Sound: Buffer2; X, Y, Z: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Position';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Position := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Position := My_Result;
              Exit;
            End;
       { Set default return value }
        Set_Position := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
             { Set the position }
              With Sound.Data3D do
                Begin
                  Position.X := X;
                  Position.Y := Y;
                  Position.Z := Z;
                  Position.W := 0.0;
                End;
             { If directed, update the primary buffer immediately }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Position := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Position := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Position := My_Result;
            End;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer isn't available or is invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Velocity := 0;
              Exit;
            End;
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Velocity := My_Result;
              Exit;
            End;
       { Set default return value }
        Set_Velocity := Invalid_Parameter;
       { Set the values }
        If Sound.Type3D
          then
            Begin
             { Set the velocity }
              With Sound.Data3D do
                Begin
                  Velocity.X := X;
                  Velocity.Y := Y;
                  Velocity.Z := Z;
                  Velocity.W := 0.0;
                End;
            { Update immediately if directed }
              If Immediate
                then
                  My_Result := Primary_Buffer^.Update_Sound_Internal( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'LnxSound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Velocity := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Velocity := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              Set_Velocity := My_Result;
            End;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is invalid }
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Listener_Distance_Calculation_Method := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Exit if the buffer is invalid }
            If Invalid_Structure
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting; Structure invalid.' );
                 {$EndIf}
                  Set_Listener_Distance_Calculation_Method := 0;
                  Exit;
                End;
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
                 {$EndIf}
                  Set_Listener_Distance_Calculation_Method := My_Result;
                  Exit;
                End;
           { Set the value }
            Listener_Data.Distance_Calculation := Method;
           { Unlock the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return value }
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
        My_Result := 0;
       { Exit if the buffer is invalid }
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Sound_Medium := 0;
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
                  Set_Sound_Medium := 0;
                  Exit;
                End;
           { Reserve the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error ', My_Result );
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
           { We're done, release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Set_Sound_Medium := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set Roll-Off Factor.

    As previously defined, but not
    supported for Linux.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): LongInt;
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

  Procedure:  Uninitialize.

    This procedure deallocate any of the
    unit's internal structures.

***************************************)

    Procedure Uninitialize;
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'LnxSound.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}

       { Close down the sound system }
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
        WriteOut( 'LnxSound.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes all of
    the unit's internal data structures.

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
              Severe_Error_Dialog( 'LnxSound.Initialize: Primary_Buffer allocation error', Out_Of_Memory );
             {$EndIf}
              RunError( Out_Of_Memory );
            End;
       { Set up the new primary buffer }
        Primary_Buffer^.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Primary_Buffer^.Start error ', My_Result );
             {$EndIf}
             { Sound system unavailable, Dispose of the buffer }
              Memory_Lock;
              Dispose( Primary_Buffer );
              Memory_Unlock;
              Primary_Buffer := Nil;
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize: Primary buffer disposed of' );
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
    WriteOut( 'LnxSound starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'LnxSound.Txt', 'Unit starting' );
   {$IfDef Linux32}
    TWriteLn( Trace_File, '--- Compiled for Linux 32' );
   {$Else}
   {$IfDef Linux64}
    TWriteLn( Trace_File, '--- Compiled for Linux 64' );
   {$Else}
    TWriteLn( Trace_File, '--- Compiled for Linux unknown' );
   {$EndIf} {Linux64}
   {$EndIf} {Linux32}
   {$EndIf} {Trace}
    If ( Direction_Outside_Cone > 180 ) or ( Direction_Outside_Cone < 0 )
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Direction_Outside_Cone out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'LnxSound: Direction_Outside_Cone out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    If ( Direction_Inside_Cone > Direction_Outside_Cone ) or ( Direction_Inside_Cone < 0 )
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Direction_Inside_Cone out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'LnxSound: Direction_Inside_Cone out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    If ( Default_Channels > 8 ) or ( Default_Channels < 0 )
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Default_Channels out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'LnxSound: Default_Channels out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    If ( Default_Bits_Per_Sample <> 8 ) and ( Default_Bits_Per_Sample <> 16 )
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Default_Bits_Per_Sample out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'LnxSound: Default_Bits_Per_Sample out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'LnxSound started' );
   {$EndIf}
  End.


