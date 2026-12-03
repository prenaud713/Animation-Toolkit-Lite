(*****************************************************************************

  Unit Windows Sound.
    Version 1.22

  This unit encapulates the Sound System for the Windows platform than can
    work simularly to OS2Sound, LnxSound and OALSound.

  Purpose:
    Handles internal specifics for the DirectSound interface which can be
      pretty messy.

  How it works:
    The code first determines if the application is a console application or
    a windowed application.
      If it's a console application, it sets everything up to operate with no
        further input required.
      On the other hand if it's a windowed application, everything is set up
        with dummy methods until the main window is created.  At that time,
        it's the responsibily to the window application to call
        Start_Primary_Sound_Buffer with the main window handle to set things
        up right.

  Features:
    Mirrors the other units, even though it doesn't support all the same
      features, to make cross coding easier.
    Attempts to handle all the overhead at the start of the program.

  Limitations:
    For some weird reason, changing a sound's attributes while it's playing
      has immediate effects ( Even if it's not looped )
    DirectSound must have a Window_Handle to work so a workaround had to be
      devised to handle both window and console applications.

  Versions:
     1.00 - Original version.
     1.10 - Updated code to prevent the changing of the window handle after
            the first call to Start_Primary_Sound_Buffer.
     1.11 - Updated code to fix elusive Multi-thread memory allocation
            problem.
     1.20 - Updated code for sound overlapping.
     1.21 - Updated code for tracing.
     1.22 - Minor updates for code size.

  Authors:
    Paul Renaud - 2016-2022.

  Dedication:
    To my cousin Ray.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 2.6+
    Delphi versions 4+
    Speed Pascal versions 1.5+

  Platforms:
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

Unit WinSound;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef WindowsAll}
    Only for Microsoft Windows operating system.
   {$EndIf}

    Uses
     {$IfDef WindowsAll}
      DSound,
     {$IfDef SpeedPascal}
      WinCon,
      WinBase,
      WinUser,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$EndIf} {Win}
      Semaphor;

    Const
     { This defines the requested channels }
      DS_ChansPerSample = 1;

     { This defines the requested sample size in bits }
      DS_BitsPerSample = 8;

     { This defines the requested sample rate }
      DS_SampleRate = 22050;

     { These are the mode values }
      DS3DMode_Normal = 0;
      DS3DMode_HeadRelative = 1;
      DS3DMode_Disable = 2;

     { This defines the maximum sources per sound; used for overlapping sound plays }
      Max_Sources = 3;

    Type
     { This defines a point - DO NOT CHANGE! }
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

     { This structure defines the Source array }
      Source_Type = packed Record
                      Data: IDirectSoundBuffer;
                      Data3D: IDirectSound3DBuffer;
                    End;

     { This is the data structure that stores the sound buffer }
      Buffer2 = Object( Semaphore_Object_Type )
                  Sample: ^Byte;
                  Length: LongWord;
                  Constructor Start( Var My_Result: LongInt );
                  Destructor Finish;
                  Function DestroyBuffers: LongInt;
                  Function FillBuffer: LongInt;
                 Private
                  Current_Source: Word;
                  My_Sources: packed Array[ 1 .. Max_Sources ] of Source_Type;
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

    This function handles setting up the
    primary buffer for the sound system.
    If the sound system becomes
    operational, it sets all the
    variable procedure to the proper
    locations to handle their functions.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Start_Primary_Sound_Buffer( Window_Handle: Hwnd ): LongInt;

(*************************************************

  Variable function:  Finish primary sound buffer.

    This function can be called at the conclusion
    of the program to close the primary buffer.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Var
      Finish_Primary_Buffer: Function: LongInt;

(*************************************************

  Variable function:  Commit deferred settings.

    This function commits any settings that were
    deferred.  Any settings that were called with
    Immediate set to false will be deferred until
    this method is called.  It returns zero if
    successful, otherwise an error code.

*************************************************)

      Commit_Deferred_Settings: Function: LongInt;

(*************************************************

  Variable function:  Get listener parameters.

    This function attempts to get the listener
    parameters from the primary buffer.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

      Get_Listener_Parameters: Function( Var Data: Data_Listener_Type ): LongInt;

(*************************************************

  Variable function:  Set listener distance factor.

    This function sets the listener distance
    factor in the primary buffer.  This is the
    volume drop that occures with greater distance
    between the sound source and the listener. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

      Set_Listener_Distance_Factor: Function( Factor: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set listener doppler factor.

    This function sets the listener doppler factor
    in the primary buffer.  The doppler factor
    effects the distortion in sound caused by it's
    movement towards or away from the listening
    subject.  It returns zero if successful,
    otherwise an error code.

*************************************************)

      Set_Listener_Doppler_Factor: Function( Factor: Single; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set listener orientation.

    This function sets the orientation of the
    listener.  For most applications it won't be
    changed as it's usually defaulted to directly
    towards the front speakers.  It returns zero
    if successful, otherwise an error code.

*************************************************)

      Set_Listener_Orientation: Function( X_Front, Y_Front, Z_Front, X_Top, Y_Top,
                                          Z_Top: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set listener position.

    This function sets the listener position
    relative to the speakers.  For most
    applications, it won't be changed as it's
    usually in front of the speakers.  It returns
    zero if successful, otherwise an error code.

*************************************************)

      Set_Listener_Position: Function( X, Y, Z: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set roll-off factor.

    This function changes the roll-off factor of
    the primary buffer.  This value should be only
    between 0 and 10.  It returns zero if
    successful, otherwise an error code.

*************************************************)

      Set_Listener_RollOffFactor: Function( Factor: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set listener velocity.

    This function changes the velocty of the
    listener as a vector.  The velocity of the
    listener can have an effect on the sound pitch
    as well as the velocity of the sound
    productor.  It returns zero if successful,
    otherwise an error code.

    See doppler effect.

*************************************************)

      Set_Listener_Velocity: Function( X, Y, Z: D3DValue; Immediate: Boolean ): LongInt;

(***************************************

  Variable function:  Initialize sound.

    This is the constructor method of
    the sound buffer.  It initializes
    all it's internal variables.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

      Initialize_Sound: Function( Var Sound: Buffer2 ): LongInt;

(***************************************

  Variable function:  Uninitialize sound.

    This is the destructor method of the
    sound buffer.  It returns all the
    internal data back to the system and
    decommissions the sound structure.
    It returns zero if successful,
    otherwise an error code.

***************************************)

      Uninitialize_Sound: Function( Var Sound: Buffer2 ): LongInt;

(***************************************

  Variable function:  Load wave.

    This function is called to read in
    the data for the sound buffer from a
    wave file.  If the buffer3D flag is
    true, it's considered a 3-d sound
    object, otherwise it's a normal
    sound object.  It returns zero if
    successful, otherwise an error code.

***************************************)

      Load_Wave: Function( Var Sound: Buffer2; File_Name: String; Buffer3D: Boolean ): LongInt;

(***************************************

  Variable function:  Unload Wave.

    This function clears the wave so
    that it can be re-used. It returns
    zero if successful, otherwise an
    error code.

***************************************)

      Unload_Wave: Function( Var Sound: Buffer2 ): LongInt;

(***************************************

  Variable function:  Start sound.

    This function starts the sound
    playing on the system.  If looping
    is set, the sound will immediately
    repeat after it's finished until
    it's called off by stop_sound or the
    sound system is decommissioned at
    program end.  It returns zero if
    successful, otherwise an error code.

***************************************)

      Start_Sound: Function( Var Sound: Buffer2; Looping: Boolean ): LongInt;

(***************************************

  Variable function:  Stop sound.

    This function will stop the
    specified sound sample from playing
    if it's still playing.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

      Stop_Sound: Function( Var Sound: Buffer2 ): LongInt;

(***************************************

  Variable function:  Set volume.

    This function sets the volume of
    Sound sample.  A negative volume is
    supposed to reduce the sound while a
    positive volumn will have no effect.
    Volume should range from -10000 to
    0.  The function returns zero if
    successful, otherwise an error code.

***************************************)

      Set_Volume: Function( Var Sound: Buffer2; Volume: LongInt ): LongInt;

(***************************************

  Variable function:  Set frequency.

    This function changes the frequency
    of the sound sample.  A frequency of
    0 is normal, otherwise it should be
    in the range of 100 to 10000.  Small
    values slow it down, while large
    values speed it up.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

      Set_Frequency: Function( Var Sound: Buffer2; Frequency: DWord ): LongInt;

(***************************************

  Variable function:  Set Pan.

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

    Does not work with sound stored in a
    3-d buffer.

***************************************)

      Set_Pan: Function( Var Sound: Buffer2; Factor: LongInt ): LongInt;

(***************************************

  Variabe function:  Get parameters.

    This function returns the 3-d
    parameters if the sound sample is a
    3-d type.  If not, it will return
    with an error code and the data
    structure remains uneffected.

***************************************)

      Get_Parameters: Function( Var Sound: Buffer2; Var Data: Data_3D_Type ): LongInt;

(***************************************

  Variabe function:  Set cone angles.

    This function sets the cone angle
    for the supplied sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

      Set_Cone_Angles: Function( Var Sound: Buffer2; InsideAngle, OutsideAngle: Dword; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set cone orientation.

    This function sets the orientation (direction)
    for the supplied sound sample.  It returns
    zero if successful, otherwise an error code.

*************************************************)

      Set_Cone_Orientation: Function( Var Sound: Buffer2; X, Y, Z: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set cone outside volume.

    This function sets the outside volume level
    for the supplied sound sample.  The value
    should range from -10000 to 0.  It returns
    zero if successful, otherwise an error code.

*************************************************)

      Set_Cone_Outside_Volume: Function( Var Sound: Buffer2; Volume: LongInt; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set maximum distance.

    This function sets the maximum distance for
    the supplied sound sample.  If the distance is
    further than this, the sound is inaudible.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

      Set_Maximum_Distance: Function( Var Sound: Buffer2; Distance: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set minimum distance.

    This function sets the minimum distance for
    the supplied sound sample.  It returns zero if
    successful, otherwise an error code.

*************************************************)

      Set_Minimum_Distance: Function( Var Sound: Buffer2; Distance: D3DValue; Immediate: Boolean ): LongInt;

(*************************************************

  Variable function:  Set 3-dimensional Mode.

    This function sets the 3-dimensional mode for
    the sound sample.  It returns zero if success-
    ful, otherwise an error code.

*************************************************)

      Set_3DMode: Function( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): LongInt;

(***************************************

  Variable function:  Set position.

    This function sets the position for
    the sound sample source.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

      Set_Position: Function( Var Sound: Buffer2; X, Y, Z: D3DValue; Immediate: Boolean ): LongInt;

(***************************************

  Variable function:  Set velocity.

    This function sets the velocity
    factor for the sound sample.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

      Set_Velocity: Function( Var Sound: Buffer2; X, Y, Z: D3DValue; Immediate: Boolean ): LongInt;

(***********************************************************

  Function:  Set Listener Distance Calculation method.

    This function does nothing since Direct Sound 3-d had no
    alternative sound calculation methods.  It's only
    included for compatability with the other operating
    systems.

***********************************************************)

    Function Set_Listener_Distance_Calculation_Method( Method: Distance_Calculation_Type ): LongInt;

(***************************************

  Function:  Set sound medium.

    This function does nothing since
    Direct Sound 3-d has no provisions
    for changing the sound medium or
    temperature.  It's only included for
    compatability with the other
    operating systems.

***************************************)

    Function Set_Sound_Medium( New_Medium: Sound_Medium_Type; Temperature: Integer ): LongInt;

(***************************************

  Function:  Set Roll-Off Factor.

   This function does nothing since
   Direct Sound has no provision for
   setting a individual sound rolloff
   factor.  It's only included for
   compatability with the other sound
   systems.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional traceing code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MMSystem;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
     {$J+}          { Make constants writeable }
    {$EndIf}

    Const
     { These are used for determining the system drivers }
      Max_Num_Drivers = 30;

     { This is used internally }
      Identity = 389475986;

     { These need to be defined because Speed Pascal is unfinished }
     {$IfDef SpeedPascal}
      Wave_Format_PCM = 1;
      MMIO_Read = $0;
      MMIO_AllocBuf = $10000;
      MMIO_FindChunk = $10;
      MMIO_FindRiff = $20;
     {$EndIf}
      Variables_Set: Boolean = False;

     { This determines the cooperative level of the program }
      My_Cooperative_Level = DSSCL_Normal;  { DSSCL_Priority, DSSCL_Exclusive }

     { This defines an error code }
      Window_Not_Found = 100;

    Type
     { This structure holds the Driver list - DO NOT CHANGE! }
      Driver_List_Structure = packed Record
                                Identifier: LongInt;
                                Current_Number: Word;
                                GUID_List: Array[ 0 .. Max_Num_Drivers ] of PGUID;
                                DriveList1,
                                DriveList2: Array[ 0 .. Max_Num_Drivers ] of String;
                              End;

     { This is a pointer to the driver list structure }
      Driver_List_Pointer = ^Driver_List_Structure;

     { This object takes care of the primary buffer }
      Buffer1 = Object( Semaphore_Object_Type )
                  Handle: Hwnd;
                  lpdirsnd: IDirectSound;
                  PrimaryBuffer: IDirectSoundBuffer;
                  Listener: IDirectSound3DListener;
                  Constructor Start( WindowHandle: HWnd; Var My_Result: LongInt );
                  Destructor Finish;
                  Function Create3DBuffer( Var Sound: Buffer2 ): LongInt;
                  Function CreateBuffer( Var Sound: Buffer2 ): LongInt;
                  Function LoadWave( Var Sound: Buffer2; FileName: String; Buffer3D: Boolean ): LongInt;
                  Function Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;
                  Function Start_Sound_Internal( Var Sound: Buffer2; Looping: DWord ): LongInt;
                  Function Stop_Sound( Var Sound: Buffer2 ): LongInt;
                  Function Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt;
                End;

     { Thise types need to be defined because Speed Pascal is unfinished - DO NOT CHANGE! }
     {$IfDef SpeedPascal}
      WaveFormat_Tag = packed Record
                         wFormatTag,
                         nChannels: Word;
                         nSamplesPerSec,
                         nAvgBytesPerSec: DWord;
                         nBlockAlign: Word;
                       End;
      TWaveFormat = WaveFormat_Tag;
      PCMWaveFormat_Tag = packed Record
                            wf: TWaveFormat;
                            wBitsPerSample: Word;
                          End;
      PCMWaveFormat = PCMWaveFormat_Tag;
      HMMIO = LongInt;
      MMCKInfo = packed Record
                   ckID,
                   ckSize,
                   fccType,
                   dwDataOffset,
                   dwFlags: DWord;
                 End;
      tWaveFormatEx = packed Record
                        wFormatTag,
                        nChannels: Word;
                        nSamplesPerSec,
                        nAvgBytesPerSec: DWord;
                        nBlockAlign,
                        wBitsPerSample,
                        cbSize: Word;
                      End;
      PMMIOInfo = Pointer;
      PMMCkInfo = ^MMCkInfo;
     {$EndIf} {SP}

    Var
     { This pointer holds the old exit procedure address }
      Old_Exit_Procedure: Pointer;

     { this holds the driver list }
      Driver_List: Driver_List_Pointer;

     { This holds the primary buffer }
      Primary_Buffer: Buffer1;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

   { These need to be defined because Speed Pascal is unfinished }
   {$IfDef SpeedPascal}
    Imports
      Function mmioOpen( szFileName: PChar; lpMMioInfo: PMMioInfo; dwOpenFlags: DWord ): HMMIO; APIEntry;
        'winmm' name 'mmioOpenA';

      Function mmioClose( _hmmio: Hmmio; uFlags: DWord ): DWord; APIEntry;
        'winmm' name 'mmioClose';

      Function mmioRead( _hmmio: Hmmio; pch: PChar; cch: LongInt ): LongInt; APIEntry;
        'winmm' name 'mmioRead';

      Function mmioDescend( _hmmio: Hmmio; lpck, lpckParent: PMMCkInfo; uFlags: DWord ): DWord; APIEntry;
        'winmm' name 'mmioDescend';

      Function mmioAscend( _hmmio: Hmmio; lpck: PMMCkInfo; uFlags: DWord ): DWord; APIEntry;
        'winmm' name 'mmioAscend';
    End;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  FourCC.

    This function takes four characters
    and puts them into a long integer in
    the way the WAVE file format uses
    them.

***************************************)

    Function FourCC( A, B, C, D: Char ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FourCC starting' );
       {$EndIf}
        FourCC := DWord( byte( A ) shl 0 ) or
                  DWord( byte( B ) shl 8 ) or
                  DWord( byte( C ) shl 16 ) or
                  DWord( byte( D ) shl 24 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FourCC finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert string.

    This function takes the string type
    used by Windows and converts it into
    the string type used by the standard
    Pascal compilers.

***************************************)

    Function Convert_String( Const PString: PAnsiChar ): String;
      Var
        Indexer: Word;
        My_Result: String;
      Begin
        My_Result := '';
        Indexer := 0;
        While ( PString[ Indexer ] <> #0 ) and ( Indexer < 256 ) do
          Begin
            My_Result := My_Result + PString[ Indexer ];
            Inc( Indexer );
          End;
       { Set return value }
        Convert_String := My_Result;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Apply.

    This function Returns one of two
    values determined by the supplied
    boolean flag.

***************************************)

    Function Apply( Immediate: Boolean ): DWord;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
        If Immediate
          then
            Apply := DS3D_Immediate
          else
            Apply := DS3D_Deferred;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Default ?.

    Dummy functions that returns an
    error code.

***************************************)

    Function Default1: LongInt; Far;
      Begin
        Default1 := Unavailable;
      End;

    Function Default2( Var Data: Buffer2 ): LongInt; Far;
      Begin
        Default2 := Unavailable;
      End;

    Function Default3( Var Data: Buffer2; Flag: Boolean ): LongInt; Far;
      Begin
        Default3 := Unavailable;
      End;

    Function Default4( Var Data: Buffer2; Value: String; Flag: Boolean ): LongInt; Far;
      Begin
        Default4 := Unavailable;
      End;

    Function Default5( Var Data: Data_Listener_Type ): LongInt; Far;
      Begin
        Default5 := Unavailable;
      End;

    Function Default6( Value1: D3DValue; Flag: Boolean ): LongInt; Far;
      Begin
        Default6 := Unavailable;
      End;

    Function Default7( Value1: Single; Flag: Boolean ): LongInt; Far;
      Begin
        Default7 := Unavailable;
      End;

    Function Default8( A, B, C, D, E, F: D3DValue; Flag: Boolean ): LongInt; Far;
      Begin
        Default8 := Unavailable;
      End;

    Function Default9( A, B, C: D3DValue; Flag: Boolean ): LongInt; Far;
      Begin
        Default9 := Unavailable;
      End;

    Function Default10( Var Data: Buffer2; Value: DWord ): LongInt; Far;
      Begin
        Default10 := Unavailable;
      End;

    Function Default11( Var Data: Buffer2; Value: LongInt ): LongInt; Far;
      Begin
        Default11 := Unavailable;
      End;

    Function Default12( Var Data: Buffer2; Var Data1: Data_3D_Type ): LongInt; Far;
      Begin
        Default12 := Unavailable;
      End;

    Function Default13( Var Data: Buffer2; Data1, Data2: Dword; Flag: Boolean ): LongInt; Far;
      Begin
        Default13 := Unavailable;
      End;

    Function Default14( Var Data: Buffer2; A, B, C: D3DValue; Flag: Boolean ): LongInt; Far;
      Begin
        Default14 := Unavailable;
      End;

    Function Default15( Var Data: Buffer2; Value: LongInt; Flag: Boolean ): LongInt; Far;
      Begin
        Default15 := Unavailable;
      End;

    Function Default16( Var Data: Buffer2; Value: D3DValue; Flag: Boolean ): LongInt; Far;
      Begin
        Default16 := Unavailable;
      End;

    Function Default17( Var Data: Buffer2; Value: Word; Flag: Boolean ): LongInt; Far;
      Begin
        Default17 := Unavailable;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer1 - Start.

    This method sets up the Buffer1
    structure for use.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Constructor Buffer1.Start( WindowHandle: HWnd; Var My_Result: LongInt );
      Const
        Title = 'Buffer1.Start';
      Var
        Capabilities: DSCaps;
        dsbDesc: DSBufferDesc;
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
              TWriteLnInt( Trace_File, Title + ' exiting, Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start up the sound system }
        My_Result := DirectSoundCreate( Nil, lpdirsnd, Nil );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, DirectSoundCreate error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': DirectSoundCreate error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the capability list }
        FillChar( Capabilities, SizeOf( DSCaps ), #0 );
        Capabilities.dwsize := SizeOf( DSCaps );
       { Call the capability request function }
       {$IfDef SpeedPascal}
        My_Result := lpDirSnd^^.GetCaps( lpDirSnd, Capabilities );
       {$Else}
        My_Result := lpDirSnd^^.GetCaps( lpDirSnd, Capabilities );
       {$EndIf}
        If My_Result = DS_Ok
          then
            Begin
             {$IfDef Trace}
              If ( Capabilities.dwFlags and DsCaps_Certified ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- Microsoft Certified driver' );
              If ( Capabilities.dwFlags and DsCaps_ContinuousRate ) <> 0
                then
                  Begin
                    TWriteLn( Trace_File, Title + ' --- SoundChip supports all sample rates between...' );
                    TWriteLnInt( Trace_File, Title + ' ---    ', Capabilities.dwMinSecondarySampleRate );
                    TWriteLnInt( Trace_File, Title + ' ---    ', Capabilities.dwMaxSecondarySampleRate );
                  End;
              If ( Capabilities.dwFlags and DSCaps_EmulDriver ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- SoundChip is emulated' );
              If ( Capabilities.dwFlags and DSCaps_Primary16bit ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- 16 bit primary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_Primary8bit ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- 8 bit primary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_PrimaryMono ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- monophonic primary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_PrimaryStereo ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- stereo primary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_Secondary16bit ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- 16 bit secondary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_Secondary8Bit ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- 8 bit secondary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_SecondaryMono ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- monophonic secondary buffers supported' );
              If ( Capabilities.dwFlags and DSCaps_SecondaryStereo ) <> 0
                then
                  TWriteLn( Trace_File, Title + ' --- stereo secondary buffers supported' );
              TWriteLnInt( Trace_File, Title + ' --- Number of Primary buffers is ', Capabilities.dwPrimaryBuffers );

              TWriteLnInt( Trace_File, Title + ' --- SoundChip hardware mixing buffers = ',
                           Capabilities.dwMaxHwMixingAllBuffers );
              TWriteLnInt( Trace_File, Title + ' --- Maximum static sound buffers = ',
                           Capabilities.dwMaxHwMixingStaticBuffers );
              TWriteLnInt( Trace_File, Title + ' --- Maximum streaming sound buffers = ',
                           Capabilities.dwMaxHwMixingStreamingBuffers );
              TWriteLnInt( Trace_File, Title + ' --- SoundChip on-board memory = ', Capabilities.dwTotalHwMemBytes );
              TWriteLnInt( Trace_File, Title + ' --- SoundChip Transfer Rate in (KB/S) = ',
                           Capabilities.dwUnlockTransferRateHwBuffers );
              TWriteLnInt( Trace_File, Title + ' --- Percent CPU overhead = ', Capabilities.dwPlayCPUOverheadSWBuffers );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, GetCaps error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': GetCaps error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the cooperative level }
        My_Result := lpdirsnd^^.SetCooperativeLevel( lpDirsnd, WindowHandle, My_Cooperative_Level );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, SetCooperativeLevel error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': SetCooperativeLevel error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Request the primary buffer }
        FillChar( dsbdesc, SizeOf( dsbdesc ), #0 );
        dsbDesc.dwFlags := DSBCaps_PrimaryBuffer or DSBCaps_Ctrl3D;
        dsbdesc.dwSize := sizeof( DSBufferDesc );
        dsbdesc.dwBufferBytes := 0;
        dsbdesc.lpwfxFormat := Nil;
        My_Result := lpdirsnd^^.CreateSoundBuffer( lpdirsnd, dsbdesc, PrimaryBuffer, Nil );
        If My_Result <> DS_Ok
          then
            Begin
              PrimaryBuffer := Nil;
              Listener := Nil;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, CreateSoundBuffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': CreateSoundBuffer error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Request the listener interface }
        My_Result := PrimaryBuffer^^.QueryInterface( PrimaryBuffer, IID_IDirectSound3DListener, Listener );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, QueryInterface error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': QueryInterface error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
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
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Destroy the base object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'WinSound.' + Title + ': Uninitialize error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Release the primary buffer }
        My_Result := PrimaryBuffer^^.Release( PrimaryBuffer );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release error', My_Result );
             {$EndIf}
              Exit;
            End;
        PrimaryBuffer := Nil;
        Listener := Nil;
       { Release the sound system }
        My_Result := lpdirsnd^^.Release( lpdirsnd );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release error', My_Result );
             {$EndIf}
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

    Function Buffer1.Start_Sound_Internal( Var Sound: Buffer2; Looping: DWord ): LongInt;
      Const
        Title = 'Buffer1.Start_Sound_Internal';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Start_Sound_Internal := 0;
       { Update the source }
        Inc( Sound.Current_Source );
        If Sound.Current_Source > Max_Sources
          then
            Sound.Current_Source := 1;
       { Exit if the sample is closed }
        If Sound.My_Sources[ Sound.Current_Source ].Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Source is uninitialized' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': My_Sources is uninitialized', Unavailable );
             {$EndIf}
              Start_Sound_Internal := Unavailable;
              Exit;
            End;
       { Now play the sample }
        My_Result := Sound.My_Sources[ Sound.Current_Source ].Data^^.Play( Sound.My_Sources[ Sound.Current_Source ].Data,
                                                                           0, 0, Looping );
        If My_Result <> 0
          then
            Begin

             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Play error' , My_Result );
             {$EndIf}
{$IfNDef FreePascal}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Play error', My_Result );
             {$EndIf}
{$EndIf}
            End;
       { Set the return code }
        Start_Sound_Internal := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 - Start sound.

   This function starts a sound playing
   on the system sound-system.  If
   looping is true, the sound will be
   continiously looped until stopped
   with Sound_Stop, otherwise it's only
   played once.  It returns zero if
   successful, otherwise an error code.

***************************************)

    Function Buffer1.Start_Sound( Var Sound: Buffer2; Looping: Boolean ): LongInt;
      Const
        Title = 'Buffer1.Start_Sound';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Start_Sound := My_Result;
              Exit;
            End;
       { Set up looping }
        If Looping
          then
            My_Result := Start_Sound_Internal( Sound, DsbPlay_Looping )
          else
            My_Result := Start_Sound_Internal( Sound, 0 );
       { Set the return code }
        Start_Sound := My_Result;
       { Unlock the structures }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error' , My_Result );
             {$EndIF}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error' , My_Result );
             {$EndIF}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 - Stop sound internal.

    This method stops the sound in the specified
    channel from playing.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Buffer1.Stop_Sound_Internal( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1.Stop_Sound_Internal';
      Var
        My_Result: HResult;
        Indexer: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the default return code }
        Stop_Sound_Internal := 0;
       { Stop the sounds }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data <> Nil
              then
                Begin
                  My_Result := Data^^.Stop( Data );
                 { Ignore result }
                End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 - Stop sound.

    This method stops the sound in the
    specified channel from playing.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Buffer1.Stop_Sound( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1.Stop_Sound';
      Var
        My_Result: HResult;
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
              Error_Dialog( 'WinSound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Stop_Sound := My_Result;
              Exit;
            End;
       { Stop the sound }
        My_Result := Stop_Sound_Internal( Sound );
       { Set the return value }
        Stop_Sound := My_Result;
       { Release the structures }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ':  Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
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
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 - Create Buffer.

    This function creates a sound
    buffer.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Buffer1.CreateBuffer( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1.CreateBuffer';
      Var
        My_Result: HResult;
        WaveFormat: PCMWaveFormat;
        BufferDescription: DSBufferDesc;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ' --- Channels: ', ds_ChansPerSample );
        TWriteLnInt( Trace_File, Title + ' --- Samples Per Second: ', ds_SampleRate );
        TWriteLnInt( Trace_File, Title + ' --- Bits Per Sample: ', ds_BitsPerSample );
       {$EndIf}
       { Clear the structure }
        FillChar( WaveFormat, SizeOf( WaveFormat ), #0 );
       { Set the parameters }
{$IfDef Old}
        WaveFormat.wf.wFormatTag := WAVE_Format_PCM;
        WaveFormat.wf.nChannels := ds_ChansPerSample;
        WaveFormat.wf.nSamplesPerSec := ds_SampleRate;
        WaveFormat.wf.nBlockAlign := ds_ChansPerSample * ds_BitsPerSample div 8;
        WaveFormat.wf.nAvgBytesPerSec := WaveFormat.wf.nSamplesPerSec * WaveFormat.wf.nBlockAlign;
        WaveFormat.wBitsPerSample := ds_BitsPerSample;
{$Else}
        With WaveFormat do
          Begin
            wf.wFormatTag := WAVE_Format_PCM;
            wf.nChannels := ds_ChansPerSample;
            wf.nSamplesPerSec := ds_SampleRate;
            wf.nBlockAlign := ds_ChansPerSample * ds_BitsPerSample div 8;
            wf.nAvgBytesPerSec := wf.nSamplesPerSec * wf.nBlockAlign;
            wBitsPerSample := ds_BitsPerSample;
          End;
{$EndIf}
        FillChar( BufferDescription, SizeOf( BufferDescription ), #0 );
        BufferDescription.dwSize := sizeof( DSBufferDesc );
        BufferDescription.dwFlags := DSBCaps_CtrlDefault;
        BufferDescription.dwBufferBytes := Sound.Length;
        BufferDescription.lpwfxFormat := @WaveFormat;
       { Create the buffer }
        My_Result := lpdirsnd^^.CreateSoundBuffer( lpdirsnd, BufferDescription, Sound.My_Sources[ 1 ].Data, Nil );
        Sound.My_Sources[ 1 ].Data3D := Nil;  { Not 3DBuffer }
       { Set the return code }
        CreateBuffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer1 - Create 3-Dimensional Buffer.

    This function creates a sound 3-dimensional
    buffer.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Buffer1.Create3DBuffer( Var Sound: Buffer2 ): LongInt;
      Const
        Title = 'Buffer1.Create3DBuffer';
      Var
        My_Result: HResult;
        WaveFormat: PCMWaveFormat;
        BufferDescription: DSBufferDesc;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ' --- Channels: ', ds_ChansPerSample );
        TWriteLnInt( Trace_File, Title + ' --- Samples Per Second: ', ds_SampleRate );
        TWriteLnInt( Trace_File, Title + ' --- Bits Per Sample: ', ds_BitsPerSample );
       {$EndIf}
       { Clear the structure }
        FillChar( WaveFormat, SizeOf( WaveFormat ), #0 );
       { Set the parameters }
{$IfDef Old}
        WaveFormat.wf.wFormatTag := WAVE_Format_PCM;
        WaveFormat.wf.nChannels := ds_ChansPerSample;
        WaveFormat.wf.nSamplesPerSec := ds_SampleRate;
        WaveFormat.wf.nBlockAlign := ds_ChansPerSample * ds_BitsPerSample div 8;
        WaveFormat.wf.nAvgBytesPerSec := WaveFormat.wf.nSamplesPerSec * WaveFormat.wf.nBlockAlign;
        WaveFormat.wBitsPerSample := ds_BitsPerSample;
{$Else}
        With WaveFormat do
          Begin
            wf.wFormatTag := WAVE_Format_PCM;
            wf.nChannels := ds_ChansPerSample;
            wf.nSamplesPerSec := ds_SampleRate;
            wf.nBlockAlign := ds_ChansPerSample * ds_BitsPerSample div 8;
            wf.nAvgBytesPerSec := wf.nSamplesPerSec * wf.nBlockAlign;
            wBitsPerSample := ds_BitsPerSample;
          End;
{$EndIf}
        FillChar( BufferDescription, SizeOf( BufferDescription ), #0 );
        BufferDescription.dwSize := sizeof( DSBufferDesc );
        BufferDescription.dwFlags := DSBCaps_CtrlDefault or DSBCaps_Ctrl3D;
        BufferDescription.dwBufferBytes := Sound.Length;
        BufferDescription.lpwfxFormat := @WaveFormat;
       { Create the sound buffer }
        My_Result := lpdirsnd^^.CreateSoundBuffer( lpdirsnd, BufferDescription, Sound.My_Sources[ 1 ].Data, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, CreateSoundBuffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': CreateSoundBuffer error', My_Result );
             {$EndIf}
              Create3DBuffer := My_Result;
              Exit;
            End;
       { Get the interface for 3D }
        My_Result := Sound.My_Sources[ 1 ].Data^^.QueryInterface( Sound.My_Sources[ 1 ].Data, IID_IDirectSound3DBuffer,
                                                                  Sound.My_Sources[ 1 ].Data3D );
       { Set the return code }
        Create3DBuffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer1 - Load Wave.

   This function reads in the file
   specified by the supplied filename,
   storing it in a sound buffer.  It
   returns zero if successful, otherwise
   an error code.

***************************************)

    Function Buffer1.LoadWave( Var Sound: Buffer2; FileName: String; Buffer3D: Boolean ): LongInt;
      Const
        Title = 'Buffer1.LoadWave';
      Var
        My_Result,
        Temp_Error: LongInt;
        hmfr: HMMIO;
        Child,
        Parent: MMCKInfo;
        wfmtx: TWaveFormatEx;
        Indexer: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Exit;
            End;
       { Set up for reading }
        With Parent do
          Begin
            ckid := 0;
            cksize := 0;
            FccType := 0;
            dwDataOffset := 0;
            DwFlags := 0;
          End;
        Child := Parent;
        FileName := FileName + #0;
       { Open the file }
        hmfr := MMIoOpen( @FileName[ 1 ], Nil, MMIO_Read or MMIO_AllocBuf );
        If hmfr = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, MMIOOpen error' );
             {$EndIf}
              LoadWave := File_Open_Failed;
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Descend into the RIFF }
        parent.fccType := FourCC( 'W', 'A', 'V', 'E' );
        My_Result := mmioDescend( hmfr, @Parent, Nil, MMIO_FindRiff );
        If My_Result <> MMSysErr_NoError
          then
            Begin
             { Not a wave file? }
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, MMIODescend1 error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Temp_Error := MMIOClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Descent into the WAVEfmt }
        Child.ckid := FourCC( 'f', 'm', 't', ' ' );
        My_Result := mmioDescend( hmfr, @Child, @Parent, 0 );
        If My_Result <> MMSysErr_NoError
          then
            Begin
             { file has not fmt chunk }
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, MMIODescend2 error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Temp_Error := MMIOClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Read the WAVEFMT from the wave file }
        My_Result := mmioRead( hmfr, @wfmtx, SizeOf( wfmtx ) );
        If My_Result = -1
          then
            Begin
             { File read error }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, MMIORead file read error' );
             {$EndIf}
              LoadWave := Disk_Read_Error;
              Temp_Error := MMIOClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
        If My_Result <> SizeOf( wfmtx )
          then
            Begin
             { Encountered a cropped file }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unexpected end of file' );
             {$EndIf}
              LoadWave := Unexpected_EOF;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
       { We only handle PCM format WAVEs }
        If wfmtx.wFormatTag <> WAVE_FORMAT_PCM
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not PCM format' );
             {$EndIf}
              LoadWave := Invalid_Format;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
        My_Result := mmioAscend( hmfr, @Child, 0 );
        If My_Result <> MMSysErr_NoError
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, MMIOAscend error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Descend to the data chunk }
        child.ckid := FourCC( 'd', 'a', 't', 'a' );
        My_Result := mmioDescend( hmfr, @Child, @Parent, MMIO_FindChunk );
        If My_Result <> MMSysErr_NoError
          then
            Begin
             { WAVE file has no data chunk }
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, MMIODescend3 error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Get memory to hold the sample }
        GetMem_Lock( Sound.Sample, Child.cksize );
        If Sound.Sample = Nil
          then
            Begin
             { Memory allocation error }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, GetMem allocation error' );
             {$EndIf}
              LoadWave := Heap_Overflow_Error;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
        Sound.Length := Child.cksize;
       { Read the wave data }
        My_Result := mmioRead( hmfr, Pointer( Sound.Sample ), child.cksize );
        If My_Result = -1
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, mmioRead File read error2' );
             {$EndIf}
              LoadWave := Disk_Read_Error;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
        If My_Result <> Child.ckSize
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unexpected end of file' );
             {$EndIf}
              LoadWave := Unexpected_EOF;
              Temp_Error := mmioClose( hmfr, 0 );
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Close the file }
        My_Result := mmioClose( hmfr, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, mmioclose error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Create the buffer }
        If Buffer3D
          then
            My_Result := Create3DBuffer( Sound )
          else
            My_Result := CreateBuffer( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, CreateBuffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': CreateBuffer error', My_Result );
             {$EndIf}
              LoadWave := My_Result;
              Temp_Error := Release_Fast;
              Exit;
            End;
       { Fill the buffer }
        My_Result := Sound.FillBuffer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Fill_Buffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Fill_Buffer error', My_Result );
             {$EndIf}
            End;
       { Here we should copy the first buffer into the secondary buffers }
        For Indexer := 2 to Max_Sources do
          Begin
           { Copy the buffer }
            My_Result := LPDirSnd^^.DuplicateSoundBuffer( LPDirSnd, Sound.My_Sources[ 1 ].Data,
                                                          Sound.My_Sources[ Indexer ].Data );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': DuplicateSoundBuffer error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WinSound.' + Title + ': DuplicateSoundBuffer error', My_Result );
                 {$EndIf}
                  Break;
                End;
           { Copy the 3D structure too }
            If Sound.My_Sources[ 1 ].Data3D <> Nil
              then
                With Sound.My_Sources[ Indexer ] do
                  Begin
                    My_Result := Data^^.QueryInterface( Data, IID_IDirectSound3DBuffer, Data3D );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': QueryInterface error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'WinSound.' + Title + ': QueryInterface error', My_Result );
                         {$EndIf}
                          Break;
                        End;
                  End;
          End;
       { Release the structures }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
        My_Result := Sound.Release_Fast;
        If My_REsult <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        LoadWave := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer2 - Start.

    This method starts the buffer
    object, initializing it's most
    important internal variables.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Constructor Buffer2.Start( Var My_Result: LongInt );
      Var
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Buffer2.Start starting' );
       {$EndIf}
       { Initialize the base objects }
        Semaphore_Object_Type.Initialize( My_Result );
       { Initialize the internal variables }
        Sample := Nil;
        Length := 0;
        Current_Source := 0;
        For Indexer := 1 to Max_Sources do
          With My_Sources[ Indexer ] do
            Begin
              Data := Nil;
              Data3D := Nil;
            End;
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
      Const
        Title = 'Buffer2.Finish';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the return code }
        My_Result := 0;
       { Stop the structure }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Uninitialize error', My_Result );
             {$EndIf}
            End;
       { Release the secondary buffers }
        My_Result := DestroyBuffers;
        If Sample <> Nil
          then
            Begin
              FreeMem_Lock( Sample, Length );
              Sample := Nil;
              Length := 0;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Destroy Buffers.

    This function destroys the sound
    buffer, allowing it to be reused.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Buffer2.DestroyBuffers: LongInt;
      Const
        Title = 'Buffer2.DestroyBuffers';
      Var
        My_Result: HResult;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the return code }
        DestroyBuffers := 0;
       { For each valid buffer... }
        For Indexer := 1 to Max_Sources do
          With My_Sources[ Indexer ] do
            If Data <> Nil
              then
                Begin
                 { Release the buffer }
                  My_Result := Data^^.Release( Data );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Release error', My_Result );
                        {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': Reserve error', My_Result );
                       {$EndIf}
                        DestroyBuffers := My_Result;
                      End;
                  Data := Nil;
                  Data3D := Nil;
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Buffer2 - Fill Buffer.

    This function copies the sound
    buffer data into the sound card
    hardware buffers. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Buffer2.FillBuffer: LongInt;
      Const
        Title = 'Buffer2.FillBuffer';
      Var
        Hold,
        Write1,
        Write2: Pointer;
       {$IfDef Windows32}
        Hold2: Dword absolute Hold;
       {$EndIf}
       {$IfDef Windows64}
        Hold2: QWord absolute Hold;
       {$EndIf}
        My_Result: HResult;
        Length1,
        Length2: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the return code }
        FillBuffer := 0;
       { Exit if the buffer is not allocated }
        If My_Sources[ 1 ].Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve error', Invalid_Pointer );
             {$EndIf}
              FillBuffer := Invalid_Pointer;
              Exit;
            End;
       { Set up to do the copy }
        Write1 := Nil;
        Write2 := Nil;
        Length1 := 0;
        Length2 := 0;
        My_Result := My_Sources[ 1 ].Data^^.Lock( My_Sources[ 1 ].Data, 0, length, Write1, Length1, Write2, Length2, 0 );
        If My_Result = DSErr_BufferLost
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Lock error: BufferLost' );
             {$EndIf}
              My_Sources[ 1 ].Data^^.Restore( My_Sources[ 1 ].Data );
              My_Result := My_Sources[ 1 ].Data^^.Lock( My_Sources[ 1 ].Data, 0, length,
                                                        Write1, Length1, Write2, Length2, 0 );
            End;
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              If My_Result = DSErr_BufferLost
                then
                  TWriteLn( Trace_File, Title + ' - Buffer is lost' );
              If My_Result = DSErr_InvalidCall
                then
                  TWriteLn( Trace_File, Title + ' - Invalid Call' );
              If My_Result = DSErr_InvalidParam
                then
                  TWriteLn( Trace_File, Title + ' - Invalid Parameter' );
              If My_Result = DSErr_PrioLevelNeeded
                then
                  TWriteLn( Trace_File, Title + ' - Priority Level needed' );
              TWriteLnInt( Trace_File, Title + ' exiting, Lock error ', My_Result );
             {$EndIf}
              FillBuffer := My_Result;
              Exit;
            End;
       { Finally do the copy }
        Move( Sample^, Write1^, Length1 );
        If Write2 <> Nil
          then
            Begin
              Hold := Sample;
              Hold2 := Hold2 + Length1;
              Move( Hold^, Write2^, Length2 );
            End;
       { Unlock the structure }
        My_Result := My_Sources[ 1 ].Data^^.Unlock( My_Sources[ 1 ].Data, Write1, Length1, Write2, Length2 );
       { And set the return code }
        FillBuffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Finish primary buffer default.

    This function takes care of calling the
    destructor method for the primary buffer. It
    returns zero if successful.

*************************************************)

    Function Finish_Primary_Buffer_Default: LongInt; Far;
      Const
        Title = 'Finish_Primary_Buffer_Default';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Primary_Buffer.Finish;
       { Set the return code }
        Finish_Primary_Buffer_Default := 0;
       {$IfDef FreePascal}
        Finish_Primary_Buffer := @Default1;
       {$Else}
        Finish_Primary_Buffer := Default1;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start sound default.

    This function starts the supplied
    sound buffer sound playing in the
    primary buffer.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Start_Sound_Default( Var Sound: Buffer2; Looping: Boolean ): LongInt; Far;
      Const
        Title = 'Start_Sound_Default';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Primary_Buffer.Start_Sound( Sound, Looping );
       { Set the return code }
        Start_Sound_Default := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Stop sound default.

    This function stops playing of the
    supplied sound buffer in the primary
    buffer if it's being played.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Stop_Sound_Default( Var Sound: Buffer2 ): LongInt; Far;
      Const
        Title = 'Stop_Sound_Default';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Primary_Buffer.Stop_Sound( Sound );
       { Set the return code }
        Stop_Sound_Default := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Load wave default.

    This function loads a wave sample
    into the sound buffer from a file.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Load_Wave_Default( Var Sound: Buffer2; File_Name: String; Buffer3D: Boolean ): LongInt; Far;
      Const
        Title = 'Load_Wave_Default';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Primary_Buffer.LoadWave( Sound, File_Name, Buffer3D );
       { Set the return code }
        Load_Wave_Default := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Commit deferred settings default.

    This function commits any deferred sound
    settings.   That is any functions that were
    called with the immediate flag set to false
    won't take effect until this function is
    called.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Commit_Deferred_Settings_Default: LongInt; Far;
      Const
        Title = 'Commit_Deferred_Settings_Default';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Primary_Buffer do
          Begin
           { Exit if not using 3D sounds }
            If Listener = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, unavailable' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WinSound.' + Title + ': Invalid Pointer', Unavailable );
                 {$EndIf}
                  Commit_Deferred_Settings_Default := Unavailable;
                  Exit;
                End;
           { Reserve the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting: Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Commit_Deferred_Settings_Default := My_Result;
                  Exit;
                End;
           { Commit the settings }
            My_Result := Listener^^.CommitDeferredSettings( Listener );
            If My_Result <> DS_Ok
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': CommitDeferredSettings error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WinSound.' + Title + ': CommitDefferedSettings error', My_Result );
                 {$EndIf}
                End;
           { Set the return code }
            Commit_Deferred_Settings_Default := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Commit_Deferred_Settings_Default := My_Result;
                End;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Get listener parameters default.

    This function attempts to get the listener
    parameters. It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Get_Listener_Parameters_Default( Var Data: Data_Listener_Type ): LongInt; Far;
      Const
        Title = 'Get_Listener_Parameters_Default';
      Var
        My_Result: HResult;
        Result_Data: DS3DListener;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailable' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': unavailable', Unavailable );
             {$EndIf}
              Get_Listener_Parameters_Default := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Listener_Parameters_Default := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
        FillChar( Result_Data, SizeOf( Result_Data ), #0 );
        Result_Data.DwSize := SizeOf( Result_Data );
        My_Result := Primary_Buffer.Listener^^.GetAllParameters( Primary_Buffer.Listener, Result_Data );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetAllParameters error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': GetAllParameters error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Get_Listener_Parameters_Default := My_Result;
       { Return the values in structure }
        With Data, Result_Data do
          Begin
            Position.X := VPosition.X;
            Position.Y := VPosition.Y;
            Position.Z := VPosition.Z;
            Velocity.X := VVelocity.X;
            Velocity.Y := VVelocity.Y;
            Velocity.Z := VVelocity.Z;
            Doppler_Factor := flDopplerFactor;
            Distance_Factor := flDistanceFactor;
            Roll_Off_Factor := flRolloffFactor;
            Orientation_Top.X := vOrientTop.X;
            Orientation_Top.Y := vOrientTop.Y;
            Orientation_Top.Z := vOrientTop.Z;
            Orientation_Front.X := vOrientFront.X;
            Orientation_Front.Y := vOrientFront.Y;
            Orientation_Front.Z := vOrientFront.Z;
          End;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Get_Listener_Parameters_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener distance factor default.

    This function sets the listener distance
    factor.  It returns true if successful, other-
    wise an error code.

*************************************************)

    Function Set_Listener_Distance_Factor_Default( Factor: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Listener_Distance_Factor_Default';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust parameter }
        If Factor <= 0.0001
          then
            Factor := 0.0001;
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailable' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Uninitialized', Unavailable );
             {$EndIf}
              Set_Listener_Distance_Factor_Default := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Distance_Factor_Default := My_Result;
              Exit;
            End;
        My_Result := Primary_Buffer.Listener^^.SetDistanceFactor( Primary_Buffer.Listener, Factor, Apply( Immediate ) );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetDistanceFactor error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Set_DistanceFactor error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Distance_Factor_Default := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Distance_Factor_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener doppler factor default.

    This function sets the listener doppler
    factor.  It returns true if successful, other-
    wise an error code.

*************************************************)

    Function Set_Listener_Doppler_Factor_Default( Factor: Single; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Listener_Doppler_Factor_Default';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailable' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid Pointer', Unavailable );
             {$EndIf}
              Set_Listener_Doppler_Factor_Default := Unavailable;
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
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Doppler_Factor_Default := My_Result;
              Exit;
            End;
        My_Result := Primary_Buffer.Listener^^.SetDopplerFactor( Primary_Buffer.Listener, Factor, Apply( Immediate ) );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetDopplerFactor error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': SetDopplerFactor error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Doppler_Factor_Default := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Doppler_Factor_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener orientation default.

    This function sets the listener orientation.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Set_Listener_Orientation_Default( X_Front, Y_Front, Z_Front, X_Top, Y_Top,
                                               Z_Top: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Listener_Orientation_Default';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailable' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid Pointer', Unavailable );
             {$EndIf}
              Set_Listener_Orientation_Default := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Orientation_Default := My_Result;
              Exit;
            End;
        My_Result := Primary_Buffer.Listener^^.SetOrientation( Primary_Buffer.Listener, X_Front, Y_Front,
                                                               Z_Front, X_Top, Y_Top, Z_Top, Apply( Immediate ) );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetOrientation error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': SetOrientation error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Orientation_Default := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Orientation_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener position default.

    This function sets the listener position. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Set_Listener_Position_Default( X, Y, Z: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Listener_Position_Default';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailable' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Unavailable );
             {$EndIf}
              Set_Listener_Position_Default := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Position_Default := My_Result;
              Exit;
            End;
        My_Result := Primary_Buffer.Listener^^.SetPosition( Primary_Buffer.Listener, X, Y, Z, Apply( Immediate ) );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetPosition error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': SetPosition error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Position_Default := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Position_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener roll-off factor default.

    This function sets the listener roll-off
    factor.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Set_Listener_RollOffFactor_Default( Factor: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Listener_RolloffFactor_Default';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust parameter }
        If Factor < 0.0
          then
            Factor := 0.0
          else
            If Factor > 10.0
              then
                Factor := 10.0;
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailale' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Unavailable );
             {$EndIf}
              Set_Listener_RollOffFactor_Default := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_RollOffFactor_Default := My_Result;
              Exit;
            End;
        My_Result := Primary_Buffer.Listener^^.SetRolloffFactor( Primary_Buffer.Listener, Factor, Apply( Immediate ) );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetRollOffFactor error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': SetRolloffFactor error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_RollOffFactor_Default := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Listener_RollOffFactor_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set listener velocity default.

    This function sets the listener velocity.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Set_Listener_Velocity_Default( X, Y, Z: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Listener_Velocity_Default';
      Var
        My_Result: HResult;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if not using 3D sounds }
        If Primary_Buffer.Listener = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Unavailable' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Unavailable );
             {$EndIf}
              Set_Listener_Velocity_Default := Unavailable;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Primary_Buffer.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Velocity_Default := My_Result;
              Exit;
            End;
       { Set the velocity }
        My_Result := Primary_Buffer.Listener^^.SetVelocity( Primary_Buffer.Listener, X, Y, Z, Apply( Immediate ) );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SetVelocity error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': SetVelocity error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Listener_Velocity_Default := My_Result;
       { Release the structure }
        My_Result := Primary_Buffer.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Listener_Velocity_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Initialize sound default.

    This function calls the sound
    structure's constructor method,
    initializing the structure for use.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Initialize_Sound_Default( Var Sound: Buffer2 ): LongInt; Far;
      Const
        Title = 'Initialize_Sound_Default';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the object }
        My_Result := 0;
        Sound.Start( My_Result );
       { Set the return code }
        Initialize_Sound_Default := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Uninitialize sound default.

    This function calls the sound
    structure's destructor method,
    disposing of all the internal data
    structures if equiped.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Uninitialize_Sound_Default( Var Sound: Buffer2 ): LongInt; Far;
      Const
        Title = 'Uninitialize_Sound_Default';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish the object }
        Sound.Finish;
       { Set the return code }
        Uninitialize_Sound_Default := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Unload wave default.

    This function unloads the wave
    information from the wave structure,
    but doesn't destroy the structure
    itself.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Unload_Wave_Default( Var Sound: Buffer2 ): LongInt; Far;
      Const
        Title = 'Unload_Wave_Default';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Unload_Wave_Default := My_Result;
              Exit;
            End;
       { Destroy the buffers }
        My_Result := Sound.DestroyBuffers;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DestroyBuffer error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': DestroyBuffer error', My_Result );
             {$EndIf}
              Unload_Wave_Default := My_Result;
            End;
       { Release the sound sample }
        With Sound do
          If Sample <> Nil
            then
              Begin
                FreeMem_Lock( Sample, Length );
                Sample := Nil;
                Length := 0;
              End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Unload_Wave_Default := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set volume default.

    This function sets the volume of the
    sound sample, but not the sound
    system in general.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Set_Volume_Default( Var Sound: Buffer2; New_Volume: LongInt ): LongInt; Far;
      Const
        Title = 'Set_Volume_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Sound.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Volume_Default := My_Result;
              Exit;
            End;
       { Exit if the sound is not initialized }
        If Sound.Sample = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              Set_Volume_Default := Invalid_Parameter;
              My_Result := Sound.Release_Fast;
              Exit;
            End;
       { Adjust the volume to allowed range }
        If New_Volume < -10000
          then
            New_Volume := -10000
          else
            If New_Volume > 0
              then
                New_Volume := 0;
       { Set default return code }
        Set_Volume_Default := 0;
       { For all sources adjust the volume }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data <> Nil
              then
                Begin
                  My_Result := Data^^.SetVolume( Data, New_Volume );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetVolume error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetVolume error', My_Result );
                       {$EndIf}
                        Set_Volume_Default := My_Result;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Volume_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set frequency default.

    This function alters the frequency
    at which the sound sample is to be
    played. It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Set_Frequency_Default( Var Sound: Buffer2; New_Frequency: DWord ): LongInt; Far;
      Const
        Title = 'Set_Frequency_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Frequency_Default := My_Result;
              Exit;
            End;
       { Exit if the sound it not initialized }
        If Sound.Sample = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Frequency_Default := Invalid_Parameter;
              Exit;
            End;
       { Adjust the frequency to allowed range }
        If New_Frequency <> 0
          then
            If New_Frequency < 100
              then
                New_Frequency := 100
              else
                If New_Frequency > 100000
                  then
                    New_Frequency := 100000;
       { Set default return value }
        Set_Frequency_Default := 0;
       { For all sources adjust the frequency }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data <> Nil
              then
                Begin
                  My_Result := Data^^.SetFrequency( Data, New_Frequency );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetFrequency error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetFrequency error', My_Result );
                       {$EndIf}
                        Set_Frequency_Default := My_Result;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Frequency_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set pan default.

    This function alters the sound
    sample volume in certain channels so
    that it appears to have originated
    in certain directions.  A negative
    value moves it to the left while a
    positive value moves it to the
    right.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Pan_Default( Var Sound: Buffer2; New_Factor: LongInt ): LongInt; Far;
      Const
        Title = 'Set_Pan_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Pan_Default := My_Result;
              Exit;
            End;
       { Exit if the sound it not initialized }
        If Sound.Sample = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Pan_Default := Invalid_Parameter;
              Exit;
            End;
       { Adjust the pan value to allowed range }
        If New_Factor < -10000
          then
            New_Factor := -10000
          else
            If New_Factor > 10000
              then
                New_Factor := 10000;
       { Set the default return value }
        Set_Pan_Default := 0;
       { For all sources adjust the pan }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data <> Nil
              then
                Begin
                  My_Result := Data^^.SetPan( Data, New_Factor );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetPan error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetPan error', My_Result );
                       {$EndIf}
                        Set_Pan_Default := My_Result;
                      End;
                End;
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Pan_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get parameters default.

    This function returns information
    about the sound sample in the
    supplied record if the sample is a
    3-d sample, otherwise it returns an
    error code and the data structure
    remains unchanged.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Get_Parameters_Default( Var Sound: Buffer2; Var Data: Data_3D_Type ): LongInt; Far;
      Const
        Title = 'Get_Parameters_Default';
      Var
        My_Result: LongInt;
        Buffer: Ds3DBuffer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the whole structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Parameters_Default := My_Result;
              Exit;
            End;
       { make sure buffer is valid and it's a 3D structure }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              Get_Parameters_Default := Invalid_Parameter;
              My_Result := Sound.Release_Fast;
              Exit;
            End;
       { Initialize the buffer }
        FillChar( Buffer, SizeOf( Buffer ), #0 );
        Buffer.DWSize := SizeOf( Buffer );
       { Call operating system for the info }
        My_Result := Sound.My_Sources[ 1 ].Data3D^^.GetAllParameters( Sound.My_Sources[ 1 ].Data3D, Buffer );
        If My_Result <> DS_Ok
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': GetAllParamters error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': GetAllParameters error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Get_Parameters_Default := My_Result;
       { Put data into my structure }
{$IfDef Old}
        Data.Position.X := Buffer.VPosition.X;
        Data.Position.Y := Buffer.VPosition.Y;
        Data.Position.Z := Buffer.VPosition.Z;
        Data.Velocity.X := Buffer.VVelocity.X;
        Data.Velocity.Y := Buffer.VVelocity.Y;
        Data.Velocity.Z := Buffer.VVelocity.Z;
        Data.Inside_Cone_Angle := Buffer.DWInsideConeAngle;
        Data.Outside_Cone_Angle := Buffer.DWOutsideConeAngle;
        Data.Orientation.X := Buffer.VConeOrientation.X;
        Data.Orientation.Y := Buffer.VConeOrientation.Y;
        Data.Orientation.Z := Buffer.VConeOrientation.Z;
        Data.Cone_Outside_Volume := Buffer.LConeOutsideVolume;
        Data.Minimum_Distance := Buffer.flMinDistance;
        Data.Maximum_Distance := Buffer.flMaxDistance;
        Data.Mode := Buffer.DwMode;
{$Else}
        With Data do
          Begin
            Position.X := Buffer.VPosition.X;
            Position.Y := Buffer.VPosition.Y;
            Position.Z := Buffer.VPosition.Z;
            Velocity.X := Buffer.VVelocity.X;
            Velocity.Y := Buffer.VVelocity.Y;
            Velocity.Z := Buffer.VVelocity.Z;
            Inside_Cone_Angle := Buffer.DWInsideConeAngle;
            Outside_Cone_Angle := Buffer.DWOutsideConeAngle;
            Orientation.X := Buffer.VConeOrientation.X;
            Orientation.Y := Buffer.VConeOrientation.Y;
            Orientation.Z := Buffer.VConeOrientation.Z;
            Cone_Outside_Volume := Buffer.LConeOutsideVolume;
            Minimum_Distance := Buffer.flMinDistance;
            Maximum_Distance := Buffer.flMaxDistance;
            Mode := Buffer.DwMode;
          End;
{$EndIf}
       { Release the structure }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Get_Parameters_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set cone angles default.

    This function changes the cone
    angles on the supplied sound sample
    structure.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Cone_Angles_Default( Var Sound: Buffer2; InsideAngle,
                                      OutsideAngle: Dword; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Cone_Angles_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Cone_Angles_Default := Invalid_Parameter;
              Exit;
            End;
       { Set default return value }
        Set_Cone_Angles_Default := 0;
       { Set the cone angles }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Cone_Angles_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetConeAngles( Data3D, InsideAngle, OutsideAngle, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetConeAngles error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetConeAngles error', My_Result );
                       {$EndIf}
                        Set_Cone_Angles_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Angles_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set cone orientation default.

    This function sets the cone orientation of the
    supplied sound sample buffer.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Set_Cone_Orientation_Default( Var Sound: Buffer2; X, Y, Z: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Cone_Orientation_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Cone_Orientation_Default := Invalid_Parameter;
              Exit;
            End;
       { Set the default return value }
        Set_Cone_Orientation_Default := 0;
       { Set the cone orientation }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Cone_Orientation_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetConeOrientation( Data3D, X, Y, Z, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetConeOrientation error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetConeOrientation error', My_Result );
                       {$EndIf}
                        Set_Cone_Orientation_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Orientation_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set cone outside volume default.

    This function sets the outside volume of the
    cone for the sound sample to the specified
    value.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Set_Cone_Outside_Volume_Default( Var Sound: Buffer2; Volume: LongInt; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Cone_Outside_Volume_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the volume to allowable range }
        If Volume > 0
          then
            Volume  := 0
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Cone_Outside_Volume_Default := Invalid_Parameter;
              Exit;
            End;
       { Set default return value }
        Set_Cone_Outside_Volume_Default := 0;
       { Set the cone outside volume }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Cone_Outside_Volume_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetConeOutsideVolume( Data3D, Volume, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetConeOutsideVolume error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetConeOutsideVolume error', My_Result );
                       {$EndIf}
                        Set_Cone_Outside_Volume_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Cone_Outside_Volume_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set maximum distance default.

    This function sets the maximum distance of the
    sound sample to the supplied value.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Set_Maximum_Distance_Default( Var Sound: Buffer2; Distance: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Maximum_Distance_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Maximum_Distance_Default := Invalid_Parameter;
              Exit;
            End;
       { Set the default return value }
        Set_Maximum_Distance_Default := 0;
       { Set the maximum distance }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Maximum_Distance_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetMaxDistance( Data3D, Distance, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetMaxDistance error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetMaxDistance error', My_Result );
                       {$EndIf}
                        Set_Maximum_Distance_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Maximum_Distance_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set minimum distance default.

    This function sets the minimum distance of the
    sound sample to the supplied value.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Set_Minimum_Distance_Default( Var Sound: Buffer2; Distance: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Minimum_Distance_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Minimum_Distance_Default := Invalid_Parameter;
              Exit;
            End;
       { Set the default return value }
        Set_Minimum_Distance_Default := 0;
       { Set the minimum distance }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Minimum_Distance_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetMinDistance( Data3D, Distance, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetMinDistance error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetMinDistance error', My_Result );
                       {$EndIf}
                        Set_Minimum_Distance_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Minimum_Distance_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set 3-Dimensional mode default.

    This function sets the 3-dimensional mode.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Set_3DMode_Default( Var Sound: Buffer2; Mode: Word; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_3DMode_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_3DMode_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_3DMode_Default := Invalid_Parameter;
              Exit;
            End;
       { Set the default return value }
        Set_3DMode_Default := 0;
       { Set the mode }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_3DMode_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetMode( Data3D, Mode, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetMode error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetMode error', My_Result );
                       {$EndIf}
                        Set_3DMode_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_3DMode_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set position default.

    This function set the position of
    the sound sample to the given
    values.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Set_Position_Default( Var Sound: Buffer2; X, Y, Z: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Position_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Position_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Position_Default := Invalid_Parameter;
              Exit;
            End;
       { Set the default return value }
        Set_Position_Default := 0;
       { Set the position }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Position_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetPosition( Data3D, X, Y, Z, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetPosition error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetPosition error', My_Result );
                       {$EndIf}
                        Set_Position_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Position_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set velocity default.

    This function sets the velocity of
    the sound structure to the supplied
    values.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Set_Velocity_Default( Var Sound: Buffer2; X, Y, Z: D3DValue; Immediate: Boolean ): LongInt; Far;
      Const
        Title = 'Set_Velocity_Default';
      Var
        My_Result: LongInt;
        Indexer: DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Sound.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Velocity_Default := My_Result;
              Exit;
            End;
       { Verify the parameters }
        If ( Sound.My_Sources[ 1 ].Data = Nil ) or ( Sound.My_Sources[ 1 ].Data3D = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Invalid pointer', Invalid_Parameter );
             {$EndIf}
              My_Result := Sound.Release_Fast;
              Set_Velocity_Default := Invalid_Parameter;
              Exit;
            End;
       { Set the default return code }
        Set_Velocity_Default := 0;
       { Set the Velocity }
        For Indexer := 1 to Max_Sources do
          With Sound.My_Sources[ Indexer ] do
            If Data3D = Nil
              then
                Set_Velocity_Default := Invalid_Pointer
              else
                Begin
                  My_Result := Data3D^^.SetVelocity( Data3D, X, Y, Z, Apply( Immediate ) );
                  If My_Result <> DS_Ok
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': SetVelocity error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'WinSound.' + Title + ': SetVelocity error', My_Result );
                       {$EndIf}
                        Set_Velocity_Default := My_Result;
                        Break;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'WinSound.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Velocity_Default := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start primary sound buffer.

    As previously defined.

***************************************)

    Function Start_Primary_Sound_Buffer( Window_Handle: Hwnd ): LongInt;
      Const
        Title = 'Start_Primary_Sound_Buffer';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default the return code }
        Start_Primary_Sound_Buffer := 0;
       { Exit if variables are already set }
        If Variables_Set
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, already set' );
             {$EndIf}
              Exit;
            End;
       { If the primary buffer is already set, unset it }
       {$IfDef FreePascal}
        My_Result := Finish_Primary_Buffer();
       {$Else}
        My_Result := Finish_Primary_Buffer;
       {$EndIf}
       { Set up the new primary buffer }
        Primary_Buffer.Start( Window_Handle, My_Result );
        If My_Result = 0
          then
            Begin
             { Set up the variables }
             {$IfDef FreePascal}
              Finish_Primary_Buffer := @Finish_Primary_Buffer_Default;
              Start_Sound := @Start_Sound_Default;
              Stop_Sound := @Stop_Sound_Default;
              Load_Wave := @Load_Wave_Default;
              Commit_Deferred_Settings := @Commit_Deferred_Settings_Default;
              Get_Listener_Parameters := @Get_Listener_Parameters_Default;
              Set_Listener_Distance_Factor := @Set_Listener_Distance_Factor_Default;
              Set_Listener_Doppler_Factor := @Set_Listener_Doppler_Factor_Default;
              Set_Listener_Orientation := @Set_Listener_Orientation_Default;
              Set_Listener_Position := @Set_Listener_Position_Default;
              Set_Listener_RollOffFactor := @Set_Listener_RollOffFactor_Default;
              Set_Listener_Velocity := @Set_Listener_Velocity_Default;
              Initialize_Sound := @Initialize_Sound_Default;
              Uninitialize_Sound := @Uninitialize_Sound_Default;
              Unload_Wave := @Unload_Wave_Default;
              Set_Volume := @Set_Volume_Default;
              Set_Frequency := @Set_Frequency_Default;
              Set_Pan := @Set_Pan_Default;
              Get_Parameters := @Get_Parameters_Default;
              Set_Cone_Angles := @Set_Cone_Angles_Default;
              Set_Cone_Orientation := @Set_Cone_Orientation_Default;
              Set_Cone_Outside_Volume := @Set_Cone_Outside_Volume_Default;
              Set_Maximum_Distance := @Set_Maximum_Distance_Default;
              Set_Minimum_Distance := @Set_Minimum_Distance_Default;
              Set_3DMode := @Set_3DMode_Default;
              Set_Position := @Set_Position_Default;
              Set_Velocity := @Set_Velocity_Default;
             {$Else}
              Finish_Primary_Buffer := Finish_Primary_Buffer_Default;
              Start_Sound := Start_Sound_Default;
              Stop_Sound := Stop_Sound_Default;
              Load_Wave := Load_Wave_Default;
              Commit_Deferred_Settings := Commit_Deferred_Settings_Default;
              Get_Listener_Parameters := Get_Listener_Parameters_Default;
              Set_Listener_Distance_Factor := Set_Listener_Distance_Factor_Default;
              Set_Listener_Doppler_Factor := Set_Listener_Doppler_Factor_Default;
              Set_Listener_Orientation := Set_Listener_Orientation_Default;
              Set_Listener_Position := Set_Listener_Position_Default;
              Set_Listener_RollOffFactor := Set_Listener_RollOffFactor_Default;
              Set_Listener_Velocity := Set_Listener_Velocity_Default;
              Initialize_Sound := Initialize_Sound_Default;
              Uninitialize_Sound := Uninitialize_Sound_Default;
              Unload_Wave := Unload_Wave_Default;
              Set_Volume := Set_Volume_Default;
              Set_Frequency := Set_Frequency_Default;
              Set_Pan := Set_Pan_Default;
              Get_Parameters := Get_Parameters_Default;
              Set_Cone_Angles := Set_Cone_Angles_Default;
              Set_Cone_Orientation := Set_Cone_Orientation_Default;
              Set_Cone_Outside_Volume := Set_Cone_Outside_Volume_Default;
              Set_Maximum_Distance := Set_Maximum_Distance_Default;
              Set_Minimum_Distance := Set_Minimum_Distance_Default;
              Set_3DMode := Set_3DMode_Default;
              Set_Position := Set_Position_Default;
              Set_Velocity := Set_Velocity_Default;
             {$EndIf} {FP}
              Variables_Set := True;
            End;
       { Set the return code }
        Start_Primary_Sound_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  CallBack.

    This function is used by the
    operating system to pass information
    about the available sound card
    drivers back to the calling program.
    It's returned each time with
    different values representing
    different sound cards.  It returns
    true if successful, otherwise false.

***************************************)

   {$IfDef VirtualPascal} {&StdCall+} {$EndIf} {VP}
    Function CallBack( GUID: PGUID; LPStr1, LPStr2: PAnsiChar; LPVoid: Pointer ): Bool;
   {$IfDef SpeedPascal} APIEntry; {$Else} {$IfDef VirtualPascal} {&StdCall-} {$Else} StdCall; {$EndIf} {$EndIf}
      Var
        Driver_List: Driver_List_Pointer absolute LPVoid;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CallBack starting' );
       {$EndIf}
        If Driver_List = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'CallBack exiting, parameter error' );
             {$EndIf}
              CallBack := False;
              Exit;
            End;
        With Driver_List^ do
          Begin
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'CallBack exiting, Identity error' );
                 {$EndIf}
                  CallBack := False;
                  Exit;
                End;
            If Current_Number >= Max_Num_Drivers
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'CallBack exiting, structure full' );
                 {$EndIf}
                  CallBack := False;
                  Exit;
                End;
            GUID_List[ Current_Number ] := GUID;
            DriveList1[ Current_Number ] := Convert_String( LPStr1 );
            DriveList2[ Current_Number ] := Convert_String( LPStr2 );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'CallBack: --- Driver number is ', Current_Number );
            TWriteLn( Trace_File, 'CallBack: ---     ' + DriveList1[ Current_Number ] );
            TWriteLn( Trace_File, 'CallBack: ---     ' + DriveList2[ Current_Number ] );
           {$EndIf}
            Inc( Current_Number );
          End;
       { Set the return value }
        CallBack := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CallBack finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Window Handle.

    This function determines the window
    handle for a console application.
    It will return an error code if the
    application isn't a console
    application.

***************************************)

    Function Get_Window_Handle( Var Handle: HWnd ): HResult;
      Const
        Title = 'Get_Window_Handle';
      Var
        My_Result: HResult;
        Indexer: DWord;
        NewWindowName,
        OldWindowName: packed Array[ 0 .. 200 ] of Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Get_Window_Handle := 0;
       {$IfDef SpeedPascal}
        My_Result := GetConsoleTitle( CString( OldWindowName ), SizeOf( OldWindowName ) );
       {$Else}
        My_Result := GetConsoleTitle( OldWindowName, SizeOf( OldWindowName ) );
       {$EndIf}
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Not a console application' );
             {$EndIf}
              Get_Window_Handle := Unavailable;
              Exit;
            End;
        FillChar( NewWindowName, SizeOf( NewWindowName ), #0 );
        For Indexer := 0 to 100 do
          NewWindowName[ Indexer ] := Char( Random( 25 ) + Ord( 'A' ) );
        If not SetConsoleTitle( NewWindowName )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: SetConsoleTitle error', My_Result );
             {$EndIf}
              Get_Window_Handle := My_Result;
              Exit;
            End;
        Sleep( 40 );
        Handle := FindWindow( Nil, NewWindowName );
        If Handle = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FindWindow error' );
             {$EndIf}
              Get_Window_Handle := Window_Not_Found;
            End;
        If not SetConsoleTitle( OldWindowName )
          then
            Begin
              My_Result := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: SetConsoleTitle error', My_Result );
             {$EndIf}
              Get_Window_Handle := My_Result;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Set listener distance calculation method.

    Not supported for windows.

***********************************************************)

    Function Set_Listener_Distance_Calculation_Method( Method: Distance_Calculation_Type ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Set_Listener_Distance_Calculation_Method';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Set_Listener_Distance_Calculation_Method := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set Sound Medium.

    Not supported for windows.

***************************************)

    Function Set_Sound_Medium( New_Medium: Sound_Medium_Type; Temperature: Integer ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Sound_Medium starting' );
       {$EndIf}
       { Set default return code }
        Set_Sound_Medium := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Sound_Medium finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set Roll-Off Factor.

    Not supported for windows.

***************************************)

    Function Set_RollOffFactor( Var Sound: Buffer2; Factor: Single ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_RolloffFactor starting' );
       {$EndIf}
       { Set default return code }
        Set_RolloffFactor := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_RolloffFactor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit Procedure.

    This procedure deallocates the
    unit's internal structures.

***************************************)

    Procedure Exit_Procedure; Far;
      Const
        Title = 'Exit_Procedure';
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'WinSound.' + Title + ' starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of the buffer }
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
              Error_Dialog( 'WinSound.' + Title + ': Finish_Primary_Buffer error', My_Result );
             {$EndIf}
            End;
       { Dispose of the driver list data structure }
        Memory_Lock;
        Dispose( Driver_List );
        Memory_Unlock;
       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'WinSound.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes all of
    the units internal data structures.

***************************************)

    Procedure Initialize;
      Var
        Size,
        My_Result: LongInt;
        Window_Handle: HWnd;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       {$IfDef SpeedPascal}
       { Verify the structure sizes }
        Size := SizeOf( PCMWaveFormat );
        If Size <> 16
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: PCMWaveFormat size error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'WinSound.Initialize: PCMWaveFormat size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( MmckInfo );
        If Size <> 20
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: mmCkInfo size error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'WinSound.Initialize: MMckInfo size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( tWaveFormatEx );
        If Size <> 18
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: tWaveFormatEx size error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'WinSound.Initialize: tWaveFormatEx size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( WaveFormat_Tag );
        If Size <> 14
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: WaveFormat_Tag size error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'WinSound.Initialize: WaveFormat_Tag size error', Invalid_Structure );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
       {$EndIf} {SP}
       { Initilize the driver list }
        Driver_List := Nil;
        Memory_Lock;
        New( Driver_List );
        Memory_Unlock;
        If Driver_List = Nil
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: Allocation Error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'WinSound.Initialize: Allocation error', Out_Of_Memory );
             {$EndIf}
              RunError( Out_Of_Memory );
            End;
       { Fill the Driver list }
        FillChar( Driver_List^, SizeOf( Driver_List_Structure ), #0 );
        Driver_List^.Current_Number := 0;
        Driver_List^.Identifier := Identity;
       {$IfDef FreePascal}
        DirectSoundEnumerateA( LPDSENumCallBackA( @CallBack ), Driver_List );
       { Set up the default variable procedures }
        Finish_Primary_Buffer := @Default1;
        Start_Sound := @Default3;
        Stop_Sound := @Default2;
        Load_Wave := @Default4;
        Commit_Deferred_Settings := @Default1;
        Get_Listener_Parameters := @Default5;
        Set_Listener_Distance_Factor := @Default6;
        Set_Listener_Doppler_Factor := @Default7;
        Set_Listener_Orientation := @Default8;
        Set_Listener_Position := @Default9;
        Set_Listener_RollOffFactor := @Default6;
        Set_Listener_Velocity := @Default9;
        Initialize_Sound := @Default2;
        Uninitialize_Sound := @Default2;
        Unload_Wave := @Default2;
        Set_Volume := @Default11;
        Set_Frequency := @Default10;
        Set_Pan := @Default11;
        Get_Parameters := @Default12;
        Set_Cone_Angles := @Default13;
        Set_Cone_Orientation := @Default14;
        Set_Cone_Outside_Volume := @Default15;
        Set_Maximum_Distance := @Default16;
        Set_Minimum_Distance := @Default16;
        Set_3DMode := @Default17;
        Set_Position := @Default14;
        Set_Velocity := @Default14;
       {$Else}
        DirectSoundEnumerateA( CallBack, Driver_List );
       { Set up the default variable procedures }
        Finish_Primary_Buffer := Default1;
        Start_Sound := Default3;
        Stop_Sound := Default2;
        Load_Wave := Default4;
        Commit_Deferred_Settings := Default1;
        Get_Listener_Parameters := Default5;
        Set_Listener_Distance_Factor := Default6;
        Set_Listener_Doppler_Factor := Default7;
        Set_Listener_Orientation := Default8;
        Set_Listener_Position := Default9;
        Set_Listener_RollOffFactor := Default6;
        Set_Listener_Velocity := Default9;
        Initialize_Sound := Default2;
        Uninitialize_Sound := Default2;
        Unload_Wave := Default2;
        Set_Volume := Default11;
        Set_Frequency := Default10;
        Set_Pan := Default11;
        Get_Parameters := Default12;
        Set_Cone_Angles := Default13;
        Set_Cone_Orientation := Default14;
        Set_Cone_Outside_Volume := Default15;
        Set_Maximum_Distance := Default16;
        Set_Minimum_Distance := Default16;
        Set_3DMode := Default17;
        Set_Position := Default14;
        Set_Velocity := Default14;
       {$EndIf} {FP}
       { See if we're in a console application }
        My_Result := Get_Window_Handle( Window_Handle );
        If My_Result = 0
          then
            Begin
             { It's a console application, set up the primary buffer }
              My_Result := Start_Primary_Sound_Buffer( Window_Handle );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Initialize: Start_Primary_Sound_Buffer error ', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'WinSound.Initialize: Start_Primary_Sound_Buffer error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Put new exit procedure in the exit chain }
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
    Initialize the unit's variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'WinSound starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'WinSound.Txt', 'Unit starting' );
   {$IfDef Windows32}
    TWriteLn( Trace_File, ' --- Compiled for Windows32' );
   {$EndIf}
   {$IfDef Windows64}
    TWriteLn( Trace_File, ' --- Compiled for Windows64' );
   {$EndIf}
   {$EndIf} {Trace}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'WinSound started' );
   {$EndIf}
  End.


