(*****************************************************************************

  Advanced Linux Sound Architecture - ALSA

  Interface file between ALSA driver & user space
  Copyright (c) 1994-98 by Jaroslav Kysela <perex@perex.cz>,
                            4Front Technologies

  Direct FM control

  This program is free software; you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation; either version 2 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit aSoundFM;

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

    {$define __SOUND_ASOUND_FM_H}

    Const
      SNDRV_DM_FM_MODE_OPL2 = $00;
      SNDRV_DM_FM_MODE_OPL3 = $01;

    Type
      snd_dm_fm_info = record
                         fm_mode,      { OPL mode, see SNDRV_DM_FM_MODE_XXX  }
                         rhythm: byte; { percussion mode flag  }
                       end;

     (*  Data structure composing an FM "note" or sound event. *)
      snd_dm_fm_voice = record
                          op,             { operator cell (0 or 1)  }
                          voice,          { FM voice (0 to 17)  }
                          am,             { amplitude modulation  }
                          vibrato,        { vibrato effect  }
                          do_sustain,     { sustain phase  }
                          kbd_scale,      { keyboard scaling  }
                          harmonic,       { 4 bits: harmonic and multiplier  }
                          scale_level,    { 2 bits: decrease output freq rises  }
                          volume,         { 6 bits: volume  }
                          attack,         { 4 bits: attack rate  }
                          decay,          { 4 bits: decay rate  }
                          sustain,        { 4 bits: sustain level  }
                          release,        { 4 bits: release rate  }
                          feedback,       { 3 bits: feedback for op0  }
                          connection,     { 0 for serial, 1 for parallel  }
                          left,           { stereo left  }
                          right,          { stereo right  }
                          waveform: byte; { 3 bits: waveform shape  }
                        end;

    (* This describes an FM note by its voice, octave, frequency number
       (10bit)  and key on/off. *)
      snd_dm_fm_note = record
                         voice,        { 0-17 voice channel  }
                         octave: Byte; { 3 bits: what octave to play  }
                         fnum: dword;  { 10 bits: frequency number  }
                         key_on: byte; { set for active, clear for silent  }
                       end;

    (* FM parameters that apply globally to all voices, and thus are not
       "notes" *)
      snd_dm_fm_params = record
                           am_depth,   { amplitude modulation depth (1=hi)  }
                           vib_depth,  { vibrato depth (1=hi)  }
                           kbd_split,  { keyboard split  }
                           rhythm,     { percussion mode select  }
                          { This block is the percussion instrument data  }
                           bass,
                           snare,
                           tomtom,
                           cymbal,
                           hihat: byte;
                         end;

   (* FM mode ioctl settings *)

    Function SnDrv_DM_FM_IOCtl_Info: LongInt;

    function SNDRV_DM_FM_IOCTL_RESET: longint;

    Function SnDrv_DM_FM_IOCtl_Play_Note: LongInt;

    Function SnDrv_DM_FM_IOCtl_Set_Voice: LongInt;

    Function SnDrv_DM_FM_IOCtl_Set_Params: LongInt;

    function SNDRV_DM_FM_IOCTL_SET_MODE: longint;

    { for OPL3 only  }
    function SNDRV_DM_FM_IOCTL_SET_CONNECTION: longint;

    { SBI patch management  }
    function SNDRV_DM_FM_IOCTL_CLEAR_PATCHES: longint;

    Const
      SNDRV_DM_FM_OSS_IOCTL_RESET = $20;
      SNDRV_DM_FM_OSS_IOCTL_PLAY_NOTE = $21;
      SNDRV_DM_FM_OSS_IOCTL_SET_VOICE = $22;
      SNDRV_DM_FM_OSS_IOCTL_SET_PARAMS = $23;
      SNDRV_DM_FM_OSS_IOCTL_SET_MODE = $24;
      SNDRV_DM_FM_OSS_IOCTL_SET_OPL = $25;

     (* Patch Record - fixed size for write *)
      FM_KEY_SBI = 'SBI\032';
      FM_KEY_2OP = '2OP\032';
      FM_KEY_4OP = '4OP\032';

    Type
      sbi_patch = record
                    prog,
                    bank: byte;
                    key: packed array[ 0 .. 3 ] of char;
                    name: packed array[ 0 .. 24 ] of char;
                    extension: packed array[ 0 .. 6 ] of char;
                    data: packed array[ 0 .. 31 ] of byte;
                  end;

{----------------------------------------------------------------------------}

  Implementation

    Uses
      ioctl;

{----------------------------------------------------------------------------}

    Function SnDrv_DM_FM_IOCtl_Info: LongInt;
      Begin
        SNDRV_DM_FM_IOCTL_INFO := _IOR( 'H', $20, SizeOf( snd_dm_fm_info ) );
      End;

    function SNDRV_DM_FM_IOCTL_RESET: longint;
      begin
        SNDRV_DM_FM_IOCTL_RESET := _IO( 'H', $21 );
      end;

    Function SnDrv_DM_FM_IOCtl_Play_Note: LongInt;
      Begin
        SNDRV_DM_FM_IOCTL_PLAY_NOTE := _IOW( 'H', $22, SizeOf( snd_dm_fm_note ) );
      End;

    Function SnDrv_DM_FM_IOCtl_Set_Voice: LongInt;
      Begin
        SNDRV_DM_FM_IOCTL_SET_VOICE := _IOW( 'H', $23, SizeOf( snd_dm_fm_voice ) )
      End;

    Function SnDrv_DM_FM_IOCtl_Set_Params: LongInt;
      Begin
        SNDRV_DM_FM_IOCTL_SET_PARAMS := _IOW( 'H', $24, SizeOf( snd_dm_fm_params ) );
      End;

    function SNDRV_DM_FM_IOCTL_SET_MODE: longint;
      begin
        SNDRV_DM_FM_IOCTL_SET_MODE := _IOW( 'H', $25, SizeOf( longint ) );
      end;

    function SNDRV_DM_FM_IOCTL_SET_CONNECTION: longint;
      begin
        SNDRV_DM_FM_IOCTL_SET_CONNECTION := _IOW( 'H', $26, SizeOf( longint ) );
      end;

    function SNDRV_DM_FM_IOCTL_CLEAR_PATCHES: longint;
      begin
        SNDRV_DM_FM_IOCTL_CLEAR_PATCHES := _IO( 'H', $40 );
      end;

{----------------------------------------------------------------------------}

  end.


