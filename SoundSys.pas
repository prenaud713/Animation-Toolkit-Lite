(*****************************************************************************

  Sound System
    version 1.25

  This unit encapulates the easy to use background sound playing system so
    that the programs can use a single interface regardless of the operating
    system the code it running on.

  Purpose:
    This unit allows a program to play a sound or music without dealing with
    the complexities of the various sound systems or the specific file types.

  How it works:
    Encapulates the sound units into a single ( hopefully platform neutral )
      interface.

  Features:
    Thread safe on the unit level.
    Uses seperate thread for sound playing. (operating system permitting)
    Uses seperate thread to handle MIDI music (Operating system permitting).
      This works because only one MIDI can be played at a time anyway.
    Allows multiply concurrent wave files to be played.
    Parameter values are influenced by the Microsoft Direct-Sound API for
      consistancy.

  Limitations:
    Currently limited provisions for DOS.
    In windows, changing a setting can have direct effect on currently
      playing sounds.

  Versions:
    1.00 - Original version.
    1.10 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.20 - Updated code with additional features.
    1.21 - Updated code return results.
    1.22 - Added more debugging code.
    1.23 - Updated code for tracing.
    1.24 - Minor updates for clarity and reduced code size.
    1.25 - Minor changes to better identify errors.

  Authors:
    Paul Renaud - 2016-2024.

  Dedication:
    To St. Peter.

  Compilers:
    Virtual Pascal version 2+
    Free Pascal versions 2.6+
    Turbo Pascal versions 4.0 to 6.0.
    Delphi versions 4+
    Speed Pascal/2 version 1.5.

  Systems:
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

Unit SoundSys;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlay & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

(***************************************

  Set_Immediate

    Alters how the sound system works
    under microsoft windows.  For more
    consistancy between platforms this
    value should be left alone.
    However, this value should only be
    altered before the program starts
    using this unit to send sounds to
    the speakers.

***************************************)

    Const
      Set_Immediate: Boolean = True;

    Type
     { This structure describes a 3 dimensional coordinate }
      Point3D_Type = Record
                       X,
                       Y,
                       Z: Single;
                     End;

     { This structure describes a 3 dimensional vector }
      Vector3D_Type = Point3D_Type;

     { This type is used to alter the distance calculation method }
      Distance_Calculation_Methods = ( D_Linear, D_Inverse, D_Exponent );

     { This type is used to alter the sound medium to the listener }
      Sound_Medium = ( Sound_Air, Sound_Water, Sound_Space );

     { This type defines the modes that a 3-dimensional sound sample can use }
      Sound_Modes = ( Normal, Head_Relative, Disabled );

     { This structure is used to receive information about the sound source }
      Sound_Information_Type = Record
                                 Position: Point3D_Type;
                                 Velocity,
                                 Orientation: Vector3D_Type;
                                 Minimum_Distance,
                                 Maximum_Distance: Single;
                                 Inside_Cone_Angle,
                                 Outside_Cone_Angle,
                                 Cone_Outside_Volume: LongInt;
                                 Mode: Sound_Modes;
                               End;

     { This structure is used to receive information about the listener }
      Listener_Information_Type = Record
                                    Doppler_Factor,
                                    Distance_Factor,
                                    Roll_Off_Factor,
                                    Sound_Velocity_In_Medium: Single;
                                    Position: Point3D_Type;
                                    Velocity,
                                    Orientation_Top,
                                    Orientation_Front: Vector3D_Type;
                                    Temperature: Integer;
                                    Distance_Calculation: Distance_Calculation_Methods;
                                    Sound_Medium: Sound_Medium;
                                  End;

(***************************************

  Function:  Sound Create.

    This function allocates and returns
    a sound type in the supplied
    pointer.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Sound_Create( Var Sound: Pointer ): Integer_Type;

(***************************************

  Function:  Sound Dispose.

    This function disposes of a sound
    structure, returning it and any of
    it's allocated memory back to the
    memory heap.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Sound_Dispose( Var Sound: Pointer ): Integer_Type;

(***************************************

  Function:  Sound Load.

    This function attempts to read in a
    sound structure from the given file
    name.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Sound_Load( Sound: Pointer; Source_File_Name: String; Use_3D: Boolean ): Integer_Type;

(***************************************

  Function:  Sound Play.

    This function starts the sound
    playing.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Sound_Play( Sound: Pointer; Loop: Boolean ): Integer_Type;

(***************************************

  Function:  Sound Stop.

    This function attempts to stop a
    sound from playing.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Sound_Stop( Sound: Pointer ): Integer_Type;

(***************************************

  Function:  Sound information.

    This function returns a structure
    containing information pretaining to
    the included sound structure, if the
    sound is a 3-dimensional type.
    Otherwise it will return an empty
    structure.  It returns zero if
    successful, otherwise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Information( Sound: Pointer; Var Data: Sound_Information_Type ): Integer_Type;

(***************************************

  Function:  Sound volume.

    This function sets the (non 3-
    dimensional) sound volume.  The
    sound is only reduced, not applified
    so the volume should be in the range
    of -10000 to 0, 0 being the loudest.
    It returns zero if successful,
    otherwise an error code.

    Not valid with MIDI music or 3-
      dimensional sounds.

***************************************)

    Function Sound_Volume( Sound: Pointer; Volume: LongInt ): Integer_Type;

(***************************************

  Function:  Sound frequency.

    This function alters the sound (non
    3-dimensional) frequency.  The new
    frequency can range from 100 to
    10000 while a frequency value of
    zero will return it to it's normal
    range.  It returns zero if success-
    ful, otherwise an error code.

    Not valid with MIDI music or 3-
      dimensional sounds.

***************************************)

    Function Sound_Frequency( Sound: Pointer; Frequency: LongInt ): Integer_Type;

(***************************************

  Function:  Sound pan.

    This function alters the (non 3-
    dimensional) sound pan state.  This
    works exactly like a balance control
    on a sterio system.  A negative
    value favors the right side while a
    positive value favors the left side.
    Factor can vary from -10000 to
    10000.  It returns zero if success-
    ful, otherwise an error code.

    Not valid with MIDI music or 3-
      dimensional sounds.

***************************************)

    Function Sound_Pan( Sound: Pointer; Factor: LongInt ): Integer_Type;

(***************************************

  Function:  Sound cone angles.

    This function sets both of the sound
    cone angles which are used in 3-
    dimensional sound calculations for
    directional sound sources.  The
    angles which are passed in Degrees
    are used to determine how loud the
    sounds will be heard.  An inside
    angle of 180 means the sound is
    omnidirectional and can be heard in
    all directions while a smaller angle
    will narrow the sound beam.  If the
    angle is between the inside angle
    and the outside angle, the sound
    will diminish in loudness, while if
    it's above the outside angle, it
    won't be heard at all.  This
    function returns zero if successful,
    otherwise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Cone_Angles( Sound: Pointer; InsideAngle, OutsideAngle: LongInt ): Integer_Type;

(***************************************

  Function:  Sound cone orientation.

    This function is used to set the
    sound orientation which determines
    the direction that the sound is
    directed toward.  Please don't
    confuse the orientation with the
    position (location) of the sound
    source.  The function returns zero
    if successful, otherwise an error
    code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Cone_Orientation( Sound: Pointer; X, Y, Z: Single ): Integer_Type;

(***************************************

  Function:  Sound cone outside volume.

    This function sets the outside
    volume which is the sound level
    that's used when the sound angle is
    greater than the outside angle.  The
    volume can range from -10000 to 0.
    It returns zero if successful,
    otherwise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Cone_Outside_Volume( Sound: Pointer; Volume: LongInt ): Integer_Type;

(***************************************

  Function:  Sound maximum distance.

    This function sets the maximum
    distance which determines the
    maximum distance from the listener
    that the sound would be heard.  The
    function returns zero if successful,
    otherwise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Maximum_Distance( Sound: Pointer; Distance: Single ): Integer_Type;

(***************************************

  Function:  Sound minimum distance.

    This function sets the minimum
    distance which determines the
    minimum distance from the listener
    in which the sound is calculate.
    Anything closer than this value is
    going to be maximum volume.  This
    function returns zero if successful,
    otherwise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Minimum_Distance( Sound: Pointer; Distance: Single ): Integer_Type;

(***************************************

  Function:  Sound position.

    This function sets the location of
    the sound source.  It returns zero
    if successful, otherwise an error
    code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Position( Sound: Pointer; X, Y, Z: Single ): Integer_Type;

(***************************************

  Function:  Sound velocity.

    This function sets the sound
    velocity which is used in
    calculating any doppler effect the
    sound may have.  The function
    returns zero if successful, other-
    wise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_Velocity( Sound: Pointer; X, Y, Z: Single ): Integer_Type;

(***************************************

  Function:  Sound 3-dimensional Mode.

    This function sets the sound 3-
    dimensional mode.  The modes
    determine how the particular sound
    is going to be done.  This function
    returns zero if successful, other-
    wise an error code.

    Not valid with MIDI music or non 3-
      dimensional sounds.

***************************************)

    Function Sound_3DMode( Sound: Pointer; Mode: Sound_Modes ): Integer_Type;

(***************************************

  Function:  Listener information.

    This function gets the system
    information about the listener.  It
    returns true if successful, other-
    wise an error code.

***************************************)

    Function Listener_Information( Var Data: Listener_Information_Type ): Integer_Type;

(***************************************

  Function:  Listener orientation.

    This function sets the listener
    orientation.  This is set by two
    vectors, the front determines the
    listener's line of sight, the top
    would orient the listener's top of
    head.  From the plane defined by
    these two vectors, the perpen-
    dicular bisectors determine the
    location of the ear orientaions.  It
    returns zero if successful, other-
    wise it returns an error code.

    Has no effect on non 3-dimensional
      sounds or MIDI music.

***************************************)

    Function Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top: Single ): Integer_Type;

(***************************************

  Function:  Listener Position.

    This function sets the listener's
    position to the given point in the
    3-dimensional space.  It returns
    zero if successful, otherwise an
    error code.

    Has no effect on non 3-dimensional
      sounds or MIDI music.

***************************************)

    Function Listener_Position( X, Y, Z: Single ): Integer_Type;

(***************************************

  Function:  Listener velocity.

    This function sets the listener's
    velocity.  It returns zero if
    successful, otherwise an error code.

    Has no effect on non 3-dimensional
      sounds or MIDI music.

***************************************)

    Function Listener_Velocity( X, Y, Z: Single ): Integer_Type;

(***************************************

  Function:  Set medium.

    This function sets the medium and
    temperatures used to calculate the
    sound frequencies for doppler
    effects with the 3-dimensional sound
    system.  Sound fequencies can vary
    depending on the medium they are
    traveling through and the
    temperature of the medium.  It
    returns zero if successful, other-
    wise an error code.

    Has no effect on non 3-dimensional
      sounds or MIDI music.

***************************************)

    Function Set_Medium( New_Medium: Sound_Medium; Temperature: Integer ): Integer_Type;

(*************************************************

  Function:  Set distance calculation method.

    This function sets the distance calculation
    method.  It returns zero if successful, other-
    wise an error code.

    Has no effect on non 3-dimensional sounds or
    MIDI music.

*************************************************)

    Function Set_Distance_Calculation_Method( Method: Distance_Calculation_Methods ): Integer_Type;

(***************************************

  Function:  Set distance factor.

    This function alters the distance
    factor.  It returns zero if success-
    ful, otherwise an error code.

    Has no effect on non 3-dimensional
      sounds or MIDI music.

***************************************)

    Function Set_Distance_Factor( Factor: Single ): Integer_Type;

(***************************************

  Function:  Set doppler factor.

    This function alters the doppler
    factor.  It returns zero if success-
    ful, otherwise an error code.

    Has no effect on non 3-dimensional
      sounds or MIDI music.

***************************************)

    Function Set_Doppler_Factor( Factor: Single ): Integer_Type;

(*************************************************

  Function:  Set Listener roll-off factor.

    This function alters the roll-off factor.  It
    returns zero if successful, otherwise an error
    code.

    Has no effect on non 3-dimensional sounds or
      MIDI music.

*************************************************)

    Function Set_Listener_RollOff_Factor( Factor: Single ): Integer_Type;

(***************************************

  Function:  Set Sound roll-off factor.

    This function alters the roll-off
    factor.  It returns zero if success-
    ful, otherwise an error code.

    Has no effect on non 3-dimensiona
      sounds or MIDI music.

***************************************)

    Function Set_Sound_RollOff_Factor( Sound: Pointer; Factor: Single ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { This switch alternates between using OpenAL & ALSA for Linux }
    {$UnDef OpenAL}
    {$Define noOpenAL}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Linux}
     {$IfDef OpenAL}
      OALSound,
     {$Else}
      SoundBse,
      LnxSound,
     {$EndIf} {OpenAL}
     {$EndIf} {Lnx}
     {$IfDef MSDOS}
      DOSSound,
     {$EndIf} {MSDOS}
     {$IfDef OS2}
      SoundBse,
      OS2Sound,
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      WinSound,
     {$EndIf} {Win}
      MemLock,
      MusicRd,
      MusicSys,
      Semaphor,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Threads;

   {$F+}  { Generate far procedure calls: On - DO NOT CHANGE! }

    Const
     { This is used to confirm valid data structure }
      Identifier = 38657217;

     { This defines the stack size } { Must be greater then 20000 for OS/2 }
     {$IfDef CPU64}
      Stack_Size = 128000;
     {$Else}
      Stack_Size = 64000;
     {$EndIf}

     { This is used for controlling DirectSound only }
      Deferred: Boolean = False;

    Type
     { This defines the various supported sound types }
      Data_Identity_Type = ( Wave, MIDI, Neither );

     { This defines the sound holding structure }
      Sound_Type = Record
                     Identity: LongInt;
                     Sound_Semaphore: Semaphore_Type;
                     Play: Signal_Semaphore_Type;
                     File_Name: String;
                     Case Flags: Data_Identity_Type of
                       Wave:( Data: Buffer2 );
                       MIDI:( Music: Pointer; Music_Thread_Handle: Thread_Handle_Type );
                       Neither:( );
                   End;
      Sound_Pointer_Type = ^Sound_Type;

     { Defines a package for the thread }
      Package_Pointer = ^Thread_Package_Type;
      Thread_Package_Type = Record
                              Data: Sound_Pointer_Type;
                              Semaphore: Semaphore_Type;
                              Looping: Boolean;
                            End;

    Var
     { This holds the location of the old exit procedure. }
      Old_Exit_Procedure: Pointer;

     { This holds the system thread identifier handle }
      Thread_Handle: Thread_Handle_Type;

     { This semaphore is used to signal the thread to go }
      Go_Thread,

     { This semaphore is used to signal the thread to end }
      Stop_Thread: Signal_Semaphore_Type;

     { This holds the package that's given to the thread }
      Package: Thread_Package_Type;

     {$IfDef Trace}
     { defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound Create.

    As previously defined.

***************************************)

    Function Sound_Create( Var Sound: Pointer ): Integer_Type;
      Const
        Title = 'Sound_Create';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Attempt to allocate the sound buffer }
        If BlockAvail < SizeOf( Sound_Type )
          then
            Sound_Pointer := Nil
          else
            Begin
              Memory_Lock;
              New( Sound_Pointer );
              Memory_Unlock;
            End;
       { Check for good allocation }
        If Sound_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Memory allocation error!', Out_Of_Memory );
             {$EndIf}
              Sound_Create := Out_Of_Memory;
              Exit;
            End;
        With Sound_Pointer^ do
          Begin
           { Stert up the structure semaphore }
            My_Result := Start_Mutex_Semaphore( Sound_Semaphore, False );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting: Start_Mutex_Semaphore error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Start_Mutex_Semaphore error', My_Result );
                 {$EndIf}
                  Sound_Create := My_Result;
                  Exit;
                End;
           { Initialize the variables }
            Identity := Identifier;
            File_Name := '';
           { Start up the signal semaphore }
            My_Result := Start_Signal_Semaphore( Play, False );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting: Start_Signal_Semaphore error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Start_Signal_Semaphore error', My_Result );
                 {$EndIf}
                  Sound_Create := My_Result;
                  Exit;
                End;
           { We're going to default to wave file }
            Flags := Wave;
            My_Result := Initialize_Sound( Data );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Initialize_Sound error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Initialize_Sound error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Sound_Create := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound Dispose.

    As previously defined.

***************************************)

    Function Sound_Dispose( Var Sound: Pointer ): Integer_Type;
      Const
        Title = 'Sound_Dispose';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify that the pointer is valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer error', Invalid_Pointer );
             {$EndIf}
              Sound_Dispose := Invalid_Pointer;
              Exit;
            End;
        With Sound_Pointer^ do
          Begin
           { Verify that the pointer points to a sound structure }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid structure error!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Invalid structure error', Invalid_Structure );
                 {$EndIf}
                  Sound_Dispose := Invalid_Structure;
                  Exit;
                End;
           { End use of the semaphore }
            My_Result := End_Mutex_Semaphore( Sound_Semaphore );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, End_Mutex_Semaphore error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': End_Mutex_Semaphore error', My_Result );
                 {$EndIf}
                  Sound_Dispose := My_Result;
                  Exit;
                End;
           { End use of the signal semaphore }
            My_Result := End_Signal_Semaphore( Play );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, End_Signal_Semaphore error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': End_Signal_Semaphore error', My_Result );
                 {$EndIf}
                  Sound_Dispose := My_Result;
                  Exit;
                End;
           { Uninitialize the identity }
            Inc( Identity );
           { Deallocate the used structures }
            Case Flags of
              Wave:
                My_Result := Uninitialize_Sound( Data );
              Midi:
                My_Result := Destroy_Music_Structure( Music );
              else
                My_Result := 0;
            End; {case}
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': structure deallocation error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': structure deallocation error', My_Result );
                 {$EndIf}
                End;
          End;
       { Dispose of the memory }
        Memory_Lock;
        Dispose( Sound_Pointer );
        Memory_Unlock;
        Sound_Pointer := Nil;
       { Set the return code }
        Sound_Dispose := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound Load.

    As previously defined.

***************************************)

    Function Sound_Load( Sound: Pointer; Source_File_Name: String; Use_3D: Boolean ): Integer_Type;

     (* This sub-function attempts to read in the Wave file first *)
      Function Read_Wave( Var Sound: Sound_Type ): Integer_Type;
        Const
          Title = 'Sound_Load.Read_Wave';
        Var
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Set default return value }
          Read_Wave := 0;
         { Read in the wave file }
          My_Result := Load_Wave( Sound.Data, Source_File_Name, Use_3D );
         { If the read was unsuccessful... }
          If My_Result <> 0
            then
              Begin
                Read_Wave := My_Result;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Load_Wave unsuccessful, attempting Read_Music' );
               {$EndIf}
               { We attempt a MIDI read }
               { Get rid of the wave structure }
                My_Result := Uninitialize_Sound( Sound.Data );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Uninitialize_Sound error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'SoundSys.' + Title + ': Uninitialize_Sound error', My_Result );
                     {$EndIf}
                      Halt( My_Result );
                    End;
               { Create a music structure }
                My_Result := Create_Music_Structure( Sound.Music, Source_File_Name );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Create_Music_Structure error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'SoundSys.' + Title + ': Create_Music_Structure error', My_Result );
                     {$EndIf}
                      Halt( My_Result );
                    End;
                Sound.Flags := MIDI;
               { Reset the signal semaphore }
                My_Result := Reset_Signal_Semaphore( Sound.Play );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'SoundSys.' + Title + ': Reset_Music_Structure error', My_Result );
                     {$EndIf}
                      Halt( My_Result );
                    End;
               { Attempt to read a music file }
                My_Result := Read_Music( Sound.Music, Source_File_Name );
               { If the read was unsuccessful... }
                If My_Result = 0
                  then
                    Read_Wave := 0
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Read_Music was unsuccessful' );
                     {$EndIf}
                     { ... Destroy the music structure and mark as invalid }
                      Sound.Flags := Neither;
                      My_Result := Destroy_Music_Structure( Sound.Music );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Destroy_Music_Structure error', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Severe_Error_Dialog( 'SoundSys.' + Title + ': Destroy_Music_Structure error', My_Result );
                           {$EndIf}
                            Halt( My_Result );
                          End;
                    End;
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result was', My_Result );
         {$EndIf}
        End;

     (* This sub-function attempts to read in the Midi file first *)
      Function Read_Midi( Var Sound: Sound_Type ): Integer_Type;
        Const
          Title = 'Sound_Load.Read_Midi';
        Var
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Read in the music structure }
          My_Result := Read_Music( Sound.Music, Source_File_Name );
         { If the read was unsuccessful... }
          If My_Result <> 0
            then
              Begin { We're attempting a Wave read }
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Read_Music unsuccessful, attempting Load_Wave' );
               {$EndIf}
               { Get rid of the music structure }
                My_Result := Destroy_Music_Structure( Sound.Music );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Destroy_Music_Structure error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'SoundSys.' + Title + ' Destroy_Music_Structure error', My_Result );
                     {$EndIf}
                      Halt( My_Result );
                    End;
               { Create a wave structure }
                My_Result := Initialize_Sound( Sound.Data );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Initialize_Sound error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'SoundSys.' + Title + ': Initialize_Sound error', My_Result );
                     {$EndIf}
                      Halt( My_Result );
                    End;
                Sound.Flags := Wave;
               { Attempt to read the wave file }
                My_Result := Load_Wave( Sound.Data, Source_File_Name, Use_3D );
               { If the read was unsuccessful... }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Load_Wave was unsuccessful' );
                     {$EndIf}
                     { ... Destroy the wave structure and mark as invalid }
                      Sound.Flags := Neither;
                      My_Result := Uninitialize_Sound( Sound.Data );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Uninitialize_Sound error', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Severe_Error_Dialog( 'SoundSys.' + Title + ': Uninitialize_Sound error', My_Result );
                           {$EndIf}
                            Halt( My_Result );
                          End;
                    End;
              End;
         { Set the return code }
          Read_Midi := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
        End;

      Const
        Title = 'Sound_Load';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result,
        Read_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a valid pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Sound_Load := Invalid_Pointer;
              Exit;
            End;
       { Verify that the pointer points to a sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Sound_Load := Invalid_Structure;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': exiting, Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Load := My_Result;
              Exit;
            End;
       { Proceed depending on what type of structure we have }
        Case Sound_Pointer^.Flags of
          Wave:
            Read_Result := Read_Wave( Sound_Pointer^ );
          MIDI:
            Read_Result := Read_Midi( Sound_Pointer^ );
          Neither:
            Begin
             { Create a wave structure... }
              My_Result := Initialize_Sound( Sound_Pointer^.Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Initialize_Sound error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Severe_Error_Dialog( 'SoundSys.' + Title + ': Initialize_Sound error', My_Result );
                   {$EndIf}
                    Halt( My_Result );
                  End;
              Sound_Pointer^.Flags := Wave;
             { ... and attempt a wave read }
              Read_Result := Read_Wave( Sound_Pointer^ );
            End;
          else
            Read_Result := 0;
        End; {case}
        Sound_Pointer^.File_Name := Source_File_Name;
       { Set the return code }
        Sound_Load := Read_Result;
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Load := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', Read_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfNDef MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Music Thread.

    This function is responsible for
    playing Midi music only.  The music
    is managed by a seperate thread so
    that the semaphore can be used to
    control access to the music
    structure and that the music
    structure isn't lost or mixed up. It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Music_Thread( Memory: Pointer ): LongInt; Far;
      Const
        Title = 'Music_Thread';
      Var
        Hold: Sound_Pointer_Type absolute Memory;
        My_Result,
        Other_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'MusicThread' );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Music_Thread := 0;
       { Check for parameter }
        If Hold = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Music_Thread := Invalid_Pointer;
              Exit;
            End;
       { Verify that a the supplied pointer is a music structure }
        If Hold^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Music_Thread := Invalid_Structure;
              Exit;
            End;
        Try
         { To maintain memory integrity, we must request use of the structure }
          My_Result := Request_Mutex_Semaphore( Hold^.Sound_Semaphore );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
               {$EndIf}
                Music_Thread := My_Result;
                Exit;
              End;
         { Here we swap the new music for what-ever old one is in the structure }
          My_Result := Swap_Music( Hold^.Music );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Swap_Music error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'SoundSys.' + Title + ': Swap_Music error', My_Result );
               {$EndIf}
                Music_Thread := My_Result;
              End;
         { Start the music playing }
          Start_Music;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' --- Starting loop' );
         {$EndIf}
          Repeat
           { Wait until the music is done playing, the thread is told to stop, or the whole unit is told to stop }
            Delay( 100 );
            My_Result := Check_Signal_Semaphore( Stop_Thread );
            Other_Result := Check_Signal_Semaphore( Hold^.Play );
          Until ( My_Result = 0 ) or ( Other_Result = 0 ) or ( not Playing_Music );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' --- Out of loop' );
         {$EndIf}
         { We should restore the music back to the structure so it isn't lost }
          My_Result := Swap_Music( Hold^.Music );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Swap_Music error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'SoundSys.' + Title + ': Swap_Music error', My_Result );
               {$EndIf}
                Music_Thread := My_Result;
              End;
         { We can reset the signal semaphore in case we're restarting }
          My_Result := Reset_Signal_Semaphore( Hold^.Play );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'SoundSys.' + Title + ': Reset_Signal_Semaphore error', My_Result );
               {$EndIf}
                Music_Thread := My_Result;
              End;
         { Finally we have to release the music structure so that it can be used again }
          My_Result := Release_Mutex_Semaphore( Hold^.Sound_Semaphore );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
               {$EndIf}
                Music_Thread := My_Result;
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'SoundSys.' + Title + ': Exception Occured', Exception_Occured );
         {$EndIf}
          Music_Thread := Exception_Occured;
          Raise;
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound Thread.

    This function runs in a thread that
    plays the sound for the operating
    system.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Sound_Thread( Memory: Pointer ): LongInt; Far;
      Const
        Title = 'Sound_Thread';
      Var
        Data: Package_Pointer absolute Memory;
        Hold: Sound_Pointer_Type;
        My_Result: LongInt;
        Looping: Boolean;
      Begin
        My_Result := Register_Thread_Name( 'SoundThread' );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Sound_Thread := Invalid_Pointer;
              Exit;
            End;
        Try
         { Set default return code }
          Sound_Thread := 0;
         { Initialize variables }
          My_Result := 0;
          Looping := False;
         { Start the loop }
          Repeat
           { Wait until the thread is given the signal to start }
            My_Result := Wait_Signal_Semaphore( Go_Thread );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                  Sound_Thread := My_Result;
                  Exit;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' --- Awakened' );
           {$EndIf}
           { This thread can reset it's own signal }
            My_Result := Reset_Signal_Semaphore( Go_Thread );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                 {$EndIf}
                  Sound_Thread := My_Result;
                  Exit;
                End;
           { Reserve the package semaphore }
            My_Result := Request_Mutex_Semaphore( Data^.Semaphore );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore1 error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore1 error', My_Result );
                 {$EndIf}
                  Sound_Thread := My_Result;
                  Exit;
                End;
           { Take the package data }
            Hold := Data^.Data;
            Looping := Data^.Looping;
            Data^.Data := Nil;
           { Release the package semaphore }
            My_Result := Release_Mutex_Semaphore( Data^.Semaphore );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore1 error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore1 error', My_Result );
                 {$EndIf}
                  Sound_Thread := My_Result;
                  Exit;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' --- Retreived package' );
           {$EndIf}
           { Check the new package pointer }
            If Hold = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' --- Empty package' );
                 {$EndIf}
                End
              else
                With Hold^ do
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- Checking for valid package' );
                   {$EndIf}
                   { Make sure the package is a valid music structure }
                    If Identity <> Identifier
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Identity error' );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'SoundSys.' + Title + ': Identity error', Invalid_Structure );
                         {$EndIf}
                          Sound_Thread := Invalid_Structure;
                          Exit;
                        End;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- Package verified' );
                   {$EndIf}
                   { Depending on what type of music/sound is in the package...}
                    Case Flags of
                      Wave:
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Attempting sound start' );
                         {$EndIf}
                         { Reserve the sound semaphore }
                          My_Result := Request_Mutex_Semaphore( Sound_Semaphore );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore2 error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore2 error', My_Result );
                               {$EndIf}
                                Sound_Thread := My_Result;
                                Exit;
                              End;
                         { Take care of any deferred settings }
                          If ( not Set_Immediate ) and Deferred
                            then
                              Begin
                               {$IfDef FreePascal}
                                My_Result := Commit_Deferred_Settings(); { Free Pascal bug }
                               {$Else}
                                My_Result := Commit_Deferred_Settings;
                               {$EndIf}
                               {$IfDef Trace}
                                If My_Result <> 0
                                  then
                                    TWriteLnInt( Trace_File, Title + ': Commit_Deferred_Settings error', My_Result );
                               {$EndIf}
                                Deferred := False;
                              End;
                         { Start the sound playing }
                          My_Result := Start_Sound( Data, Looping );
                         {$IfDef Trace}
                          If My_Result = 0
                            then
                              TWriteLn( Trace_File, Title + ' --- Sound started' )
                            else
                              TWriteLnInt( Trace_File, Title + ': Start_Sound error', My_Result );
                         {$EndIf}
                         { Finally release the sound semaphore }
                          My_Result := Release_Mutex_Semaphore( Sound_Semaphore );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore2 error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore2 error', My_Result );
                               {$EndIf}
                                Sound_Thread := My_Result;
                                Exit;
                              End;
                        End;
                      MIDI:
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Attempting music start' );
                         {$EndIf}
                         { Spawn off a seperate thread to handle the music }
                          My_Result := Spawn_Thread( Music_Thread_Handle,
                                                    {$IfDef FreePascal}
                                                     @Music_Thread,
                                                    {$Else}
                                                     Music_Thread,
                                                    {$EndIf}
                                                     Hold, Commit_Entire_Stack, Stack_Size );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Spawn_Thread error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'SoundSys.' + Title + ': Spawn_Thread error', My_Result );
                               {$EndIf}
                                Sound_Thread := My_Result;
                                Exit;
                              End;
                        End;
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Aborting, Invalid sound' );
                         {$EndIf}
                        End;
                    End; {case}
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- End of music process' );
                   {$EndIf}
                  End;
           { Check to see if it's time to end the program }
            My_Result := Check_Signal_Semaphore( Stop_Thread );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': Check_Signal_Semaphore( Stop_Thread ) result is', My_Result );
           {$EndIf}
          Until My_Result = 0;
         { Set the return code }
          Sound_Thread := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' --- Out of loop, result is', My_Result );
         {$EndIf}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'SoundSys.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
          Sound_Thread := Exception_Occured;
          Raise;
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound play.

    As previously defined.

***************************************)

    Function Sound_Play( Sound: Pointer; Loop: Boolean ): Integer_Type;
      Const
        Title = 'Sound_Play';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Verify that the supplied pointer is valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid Pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Play := Invalid_Pointer;
              Exit;
            End;
       { Verify that the supplied pointer points to a valid sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Play := Invalid_Structure;
              Exit;
            End;
       {$IfDef MSDOS}
       { DOS has only a single thread }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Attempting sound start' );
             {$EndIf}
             { Take care of any deferred settings }
              If ( not Set_Immediate ) and Deferred
                then
                  Begin
                    My_Result := Commit_Deferred_Settings;
                   {$IfDef Trace}
                    If My_Result <> 0
                      then
                        TWriteLnInt( Trace_File, Title + 'ing: Commit_Deferred_Settings error', My_Result );
                   {$EndIf}
                    Deferred := False;
                  End;
             { Start the sound playing }
              My_Result := Start_Sound( Sound_Pointer^.Data, Loop );
             {$IfDef Trace}
              If My_Result = 0
                then
                  TWriteLn( Trace_File, Title + ' --- Sound started' )
                else
                  TWriteLnInt( Trace_File, Title + ': Start_Sound error', My_Result );
             {$EndIf}
            End;
          MIDI:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Attempting music start' );
             {$EndIf}
             { Swap the sound structure music for any that's playing }
              My_Result := Swap_Music( Sound_Pointer^.Music );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' --- Swap_Music error', My_Result );
                   {$EndIf}
                  End;
             { And start playing the music }
              Start_Music;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Aborting, Invalid sound' );
             {$EndIf}
            End;
        End; {case}
       {$Else}
       { Request both of the semaphores }
        My_Result := Request_Mutex_Semaphores( Sound_Pointer^.Sound_Semaphore, Package.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': exiting, Request_Mutex_Semaphores error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphores error', My_Result );
             {$EndIf}
              Sound_Play := My_Result;
              Exit;
            End;
       { Set up to hand the structure off to the thread }
        Package.Data := Sound_Pointer;
        Package.Looping := Loop;
       { Release the package so we can hand if off }
        My_Result := Release_Mutex_Semaphore( Package.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Mutex_Semaphore2 error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Play := My_Result;
              My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
              Exit;
            End;
       { Awaken the thread and hand off the package }
        My_Result := Post_Signal_Semaphore( Go_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Post_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
              Sound_Play := My_Result;
              My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
              Exit;
            End;
       { Now release the sound so the thread can take it }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {MSDOS}
       { Set the return code }
        Sound_Play := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound stop.

    As previously defined.

***************************************)

    Function Sound_Stop( Sound: Pointer ): Integer_Type;
      Const
        Title = 'Sound_Stop';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result,
        Stop_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { check that the supplied pointer is valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid Pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Stop := Invalid_Pointer;
              Exit;
            End;
       { Verify that the pointer points to valid sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Stop := Invalid_Structure;
              Exit;
            End;
       { Signal the playing thread to stop playing, this only works properly if done before locking the structure }
        My_Result := Post_Signal_Semaphore( Sound_Pointer^.Play );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Post_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
              Sound_Stop := My_Result;
              Exit;
            End;
       { Lock the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': exiting, Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Stop := My_Result;
              Exit;
            End;
       { Depending on what kind of sound it is...}
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Stop a sound from playing }
              Stop_Result := Stop_Sound( Sound_Pointer^.Data );
              If Stop_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Stop_Sound error', Stop_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Stop_Sound error', Stop_Result );
                   {$EndIf}
                  End;
            End;
          MIDI:
            Begin
             { Stop the music from playing, actually this should already be done by the thread, but just in case. }
              Stop_Music;
              Stop_Result := 0;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' error, invalid parameter' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid parameter', Invalid_Parameter );
             {$EndIf}
              Stop_Result := Invalid_Parameter;
            End;
        End; {case}
       { Set the return code }
        Sound_Stop := Stop_Result;
       { Release the sound strucuture }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Result is', Stop_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound volume.

    As previously defined.

***************************************)

    Function Sound_Volume( Sound: Pointer; Volume: LongInt ): Integer_Type;
      Const
        Title = 'Sound_Volume';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check the pointer to see if it's valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer error', Invalid_Pointer );
             {$EndIf}
              Sound_Volume := Invalid_Pointer;
              Exit;
            End;
       { Check for a valid sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure error', Invalid_Structure );
             {$EndIf}
              Sound_Volume := Invalid_Structure;
              Exit;
            End;
       { Reserve the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', Invalid_Pointer );
             {$EndIf}
              Sound_Volume := My_Result;
              Exit;
            End;
       { Depending on the sound structure type ... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Change the volume }
              My_Result := Set_Volume( Sound_Pointer^.Data, Volume );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Volume error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Volume error', My_Result );
                   {$EndIf}
                  End;
            End;
          else
            Begin
             { Can't do anything }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the sound structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Sound_Volume := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound frequency.

    As previously defined.

***************************************)

    Function Sound_Frequency( Sound: Pointer; Frequency: LongInt ): Integer_Type;
      Const
        Title = 'Sound_Frequency';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer error', Invalid_Pointer );
             {$EndIf}
              Sound_Frequency := Invalid_Pointer;
              Exit;
            End;
       { Check for valid structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure error', Invalid_Structure );
             {$EndIf}
              Sound_Frequency := Invalid_Structure;
              Exit;
            End;
       { Reserve the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Frequency := My_Result;
              Exit;
            End;
       { Depending on the sound type... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Change the sound frequency }
              My_Result := Set_Frequency( Sound_Pointer^.Data, Frequency );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Frequency error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Frequency error', My_Result );
                   {$EndIf}
                  End;
            End;
          else
            Begin
             { can do nothing }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the sound structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Pass along the result }
        Sound_Frequency := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound Pan.

    As previously defined.

***************************************)

    Function Sound_Pan( Sound: Pointer; Factor: LongInt ): Integer_Type;
      Const
        Title = 'Sound_Pan';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the pointer is valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Pan := Invalid_Pointer;
              Exit;
            End;
       { Check for valid sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Pan := Invalid_Structure;
              Exit;
            End;
       { Reserve the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Pan := My_Result;
              Exit;
            End;
       { Depending on the sound type...}
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set the pan }
              My_Result := Set_Pan( Sound_Pointer^.Data, Factor );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Pan error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Pan error', My_Result );
                   {$EndIf}
                  End;
            End;
          else
            Begin
             { Nothing to do }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the sound structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Return the result code }
        Sound_Pan := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get sound Information.

    As previously defined.

***************************************)

    Function Sound_Information( Sound: Pointer; Var Data: Sound_Information_Type ): Integer_Type;
      Const
        Title = 'Sound_Information';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
        My_Information: Data_3D_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify a valid pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Information := Invalid_Pointer;
              Exit;
            End;
       { Verify a valid structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Information := Invalid_Structure;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Information := My_Result;
              Exit;
            End;
       { Fill the return structure just in case }
        FillChar( Data, SizeOf( Data ), #0 );
       { Depending on the sound type ... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Get the information }
              My_Result := Get_Parameters( Sound_Pointer^.Data, My_Information );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Get_Parameters error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Get_Parameters error', My_Result );
                   {$EndIf}
                  End
                else
                  With My_Information do
                    Begin
                     { Fill the return structure with the information }
                      Data.Position.X := Position.X;
                      Data.Position.Y := Position.Y;
                      Data.Position.Z := Position.Z;
                      Data.Velocity.X := Velocity.X;
                      Data.Velocity.Y := Velocity.Y;
                      Data.Velocity.Z := Velocity.Z;
                      Data.Orientation.X := Orientation.X;
                      Data.Orientation.Y := Orientation.Y;
                      Data.Orientation.Z := Orientation.Z;
                      Data.Minimum_Distance := Minimum_Distance;
                      Data.Maximum_Distance := Maximum_Distance;
                      Data.Inside_Cone_Angle := Inside_Cone_Angle;
                      Data.Outside_Cone_Angle := Outside_Cone_Angle;
                      Case Mode of
                        DS3DMode_Normal:
                          Data.Mode := Normal;
                        DS3DMode_HeadRelative:
                          Data.Mode := Head_Relative;
                        DS3DMode_Disable:
                          Data.Mode := Disabled;
                      End; {case}
                    End;
            End;
          else
            Begin
             { Can't do anything }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the sound structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Pass out the result code }
        Sound_Information := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound cone angles.

    As previously defined.

***************************************)

    Function Sound_Cone_Angles( Sound: Pointer; InsideAngle, OutsideAngle: LongInt ): Integer_Type;
      Const
        Title = 'Sound_Cone_Angles';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Cone_Angles := Invalid_Pointer;
              Exit;
            End;
       { Verify the sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Cone_Angles := Invalid_Structure;
              Exit;
            End;
       { Reserve the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Cone_Angles := My_Result;
              Exit;
            End;
       { Depending on the sound type... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set the cone angles }
              My_Result := Set_Cone_Angles( Sound_Pointer^.Data, InsideAngle, OutsideAngle, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Cone_Angles error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Cone_Angles error', My_Result );
                   {$EndIf}
                  End;
            End;
          else
            Begin
             { Can do nothing }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the sound structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set result code }
        Sound_Cone_Angles := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound cone orientation.

    As previously defined.

***************************************)

    Function Sound_Cone_Orientation( Sound: Pointer; X, Y, Z: Single ): Integer_Type;
      Const
        Title = 'Sound_Cone_Orientation';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Cone_Orientation := Invalid_Pointer;
              Exit;
            End;
       { Check if pointer points to sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Cone_Orientation := Invalid_Structure;
              Exit;
            End;
       { Lock the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Cone_Orientation := My_Result;
              Exit;
            End;
       { Check the type of sound }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set the cone orientation }
              My_Result := Set_Cone_Orientation( Sound_Pointer^.Data, X, Y, Z, Set_Immediate );
             { If okay, then set the deferred flag if necessary }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Cone_Orientation error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Cone_Orientation error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Nothing to do }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Unlock the structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Return result code }
        Sound_Cone_Orientation := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound cone outside volume.

    As previously defined.

***************************************)

    Function Sound_Cone_Outside_Volume( Sound: Pointer; Volume: LongInt ): Integer_Type;
      Const
        Title = 'Sound_Cone_Outside_Volume';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the pointer is valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Cone_Outside_Volume := Invalid_Pointer;
              Exit;
            End;
       { Verify the structure is a sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Cone_Outside_Volume := Invalid_Structure;
              Exit;
            End;
       { Reserve the sound structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Cone_Outside_Volume := My_Result;
              Exit;
            End;
       { Depending on sound type... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set outside cone volume }
              My_Result := Set_Cone_Outside_Volume( Sound_Pointer^.Data, Volume, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Outside_Volume error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Outside_Volume error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Can't do anything }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Pass along error code }
        Sound_Cone_Outside_Volume := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound maximum distance.

    As previously defined.

***************************************)

    Function Sound_Maximum_Distance( Sound: Pointer; Distance: Single ): Integer_Type;
      Const
        Title = 'Sound_Maximum_Distance';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Maximum_Distance := Invalid_Pointer;
              Exit;
            End;
       { Verify the structure is a sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Maximum_Distance := Invalid_Structure;
              Exit;
            End;
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Maximum_Distance := My_Result;
              Exit;
            End;
       { Depending on the sound type ... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set the maximum distance }
              My_Result := Set_Maximum_Distance( Sound_Pointer^.Data, Distance, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Maximum_Distance error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Maximum_Distance error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Nothing to do }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { unlock the structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Sound_Maximum_Distance := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound minimum distance.

    As previously defined.

***************************************)

    Function Sound_Minimum_Distance( Sound: Pointer; Distance: Single ): Integer_Type;
      Const
        Title = 'Sound_Minimum_Distance';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify pointer is valid }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Minimum_Distance := Invalid_Pointer;
              Exit;
            End;
       { Verify we have a sound structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Minimum_Distance := Invalid_Structure;
              Exit;
            End;
       { Reserve the structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Minimum_Distance := My_Result;
              Exit;
            End;
       { Determine the sound type }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set minimum distance }
              My_Result := Set_Minimum_Distance( Sound_Pointer^.Data, Distance, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Minimum_Distance error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Minimum_Distance error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Nothing to do }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the sound structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Set result code }
        Sound_Minimum_Distance := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound position.

    As previously defined.

***************************************)

    Function Sound_Position( Sound: Pointer; X, Y, Z: Single ): Integer_Type;
      Const
        Title = 'Sound_Position';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify the pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Position := Invalid_Pointer;
              Exit;
            End;
       { Check the structure type }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Position := Invalid_Structure;
              Exit;
            End;
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Position := My_Result;
              Exit;
            End;
       { Depending on the sound type ... }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set position }
              My_Result := Set_Position( Sound_Pointer^.Data, X, Y, Z, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Position error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Nothing to do }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Return result }
        Sound_Position := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound velocity.

    As previously defined.

***************************************)

    Function Sound_Velocity( Sound: Pointer; X, Y, Z: Single ): Integer_Type;
      Const
        Title = 'Sound_Velocity';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_Velocity := Invalid_Pointer;
              Exit;
            End;
       { Check for valid structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_Velocity := Invalid_Structure;
              Exit;
            End;
       { Lock structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_Velocity := My_Result;
              Exit;
            End;
       { Determine the type }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set velocity }
              My_Result := Set_Velocity( Sound_Pointer^.Data, X, Y, Z, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Velocity error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_Velocity error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Not supported }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Unlock structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Pass back any error codes }
        Sound_Velocity := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set sound roll-off factor.

    As previously defined.

***************************************)

    Function Set_Sound_RollOff_Factor( Sound: Pointer; Factor: Single ): Integer_Type;
      Const
        Title = 'Set_Sound_RollOff_Factor';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Set_Sound_RollOff_Factor := Invalid_Pointer;
              Exit;
            End;
       { Check for valid structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Set_Sound_RollOff_Factor := Invalid_Structure;
              Exit;
            End;
       { Lock structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Sound_RollOff_Factor := My_Result;
              Exit;
            End;
       { Determine the type }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Set the rolloff factor }
              My_Result := Set_RollOffFactor( Sound_Pointer^.Data, Factor );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_RollOffFactor error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_RollOffFactor error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Not supported }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Unlock structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Return the error code }
        Set_Sound_RollOff_Factor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound 3-dimensional mode.

    As previously defined.

***************************************)

    Function Sound_3DMode( Sound: Pointer; Mode: Sound_Modes ): Integer_Type;
      Const
        Title = 'Sound_3DMode';
      Var
        Sound_Pointer: Sound_Pointer_Type absolute Sound;
        My_Result: Integer_Type;
        My_Mode: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid pointer }
        If Sound = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Sound_3DMode := Invalid_Pointer;
              Exit;
            End;
       { Check for valid structure }
        If Sound_Pointer^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Invalid structure', Invalid_Structure );
             {$EndIf}
              Sound_3DMode := Invalid_Structure;
              Exit;
            End;
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Sound_3DMode := My_Result;
              Exit;
            End;
       { Determine structure type }
        Case Sound_Pointer^.Flags of
          Wave:
            Begin
             { Choose the cooresponding parameter }
              Case Mode of
                Normal:
                  My_Mode := DS3DMode_Normal;
                Head_Relative:
                  My_Mode := DS3DMode_HeadRelative;
                Disabled:
                  My_Mode := DS3DMode_Disable;
                else
                  My_Mode := 0;
              End; {case}
             { Set the 3-dimensional mode }
              My_Result := Set_3DMode( Sound_Pointer^.Data, My_Mode, Set_Immediate );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_3DMode error' , My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'SoundSys.' + Title + ': Set_3DMode error', My_Result );
                   {$EndIf}
                  End
                else
                  If not Set_Immediate
                    then
                      Deferred := True;
            End;
          else
            Begin
             { Nothing to do }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': --- Type not supported' );
             {$EndIf}
            End;
        End; {Case}
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Sound_Pointer^.Sound_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Return an error code }
        Sound_3DMode := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set Medium.

    As previously defined.

***************************************)

    Function Set_Medium( New_Medium: Sound_Medium; Temperature: Integer ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Medium starting' );
       {$EndIf}
       { Depending on what the medium will be, set it }
        Case New_Medium of
          Sound_Air:
            My_Result := Set_Sound_Medium( Air, Temperature );
          Sound_Water:
            My_Result := Set_Sound_Medium( Water, Temperature );
          Sound_Space:
            My_Result := Set_Sound_Medium( Space, Temperature );
          else
            My_Result := Invalid_Parameter;
        End; {case}
       { Pass back the result code }
        Set_Medium := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Set_Medium finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Listener information.

    As previously defined.

***************************************)

    Function Listener_Information( Var Data: Listener_Information_Type ): Integer_Type;
      Const
        Title = 'Listener_Information';
      Var
        My_Result: Integer_Type;
        My_Information: Data_Listener_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        FillChar( Data, SizeOf( Data ), #0 );
        fillChar( My_Information, SizeOf( My_Information ), #0 );
       { Retreive the information }
        My_Result := Get_Listener_Parameters( My_Information );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Listener_Parameters error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ':  Get_Listener_Parameters error', My_Result );
             {$EndIf}
            End
          else
            With My_Information do
              Begin
               { Set the return information to what we've received }
                Data.Doppler_Factor := Doppler_Factor;
                Data.Distance_Factor := Distance_Factor;
                Data.Roll_Off_Factor := Roll_Off_Factor;
                Data.Sound_Velocity_In_Medium := Sound_Velocity_In_Medium;
                Data.Position.X := Position.X;
                Data.Position.Y := Position.Y;
                Data.Position.Z := Position.Z;
                Data.Velocity.X := Velocity.X;
                Data.Velocity.Y := Velocity.Y;
                Data.Velocity.Z := Velocity.Z;
                Data.Orientation_Top.X := Orientation_Top.X;
                Data.Orientation_Top.Y := Orientation_Top.Y;
                Data.Orientation_Top.Z := Orientation_Top.Z;
                Data.Orientation_Front.X := Orientation_Front.X;
                Data.Orientation_Front.Y := Orientation_Front.Y;
                Data.Orientation_Front.Z := Orientation_Front.Z;
                Data.Temperature := Temperature;
                Case Distance_Calculation of
                  Linear:
                    Data.Distance_Calculation := D_Linear;
                  Inverse:
                    Data.Distance_Calculation := D_Inverse;
                  Exponent:
                    Data.Distance_Calculation := D_Exponent;
                End; {case}
                Case Sound_Medium of
                  Air:
                    Data.Sound_Medium := Sound_Air;
                  Water:
                    Data.Sound_Medium := Sound_Water;
                  Space:
                    Data.Sound_Medium := Sound_Space;
                End; {case}
              End;
       { Return any error codes }
        Listener_Information := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set distance calculation method.

    As previously defined.

*************************************************)

    Function Set_Distance_Calculation_Method( Method: Distance_Calculation_Methods ): Integer_Type;
      Const
        Title = 'Set_Distance_Calculation_Method';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Depending on the method passed to us, set the calculation }
        Case Method of
          D_Linear:
            My_Result := Set_Listener_Distance_Calculation_Method( Linear );
          D_Inverse:
            My_Result := Set_Listener_Distance_Calculation_Method( Inverse );
          D_Exponent:
            My_Result := Set_Listener_Distance_Calculation_Method( Exponent );
          else
            My_Result := 0;
        End; {case}
       { Set the return code }
        Set_Distance_Calculation_Method := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Listener orientation.

    As previously defined.

***************************************)

    Function Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top: Single ): Integer_Type;
      Const
        Title = 'Listener_Orientation';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the listener orientation }
        My_Result := Set_Listener_Orientation( X_Front, Y_Front, Z_Front, X_Top, Y_Top, Z_Top, Set_Immediate );
       { If successful, set the deferred flag if necessary }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Listener_Orientation error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Set_Listener_Orientation error', My_Result );
             {$EndIf}
            End
          else
            If not Set_Immediate
              then
                Deferred := True;
       { Pass back any error codes }
        Listener_Orientation := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Listener position.

    As previously defined.

***************************************)

    Function Listener_Position( X, Y, Z: Single ): Integer_Type;
      Const
        Title = 'Listener_Position';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the listener position }
        My_Result := Set_Listener_Position( X, Y, Z, Set_Immediate );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Listener_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ':  Set_Listener_Position error', My_Result );
             {$EndIf}
            End
          else
            If not Set_Immediate
              then
                Deferred := True;
       { Return the error code }
        Listener_Position := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Listener velocity.

    As previously defined.

***************************************)

    Function Listener_Velocity( X, Y, Z: Single ): Integer_Type;
      Const
        Title = 'Listener_Velocity';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the listener velocity }
        My_Result := Set_Listener_Velocity( X, Y, Z, Set_Immediate );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Listener_Velocity error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ':  Set_Listener_Velocity error', My_Result );
             {$EndIf}
            End
          else
            If not Set_Immediate
              then
                Deferred := True;
       { Pass back the error codes }
        Listener_Velocity := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set Listener roll-off factor.

    As previously defined.

*************************************************)

    Function Set_Listener_RollOff_Factor( Factor: Single ): Integer_Type;
      Const
        Title = 'Set_Listener_RollOff_Factor';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the roll off factor }
        My_Result := Set_Listener_RollOffFactor( Factor, Set_Immediate );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Listener_RollOffFactor error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Set_Listener_RollOffFactor error', My_Result );
             {$EndIf}
            End
          else
            If not Set_Immediate
              then
                Deferred := True;
       { Return the error code }
        Set_Listener_RollOff_Factor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set distance factor.

    As previously defined.

***************************************)

    Function Set_Distance_Factor( Factor: Single ): Integer_Type;
      Const
        Title = 'Set_Distance_Factor';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the distance factor }
        My_Result := Set_Listener_Distance_Factor( Factor, Set_Immediate );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Listener_Distance_Factor error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Set_Listener_Distance_Factor error', My_Result );
             {$EndIf}
            End
          else
            If not Set_Immediate
              then
                Deferred := True;
       { Pass back any error code }
        Set_Distance_Factor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set doppler factor.

    As previously defined.

***************************************)

    Function Set_Doppler_Factor( Factor: Single ): Integer_Type;
      Const
        Title = 'Set_Doppler_Factor';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the doppler factor }
        My_Result := Set_Listener_Doppler_Factor( Factor, Set_Immediate );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Listener_Doppler_Factor error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Set_Listener_Doppler_Factor error', My_Result );
             {$EndIf}
            End
          else
            If not Set_Immediate
              then
                Deferred := True;
       { Return the result code }
        Set_Doppler_Factor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure is placed in the exit
    queue to replace the old interrupts
    or stop the thread if something goes
    wrong.  That way, the interrupt will
    be kept current and the system will
    not crash or hang.

***************************************)

    Procedure Exit_Procedure;
     {$IfNDef MSDOS}
      Far;
     {$EndIf}
      Const
        Title = 'Exit_Procedure';
      Var
        My_Result,
        Thread_Result: Integer_Type;
      Begin
       { Restore previous exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'SoundSys.' + Title + ' starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       { Signal thread to end }
        My_Result := Post_Signal_Semaphore( Stop_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
             End;
       { Release thread so that it can process the stop signal }
        My_Result := Post_Signal_Semaphore( Go_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Post_Signal_Semaphore error', My_Result );
             {$EndIf}
             End;

       {$IfNDef MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Starting wait...' );
       {$EndIf} {Trace}
       { Wait until the thread has finished }
        My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': Wait_Thread_Done error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': finished thread, freeing semaphores' );
       {$EndIf} {Trace}
       {$EndIf} {MSDOS}

       { Decommision the signal samaphores }
        My_Result := End_Signal_Semaphore( Stop_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': End_Signal_Semaphore error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Go_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': End_Signal_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Decommission the package variable }
        My_Result := End_Mutex_Semaphore( Package.Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.' + Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
        Package.Data := Nil;

       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'SoundSys.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    Initialize the semaphores.
    Start the playing thread.
    Replace the exit procedure.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize the package variable }
        Package.Data := Nil;
        Package.Looping := False;
       { Start the semaphores }
        My_Result := Start_Mutex_Semaphore( Package.Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error' , My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'SoundSys.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       { Start the signal semaphores }
        My_Result := Start_Signal_Semaphore( Go_Thread, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore error' , My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'SoundSys.Initialize: Start_Signal_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( Stop_Thread, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore error' , My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'SoundSys.Initialize: Start_Signal_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;

       {$IfDef MSDOS}
        My_Result := 0;
       {$Else}
       { Start the playing thread }
        My_Result := Spawn_Thread( Thread_Handle,
                                  {$IfDef FreePascal}
                                   @Sound_Thread,
                                  {$Else}
                                   Sound_Thread,
                                  {$EndIf}
                                   @Package, Commit_Entire_Stack, Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Spawn_Thread error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'SoundSys.Initialize: Spawn_Thread error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Give the thread a higher priority to reduce latency }
        My_Result := Change_Thread_Priority( Thread_Handle, High, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Change_Thread_Priority error', My_Result );
             {$EndIf}
             {$IfnDef CPU64}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundSys.Initialize: Change_Thread_Priority error', My_Result );
             {$EndIf}
             {$EndIf} {CPU64}
            End;
       {$EndIf} {MSDOS}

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
    Initialize the variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'SoundSys starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'SoundSys.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'SoundSys started' );
   {$EndIf}
  End.


