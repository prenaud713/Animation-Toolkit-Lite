(*****************************************************************************

 Copyright by Hannu Savolainen 1993-1997

 Redistribution and use in source and binary forms, with or without
 modification, are permitted provided that the following conditions are
 met: 1. Redistributions of source code must retain the above copyright
 notice, this list of conditions and the following disclaimer. 2.
 Redistributions in binary form must reproduce the above copyright notice,
 this list of conditions and the following disclaimer in the documentation
 and/or other materials provided with the distribution.

 THIS SOFTWARE IS PROVIDED BY THE AUTHOR AND CONTRIBUTORS ``AS IS'' AND ANY
 EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
 WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
 DISCLAIMED.  IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE LIABLE FOR
 ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
 DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
 SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
 CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
 LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
 OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
 SUCH DAMAGE.

 Translated to Pascal by P. Renaud
   with assistance from H2Pas.

 Compilers
   Virtual Pascal versions 2.1+
   Free Pascal versions 3+
   Speed Pascal/2 versions 1.5+

 Systems
   Linux Intel(32/64)

*****************************************************************************)

Unit SoundCard;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef FreePascal}
    {$PackRecords C}
   {$EndIf}

    Uses
     {$IfDef VirtualPascal}
      VPSysLow,
      LinuxAPI;
     {$Else}
      CTypes,
      BaseUnix;
     {$EndIf} {VP}

    Type
     {$IfDef VirtualPascal}
      DWord = LongWord;
      QWord = TQuad;
     {$EndIf} {VP}
      PByte = ^Byte;
      PDWord = ^DWord;
      PInteger = ^Integer;
      PPointer = ^Pointer;

{$define SOUNDCARD_H}

    (*
     * OSS interface version. With versions earlier than 3.6 this value is
     * an integer with value less than 361. In versions 3.6 and later
     * it's a six digit hexadecimal value. For example value
     * of 0x030600 represents OSS version 3.6.0.
     * Use ioctl(fd, OSS_GETVERSION, &int) to get the version number of
     * the currently active driver.
     *)

    Const
      SOUND_VERSION = $30802;

{$Define OPEN_SOUND_SYSTEM}

    { In Linux we need to be prepared for cross compiling  }

{ $include <linux/ioctl.h>}

    { Endian macros.  }

{ $include <endian.h>}

    (*
     *    Supported card ID numbers (Should be somewhere else?)
     *)

    Const
      SNDCARD_ADLIB = 1;
      SNDCARD_SB = 2;
      SNDCARD_PAS = 3;
      SNDCARD_GUS = 4;
      SNDCARD_MPU401 = 5;
      SNDCARD_SB16 = 6;
      SNDCARD_SB16MIDI = 7;
      SNDCARD_UART6850 = 8;
      SNDCARD_GUS16 = 9;
      SNDCARD_MSS = 10;
      SNDCARD_PSS = 11;
      SNDCARD_SSCAPE = 12;
      SNDCARD_PSS_MPU = 13;
      SNDCARD_PSS_MSS = 14;
      SNDCARD_SSCAPE_MSS = 15;
      SNDCARD_TRXPRO = 16;
      SNDCARD_TRXPRO_SB = 17;
      SNDCARD_TRXPRO_MPU = 18;
      SNDCARD_MAD16 = 19;
      SNDCARD_MAD16_MPU = 20;
      SNDCARD_CS4232 = 21;
      SNDCARD_CS4232_MPU = 22;
      SNDCARD_MAUI = 23;
      SNDCARD_PSEUDO_MSS = 24;
      SNDCARD_GUSPNP = 25;
      SNDCARD_UART401 = 26;
     { Sound card numbers 27 to N are reserved. Don't add more numbers here.  }

    (***********************************
     * IOCTL Commands for /dev/sequencer
     *)

{$ifndef _SIOWR}
{$ifdef _IOWR}

   (* Use already defined ioctl defines if they exist (except with Sun or Sparc) *)
    Const
      SIOCPARM_MASK = IOCPARM_MASK;
      SIOC_VOID = IOC_VOID;
      SIOC_OUT = IOC_OUT;
      SIOC_IN = IOC_IN;
      SIOC_INOUT = IOC_INOUT;
      _SIOC_SIZE = _IOC_SIZE;
      _SIOC_DIR = _IOC_DIR;
      _SIOC_NONE = _IOC_NONE;
      _SIOC_READ = _IOC_READ;
      _SIOC_WRITE = _IOC_WRITE;
      _SIO = _IO;
      _SIOR = _IOR;
      _SIOW = _IOW;
      _SIOWR = _IOWR;

{$else}

    (* Ioctl's have the command encoded in the lower word,
     * and the size of any in or out parameters in the upper
     * word.  The high 2 bits of the upper word are used
     * to encode the in/out status of the parameter; for now
     * we restrict parameters to at most 8191 bytes.
     *)

  { #define     SIOCTYPE                (0xff<<8)  }

    Const
      SIOCPARM_MASK = $1fff; { parameters must be < 8192 bytes  }
      SIOC_VOID = $0;        { no parameters  }
      SIOC_OUT = $20000000;  { copy out parameters  }
      SIOC_IN = $40000000;   { copy in parameters  }
      SIOC_INOUT = SIOC_IN or SIOC_OUT;

   { the 0x20000000 is so we can distinguish new ioctl's from old  }
    function _SIO( x: Char; y: longint ): longint;

    function _SIOR( x: Char; y: LongInt; t: Word ): longint;

    function _SIOW( x: Char; y: LongInt; t: Word ): longint;

   { this should be _SIORW, but stdio got there first  }
    function _SIOWR( x: Char; y: LongInt; t: Word ): longint;

    function _SIOC_SIZE( x: longint ): longint;

    function _SIOC_DIR( x: longint ): longint;

    Const
      _SIOC_NONE = SIOC_VOID;
      _SIOC_READ = SIOC_OUT;
      _SIOC_WRITE = SIOC_IN;

{$endif} {_IOWR}
{$endif} {_SIOWR}

    function SNDCTL_SEQ_RESET: longint;

    function SNDCTL_SEQ_SYNC: longint;

    Function SndCtl_Synth_Info: LongInt;

    function SNDCTL_SEQ_CTRLRATE: longint;

    function SNDCTL_SEQ_GETOUTCOUNT: longint;

    function SNDCTL_SEQ_GETINCOUNT: longint;

    function SNDCTL_SEQ_PERCMODE: longint;

    Function SndCtl_FM_Load_Instr: LongInt; { Obsolete. Don't use!!!!!! }

    function SNDCTL_SEQ_TESTMIDI: longint;

    function SNDCTL_SEQ_RESETSAMPLES: longint;

    function SNDCTL_SEQ_NRSYNTHS: longint;

    function SNDCTL_SEQ_NRMIDIS: longint;

    Function SNDCTL_MIDI_INFO: LongInt;

    function SNDCTL_SEQ_THRESHOLD: longint;

    function SNDCTL_SYNTH_MEMAVL: longint;  { in=dev#, out=memsize  }

    function SNDCTL_FM_4OP_ENABLE: longint; { in=dev#  }

    function SNDCTL_SEQ_PANIC: longint;

    Function SndCtl_Seq_OutOfBand: LongInt;

    function SNDCTL_SEQ_GETTIME: longint;

    Function SNDCTL_SYNTH_ID: LongInt;

    Function SNDCTL_SYNTH_CONTROL: LongInt;

    Function SNDCTL_SYNTH_REMOVESAMPLE: LongInt;

    Type
      synth_control = record
                        devno: longint;                          { Synthesizer #  }
                        data: packed array[ 0 .. 3999 ] of char; { Device spesific command/data record }
                      end;
      remove_sample = record
                        devno,            { Synthesizer # }
                        bankno,           { MIDI bank # (0=General MIDI) }
                        instrno: longint; { MIDI instrument number }
                      end;
      seq_event_rec = record
                        arr: packed array[ 0 .. 7 ] of byte;
                      end;

    function SNDCTL_TMR_TIMEBASE: longint;

    function SNDCTL_TMR_START: longint;

    function SNDCTL_TMR_STOP: longint;

    function SNDCTL_TMR_CONTINUE: longint;

    function SNDCTL_TMR_TEMPO: longint;

    function SNDCTL_TMR_SOURCE: longint;

    Const
      TMR_INTERNAL = $1;
      TMR_EXTERNAL = $2;
      TMR_MODE_MIDI = $10;
      TMR_MODE_FSK = $20;
      TMR_MODE_CLS = $40;
      TMR_MODE_SMPTE = $80;

    function SNDCTL_TMR_METRONOME: longint;

    function SNDCTL_TMR_SELECT: longint;

    (*
     * Some big endian/little endian handling macros
     *)

{$Define _LINUX_PATCHKEY_H_INDIRECT}

    Function _PatchKey( ID: Word ): Word;

{$Undef _LINUX_PATCHKEY_H_INDIRECT}

{$IfDef Byte_Order}
{$IfDef BIG_ENDIAN}

    Const
      AFMT_S16_NE = AFMT_S16_BE;

{$Else}
{$IfDef LITTLE_ENDIAN}

    Const
      AFMT_S16_NE = AFMT_S16_LE;

{$else}
  {$error "could not determine byte order"}
{$endif} {Little_Endian}
{$endif} {Big_Endian}
{$EndIf} {Byte_Order}

    (*
     *      Sample loading mechanism for internal synthesizers (/dev/sequencer)
     *      The following patch_info structure has been designed to support
     *      Gravis UltraSound. It tries to be universal format for uploading
     *      sample based patches but is probably too limited.
     *
     *      (PBD) As Hannu guessed, the GUS structure is too limited for
     *      the WaveFront, but this is the right place for a constant definition.
     *)

    Var
      Wave_Patch,
      Gus_Patch,
      WaveFront_Patch: Word;
    (*
     * The least significant byte has the same format than the GUS .PAT
     * files
     *)
    Const
      Wave_16_Bits = $1;       { bit 0 = 8 or 16 bit wave data.  }
      Wave_Unsigned = $2;      { bit 1 = Signed - Unsigned data.  }
      Wave_Looping = $4;       { bit 2 = looping enabled-1.  }
      Wave_BiDir_Loop = $8;    { bit 3 = Set is bidirectional looping.  }
      Wave_Loop_Back = $10;    { bit 4 = Set is looping backward.  }
      Wave_Sustain_On = $20;   { bit 5 = Turn sustaining on. (Env. pts. 3) }
      Wave_Envelopes = $40;    { bit 6 = Enable envelopes - 1  }
      Wave_Fast_Release = $80; { bit 7 = Shut off immediately after note off  }
                               {       (use the env_rate/env_offs fields).  }

     { Linux specific bits  }
      Wave_Vibrato = $10000;   { The vibrato info is valid  }
      Wave_Tremolo = $20000;   { The tremolo info is valid  }
      Wave_Scale = $40000;     { The scaling info is valid  }
      Wave_Fractions = $80000; { Fraction information is valid  }
     { Reserved bits  }
      Wave_Rom = $40000000;    { For future use  }
      Wave_Mulow = $20000000;  { For future use  }
     { Other bits must be zeroed  }

    (*
     * The base_freq and base_note fields are used when computing the
     * playback speed for a note. The base_note defines the tone frequency
     * which is heard if the sample is played using the base_freq as the
     * playback speed.
     *
     * The low_note and high_note fields define the minimum and maximum note
     * frequencies for which this sample is valid. It is possible to define
     * more than one samples for an instrument number at the same time. The
     * low_note and high_note fields are used to select the most suitable one.
     *
     * The fields base_note, high_note and low_note should contain
     * the note frequency multiplied by 1000. For example value for the
     * middle A is 440*1000.
     *)

    (*
     * The tremolo, vibrato and scale info are not supported yet.
     * Enable by setting the mode bits WAVE_TREMOLO, WAVE_VIBRATO or
     * WAVE_SCALE
     *)

    Type
      Patch_Info = Record
                     Key: Word;           { Use WAVE_PATCH here }
                     Device_No,           { Synthesizer number  }
                     Instr_No: Integer;   { Midi pgm#  }
                     Mode: DWord;
                     Len,                 { Size of the wave data in bytes  }
                     Loop_Start: LongInt; { Byte offsets from the beginning  }
                     Base_Freq,
                     Base_Note,
                     High_Note,
                     Low_Note: DWord;
                     Panning,             { -128=left, 127=right  }
                     Detuning: LongInt;
                    { New fields introduced in version 1.99.5  }
                    { Envelope. Enabled by mode bit WAVE_ENVELOPES   }
                     Env_Rate,                                 { GUS HW ramping rate  }
                     Env_Offset: packed array[ 0..5 ] of Byte; { 255 == 100%  }
                     Tremolo_Sweep,
                     Tremolo_Rate,
                     Tremolo_Depth,
                     Vibrato_Sweep,
                     Vibrato_Rate,
                     Vibrato_Depth: Byte;
                     Scale_Frequency: LongInt;
                     Scale_Factor: DWord;     { from 0 to 2048 or 0 to 2  }
                     Volume,
                     Fractions,
                     Reserved1: LongInt;
                     Spare: packed array[ 1..2 ] of LongInt;
                     Data: Char;  { The waveform data starts here  }
                   End;

    Var
      Maui_Patch,
      Sysex_Patch: Word;
    Type
      SysEx_Info = Record
                     Key,                { Use SYSEX_PATCH or MAUI_PATCH here  }
                     Device_No: Integer; { Synthesizer number  }
                     Len: LongInt;       { Size of the sysex data in bytes  }
                     Data: Byte;         { Sysex data starts here  }
                   End;

    (*
     * /dev/sequencer input events.
     *
     * The data written to the /dev/sequencer is a stream of events. Events
     * are records of 4 or 8 bytes. The first byte defines the size.
     * Any number of events can be written with a write call. There
     * is a set of macros for sending these events. Use these macros if you
     * want to maximize portability of your program.
     *
     * Events SEQ_WAIT, SEQ_MIDIPUTC and SEQ_ECHO. Are also input events.
     * (All input events are currently 4 bytes long. Be prepared to support
     * 8 byte events also. If you receive any event having first byte >= 128,
     * it's a 8 byte event.
     *
     * The events are documented at the end of this file.
     *
     * Normal events (4 bytes)
     * There is also a 8 byte version of most of the 4 byte events. The
     * 8 byte one is recommended.
     *)

    Const
      SEQ_NOTEOFF = 0;
      SEQ_FMNOTEOFF = SEQ_NOTEOFF;     { Just old name  }
      SEQ_NOTEON = 1;
      SEQ_FMNOTEON = SEQ_NOTEON;
      SEQ_WAIT = 2{TMR_WAIT_ABS};
      SEQ_PGMCHANGE = 3;
      SEQ_FMPGMCHANGE = SEQ_PGMCHANGE;
      SEQ_SYNCTIMER = 4{TMR_START};
      SEQ_MIDIPUTC = 5;
      SEQ_DRUMON = 6;                  {** OBSOLETE ** }
      SEQ_DRUMOFF = 7;                 {** OBSOLETE ** }
      SEQ_ECHO = 8{TMR_ECHO};          { For synching programs with output  }
      SEQ_AFTERTOUCH = 9;
      SEQ_CONTROLLER = 10;

    (******************************************
     *      Midi controller numbers
     *******************************************
     * Controllers 0 to 31 (0x00 to 0x1f) and
     * 32 to 63 (0x20 to 0x3f) are continuous
     * controllers.
     * In the MIDI 1.0 these controllers are sent using
     * two messages. Controller numbers 0 to 31 are used
     * to send the MSB and the controller numbers 32 to 63
     * are for the LSB. Note that just 7 bits are used in MIDI bytes.
     *)

      CTL_BANK_SELECT = $0;
      CTL_MODWHEEL = $1;
      CTL_BREATH = $2;
     { undefined 0x03  }
      CTL_FOOT = $4;
      CTL_PORTAMENTO_TIME = $5;
      CTL_DATA_ENTRY = $6;
      CTL_MAIN_VOLUME = $7;
      CTL_BALANCE = $8;
     { undefined 0x09  }
      CTL_PAN = $a;
      CTL_EXPRESSION = $b;
     { undefined 0x0c  }
     { undefined 0x0d  }
     { undefined 0x0e  }
     { undefined 0x0f  }
      CTL_GENERAL_PURPOSE1 = $10;
      CTL_GENERAL_PURPOSE2 = $11;
      CTL_GENERAL_PURPOSE3 = $12;
      CTL_GENERAL_PURPOSE4 = $13;
     { undefined 0x14 - 0x1f  }

     { undefined 0x20  }

     { The controller numbers 0x21 to 0x3f are reserved for the
       least significant bytes of the controllers 0x00 to 0x1f.
       These controllers are not recognised by the driver. }

     { Controllers 64 to 69 (0x40 to 0x45) are on/off switches.
       0=OFF and 127=ON (intermediate values are possible)  }
      CTL_DAMPER_PEDAL = $40;
      CTL_SUSTAIN = $40; { Alias }
      CTL_HOLD = $40;    { Alias }
      CTL_PORTAMENTO = $41;
      CTL_SOSTENUTO = $42;
      CTL_SOFT_PEDAL = $43;
     { undefined 0x44  }
      CTL_HOLD2 = $45;
     { undefined 0x46 - 0x4f  }
      CTL_GENERAL_PURPOSE5 = $50;
      CTL_GENERAL_PURPOSE6 = $51;
      CTL_GENERAL_PURPOSE7 = $52;
      CTL_GENERAL_PURPOSE8 = $53;
     { undefined 0x54 - 0x5a  }
      CTL_EXT_EFF_DEPTH = $5b;
      CTL_TREMOLO_DEPTH = $5c;
      CTL_CHORUS_DEPTH = $5d;
      CTL_DETUNE_DEPTH = $5e;
      CTL_CELESTE_DEPTH = $5e; { Alias for the above one  }
      CTL_PHASER_DEPTH = $5f;
      CTL_DATA_INCREMENT = $60;
      CTL_DATA_DECREMENT = $61;
      CTL_NONREG_PARM_NUM_LSB = $62;
      CTL_NONREG_PARM_NUM_MSB = $63;
      CTL_REGIST_PARM_NUM_LSB = $64;
      CTL_REGIST_PARM_NUM_MSB = $65;
     { undefined 0x66 - 0x78  }
     { reserved 0x79 - 0x7f  }

     { Pseudo controllers (not midi compatible)  }
      CTRL_PITCH_BENDER = 255;
      CTRL_PITCH_BENDER_RANGE = 254;
      CTRL_EXPRESSION = 253;  { Obsolete  }
      CTRL_MAIN_VOLUME = 252; { Obsolete  }
      SEQ_BALANCE = 11;
      SEQ_VOLMODE = 12;

    (*
     * Volume mode decides how volumes are used
     *)

      VOL_METHOD_ADAGIO = 1;
      VOL_METHOD_LINEAR = 2;

    (*
     * Note! SEQ_WAIT, SEQ_MIDIPUTC and SEQ_ECHO are used also as
     *       input events.
     *)

    (*
     * Event codes 0xf0 to 0xfc are reserved for future extensions.
     *)

      SEQ_FULLSIZE = $fd; { Long events  }

    (*
     *      SEQ_FULLSIZE events are used for loading patches/samples to the
     *      synthesizer devices. These events are passed directly to the driver
     *      of the associated synthesizer device. There is no limit to the size
     *      of the extended events. These events are not queued but executed
     *      immediately when the write() is called (execution can take several
     *      seconds of time).
     *
     *      When a SEQ_FULLSIZE message is written to the device, it must
     *      be written using exactly one write() call. Other events cannot
     *      be mixed to the same write.
     *
     *      For FM synths (YM3812/OPL3) use struct sbi_instrument and write it to the
     *      /dev/sequencer. Don't write other data together with the instrument structure
     *      Set the key field of the structure to FM_PATCH. The device field is used to
     *      route the patch to the corresponding device.
     *
     *      For wave table use struct patch_info. Initialize the key field
     *      to WAVE_PATCH.
     *)


      SEQ_PRIVATE = $fe;  { Low level HW dependent events (8 bytes)  }
      SEQ_EXTENDED = $ff; { Extended events (8 bytes) OBSOLETE  }

    (*
     * Record for FM patches
     *)

    Type
      sbi_instr_data = packed array[ 0 .. 31 ] of byte;

    Var
      FM_Patch,
      OPL3_Patch: Word;
    Type
      sbi_instrument = record
                         Key: Word;                { FM_PATCH or OPL3_PATCH  }
                         Device: Integer;          { Synth# (0-4) }
                         Channel: LongInt;         { Program# to be initialized }
                         _Operator: Sbi_Instr_Data; { Register settings for operator cells (.SBI format) }
                       end;

    Const
      Synth_Type_FM = 0;
      Synth_Type_Smaple = 1;
      Synth_Type_MIDI = 2;                 { Midi interface  }
      FM_Type_Adlib = $0;
      FM_type_Opl3 = $1;
      MIDI_Type_MPU401 = $401;
      Sample_Type_Basic = $10;
      Sample_Type_GUS = Sample_Type_Basic;
      Sample_Type_WaveFront = $11;
      Synth_Cap_PercMode = $1;             { No longer used  }
      Synth_Cap_OPL3 = $2;                 { Set if OPL3 supported  }
      Synth_Cap_Input = $4;                { Input (MIDI) device  }
    Type
      synth_info = record { Read only  }
                     name: packed array [ 1..30 ] of Char;
                     Device,                               { 0-N. INITIALIZE BEFORE CALLING  }
                     Synth_Type,
                     Synth_SubType,
                     Perc_Mode,                { No longer supported  }
                     NR_Voices,
                     NR_Drums,                 { Obsolete field  }
                     Instr_Bank_Size: LongInt;
                     Capabilities: DWord;
                     Dummies: packed array [ 1..19 ] of LongInt; { Reserve space  }
                   end;
      sound_timer_info = record
                           name: packed array[ 1 .. 32 ] of char;
                           caps: longint;
                         end;

    Const
      MIDI_CAP_MPU401 = 1; { MPU-401 intelligent mode  }

    Type
      midi_info = record
                    name: packed array[ 1 .. 30 ] of char;
                    device: longint;      { 0-N. INITIALIZE BEFORE CALLING  }
                    capabilities: dword;  { To be defined later  }
                    dev_type: longint;
                    dummies: packed array[ 0 .. 17 ] of longint; { Reserve space  }
                  end;

    (********************************************
     * ioctl commands for the /dev/midi##
     *)

      mpu_command_rec = record
                          cmd: byte;
                          nr_args,
                          nr_returns: char;
                          data: packed array[ 0 .. 29 ] of byte;
                        end;

    function SNDCTL_MIDI_PRETIME: longint;

    function SNDCTL_MIDI_MPUMODE: longint;

    function SNDCTL_MIDI_MPUCMD: longint;

   (********************************************
    * IOCTL commands for /dev/dsp and /dev/audio
    *)

    function SNDCTL_DSP_RESET: longint;

    function SNDCTL_DSP_SYNC: longint;

    function SNDCTL_DSP_SPEED: longint;

    function SNDCTL_DSP_STEREO: longint;

    function SNDCTL_DSP_GETBLKSIZE: longint;

    Var
      SNDCTL_DSP_SAMPLESIZE: LongInt;

    function SNDCTL_DSP_CHANNELS: longint;

    Var
      SOUND_PCM_WRITE_CHANNELS: LongInt;

    function SOUND_PCM_WRITE_FILTER: longint;

    function SNDCTL_DSP_POST: longint;

    function SNDCTL_DSP_SUBDIVIDE: longint;

    function SNDCTL_DSP_SETFRAGMENT: longint;

   { Audio data formats (Note! U8=8 and S16_LE=16 for compatibility)  }

    function SNDCTL_DSP_GETFMTS: longint; { Returns a mask  }

    function SNDCTL_DSP_SETFMT: longint; { Selects ONE fmt }


    Const
      AFMT_QUERY = $0;     { Return current fmt  }
      AFMT_MU_LAW = $1;
      AFMT_A_LAW = $2;
      AFMT_IMA_ADPCM = $4;
      AFMT_U8 = $8;
      AFMT_S16_LE = $10;   { Little endian signed 16 }
      AFMT_S16_BE = $20;   { Big endian signed 16  }
      AFMT_S8 = $40;
      AFMT_U16_LE = $80;   { Little endian U16  }
      AFMT_U16_BE = $100;  { Big endian U16  }
      AFMT_MPEG = $200;    { MPEG (2) audio  }
      AFMT_AC3 = $400;     { Dolby Digital AC3  }

     (*
      * Buffer status queries.
      *)

    type
      audio_buf_info = record
                         Fragments,      { # of available fragments (partially usend ones not counted)  }
                         FragsTotal,     { Total # of fragments allocated  }
                         FragSize,       { Size of a fragment in bytes  }
                         Bytes: LongInt; { Available space in bytes (includes partially used fragments)  }
                        { Note! 'bytes' could be more than fragments*fragsize  }
                       end;

    function SNDCTL_DSP_GETOSPACE: longint;

    function SNDCTL_DSP_GETISPACE: longint;

    function SNDCTL_DSP_NONBLOCK: longint;

    function SNDCTL_DSP_GETCAPS: longint;


    Const
      DSP_CAP_REVISION = $ff;  { Bits for revision level (0 to 255)  }
      DSP_CAP_DUPLEX = $100;   { Full duplex record/playback  }
      DSP_CAP_REALTIME = $200; { Real time capability  }
      DSP_CAP_BATCH = $400;    { Device has some kind of internal buffers which may
                                 cause some delays and  decrease precision of timing  }
      DSP_CAP_COPROC = $800;   { Has a coprocessor
                                 Sometimes it's a DSP  but usually not  }

      DSP_CAP_TRIGGER = $1000; { Supports SETTRIGGER  }
      DSP_CAP_MMAP = $2000;    { Supports mmap()  }
      DSP_CAP_MULTI = $4000;   { support multiple open  }
      DSP_CAP_BIND = $8000;    { channel binding to front/rear/cneter/lfe  }

    function SNDCTL_DSP_GETTRIGGER: longint;

    function SNDCTL_DSP_SETTRIGGER: longint;

    const
      PCM_ENABLE_INPUT = $1;
      PCM_ENABLE_OUTPUT = $2;

    type
      count_info = record
                     bytes,        { Total # of bytes processed  }
                     blocks,       { # of fragment transitions since last time  }
                     ptr: longint; { Current DMA pointer value  }
                   end;

    function SNDCTL_DSP_GETIPTR: longint;

    function SNDCTL_DSP_GETOPTR: longint;

    type
      buffmem_desc = record
                       buffer : PDWord;
                       size: longint;
                     end;

    function SNDCTL_DSP_MAPINBUF: longint;

    function SNDCTL_DSP_MAPOUTBUF: longint;

    function SNDCTL_DSP_SETSYNCRO: longint;

    function SNDCTL_DSP_SETDUPLEX: longint;

    function SNDCTL_DSP_GETODELAY: longint;

    function SNDCTL_DSP_GETCHANNELMASK: longint;

    function SNDCTL_DSP_BIND_CHANNEL: longint;

    const
      DSP_BIND_QUERY = $0;
      DSP_BIND_FRONT = $1;
      DSP_BIND_SURR = $2;
      DSP_BIND_CENTER_LFE = $4;
      DSP_BIND_HANDSET = $8;
      DSP_BIND_MIC = $10;
      DSP_BIND_MODEM1 = $20;
      DSP_BIND_MODEM2 = $40;
      DSP_BIND_I2S = $80;
      DSP_BIND_SPDIF = $100;

    function SNDCTL_DSP_SETSPDIF: longint;

    function SNDCTL_DSP_GETSPDIF: longint;

    const
      SPDIF_PRO = $1;
      SPDIF_N_AUD = $2;
      SPDIF_COPY = $4;
      SPDIF_PRE = $8;
      SPDIF_CC = $7f0;
      SPDIF_L = $800;
      SPDIF_DRS = $4000;
      SPDIF_V = $8000;

    (*
     * Application's profile defines the way how playback underrun situations should be handled.
     *
     *      APF_NORMAL (the default) and APF_NETWORK make the driver to cleanup the
     *      playback buffer whenever an underrun occurs. This consumes some time
     *      prevents looping the existing buffer.
     *      APF_CPUINTENS is intended to be set by CPU intensive applications which
     *      are likely to run out of time occasionally. In this mode the buffer cleanup is
     *      disabled which saves CPU time but also let's the previous buffer content to
     *      be played during the "pause" after the underrun.
     *)

    function SNDCTL_DSP_PROFILE: longint;

    Const
      APF_NORMAL = 0;    { Normal applications  }
      APF_NETWORK = 1;   { Underruns probably caused by an "external" delay  }
      APF_CPUINTENS = 2; { Underruns probably caused by "overheating" the CPU  }

    function SOUND_PCM_READ_RATE: longint;

    function SOUND_PCM_READ_CHANNELS: longint;

    function SOUND_PCM_READ_BITS: longint;

    function SOUND_PCM_READ_FILTER: longint;

    Var
     { Some alias names  }
      SOUND_PCM_WRITE_BITS,
      SOUND_PCM_WRITE_RATE,
      SOUND_PCM_POST,
      SOUND_PCM_RESET,
      SOUND_PCM_SYNC,
      SOUND_PCM_SUBDIVIDE,
      SOUND_PCM_SETFRAGMENT,
      SOUND_PCM_GETFMTS,
      SOUND_PCM_SETFMT,
      SOUND_PCM_GETOSPACE,
      SOUND_PCM_GETISPACE,
      SOUND_PCM_NONBLOCK,
      SOUND_PCM_GETCAPS,
      SOUND_PCM_GETTRIGGER,
      SOUND_PCM_SETTRIGGER,
      SOUND_PCM_SETSYNCRO,
      SOUND_PCM_GETIPTR,
      SOUND_PCM_GETOPTR,
      SOUND_PCM_MAPINBUF,
      SOUND_PCM_MAPOUTBUF: LongInt;

    (*
     * ioctl calls to be used in communication with coprocessors and
     * DSP chips.
     *)

    Const
      CPF_None = $0;
      CPF_First = $1; { First block  }
      CPF_Last = $2;  { Last block  }
    Type
      copr_buffer = record
                      Command,       { Set to 0 if not used  }
                      Flags,
                      Len,
                      Offs: LongInt; { If required by the device (0 if not used)  }
                      Data: packed array[ 0..3999 ] of Byte; { NOTE! 4000 is not 4k  }
                    end;
      copr_debug_buf = record
                         command,      { Used internally. Set to 0  }
                         parm1,
                         parm2,
                         flags,
                         len: longint; { Length of data in bytes  }
                       end;
      copr_msg = record
                   len: longint;
                   data: packed array[ 0 .. 3999 ] of byte;
                 end;

    function SNDCTL_COPR_RESET: longint;

    function SNDCTL_COPR_LOAD: longint;

    function SNDCTL_COPR_RDATA: longint;

    function SNDCTL_COPR_RCODE: longint;

    function SNDCTL_COPR_WDATA: longint;

    function SNDCTL_COPR_WCODE: longint;

    function SNDCTL_COPR_RUN: longint;

    function SNDCTL_COPR_HALT: longint;

    function SNDCTL_COPR_SENDMSG: longint;

    function SNDCTL_COPR_RCVMSG: longint;

   (*********************************************
    * IOCTL commands for /dev/mixer
    *)

    (*
     * Mixer devices
     *
     * There can be up to 20 different analog mixer channels. The
     * SOUND_MIXER_NRDEVICES gives the currently supported maximum.
     * The SOUND_MIXER_READ_DEVMASK returns a bitmask which tells
     * the devices supported by the particular mixer.
     *)
    Const
      SOUND_MIXER_NRDEVICES = 25;
      SOUND_MIXER_VOLUME = 0;
      SOUND_MIXER_BASS = 1;
      SOUND_MIXER_TREBLE = 2;
      SOUND_MIXER_SYNTH = 3;
      SOUND_MIXER_PCM = 4;
      SOUND_MIXER_SPEAKER = 5;
      SOUND_MIXER_LINE = 6;
      SOUND_MIXER_MIC = 7;
      SOUND_MIXER_CD = 8;
      SOUND_MIXER_IMIX = 9;       {  Recording monitor   }
      SOUND_MIXER_ALTPCM = 10;
      SOUND_MIXER_RECLEV = 11;    { Recording level  }
      SOUND_MIXER_IGAIN = 12;     { Input gain  }
      SOUND_MIXER_OGAIN = 13;     { Output gain  }
    (*
     * The AD1848 codec and compatibles have three line level inputs
     * (line, aux1 and aux2). Since each card manufacturer have assigned
     * different meanings to these inputs, it's inpractical to assign
     * specific meanings (line, cd, synth etc.) to them.
     *)
      SOUND_MIXER_LINE1 = 14;     { Input source 1  (aux1)  }
      SOUND_MIXER_LINE2 = 15;     { Input source 2  (aux2)  }
      SOUND_MIXER_LINE3 = 16;     { Input source 3  (line)  }
      SOUND_MIXER_DIGITAL1 = 17;  { Digital (input) 1  }
      SOUND_MIXER_DIGITAL2 = 18;  { Digital (input) 2  }
      SOUND_MIXER_DIGITAL3 = 19;  { Digital (input) 3  }
      SOUND_MIXER_PHONEIN = 20;   { Phone input  }
      SOUND_MIXER_PHONEOUT = 21;  { Phone output  }
      SOUND_MIXER_VIDEO = 22;     { Video/TV (audio) in  }
      SOUND_MIXER_RADIO = 23;     { Radio in  }
      SOUND_MIXER_MONITOR = 24;   { Monitor (usually mic) volume  }
     { Some on/off settings (SOUND_SPECIAL_MIN - SOUND_SPECIAL_MAX)  }
     { Not counted to SOUND_MIXER_NRDEVICES, but use the same number space  }
      SOUND_ONOFF_MIN = 28;
      SOUND_ONOFF_MAX = 30;
     { Note! Number 31 cannot be used since the sign bit is reserved  }
      SOUND_MIXER_NONE = 31;

    (*
     * The following unsupported macros are no longer functional.
     * Use SOUND_MIXER_PRIVATE# macros in future.
     *)

      SOUND_MIXER_ENHANCE = SOUND_MIXER_NONE;
      SOUND_MIXER_MUTE = SOUND_MIXER_NONE;
      SOUND_MIXER_LOUD = SOUND_MIXER_NONE;

{$IfDef Translated}
#define SOUND_DEVICE_LABELS     {"Vol  ", "Bass ", "Trebl", "Synth", "Pcm  ", "Spkr ", "Line ", \
                                 "Mic  ", "CD   ", "Mix  ", "Pcm2 ", "Rec  ", "IGain", "OGain", \
                                 "Line1", "Line2", "Line3", "Digital1", "Digital2", "Digital3", \
                                 "PhoneIn", "PhoneOut", "Video", "Radio", "Monitor"}

#define SOUND_DEVICE_NAMES      {"vol", "bass", "treble", "synth", "pcm", "speaker", "line", \
                                 "mic", "cd", "mix", "pcm2", "rec", "igain", "ogain", \
                                 "line1", "line2", "line3", "dig1", "dig2", "dig3", \
                                 "phin", "phout", "video", "radio", "monitor"}
{$EndIf}

    Const
     { Device bitmask identifiers }
      SOUND_MIXER_RECSRC = $ff;     { Arg contains a bit for each recording source  }
      SOUND_MIXER_DEVMASK = $fe;    { Arg contains a bit for each supported device  }
      SOUND_MIXER_RECMASK = $fd;    { Arg contains a bit for each supported recording source  }
      SOUND_MIXER_CAPS = $fc;
      SOUND_CAP_EXCL_INPUT = $1;    { Only one recording source at a time  }
      SOUND_MIXER_STEREODEVS = $fb; { Mixer channels supporting stereo  }
      SOUND_MIXER_OUTSRC = $fa;     { Arg contains a bit for each input source to output  }
      SOUND_MIXER_OUTMASK = $f9;    { Arg contains a bit for each supported input source to output  }

    {   Device mask bits         }

      SOUND_MASK_VOLUME = 1 shl SOUND_MIXER_VOLUME;
      SOUND_MASK_BASS = 1 shl SOUND_MIXER_BASS;
      SOUND_MASK_TREBLE = 1 shl SOUND_MIXER_TREBLE;
      SOUND_MASK_SYNTH = 1 shl SOUND_MIXER_SYNTH;
      SOUND_MASK_PCM = 1 shl SOUND_MIXER_PCM;
      SOUND_MASK_SPEAKER = 1 shl SOUND_MIXER_SPEAKER;
      SOUND_MASK_LINE = 1 shl SOUND_MIXER_LINE;
      SOUND_MASK_MIC = 1 shl SOUND_MIXER_MIC;
      SOUND_MASK_CD = 1 shl SOUND_MIXER_CD;
      SOUND_MASK_IMIX = 1 shl SOUND_MIXER_IMIX;
      SOUND_MASK_ALTPCM = 1 shl SOUND_MIXER_ALTPCM;
      SOUND_MASK_RECLEV = 1 shl SOUND_MIXER_RECLEV;
      SOUND_MASK_IGAIN = 1 shl SOUND_MIXER_IGAIN;
      SOUND_MASK_OGAIN = 1 shl SOUND_MIXER_OGAIN;
      SOUND_MASK_LINE1 = 1 shl SOUND_MIXER_LINE1;
      SOUND_MASK_LINE2 = 1 shl SOUND_MIXER_LINE2;
      SOUND_MASK_LINE3 = 1 shl SOUND_MIXER_LINE3;
      SOUND_MASK_DIGITAL1 = 1 shl SOUND_MIXER_DIGITAL1;
      SOUND_MASK_DIGITAL2 = 1 shl SOUND_MIXER_DIGITAL2;
      SOUND_MASK_DIGITAL3 = 1 shl SOUND_MIXER_DIGITAL3;
      SOUND_MASK_PHONEIN = 1 shl SOUND_MIXER_PHONEIN;
      SOUND_MASK_PHONEOUT = 1 shl SOUND_MIXER_PHONEOUT;
      SOUND_MASK_RADIO = 1 shl SOUND_MIXER_RADIO;
      SOUND_MASK_VIDEO = 1 shl SOUND_MIXER_VIDEO;
      SOUND_MASK_MONITOR = 1 shl SOUND_MIXER_MONITOR;

    { Obsolete macros  }
      SOUND_MASK_MUTE = 1 shl SOUND_MIXER_MUTE;
      SOUND_MASK_ENHANCE = 1 shl SOUND_MIXER_ENHANCE;
      SOUND_MASK_LOUD = 1 shl SOUND_MIXER_LOUD;

    function MIXER_READ( dev: longint ): longint;

    function SOUND_MIXER_READ_VOLUME: longint;
    function SOUND_MIXER_READ_BASS: longint;
    function SOUND_MIXER_READ_TREBLE: longint;
    function SOUND_MIXER_READ_SYNTH: longint;
    function SOUND_MIXER_READ_PCM: longint;
    function SOUND_MIXER_READ_SPEAKER: longint;
    function SOUND_MIXER_READ_LINE: longint;
    function SOUND_MIXER_READ_MIC: longint;
    function SOUND_MIXER_READ_CD: longint;
    function SOUND_MIXER_READ_IMIX: longint;
    function SOUND_MIXER_READ_ALTPCM: longint;
    function SOUND_MIXER_READ_RECLEV: longint;
    function SOUND_MIXER_READ_IGAIN: longint;
    function SOUND_MIXER_READ_OGAIN: longint;
    function SOUND_MIXER_READ_LINE1: longint;
    function SOUND_MIXER_READ_LINE2: longint;
    function SOUND_MIXER_READ_LINE3: longint;

   { Obsolete macros  }
    function SOUND_MIXER_READ_MUTE: longint;
    function SOUND_MIXER_READ_ENHANCE: longint;
    function SOUND_MIXER_READ_LOUD: longint;

    function SOUND_MIXER_READ_RECSRC: longint;
    function SOUND_MIXER_READ_DEVMASK: longint;
    function SOUND_MIXER_READ_RECMASK: longint;
    function SOUND_MIXER_READ_STEREODEVS: longint;
    function SOUND_MIXER_READ_CAPS: longint;

    function MIXER_WRITE( dev: longint ): longint;
    function SOUND_MIXER_WRITE_VOLUME: longint;
    function SOUND_MIXER_WRITE_BASS: longint;
    function SOUND_MIXER_WRITE_TREBLE: longint;
    function SOUND_MIXER_WRITE_SYNTH: longint;
    function SOUND_MIXER_WRITE_PCM: longint;
    function SOUND_MIXER_WRITE_SPEAKER: longint;
    function SOUND_MIXER_WRITE_LINE: longint;
    function SOUND_MIXER_WRITE_MIC: longint;
    function SOUND_MIXER_WRITE_CD: longint;
    function SOUND_MIXER_WRITE_IMIX: longint;
    function SOUND_MIXER_WRITE_ALTPCM: longint;
    function SOUND_MIXER_WRITE_RECLEV: longint;
    function SOUND_MIXER_WRITE_IGAIN: longint;
    function SOUND_MIXER_WRITE_OGAIN: longint;
    function SOUND_MIXER_WRITE_LINE1: longint;
    function SOUND_MIXER_WRITE_LINE2: longint;
    function SOUND_MIXER_WRITE_LINE3: longint;

   { Obsolete macros  }
    function SOUND_MIXER_WRITE_MUTE: longint;
    function SOUND_MIXER_WRITE_ENHANCE: longint;
    function SOUND_MIXER_WRITE_LOUD: longint;

    function SOUND_MIXER_WRITE_RECSRC: longint;

    Type
      mixer_info = record
                     id: packed array[ 0 .. 15 ] of char;
                     name: packed array[ 0 .. 31 ] of char;
                     modify_counter: longint;
                     fillers: packed array[ 0 .. 9 ] of longint;
                   end;
      _old_mixer_info = record { Obsolete  }
                          id: packed array[ 0 .. 15 ] of char;
                          name: packed array[ 0 .. 31 ] of char;
                        end;

    function SOUND_MIXER_INFO: longint;
    function SOUND_OLD_MIXER_INFO: longint;

    (*
     * A mechanism for accessing "proprietary" mixer features. This method
     * permits passing 128 bytes of arbitrary data between a mixer application
     * and the mixer driver. Interpretation of the record is defined by
     * the particular mixer driver.
     *)

    Type
      mixer_record = packed array[ 0 .. 127 ] of byte;

    function SOUND_MIXER_ACCESS: longint;

    (*
     * Two ioctls for special souncard function
     *)

    function SOUND_MIXER_AGC: longint;
    function SOUND_MIXER_3DSE: longint;

    (*
     * The SOUND_MIXER_PRIVATE# commands can be redefined by low level drivers.
     * These features can be used when accessing device specific features.
     *)
    function SOUND_MIXER_PRIVATE1: longint;
    function SOUND_MIXER_PRIVATE2: longint;
    function SOUND_MIXER_PRIVATE3: longint;
    function SOUND_MIXER_PRIVATE4: longint;
    function SOUND_MIXER_PRIVATE5: longint;

    (*
     * SOUND_MIXER_GETLEVELS and SOUND_MIXER_SETLEVELS calls can be used
     * for querying current mixer settings from the driver and for loading
     * default volume settings _prior_ activating the mixer (loading
     * doesn't affect current state of the mixer hardware). These calls
     * are for internal use only.
     *)

    Type
      mixer_vol_table = record
                          num: longint;          { Index to volume table  }
                          name: packed array[ 0 .. 31 ] of char;
                          levels : array[ 0 .. 31 ] of longint;
                        end;

    function SOUND_MIXER_GETLEVELS: longint;
    function SOUND_MIXER_SETLEVELS: longint;

    (*
     * An ioctl for identifying the driver version. It will return value
     * of the SOUND_VERSION macro used when compiling the driver.
     * This call was introduced in OSS version 3.6 and it will not work
     * with earlier versions (returns EINVAL).
     *)

    function OSS_GETVERSION: longint;

    (*
     * Level 2 event types for /dev/sequencer
     *)

    (*
     * The 4 most significant bits of byte 0 specify the class of
     * the event:
     *
     *      0x8X = system level events,
     *      0x9X = device/port specific events, event[1] = device/port,
     *              The last 4 bits give the subtype:
     *                      0x02    = Channel event (event[3] = chn).
     *                      0x01    = note event (event[4] = note).
     *                      (0x01 is not used alone but always with bit 0x02).
     *             event[2] = MIDI message code (0x80=note off etc.)
     *
     *)

    Const
      EV_SEQ_LOCAL = $80;
      EV_TIMING = $81;
      EV_CHN_COMMON = $92;
      EV_CHN_VOICE = $93;
      EV_SYSEX = $94;

    (*
     * Event types 200 to 220 are reserved for application use.
     * These numbers will not be used by the driver.
     *)

    (*
     * Events for event type EV_CHN_VOICE
     *)

      MIDI_NOTEOFF = $80;
      MIDI_NOTEON = $90;
      MIDI_KEY_PRESSURE = $A0;

    (*
     * Events for event type EV_CHN_COMMON
     *)

      MIDI_CTL_CHANGE = $B0;
      MIDI_PGM_CHANGE = $C0;
      MIDI_CHN_PRESSURE = $D0;
      MIDI_PITCH_BEND = $E0;
      MIDI_SYSTEM_PREFIX = $F0;

    (*
     * Timer event types
     *)

      TMR_WAIT_REL = 1; { Time relative to the prev time  }
      TMR_WAIT_ABS = 2; { Absolute time since TMR_START  }
      TMR_STOP = 3;
      TMR_START = 4;
      TMR_CONTINUE = 5;
      TMR_TEMPO = 6;
      TMR_ECHO = 8;
      TMR_CLOCK = 9;    { MIDI clock  }
      TMR_SPP = 10;     { Song position pointer  }
      TMR_TIMESIG = 11; { Time signature  }

    (*
     *      Local event types
     *)

      LOCL_STARTAUDIO = 1;

    (*
     *      Some convenience macros to simplify programming of the
     *      /dev/sequencer interface
     *
     *      This is a legacy interface for applications written against
     *      the OSSlib-3.8 style interface. It is no longer possible
     *      to actually link against OSSlib with this header, but we
     *      still provide these macros for programs using them.
     *
     *      If you want to use OSSlib, it is recommended that you get
     *      the GPL version of OSS-4.x and build against that version
     *      of the header.
     *
     *      We redefine the extern keyword so that make headers_check
     *      does not complain about SEQ_USE_EXTBUF.
     *)

    function SEQ_DECLAREBUF: longint;

    procedure seqbuf_dump; cdecl;

{ This function must be provided by programs  }
// #define SEQ_PM_DEFINES int __foo_bar___

// #define SEQ_LOAD_GMINSTR(dev, instr)
// #define SEQ_LOAD_GMDRUM(dev, drum)

// #define _SEQ_EXTERN extern

    Function Seq_Use_ExtBuf: LongInt;

{$ifndef USE_SIMPLE_MACROS}

    (* Sample seqbuf_dump() implementation:
     *
     *  SEQ_DEFINEBUF (2048);   -- Defines a buffer for 2048 bytes
     *
     *  int seqfd;              -- The file descriptor for /dev/sequencer.
     *
     *  void
     *  seqbuf_dump ()
     *
     *    if (_seqbufptr)
     *      if (write (seqfd, _seqbuf, _seqbufptr) == -1)
     *
     *          perror ("write /dev/sequencer");
     *          exit (-1);
     *
     *    _seqbufptr = 0;
     *
     *)

// #define SEQ_DEFINEBUF(len)              unsigned char _seqbuf[len]; int _seqbuflen = len;int _seqbufptr = 0

    Function _Seq_NeedBuf( Len: DWord ): LongInt;

    Function _Seq_AdvBuf( Len: DWord ): LongInt;

// #define SEQ_DUMPBUF                     seqbuf_dump
{$else}

    (*
     * This variation of the sequencer macros is used just to format one event
     * using fixed buffer.
     *
     * The program using the macro library must define the following macros before
     * using this library.
     *
     * #define _seqbuf           name of the buffer (unsigned char[])
     * #define _SEQ_ADVBUF(len)  If the applic needs to know the exact
     *                           size of the event, this macro can be used.
     *                           Otherwise this must be defined as empty.
     * #define _seqbufptr                Define the name of index variable or 0 if
     *                           not required.
     *)

    Function _Seq_NeedBuf( Len: DWord ): LongInt;

{$endif}

//#define SEQ_VOLUME_MODE(dev, mode)      {_SEQ_NEEDBUF(8);\
//                                        _seqbuf[_seqbufptr] = SEQ_EXTENDED;\
//                                        _seqbuf[_seqbufptr+1] = SEQ_VOLMODE;\
//                                        _seqbuf[_seqbufptr+2] = (dev);\
//                                        _seqbuf[_seqbufptr+3] = (mode);\
//                                        _seqbuf[_seqbufptr+4] = 0;\
//                                        _seqbuf[_seqbufptr+5] = 0;\
//                                        _seqbuf[_seqbufptr+6] = 0;\
//                                        _seqbuf[_seqbufptr+7] = 0;\
//                                        _SEQ_ADVBUF(8);}

    (*
     * Midi voice messages
     *)

    Function _Chn_Voice( Dev, Event, Chn, Note, Parm: LongInt ): LongInt;

    Function Seq_Start_Note( Dev, Chn, Note, Vol: LongInt ): LongInt;

    function SEQ_STOP_NOTE( dev, chn, note, vol: longint ): longint;

    function SEQ_KEY_PRESSURE( dev, chn, note, pressure: longint ): longint;

    (*
     * Midi channel messages
     *)

    Function _Chn_Common( Dev, Event, Chn, P1, P2, W4: LongInt ): LongInt;

    (*
     * SEQ_SYSEX permits sending of sysex messages. (It may look that it permits
     * sending any MIDI bytes but it's absolutely not possible. Trying to do
     * so _will_ cause problems with MPU401 intelligent mode).
     *
     * Sysex messages are sent in blocks of 1 to 6 bytes. Longer messages must be
     * sent by calling SEQ_SYSEX() several times (there must be no other events
     * between them). First sysex fragment must have 0xf0 in the first byte
     * and the last byte (buf[len-1] of the last fragment must be 0xf7. No byte
     * between these sysex start and end markers cannot be larger than 0x7f. Also
     * lengths of each fragments (except the last one) must be 6.
     *
     * Breaking the above rules may work with some MIDI ports but is likely to
     * cause fatal problems with some other devices (such as MPU401).
     *)

//#define SEQ_SYSEX(dev, buf, len) \
//                                        {int ii, ll=(len); \
//                                         unsigned char *bufp=buf;\
//                                         if (ll>6)ll=6;\
//                                        _SEQ_NEEDBUF(8);\
//                                        _seqbuf[_seqbufptr] = EV_SYSEX;\
//                                        _seqbuf[_seqbufptr+1] = (dev);\
//                                        for(ii=0;ii<ll;ii++)\
//                                           _seqbuf[_seqbufptr+ii+2] = bufp[ii];\
//                                        for(ii=ll;ii<6;ii++)\
//                                           _seqbuf[_seqbufptr+ii+2] = 0xff;\
//                                        _SEQ_ADVBUF(8);}
//
//#define SEQ_CHN_PRESSURE(dev, chn, pressure) \
//                _CHN_COMMON(dev, MIDI_CHN_PRESSURE, chn, pressure, 0, 0)

    Function Seq_Set_Patch( Dev, Chn, Patch: LongInt ): LongInt;

    function SEQ_PGM_CHANGE(dev,chn,patch : longint) : longint;

    function SEQ_CONTROL(dev,chn,controller,value : longint) : longint;

    function SEQ_BENDER(dev,chn,value : longint) : longint;

    Function Seq_V2_X_Control( Dev, Voice, Controller, Value: LongInt ): LongInt;

    (*
     * The following 5 macros are incorrectly implemented and obsolete.
     * Use SEQ_BENDER and SEQ_CONTROL (with proper controller) instead.
     *)

    Function Seq_PitchBend( Dev, Voice, Value: LongInt ): LongInt;

    function SEQ_BENDER_RANGE( dev, voice, value: longint ): longint;

    function SEQ_EXPRESSION( dev, voice, value: longint ): longint;

    Function Seq_Main_Volume( Dev, Voice, Value: LongInt ): LongInt;

    function SEQ_PANNING( dev, voice, pos: longint ): longint;

    (*
     * Timing and synchronization macros
     *)

    Function _Timer_Event( Ev, Parm: LongInt ): LongInt;

    Function Seq_Start_Timer: LongInt;

    function SEQ_STOP_TIMER: longint;

    function SEQ_CONTINUE_TIMER: longint;

    function SEQ_WAIT_TIME( ticks: longint ): longint;

    function SEQ_DELTA_TIME( ticks: longint ): longint;

    function SEQ_ECHO_BACK( key: longint ): longint;

    function SEQ_SET_TEMPO( value: longint ): longint;

    function SEQ_SONGPOS( pos: longint ): longint;

    function SEQ_TIME_SIGNATURE( sig: longint ): longint;

    (*
     * Local control events
     *)

    Function _Local_Event( EV, Parm: LongInt ): LongInt;

    Function Seq_PlayAudio( DevMask: LongInt ): LongInt;

    (*
     * Events for the level 1 interface only
     *)

    Function Seq_MIDIOut( Device, Byte: LongInt ): LongInt;

    (*
     * Patch loading.
     *)

    Function Seq_WrPatch( PatchX, Len: LongInt ): LongInt;


    Function Seq_WrPatch2( PatchX, Len: LongInt ): LongInt;

{-----------------------------------------------------------------------------}

  Implementation

    Const
      External_Library = '?';

    function _SIO( X: Char; y: longint ): longint;
      begin
        _SIO := longint ( ( SIOC_VOID or ( Ord( x ) shl 8 ) ) or y );
      end;

    function _SIOR( x: Char; y: LongInt; t: Word ): longint;
      begin
        _SIOR := longint( ( ( SIOC_OUT or ( ( t and SIOCPARM_MASK ) shl 16 ) ) or ( Ord( x ) shl 8 ) ) or y );
      end;

    function _SIOW( x: Char; y: LongInt; t: Word ): longint;
      begin
        _SIOW := longint( ( ( SIOC_IN or ( ( t and SIOCPARM_MASK ) shl 16 ) ) or ( Ord( x ) shl 8 ) ) or y );
      end;

    function _SIOWR( x: Char; y: LongInt; t: Word ): longint;
      begin
        _SIOWR := longint( ( ( SIOC_INOUT or ( ( t and SIOCPARM_MASK ) shl 16 ) ) or ( Ord( x ) shl 8 ) ) or y );
      end;

    function _SIOC_SIZE( x: longint ): longint;
      begin
        _SIOC_SIZE := ( x shr 16 ) and SIOCPARM_MASK;
      end;

    function _SIOC_DIR( x: longint ): longint;
      begin
        _SIOC_DIR := x and $f0000000;
      end;

    function SNDCTL_SEQ_RESET: longint;
      begin
        SNDCTL_SEQ_RESET := _SIO( 'Q', 0 );
      end;

    function SNDCTL_SEQ_SYNC: longint;
      begin
        SNDCTL_SEQ_SYNC := _SIO( 'Q', 1 );
      end;

    Function SndCtl_Synth_Info: LongInt;
      Begin
        SNDCTL_SYNTH_INFO := _SIOWR( 'Q', 2, SizeOf( synth_info ) );
      End;

    function SNDCTL_SEQ_CTRLRATE: longint;
      begin
        SNDCTL_SEQ_CTRLRATE := _SIOWR( 'Q', 3, SizeOf( LongInt ) );
      end;

    function SNDCTL_SEQ_GETOUTCOUNT: longint;
      begin
        SNDCTL_SEQ_GETOUTCOUNT:=_SIOR( 'Q', 4, SizeOf( LongInt ) );
      end;

    function SNDCTL_SEQ_GETINCOUNT: longint;
      begin
        SNDCTL_SEQ_GETINCOUNT := _SIOR( 'Q', 5, SizeOf( LongInt ) );
      end;

    function SNDCTL_SEQ_PERCMODE: longint;
      begin
        SNDCTL_SEQ_PERCMODE := _SIOW( 'Q', 6, SizeOf( LongInt ) );
      end;

    Function SndCtl_FM_Load_Instr: LongInt;
      Begin
        SNDCTL_FM_LOAD_INSTR := _SIOW ( 'Q', 7, SizeOf( sbi_instrument ) );
      End;

    function SNDCTL_SEQ_TESTMIDI: longint;
      begin
        SNDCTL_SEQ_TESTMIDI := _SIOW( 'Q', 8, SizeOf( longint ) );
      end;

    function SNDCTL_SEQ_RESETSAMPLES: longint;
      begin
        SNDCTL_SEQ_RESETSAMPLES := _SIOW( 'Q', 9, SizeOf( longint ) );
      end;

    function SNDCTL_SEQ_NRSYNTHS: longint;
      begin
        SNDCTL_SEQ_NRSYNTHS := _SIOR( 'Q', 10, SizeOf( longint ) );
      end;

    function SNDCTL_SEQ_NRMIDIS: longint;
      begin
        SNDCTL_SEQ_NRMIDIS := _SIOR( 'Q', 11, SizeOf( longint ) );
      end;

    Function SndCtl_MIDI_Info: LongInt;
      Begin
        SndCtl_MIDI_Info := _SIOWR( 'Q', 12, SizeOf( midi_info) );
      End;

    function SNDCTL_SEQ_THRESHOLD: longint;
      begin
        SNDCTL_SEQ_THRESHOLD := _SIOW( 'Q', 13, SizeOf( longint ) );
      end;

    function SNDCTL_SYNTH_MEMAVL: longint;
      begin
        SNDCTL_SYNTH_MEMAVL := _SIOWR( 'Q', 14, SizeOf( longint ) );
      end;

    function SNDCTL_FM_4OP_ENABLE: longint;
      begin
        SNDCTL_FM_4OP_ENABLE := _SIOW( 'Q', 15, SizeOf( longint ) );
      end;

    function SNDCTL_SEQ_PANIC: longint;
      begin
        SNDCTL_SEQ_PANIC := _SIO( 'Q', 17 );
      end;

    Function SndCtl_Seq_OutOfBand: LongInt;
      Begin
        SNDCTL_SEQ_OUTOFBAND := _SIOW ( 'Q', 18, SizeOf( seq_event_rec ) );
      End;

    function SNDCTL_SEQ_GETTIME: longint;
      begin
        SNDCTL_SEQ_GETTIME := _SIOR( 'Q', 19, SizeOf( longint ) );
      end;

    Function SndCtl_Synth_ID: LongInt;
      Begin
        SndCtl_Synth_ID := _SIOWR( 'Q', 20, SizeOf( Synth_Info ) );
      End;

    Function SndCtl_Synth_Control: LongInt;
      Begin
        SndCtl_Synth_Control := _SIOWR( 'Q', 21, SizeOf( Synth_Control ) );
      End;

    Function SndCtl_Synth_RemoveSample: LongInt;
      Begin
        SndCtl_Synth_RemoveSample := _SIOWR( 'Q', 22, SizeOf( Remove_Sample ) );
      End;

    function SNDCTL_TMR_TIMEBASE: longint;
      begin
        SNDCTL_TMR_TIMEBASE := _SIOWR( 'T', 1, SizeOf( longint) );
      end;

    function SNDCTL_TMR_START: longint;
      begin
        SNDCTL_TMR_START := _SIO( 'T', 2 );
      end;

    function SNDCTL_TMR_STOP: longint;
      begin
        SNDCTL_TMR_STOP := _SIO( 'T', 3 );
      end;

    function SNDCTL_TMR_CONTINUE: longint;
      begin
        SNDCTL_TMR_CONTINUE := _SIO( 'T', 4 );
      end;

    function SNDCTL_TMR_TEMPO: longint;
      begin
        SNDCTL_TMR_TEMPO := _SIOWR( 'T', 5, SizeOf( longint ) );
      end;

    function SNDCTL_TMR_SOURCE: longint;
      begin
        SNDCTL_TMR_SOURCE := _SIOWR( 'T', 6, SizeOf( longint ) );
      end;

    function SNDCTL_TMR_METRONOME: longint;
      begin
        SNDCTL_TMR_METRONOME := _SIOW( 'T', 7, SizeOf( longint ) );
      end;

    function SNDCTL_TMR_SELECT: longint;
      begin
        SNDCTL_TMR_SELECT := _SIOW( 'T', 8, SizeOf( longint ) );
      end;

    function SNDCTL_MIDI_PRETIME: longint;
      begin
        SNDCTL_MIDI_PRETIME := _SIOWR( 'm', 0, SizeOf( longint ) );
      end;

    function SNDCTL_MIDI_MPUMODE: longint;
      begin
        SNDCTL_MIDI_MPUMODE := _SIOWR( 'm', 1, SizeOf( longint ) );
      end;

    function SNDCTL_MIDI_MPUCMD: longint;
      begin
        SNDCTL_MIDI_MPUCMD := _SIOWR( 'm', 2, SizeOf( mpu_command_rec ) );
      end;

    function SNDCTL_DSP_RESET: longint;
      begin
        SNDCTL_DSP_RESET := _SIO( 'P', 0 );
      end;

    function SNDCTL_DSP_SYNC: longint;
      begin
        SNDCTL_DSP_SYNC := _SIO( 'P', 1 );
      end;

    function SNDCTL_DSP_SPEED: longint;
      begin
        SNDCTL_DSP_SPEED := _SIOWR( 'P', 2, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_STEREO: longint;
      begin
        SNDCTL_DSP_STEREO := _SIOWR( 'P', 3, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETBLKSIZE: longint;
      begin
        SNDCTL_DSP_GETBLKSIZE := _SIOWR( 'P', 4, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_CHANNELS: longint;
      begin
        SNDCTL_DSP_CHANNELS := _SIOWR( 'P', 6, SizeOf( longint ) );
      end;

    function SOUND_PCM_WRITE_FILTER: longint;
      begin
        SOUND_PCM_WRITE_FILTER := _SIOWR( 'P', 7, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_POST: longint;
      begin
        SNDCTL_DSP_POST := _SIO( 'P', 8 );
      end;

    function SNDCTL_DSP_SUBDIVIDE: longint;
      begin
        SNDCTL_DSP_SUBDIVIDE := _SIOWR( 'P', 9, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_SETFRAGMENT: longint;
      begin
        SNDCTL_DSP_SETFRAGMENT := _SIOWR( 'P', 10, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETFMTS: longint;
      begin
        SNDCTL_DSP_GETFMTS := _SIOR( 'P', 11, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_SETFMT: longint;
      begin
        SNDCTL_DSP_SETFMT := _SIOWR( 'P', 5, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETOSPACE: longint;
      begin
        SNDCTL_DSP_GETOSPACE := _SIOR( 'P', 12, SizeOf( audio_buf_info ) );
      end;

    function SNDCTL_DSP_GETISPACE: longint;
      begin
        SNDCTL_DSP_GETISPACE := _SIOR( 'P', 13, SizeOf( audio_buf_info ) );
      end;

    function SNDCTL_DSP_NONBLOCK: longint;
      begin
        SNDCTL_DSP_NONBLOCK := _SIO( 'P', 14 );
      end;

    function SNDCTL_DSP_GETCAPS: longint;
      begin
        SNDCTL_DSP_GETCAPS := _SIOR( 'P', 15, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETTRIGGER: longint;
      begin
        SNDCTL_DSP_GETTRIGGER := _SIOR( 'P', 16, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_SETTRIGGER: longint;
      begin
        SNDCTL_DSP_SETTRIGGER := _SIOW( 'P', 16, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETIPTR: longint;
      begin
        SNDCTL_DSP_GETIPTR := _SIOR( 'P', 17, SizeOf( count_info ) );
      end;

    function SNDCTL_DSP_GETOPTR: longint;
      begin
        SNDCTL_DSP_GETOPTR := _SIOR( 'P', 18, SizeOf( count_info ) );
      end;

    function SNDCTL_DSP_MAPINBUF: longint;
      begin
        SNDCTL_DSP_MAPINBUF := _SIOR( 'P', 19, SizeOf( buffmem_desc ) );
      end;

    function SNDCTL_DSP_MAPOUTBUF: longint;
      begin
        SNDCTL_DSP_MAPOUTBUF := _SIOR( 'P', 20, SizeOf( buffmem_desc ) );
      end;

    function SNDCTL_DSP_SETSYNCRO: longint;
      begin
        SNDCTL_DSP_SETSYNCRO := _SIO( 'P', 21 );
      end;

    function SNDCTL_DSP_SETDUPLEX: longint;
      begin
        SNDCTL_DSP_SETDUPLEX := _SIO( 'P', 22 );
      end;

    function SNDCTL_DSP_GETODELAY: longint;
      begin
        SNDCTL_DSP_GETODELAY := _SIOR( 'P', 23, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETCHANNELMASK: longint;
      begin
        SNDCTL_DSP_GETCHANNELMASK := _SIOWR( 'P', 64, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_BIND_CHANNEL: longint;
      begin
        SNDCTL_DSP_BIND_CHANNEL:=_SIOWR( 'P', 65, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_SETSPDIF: longint;
      begin
        SNDCTL_DSP_SETSPDIF := _SIOW( 'P', 66, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_GETSPDIF: longint;
      begin
        SNDCTL_DSP_GETSPDIF := _SIOR( 'P', 67, SizeOf( longint ) );
      end;

    function SNDCTL_DSP_PROFILE: longint;
      begin
       SNDCTL_DSP_PROFILE := _SIOW( 'P', 23, SizeOf( longint ) );
      end;

    function SOUND_PCM_READ_RATE: longint;
      begin
        SOUND_PCM_READ_RATE := _SIOR( 'P', 2, SizeOf( longint ) );
      end;

    function SOUND_PCM_READ_CHANNELS: longint;
      begin
        SOUND_PCM_READ_CHANNELS := _SIOR( 'P', 6, SizeOf( longint ) );
      end;

    function SOUND_PCM_READ_BITS: longint;
      begin
        SOUND_PCM_READ_BITS := _SIOR( 'P', 5, SizeOf( longint ) );
      end;

    function SOUND_PCM_READ_FILTER: longint;
      begin
        SOUND_PCM_READ_FILTER := _SIOR( 'P', 7, SizeOf( longint ) );
      end;

    function SNDCTL_COPR_RESET: longint;
      begin
        SNDCTL_COPR_RESET := _SIO( 'C', 0 );
      end;

    function SNDCTL_COPR_LOAD: longint;
      begin
        SNDCTL_COPR_LOAD := _SIOWR( 'C', 1, SizeOf( copr_buffer ) );
      end;

    function SNDCTL_COPR_RDATA: longint;
      begin
        SNDCTL_COPR_RDATA := _SIOWR( 'C', 2, SizeOf( copr_debug_buf ) );
      end;

    function SNDCTL_COPR_RCODE: longint;
      begin
        SNDCTL_COPR_RCODE := _SIOWR( 'C', 3, SizeOf( copr_debug_buf ) );
      end;

    function SNDCTL_COPR_WDATA: longint;
      begin
        SNDCTL_COPR_WDATA := _SIOW( 'C', 4, SizeOf( copr_debug_buf ) );
      end;

    function SNDCTL_COPR_WCODE: longint;
      begin
        SNDCTL_COPR_WCODE := _SIOW( 'C', 5, SizeOf( copr_debug_buf ) );
      end;

    function SNDCTL_COPR_RUN: longint;
      begin
        SNDCTL_COPR_RUN := _SIOWR( 'C', 6, SizeOf( copr_debug_buf ) );
      end;

    function SNDCTL_COPR_HALT: longint;
      begin
        SNDCTL_COPR_HALT := _SIOWR( 'C', 7, SizeOf( copr_debug_buf ) );
      end;

    function SNDCTL_COPR_SENDMSG: longint;
      begin
        SNDCTL_COPR_SENDMSG := _SIOWR( 'C', 8, SizeOf( copr_msg ) );
      end;

    function SNDCTL_COPR_RCVMSG: longint;
      begin
        SNDCTL_COPR_RCVMSG := _SIOR( 'C', 9, SizeOf( copr_msg ) );
      end;

    function MIXER_READ( dev: longint ): longint;
      begin
        MIXER_READ := _SIOR( 'M', dev, SizeOf( longint ) );
      end;

    function SOUND_MIXER_READ_VOLUME: longint;
      begin
        SOUND_MIXER_READ_VOLUME := MIXER_READ( SOUND_MIXER_VOLUME );
      end;

    function SOUND_MIXER_READ_BASS: longint;
      begin
        SOUND_MIXER_READ_BASS := MIXER_READ( SOUND_MIXER_BASS );
      end;

    function SOUND_MIXER_READ_TREBLE: longint;
      begin
        SOUND_MIXER_READ_TREBLE := MIXER_READ( SOUND_MIXER_TREBLE );
      end;

    function SOUND_MIXER_READ_SYNTH: longint;
      begin
        SOUND_MIXER_READ_SYNTH := MIXER_READ( SOUND_MIXER_SYNTH );
      end;

    function SOUND_MIXER_READ_PCM: longint;
      begin
        SOUND_MIXER_READ_PCM := MIXER_READ( SOUND_MIXER_PCM );
      end;

    function SOUND_MIXER_READ_SPEAKER: longint;
      begin
        SOUND_MIXER_READ_SPEAKER := MIXER_READ( SOUND_MIXER_SPEAKER );
      end;

    function SOUND_MIXER_READ_LINE: longint;
      begin
        SOUND_MIXER_READ_LINE := MIXER_READ( SOUND_MIXER_LINE );
      end;

    function SOUND_MIXER_READ_MIC: longint;
      begin
        SOUND_MIXER_READ_MIC := MIXER_READ( SOUND_MIXER_MIC );
      end;

    function SOUND_MIXER_READ_CD: longint;
      begin
        SOUND_MIXER_READ_CD := MIXER_READ( SOUND_MIXER_CD );
      end;

    function SOUND_MIXER_READ_IMIX: longint;
      begin
        SOUND_MIXER_READ_IMIX := MIXER_READ( SOUND_MIXER_IMIX );
      end;

    function SOUND_MIXER_READ_ALTPCM: longint;
      begin
        SOUND_MIXER_READ_ALTPCM := MIXER_READ( SOUND_MIXER_ALTPCM );
      end;

    function SOUND_MIXER_READ_RECLEV: longint;
      begin
        SOUND_MIXER_READ_RECLEV := MIXER_READ( SOUND_MIXER_RECLEV );
      end;

    function SOUND_MIXER_READ_IGAIN: longint;
      begin
        SOUND_MIXER_READ_IGAIN := MIXER_READ( SOUND_MIXER_IGAIN );
      end;

    function SOUND_MIXER_READ_OGAIN: longint;
      begin
        SOUND_MIXER_READ_OGAIN := MIXER_READ( SOUND_MIXER_OGAIN );
      end;

    function SOUND_MIXER_READ_LINE1: longint;
      begin
        SOUND_MIXER_READ_LINE1 := MIXER_READ( SOUND_MIXER_LINE1 );
      end;

    function SOUND_MIXER_READ_LINE2: longint;
      begin
        SOUND_MIXER_READ_LINE2 := MIXER_READ( SOUND_MIXER_LINE2 );
      end;

    function SOUND_MIXER_READ_LINE3: longint;
      begin
        SOUND_MIXER_READ_LINE3 := MIXER_READ( SOUND_MIXER_LINE3 );
      end;

    function SOUND_MIXER_READ_MUTE: longint;
      begin
        SOUND_MIXER_READ_MUTE := MIXER_READ( SOUND_MIXER_MUTE );
      end;

    function SOUND_MIXER_READ_ENHANCE: longint;
      begin
        SOUND_MIXER_READ_ENHANCE := MIXER_READ( SOUND_MIXER_ENHANCE );
      end;

    function SOUND_MIXER_READ_LOUD: longint;
      begin
        SOUND_MIXER_READ_LOUD := MIXER_READ( SOUND_MIXER_LOUD );
      end;

    function SOUND_MIXER_READ_RECSRC: longint;
      begin
        SOUND_MIXER_READ_RECSRC := MIXER_READ( SOUND_MIXER_RECSRC );
      end;

    function SOUND_MIXER_READ_DEVMASK: longint;
      begin
        SOUND_MIXER_READ_DEVMASK := MIXER_READ( SOUND_MIXER_DEVMASK );
      end;

    function SOUND_MIXER_READ_RECMASK: longint;
      begin
        SOUND_MIXER_READ_RECMASK := MIXER_READ( SOUND_MIXER_RECMASK );
      end;

    function SOUND_MIXER_READ_STEREODEVS: longint;
      begin
        SOUND_MIXER_READ_STEREODEVS := MIXER_READ( SOUND_MIXER_STEREODEVS );
      end;

    function SOUND_MIXER_READ_CAPS: longint;
      begin
        SOUND_MIXER_READ_CAPS := MIXER_READ( SOUND_MIXER_CAPS );
      end;

    function MIXER_WRITE( dev: longint ): longint;
      begin
        MIXER_WRITE := _SIOWR( 'M', dev, SizeOf( longint ) );
      end;

    function SOUND_MIXER_WRITE_VOLUME: longint;
      begin
        SOUND_MIXER_WRITE_VOLUME := MIXER_WRITE( SOUND_MIXER_VOLUME );
      end;

    function SOUND_MIXER_WRITE_BASS: longint;
      begin
        SOUND_MIXER_WRITE_BASS := MIXER_WRITE( SOUND_MIXER_BASS );
      end;

    function SOUND_MIXER_WRITE_TREBLE: longint;
      begin
        SOUND_MIXER_WRITE_TREBLE := MIXER_WRITE( SOUND_MIXER_TREBLE );
      end;

    function SOUND_MIXER_WRITE_SYNTH: longint;
      begin
        SOUND_MIXER_WRITE_SYNTH := MIXER_WRITE( SOUND_MIXER_SYNTH );
      end;

    function SOUND_MIXER_WRITE_PCM: longint;
      begin
        SOUND_MIXER_WRITE_PCM := MIXER_WRITE( SOUND_MIXER_PCM );
      end;

    function SOUND_MIXER_WRITE_SPEAKER: longint;
      begin
        SOUND_MIXER_WRITE_SPEAKER := MIXER_WRITE( SOUND_MIXER_SPEAKER );
      end;

    function SOUND_MIXER_WRITE_LINE: longint;
      begin
        SOUND_MIXER_WRITE_LINE := MIXER_WRITE( SOUND_MIXER_LINE );
      end;

    function SOUND_MIXER_WRITE_MIC: longint;
      begin
        SOUND_MIXER_WRITE_MIC := MIXER_WRITE( SOUND_MIXER_MIC );
      end;

    function SOUND_MIXER_WRITE_CD: longint;
      begin
        SOUND_MIXER_WRITE_CD := MIXER_WRITE( SOUND_MIXER_CD );
      end;

    function SOUND_MIXER_WRITE_IMIX: longint;
      begin
        SOUND_MIXER_WRITE_IMIX := MIXER_WRITE( SOUND_MIXER_IMIX );
      end;

    function SOUND_MIXER_WRITE_ALTPCM: longint;
      begin
        SOUND_MIXER_WRITE_ALTPCM := MIXER_WRITE( SOUND_MIXER_ALTPCM );
      end;

    function SOUND_MIXER_WRITE_RECLEV: longint;
      begin
        SOUND_MIXER_WRITE_RECLEV := MIXER_WRITE( SOUND_MIXER_RECLEV );
      end;

    function SOUND_MIXER_WRITE_IGAIN: longint;
      begin
        SOUND_MIXER_WRITE_IGAIN := MIXER_WRITE( SOUND_MIXER_IGAIN );
      end;

    function SOUND_MIXER_WRITE_OGAIN: longint;
      begin
        SOUND_MIXER_WRITE_OGAIN := MIXER_WRITE( SOUND_MIXER_OGAIN );
      end;

    function SOUND_MIXER_WRITE_LINE1: longint;
      begin
        SOUND_MIXER_WRITE_LINE1 := MIXER_WRITE( SOUND_MIXER_LINE1 );
      end;

    function SOUND_MIXER_WRITE_LINE2: longint;
      begin
        SOUND_MIXER_WRITE_LINE2 := MIXER_WRITE( SOUND_MIXER_LINE2 );
      end;

    function SOUND_MIXER_WRITE_LINE3: longint;
      begin
        SOUND_MIXER_WRITE_LINE3 := MIXER_WRITE( SOUND_MIXER_LINE3 );
      end;

    function SOUND_MIXER_WRITE_MUTE: longint;
      begin
        SOUND_MIXER_WRITE_MUTE := MIXER_WRITE( SOUND_MIXER_MUTE );
      end;

    function SOUND_MIXER_WRITE_ENHANCE: longint;
      begin
        SOUND_MIXER_WRITE_ENHANCE := MIXER_WRITE( SOUND_MIXER_ENHANCE );
      end;

    function SOUND_MIXER_WRITE_LOUD: longint;
      begin
        SOUND_MIXER_WRITE_LOUD := MIXER_WRITE( SOUND_MIXER_LOUD );
      end;

    function SOUND_MIXER_WRITE_RECSRC: longint;
      begin
        SOUND_MIXER_WRITE_RECSRC := MIXER_WRITE( SOUND_MIXER_RECSRC );
      end;

    function SOUND_MIXER_INFO: longint;
      begin
        SOUND_MIXER_INFO := _SIOR( 'M', 101, SizeOf( mixer_info ) );
      end;

    function SOUND_OLD_MIXER_INFO: longint;
      begin
        SOUND_OLD_MIXER_INFO := _SIOR( 'M', 101, SizeOf( _old_mixer_info ) );
      end;

    function SOUND_MIXER_ACCESS: longint;
      begin
        SOUND_MIXER_ACCESS := _SIOWR( 'M', 102, SizeOf( mixer_record ) );
      end;

    function SOUND_MIXER_AGC: longint;
      begin
        SOUND_MIXER_AGC := _SIOWR( 'M', 103, SizeOf( longint ) );
      end;

    function SOUND_MIXER_3DSE: longint;
      begin
        SOUND_MIXER_3DSE := _SIOWR( 'M', 104, SizeOf( longint ) );
      end;

    function SOUND_MIXER_PRIVATE1: longint;
      begin
        SOUND_MIXER_PRIVATE1 := _SIOWR( 'M', 111, SizeOf( longint ) );
      end;

    function SOUND_MIXER_PRIVATE2: longint;
      begin
        SOUND_MIXER_PRIVATE2 := _SIOWR( 'M', 112, SizeOf( longint ) );
      end;

    function SOUND_MIXER_PRIVATE3: longint;
      begin
        SOUND_MIXER_PRIVATE3 := _SIOWR( 'M', 113, SizeOf( longint ) );
      end;

    function SOUND_MIXER_PRIVATE4: longint;
      begin
        SOUND_MIXER_PRIVATE4 := _SIOWR( 'M', 114, SizeOf( longint ) );
      end;

    function SOUND_MIXER_PRIVATE5: longint;
      begin
        SOUND_MIXER_PRIVATE5 := _SIOWR( 'M', 115, SizeOf( longint ) );
      end;

    function SOUND_MIXER_GETLEVELS: longint;
      begin
        SOUND_MIXER_GETLEVELS := _SIOWR( 'M', 116, SizeOf( mixer_vol_table ) );
      end;

    function SOUND_MIXER_SETLEVELS: longint;
      begin
        SOUND_MIXER_SETLEVELS := _SIOWR( 'M', 117, SizeOf( mixer_vol_table ) );
      end;

    function OSS_GETVERSION: longint;
      begin
        OSS_GETVERSION := _SIOR( 'M', 118, SizeOf( longint ) );
      end;

    function SEQ_DECLAREBUF: longint;
      begin
        SEQ_DECLAREBUF := SEQ_USE_EXTBUF;
      end;

    Function Seq_Use_ExtBuf: LongInt;
      Begin
        Seq_Use_ExtBuf := 0;
//                _SEQ_EXTERN unsigned char _seqbuf[]; \
//                _SEQ_EXTERN int _seqbuflen; _SEQ_EXTERN int _seqbufptr

      End;


    Function _Chn_Voice( Dev, Event, Chn, Note, Parm: LongInt ): LongInt;
      Begin
        _Chn_Voice := 0;
        _SEQ_NEEDBUF( 8 );
//        _seqbuf[_seqbufptr] = EV_CHN_VOICE;
//        _seqbuf[_seqbufptr+1] = (dev);
//        _seqbuf[_seqbufptr+2] = (event);
//        _seqbuf[_seqbufptr+3] = (chn);
//        _seqbuf[_seqbufptr+4] = (note);
//        _seqbuf[_seqbufptr+5] = (parm);
//        _seqbuf[_seqbufptr+6] = (0);
//        _seqbuf[_seqbufptr+7] = 0;
        _SEQ_ADVBUF( 8 );
      End;

    function SEQ_Start_NOTE( dev, chn, note, vol: longint ): longint;
      begin
        SEQ_Start_NOTE := _CHN_VOICE( dev, MIDI_NoteOn, chn, note, vol );
      end;

    function SEQ_STOP_NOTE( dev, chn, note, vol: longint ): longint;
      begin
        SEQ_STOP_NOTE := _CHN_VOICE( dev, MIDI_NoteOff, chn, note, vol );
      end;

    function SEQ_KEY_PRESSURE(dev,chn,note,pressure : longint) : longint;
      begin
       SEQ_KEY_PRESSURE := _CHN_VOICE( dev, MIDI_KEY_PRESSURE, chn, note, pressure );
     end;

    Function Seq_Set_Patch( Dev, Chn, Patch: LongInt ): LongInt;
      Begin
        Seq_Set_Patch := _CHN_COMMON( dev, MIDI_PGM_CHANGE, chn, patch, 0, 0 );
      End;

    function SEQ_PGM_CHANGE( dev, chn, patch: longint ): longint;
      begin
        SEQ_PGM_CHANGE := _CHN_COMMON( dev, MIDI_PGM_CHANGE, chn, patch, 0, 0 );
      end;

    function SEQ_CONTROL( dev, chn, controller, value: longint ): longint;
      begin
        SEQ_CONTROL := _CHN_COMMON( dev, MIDI_CTL_CHANGE, chn, controller, 0, value );
      end;

    function SEQ_BENDER( dev, chn, value: longint ): longint;
      begin
        SEQ_BENDER := _CHN_COMMON( dev, MIDI_PITCH_BEND, chn, 0, 0, value );
      end;

    Function Seq_PitchBend( Dev, Voice, Value: LongInt ): LongInt;
      Begin
        SEQ_PITCHBEND := SEQ_V2_X_CONTROL( dev, voice, CTRL_PITCH_BENDER, value );
      End;

    function SEQ_BENDER_RANGE( dev, voice, value: longint ): longint;
      begin
        SEQ_BENDER_RANGE := SEQ_V2_X_CONTROL( dev, voice, CTRL_PITCH_BENDER_RANGE, value );
      end;

    function SEQ_EXPRESSION( dev, voice, value: longint ): longint;
      begin
        SEQ_EXPRESSION := SEQ_CONTROL( dev, voice, CTL_EXPRESSION, value * 128 );
      end;

    function SEQ_PANNING( dev, voice, pos: longint ): longint;
      begin
        SEQ_PANNING := SEQ_CONTROL( dev, voice, CTL_PAN, ( pos + 128 ) div 2 );
      end;

    Function Seq_Start_Timer: LongInt;
      Begin
        SEQ_START_TIMER := _TIMER_EVENT( TMR_START, 0 );
      End;

    function SEQ_STOP_TIMER: longint;
      begin
        SEQ_STOP_TIMER := _TIMER_EVENT( TMR_STOP, 0 );
      end;

    function SEQ_CONTINUE_TIMER: longint;
      begin
        SEQ_CONTINUE_TIMER := _TIMER_EVENT( TMR_CONTINUE, 0 );
      end;

    function SEQ_WAIT_TIME( ticks: longint ): longint;
      begin
        SEQ_WAIT_TIME := _TIMER_EVENT( TMR_WAIT_ABS, ticks );
      end;

    function SEQ_DELTA_TIME( ticks: longint ): longint;
      begin
        SEQ_DELTA_TIME := _TIMER_EVENT( TMR_WAIT_REL, ticks );
      end;

    function SEQ_ECHO_BACK( key: longint ): longint;
      begin
        SEQ_ECHO_BACK := _TIMER_EVENT( TMR_ECHO, key );
      end;

    function SEQ_SET_TEMPO( value: longint ): longint;
      begin
        SEQ_SET_TEMPO := _TIMER_EVENT( TMR_TEMPO, value );
      end;

    function SEQ_SONGPOS( pos: longint ): longint;
      begin
        SEQ_SONGPOS := _TIMER_EVENT( TMR_SPP, pos );
      end;

    function SEQ_TIME_SIGNATURE( sig: longint ): longint;
      begin
        SEQ_TIME_SIGNATURE := _TIMER_EVENT( TMR_TIMESIG, sig );
      end;

    Function _Seq_AdvBuf( Len: DWord ): LongInt;
      Begin
        _Seq_AdvBuf := 0;
// #define _SEQ_ADVBUF(len)                _seqbufptr += len
      End;

    Function _Seq_NeedBuf( Len: Dword ): LongInt;
      Begin
        _Seq_NeedBuf := 0;
//     if ((_seqbufptr+(len)) > _seqbuflen) seqbuf_dump()
      End;

    Function _Chn_Common( Dev, Event, Chn, P1, P2, W4: LongInt ): LongInt;
      Begin
        _Chn_Common := 0;
        _SEQ_NEEDBUF( 8 );
//                                        _seqbuf[_seqbufptr] = EV_CHN_COMMON;\
//                                        _seqbuf[_seqbufptr+1] = (dev);\
//                                        _seqbuf[_seqbufptr+2] = (event);\
//                                        _seqbuf[_seqbufptr+3] = (chn);\
//                                        _seqbuf[_seqbufptr+4] = (p1);\
//                                        _seqbuf[_seqbufptr+5] = (p2);\
//                                        *(short *)&_seqbuf[_seqbufptr+6] = (w14);\
        _SEQ_ADVBUF( 8 );
      End;

    Function Seq_V2_X_Control( Dev, Voice, Controller, Value: LongInt ): LongInt;
      Begin
        Seq_V2_X_Control := 0;
        _SEQ_NEEDBUF( 8 );
//                                        _seqbuf[_seqbufptr] = SEQ_EXTENDED;\
//                                        _seqbuf[_seqbufptr+1] = SEQ_CONTROLLER;\
//                                        _seqbuf[_seqbufptr+2] = (dev);\
//                                        _seqbuf[_seqbufptr+3] = (voice);\
//                                        _seqbuf[_seqbufptr+4] = (controller);\
//                                        _seqbuf[_seqbufptr+5] = ((value)&0xff);\
//                                        _seqbuf[_seqbufptr+6] = ((value>>8)&0xff);\
//                                        _seqbuf[_seqbufptr+7] = 0;\
        _SEQ_ADVBUF( 8 );
      End;

    Function _Timer_Event( Ev, Parm: LongInt ): LongInt;
      Begin
        _Timer_Event := 0;
        _SEQ_NEEDBUF( 8 );
//                                        _seqbuf[_seqbufptr+0] = EV_TIMING; \
//                                        _seqbuf[_seqbufptr+1] = (ev); \
//                                        _seqbuf[_seqbufptr+2] = 0;\
//                                        _seqbuf[_seqbufptr+3] = 0;\
//                                        *(unsigned int *)&_seqbuf[_seqbufptr+4] = (parm); \
        _SEQ_ADVBUF( 8 );
      End;


    Function Seq_Main_Volume( Dev, Voice, Value: LongInt ): LongInt;
      Begin
        Seq_Main_Volume := SEQ_CONTROL( dev, voice, CTL_MAIN_VOLUME, (value*16383) div 100 )
      End;

    Function _PatchKey( ID: Word ): Word;
      Begin
       {$IfDef Big_Endian}
        _PatchKey := $FD00 or ID;
       {$Else}
       {$IfDef Little_Endian}
        _PatchKey := ( ID shl 8 ) or $00FD;
       {$Else}
        Error: Could not determine byte order.
       {$EndIf} {Little_Endian}
       {$EndIf} {Big_Endian}
      End;

    Function _Local_Event( EV, Parm: LongInt ): LongInt;
      Begin
        _Local_Event := 0;
        _SEQ_NEEDBUF( 8 );
//                                        _seqbuf[_seqbufptr+0] = EV_SEQ_LOCAL; \
//                                        _seqbuf[_seqbufptr+1] = (ev); \
//                                        _seqbuf[_seqbufptr+2] = 0;\
//                                        _seqbuf[_seqbufptr+3] = 0;\
//                                        *(unsigned int *)&_seqbuf[_seqbufptr+4] = (parm); \
        _SEQ_ADVBUF( 8 );
      End;

    Function Seq_PlayAudio( DevMask: LongInt ): LongInt;
      Begin
        SEQ_PLAYAUDIO := _LOCAL_EVENT( LOCL_STARTAUDIO, devmask );
      End;

    Function Seq_MIDIOut( Device, Byte: LongInt ): LongInt;
      Begin
        Seq_MIDIOut := 0;
        _SEQ_NEEDBUF( 4 );
//                                        _seqbuf[_seqbufptr] = SEQ_MIDIPUTC;\
//                                        _seqbuf[_seqbufptr+1] = (byte);\
//                                        _seqbuf[_seqbufptr+2] = (device);\
//                                        _seqbuf[_seqbufptr+3] = 0;\
        _SEQ_ADVBUF( 4 );
      End;

    Function Seq_WrPatch( PatchX, Len: LongInt ): LongInt;
      Begin
        Seq_WrPatch := 0;
//                {if (_seqbufptr) SEQ_DUMPBUF();\
//                 if (write(seqfd, (char*)(patchx), len)==-1) \
//                    perror("Write patch: /dev/sequencer");}
      End;

    Function Seq_WrPatch2( PatchX, Len: LongInt ): LongInt;
      Begin
        Seq_WrPatch2 := 0;
//                (SEQ_DUMPBUF(), write(seqfd, (char*)(patchx), len))
      End;

    procedure seqbuf_dump;
     {$IfDef FreePascal} cdecl; {$EndIf}
{$IfDef External}
      external External_library name 'seqbuf_dump';
{$Else}
       Begin
       End;
{$EndIf}

{-----------------------------------------------------------------------------}

  Begin
    Wave_Patch := _PatchKey( $4 );
    Gus_Patch := Wave_Patch;
    WaveFront_Patch := _PatchKey( $6 );
    Sysex_Patch := _PatchKey( $5 );
    Maui_Patch := _PatchKey( $6 );
    FM_PATCH := _PATCHKEY( $1);
    OPL3_PATCH := _PATCHKEY( $3);
    SNDCTL_DSP_SAMPLESIZE := SNDCTL_DSP_SETFMT;
    SOUND_PCM_WRITE_CHANNELS := SNDCTL_DSP_CHANNELS;
    SOUND_PCM_WRITE_BITS := SNDCTL_DSP_SETFMT;
    SOUND_PCM_WRITE_RATE := SNDCTL_DSP_SPEED;
    SOUND_PCM_POST := SNDCTL_DSP_POST;
    SOUND_PCM_RESET := SNDCTL_DSP_RESET;
    SOUND_PCM_SYNC := SNDCTL_DSP_SYNC;
    SOUND_PCM_SUBDIVIDE := SNDCTL_DSP_SUBDIVIDE;
    SOUND_PCM_SETFRAGMENT := SNDCTL_DSP_SETFRAGMENT;
    SOUND_PCM_GETFMTS := SNDCTL_DSP_GETFMTS;
    SOUND_PCM_SETFMT := SNDCTL_DSP_SETFMT;
    SOUND_PCM_GETOSPACE := SNDCTL_DSP_GETOSPACE;
    SOUND_PCM_GETISPACE := SNDCTL_DSP_GETISPACE;
    SOUND_PCM_NONBLOCK := SNDCTL_DSP_NONBLOCK;
    SOUND_PCM_GETCAPS := SNDCTL_DSP_GETCAPS;
    SOUND_PCM_GETTRIGGER := SNDCTL_DSP_GETTRIGGER;
    SOUND_PCM_SETTRIGGER := SNDCTL_DSP_SETTRIGGER;
    SOUND_PCM_SETSYNCRO := SNDCTL_DSP_SETSYNCRO;
    SOUND_PCM_GETIPTR := SNDCTL_DSP_GETIPTR;
    SOUND_PCM_GETOPTR := SNDCTL_DSP_GETOPTR;
    SOUND_PCM_MAPINBUF := SNDCTL_DSP_MAPINBUF;
    SOUND_PCM_MAPOUTBUF := SNDCTL_DSP_MAPOUTBUF;
  End.


