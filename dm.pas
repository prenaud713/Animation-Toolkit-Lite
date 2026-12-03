(*****************************************************************************

       Definitions of the 'direct midi sound' interface used
       by the newer commercial OSS package. We should export
       this to userland somewhere in glibc later.

*****************************************************************************)

Unit dm;

 { Determine which compiler is building }
  {$I Compiler}

  interface

   {$IfDef FreePascal}
    {$PackRecords C}
   {$EndIf}

    Type
      U8 = Byte;
      U32 = Cardinal;

     { Data structure composing an FM "note" or sound event. }
      Dm_FM_Voice = Record
                      Op,           { 0 for modulator and 1 for carrier }
                      Voice,        { Channels of 2-op notes }
                      Am,           { Tremolo or AM modulation effect flag - 1 bit }
                      Vibrato,      { Vibrato effect flag - 1 bit }
                      Do_Sustain,   { Sustaining sound phase flag -1 1 bit }
                      Kbd_Scale,    { keyboard scaling flag - 1 bit }
                      Harmonic,     { Harmonic or frequency multiplier - 4 bits }
                      Scale_Level,  { Decreasing volume of higher notes - 2 bits }
                      Volume,       { Volume of output - 6 bits }
                      Attack,       { Attack phase level of the note - 4 bits }
                      Decay,        { Decay phase level of the note - 4 bits }
                      Sustain,      { Sustain phase level of the note - 4 bits }
                      Release,      { Release phase level of the note - 4 bits }
                      Feedback,     { Feedback from op 1 or op 2 - 3 bits }
                      Connection,   { Serial or parallel operator connection-1 bit }
                      Left,         { Left channel audio output }
                      Right,        { Right channel audio output }
                      WaveForm: U8; { Waveform select - 3 bits }
                    End;

     { This describes an FM note by its voice, octave, frequency number (10bit) and key on/off. }
      Dm_FM_Note = Record
                     Voice,       { 0-17 voice channel }
                     Octave: U8;  { 3 bits: What octave to play }
                     fNum: U32;   { 10 bits: Frequency number }
                     Key_On: U8;  { Set for active clear for silent }
                   End;

    (*
     * FM parameters that apply globally to all voices, and thus are not "notes"
     *)
     { This block is the percussion instrument data  }
      Dm_FM_Params = Record
                       Am_Depth,   { Amplitude Modulation depth (1=hi) }
                       Vib_Depth,  { Vibrato Depth (1=hi) }
                       Kbd_Split,  { Keyboard split }
                       Rhythm,     { Percussion mode select }
                      { Percussion instruments }
                       Bass,
                       Snare,
                       TomTom,
                       Cymbal,
                       hihat: U8;
                     End;

    (*
     *    FM mode ioctl settings
     *)

    Const
      FM_IOCTL_Reset = $20;
      FM_IOCTL_Play_Note = $21;
      FM_IOCTL_Set_Voice = $22;
      FM_IOCTL_Set_Params = $23;
      FM_IOCTL_Set_Mode = $24;
      FM_IOCTL_Set_OPL = $25;

  Implementation


  End.


