(*****************************************************************************

  Note Core
    Version 1.02

  This Unit is a front end unit for programming and controlling the AdLib
    (R) compatable sound card.

  Now it works?
    I'm not even going to begin to explain how the sound card is supposed
      to be set up, besides I don't really know myself what all the values
      can do.  I just created an easy to use front end system for
      programming the sound card to do both simple and complex sounds.
    I suggest that you try modifying each value until you find the tone
      and quality that you're looking for.
    This sound system attempts to be as complete as possible, therefore if
      the sound card is unavailable, the speaker will take on the job of the
      first voice.  In that case, the other voices will remain silent.

  Note:
    The programming of a sound card can be a very exacting and confusing
      matter.  I've tried to make it easy, but please forgive me if you
      still find it difficult.  On the other hand, if you find this unit
      too limiting, please forgive me again as I have tried to make it
      easier to work with.

  Features:
    Specially coded to work with TP compiler versions 4.0 and later.
    Automatic detection of the sound card at startup.
    Alternate use of the computer speaker if the sound card is unavailable.
    Default sound values to ease sound setup and execution.
    Code to automatically set up the system.
    Seperate procedures and functions for each feature make it much easier
      to use and understand.
    Code to automatically shut down the sound system when exiting.
    Allocates space on the heap for the voice data instead of using up more
      of the data segment.
    Thread safe on a unit level.

  Limitations:
    Currently, uses only the minimum sound card features; AdLib features.
    Linux versions aren't consistant, so

  Versions
    1.00 - The original version.
    1.0a - Eliminated the Port I/O error checking for OS/2 to prevent the
           unit from crashing in background applications which would freeze
           up the system.
    1.0b - Added the time parameter to the Start_Voice routine so that the
           OS/2 version can use the speaker as it ignores direct port
           control.
    1.0c - Updated code for use with Windows and other enhancements.
    1.0d - Changed name to avoid confliction.
    1.0e - Updated code to fix elusive Multi-thread memory allocation
           problem.
    1.0f - Updated code to support Linux.
    1.0g - Small code improvements.
    1.0f - Changed many procedures to functions.
    1.01 - Updated code for tracing.
    1.02 - Minor updates.

  Authors:
    Paul Renaud - 2016-2021, 1995-1996.

  Compilers:
    Turbo Pascal (R) versions 6.0+
    Speed Pascal/2 version 1.5
    Virtual Pascal versions 2+
    Free Pascal versions 2+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(Untested), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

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

Unit NoteCore;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$IfNDef Ver40}
     {$O-}  { Don't even think about overlaying this unit! }
    {$EndIf} {ver40}
   {$EndIf} {TP}

    Uses
      MiscBase;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { These two values define the minimum and maximum defined voices. }
      Low_Voice = 1;
      High_Voice = 9;

     { These are the wave-forms available when Use_Different_WaveForms is true. }
      WaveForm_1 = 0;
      WaveForm_2 = 1;
      WaveForm_3 = 2;
      WaveForm_4 = 3;

    Type
     { These types are defined to allow more defined input into some of the
       sound system's registers. }
      Voice_Range = Low_Voice..High_Voice;
      Octave_Range = 0 .. 8;
      Switch_Type = ( S_High, S_Low );
      FeedBack_Modes = ( Modulate_Operator2, Allow_Seperate );

(***************************************

  These are the standard note
  frequencies within an octave which the
  sound system understands.

    Note that an "s" denotes a sharp
    note.

***************************************)

    Type
      Notes = ( C_s, D, D_s, E, F, F_s, G, G_s, A, A_s, B, C );

(***************************************

    When set to true and activated by
    Set_Up_System, this switch allows
    the using of one of the four defined
    waveforms.

***************************************)

    Const
      Use_Different_WaveForms: Boolean = False;

(***************************************

    When set to true and activated by
    Set_Up_System, this flag adds a
    rhythm section and reduces the
    voices to 6 instead of 9.

    Note that the last three voices must
         be turned off for the rhythm
         section to work.

***************************************)

      Use_Rhythm: Boolean = False;

(***************************************

  When Use_Rhythm is set to true and
  activated by Set_Up_System, these
  flags add the cooresponding
  instruments to the rhythm section.

***************************************)

      Cymbal: Boolean = False;
      Tom_Tom: Boolean = False;
      High_Hat: Boolean = False;
      Base_Drum: Boolean = False;
      Snare_Drum: Boolean = False;

(***************************************

    When activated by Set_Up_System,
    this switch alters the sound
    modulation depth.

      High is about 4.8dB
      Low is about 1.0dB

***************************************)

      Amplitude_Modulation_Depth: Switch_Type = S_Low;

(***************************************

    When activated by Set_Up_System,
    this switch alters the vibrato
    depth.

      High is about 14 cent
      Low is about 7 cent

***************************************)

      Vibrato_Depth: Switch_Type = S_Low;

(***************************************

  Function:  Set up system.

    This function sets up centain global
    values of the sound card.  See above
    information.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Up_System: Integer_Type;

(***************************************

  Function:  Sound Card.

    This function returns true if the
    system is using a sound card. If
    it's false, it's using the internal
    speaker.

***************************************)

    Function Sound_Card: Boolean;

(***************************************

  Function:  Scale voice carrier.

    This Function allows you to activate
    or deactivate the voice carrier
    scale function for the given voice.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Scale_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Scale voice modulator.

    This function allows you to activate
    or deactivate the voice modulator
    scale function for the given voice.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Scale_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Verbrato voice carrier.

    This function allows you to activate
    or deactivate the voice carrier
    verbrato function for the given
    voice.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Verbrato_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Verbrato voice modulator.

    This function allows you to activate
    or deactivate the voice modulator
    verbrato function for the given
    voice.  It returns zero if success-
    ful, otherwise an erro code.

***************************************)

    Function Verbrato_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Substain voice carrier.

    This function allows you to activate
    or deactivate the voice carrier
    substain function for the given
    voice. It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Substain_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Substain voice modulator.

    This function allows you to activate
    or deactivate the voice modulator
    substain function for the given
    voice.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Substain_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Amplitude voice carrier.

    This function allows you to activate
    or deactivate the voice carrier
    amplitude function for the given
    voice. It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Amplitude_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Amplitude voice modulator.

    This function allows you to activate
    or deactivate the voice modulator
    amplitude function for the given
    voice.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Amplitude_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;

(***************************************

  Function:  Set carrier waveform.

    This function allows you to alter
    the carrier waveform to one of the
    predefined forms.  This only works
    if Use_Different_WaveForms is
    activated.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Carrier_Waveform( Voice: Voice_Range; WaveForm: Byte ): Integer_Type;

(***************************************

  Function:  Set modulator waveform.

    This function allows you to alter
    the modulator waveform to one of the
    predefined forms.  This only works
    if Use_Different_WaveForms is
    activated.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Modulator_Waveform( Voice: Voice_Range; WaveForm: Byte ): Integer_Type;

(*************************************************

  Function:  Set carrier harmonic.

    This function allows you to set the carrier
    harmonic to vary.  Values are defined as
    follows...
      0 - one octave below
      1 - at the voice's specified frequency
      2 - one octave above
      3 - an octave and a fifth above
      4 - two octaves above
      5 - two octaves and a major third above
      6 - two octaves and a fifth above
      7 - two octaves and a minor seventh above
      8 - three octaves above
      9 - three octaves and a major second above
      10 - three octaves and a major third above
      11 - three octaves and a forth above
      12 - three octaves and a fifth above
      13 - three octaves and a sixth above
      14 - three octaves and a major seventh above
      15 - three octaves and a major eight above

    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Set_Carrier_Harmonic( Voice: Voice_Range; Harmonic: Byte ): Integer_Type;

(*************************************************

  Function:  Set modulator harmonic.

    This function allows you to set the modulator
    harmonic to vary.  Values are defined as
    follows...
      0 - one octave below
      1 - at the voice's specified frequency
      2 - one octave above
      3 - an octave and a fifth above
      4 - two octaves above
      5 - two octaves and a major third above
      6 - two octaves and a fifth above
      7 - two octaves and a minor seventh above
      8 - three octaves above
      9 - three octaves and a major second above
      10 - three octaves and a major third above
      11 - three octaves and a forth above
      12 - three octaves and a fifth above
      13 - three octaves and a sixth above
      14 - three octaves and a major seventh above
      15 - three octaves and a major eight above

    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Set_Modulator_Harmonic( Voice: Voice_Range; Harmonic: Byte ): Integer_Type;

(***************************************

  Function:  Set carrier level.

    This function allows you to set the
    carrier's sound level.  Possible
    values are from 0 to 63, each
    representing an incremtn of 0.75 dB.
    Note that 27 is barely audible.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Carrier_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;

(***************************************

  Function:  Set Modulator level.

    This function allows you to set the
    modulator's sound level.  Possible
    values are from 0 to 63, each
    representing an incremtn of 0.75 dB.
    Note that 27 is barely audible.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Set_Modulator_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;

(***************************************

  Function:  Set carrier scaling level.

    This function allows you to set the
    carrier's scaling level.  The level
    can range from 0 to 3.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Carrier_Scaling_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;

(*************************************************

  Function:  Set modulator scaling level.

    This function allows you to set the
    modulator's scaling level.  The level can
    range from 0 to 3.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Set_Modulator_Scaling_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;

(***************************************

  Function:  Set carrier attack rate.

    This function allows you to set the
    carrier's attack rate.  The rate can
    range from 0 which is slow to 15
    which is much faster.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Carrier_Attack_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;

(***************************************

  Function:  Set modulator attack rate.

    This function allows you to set the
    modulator's attack rate.  The rate
    can range from 0 which is slow to 15
    which is much faster.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Modulator_Attack_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;

(***************************************

  Function:  Set carrier decay rate.

    This function allows you to set the
    carrier's decay rate.  The rate can
    range from 0 which is slow to 15
    which is much faster.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Carrier_Decay_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;

(***************************************

  Function:  Set modulator decay rate.

    This functions allows you to set the
    modulator's decay rate.  The rate
    can range from 0 which is slow to 15
    which is much faster.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Modulator_Decay_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;

(***************************************

  Function:  Set carrier sustain level.

    This function allows you to set the
    carrier's sustain level.  The level
    can range from 0 which is soft to 15
    which is loud.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Carrier_Sustain_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;

(*************************************************

  Function:  Set modulator sustain level.

    This function allows you to set the
    modulator's sustain level.  The level can
    range from 0 which is soft to 15 which is
    loud.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Set_Modulator_Sustain_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;

(***************************************

  Function:  Set carrier release rate.

    This function allows you to set the
    carrier's release rate.  The rate
    can range from 0 which is slow to 15
    which is fast.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Carrier_Release_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;

(***************************************

  Function:  Set modulator release rate.

    This function allows you to set the
    modulator's release rate.  The rate
    can range from 0 which is slow to 15
    which is fast.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Set_Modulator_Release_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;

(***************************************

  Function:  Set feedback strength.

    This function allows you to set the
    voice's feedback strength level.
    The level can range from 0 which is
    none, 1 which is the least to 7
    which is the most.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Set_FeedBack_Strength( Voice: Voice_Range; Level: Byte ): Integer_Type;

(***************************************

  Function:  Set feedback mode.

    This function allows you to set the
    voice's feedback mode.  The mode can
    have one of two settings.
      Modulate_Operator2 -
          Lets operator 1 modulate
          operator 2. ( Operator 2 only
          produces sound )
      Allow_Seperate -
          Lets both operators produce
          sound directly and seperately.

    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Set_FeedBack_Mode( Voice: Voice_Range; Mode: FeedBack_Modes ): Integer_Type;

(***************************************

  Procedure:  Start voice.

    This procedure sets up the voice
    octave and frequency and starts the
    tone.  The previous tone is silenced
    and the new tone begins.

***************************************)

    Var
      Start_Voice: Procedure( Voice: Voice_Range; Note: Notes; Octave: Octave_Range );

(***************************************

  Procedure:  Stop voice.

    This procedure stops the given voice
    from playing.

***************************************)

      Stop_Voice: Procedure( Voice: Voice_Range );

(***************************************

  Procedure:  Stop all voices.

    This Procedure silences all the
    sound system voices.

***************************************)

    Procedure Stop_All_Voices;

(***************************************

  Procedure:  Time delay.

    This procedure is called to delay
    the program from executing for the
    specified time period.  Time is a
    value representing approximately
    1/18.2 of a second.

***************************************)

    Procedure Time_Delay( Time: Word );

(***************************************

  Function:  Start voice time.

    This function sets up the voice
    octave and frequency and starts the
    tone.  The previous tone is silenced
    and the new tone begins.  Time is
    ignored if it's zero, otherwise the
    system delays for that length of
    time.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Start_Voice_Time( Voice: Voice_Range; Note: Notes; Octave: Octave_Range; Time: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { Define as TestSpeaker to override the sound card detection for debugging. }
    {$UnDef TestSpeaker}
    {$Define noTestSpeaker}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { Turn off trace for DOS, or the system will freeze up }
    {$IfDef MSDOS}
     {$UnDef Trace}
    {$EndIf}

   { This switch generates ALSA code for Linux }
    {$Undef ALSA}
    {$Define ALSA}

   { This switch generates OSS code for Linux }
    {$UnDef OSS}
    {$Define OSS}

   { Can't have both ALSA and OSS so... }
    {$IfDef Linux}
     {$IfDef ALSA}
      {$UnDef OSS}
     {$EndIf} {ALSA}
    {$Else}
     {$UnDef OSS}
     {$UnDef ALSA}
    {$EndIf} {Lnx}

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
     {$Else}
      PPTCrt,
     {$EndIf} {DOS}
     {$IfDef Linux}
     {$IfDef VirtualPascal}
      Linux,
     {$Else}
     {$IfDef FreePascal}
      Linux,
      BaseUnix,
     {$Else}
      LinuxAPI,
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$IfDef OSS}
      dm,
      SoundCard,
     {$EndIf} {OSS}
     {$IfDef ALSA}
      aSoundLib,
     {$EndIf} {ALSA}
     {$EndIf} {Lnx}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      PortIO,  { Used to give OS/2 program access to IO ports }
      MMIO,
     {$EndIf}
     {$IfDef VirtualPascal}
      OS2MM,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      MMIO,
      MMBase,
     {$EndIf} {FP}
     {$EndIf} {OS/2}
      MemLock,
      Semaphor,
      StrngUtl;

    Const
     { Defines the largest word value }
      Maximum_Word = 65535;

     { This defines the voice channel to which the speaker defaults. }
      Speaker_Voice = 1;

     { This is set by the program to true if a sound card was detected and is available. }
      Sound_Card_Available: Boolean = False;

     { The system speaker ports }
      System_Speaker_Frequency_Port = $42;
      System_Speaker_Prepare_Port = $43;
      System_Speaker_Control_Port = $61;

     { The AdLib sound card ports }
      CMS_Music_Voice_Register_Address_Port_1_12 = $388;
      CMS_Music_Voice_Register_Data_1_12 = $389;

     { This array holds all the default frequencies for the sound card }
      Card_Frequencies: Array[ C_s .. C ] of Word =
        ( $16B, $181, $198, $1B0, $1CA, $1E5, $202, $220, $241, $263, $287, $2AE );

     { This array holds all the default frequencies for the speaker system }
      Speaker_Frequencies: packed Array[ Octave_Range, Notes ] of Word =
        ( ( 17, 18, 19, 21, 22, 23, 25, 26, 28, 29, 31, 33 ),
          ( 35, 37, 39, 41, 44, 46, 49, 52, 55, 58, 62, 65 ),
          ( 69, 73, 78, 82, 87, 93, 98, 104, 110, 117, 123, 131 ),
          ( 139, 147, 156, 165, 175, 185, 196, 208, 220, 233, 247, 262 ),
          ( 277, 294, 311, 330, 349, 370, 392, 415, 440, 466, 494, 523 ),
          ( 554, 587, 622, 659, 698, 740, 784, 831, 880, 932, 988, 1047 ),
          ( 1109, 1175, 1245, 1329, 1397, 1480, 1568, 1661, 1760, 1865, 1976, 2093 ),
          ( 2217, 2349, 2489, 2637, 2794, 2960, 3136, 3322, 3520, 3729, 3951, 4186 ),
          ( Maximum_Word, Maximum_Word, Maximum_Word, Maximum_Word, Maximum_Word, Maximum_Word,
            Maximum_Word, Maximum_Word, Maximum_Word, Maximum_Word, Maximum_Word, Maximum_Word ) );

     {$IfDef OSS}
     { This defines the name of the synthesizer driver }
      Synthesizer_Name1 = '/dev/sequencer' + #0;
      Synthesizer_Name2 = '/dev/snd/seq' + #0;

     { Traditional names }
      DM_FM = '/dev/dmfm0' + #0;
      DM_Midi = '/dev/dmmidi0' + #0;

     {$IfDef VirtualPascal}
     { This was excluded in the VP system unit }
      O_NonBlock = O_NDelay;
     {$EndIf} {VP}
      OPL2 = 0;
      OPL3 = 1;
     {$EndIf} {OSS}

     {$IfDef ALSA}
      ALSA_Name = 'ALSA Sequencer';
      Invalid_Handle = 38486566;
     {$EndIf}

    Type
     { This defines all the information necessary to control a single voice. }
      Voice_Data_Type = packed Record
                          Carrier_WaveForm,
                          Harmonic_Carrier,
                          FeedBack_Strength,
                          Decay_Rate_Carrier,
                          Modulator_WaveForm,
                          Harmonic_Modulator,
                          Attack_Rate_Carrier,
                          Total_Level_Carrier,
                          Release_Rate_Carrier,
                          Decay_Rate_Modulator,
                          Attack_Rate_Modulator,
                          Total_Level_Modulator,
                          Scaling_Level_Carrier,
                          Sustain_Level_Carrier,
                          Release_Rate_Modulator,
                          Sustain_Level_Modulator,
                          Scaling_Level_Modulator: Byte;
                          FeedBack_Mode: FeedBack_Modes;
                          Scale_Carrier,
                          Scale_Modulator,
                          Verbrato_Carrier,
                          Substain_Carrier,
                          Verbrato_Modulator,
                          Substain_Modulator,
                          Amplitude_Modulation_Carrier,
                          Amplitude_Modulation_Modulator: Boolean;
                        End;

     { This defines an array for all the voices }
      Voice_Data_Array_Type = packed Array[ Voice_Range ] of Voice_Data_Type;

    Var
     { This interrupt points to the old exit procedure. }
      Old_Exit_Procedure: Pointer;

     { This holds the synthesizer file handle }
     {$IfDef Linux}
     {$IfDef ALSA}
      Port_Handles: Array[ Voice_Range ] of LongInt;
      Synthesizer_Handle: PSnd_Seq_T;
     {$EndIf} {ALSA}
     {$IfDef OSS}
      Synthesizer_Handle: LongInt;
     {$EndIf} {OSS}
     {$EndIf} {Lnx}

     {$IfDef Trace}
     { Defines a trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     {$IfNDef MSDOS}
     { Defines a semaphore for the unit }
      Unit_Semaphore: Semaphore_Type;
     {$EndIf}

     { Holds the data for each particular voice. }
      Data: ^Voice_Data_Array_Type;

{----------------------------------------------------------------------------}
{$F+} { Please do not remove this switch or the following routines will not work! }
{----------------------------------------------------------------------------}

(***************************************

  Function:  Read the status register.

    This function returns the value of
    the sound card's status register.

***************************************)

    Function Read_The_Status_Register: Byte;
      Const
        Title = 'Read_The_Status_Register';
      Var
        Data: Byte;
       {$IfDef OS2}
        Okay: Boolean;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Linux}
        Data := 0;
       {$EndIf}
       {$IfDef MSDOS}
        Data := Port[ CMS_Music_Voice_Register_Address_Port_1_12 ];
       {$EndIf}
       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Okay := ReadBytePort( CMS_Music_Voice_Register_Address_Port_1_12, Data );
       {$Else}
        Data := 0;
       {$EndIf} {SP}
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Data := 0;
       {$EndIf}
        Read_The_Status_Register := Data;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with', Data );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Write byte to sound card register.

    The sound card has many dozens of registers,
    each addressable through a pair of special
    ports.  This procedure will call up the
    special register through the port and write a
    byte value to it.

*************************************************)

    Procedure Write_Byte_To_Sound_Card_Register( Register, Data: Byte );
      Const
        Title = 'Write_Byte_To_Sound_Card_Register';
      Var
        Status,
        Indexer: Byte;
       {$IfDef OS2}
        Okay: Boolean;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Port[ CMS_Music_Voice_Register_Address_Port_1_12 ] := Register;
       {$EndIf}
       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Okay := WriteBytePort( CMS_Music_Voice_Register_Address_Port_1_12, Register );
       {$Else}
        Okay := False;
       {$EndIf} {SP}
       {$EndIf} {OS/2}
       { Waiting delay according to the documentation }
        For Indexer := 1 to 6 do
          Begin
           {$IfDef MSDOS}
            Status := Port[ CMS_Music_Voice_Register_Address_Port_1_12 ];
           {$EndIf}
           {$IfDef OS2}
           {$IfDef SpeedPascal}
            Okay := ReadBytePort( CMS_Music_Voice_Register_Address_Port_1_12, Status );
           {$Else}
            Okay := False;
           {$EndIf} {SP}
           {$EndIf} {OS/2}
          End;
       {$IfDef MSDOS}
        Port[ CMS_Music_Voice_Register_Data_1_12 ] := Data;
       {$EndIf}
       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Okay := WriteBytePort( CMS_Music_Voice_Register_Address_Port_1_12, Data );
       {$Else}
        Okay := False;
       {$EndIf} {SP}
       {$EndIf} {OS/2}
       { Post delay according to the documentation }
        For Indexer := 1 to 35 do
          Begin
           {$IfDef MSDOS}
            Status := Port[ CMS_Music_Voice_Register_Address_Port_1_12 ];
           {$EndIf}
           {$IfDef OS2}
           {$IfDef SpeedPascal}
            Okay := ReadBytePort( CMS_Music_Voice_Register_Address_Port_1_12, Status );
           {$Else}
            Okay := False;
           {$EndIf} {SP}
           {$EndIf} {OS/2}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Stop sound.

    This procedure turns off the
    computer's internal speaker sound
    system.

***************************************)

    Procedure Stop_Sound;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Value: Byte;
       {$IfDef OS2}
        Okay: Boolean;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Sound starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Value := Port[ System_Speaker_Control_Port ];
        Port[ System_Speaker_Control_Port ] := ( Value and $FC );
       {$EndIf}
       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Okay := ReadBytePort( System_Speaker_Control_Port, Value );
        If Okay
          then
            Okay := WriteBytePort( System_Speaker_Control_Port, ( Value and $FC ) );
       {$Else}
        Okay := False;
       {$EndIf} {SP}
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Sound finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set sound frequency.

    This procedure sets the computer's
    internal speaker sound system to the
    specified frequency.

***************************************)

    Procedure Set_Sound_Frequency( Frequency: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Set_Sound_Frequency';
      Var
        Count: LongInt;
       {$IfDef OS2}
        Okay: Boolean;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Frequency = 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ':  Error - Invalid frequency of zero' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'NoteCore.' + Title + ': Frequency is zero', 5 );
             {$EndIf}
             {$IfNDef Ver40}
              RunError( Unavailable )
             {$Else}
              Halt( Unavailable )
             {$EndIf} {Ver40}
            End
          else
            Count := ( 1193180 div Frequency );
       {$IfDef MSDOS}
        Port[ System_Speaker_Prepare_Port ] := $B6;
        Port[ System_Speaker_Frequency_Port ] := Lo( Count );
        Port[ System_Speaker_Frequency_Port ] := Hi( Count );
       {$EndIf}
       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Okay := WriteBytePort( System_Speaker_Prepare_Port, $B6 );
        If Okay
          then
            Okay := WriteBytePort( System_Speaker_Frequency_Port, Lo( Count ) );
        If Okay
          then
            Okay := WriteBytePort( System_Speaker_Frequency_Port, Hi( Count ) );
       {$Else}
        Okay := False;
       {$EndIf} {SP}
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start sound.

    This procedure starts the computer's
    internal speaker sound system to
    produce a tone.

***************************************)

    Procedure Start_Sound;
      Var
        Value: Byte;
       {$IfDef OS2}
        Okay: Boolean;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Sound starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Value := Port[ System_Speaker_Control_Port ];
        Port[ System_Speaker_Control_Port ] := ( Value or $3 );
       {$EndIf}
       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Okay := ReadBytePort( System_Speaker_Control_Port, Value );
        If Okay
          then
            Okay := WriteBytePort( System_Speaker_Control_Port, ( Value or $3 ) );
       {$Else}
        Okay := False;
       {$EndIf} {SP}
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Sound finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map modulator's registers.

    This function maps the modulator's
    registers according to the value of
    voice.

***************************************)

    Function Map_Modulator( Voice: Byte ): Byte;
      Const
        Title = 'Map_Modulator';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Voice of
          1:
            Map_Modulator := $0;
          2:
            Map_Modulator := $1;
          3:
            Map_Modulator := $2;
          4:
            Map_Modulator := $8;
          5:
            Map_Modulator := $9;
          6:
            Map_Modulator := $A;
          7:
            Map_Modulator := $10;
          8:
            Map_Modulator := $11;
          9:
            Map_Modulator := $12;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': halting, voice is ', Voice );
             {$EndIf}
              Map_Modulator := 0;
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'NoteCore.' + Title + ': Invalid voice', Voice );
             {$EndIf}
              Halt( Out_Of_Range );
            End;
        End; {Case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map carrier's registers.

    This function maps the carrier's
    registers according the the value
    of voice.

***************************************)

    Function Map_Carrier( Voice: Byte ): Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Carrier starting' );
       {$EndIf}
        Case Voice of
          1:
            Map_Carrier := $3;
          2:
            Map_Carrier := $4;
          3:
            Map_Carrier := $5;
          4:
            Map_Carrier := $B;
          5:
            Map_Carrier := $C;
          6:
            Map_Carrier := $D;
          7:
            Map_Carrier := $13;
          8:
            Map_Carrier := $14;
          9:
            Map_Carrier := $15;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Map_Carrier: halting, voice is ', Voice );
             {$EndIf}
              Map_Carrier := 0;
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'NoteCore.Map_Carrier: Invalid Voice', Voice );
             {$EndIf}
              Halt( Out_Of_Range );
            End;
        End; {Case}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Carrier finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map frequency.

    This function maps a few certain
    registers which don't follow the
    other convention.

***************************************)

    Function Map_Frequency( Voice: Voice_Range ): Byte;
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Map_Frequency starting with', Voice );
       {$EndIf}
       {$IfDef FreePascal}
        Hold := Voice;
        Hold := Pred( Hold );
        Map_Frequency := Hold;
       {$Else}
       { For some weird reason FreePascal generates a range check error on 64 bit Linux }
        Hold := Pred( Voice );
        Map_Frequency := Hold;
       {$EndIf} {FP}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Map_Frequency finished with', Hold );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set frequency multiple.

    This function sets the sound card
    register of that controls the
    frequency modulation.

***************************************)

    Procedure Set_Frequency_Multiple( Where: Byte; Amplitude_Modulation, Verbrato,
                                      Substain, Scale: Boolean; Harmonic: Byte );
      Const
        Title = 'Set_Frequency_Multiple';
      Var
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Value := 0;
        If Amplitude_Modulation
          then
            Value := ( Value or $80 );
        If Verbrato
          then
            Value := ( Value or $40 );
        If Substain
          then
            Value := ( Value or $20 );
        If Scale
          then
            Value := ( Value or $10 );
        Write_Byte_To_Sound_Card_Register( ( $20 + Where ), ( Value or ( Harmonic and $F ) ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set scaling level.

    This procedure sets the sound card
    register that controls the scaling
    and total levels.

***************************************)

    Procedure Set_Scaling_Level( Where, Scaling_Level, Total_Level: Byte );
      Const
        Title = 'Set_Scaling_Level';
      Var
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Scaling_Level of
          0:
            Value := $0;
          1:
            Value := $8;
          2:
            Value := $4;
          3:
            Value := $C;
          else
            Value := $FF
        End; {Case}
        Write_Byte_To_Sound_Card_Register( ( $40 + Where ), ( Value or ( ( not Total_Level ) and $3F ) ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set attack delay.

    This procedure set the sound card
    register that controls the attack
    rate and the decay rate.

***************************************)

    Procedure Set_Attack_Delay( Where, Attack_Rate, Decay_Rate: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Set_Attack_Delay';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Write_Byte_To_Sound_Card_Register( ( $60 + Where ), ( ( Attack_Rate shl 4 ) or ( Decay_Rate and $F ) ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set sustain release.

    This procedure sets the sound card
    registers that control the sustain
    level and the release rate.

***************************************)

    Procedure Set_Sustain_Release( Where, Sustain_Level, Release_Rate: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Set_Sustain_Release';
      Var
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Value := Byte( ( not Sustain_Level ) shl 4 );
        Write_Byte_To_Sound_Card_Register( ( $80 + Where ), ( Value or ( Release_Rate and $F ) ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set waveform.

    This procedure sets the sound card
    registers that control the waveform.

***************************************)

    Procedure Set_Waveform( Where, Value: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Waveform starting' );
       {$EndIf}
        Write_Byte_To_Sound_Card_Register( ( $E0 + Where ), Value );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Waveform finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set up feedback.

    This function sets up the voice
    feedback values for the global
    system.

***************************************)

    Function Set_Up_Feedback( Voice: Byte ): Byte;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Up_Feedback starting' );
       {$EndIf}
        With Data^[ Voice ] do
          Begin
            Value := ( ( FeedBack_Strength and $07 ) shl 1 );
            Case FeedBack_Mode of
              Modulate_Operator2:
                Set_Up_Feedback := ( Value and $0E );
              Allow_Seperate:
                Set_Up_Feedback := ( Value or $1 );
              else
                Set_Up_Feedback := 0;
            End; {Case}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Up_Feedback finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set up modulator registers.

    This procedure sets up all the
    modulator registers for a particular
    voice.

***************************************)

    Procedure Set_Up_Modulator_Registers( Voice: Voice_Range );
      Const
        Title = 'Set_Up_Modulator_Registers';
      Var
       {$IfDef OSS}
        Hold: DM_FM_Voice;
       {$EndIf}
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Map_Modulator( Voice );
        With Data^[ Voice ] do
          Begin
           {$IfDef Linux}
           {$IfDef ALSA}
{Unfinished}
           {$EndIf} {ALSA}
           {$IfDef OSS}
            Hold.Op := 0;
            Hold.Voice := Where;
            If Amplitude_Modulation_Modulator
              then
                Hold.Am := 1
              else
                Hold.Am := 0;
            If Verbrato_Modulator
              then
                Hold.Vibrato := 1
              else
                Hold.Vibrato := 0;
            If Substain_Modulator
              then
                Hold.Do_Sustain := 1
              else
                Hold.Do_Sustain := 0;
            If Scale_Modulator
              then
                Hold.Kbd_Scale := 1
              else
                Hold.Kbd_Scale := 0;
            Hold.Harmonic := Harmonic_Modulator;
            Hold.Scale_Level := Scaling_Level_Modulator;
            Hold.Volume := Total_Level_Modulator;
            Hold.Attack := Attack_Rate_Modulator;
            Hold.Decay := Decay_Rate_Modulator;
            Hold.Sustain := Sustain_Level_Modulator;
            Hold.Release := Release_Rate_Modulator;
            Hold.Feedback := 0;
            Hold.Left := 1;
            Hold.Right := 1;
            Hold.Waveform := Modulator_WaveForm;
            If Synthesizer_Handle <> 0
              then
                Begin
                 {$IfDef VirtualPascal}
                  My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Voice, @Hold );
                 {$Else}
                 {$IfDef FreePascal}
                  My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Voice, @Hold );
                 {$Else}
                  My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Set_Voice, @Hold );
                 {$EndIf} {FP}
                 {$EndIf} {VP}
                  If My_Result < 0
                    then
                      Begin
                       {$IfDef VirtualPascal}
                        My_Result := -My_Result;
                       {$Else}
                       {$IfDef FreePascal}
                        My_Result := FPGetErrNo;
                       {$Else}
                        My_Result := Get_Errno;
                       {$EndIf} {FP}
                       {$EndIf} {VP}
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': IOCtl( Set_Voice ) error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'NoteCore.' + Title + ': IOCtl( Set_Voice ) error', My_Result );
                       {$EndIf}
                      End;
                End;
           {$EndIf} {OSS}
           {$Else}
            Set_Frequency_Multiple( Where, Amplitude_Modulation_Modulator, Verbrato_Modulator,
                                    Substain_Modulator, Scale_Modulator, Harmonic_Modulator );
            Set_Scaling_Level( Where, Scaling_Level_Modulator, Total_Level_Modulator );
            Set_Attack_Delay( Where, Attack_Rate_Modulator, Decay_Rate_Modulator );
            Set_Sustain_Release( Where, Sustain_Level_Modulator, Release_Rate_Modulator );
            Set_Waveform( Where, Modulator_WaveForm );
           {$EndIf} {Lnx}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set up carrier registers.

    This procedure sets up all the
    carrier registers for a particular
    voice.

***************************************)

    Procedure Set_Up_Carrier_Registers( Voice: Voice_Range );
      Const
        Title = 'Set_Up_Carrier_Registers';
      Var
       {$IfDef OSS}
        Hold: DM_FM_Voice;
       {$EndIf}
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Map_Carrier( Voice );
        With Data^[ Voice ] do
          Begin
           {$IfDef Linux}
           {$IfDef ALSA}
{Unfinished}
           {$EndIf} {ALSA}
           {$IfDef OSS}
            Hold.Op := 1;
            Hold.Voice := Where;
            If Amplitude_Modulation_Modulator
              then
                Hold.Am := 1
              else
                Hold.Am := 0;
            If Verbrato_Modulator
              then
                Hold.Vibrato := 1
              else
                Hold.Vibrato := 0;
            If Substain_Modulator
              then
                Hold.Do_Sustain := 1
              else
                Hold.Do_Sustain := 0;
            If Scale_Modulator
              then
                Hold.Kbd_Scale := 1
              else
                Hold.Kbd_Scale := 0;
            Hold.Harmonic := Harmonic_Modulator;
            Hold.Scale_Level := Scaling_Level_Modulator;
            Hold.Volume := Total_Level_Modulator;
            Hold.Attack := Attack_Rate_Modulator;
            Hold.Decay := Decay_Rate_Modulator;
            Hold.Sustain := Sustain_Level_Modulator;
            Hold.Release := Release_Rate_Modulator;
            Hold.Feedback := 0;
            Hold.Left := 1;
            Hold.Right := 1;
            Hold.Waveform := Modulator_WaveForm;
            If Synthesizer_Handle <> 0
              then
                Begin
                 {$IfDef VirtualPascal}
                  My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Voice, @Hold );
                 {$Else}
                 {$IfDef FreePascal}
                  My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Voice, @Hold );
                 {$Else}
                  My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Set_Voice, @Hold );
                 {$EndIf} {FP}
                 {$EndIf} {VP}
                  If My_Result < 0
                    then
                      Begin
                       {$IfDef VirtualPascal}
                        My_Result := -My_Result;
                       {$Else}
                       {$IfDef FreePascal}
                        My_Result := FPGetErrNo;
                       {$Else}
                        My_Result := Get_Errno;
                       {$EndIf} {FP}
                       {$EndIf} {VP}
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': IOCtl( Set_Voice ) error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'NoteCore.' + Title + ': IOCtl( Set_Voice ) error', My_Result );
                       {$EndIf}
                      End;
                End;
           {$EndIf} {OSS}
           {$Else}
            Set_Frequency_Multiple( Where, Amplitude_Modulation_Carrier, Verbrato_Carrier,
                                    Substain_Carrier, Scale_Carrier, Harmonic_Carrier );
            Set_Scaling_Level( Where, Scaling_Level_Carrier, Total_Level_Carrier );
            Set_Attack_Delay( Where, Attack_Rate_Carrier, Decay_Rate_Carrier );
            Set_Sustain_Release( Where, Sustain_Level_Carrier, Release_Rate_Carrier );
            Set_Waveform( Where, Carrier_WaveForm );
           {$EndIf} {Lnx}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set up feedback registers.

    This procedure sets up the feedback
    registers for a particular voice.

***************************************)

    Procedure Set_Up_Feedback_Register( Voice: Voice_Range );
      Const
        Title = 'Set_Up_Feedback_Register';
      Var
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Map_Frequency( Voice );
        Write_Byte_To_Sound_Card_Register( ( $C0 + Where ), Set_Up_Feedback( Voice ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set up voice.

    This procedure sets all the possible
    values for a particular voice.

***************************************)

    Procedure Set_Up_Voice( Voice: Voice_Range );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Up_Voice starting' );
       {$EndIf}
        Set_Up_Modulator_Registers( Voice );
        Set_Up_Carrier_Registers( Voice );
        Set_Up_Feedback_Register( Voice );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Up_Voice finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start voice card.

    This procedure starts the sound for
    a particular voice on the sound
    card.

***************************************)

    Procedure Start_Voice_Card( Voice: Voice_Range; Note: Notes; Octave: Octave_Range ); Far;
      Const
        Title = 'Start_Voice_Card';
      Var
       {$IfDef OSS}
        Note_Data: DM_FM_Note;
       {$EndIf}
       {$IfDef ALSA}
        Event: Snd_Seq_Event_T;
       {$EndIf}
        My_Result: Integer_Type;
        Frequency: Word;
        Top,
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Frequency := Card_Frequencies[ Note ];
        Case Octave of
          0:
            Top := ( ( Hi( Frequency ) and $3 ) or $20 );
          1:
            Top := ( ( Hi( Frequency ) and $3 ) or $24 );
          2:
            Top := ( ( Hi( Frequency ) and $3 ) or $28 );
          3:
            Top := ( ( Hi( Frequency ) and $3 ) or $2C );
          4:
            Top := ( ( Hi( Frequency ) and $3 ) or $30 );
          5:
            Top := ( ( Hi( Frequency ) and $3 ) or $34 );
          6:
            Top := ( ( Hi( Frequency ) and $3 ) or $38 );
          7:
            Top := ( ( Hi( Frequency ) and $3 ) or $3C );
        End; {Case}
        Where := Map_Frequency( Voice );
       {$IfDef MSDOS}
       { Stop the voice }
        Write_Byte_To_Sound_Card_Register( $B0 + Where, $10 );
       { Set the voice frequency's LSB  to D# }
        Write_Byte_To_Sound_Card_Register( $A0 + Where, Lo( Frequency ) );
       { Turn the voice on; set the octave and freq MSB }
        Write_Byte_To_Sound_Card_Register( $B0 + Where, Top );
       {$Else}
       {$IfDef OS2}
{Unfinished}
        Sound( Frequency, 20 );
       {$Else}
       {$IfDef WindowsAll}
{Unfinished}
        Sound( Frequency, 20 );
       {$Else}
       {$IfDef Linux}
       {$IfDef ALSA}
        If Synthesizer_Handle <> Nil
          then
            Begin
              If Port_Handles[ Voice ] <> Invalid_Handle
                then
                  Begin
{$IfDef Trace}
TWriteLn( Trace_File, Title + '--- Starting output' );
{$EndIf}
                    Snd_Seq_Ev_Clear( Event );
                    Snd_Seq_Ev_Set_Source( Event, Port_Handles[ Voice ] );
                    Snd_Seq_Ev_Set_Subs( Event );
                    Snd_Seq_Ev_Set_Direct( Event );

Snd_Seq_Ev_Set_NoteOn( Event, Voice, Frequency, 10 );

{ ...}

                    My_Result := Snd_Seq_Event_Output( Synthesizer_Handle, @Event );
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Snd_Seq_Event_Output error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Event_Output error', My_Result );
                         {$EndIf}
                        End;
                    My_Result := Snd_Seq_Drain_Output( Synthesizer_Handle );
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Snd_Seq_Drain_Output error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Drain_Output error', My_Result );
                         {$EndIf}
                        End;
                  End;
            End;
       {$EndIf} {ALSA}
       {$IfDef OSS}
        If Synthesizer_Handle <> 0
          then
            Begin
              Note_Data.Voice := Voice;
              Note_Data.Octave := Top;
              Note_Data.Fnum := Card_Frequencies[ Note ];
              Note_Data.Key_On := 1;
             {$IfDef VirtualPascal}
              My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Play_Note, @Note_Data );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Play_Note, @Note_Data );
             {$Else}
              My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Play_Note, @Note_Data );
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result < 0
                then
                  Begin
                   {$IfDef VirtualPascal}
                    My_Result := -My_Result;
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPGetErrNo;
                   {$Else}
                    My_Result := Get_Errno;
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': IOCtl( Play_Note ) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'NoteCore.' + Title + ': IOCtl( Play_Note ) error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$EndIf} {OSS}
       {$Else}
        Unfinished.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Stop voice card.

    This procedure stops the sound for a
    particular voice on the sound card.

***************************************)

    Procedure Stop_Voice_Card( Voice: Voice_Range ); Far;
      Const
        Title = 'Stop_Voice_Card';
      Var
       {$IfDef OSS}
        Note_Data: DM_FM_Note;
       {$EndIf}
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Map_Frequency( Voice );
       {$IfDef MSDOS}
        Write_Byte_To_Sound_Card_Register( $B0 + Where, $10 );
       {$Else}
       {$IfDef OS2}
{Unfinished}
       {$Else}
       {$IfDef WindowsAll}
{Unfinished}
       {$Else}
       {$IfDef Linux}
       {$IfDef ALSA}
        If Synthesizer_Handle <> Nil
          then
            Begin
{Unfinished}
            End;
       {$EndIf} {ALSA}
       {$IfDef OSS}
        If Synthesizer_Handle <> 0
          then
            Begin
              Note_Data.Voice := Voice;
              Note_Data.Octave := 0;
              Note_Data.Fnum := 0;
              Note_Data.Key_On := 0;
             {$IfDef VirtualPascal}
              My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Play_Note, @Note_Data );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Play_Note, @Note_Data );
             {$Else}
              My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Play_Note, @Note_Data );
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result < 0
                then
                  Begin
                   {$IfDef VirtualPascal}
                    My_Result := -My_Result;
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPGetErrNo;
                   {$Else}
                    My_Result := Get_Errno;
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': IOCtl( Play_Note ) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'NoteCore.' + Title + ': IOCtl( Play_Note ) error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$EndIf} {OSS}
       {$Else}
        Unfinished.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set up system.

    As previously defined.

***************************************)

    Function Set_Up_System: Integer_Type;
      Const
        Title = 'Set_Up_System';
      Var
       {$IfDef ALSA}
        Count,
        ALSA_Type,
        ALSA_Caps: DWord;
        Port_Result: LongInt;
        Port_Name: String;
        Port_Name2: PChar;
       {$EndIf}
        My_Result: Integer_Type;
        Use_Byte: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + 'starting' );
       {$EndIf}
        Stop_All_Voices;
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Up_System := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
       { Set default return code }
        Set_Up_System := 0;
        If Sound_Card_Available
          then
            Begin
             {$IfDef Linux}
             {$IfDef ALSA}
              If Synthesizer_Handle <> Nil
                then
                  Begin
                    My_Result := Snd_Seq_Set_Client_Name( Synthesizer_Handle, ALSA_Name );
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Snd_Seq_Set_Client_Name error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Set_Client_Name error', My_Result );
                         {$EndIf}
                        End;
                    ALSA_Caps := Snd_Seq_Port_Cap_Read or Snd_Seq_Port_Cap_Subs_Read;
                    ALSA_Type := Snd_Seq_Port_Type_Application;
                    For Count := Low_Voice to High_Voice do
                      Begin
                        Port_Name := 'MIDI Channel ' + ToStr( Count ) + #0;
                        Port_Result := Snd_Seq_Create_Simple_Port( Synthesizer_Handle, @Port_Name[ 1 ],
                                                                   ALSA_Caps, ALSA_Type );
                        If Port_Result < 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Snd_Seq_Create_Simple_Port error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Create_Simple_Port error', My_Result );
                             {$EndIf}
                              Break;
                            End;
                        Port_Handles[ Count ] := Port_Result;
                      End;
{Unfinished}
                  End;
             {$EndIf} {ALSA}
             {$IfDef OSS}
              If Synthesizer_Handle <> 0
                then
                  Begin
                   {$IfDef VirtualPascal}
                    My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Reset, Nil );
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Reset, Nil );
                   {$Else}
                    My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Reset )
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef VirtualPascal}
                          My_Result := -My_Result;
                         {$Else}
                         {$IfDef FreePascal}
                          My_Result := FPGetErrNo;
                         {$Else}
                          My_Result := Get_Errno;
                         {$EndIf} {FP}
                         {$EndIf} {VP}
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': IOCtl( Reset ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'NoteCore.' + Title + ': IOCtl( Reset ) error', My_Result );
                         {$EndIf}
                        End;
                  End;
             {$EndIf} {OSS}
             {$Else}
              If Use_Different_WaveForms
                then
                  Write_Byte_To_Sound_Card_Register( $1, $20 )
                else
                  Write_Byte_To_Sound_Card_Register( $1, $0 );
              Use_Byte := 0;
              If ( Amplitude_Modulation_Depth = S_High )
                then
                  Use_Byte := ( Use_Byte or $80 );
              If ( Vibrato_Depth = S_High )
                then
                  Use_Byte := ( Use_Byte or $40 );
              If Use_Rhythm
                then
                  Use_Byte := ( Use_Byte or $20 );
              If Base_Drum
                then
                  Use_Byte := ( Use_Byte or $10 );
              If Snare_Drum
                then
                  Use_Byte := ( Use_Byte or $8 );
              If Tom_Tom
                then
                  Use_Byte := ( Use_Byte or $4 );
              If Cymbal
                then
                  Use_Byte := ( Use_Byte or $2 );
              If High_Hat
                then
                  Use_Byte := ( Use_Byte or $1 );
              Write_Byte_To_Sound_Card_Register( $BD, Use_Byte )
             {$EndIf} {Lnx}
            End;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Up_System := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start voice speaker.

    This procedure starts the sound for
    the voice on the system speaker.
    Time is ignored when compiled for
    MS-DOS

***************************************)

    Procedure Start_Voice_Speaker( Voice: Voice_Range; Note: Notes;
                                  {$IfDef MSDOS}
                                   Octave: Octave_Range );
                                  {$Else}
                                   Octave: Octave_Range; Time: Word );
                                  {$EndIf}
                                   Far;
      Const
        Title = 'Start_Voice_Speaker';
      Var
        Frequency: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Voice = Speaker_Voice )
          then
            Begin
              Frequency := Speaker_Frequencies[ Octave, Note ];
             {$IfDef MSDOS}
              Set_Sound_Frequency( Frequency );
              Start_Sound;
             {$Else}
             {$IfDef SpeedPascal}
              Beep( Frequency, Time * 55 );
             {$Else}
              Sound( Frequency, Time * 55 );
             {$EndIf} {SP}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Stop voice speaker.

    This procedure stops the sound
    system for the voice on the system
    speaker.

***************************************)

    Procedure Stop_Voice_Speaker( Voice: Voice_Range ); Far;
      Const
        Title = 'Stop_Voice_Speaker';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Stop_Sound;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Time delay.

    As previously defined.

***************************************)

    Procedure Time_Delay( Time: Word );
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
        End_Time,
        Current_Time: LongInt;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Time_Delay starting' );
       {$EndIf}
       {$IfDef MSDOS}
        If ( Time > 0 )
          then
            Begin
              The_Registers.AH := 0;
              Intr( $1A, The_Registers );
              End_Time := The_Registers.Cx;
              End_Time := ( End_Time shl 16 );
              End_Time := End_Time + The_Registers.Dx + Time;
              Repeat
                The_Registers.AH := 0;
                Intr( $1A, The_Registers );
                Current_Time := The_Registers.Cx;
                Current_Time := ( Current_Time shl 16 );
                Current_Time := Current_Time + The_Registers.Dx;
              Until ( Current_Time >= End_Time );
            End;
       {$Else}
        Delay( Time * 55 );
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Time_Delay finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Detect sound card.

    This procedure looks for evidence of
    a sound card on the system.  If
    there appears to be one, it returns
    true, otherwise it returns false.

***************************************)

    Function Detect_Sound_Card: Boolean;
      Const
        Title = 'Detect_Sound_Card';
      Var
       {$IfDef MSDOS}
        Status1,
        Status2: Byte;
       {$Else}
        My_Result: LongInt;
       {$EndIf} {DOS}
       {$IfDef OSS}
        My_Flags: LongInt;
        Parameters: DM_FM_Params;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Detect_Sound_Card := False;
       {$IfDef MSDOS}
        Write_Byte_To_Sound_Card_Register( $4, $60 );
        Write_Byte_To_Sound_Card_Register( $4, $80 );
        Status1 := Read_The_Status_Register;
        Write_Byte_To_Sound_Card_Register( $2, $FF );
        Write_Byte_To_Sound_Card_Register( $4, $21 );
        Time_Delay( 5 ); { Wait a quarter of a second }
        Status2 := Read_The_Status_Register;
        Write_Byte_To_Sound_Card_Register( $4, $60 );
        Write_Byte_To_Sound_Card_Register( $4, $80 );
        Status1 := ( Status1 and $E0 );
        Status2 := ( Status2 and $E0 );
        Detect_Sound_Card := ( Status1 = 0 ) and ( Status2 = $C0 );
       {$Else}
       {$IfDef OS2}
        My_Result := 0;
{Unfinished}
       {$Else}
       {$IfDef WindowsAll}
        My_Result := 0;
{Unfinished}
       {$Else}
       {$IfDef Linux}
       {$IfDef ALSA}
        My_Result := Snd_Seq_Open( Synthesizer_Handle, 'default', Snd_Seq_Open_Output, Snd_Seq_NonBlock );
        If My_Result < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Snd_Seq_Open error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Open error', My_Result );
             {$EndIf}
              Exit;
            End;
        Detect_Sound_Card := True;
       {$EndIf} {ALSA}
       {$IfDef OSS}
        My_Flags := O_WrOnly or O_NonBlock;
       {$IfDef VirtualPascal}
        My_Result := LnxOpen( Synthesizer_Name1, My_Flags, 0 );
       {$Else}
       {$IfDef FreePascal}
        My_Result := FPOpen( Synthesizer_Name1, My_Flags, 0 );
       {$Else}
        My_Result := FD_Open( Synthesizer_Name1, My_Flags, 0 );
       {$EndIf} {FP}
       {$EndIf} {VP}
        If My_Result < 0
          then
            Begin
             {$IfDef VirtualPascal}
              My_Result := -My_Result;
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPGetErrNo;
             {$Else}
              My_Result := Get_Errno;
             {$EndIf} {FP}
             {$EndIf} {VP}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Open error: First device failed error', My_Result );
             {$EndIf}
             {$IfDef VirtualPascal}
              My_Result := LnxOpen( Synthesizer_Name2, My_Flags, 0 );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPOpen( Synthesizer_Name2, My_Flags, 0 );
             {$Else}
              My_Result := FD_Open( Synthesizer_Name2, My_Flags, 0 );
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result < 0
                then
                  Begin
                   {$IfDef VirtualPascal}
                    My_Result := -My_Result;
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPGetErrNo;
                   {$Else}
                    My_Result := Get_Errno;
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, title + '--- Open error: Second device failed too', My_Result );
                   {$EndIf}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + '--- Open successful:  Sound device detected' );
                   {$EndIf}
                    Synthesizer_Handle := My_Result
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '--- Open successful:  Sound device detected' );
             {$EndIf}
              Synthesizer_Handle := My_Result
            End;
        If Synthesizer_Handle <> 0
          then
            Begin
              With Parameters do
                Begin
                  Am_Depth := 1;
                  Vib_Depth := 1;
                  Kbd_Split := 1;
                  Rhythm := 0;
                  Bass := 0;
                  Snare := 0;
                  HiHat := 0;
                  Cymbal := 0;
                  TomTom := 0;
                End;
             { Reset the FM synthesizer }
             {$IfDef VirtualPascal}
              My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Reset, @Parameters );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Reset, @Parameters );
             {$Else}
              My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Reset )
             {$EndIf} {FP}
             {$EndIf} {VP}
              If My_Result < 0
                then
                  Begin
                   {$IfDef VirtualPascal}
                    My_Result := -My_Result;
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPGetErrNo;
                   {$Else}
                    My_Result := Get_Errno;
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': IOCtl( Reset ) error', My_Result );
                   {$EndIf}
                  End
                else
                  Begin
                    Detect_Sound_Card := True;
                   { Set the FM Synthesizer to OPL3 mode }
                   {$IfDef VirtualPascal}
                    My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Mode, Pointer( OPL3 ) );
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Mode, Pointer( OPL3 ) );
                   {$Else}
                    My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Set_Mode, Pointer( OPL3 ) );
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef VirtualPascal}
                          My_Result := -My_Result;
                         {$Else}
                         {$IfDef FreePascal}
                          My_Result := FPGetErrNo;
                         {$Else}
                          My_Result := Get_Errno;
                         {$EndIf} {FP}
                         {$EndIf} {VP}
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': IOCtl( Set_Mode ) error', My_Result );
                         {$EndIf}
                        End;
                   { Set the global synthesizer parameters }
                   {$IfDef VirtualPascal}
                    My_Result := LnxIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Params, @Parameters );
                   {$Else}
                   {$IfDef FreePascal}
                    My_Result := FPIOCtl( Synthesizer_Handle, FM_IOCtl_Set_Params, @Parameters );
                   {$Else}
                    My_Result := IOCtl( Synthesizer_Handle, FM_IOCtl_Set_Params, @Parameters );
                   {$EndIf} {FP}
                   {$EndIf} {VP}
                    If My_Result < 0
                      then
                        Begin
                         {$IfDef VirtualPascal}
                          My_Result := -My_Result;
                         {$Else}
                         {$IfDef FreePascal}
                          My_Result := FPGetErrNo;
                         {$Else}
                          My_Result := Get_Errno;
                         {$EndIf} {FP}
                         {$EndIf} {VP}
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': IOCtl( Set_Params ) error', My_Result );
                         {$EndIf}
                        End;
                  End;
            End;
       {$EndIf} {OSS}
       {$Else}
        Unfinished.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize voice data.

    This procedure sets up all the
    default values to use on a
    particular voice record.

***************************************)

    Procedure Initialize_Voice_Data( Var Data: Voice_Data_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Initialize_Voice_Data';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Data do
          Begin
            Scale_Carrier := False;
            Scale_Modulator := False;
            Verbrato_Carrier := False;
            Verbrato_Modulator := False;
            Substain_Carrier := False;
            Substain_Modulator := False;
            Amplitude_Modulation_Carrier := False;
            Amplitude_Modulation_Modulator := False;
            Carrier_WaveForm := WaveForm_1;
            Modulator_WaveForm := WaveForm_4;
            Harmonic_Carrier := 1;
            Harmonic_Modulator := 1;
            Total_Level_Carrier := 63;
            Total_Level_Modulator := 47;
            Scaling_Level_Carrier := 0;
            Scaling_Level_Modulator := 0;
            Attack_Rate_Carrier := 15;
            Attack_Rate_Modulator := 15;
            Decay_Rate_Carrier := 2;
            Decay_Rate_Modulator := 2;
            Sustain_Level_Carrier := 8;
            Sustain_Level_Modulator := 8;
            Release_Rate_Carrier := 10;
            Release_Rate_Modulator := 10;
            FeedBack_Strength := 0;
            FeedBack_Mode := Modulate_Operator2;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize data.

    This procedure initializes all the
    records of the sound card system to
    have default values in them.

***************************************)

    Procedure Initialize_Data;
      Var
        Temp: Voice_Data_Type;
        Voice: Voice_Range;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Data starting' );
       {$EndIf}
        Initialize_Voice_Data( Temp );
        For Voice := Low_Voice to High_Voice do
          Begin
            Data^[ Voice ] := Temp;
            Set_Up_Voice( Voice );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Data finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Scale voice carrier.

    As previously defined.

***************************************)

    Function Scale_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Scale_Voice_Carrier';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Scale_Voice_Carrier := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
             { Set the voice }
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Scale_Carrier := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Carrier, Verbrato_Carrier,
                                          Substain_Carrier, Scale_Carrier, Harmonic_Carrier );
                End;
            End;
       { Set default return code }
        Scale_Voice_Carrier := 0;
       {$IfNDef MSDOS}
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Scale_Voice_Carrier := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Scale voice modulator.

    As previously defined.

***************************************)

    Function Scale_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Scale_Voice_Modulator';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Scale_Voice_Modulator := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
             { Set the voice }
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Scale_Modulator := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Modulator, Verbrato_Modulator,
                                          Substain_Modulator, Scale_Modulator, Harmonic_Modulator );
                End;
            End;
       { Set default return code }
        Scale_Voice_Modulator := 0;
       {$IfNDef MSDOS}
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Scale_Voice_Modulator := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Substain voice carrier.

    As previously defined.

***************************************)

    Function Substain_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Substain_Voice_Carrier';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Substain_Voice_Carrier := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
             { Set the voice }
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Substain_Carrier := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Carrier, Verbrato_Carrier,
                                          Substain_Carrier, Scale_Carrier, Harmonic_Carrier );
                End;
            End;
       { Set default return code }
        Substain_Voice_Carrier := 0;
       {$IfNDef MSDOS}
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Substain_Voice_Carrier := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Substain voice modulator.

    As previously defined.

***************************************)

    Function Substain_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Substain_Voice_Modulator';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Substain_Voice_Modulator := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Substain_Modulator := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Modulator, Verbrato_Modulator,
                                          Substain_Modulator, Scale_Modulator, Harmonic_Modulator );
                End;
            End;
       { Set default return code }
        Substain_Voice_Modulator := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Substain_Voice_Modulator := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Verbrato voice carrier.

    As previously defined.

***************************************)

    Function Verbrato_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Verbrato_Voice_Carrier';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Verbrato_Voice_Carrier := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Verbrato_Carrier := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Carrier, Verbrato_Carrier,
                                          Substain_Carrier, Scale_Carrier, Harmonic_Carrier );
                End;
            End;
       { Set default return code }
        Verbrato_Voice_Carrier := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Verbrato_Voice_Carrier := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Verbrato voice modulator.

    As previously defined.

***************************************)

    Function Verbrato_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Verbrato_Voice_Modulator';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Verbrato_Voice_Modulator := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Verbrato_Modulator := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Modulator, Verbrato_Modulator,
                                          Substain_Modulator, Scale_Modulator, Harmonic_Modulator );
                End;
            End;
       { Set default return code }
        Verbrato_Voice_Modulator := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Verbrato_Voice_Modulator := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Amplitude voice carrier.

    As previously defined.

***************************************)

    Function Amplitude_Voice_Carrier( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Amplitude_Voice_Carrier';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Amplitude_Voice_Carrier := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Amplitude_Modulation_Carrier := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Carrier, Verbrato_Carrier,
                                          Substain_Carrier, Scale_Carrier, Harmonic_Carrier );
                End;
            End;
       { Set default return code }
        Amplitude_Voice_Carrier := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Amplitude_Voice_Carrier := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Amplitude voice modulator.

    As previously defined.

***************************************)

    Function Amplitude_Voice_Modulator( Voice: Voice_Range; Switch: Boolean ): Integer_Type;
      Const
        Title = 'Amplitude_Voice_Modulator';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Amplitude_Voice_Modulator := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Amplitude_Modulation_Modulator := Switch;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Modulator, Verbrato_Modulator,
                                          Substain_Modulator, Scale_Modulator, Harmonic_Modulator );
                End;
            End;
       { Set default return code }
        Amplitude_Voice_Modulator := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Amplitude_Voice_Modulator := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier waveform.

    As previously defined.

***************************************)

    Function Set_Carrier_WaveForm( Voice: Voice_Range; WaveForm: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_WaveForm';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_WaveForm := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Carrier_WaveForm := WaveForm;
                  Set_Waveform( Where, Carrier_WaveForm );
                End;
            End;
       { Set default return code }
        Set_Carrier_WaveForm := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_WaveForm := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator waveform.

    As previously defined.

***************************************)

    Function Set_Modulator_WaveForm( Voice: Voice_Range; WaveForm: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_WaveForm';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_WaveForm := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Modulator_WaveForm := WaveForm;
                  Set_Waveform( Where, Modulator_WaveForm );
                End;
            End;
       { Set default return code }
        Set_Modulator_WaveForm := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_WaveForm := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier harmonic.

    As previously defined.

***************************************)

    Function Set_Carrier_Harmonic( Voice: Voice_Range; Harmonic: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Harmonic';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Harmonic := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Harmonic_Carrier := Harmonic;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Carrier, Verbrato_Carrier,
                                          Substain_Carrier, Scale_Carrier, Harmonic_Carrier );
                End;
            End;
       { Set default return code }
        Set_Carrier_Harmonic := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Harmonic := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator harmonic.

    As previously defined.

***************************************)

    Function Set_Modulator_Harmonic( Voice: Voice_Range; Harmonic: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Harmonic';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Harmonic := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Harmonic_Modulator := Harmonic;
                  Set_Frequency_Multiple( Where, Amplitude_Modulation_Modulator, Verbrato_Modulator,
                                          Substain_Modulator, Scale_Modulator, Harmonic_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Harmonic := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Harmonic := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier level.

    As previously defined.

***************************************)

    Function Set_Carrier_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Level';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Level := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Total_Level_Carrier := Level;
                  Set_Scaling_Level( Where, Scaling_Level_Carrier, Total_Level_Carrier );
                End;
            End;
       { Set default return code }
        Set_Carrier_Level := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Level := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator level.
    As previously defined.

***************************************)

    Function Set_Modulator_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Level';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Level := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Total_Level_Modulator := Level;
                  Set_Scaling_Level( Where, Scaling_Level_Modulator, Total_Level_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Level := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Level := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier scaling level.

    As previously defined.

***************************************)

    Function Set_Carrier_Scaling_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Scaling_Level';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Scaling_Level := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Scaling_Level_Carrier := Level;
                  Set_Scaling_Level( Where, Scaling_Level_Carrier, Total_Level_Carrier );
                End;
            End;
       { Set default return code }
        Set_Carrier_Scaling_Level := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Scaling_Level := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator scaling level.

    As previously defined.

***************************************)

    Function Set_Modulator_Scaling_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Scaling_Level';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Scaling_Level := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Scaling_Level_Modulator := Level;
                  Set_Scaling_Level( Where, Scaling_Level_Modulator, Total_Level_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Scaling_Level := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Scaling_Level := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier attack rate.

    As previously defined.

***************************************)

    Function Set_Carrier_Attack_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Attack_Rate';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Attack_Rate := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Attack_Rate_Carrier := Rate;
                  Set_Attack_Delay( Where, Attack_Rate_Carrier, Decay_Rate_Carrier );
                End;
            End;
       { Set the return code }
        Set_Carrier_Attack_Rate := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Attack_Rate := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator attack rate.

    As previously defined.

***************************************)

    Function Set_Modulator_Attack_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Attack_Rate';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Attack_Rate := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Attack_Rate_Modulator := Rate;
                  Set_Attack_Delay( Where, Attack_Rate_Modulator, Decay_Rate_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Attack_Rate := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Attack_Rate := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier decay rate.

    As previously defined.

***************************************)

    Function Set_Carrier_Decay_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Decay_Rate';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Decay_Rate := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Decay_Rate_Carrier := Rate;
                  Set_Attack_Delay( Where, Attack_Rate_Carrier, Decay_Rate_Carrier );
                End;
            End;
       { Set default return code }
        Set_Carrier_Decay_Rate := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Decay_Rate := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator decay rate.

    As previously defined.

***************************************)

    Function Set_Modulator_Decay_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Decay_Rate';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Decay_Rate := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Decay_Rate_Modulator := Rate;
                  Set_Attack_Delay( Where, Attack_Rate_Modulator, Decay_Rate_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Decay_Rate := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Decay_Rate := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier sustain level.

    As previously defined.

***************************************)

    Function Set_Carrier_Sustain_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Sustain_Level';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Sustain_Level := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Sustain_Level_Carrier := Level;
                  Set_Sustain_Release( Where, Sustain_Level_Carrier, Release_Rate_Carrier );
                End;
            End;
       { Set default return code }
        Set_Carrier_Sustain_Level := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Sustain_Level := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator sustain level.

    As previously defined.

***************************************)

    Function Set_Modulator_Sustain_Level( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Sustain_Level';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Sustain_Level := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Sustain_Level_Modulator := Level;
                  Set_Sustain_Release( Where, Sustain_Level_Modulator, Release_Rate_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Sustain_Level := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Sustain_Level := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set carrier release rate.

    As previously defined.

***************************************)

    Function Set_Carrier_Release_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;
      Const
        Title = 'Set_Carrier_Release_Rate';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Release_Rate := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Carrier( Voice );
              With Data^[ Voice ] do
                Begin
                  Release_Rate_Carrier := Rate;
                  Set_Sustain_Release( Where, Sustain_Level_Carrier, Release_Rate_Carrier );
                End;
            End;
       { Set default return code }
        Set_Carrier_Release_Rate := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Carrier_Release_Rate := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set modulator release rate.

    As previously defined.

***************************************)

    Function Set_Modulator_Release_Rate( Voice: Voice_Range; Rate: Byte ): Integer_Type;
      Const
        Title = 'Set_Modulator_Release_Rate';
      Var
        My_Result: Integer_Type;
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Release_Rate := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Where := Map_Modulator( Voice );
              With Data^[ Voice ] do
                Begin
                  Release_Rate_Modulator := Rate;
                  Set_Sustain_Release( Where, Sustain_Level_Modulator, Release_Rate_Modulator );
                End;
            End;
       { Set default return code }
        Set_Modulator_Release_Rate := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_Modulator_Release_Rate := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set feedback mode.

    As previously defined.

***************************************)

    Function Set_FeedBack_Mode( Voice: Voice_Range; Mode: FeedBack_Modes ): Integer_Type;
      Const
        Title = 'Set_FeedBack_Mode';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_FeedBack_Mode := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Data^[ Voice ].FeedBack_Mode := Mode;
              Set_Up_Feedback_Register( Voice );
            End;
       { Set default return code }
        Set_FeedBack_Mode := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_FeedBack_Mode := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set feedback strength.

    As previously defined.

***************************************)

    Function Set_FeedBack_Strength( Voice: Voice_Range; Level: Byte ): Integer_Type;
      Const
        Title = 'Set_FeedBack_Strength';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_FeedBack_Strength := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
        If Sound_Card_Available
          then
            Begin
              Data^[ Voice ].FeedBack_Strength := Level;
              Set_Up_Feedback_Register( Voice );
            End;
       { Set default return code }
        Set_FeedBack_Strength := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Set_FeedBack_Strength := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Stop all voices.

    As previously defined.

***************************************)

    Procedure Stop_All_Voices;
      Var
        Count: Voice_Range;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_All_Voices starting' );
       {$EndIf}
        If Sound_Card_Available
          then
            Begin
             {$IfDef WindowsAll}
{Unfinished}
             {$Else}
              For Count := Low_Voice to High_Voice do
                Stop_Voice_Card( Count )
             {$EndIf} {Win}
            End
          else
            Stop_Voice_Speaker( 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_All_Voices finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sound card.

    As previously defined.

***************************************)

    Function Sound_Card: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound_Card starting' );
       {$EndIf}
        Sound_Card := Sound_Card_Available;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound_Card Finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start voice time.

    As previously defined.

***************************************)

    Function Start_Voice_Time( Voice: Voice_Range; Note: Notes; Octave: Octave_Range; Time: Word ): Integer_Type;
      Const
        Title = 'Start_Voice_Time';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Start_Voice_Time := My_Result;
              Exit;
            End;
       {$EndIf} {DOS}
       {$IfDef MSDOS}
        Start_Voice( Voice, Note, Octave );
        If Time > 0
          then
            Time_Delay( Time );
       {$Else}
        If Sound_Card_Available
          then
            Begin
              Start_Voice( Voice, Note, Octave );
              If Time > 1
                then
                  Time_Delay( Time );
            End
          else
            If Voice = Speaker_Voice
              then
                Start_Voice_Speaker( Voice, Note, Octave, Time );
       {$EndIf} {DOS}
       { Set default return code }
        Start_Voice_Time := 0;
       {$IfNDef MSDOS}
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Start_Voice_Time := My_Result;
            End;
       {$EndIf} {DOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  End Sound Board.

    This procedure clears up the sound
    card.  Otherwise, the sound may be
    left on.

***************************************)

    Procedure End_Sound_Board; Far;
      Const
        Title = 'End_Sound_Board';
      Var
       {$IfDef ALSA}
        Count: Voice_Range;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       { Restore old exit routine }
        ExitProc := Old_Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'NoteCore.' + Title + ' starting' );
       {$EndIf}
       { Stop the sound }
        Stop_All_Voices;

       {$IfDef Linux}
       {$IfDef ALSA}
        If Synthesizer_Handle <> Nil
          then
            Begin
              For Count := Low_Voice to High_Voice do
                Begin
                  If Port_Handles[ Count ] <> Invalid_Handle
                    then
                      Begin
                        My_Result := Snd_Seq_Delete_Simple_Port( Synthesizer_Handle, Port_Handles[ Count ] );
                        If My_Result < 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Snd_Seq_Delete_Simple_Port error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Delete_Simple_Port error', My_Result );
                             {$EndIf}
                            End;
                      End
                    else
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + '--- Port_Handles is invalid for', Count );
                       {$EndIf}
                      End;
                End;
              My_Result := Snd_Seq_Close( Synthesizer_Handle );
              If My_Result < 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Snd_Seq_Close error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'NoteCore.' + Title + ': Snd_Seq_Close error', My_Result );
                   {$EndIf}
                  End;
              Synthesizer_Handle := Nil;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '--- Synthesizer_Handle is nil' );
             {$EndIf}
            End;
       {$EndIf} {ALSA}
       {$IfDef OSS}
        If Synthesizer_Handle <> 0
          then
            Begin
             {$IfDef VirtualPascal}
              My_Result := LnxClose( Synthesizer_Handle );
             {$Else}
             {$IfDef FreePascal}
              My_Result := FPClose( Synthesizer_Handle );
             {$Else}
              My_Result := FD_Close( Synthesizer_Handle );
             {$EndIf} {FP}
             {$EndIf} {VP}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Close result is', My_Result );
             {$EndIf}
              Synthesizer_Handle := 0;
            End;
       {$EndIf} {OSS}
       {$EndIf} {Lnx}

       {$IfNDef MSDOS}
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.' + Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {DOS}

       {$IfDef OS2}
{Unfinished}
       {$EndIf}

       {$IfDef WindowsAll}
{Unfinished}
       {$EndIf}

        Memory_Lock;
        Dispose( Data );
        Memory_Unlock;

       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'NoteCore.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  End Speaker.

    This procedure is called at the
    program end to clear up the sound
    timer.  Otherwise, the sound may be
    left on.

***************************************)

    Procedure End_Speaker; Far;
      Var
        My_Result: Integer_Type;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'NoteCore.End_Speaker starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'End_Speaker starting' );
       {$EndIf}

       {$IfNDef MSDOS}
       { End the unit semaphore }
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'End_Speaker: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'NoteCore.End_Speaker: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {DOS}

       { Stop the sound }
        Stop_Sound;
       {$IfDef Trace}
        TDone( Trace_File, 'End_Speaker finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'NoteCore.End_Speaker finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize,

   This procedure initializes the unit's
   structures.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
       {$IfDef ALSA}
        Count: Voice_Range;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}

       { Initialize global variables }
       {$IfDef Linux}

       {$IfDef ALSA}
        Synthesizer_Handle := Nil;
        For Count := Low_Voice to High_Voice do
          Port_HAndles[ Count ] := Invalid_Handle;
       {$EndIf} {ALSA}

       {$IfDef OSS}
        Synthesizer_Handle := 0;
       {$EndIf} {OSS}

       {$EndIf} {Lnx}
        Data := Nil;

       {$IfNDef MSDOS}
       { Start the unit semaphore }
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'NoteCore.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {DOS}

       {$IfDef TestSpeaker}
        Sound_Card_Available := False;
       {$Else}
        Sound_Card_Available := Detect_Sound_Card;
       {$EndIf} {TestSpeaker}
        If Sound_Card_Available
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, '--- Starting setup code for sound card' );
             {$EndIf}
             { Allocate memory }
              Memory_Lock;
              New( Data );
              Memory_Unlock;
             { Put new exit procedure in exit chain }
              Old_Exit_Procedure := ExitProc;
              ExitProc := @End_Sound_Board;

             {$IfDef Linux}
              My_Result := 0;
             {$EndIf} {Lnx}

             {$IfDef WindowsAll}
             {$IfDef FreePascal}
              Start_Voice := @Start_Voice_Card;
              Stop_Voice := @Stop_Voice_Card;
             {$Else}
              Start_Voice := Start_Voice_Card;
              Stop_Voice := Stop_Voice_Card;
             {$EndIf} {FP}
             {$Else}
              My_Result := Set_Up_System;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Initialize: Set_Up_System error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Severe_Error_Dialog( 'NoteCore.Initialize: Set_Up_System error', My_Result );
                   {$EndIf}
                    RunError( My_Result );
                  End;
              Initialize_Data;
             {$IfDef FreePascal}
              Start_Voice := @Start_Voice_Card;
              Stop_Voice := @Stop_Voice_Card;
             {$Else}
              Start_Voice := Start_Voice_Card;
              Stop_Voice := Stop_Voice_Card;
             {$EndIf} {FP}
             {$EndIf} {Win}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, '--- Starting setup code for no sound card' );
             {$EndIf}
              Old_Exit_Procedure := ExitProc;
              ExitProc := @End_Speaker;

             {$IfDef MSDOS}
              Start_Voice := Start_Voice_Speaker;
             {$Else}
             {$IfDef FreePascal}
              Start_Voice := @Start_Voice_Card;
             {$Else}
              Start_Voice := Start_Voice_Card;
             {$EndIf} {FP}
             {$EndIf} {DOS}
             {$IfDef FreePascal}
              Stop_Voice := @Stop_Voice_Speaker;
             {$Else}
              Stop_Voice := Stop_Voice_Speaker;
             {$EndIf} {FP}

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
    WriteOut( 'NoteCore starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'NoteCore.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWrite( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'NoteCore started' );
   {$EndIf}
  End.



