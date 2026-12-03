(*****************************************************************************

  Unit OS2 Sound.
    Version 1.26

  This unit encapulates a Sound System for the OS/2 platform that can work
    simularly to WinSound, LnxSound and OALSound.

  Purpose:
    Handles internal specifics for the MM-OS/2 interface which can be
      pretty messy.

  How it works:
    It determines first if there is a working sound system.  If so, it sets
     up the system for use using a simple playlist that alternate between two
     small sound buffers.  A second, high priority thread takes care of
     watching which buffer is being played and filling which-ever buffer
     isn't playing at the moment.

  Features:
    Mirrors the other unit, even though it doesn't support all the same
      functions, to make cross codeing easier.
    Uses two seperate primary buffers for mixing.  This enables the mixer to
      write to which-ever buffer is not being played at the moment.
    Uses small buffer to reduce latency.
    Attempts to work without DART for backwards compatiblity with older
      versions of OS/2.
    Doesn't require the program to be of PM type; it will also work with Full
      Screen / Command Line applications as well.
    Not limited to playing a single instance of a sound sample at the same
      time.
    Supports 7.1 surround sound internally, but is limited by the ability of
      the sound driver to deliver benefits.
    Adds support for doppler variations due to temperature and common
      transmission mediums. (water, air, space)

  Limitations:
    Requires a dedicated high priority thread to handle sound mixing.  This
      can slow down the main thread performance considerably on single
      processor systems.
    Commit_Deferred_Settings has no effect.
    Too many concurrent frequency changes would slow down performance.
    Does not currently have provisions for arrival offset between the closest
      ear and the furthest. (applicable only for headset mode)
    Does not currently have provisions for sound muffling in the furthest ear.
      (applicable only in headset mode)
    Does not currently have provisions for arrival delay. (Delay due to
       distance of object from viewer)

  Authors:
    Paul Renaud - 2026, 2023, 2016-2021.

  Versions:
     1.00 - Original version.
     1.10 - Updated code to fix elusive Multi-thread memory allocation
            problems.
     1.20 - Updated code to provide immediate results.
     1.21 - Added minor improvements.
     1.22 - Updated code to fix errors with FreePascal.
     1.23 - various changes in attempt to trace OS/2 4.0 error.  Turns out to
            be that the mixer thread will crash on exit if it has exception
            handler.
     1.24 - Minor updates.
     1.25 - Updated code to provide better tolerance for thread delays.
     1.26 - Minor updates for faster performance.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 2.6+
    Speed Pascal/2 versions 1.5+

  Platforms:
    IBM OS/2, EComStation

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

Unit OS2Sound;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef OS2}
    For OS/2 or EComStation operating system only.
   {$EndIf}

    Uses
      SoundBse;

    Const
     { This value defines the sample size: currently 8 or 16 bits are supported }
      Default_Bits_Per_Sample = 16;

     { This value determines the requested sample rate }
      Default_Sample_Rate = 46100;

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
      PGuid = Pointer;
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
    up the primary buffer.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Finish_Primary_Buffer: LongInt;

(***************************************

  Function:  Commit deferred settings.

    Currently does nothing and is
    included solely for the purpose of
    mirroring the Windows interface. It
    returns zero if successful, other-
    wise an error code.

    Deferred setting are not currently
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
    true, it's considered a 3-
    dimensional sound object, otherwise
    it's a normal sound object.  It
    returns zero if successful, other-
    wise an error code.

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
    specified sound sample from playing,
    if it's still playing. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Stop_Sound( Var Sound: Buffer2 ): LongInt;

(***************************************

  Function:  Set volume.

    This function sets the volume of
    Sound sample.  A negative volume is
    supposed to reduce the sound while a
    positive volumn will have no effect.
    Volume should range from -10000 to
    0.  The function returns zero if
    successful, otherwise an error code.

    Note:
      This value does not work with
      3-dimensional sounds.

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

    Note:
      This value does not work with
      3-dimensional sounds.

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

    Note:
      This does not work with
      3-dimensional sounds.

***************************************)

    Function Set_Pan( Var Sound: Buffer2; Factor: LongInt ): LongInt;

(***************************************

  Function:  Get parameters.

    This function returns the 3-
    dimensional parameters if the sound
    sample is a 3-dimensional type.  If
    not, it will return with an error
    code and the data structure remains
    uneffected.  It returns zero if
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
    sample.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Minimum_Distance( Var Sound: Buffer2; Distance: Single; Immediate: Boolean ): LongInt;

(***************************************

  Function:  Set 3-dimensional Mode.

    This function sets the 3-dimensional
    mode for the sound sample.  It
    returns zero if successful, other-
    wise an error code.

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
    between the sound source and the listener.  It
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
    doesn't support 3-dimensional
    sounds, it returns an error code.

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

    It returns zero of successful,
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

   This function does nothing and is
   only included for compatability with
   the other sound systems.  It returns
   zero if successful, otherwise an
   error code.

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
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FastMath,
      MemLock,
      Threads,
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef FreePascal}
      MCI,
      MMIO,
      MMBase,
      DOSCalls,
     {$EndIf} {FP}
     {$IfDef SpeedPascal}
      MMIO,  { Appears to be unfinished }
      BseDOS,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2MM,
      OS2Base,
     {$EndIf} {VP}
      Semaphor;

    Const
     { This defines the maximum play list size, must be > 2 }
      Max_Buffer = 3;

     { This defines the length of the sleep time }
      Sleep_Length = 5;

     { This is the priority number given the mixing thread }
      Thread_Priority_Number = 30;  { Max = 31 }

     { This value is used to calculate the Buffer size.  Must be > 0 }
      Parts_Of_Second = 18;  {8 - 1, 2, 4, 18, 22 } {16 - 1, 2, 4, 5, 7-10, 12, 13, 16-20 }

     {$IfDef SpeedPascal}
     { These values are defined here because SpeedPascal/2 is incomplete }
      Data_Operation = 0;
      Branch_Operation = 1;
      Exit_Operation = 5;
      MCI_Wait = $2;
      MCI_DevType_WaveForm_Audio = 7;
      MCI_Open = 1;
      MCI_Close = 2;
      MCI_Play = 4;
      MCI_Seek = 5;
      MCI_Set = 12;
      MCI_SysInfo = 15;
      MCI_SysInfo_InstallName = $800;
      MCI_DevType_WaveForm_Audio_Name: PChar = 'Waveaudio';
      MCI_Open_PlayList = $800;
      MCI_Open_Shareable = $2000;
      MCI_Set_Audio_All = 0;
      MCI_Wave_Set_SamplesPerSec = $1000000;
      MCI_Wave_Set_Channels = $10000000;
      MCI_Wave_Set_BitsPerSample = $80000000;
      MCI_To_Start = $100;
     {$EndIf}

     {$IfDef FreePascal}
      Thread_State = Commit_Entire_Stack;  { Free Pascal doesn't know how to deal with uncommited stacks }
     {$Else}
      Thread_State = 0;
     {$EndIf}

     { This defines the stack size }
      Stack_Size = 32000;

    Type
     { This defines a single element of the play list - DO NOT CHANGE! }
      Play_List_Structure = packed Record
                              Command,
                              Operand1,
                              Operand2,
                              Operand3: LongInt;
                            End;

     { This defines the play list array - DO NOT CHANGE! }
      PlayList_Type = packed Array[ 0..Max_Buffer ] of Play_List_Structure;

     { This object takes care of the primary buffer }
      Buffer1 = Object( Primary_Buffer_Type )
                  Buffer0_Pointer,
                  Buffer1_Pointer: Pointer;
                  Buffer_Length: LongInt;
                  MCI_Handle: LongInt;
                  Handle: Hwnd;
                  PlayList: PlayList_Type;
                  Thread_Handle: Thread_Handle_Type;       { This holds the thread handle }
                  Thread_Semaphore: Signal_Semaphore_Type; { This semaphore is used to signal the thread }
                  Constructor Start( Window_Handle: HWnd; Var My_Result: LongInt );
                  Destructor Finish;
                  Procedure Dump_Buffers;
                  Function Update_Sound_Buffers: LongInt;
                  Function Update_Sound_Internal( Var Sound: Buffer2 ): LongInt;
                 { These functions are overrides }
                  Function Load_Wave_Internal( Var Sound: Buffer2; FileName: String ): LongInt; virtual;
                  Function Start_Sound_Internal( Var Sound: Buffer2; Looping: Boolean ): LongInt; virtual;
                  Function Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt; virtual;
                End;
     { Define a pointer for the primary buffer type }
      Buffer1_Pointer = ^Buffer1;

     {$IfDef SpeedPascal}
     { These types are defined because SpeedPascal is incomplete - DO NOT CHANGE! }
      PAnsiChar = CString;
      MCI_SysInfo_Parms = packed Record
                            hwndDummyCallback: hwnd;
                            pszReturn: pChar;
                            ulRetSize,
                            ulNumber: uLong;
                            usDeviceType,
                            usReserved0: uShort;
                            ulItem: uLong;
                            pSysInfoParm: Pointer;
                          End;
      MCI_Open_Parms = packed Record
                         hwndCallback: hwnd;
                         usDeviceID,
                         usReserved0: uShort;
                         pszDeviceType,
                         pszElementName,
                         pszAlias: pChar;
                       End;
      MCI_Wave_Set_Parms = packed Record
                             hwndCallback: hwnd;
                             ulTimeFormat,
                             ulSpeedFormat,
                             ulAudio,
                             ulLevel,
                             ulOver,
                             ulItem,
                             ulValue: uLong;
                             usInput,
                             usReserved0,
                             usOutput,
                             usReserved1,
                             usFormatTag,
                             usReserved2,
                             usChannels,
                             usReserved3: uShort;
                             ulSamplesPerSec,
                             ulAvgBytesPerSec: uLong;
                             usBlockAlign,
                             usReserved4,
                             usBitsPerSample,
                             usReserved5: uShort;
                           End;
      MCI_Generic_Parms = packed Record
                            hwndCallback: hwnd;
                          End;
      Wave_Header = packed Record
                      usFormatTag,
                      usChannels: UShort;
                      ulSamplesPerSec,
                      ulAvgBytesPerSec: ULong;
                      usBlockAlign,
                      usBitsPerSample: UShort;
                    End;
      XWav_HeaderInfo = packed Record
                          ulAudioLengthInMS,
                          ulAudioLengthInBytes: ULong;
                          pAdditionalInfomation: Pointer;
                        End;
      mmXWav_Header = packed Record
                        WaveHeader: Wave_Header;
                        XWavHeaderInfo: XWav_HeaderInfo;
                      End;
      mmAudioHeader = packed Record
                        ulHeaderLength,
                        ulContentType,
                        ulMedioType: ULong;
                        mmXWavHeader: mmXWav_Header;
                      End;
     {$EndIf} {SP}

    Var
     { This pointer holds the old exit procedure address }
      Old_Exit_Procedure: Pointer;

     { This holds the primary buffer }
      Primary_Buffer: Buffer1_Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

   {$IfDef SpeedPascal}
   { These routines are defined because SpeedPascal is incomplete }
    Imports

      Function MCISendCommand( usDeviceId, usMessage, ulParam1: ULong; Var Param2; usUserParm: ULong ): ULong;
        ApiEntry; MDM name 'mciSendCommand';

      Function MCIGetErrorString( ulError: ULong; pszBuffer: CString; usLength: UShort ): ULong;
        ApiEntry; MDM name 'mciGetErrorString';

      Function mmioRead( mmIO: hmmio; pchBuffer: PChar; cBytes: LongInt ): LongInt;
        ApiEntry; MMIO name 'mmioRead';

    End;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map error code.

    This function takes an error code
    and returns a string explanation for
    it.

***************************************)

    Function Map_Error_Code( Error_Code: LongInt ): String;
      Var
        My_Result: LongInt;
       {$IfDef SpeedPascal}
        Error_String: CString;
       {$Else}
        Error_String: String;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Error_Code starting' );
       {$EndIf}
       { Set the error string to unknown error, just in case }
        Error_String := 'Unknown error                                                                            ' + #0;
       {$IfDef SpeedPascal}
        My_Result := MCIGetErrorString( Error_Code, Error_String, SizeOf( Error_String ) );
       {$Else}
        My_Result := MCIGetErrorString( Error_Code, @Error_String[ 1 ], SizeOf( Error_String ) - 1 );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Map_Error_Code: MCIGetErrorString error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Map_Error_Code := Error_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Error_Code finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert pchar.

    This function converts a pchar value
    into a string value.

***************************************)

    Function Convert_PChar( Var Data ): String;
      Var
        Stuff: packed Array[ 0..256 ] of Char absolute Data;
        Indexer: Word;
        Result_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_PChar starting' );
       {$EndIf}
       { Initialize the variables }
        Indexer := 0;
        Result_String := '';
       { Run through the string converting the characters }
        While ( Indexer < 256 ) and ( Stuff[ Indexer ] <> #0 ) do
          Begin
            Result_String := Result_String + Stuff[ Indexer ];
            Inc( Indexer )
          End;
       { Set the return value }
        Convert_PChar := Result_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_PChar finished' );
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
    thread and does the mixing of the
    various sounds so that they can play
    together.  As such, it has to
    operate as fast as possilbe.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Mixer_Thread( Data: Pointer ): LongInt;
      Const
        Title = 'Mixer_Thread';
      Var
        Primary_Buffer: Buffer1_Pointer absolute Data;
        Hold1,
        Hold2,
        My_Result,
        Buffer_Count: LongInt;
        Buffer: Byte;
      Begin
       { Register the thread name }
        My_Result := Register_Thread_Name( Title );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil }
        If Primary_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Nil parameter' );
             {$EndIf}
              Mixer_Thread := Invalid_Pointer;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Nil parameter!', Invalid_Pointer );
             {$EndIf}
              Exit;
            End;
       { Exit if the structure is invalid }
        If Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Structure' );
             {$EndIf}
              Mixer_Thread := Invalid_Structure;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Invalid parameter!', Invalid_Structure );
             {$EndIf}
              Exit;
            End;

       (* Don't bother with exception handling code, it will crash on exit *)

       { Initialize variables }
        Buffer := 0;
        Buffer_Count := 0;
        Repeat
         { Get the status of each of the two buffers }
          Hold1 := Primary_Buffer^.PlayList[ 0 ].Operand3;
          Hold2 := Primary_Buffer^.PlayList[ 1 ].Operand3;
         { See if buffer 0 is playing }
          If ( Hold1 = 0 ) and ( Hold2 <> 0 ) and ( Buffer = 0 )
            then
              Begin
               { Writing Buffer 0 }
                Buffer := 1;
                Buffer_Count := 0;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Starting Buffer 0' );
               {$EndIf}
               { Can Alter buffer 1 now }
                With Primary_Buffer^ do
                  Case Current_Bits_Per_Sample of
                    8:
                      Mix_It8( Buffer1_Pointer, Buffer_Length, Mixer, Current_Channels );
                    16:
                      Mix_It16( Buffer1_Pointer, Buffer_Length, Mixer, Current_Channels );
                    else
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Invalid Bits_Per_Sample' );
                       {$EndIf}
                        Mixer_Thread := Out_Of_Range;
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'OS2Sound.' + Title + ': Invalid Bits_Per_Sample', Out_Of_Range );
                       {$EndIf}
                        Exit;
                      End;
                  End; {case}
              End
            else { See if buffer 1 is playing }
              If ( Hold2 = 0 ) and ( Hold1 <> 0 ) and ( Buffer = 1 )
                then
                  Begin
                   { Writing Buffer 1 }
                    Buffer := 0;
                    Buffer_Count := 0;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Starting Buffer 1' );
                   {$EndIf}
                   { Can Alter buffer 0 now }
                    With Primary_Buffer^ do
                      Case Current_Bits_Per_Sample of
                        8:
                          Mix_It8( Buffer0_Pointer, Buffer_Length, Mixer, Current_Channels );
                        16:
                          Mix_It16( Buffer0_Pointer, Buffer_Length, Mixer, Current_Channels );
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' exiting, Invalid Bits_Per_Sample' );
                           {$EndIf}
                            Mixer_Thread := Out_Of_Range;
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'OS2Sound.' + Title + ': Invalid Bits_Per_Sample', Out_Of_Range );
                           {$EndIf}
                            Exit;
                          End;
                      End; {case}
                  End
                else  { Buffer not ready or necessary }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Starting Sleep' );
                   {$EndIf}
                    Inc( Buffer_Count );
                   { Give up remaining time slice }
                   {$IfDef FreePascal}
                    DosSleep( Sleep_Length );
                    My_Result := 0;
                   {$Else}
                    My_Result := DosSleep( Sleep_Length );
                   {$EndIf} {FP}
                  End;
         { If the flag is set the program wants to end }
          My_Result := Check_Signal_Semaphore( Primary_Buffer^.Thread_Semaphore );
        Until My_Result = 0;
       { Set the return code }
        Mixer_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Temp_R_1}  (* Turn Range checking back on if switched off *)
 {$R+}
{$EndIf}
{$UnDef Temp_R_1}
{$IfDef Temp_Q_1}  (* Turn Overflow checking back on if switched off *)
 {$Q+}
{$EndIf}
{$UnDef Temp_Q_1}
{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer1 - Start.

    This method sets up the Buffer1
    structure for use.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Constructor Buffer1.Start( Window_Handle: HWnd; Var My_Result: LongInt );

     (* This sub-procedure closes the system for an emergency exit *)
      Procedure Close_System;
        Const
          Title = 'Buffer1.Start.Close_System';
        Var
          Our_Result,
          Send_Flags: LongInt;
          Close_Data: MCI_Generic_Parms;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          FillChar( Close_Data, SizeOf( Close_Data ), #0 );
          Send_Flags := MCI_Wait;
          Our_Result := MCISendCommand( MCI_Handle, MCI_Close, Send_Flags, Close_Data, 0 );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Buffer1.Start';
      Var
        System_Info: MCI_SysInfo_Parms;
        Open_Data: MCI_Open_Parms;
        Return_Name: packed Array[ 1..256 ] of Char;
        Set_Data: MCI_Wave_Set_Parms;
        Send_Flags,
        Sample_Rate_Attempt: LongWord;
        Channel_Attempt,
        Bits_Per_Sample_Attempt: Integer;
        Retry: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Max_Buffer < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, PlayList buffer too small' );
             {$EndIf}
              My_Result := Out_Of_Range;
              Exit;
            End;
       { Initialize the object }
        My_Result := 0;
        Primary_Buffer_Type.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Primary_Buffer_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer_Type.Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize internal variables }
        MCI_Handle := Identity;
        Handle := 0;
        PlayList[ 0 ].Command := Exit_Operation;
        Buffer0_Pointer := Nil;
        Buffer1_Pointer := Nil;
        Buffer_Length := 0;
       { Check out the sound system }
        FillChar( System_Info, SizeOf( System_Info ), #0 );
        FillChar( Return_Name, SizeOf( Return_Name ), #0 );
        System_Info.pszReturn := @Return_Name;
        System_Info.ulRetSize := SizeOf( Return_Name );
        System_Info.usDeviceType := MCI_DevType_WaveForm_Audio;
        System_Info.ulNumber := 0;
        Send_Flags := MCI_Wait or MCI_SysInfo_InstallName;
        My_Result := MCISendCommand( 0, MCI_SysInfo, Send_Flags, System_Info, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, MCISendCommand( MCI_SysInfo ) error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
             { Sound system non-existent, return with error code }
              Exit;
            End;
       { Now open up the primary buffer }
        FillChar( Open_Data, SizeOf( Open_Data ), #0 );
        Open_Data.pszDeviceType := MCI_DevType_WaveForm_Audio_Name;
        Open_Data.psZElementName := @PlayList[ 0 ];
        Send_Flags := MCI_Open_Shareable or MCI_Wait or MCI_Open_PlayList;
        My_Result := MCISendCommand( 0, MCI_Open, Send_Flags, Open_Data, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, MCISendCommand( MCI_Open ) error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
              Exit;
            End;
        MCI_Handle := Open_Data.usDeviceId;
       { Set up the primary buffer for default playing }
        FillChar( Set_Data, SizeOf( Set_Data ), #0 );
        Set_Data.ulAudio := MCI_Set_Audio_All;
        Send_Flags := LongWord( MCI_Wait or MCI_Wave_Set_SamplesPerSec or
                                MCI_Wave_Set_BitsPerSample or MCI_Wave_Set_Channels );
       { Lets try to get the most channels possible }
        Channel_Attempt := Default_Channels;
        Bits_Per_Sample_Attempt := Default_Bits_Per_Sample;
        Sample_Rate_Attempt := Default_Sample_Rate;
        Repeat
          Retry := False;
          Set_Data.usChannels := Channel_Attempt;
          Set_Data.usBitsPerSample := Bits_Per_Sample_Attempt;
          Set_Data.ulSamplesPerSec := Sample_Rate_Attempt;
         {$R-} {For FreePascal}
          My_Result := MCISendCommand( MCI_Handle, MCI_Set, Send_Flags, Set_Data, 0 );
         {$R+} {For FreePascal}
          If ( My_Result = 70668 ) and ( Channel_Attempt > 1 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Channel adjustment needed' );
               {$EndIf}
                Dec( Channel_Attempt );
                Retry := True;
              End;
          If ( My_Result = 70542 ) and ( Bits_Per_Sample_Attempt > 8 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Bits_Per_Sample adjustment needed' );
               {$EndIf}
                Case Bits_Per_Sample_Attempt of
                  33..64:
                    Bits_Per_Sample_Attempt := 32;
                  17..32:
                    Bits_Per_Sample_Attempt := 16;
                  9..16:
                    Bits_Per_Sample_Attempt := 8;
                  0..8:
                    Bits_Per_Sample_Attempt := 0;
                  else
                    Dec( Bits_Per_Sample_Attempt );
                End; {case}
                Retry := True;
                My_Result := 0;
              End;
          If ( My_Result = 70542 ) and ( Sample_Rate_Attempt > 1000 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Sample_Rate adjustment needed' );
               {$EndIf}
                Dec( Sample_Rate_Attempt );
                Retry := True;
              End;
        Until ( not Retry );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' stopping, MCISendCommand( MCI_Set ) error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': MCISendCommand( MCI_Set ) error', My_Result );
             {$EndIf}
              Close_System;
              Exit;
            End;
        Current_Channels := Channel_Attempt;
        Current_Bits_Per_Sample := Bits_Per_Sample_Attempt;
        Current_Samples_Per_Second := Sample_Rate_Attempt;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' --- Final channels is:', Current_Channels );
        TWriteLnInt( Trace_File, Title + ' --- Final Bits Per Sample is:', Current_Bits_Per_Sample );
        TWriteLnInt( Trace_File, Title + ' --- Final Samples Per Seconde is:', Current_Samples_Per_Second );
       {$EndIf}
       { Set up the handle }
        Handle := Window_Handle;
       { Caclulate the optimal buffer size }
        Buffer_Length := ( Current_Samples_Per_Second * Current_Channels *
                           Calculate_Bytes_Per_Sample( Current_Bits_Per_Sample ) ) div Parts_Of_Second;
       { Allocate the first buffer }
        GetMem_Lock( Buffer0_Pointer, Buffer_Length );
        If Buffer0_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' stopping, Buffer0 allocation error' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Buffer0 allocation error', My_Result );
             {$EndIf}
              Close_System;
              Dump_Buffers;
              Exit;
            End;
       { Fill the first buffer with silence }
        FillChar( Buffer0_Pointer^, Buffer_Length, #0 );
       { Allocate the second buffer }
        GetMem_Lock( Buffer1_Pointer, Buffer_Length );
        If Buffer1_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' stopping, Buffer1 allocation error' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Buffer1 allocation error', My_Result );
             {$EndIf}
              Close_System;
              Dump_Buffers;
              Exit;
            End;
       { Fill the second buffer with silence }
        FillChar( Buffer1_Pointer^, Buffer_Length, #0 );
       { Set up the new playlist }
        PlayList[ 0 ].Command := Data_Operation;
        PlayList[ 0 ].Operand1 := LongInt( Buffer0_Pointer );
        PlayList[ 0 ].Operand2 := Buffer_Length;
        PlayList[ 0 ].Operand3 := 0; { This will be the counter }
        PlayList[ 1 ].Command := Data_Operation;
        PlayList[ 1 ].Operand1 := LongInt( Buffer1_Pointer );
        PlayList[ 1 ].Operand2 := Buffer_Length;
        PlayList[ 1 ].Operand3 := 0; { This will be the counter }
        PlayList[ 2 ].Command := Branch_Operation;
        Playlist[ 2 ].Operand1 := 0;
        PlayList[ 2 ].Operand2 := 0;
        PlayList[ 2 ].Operand3 := 0;
       { Rewind the playlist to the beginning }
        Send_Flags := MCI_Wait or MCI_To_Start;
        My_Result := MCISendCommand( MCI_Handle, MCI_Seek, Send_Flags, Open_Data, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Seek ) error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': MCISendCommand( MCI_Seek ) error', My_Result );
             {$EndIf}
              Close_System;
              Dump_Buffers;
              Exit;
            End;
       { Start the new sound playlist playing }
        FillChar( Open_Data, SizeOf( Open_Data ), #0 );
        Send_Flags := 0;
        My_Result := MCISendCommand( MCI_Handle, MCI_Play, Send_Flags, Open_Data, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Play ) error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': MCISendCommand( MCI_Play ) error', My_Result );
             {$EndIf}
              Close_System;
              Dump_Buffers;
              Exit;
            End;
       { Set up the mixer thread signal semaphore }
        My_Result := Start_Signal_Semaphore( Thread_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Start_Signal_Semaphore error', My_Result );
             {$EndIf}
              Close_System;
              Dump_Buffers;
              Exit;
            End;
       { Start the mixer thread }
        My_Result := Spawn_Thread( Thread_Handle,
                                  {$IfDef FreePascal}
                                   @Mixer_Thread,
                                  {$Else}
                                   Mixer_Thread,
                                  {$EndIf}
                                   Primary_Buffer, Thread_State, Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Spawn_Thread error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Spawn_Thread error', My_Result );
             {$EndIf}
              Close_System;
              Dump_Buffers;
              Exit;
            End;
        If Thread_Handle <> Nil
          then
            Begin
             { The mixer thread needs a high priority }
              My_Result := Change_Thread_Priority( Thread_Handle, High, Thread_Priority_Number );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Change_Thread_Priority error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': Change_Thread_Priority error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '--- ' + Convert_Pchar( Return_Name ) );
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Buffer1 - Finish.

    This method closes down the Buffer1
    structure and frees up any memory
    it's using.

***************************************)

    Destructor Buffer1.Finish;
      Const
        Title = 'Buffer1.Finish';
      Var
        My_Result,
        Send_Flags,
        Thread_Result: LongInt;
        Close_Data: MCI_Generic_Parms;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Thread_Handle <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- starting decommision of Mixer Thread' );
             {$EndIf}
             { Signal the thread to stop }
              My_Result := Post_Signal_Semaphore( Thread_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': Post_Signal_Semaphore error', My_Result );
                   {$EndIf}
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Signal sent, waiting on thread' );
             {$EndIf}
             { Nothing to do but wait }
              My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': Wait_Thread_Done error', My_Result );
                   {$EndIf}
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Thread done, ending the semaphore' );
             {$EndIf}
             { Dispose of the semaphore }
              My_Result := End_Signal_Semaphore( Thread_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': End_Signal_Semaphore error', My_Result );
                   {$EndIf}
                  End;
              Thread_Handle := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': --- Starting finish of ancestor' );
       {$EndIf}
       { Destroy the base object }
        Primary_Buffer_Type.Finish;
       { Close the open sound system }
        If MCI_Handle <> Identity
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Starting close of sound system' );
             {$EndIf}
              FillChar( Close_Data, SizeOf( Close_Data ), #0 );
              Send_Flags := MCI_Wait;
              My_Result := MCISendCommand( MCI_Handle, MCI_Close, Send_Flags, Close_Data, 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Close ) error', My_Result );
                    TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': MCISendCommand( MCI_Close ) error', My_Result );
                   {$EndIf}
                  End;
              MCI_Handle := Identity;
            End;
       { Dispose of the internal buffers }
        Dump_Buffers;
       { Reset the buffer lenghts }
        Buffer_Length := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Buffer1 - Dump Buffers.

    This method disposes of the buffers.

***************************************)

    Procedure Buffer1.Dump_Buffers;
      Const
        Title = 'Buffer1.Dump_Buffers';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Buffer0_Pointer <> Nil ) and ( Buffer_Length > 0 )
          then
            Begin
              FreeMem_Lock( Buffer0_Pointer, Buffer_Length );
              Buffer0_Pointer := Nil;
            End;
        If ( Buffer1_Pointer <> Nil ) and ( Buffer_Length > 0 )
          then
            Begin
              FreeMem_Lock( Buffer1_Pointer, Buffer_Length );
              Buffer1_Pointer := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 - Start sound internal.

   This function starts a sound playing on the
   system sound-system.  If looping is true,
   the sound will be continiously looped until
   stopped with Sound_Stop, otherwise it's only
   played once.  It returns zero if successful,
   otherwise an error code.

*************************************************)

    Function Buffer1.Start_Sound_Internal( Var Sound: Buffer2; Looping: Boolean ): LongInt;
      Const
        Title = 'Buffer1.Start_Sound_Internal';
      Var
        My_Result: LongInt;
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit the function if device closed }
        If MCI_Handle = Identity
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
                       { Here we would calculate the volume array for a 3-dimensional sound }
                        My_Result := Calculate_3D_Sound( Sound );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Calculate_3D_Sound error', My_Result );
                             {$EndIf}
                            End;
                       { Here we calculate the doppler shift for a 3-dimensional sound }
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
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 - Stop Sound Internal.

   This function stops a sound thats playing on
   the system sound-system.  It returns zero if
   successful, otherwise an error code.

*************************************************)

    Function Buffer1.Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1.Stop_Sound_Internal';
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
       { Set default return code }
        Stop_Sound_Internal := Unavailable;
       { Initialize variables }
        My_Result := 0;
       { Of course if the sample is nil, it's already stopped }
        If ( Sound.Samples <> Nil )
          then
            Begin
             { Exit the function if device closed }
              If MCI_Handle = Identity
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
                   {$EndIf}
                    Exit;
                  End;
             { Search through the mixing structure for the matches, there may be more than one }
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
             { This is to make sure we don't get stuck in this loop forever }
              Emergency_Exit := Max_Loop;
              Repeat
               { Give the thread some time to start the purging }
               {$IfDef FreePascal}
                DosSleep( 100 );
               {$Else}
                My_Result := DosSleep( 100 );
               {$EndIf} {FP}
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
                    TWriteLn( Trace_File, Title + ': Wait loop overflow!' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': Loop overflow', Arithmetic_Overflow );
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

  Function:  Buffer1 - Load Wave Internal.

   This method reads in the file specified by the
   supplied filename, storing it in a sound buffer.
   It returns zero if successful, otherwise an
   error code.

*************************************************)

    Function Buffer1.Load_Wave_Internal( Var Sound: Buffer2; FileName: String ): LongInt;
      Const
        Title = 'Buffer1.Load_Wave_Internal';
      Var
        File_Handle: HMMIO;
        My_Result,
        Bytes_ReadIn: LongInt;
        AudioHeader: mmAudioHeader;
       {$IfDef SpeedPascal}
        Temp_File_Name: CString;
       {$Else}
        Temp_File_Name: String;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Load_Wave_Internal := 0;
       { Open the file }
        Temp_File_Name := FileName + #0;
       {$IfDef SpeedPascal}
        File_Handle := mmioOpen( Temp_File_Name, Nil, MMIO_Read );
       {$Else}
        File_Handle := mmioOpen( @Temp_File_Name[ 1 ], Nil, MMIO_Read );
       {$EndIf}
        If File_Handle = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, mmioOpen error' );
             {$EndIf}
              Load_Wave_Internal := File_Open_Failed;
              Exit;
            End;
       { Read in the header }
        My_Result := mmioGetHeader( File_Handle,
                                   {$IfDef SpeedPascal}
                                    AudioHeader, SizeOf( AudioHeader ), Bytes_ReadIn, 0, 0 );
                                   {$Else}
                                    @AudioHeader, SizeOf( AudioHeader ), @Bytes_ReadIn, 0, 0 );
                                   {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, mmioGetHeader error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := mmioClose( File_Handle, 0 );
              Exit;
            End;
       { Header is valid, store the specifics }
        Sound.Length := AudioHeader.mmXWavHeader.XWavHeaderInfo.ulAudioLengthInBytes;
        Sound.Samples_Per_Second := AudioHeader.mmXWavHeader.WaveHeader.ulSamplesPerSec;
        Sound.Bits_Per_Sample := AudioHeader.mmXWavHeader.WaveHeader.usBitsPerSample;
        Sound.Length_In_MS := AudioHeader.mmXWavHeader.XWavHeaderInfo.ulAudioLengthInMS;
        Sound.Wave_Format := AudioHeader.mmXWavHeader.WaveHeader.usFormatTag;
        Sound.Channels := AudioHeader.mmXWavHeader.WaveHeader.usChannels;
       { Allocate memory buffer for the sound }
        GetMem_Lock( Sound.Samples, Sound.Length );
        If Sound.Samples = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Load_Wave_Internal := Heap_Overflow;
              My_Result := mmioClose( File_Handle, 0 );
              Exit;
            End;
       { Read in the sound }
        My_Result := mmioRead( File_Handle, PChar( Sound.Samples ), Sound.Length );
        If My_Result <= 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, mmioRead error', -My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( -My_Result ) );
             {$EndIf}
              Load_Wave_Internal := -My_Result;
              My_Result := mmioClose( File_Handle, 0 );
              Exit;
            End;
        If My_Result <> Sound.Length
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Read length error' );
             {$EndIf}
              Load_Wave_Internal := Unexpected_EOF;
              My_Result := mmioClose( File_Handle, 0 );
              Exit;
            End;
       { Close the file }
        My_Result := mmioClose( File_Handle, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, mmioclose error', My_Result );
              TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
            End;
       { Set the return code }
        Load_Wave_Internal := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 - Update Sound Internal.

   This function updates a sound thats playing on
   the system sound-system.  It returns zero if
   successful, otherwise an error code.

*************************************************)

    Function Buffer1.Update_Sound_Internal( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1.Update_Sound_Internal';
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
              If MCI_Handle = Identity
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
                               { Here we calculate the new doppler shift for a 3-dimensional sound }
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
        TWRiteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
     End;

(*************************************************

  Function:  Buffer1 - Update Sound Buffers.

   This function updates all the sound buffers
   following a change to the listener parameters.
   It returns zero if successful, otherwise an
   error code.

*************************************************)

    Function Buffer1.Update_Sound_Buffers: LongInt;
      Const
        Title = 'Buffer1.Update_Sound_Buffers';
      Var
        My_Result: LongInt;
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWRiteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Exit the function if device closed }
        If MCI_Handle = Identity
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Device is closed.' );
             {$EndIf}
              Update_Sound_Buffers := Unavailable;
              Exit;
            End;
       { Search through the mixing structure for all the 3-dimensional sounds }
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
                   { Here we calculate the new doppler shift for a 3-dimensional sound }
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
        TWRiteLnInt( Trace_File, Title + ' finished, result is', My_Result );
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
              Severe_Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer unallocated', Invalid_Parameter );
             {$EndIf}
              RunError( Invalid_Parameter );
            End;
       { If the primary buffer is already set, unset it }
       {$IfDef FreePascal}
        My_Result := Finish_Primary_Buffer();  { Free Pascal bug! }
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
              Error_Dialog( 'OS2Sound.' + Title + ': Finish_Primary_Buffer error', My_Result );
             {$EndIf}
            End;
       { Set up the new primary buffer }
        Primary_Buffer^.Start( Handle, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer^.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer^.Start error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Finish_Primary_Buffer := 0;
       { Exit if the buffer is nil or the structure invalid }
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
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure!' );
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Start_Sound exiting, Invalid structure' );
             {$EndIf}
              Start_Sound := 0;
              Exit;
            End;
       { Start the sound playing }
        My_Result := Primary_Buffer^.Start_Sound( Sound, Looping );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Start_Sound: Primary_Buffer.Start_Sound error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Start_Sound: Primary_Buffer.Start_Sound error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Start_Sound := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Sound finished' );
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Stop_Sound exiting, Invalid structure' );
             {$EndIf}
              Stop_Sound := 0;
              Exit;
            End;
       { Stop the sound from playing }
        My_Result := Primary_Buffer^.Stop_Sound( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Stop_Sound: Primary_Buffer.Stop_Sound error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Stop_Sound: Primary_Buffer.Stop_Sound error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Stop_Sound := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Sound finished' );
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Load_Wave exiting, Invalid structure' );
             {$EndIf}
              Load_Wave := 0;
              Exit;
            End;
       { Load the wave structure }
        My_Result := Primary_Buffer^.Load_Wave( Sound, File_Name, Buffer3D );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Load_Wave: Primary_Buffer.Load_Wave error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Load_Wave: Primary_Buffer.Load_Wave error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Load_Wave := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Load_Wave finished' );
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Commit_Deferred_Settings := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Reserve the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting: Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Commit_Deferred_Settings := My_Result;
                  Exit;
                End;
{Unsupported}
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Commit_Deferred_Settings := My_Result;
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
              Get_Listener_Parameters := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Reserve the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Get_Listener_Parameters := My_Result;
                  Exit;
                End;
           { Get the data }
            Data := Listener_Data;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Faster error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Get_Listener_Parameters := My_Result;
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Distance_Factor := 0;
              Exit;
            End;
       { Adjust the parameter }
        If Factor <= 0.0001
          then
            Factor := 0.0001;
        With Primary_Buffer^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Distance_Factor := My_Result;
                  Exit;
                End;
           { Set the values }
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
                  Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                End;
           { Set the return code }
            Set_Listener_Distance_Factor := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Distance_Factor := My_Result;
                End;
          End;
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Doppler_Factor := 0;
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
        With Primary_Buffer^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Doppler_Factor := My_Result;
                  Exit;
                End;
           { Set the values }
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
                  Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                End;
           { Set the return value }
            Set_Listener_Doppler_Factor := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Doppler_Factor := My_Result;
                End;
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Orientation := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Orientation := My_Result;
                  Exit;
                End;
           { Set the values }
            With Listener_Data do
              Begin
               { Set front pointer }
                Orientation_Front.X := X_Front;
                Orientation_Front.Y := Y_Front;
                Orientation_Front.Z := Z_Front;
                Orientation_Front.W := 0.0;
                Normalize( Orientation_Front );
               { Set top pointer }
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
                  Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                End;
           { Set the return code }
            Set_Listener_Orientation := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Orientation := My_Result;
                End;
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Position := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Position := My_Result;
                  Exit;
                End;
           { Set the values }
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
                  Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                End;
           { Set the return value }
            Set_Listener_Position := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Position := My_Result;
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set listener roll-off factor.

    As previously defined.

***************************************)

    Function Set_Listener_RollOffFactor( Factor: Single; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_Listener_RollOffFactor';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_RollOffFactor := 0;
              Exit;
            End;
       { Adjust the parameter }
        If Factor < 0.0
          then
            Factor := 0.0
          else
            If Factor > 10.0
              then
                Factor := 10.0;
        With Primary_Buffer^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_RollOffFactor := My_Result;
                  Exit;
                End;
           { Set the value }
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
                  Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                End;
           { Set the return value }
            Set_Listener_RollOffFactor := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_RollOffFactor := My_Result;
                End;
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Set_Listener_Velocity := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Velocity := My_Result;
                  Exit;
                End;
           { Set the values }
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
                  Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Buffers error', My_Result );
                 {$EndIf}
                End;
           { Set the return value }
            Set_Listener_Velocity := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Velocity := My_Result;
                End;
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
        My_Result := 0;
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Initialize_Sound := 0;
              Exit;
            End;
       { Start the sound object }
        Sound.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Start error', My_Result );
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
       { Exit if the buffer is nil or the structure invalid }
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
              TWriteLnInt( Trace_File, Title + ': Stop_Sound error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Stop_Sound error', My_Result );
             {$EndIf}
            End;
       { Release resources used by the sound object }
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Unload_Wave exiting, System unavailable' );
             {$EndIf}
              Unload_Wave := 0;
              Exit;
            End;
        With Primary_Buffer^ do
          Begin
           { lock the structures }
            My_Result := Reserve_With_Fast( Sound );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'UnLoad_Wave exiting, Reserve_With_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.UnLoad_Wave: Reserve_With_Fast error', My_Result );
                 {$EndIf}
                  Unload_Wave := My_Result;
                  Exit;
                End;
           { Stop the sound if it's playing }
            My_Result := Stop_Sound_Internal( Sound );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'UnLoad_Wave: Stop_Sound_Internal error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.UnLoad_Wave: Stop_Sound_Internal error', My_Result );
                 {$EndIf}
                End;
           { Release the primary buffer }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'UnLoad_Wave: Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.UnLoad_Wave: Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Free up the buffer if using }
        My_Result := Sound.DestroyBuffer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'UnLoad_Wave: DestroyBuffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.UnLoad_Wave: Sound.DestroyBuffer error', My_Result );
             {$EndIf}
            End;
       { Free up the memory }
        If Sound.Samples <> Nil
          then
            Begin
              FreeMem_Lock( Sound.Samples, Sound.Length );
              Sound.Samples := Nil;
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
              TWriteLnInt( Trace_File, 'UnLoad_Wave exiting, Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.UnLoad_Wave: Release_Fast error', My_Result );
             {$EndIf}
              Unload_Wave := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Unload_Wave finished' );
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
        Indexer: LongWord;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Volume starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Volume exiting, System unavailable' );
             {$EndIf}
              Set_Volume := 0;
              Exit;
            End;
       { Adjust the parameters }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Set_Volume: Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Volume := My_Result;
              Exit;
            End;
       { Set the default return code }
        Set_Volume := Invalid_Parameter;
       { Change the values }
        If not Sound.Type3D
          then
            Begin
             { Set the same volume level across all the channels }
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
                    Error_Dialog( 'OS2Sound.Set_Volume: Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Set_Volume: Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Volume := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Volume: Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Set_Volume: Sound.Release_Fast error', My_Result );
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
      Const
        Title = 'Set_Frequency';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Frequency := 0;
              Exit;
            End;
       { Adjust the parameters }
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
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
                    TWriteLnInt( Trace_File, Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Frequency := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Set_Frequency := My_Result;
            End;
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
        My_Result,
        Left_Hold,
        Right_Hold,
        Center_Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Pan starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Set_Pan exiting, System unavailable' );
             {$EndIf}
              Set_Pan := 0;
              Exit;
            End;
       { Adjust the parameters }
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
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Set_Pan: Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Pan := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Pan := Invalid_Parameter;
       { Change the values }
        If not Sound.Type3D
          then
            Begin
             { Calculate the sound volume for the front 3 channels }
              Right_Hold := ( ( ( 10000 + Factor ) * 255 ) div 20000 );
              Left_Hold := 255 - Byte( Right_Hold );
              Center_Hold := ( ( ( 10000 - Abs( Factor ) ) * 255 ) div 10000 );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan: --- Left volume is', Left_Hold );
              TWriteLnInt( Trace_File, 'Set_Pan: --- Right volume is', Right_Hold );
              TWriteLnInt( Trace_File, 'Set_Pan: --- Center volume is', Center_Hold );
             {$EndIf}
             { Then assign the values for the various possiblities }
              Case Primary_Buffer^.Current_Channels of
                1:
                  With Sound do
                    Volume_Array[ 1 ] := Byte( Center_Hold );
                2:
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                    End;
                3:
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                     { Center Front }
                      Volume_Array[ 3 ] := Byte( Center_Hold );
                    End;
                4:
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                     { Center Front }
                      Volume_Array[ 3 ] := Byte( Center_Hold );
                     { Low frequency }
                      Volume_Array[ 4 ] := Byte( Center_Hold );
                    End;
                5:
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                     { Center Front }
                      Volume_Array[ 3 ] := Byte( Center_Hold );
                     { Low frequency }
                      Volume_Array[ 4 ] := Byte( Center_Hold );
                     { Side Left }
                      Volume_Array[ 5 ] := Byte( Left_Hold );
                    End;
                6:
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                     { Center Front }
                      Volume_Array[ 3 ] := Byte( Center_Hold );
                     { Low frequency }
                      Volume_Array[ 4 ] := Byte( Center_Hold );
                     { Side Left }
                      Volume_Array[ 5 ] := Byte( Left_Hold );
                     { Side Right }
                      Volume_Array[ 6 ] := Byte( Right_Hold );
                    End;
                7:
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                     { Center Front }
                      Volume_Array[ 3 ] := Byte( Center_Hold );
                     { Low frequency }
                      Volume_Array[ 4 ] := Byte( Center_Hold );
                     { Side Left }
                      Volume_Array[ 5 ] := Byte( Left_Hold );
                     { Side Right }
                      Volume_Array[ 6 ] := Byte( Right_Hold );
                     { Back Left }
                      Volume_Array[ 7 ] := Byte( Left_Hold shr 1 );
                    End;
                else
                  With Sound do
                    Begin
                     { Front Left }
                      Volume_Array[ 1 ] := Byte( Left_Hold );
                     { Front Right }
                      Volume_Array[ 2 ] := Byte( Right_Hold );
                     { Center Front }
                      Volume_Array[ 3 ] := Byte( Center_Hold );
                     { Low frequency }
                      Volume_Array[ 4 ] := Byte( Center_Hold );
                     { Side Left }
                      Volume_Array[ 5 ] := Byte( Left_Hold );
                     { Side Right }
                      Volume_Array[ 6 ] := Byte( Right_Hold );
                     { Back Left }
                      Volume_Array[ 7 ] := Byte( Left_Hold shr 1 );
                     { Back Right }
                      Volume_Array[ 8 ] := Byte( Right_Hold shr 1 );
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
                    Error_Dialog( 'OS2Sound.Set_Pan: Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, 'Set_Pan: Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Set_Pan: Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Pan := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Set_Pan: Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.Set_Pan: Sound.Release_Fast error', My_Result );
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
      Const
        Title = 'Get_Parameters';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Parameters := My_Result;
              Exit;
            End;
       { Set default return code }
        Get_Parameters := Invalid_Parameter;
       { Set the values }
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
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Get_Parameters := My_Result;
            End;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles := My_Result;
              Exit;
            End;
       { Set default return code }
        Set_Cone_Angles := Invalid_Parameter;
       { Change the values }
        If Sound.Type3D
          then
            Begin
             { Set the angles }
              With Sound.Data3D do
                Begin
                  Inside_Cone_Angle := InsideAngle;
                  Outside_Cone_Angle := OutsideAngle;
                End;
             { Update the sound internally }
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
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
       { Exit if the buffer is nil or the structure invalid }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation := My_Result;
              Exit;
            End;
       { Set the return code }
        Set_Cone_Orientation := Invalid_Parameter;
       { Change the values }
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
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
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
             {$EndIf}
              Set_Cone_Outside_Volume := 0;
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
       { Lock both structures }
        My_Result := Primary_Buffer^.Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume := My_Result;
              Exit;
            End;
       { Set the return code }
        Set_Cone_Outside_Volume := Invalid_Parameter;
       { Change the values }
        If Sound.Type3D
          then
            Begin
             { Set the value }
              Sound.Data3D.Cone_Outside_Volume := Volume;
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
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
       { Exit if the buffer is nil or the structure invalid }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance := My_Result;
              Exit;
            End;
       { Set the return code }
        Set_Maximum_Distance := Invalid_Parameter;
       { Change the values }
        If Sound.Type3D
          then
            Begin
             { Set the distance }
              Sound.Data3D.Maximum_Distance := Distance;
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance := My_Result;
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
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
       { Exit if the buffer is nil or the structure invalid }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the return code }
        Set_Minimum_Distance := Invalid_Parameter;
       { Change the values }
        If Sound.Type3D
          then
            Begin
             { Set the distance }
              Sound.Data3D.Minimum_Distance := Distance;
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
                   {$EndIf}
                  End;
             { Set the return code }
              Set_Minimum_Distance := My_Result;
            End;
       { Release the primary buffer }
        My_Result := Primary_Buffer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set 3-dimensional mode.

    As previously defined.

***************************************)

    Function Set_3DMode( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): LongInt;
      Const
        Title = 'Set_3DMode';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the buffer is nil or the structure invalid }
        If ( Primary_Buffer = Nil ) or Primary_Buffer^.Invalid_Structure
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, System unavailable' );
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set default return code }
        Set_3DMode := Invalid_Parameter;
       { Change the values }
        If Sound.Type3D
          then
            Begin
             { Set the mode for the sound }
              Sound.Data3D.Mode := Mode;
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Set_3DMode := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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
       { Exit if the buffer is nil or the structure invalid }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the return code }
        Set_Position := Invalid_Parameter;
       { Change the values }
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Position := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Set_Position := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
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
       { Exit if the buffer is nil or the structure invalid }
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the return code }
        Set_Velocity := Invalid_Parameter;
       { Change the values }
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
                    Error_Dialog( 'OS2Sound.' + Title + ': Update_Sound_Internal error', My_Result );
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
              TWriteLnInt( Trace_File, Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
              Set_Velocity := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Primary_Buffer.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Release the sound structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Set_Velocity := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Sound.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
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
       { Exit if the buffer is nil }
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
           { Exit if the structure is invalid }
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
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Listener_Distance_Calculation_Method := My_Result;
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Exit;
                End;
           { Set the value }
            Listener_Data.Distance_Calculation := Method;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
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
        My_Result := 0;
       { Exit if the buffer is nil }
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
                  TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                 {$EndIf}
                  Set_Sound_Medium := My_Result;
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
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
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'OS2Sound.' + Title + ': Release_Fast error', My_Result );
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
    supported for OS/2.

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

    This procedure deallocated any of
    this unit's internal structures.

***************************************)

    Procedure Uninitialize;
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'OS2Sound.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       {$IfDef FreePascal}
        My_Result := Finish_Primary_Buffer();  { Free Pascal Bug! }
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
        TWriteLn( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'OS2Sound.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes all
    of this unit's internal data
    structures.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
        Structure_Size: LongWord;
        Window_Handle: HWnd;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize variables }
        Primary_Buffer := Nil;
       { Verify sizes: For sake of SpeedPascal mostly }
        Structure_Size := SizeOf( MCI_SysInfo_Parms );
        If Structure_Size <> 28
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: MCI_SysInfo_Parms: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Open_Parms );
        If Structure_Size <> 20
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: MCI_Open_Parms: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Wave_Set_Parms );
        If Structure_Size <> 64
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: MCI_Wave_Set_Parms: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Generic_Parms );
        If Structure_Size <> 4
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: MCI_Generic_Parms: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( Wave_Header );
        If Structure_Size <> 16
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: Wave_Header: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( XWav_HeaderInfo );
        If Structure_Size <> 12
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: XWav_HeaderInfo: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( mmXWav_Header );
        If Structure_Size <> 28
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: mmXWav_Header: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( mmAudioHeader );
        If Structure_Size <> 40
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize stopping: mmAudioHeader: Invalid size' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'OS2Sound.Initialize: Structure size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
       { Initialize global variables }
        Window_Handle := 0;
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
              Severe_Error_Dialog( 'OS2Sound.Initialize: Primary buffer allocation error', Out_Of_Memory );
             {$EndIf}
              RunError( Out_Of_Memory );
            End;
       { Set up the new primary buffer }
        Primary_Buffer^.Start( Window_Handle, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Primary_Buffer^.Start error', My_Result );
             {$EndIf}
             { Sound system unavailable, Dispose of the buffer }
              Memory_Lock;
              Dispose( Primary_Buffer );
              Memory_Unlock;
              Primary_Buffer := Nil;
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

  Unit main.

    Set up the trace file if necessary.
    Verify the structure sizes.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'OS2Sound starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'OS2Sound.Txt', 'Unit starting' );
   {$EndIf} {Trace}
    If ( Direction_Outside_Cone > 180 ) or ( Direction_Outside_Cone < 0 )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Invalid Direction_Outside_Cone value!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Direction_Outside_Cone: Out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'OS2Sound - Direction_Outside_Cone out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    If ( Direction_Inside_Cone > Direction_Outside_Cone ) or ( Direction_Inside_Cone < 0 )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Invalid Direction_Inside_Cone value!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Direction_Inside_Cone: Out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'OS2Sound - Direction_Inside_Cone out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    If ( Default_Channels > 8 ) or ( Default_Channels < 0 )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Invalid Default_Channels value!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Default_Channels: Out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'OS2Sound - Default_Channels out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    If ( Default_Bits_Per_Sample <> 8 ) and ( Default_Bits_Per_Sample <> 16 )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Invalid Default_Bits_Per_Sample value!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Stopping: Default_Bits_Per_Sample: Out of range' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'OS2Sound - Default_Bits_Per_Sample out of range', Out_Of_Range );
         {$EndIf}
          RunError( Out_Of_Range );
        End;
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'OS2Sound started' );
   {$EndIf}
  End.



