(*****************************************************************************

  ASoundLib.
    Unit version 1.01

  Purpose:
    This library exposes the ALSA program interface for pascal programs.

  Features:

  Limitations:
    Used H2Pas but had to do a lot of alterations.
    All the stack allocations have been rewritten to use the heap due to the
      lack of information on structure constructions.

  Notes:
    Be sure to have the ALSA development library installed to compile.
    Be sure to $UnDef New to allow linking on older versions of Linux.

  Versions
    1.0 -  Original translation from ALSA version 1.1.5.

  Translated from C headers by P. Renaud in 2018 with help from h2pas.

  Compilers
    Virtual Pascal versions 2.1+
    FreePascal versions 3+

  Systems
    Linux ARM(32/64-Untested), Intel(32/64)

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Lesser General Public License as published by
  the Free Software Foundation; either version 2.1 of the License, or (at
  your option) any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU Lesser General Public
  License for more details.

  You should have received a copy of the GNU Lesser General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit aSoundLib;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    {$IfDef FreePascal}
     {$PackRecords C}
    {$EndIf}

   { Skip the untranslated parts }
    {$UnDef Translated}

   { Skip the new parts -  For later versions of Linux }
    {$UnDef New}
    {$Define NoNew}

    Uses
     {$IfDef VirtualPascal}
      VPSysLow,
      LinuxAPI;
     {$Else}
      CTypes,
      BaseUnix;
     {$EndIf} {VP}

    Const
      External_library = 'asound';

    Type
     {$IfDef VirtualPascal}
      DWord = LongWord;
      QWord = TQuad;
     {$EndIf} {VP}
     {$IfDef AMD64}
      Long = Int64;
      ULong = QWord;
     {$Else}
     {$IfDef Arm64}
      Long = Int64;
      ULong = QWord;
     {$Else}
      Long = LongInt;
      ULong = DWord;
     {$EndIf} {Arm64}
     {$EndIf} {AMD64}
      PByte = ^Byte;
      PDWord = ^DWord;
      PInteger = ^Integer;
      PPointer = ^Pointer;

{ $include <unistd.h>}
{ $include <stdio.h>}
{ $include <stdlib.h>}
{ $include <sys/types.h>}
{ $include <string.h>}
{ $include <fcntl.h>}
{ $include <assert.h>}
{ $include <poll.h>}
{ $include <errno.h>}
{ $include <stdarg.h>}
{ $include <endian.h>}

(**************************************

  ASounDef.h

**************************************)

    (*
     * file include/asoundef.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Definitions of constants for the ALSA driver
     *)

{$Define __ALSA_ASOUNDEF_H}

    Const
     (* defgroup Digital_Audio_Interface Constants for Digital Audio Interfaces
        AES/IEC958 channel status bits. *)
      IEC958_AES0_PROFESSIONAL = 1 shl 0;       { 0 = consumer, 1 = professional }
      IEC958_AES0_NONAUDIO = 1 shl 1;           { 0 = audio, 1 = non-audio }
      IEC958_AES0_PRO_EMPHASIS = 7 shl 2;       { mask - emphasis }
      IEC958_AES0_PRO_EMPHASIS_NOTID = 0 shl 2; { emphasis not indicated }
      IEC958_AES0_PRO_EMPHASIS_NONE = 1 shl 2;  { no emphasis }
      IEC958_AES0_PRO_EMPHASIS_5015 = 3 shl 2;  { 50/15us emphasis }
      IEC958_AES0_PRO_EMPHASIS_CCITT = 7 shl 2; { CCITT J.17 emphasis }
      IEC958_AES0_PRO_FREQ_UNLOCKED = 1 shl 5;  { source sample frequency: 0 = locked, 1 = unlocked }
      IEC958_AES0_PRO_FS = 3 shl 6;             { mask - sample frequency }
      IEC958_AES0_PRO_FS_NOTID = 0 shl 6;       { fs not indicated }
      IEC958_AES0_PRO_FS_44100 = 1 shl 6;       { 44.1kHz }
      IEC958_AES0_PRO_FS_48000 = 2 shl 6;       { 48kHz }
      IEC958_AES0_PRO_FS_32000 = 3 shl 6;       { 32kHz }
      IEC958_AES0_CON_NOT_COPYRIGHT = 1 shl 2;  { 0 = copyright, 1 = not copyright }
      IEC958_AES0_CON_EMPHASIS = 7 shl 3;       { mask - emphasis }
      IEC958_AES0_CON_EMPHASIS_NONE = 0 shl 3;  { no emphasis }
      IEC958_AES0_CON_EMPHASIS_5015 = 1 shl 3;  { 50/15us emphasis }
      IEC958_AES0_CON_MODE = 3 shl 6;           { mask - mode }
      IEC958_AES1_PRO_MODE = 15 shl 0;          { mask - channel mode }
      IEC958_AES1_PRO_MODE_NOTID = 0 shl 0;         { mode not indicated }
      IEC958_AES1_PRO_MODE_STEREOPHONIC = 2 shl 0;  { stereophonic - ch A is left }
      IEC958_AES1_PRO_MODE_SINGLE = 4 shl 0;        { single channel }
      IEC958_AES1_PRO_MODE_TWO = 8 shl 0;           { two channels }
      IEC958_AES1_PRO_MODE_PRIMARY = 12 shl 0;      { primary/secondary }
      IEC958_AES1_PRO_MODE_BYTE3 = 15 shl 0;        { vector to byte 3 }
      IEC958_AES1_PRO_USERBITS = 15 shl 4;          { mask - user bits }
      IEC958_AES1_PRO_USERBITS_NOTID = 0 shl 4;     { user bits not indicated }
      IEC958_AES1_PRO_USERBITS_192 = 8 shl 4;       { 192-bit structure }
      IEC958_AES1_PRO_USERBITS_UDEF = 12 shl 4;     { user defined application }
      IEC958_AES1_CON_CATEGORY = $7f;               { consumer category }
      IEC958_AES1_CON_GENERAL = $00;                { general category }
      IEC958_AES1_CON_LASEROPT_MASK = $07;                                     { Laser-optical mask }
      IEC958_AES1_CON_LASEROPT_ID = $01;                                       { Laser-optical ID }
      IEC958_AES1_CON_IEC908_CD = IEC958_AES1_CON_LASEROPT_ID or $00;          { IEC958 CD compatible device }
      IEC958_AES1_CON_NON_IEC908_CD = IEC958_AES1_CON_LASEROPT_ID or $08;      { non-IEC958 CD compatible device }
      IEC958_AES1_CON_MINI_DISC = IEC958_AES1_CON_LASEROPT_ID or $48;          { Mini-Disc device }
      IEC958_AES1_CON_DVD = IEC958_AES1_CON_LASEROPT_ID or $18;                { DVD device }
      IEC958_AES1_CON_LASTEROPT_OTHER = IEC958_AES1_CON_LASEROPT_ID or $78;    { Other laser-optical product }
      IEC958_AES1_CON_DIGDIGCONV_MASK = $07;                                   { digital<->digital converter mask }
      IEC958_AES1_CON_DIGDIGCONV_ID = $02;                                     { digital<->digital converter id }
      IEC958_AES1_CON_PCM_CODER = IEC958_AES1_CON_DIGDIGCONV_ID or $00;        { PCM coder }
      IEC958_AES1_CON_MIXER = IEC958_AES1_CON_DIGDIGCONV_ID or $10;            { Digital signal mixer }
      IEC958_AES1_CON_RATE_CONVERTER = IEC958_AES1_CON_DIGDIGCONV_ID or $18;   { Rate converter }
      IEC958_AES1_CON_SAMPLER = IEC958_AES1_CON_DIGDIGCONV_ID or $20;          { PCM sampler }
      IEC958_AES1_CON_DSP = IEC958_AES1_CON_DIGDIGCONV_ID or $28;              { Digital sound processor }
      IEC958_AES1_CON_DIGDIGCONV_OTHER = IEC958_AES1_CON_DIGDIGCONV_ID or $78; { Other digital<->digital product }
      IEC958_AES1_CON_MAGNETIC_MASK = $07;                                     { Magnetic device mask }
      IEC958_AES1_CON_MAGNETIC_ID = $03;                                       { Magnetic device ID }
      IEC958_AES1_CON_DAT = IEC958_AES1_CON_MAGNETIC_ID or $00;                { Digital Audio Tape }
      IEC958_AES1_CON_VCR = IEC958_AES1_CON_MAGNETIC_ID or $08;                { Video recorder }
      IEC958_AES1_CON_DCC = IEC958_AES1_CON_MAGNETIC_ID or $40;                { Digital compact cassette }
      IEC958_AES1_CON_MAGNETIC_DISC = IEC958_AES1_CON_MAGNETIC_ID or $18;      { Magnetic disc digital audio device }
      IEC958_AES1_CON_MAGNETIC_OTHER = IEC958_AES1_CON_MAGNETIC_ID or $78;     { Other magnetic device }
      IEC958_AES1_CON_BROADCAST1_MASK = $07;                                   { Broadcast mask }
      IEC958_AES1_CON_BROADCAST1_ID = $04;                                     { Broadcast ID }
      IEC958_AES1_CON_DAB_JAPAN = IEC958_AES1_CON_BROADCAST1_ID or $00;        { Digital audio broadcast (Japan) }
      IEC958_AES1_CON_DAB_EUROPE = IEC958_AES1_CON_BROADCAST1_ID or $08;       { Digital audio broadcast (Europe) }
      IEC958_AES1_CON_DAB_USA = IEC958_AES1_CON_BROADCAST1_ID or $60;          { Digital audio broadcast (USA) }
      IEC958_AES1_CON_SOFTWARE = IEC958_AES1_CON_BROADCAST1_ID or $40;         { Electronic software delivery }
      IEC958_AES1_CON_IEC62105 = IEC958_AES1_CON_BROADCAST1_ID or $20;         { Used by another standard (IEC 62105) }
      IEC958_AES1_CON_BROADCAST1_OTHER = IEC958_AES1_CON_BROADCAST1_ID or $78; { Other broadcast product }
      IEC958_AES1_CON_BROADCAST2_MASK = $0f;                                   { Broadcast alternative mask }
      IEC958_AES1_CON_BROADCAST2_ID = $0e;                                     { Broadcast alternative ID }
      IEC958_AES1_CON_MUSICAL_MASK = $07;                                      { Musical device mask }
      IEC958_AES1_CON_MUSICAL_ID = $05;                                        { Musical device ID }
      IEC958_AES1_CON_SYNTHESIZER = IEC958_AES1_CON_MUSICAL_ID or $00;         { Synthesizer }
      IEC958_AES1_CON_MICROPHONE = IEC958_AES1_CON_MUSICAL_ID or $08;          { Microphone }
      IEC958_AES1_CON_MUSICAL_OTHER = IEC958_AES1_CON_MUSICAL_ID or $78;       { Other musical device }
      IEC958_AES1_CON_ADC_MASK = $1f;                                          { ADC Mask }
      IEC958_AES1_CON_ADC_ID = $06;                                            { ADC ID }
      IEC958_AES1_CON_ADC = IEC958_AES1_CON_ADC_ID or $00;                     { ADC without copyright information }
      IEC958_AES1_CON_ADC_OTHER = IEC958_AES1_CON_ADC_ID or $60;               { Other ADC product (with no copyright information) }
      IEC958_AES1_CON_ADC_COPYRIGHT_MASK = $1f;                                              { ADC Copyright mask }
      IEC958_AES1_CON_ADC_COPYRIGHT_ID = $16;                                                { ADC Copyright ID }
      IEC958_AES1_CON_ADC_COPYRIGHT = IEC958_AES1_CON_ADC_COPYRIGHT_ID or $00;               { ADC with copyright information }
      IEC958_AES1_CON_ADC_COPYRIGHT_OTHER = IEC958_AES1_CON_ADC_COPYRIGHT_ID or $60;         { Other ADC with copyright information product }
      IEC958_AES1_CON_SOLIDMEM_MASK = $0f;                                                   { Solid memory based products mask }
      IEC958_AES1_CON_SOLIDMEM_ID = $08;                                                     { Solid memory based products ID }
      IEC958_AES1_CON_SOLIDMEM_DIGITAL_RECORDER_PLAYER = IEC958_AES1_CON_SOLIDMEM_ID or $00; { Digital audio recorder and player using solid state memory }
      IEC958_AES1_CON_SOLIDMEM_OTHER = IEC958_AES1_CON_SOLIDMEM_ID or $70;                   { Other solid state memory based product }
      IEC958_AES1_CON_EXPERIMENTAL = $40;                                                    { experimental category }
      IEC958_AES1_CON_ORIGINAL = 1 shl 7;                                      { this bits depends on the category code }
      IEC958_AES2_PRO_SBITS = 7 shl 0;                                         { mask - sample bits }
      IEC958_AES2_PRO_SBITS_20 = 2 shl 0;                                      { 20-bit - coordination }
      IEC958_AES2_PRO_SBITS_24 = 4 shl 0;                                      { 24-bit - main audio }
      IEC958_AES2_PRO_SBITS_UDEF = 6 shl 0;                                    { user defined application }
      IEC958_AES2_PRO_WORDLEN = 7 shl 3;                                       { mask - source word length }
      IEC958_AES2_PRO_WORDLEN_NOTID = 0 shl 3;                                 { source word length not indicated }
      IEC958_AES2_PRO_WORDLEN_22_18 = 2 shl 3;                                 { 22-bit or 18-bit }
      IEC958_AES2_PRO_WORDLEN_23_19 = 4 shl 3;                                 { 23-bit or 19-bit }
      IEC958_AES2_PRO_WORDLEN_24_20 = 5 shl 3;                                 { 24-bit or 20-bit }
      IEC958_AES2_PRO_WORDLEN_20_16 = 6 shl 3;                                 { 20-bit or 16-bit }
      IEC958_AES2_CON_SOURCE = 15 shl 0;                                       { mask - source number }
      IEC958_AES2_CON_SOURCE_UNSPEC = 0 shl 0;                                 { source number unspecified }
      IEC958_AES2_CON_CHANNEL = 15 shl 4;                                      { mask - channel number }
      IEC958_AES2_CON_CHANNEL_UNSPEC = 0 shl 4;                                { channel number unspecified }
      IEC958_AES3_CON_FS = 15 shl 0;                                           { mask - sample frequency }
      IEC958_AES3_CON_FS_44100 = 0 shl 0;                                      { 44.1kHz }
      IEC958_AES3_CON_FS_NOTID = 1 shl 0;                                      { sample frequency non indicated }
      IEC958_AES3_CON_FS_48000 = 2 shl 0;                                      { 48kHz }
      IEC958_AES3_CON_FS_32000 = 3 shl 0;                                      { 32kHz }
      IEC958_AES3_CON_FS_22050 = 4 shl 0;                                      { 22.05kHz }
      IEC958_AES3_CON_FS_24000 = 6 shl 0;                                      { 24kHz }
      IEC958_AES3_CON_FS_88200 = 8 shl 0;                                      { 88.2kHz }
      IEC958_AES3_CON_FS_768000 = 9 shl 0;                                     { 768kHz }
      IEC958_AES3_CON_FS_96000 = 10 shl 0;                                     { 96kHz }
      IEC958_AES3_CON_FS_176400 = 12 shl 0;                                    { 176.4kHz }
      IEC958_AES3_CON_FS_192000 = 14 shl 0;                                    { 192kHz }
      IEC958_AES3_CON_CLOCK = 3 shl 4;                                         { mask - clock accuracy }
      IEC958_AES3_CON_CLOCK_1000PPM = 0 shl 4;                                 { 1000 ppm }
      IEC958_AES3_CON_CLOCK_50PPM = 1 shl 4;                                   { 50 ppm }
      IEC958_AES3_CON_CLOCK_VARIABLE = 2 shl 4;                                { variable pitch }
      IEC958_AES4_CON_MAX_WORDLEN_24 = 1 shl 0;                                { 0 = 20-bit, 1 = 24-bit }
      IEC958_AES4_CON_WORDLEN = 7 shl 1;                                       { mask - sample word length }
      IEC958_AES4_CON_WORDLEN_NOTID = 0 shl 1;                                 { not indicated }
      IEC958_AES4_CON_WORDLEN_20_16 = 1 shl 1;                                 { 20-bit or 16-bit }
      IEC958_AES4_CON_WORDLEN_22_18 = 2 shl 1;                                 { 22-bit or 18-bit }
      IEC958_AES4_CON_WORDLEN_23_19 = 4 shl 1;                                 { 23-bit or 19-bit }
      IEC958_AES4_CON_WORDLEN_24_20 = 5 shl 1;                                 { 24-bit or 20-bit }
      IEC958_AES4_CON_WORDLEN_21_17 = 6 shl 1;                                 { 21-bit or 17-bit }
      IEC958_AES4_CON_ORIGFS = 15 shl 4;                                       { mask - original sample frequency }
      IEC958_AES4_CON_ORIGFS_NOTID = 0 shl 4;                                  { original sample frequency not indicated }
      IEC958_AES4_CON_ORIGFS_192000 = 1 shl 4;                                 { 192kHz }
      IEC958_AES4_CON_ORIGFS_12000 = 2 shl 4;                                  { 12kHz }
      IEC958_AES4_CON_ORIGFS_176400 = 3 shl 4;                                 { 176.4kHz }
      IEC958_AES4_CON_ORIGFS_96000 = 5 shl 4;                                  { 96kHz }
      IEC958_AES4_CON_ORIGFS_8000 = 6 shl 4;                                   { 8kHz }
      IEC958_AES4_CON_ORIGFS_88200 = 7 shl 4;                                  { 88.2kHz }
      IEC958_AES4_CON_ORIGFS_16000 = 8 shl 4;                                  { 16kHz }
      IEC958_AES4_CON_ORIGFS_24000 = 9 shl 4;                                  { 24kHz }
      IEC958_AES4_CON_ORIGFS_11025 = 10 shl 4;                                 { 11.025kHz }
      IEC958_AES4_CON_ORIGFS_22050 = 11 shl 4;                                 { 22.05kHz }
      IEC958_AES4_CON_ORIGFS_32000 = 12 shl 4;                                 { 32kHz }
      IEC958_AES4_CON_ORIGFS_48000 = 13 shl 4;                                 { 48kHz }
      IEC958_AES4_CON_ORIGFS_44100 = 15 shl 4;                                 { 44.1kHz }
      IEC958_AES5_CON_CGMSA = 3 shl 0;                                         { mask - CGMS-A }
      IEC958_AES5_CON_CGMSA_COPYFREELY = 0 shl 0;                              { copying is permitted without restriction }
      IEC958_AES5_CON_CGMSA_COPYONCE = 1 shl 0;                                { one generation of copies may be made }
      IEC958_AES5_CON_CGMSA_COPYNOMORE = 2 shl 0;                              { condition not be used }
      IEC958_AES5_CON_CGMSA_COPYNEVER = 3 shl 0;                               { no copying is permitted }
    (* defgroup MIDI_Interface Constants for MIDI v1.0 *)
     { Constants for MIDI v1.0. }
      MIDI_CHANNELS = 16;                 { Number of channels per port/cable. }
      MIDI_GM_DRUM_CHANNEL = 10-1;        { Channel number for GM drums. }
    (*
       defgroup MIDI_Commands MIDI Commands
    *)
     { MIDI command codes. }
      MIDI_CMD_NOTE_OFF = $80;            { note off }
      MIDI_CMD_NOTE_ON = $90;             { note on }
      MIDI_CMD_NOTE_PRESSURE = $a0;       { key pressure }
      MIDI_CMD_CONTROL = $b0;             { control change }
      MIDI_CMD_PGM_CHANGE = $c0;          { program change }
      MIDI_CMD_CHANNEL_PRESSURE = $d0;    { channel pressure }
      MIDI_CMD_BENDER = $e0;              { pitch bender }
      MIDI_CMD_COMMON_SYSEX = $f0;        { sysex (system exclusive) begin }
      MIDI_CMD_COMMON_MTC_QUARTER = $f1;  { MTC quarter frame }
      MIDI_CMD_COMMON_SONG_POS = $f2;     { song position }
      MIDI_CMD_COMMON_SONG_SELECT = $f3;  { song select }
      MIDI_CMD_COMMON_TUNE_REQUEST = $f6; { tune request }
      MIDI_CMD_COMMON_SYSEX_END = $f7;    { end of sysex }
      MIDI_CMD_COMMON_CLOCK = $f8;        { clock }
      MIDI_CMD_COMMON_START = $fa;        { start }
      MIDI_CMD_COMMON_CONTINUE = $fb;     { continue }
      MIDI_CMD_COMMON_STOP = $fc;         { stop }
      MIDI_CMD_COMMON_SENSING = $fe;      { active sensing }
      MIDI_CMD_COMMON_RESET = $ff;        { reset }

     (* \defgroup MIDI_Controllers MIDI Controllers *)
     { MIDI controller numbers. }
      MIDI_CTL_MSB_BANK = $00;              { Bank selection }
      MIDI_CTL_MSB_MODWHEEL = $01;          { Modulation }
      MIDI_CTL_MSB_BREATH = $02;            { Breath }
      MIDI_CTL_MSB_FOOT = $04;              { Foot }
      MIDI_CTL_MSB_PORTAMENTO_TIME = $05;   { Portamento time }
      MIDI_CTL_MSB_DATA_ENTRY = $06;        { Data entry }
      MIDI_CTL_MSB_MAIN_VOLUME = $07;       { Main volume }
      MIDI_CTL_MSB_BALANCE = $08;           { Balance }
      MIDI_CTL_MSB_PAN = $0a;               { Panpot }
      MIDI_CTL_MSB_EXPRESSION = $0b;        { Expression }
      MIDI_CTL_MSB_EFFECT1 = $0c;           { Effect1 }
      MIDI_CTL_MSB_EFFECT2 = $0d;           { Effect2 }
      MIDI_CTL_MSB_GENERAL_PURPOSE1 = $10;  { General purpose 1 }
      MIDI_CTL_MSB_GENERAL_PURPOSE2 = $11;  { General purpose 2 }
      MIDI_CTL_MSB_GENERAL_PURPOSE3 = $12;  { General purpose 3 }
      MIDI_CTL_MSB_GENERAL_PURPOSE4 = $13;  { General purpose 4 }
      MIDI_CTL_LSB_BANK = $20;              { Bank selection }
      MIDI_CTL_LSB_MODWHEEL = $21;          { Modulation }
      MIDI_CTL_LSB_BREATH = $22;            { Breath }
      MIDI_CTL_LSB_FOOT = $24;              { Foot }
      MIDI_CTL_LSB_PORTAMENTO_TIME = $25;   { Portamento time }
      MIDI_CTL_LSB_DATA_ENTRY = $26;        { Data entry }
      MIDI_CTL_LSB_MAIN_VOLUME = $27;       { Main volume }
      MIDI_CTL_LSB_BALANCE = $28;           { Balance }
      MIDI_CTL_LSB_PAN = $2a;               { Panpot }
      MIDI_CTL_LSB_EXPRESSION = $2b;        { Expression }
      MIDI_CTL_LSB_EFFECT1 = $2c;           { Effect1 }
      MIDI_CTL_LSB_EFFECT2 = $2d;           { Effect2 }
      MIDI_CTL_LSB_GENERAL_PURPOSE1 = $30;  { General purpose 1 }
      MIDI_CTL_LSB_GENERAL_PURPOSE2 = $31;  { General purpose 2 }
      MIDI_CTL_LSB_GENERAL_PURPOSE3 = $32;  { General purpose 3 }
      MIDI_CTL_LSB_GENERAL_PURPOSE4 = $33;  { General purpose 4 }
      MIDI_CTL_SUSTAIN = $40;               { Sustain pedal }
      MIDI_CTL_PORTAMENTO = $41;            { Portamento }
      MIDI_CTL_SOSTENUTO = $42;             { Sostenuto }
      MIDI_CTL_SUSTENUTO = $42;             { Sostenuto (a typo in the older version) }
      MIDI_CTL_SOFT_PEDAL = $43;            { Soft pedal }
      MIDI_CTL_LEGATO_FOOTSWITCH = $44;     { Legato foot switch }
      MIDI_CTL_HOLD2 = $45;                 { Hold2 }
      MIDI_CTL_SC1_SOUND_VARIATION = $46;   { SC1 Sound Variation }
      MIDI_CTL_SC2_TIMBRE = $47;            { SC2 Timbre }
      MIDI_CTL_SC3_RELEASE_TIME = $48;      { SC3 Release Time }
      MIDI_CTL_SC4_ATTACK_TIME = $49;       { SC4 Attack Time }
      MIDI_CTL_SC5_BRIGHTNESS = $4a;        { SC5 Brightness }
      MIDI_CTL_SC6 = $4b;                   { SC6 }
      MIDI_CTL_SC7 = $4c;                   { SC7 }
      MIDI_CTL_SC8 = $4d;                   { SC8 }
      MIDI_CTL_SC9 = $4e;                   { SC9 }
      MIDI_CTL_SC10 = $4f;                  { SC10 }
      MIDI_CTL_GENERAL_PURPOSE5 = $50;      { General purpose 5 }
      MIDI_CTL_GENERAL_PURPOSE6 = $51;      { General purpose 6 }
      MIDI_CTL_GENERAL_PURPOSE7 = $52;      { General purpose 7 }
      MIDI_CTL_GENERAL_PURPOSE8 = $53;      { General purpose 8 }
      MIDI_CTL_PORTAMENTO_CONTROL = $54;    { Portamento control }
      MIDI_CTL_E1_REVERB_DEPTH = $5b;       { E1 Reverb Depth }
      MIDI_CTL_E2_TREMOLO_DEPTH = $5c;      { E2 Tremolo Depth }
      MIDI_CTL_E3_CHORUS_DEPTH = $5d;       { E3 Chorus Depth }
      MIDI_CTL_E4_DETUNE_DEPTH = $5e;       { E4 Detune Depth }
      MIDI_CTL_E5_PHASER_DEPTH = $5f;       { E5 Phaser Depth }
      MIDI_CTL_DATA_INCREMENT = $60;        { Data Increment }
      MIDI_CTL_DATA_DECREMENT = $61;        { Data Decrement }
      MIDI_CTL_NONREG_PARM_NUM_LSB = $62;   { Non-registered parameter number }
      MIDI_CTL_NONREG_PARM_NUM_MSB = $63;   { Non-registered parameter number }
      MIDI_CTL_REGIST_PARM_NUM_LSB = $64;   { Registered parameter number }
      MIDI_CTL_REGIST_PARM_NUM_MSB = $65;   { Registered parameter number }
      MIDI_CTL_ALL_SOUNDS_OFF = $78;        { All sounds off }
      MIDI_CTL_RESET_CONTROLLERS = $79;     { Reset Controllers }
      MIDI_CTL_LOCAL_CONTROL_SWITCH = $7a;  { Local control switch }
      MIDI_CTL_ALL_NOTES_OFF = $7b;         { All notes off }
      MIDI_CTL_OMNI_OFF = $7c;              { Omni off }
      MIDI_CTL_OMNI_ON = $7d;               { Omni on }
      MIDI_CTL_MONO1 = $7e;                 { Mono1 }
      MIDI_CTL_MONO2 = $7f;                 { Mono2 }

(***************************************

  version.h

***************************************)

      SND_LIB_MAJOR = 1;          { major number of library version }
      SND_LIB_MINOR = 1;          { minor number of library version }
      SND_LIB_SUBMINOR = 5;       { subminor number of library version }
      SND_LIB_EXTRAVER = 1000000; { extra version number, used mainly for betas }
     { library version }
      SND_LIB_VERSION = ( ( SND_LIB_MAJOR shl 16 ) or
                          ( SND_LIB_MINOR shl 8 ) ) or
                            SND_LIB_SUBMINOR;
     { library version (string) }
      SND_LIB_VERSION_STR = '1.1.5';

(***************************************

  global.h

***************************************)

    (*
     * file include/global.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$Define __ALSA_GLOBAL_H_}

    (*
     *  defgroup Global Global defines and functions
     *  Global defines and functions.
     *  par
     *  The ALSA library implementation uses these macros and functions.
     *  Most applications probably do not need them.
     *)

    Function Snd_aSoundLib_Version: PChar; cdecl;

   (* brief Returns the version of a dynamic symbol as a string. *)

    Function Snd_DLSym_Version( version: LongInt ): String;

    Function Snd_dlOpen( FileName: PChar; mode: LongInt ): Pointer; cdecl;

    Function snd_dlsym( handle: Pointer; FileName, Version: PChar ): Pointer; cdecl;

    Function snd_dlclose( handle: Pointer ): LongInt; cdecl;

    (*
     * brief Internal structure for an async notification client handler.
     *
     * The ALSA library uses a pointer to this structure as a handle to an async
     * notification object. Applications don't access its contents directly.
     *)

    Type
{not defined}
      _snd_async_handler = packed record
                           End;
      Psnd_shm_area = Pointer;
{end}
      Snd_Async_Handler_T = _snd_async_handler;
      Psnd_async_handler_t = ^Snd_Async_Handler_T;

    (* brief Async notification callback. *)

    { See the #snd_async_add_handler function for details. }

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_async_callback_t = Procedure( handler: Psnd_async_handler_t );
      {&Cdecl-}
     {$Else}
      snd_async_callback_t = Procedure( handler: Psnd_async_handler_t ); cdecl;
     {$EndIf} {VP}

    Function snd_async_add_handler( Var handler: Psnd_async_handler_t; fd: LongInt; callback: snd_async_callback_t; private_data: Pointer ): LongInt; cdecl;

    Function snd_async_del_handler( handler: Psnd_async_handler_t ): LongInt; cdecl;

    Function snd_async_handler_get_fd( handler: Psnd_async_handler_t ): LongInt; cdecl;

    Function snd_async_handler_get_signo( handler: Psnd_async_handler_t ): LongInt; cdecl;

    Function snd_async_handler_get_callback_private( handler: Psnd_async_handler_t ): Pointer; cdecl;

    Function snd_shm_area_create( schmid: LongInt; ptr: Pointer ): Pointer; cdecl;

    Function snd_shm_area_share( area: Pointer ): Pointer; cdecl;

    Function snd_shm_area_destroy( area: Psnd_shm_area ): LongInt; cdecl;

    Function snd_user_file( fileName: PChar; Var My_Result: PChar ): LongInt; cdecl;

{$ifdef __GLIBC__}
{$IfNDef _POSIX_C_SOURCE}
{$IfNDef _POSIX_SOURCE}

    type
      timeval = packed record
                  tv_sec: time_t;   { seconds }
                  tv_usec: Long; { microseconds }
                End;

      timespec = packed record
                   tv_sec: time_t;   { seconds }
                   tv_nsec: Long; { nanoseconds }
                 End;

{$EndIf} {_Posix_Source}
{$Endif} {_Posix_C_Source}
{$Endif} {__GLibC___}

    Type
     { Timestamp }
      snd_timestamp_t = TimeVal;
      PSnd_TimeStamp_T = ^Snd_TimeStamp_T;
     { Hi-res timestamp }
      PSnd_HTimeStamp_T = ^Snd_HTimeStamp_T;
      snd_htimestamp_t = TimeSpec;

(**************************************

  input.h

**************************************)

    (* defgroup Input Input Interface
     *
     * The input functions present an interface similar to the stdio functions
     * on top of different underlying input sources.
     *
     * The #snd_config_load function uses such an input handle to be able to
     * load configurations not only from standard files but also from other
     * sources, e.g. from memory buffers.
     *)

{$define __ALSA_INPUT_H}

    (*
     * brief Internal structure for an input object.
     *
     * The ALSA library uses a pointer to this structure as a handle to an
     * input object. Applications don't access its contents directly.
     *)

    Type
{not defined}
      snd_Input_T = packed record
                    End;
      PFile = Pointer;
{End}
      _snd_input = snd_input_t;
      PSnd_Input_T = ^snd_Input_T;

      _snd_input_type =  ( SND_INPUT_STDIO, { Input from a stdio stream. }
                           SND_INPUT_BUFFER { Input from a memory buffer. } );
      snd_input_type_t = _snd_input_type;   { Input type. }

    Function snd_input_stdio_open( Var inputp: Psnd_input_t; fileName, mode: PChar ): LongInt; cdecl;

    Function snd_input_stdio_attach( Var inputp: Psnd_input_t; fp: PFile; _close: LongInt ): LongInt; cdecl;

    Function snd_input_buffer_open( Var inputp: Psnd_input_t; buffer: PChar; size: ssize_t ): LongInt; cdecl;

    Function snd_input_close( input: Psnd_input_t ): LongInt; cdecl;

    Function snd_input_scanf( input: Psnd_input_T; format: PChar ): LongInt; cdecl;

    Function snd_input_gets( input: Psnd_input_t; str: PChar; size: size_t ): PChar; cdecl;

    Function snd_input_getc( input: Psnd_input_t ): LongInt; cdecl;

    Function snd_input_ungetc( input: Psnd_input_t; c: LongInt ): LongInt; cdecl;

(**************************************

  output.h

**************************************)

    (*
     * file include/output.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_OUTPUT_H}

    (*
     *  defgroup Output Output Interface
     *
     *  The output functions present an interface similar to the stdio functions
     *  on top of different underlying output destinations.
     *
     *  Many PCM debugging functions (\c snd_pcm_xxx_dump_xxx) use such an output
     *  handle to be able to write not only to the screen but also to other
     *  destinations, e.g. to files or to memory buffers.
     *
     *)

    (*
     * brief Internal structure for an output object.
     *
     * The ALSA library uses a pointer to this structure as a handle to an
     * output object. Applications don't access its contents directly.
     *)

    Type
{not defined}
      Snd_Output_T = packed record
                     End;
{End}
      _snd_output = snd_output_t;
      PSnd_Output_T = ^Snd_Output_T;

      _snd_output_type = ( SND_OUTPUT_STDIO, { Output to a stdio stream. }
                           SND_OUTPUT_BUFFER { Output to a memory buffer. } );
      snd_output_type_t = _snd_output_type;  { Output type. }

    Function snd_output_stdio_open( Var outputp: Psnd_output_t; fileName, mode: PChar ): LongInt; cdecl;

    Function snd_output_stdio_attach( Var outputp: Psnd_output_t; fp: Pointer; _close: LongInt ): LongInt; cdecl;

    Function snd_output_buffer_open( Var outputp: Psnd_output_t ): LongInt; cdecl;

    Function snd_output_buffer_string( output: Psnd_output_t; Var buf: PChar ): size_t; cdecl;

    Function snd_output_close( output: Psnd_output_t ): LongInt; cdecl;

    Function snd_output_printf( output: PSnd_output_t; format: PChar ): LongInt; cdecl;

    Function snd_output_vprintf( output: Psnd_output_t; format: PChar; args: Pointer ): LongInt; cdecl;

    Function snd_output_puts( output: Psnd_output_t; str: PChar ): LongInt; cdecl;

    Function snd_output_putc( output: Psnd_output_t; c: LongInt ): LongInt; cdecl;

    Function snd_output_flush( output: Psnd_output_t ): LongInt; cdecl;

(**************************************

  error.h

**************************************)

    (*
     * file include/error.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_ERROR_H}

    (*
     *  defgroup Error Error handling
     *  Error handling macros and functions.
     *)

    Const
      SND_ERROR_BEGIN = 500000;                             { Lower boundary of sound error codes. }
      SND_ERROR_INCOMPATIBLE_VERSION = SND_ERROR_BEGIN + 0; { Kernel/library protocols are not compatible. }
      SND_ERROR_ALISP_NIL = SND_ERROR_BEGIN + 1;            { Lisp encountered an error during acall. }

    Function snd_strerror( errnum: LongInt ): PChar; cdecl;

    (*
     * brief Error handler callback.
     * param file Source file name.
     * param line Line number.
     * param function Function name.
     * param err Value of \c errno, or 0 if not relevant.
     * param fmt \c printf(3) format.
     * param ... \c printf(3) arguments.
     *
     * A function of this type is called by the ALSA library when an error occurs.
     * This function usually shows the message on the screen, and/or logs it.
     *)

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_lib_error_handler_t = Procedure( fileName: PChar; line: LongInt; _function: PChar; err: LongInt; fmt: PChar {...} ); { __attribute__ ((format (printf, 5, 6))) }
      {&Cdecl-}
     {$Else}
      snd_lib_error_handler_t = Procedure( fileName: PChar; line: LongInt; _function: PChar; err: LongInt; fmt: PChar {...} ); cdecl; { __attribute__ ((format (printf, 5, 6))) }
     {$EndIf} {VP}

    var
     {$IfDef VirtualPascal}
      Temp: LongInt;
     {$Else}
      snd_lib_error: snd_lib_error_handler_t; cvar; external;
     {$EndIf}

    Function snd_lib_error_set_handler( handler: snd_lib_error_handler_t ): LongInt; cdecl;

{$IfDef Tranlated}
{ $if __GNUC__ > 2 || (__GNUC__ == 2 && __GNUC_MINOR__ > 95)}

#define SNDERR(...) snd_lib_error(__FILE__, __LINE__, __FUNCTION__, 0, __VA_ARGS__) /**< Shows a sound error message. */
#define SYSERR(...) snd_lib_error(__FILE__, __LINE__, __FUNCTION__, errno, __VA_ARGS__) /**< Shows a system error message (related to \c errno). */

{ $else}

#define SNDERR(args...) snd_lib_error(__FILE__, __LINE__, __FUNCTION__, 0, ##args) /**< Shows a sound error message. */
#define SYSERR(args...) snd_lib_error(__FILE__, __LINE__, __FUNCTION__, errno, ##args) /**< Shows a system error message (related to \c errno). */

{ $endif}
{$EndIf}

    (* Local error handler function type *)

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_local_error_handler_t = Procedure( fileName: PChar; line: LongInt; func: PChar; err: LongInt; fmt: PChar; arg: Pointer{va_list} );
      {&Cdecl-}
     {$Else}
      snd_local_error_handler_t = Procedure( fileName: PChar; line: LongInt; func: PChar; err: LongInt; fmt: PChar; arg: Pointer{va_list} ); cdecl;
     {$EndIf} {VP}

    Function snd_lib_error_set_local( func: snd_local_error_handler_t ): snd_local_error_handler_t; cdecl;

(**************************************

    conf.h

**************************************)

    (*
     * file include/conf.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_CONF_H}

    (*
     *  defgroup Config Configuration Interface
     *  The configuration functions and types allow you to read, enumerate,
     *  modify and write the contents of ALSA configuration files.
     *)

{ These are not defined anywhere }
    Const
      _dlsym_config_evaluate_001 = 1;
      _dlsym_config_hook_001 = 1;
{End}

    Const
     { brief \c dlsym version for the config evaluate callback. }
      SND_CONFIG_DLSYM_VERSION_EVALUATE = _dlsym_config_evaluate_001;
     { brief \c dlsym version for the config hook callback. }
      SND_CONFIG_DLSYM_VERSION_HOOK = _dlsym_config_hook_001;

    Const
      SND_CONFIG_TYPE_INTEGER = 0;     { Integer number. }
      SND_CONFIG_TYPE_INTEGER64 = 1;   { 64-bit integer number. }
      SND_CONFIG_TYPE_REAL = 2;        { Real number. }
      SND_CONFIG_TYPE_STRING = 3;      { Character string. }
      SND_CONFIG_TYPE_POINTER = 4;     { Pointer (runtime only, cannot be saved). }
      SND_CONFIG_TYPE_COMPOUND = 1024; { Compound node. }

    Type
     { \brief Configuration node type. }
      _snd_config_type = LongInt;
      snd_config_type_t = _snd_config_type;

    (*
     * brief Internal structure for a configuration node object.
     *
     * The ALSA library uses a pointer to this structure as a handle to a
     * configuration node. Applications don't access its contents directly.
     *)

{not defined}
      snd_config_t = packed record
                     End;
{End}
      _snd_config = snd_config_t;
      PSnd_Config_T = ^Snd_Config_T;

    (*
     * brief Type for a configuration compound iterator.
     *
     * The ALSA library uses this pointer type as a handle to a configuration
     * compound iterator. Applications don't directly access the contents of
     * the structure pointed to by this type.
     *)

{not defined}
      _snd_config_iterator = packed record
                             End;
{End}
      snd_config_iterator_t = ^_snd_config_iterator;

    (*
     * brief Internal structure for a configuration private update object.
     *
     * The ALSA library uses this structure to save private update information.
     *)

{not defined}
      snd_config_update_t = packed record
                            End;
{End}
      _snd_config_update = snd_config_update_t;
      PSnd_Config_Update_T = ^Snd_Config_Update_T;

    var
     {$IfDef VirtualPascal}
      Temp2: LongInt;
     {$Else}
      snd_config : ^snd_config_t; cvar; external;
     {$EndIf}

{$IfDef New}

    Function snd_config_topdir: PChar; cdecl;

{$EndIf}

    Function snd_config_top( Var config: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_load( config: Psnd_config_t; _in: Psnd_input_t ): LongInt; cdecl;

    Function snd_config_load_override( config: Psnd_config_t; _in: Psnd_input_t ): LongInt; cdecl;

    Function snd_config_save( config: Psnd_config_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_config_update: LongInt; cdecl;

    Function snd_config_update_r( Var top: Psnd_config_t; Var update: Psnd_config_update_t; path: PChar ): LongInt; cdecl;

    Function snd_config_update_free( update: Psnd_config_update_t ): LongInt; cdecl;

    Function snd_config_update_free_global: LongInt; cdecl;

{$IfDef New}

    Function snd_config_update_ref( Var top: Psnd_config_t ): LongInt; cdecl;

    Procedure snd_config_ref( top: Psnd_config_t ); cdecl;

    Procedure snd_config_unref( top: Psnd_config_t ); cdecl;

{$EndIf}

    Function snd_config_search( config: Psnd_config_t; key: PChar; Var result: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_searchv( config: Psnd_config_t; Var result: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_searchv_plus( config: Psnd_config_t; Var result: Psnd_config_t {...} ): LongInt; cdecl;

    Function snd_config_search_definition( config: Psnd_config_t; base, key: PChar; Var result: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_expand( config, root: Psnd_config_t; args: PChar; private_data: Psnd_config_t; Var result: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_evaluate( config, root, private_data: Psnd_config_t; Var result: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_add( config, leaf: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_delete( config: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_delete_compound_members( config: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_copy( Var dst: Psnd_config_t; src: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_make( Var config: Psnd_config_t; key: PChar; _type: snd_config_type_t ): LongInt; cdecl;

    Function snd_config_make_integer( Var config: Psnd_config_t; key: PChar ): LongInt; cdecl;

    Function snd_config_make_integer64( Var config: Psnd_config_t; key: PChar ): LongInt; cdecl;

    Function snd_config_make_real( Var config: Psnd_config_t; key: PChar ): LongInt; cdecl;

    Function snd_config_make_string( Var config: Psnd_config_t; key: PChar ): LongInt; cdecl;

    Function snd_config_make_pointer( Var config: Psnd_config_t; key: PChar ): LongInt; cdecl;

    Function snd_config_make_compound( Var config: Psnd_config_t; key: PChar; join: LongInt ): LongInt; cdecl;

    Function snd_config_imake_integer( Var config: Psnd_config_t; key: PChar; value: Long ): LongInt; cdecl;

    Function snd_config_imake_integer64( Var config: Psnd_config_t; key: PChar; value: Int64 ): LongInt; cdecl;

    Function snd_config_imake_real( Var config: Psnd_config_t; key: PChar; value: double ): LongInt; cdecl;

    Function snd_config_imake_string( Var config: Psnd_config_t; key, ascii: PChar ): LongInt; cdecl;

{$IfDef New}

    Function snd_config_imake_safe_string( Var config: Psnd_config_t; key, ascii: PChar ): LongInt; cdecl;

{$EndIf}

    Function snd_config_imake_pointer( Var config: Psnd_config_t; key: PChar; ptr: Pointer ): LongInt; cdecl;

    Function snd_config_get_type( config: Psnd_config_t ): snd_config_type_t; cdecl;

    Function snd_config_set_id( config: Psnd_config_t; id: PChar ): LongInt; cdecl;

    Function snd_config_set_integer( config: Psnd_config_t; value: Long ): LongInt; cdecl;

    Function snd_config_set_integer64( config: Psnd_config_t; value: Int64 ): LongInt; cdecl;

    Function snd_config_set_real( config: Psnd_config_t; value: double ): LongInt; cdecl;

    Function snd_config_set_string( config: Psnd_config_t; value: PChar ): LongInt; cdecl;

    Function snd_config_set_ascii( config: Psnd_config_t; ascii: PChar ): LongInt; cdecl;

    Function snd_config_set_pointer( config: Psnd_config_t; ptr: Pointer ): LongInt; cdecl;

    Function snd_config_get_id( config: Psnd_config_t; Var value: PChar ): LongInt; cdecl;

    Function snd_config_get_integer( config: Psnd_config_t; Var value: Long ): LongInt; cdecl;

    Function snd_config_get_integer64( config: Psnd_config_t; Var value: Int64 ): LongInt; cdecl;

    Function snd_config_get_real( config: Psnd_config_t; Var value: double ): LongInt; cdecl;

    Function snd_config_get_ireal( config: Psnd_config_t; var value: double ): LongInt; cdecl;

    Function snd_config_get_string( config: Psnd_config_t; var value: PChar ): LongInt; cdecl;

    Function snd_config_get_ascii( config: Psnd_config_t; Var value: PChar ): LongInt; cdecl;

    Function snd_config_get_pointer( config: Psnd_config_t; Var value: Pointer ): LongInt; cdecl;

    Function snd_config_test_id( config: Psnd_config_t; id: PChar ): LongInt; cdecl;

    Function snd_config_iterator_first( node: Psnd_config_t ): snd_config_iterator_t; cdecl;

    Function snd_config_iterator_next( iterator: snd_config_iterator_t ): snd_config_iterator_t; cdecl;

    Function snd_config_iterator_end( node: Psnd_config_t ): snd_config_iterator_t; cdecl;

    Function snd_config_iterator_entry( iterator: snd_config_iterator_t ): Psnd_config_t; cdecl;

    (*
     * brief Helper macro to iterate over the children of a compound node.
     * param[in,out] pos Iterator variable for the current node.
     * param[in,out] next Temporary iterator variable for the next node.
     * param[in] node Handle to the compound configuration node to iterate over.
     *
     * Use this macro like a \c for statement, e.g.:
     * code
     * snd_config_iterator_t pos, next;
     * snd_config_for_each(pos, next, node)
     *     snd_config_t *entry = snd_config_iterator_entry(pos);
     *     ...
     *
     * endcode
     *
     * This macro allows deleting or removing the current node.
     *)

{$IfDef Translated}
#define snd_config_for_each(pos, next, node) \
        for (pos = snd_config_iterator_first(node), next = snd_config_iterator_next(pos); pos != snd_config_iterator_end(node); pos = next, next = snd_config_iterator_next(pos))
{$EndIf}

   { Misc functions }

    Function snd_config_get_bool_ascii( ascii: PChar ): LongInt; cdecl;

    Function snd_config_get_bool( conf: Psnd_config_t ): LongInt; cdecl;

    Function snd_config_get_ctl_iface_ascii( ascii: PChar ): LongInt; cdecl;

    Function snd_config_get_ctl_iface( conf: Psnd_config_t ): LongInt; cdecl;

   { names functions }

    (*
     *  Device-name list element
     *)

    Type
      PSnd_DevName = ^Snd_DevName;

    (*
     *  Device-name list element (definition)
     *)

      Snd_DevName = packed record
                      name,               { Device name string }
                      comment: PChar;     { Comments }
                      next: PSnd_DevName; { Next pointer }
                    End;
     { Device-name list element }
      snd_devname_t = snd_devname;

    Function snd_names_list( iface: PChar; Var list: Psnd_devname ): LongInt; cdecl;

    Procedure snd_names_list_free( list: Psnd_devname ); cdecl;

(***************************************************

    pcm.h

***************************************************)

    (*
     * file include/pcm.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver.
     * See the \ref pcm page for more details.
     *)

{$define __ALSA_PCM_H}

    (*
     *  defgroup PCM PCM Interface
     *  See the \ref pcm page for more details.
     *
     *)

    Const
{not defined}
      _dlsym_pcm_001 = 1;
{End}
     { dlsym version for interface entry callback }
      SND_PCM_DLSYM_VERSION = _dlsym_pcm_001;

   Type
      PSnd_PCM_Info_T = ^Snd_PCM_Info_T;
{not defined}
      Snd_PCM_Info_T = packed Record
                       End;
{End}
     { PCM generic info container }
      _snd_pcm_info = snd_pcm_info_t;

    (* PCM hardware configuration space container
     *
     *  snd_pcm_hw_params_t is an opaque structure which contains a set of possible
     *  PCM hardware configurations. For example, a given instance might include a
     *  range of buffer sizes, a range of period sizes, and a set of several sample
     *  formats. Some subset of all possible combinations these sets may be valid,
     *  but not necessarily any combination will be valid.
     *
     *  When a parameter is set or restricted using a snd_pcm_hw_params_set*
     *  function, all of the other ranges will be updated to exclude as many
     *  impossible configurations as possible. Attempting to set a parameter
     *  outside of its acceptable range will result in the function failing
     *  and an error code being returned.
     *)

{not defined}
      PSnd_PCM_Hw_Params_T = ^Snd_PCM_Hw_Params_T;
      Snd_PCM_Hw_Params_T = packed Record
                            End;
      PSnd_PCM_Sw_Params_T = ^Snd_PCM_Sw_Params_T;
      Snd_PCM_Sw_Params_T = packed Record
                            End;
      PSnd_PCM_Status_T = ^Snd_PCM_Status_T;
      Snd_PCM_Status_T = packed Record
                         End;
      Snd_PCM_Access_Mask_T = packed Record
                              End;
      PSnd_PCM_Access_Mask_T = ^Snd_PCM_Access_Mask_T;
      Snd_PCM_Format_Mask_T = packed Record
                              End;
      PSnd_PCM_Format_Mask_T = ^Snd_PCM_Format_Mask_T;
      Snd_PCM_SubFormat_Mask_T = packed Record
                                 End;
      PSnd_PCM_SubFormat_Mask_T = ^Snd_PCM_SubFormat_Mask_T;
{End}

      _snd_pcm_hw_params = snd_pcm_hw_params_t;
     { PCM software configuration container }
      _snd_pcm_sw_params = snd_pcm_sw_params_t;
     { PCM status container }
      _snd_pcm_status = snd_pcm_status_t;
     { PCM access types mask }
      _snd_pcm_access_mask = snd_pcm_access_mask_t;
     { PCM formats mask }
      _snd_pcm_format_mask = snd_pcm_format_mask_t;
     { PCM subformats mask }
      _snd_pcm_subformat_mask = snd_pcm_subformat_mask_t;

    Type
     { PCM class }
      _snd_pcm_class = LongInt;
      snd_pcm_class_t = _snd_pcm_class;
    Const
      SND_PCM_CLASS_GENERIC = 0;   { standard device }
      SND_PCM_CLASS_MULTI = 1;     { multichannel device }
      SND_PCM_CLASS_MODEM = 2;     { software modem device }
      SND_PCM_CLASS_DIGITIZER = 3; { digitizer device }
      SND_PCM_CLASS_LAST = SND_PCM_CLASS_DIGITIZER;

    Type
     { PCM subclass }
      _snd_pcm_subclass = LongInt;
      snd_pcm_subclass_t = _snd_pcm_subclass;
    Const
      SND_PCM_SUBCLASS_GENERIC_MIX = 0; { subdevices are mixed together }
      SND_PCM_SUBCLASS_MULTI_MIX = 1;   { multichannel subdevices are mixed together }
      SND_PCM_SUBCLASS_LAST = SND_PCM_SUBCLASS_MULTI_MIX;

    Type
     { PCM stream (direction) }
      _snd_pcm_stream = LongInt;
      snd_pcm_stream_t = _snd_pcm_stream;
    Const
      SND_PCM_STREAM_PLAYBACK = 0; { Playback stream }
      SND_PCM_STREAM_CAPTURE = 1;  { Capture stream }
      SND_PCM_STREAM_LAST = SND_PCM_STREAM_CAPTURE;

    Type
     { PCM access type }
      _snd_pcm_access = LongInt;
      snd_pcm_access_t = _snd_pcm_access;
      PSnd_PCM_Access_T = ^Snd_PCM_Access_T;

    Const
      SND_PCM_ACCESS_MMAP_INTERLEAVED = 0;    { mmap access with simple interleaved channels }
      SND_PCM_ACCESS_MMAP_NONINTERLEAVED = 1; { mmap access with simple non interleaved channels }
      SND_PCM_ACCESS_MMAP_COMPLEX = 2;        { mmap access with complex placement }
      SND_PCM_ACCESS_RW_INTERLEAVED = 3;      { snd_pcm_readi/snd_pcm_writei access }
      SND_PCM_ACCESS_RW_NONINTERLEAVED = 4;   { snd_pcm_readn/snd_pcm_writen access }
      SND_PCM_ACCESS_LAST = SND_PCM_ACCESS_RW_NONINTERLEAVED;

    Type
     { PCM sample format }
      _Snd_PCM_Format = LongInt;
      snd_pcm_format_t = _Snd_PCM_Format;
      PSnd_PCM_Format_T = ^Snd_PCM_Format_T;
    Const
      SND_PCM_FORMAT_UNKNOWN = -1;            { Unknown }
      SND_PCM_FORMAT_S8 = 0;                  { Signed 8 bit }
      SND_PCM_FORMAT_U8 = 1;                  { Unsigned 8 bit }
      SND_PCM_FORMAT_S16_LE = 2;              { Signed 16 bit Little Endian }
      SND_PCM_FORMAT_S16_BE = 3;              { Signed 16 bit Big Endian }
      SND_PCM_FORMAT_U16_LE = 4;              { Unsigned 16 bit Little Endian }
      SND_PCM_FORMAT_U16_BE = 5;              { Unsigned 16 bit Big Endian }
      SND_PCM_FORMAT_S24_LE = 6;              { Signed 24 bit Little Endian using low three bytes in 32-bit word }
      SND_PCM_FORMAT_S24_BE = 7;              { Signed 24 bit Big Endian using low three bytes in 32-bit word }
      SND_PCM_FORMAT_U24_LE = 8;              { Unsigned 24 bit Little Endian using low three bytes in 32-bit word }
      SND_PCM_FORMAT_U24_BE = 9;              { Unsigned 24 bit Big Endian using low three bytes in 32-bit word }
      SND_PCM_FORMAT_S32_LE = 10;             { Signed 32 bit Little Endian }
      SND_PCM_FORMAT_S32_BE = 11;             { Signed 32 bit Big Endian }
      SND_PCM_FORMAT_U32_LE = 12;             { Unsigned 32 bit Little Endian }
      SND_PCM_FORMAT_U32_BE = 13;             { Unsigned 32 bit Big Endian }
      SND_PCM_FORMAT_FLOAT_LE = 14;           { Float 32 bit Little Endian, Range -1.0 to 1.0 }
      SND_PCM_FORMAT_FLOAT_BE = 15;           { Float 32 bit Big Endian, Range -1.0 to 1.0 }
      SND_PCM_FORMAT_FLOAT64_LE = 16;         { Float 64 bit Little Endian, Range -1.0 to 1.0 }
      SND_PCM_FORMAT_FLOAT64_BE = 17;         { Float 64 bit Big Endian, Range -1.0 to 1.0 }
      SND_PCM_FORMAT_IEC958_SUBFRAME_LE = 18; { IEC-958 Little Endian }
      SND_PCM_FORMAT_IEC958_SUBFRAME_BE = 19; { IEC-958 Big Endian }
      SND_PCM_FORMAT_MU_LAW = 20;             { Mu-Law }
      SND_PCM_FORMAT_A_LAW = 21;              { A-Law }
      SND_PCM_FORMAT_IMA_ADPCM = 22;          { Ima-ADPCM }
      SND_PCM_FORMAT_MPEG = 23;               { MPEG }
      SND_PCM_FORMAT_GSM = 24;                { GSM }
      SND_PCM_FORMAT_SPECIAL = 31; {override} { Special }
      SND_PCM_FORMAT_S24_3LE = 32; {override} { Signed 24bit Little Endian in 3bytes format }
      SND_PCM_FORMAT_S24_3BE = 33;            { Signed 24bit Big Endian in 3bytes format }
      SND_PCM_FORMAT_U24_3LE = 34;            { Unsigned 24bit Little Endian in 3bytes format }
      SND_PCM_FORMAT_U24_3BE = 35;            { Unsigned 24bit Big Endian in 3bytes format }
      SND_PCM_FORMAT_S20_3LE = 36;            { Signed 20bit Little Endian in 3bytes format }
      SND_PCM_FORMAT_S20_3BE = 37;            { Signed 20bit Big Endian in 3bytes format }
      SND_PCM_FORMAT_U20_3LE = 38;            { Unsigned 20bit Little Endian in 3bytes format }
      SND_PCM_FORMAT_U20_3BE = 39;            { Unsigned 20bit Big Endian in 3bytes format }
      SND_PCM_FORMAT_S18_3LE = 40;            { Signed 18bit Little Endian in 3bytes format }
      SND_PCM_FORMAT_S18_3BE = 41;            { Signed 18bit Big Endian in 3bytes format }
      SND_PCM_FORMAT_U18_3LE = 42;            { Unsigned 18bit Little Endian in 3bytes format }
      SND_PCM_FORMAT_U18_3BE = 43;            { Unsigned 18bit Big Endian in 3bytes format }
      SND_PCM_FORMAT_G723_24 = 44;            { G.723 (ADPCM) 24 kbit/s, 8 samples in 3 bytes }
      SND_PCM_FORMAT_G723_24_1B = 45;         { G.723 (ADPCM) 24 kbit/s, 1 sample in 1 byte }
      SND_PCM_FORMAT_G723_40 = 46;            { G.723 (ADPCM) 40 kbit/s, 8 samples in 3 bytes }
      SND_PCM_FORMAT_G723_40_1B = 47;         { G.723 (ADPCM) 40 kbit/s, 1 sample in 1 byte }
      SND_PCM_FORMAT_DSD_U8 = 48;             { Direct Stream Digital (DSD) in 1-byte samples (x8) }
      SND_PCM_FORMAT_DSD_U16_LE = 49;         { Direct Stream Digital (DSD) in 2-byte samples (x16) }
      SND_PCM_FORMAT_DSD_U32_LE = 50;         { Direct Stream Digital (DSD) in 4-byte samples (x32) }
      SND_PCM_FORMAT_DSD_U16_BE = 51;         { Direct Stream Digital (DSD) in 2-byte samples (x16) }
      SND_PCM_FORMAT_DSD_U32_BE = 52;         { Direct Stream Digital (DSD) in 4-byte samples (x32) }
      SND_PCM_FORMAT_LAST = SND_PCM_FORMAT_DSD_U32_BE;
     {$IfDef Little_Endian}
      SND_PCM_FORMAT_S16 = SND_PCM_FORMAT_S16_LE;                         { Signed 16 bit CPU endian }
      SND_PCM_FORMAT_U16 = SND_PCM_FORMAT_U16_LE;                         { Unsigned 16 bit CPU endian }
      SND_PCM_FORMAT_S24 = SND_PCM_FORMAT_S24_LE;                         { Signed 24 bit CPU endian }
      SND_PCM_FORMAT_U24 = SND_PCM_FORMAT_U24_LE;                         { Unsigned 24 bit CPU endian }
      SND_PCM_FORMAT_S32 = SND_PCM_FORMAT_S32_LE;                         { Signed 32 bit CPU endian }
      SND_PCM_FORMAT_U32 = SND_PCM_FORMAT_U32_LE;                         { Unsigned 32 bit CPU endian }
      SND_PCM_FORMAT_FLOAT = SND_PCM_FORMAT_FLOAT_LE;                     { Float 32 bit CPU endian }
      SND_PCM_FORMAT_FLOAT64 = SND_PCM_FORMAT_FLOAT64_LE;                 { Float 64 bit CPU endian }
      SND_PCM_FORMAT_IEC958_SUBFRAME = SND_PCM_FORMAT_IEC958_SUBFRAME_LE; { IEC-958 CPU Endian }
     {$Else}
     {$IfDef Big_Endian}
      SND_PCM_FORMAT_S16 = SND_PCM_FORMAT_S16_BE;                         { Signed 16 bit CPU endian }
      SND_PCM_FORMAT_U16 = SND_PCM_FORMAT_U16_BE;                         { Unsigned 16 bit CPU endian }
      SND_PCM_FORMAT_S24 = SND_PCM_FORMAT_S24_BE;                         { Signed 24 bit CPU endian }
      SND_PCM_FORMAT_U24 = SND_PCM_FORMAT_U24_BE;                         { Unsigned 24 bit CPU endian }
      SND_PCM_FORMAT_S32 = SND_PCM_FORMAT_S32_BE;                         { Signed 32 bit CPU endian }
      SND_PCM_FORMAT_U32 = SND_PCM_FORMAT_U32_BE;                         { Unsigned 32 bit CPU endian }
      SND_PCM_FORMAT_FLOAT = SND_PCM_FORMAT_FLOAT_BE;                     { Float 32 bit CPU endian }
      SND_PCM_FORMAT_FLOAT64 = SND_PCM_FORMAT_FLOAT64_BE;                 { Float 64 bit CPU endian }
      SND_PCM_FORMAT_IEC958_SUBFRAME = SND_PCM_FORMAT_IEC958_SUBFRAME_BE; { IEC-958 CPU Endian }
     {$Else}
      Unknown endian.
     {$EndIf} {big}
     {$EndIf} {little}

    Type
     { PCM sample subformat }
      _snd_pcm_subformat = LongInt;
      snd_pcm_subformat_t = _snd_pcm_subformat;
      PSnd_PCM_SubFormat_T = ^Snd_PCM_SubFormat_T;
    Const
      SND_PCM_SUBFORMAT_STD = 0; { Standard }
      SND_PCM_SUBFORMAT_LAST = SND_PCM_SUBFORMAT_STD;

    Type
     { PCM state }
      _snd_pcm_state = LongInt;
      snd_pcm_state_t = _snd_pcm_state;
    Const
      SND_PCM_STATE_OPEN = 0;         { Open }
      SND_PCM_STATE_SETUP = 1;        { Setup installed }
      SND_PCM_STATE_PREPARED = 2;     { Ready to start }
      SND_PCM_STATE_RUNNING = 3;      { Running }
      SND_PCM_STATE_XRUN = 4;         { Stopped: underrun (playback) or overrun (capture) detected }
      SND_PCM_STATE_DRAINING = 5;     { Draining: running (playback) or stopped (capture) }
      SND_PCM_STATE_PAUSED = 6;       { Paused }
      SND_PCM_STATE_SUSPENDED = 7;    { Hardware is suspended }
      SND_PCM_STATE_DISCONNECTED = 8; { Hardware is disconnected }
      SND_PCM_STATE_LAST = SND_PCM_STATE_DISCONNECTED;

    Type
     { PCM start mode }
      _snd_pcm_start = LongInt;
      snd_pcm_start_t = _snd_pcm_start;
    Const
      SND_PCM_START_DATA = 0;     { Automatic start on data read/write }
      SND_PCM_START_EXPLICIT = 1; { Explicit start }
      SND_PCM_START_LAST = SND_PCM_START_EXPLICIT;

    Type
     { PCM xrun mode }
      _snd_pcm_xrun = LongInt;
       snd_pcm_xrun_t = _snd_pcm_xrun;
    Const
      SND_PCM_XRUN_NONE = 0; { Xrun detection disabled }
      SND_PCM_XRUN_STOP = 1; { Stop on xrun detection }
      SND_PCM_XRUN_LAST = SND_PCM_XRUN_STOP;

    Type
     { PCM timestamp mode }
      _snd_pcm_tstamp = LongInt;
      snd_pcm_tstamp_t = _snd_pcm_tstamp;
    Const
      SND_PCM_TSTAMP_NONE = 0;                     { No timestamp }
      SND_PCM_TSTAMP_ENABLE = 1;                   { Update timestamp at every hardware position update }
      SND_PCM_TSTAMP_MMAP = SND_PCM_TSTAMP_ENABLE; { Equivalent with #SND_PCM_TSTAMP_ENABLE, just for compatibility with older versions }
      SND_PCM_TSTAMP_LAST = SND_PCM_TSTAMP_ENABLE;

    Type
      _snd_pcm_tstamp_type = LongInt;
      snd_pcm_tstamp_type_t = _snd_pcm_tstamp_type;
    Const
      SND_PCM_TSTAMP_TYPE_GETTIMEOFDAY = 0;  { gettimeofday equivalent }
      SND_PCM_TSTAMP_TYPE_MONOTONIC = 1;     { posix_clock_monotonic equivalent }
      SND_PCM_TSTAMP_TYPE_MONOTONIC_RAW = 2; { monotonic_raw (no NTP) }
      SND_PCM_TSTAMP_TYPE_LAST = SND_PCM_TSTAMP_TYPE_MONOTONIC_RAW;

    Type
      _snd_pcm_audio_tstamp_config = packed record { 5 of max 16 bits used }
                                       flag0: Word;
                                      { Type_Requested: 4 bits }
                                      { Report_Delay: 1 bit } { add total delay to A/D or D/A }
                                     End;
      snd_pcm_audio_tstamp_config_t = _snd_pcm_audio_tstamp_config;
      PSnd_PCM_Audio_TStamp_Config_T = ^Snd_PCM_Audio_TStamp_Config_T;

    Type
      _snd_pcm_audio_tstamp_report = packed record { 6 of max 16 bits used for bit-fields }
                                       flag0: Word;
                                      { Valid: 1 bit }        { for backwards compatibility }
                                      { Actual_Type: 4 bits } { actual type if hardware could not support requested timestamp }
                                      { Accuracy: 1 bit }     { accuracy represented in ns units }
                                      { 0 if accuracy unknown, 1 if accuracy field is valid }
                                       accuracy: DWord;       { up to 4.29s, will be packed in separate field  }
                                     End;
      snd_pcm_audio_tstamp_report_t = _snd_pcm_audio_tstamp_report;
      PSnd_PCM_Audio_TStamp_Report_T = ^Snd_PCM_Audio_TStamp_Report_T;

    Type
     { Unsigned frames quantity }
      PSnd_PCM_UFrames_T = ^Snd_PCM_UFrames_T;
      snd_pcm_uframes_t = ULong;
     { Signed frames quantity }
      PSnd_PCM_SFrames_T = ^Snd_PCM_SFrames_T;
      snd_pcm_sframes_t = Long;

    Const
      SND_PCM_NONBLOCK = $1;             { Non blocking mode (flag for open mode) \hideinitializer }
      SND_PCM_ASYNC = $2;                { Async notification (flag for open mode) \hideinitializer }
      SND_PCM_ABORT = $8000;             { In an abort state (internal, not allowed for open) }
      SND_PCM_NO_AUTO_RESAMPLE = $10000; { Disable automatic (but not forced!) rate resamplinig }
      SND_PCM_NO_AUTO_CHANNELS = $20000; { Disable automatic (but not forced!) channel conversion }
      SND_PCM_NO_AUTO_FORMAT = $40000;   { Disable automatic (but not forced!) format conversion }
      SND_PCM_NO_SOFTVOL = $80000;       { Disable soft volume control }

    Type
{Undefine type}
      Snd_PCM_T = packed record
                  End;
{End}
      PSnd_PCM_T = ^Snd_PCM_T;
     { PCM handle }
      _snd_pcm = snd_pcm_t;
     { PCM type }
      _snd_pcm_type = LongInt;
    Const
      SND_PCM_TYPE_HW = 0;            { Kernel level PCM }
      SND_PCM_TYPE_HOOKS = 1;         { Hooked PCM }
      SND_PCM_TYPE_MULTI = 2;         { One or more linked PCM with exclusive access to selected channels }
      SND_PCM_TYPE_FILE = 3;          { File writing plugin }
      SND_PCM_TYPE_NULL = 4;          { Null endpoint PCM }
      SND_PCM_TYPE_SHM = 5;           { Shared memory client PCM }
      SND_PCM_TYPE_INET = 6;          { INET client PCM (not yet implemented) }
      SND_PCM_TYPE_COPY = 7;          { Copying plugin }
      SND_PCM_TYPE_LINEAR = 8;        { Linear format conversion PCM }
      SND_PCM_TYPE_ALAW = 9;          { A-Law format conversion PCM }
      SND_PCM_TYPE_MULAW = 10;        { Mu-Law format conversion PCM }
      SND_PCM_TYPE_ADPCM = 11;        { IMA-ADPCM format conversion PCM }
      SND_PCM_TYPE_RATE = 12;         { Rate conversion PCM }
      SND_PCM_TYPE_ROUTE = 13;        { Attenuated static route PCM }
      SND_PCM_TYPE_PLUG = 14;         { Format adjusted PCM }
      SND_PCM_TYPE_SHARE = 15;        { Sharing PCM }
      SND_PCM_TYPE_METER = 16;        { Meter plugin }
      SND_PCM_TYPE_MIX = 17;          { Mixing PCM }
      SND_PCM_TYPE_DROUTE = 18;       { Attenuated dynamic route PCM (not yet implemented) }
      SND_PCM_TYPE_LBSERVER = 19;     { Loopback server plugin (not yet implemented) }
      SND_PCM_TYPE_LINEAR_FLOAT = 20; { Linear Integer <-> Linear Float format conversion PCM }
      SND_PCM_TYPE_LADSPA = 21;       { LADSPA integration plugin }
      SND_PCM_TYPE_DMIX = 22;         { Direct Mixing plugin }
      SND_PCM_TYPE_JACK = 23;         { Jack Audio Connection Kit plugin }
      SND_PCM_TYPE_DSNOOP = 24;       { Direct Snooping plugin }
      SND_PCM_TYPE_DSHARE = 25;       { Direct Sharing plugin }
      SND_PCM_TYPE_IEC958 = 26;       { IEC958 subframe plugin }
      SND_PCM_TYPE_SOFTVOL = 27;      { Soft volume plugin }
      SND_PCM_TYPE_IOPLUG = 28;       { External I/O plugin }
      SND_PCM_TYPE_EXTPLUG = 29;      { External filter plugin }
      SND_PCM_TYPE_MMAP_EMUL = 30;    { Mmap-emulation plugin }
      SND_PCM_TYPE_LAST = SND_PCM_TYPE_MMAP_EMUL;

    Type
     { PCM type }
      snd_pcm_type_t = _snd_pcm_type;
     { PCM area specification }
      _snd_pcm_channel_area = packed record
                                addr: Pointer; { base address of channel samples }
                                first,         { offset to first sample in bits }
                                step: DWord;   { samples distance in bits }
                              End;
      snd_pcm_channel_area_t = _snd_pcm_channel_area;
      PSnd_PCM_Channel_Area_T = ^Snd_PCM_Channel_Area_T;
     { PCM synchronization ID }
      _snd_pcm_sync_id = packed record
                           case LongInt of
                             0: ( id: packed array[ 0 .. 15 ] of Byte );   { 8-bit ID }
                             1: ( id16: packed array[ 0 .. 7 ] of Word );  { 16-bit ID }
                             2: ( id32: packed array[ 0 .. 3 ] of DWord ); { 32-bit ID }
                         End;
      snd_pcm_sync_id_t = _snd_pcm_sync_id;
{Undefined type}
      Snd_PCM_Scope_T = packed record
                        End;
{End}
     { #SND_PCM_TYPE_METER scope handle }
      _snd_pcm_scope = snd_pcm_scope_t;
      PSnd_PCM_Scope_T = ^Snd_PCM_Scope_T;


    Function snd_pcm_open( Var pcm: Psnd_pcm_t; FileName: PChar; stream: snd_pcm_stream_t; mode: LongInt ): LongInt; cdecl;

    Function snd_pcm_open_lconf( Var pcm: Psnd_pcm_t; FileName: PChar; stream: snd_pcm_stream_t; mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_pcm_open_fallback( Var pcm: Psnd_pcm_t; root: Psnd_config_t; FileName, orig_name: PChar; stream: snd_pcm_stream_t; mode: LongInt ): LongInt; cdecl;

    Function snd_pcm_close( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_name( pcm: Psnd_pcm_t ):PChar; cdecl;

    Function snd_pcm_type( pcm: Psnd_pcm_t ): snd_pcm_type_t; cdecl;

    Function snd_pcm_stream( pcm:Psnd_pcm_t ): snd_pcm_stream_t; cdecl;

    Function snd_pcm_poll_descriptors_count( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_poll_descriptors( pcm: Psnd_pcm_t; pfds: Pointer {Ppollfd}; space: DWord ): LongInt; cdecl;

    Function snd_pcm_poll_descriptors_revents( pcm: Psnd_pcm_t; pfds: Pointer {Ppollfd}; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function _snd_pcm_nonblock( pcm: Psnd_pcm_t; nonblock: LongInt ): LongInt; cdecl;

    Function _Snd_PCM_Abort( PCM: PSnd_PCM_T ): LongInt;

    Function snd_async_handler_get_pcm( handler: Psnd_async_handler_t ): Psnd_pcm_t; cdecl;

    Function snd_pcm_info( pcm: Psnd_pcm_t; info: Psnd_pcm_info_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_current( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_free( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_current( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t ): LongInt; cdecl;

    Function snd_pcm_sw_params( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t ): LongInt; cdecl;

    Function snd_pcm_prepare( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_reset( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_status( pcm: Psnd_pcm_t; status: Psnd_pcm_status_t ): LongInt; cdecl;

    Function snd_pcm_start( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_drop( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_drain( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_pause( pcm: Psnd_pcm_t; enable: LongInt ): LongInt; cdecl;

    Function snd_pcm_state( pcm: Psnd_pcm_t ): snd_pcm_state_t; cdecl;

    Function snd_pcm_hwsync( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_delay( pcm: Psnd_pcm_t; delayp: Psnd_pcm_sframes_t ): LongInt; cdecl;

    Function snd_pcm_resume( pcm: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_htimestamp( pcm: Psnd_pcm_t; avail: Psnd_pcm_uframes_t; tstamp: Psnd_htimestamp_t ): LongInt; cdecl;

    Function snd_pcm_avail( pcm: Psnd_pcm_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_avail_update( pcm: Psnd_pcm_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_avail_delay( pcm: Psnd_pcm_t; availp: Psnd_pcm_sframes_t; delayp: Psnd_pcm_sframes_t ): LongInt; cdecl;

    Function snd_pcm_rewindable( pcm: Psnd_pcm_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_rewind( pcm: Psnd_pcm_t; frames: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_forwardable( pcm: Psnd_pcm_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_forward( pcm: Psnd_pcm_t; frames: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_writei( pcm: Psnd_pcm_t; buffer: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_readi( pcm: Psnd_pcm_t; buffer: Pointer; size :snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_writen( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_readn( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_wait( pcm: Psnd_pcm_t; timeout: LongInt ): LongInt; cdecl;

    Function snd_pcm_link( pcm1, pcm2: Psnd_pcm_t ): LongInt; cdecl;

    Function snd_pcm_unlink( pcm: Psnd_pcm_t ): LongInt; cdecl;

    const
     { channel mapping API version number }
      SND_CHMAP_API_VERSION = ((1 shl 16) or (0 shl 8)) or 1;

    Type
     { channel map list type }
      snd_pcm_chmap_type = LongInt;
    Const
      SND_CHMAP_TYPE_NONE = 0;                     { unspecified channel position }
      SND_CHMAP_TYPE_FIXED = 1;                    { fixed channel position }
      SND_CHMAP_TYPE_VAR = 2;                      { freely swappable channel position }
      SND_CHMAP_TYPE_PAIRED = 3;                   { pair-wise swappable channel position }
      SND_CHMAP_TYPE_LAST = SND_CHMAP_TYPE_PAIRED; { last entry }
    Type
     { channel positions }
      snd_pcm_chmap_position = LongInt;
    Const
      SND_CHMAP_UNKNOWN = 0; { unspecified }
      SND_CHMAP_NA = 1;      { N/A, silent }
      SND_CHMAP_MONO = 2;    { mono stream }
      SND_CHMAP_FL = 3;      { front left }
      SND_CHMAP_FR = 4;      { front right }
      SND_CHMAP_RL = 5;      { rear left }
      SND_CHMAP_RR = 6;      { rear right }
      SND_CHMAP_FC = 7;      { front center }
      SND_CHMAP_LFE = 8;     { LFE }
      SND_CHMAP_SL = 9;      { side left }
      SND_CHMAP_SR = 10;     { side right }
      SND_CHMAP_RC = 11;     { rear center }
      SND_CHMAP_FLC = 12;    { front left center }
      SND_CHMAP_FRC = 13;    { front right center }
      SND_CHMAP_RLC = 14;    { rear left center }
      SND_CHMAP_RRC = 15;    { rear right center }
      SND_CHMAP_FLW = 16;    { front left wide }
      SND_CHMAP_FRW = 17;    { front right wide }
      SND_CHMAP_FLH = 18;    { front left high }
      SND_CHMAP_FCH = 19;    { front center high }
      SND_CHMAP_FRH = 20;    { front right high }
      SND_CHMAP_TC = 21;     { top center }
      SND_CHMAP_TFL = 22;    { top front left }
      SND_CHMAP_TFR = 23;    { top front right }
      SND_CHMAP_TFC = 24;    { top front center }
      SND_CHMAP_TRL = 25;    { top rear left }
      SND_CHMAP_TRR = 26;    { top rear right }
      SND_CHMAP_TRC = 27;    { top rear center }
      SND_CHMAP_TFLC = 28;   { top front left center }
      SND_CHMAP_TFRC = 29;   { top front right center }
      SND_CHMAP_TSL = 30;    { top side left }
      SND_CHMAP_TSR = 31;    { top side right }
      SND_CHMAP_LLFE = 32;   { left LFE }
      SND_CHMAP_RLFE = 33;   { right LFE }
      SND_CHMAP_BC = 34;     { bottom center }
      SND_CHMAP_BLC = 35;    { bottom left center }
      SND_CHMAP_BRC = 36;    { bottom right center }
      SND_CHMAP_LAST = SND_CHMAP_BRC;

    Const
     { bitmask for channel position }
      SND_CHMAP_POSITION_MASK = $ffff;
     { bit flag indicating the channel is phase inverted }
      SND_CHMAP_PHASE_INVERSE = $01 shl 16;
     { bit flag indicating the non-standard channel value }
      SND_CHMAP_DRIVER_SPEC = $02 shl 16;

    Type
     { the channel map header }
      snd_pcm_chmap = packed record
                        channels: DWord;                      { number of channels }
                        pos: packed array[ 0 .. 0 ] of DWord; { channel position array }
                      End;
      snd_pcm_chmap_t = snd_pcm_chmap;
      PSnd_PCM_ChMap_T = ^Snd_PCM_ChMap_T;
     { the header of array items returned from snd_pcm_query_chmaps() }
      snd_pcm_chmap_query = packed record
                              _type: snd_pcm_chmap_type; { channel map type }
                              map: snd_pcm_chmap_t;      { available channel map }
                            End;
      snd_pcm_chmap_query_t = snd_pcm_chmap_query;
      PSnd_PCM_ChMap_Query_T = ^Snd_PCM_ChMap_Query_T;
      PPSnd_PCM_ChMap_Query_T = ^PSnd_PCM_ChMap_Query_T;

    Function snd_pcm_query_chmaps( pcm: Psnd_pcm_t ): PPSnd_pcm_chmap_query_t; cdecl;

    Function snd_pcm_query_chmaps_from_hw( card, dev, subdev: LongInt; stream: snd_pcm_stream_t ): PPsnd_pcm_chmap_query_t; cdecl;

    Procedure snd_pcm_free_chmaps( Var maps: Psnd_pcm_chmap_query_t ); cdecl;

    Function snd_pcm_get_chmap( pcm: Psnd_pcm_t ): Psnd_pcm_chmap_t; cdecl;

    Function snd_pcm_set_chmap( pcm: Psnd_pcm_t; map: Psnd_pcm_chmap_t ): LongInt; cdecl;

    Function snd_pcm_chmap_type_name( val: snd_pcm_chmap_type ): PChar; cdecl;

    Function snd_pcm_chmap_name( val: snd_pcm_chmap_position ): PChar; cdecl;

    Function snd_pcm_chmap_long_name( val: snd_pcm_chmap_position ): PChar; cdecl;

    Function snd_pcm_chmap_print( map: Psnd_pcm_chmap_t; maxlen: size_t; buf: PChar ): LongInt; cdecl;

    Function snd_pcm_chmap_from_string( str: PChar ): DWord; cdecl;

    Function snd_pcm_chmap_parse_string( str: PChar ): Psnd_pcm_chmap_t; cdecl;

(*
    int snd_pcm_mixer_element(snd_pcm_t *pcm, snd_mixer_t *mixer, snd_mixer_elem_t **elem);
*)

    (*
     * application helpers - these functions are implemented on top
     * of the basic API
     *)

    Function snd_pcm_recover( pcm: Psnd_pcm_t; err, silent: LongInt ): LongInt; cdecl;

    Function snd_pcm_set_params( pcm: Psnd_pcm_t; format: snd_pcm_format_t; access: snd_pcm_access_t; channels, rate: DWord; soft_resample: LongInt; latency: DWord ): LongInt; cdecl;

    Function snd_pcm_get_params( pcm: Psnd_pcm_t; buffer_size, period_size: Psnd_pcm_uframes_t ): LongInt; cdecl;

    (*
     * defgroup PCM_Info Stream Information
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_info_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_pcm_info_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_pcm_info_alloca( Var ptr: PSnd_PCM_Info_T ): LongInt;

    Function snd_pcm_info_malloc( Var ptr: Psnd_pcm_info_t ): LongInt; cdecl;

    Procedure snd_pcm_info_free( obj: Psnd_pcm_info_t ); cdecl;

    Procedure snd_pcm_info_copy( dst: Psnd_pcm_info_t; src: Psnd_pcm_info_t ); cdecl;

    Function snd_pcm_info_get_device( obj: Psnd_pcm_info_t ): DWord; cdecl;

    Function snd_pcm_info_get_subdevice( obj: Psnd_pcm_info_t ): DWord; cdecl;

    Function snd_pcm_info_get_stream( obj: Psnd_pcm_info_t ): snd_pcm_stream_t; cdecl;

    Function snd_pcm_info_get_card( obj: Psnd_pcm_info_t ): LongInt; cdecl;

    Function snd_pcm_info_get_id( obj: Psnd_pcm_info_t ): PChar; cdecl;

    Function snd_pcm_info_get_name( obj: Psnd_pcm_info_t ): PChar; cdecl;

    Function snd_pcm_info_get_subdevice_name( obj: Psnd_pcm_info_t ): PChar; cdecl;

    Function snd_pcm_info_get_class( obj: Psnd_pcm_info_t ): snd_pcm_class_t; cdecl;

    Function snd_pcm_info_get_subclass( obj: Psnd_pcm_info_t ): snd_pcm_subclass_t; cdecl;

    Function snd_pcm_info_get_subdevices_count( obj: Psnd_pcm_info_t ): DWord; cdecl;

    Function snd_pcm_info_get_subdevices_avail( obj: Psnd_pcm_info_t ): DWord; cdecl;

    Function snd_pcm_info_get_sync( obj: Psnd_pcm_info_t ): snd_pcm_sync_id_t; cdecl;

    Procedure snd_pcm_info_set_device( obj: Psnd_pcm_info_t; val: DWord ); cdecl;

    Procedure snd_pcm_info_set_subdevice( obj: Psnd_pcm_info_t; val: DWord ); cdecl;

    Procedure snd_pcm_info_set_stream( obj: Psnd_pcm_info_t; val :snd_pcm_stream_t ); cdecl;

    (*
     *
     * defgroup PCM_HW_Params Hardware Parameters
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_hw_params_any( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_can_mmap_sample_resolution( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_is_double( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_is_batch( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_is_block_transfer( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_is_monotonic( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_can_overrange( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_can_pause( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_can_resume( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_is_half_duplex( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_is_joint_duplex( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_can_sync_start( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_can_disable_period_wakeup( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_supports_audio_wallclock_ts( params: Psnd_pcm_hw_params_t ): LongInt; cdecl; { deprecated, use audio_ts_type }

{$IfDef New}

    Function snd_pcm_hw_params_supports_audio_ts_type( params: Psnd_pcm_hw_params_t; _type: LongInt ): LongInt; cdecl;

{$EndIf}

    Function snd_pcm_hw_params_get_rate_numden( params: Psnd_pcm_hw_params_t; Var rate_num, rate_den: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_sbits( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_fifo_size( params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

{$IfDef Translate}
{#if 0}

    type
      _snd_pcm_hw_strategy = snd_pcm_hw_strategy_t;
     { choices need to be sorted on ascending badness }
      _snd_pcm_hw_strategy_simple_choices_list = packed record
                                                   value,
                                                   badness: DWord;
                                                 End;
      snd_pcm_hw_strategy_simple_choices_list_t = _snd_pcm_hw_strategy_simple_choices_list;

    Function snd_pcm_hw_params_strategy( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; strategy: Psnd_pcm_hw_strategy_t; badness_min, badness_max: DWord ): LongInt; cdecl;
      external External_library name 'snd_pcm_hw_params_strategy';

    Procedure snd_pcm_hw_strategy_free( strategy: Psnd_pcm_hw_strategy_t ); cdecl;
      external External_library name 'snd_pcm_hw_strategy_free';

    Function snd_pcm_hw_strategy_simple( Var strategyp: Psnd_pcm_hw_strategy_t; badness_min, badness_max: DWord ): LongInt; cdecl;
      external External_library name 'snd_pcm_hw_strategy_simple';

    Function snd_pcm_hw_params_try_explain_failure( pcm: Psnd_pcm_t; fail, success: Psnd_pcm_hw_params_t; depth: DWord; out: Psnd_output_t ): LongInt; cdecl;
      external External_library name 'snd_pcm_hw_params_try_explain_failure';

{#endif}
{$EndIf}

    Function snd_pcm_hw_params_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_pcm_hw_params_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_pcm_hw_params_alloca( Var ptr: PSnd_PCm_Hw_Params_T ): LongInt;

    Function snd_pcm_hw_params_malloc( Var ptr: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Procedure snd_pcm_hw_params_free( obj: Psnd_pcm_hw_params_t ); cdecl;

    Procedure snd_pcm_hw_params_copy( dst, src: Psnd_pcm_hw_params_t ); cdecl;

{$IfNDef ALSA_LIBRARY_BUILD}
{$IfNDef ALSA_PCM_OLD_HW_PARAMS_API}

    Function snd_pcm_hw_params_get_access( params: Psnd_pcm_hw_params_t; Var _access: Snd_pcm_access_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_access( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: snd_pcm_access_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_access( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: snd_pcm_access_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_access_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: Psnd_pcm_access_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_access_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: Psnd_pcm_access_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_access_mask( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_access_mask_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_access_mask( params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_access_mask_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_format( params: Psnd_pcm_hw_params_t; Var Val: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_format( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_format( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_format_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; format: Psnd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_format_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; format: Psnd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_format_mask( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_format_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_hw_params_get_format_mask( params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_format_mask_t ); cdecl;

    Function snd_pcm_hw_params_get_subformat( params: Psnd_pcm_hw_params_t; Var subformat: snd_pcm_subformat_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_subformat( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: snd_pcm_subformat_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_subformat( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: snd_pcm_subformat_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_subformat_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: Psnd_pcm_subformat_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_subformat_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: Psnd_pcm_subformat_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_subformat_mask( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_subformat_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_hw_params_get_subformat_mask( params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_subformat_mask_t ); cdecl;

    Function snd_pcm_hw_params_get_channels( params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_channels_min( params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_channels_max( params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_channels( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min, max: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_channels_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_rate( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_rate_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_rate_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_rate( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var  val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_rate_resample( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_rate_resample( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_export_buffer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_export_buffer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_wakeup( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_wakeup( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_time( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_time_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_time_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_period_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_time_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_size( params: Psnd_pcm_hw_params_t; Var frames: snd_pcm_uframes_t; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_size_min( params: Psnd_pcm_hw_params_t; Var frames: snd_pcm_uframes_t; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_period_size_max( params: Psnd_pcm_hw_params_t; Var frames: snd_pcm_uframes_t; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_period_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; min: Psnd_pcm_uframes_t; mindir: PLongInt; max: Psnd_pcm_uframes_t; maxdir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_period_size_integer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_periods( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_periods_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_periods_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_periods( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_periods_integer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_buffer_time( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_buffer_time_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_buffer_time_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_buffer_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_time_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_buffer_size( params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_buffer_size_min( params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_get_buffer_size_max( params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_test_buffer_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; min, max: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_set_buffer_size_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

{$EndIf} {ALSA_PCM_OLD_HW_PARAMS_API}
{$EndIf} {ALSA_LIBRARY_BUILD}

    Function snd_pcm_hw_params_get_min_align( params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    (*
     *
     * defgroup PCM_SW_Params Software Parameters
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_sw_params_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_pcm_sw_params_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_pcm_sw_params_alloca( Var ptr: PSnd_PCM_SW_Params_T ): LongInt;

    Function snd_pcm_sw_params_malloc( Var ptr: Psnd_pcm_sw_params_t ): LongInt; cdecl;

    Procedure snd_pcm_sw_params_free( obj: Psnd_pcm_sw_params_t ); cdecl;

    Procedure snd_pcm_sw_params_copy( dst, src: Psnd_pcm_sw_params_t ); cdecl;

    Function snd_pcm_sw_params_get_boundary( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

{$IfNDef ALSA_LIBRARY_BUILD}
{$IfNDef ALSA_PCM_OLD_SW_PARAMS_API}

    Function snd_pcm_sw_params_set_tstamp_mode( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_tstamp_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_tstamp_mode( params: Psnd_pcm_sw_params_t; Var val: snd_pcm_tstamp_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_tstamp_type( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_tstamp_type_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_tstamp_type( params: Psnd_pcm_sw_params_t; Var val: snd_pcm_tstamp_type_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_avail_min( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_avail_min( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_period_event( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: LongInt ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_period_event( params: Psnd_pcm_sw_params_t; val: PLongInt ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_start_threshold( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_start_threshold( paramsm: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_stop_threshold( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_stop_threshold( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_silence_threshold( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_silence_threshold( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_set_silence_size( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_get_silence_size( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt; cdecl;

{$EndIf} {ALSA_PCM_OLD_SW_PARAMS_API}
{$EndIf} {ALSA_LIBRARY_BUILD}

{ include old API }
{$IfNDef ALSA_LIBRARY_BUILD}
{$IfDef ALSA_PCM_OLD_HW_PARAMS_API}
{$I pcm_old.h}
{$Else}
{$IfDef ALSA_PCM_OLD_SW_PARAMS_API}
{$I pcm_old.h}
{$EndIf} {ALSA_PCM_OLD_SW_PARAMS_API}
{$EndIf} {ALSA_PCM_OLD_HW_PARAMS_API}
{$EndIf} {ALSA_Library_Build}

    (*
     * defgroup PCM_Access Access Mask Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_access_mask_sizeof: size_t; cdecl;

    (* \hideinitializer
     * \brief allocate an empty #snd_pcm_access_mask_t using standard alloca
     * \param ptr returned pointer
     *)

    Function snd_pcm_access_mask_alloca( Var ptr: PSnd_PCM_Access_Mask_T ): LongInt;

    Function snd_pcm_access_mask_malloc( Var ptr: Psnd_pcm_access_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_access_mask_free( obj: Psnd_pcm_access_mask_t ); cdecl;

    Procedure snd_pcm_access_mask_copy( dst, src: Psnd_pcm_access_mask_t ); cdecl;

    Procedure snd_pcm_access_mask_none( mask: Psnd_pcm_access_mask_t ); cdecl;

    Procedure snd_pcm_access_mask_any( mask: Psnd_pcm_access_mask_t ); cdecl;

    Function snd_pcm_access_mask_test( mask: Psnd_pcm_access_mask_t; val: snd_pcm_access_t ): LongInt; cdecl;

    Function snd_pcm_access_mask_empty( mask: Psnd_pcm_access_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_access_mask_set( mask: Psnd_pcm_access_mask_t; val: snd_pcm_access_t ); cdecl;

    Procedure snd_pcm_access_mask_reset( mask: Psnd_pcm_access_mask_t; val: snd_pcm_access_t ); cdecl;

    (*
     * defgroup PCM_Format Format Mask Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_format_mask_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an empty #snd_pcm_format_mask_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_pcm_format_mask_alloca( Var ptr: PSnd_PCM_Format_Mask_T ): LongInt;

    Function snd_pcm_format_mask_malloc( Var ptr: Psnd_pcm_format_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_format_mask_free( obj: Psnd_pcm_format_mask_t ); cdecl;

    Procedure snd_pcm_format_mask_copy( dst, src: Psnd_pcm_format_mask_t ); cdecl;

    Procedure snd_pcm_format_mask_none( mask: Psnd_pcm_format_mask_t ); cdecl;

    Procedure snd_pcm_format_mask_any( mask: Psnd_pcm_format_mask_t ); cdecl;

    Function snd_pcm_format_mask_test( mask: Psnd_pcm_format_mask_t; val: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_mask_empty( mask: Psnd_pcm_format_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_format_mask_set( mask: Psnd_pcm_format_mask_t; val: snd_pcm_format_t ); cdecl;

    Procedure snd_pcm_format_mask_reset( mask: Psnd_pcm_format_mask_t; val: snd_pcm_format_t ); cdecl;

    (*
     * defgroup PCM_SubFormat Subformat Mask Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_subformat_mask_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an empty #snd_pcm_subformat_mask_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_pcm_subformat_mask_alloca( Var ptr: PSnd_PCM_SubFormat_Mask_T ): LongInt;

    Function snd_pcm_subformat_mask_malloc( Var ptr: Psnd_pcm_subformat_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_subformat_mask_free( obj: Psnd_pcm_subformat_mask_t ); cdecl;

    Procedure snd_pcm_subformat_mask_copy( dst, src: Psnd_pcm_subformat_mask_t ); cdecl;

    Procedure snd_pcm_subformat_mask_none( mask: Psnd_pcm_subformat_mask_t ); cdecl;

    Procedure snd_pcm_subformat_mask_any( mask: Psnd_pcm_subformat_mask_t ); cdecl;

    Function snd_pcm_subformat_mask_test( mask: Psnd_pcm_subformat_mask_t; val: snd_pcm_subformat_t ): LongInt; cdecl;

    Function snd_pcm_subformat_mask_empty( mask: Psnd_pcm_subformat_mask_t ): LongInt; cdecl;

    Procedure snd_pcm_subformat_mask_set( mask: Psnd_pcm_subformat_mask_t; val: snd_pcm_subformat_t ); cdecl;

    Procedure snd_pcm_subformat_mask_reset( mask: Psnd_pcm_subformat_mask_t; val: snd_pcm_subformat_t ); cdecl;

    (*
     * defgroup PCM_Status Status Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_status_sizeof: size_t; cdecl;

    (*
     * hideinitializer
     * brief allocate an invalid #snd_pcm_status_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_pcm_status_alloca( Var ptr: PSnd_PCM_Status_T ): LongInt;

    Function snd_pcm_status_malloc( Var ptr: Psnd_pcm_status_t ): LongInt; cdecl;

    Procedure snd_pcm_status_free( obj: Psnd_pcm_status_t ); cdecl;

    Procedure snd_pcm_status_copy( dst, src: Psnd_pcm_status_t ); cdecl;

    Function snd_pcm_status_get_state( obj: Psnd_pcm_status_t ): snd_pcm_state_t; cdecl;

    Procedure snd_pcm_status_get_trigger_tstamp( obj: Psnd_pcm_status_t; ptr: Psnd_timestamp_t ); cdecl;

    Procedure snd_pcm_status_get_trigger_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t ); cdecl;

    Procedure snd_pcm_status_get_tstamp( obj: Psnd_pcm_status_t; ptr: Psnd_timestamp_t ); cdecl;

    Procedure snd_pcm_status_get_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t ); cdecl;

    Procedure snd_pcm_status_get_audio_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t ); cdecl;

{$IfDef New}

    Procedure snd_pcm_status_get_driver_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t ); cdecl;

    Procedure snd_pcm_status_get_audio_htstamp_report( obj: Psnd_pcm_status_t; audio_tstamp_report: Psnd_pcm_audio_tstamp_report_t ); cdecl;

    Procedure snd_pcm_status_set_audio_htstamp_config( obj: Psnd_pcm_status_t; audio_tstamp_config: Psnd_pcm_audio_tstamp_config_t ); cdecl;

{$EndIf}

   { static inline void snd_pcm_pack_audio_tstamp_config(unsigned int *data, snd_pcm_audio_tstamp_config_t *config) }
    Procedure snd_pcm_pack_audio_tstamp_config( Var Data: DWord; Var Config: snd_pcm_audio_tstamp_config_t );

   { static inline void snd_pcm_unpack_audio_tstamp_report(unsigned int data, unsigned int accuracy, snd_pcm_audio_tstamp_report_t *report) }
    Procedure Snd_PCM_Unpack_Audio_TStamp_Report( Data, Accuracy: DWord; Var Report: Snd_PCM_Audio_TStamp_Report_T );

    Function snd_pcm_status_get_delay( Obj: PSnd_PCM_Status_T ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_status_get_avail( obj: Psnd_pcm_status_t ): snd_pcm_uframes_t; cdecl;

    Function snd_pcm_status_get_avail_max( obj: Psnd_pcm_status_t ): snd_pcm_uframes_t; cdecl;

    Function snd_pcm_status_get_overrange( obj: Psnd_pcm_status_t ): snd_pcm_uframes_t; cdecl;

    (*
     * defgroup PCM_Description Description Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_type_name( _type: snd_pcm_type_t ): PChar; cdecl;

    Function snd_pcm_stream_name( stream: snd_pcm_stream_t ): PChar; cdecl;

    Function snd_pcm_access_name( _access: snd_pcm_access_t ): PChar; cdecl;

    Function snd_pcm_format_name( format: snd_pcm_format_t ): PChar; cdecl;

    Function snd_pcm_format_description( format: snd_pcm_format_t ): PChar; cdecl;

    Function snd_pcm_subformat_name( subformat: snd_pcm_subformat_t ): PChar; cdecl;

    Function snd_pcm_subformat_description( subformat: snd_pcm_subformat_t ): PChar; cdecl;

    Function snd_pcm_format_value( _name: PChar ): snd_pcm_format_t; cdecl;

    Function snd_pcm_tstamp_mode_name( mode: snd_pcm_tstamp_t ): PChar; cdecl;

    Function snd_pcm_state_name( state: snd_pcm_state_t ): PChar; cdecl;

    (*
     *
     * defgroup PCM_Dump Debug Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_dump( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_pcm_dump_hw_setup( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_pcm_dump_sw_setup( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_pcm_dump_setup( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_pcm_hw_params_dump( params: Psnd_pcm_hw_params_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_pcm_sw_params_dump( params: Psnd_pcm_sw_params_t; out: Psnd_output_t ): LongInt; cdecl;

    Function snd_pcm_status_dump( status: Psnd_pcm_status_t; out: Psnd_output_t ): LongInt; cdecl;

    (*
     *
     * defgroup PCM_Direct Direct Access (MMAP) Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_mmap_begin( pcm: Psnd_pcm_t; Var areas: Psnd_pcm_channel_area_t; offset, frames: Psnd_pcm_uframes_t ): LongInt; cdecl;

    Function snd_pcm_mmap_commit( pcm: Psnd_pcm_t; offset, frames: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_mmap_writei( pcm: Psnd_pcm_t; buffer: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_mmap_readi( pcm: Psnd_pcm_t; buffer: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_mmap_writen( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_mmap_readn( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t; cdecl;

    (*
     *
     * defgroup PCM_Helpers Helper Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Function snd_pcm_format_signed( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_unsigned( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_linear( format: snd_pcm_format_t ): LongInt; cdecl;

    Function _snd_pcm_format_float( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_little_endian( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_big_endian( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_cpu_endian( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_width( format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_format_physical_width( format: snd_pcm_format_t ): LongInt; cdecl; { in bits }

    Function snd_pcm_build_linear_format( width, pwidth, unsignd, big_endian: LongInt ): snd_pcm_format_t; cdecl; { in bits }

    Function snd_pcm_format_size( format: snd_pcm_format_t; samples: size_t ): ssize_t; cdecl;

    Function snd_pcm_format_silence( format: snd_pcm_format_t ): Byte; cdecl;

    Function snd_pcm_format_silence_16( format: snd_pcm_format_t ): Word; cdecl;

    Function snd_pcm_format_silence_32( format: snd_pcm_format_t ): DWord; cdecl;

    Function snd_pcm_format_silence_64( format: snd_pcm_format_t ): QWord; cdecl;

    Function snd_pcm_format_set_silence( format: snd_pcm_format_t; buf: Pointer; samples: DWord ): LongInt; cdecl;

    Function snd_pcm_bytes_to_frames( pcm: Psnd_pcm_t; bytes: ssize_t ): snd_pcm_sframes_t; cdecl;

    Function snd_pcm_frames_to_bytes( pcm: Psnd_pcm_t; frames: snd_pcm_sframes_t ): ssize_t; cdecl;

    Function snd_pcm_bytes_to_samples( pcm: Psnd_pcm_t; bytes: ssize_t ): Long; cdecl;

    Function snd_pcm_samples_to_bytes( pcm: Psnd_pcm_t; samples: Long ): ssize_t; cdecl;

    Function snd_pcm_area_silence( dst_channel: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; samples: DWord; format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_areas_silence( dst_channels: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; channels: DWord; frames: snd_pcm_uframes_t; format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_area_copy( dst_channel: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; src_channel: Psnd_pcm_channel_area_t; src_offset: snd_pcm_uframes_t; samples: DWord;
                                format: snd_pcm_format_t ): LongInt; cdecl;

    Function snd_pcm_areas_copy( dst_channels: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; src_channels: Psnd_pcm_channel_area_t; src_offset: snd_pcm_uframes_t; channels: DWord;
                                 frames: snd_pcm_uframes_t; format: snd_pcm_format_t ): LongInt; cdecl;

    (*
     *
     * defgroup PCM_Hook Hook Extension
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    Type
     {* type of pcm hook }
      _snd_pcm_hook_type = LongInt;
      snd_pcm_hook_type_t = _snd_pcm_hook_type;
    Const
      SND_PCM_HOOK_TYPE_HW_PARAMS = 0;
      SND_PCM_HOOK_TYPE_HW_FREE = 1;
      SND_PCM_HOOK_TYPE_CLOSE = 2;
      SND_PCM_HOOK_TYPE_LAST = SND_PCM_HOOK_TYPE_CLOSE;

    Type
     { PCM hook container }
{Undefined type}
      Snd_PCM_Hook_T = packed Record
                       End;
{End}
      _snd_pcm_hook = snd_pcm_hook_t;
      PSnd_PCM_Hook_T = ^Snd_PCM_Hook_T;
     { PCM hook callback function }
     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_pcm_hook_func_t = Function( hook: Psnd_pcm_hook_t ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_pcm_hook_func_t = Function( hook: Psnd_pcm_hook_t ): LongInt; cdecl;
     {$EndIf} {VP}

    Function snd_pcm_hook_get_pcm( hook: Psnd_pcm_hook_t ): Psnd_pcm_t; cdecl;

    Function snd_pcm_hook_get_private( hook: Psnd_pcm_hook_t ): Pointer; cdecl;

    Procedure snd_pcm_hook_set_private( hook: Psnd_pcm_hook_t; private_data: Pointer ); cdecl;

    Function snd_pcm_hook_add( Var hookp: Psnd_pcm_hook_t; pcm: Psnd_pcm_t; _type: snd_pcm_hook_type_t; func: snd_pcm_hook_func_t; private_data: Pointer ): LongInt; cdecl;

    Function snd_pcm_hook_remove( hook: Psnd_pcm_hook_t ): LongInt; cdecl;

    (*
     * defgroup PCM_Scope Scope Plugin Extension
     * ingroup PCM
     * See the \ref pcm page for more details.
     *)

    Type
     { #SND_PCM_TYPE_METER scope functions }
      _snd_pcm_scope_ops = packed record
         {$IfDef VirtualPascal}
          {&Cdecl+}
          enable: Function( scope: Psnd_pcm_scope_t ): LongInt; { Enable and prepare it using current params }
          disable: Procedure( scope: Psnd_pcm_scope_t );        { Disable }
          start: Procedure( scope: Psnd_pcm_scope_t );          { PCM has been started }
          stop: Procedure( scope: Psnd_pcm_scope_t );           { PCM has been stopped }
          update: Procedure( scope: Psnd_pcm_scope_t );         { New frames are present }
          reset: Procedure( scope: Psnd_pcm_scope_t );          { Reset status }
          close: Procedure( scope: Psnd_pcm_scope_t );          { PCM is closing }
          {&Cdecl-}
         {$Else}
          enable: Function( scope: Psnd_pcm_scope_t ): LongInt; cdecl; { Enable and prepare it using current params }
          disable: Procedure( scope: Psnd_pcm_scope_t ); cdecl;        { Disable }
          start: Procedure( scope: Psnd_pcm_scope_t ); cdecl;          { PCM has been started }
          stop: Procedure( scope: Psnd_pcm_scope_t ); cdecl;           { PCM has been stopped }
          update: Procedure( scope: Psnd_pcm_scope_t ); cdecl;         { New frames are present }
          reset: Procedure( scope: Psnd_pcm_scope_t ); cdecl;          { Reset status }
          close: Procedure( scope: Psnd_pcm_scope_t ); cdecl;          { PCM is closing }
         {$EndIf} {VP}
        End;
      snd_pcm_scope_ops_t = _snd_pcm_scope_ops;
      PSnd_PCM_Scope_Ops_T = ^Snd_PCM_Scope_Ops_T;

    Function snd_pcm_meter_get_bufsize( pcm: Psnd_pcm_t ): snd_pcm_uframes_t; cdecl;

    Function snd_pcm_meter_get_channels( pcm: Psnd_pcm_t ): DWord; cdecl;

    Function snd_pcm_meter_get_rate( pcm: Psnd_pcm_t ): DWord; cdecl;

    Function snd_pcm_meter_get_now( pcm: Psnd_pcm_t ): snd_pcm_uframes_t; cdecl;

    Function snd_pcm_meter_get_boundary( pcm: Psnd_pcm_t ): snd_pcm_uframes_t; cdecl;

    Function snd_pcm_meter_add_scope( pcm: Psnd_pcm_t; scope: Psnd_pcm_scope_t ): LongInt; cdecl;

    Function snd_pcm_meter_search_scope( pcm: Psnd_pcm_t; _name: PChar ): Psnd_pcm_scope_t; cdecl;

    Function snd_pcm_scope_malloc( Var ptr: Psnd_pcm_scope_t ): LongInt; cdecl;

    Procedure snd_pcm_scope_set_ops( scope: Psnd_pcm_scope_t; val: Psnd_pcm_scope_ops_t ); cdecl;

    Procedure snd_pcm_scope_set_name( scope: Psnd_pcm_scope_t; val: PChar ); cdecl;

    Function snd_pcm_scope_get_name( scope: Psnd_pcm_scope_t ): PChar; cdecl;

    Function snd_pcm_scope_get_callback_private( scope: Psnd_pcm_scope_t ): Pointer; cdecl;

    Procedure snd_pcm_scope_set_callback_private( scope: Psnd_pcm_scope_t; val: Pointer ); cdecl;

    Function snd_pcm_scope_s16_open( pcm: Psnd_pcm_t; _name: PChar; Var scopep: Psnd_pcm_scope_t ): LongInt; cdecl;

    Function snd_pcm_scope_s16_get_channel_buffer( scope: Psnd_pcm_scope_t; channel: DWord ): PInteger; cdecl;

    (*
     * defgroup PCM_Simple Simple setup functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    type
     { Simple PCM latency type }
      _snd_spcm_latency = LongInt;
      snd_spcm_latency_t = _snd_spcm_latency;
    Const
      SND_SPCM_LATENCY_STANDARD = 0; { standard latency - for standard playback or capture (estimated latency in one direction 350ms) }
      SND_SPCM_LATENCY_MEDIUM = 1;   { medium latency - software phones etc. (estimated latency in one direction maximally 25ms }
      SND_SPCM_LATENCY_REALTIME = 2; { realtime latency - realtime applications (effect processors etc.) (estimated latency in one direction 5ms and better) }

    Type
     { Simple PCM xrun type }
      _snd_spcm_xrun_type = LongInt;
      snd_spcm_xrun_type_t = _snd_spcm_xrun_type;
    Const
      SND_SPCM_XRUN_IGNORE = 0; { driver / library will ignore all xruns, the stream runs forever }
      SND_SPCM_XRUN_STOP = 1;   { driver / library stops the stream when an xrun occurs }

    Type
     { Simple PCM duplex type }
      _snd_spcm_duplex_type = LongInt;
      snd_spcm_duplex_type_t = _snd_spcm_duplex_type;
    Const
      SND_SPCM_DUPLEX_LIBERAL = 0;  { liberal duplex - the buffer and period sizes might not match }
      SND_SPCM_DUPLEX_PEDANTIC = 1; { pedantic duplex - the buffer and period sizes MUST match }


    Function snd_spcm_init( pcm: Psnd_pcm_t; rate, channels: DWord; format: snd_pcm_format_t; subformat: snd_pcm_subformat_t;
                            latency: snd_spcm_latency_t; _access: snd_pcm_access_t; xrun_type: snd_spcm_xrun_type_t ): LongInt; cdecl;

    Function snd_spcm_init_duplex( playback_pcm: Psnd_pcm_t; capture_pcm: Psnd_pcm_t; rate, channels: DWord; format: snd_pcm_format_t; subformat: snd_pcm_subformat_t;
                                   latency: snd_spcm_latency_t; _access: snd_pcm_access_t; xrun_type: snd_spcm_xrun_type_t; duplex_type: snd_spcm_duplex_type_t ): LongInt; cdecl;

    Function snd_spcm_init_get_params( pcm: Psnd_pcm_t; Var rate: Dword; buffer_size: Psnd_pcm_uframes_t; period_size: Psnd_pcm_uframes_t ): LongInt; cdecl;

    (*
     * defgroup PCM_Deprecated Deprecated Functions
     * ingroup PCM
     * See the \ref pcm page for more details.
     *
     *)

    { Deprecated functions, for compatibility }

{$IfDef Tranlate}

const char *snd_pcm_start_mode_name(snd_pcm_start_t mode) __attribute__((deprecated));
const char *snd_pcm_xrun_mode_name(snd_pcm_xrun_t mode) __attribute__((deprecated));
int snd_pcm_sw_params_set_start_mode(snd_pcm_t *pcm, snd_pcm_sw_params_t *params, snd_pcm_start_t val) __attribute__((deprecated));
snd_pcm_start_t snd_pcm_sw_params_get_start_mode(const snd_pcm_sw_params_t *params) __attribute__((deprecated));
int snd_pcm_sw_params_set_xrun_mode(snd_pcm_t *pcm, snd_pcm_sw_params_t *params, snd_pcm_xrun_t val) __attribute__((deprecated));
snd_pcm_xrun_t snd_pcm_sw_params_get_xrun_mode(const snd_pcm_sw_params_t *params) __attribute__((deprecated));

{$IfNDef ALSA_Library_Build}
{$IfNDef ALSA_PCM_Old_SW_Params_API}
int snd_pcm_sw_params_set_xfer_align(snd_pcm_t *pcm, snd_pcm_sw_params_t *params, snd_pcm_uframes_t val) __attribute__((deprecated));
int snd_pcm_sw_params_get_xfer_align(const snd_pcm_sw_params_t *params, snd_pcm_uframes_t *val) __attribute__((deprecated));
int snd_pcm_sw_params_set_sleep_min(snd_pcm_t *pcm, snd_pcm_sw_params_t *params, unsigned int val) __attribute__((deprecated));
int snd_pcm_sw_params_get_sleep_min(const snd_pcm_sw_params_t *params, unsigned int *val) __attribute__((deprecated));
{$EndIf} {ALSA_PCM_Old_SW_Params_API}
{$IfNDef ALSA_PCM_Old_HW_Params_API}
int snd_pcm_hw_params_get_tick_time(const snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_get_tick_time_min(const snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_get_tick_time_max(const snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_test_tick_time(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int val, int dir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int val, int dir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time_min(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time_max(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time_minmax(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int *min, int *mindir, unsigned int *max, int *maxdir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time_near(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time_first(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
int snd_pcm_hw_params_set_tick_time_last(snd_pcm_t *pcm, snd_pcm_hw_params_t *params, unsigned int *val, int *dir) __attribute__((deprecated));
{$EndIf} {ALSA_PCM_Old_HW_Params_API}
{$EndIf} {ALSA_Library_Build}

{$EndIf} {Translate}

(**************************************

  rawmidi.h

**************************************)

   (*
    * file include/rawmidi.h
    * brief Application interface library for the ALSA driver
    * author Jaroslav Kysela <perex@perex.cz>
    * author Abramo Bagnara <abramo@alsa-project.org>
    * author Takashi Iwai <tiwai@suse.de>
    * date 1998-2001
    *
    * Application interface library for the ALSA driver
    *)

{$define __ALSA_RAWMIDI_H}

    (*
     *  defgroup RawMidi RawMidi Interface
     *  The RawMidi Interface. See \ref rawmidi page for more details.
     *
     *)

    Const
{Undefined}
      _dlsym_rawmidi_001 = 1;
{End}
     { dlsym version for interface entry callback }
      SND_RAWMIDI_DLSYM_VERSION = _dlsym_rawmidi_001;

    Type
{Undefined}
      Snd_RawMIDI_Info_T = packed record
                           End;
      Snd_RawMIDI_Params_T = packed record
                             End;
      Snd_RawMIDI_Status_T = packed record
                             End;
{End}
     { RawMidi information container }
      _snd_rawmidi_info = snd_rawmidi_info_t;
      PSnd_RawMIDI_Info_T = ^Snd_RawMIDI_Info_T;
     { RawMidi settings container }
      _snd_rawmidi_params = snd_rawmidi_params_t;
      PSnd_RawMIDI_Params_T = ^Snd_RawMIDI_Params_T;
     { RawMidi status container }
      _snd_rawmidi_status = snd_rawmidi_status_t;
      PSnd_RawMIDI_Status_T = ^Snd_RawMIDI_Status_T;

     { RawMidi stream (direction) }
      _snd_rawmidi_stream = LongInt;
      snd_rawmidi_stream_t = _snd_rawmidi_stream;
    Const
      SND_RAWMIDI_STREAM_OUTPUT = 0; { Output stream }
      SND_RAWMIDI_STREAM_INPUT = 1;  { Input stream }
      SND_RAWMIDI_STREAM_LAST = SND_RAWMIDI_STREAM_INPUT;

     { Append (flag to open mode) \hideinitializer }
      SND_RAWMIDI_APPEND = $0001;
     { Non blocking mode (flag to open mode) \hideinitializer }
      SND_RAWMIDI_NONBLOCK = $0002;
     { Write sync mode (Flag to open mode) \hideinitializer }
      SND_RAWMIDI_SYNC = $0004;

    Type
{Undefine}
      Snd_RawMIDI_T = packed Record
                      End;
      PSnd_RawMIDI_T = ^Snd_RawMIDI_T;
      PPSnd_RawMIDI_T = ^PSnd_RawMIDI_T;
      Ppollfd = Pointer;
{End}
     { RawMidi handle }
      _snd_rawmidi = snd_rawmidi_t;

     { RawMidi type }
      _snd_rawmidi_type = LongInt;
      snd_rawmidi_type_t = _snd_rawmidi_type;
    Const
      SND_RAWMIDI_TYPE_HW = 0;      { Kernel level RawMidi }
      SND_RAWMIDI_TYPE_SHM = 1;     { Shared memory client RawMidi (not yet implemented) }
      SND_RAWMIDI_TYPE_INET = 2;    { INET client RawMidi (not yet implemented) }
      SND_RAWMIDI_TYPE_VIRTUAL = 3; { Virtual (sequencer) RawMidi }

    Function snd_rawmidi_open( in_rmidi, out_rmidi: PPsnd_rawmidi_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_rawmidi_open2( Var in_rmidi, out_rmidi: Psnd_rawmidi_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_rawmidi_open_lconf( in_rmidi, out_rmidi: PPsnd_rawmidi_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_rawmidi_open_lconf2( Var in_rmidi, out_rmidi: Psnd_rawmidi_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_rawmidi_close( rmidi: Psnd_rawmidi_t ): LongInt; cdecl;

    Function snd_rawmidi_poll_descriptors_count( rmidi: Psnd_rawmidi_t ): LongInt; cdecl;

    Function snd_rawmidi_poll_descriptors( rmidi: Psnd_rawmidi_t; pfds: Ppollfd; space: DWord ): LongInt; cdecl;

    Function snd_rawmidi_poll_descriptors_revents( rawmidi: Psnd_rawmidi_t; pfds: Ppollfd; nfds: DWord; Var revent: Word ): LongInt; cdecl;

    Function _snd_rawmidi_nonblock( rmidi: Psnd_rawmidi_t; nonblock: LongInt ): LongInt; cdecl;

    Function snd_rawmidi_info_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_rawmidi_info_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_rawmidi_info_alloca( Var ptr: PSnd_RawMIDI_Info_T ): LongInt;

    Function snd_rawmidi_info_malloc( var ptr: Psnd_rawmidi_info_t ): LongInt; cdecl;

    Procedure snd_rawmidi_info_free( obj: Psnd_rawmidi_info_t ); cdecl;

    Procedure snd_rawmidi_info_copy( dst, src: Psnd_rawmidi_info_t ); cdecl;

    Function snd_rawmidi_info_get_device( obj: Psnd_rawmidi_info_t ): DWord; cdecl;

    Function snd_rawmidi_info_get_subdevice( obj: Psnd_rawmidi_info_t ): DWord; cdecl;

    Function snd_rawmidi_info_get_stream( obj: Psnd_rawmidi_info_t ): snd_rawmidi_stream_t; cdecl;

    Function snd_rawmidi_info_get_card( obj: Psnd_rawmidi_info_t ): LongInt; cdecl;

    Function snd_rawmidi_info_get_flags( obj: Psnd_rawmidi_info_t ): DWord; cdecl;

    Function snd_rawmidi_info_get_id( obj: Psnd_rawmidi_info_t ): PChar; cdecl;

    Function snd_rawmidi_info_get_name( obj: Psnd_rawmidi_info_t ): PChar; cdecl;

    Function snd_rawmidi_info_get_subdevice_name( obj: Psnd_rawmidi_info_t ): PChar; cdecl;

    Function snd_rawmidi_info_get_subdevices_count( obj: Psnd_rawmidi_info_t ): DWord; cdecl;

    Function snd_rawmidi_info_get_subdevices_avail( obj: Psnd_rawmidi_info_t ): DWord; cdecl;

    Procedure snd_rawmidi_info_set_device( obj: Psnd_rawmidi_info_t; val: DWord ); cdecl;

    Procedure snd_rawmidi_info_set_subdevice( obj: Psnd_rawmidi_info_t; val: DWord ); cdecl;

    Procedure snd_rawmidi_info_set_stream( obj: Psnd_rawmidi_info_t; val: snd_rawmidi_stream_t ); cdecl;

    Function snd_rawmidi_info( rmidi: Psnd_rawmidi_t; info: Psnd_rawmidi_info_t ): LongInt; cdecl;

    Function snd_rawmidi_params_sizeof: size_t; cdecl;

   (* hideinitializer
    * brief allocate an invalid #snd_rawmidi_params_t using standard alloca
    * param ptr returned pointer
    *)

    Function snd_rawmidi_params_alloca( Var ptr: PSnd_RawMIDI_Params_T ): LongInt;

    Function snd_rawmidi_params_malloc( Var ptr: Psnd_rawmidi_params_t ): LongInt; cdecl;

    Procedure snd_rawmidi_params_free( obj: Psnd_rawmidi_params_t ); cdecl;

    Procedure snd_rawmidi_params_copy( dst, src: Psnd_rawmidi_params_t ); cdecl;

    Function snd_rawmidi_params_set_buffer_size( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t; val: size_t ): LongInt; cdecl;

    Function snd_rawmidi_params_get_buffer_size( params: Psnd_rawmidi_params_t ): size_t; cdecl;

    Function snd_rawmidi_params_set_avail_min( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t; val: size_t ): LongInt; cdecl;

    Function snd_rawmidi_params_get_avail_min( params: Psnd_rawmidi_params_t ): size_t; cdecl;

    Function snd_rawmidi_params_set_no_active_sensing( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t; val: LongInt ): LongInt; cdecl;

    Function snd_rawmidi_params_get_no_active_sensing( params: Psnd_rawmidi_params_t ): LongInt; cdecl;

    Function snd_rawmidi_params( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t ): LongInt; cdecl;

    Function snd_rawmidi_params_current( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t ): LongInt; cdecl;

    Function snd_rawmidi_status_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_rawmidi_status_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_rawmidi_status_alloca( Var ptr: PSnd_RawMIDI_Status_T ): LongInt;

    Function snd_rawmidi_status_malloc( Var ptr: Psnd_rawmidi_status_t ): LongInt; cdecl;

    Procedure snd_rawmidi_status_free( obj: Psnd_rawmidi_status_t ); cdecl;

    Procedure snd_rawmidi_status_copy( dst, src: Psnd_rawmidi_status_t ); cdecl;

    Procedure snd_rawmidi_status_get_tstamp( obj: Psnd_rawmidi_status_t; ptr: Psnd_htimestamp_t ); cdecl;

    Function snd_rawmidi_status_get_avail( obj: Psnd_rawmidi_status_t ): size_t; cdecl;

    Function snd_rawmidi_status_get_xruns( obj: Psnd_rawmidi_status_t ): size_t; cdecl;

    Function snd_rawmidi_status( rmidi: Psnd_rawmidi_t; status: Psnd_rawmidi_status_t ): LongInt; cdecl;

    Function snd_rawmidi_drain( rmidi: Psnd_rawmidi_t ): LongInt; cdecl;

    Function snd_rawmidi_drop( rmidi: Psnd_rawmidi_t ): LongInt; cdecl;

    Function snd_rawmidi_write( rmidi: Psnd_rawmidi_t; buffer: Pointer; size: size_t ): ssize_t; cdecl;

    Function snd_rawmidi_read( rmidi: Psnd_rawmidi_t; buffer: Pointer; size: size_t ): ssize_t; cdecl;

    Function snd_rawmidi_name( rmidi: Psnd_rawmidi_t ): PChar; cdecl;

    Function snd_rawmidi_type( rmidi: Psnd_rawmidi_t ): snd_rawmidi_type_t; cdecl;

    Function snd_rawmidi_stream( rawmidi: Psnd_rawmidi_t ): snd_rawmidi_stream_t; cdecl;

(***************************************

    timer.h

***************************************)

    (*
     * file include/timer.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_TIMER_H}

    (*
     *  defgroup Timer Timer Interface
     *  Timer Interface. See \ref timer page for more details.
     *
     *)

    Const
{Undefined}
      _Dlsym_Timer_001 = 1;
      _Dlsym_Timer_Query_001 = 1;
{End}
     { dlsym version for interface entry callback }
      SND_TIMER_DLSYM_VERSION = _dlsym_timer_001;
     { dlsym version for interface entry callback }
      SND_TIMER_QUERY_DLSYM_VERSION = _dlsym_timer_query_001;

    Type
{Undefined}
      Snd_Timer_ID_T = packed record
                       End;
      PSnd_Timer_ID_T = ^Snd_Timer_ID_T;
      Snd_Timer_GInfo_T = packed record
                          End;
      PSnd_Timer_GInfo_T = ^Snd_Timer_GInfo_T;
      Snd_Timer_GParams_T = packed record
                            End;
      PSnd_Timer_GParams_T = ^Snd_Timer_GParams_T;
      Snd_Timer_GStatus_T = packed record
                            End;
      PSnd_Timer_GStatus_T = ^Snd_Timer_GStatus_T;
      Snd_Timer_Info_T = packed record
                         End;
      PSnd_Timer_Info_T = ^Snd_Timer_Info_T;
      Snd_Timer_Params_T = packed record
                           End;
      PSnd_Timer_Params_T = ^Snd_Timer_Params_T;
      Snd_Timer_Status_T = packed record
                           End;
      PSnd_Timer_Status_T = ^Snd_Timer_Status_T;
{End}
     { timer identification structure }
      _snd_timer_id = snd_timer_id_t;
     { timer global info structure }
      _snd_timer_ginfo = snd_timer_ginfo_t;
     { timer global params structure }
      _snd_timer_gparams = snd_timer_gparams_t;
     { timer global status structure }
      _snd_timer_gstatus = snd_timer_gstatus_t;
     { timer info structure }
      _snd_timer_info = snd_timer_info_t;
     { timer params structure }
      _snd_timer_params = snd_timer_params_t;
     { timer status structure }
      _snd_timer_status = snd_timer_status_t;
     { timer master class }
      _snd_timer_class = LongInt;
      snd_timer_class_t = _snd_timer_class;
    Const
      SND_TIMER_CLASS_NONE = -1;  { invalid }
      SND_TIMER_CLASS_SLAVE = 0;  { slave timer }
      SND_TIMER_CLASS_GLOBAL = 1; { global timer }
      SND_TIMER_CLASS_CARD = 2;   { card timer }
      SND_TIMER_CLASS_PCM = 3;    { PCM timer }
      SND_TIMER_CLASS_LAST = SND_TIMER_CLASS_PCM; { last timer }

    Type
     { timer slave class }
      _snd_timer_slave_class = LongInt;
      snd_timer_slave_class_t = _snd_timer_slave_class;
    Const
      SND_TIMER_SCLASS_NONE = 0;          { none }
      SND_TIMER_SCLASS_APPLICATION = 1;   { for internal use }
      SND_TIMER_SCLASS_SEQUENCER = 2;     { sequencer timer }
      SND_TIMER_SCLASS_OSS_SEQUENCER = 3; { OSS sequencer timer }
      SND_TIMER_SCLASS_LAST = SND_TIMER_SCLASS_OSS_SEQUENCER; { last slave timer }

    Type
     { timer read event identification }
      _snd_timer_event = LongInt;
      snd_timer_event_t = _snd_timer_event;
    Const
      SND_TIMER_EVENT_RESOLUTION = 0; { val = resolution in ns }
      SND_TIMER_EVENT_TICK = 1;       { val = ticks }
      SND_TIMER_EVENT_START = 2;      { val = resolution in ns }
      SND_TIMER_EVENT_STOP = 3;       { val = 0 }
      SND_TIMER_EVENT_CONTINUE = 4;   { val = resolution in ns }
      SND_TIMER_EVENT_PAUSE = 5;      { val = 0 }
      SND_TIMER_EVENT_EARLY = 6;      { val = 0 }
      SND_TIMER_EVENT_SUSPEND = 7;    { val = 0 }
      SND_TIMER_EVENT_RESUME = 8;     { val = resolution in ns }
     { master timer events for slave timer instances }
      SND_TIMER_EVENT_MSTART = SND_TIMER_EVENT_START + 10;
      SND_TIMER_EVENT_MSTOP = SND_TIMER_EVENT_STOP + 10;
      SND_TIMER_EVENT_MCONTINUE = SND_TIMER_EVENT_CONTINUE + 10;
      SND_TIMER_EVENT_MPAUSE = SND_TIMER_EVENT_PAUSE + 10;
      SND_TIMER_EVENT_MSUSPEND = SND_TIMER_EVENT_SUSPEND + 10;
      SND_TIMER_EVENT_MRESUME = SND_TIMER_EVENT_RESUME + 10;

    Type
     { timer read structure }
      _snd_timer_read = packed record
                          resolution,   { tick resolution in nanoseconds }
                          ticks: DWord; { count of happened ticks }
                        End;
      snd_timer_read_t = _snd_timer_read;
     { timer tstamp + event read structure }
      _snd_timer_tread = packed record
                           event: snd_timer_event_t; { Timer event }
                           tstamp: snd_htimestamp_t; { Time stamp of each event }
                           val: DWord;               { Event value }
                         End;
      snd_timer_tread_t = _snd_timer_tread;

    Const
     { global timer - system }
      SND_TIMER_GLOBAL_SYSTEM = 0;
     { global timer - RTC }
      SND_TIMER_GLOBAL_RTC = 1;     { Obsoleted, due to enough legacy. }
     { global timer - HPET }
      SND_TIMER_GLOBAL_HPET = 2;
     { global timer - HRTIMER }
      SND_TIMER_GLOBAL_HRTIMER = 3;

     { timer open mode flag - non-blocking behaviour }
      SND_TIMER_OPEN_NONBLOCK = 1 shl 0;
     { use timestamps and event notification - enhanced read }
      SND_TIMER_OPEN_TREAD = 1 shl 1;

    Type
     { timer handle type }
      _snd_timer_type = LongInt;
      snd_timer_type_t = _snd_timer_type;
    Const
      SND_TIMER_TYPE_HW = 0;   { Kernel level HwDep }
      SND_TIMER_TYPE_SHM = 1;  { Shared memory client timer (not yet implemented) }
      SND_TIMER_TYPE_INET = 2; { INET client timer (not yet implemented) }

    Type
{Undefined}
      Snd_Timer_Query_T = packed record
                          End;
      PSnd_Timer_Query_T = ^Snd_Timer_Query_T;
      Snd_Timer_T = packed record
                    End;
      PSnd_Timer_T = ^Snd_Timer_T;
{End}
     { timer query handle }
      _snd_timer_query = snd_timer_query_t;
     { timer handle }
      _snd_timer = snd_timer_t;

    Function snd_timer_query_open( Var handle: Psnd_timer_query_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_timer_query_open_lconf( Var handle: Psnd_timer_query_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_timer_query_close( handle: Psnd_timer_query_t ): LongInt; cdecl;

    Function snd_timer_query_next_device( handle: Psnd_timer_query_t; tid: Psnd_timer_id_t ): LongInt; cdecl;

    Function snd_timer_query_info( handle: Psnd_timer_query_t; info: Psnd_timer_ginfo_t ): LongInt; cdecl;

    Function snd_timer_query_params( handle: Psnd_timer_query_t; params: Psnd_timer_gparams_t ): LongInt; cdecl;

    Function snd_timer_query_status( handle: Psnd_timer_query_t; status: Psnd_timer_gstatus_t ): LongInt; cdecl;

    Function snd_timer_open( Var handle: Psnd_timer_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_timer_open_lconf( Var handle: Psnd_timer_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_timer_close( handle: Psnd_timer_t ): LongInt; cdecl;

    Function snd_async_add_timer_handler( Var handler: Psnd_async_handler_t; timer: Psnd_timer_t; callback: snd_async_callback_t; private_data: Pointer ): LongInt; cdecl;

    Function snd_async_handler_get_timer( handler: Psnd_async_handler_t ): Psnd_timer_t; cdecl;

    Function snd_timer_poll_descriptors_count( handle: Psnd_timer_t ): LongInt; cdecl;

    Function snd_timer_poll_descriptors( handle: Psnd_timer_t; pfds: Ppollfd; space: DWord ): LongInt; cdecl;

    Function snd_timer_poll_descriptors_revents( timer: Psnd_timer_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function snd_timer_info( handle: Psnd_timer_t; timer: Psnd_timer_info_t ): LongInt; cdecl;

    Function snd_timer_params( handle: Psnd_timer_t; params: Psnd_timer_params_t ): LongInt; cdecl;

    Function snd_timer_status( handle: Psnd_timer_t; status: Psnd_timer_status_t ): LongInt; cdecl;

    Function snd_timer_start( handle: Psnd_timer_t ): LongInt; cdecl;

    Function snd_timer_stop( handle: Psnd_timer_t ): LongInt; cdecl;

    Function snd_timer_continue( handle: Psnd_timer_t ): LongInt; cdecl;

    Function snd_timer_read( handle: Psnd_timer_t; buffer:Pointer; size:size_t ): ssize_t; cdecl;

    Function snd_timer_id_sizeof: size_t; cdecl;

   { allocate #snd_timer_id_t container on stack }
    Function snd_timer_id_alloca( Var ptr: PSnd_Timer_ID_T ): LongInt;

    Function snd_timer_id_malloc( Var ptr: Psnd_timer_id_t ): LongInt; cdecl;

    Procedure snd_timer_id_free( obj: Psnd_timer_id_t ); cdecl;

    Procedure snd_timer_id_copy( dst, src: Psnd_timer_id_t ); cdecl;

    Procedure snd_timer_id_set_class( id: Psnd_timer_id_t; dev_class: LongInt ); cdecl;

    Function snd_timer_id_get_class( id: Psnd_timer_id_t ): LongInt; cdecl;

    Procedure snd_timer_id_set_sclass( id: Psnd_timer_id_t; dev_sclass: LongInt ); cdecl;

    Function snd_timer_id_get_sclass( id: Psnd_timer_id_t ): LongInt; cdecl;

    Procedure snd_timer_id_set_card( id: Psnd_timer_id_t; card: LongInt ); cdecl;

    Function snd_timer_id_get_card( id: Psnd_timer_id_t ): LongInt; cdecl;

    Procedure snd_timer_id_set_device( id: Psnd_timer_id_t; device: LongInt ); cdecl;

    Function snd_timer_id_get_device( id: Psnd_timer_id_t ): LongInt; cdecl;

    Procedure snd_timer_id_set_subdevice( id: Psnd_timer_id_t; subdevice: LongInt ); cdecl;

    Function snd_timer_id_get_subdevice( id: Psnd_timer_id_t ): LongInt; cdecl;

    Function snd_timer_ginfo_sizeof: size_t; cdecl;

   { allocate #snd_timer_ginfo_t container on stack }
    Function snd_timer_ginfo_alloca( Var ptr: PSnd_Timer_GInfo_T ): LongInt;

    Function snd_timer_ginfo_malloc( Var ptr: Psnd_timer_ginfo_t ): LongInt; cdecl;

    Procedure snd_timer_ginfo_free( obj: Psnd_timer_ginfo_t ); cdecl;

    Procedure snd_timer_ginfo_copy( dst, src: Psnd_timer_ginfo_t ); cdecl;

    Function snd_timer_ginfo_set_tid( obj: Psnd_timer_ginfo_t; tid: Psnd_timer_id_t ): LongInt; cdecl;

    Function snd_timer_ginfo_get_tid( obj: Psnd_timer_ginfo_t ): Psnd_timer_id_t; cdecl;

    Function snd_timer_ginfo_get_flags( obj: Psnd_timer_ginfo_t ): DWord; cdecl;

    Function snd_timer_ginfo_get_card( obj: Psnd_timer_ginfo_t ): LongInt; cdecl;

    Function snd_timer_ginfo_get_id( obj: Psnd_timer_ginfo_t ): PChar; cdecl;

    Function snd_timer_ginfo_get_name( obj: Psnd_timer_ginfo_t ): PChar; cdecl;

    Function snd_timer_ginfo_get_resolution( obj: Psnd_timer_ginfo_t ): ULong; cdecl;

    Function snd_timer_ginfo_get_resolution_min( obj: Psnd_timer_ginfo_t ): ULong; cdecl;

    Function snd_timer_ginfo_get_resolution_max( obj: Psnd_timer_ginfo_t ): ULong; cdecl;

    Function snd_timer_ginfo_get_clients( obj: Psnd_timer_ginfo_t ): DWord; cdecl;

    Function snd_timer_info_sizeof: size_t; cdecl;

   { allocate #snd_timer_info_t container on stack }
    Function snd_timer_info_alloca( Var ptr: PSnd_Timer_Info_T ): LongInt;

    Function snd_timer_info_malloc( Var ptr: Psnd_timer_info_t ): LongInt; cdecl;

    Procedure snd_timer_info_free( obj: Psnd_timer_info_t ); cdecl;

    Procedure snd_timer_info_copy( dst, src: Psnd_timer_info_t ); cdecl;

    Function snd_timer_info_is_slave( info: Psnd_timer_info_t ): LongInt; cdecl;

    Function snd_timer_info_get_card( info: Psnd_timer_info_t ): LongInt; cdecl;

    Function snd_timer_info_get_id( info: Psnd_timer_info_t ): PChar; cdecl;

    Function snd_timer_info_get_name( info: Psnd_timer_info_t ): PChar; cdecl;

    Function snd_timer_info_get_resolution( info: Psnd_timer_info_t ): Long; cdecl;

    Function snd_timer_params_sizeof: size_t; cdecl;

   { allocate #snd_timer_params_t container on stack }
    Function snd_timer_params_alloca( Var ptr: PSnd_Timer_Params_T ): LongInt;

    Function snd_timer_params_malloc( Var ptr: Psnd_timer_params_t ): LongInt; cdecl;

    Procedure snd_timer_params_free( obj: Psnd_timer_params_t ); cdecl;

    Procedure snd_timer_params_copy( dst, src: Psnd_timer_params_t ); cdecl;

    Function snd_timer_params_set_auto_start( params: Psnd_timer_params_t; auto_start: LongInt ): LongInt; cdecl;

    Function snd_timer_params_get_auto_start( params: Psnd_timer_params_t ): LongInt; cdecl;

    Function snd_timer_params_set_exclusive( params: Psnd_timer_params_t; exclusive: LongInt ): LongInt; cdecl;

    Function snd_timer_params_get_exclusive( params: Psnd_timer_params_t ): LongInt; cdecl;

    Function snd_timer_params_set_early_event( params: Psnd_timer_params_t; early_event: LongInt ): LongInt; cdecl;

    Function snd_timer_params_get_early_event( params: Psnd_timer_params_t ): LongInt; cdecl;

    Procedure snd_timer_params_set_ticks( params: Psnd_timer_params_t; ticks: Long ); cdecl;

    Function snd_timer_params_get_ticks( params: Psnd_timer_params_t ): Long; cdecl;

    Procedure snd_timer_params_set_queue_size( params: Psnd_timer_params_t; queue_size: Long ); cdecl;

    Function snd_timer_params_get_queue_size( params: Psnd_timer_params_t ): Long; cdecl;

    Procedure snd_timer_params_set_filter( params: Psnd_timer_params_t; filter: DWord ); cdecl;

    Function snd_timer_params_get_filter( params: Psnd_timer_params_t ): DWord; cdecl;

    Function snd_timer_status_sizeof: size_t; cdecl;

   { allocate #snd_timer_status_t container on stack }
    Function snd_timer_status_alloca( Var ptr: PSnd_Timer_Status_T ): LongInt;

    Function snd_timer_status_malloc( Var ptr: Psnd_timer_status_t ): LongInt; cdecl;

    Procedure snd_timer_status_free( obj: Psnd_timer_status_t ); cdecl;

    Procedure snd_timer_status_copy( dst, src: Psnd_timer_status_t ); cdecl;

    Function snd_timer_status_get_timestamp( status: Psnd_timer_status_t ): snd_htimestamp_t; cdecl;

    Function snd_timer_status_get_resolution( status: Psnd_timer_status_t ): Long; cdecl;

    Function snd_timer_status_get_lost( status: Psnd_timer_status_t ): Long; cdecl;

    Function snd_timer_status_get_overrun( status: Psnd_timer_status_t ): Long; cdecl;

    Function snd_timer_status_get_queue( status: Psnd_timer_status_t ): Long; cdecl;

   { deprecated functions, for compatibility }
    Function snd_timer_info_get_ticks( info: Psnd_timer_info_t ): Long; cdecl;

(**************************************

    hwdep.h

**************************************)

    (*
     * file include/hwdep.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_HWDEP_H}

    (*
     *  defgroup HwDep Hardware Dependant Interface
     *  The Hardware Dependant Interface.
     *)

    Const
{Undefined}
      _Dlsym_HWDep_001 = 1;
{End}
     { dlsym version for interface entry callback }
      SND_HWDEP_DLSYM_VERSION = _dlsym_hwdep_001;

    Type
{Undefined}
      Snd_HWDep_Info_T = Packed record
                         End;
      PSnd_HWDep_Info_T = ^Snd_HWDep_Info_T;
      Snd_HWDep_Dsp_Status_T = packed record
                               End;
      PSnd_HWDep_Dsp_Status_T = ^Snd_HWDep_Dsp_Status_T;
      Snd_HWDep_Dsp_Image_T = packed record
                              End;
      PSnd_HWDep_Dsp_Image_T = ^Snd_HWDep_Dsp_Image_T;
{End}
     { HwDep information container }
      _snd_hwdep_info = snd_hwdep_info_t;
     { HwDep DSP status container }
      _snd_hwdep_dsp_status = snd_hwdep_dsp_status_t;
     { HwDep DSP image container }
      _snd_hwdep_dsp_image = snd_hwdep_dsp_image_t;

     { HwDep interface }
      _snd_hwdep_iface = LongInt;
      snd_hwdep_iface_t = _snd_hwdep_iface;
    Const
      SND_HWDEP_IFACE_OPL2 = 0;            { OPL2 raw driver }
      SND_HWDEP_IFACE_OPL3 = 1;            { OPL3 raw driver }
      SND_HWDEP_IFACE_OPL4 = 2;            { OPL4 raw driver }
      SND_HWDEP_IFACE_SB16CSP = 3;         { SB16CSP driver }
      SND_HWDEP_IFACE_EMU10K1 = 4;         { EMU10K1 driver }
      SND_HWDEP_IFACE_YSS225 = 5;          { YSS225 driver }
      SND_HWDEP_IFACE_ICS2115 = 6;         { ICS2115 driver }
      SND_HWDEP_IFACE_SSCAPE = 7;          { Ensoniq SoundScape ISA card (MC68EC000) }
      SND_HWDEP_IFACE_VX = 8;              { Digigram VX cards }
      SND_HWDEP_IFACE_MIXART = 9;          { Digigram miXart cards }
      SND_HWDEP_IFACE_USX2Y = 10;          { Tascam US122, US224 & US428 usb }
      SND_HWDEP_IFACE_EMUX_WAVETABLE = 11; { EmuX wavetable }
      SND_HWDEP_IFACE_BLUETOOTH = 12;      { Bluetooth audio }
      SND_HWDEP_IFACE_USX2Y_PCM = 13;      { Tascam US122, US224 & US428 raw USB PCM }
      SND_HWDEP_IFACE_PCXHR = 14;          { Digigram PCXHR }
      SND_HWDEP_IFACE_SB_RC = 15;          { SB Extigy/Audigy2NX remote control }
      SND_HWDEP_IFACE_HDA = 16;            { HD-audio }
      SND_HWDEP_IFACE_USB_STREAM = 17;     { direct access to usb stream }
      SND_HWDEP_IFACE_FW_DICE = 18;        { TC DICE FireWire device }
      SND_HWDEP_IFACE_FW_FIREWORKS = 19;   { Echo Audio Fireworks based device }
      SND_HWDEP_IFACE_FW_BEBOB = 20;       { BridgeCo BeBoB based device }
      SND_HWDEP_IFACE_FW_OXFW = 21;        { Oxford OXFW970/971 based device }
      SND_HWDEP_IFACE_FW_DIGI00X = 22;     { Digidesign Digi 002/003 family }
      SND_HWDEP_IFACE_FW_TASCAM = 23;      { TASCAM FireWire series }
      SND_HWDEP_IFACE_LINE6 = 24;          { Line6 USB processors }
      SND_HWDEP_IFACE_FW_MOTU = 25;        { MOTU FireWire series }
      SND_HWDEP_IFACE_FW_FIREFACE = 26;    { RME Fireface series }

      SND_HWDEP_IFACE_LAST = SND_HWDEP_IFACE_FW_FIREFACE; { last known hwdep interface }

     { open for reading }
      SND_HWDEP_OPEN_READ = O_RDONLY;
     { open for writing }
      SND_HWDEP_OPEN_WRITE = O_WRONLY;
     { open for reading and writing }
      SND_HWDEP_OPEN_DUPLEX = O_RDWR;
     { open mode flag: open in nonblock mode }
      SND_HWDEP_OPEN_NONBLOCK = O_NONBLOCK;

    Type
     { HwDep handle type }
      _snd_hwdep_type = LongInt;
      snd_hwdep_type_t = _snd_hwdep_type;
    Const
      SND_HWDEP_TYPE_HW = 0;   { Kernel level HwDep }
      SND_HWDEP_TYPE_SHM = 1;  { Shared memory client HwDep (not yet implemented) }
      SND_HWDEP_TYPE_INET = 2; { INET client HwDep (not yet implemented) }

    Type
{Undefined}
      Snd_HWDep_T = packed Record
                    End;
      PSnd_HWDep_T = ^Snd_HWDep_T;
{End}
     { HwDep handle }
      _snd_hwdep = snd_hwdep_t;

    Function snd_hwdep_open( Var hwdep: Psnd_hwdep_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_hwdep_close( hwdep: Psnd_hwdep_t ): LongInt; cdecl;

    Function snd_hwdep_poll_descriptors( hwdep: Psnd_hwdep_t; pfds: Ppollfd; space: DWord ): LongInt; cdecl;

    Function snd_hwdep_poll_descriptors_count( hwdep: Psnd_hwdep_t ): LongInt; cdecl;

    Function snd_hwdep_poll_descriptors_revents( hwdep: Psnd_hwdep_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function snd_hwdep_nonblock( hwdep: Psnd_hwdep_t; nonblock: LongInt ): LongInt; cdecl;

    Function snd_hwdep_info( hwdep: Psnd_hwdep_t; info: Psnd_hwdep_info_t ): LongInt; cdecl;

    Function snd_hwdep_dsp_status( hwdep: Psnd_hwdep_t; status: Psnd_hwdep_dsp_status_t ): LongInt; cdecl;

    Function snd_hwdep_dsp_load( hwdep: Psnd_hwdep_t; block: Psnd_hwdep_dsp_image_t ): LongInt; cdecl;

    Function snd_hwdep_ioctl( hwdep: Psnd_hwdep_t; request: DWord; arg: Pointer ): LongInt; cdecl;

    Function snd_hwdep_write( hwdep: Psnd_hwdep_t; buffer: Pointer; size: size_t ): ssize_t; cdecl;

    Function snd_hwdep_read( hwdep: Psnd_hwdep_t; buffer: Pointer; size: size_t ): ssize_t; cdecl;

    Function snd_hwdep_info_sizeof: size_t; cdecl;

   { allocate #snd_hwdep_info_t container on stack }
    Function snd_hwdep_info_alloca( Var ptr: PSnd_HWDep_Info_T ): LongInt;

    Function snd_hwdep_info_malloc( Var ptr: Psnd_hwdep_info_t ): LongInt; cdecl;

    Procedure snd_hwdep_info_free( obj: Psnd_hwdep_info_t ); cdecl;

    Procedure snd_hwdep_info_copy( dst, src: Psnd_hwdep_info_t ); cdecl;

    Function snd_hwdep_info_get_device( obj: Psnd_hwdep_info_t ): DWord; cdecl;

    Function snd_hwdep_info_get_card( obj: Psnd_hwdep_info_t ): LongInt; cdecl;

    Function snd_hwdep_info_get_id( obj :Psnd_hwdep_info_t ): PChar; cdecl;

    Function snd_hwdep_info_get_name( obj: Psnd_hwdep_info_t ): PChar; cdecl;

    Function snd_hwdep_info_get_iface( obj: Psnd_hwdep_info_t ): snd_hwdep_iface_t; cdecl;

    Procedure snd_hwdep_info_set_device( obj: Psnd_hwdep_info_t; val: DWord ); cdecl;

    Function snd_hwdep_dsp_status_sizeof: size_t; cdecl;

   { allocate #snd_hwdep_dsp_status_t container on stack }
    Function snd_hwdep_dsp_status_alloca( Var ptr: PSnd_HWDep_Dsp_Status_T ): LongInt;

    Function snd_hwdep_dsp_status_malloc( Var ptr: Psnd_hwdep_dsp_status_t ): LongInt; cdecl;

    Procedure snd_hwdep_dsp_status_free( obj: Psnd_hwdep_dsp_status_t ); cdecl;

    Procedure snd_hwdep_dsp_status_copy( dst, src: Psnd_hwdep_dsp_status_t ); cdecl;

    Function snd_hwdep_dsp_status_get_version( obj: Psnd_hwdep_dsp_status_t ): DWord; cdecl;

    Function snd_hwdep_dsp_status_get_id( obj: Psnd_hwdep_dsp_status_t ): PChar; cdecl;

    Function snd_hwdep_dsp_status_get_num_dsps( obj: Psnd_hwdep_dsp_status_t ): DWord; cdecl;

    Function snd_hwdep_dsp_status_get_dsp_loaded( obj: Psnd_hwdep_dsp_status_t ): DWord; cdecl;

    Function snd_hwdep_dsp_status_get_chip_ready( obj: Psnd_hwdep_dsp_status_t): DWord; cdecl;

    Function snd_hwdep_dsp_image_sizeof: size_t; cdecl;

   { allocate #snd_hwdep_dsp_image_t container on stack }
    Function snd_hwdep_dsp_image_alloca( Var ptr: PSnd_HWDep_Dsp_Image_T ): LongInt;

    Function snd_hwdep_dsp_image_malloc( Var ptr: Psnd_hwdep_dsp_image_t ): LongInt; cdecl;

    Procedure snd_hwdep_dsp_image_free( obj: Psnd_hwdep_dsp_image_t ); cdecl;

    Procedure snd_hwdep_dsp_image_copy( dst, src: Psnd_hwdep_dsp_image_t ); cdecl;

    Function snd_hwdep_dsp_image_get_index( obj: Psnd_hwdep_dsp_image_t ): DWord; cdecl;

    Function snd_hwdep_dsp_image_get_name( obj: Psnd_hwdep_dsp_image_t ): PChar; cdecl;

    Function snd_hwdep_dsp_image_get_image( obj: Psnd_hwdep_dsp_image_t ): Pointer; cdecl;

    Function snd_hwdep_dsp_image_get_length( obj: Psnd_hwdep_dsp_image_t ): size_t; cdecl;

    Procedure snd_hwdep_dsp_image_set_index( obj: Psnd_hwdep_dsp_image_t; _index: DWord ); cdecl;

    Procedure snd_hwdep_dsp_image_set_name( obj: Psnd_hwdep_dsp_image_t; _name: PChar ); cdecl;

    Procedure snd_hwdep_dsp_image_set_image( obj: Psnd_hwdep_dsp_image_t; buffer: Pointer ); cdecl;

    Procedure snd_hwdep_dsp_image_set_length( obj: Psnd_hwdep_dsp_image_t; length: size_t ); cdecl;

(**************************************

  control.h

**************************************)

    (*
     * file include/control.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_CONTROL_H}

    (*
     *  defgroup Control Control Interface
     *  The control interface.
     *  See \ref control page for more details.
     *
     *)

    Const
{Undefined}
      _dlsym_control_001 = 1;
{End}
     { dlsym version for interface entry callback }
      SND_CONTROL_DLSYM_VERSION = _dlsym_control_001;

    Type
     { IEC958 structure }
      snd_aes_iec958 = packed record
                         status: packed array[ 0 .. 23 ] of Byte;      { AES/IEC958 channel status bits }
                         subcode: packed array[ 0 .. 146 ] of Byte;    { AES/IEC958 subcode bits }
                         pad: Byte;                                    { nothing }
                         dig_subframe: packed array[ 0 .. 3 ] of Byte; { AES/IEC958 subframe bits }
                       End;
      snd_aes_iec958_t = snd_aes_iec958;
      PSnd_AES_IEC958_T = ^Snd_AES_IEC958_T;
{Undefined}
      Snd_Ctl_Card_Info_T = packed record
                            End;
      PSnd_Ctl_Card_Info_T = ^Snd_Ctl_Card_Info_T;
      Snd_Ctl_Elem_ID_T = packed record
                          End;
      PSnd_Ctl_Elem_ID_T = ^Snd_Ctl_Elem_ID_T;
      Snd_Ctl_Elem_List_T = packed record
                            End;
      PSnd_Ctl_Elem_List_T = ^Snd_Ctl_Elem_List_T;
      Snd_Ctl_Elem_Info_T = packed record
                            End;
      PSnd_Ctl_Elem_Info_T = ^Snd_Ctl_Elem_Info_T;
      Snd_Ctl_Elem_Value_T = packed record
                             End;
      PSnd_Ctl_Elem_Value_T = ^Snd_Ctl_Elem_Value_T;
      Snd_Ctl_Event_T = packed record
                        End;
      PSnd_Ctl_Event_T = ^Snd_Ctl_Event_T;
{End}

     { CTL card info container }
      _snd_ctl_card_info = snd_ctl_card_info_t;

     { CTL element identifier container }
      _snd_ctl_elem_id = snd_ctl_elem_id_t;

     { CTL element identifier list container }
      _snd_ctl_elem_list = snd_ctl_elem_list_t;

     { CTL element info container }
      _snd_ctl_elem_info = snd_ctl_elem_info_t;

     { CTL element value container }
      _snd_ctl_elem_value = snd_ctl_elem_value_t;

     { CTL event container }
      _snd_ctl_event = snd_ctl_event_t;

     { CTL element type }
      _snd_ctl_elem_type = LongInt;
      snd_ctl_elem_type_t = _snd_ctl_elem_type;
    Const
      SND_CTL_ELEM_TYPE_NONE = 0;        { Invalid type }
      SND_CTL_ELEM_TYPE_BOOLEAN = 1;     { Boolean contents }
      SND_CTL_ELEM_TYPE_INTEGER = 2;     { Integer contents }
      SND_CTL_ELEM_TYPE_ENUMERATED = 3;  { Enumerated contents }
      SND_CTL_ELEM_TYPE_BYTES = 4;       { Bytes contents }
      SND_CTL_ELEM_TYPE_IEC958 = 5;      { IEC958 (S/PDIF) setting content }
      SND_CTL_ELEM_TYPE_INTEGER64 = 6;   { 64-bit integer contents }
      SND_CTL_ELEM_TYPE_LAST = SND_CTL_ELEM_TYPE_INTEGER64;

    Type
     { CTL related interface }
      _snd_ctl_elem_iface = LongInt;
      snd_ctl_elem_iface_t = _snd_ctl_elem_iface;
    Const
      SND_CTL_ELEM_IFACE_CARD = 0;      { Card level }
      SND_CTL_ELEM_IFACE_HWDEP = 1;     { Hardware dependent device }
      SND_CTL_ELEM_IFACE_MIXER = 2;     { Mixer }
      SND_CTL_ELEM_IFACE_PCM = 3;       { PCM }
      SND_CTL_ELEM_IFACE_RAWMIDI = 4;   { RawMidi }
      SND_CTL_ELEM_IFACE_TIMER = 5;     { Timer }
      SND_CTL_ELEM_IFACE_SEQUENCER = 6; { Sequencer }
      SND_CTL_ELEM_IFACE_LAST = SND_CTL_ELEM_IFACE_SEQUENCER;

    Type
     { Event class }
      _snd_ctl_event_type = LongInt;
      snd_ctl_event_type_t = _snd_ctl_event_type;
    Const
      SND_CTL_EVENT_ELEM = 0;           { Elements related event }
      SND_CTL_EVENT_LAST = SND_CTL_EVENT_ELEM;


      SND_CTL_EVENT_MASK_REMOVE = not (0); { Element has been removed (Warning: test this first and if set don't test the other masks) \hideinitializer }
      SND_CTL_EVENT_MASK_VALUE = 1 shl 0;  { Element value has been changed \hideinitializer }
      SND_CTL_EVENT_MASK_INFO = 1 shl 1;   { Element info has been changed \hideinitializer }
      SND_CTL_EVENT_MASK_ADD = 1 shl 2;    { Element has been added \hideinitializer }
      SND_CTL_EVENT_MASK_TLV = 1 shl 3;    { Element's TLV value has been changed \hideinitializer }

      SND_CTL_NAME_NONE = '';              { CTL name helper }
      SND_CTL_NAME_PLAYBACK = 'Playback '; { CTL name helper }
      SND_CTL_NAME_CAPTURE = 'Capture ';   { CTL name helper }


      SND_CTL_NAME_IEC958_NONE = '';                 { CTL name helper }
      SND_CTL_NAME_IEC958_SWITCH = 'Switch';         { CTL name helper }
      SND_CTL_NAME_IEC958_VOLUME = 'Volume';         { CTL name helper }
      SND_CTL_NAME_IEC958_DEFAULT = 'Default';       { CTL name helper }
      SND_CTL_NAME_IEC958_MASK = 'Mask';             { CTL name helper }
      SND_CTL_NAME_IEC958_CON_MASK = 'Con Mask';     { CTL name helper }
      SND_CTL_NAME_IEC958_PRO_MASK = 'Pro Mask';     { CTL name helper }
      SND_CTL_NAME_IEC958_PCM_STREAM = 'PCM Stream'; { CTL name helper }

     { Element name for IEC958 (S/PDIF) }
{$IfDef Translate}
#define SND_CTL_NAME_IEC958(expl,direction,what) "IEC958 " expl SND_CTL_NAME_##direction SND_CTL_NAME_IEC958_##what
{$EndIf}

    Const
      SND_CTL_POWER_MASK = $ff00;    { Mask for the major Power State identifier }
      SND_CTL_POWER_D0 = $0000;      { ACPI/PCI Power State D0 }
      SND_CTL_POWER_D1 = $0100;      { ACPI/PCI Power State D1 }
      SND_CTL_POWER_D2 = $0200;      { ACPI/PCI Power State D2 }
      SND_CTL_POWER_D3 = $0300;      { ACPI/PCI Power State D3 }
      SND_CTL_POWER_D3hot = SND_CTL_POWER_D3 or $0000;  { ACPI/PCI Power State D3hot }
      SND_CTL_POWER_D3cold = SND_CTL_POWER_D3 or $0001; { ACPI/PCI Power State D3cold }

      SND_CTL_TLVT_CONTAINER = $0000;      { TLV type - Container }
      SND_CTL_TLVT_DB_SCALE = $0001;       { TLV type - basic dB scale }
      SND_CTL_TLVT_DB_LINEAR = $0002;      { TLV type - linear volume }
      SND_CTL_TLVT_DB_RANGE = $0003;       { TLV type - dB range container }
      SND_CTL_TLVT_DB_MINMAX = $0004;      { TLV type - dB scale specified by min/max values }
      SND_CTL_TLVT_DB_MINMAX_MUTE = $0005; { TLV type - dB scale specified by min/max values (with mute) }

      SND_CTL_TLV_DB_GAIN_MUTE = -(9999999); { Mute state }

      SND_CTL_TLVT_CHMAP_FIXED = $00101;  { TLV type - fixed channel map positions }
      SND_CTL_TLVT_CHMAP_VAR = $00102;    { TLV type - freely swappable channel map positions }
      SND_CTL_TLVT_CHMAP_PAIRED = $00103; { TLV type - pair-wise swappable channel map positions }

    Type
     { CTL type }
      _snd_ctl_type = LongInt;
      snd_ctl_type_t = _snd_ctl_type;
    Const
      SND_CTL_TYPE_HW = 0;   { Kernel level CTL }
      SND_CTL_TYPE_SHM = 1;  { Shared memory client CTL }
      SND_CTL_TYPE_INET = 2; { INET client CTL (not yet implemented) }
      SND_CTL_TYPE_EXT = 3;  { External control plugin }

      SND_CTL_NONBLOCK = $0001; { Non blocking mode (flag for open mode) \hideinitializer }
      SND_CTL_ASYNC = $0002;    { Async notification (flag for open mode) \hideinitializer }
      SND_CTL_READONLY = $0004; { Read only (flag for open mode) \hideinitializer }

    Type
{Undefined}
      Snd_Ctl_T = packed Record
                  End;
      PSnd_Ctl_T = ^Snd_Ctl_T;
{End}
     { CTL handle }
      _snd_ctl = snd_ctl_t;

    Const
      SND_SCTL_NOFREE = $0001; { Don't destroy the ctl handle when close }

    Type
{Undefined}
      Snd_SCtl_T = packed record
                   End;
      PSnd_SCtl_T = ^Snd_SCtl_T;
{End}
     { SCTL type }
      _snd_sctl = snd_sctl_t;

    Function snd_card_load( card: LongInt ): LongInt; cdecl;

    Function snd_card_next( Var card: LongInt ): LongInt; cdecl;

    Function snd_card_get_index( name: PChar ): LongInt; cdecl;

    Function snd_card_get_name( card: LongInt; Var _name: PChar ): LongInt; cdecl;

    Function snd_card_get_longname( card: LongInt; Var _name: PChar ): LongInt; cdecl;

    Function snd_device_name_hint( card: LongInt; iface: PChar; Var hints: Ppointer ): LongInt; cdecl;

    Function snd_device_name_free_hint( hints: Ppointer ): LongInt; cdecl;

    Function snd_device_name_get_hint( hint: Pointer; id: PChar ): PChar; cdecl;

    Function snd_ctl_open( Var ctl: Psnd_ctl_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_ctl_open_lconf( Var ctl: Psnd_ctl_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_ctl_open_fallback( Var ctl: Psnd_ctl_t; root: Psnd_config_t; _name, orig_name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_ctl_close( ctl: Psnd_ctl_t ): LongInt; cdecl;

    Function _snd_ctl_nonblock( ctl: Psnd_ctl_t; nonblock: LongInt ): LongInt; cdecl;

    Function Snd_Ctl_Abort( Ctl: PSnd_Ctl_T ): LongInt;

    Function Snd_Async_Add_Ctl_Handler( Var Handler: PSnd_Async_Handler_T; Ctl: PSnd_Ctl_T; callback: Snd_Async_Callback_T; Private_Data: Pointer ): LongInt; cdecl;

    Function snd_async_handler_get_ctl( handler: Psnd_async_handler_t ): Psnd_ctl_t; cdecl;

    Function snd_ctl_poll_descriptors_count( ctl: Psnd_ctl_t ): LongInt; cdecl;

    Function snd_ctl_poll_descriptors( ctl: Psnd_ctl_t; pfds: Ppollfd; space: DWord ): LongInt; cdecl;

    Function snd_ctl_poll_descriptors_revents( ctl: Psnd_ctl_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function snd_ctl_subscribe_events( ctl: Psnd_ctl_t; subscribe: LongInt ): LongInt; cdecl;

    Function snd_ctl_card_info( ctl: Psnd_ctl_t; info: Psnd_ctl_card_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_list( ctl: Psnd_ctl_t; list: Psnd_ctl_elem_list_t ): LongInt; cdecl;

    Function snd_ctl_elem_info( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_read( ctl: Psnd_ctl_t; data: Psnd_ctl_elem_value_t ): LongInt; cdecl;

    Function snd_ctl_elem_write( ctl: Psnd_ctl_t; data: Psnd_ctl_elem_value_t ): LongInt; cdecl;

    Function snd_ctl_elem_lock( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt; cdecl;

    Function snd_ctl_elem_unlock( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt; cdecl;

    Function snd_ctl_elem_tlv_read( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var tlv: DWord; tlv_size: DWord ): LongInt; cdecl;

    Function snd_ctl_elem_tlv_write( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var tlv: DWord ): LongInt; cdecl;

    Function snd_ctl_elem_tlv_command( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var tlv: DWord ): LongInt; cdecl;

    Function snd_ctl_hwdep_next_device( ctl: Psnd_ctl_t; device: PLongInt ): LongInt; cdecl;

    Function snd_ctl_hwdep_info( ctl: Psnd_ctl_t; info: Psnd_hwdep_info_t ): LongInt; cdecl;

    Function snd_ctl_pcm_next_device( ctl: Psnd_ctl_t; Var device: LongInt ): LongInt; cdecl;

    Function snd_ctl_pcm_info( ctl: Psnd_ctl_t; info: Psnd_pcm_info_t ): LongInt; cdecl;

    Function snd_ctl_pcm_prefer_subdevice( ctl: Psnd_ctl_t; subdev: LongInt ): LongInt; cdecl;

    Function snd_ctl_rawmidi_next_device( ctl: Psnd_ctl_t; Var device: LongInt ): LongInt; cdecl;

    Function snd_ctl_rawmidi_info( Var ctl: snd_ctl_t; info: Psnd_rawmidi_info_t ): LongInt; cdecl;

    Function snd_ctl_rawmidi_prefer_subdevice( ctl: Psnd_ctl_t; subdev: LongInt ): LongInt; cdecl;

    Function snd_ctl_set_power_state( ctl: Psnd_ctl_t; state: DWord ): LongInt; cdecl;

    Function snd_ctl_get_power_state( ctl: Psnd_ctl_t; Var state: DWord ): LongInt; cdecl;

    Function snd_ctl_read( ctl: Psnd_ctl_t; event: Psnd_ctl_event_t ): LongInt; cdecl;

    Function snd_ctl_wait( ctl: Psnd_ctl_t; timeout: LongInt ): LongInt; cdecl;

    Function snd_ctl_name( ctl: Psnd_ctl_t ): PChar; cdecl;

    Function snd_ctl_type( ctl: Psnd_ctl_t ): snd_ctl_type_t; cdecl;

    Function snd_ctl_elem_type_name( _type: snd_ctl_elem_type_t ): PChar; cdecl;

    Function snd_ctl_elem_iface_name( iface: snd_ctl_elem_iface_t ): PChar; cdecl;

    Function snd_ctl_event_type_name( _type: snd_ctl_event_type_t ): PChar; cdecl;

    Function snd_ctl_event_elem_get_mask( obj: Psnd_ctl_event_t ): DWord; cdecl;

    Function snd_ctl_event_elem_get_numid( obj: Psnd_ctl_event_t ): DWord; cdecl;

    Procedure snd_ctl_event_elem_get_id( obj: Psnd_ctl_event_t; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Function snd_ctl_event_elem_get_interface( obj: Psnd_ctl_event_t ): snd_ctl_elem_iface_t; cdecl;

    Function snd_ctl_event_elem_get_device( obj: Psnd_ctl_event_t ): DWord; cdecl;

    Function snd_ctl_event_elem_get_subdevice( obj: Psnd_ctl_event_t ): DWord; cdecl;

    Function snd_ctl_event_elem_get_name( obj: Psnd_ctl_event_t ): PChar; cdecl;

    Function snd_ctl_event_elem_get_index( obj: Psnd_ctl_event_t ): DWord; cdecl;

    Function snd_ctl_elem_list_alloc_space( obj: Psnd_ctl_elem_list_t; entries: DWord ): LongInt; cdecl;

    Procedure snd_ctl_elem_list_free_space( obj: Psnd_ctl_elem_list_t ); cdecl;

    Function snd_ctl_ascii_elem_id_get( id: Psnd_ctl_elem_id_t ): PChar; cdecl;

    Function snd_ctl_ascii_elem_id_parse( dst: Psnd_ctl_elem_id_t; str: PChar ): LongInt; cdecl;

    Function snd_ctl_ascii_value_parse( handle: Psnd_ctl_t; dst: Psnd_ctl_elem_value_t; info: Psnd_ctl_elem_info_t; value: PChar ): LongInt; cdecl;

    Function snd_ctl_elem_id_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_ctl_elem_id_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_ctl_elem_id_alloca( Var ptr: PSnd_Ctl_Elem_ID_T ): LongInt;

    Function snd_ctl_elem_id_malloc( Var ptr: Psnd_ctl_elem_id_t ): LongInt; cdecl;

    Procedure snd_ctl_elem_id_free( obj: Psnd_ctl_elem_id_t ); cdecl;

    Procedure snd_ctl_elem_id_clear( obj: Psnd_ctl_elem_id_t ); cdecl;

    Procedure snd_ctl_elem_id_copy( dst, src: Psnd_ctl_elem_id_t ); cdecl;

    Function snd_ctl_elem_id_get_numid( obj: Psnd_ctl_elem_id_t ): DWord; cdecl;

    Function snd_ctl_elem_id_get_interface( obj: Psnd_ctl_elem_id_t ): snd_ctl_elem_iface_t; cdecl;

    Function snd_ctl_elem_id_get_device( obj: Psnd_ctl_elem_id_t ): DWord; cdecl;

    Function snd_ctl_elem_id_get_subdevice( obj: Psnd_ctl_elem_id_t ): DWord; cdecl;

    Function snd_ctl_elem_id_get_name( obj: Psnd_ctl_elem_id_t ): PChar; cdecl;

    Function snd_ctl_elem_id_get_index( obj :Psnd_ctl_elem_id_t ): DWord; cdecl;

    Procedure snd_ctl_elem_id_set_numid( obj: Psnd_ctl_elem_id_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_id_set_interface( obj: Psnd_ctl_elem_id_t; val: snd_ctl_elem_iface_t ); cdecl;

    Procedure snd_ctl_elem_id_set_device( obj: Psnd_ctl_elem_id_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_id_set_subdevice( obj: Psnd_ctl_elem_id_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_id_set_name( obj: Psnd_ctl_elem_id_t; val: PChar ); cdecl;

    Procedure snd_ctl_elem_id_set_index( obj: Psnd_ctl_elem_id_t; val: DWord ); cdecl;

    Function snd_ctl_card_info_sizeof: size_t; cdecl;

   (* hideinitializer
    * brief allocate an invalid #snd_ctl_card_info_t using standard alloca
    * param ptr returned pointer
    *)

    Function snd_ctl_card_info_alloca( Var ptr: PSnd_Ctl_Card_Info_T ): LongInt;

    Function snd_ctl_card_info_malloc( Var ptr: Psnd_ctl_card_info_t ): LongInt; cdecl;

    Procedure snd_ctl_card_info_free( obj: Psnd_ctl_card_info_t ); cdecl;

    Procedure snd_ctl_card_info_clear( obj: Psnd_ctl_card_info_t ); cdecl;

    Procedure snd_ctl_card_info_copy( dst, src: Psnd_ctl_card_info_t ); cdecl;

    Function snd_ctl_card_info_get_card( obj: Psnd_ctl_card_info_t ): LongInt; cdecl;

    Function snd_ctl_card_info_get_id( obj: Psnd_ctl_card_info_t ): PChar; cdecl;

    Function snd_ctl_card_info_get_driver( obj: Psnd_ctl_card_info_t ): PChar; cdecl;

    Function snd_ctl_card_info_get_name( obj: Psnd_ctl_card_info_t ): PChar; cdecl;

    Function snd_ctl_card_info_get_longname( obj: Psnd_ctl_card_info_t ): PChar; cdecl;

    Function snd_ctl_card_info_get_mixername( obj: Psnd_ctl_card_info_t ): PChar; cdecl;

    Function snd_ctl_card_info_get_components( obj: Psnd_ctl_card_info_t ): PChar; cdecl;

    Function snd_ctl_event_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_ctl_event_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_ctl_event_alloca( Var ptr: PSnd_Ctl_Event_T ): LongInt;

    Function snd_ctl_event_malloc( Var ptr: Psnd_ctl_event_t ): LongInt; cdecl;

    Procedure snd_ctl_event_free( obj: Psnd_ctl_event_t ); cdecl;

    Procedure snd_ctl_event_clear( obj: Psnd_ctl_event_t ); cdecl;

    Procedure snd_ctl_event_copy( dst: Psnd_ctl_event_t; src: Psnd_ctl_event_t ); cdecl;

    Function snd_ctl_event_get_type( obj: Psnd_ctl_event_t ): snd_ctl_event_type_t; cdecl;

    Function snd_ctl_elem_list_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_ctl_elem_list_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_ctl_elem_list_alloca( Var ptr: PSnd_Ctl_Elem_List_T ): LongInt;

    Function snd_ctl_elem_list_malloc( Var ptr: Psnd_ctl_elem_list_t ): LongInt; cdecl;

    Procedure snd_ctl_elem_list_free( obj: Psnd_ctl_elem_list_t ); cdecl;

    Procedure snd_ctl_elem_list_clear( obj: Psnd_ctl_elem_list_t ); cdecl;

    Procedure snd_ctl_elem_list_copy( dst, src: Psnd_ctl_elem_list_t ); cdecl;

    Procedure snd_ctl_elem_list_set_offset( obj: Psnd_ctl_elem_list_t; val: DWord ); cdecl;

    Function snd_ctl_elem_list_get_used( obj: Psnd_ctl_elem_list_t ): DWord; cdecl;

    Function snd_ctl_elem_list_get_count( obj: Psnd_ctl_elem_list_t ): DWord; cdecl;

    Procedure snd_ctl_elem_list_get_id( obj: Psnd_ctl_elem_list_t; idx: DWord; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Function snd_ctl_elem_list_get_numid( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord; cdecl;

    Function snd_ctl_elem_list_get_interface( obj: Psnd_ctl_elem_list_t; idx: DWord ): snd_ctl_elem_iface_t; cdecl;

    Function snd_ctl_elem_list_get_device( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord; cdecl;

    Function snd_ctl_elem_list_get_subdevice( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord; cdecl;

    Function snd_ctl_elem_list_get_name( obj: Psnd_ctl_elem_list_t; idx: DWord ): PChar; cdecl;

    Function snd_ctl_elem_list_get_index( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord; cdecl;

    Function snd_ctl_elem_info_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_ctl_elem_info_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_ctl_elem_info_alloca( Var ptr: PSnd_Ctl_Elem_Info_T ): LongInt;

    Function snd_ctl_elem_info_malloc( Var ptr: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Procedure snd_ctl_elem_info_free( obj: Psnd_ctl_elem_info_t ); cdecl;

    Procedure snd_ctl_elem_info_clear( obj: Psnd_ctl_elem_info_t ); cdecl;

    Procedure snd_ctl_elem_info_copy (dst, src: Psnd_ctl_elem_info_t ); cdecl;

    Function snd_ctl_elem_info_get_type( obj: Psnd_ctl_elem_info_t ): snd_ctl_elem_type_t; cdecl;

    Function snd_ctl_elem_info_is_readable( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_writable( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_volatile( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_inactive( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_locked( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_tlv_readable( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_tlv_writable( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_tlv_commandable( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_owner( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_is_user( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_get_owner( obj: Psnd_ctl_elem_info_t ): pid_t; cdecl;

    Function snd_ctl_elem_info_get_count( obj: Psnd_ctl_elem_info_t ): DWord; cdecl;

    Function snd_ctl_elem_info_get_min( obj: Psnd_ctl_elem_info_t ): Long; cdecl;

    Function snd_ctl_elem_info_get_max( obj: Psnd_ctl_elem_info_t ): Long; cdecl;

    Function snd_ctl_elem_info_get_step( obj: Psnd_ctl_elem_info_t ): Long; cdecl;

    Function snd_ctl_elem_info_get_min64( obj: Psnd_ctl_elem_info_t ): Int64; cdecl;

    Function snd_ctl_elem_info_get_max64( obj: Psnd_ctl_elem_info_t ): Int64; cdecl;

    Function snd_ctl_elem_info_get_step64( obj: Psnd_ctl_elem_info_t ): Int64; cdecl;

    Function snd_ctl_elem_info_get_items( obj: Psnd_ctl_elem_info_t ): DWord; cdecl;

    Procedure snd_ctl_elem_info_set_item( obj: Psnd_ctl_elem_info_t; val: DWord ); cdecl;

    Function snd_ctl_elem_info_get_item_name( obj: Psnd_ctl_elem_info_t ): PChar; cdecl;

    Function snd_ctl_elem_info_get_dimensions( obj: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_ctl_elem_info_get_dimension( obj: Psnd_ctl_elem_info_t; idx: DWord ): LongInt; cdecl;

    Type
      Dimension_Type = packed array[ 0 .. 3 ] of LongInt;

{$IfDef New}

    Function snd_ctl_elem_info_set_dimension( info: Psnd_ctl_elem_info_t; dimension: Dimension_Type ): LongInt; cdecl;

{$EndIf}

    Procedure snd_ctl_elem_info_get_id( obj: Psnd_ctl_elem_info_t; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Function snd_ctl_elem_info_get_numid( obj: Psnd_ctl_elem_info_t ): DWord; cdecl;

    Function snd_ctl_elem_info_get_interface( obj: Psnd_ctl_elem_info_t ): snd_ctl_elem_iface_t; cdecl;

    Function snd_ctl_elem_info_get_device( obj: Psnd_ctl_elem_info_t ): DWord; cdecl;

    Function snd_ctl_elem_info_get_subdevice( obj: Psnd_ctl_elem_info_t ): DWord; cdecl;

    Function snd_ctl_elem_info_get_name( obj: Psnd_ctl_elem_info_t ): PChar; cdecl;

    Function snd_ctl_elem_info_get_index( obj: Psnd_ctl_elem_info_t ): DWord; cdecl;

    Procedure snd_ctl_elem_info_set_id( obj: Psnd_ctl_elem_info_t; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Procedure snd_ctl_elem_info_set_numid( obj: Psnd_ctl_elem_info_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_info_set_interface( obj: Psnd_ctl_elem_info_t; val: snd_ctl_elem_iface_t ); cdecl;

    Procedure snd_ctl_elem_info_set_device( obj: Psnd_ctl_elem_info_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_info_set_subdevice( obj: Psnd_ctl_elem_info_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_info_set_name( obj: Psnd_ctl_elem_info_t; val: PChar ); cdecl;

    Procedure snd_ctl_elem_info_set_index( obj: Psnd_ctl_elem_info_t; val: DWord ); cdecl;

{$IfDef New}

    Function snd_ctl_add_integer_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord; min, max, step: Long ): LongInt; cdecl;

    Function snd_ctl_add_integer64_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord; min, max, step: Int64 ): LongInt; cdecl;

    Function snd_ctl_add_boolean_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord ): LongInt; cdecl;

    Function snd_ctl_add_enumerated_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count, items: DWord; Var labels: PChar ): LongInt; cdecl;

    Function snd_ctl_add_bytes_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord ): LongInt; cdecl;

{$EndIf}

    Function snd_ctl_elem_add_integer( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count: DWord; imin, imax, istep: Long ): LongInt; cdecl;

    Function snd_ctl_elem_add_integer64( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count: DWord; imin, imax, istep: Int64 ): LongInt; cdecl;

    Function snd_ctl_elem_add_boolean( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count: DWord ): LongInt; cdecl;

    Function snd_ctl_elem_add_enumerated( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count, items: DWord; Var names: PChar ): LongInt; cdecl;

    Function snd_ctl_elem_add_iec958( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt; cdecl;

    Function snd_ctl_elem_remove( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt; cdecl;

    Function snd_ctl_elem_value_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_ctl_elem_value_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_ctl_elem_value_alloca( Var ptr: PSnd_Ctl_Elem_Value_T ): LongInt;

    Function snd_ctl_elem_value_malloc( Var ptr: Psnd_ctl_elem_value_t ): LongInt; cdecl;

    Procedure snd_ctl_elem_value_free( obj: Psnd_ctl_elem_value_t ); cdecl;

    Procedure snd_ctl_elem_value_clear( obj: Psnd_ctl_elem_value_t ); cdecl;

    Procedure snd_ctl_elem_value_copy( dst, src: Psnd_ctl_elem_value_t ); cdecl;

    Function snd_ctl_elem_value_compare( left, right: Psnd_ctl_elem_value_t ): LongInt; cdecl;

    Procedure snd_ctl_elem_value_get_id( obj: Psnd_ctl_elem_value_t; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Function snd_ctl_elem_value_get_numid( obj: Psnd_ctl_elem_value_t ): DWord; cdecl;

    Function snd_ctl_elem_value_get_interface( obj: Psnd_ctl_elem_value_t ): snd_ctl_elem_iface_t; cdecl;

    Function snd_ctl_elem_value_get_device( obj: Psnd_ctl_elem_value_t ): DWord; cdecl;

    Function snd_ctl_elem_value_get_subdevice( obj: Psnd_ctl_elem_value_t ): DWord; cdecl;

    Function snd_ctl_elem_value_get_name( obj: Psnd_ctl_elem_value_t ): PChar; cdecl;

    Function snd_ctl_elem_value_get_index( obj: Psnd_ctl_elem_value_t ): DWord; cdecl;

    Procedure snd_ctl_elem_value_set_id( obj: Psnd_ctl_elem_value_t; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Procedure snd_ctl_elem_value_set_numid( obj: Psnd_ctl_elem_value_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_value_set_interface( obj: Psnd_ctl_elem_value_t; val: snd_ctl_elem_iface_t ); cdecl;

    Procedure snd_ctl_elem_value_set_device( obj: Psnd_ctl_elem_value_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_value_set_subdevice( obj: Psnd_ctl_elem_value_t; val: DWord ); cdecl;

    Procedure snd_ctl_elem_value_set_name( obj: Psnd_ctl_elem_value_t; val: PChar ); cdecl;

    Procedure snd_ctl_elem_value_set_index( obj: Psnd_ctl_elem_value_t; val: DWord ); cdecl;

    Function snd_ctl_elem_value_get_boolean( obj: Psnd_ctl_elem_value_t; idx: DWord ): LongInt; cdecl;

    Function snd_ctl_elem_value_get_integer( obj: Psnd_ctl_elem_value_t; idx: DWord ): Long; cdecl;

    Function snd_ctl_elem_value_get_integer64( obj: Psnd_ctl_elem_value_t; idx: DWord ): Int64; cdecl;

    Function snd_ctl_elem_value_get_enumerated( obj: Psnd_ctl_elem_value_t; idx: DWord ): DWord; cdecl;

    Function snd_ctl_elem_value_get_byte( obj: Psnd_ctl_elem_value_t; idx: DWord ): Byte; cdecl;

    Procedure snd_ctl_elem_value_set_boolean( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Long ); cdecl;

    Procedure snd_ctl_elem_value_set_integer( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Long ); cdecl;

    Procedure snd_ctl_elem_value_set_integer64( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Int64 ); cdecl;

    Procedure snd_ctl_elem_value_set_enumerated( obj: Psnd_ctl_elem_value_t; idx, val: DWord ); cdecl;

    Procedure snd_ctl_elem_value_set_byte( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Byte ); cdecl;

    Procedure snd_ctl_elem_set_bytes( obj: Psnd_ctl_elem_value_t; data: Pointer; size: size_t ); cdecl;

    Function snd_ctl_elem_value_get_bytes( obj: Psnd_ctl_elem_value_t ): Pointer; cdecl;

    Procedure snd_ctl_elem_value_get_iec958( obj: Psnd_ctl_elem_value_t; ptr: Psnd_aes_iec958_t ); cdecl;

    Procedure snd_ctl_elem_value_set_iec958( obj: Psnd_ctl_elem_value_t; ptr: Psnd_aes_iec958_t ); cdecl;

    Function snd_tlv_parse_dB_info( Var tlv: DWord; tlv_size: DWord; Var db_tlvp: PDWord ): LongInt; cdecl;

    Function snd_tlv_get_dB_range( Var tlv: DWord; rangemin, rangemax: Long; Var min, max: Long ): LongInt; cdecl;

    Function snd_tlv_convert_to_dB( Var tlv: DWord; rangemin, rangemax, volume: Long; Var db_gain: Long ): LongInt; cdecl;

    Function snd_tlv_convert_from_dB( Var tlv: DWord; rangemin, rangemax, db_gain: Long; Var value: Long; xdir: LongInt ): LongInt; cdecl;

    Function snd_ctl_get_dB_range( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var min, max: Long ): LongInt; cdecl;

    Function snd_ctl_convert_to_dB( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; volume: Long; Var db_gain: Long ): LongInt; cdecl;

    Function snd_ctl_convert_from_dB( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; db_gain: Long; Var value: Long; xdir: LongInt ): LongInt; cdecl;

    (*
     *  defgroup HControl High level Control Interface
     *  ingroup Control
     *  The high level control interface.
     *  See \ref hcontrol page for more details.
     *
     *)

     Type
{Undefined}
       Snd_HCtl_Elem_T = packed Record
                         End;
       PSnd_HCtl_Elem_T = ^Snd_HCtl_Elem_T;
       Snd_HCtl_T = packed Record
                    End;
       PSnd_HCtl_T = ^Snd_HCtl_T;
{End}
      { HCTL element handle }
       _snd_hctl_elem = snd_hctl_elem_t;

      { HCTL handle }
       _snd_hctl = snd_hctl_t;

    (*
     * brief Compare function for sorting HCTL elements
     * param e1 First element
     * param e2 Second element
     * return -1 if e1 < e2, 0 if e1 == e2, 1 if e1 > e2
     *)

     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_hctl_compare_t = Function( e1, e2: Psnd_hctl_elem_t ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_hctl_compare_t = Function( e1, e2: Psnd_hctl_elem_t ): LongInt; cdecl;
     {$EndIf} {VP}

    Function snd_hctl_compare_fast( c1, c2: Psnd_hctl_elem_t ): LongInt; cdecl;

    (*
     * brief HCTL callback function
     * param hctl HCTL handle
     * param mask event mask
     * param elem related HCTL element (if any)
     * return 0 on success otherwise a negative error code
     *)

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_hctl_callback_t = Function( hctl: Psnd_hctl_t; mask: DWord; elem :Psnd_hctl_elem_t ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_hctl_callback_t = Function( hctl: Psnd_hctl_t; mask: DWord; elem :Psnd_hctl_elem_t ): LongInt; cdecl;
     {$EndIf} {VP}

    (*
     * brief HCTL element callback function
     * param elem HCTL element
     * param mask event mask
     * return 0 on success otherwise a negative error code
     *)

     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_hctl_elem_callback_t = Function( elem: Psnd_hctl_elem_t; mask: DWord ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_hctl_elem_callback_t = Function( elem: Psnd_hctl_elem_t; mask: DWord ): LongInt; cdecl;
     {$EndIf} {VP}

    Function snd_hctl_open( Var hctl: Psnd_hctl_t; _name: PChar; mode: LongInt ): LongInt; cdecl;

    Function snd_hctl_open_ctl( Var hctlp: Psnd_hctl_t; ctl: Psnd_ctl_t ): LongInt; cdecl;

    Function snd_hctl_close( hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_hctl_nonblock( hctl: Psnd_hctl_t; nonblock: LongInt ): LongInt; cdecl;

    Function snd_hctl_abort( hctl: PSnd_HCtl_T ): LongInt;

    Function Snd_HCtl_Poll_descriptors_Count( HCtl: PSnd_HCtl_T ): LongInt; cdecl;

    Function snd_hctl_poll_descriptors( hctl: Psnd_hctl_t; pfds: Ppollfd; space: DWord ): LongInt; cdecl;

    Function snd_hctl_poll_descriptors_revents( ctl: Psnd_hctl_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function snd_hctl_get_count( hctl: Psnd_hctl_t ): DWord; cdecl;

    Function snd_hctl_set_compare( hctl: Psnd_hctl_t; hsort: snd_hctl_compare_t ): LongInt; cdecl;

    Function snd_hctl_first_elem( hctl: Psnd_hctl_t ): Psnd_hctl_elem_t; cdecl;

    Function snd_hctl_last_elem( hctl: Psnd_hctl_t ): Psnd_hctl_elem_t; cdecl;

    Function snd_hctl_find_elem( hctl: Psnd_hctl_t; id: Psnd_ctl_elem_id_t ): Psnd_hctl_elem_t; cdecl;

    Procedure snd_hctl_set_callback( hctl: Psnd_hctl_t; callback: snd_hctl_callback_t ); cdecl;

    Procedure snd_hctl_set_callback_private( hctl: Psnd_hctl_t; data: Pointer ); cdecl;

    Function snd_hctl_get_callback_private( hctl: Psnd_hctl_t ): Pointer; cdecl;

    Function snd_hctl_load( hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_hctl_free( hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_hctl_handle_events( hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_hctl_name( hctl: Psnd_hctl_t ): PChar; cdecl;

    Function snd_hctl_wait( hctl: Psnd_hctl_t; timeout: LongInt ): LongInt; cdecl;

    Function snd_hctl_ctl( hctl: Psnd_hctl_t ): Psnd_ctl_t; cdecl;

    Function snd_hctl_elem_next( elem: Psnd_hctl_elem_t ): Psnd_hctl_elem_t; cdecl;

    Function snd_hctl_elem_prev( elem: Psnd_hctl_elem_t ): Psnd_hctl_elem_t; cdecl;

    Function snd_hctl_elem_info( elem: Psnd_hctl_elem_t; info: Psnd_ctl_elem_info_t ): LongInt; cdecl;

    Function snd_hctl_elem_read( elem: Psnd_hctl_elem_t; value: Psnd_ctl_elem_value_t ): LongInt; cdecl;

    Function snd_hctl_elem_write( elem: Psnd_hctl_elem_t; value: Psnd_ctl_elem_value_t ): LongInt; cdecl;

    Function snd_hctl_elem_tlv_read( elem: Psnd_hctl_elem_t; Var tlv: DWord; tlv_size: DWord ): LongInt; cdecl;

    Function snd_hctl_elem_tlv_write( elem: Psnd_hctl_elem_t; Var tlv: DWord ): LongInt; cdecl;

    Function snd_hctl_elem_tlv_command( elem: Psnd_hctl_elem_t; Var tlv: DWord ): LongInt; cdecl;

    Function snd_hctl_elem_get_hctl( elem: Psnd_hctl_elem_t ): Psnd_hctl_t; cdecl;

    Procedure snd_hctl_elem_get_id( obj: Psnd_hctl_elem_t; ptr: Psnd_ctl_elem_id_t ); cdecl;

    Function snd_hctl_elem_get_numid( obj: Psnd_hctl_elem_t ): DWord; cdecl;

    Function snd_hctl_elem_get_interface( obj: Psnd_hctl_elem_t ): snd_ctl_elem_iface_t; cdecl;

    Function snd_hctl_elem_get_device( obj: Psnd_hctl_elem_t ): DWord; cdecl;

    Function snd_hctl_elem_get_subdevice( obj: Psnd_hctl_elem_t ): DWord; cdecl;

    Function snd_hctl_elem_get_name( obj: Psnd_hctl_elem_t ): PChar; cdecl;

    Function snd_hctl_elem_get_index( obj: Psnd_hctl_elem_t ): DWord; cdecl;

    Procedure snd_hctl_elem_set_callback( obj: Psnd_hctl_elem_t; val: snd_hctl_elem_callback_t ); cdecl;

    Function snd_hctl_elem_get_callback_private( obj: Psnd_hctl_elem_t ): Pointer; cdecl;

    Procedure snd_hctl_elem_set_callback_private( obj: Psnd_hctl_elem_t; val: Pointer ); cdecl;

    (*
     *  defgroup SControl Setup Control Interface
     *  ingroup Control
     *  The setup control interface - set or modify control elements from a configuration file.
     *
     *)

    Function snd_sctl_build( Var ctl: Psnd_sctl_t; handle: Psnd_ctl_t; config: Psnd_config_t; private_data: Psnd_config_t; mode: LongInt ): LongInt; cdecl;

    Function snd_sctl_free( handle: Psnd_sctl_t ): LongInt; cdecl;

    Function snd_sctl_install( handle: Psnd_sctl_t ): LongInt; cdecl;

    Function snd_sctl_remove( handle: Psnd_sctl_t ): LongInt; cdecl;

(**************************************

    mixer.h

**************************************)

    (*
     * file include/mixer.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_MIXER_H}

    (*
     *  defgroup Mixer Mixer Interface
     *  The mixer interface.
     *
     *)

    Type
{Undefined}
      Snd_Mixer_T = packed record
                    End;
      PSnd_Mixer_T = ^Snd_Mixer_T;
      Snd_Mixer_Class_T = packed record
                          End;
      PSnd_Mixer_Class_T = ^Snd_Mixer_Class_T;
      Snd_Mixer_Elem_T = packed record
                         End;
      PSnd_Mixer_Elem_T = ^Snd_Mixer_Elem_T;
{End}
     { Mixer handle }
      _snd_mixer = snd_mixer_t;
     { Mixer elements class handle }
      _snd_mixer_class = snd_mixer_class_t;
     { Mixer element handle }
      _snd_mixer_elem = snd_mixer_elem_t;

    (*
     * brief Mixer callback function
     * param mixer Mixer handle
     * param mask event mask
     * param elem related mixer element (if any)
     * return 0 on success otherwise a negative error code
     *)

     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_mixer_callback_t = Function( ctl: Psnd_mixer_t; mask: DWord; elem: Psnd_mixer_elem_t ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_mixer_callback_t = Function( ctl: Psnd_mixer_t; mask: DWord; elem: Psnd_mixer_elem_t ): LongInt; cdecl;
     {$EndIf} {VP}

    (*
     * brief Mixer element callback function
     * param elem Mixer element
     * param mask event mask
     * return 0 on success otherwise a negative error code
     *)

     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_mixer_elem_callback_t = Function( elem: Psnd_mixer_elem_t; mask: DWord ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_mixer_elem_callback_t = Function( elem: Psnd_mixer_elem_t; mask: DWord ): LongInt; cdecl;
     {$EndIf} {VP}

    (*
     * brief Compare function for sorting mixer elements
     * param e1 First element
     * param e2 Second element
     * return -1 if e1 < e2, 0 if e1 == e2, 1 if e1 > e2
     *)

     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_mixer_compare_t = Function( e1, e2: Psnd_mixer_elem_t ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_mixer_compare_t = Function( e1, e2: Psnd_mixer_elem_t ): LongInt; cdecl;
     {$EndIf} {VP}

    (*
     * brief Event callback for the mixer class
     * param class_ Mixer class
     * param mask Event mask (SND_CTL_EVENT_)
     * param helem HCTL element which invoked the event
     * param melem Mixer element associated to HCTL element
     * return zero if success, otherwise a negative error value
     *)

     {$IfDef VirtualPascal}
      {&Cdecl+}
      snd_mixer_event_t = Function( class_: Psnd_mixer_class_t; mask: DWord; helem: Psnd_hctl_elem_t; melem: Psnd_mixer_elem_t ): LongInt;
      {&Cdecl-}
     {$Else}
      snd_mixer_event_t = Function( class_: Psnd_mixer_class_t; mask: DWord; helem: Psnd_hctl_elem_t; melem: Psnd_mixer_elem_t ): LongInt; cdecl;
     {$EndIf} {VP}

    {* Mixer element type }
      _snd_mixer_elem_type = LongInt;
      snd_mixer_elem_type_t = _snd_mixer_elem_type;
    Const
      SND_MIXER_ELEM_SIMPLE = 0;     { Simple mixer elements }
      SND_MIXER_ELEM_LAST = SND_MIXER_ELEM_SIMPLE;

    Function snd_mixer_open( Var mixer: Psnd_mixer_t; mode: LongInt ): LongInt; cdecl;

    Function snd_mixer_close( mixer: Psnd_mixer_t ): LongInt; cdecl;

    Function snd_mixer_first_elem( mixer: Psnd_mixer_t ): Psnd_mixer_elem_t; cdecl;

    Function snd_mixer_last_elem( mixer: Psnd_mixer_t ): Psnd_mixer_elem_t; cdecl;

    Function snd_mixer_handle_events( mixer: Psnd_mixer_t ): LongInt; cdecl;

    Function snd_mixer_attach( mixer: Psnd_mixer_t; _name: PChar ): LongInt; cdecl;

    Function snd_mixer_attach_hctl( mixer: Psnd_mixer_t; hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_mixer_detach( mixer: Psnd_mixer_t; _name: PChar ): LongInt; cdecl;

    Function snd_mixer_detach_hctl( mixer: Psnd_mixer_t; hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_mixer_get_hctl( mixer: Psnd_mixer_t; _name: PChar; Var hctl: Psnd_hctl_t ): LongInt; cdecl;

    Function snd_mixer_poll_descriptors_count( mixer: Psnd_mixer_t ): LongInt; cdecl;

    Function snd_mixer_poll_descriptors( mixer: Psnd_mixer_t; pfds: Ppollfd; space: DWord ): LongInt; cdecl;

    Function snd_mixer_poll_descriptors_revents( mixer: Psnd_mixer_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function snd_mixer_load( mixer: Psnd_mixer_t ): LongInt; cdecl;

    Procedure snd_mixer_free( mixer: Psnd_mixer_t ); cdecl;

    Function snd_mixer_wait( mixer: Psnd_mixer_t; timeout: LongInt ): LongInt; cdecl;

    Function snd_mixer_set_compare( mixer: Psnd_mixer_t; msort: snd_mixer_compare_t ): LongInt; cdecl;

    Procedure snd_mixer_set_callback( obj: Psnd_mixer_t; val: snd_mixer_callback_t ); cdecl;

    Function snd_mixer_get_callback_private( obj: Psnd_mixer_t ): Pointer; cdecl;

    Procedure snd_mixer_set_callback_private( obj: Psnd_mixer_t; val: Pointer ); cdecl;

    Function snd_mixer_get_count( obj: Psnd_mixer_t ): DWord; cdecl;

    Function snd_mixer_class_unregister( clss: Psnd_mixer_class_t ): LongInt; cdecl;

    Function snd_mixer_elem_next( elem: Psnd_mixer_elem_t ): Psnd_mixer_elem_t; cdecl;

    Function snd_mixer_elem_prev( elem: Psnd_mixer_elem_t ): Psnd_mixer_elem_t; cdecl;

    Procedure snd_mixer_elem_set_callback( obj: Psnd_mixer_elem_t; val: snd_mixer_elem_callback_t ); cdecl;

    Function snd_mixer_elem_get_callback_private( obj: Psnd_mixer_elem_t ): Pointer; cdecl;

    Procedure snd_mixer_elem_set_callback_private( obj: Psnd_mixer_elem_t; val: Pointer ); cdecl;

    Function snd_mixer_elem_get_type( obj: Psnd_mixer_elem_t ): snd_mixer_elem_type_t; cdecl;

    Function snd_mixer_class_register( class_: Psnd_mixer_class_t; mixer: Psnd_mixer_t ): LongInt; cdecl;

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
      Elem_New_Procedure_Type = Procedure( elem: Psnd_mixer_elem_t );
      {&Cdecl-}
     {$Else}
      Elem_New_Procedure_Type = Procedure( elem: Psnd_mixer_elem_t ); cdecl;
     {$EndIf} {VP}

    Function snd_mixer_elem_new( Var elem: Psnd_mixer_elem_t; _type: snd_mixer_elem_type_t; compare_weight: LongInt; private_data: Pointer; private_free: Elem_New_Procedure_Type ): LongInt; cdecl;

    Function snd_mixer_elem_add( elem: Psnd_mixer_elem_t; class_: Psnd_mixer_class_t ): LongInt; cdecl;

    Function snd_mixer_elem_remove( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Procedure snd_mixer_elem_free( elem: Psnd_mixer_elem_t ); cdecl;

    Function snd_mixer_elem_info( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_elem_value( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_elem_attach( melem: Psnd_mixer_elem_t; helem: Psnd_hctl_elem_t ): LongInt; cdecl;

    Function snd_mixer_elem_detach( melem: Psnd_mixer_elem_t; helem: Psnd_hctl_elem_t ): LongInt; cdecl;

    Function snd_mixer_elem_empty( melem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_elem_get_private( melem: Psnd_mixer_elem_t ): Pointer; cdecl;

    Function snd_mixer_class_sizeof: size_t; cdecl;

    (* hideinitializer
     * brief allocate an invalid #snd_mixer_class_t using standard alloca
     * param ptr returned pointer
     *)

    Function snd_mixer_class_alloca( Var ptr: PSnd_Mixer_Class_T ): LongInt;

    Function snd_mixer_class_malloc( Var ptr: Psnd_mixer_class_t ): LongInt; cdecl;

    Procedure snd_mixer_class_free( obj: Psnd_mixer_class_t ); cdecl;

    Procedure snd_mixer_class_copy( dst, src: Psnd_mixer_class_t ); cdecl;

    Function snd_mixer_class_get_mixer( class_: Psnd_mixer_class_t ): Psnd_mixer_t; cdecl;

    Function snd_mixer_class_get_event( class_: Psnd_mixer_class_t ): snd_mixer_event_t; cdecl;

    Function snd_mixer_class_get_private( class_: Psnd_mixer_class_t ): Pointer; cdecl;

    Function snd_mixer_class_get_compare( class_: Psnd_mixer_class_t ): snd_mixer_compare_t; cdecl;

    Function snd_mixer_class_set_event( class_: Psnd_mixer_class_t; event: snd_mixer_event_t ): LongInt; cdecl;

    Function snd_mixer_class_set_private( class_: Psnd_mixer_class_t; private_data: Pointer ): LongInt; cdecl;

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
      Private_Free_Procedure_Type = Procedure( _para1: Psnd_mixer_class_t );
      {&Cdecl-}
     {$Else}
      Private_Free_Procedure_Type = Procedure( _para1: Psnd_mixer_class_t ); cdecl;
     {$EndIf} {VP}

    Function snd_mixer_class_set_private_free( class_: Psnd_mixer_class_t; private_free: Private_Free_Procedure_Type ): LongInt; cdecl;

    Function snd_mixer_class_set_compare( class_: Psnd_mixer_class_t; compare: snd_mixer_compare_t ): LongInt; cdecl;

  (*
   *  defgroup SimpleMixer Simple Mixer Interface
   *  ingroup Mixer
   *  The simple mixer interface.
   *
   *)

  { Simple mixer elements API }

    Type
     { Mixer simple element channel identifier }
      _snd_mixer_selem_channel_id = LongInt;
      snd_mixer_selem_channel_id_t = _snd_mixer_selem_channel_id;
    Const
      SND_MIXER_SCHN_UNKNOWN = -(1);      { Unknown }
      SND_MIXER_SCHN_FRONT_LEFT = 0;      { Front left }
      SND_MIXER_SCHN_FRONT_RIGHT = 1;     { Front right }
      SND_MIXER_SCHN_REAR_LEFT = 2;       { Rear left }
      SND_MIXER_SCHN_REAR_RIGHT = 3;      { Rear right }
      SND_MIXER_SCHN_FRONT_CENTER = 4;    { Front center }
      SND_MIXER_SCHN_WOOFER = 5;          { Woofer }
      SND_MIXER_SCHN_SIDE_LEFT = 6;       { Side Left }
      SND_MIXER_SCHN_SIDE_RIGHT = 7;      { Side Right }
      SND_MIXER_SCHN_REAR_CENTER = 8;     { Rear Center }
      SND_MIXER_SCHN_LAST = 31;
      SND_MIXER_SCHN_MONO = SND_MIXER_SCHN_FRONT_LEFT; { Mono (Front left alias) }

    Type
     { Mixer simple element - register options - abstraction level }
      snd_mixer_selem_regopt_abstract = LongInt;
    Const
      SND_MIXER_SABSTRACT_NONE = 0;  { no abstraction - try use all universal controls from driver }
      SND_MIXER_SABSTRACT_BASIC = 1; { basic abstraction - Master,PCM,CD,Aux,Record-Gain etc. }

    Type
     { Mixer simple element - register options }
      snd_mixer_selem_regopt = packed record
                                 ver: LongInt;                              { structure version }
                                 abstract: snd_mixer_selem_regopt_abstract; { v1: abstract layer selection }
                                 device: PChar;                             { v1: device name (must be NULL when playback_pcm or capture_pcm != NULL) }
                                 playback_pcm,                              { v1: playback PCM connected to mixer device (NULL == none) }
                                 capture_pcm: Psnd_pcm_t;                   { v1: capture PCM connected to mixer device (NULL == none) }
                               End;
      PSnd_Mixer_SElem_RegOpt = ^Snd_Mixer_SElem_RegOpt;
{Undefined}
      Snd_Mixer_SElem_ID_T = packed record
                             End;
      PSnd_Mixer_SElem_ID_T = ^Snd_Mixer_SElem_ID_T;
{End}
     { Mixer simple element identifier }
      _snd_mixer_selem_id = snd_mixer_selem_id_t;

    Function snd_mixer_selem_channel_name( channel: snd_mixer_selem_channel_id_t ): PChar; cdecl;

    Function snd_mixer_selem_register( mixer: Psnd_mixer_t; options: Psnd_mixer_selem_regopt; Var classp: Psnd_mixer_class_t ): LongInt; cdecl;

    Procedure snd_mixer_selem_get_id( element: Psnd_mixer_elem_t; id: Psnd_mixer_selem_id_t ); cdecl;

    Function snd_mixer_selem_get_name( elem: Psnd_mixer_elem_t ): PChar; cdecl;

    Function snd_mixer_selem_get_index( elem: Psnd_mixer_elem_t ): DWord; cdecl;

    Function snd_mixer_find_selem( mixer: Psnd_mixer_t; id: Psnd_mixer_selem_id_t ): Psnd_mixer_elem_t; cdecl;

    Function snd_mixer_selem_is_active( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_is_playback_mono( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_playback_channel( obj: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t ): LongInt; cdecl;

    Function snd_mixer_selem_is_capture_mono( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_capture_channel( obj: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t ): LongInt; cdecl;

    Function snd_mixer_selem_get_capture_group( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_common_volume( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_playback_volume( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_playback_volume_joined( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_capture_volume( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_capture_volume_joined( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_common_switch( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_playback_switch( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_playback_switch_joined( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_capture_switch( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_capture_switch_joined( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_has_capture_switch_exclusive( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_ask_playback_vol_dB( elem: Psnd_mixer_elem_t; value: Long; Var dBvalue: Long ): LongInt; cdecl;

    Function snd_mixer_selem_ask_capture_vol_dB( elem: Psnd_mixer_elem_t; value: Long; Var dBvalue: Long ): LongInt; cdecl;

    Function snd_mixer_selem_ask_playback_dB_vol( elem: Psnd_mixer_elem_t; dBvalue: Long; dir: LongInt; Var value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_ask_capture_dB_vol( elem: Psnd_mixer_elem_t; dBvalue: Long; dir: LongInt; Var value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_playback_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_capture_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_playback_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_capture_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_get_playback_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_get_capture_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long; dir: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long; dir: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_volume_all( elem: Psnd_mixer_elem_t; value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_volume_all( elem: Psnd_mixer_elem_t; value: Long ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_dB_all( elem: Psnd_mixer_elem_t; value: Long; dir: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_dB_all( elem: Psnd_mixer_elem_t; value: Long; dir: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_switch_all( elem: Psnd_mixer_elem_t; value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_switch_all( elem: Psnd_mixer_elem_t; value: LongInt ): LongInt; cdecl;

    Function snd_mixer_selem_get_playback_volume_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_playback_dB_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt; cdecl;

    Function snd_mixer_selem_set_playback_volume_range( elem: Psnd_mixer_elem_t; min, max: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_capture_volume_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt; cdecl;

    Function snd_mixer_selem_get_capture_dB_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt; cdecl;

    Function snd_mixer_selem_set_capture_volume_range( elem: Psnd_mixer_elem_t; min, max: Long ): LongInt; cdecl;

    Function snd_mixer_selem_is_enumerated( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_is_enum_playback( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_is_enum_capture( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_get_enum_items( elem: Psnd_mixer_elem_t ): LongInt; cdecl;

    Function snd_mixer_selem_get_enum_item_name( elem: Psnd_mixer_elem_t; idx: DWord; maxlen: size_t; str: PChar ): LongInt; cdecl;

    Function snd_mixer_selem_get_enum_item( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var idxp: DWord ): LongInt; cdecl;

    Function snd_mixer_selem_set_enum_item( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; idx: DWord ): LongInt; cdecl;

    Function snd_mixer_selem_id_sizeof: size_t; cdecl;

   (* hideinitializer
    * brief allocate an invalid #snd_mixer_selem_id_t using standard alloca
    * param ptr returned pointer
    *)

    Function snd_mixer_selem_id_alloca( Var ptr: PSnd_Mixer_SElem_ID_T ): LongInt;

    Function snd_mixer_selem_id_malloc( Var ptr: Psnd_mixer_selem_id_t ): LongInt; cdecl;

    Procedure snd_mixer_selem_id_free( obj: Psnd_mixer_selem_id_t ); cdecl;

    Procedure snd_mixer_selem_id_copy( dst, src: Psnd_mixer_selem_id_t ); cdecl;

    Function snd_mixer_selem_id_get_name( obj: Psnd_mixer_selem_id_t ): PChar; cdecl;

    Function snd_mixer_selem_id_get_index( obj: Psnd_mixer_selem_id_t ): DWord; cdecl;

    Procedure snd_mixer_selem_id_set_name( obj: Psnd_mixer_selem_id_t; val: PChar ); cdecl;

    Procedure snd_mixer_selem_id_set_index( obj: Psnd_mixer_selem_id_t; val: DWord ); cdecl;

(***************************************

    seq_event.h

***************************************)

    (*
     * file include/seq_event.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_SEQ_EVENT_H}

    (*
     *  defgroup SeqEvents Sequencer Event Definitions
     *  Sequencer Event Definitions
     *  ingroup Sequencer
     *)

    Type
     { Sequencer event data type }
      snd_seq_event_type_t = Byte;
      PSnd_Seq_Event_Type_T = ^Snd_Seq_Event_Type_T;
     { Sequencer event type }
      snd_seq_event_type = LongInt;
    Const
      SND_SEQ_EVENT_SYSTEM = 0;             { system status; event data type = #snd_seq_result_t }
      SND_SEQ_EVENT_RESULT = 1;             { returned result status; event data type = #snd_seq_result_t }
      SND_SEQ_EVENT_NOTE = 5;               { note on and off with duration; event data type = #snd_seq_ev_note_t }
      SND_SEQ_EVENT_NOTEON = 6;             { note on; event data type = #snd_seq_ev_note_t }
      SND_SEQ_EVENT_NOTEOFF = 7;            { note off; event data type = #snd_seq_ev_note_t }
      SND_SEQ_EVENT_KEYPRESS = 8;           { key pressure change (aftertouch); event data type = #snd_seq_ev_note_t }
      SND_SEQ_EVENT_CONTROLLER = 10;        { controller; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_PGMCHANGE = 11;         { program change; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_CHANPRESS = 12;         { channel pressure; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_PITCHBEND = 13;         { pitchwheel; event data type = #snd_seq_ev_ctrl_t; data is from -8192 to 8191) }
      SND_SEQ_EVENT_CONTROL14 = 14;         { 14 bit controller value; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_NONREGPARAM = 15;       { 14 bit NRPN;  event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_REGPARAM = 16;          { 14 bit RPN; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_SONGPOS = 20;           { SPP with LSB and MSB values; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_SONGSEL = 21;           { Song Select with song ID number; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_QFRAME = 22;            { midi time code quarter frame; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_TIMESIGN = 23;          { SMF Time Signature event; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_KEYSIGN = 24;           { SMF Key Signature event; event data type = #snd_seq_ev_ctrl_t }
      SND_SEQ_EVENT_START = 30;             { MIDI Real Time Start message; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_CONTINUE = 31;          { MIDI Real Time Continue message; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_STOP = 32;              { MIDI Real Time Stop message; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_SETPOS_TICK = 33;       { Set tick queue position; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_SETPOS_TIME = 34;       { Set real-time queue position; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_TEMPO = 35;             { (SMF) Tempo event; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_CLOCK = 36;             { MIDI Real Time Clock message; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_TICK = 37;              { MIDI Real Time Tick message; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_QUEUE_SKEW = 38;        { Queue timer skew; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_SYNC_POS = 39;          { Sync position changed; event data type = #snd_seq_ev_queue_control_t }
      SND_SEQ_EVENT_TUNE_REQUEST = 40;      { Tune request; event data type = none }
      SND_SEQ_EVENT_RESET = 41;             { Reset to power-on state; event data type = none }
      SND_SEQ_EVENT_SENSING = 42;           { Active sensing event; event data type = none }
      SND_SEQ_EVENT_ECHO = 50;              { Echo-back event; event data type = any type }
      SND_SEQ_EVENT_OSS = 51;               { OSS emulation raw event; event data type = any type }
      SND_SEQ_EVENT_CLIENT_START = 60;      { New client has connected; event data type = #snd_seq_addr_t }
      SND_SEQ_EVENT_CLIENT_EXIT = 61;       { Client has left the system; event data type = #snd_seq_addr_t }
      SND_SEQ_EVENT_CLIENT_CHANGE = 62;     { Client status/info has changed; event data type = #snd_seq_addr_t }
      SND_SEQ_EVENT_PORT_START = 63;        { New port was created; event data type = #snd_seq_addr_t }
      SND_SEQ_EVENT_PORT_EXIT = 64;         { Port was deleted from system; event data type = #snd_seq_addr_t }
      SND_SEQ_EVENT_PORT_CHANGE = 65;       { Port status/info has changed; event data type = #snd_seq_addr_t }
      SND_SEQ_EVENT_PORT_SUBSCRIBED = 66;   { Ports connected; event data type = #snd_seq_connect_t }
      SND_SEQ_EVENT_PORT_UNSUBSCRIBED = 67; { Ports disconnected; event data type = #snd_seq_connect_t }
      SND_SEQ_EVENT_USR0 = 90;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR1 = 91;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR2 = 92;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR3 = 93;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR4 = 94;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR5 = 95;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR6 = 96;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR7 = 97;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR8 = 98;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_USR9 = 99;              { user-defined event; event data type = any (fixed size) }
      SND_SEQ_EVENT_SYSEX = 130;            { system exclusive data (variable length);  event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_BOUNCE = 131;           { error event;  event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_USR_VAR0 = 135;         { reserved for user apps; event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_USR_VAR1 = 136;         { reserved for user apps; event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_USR_VAR2 = 137;         { reserved for user apps; event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_USR_VAR3 = 138;         { reserved for user apps; event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_USR_VAR4 = 139;         { reserved for user apps; event data type = #snd_seq_ev_ext_t }
      SND_SEQ_EVENT_NONE = 255;             { NOP; ignored in any case }

    Type
     { Sequencer event address }
      snd_seq_addr = packed record
                       client,     { Client id }
                       port: Byte; { Port id }
                     End;
      snd_seq_addr_t = snd_seq_addr;
      PSnd_Seq_Addr_T = ^Snd_Seq_Addr_T;
     { Connection (subscription) between ports }
      snd_seq_connect = packed record
                          sender,               { sender address }
                          dest: snd_seq_addr_t; { destination address }
                        End;
      snd_seq_connect_t = snd_seq_connect;
     { Real-time data record }
      snd_seq_real_time = packed record
                            tv_sec,         { seconds }
                            tv_nsec: DWord; { nanoseconds }
                          End;
      snd_seq_real_time_t = snd_seq_real_time;
      PSnd_Seq_Real_Time_T = ^Snd_Seq_Real_Time_T;
     { (MIDI) Tick-time data record }
      snd_seq_tick_time_t = DWord;
     { unioned time stamp }
      snd_seq_timestamp = packed record
                            case LongInt of
                              0: ( tick: snd_seq_tick_time_t ); { tick-time }
                              1: ( time: snd_seq_real_time_t ); { real-time }
                          End;
      snd_seq_timestamp_t = snd_seq_timestamp;
      PSnd_Seq_TimeStamp_T = ^Snd_Seq_TimeStamp_T;

    (*
     * Event mode flags
     *
     * NOTE: only 8 bits available!
     *)

    Const
      SND_SEQ_TIME_STAMP_TICK = 0 shl 0; { timestamp in clock ticks }
      SND_SEQ_TIME_STAMP_REAL = 1 shl 0; { timestamp in real time }
      SND_SEQ_TIME_STAMP_MASK = 1 shl 0; { mask for timestamp bits }

      SND_SEQ_TIME_MODE_ABS = 0 shl 1;  { absolute timestamp }
      SND_SEQ_TIME_MODE_REL = 1 shl 1;  { relative to current time }
      SND_SEQ_TIME_MODE_MASK = 1 shl 1; { mask for time mode bits }


      SND_SEQ_EVENT_LENGTH_FIXED = 0 shl 2;    { fixed event size }
      SND_SEQ_EVENT_LENGTH_VARIABLE = 1 shl 2; { variable event size }
      SND_SEQ_EVENT_LENGTH_VARUSR = 2 shl 2;   { variable event size - user memory space }
      SND_SEQ_EVENT_LENGTH_MASK = 3 shl 2;     { mask for event length bits }

      SND_SEQ_PRIORITY_NORMAL = 0 shl 4; { normal priority }
      SND_SEQ_PRIORITY_HIGH = 1 shl 4;   { event should be processed before others }
      SND_SEQ_PRIORITY_MASK = 1 shl 4;   { mask for priority bits }

    Type
     { Note event }
      snd_seq_ev_note = packed record
                          channel,            { channel number }
                          note,               { note }
                          velocity,           { velocity }
                          off_velocity: Byte; { note-off velocity; only for #SND_SEQ_EVENT_NOTE }
                          duration: DWord;    { duration until note-off; only for #SND_SEQ_EVENT_NOTE }
                        End;
      snd_seq_ev_note_t = snd_seq_ev_note;

     { Controller event }
      snd_seq_ev_ctrl = packed record
                          channel: Byte;                          { channel number }
                          unused: packed array[ 0 .. 2 ] of Byte; { reserved }
                          param: DWord;                           { control parameter }
                          value: LongInt;                         { control value }
                        End;
      snd_seq_ev_ctrl_t = snd_seq_ev_ctrl;

     { generic set of bytes (12x8 bit) }
      snd_seq_ev_raw8 = packed record
                          d: packed array[ 0 .. 11 ] of Byte; { 8 bit value }
                        End;
      snd_seq_ev_raw8_t = snd_seq_ev_raw8;

     { generic set of integers (3x32 bit) }
      snd_seq_ev_raw32 = packed record
                           d: packed array[ 0 .. 2 ] of DWord; { 32 bit value }
                         End;
      snd_seq_ev_raw32_t = snd_seq_ev_raw32;

     { external stored data }
      Snd_Seq_Ev_Ext = packed record
                         Len: DWord;   { length of data }
                         Ptr: Pointer; { pointer to data (note: can be 64-bit) }
                       End;

     { external stored data }
      snd_seq_ev_ext_t = snd_seq_ev_ext;


     {$ifdef DOC_HIDDEN}
     { redefine typedef for stupid doxygen }
      snd_seq_ev_ext_t = snd_seq_ev_ext;
     {$endif}

     { Result events }
      snd_seq_result = packed record
                         event,           { processed event type }
                         result: LongInt; { status }
                       End;
      snd_seq_result_t = snd_seq_result;

     { Queue skew values }
      snd_seq_queue_skew = packed record
                             value,       { skew value }
                             base: DWord; { skew base }
                           End;
      snd_seq_queue_skew_t = snd_seq_queue_skew;

     { queue timer control }
      snd_seq_ev_queue_control = packed record
                                   queue: Byte;                            { affected queue }
                                   unused: packed array[ 0 .. 2 ] of Byte; { reserved }
                                   param: packed record                    { data value union }
                                           case LongInt of
                                            0: ( value: LongInt );                       { affected value (e.g. tempo) }
                                            1: ( time: snd_seq_timestamp_t );            { time }
                                            2: ( position: DWord );                      { sync position }
                                            3: ( skew: snd_seq_queue_skew_t );           { queue skew }
                                            4: ( d32: packed array[ 0 .. 1 ] of DWord ); { any data }
                                            5: ( d8: packed array[ 0 .. 7 ] of Byte );   { any data }
                                          End;
                                 End;
      snd_seq_ev_queue_control_t = snd_seq_ev_queue_control;

     { Sequencer event }
      snd_seq_event = packed record
                        _type: snd_seq_event_type_t; { event type }
                        flags,                       { event flags }
                        tag,                         { tag }
                        queue: Byte;                 { schedule queue }
                        time: snd_seq_timestamp_t;   { schedule time }
                        source,                      { source address }
                        dest: snd_seq_addr_t;        { destination address }
                        data: packed record          { event data... }
                                case LongInt of
                                  0: ( note: snd_seq_ev_note_t );           { note information }
                                  1: ( control: snd_seq_ev_ctrl_t );        { MIDI control information }
                                  2: ( raw8: snd_seq_ev_raw8_t );           { raw8 data }
                                  3: ( raw32: snd_seq_ev_raw32_t );         { raw32 data }
                                  4: ( ext: snd_seq_ev_ext_t );             { external data }
                                  5: ( queue: snd_seq_ev_queue_control_t ); { queue control }
                                  6: ( time: snd_seq_timestamp_t );         { timestamp }
                                  7: ( addr: snd_seq_addr_t );              { address }
                                  8: ( connect: snd_seq_connect_t );        { connect information }
                                  9: ( result: snd_seq_result_t );          { operation result code }
                                End;
                      End;
      snd_seq_event_t = snd_seq_event;
      PSnd_Seq_Event_T = ^Snd_Seq_Event_T;

(**************************************

    seq.h

**************************************)

    (*
     * file include/seq.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *)

{$define __ALSA_SEQ_H}

    (*
     *  defgroup Sequencer MIDI Sequencer
     *  MIDI Sequencer Interface.
     *  See \ref seq page for more details.
     *
     *)

    Const
{Undefined}
      _dlsym_seq_001 = 1;
{End}
     { dlsym version for interface entry callback }
      SND_SEQ_DLSYM_VERSION = _dlsym_seq_001;
    Type
{Undefined}
      Snd_Seq_T = packed record
                  End;
      PSnd_Seq_T = ^Snd_Seq_T;
{End}
     { Sequencer handle }
      _snd_seq = snd_seq_t;

    (*
     * sequencer opening stream types
     *)

    Const
      SND_SEQ_OPEN_OUTPUT = 1;                                         { open for output (write) }
      SND_SEQ_OPEN_INPUT = 2;                                          { open for input (read) }
      SND_SEQ_OPEN_DUPLEX = SND_SEQ_OPEN_OUTPUT or SND_SEQ_OPEN_INPUT; { open for both input and output (read/write) }

   (*
    * sequencer opening mode
    *)

      SND_SEQ_NONBLOCK = $0001; { non-blocking mode (flag to open mode) }

    Type
     { sequencer handle type }
      snd_seq_type_t = packed record
                       End;
    Const
      Snd_Seq_Type_HW = 0;   { hardware }
      Snd_Seq_Type_ShM = 1;  { shared memory (NYI) }
      Snd_Seq_Type_INet = 2; { network (NYI) }

     { special client (port) ids }
      SND_SEQ_ADDRESS_UNKNOWN = 253;     { unknown source }
      SND_SEQ_ADDRESS_SUBSCRIBERS = 254; { send event to all subscribed ports }
      SND_SEQ_ADDRESS_BROADCAST = 255;   { send event to all queues/clients/ports/channels }

     { known client numbers }
      SND_SEQ_CLIENT_SYSTEM = 0; { system client }

    Function snd_seq_open( Var handle: Psnd_seq_t; _name: PChar; streams, mode: LongInt ): LongInt; cdecl;

    Function snd_seq_open_lconf( Var handle: Psnd_seq_t; _name: PChar; streams, mode: LongInt; lconf: Psnd_config_t ): LongInt; cdecl;

    Function snd_seq_name( seq: Psnd_seq_t ): PChar; cdecl;

    Function snd_seq_type( seq: Psnd_seq_t ): snd_seq_type_t; cdecl;

    Function snd_seq_close( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_poll_descriptors_count( handle: Psnd_seq_t; events: SmallInt ): LongInt; cdecl;

    Function snd_seq_poll_descriptors( handle: Psnd_seq_t; pfds: Ppollfd; space: DWord; events: SmallInt ): LongInt; cdecl;

    Function snd_seq_poll_descriptors_revents( seq: Psnd_seq_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt; cdecl;

    Function _snd_seq_nonblock( handle: Psnd_seq_t; nonblock: LongInt ): LongInt; cdecl;

    Function snd_seq_client_id( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_get_output_buffer_size( handle: Psnd_seq_t ): size_t; cdecl;

    Function snd_seq_get_input_buffer_size( handle: Psnd_seq_t ): size_t; cdecl;

    Function snd_seq_set_output_buffer_size( handle: Psnd_seq_t; size: size_t ): LongInt; cdecl;

    Function snd_seq_set_input_buffer_size( handle: Psnd_seq_t; size: size_t ): LongInt; cdecl;

    Type
{Undefined}
      Snd_Seq_System_Info_T = packed record
                              End;
      PSnd_Seq_System_Info_T = ^Snd_Seq_System_Info_T;
{End}
     { system information container }
      _snd_seq_system_info = snd_seq_system_info_t;

    Function snd_seq_system_info_sizeof: size_t; cdecl;

   (*
    * allocate a #snd_seq_system_info_t container on stack
    *)

    Function snd_seq_system_info_alloca( Var ptr: PSnd_Seq_System_Info_T ): LongInt;

    Function snd_seq_system_info_malloc( Var ptr: Psnd_seq_system_info_t ): LongInt; cdecl;

    Procedure snd_seq_system_info_free( ptr: Psnd_seq_system_info_t ); cdecl;

    Procedure snd_seq_system_info_copy( dst, src: Psnd_seq_system_info_t ); cdecl;

    Function snd_seq_system_info_get_queues( info: Psnd_seq_system_info_t ): LongInt; cdecl;

    Function snd_seq_system_info_get_clients( info: Psnd_seq_system_info_t ): LongInt; cdecl;

    Function snd_seq_system_info_get_ports( info: Psnd_seq_system_info_t ): LongInt; cdecl;

    Function snd_seq_system_info_get_channels( info: Psnd_seq_system_info_t ): LongInt; cdecl;

    Function snd_seq_system_info_get_cur_clients( info: Psnd_seq_system_info_t ): LongInt; cdecl;

    Function snd_seq_system_info_get_cur_queues( info: Psnd_seq_system_info_t ): LongInt; cdecl;

    Function snd_seq_system_info( handle: Psnd_seq_t; info: Psnd_seq_system_info_t ): LongInt; cdecl;

    (*
     *  defgroup SeqClient Sequencer Client Interface
     *  Sequencer Client Interface
     *  ingroup Sequencer
     *
     *)

    Type
{Undefined}
      Snd_Seq_Client_Info_T = packed record
                              End;
      PSnd_Seq_Client_Info_T = ^Snd_Seq_Client_Info_T;
{End}
     { client information container }
      _snd_seq_client_info = snd_seq_client_info_t;
     { client types }
      snd_seq_client_type = LongInt;
      snd_seq_client_type_t = snd_seq_client_type;
    Const
      SND_SEQ_USER_CLIENT = 1;   { user client }
      SND_SEQ_KERNEL_CLIENT = 2; { kernel client }

    Function snd_seq_client_info_sizeof: size_t; cdecl;

   { allocate a #snd_seq_client_info_t container on stack }

    Function snd_seq_client_info_alloca( Var ptr: PSnd_Seq_Client_Info_T ): LongInt;

    Function snd_seq_client_info_malloc( Var ptr: Psnd_seq_client_info_t ): LongInt; cdecl;

    Procedure snd_seq_client_info_free( ptr: Psnd_seq_client_info_t ); cdecl;

    Procedure snd_seq_client_info_copy( dst: Psnd_seq_client_info_t; src: Psnd_seq_client_info_t ); cdecl;

    Function snd_seq_client_info_get_client( info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_client_info_get_type( info: Psnd_seq_client_info_t ): snd_seq_client_type_t; cdecl;

    Function snd_seq_client_info_get_name( info: Psnd_seq_client_info_t ): PChar; cdecl;

    Function snd_seq_client_info_get_broadcast_filter( info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_client_info_get_error_bounce( info: Psnd_seq_client_info_t ): LongInt; cdecl;

{$IfDef New}

    Function snd_seq_client_info_get_card( info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_client_info_get_pid( info: Psnd_seq_client_info_t ): LongInt; cdecl;

{$EndIf}

    Function snd_seq_client_info_get_event_filter( info: Psnd_seq_client_info_t ): Pbyte; cdecl;

    Function snd_seq_client_info_get_num_ports( info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_client_info_get_event_lost( info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Procedure snd_seq_client_info_set_client( info: Psnd_seq_client_info_t; client: LongInt ); cdecl;

    Procedure snd_seq_client_info_set_name( info: Psnd_seq_client_info_t; _name: PChar ); cdecl;

    Procedure snd_seq_client_info_set_broadcast_filter( info: Psnd_seq_client_info_t; val: LongInt ); cdecl;

    Procedure snd_seq_client_info_set_error_bounce( info: Psnd_seq_client_info_t; val: LongInt ); cdecl;

    Procedure snd_seq_client_info_set_event_filter( info: Psnd_seq_client_info_t; Var filter: Byte ); cdecl;

    Procedure snd_seq_client_info_event_filter_clear( info: Psnd_seq_client_info_t ); cdecl;

    Procedure snd_seq_client_info_event_filter_add( info: Psnd_seq_client_info_t; event_type: LongInt ); cdecl;

    Procedure snd_seq_client_info_event_filter_del( info: Psnd_seq_client_info_t; event_type: LongInt );cdecl;

    Function snd_seq_client_info_event_filter_check( info: Psnd_seq_client_info_t; event_type: LongInt ): LongInt; cdecl;

    Function snd_seq_get_client_info( handle: Psnd_seq_t; info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_get_any_client_info( handle: Psnd_seq_t; client: LongInt; info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_set_client_info( handle: Psnd_seq_t; info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Function snd_seq_query_next_client( handle: Psnd_seq_t; info: Psnd_seq_client_info_t ): LongInt; cdecl;

    Type
{Undefined}
      Snd_Seq_Client_Pool_T = packed record
                              End;
      PSnd_Seq_Client_Pool_T = ^Snd_Seq_Client_Pool_T;
{End}
     { client pool information container }
      _snd_seq_client_pool = snd_seq_client_pool_t;

    Function snd_seq_client_pool_sizeof: size_t; cdecl;

   { allocate a #snd_seq_client_pool_t container on stack }

    Function snd_seq_client_pool_alloca( Var ptr: PSnd_Seq_Client_Pool_T ): LongInt;

    Function snd_seq_client_pool_malloc( Var ptr: Psnd_seq_client_pool_t ): LongInt; cdecl;

    Procedure snd_seq_client_pool_free( ptr: Psnd_seq_client_pool_t ); cdecl;

    Procedure snd_seq_client_pool_copy( dst, src: Psnd_seq_client_pool_t ); cdecl;

    Function snd_seq_client_pool_get_client( info: Psnd_seq_client_pool_t ): LongInt; cdecl;

    Function snd_seq_client_pool_get_output_pool( info: Psnd_seq_client_pool_t ): size_t; cdecl;

    Function snd_seq_client_pool_get_input_pool( info: Psnd_seq_client_pool_t ): size_t; cdecl;

    Function snd_seq_client_pool_get_output_room( info: Psnd_seq_client_pool_t ): size_t; cdecl;

    Function snd_seq_client_pool_get_output_free( info: Psnd_seq_client_pool_t ): size_t; cdecl;

    Function snd_seq_client_pool_get_input_free( info: Psnd_seq_client_pool_t ): size_t; cdecl;

    Procedure snd_seq_client_pool_set_output_pool( info: Psnd_seq_client_pool_t; size: size_t ); cdecl;

    Procedure snd_seq_client_pool_set_input_pool( info: Psnd_seq_client_pool_t; size: size_t ); cdecl;

    Procedure snd_seq_client_pool_set_output_room( info: Psnd_seq_client_pool_t; size: size_t ); cdecl;

    Function snd_seq_get_client_pool( handle: Psnd_seq_t; info: Psnd_seq_client_pool_t ): LongInt; cdecl;

    Function snd_seq_set_client_pool( handle: Psnd_seq_t; info: Psnd_seq_client_pool_t ): LongInt; cdecl;

    (*
     *  defgroup SeqPort Sequencer Port Interface
     *  Sequencer Port Interface
     *  ingroup Sequencer
     *
     *)

    Type
{Undefined}
      Snd_Seq_Port_Info_T = packed record
                            End;
      PSnd_Seq_Port_Info_T = ^Snd_Seq_Port_Info_T;
{End}
     { port information container }
      _snd_seq_port_info = snd_seq_port_info_t;

   { known port numbers }
    Const
      SND_SEQ_PORT_SYSTEM_TIMER = 0;    { system timer port }
      SND_SEQ_PORT_SYSTEM_ANNOUNCE = 1; { system announce port }

     { port capabilities (32 bits) }
      SND_SEQ_PORT_CAP_READ = 1 shl 0;       { readable from this port }
      SND_SEQ_PORT_CAP_WRITE = 1 shl 1;      { writable to this port }

      SND_SEQ_PORT_CAP_SYNC_READ = 1 shl 2;  { allow read subscriptions }
      SND_SEQ_PORT_CAP_SYNC_WRITE = 1 shl 3; { allow write subscriptions }

      SND_SEQ_PORT_CAP_DUPLEX = 1 shl 4;     { allow read/write duplex }

      SND_SEQ_PORT_CAP_SUBS_READ = 1 shl 5;  { allow read subscription }
      SND_SEQ_PORT_CAP_SUBS_WRITE = 1 shl 6; { allow write subscription }
      SND_SEQ_PORT_CAP_NO_EXPORT = 1 shl 7;  { routing not allowed }

     { port type }

      SND_SEQ_PORT_TYPE_SPECIFIC = 1 shl 0;       { Messages sent from/to this port have device-specific semantics. }
      SND_SEQ_PORT_TYPE_MIDI_GENERIC = 1 shl 1;   { This port understands MIDI messages. }
      SND_SEQ_PORT_TYPE_MIDI_GM = 1 shl 2;        { This port is compatible with the General MIDI specification. }
      SND_SEQ_PORT_TYPE_MIDI_GS = 1 shl 3;        { This port is compatible with the Roland GS standard. }
      SND_SEQ_PORT_TYPE_MIDI_XG = 1 shl 4;        { This port is compatible with the Yamaha XG specification. }
      SND_SEQ_PORT_TYPE_MIDI_MT32 = 1 shl 5;      { This port is compatible with the Roland MT-32. }
      SND_SEQ_PORT_TYPE_MIDI_GM2 = 1 shl 6;       { This port is compatible with the General MIDI 2 specification. }
      SND_SEQ_PORT_TYPE_SYNTH = 1 shl 10;         { This port understands SND_SEQ_EVENT_SAMPLE_xxx messages (these are not MIDI messages). }
      SND_SEQ_PORT_TYPE_DIRECT_SAMPLE = 1 shl 11; { Instruments can be downloaded to this port (with SND_SEQ_EVENT_INSTR_xxx messages sent directly). }
      SND_SEQ_PORT_TYPE_SAMPLE = 1 shl 12;        { Instruments can be downloaded to this port    (with SND_SEQ_EVENT_INSTR_xxx messages sent directly or through a queue). }
      SND_SEQ_PORT_TYPE_HARDWARE = 1 shl 16;      { This port is implemented in hardware. }
      SND_SEQ_PORT_TYPE_SOFTWARE = 1 shl 17;      { This port is implemented in software. }
      SND_SEQ_PORT_TYPE_SYNTHESIZER = 1 shl 18;   { Messages sent to this port will generate sounds. }
      SND_SEQ_PORT_TYPE_PORT = 1 shl 19;          { This port may connect to other devices (whose characteristics are not known). }
      SND_SEQ_PORT_TYPE_APPLICATION = 1 shl 20;   { This port belongs to an application, such as a sequencer or editor. }

    Function snd_seq_port_info_sizeof: size_t; cdecl;

   { allocate a #snd_seq_port_info_t container on stack }
    Function snd_seq_port_info_alloca( Var ptr: PSnd_Seq_Port_Info_T ): LongInt;

    Function snd_seq_port_info_malloc( Var ptr: Psnd_seq_port_info_t ): LongInt; cdecl;

    Procedure snd_seq_port_info_free( ptr: Psnd_seq_port_info_t ); cdecl;

    Procedure snd_seq_port_info_copy( dst, src: Psnd_seq_port_info_t ); cdecl;

    Function snd_seq_port_info_get_client( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_port( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_addr( info: Psnd_seq_port_info_t ): Psnd_seq_addr_t; cdecl;

    Function snd_seq_port_info_get_name( info: Psnd_seq_port_info_t ): PChar; cdecl;

    Function snd_seq_port_info_get_capability( info: Psnd_seq_port_info_t ): DWord; cdecl;

    Function snd_seq_port_info_get_type( info: Psnd_seq_port_info_t ): DWord; cdecl;

    Function snd_seq_port_info_get_midi_channels( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_midi_voices( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_synth_voices( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_read_use( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_write_use( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_port_specified( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_timestamping( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_timestamp_real( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_port_info_get_timestamp_queue( info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Procedure snd_seq_port_info_set_client( info: Psnd_seq_port_info_t; client: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_port( info: Psnd_seq_port_info_t; port: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_addr( info:Psnd_seq_port_info_t; addr: Psnd_seq_addr_t ); cdecl;

    Procedure snd_seq_port_info_set_name( info: Psnd_seq_port_info_t; _name: PChar ); cdecl;

    Procedure snd_seq_port_info_set_capability( info: Psnd_seq_port_info_t; capability: DWord ); cdecl;

    Procedure snd_seq_port_info_set_type( info: Psnd_seq_port_info_t; _type: DWord );cdecl;

    Procedure snd_seq_port_info_set_midi_channels( info: Psnd_seq_port_info_t; channels: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_midi_voices( info: Psnd_seq_port_info_t; voices: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_synth_voices( info: Psnd_seq_port_info_t; voices: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_port_specified( info: Psnd_seq_port_info_t; val: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_timestamping( info: Psnd_seq_port_info_t; enable: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_timestamp_real( info: Psnd_seq_port_info_t; realtime: LongInt ); cdecl;

    Procedure snd_seq_port_info_set_timestamp_queue( info: Psnd_seq_port_info_t; queue: LongInt ); cdecl;

    Function snd_seq_create_port( handle: Psnd_seq_t; info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_delete_port( handle: Psnd_seq_t; port: LongInt ): LongInt; cdecl;

    Function snd_seq_get_port_info( handle: Psnd_seq_t; port: LongInt; info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_get_any_port_info( handle: Psnd_seq_t; client, port: LongInt; info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_set_port_info( handle: Psnd_seq_t; port: LongInt; info: Psnd_seq_port_info_t ): LongInt; cdecl;

    Function snd_seq_query_next_port( handle: Psnd_seq_t; info: Psnd_seq_port_info_t ): LongInt; cdecl;

    (*
     *  defgroup SeqSubscribe Sequencer Port Subscription
     *  Sequencer Port Subscription
     *  ingroup Sequencer
     *
     *)

    Type
{Undefined}
      Snd_Seq_Port_Subscribe_T = packed record
                                 End;
      PSnd_Seq_Port_Subscribe_T = ^Snd_Seq_Port_Subscribe_T;
{End}
     { port subscription container }
      _snd_seq_port_subscribe = snd_seq_port_subscribe_t;

    Function snd_seq_port_subscribe_sizeof: size_t; cdecl;

   { allocate a #snd_seq_port_subscribe_t container on stack }

    Function snd_seq_port_subscribe_alloca( Var ptr: PSnd_Seq_Port_Subscribe_T ): LongInt;

    Function snd_seq_port_subscribe_malloc( Var ptr: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Procedure snd_seq_port_subscribe_free( ptr: Psnd_seq_port_subscribe_t ); cdecl;

    Procedure snd_seq_port_subscribe_copy( dst, src: Psnd_seq_port_subscribe_t ); cdecl;

    Function snd_seq_port_subscribe_get_sender( info: Psnd_seq_port_subscribe_t ): Psnd_seq_addr_t; cdecl;

    Function snd_seq_port_subscribe_get_dest( info: Psnd_seq_port_subscribe_t ): Psnd_seq_addr_t; cdecl;

    Function snd_seq_port_subscribe_get_queue( info: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Function snd_seq_port_subscribe_get_exclusive( info: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Function snd_seq_port_subscribe_get_time_update( info: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Function snd_seq_port_subscribe_get_time_real( info: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Procedure snd_seq_port_subscribe_set_sender( info: Psnd_seq_port_subscribe_t; addr: Psnd_seq_addr_t ); cdecl;

    Procedure snd_seq_port_subscribe_set_dest( info: Psnd_seq_port_subscribe_t; addr: Psnd_seq_addr_t ); cdecl;

    Procedure snd_seq_port_subscribe_set_queue( info: Psnd_seq_port_subscribe_t; q: LongInt ); cdecl;

    Procedure snd_seq_port_subscribe_set_exclusive( info: Psnd_seq_port_subscribe_t; val: LongInt ); cdecl;

    Procedure snd_seq_port_subscribe_set_time_update( info: Psnd_seq_port_subscribe_t; val: LongInt ); cdecl;

    Procedure snd_seq_port_subscribe_set_time_real( info: Psnd_seq_port_subscribe_t; val: LongInt ); cdecl;

    Function snd_seq_get_port_subscription( handle: Psnd_seq_t; sub: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Function snd_seq_subscribe_port( handle:Psnd_seq_t; sub: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Function snd_seq_unsubscribe_port( handle: Psnd_seq_t; sub: Psnd_seq_port_subscribe_t ): LongInt; cdecl;

    Type
{Undefined}
      Snd_Seq_Query_Subscribe_T = packed record
                                  End;
      PSnd_Seq_Query_Subscribe_T = ^Snd_Seq_Query_Subscribe_T;
{End}
     { subscription query container }
      _snd_seq_query_subscribe = snd_seq_query_subscribe_t;

     { type of query subscription }
      snd_seq_query_subs_type_t = LongInt;
    Const
      SND_SEQ_QUERY_SUBS_READ = 0;  { query read subscriptions }
      SND_SEQ_QUERY_SUBS_WRITE = 1; { query write subscriptions }

    Function snd_seq_query_subscribe_sizeof: size_t; cdecl;

   { allocate a #snd_seq_query_subscribe_t container on stack }
    Function snd_seq_query_subscribe_alloca( Var ptr: PSnd_Seq_Query_Subscribe_T ): LongInt;

    Function snd_seq_query_subscribe_malloc( Var ptr: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Procedure snd_seq_query_subscribe_free( ptr: Psnd_seq_query_subscribe_t ); cdecl;

    Procedure snd_seq_query_subscribe_copy( dst, src: Psnd_seq_query_subscribe_t ); cdecl;

    Function snd_seq_query_subscribe_get_client( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_port( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_root( info: Psnd_seq_query_subscribe_t ): Psnd_seq_addr_t; cdecl;

    Function snd_seq_query_subscribe_get_type( info: Psnd_seq_query_subscribe_t ): snd_seq_query_subs_type_t; cdecl;

    Function snd_seq_query_subscribe_get_index( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_num_subs( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_addr( info: Psnd_seq_query_subscribe_t ): Psnd_seq_addr_t; cdecl;

    Function snd_seq_query_subscribe_get_queue( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_exclusive( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_time_update( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Function snd_seq_query_subscribe_get_time_real( info: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    Procedure snd_seq_query_subscribe_set_client( info: Psnd_seq_query_subscribe_t; client: LongInt ); cdecl;

    Procedure snd_seq_query_subscribe_set_port( info: Psnd_seq_query_subscribe_t; port: LongInt ); cdecl;

    Procedure snd_seq_query_subscribe_set_root( info: Psnd_seq_query_subscribe_t; addr: Psnd_seq_addr_t ); cdecl;

    Procedure snd_seq_query_subscribe_set_type( info: Psnd_seq_query_subscribe_t; _type: snd_seq_query_subs_type_t ); cdecl;

    Procedure snd_seq_query_subscribe_set_index( info: Psnd_seq_query_subscribe_t; _index: LongInt ); cdecl;

    Function snd_seq_query_port_subscribers( seq: Psnd_seq_t; subs: Psnd_seq_query_subscribe_t ): LongInt; cdecl;

    (*
     *  defgroup SeqQueue Sequencer Queue Interface
     *  Sequencer Queue Interface
     *  ingroup Sequencer
     *
     *)

    Type
{Undefined}
      Snd_Seq_Queue_Info_T = packed record
                             End;
      PSnd_Seq_Queue_Info_T = ^Snd_Seq_Queue_Info_T;
      Snd_Seq_Queue_Status_T = packed record
                               End;
      PSnd_Seq_Queue_Status_T = ^Snd_Seq_Queue_Status_T;
      Snd_Seq_Queue_Tempo_T = packed record
                              End;
      PSnd_Seq_Queue_Tempo_T = ^Snd_Seq_Queue_Tempo_T;
      Snd_Seq_Queue_Timer_T = packed record
                              End;
      PSnd_Seq_Queue_Timer_T = ^Snd_Seq_Queue_Timer_T;
{End}
     { queue information container }
      _snd_seq_queue_info = snd_seq_queue_info_t;
     { queue status container }
      _snd_seq_queue_status = snd_seq_queue_status_t;
     { queue tempo container }
      _snd_seq_queue_tempo = snd_seq_queue_tempo_t;
     { queue timer information container }
      _snd_seq_queue_timer = snd_seq_queue_timer_t;

    Const
     { special queue ids }
      SND_SEQ_QUEUE_DIRECT = 253; { direct dispatch }

    Function snd_seq_queue_info_sizeof: size_t; cdecl;

   { allocate a #snd_seq_queue_info_t container on stack }

    Function snd_seq_queue_info_alloca( Var ptr: PSnd_Seq_Queue_Info_T ): LongInt;

    Function snd_seq_queue_info_malloc( Var ptr: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Procedure snd_seq_queue_info_free( ptr: Psnd_seq_queue_info_t ); cdecl;

    Procedure snd_seq_queue_info_copy( dst, src: Psnd_seq_queue_info_t ); cdecl;

    Function snd_seq_queue_info_get_queue( info: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Function snd_seq_queue_info_get_name( info: Psnd_seq_queue_info_t ): PChar; cdecl;

    Function snd_seq_queue_info_get_owner( info: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Function snd_seq_queue_info_get_locked( info: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Function snd_seq_queue_info_get_flags( info: Psnd_seq_queue_info_t ): DWord; cdecl;

    Procedure snd_seq_queue_info_set_name( info: Psnd_seq_queue_info_t; _name: PChar ); cdecl;

    Procedure snd_seq_queue_info_set_owner( info: Psnd_seq_queue_info_t; owner: LongInt ); cdecl;

    Procedure snd_seq_queue_info_set_locked( info: Psnd_seq_queue_info_t; locked: LongInt ); cdecl;

    Procedure snd_seq_queue_info_set_flags( info: Psnd_seq_queue_info_t; flags: DWord ); cdecl;

    Function snd_seq_create_queue( seq: Psnd_seq_t; info: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Function snd_seq_alloc_named_queue( seq: Psnd_seq_t; _name: PChar ): LongInt; cdecl;

    Function snd_seq_alloc_queue( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_free_queue( handle: Psnd_seq_t; q: LongInt ): LongInt; cdecl;

    Function snd_seq_get_queue_info( seq: Psnd_seq_t; q: LongInt; info: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Function snd_seq_set_queue_info( seq: Psnd_seq_t; q: LongInt; info: Psnd_seq_queue_info_t ): LongInt; cdecl;

    Function snd_seq_query_named_queue( seq: Psnd_seq_t; _name: PChar ): LongInt; cdecl;

    Function snd_seq_get_queue_usage( handle: Psnd_seq_t; q: LongInt ): LongInt; cdecl;

    Function snd_seq_set_queue_usage( handle: Psnd_seq_t; q, used: LongInt ): LongInt; cdecl;

    Function snd_seq_queue_status_sizeof: size_t; cdecl;

   { allocate a #snd_seq_queue_status_t container on stack }
    Function snd_seq_queue_status_alloca( Var ptr: PSnd_Seq_Queue_Status_T ): LongInt;

    Function snd_seq_queue_status_malloc( Var ptr: Psnd_seq_queue_status_t ): LongInt; cdecl;

    Procedure snd_seq_queue_status_free( ptr: Psnd_seq_queue_status_t ); cdecl;

    Procedure snd_seq_queue_status_copy( dst, src: Psnd_seq_queue_status_t ); cdecl;

    Function snd_seq_queue_status_get_queue( info: Psnd_seq_queue_status_t ): LongInt; cdecl;

    Function snd_seq_queue_status_get_events( info: Psnd_seq_queue_status_t ): LongInt; cdecl;

    Function snd_seq_queue_status_get_tick_time( info: Psnd_seq_queue_status_t ): snd_seq_tick_time_t; cdecl;

    Function snd_seq_queue_status_get_real_time( info: Psnd_seq_queue_status_t ): Psnd_seq_real_time_t; cdecl;

    Function snd_seq_queue_status_get_status( info: Psnd_seq_queue_status_t ): DWord; cdecl;

    Function snd_seq_get_queue_status( handle: Psnd_seq_t; q: LongInt; status: Psnd_seq_queue_status_t ): LongInt; cdecl;

    Function snd_seq_queue_tempo_sizeof: size_t; cdecl;

   { allocate a #snd_seq_queue_tempo_t container on stack }

    Function snd_seq_queue_tempo_alloca( Var ptr: PSnd_Seq_Queue_Tempo_T ): LongInt;

    Function snd_seq_queue_tempo_malloc( Var ptr: Psnd_seq_queue_tempo_t ): LongInt; cdecl;

    Procedure snd_seq_queue_tempo_free( ptr: Psnd_seq_queue_tempo_t ); cdecl;

    Procedure snd_seq_queue_tempo_copy( dst, src: Psnd_seq_queue_tempo_t ); cdecl;

    Function snd_seq_queue_tempo_get_queue( info: Psnd_seq_queue_tempo_t ): LongInt; cdecl;

    Function snd_seq_queue_tempo_get_tempo( info: Psnd_seq_queue_tempo_t ): DWord; cdecl;

    Function snd_seq_queue_tempo_get_ppq( info: Psnd_seq_queue_tempo_t ): LongInt; cdecl;

    Function snd_seq_queue_tempo_get_skew( info: Psnd_seq_queue_tempo_t ): DWord; cdecl;

    Function snd_seq_queue_tempo_get_skew_base( info: Psnd_seq_queue_tempo_t ): DWord; cdecl;

    Procedure snd_seq_queue_tempo_set_tempo( info: Psnd_seq_queue_tempo_t; tempo: DWord ); cdecl;

    Procedure snd_seq_queue_tempo_set_ppq( info: Psnd_seq_queue_tempo_t; ppq: LongInt ); cdecl;

    Procedure snd_seq_queue_tempo_set_skew( info: Psnd_seq_queue_tempo_t; skew: DWord ); cdecl;

    Procedure snd_seq_queue_tempo_set_skew_base( info: Psnd_seq_queue_tempo_t; base: DWord ); cdecl;

    Function snd_seq_get_queue_tempo( handle: Psnd_seq_t; q: LongInt; tempo: Psnd_seq_queue_tempo_t ): LongInt; cdecl;

    Function snd_seq_set_queue_tempo( handle: Psnd_seq_t; q: LongInt; tempo: Psnd_seq_queue_tempo_t ): LongInt; cdecl;

    Type
     { sequencer timer sources }
      snd_seq_queue_timer_type_t = LongInt;
    Const
      SND_SEQ_TIMER_ALSA = 0;       { ALSA timer }
      SND_SEQ_TIMER_MIDI_CLOCK = 1; { Midi Clock (CLOCK event) }
      SND_SEQ_TIMER_MIDI_TICK = 2; { Midi Timer Tick (TICK event }

    Function snd_seq_queue_timer_sizeof: size_t; cdecl;

   { allocate a #snd_seq_queue_timer_t container on stack }

    Function snd_seq_queue_timer_alloca( Var ptr: PSnd_Seq_Queue_Timer_T ): LongInt;

    Function snd_seq_queue_timer_malloc( Var ptr: Psnd_seq_queue_timer_t ): LongInt; cdecl;

    Procedure snd_seq_queue_timer_free( ptr: Psnd_seq_queue_timer_t ); cdecl;

    Procedure snd_seq_queue_timer_copy( dst, src: Psnd_seq_queue_timer_t ); cdecl;

    Function snd_seq_queue_timer_get_queue( info: Psnd_seq_queue_timer_t ): LongInt; cdecl;

    Function snd_seq_queue_timer_get_type( info: Psnd_seq_queue_timer_t ): snd_seq_queue_timer_type_t; cdecl;

    Function snd_seq_queue_timer_get_id( info: Psnd_seq_queue_timer_t ): Psnd_timer_id_t; cdecl;

    Function snd_seq_queue_timer_get_resolution( info: Psnd_seq_queue_timer_t ): DWord; cdecl;

    Procedure snd_seq_queue_timer_set_type( info: Psnd_seq_queue_timer_t; _type: snd_seq_queue_timer_type_t ); cdecl;

    Procedure snd_seq_queue_timer_set_id( info: Psnd_seq_queue_timer_t; id: Psnd_timer_id_t ); cdecl;

    Procedure snd_seq_queue_timer_set_resolution( info: Psnd_seq_queue_timer_t; resolution: DWord ); cdecl;

    Function snd_seq_get_queue_timer( handle: Psnd_seq_t; q: LongInt; timer: Psnd_seq_queue_timer_t ): LongInt; cdecl;

    Function snd_seq_set_queue_timer( handle: Psnd_seq_t; q: LongInt; timer: Psnd_seq_queue_timer_t ): LongInt; cdecl;

    (*
     *  defgroup SeqEvent Sequencer Event API
     *  Sequencer Event API
     *  ingroup Sequencer
     *
     *)

    Function snd_seq_free_event( ev: Psnd_seq_event_t ): LongInt; cdecl;

    Function snd_seq_event_length( ev: Psnd_seq_event_t ) :ssize_t; cdecl;

    Function snd_seq_event_output( handle: Psnd_seq_t; ev: Psnd_seq_event_t ): LongInt; cdecl;

    Function snd_seq_event_output_buffer( handle: Psnd_seq_t; ev: Psnd_seq_event_t ): LongInt; cdecl;

    Function snd_seq_event_output_direct( handle: Psnd_seq_t; ev: Psnd_seq_event_t ): LongInt; cdecl;

    Function snd_seq_event_input( handle: Psnd_seq_t; Var ev: Psnd_seq_event_t ): LongInt; cdecl;

    Function snd_seq_event_input_pending( seq: Psnd_seq_t; fetch_sequencer: LongInt ): LongInt; cdecl;

    Function snd_seq_drain_output( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_event_output_pending( seq: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_extract_output( handle: Psnd_seq_t; Var ev: Psnd_seq_event_t ): LongInt; cdecl;

    Function snd_seq_drop_output( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_drop_output_buffer( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_drop_input( handle: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_drop_input_buffer( handle: Psnd_seq_t ): LongInt; cdecl;

    Type
{Undefined}
      Snd_Seq_Remove_Events_T = packed record
                                End;
      PSnd_Seq_Remove_Events_T = ^Snd_Seq_Remove_Events_T;
{End}
     { event removal conditionals }
      _snd_seq_remove_events = snd_seq_remove_events_t;

    Const
     { Remove conditional flags }
      SND_SEQ_REMOVE_INPUT = 1 shl 0;        { Flush input queues }
      SND_SEQ_REMOVE_OUTPUT = 1 shl 1;       { Flush output queues }
      SND_SEQ_REMOVE_DEST = 1 shl 2;         { Restrict by destination q:client:port }
      SND_SEQ_REMOVE_DEST_CHANNEL = 1 shl 3; { Restrict by channel }
      SND_SEQ_REMOVE_TIME_BEFORE = 1 shl 4;  { Restrict to before time }
      SND_SEQ_REMOVE_TIME_AFTER = 1 shl 5;   { Restrict to time or after }
      SND_SEQ_REMOVE_TIME_TICK = 1 shl 6;    { Time is in ticks }
      SND_SEQ_REMOVE_EVENT_TYPE = 1 shl 7;   { Restrict to event type }
      SND_SEQ_REMOVE_IGNORE_OFF = 1 shl 8;   { Do not flush off events }
      SND_SEQ_REMOVE_TAG_MATCH = 1 shl 9;    { Restrict to events with given tag }

    Function snd_seq_remove_events_sizeof: size_t; cdecl;

   { allocate a #snd_seq_remove_events_t container on stack }

    Function snd_seq_remove_events_alloca( Var ptr: PSnd_Seq_Remove_Events_T ): LongInt;

    Function snd_seq_remove_events_malloc( Var ptr: Psnd_seq_remove_events_t ): LongInt; cdecl;

    Procedure snd_seq_remove_events_free( ptr: Psnd_seq_remove_events_t ); cdecl;

    Procedure snd_seq_remove_events_copy( dst, src: Psnd_seq_remove_events_t ); cdecl;

    Function snd_seq_remove_events_get_condition( info: Psnd_seq_remove_events_t ): DWord; cdecl;

    Function snd_seq_remove_events_get_queue( info: Psnd_seq_remove_events_t ): LongInt; cdecl;

    Function snd_seq_remove_events_get_time( info: Psnd_seq_remove_events_t ): Psnd_seq_timestamp_t; cdecl;

    Function snd_seq_remove_events_get_dest( info: Psnd_seq_remove_events_t ): Psnd_seq_addr_t; cdecl;

    Function snd_seq_remove_events_get_channel( info: Psnd_seq_remove_events_t ): LongInt; cdecl;

    Function snd_seq_remove_events_get_event_type( info: Psnd_seq_remove_events_t ): LongInt; cdecl;

    Function snd_seq_remove_events_get_tag( info: Psnd_seq_remove_events_t ): LongInt; cdecl;

    Procedure snd_seq_remove_events_set_condition( info: Psnd_seq_remove_events_t; flags: DWord ); cdecl;

    Procedure snd_seq_remove_events_set_queue( info: Psnd_seq_remove_events_t; queue: LongInt ); cdecl;

    Procedure snd_seq_remove_events_set_time( info: Psnd_seq_remove_events_t; time: Psnd_seq_timestamp_t ); cdecl;

    Procedure snd_seq_remove_events_set_dest( info: Psnd_seq_remove_events_t; addr: Psnd_seq_addr_t ); cdecl;

    Procedure snd_seq_remove_events_set_channel( info: Psnd_seq_remove_events_t; channel: LongInt ); cdecl;

    Procedure snd_seq_remove_events_set_event_type( info: Psnd_seq_remove_events_t; _type: LongInt ); cdecl;

    Procedure snd_seq_remove_events_set_tag( info: Psnd_seq_remove_events_t; tag: LongInt ); cdecl;

    Function snd_seq_remove_events( handle: Psnd_seq_t; info: Psnd_seq_remove_events_t ): LongInt; cdecl;

    (*
     *  defgroup SeqMisc Sequencer Miscellaneous
     *  Sequencer Miscellaneous
     *  ingroup Sequencer
     *
     *)

    Procedure snd_seq_set_bit( nr: LongInt; _array: Pointer ); cdecl;

    Procedure snd_seq_unset_bit( nr: LongInt; _array: Pointer ); cdecl;

    Function snd_seq_change_bit( nr: LongInt; _array: Pointer ): LongInt; cdecl;

    Function snd_seq_get_bit( nr: LongInt; _array: Pointer ): LongInt; cdecl;

    (*
     *  defgroup SeqEvType Sequencer Event Type Checks
     *  Sequencer Event Type Checks
     *  ingroup Sequencer
     *)

    Const
     { event type macros }
      SND_SEQ_EVFLG_RESULT = 0;
      SND_SEQ_EVFLG_NOTE = 1;
      SND_SEQ_EVFLG_CONTROL = 2;
      SND_SEQ_EVFLG_QUEUE = 3;
      SND_SEQ_EVFLG_SYSTEM = 4;
      SND_SEQ_EVFLG_MESSAGE = 5;
      SND_SEQ_EVFLG_CONNECTION = 6;
      SND_SEQ_EVFLG_SAMPLE = 7;
      SND_SEQ_EVFLG_USERS = 8;
      SND_SEQ_EVFLG_INSTR = 9;
      SND_SEQ_EVFLG_QUOTE = 10;
      SND_SEQ_EVFLG_NONE = 11;
      SND_SEQ_EVFLG_RAW = 12;
      SND_SEQ_EVFLG_FIXED = 13;
      SND_SEQ_EVFLG_VARIABLE = 14;
      SND_SEQ_EVFLG_VARUSR = 15;

      SND_SEQ_EVFLG_NOTE_ONEARG = 0;
      SND_SEQ_EVFLG_NOTE_TWOARG = 1;

      SND_SEQ_EVFLG_QUEUE_NOARG = 0;
      SND_SEQ_EVFLG_QUEUE_TICK = 1;
      SND_SEQ_EVFLG_QUEUE_TIME = 2;
      SND_SEQ_EVFLG_QUEUE_VALUE = 3;

    (*
     * Exported event type table
     *
     * This table is referred by snd_seq_ev_is_xxx.
     *)

{$IfDef Translated}

    Var
      snd_seq_event_types: ^DWord; external;

{$EndIf}

    Function _SND_SEQ_TYPE( x: LongInt ): LongInt;                               { master type - 24bit }

    Function _SND_SEQ_TYPE_OPT( x: LongInt ): LongInt;                           { optional type - 8bit }

    Function snd_seq_type_check( Var Ev: Snd_Seq_Event_T; x: LongInt ): LongInt; { check the event type }

    Function snd_seq_ev_is_result_type( Var ev: Snd_Seq_Event_T ): LongInt;      { event type check: result events }

    Function snd_seq_ev_is_note_type( Var ev: Snd_Seq_Event_T ): LongInt;        { event type check: note events }

    Function snd_seq_ev_is_control_type( Var ev: Snd_Seq_Event_T ): LongInt;     { event type check: control events }

    Function snd_seq_ev_is_channel_type( Var ev: Snd_Seq_Event_T ): LongInt;     { event type check: channel specific events }

    Function snd_seq_ev_is_queue_type( Var ev: Snd_Seq_Event_T ): LongInt;       { event type check: queue control events }

    Function snd_seq_ev_is_message_type( Var ev: Snd_Seq_Event_T ): LongInt;     { event type check: system status messages }

    Function snd_seq_ev_is_subscribe_type( Var ev: Snd_Seq_Event_T ): LongInt;   { event type check: system status messages }

    Function snd_seq_ev_is_sample_type( Var ev: Snd_Seq_Event_T ): LongInt;      { event type check: sample messages }

    Function snd_seq_ev_is_user_type( Var ev: Snd_Seq_Event_T ): LongInt;        { event type check: user-defined messages }

    Function snd_seq_ev_is_instr_type( Var ev: Snd_Seq_Event_T ): LongInt;       { event type check: instrument layer events }

    Function snd_seq_ev_is_fixed_type( Var ev: Snd_Seq_Event_T ): LongInt;       { event type check: fixed length events }

    Function snd_seq_ev_is_variable_type( Var ev: Snd_Seq_Event_T ): LongInt;    { event type check: variable length events }

    Function snd_seq_ev_is_varusr_type( Var ev: Snd_Seq_Event_T ): LongInt;      { event type check: user pointer events }

    Function snd_seq_ev_is_reserved( Var ev: Snd_Seq_Event_T ): LongInt;         { event type check: reserved for kernel }

    (*
     * macros to check event flags
     *)

    Function snd_seq_ev_is_prior( Var ev: Snd_Seq_Event_T ): Boolean;       { prior events }

    Function snd_seq_ev_length_type( Var ev: Snd_Seq_Event_T ): LongInt;    { get the data length type }

    Function snd_seq_ev_is_fixed( Var ev: Snd_Seq_Event_T ): Boolean;       { fixed length events }

    Function snd_seq_ev_is_variable( Var ev: Snd_Seq_Event_T ): Boolean;    { variable length events }

    Function snd_seq_ev_is_varusr( Var ev: Snd_Seq_Event_T ): Boolean;      { variable length on user-space }

    Function snd_seq_ev_timestamp_type( Var ev: Snd_Seq_Event_T ): LongInt; { time-stamp type }

    Function snd_seq_ev_is_tick( Var ev: Snd_Seq_Event_T ): Boolean;        { event is in tick time }

    Function snd_seq_ev_is_real( Var ev: Snd_Seq_Event_T ): Boolean;        { event is in real-time }

    Function snd_seq_ev_timemode_type( Var ev: Snd_Seq_Event_T ): LongInt;  { time-mode type }

    Function snd_seq_ev_is_abstime( Var ev: Snd_Seq_Event_T ): Boolean;     { scheduled in absolute time }

    Function snd_seq_ev_is_reltime( Var ev: Snd_Seq_Event_T ): Boolean;     { scheduled in relative time }

    Function snd_seq_ev_is_direct( Var ev: Snd_Seq_Event_T ): Boolean;      { direct dispatched events }

(**************************************

    seqmid.h

**************************************)

    (*
     * file include/seqmid.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_SEQMID_H}

    (*
     *  defgroup SeqMiddle Sequencer Middle Level Interface
     *  Sequencer Middle Level Interface
     *  ingroup Sequencer
     *
     *)

    (*
     * brief initialize event record
     * param ev event record pointer
     *
     * This macro clears the given event record pointer to the default status.
     *)

    Procedure snd_seq_ev_clear( Var Ev: Snd_Seq_Event_T );

    (*
     * brief set the tag for given event
     * param ev event record
     * param t event tag
     *
     * This macro sets the tag to the given event record.
     *)

    Procedure snd_seq_ev_set_tag( Var Ev: Snd_Seq_Event_T; t: LongInt );

    (*
     * brief set the explicit destination
     * param ev event record
     * param c destination client id
     * param p destination port id
     *
     * This macro sets the client and port id numbers to the given event record.
     *
     * sa snd_seq_ev_set_subs()
     *)

    Procedure Snd_Seq_Ev_Set_Dest( Var Ev: Snd_Seq_Event_T; c, p: LongInt );

    (*
     * brief set broadcasting to subscribers
     * param ev event record
     *
     * This macro sets the destination as the subscribers.
     *
     * sa snd_seq_ev_set_dest()
     *)

    Procedure Snd_Seq_Ev_Set_Subs( Var Ev: Snd_Seq_Event_T );

    (*
     * brief set broadcasting to all clients/ports
     * param ev event record
     *
     * This macro sets the destination as the broadcasting.
     *
     * sa snd_seq_ev_set_dest()
     *)

    Procedure Snd_Seq_Ev_Set_Broadcast( Var Ev: Snd_Seq_Event_T );

    (*
     * brief set the source port
     * param ev event record
     * param p source port id
     *
     * This macro sets the source port id number.
     *)

    Procedure snd_seq_ev_set_source( Var ev: Snd_Seq_Event_T; p: LongInt );

    (*
     * brief set direct passing mode (without queued)
     * param ev event instance
     *
     * This macro sets the event to the direct passing mode
     * to be delivered immediately without queueing.
     *
     * sa snd_seq_ev_schedule_tick(), snd_seq_ev_schedule_real()
     *)

    Procedure snd_seq_ev_set_direct( Var ev: Snd_Seq_Event_T );

    (*
     * brief set tick-scheduling mode on queue
     * param ev event instance
     * param q queue id to schedule
     * param relative relative time-stamp if non-zero
     * param ttick tick time-stamp to be delivered
     *
     * This macro sets the scheduling of the event in the
     * MIDI tick mode.
     *
     * sa snd_seq_ev_schedule_real(), snd_seq_ev_set_direct()
     *)

    Procedure Snd_Seq_Ev_Schedule_Tick( Var Ev: Snd_Seq_Event_T; Q: LongInt; Relative: Boolean; TTick: LongInt );

    (*
     * brief set real-time-scheduling mode on queue
     * param ev event instance
     * param q queue id to schedule
     * param relative relative time-stamp if non-zero
     * param rtime time-stamp to be delivered
     *
     * This macro sets the scheduling of the event in the
     * realtime mode.
     *
     * sa snd_seq_ev_schedule_tick(), snd_seq_ev_set_direct()
     *)

    Procedure Snd_Seq_Ev_Schedule_Real( Var Ev: Snd_Seq_Event_T; Q: LongInt; Relative: Boolean; RTime: Snd_Seq_Real_Time_T );

    (*
     * brief set event priority
     * param ev event instance
     * param high_prior 1 for high priority mode
     *)

    Procedure Snd_Seq_Ev_Set_Priority( Var Ev: Snd_Seq_Event_T; High_Prior: Boolean );

    (*
     * brief set fixed data
     * param ev event instance
     *
     * Sets the event length mode as fixed size.
     *
     * sa snd_seq_ev_set_variable(), snd_seq_ev_set_varusr()
     *)

    Procedure Snd_Seq_Ev_Set_Fixed( Var Ev: Snd_Seq_Event_T );

    (*
     * brief set variable data
     * param ev event instance
     * param datalen length of the external data
     * param dataptr pointer of the external data
     *
     * Sets the event length mode as variable length and stores the data.
     *
     * sa snd_seq_ev_set_fixed(), snd_seq_ev_set_varusr()
     *)

    Procedure Snd_Seq_Ev_Set_Variable( Var Ev: Snd_Seq_Event_T; DataLen: LongInt; DataPtr: Pointer );

    (*
     * brief set varusr data
     * param ev event instance
     * param datalen length of the external data
     * param dataptr pointer of the external data
     *
     * Sets the event length mode as variable user-space data and stores the data.
     *
     * sa snd_seq_ev_set_fixed(), snd_seq_ev_set_variable()
     *)

    Procedure Snd_Seq_Ev_Set_VarUsr( Var Ev: Snd_Seq_Event_T; DataLen: LongInt; DataPtr: Pointer );

    (*
     * brief set queue controls
     * param ev event record
     * param typ event type
     * param q queue id
     * param val control value
     *)

    Procedure Snd_Seq_Ev_Set_Queue_Control( Var Ev: Snd_Seq_Event_T; Typ, Q, Val: LongInt );

    (*
     * brief set the start queue event
     * param ev event record
     * param q queue id to start
     *
     * sa snd_seq_ev_set_queue_stop(), snd_seq_ev_set_queue_continue()
     *)

    Procedure snd_seq_ev_set_queue_start( Var Ev: Snd_Seq_Event_T; q: LongInt );

    (*
     * brief set the stop queue event
     * param ev event record
     * param q queue id to stop
     *
     * sa snd_seq_ev_set_queue_start(), snd_seq_ev_set_queue_continue()
     *)

    Procedure snd_seq_ev_set_queue_stop( Var ev: Snd_Seq_Event_T; q: LongInt );

    (*
     * brief set the stop queue event
     * param ev event record
     * param q queue id to continue
     *
     * sa snd_seq_ev_set_queue_start(), snd_seq_ev_set_queue_stop()
     *)

    Procedure snd_seq_ev_set_queue_continue( Var ev: Snd_Seq_Event_T; q: LongInt );

    (*
     * brief set the stop queue event
     * param ev event record
     * param q queue id to change tempo
     * param val the new tempo value
     *)

    Procedure snd_seq_ev_set_queue_tempo( Var ev: Snd_Seq_Event_T; q, val: LongInt );

    (*
     * brief set the real-time position of a queue
     * param ev event record
     * param q queue id to change tempo
     * param rtime the new real-time pointer
     *)

    Procedure Snd_Seq_Ev_Set_Queue_Pos_Real( Var Ev: Snd_Seq_Event_T; Q: LongInt; RTime: Snd_Seq_Real_Time_T );

    (*
     * \brief set the tick-time position of a queue
     * \param ev event record
     * \param q queue id to change tempo
     * \param ttime the new tick-time
     *)

    Procedure Snd_Seq_Ev_Set_Queue_Pos_Tick( Var Ev: Snd_Seq_Event_T; Q: LongInt; TTime: Snd_Seq_Tick_Time_T );

    { set and send a queue control event }

    Function snd_seq_control_queue( Var seq: Snd_seq_t; q, _type, value: LongInt; ev: Psnd_seq_event_t ): LongInt; cdecl;

    (*
     * \brief start the specified queue
     * \param seq sequencer handle
     * \param q queue id to start
     * \param ev optional event record (see #snd_seq_control_queue)
     *)

    Function snd_seq_start_queue( Var Seq: snd_seq_t; q: LongInt; Ev: Psnd_seq_event_t ): LongInt;

    (*
     * \brief stop the specified queue
     * \param seq sequencer handle
     * \param q queue id to stop
     * \param ev optional event record (see #snd_seq_control_queue)
     *)

    Function snd_seq_stop_queue( Var seq: snd_seq_t; q: LongInt; ev: Psnd_seq_event_t ): LongInt;

    (*
     * brief continue the specified queue
     * param seq sequencer handle
     * param q queue id to continue
     * param ev optional event record (see #snd_seq_control_queue)
     *)

    Function snd_seq_continue_queue( Var seq: snd_seq_t; q: LongInt; ev: Psnd_seq_event_t ): LongInt;

    (*
     * brief change the tempo of the specified queue
     * param seq sequencer handle
     * param q queue id
     * param tempo the new tempo value
     * param ev optional event record (see #snd_seq_control_queue)
     *)

    Function snd_seq_change_queue_tempo( Var seq: snd_seq_t; q, tempo: LongInt; ev: Psnd_seq_event_t ): LongInt;

   { create a port - simple version - return the port number }

    Function snd_seq_create_simple_port( seq: Psnd_seq_t; _name: PChar; caps, _type: DWord ): LongInt; cdecl;

   { delete the port }

    Function snd_seq_delete_simple_port( seq: Psnd_seq_t; port: LongInt ): LongInt; cdecl;

   { simple subscription between this port and another port (w/o exclusive & time conversion) }

    Function snd_seq_connect_from( seq: Psnd_seq_t; my_port, src_client, src_port: LongInt ): LongInt; cdecl;

    Function snd_seq_connect_to( seq: Psnd_seq_t; my_port, dest_client, dest_port: LongInt ): LongInt; cdecl;

    Function snd_seq_disconnect_from( seq: Psnd_seq_t; my_port, src_client, src_port: LongInt ): LongInt; cdecl;

    Function snd_seq_disconnect_to( seq: Psnd_seq_t; my_port, dest_client, dest_port: LongInt ): LongInt; cdecl;

   { set client information }

    Function snd_seq_set_client_name( seq: Psnd_seq_t; _name: PChar ): LongInt; cdecl;

    Function snd_seq_set_client_event_filter( seq: Psnd_seq_t; event_type: LongInt ): LongInt; cdecl;

    Function snd_seq_set_client_pool_output( seq: Psnd_seq_t; size: size_t ): LongInt; cdecl;

    Function snd_seq_set_client_pool_output_room( seq: Psnd_seq_t; size: size_t ): LongInt; cdecl;

    Function snd_seq_set_client_pool_input( seq: Psnd_seq_t; size: size_t ): LongInt; cdecl;

   { sync output queue }

    Function snd_seq_sync_output_queue( seq: Psnd_seq_t ): LongInt; cdecl;

   { parse the given string and get the sequencer address }

    Function snd_seq_parse_address( seq: Psnd_seq_t; addr: Psnd_seq_addr_t; str: PChar ): LongInt; cdecl;

   { reset client input/output pool }

    Function snd_seq_reset_pool_output( seq: Psnd_seq_t ): LongInt; cdecl;

    Function snd_seq_reset_pool_input( seq: Psnd_seq_t ): LongInt; cdecl;

    (*
     * brief set note event
     * param ev event record
     * param ch channel number
     * param key note key
     * param vel velocity
     * param dur duration (in tick or msec)
     *)

    Procedure Snd_Seq_Ev_Set_Note( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel, Dur: LongInt );

    (*
     * brief set note-on event
     * param ev event record
     * param ch channel number
     * param key note key
     * param vel velocity
     *)

    Procedure Snd_Seq_Ev_Set_NoteOn( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel: LongInt );

    (*
     * brief set note-off event
     * param ev event record
     * param ch channel number
     * param key note key
     * param vel velocity
     *)

    Procedure Snd_Seq_Ev_Set_NoteOff( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel: LongInt );

    (*
     * brief set key-pressure event
     * param ev event record
     * param ch channel number
     * param key note key
     * param vel velocity
     *)

    Procedure Snd_Seq_Ev_Set_KeyPress( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel: LongInt );

    (*
     * brief set MIDI controller event
     * param ev event record
     * param ch channel number
     * param cc controller number
     * param val control value
     *)

    Procedure Snd_Seq_Ev_Set_Controller( Var Ev: Snd_Seq_Event_T; Ch, Cc, Val: LongInt );

    (*
     * brief set program change event
     * param ev event record
     * param ch channel number
     * param val program number
     *)

    Procedure Snd_Seq_Ev_Set_PgmChange( Var Ev: Snd_Seq_Event_T; Ch, Val: LongInt );

    (*
     * brief set pitch-bend event
     * param ev event record
     * param ch channel number
     * param val pitch bend; zero centered from -8192 to 8191
     *)

    Procedure Snd_Seq_Ev_Set_PitchBend( Var Ev: Snd_Seq_Event_T; Ch, Val: LongInt );

    (*
     * brief set channel pressure event
     * param ev event record
     * param ch channel number
     * param val channel pressure value
     *)

    Procedure Snd_Seq_Ev_Set_ChanPress( Var Ev: Snd_Seq_Event_T; Ch, Val: LongInt );

    (*
     * brief set sysex event
     * param ev event record
     * param datalen length of sysex data
     * param dataptr sysex data pointer
     *
     * the sysex data must contain the start byte 0xf0 and the end byte 0xf7.
     *)

    Procedure Snd_Seq_Ev_Set_SysEx( Var Ev: Snd_Seq_Event_T; DataLen: LongInt; DataPtr: Pointer );

(**************************************

    seq_midi_event.h

**************************************)

    (*
     * file include/seq_midi_event.h
     * brief Application interface library for the ALSA driver
     * author Jaroslav Kysela <perex@perex.cz>
     * author Abramo Bagnara <abramo@alsa-project.org>
     * author Takashi Iwai <tiwai@suse.de>
     * date 1998-2001
     *
     * Application interface library for the ALSA driver
     *)

{$define __ALSA_SEQ_MIDI_EVENT_H}

    (*
     *  defgroup MIDI_Event Sequencer event <-> MIDI byte stream coder
     *  ingroup Sequencer
     *  Sequencer event <-> MIDI byte stream coder
     *
     *)

    Type
{Undefined}
      Snd_MIDI_Event_T = packed record
                         End;
      PSnd_MIDI_Event_T = ^Snd_MIDI_Event_T;
{End}
     { container for sequencer midi event parsers }
      snd_midi_event = snd_midi_event_t;

    Function snd_midi_event_new( bufsize: size_t; Var rdev: Psnd_midi_event_t ): LongInt; cdecl;

    Function snd_midi_event_resize_buffer( dev: Psnd_midi_event_t; bufsize: size_t ): LongInt; cdecl;

    Procedure snd_midi_event_free( dev: Psnd_midi_event_t ); cdecl;

    Procedure snd_midi_event_init( dev: Psnd_midi_event_t ); cdecl;

    Procedure snd_midi_event_reset_encode( dev: Psnd_midi_event_t ); cdecl;

    Procedure snd_midi_event_reset_decode( dev: Psnd_midi_event_t ); cdecl;

    Procedure snd_midi_event_no_status( dev: Psnd_midi_event_t; _on: LongInt ); cdecl;

   { encode from byte stream - return number of written bytes if success }
    Function snd_midi_event_encode( dev: Psnd_midi_event_t; buf: Pbyte; Count: Long; ev: Psnd_seq_event_t ): Long; cdecl;

    Function snd_midi_event_encode_byte( dev: Psnd_midi_event_t; c: LongInt; ev: Psnd_seq_event_t ): LongInt; cdecl;

   { decode from event to bytes - return number of written bytes if success }
    Function snd_midi_event_decode( dev: Psnd_midi_event_t; buf: Pbyte; count: Long; ev: Psnd_seq_event_t ): Long; cdecl;

{----------------------------------------------------------------------------}

  Implementation

{----------------------------------------------------------------------------}

(***************************************

  global.h

***************************************)

    Function Snd_aSoundLib_Version: PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_asoundlib_version';

    Function Snd_DLSym_Version( version: LongInt ): String;
      Var
        My_String: String;
      Begin
        Str( Version, My_String );
        Snd_DLSym_Version := My_String;
      End;

    Function Snd_dlOpen( FileName: PChar; mode: LongInt ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_dlopen';

    Function snd_dlsym( handle: Pointer; FileName, Version: PChar ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_dlsym';

    Function snd_dlclose( handle: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_dlclose';

    Function snd_async_add_handler( Var handler: Psnd_async_handler_t; fd: LongInt; callback: snd_async_callback_t; private_data: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_add_handler';

    Function snd_async_del_handler( handler: Psnd_async_handler_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_del_handler';

    Function snd_async_handler_get_fd( handler: Psnd_async_handler_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_handler_get_fd';

    Function snd_async_handler_get_signo( handler: Psnd_async_handler_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_handler_get_signo';

    Function snd_async_handler_get_callback_private( handler: Psnd_async_handler_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_handler_get_callback_private';

    Function snd_shm_area_create( schmid: LongInt; ptr: Pointer ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_shm_area_create';

    Function snd_shm_area_share( area: Pointer ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_shm_area_share';

    Function snd_shm_area_destroy( area: Psnd_shm_area ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_shm_area_destroy';

    Function snd_user_file( fileName: PChar; Var My_Result: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_user_file';

(**************************************

  input.h

**************************************)

    Function snd_input_stdio_open( Var inputp: Psnd_input_t; fileName, mode: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_stdio_open';

    Function snd_input_stdio_attach( Var inputp: Psnd_input_t; fp: PFile; _close: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_stdio_attach';

    Function snd_input_buffer_open( Var inputp: Psnd_input_t; buffer: PChar; size: ssize_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_buffer_open';

    Function snd_input_close( input: Psnd_input_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_close';

    Function snd_input_scanf( input: Psnd_input_T; format: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_input_scanf';

    Function snd_input_gets( input: Psnd_input_t; str: PChar; size: size_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_gets';

    Function snd_input_getc( input: Psnd_input_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_getc';

    Function snd_input_ungetc( input: Psnd_input_t; c: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_input_ungetc';

(**************************************

  output.h

**************************************)

    Function snd_output_stdio_open( Var outputp: Psnd_output_t; fileName, mode: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_stdio_open';

    Function snd_output_stdio_attach( Var outputp: Psnd_output_t; fp: PFile; _close: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_stdio_attach';

    Function snd_output_buffer_open( Var outputp: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_buffer_open';

    Function snd_output_buffer_string( output: Psnd_output_t; Var buf: PChar ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_buffer_string';

    Function snd_output_close( output: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_close';

    Function snd_output_printf( output: PSnd_output_t; format: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_output_printf';

    Function snd_output_vprintf( output: Psnd_output_t; format: PChar; args: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_vprintf';

    Function snd_output_puts( output: Psnd_output_t; str: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_puts';

    Function snd_output_putc( output: Psnd_output_t; c: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_putc';

    Function snd_output_flush( output: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_output_flush';

(**************************************

  error.h

**************************************)

    Function snd_strerror( errnum: LongInt ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_strerror';

    Function snd_lib_error_set_handler( handler: snd_lib_error_handler_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_lib_error_set_handler';

    Function snd_lib_error_set_local( func: snd_local_error_handler_t ): snd_local_error_handler_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_lib_error_set_local';

(**************************************

    conf.h

**************************************)

{$IfDef New}

    Function snd_config_topdir: PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_topdir';

{$EndIf}

    Function snd_config_top( Var config: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_top';

    Function snd_config_load( config: Psnd_config_t; _in: Psnd_input_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_load';

    Function snd_config_load_override( config: Psnd_config_t; _in: Psnd_input_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_load_override';

    Function snd_config_save( config: Psnd_config_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_save';

    Function snd_config_update: LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_update';

    Function snd_config_update_r( Var top: Psnd_config_t; Var update: Psnd_config_update_t; path: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_update_r';

    Function snd_config_update_free( update: Psnd_config_update_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_update_free';

    Function snd_config_update_free_global: LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_update_free_global';

{$IfDef New}

    Function snd_config_update_ref( Var top: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_update_ref';

    Procedure snd_config_ref( top: Psnd_config_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_ref';

    Procedure snd_config_unref( top: Psnd_config_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_unref';

{$EndIf}

    Function snd_config_search( config: Psnd_config_t; key: PChar; Var result: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_search';

    Function snd_config_searchv( config: Psnd_config_t; Var result: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_searchv';

    Function snd_config_searchv_Plus( config: Psnd_config_t; Var result: Psnd_config_t {...} ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_searchv';

    Function snd_config_search_definition( config: Psnd_config_t; base, key: PChar; Var result: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_search_definition';

    Function snd_config_expand( config, root: Psnd_config_t; args: PChar; private_data: Psnd_config_t; Var result: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_expand';

    Function snd_config_evaluate( config, root, private_data: Psnd_config_t; Var result: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_evaluate';

    Function snd_config_add( config, leaf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_add';

    Function snd_config_delete( config: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_delete';

    Function snd_config_delete_compound_members( config: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_delete_compound_members';

    Function snd_config_copy( Var dst: Psnd_config_t; src: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_copy';

    Function snd_config_make( Var config: Psnd_config_t; key: PChar; _type: snd_config_type_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make';

    Function snd_config_make_integer( Var config: Psnd_config_t; key: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make_integer';

    Function snd_config_make_integer64( Var config: Psnd_config_t; key: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make_integer64';

    Function snd_config_make_real( Var config: Psnd_config_t; key: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make_real';

    Function snd_config_make_string( Var config: Psnd_config_t; key: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make_string';

    Function snd_config_make_pointer( Var config: Psnd_config_t; key: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make_pointer';

    Function snd_config_make_compound( Var config: Psnd_config_t; key: PChar; join: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_make_compound';

    Function snd_config_imake_integer( Var config: Psnd_config_t; key: PChar; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_imake_integer';

    Function snd_config_imake_integer64( Var config: Psnd_config_t; key: PChar; value: Int64 ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_imake_integer64';

    Function snd_config_imake_real( Var config: Psnd_config_t; key: PChar; value: double ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_imake_real';

    Function snd_config_imake_string( Var config: Psnd_config_t; key, ascii: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_imake_string';

{$IfDef New}

    Function snd_config_imake_safe_string( Var config: Psnd_config_t; key, ascii: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_imake_safe_string';

{$EndIf}

    Function snd_config_imake_pointer( Var config: Psnd_config_t; key: PChar; ptr: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_imake_pointer';

    Function snd_config_get_type( config: Psnd_config_t ): snd_config_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_type';

    Function snd_config_set_id( config: Psnd_config_t; id: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_id';

    Function snd_config_set_integer( config: Psnd_config_t; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_integer';

    Function snd_config_set_integer64( config: Psnd_config_t; value: Int64 ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_integer64';

    Function snd_config_set_real( config: Psnd_config_t; value: double ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_real';

    Function snd_config_set_string( config: Psnd_config_t; value: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_string';

    Function snd_config_set_ascii( config: Psnd_config_t; ascii: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_ascii';

    Function snd_config_set_pointer( config: Psnd_config_t; ptr: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_set_pointer';

    Function snd_config_get_id( config: Psnd_config_t; Var value: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_id';

    Function snd_config_get_integer( config: Psnd_config_t; Var value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_integer';

    Function snd_config_get_integer64( config: Psnd_config_t; Var value: Int64 ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_integer64';

    Function snd_config_get_real( config: Psnd_config_t; Var value: double ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_real';

    Function snd_config_get_ireal( config: Psnd_config_t; var value: double ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_ireal';

    Function snd_config_get_string( config: Psnd_config_t; var value: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_string';

    Function snd_config_get_ascii( config: Psnd_config_t; Var value: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_ascii';

    Function snd_config_get_pointer( config: Psnd_config_t; Var value: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_pointer';

    Function snd_config_test_id( config: Psnd_config_t; id: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_test_id';

    Function snd_config_iterator_first( node: Psnd_config_t ): snd_config_iterator_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_iterator_first';

    Function snd_config_iterator_next( iterator: snd_config_iterator_t ): snd_config_iterator_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_iterator_next';

    Function snd_config_iterator_end( node: Psnd_config_t ): snd_config_iterator_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_iterator_end';

    Function snd_config_iterator_entry( iterator: snd_config_iterator_t ): Psnd_config_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_iterator_entry';

    Function snd_config_get_bool_ascii( ascii: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_bool_ascii';

    Function snd_config_get_bool( conf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_bool';

    Function snd_config_get_ctl_iface_ascii( ascii: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_ctl_iface_ascii';

    Function snd_config_get_ctl_iface( conf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_config_get_ctl_iface';

    Function snd_names_list( iface: PChar; Var list: Psnd_devname ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_names_list';

    Procedure snd_names_list_free( list: Psnd_devname );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_names_list_free';

(***************************************************

    pcm.h

***************************************************)

    Function snd_pcm_open( Var pcm: Psnd_pcm_t; FileName: PChar; stream: snd_pcm_stream_t; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_open';

    Function snd_pcm_open_lconf( Var pcm: Psnd_pcm_t; FileName: PChar; stream: snd_pcm_stream_t; mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_open_lconf';

    Function snd_pcm_open_fallback( Var pcm: Psnd_pcm_t; root: Psnd_config_t; FileName, orig_name: PChar; stream: snd_pcm_stream_t; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_open_fallback';

    Function snd_pcm_close( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_close';

    Function snd_pcm_name( pcm: Psnd_pcm_t ):PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_name';

    Function snd_pcm_type( pcm: Psnd_pcm_t ): snd_pcm_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_type';

    Function snd_pcm_stream( pcm:Psnd_pcm_t ): snd_pcm_stream_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_stream';

    Function snd_pcm_poll_descriptors_count( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_poll_descriptors_count';

    Function snd_pcm_poll_descriptors( pcm: Psnd_pcm_t; pfds: Ppollfd; space: DWord): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_poll_descriptors';

    Function snd_pcm_poll_descriptors_revents( pcm: Psnd_pcm_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_poll_descriptors_revents';

    Function _snd_pcm_nonblock( pcm: Psnd_pcm_t; nonblock: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_nonblock';

    Function _Snd_PCM_Abort( PCM: PSnd_PCM_T ): LongInt;
      Begin
        _Snd_PCM_Abort := _Snd_PCM_NonBlock( PCM, 2 );
      End;

    Function snd_async_handler_get_pcm( handler: Psnd_async_handler_t ): Psnd_pcm_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_handler_get_pcm';

    Function snd_pcm_info( pcm: Psnd_pcm_t; info: Psnd_pcm_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info';

    Function snd_pcm_hw_params_current( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_current';

    Function snd_pcm_hw_params( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params';

    Function snd_pcm_hw_free( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_free';

    Function snd_pcm_sw_params_current( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_current';

    Function snd_pcm_sw_params( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params';

    Function snd_pcm_prepare( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_prepare';

    Function snd_pcm_reset( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_reset';

    Function snd_pcm_status( pcm: Psnd_pcm_t; status: Psnd_pcm_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status';

    Function snd_pcm_start( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_start';

    Function snd_pcm_drop( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_drop';

    Function snd_pcm_drain( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_drain';

    Function snd_pcm_pause( pcm: Psnd_pcm_t; enable: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_pause';

    Function snd_pcm_state( pcm: Psnd_pcm_t ): snd_pcm_state_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_state';

    Function snd_pcm_hwsync( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hwsync';

    Function snd_pcm_delay( pcm: Psnd_pcm_t; delayp: Psnd_pcm_sframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_delay';

    Function snd_pcm_resume( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_resume';

    Function snd_pcm_htimestamp( pcm: Psnd_pcm_t; avail: Psnd_pcm_uframes_t; tstamp: Psnd_htimestamp_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_htimestamp';

    Function snd_pcm_avail( pcm: Psnd_pcm_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_avail';

    Function snd_pcm_avail_update( pcm: Psnd_pcm_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_avail_update';

    Function snd_pcm_avail_delay( pcm: Psnd_pcm_t; availp: Psnd_pcm_sframes_t; delayp: Psnd_pcm_sframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_avail_delay';

    Function snd_pcm_rewindable( pcm: Psnd_pcm_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_rewindable';

    Function snd_pcm_rewind( pcm: Psnd_pcm_t; frames: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_rewind';

    Function snd_pcm_forwardable( pcm: Psnd_pcm_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_forwardable';

    Function snd_pcm_forward( pcm: Psnd_pcm_t; frames: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_forward';

    Function snd_pcm_writei( pcm: Psnd_pcm_t; buffer: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_writei';

    Function snd_pcm_readi( pcm: Psnd_pcm_t; buffer: Pointer; size :snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_readi';

    Function snd_pcm_writen( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_writen';

    Function snd_pcm_readn( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_readn';

    Function snd_pcm_wait( pcm: Psnd_pcm_t; timeout: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_wait';

    Function snd_pcm_link( pcm1, pcm2: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_link';

    Function snd_pcm_unlink( pcm: Psnd_pcm_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_unlink';

    Function snd_pcm_query_chmaps( pcm: Psnd_pcm_t ): PPSnd_pcm_chmap_query_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_query_chmaps';

    Function snd_pcm_query_chmaps_from_hw( card, dev, subdev: LongInt; stream: snd_pcm_stream_t ): PPsnd_pcm_chmap_query_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_query_chmaps_from_hw';

    Procedure snd_pcm_free_chmaps( Var maps: Psnd_pcm_chmap_query_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_free_chmaps';

    Function snd_pcm_get_chmap( pcm: Psnd_pcm_t ): Psnd_pcm_chmap_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_get_chmap';

    Function snd_pcm_set_chmap( pcm: Psnd_pcm_t; map: Psnd_pcm_chmap_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_set_chmap';

    Function snd_pcm_chmap_type_name( val: snd_pcm_chmap_type ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_chmap_type_name';

    Function snd_pcm_chmap_name( val: snd_pcm_chmap_position ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_chmap_name';

    Function snd_pcm_chmap_long_name( val: snd_pcm_chmap_position ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_chmap_long_name';

    Function snd_pcm_chmap_print( map: Psnd_pcm_chmap_t; maxlen: size_t; buf: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_chmap_print';

    Function snd_pcm_chmap_from_string( str: PChar ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_chmap_from_string';

    Function snd_pcm_chmap_parse_string( str: PChar ): Psnd_pcm_chmap_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_chmap_parse_string';

    Function snd_pcm_recover( pcm: Psnd_pcm_t; err, silent: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_recover';

    Function snd_pcm_set_params( pcm: Psnd_pcm_t; format: snd_pcm_format_t; access: snd_pcm_access_t; channels, rate: DWord; soft_resample: LongInt; latency: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_set_params';

    Function snd_pcm_get_params( pcm: Psnd_pcm_t; buffer_size, period_size: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_get_params';

    Function snd_pcm_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_sizeof';

    Function snd_pcm_info_alloca( Var ptr: PSnd_PCM_Info_T ): LongInt;
      Begin
       { originally supposed to allocate off the stack and initialize }
        Snd_PCM_Info_Alloca := Snd_PCM_Info_MAlloc( Ptr );
      End;

    Function snd_pcm_info_malloc( Var ptr: Psnd_pcm_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_malloc';

    Procedure snd_pcm_info_free( obj: Psnd_pcm_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_free';

    Procedure snd_pcm_info_copy( dst: Psnd_pcm_info_t; src: Psnd_pcm_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_copy';

    Function snd_pcm_info_get_device( obj: Psnd_pcm_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_device';

    Function snd_pcm_info_get_subdevice( obj: Psnd_pcm_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_subdevice';

    Function snd_pcm_info_get_stream( obj: Psnd_pcm_info_t ): snd_pcm_stream_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_stream';

    Function snd_pcm_info_get_card( obj: Psnd_pcm_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_card';

    Function snd_pcm_info_get_id( obj: Psnd_pcm_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_id';

    Function snd_pcm_info_get_name( obj: Psnd_pcm_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_name';

    Function snd_pcm_info_get_subdevice_name( obj: Psnd_pcm_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_subdevice_name';

    Function snd_pcm_info_get_class( obj: Psnd_pcm_info_t ): snd_pcm_class_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_class';

    Function snd_pcm_info_get_subclass( obj: Psnd_pcm_info_t ): snd_pcm_subclass_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_subclass';

    Function snd_pcm_info_get_subdevices_count( obj: Psnd_pcm_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_subdevices_count';

    Function snd_pcm_info_get_subdevices_avail( obj: Psnd_pcm_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_subdevices_avail';

    Function snd_pcm_info_get_sync( obj: Psnd_pcm_info_t ): snd_pcm_sync_id_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_get_sync';

    Procedure snd_pcm_info_set_device( obj: Psnd_pcm_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_set_device';

    Procedure snd_pcm_info_set_subdevice( obj: Psnd_pcm_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_set_subdevice';

    Procedure snd_pcm_info_set_stream( obj: Psnd_pcm_info_t; val :snd_pcm_stream_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_info_set_stream';

    Function snd_pcm_hw_params_any( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_any';

    Function snd_pcm_hw_params_can_mmap_sample_resolution( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_can_mmap_sample_resolution';

    Function snd_pcm_hw_params_is_double( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_is_double';

    Function snd_pcm_hw_params_is_batch( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_is_batch';

    Function snd_pcm_hw_params_is_block_transfer( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_is_block_transfer';

    Function snd_pcm_hw_params_is_monotonic( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_is_monotonic';

    Function snd_pcm_hw_params_can_overrange( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_can_overrange';

    Function snd_pcm_hw_params_can_pause( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_can_pause';

    Function snd_pcm_hw_params_can_resume( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_can_resume';

    Function snd_pcm_hw_params_is_half_duplex( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_is_half_duplex';

    Function snd_pcm_hw_params_is_joint_duplex( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_is_joint_duplex';

    Function snd_pcm_hw_params_can_sync_start( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_can_sync_start';

    Function snd_pcm_hw_params_can_disable_period_wakeup( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_can_disable_period_wakeup';

    Function snd_pcm_hw_params_supports_audio_wallclock_ts( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_supports_audio_wallclock_ts';

{$IfDef New}

    Function snd_pcm_hw_params_supports_audio_ts_type( params: Psnd_pcm_hw_params_t; _type: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_supports_audio_ts_type';

{$EndIf}

    Function snd_pcm_hw_params_get_rate_numden( params: Psnd_pcm_hw_params_t; Var rate_num, rate_den: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_rate_numden';

    Function snd_pcm_hw_params_get_sbits( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_sbits';

    Function snd_pcm_hw_params_get_fifo_size( params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_fifo_size';

    Function snd_pcm_hw_params_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_sizeof';

    Function snd_pcm_hw_params_alloca( Var ptr: PSnd_PCm_Hw_Params_T ): LongInt;
      Begin
        Snd_PCM_Hw_Params_Alloca := Snd_PCM_HW_Params_MAlloc( Ptr );
      End;

    Function snd_pcm_hw_params_malloc( Var ptr: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_malloc';

    Procedure snd_pcm_hw_params_free( obj: Psnd_pcm_hw_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_free';

    Procedure snd_pcm_hw_params_copy( dst, src: Psnd_pcm_hw_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_copy';

{$IfNDef ALSA_LIBRARY_BUILD}
{$IfNDef ALSA_PCM_OLD_HW_PARAMS_API}

    Function snd_pcm_hw_params_get_access( params: Psnd_pcm_hw_params_t; Var _access: snd_pcm_access_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_access';

    Function snd_pcm_hw_params_test_access( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: snd_pcm_access_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_access';

    Function snd_pcm_hw_params_set_access( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: snd_pcm_access_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_access';

    Function snd_pcm_hw_params_set_access_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: Psnd_pcm_access_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_access_first';

    Function snd_pcm_hw_params_set_access_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; _access: Psnd_pcm_access_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_access_last';

    Function snd_pcm_hw_params_set_access_mask( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_access_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_access_mask';

    Function snd_pcm_hw_params_get_access_mask( params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_access_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_access_mask';

    Function snd_pcm_hw_params_get_format( params: Psnd_pcm_hw_params_t; Var Val: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_format';

    Function snd_pcm_hw_params_test_format( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_format';

    Function snd_pcm_hw_params_set_format( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_format';

    Function snd_pcm_hw_params_set_format_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; format: Psnd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_format_first';

    Function snd_pcm_hw_params_set_format_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; format: Psnd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_format_last';

    Function snd_pcm_hw_params_set_format_mask( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_format_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_format_mask';

    Procedure snd_pcm_hw_params_get_format_mask( params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_format_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_format_mask';

    Function snd_pcm_hw_params_get_subformat( params: Psnd_pcm_hw_params_t; Var subformat: snd_pcm_subformat_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_subformat';

    Function snd_pcm_hw_params_test_subformat( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: snd_pcm_subformat_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_subformat';

    Function snd_pcm_hw_params_set_subformat( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: snd_pcm_subformat_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_subformat';

    Function snd_pcm_hw_params_set_subformat_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: Psnd_pcm_subformat_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_subformat_first';

    Function snd_pcm_hw_params_set_subformat_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; subformat: Psnd_pcm_subformat_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_subformat_last';

    Function snd_pcm_hw_params_set_subformat_mask( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_subformat_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_subformat_mask';

    Procedure snd_pcm_hw_params_get_subformat_mask( params: Psnd_pcm_hw_params_t; mask: Psnd_pcm_subformat_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_subformat_mask';

    Function snd_pcm_hw_params_get_channels( params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_channels';

    Function snd_pcm_hw_params_get_channels_min( params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_channels_min';

    Function snd_pcm_hw_params_get_channels_max( params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_channels_max';

    Function snd_pcm_hw_params_test_channels( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_channels';

    Function snd_pcm_hw_params_set_channels( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels';

    Function snd_pcm_hw_params_set_channels_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels_min';

    Function snd_pcm_hw_params_set_channels_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels_max';

    Function snd_pcm_hw_params_set_channels_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min, max: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels_minmax';

    Function snd_pcm_hw_params_set_channels_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels_near';

    Function snd_pcm_hw_params_set_channels_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels_first';

    Function snd_pcm_hw_params_set_channels_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_channels_last';

    Function snd_pcm_hw_params_get_rate( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_rate';

    Function snd_pcm_hw_params_get_rate_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_rate_min';

    Function snd_pcm_hw_params_get_rate_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_rate_max';

    Function snd_pcm_hw_params_test_rate( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_rate';

    Function snd_pcm_hw_params_set_rate( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate';

    Function snd_pcm_hw_params_set_rate_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_min';

    Function snd_pcm_hw_params_set_rate_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_max';

    Function snd_pcm_hw_params_set_rate_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_minmax';

    Function snd_pcm_hw_params_set_rate_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_near';

    Function snd_pcm_hw_params_set_rate_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_first';

    Function snd_pcm_hw_params_set_rate_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_last';

    Function snd_pcm_hw_params_set_rate_resample( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_rate_resample';

    Function snd_pcm_hw_params_get_rate_resample( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_rate_resample';

    Function snd_pcm_hw_params_set_export_buffer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_export_buffer';

    Function snd_pcm_hw_params_get_export_buffer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_export_buffer';

    Function snd_pcm_hw_params_set_period_wakeup( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_wakeup';

    Function snd_pcm_hw_params_get_period_wakeup( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_wakeup';

    Function snd_pcm_hw_params_get_period_time( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_time';

    Function snd_pcm_hw_params_get_period_time_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_time_min';

    Function snd_pcm_hw_params_get_period_time_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_time_max';

    Function snd_pcm_hw_params_test_period_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_period_time';

    Function snd_pcm_hw_params_set_period_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time';

    Function snd_pcm_hw_params_set_period_time_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time_min';

    Function snd_pcm_hw_params_set_period_time_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time_max';

    Function snd_pcm_hw_params_set_period_time_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time_minmax';

    Function snd_pcm_hw_params_set_period_time_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time_near';

    Function snd_pcm_hw_params_set_period_time_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time_first';

    Function snd_pcm_hw_params_set_period_time_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_time_last';

    Function snd_pcm_hw_params_get_period_size( params: Psnd_pcm_hw_params_t; Var frames: snd_pcm_uframes_t; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_size';

    Function snd_pcm_hw_params_get_period_size_min( params: Psnd_pcm_hw_params_t; Var frames: snd_pcm_uframes_t; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_size_min';

    Function snd_pcm_hw_params_get_period_size_max( params: Psnd_pcm_hw_params_t; Var frames: snd_pcm_uframes_t; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_period_size_max';

    Function snd_pcm_hw_params_test_period_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_period_size';

    Function snd_pcm_hw_params_set_period_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size';

    Function snd_pcm_hw_params_set_period_size_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_min';

    Function snd_pcm_hw_params_set_period_size_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_max';

    Function snd_pcm_hw_params_set_period_size_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; min: Psnd_pcm_uframes_t; mindir: PLongInt; max: Psnd_pcm_uframes_t; maxdir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_minmax';

    Function snd_pcm_hw_params_set_period_size_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_near';

    Function snd_pcm_hw_params_set_period_size_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_first';

    Function snd_pcm_hw_params_set_period_size_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_last';

    Function snd_pcm_hw_params_set_period_size_integer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_period_size_integer';

    Function snd_pcm_hw_params_get_periods( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_periods';

    Function snd_pcm_hw_params_get_periods_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_periods_min';

    Function snd_pcm_hw_params_get_periods_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_periods_max';

    Function snd_pcm_hw_params_test_periods( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_periods';

    Function snd_pcm_hw_params_set_periods( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods';

    Function snd_pcm_hw_params_set_periods_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_min';

    Function snd_pcm_hw_params_set_periods_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_max';

    Function snd_pcm_hw_params_set_periods_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_minmax';

    Function snd_pcm_hw_params_set_periods_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_near';

    Function snd_pcm_hw_params_set_periods_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_first';

    Function snd_pcm_hw_params_set_periods_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_last';

    Function snd_pcm_hw_params_set_periods_integer( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_periods_integer';

    Function snd_pcm_hw_params_get_buffer_time( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_buffer_time';

    Function snd_pcm_hw_params_get_buffer_time_min( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_buffer_time_min';

    Function snd_pcm_hw_params_get_buffer_time_max( params: Psnd_pcm_hw_params_t; Var val: DWord; Var dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_buffer_time_max';

    Function snd_pcm_hw_params_test_buffer_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_buffer_time';

    Function snd_pcm_hw_params_set_buffer_time( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: DWord; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time';

    Function snd_pcm_hw_params_set_buffer_time_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time_min';

    Function snd_pcm_hw_params_set_buffer_time_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time_max';

    Function snd_pcm_hw_params_set_buffer_time_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var min: DWord; mindir: PLongInt; Var max: DWord; maxdir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time_minmax';

    Function snd_pcm_hw_params_set_buffer_time_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time_near';

    Function snd_pcm_hw_params_set_buffer_time_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time_first';

    Function snd_pcm_hw_params_set_buffer_time_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: DWord; dir: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_time_last';

    Function snd_pcm_hw_params_get_buffer_size( params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_buffer_size';

    Function snd_pcm_hw_params_get_buffer_size_min( params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_buffer_size_min';

    Function snd_pcm_hw_params_get_buffer_size_max( params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_buffer_size_max';

    Function snd_pcm_hw_params_test_buffer_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_test_buffer_size';

    Function snd_pcm_hw_params_set_buffer_size( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size';

    Function snd_pcm_hw_params_set_buffer_size_min( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size_min';

    Function snd_pcm_hw_params_set_buffer_size_max( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size_max';

    Function snd_pcm_hw_params_set_buffer_size_minmax( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; min, max: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size_minmax';

    Function snd_pcm_hw_params_set_buffer_size_near( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; Var val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size_near';

    Function snd_pcm_hw_params_set_buffer_size_first( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size_first';

    Function snd_pcm_hw_params_set_buffer_size_last( pcm: Psnd_pcm_t; params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_set_buffer_size_last';

{$EndIf} {ALSA_PCM_OLD_HW_PARAMS_API}
{$EndIf} {ALSA_LIBRARY_BUILD}

    Function snd_pcm_hw_params_get_min_align( params: Psnd_pcm_hw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_get_min_align';

    Function snd_pcm_sw_params_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_sizeof';

    Function snd_pcm_sw_params_alloca( Var ptr: PSnd_PCM_SW_Params_T ): LongInt;
      Begin
        Snd_PCM_SW_Params_Alloca := Snd_PCM_SW_Params_MAlloc( Ptr );
      End;

    Function snd_pcm_sw_params_malloc( Var ptr: Psnd_pcm_sw_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_malloc';

    Procedure snd_pcm_sw_params_free( obj: Psnd_pcm_sw_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_free';

    Procedure snd_pcm_sw_params_copy( dst, src: Psnd_pcm_sw_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_copy';

    Function snd_pcm_sw_params_get_boundary( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_boundary';

{$IfNDef ALSA_LIBRARY_BUILD}
{$IfNDef ALSA_PCM_OLD_SW_PARAMS_API}

    Function snd_pcm_sw_params_set_tstamp_mode( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_tstamp_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_tstamp_mode';

    Function snd_pcm_sw_params_get_tstamp_mode( params: Psnd_pcm_sw_params_t; Var val: snd_pcm_tstamp_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_tstamp_mode';

    Function snd_pcm_sw_params_set_tstamp_type( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_tstamp_type_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_tstamp_type';

    Function snd_pcm_sw_params_get_tstamp_type( params: Psnd_pcm_sw_params_t; Var val: snd_pcm_tstamp_type_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_tstamp_type';

    Function snd_pcm_sw_params_set_avail_min( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_avail_min';

    Function snd_pcm_sw_params_get_avail_min( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_avail_min';

    Function snd_pcm_sw_params_set_period_event( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_period_event';

    Function snd_pcm_sw_params_get_period_event( params: Psnd_pcm_sw_params_t; val: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_period_event';

    Function snd_pcm_sw_params_set_start_threshold( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_start_threshold';

    Function snd_pcm_sw_params_get_start_threshold( paramsm: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_start_threshold';

    Function snd_pcm_sw_params_set_stop_threshold( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_stop_threshold';

    Function snd_pcm_sw_params_get_stop_threshold( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_stop_threshold';

    Function snd_pcm_sw_params_set_silence_threshold( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_silence_threshold';

    Function snd_pcm_sw_params_get_silence_threshold( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_silence_threshold';

    Function snd_pcm_sw_params_set_silence_size( pcm: Psnd_pcm_t; params: Psnd_pcm_sw_params_t; val: snd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_set_silence_size';

    Function snd_pcm_sw_params_get_silence_size( params: Psnd_pcm_sw_params_t; val: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_get_silence_size';

{$EndIf} {ALSA_PCM_OLD_SW_PARAMS_API}
{$EndIf} {ALSA_LIBRARY_BUILD}

    Function snd_pcm_access_mask_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_pcm_access_mask_sizeof';

    Function snd_pcm_access_mask_alloca( Var ptr: PSnd_PCM_Access_Mask_T ): LongInt;
      Begin
        Snd_PCM_Access_Mask_Alloca := Snd_PCM_Access_Mask_MAlloc( Ptr );
      End;

    Function snd_pcm_access_mask_malloc( Var ptr: Psnd_pcm_access_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_malloc';

    Procedure snd_pcm_access_mask_free( obj: Psnd_pcm_access_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_free';

    Procedure snd_pcm_access_mask_copy( dst, src: Psnd_pcm_access_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_copy';

    Procedure snd_pcm_access_mask_none( mask: Psnd_pcm_access_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_none';

    Procedure snd_pcm_access_mask_any( mask: Psnd_pcm_access_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_any';

    Function snd_pcm_access_mask_test( mask: Psnd_pcm_access_mask_t; val: snd_pcm_access_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_test';

    Function snd_pcm_access_mask_empty( mask: Psnd_pcm_access_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_empty';

    Procedure snd_pcm_access_mask_set( mask: Psnd_pcm_access_mask_t; val: snd_pcm_access_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_set';

    Procedure snd_pcm_access_mask_reset( mask: Psnd_pcm_access_mask_t; val: snd_pcm_access_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_mask_reset';

    Function snd_pcm_format_mask_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_sizeof';

    Function snd_pcm_format_mask_alloca( Var ptr: PSnd_PCM_Format_Mask_T ): LongInt;
      Begin
        Snd_PCM_Format_Mask_Alloca := Snd_PCM_Format_Mask_MAlloc( Ptr );
      End;

    Function snd_pcm_format_mask_malloc( Var ptr: Psnd_pcm_format_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_malloc';

    Procedure snd_pcm_format_mask_free( obj: Psnd_pcm_format_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_free';

    Procedure snd_pcm_format_mask_copy( dst, src: Psnd_pcm_format_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_copy';

    Procedure snd_pcm_format_mask_none( mask: Psnd_pcm_format_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_none';

    Procedure snd_pcm_format_mask_any( mask: Psnd_pcm_format_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_any';

    Function snd_pcm_format_mask_test( mask: Psnd_pcm_format_mask_t; val: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_test';

    Function snd_pcm_format_mask_empty( mask: Psnd_pcm_format_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_empty';

    Procedure snd_pcm_format_mask_set( mask: Psnd_pcm_format_mask_t; val: snd_pcm_format_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_set';

    Procedure snd_pcm_format_mask_reset( mask: Psnd_pcm_format_mask_t; val: snd_pcm_format_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_mask_reset';

    Function snd_pcm_subformat_mask_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_sizeof';

    Function snd_pcm_subformat_mask_alloca( Var ptr: PSnd_PCM_SubFormat_Mask_T ): LongInt;
      Begin
        Snd_PCM_SubFormat_Mask_Alloca := Snd_PCM_SubFormat_Mask_MAlloc( Ptr );
      End;

    Function snd_pcm_subformat_mask_malloc(Var ptr: Psnd_pcm_subformat_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_malloc';

    Procedure snd_pcm_subformat_mask_free( obj: Psnd_pcm_subformat_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_free';

    Procedure snd_pcm_subformat_mask_copy( dst, src: Psnd_pcm_subformat_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_copy';

    Procedure snd_pcm_subformat_mask_none( mask: Psnd_pcm_subformat_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_none';

    Procedure snd_pcm_subformat_mask_any( mask: Psnd_pcm_subformat_mask_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_any';

    Function snd_pcm_subformat_mask_test( mask: Psnd_pcm_subformat_mask_t; val: snd_pcm_subformat_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_test';

    Function snd_pcm_subformat_mask_empty( mask: Psnd_pcm_subformat_mask_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_empty';

    Procedure snd_pcm_subformat_mask_set( mask: Psnd_pcm_subformat_mask_t; val: snd_pcm_subformat_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_set';

    Procedure snd_pcm_subformat_mask_reset( mask: Psnd_pcm_subformat_mask_t; val: snd_pcm_subformat_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_mask_reset';

    Function snd_pcm_status_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_sizeof';

    Function snd_pcm_status_alloca( Var ptr: PSnd_PCM_Status_T ): LongInt;
      Begin
        Snd_PCM_Status_Alloca := Snd_PCM_Status_MAlloc( Ptr );
      End;

    Function snd_pcm_status_malloc( Var ptr: Psnd_pcm_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_malloc';

    Procedure snd_pcm_status_free( obj: Psnd_pcm_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_free';

    Procedure snd_pcm_status_copy( dst, src: Psnd_pcm_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_copy';

    Function snd_pcm_status_get_state( obj: Psnd_pcm_status_t ): snd_pcm_state_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_state';

    Procedure snd_pcm_status_get_trigger_tstamp( obj: Psnd_pcm_status_t; ptr: Psnd_timestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_trigger_tstamp';

    Procedure snd_pcm_status_get_trigger_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_trigger_htstamp';

    Procedure snd_pcm_status_get_tstamp( obj: Psnd_pcm_status_t; ptr: Psnd_timestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_tstamp';

    Procedure snd_pcm_status_get_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_htstamp';

    Procedure snd_pcm_status_get_audio_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_audio_htstamp';

{$IfDef New}

    Procedure snd_pcm_status_get_driver_htstamp( obj: Psnd_pcm_status_t; ptr: Psnd_htimestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_driver_htstamp';

    Procedure snd_pcm_status_get_audio_htstamp_report( obj: Psnd_pcm_status_t; audio_tstamp_report: Psnd_pcm_audio_tstamp_report_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_audio_htstamp_report';

    Procedure snd_pcm_status_set_audio_htstamp_config( obj: Psnd_pcm_status_t; audio_tstamp_config: Psnd_pcm_audio_tstamp_config_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_set_audio_htstamp_config';

{$EndIf}

   { static inline void snd_pcm_pack_audio_tstamp_config(unsigned int *data, snd_pcm_audio_tstamp_config_t *config) }
    Procedure snd_pcm_pack_audio_tstamp_config( Var Data: DWord; Var Config: snd_pcm_audio_tstamp_config_t );
      Begin
       { *data = config->report_delay }
       { *data <<= 4; }
       { *data |= config->type_requested }
        Data := Config.Flag0;
      End;

   { static inline void snd_pcm_unpack_audio_tstamp_report(unsigned int data, unsigned int accuracy, snd_pcm_audio_tstamp_report_t *report) }
    Procedure Snd_PCM_Unpack_Audio_TStamp_Report( Data, Accuracy: DWord; Var Report: Snd_PCM_Audio_TStamp_Report_T );
      Begin
       { data >>= 16; }
       { report->valid = data & 1 }
       { report->actual_type = (data >> 1) & 0xF }
       { report->accuracy_report = (data >> 5) & 1 }
        Report.Flag0 := ( Data shr 16 );
       { report->accuracy = accuracy }
        Report.Accuracy := Accuracy;
      End;

    Function snd_pcm_status_get_delay( Obj: PSnd_PCM_Status_T ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_pcm_status_get_delay';

    Function snd_pcm_status_get_avail( obj: Psnd_pcm_status_t ): snd_pcm_uframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_avail';

    Function snd_pcm_status_get_avail_max( obj: Psnd_pcm_status_t ): snd_pcm_uframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_avail_max';

    Function snd_pcm_status_get_overrange( obj: Psnd_pcm_status_t ): snd_pcm_uframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_get_overrange';

    Function snd_pcm_type_name( _type: snd_pcm_type_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_type_name';

    Function snd_pcm_stream_name( stream: snd_pcm_stream_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_stream_name';

    Function snd_pcm_access_name( _access: snd_pcm_access_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_access_name';

    Function snd_pcm_format_name( format: snd_pcm_format_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_name';

    Function snd_pcm_format_description( format: snd_pcm_format_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_description';

    Function snd_pcm_subformat_name( subformat: snd_pcm_subformat_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_name';

    Function snd_pcm_subformat_description( subformat: snd_pcm_subformat_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_subformat_description';

    Function snd_pcm_format_value( _name: PChar ): snd_pcm_format_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_value';

    Function snd_pcm_tstamp_mode_name( mode: snd_pcm_tstamp_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_tstamp_mode_name';

    Function snd_pcm_state_name( state: snd_pcm_state_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_state_name';

    Function snd_pcm_dump( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_dump';

    Function snd_pcm_dump_hw_setup( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_dump_hw_setup';

    Function snd_pcm_dump_sw_setup( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_dump_sw_setup';

    Function snd_pcm_dump_setup( pcm: Psnd_pcm_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_dump_setup';

    Function snd_pcm_hw_params_dump( params: Psnd_pcm_hw_params_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hw_params_dump';

    Function snd_pcm_sw_params_dump( params: Psnd_pcm_sw_params_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_sw_params_dump';

    Function snd_pcm_status_dump( status: Psnd_pcm_status_t; out: Psnd_output_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_status_dump';

    Function snd_pcm_mmap_begin( pcm: Psnd_pcm_t; Var areas: Psnd_pcm_channel_area_t; offset, frames: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_mmap_begin';

    Function snd_pcm_mmap_commit( pcm: Psnd_pcm_t; offset, frames: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_mmap_commit';

    Function snd_pcm_mmap_writei( pcm: Psnd_pcm_t; buffer: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_mmap_writei';

    Function snd_pcm_mmap_readi( pcm: Psnd_pcm_t; buffer: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_mmap_readi';

    Function snd_pcm_mmap_writen( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_mmap_writen';

    Function snd_pcm_mmap_readn( pcm: Psnd_pcm_t; Var bufs: Pointer; size: snd_pcm_uframes_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_mmap_readn';

    Function snd_pcm_format_signed( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_signed';

    Function snd_pcm_format_unsigned( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_unsigned';

    Function snd_pcm_format_linear( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_linear';

    Function _snd_pcm_format_float( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_float';

    Function snd_pcm_format_little_endian( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_little_endian';

    Function snd_pcm_format_big_endian( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_big_endian';

    Function snd_pcm_format_cpu_endian( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_cpu_endian';

    Function snd_pcm_format_width( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_width';

    Function snd_pcm_format_physical_width( format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_physical_width';

    Function snd_pcm_build_linear_format( width, pwidth, unsignd, big_endian: LongInt ): snd_pcm_format_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_build_linear_format';

    Function snd_pcm_format_size( format: snd_pcm_format_t; samples: size_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_size';

    Function snd_pcm_format_silence( format: snd_pcm_format_t ): Byte;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_silence';

    Function snd_pcm_format_silence_16( format: snd_pcm_format_t ): Word;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_silence_16';

    Function snd_pcm_format_silence_32( format: snd_pcm_format_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_silence_32';

    Function snd_pcm_format_silence_64( format: snd_pcm_format_t ): QWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_silence_64';

    Function snd_pcm_format_set_silence( format: snd_pcm_format_t; buf: Pointer; samples: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_format_set_silence';

    Function snd_pcm_bytes_to_frames( pcm: Psnd_pcm_t; bytes: ssize_t ): snd_pcm_sframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_bytes_to_frames';

    Function snd_pcm_frames_to_bytes( pcm: Psnd_pcm_t; frames: snd_pcm_sframes_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_frames_to_bytes';

    Function snd_pcm_bytes_to_samples( pcm: Psnd_pcm_t; bytes: ssize_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_bytes_to_samples';

    Function snd_pcm_samples_to_bytes( pcm: Psnd_pcm_t; samples: Long ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_samples_to_bytes';

    Function snd_pcm_area_silence( dst_channel: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; samples: DWord; format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_area_silence';

    Function snd_pcm_areas_silence( dst_channels: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; channels: DWord; frames: snd_pcm_uframes_t; format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_areas_silence';

    Function snd_pcm_area_copy( dst_channel: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; src_channel: Psnd_pcm_channel_area_t; src_offset: snd_pcm_uframes_t; samples: DWord;
                                format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_area_copy';

    Function snd_pcm_areas_copy( dst_channels: Psnd_pcm_channel_area_t; dst_offset: snd_pcm_uframes_t; src_channels: Psnd_pcm_channel_area_t; src_offset: snd_pcm_uframes_t; channels: DWord;
                                 frames: snd_pcm_uframes_t; format: snd_pcm_format_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_areas_copy';

    Function snd_pcm_hook_get_pcm( hook: Psnd_pcm_hook_t ): Psnd_pcm_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hook_get_pcm';

    Function snd_pcm_hook_get_private( hook: Psnd_pcm_hook_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hook_get_private';

    Procedure snd_pcm_hook_set_private( hook: Psnd_pcm_hook_t; private_data: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hook_set_private';

    Function snd_pcm_hook_add( Var hookp: Psnd_pcm_hook_t; pcm: Psnd_pcm_t; _type: snd_pcm_hook_type_t; func: snd_pcm_hook_func_t; private_data: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hook_add';

    Function snd_pcm_hook_remove( hook: Psnd_pcm_hook_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_hook_remove';

    Function snd_pcm_meter_get_bufsize( pcm: Psnd_pcm_t ): snd_pcm_uframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_get_bufsize';

    Function snd_pcm_meter_get_channels( pcm: Psnd_pcm_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_get_channels';

    Function snd_pcm_meter_get_rate( pcm: Psnd_pcm_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_get_rate';

    Function snd_pcm_meter_get_now( pcm: Psnd_pcm_t ): snd_pcm_uframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_get_now';

    Function snd_pcm_meter_get_boundary( pcm: Psnd_pcm_t ): snd_pcm_uframes_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_get_boundary';

    Function snd_pcm_meter_add_scope( pcm: Psnd_pcm_t; scope: Psnd_pcm_scope_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_add_scope';

    Function snd_pcm_meter_search_scope( pcm: Psnd_pcm_t; _name: PChar ): Psnd_pcm_scope_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_meter_search_scope';

    Function snd_pcm_scope_malloc( Var ptr: Psnd_pcm_scope_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_malloc';

    Procedure snd_pcm_scope_set_ops( scope: Psnd_pcm_scope_t; val: Psnd_pcm_scope_ops_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_set_ops';

    Procedure snd_pcm_scope_set_name( scope: Psnd_pcm_scope_t; val: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_set_name';

    Function snd_pcm_scope_get_name( scope: Psnd_pcm_scope_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_get_name';

    Function snd_pcm_scope_get_callback_private( scope: Psnd_pcm_scope_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_get_callback_private';

    Procedure snd_pcm_scope_set_callback_private( scope: Psnd_pcm_scope_t; val: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_set_callback_private';

    Function snd_pcm_scope_s16_open( pcm: Psnd_pcm_t; _name: PChar; Var scopep: Psnd_pcm_scope_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_s16_open';

    Function snd_pcm_scope_s16_get_channel_buffer( scope: Psnd_pcm_scope_t; channel: DWord ): PInteger;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_pcm_scope_s16_get_channel_buffer';

    Function snd_spcm_init( pcm: Psnd_pcm_t; rate, channels: DWord; format: snd_pcm_format_t; subformat: snd_pcm_subformat_t;
                            latency: snd_spcm_latency_t; _access: snd_pcm_access_t; xrun_type: snd_spcm_xrun_type_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_spcm_init';

    Function snd_spcm_init_duplex( playback_pcm: Psnd_pcm_t; capture_pcm: Psnd_pcm_t; rate, channels: DWord; format: snd_pcm_format_t; subformat: snd_pcm_subformat_t;
                                   latency: snd_spcm_latency_t; _access: snd_pcm_access_t; xrun_type: snd_spcm_xrun_type_t; duplex_type: snd_spcm_duplex_type_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_spcm_init_duplex';

    Function snd_spcm_init_get_params( pcm: Psnd_pcm_t; Var rate: Dword; buffer_size: Psnd_pcm_uframes_t; period_size: Psnd_pcm_uframes_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_spcm_init_get_params';

(**************************************

  rawmidi.h

**************************************)

    Function snd_rawmidi_open( in_rmidi, out_rmidi: PPsnd_rawmidi_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_open';

    Function snd_rawmidi_open2( Var in_rmidi, out_rmidi: Psnd_rawmidi_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_open';

    Function snd_rawmidi_open_lconf( in_rmidi, out_rmidi: PPsnd_rawmidi_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_open_lconf';

    Function snd_rawmidi_open_lconf2( Var in_rmidi, out_rmidi: Psnd_rawmidi_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_open_lconf';

    Function snd_rawmidi_close( rmidi: Psnd_rawmidi_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_close';

    Function snd_rawmidi_poll_descriptors_count( rmidi: Psnd_rawmidi_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_poll_descriptors_count';

    Function snd_rawmidi_poll_descriptors( rmidi: Psnd_rawmidi_t; pfds: Ppollfd; space: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_poll_descriptors';

    Function snd_rawmidi_poll_descriptors_revents( rawmidi: Psnd_rawmidi_t; pfds: Ppollfd; nfds: DWord; Var revent: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_poll_descriptors_revents';

    Function _snd_rawmidi_nonblock( rmidi: Psnd_rawmidi_t; nonblock: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_nonblock';

    Function snd_rawmidi_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_sizeof';

    Function snd_rawmidi_info_alloca( Var ptr: PSnd_RawMIDI_Info_T ): LongInt;
      Begin
        Snd_RawMIDI_Info_Alloca := Snd_RawMIDI_Info_MAlloc( Ptr );
      End;

    Function snd_rawmidi_info_malloc( var ptr: Psnd_rawmidi_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_malloc';

    Procedure snd_rawmidi_info_free( obj: Psnd_rawmidi_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_free';

    Procedure snd_rawmidi_info_copy( dst, src: Psnd_rawmidi_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_copy';

    Function snd_rawmidi_info_get_device( obj: Psnd_rawmidi_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_device';

    Function snd_rawmidi_info_get_subdevice( obj: Psnd_rawmidi_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_subdevice';

    Function snd_rawmidi_info_get_stream( obj: Psnd_rawmidi_info_t ): snd_rawmidi_stream_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_stream';

    Function snd_rawmidi_info_get_card( obj: Psnd_rawmidi_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_card';

    Function snd_rawmidi_info_get_flags( obj: Psnd_rawmidi_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_flags';

    Function snd_rawmidi_info_get_id( obj: Psnd_rawmidi_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_id';

    Function snd_rawmidi_info_get_name( obj: Psnd_rawmidi_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_name';

    Function snd_rawmidi_info_get_subdevice_name( obj: Psnd_rawmidi_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_subdevice_name';

    Function snd_rawmidi_info_get_subdevices_count( obj: Psnd_rawmidi_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_subdevices_count';

    Function snd_rawmidi_info_get_subdevices_avail( obj: Psnd_rawmidi_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_get_subdevices_avail';

    Procedure snd_rawmidi_info_set_device( obj: Psnd_rawmidi_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_set_device';

    Procedure snd_rawmidi_info_set_subdevice( obj: Psnd_rawmidi_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_set_subdevice';

    Procedure snd_rawmidi_info_set_stream( obj: Psnd_rawmidi_info_t; val: snd_rawmidi_stream_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info_set_stream';

    Function snd_rawmidi_info( rmidi: Psnd_rawmidi_t; info: Psnd_rawmidi_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_info';

    Function snd_rawmidi_params_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_sizeof';

    Function snd_rawmidi_params_alloca( Var ptr: PSnd_RawMIDI_Params_T ): LongInt;
      Begin
        Snd_RawMIDI_Params_Alloca := Snd_RawMIDI_Params_MAlloc( Ptr );
      End;

    Function snd_rawmidi_params_malloc( Var ptr: Psnd_rawmidi_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_malloc';

    Procedure snd_rawmidi_params_free( obj: Psnd_rawmidi_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_free';

    Procedure snd_rawmidi_params_copy( dst, src: Psnd_rawmidi_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_copy';

    Function snd_rawmidi_params_set_buffer_size( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t; val: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_set_buffer_size';

    Function snd_rawmidi_params_get_buffer_size( params: Psnd_rawmidi_params_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_get_buffer_size';

    Function snd_rawmidi_params_set_avail_min( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t; val: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_set_avail_min';

    Function snd_rawmidi_params_get_avail_min( params: Psnd_rawmidi_params_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_get_avail_min';

    Function snd_rawmidi_params_set_no_active_sensing( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t; val: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_set_no_active_sensing';

    Function snd_rawmidi_params_get_no_active_sensing( params: Psnd_rawmidi_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_get_no_active_sensing';

    Function snd_rawmidi_params( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params';

    Function snd_rawmidi_params_current( rmidi: Psnd_rawmidi_t; params: Psnd_rawmidi_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_params_current';

    Function snd_rawmidi_status_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_sizeof';

    Function snd_rawmidi_status_alloca( Var ptr: PSnd_RawMIDI_Status_T ): LongInt;
      Begin
        Snd_RawMIDI_Status_Alloca := Snd_RawMIDI_Status_MAlloc( Ptr );
      End;

    Function snd_rawmidi_status_malloc( Var ptr: Psnd_rawmidi_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_malloc';

    Procedure snd_rawmidi_status_free( obj: Psnd_rawmidi_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_free';

    Procedure snd_rawmidi_status_copy( dst, src: Psnd_rawmidi_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_copy';

    Procedure snd_rawmidi_status_get_tstamp( obj: Psnd_rawmidi_status_t; ptr: Psnd_htimestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_get_tstamp';

    Function snd_rawmidi_status_get_avail( obj: Psnd_rawmidi_status_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_get_avail';

    Function snd_rawmidi_status_get_xruns( obj: Psnd_rawmidi_status_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status_get_xruns';

    Function snd_rawmidi_status( rmidi: Psnd_rawmidi_t; status: Psnd_rawmidi_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_status';

    Function snd_rawmidi_drain( rmidi: Psnd_rawmidi_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_drain';

    Function snd_rawmidi_drop( rmidi: Psnd_rawmidi_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_drop';

    Function snd_rawmidi_write( rmidi: Psnd_rawmidi_t; buffer: Pointer; size: size_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_write';

    Function snd_rawmidi_read( rmidi: Psnd_rawmidi_t; buffer: Pointer; size: size_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_read';

    Function snd_rawmidi_name( rmidi: Psnd_rawmidi_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_name';

    Function snd_rawmidi_type( rmidi: Psnd_rawmidi_t ): snd_rawmidi_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_type';

    Function snd_rawmidi_stream( rawmidi: Psnd_rawmidi_t ): snd_rawmidi_stream_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_rawmidi_stream';

(***************************************

    timer.h

***************************************)

    Function snd_timer_query_open( Var handle: Psnd_timer_query_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_open';

    Function snd_timer_query_open_lconf( Var handle: Psnd_timer_query_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_open_lconf';

    Function snd_timer_query_close( handle: Psnd_timer_query_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_close';

    Function snd_timer_query_next_device( handle: Psnd_timer_query_t; tid: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_next_device';

    Function snd_timer_query_info( handle: Psnd_timer_query_t; info: Psnd_timer_ginfo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_info';

    Function snd_timer_query_params( handle: Psnd_timer_query_t; params: Psnd_timer_gparams_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_params';

    Function snd_timer_query_status( handle: Psnd_timer_query_t; status: Psnd_timer_gstatus_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_query_status';

    Function snd_timer_open( Var handle: Psnd_timer_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_open';

    Function snd_timer_open_lconf( Var handle: Psnd_timer_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_open_lconf';

    Function snd_timer_close( handle: Psnd_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_close';

    Function snd_async_add_timer_handler( Var handler: Psnd_async_handler_t; timer: Psnd_timer_t; callback: snd_async_callback_t; private_data: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_add_timer_handler';

    Function snd_async_handler_get_timer( handler: Psnd_async_handler_t ): Psnd_timer_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_handler_get_timer';

    Function snd_timer_poll_descriptors_count( handle: Psnd_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_poll_descriptors_count';

    Function snd_timer_poll_descriptors( handle: Psnd_timer_t; pfds: Ppollfd; space: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_poll_descriptors';

    Function snd_timer_poll_descriptors_revents( timer: Psnd_timer_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_poll_descriptors_revents';

    Function snd_timer_info( handle: Psnd_timer_t; timer: Psnd_timer_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info';

    Function snd_timer_params( handle: Psnd_timer_t; params: Psnd_timer_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params';

    Function snd_timer_status( handle: Psnd_timer_t; status: Psnd_timer_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status';

    Function snd_timer_start( handle: Psnd_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_start';

    Function snd_timer_stop( handle: Psnd_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_stop';

    Function snd_timer_continue( handle: Psnd_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_continue';

    Function snd_timer_read( handle: Psnd_timer_t; buffer:Pointer; size:size_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_read';

    Function snd_timer_id_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_sizeof';

    Function snd_timer_id_alloca( Var ptr: PSnd_Timer_ID_T ): LongInt;
      Begin
        Snd_Timer_ID_Alloca := Snd_Timer_ID_MAlloc( Ptr );
      End;

    Function snd_timer_id_malloc( Var ptr: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_malloc';

    Procedure snd_timer_id_free( obj: Psnd_timer_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_free';

    Procedure snd_timer_id_copy( dst, src: Psnd_timer_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_copy';

    Procedure snd_timer_id_set_class( id: Psnd_timer_id_t; dev_class: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_set_class';

    Function snd_timer_id_get_class( id: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_get_class';

    Procedure snd_timer_id_set_sclass( id: Psnd_timer_id_t; dev_sclass: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_set_sclass';

    Function snd_timer_id_get_sclass( id: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_get_sclass';

    Procedure snd_timer_id_set_card( id: Psnd_timer_id_t; card: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_set_card';

    Function snd_timer_id_get_card( id: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_get_card';

    Procedure snd_timer_id_set_device( id: Psnd_timer_id_t; device: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_set_device';

    Function snd_timer_id_get_device( id: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_get_device';

    Procedure snd_timer_id_set_subdevice( id: Psnd_timer_id_t; subdevice: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_set_subdevice';

    Function snd_timer_id_get_subdevice( id: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_id_get_subdevice';

    Function snd_timer_ginfo_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_sizeof';

    Function snd_timer_ginfo_alloca( Var ptr: PSnd_Timer_GInfo_T ): LongInt;
      Begin
        Snd_Timer_GInfo_Alloca := Snd_Timer_GInfo_MAlloc( Ptr );
      End;

    Function snd_timer_ginfo_malloc( Var ptr: Psnd_timer_ginfo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_malloc';

    Procedure snd_timer_ginfo_free( obj: Psnd_timer_ginfo_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_free';

    Procedure snd_timer_ginfo_copy( dst, src: Psnd_timer_ginfo_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_copy';

    Function snd_timer_ginfo_set_tid( obj: Psnd_timer_ginfo_t; tid: Psnd_timer_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_set_tid';

    Function snd_timer_ginfo_get_tid( obj: Psnd_timer_ginfo_t ): Psnd_timer_id_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_tid';

    Function snd_timer_ginfo_get_flags( obj: Psnd_timer_ginfo_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_flags';

    Function snd_timer_ginfo_get_card( obj: Psnd_timer_ginfo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_card';

    Function snd_timer_ginfo_get_id( obj: Psnd_timer_ginfo_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_id';

    Function snd_timer_ginfo_get_name( obj: Psnd_timer_ginfo_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_name';

    Function snd_timer_ginfo_get_resolution( obj: Psnd_timer_ginfo_t ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_resolution';

    Function snd_timer_ginfo_get_resolution_min( obj: Psnd_timer_ginfo_t ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_resolution_min';

    Function snd_timer_ginfo_get_resolution_max( obj: Psnd_timer_ginfo_t ): ULong;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_resolution_max';

    Function snd_timer_ginfo_get_clients( obj: Psnd_timer_ginfo_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_ginfo_get_clients';

    Function snd_timer_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_sizeof';

    Function snd_timer_info_alloca( Var ptr: PSnd_Timer_Info_T ): LongInt;
      Begin
        Snd_Timer_Info_Alloca := Snd_Timer_Info_MAlloc( Ptr );
      End;

    Function snd_timer_info_malloc( Var ptr: Psnd_timer_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_malloc';

    Procedure snd_timer_info_free( obj: Psnd_timer_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_free';

    Procedure snd_timer_info_copy( dst, src: Psnd_timer_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_copy';

    Function snd_timer_info_is_slave( info: Psnd_timer_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_is_slave';

    Function snd_timer_info_get_card( info: Psnd_timer_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_get_card';

    Function snd_timer_info_get_id( info: Psnd_timer_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_get_id';

    Function snd_timer_info_get_name( info: Psnd_timer_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_get_name';

    Function snd_timer_info_get_resolution( info: Psnd_timer_info_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_get_resolution';

    Function snd_timer_params_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_sizeof';

    Function snd_timer_params_alloca( Var ptr: PSnd_Timer_Params_T ): LongInt;
      Begin
        Snd_Timer_Params_Alloca := Snd_Timer_Params_MAlloc( Ptr );
      End;

    Function snd_timer_params_malloc( Var ptr: Psnd_timer_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_malloc';

    Procedure snd_timer_params_free( obj: Psnd_timer_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_free';

    Procedure snd_timer_params_copy( dst, src: Psnd_timer_params_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_copy';

    Function snd_timer_params_set_auto_start( params: Psnd_timer_params_t; auto_start: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_set_auto_start';

    Function snd_timer_params_get_auto_start( params: Psnd_timer_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_get_auto_start';

    Function snd_timer_params_set_exclusive( params: Psnd_timer_params_t; exclusive: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_set_exclusive';

    Function snd_timer_params_get_exclusive( params: Psnd_timer_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_get_exclusive';

    Function snd_timer_params_set_early_event( params: Psnd_timer_params_t; early_event: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_set_early_event';

    Function snd_timer_params_get_early_event( params: Psnd_timer_params_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_get_early_event';

    Procedure snd_timer_params_set_ticks( params: Psnd_timer_params_t; ticks: Long );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_set_ticks';

    Function snd_timer_params_get_ticks( params: Psnd_timer_params_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_get_ticks';

    Procedure snd_timer_params_set_queue_size( params: Psnd_timer_params_t; queue_size: Long );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_set_queue_size';

    Function snd_timer_params_get_queue_size( params: Psnd_timer_params_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_get_queue_size';

    Procedure snd_timer_params_set_filter( params: Psnd_timer_params_t; filter: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_set_filter';

    Function snd_timer_params_get_filter( params: Psnd_timer_params_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_params_get_filter';

    Function snd_timer_status_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_sizeof';

    Function snd_timer_status_alloca( Var ptr: PSnd_Timer_Status_T ): LongInt;
      Begin
        Snd_Timer_Status_Alloca := Snd_Timer_Status_MAlloc( Ptr );
      End;

    Function snd_timer_status_malloc( Var ptr: Psnd_timer_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_malloc';

    Procedure snd_timer_status_free( obj: Psnd_timer_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_free';

    Procedure snd_timer_status_copy( dst, src: Psnd_timer_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_copy';

    Function snd_timer_status_get_timestamp( status: Psnd_timer_status_t ): snd_htimestamp_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_get_timestamp';

    Function snd_timer_status_get_resolution( status: Psnd_timer_status_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_get_resolution';

    Function snd_timer_status_get_lost( status: Psnd_timer_status_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_get_lost';

    Function snd_timer_status_get_overrun( status: Psnd_timer_status_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_get_overrun';

    Function snd_timer_status_get_queue( status: Psnd_timer_status_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_status_get_queue';

    Function snd_timer_info_get_ticks( info: Psnd_timer_info_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_timer_info_get_ticks';

(**************************************

    hwdep.h

**************************************)

    Function snd_hwdep_open( Var hwdep: Psnd_hwdep_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_open';

    Function snd_hwdep_close( hwdep: Psnd_hwdep_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_close';

    Function snd_hwdep_poll_descriptors( hwdep: Psnd_hwdep_t; pfds: Ppollfd; space: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_poll_descriptors';

    Function snd_hwdep_poll_descriptors_count( hwdep: Psnd_hwdep_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_poll_descriptors_count';

    Function snd_hwdep_poll_descriptors_revents( hwdep: Psnd_hwdep_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_poll_descriptors_revents';

    Function snd_hwdep_nonblock( hwdep: Psnd_hwdep_t; nonblock: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_nonblock';

    Function snd_hwdep_info( hwdep: Psnd_hwdep_t; info: Psnd_hwdep_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info';

    Function snd_hwdep_dsp_status( hwdep: Psnd_hwdep_t; status: Psnd_hwdep_dsp_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status';

    Function snd_hwdep_dsp_load( hwdep: Psnd_hwdep_t; block: Psnd_hwdep_dsp_image_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_load';

    Function snd_hwdep_ioctl( hwdep: Psnd_hwdep_t; request: DWord; arg: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_ioctl';

    Function snd_hwdep_write( hwdep: Psnd_hwdep_t; buffer: Pointer; size: size_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_write';

    Function snd_hwdep_read( hwdep: Psnd_hwdep_t; buffer: Pointer; size: size_t ): ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_read';

    Function snd_hwdep_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_sizeof';

    Function snd_hwdep_info_alloca( Var ptr: PSnd_HWDep_Info_T ): LongInt;
      Begin
        Snd_HWDep_Info_Alloca := Snd_HWDep_Info_MAlloc( Ptr );
      End;

    Function snd_hwdep_info_malloc( Var ptr: Psnd_hwdep_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_malloc';

    Procedure snd_hwdep_info_free( obj: Psnd_hwdep_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_free';

    Procedure snd_hwdep_info_copy( dst, src: Psnd_hwdep_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_copy';

    Function snd_hwdep_info_get_device( obj: Psnd_hwdep_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_get_device';

    Function snd_hwdep_info_get_card( obj: Psnd_hwdep_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_get_card';

    Function snd_hwdep_info_get_id( obj :Psnd_hwdep_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_get_id';

    Function snd_hwdep_info_get_name( obj: Psnd_hwdep_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_get_name';

    Function snd_hwdep_info_get_iface( obj: Psnd_hwdep_info_t ): snd_hwdep_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_get_iface';

    Procedure snd_hwdep_info_set_device( obj: Psnd_hwdep_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_info_set_device';

    Function snd_hwdep_dsp_status_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_sizeof';

    Function snd_hwdep_dsp_status_alloca( Var ptr: PSnd_HWDep_Dsp_Status_T ): LongInt;
      Begin
        Snd_HWDep_Dsp_Status_Alloca := Snd_HWDep_Dsp_Status_MAlloc( Ptr );
      End;

    Function snd_hwdep_dsp_status_malloc( Var ptr: Psnd_hwdep_dsp_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_malloc';

    Procedure snd_hwdep_dsp_status_free( obj: Psnd_hwdep_dsp_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_free';

    Procedure snd_hwdep_dsp_status_copy( dst, src: Psnd_hwdep_dsp_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_copy';

    Function snd_hwdep_dsp_status_get_version( obj: Psnd_hwdep_dsp_status_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_get_version';

    Function snd_hwdep_dsp_status_get_id( obj: Psnd_hwdep_dsp_status_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_get_id';

    Function snd_hwdep_dsp_status_get_num_dsps( obj: Psnd_hwdep_dsp_status_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_get_num_dsps';

    Function snd_hwdep_dsp_status_get_dsp_loaded( obj: Psnd_hwdep_dsp_status_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_get_dsp_loaded';

    Function snd_hwdep_dsp_status_get_chip_ready( obj: Psnd_hwdep_dsp_status_t): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_status_get_chip_ready';

    Function snd_hwdep_dsp_image_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_sizeof';

    Function snd_hwdep_dsp_image_alloca( Var ptr: PSnd_HWDep_Dsp_Image_T ): LongInt;
      Begin
        Snd_HWDep_Dsp_Image_Alloca := Snd_HWDep_Dsp_Image_MAlloc( Ptr );
      End;

    Function snd_hwdep_dsp_image_malloc( Var ptr: Psnd_hwdep_dsp_image_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_malloc';

    Procedure snd_hwdep_dsp_image_free( obj: Psnd_hwdep_dsp_image_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_free';

    Procedure snd_hwdep_dsp_image_copy( dst, src: Psnd_hwdep_dsp_image_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_copy';

    Function snd_hwdep_dsp_image_get_index( obj: Psnd_hwdep_dsp_image_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_get_index';

    Function snd_hwdep_dsp_image_get_name( obj: Psnd_hwdep_dsp_image_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_get_name';

    Function snd_hwdep_dsp_image_get_image( obj: Psnd_hwdep_dsp_image_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_get_image';

    Function snd_hwdep_dsp_image_get_length( obj: Psnd_hwdep_dsp_image_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_get_length';

    Procedure snd_hwdep_dsp_image_set_index( obj: Psnd_hwdep_dsp_image_t; _index: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_set_index';

    Procedure snd_hwdep_dsp_image_set_name( obj: Psnd_hwdep_dsp_image_t; _name: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_set_name';

    Procedure snd_hwdep_dsp_image_set_image( obj: Psnd_hwdep_dsp_image_t; buffer: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_set_image';

    Procedure snd_hwdep_dsp_image_set_length( obj: Psnd_hwdep_dsp_image_t; length: size_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hwdep_dsp_image_set_length';

(**************************************

  control.h

**************************************)

    Function snd_card_load( card: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_card_load';

    Function snd_card_next( Var card: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_card_next';

    Function snd_card_get_index( name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_card_get_index';

    Function snd_card_get_name( card: LongInt; Var _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_card_get_name';

    Function snd_card_get_longname( card: LongInt; Var _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_card_get_longname';

    Function snd_device_name_hint( card: LongInt; iface: PChar; Var hints: Ppointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_device_name_hint';

    Function snd_device_name_free_hint( hints: Ppointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_device_name_free_hint';

    Function snd_device_name_get_hint( hint: Pointer; id: PChar ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_device_name_get_hint';

    Function snd_ctl_open( Var ctl: Psnd_ctl_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_open';

    Function snd_ctl_open_lconf( Var ctl: Psnd_ctl_t; _name: PChar; mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_open_lconf';

    Function snd_ctl_open_fallback( Var ctl: Psnd_ctl_t; root: Psnd_config_t; _name, orig_name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_open_fallback';

    Function snd_ctl_close( ctl: Psnd_ctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_close';

    Function _snd_ctl_nonblock( ctl: Psnd_ctl_t; nonblock: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_nonblock';

    Function Snd_Ctl_Abort( Ctl: PSnd_Ctl_T ): LongInt;
      Begin
        Snd_Ctl_Abort := _Snd_Ctl_NonBlock( Ctl, 2 );
      End;

    Function Snd_Async_Add_Ctl_Handler( Var Handler: PSnd_Async_Handler_T; Ctl: PSnd_Ctl_T; callback: Snd_Async_Callback_T; Private_Data: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_add_ctl_handler';

    Function snd_async_handler_get_ctl( handler: Psnd_async_handler_t ): Psnd_ctl_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_async_handler_get_ctl';

    Function snd_ctl_poll_descriptors_count( ctl: Psnd_ctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_poll_descriptors_count';

    Function snd_ctl_poll_descriptors( ctl: Psnd_ctl_t; pfds: Ppollfd; space: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_poll_descriptors';

    Function snd_ctl_poll_descriptors_revents( ctl: Psnd_ctl_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_poll_descriptors_revents';

    Function snd_ctl_subscribe_events( ctl: Psnd_ctl_t; subscribe: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_subscribe_events';

    Function snd_ctl_card_info( ctl: Psnd_ctl_t; info: Psnd_ctl_card_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info';

    Function snd_ctl_elem_list( ctl: Psnd_ctl_t; list: Psnd_ctl_elem_list_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list';

    Function snd_ctl_elem_info( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info';

    Function snd_ctl_elem_read( ctl: Psnd_ctl_t; data: Psnd_ctl_elem_value_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_read';

    Function snd_ctl_elem_write( ctl: Psnd_ctl_t; data: Psnd_ctl_elem_value_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_write';

    Function snd_ctl_elem_lock( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_lock';

    Function snd_ctl_elem_unlock( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_unlock';

    Function snd_ctl_elem_tlv_read( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var tlv: DWord; tlv_size: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_tlv_read';

    Function snd_ctl_elem_tlv_write( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var tlv: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_tlv_write';

    Function snd_ctl_elem_tlv_command( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var tlv: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_tlv_command';

    Function snd_ctl_hwdep_next_device( ctl: Psnd_ctl_t; device: PLongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_hwdep_next_device';

    Function snd_ctl_hwdep_info( ctl: Psnd_ctl_t; info: Psnd_hwdep_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_hwdep_info';

    Function snd_ctl_pcm_next_device( ctl: Psnd_ctl_t; Var device: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_pcm_next_device';

    Function snd_ctl_pcm_info( ctl: Psnd_ctl_t; info: Psnd_pcm_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_pcm_info';

    Function snd_ctl_pcm_prefer_subdevice( ctl: Psnd_ctl_t; subdev: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_pcm_prefer_subdevice';

    Function snd_ctl_rawmidi_next_device( ctl: Psnd_ctl_t; Var device: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_rawmidi_next_device';

    Function snd_ctl_rawmidi_info( Var ctl: snd_ctl_t; info: Psnd_rawmidi_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_rawmidi_info';

    Function snd_ctl_rawmidi_prefer_subdevice( ctl: Psnd_ctl_t; subdev: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_rawmidi_prefer_subdevice';

    Function snd_ctl_set_power_state( ctl: Psnd_ctl_t; state: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_set_power_state';

    Function snd_ctl_get_power_state( ctl: Psnd_ctl_t; Var state: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_get_power_state';

    Function snd_ctl_read( ctl: Psnd_ctl_t; event: Psnd_ctl_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_read';

    Function snd_ctl_wait( ctl: Psnd_ctl_t; timeout: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_wait';

    Function snd_ctl_name( ctl: Psnd_ctl_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_name';

    Function snd_ctl_type( ctl: Psnd_ctl_t ): snd_ctl_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_type';

    Function snd_ctl_elem_type_name( _type: snd_ctl_elem_type_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_type_name';

    Function snd_ctl_elem_iface_name( iface: snd_ctl_elem_iface_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_iface_name';

    Function snd_ctl_event_type_name( _type: snd_ctl_event_type_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_type_name';

    Function snd_ctl_event_elem_get_mask( obj: Psnd_ctl_event_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_mask';

    Function snd_ctl_event_elem_get_numid( obj: Psnd_ctl_event_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_numid';

    Procedure snd_ctl_event_elem_get_id( obj: Psnd_ctl_event_t; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_id';

    Function snd_ctl_event_elem_get_interface( obj: Psnd_ctl_event_t ): snd_ctl_elem_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_interface';

    Function snd_ctl_event_elem_get_device( obj: Psnd_ctl_event_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_device';

    Function snd_ctl_event_elem_get_subdevice( obj: Psnd_ctl_event_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_subdevice';

    Function snd_ctl_event_elem_get_name( obj: Psnd_ctl_event_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_name';

    Function snd_ctl_event_elem_get_index( obj: Psnd_ctl_event_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_elem_get_index';

    Function snd_ctl_elem_list_alloc_space( obj: Psnd_ctl_elem_list_t; entries: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_alloc_space';

    Procedure snd_ctl_elem_list_free_space( obj: Psnd_ctl_elem_list_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_free_space';

    Function snd_ctl_ascii_elem_id_get( id: Psnd_ctl_elem_id_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_ascii_elem_id_get';

    Function snd_ctl_ascii_elem_id_parse( dst: Psnd_ctl_elem_id_t; str: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_ascii_elem_id_parse';

    Function snd_ctl_ascii_value_parse( handle: Psnd_ctl_t; dst: Psnd_ctl_elem_value_t; info: Psnd_ctl_elem_info_t; value: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_ascii_value_parse';

    Function snd_ctl_elem_id_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_sizeof';

    Function snd_ctl_elem_id_alloca( Var ptr: PSnd_Ctl_Elem_ID_T ): LongInt;
      Begin
        Snd_Ctl_Elem_ID_Alloca := Snd_Ctl_Elem_ID_MAlloc( Ptr );
      End;

    Function snd_ctl_elem_id_malloc( Var ptr: Psnd_ctl_elem_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_malloc';

    Procedure snd_ctl_elem_id_free( obj: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_free';

    Procedure snd_ctl_elem_id_clear( obj: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_clear';

    Procedure snd_ctl_elem_id_copy( dst, src: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_copy';

    Function snd_ctl_elem_id_get_numid( obj: Psnd_ctl_elem_id_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_get_numid';

    Function snd_ctl_elem_id_get_interface( obj: Psnd_ctl_elem_id_t ): snd_ctl_elem_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_get_interface';

    Function snd_ctl_elem_id_get_device( obj: Psnd_ctl_elem_id_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_get_device';

    Function snd_ctl_elem_id_get_subdevice( obj: Psnd_ctl_elem_id_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_get_subdevice';

    Function snd_ctl_elem_id_get_name( obj: Psnd_ctl_elem_id_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_get_name';

    Function snd_ctl_elem_id_get_index( obj :Psnd_ctl_elem_id_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_get_index';

    Procedure snd_ctl_elem_id_set_numid( obj: Psnd_ctl_elem_id_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_set_numid';

    Procedure snd_ctl_elem_id_set_interface( obj: Psnd_ctl_elem_id_t; val: snd_ctl_elem_iface_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_set_interface';

    Procedure snd_ctl_elem_id_set_device( obj: Psnd_ctl_elem_id_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_set_device';

    Procedure snd_ctl_elem_id_set_subdevice( obj: Psnd_ctl_elem_id_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_set_subdevice';

    Procedure snd_ctl_elem_id_set_name( obj: Psnd_ctl_elem_id_t; val: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_set_name';

    Procedure snd_ctl_elem_id_set_index( obj: Psnd_ctl_elem_id_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_id_set_index';

    Function snd_ctl_card_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_sizeof';

    Function snd_ctl_card_info_alloca( Var ptr: PSnd_Ctl_Card_Info_T ): LongInt;
      Begin
        Snd_Ctl_Card_Info_Alloca := Snd_Ctl_Card_Info_MAlloc( Ptr );
      End;

    Function snd_ctl_card_info_malloc( Var ptr: Psnd_ctl_card_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_malloc';

    Procedure snd_ctl_card_info_free( obj: Psnd_ctl_card_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_free';

    Procedure snd_ctl_card_info_clear( obj: Psnd_ctl_card_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_clear';

    Procedure snd_ctl_card_info_copy( dst, src: Psnd_ctl_card_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_copy';

    Function snd_ctl_card_info_get_card( obj: Psnd_ctl_card_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_card';

    Function snd_ctl_card_info_get_id( obj: Psnd_ctl_card_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_id';

    Function snd_ctl_card_info_get_driver( obj: Psnd_ctl_card_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_driver';

    Function snd_ctl_card_info_get_name( obj: Psnd_ctl_card_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_name';

    Function snd_ctl_card_info_get_longname( obj: Psnd_ctl_card_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_longname';

    Function snd_ctl_card_info_get_mixername( obj: Psnd_ctl_card_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_mixername';

    Function snd_ctl_card_info_get_components( obj: Psnd_ctl_card_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_card_info_get_components';

    Function snd_ctl_event_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_sizeof';

    Function snd_ctl_event_alloca( Var ptr: PSnd_Ctl_Event_T ): LongInt;
      Begin
        Snd_Ctl_Event_Alloca := Snd_Ctl_Event_MAlloc( Ptr );
      End;

    Function snd_ctl_event_malloc( Var ptr: Psnd_ctl_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_malloc';

    Procedure snd_ctl_event_free( obj: Psnd_ctl_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_free';

    Procedure snd_ctl_event_clear( obj: Psnd_ctl_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_clear';

    Procedure snd_ctl_event_copy( dst: Psnd_ctl_event_t; src: Psnd_ctl_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_copy';

    Function snd_ctl_event_get_type( obj: Psnd_ctl_event_t ): snd_ctl_event_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_event_get_type';

    Function snd_ctl_elem_list_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_sizeof';

    Function snd_ctl_elem_list_alloca( Var ptr: PSnd_Ctl_Elem_List_T ): LongInt;
      Begin
        Snd_Ctl_Elem_List_Alloca := Snd_Ctl_Elem_List_MAlloc( Ptr );
      End;

    Function snd_ctl_elem_list_malloc( Var ptr: Psnd_ctl_elem_list_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_malloc';

    Procedure snd_ctl_elem_list_free( obj: Psnd_ctl_elem_list_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_free';

    Procedure snd_ctl_elem_list_clear( obj: Psnd_ctl_elem_list_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_clear';

    Procedure snd_ctl_elem_list_copy( dst, src: Psnd_ctl_elem_list_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_copy';

    Procedure snd_ctl_elem_list_set_offset( obj: Psnd_ctl_elem_list_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_set_offset';

    Function snd_ctl_elem_list_get_used( obj: Psnd_ctl_elem_list_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_used';

    Function snd_ctl_elem_list_get_count( obj: Psnd_ctl_elem_list_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_count';

    Procedure snd_ctl_elem_list_get_id( obj: Psnd_ctl_elem_list_t; idx: DWord; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_id';

    Function snd_ctl_elem_list_get_numid( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_numid';

    Function snd_ctl_elem_list_get_interface( obj: Psnd_ctl_elem_list_t; idx: DWord ): snd_ctl_elem_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_interface';

    Function snd_ctl_elem_list_get_device( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_device';

    Function snd_ctl_elem_list_get_subdevice( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_subdevice';

    Function snd_ctl_elem_list_get_name( obj: Psnd_ctl_elem_list_t; idx: DWord ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_name';

    Function snd_ctl_elem_list_get_index( obj: Psnd_ctl_elem_list_t; idx: DWord ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_list_get_index';

    Function snd_ctl_elem_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_sizeof';

    Function snd_ctl_elem_info_alloca( Var ptr: PSnd_Ctl_Elem_Info_T ): LongInt;
      Begin
        Snd_Ctl_Elem_Info_Alloca := Snd_Ctl_Elem_Info_MAlloc( Ptr );
      End;

    Function snd_ctl_elem_info_malloc( Var ptr: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_malloc';

    Procedure snd_ctl_elem_info_free( obj: Psnd_ctl_elem_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_free';

    Procedure snd_ctl_elem_info_clear( obj: Psnd_ctl_elem_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_clear';

    Procedure snd_ctl_elem_info_copy (dst, src: Psnd_ctl_elem_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_copy';

    Function snd_ctl_elem_info_get_type( obj: Psnd_ctl_elem_info_t ): snd_ctl_elem_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_type';

    Function snd_ctl_elem_info_is_readable( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_readable';

    Function snd_ctl_elem_info_is_writable( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_writable';

    Function snd_ctl_elem_info_is_volatile( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_volatile';

    Function snd_ctl_elem_info_is_inactive( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_inactive';

    Function snd_ctl_elem_info_is_locked( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_locked';

    Function snd_ctl_elem_info_is_tlv_readable( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_tlv_readable';

    Function snd_ctl_elem_info_is_tlv_writable( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_tlv_writable';

    Function snd_ctl_elem_info_is_tlv_commandable( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_tlv_commandable';

    Function snd_ctl_elem_info_is_owner( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_owner';

    Function snd_ctl_elem_info_is_user( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_is_user';

    Function snd_ctl_elem_info_get_owner( obj: Psnd_ctl_elem_info_t ): pid_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_owner';

    Function snd_ctl_elem_info_get_count( obj: Psnd_ctl_elem_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_count';

    Function snd_ctl_elem_info_get_min( obj: Psnd_ctl_elem_info_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_min';

    Function snd_ctl_elem_info_get_max( obj: Psnd_ctl_elem_info_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_max';

    Function snd_ctl_elem_info_get_step( obj: Psnd_ctl_elem_info_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_step';

    Function snd_ctl_elem_info_get_min64( obj: Psnd_ctl_elem_info_t ): Int64;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_min64';

    Function snd_ctl_elem_info_get_max64( obj: Psnd_ctl_elem_info_t ): Int64;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_max64';

    Function snd_ctl_elem_info_get_step64( obj: Psnd_ctl_elem_info_t ): Int64;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_step64';

    Function snd_ctl_elem_info_get_items( obj: Psnd_ctl_elem_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_items';

    Procedure snd_ctl_elem_info_set_item( obj: Psnd_ctl_elem_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_item';

    Function snd_ctl_elem_info_get_item_name( obj: Psnd_ctl_elem_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_item_name';

    Function snd_ctl_elem_info_get_dimensions( obj: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_dimensions';

    Function snd_ctl_elem_info_get_dimension( obj: Psnd_ctl_elem_info_t; idx: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_dimension';

{$IfDef New}

    Function snd_ctl_elem_info_set_dimension( info: Psnd_ctl_elem_info_t; dimension: Dimension_Type ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_dimension';

{$EndIf}

    Procedure snd_ctl_elem_info_get_id( obj: Psnd_ctl_elem_info_t; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_id';

    Function snd_ctl_elem_info_get_numid( obj: Psnd_ctl_elem_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_numid';

    Function snd_ctl_elem_info_get_interface( obj: Psnd_ctl_elem_info_t ): snd_ctl_elem_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_interface';

    Function snd_ctl_elem_info_get_device( obj: Psnd_ctl_elem_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_device';

    Function snd_ctl_elem_info_get_subdevice( obj: Psnd_ctl_elem_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_subdevice';

    Function snd_ctl_elem_info_get_name( obj: Psnd_ctl_elem_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_name';

    Function snd_ctl_elem_info_get_index( obj: Psnd_ctl_elem_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_get_index';

    Procedure snd_ctl_elem_info_set_id( obj: Psnd_ctl_elem_info_t; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_id';

    Procedure snd_ctl_elem_info_set_numid( obj: Psnd_ctl_elem_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_numid';

    Procedure snd_ctl_elem_info_set_interface( obj: Psnd_ctl_elem_info_t; val: snd_ctl_elem_iface_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_interface';

    Procedure snd_ctl_elem_info_set_device( obj: Psnd_ctl_elem_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_device';

    Procedure snd_ctl_elem_info_set_subdevice( obj: Psnd_ctl_elem_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_subdevice';

    Procedure snd_ctl_elem_info_set_name( obj: Psnd_ctl_elem_info_t; val: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_name';

    Procedure snd_ctl_elem_info_set_index( obj: Psnd_ctl_elem_info_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_info_set_index';

{$IfDef New}

    Function snd_ctl_add_integer_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord; min, max, step: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_add_integer_elem_set';

    Function snd_ctl_add_integer64_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord; min, max, step: Int64 ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_add_integer64_elem_set';

    Function snd_ctl_add_boolean_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_add_boolean_elem_set';

    Function snd_ctl_add_enumerated_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count, items: DWord; Var labels: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_add_enumerated_elem_set';

    Function snd_ctl_add_bytes_elem_set( ctl: Psnd_ctl_t; info: Psnd_ctl_elem_info_t; element_count, member_count: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_add_bytes_elem_set';

{$EndIf}

    Function snd_ctl_elem_add_integer( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count: DWord; imin, imax, istep: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_add_integer';

    Function snd_ctl_elem_add_integer64( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count: DWord; imin, imax, istep: Int64 ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_add_integer64';

    Function snd_ctl_elem_add_boolean( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_add_boolean';

    Function snd_ctl_elem_add_enumerated( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; count, items: DWord; Var names: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_add_enumerated';

    Function snd_ctl_elem_add_iec958( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_add_iec958';

    Function snd_ctl_elem_remove( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_remove';

    Function snd_ctl_elem_value_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_sizeof';

    Function snd_ctl_elem_value_alloca( Var ptr: PSnd_Ctl_Elem_Value_T ): LongInt;
      Begin
        Snd_Ctl_Elem_Value_Alloca := Snd_Ctl_Elem_Value_MAlloc( Ptr );
      End;

    Function snd_ctl_elem_value_malloc( Var ptr: Psnd_ctl_elem_value_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_malloc';

    Procedure snd_ctl_elem_value_free( obj: Psnd_ctl_elem_value_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_free';

    Procedure snd_ctl_elem_value_clear( obj: Psnd_ctl_elem_value_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_clear';

    Procedure snd_ctl_elem_value_copy( dst, src: Psnd_ctl_elem_value_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_copy';

    Function snd_ctl_elem_value_compare( left, right: Psnd_ctl_elem_value_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_compare';

    Procedure snd_ctl_elem_value_get_id( obj: Psnd_ctl_elem_value_t; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_id';

    Function snd_ctl_elem_value_get_numid( obj: Psnd_ctl_elem_value_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_numid';

    Function snd_ctl_elem_value_get_interface( obj: Psnd_ctl_elem_value_t ): snd_ctl_elem_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_interface';

    Function snd_ctl_elem_value_get_device( obj: Psnd_ctl_elem_value_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_device';

    Function snd_ctl_elem_value_get_subdevice( obj: Psnd_ctl_elem_value_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_subdevice';

    Function snd_ctl_elem_value_get_name( obj: Psnd_ctl_elem_value_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_name';

    Function snd_ctl_elem_value_get_index( obj: Psnd_ctl_elem_value_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_index';

    Procedure snd_ctl_elem_value_set_id( obj: Psnd_ctl_elem_value_t; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_id';

    Procedure snd_ctl_elem_value_set_numid( obj: Psnd_ctl_elem_value_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_numid';

    Procedure snd_ctl_elem_value_set_interface( obj: Psnd_ctl_elem_value_t; val: snd_ctl_elem_iface_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_interface';

    Procedure snd_ctl_elem_value_set_device( obj: Psnd_ctl_elem_value_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_device';

    Procedure snd_ctl_elem_value_set_subdevice( obj: Psnd_ctl_elem_value_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_subdevice';

    Procedure snd_ctl_elem_value_set_name( obj: Psnd_ctl_elem_value_t; val: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_name';

    Procedure snd_ctl_elem_value_set_index( obj: Psnd_ctl_elem_value_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_index';

    Function snd_ctl_elem_value_get_boolean( obj: Psnd_ctl_elem_value_t; idx: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_boolean';

    Function snd_ctl_elem_value_get_integer( obj: Psnd_ctl_elem_value_t; idx: DWord ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_integer';

    Function snd_ctl_elem_value_get_integer64( obj: Psnd_ctl_elem_value_t; idx: DWord ): Int64;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_integer64';

    Function snd_ctl_elem_value_get_enumerated( obj: Psnd_ctl_elem_value_t; idx: DWord ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_enumerated';

    Function snd_ctl_elem_value_get_byte( obj: Psnd_ctl_elem_value_t; idx: DWord ): Byte;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_byte';

    Procedure snd_ctl_elem_value_set_boolean( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Long );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_boolean';

    Procedure snd_ctl_elem_value_set_integer( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Long );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_integer';

    Procedure snd_ctl_elem_value_set_integer64( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Int64 );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_integer64';

    Procedure snd_ctl_elem_value_set_enumerated( obj: Psnd_ctl_elem_value_t; idx, val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_enumerated';

    Procedure snd_ctl_elem_value_set_byte( obj: Psnd_ctl_elem_value_t; idx: DWord; val: Byte );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_byte';

    Procedure snd_ctl_elem_set_bytes( obj: Psnd_ctl_elem_value_t; data: Pointer; size: size_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_set_bytes';

    Function snd_ctl_elem_value_get_bytes( obj: Psnd_ctl_elem_value_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_bytes';

    Procedure snd_ctl_elem_value_get_iec958( obj: Psnd_ctl_elem_value_t; ptr: Psnd_aes_iec958_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_get_iec958';

    Procedure snd_ctl_elem_value_set_iec958( obj: Psnd_ctl_elem_value_t; ptr: Psnd_aes_iec958_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_elem_value_set_iec958';

    Function snd_tlv_parse_dB_info( Var tlv: DWord; tlv_size: DWord; Var db_tlvp: PDWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_tlv_parse_dB_info';

    Function snd_tlv_get_dB_range( Var tlv: DWord; rangemin, rangemax: Long; Var min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_tlv_get_dB_range';

    Function snd_tlv_convert_to_dB( Var tlv: DWord; rangemin, rangemax, volume: Long; Var db_gain: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_tlv_convert_to_dB';

    Function snd_tlv_convert_from_dB( Var tlv: DWord; rangemin, rangemax, db_gain: Long; Var value: Long; xdir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_tlv_convert_from_dB';

    Function snd_ctl_get_dB_range( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; Var min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_get_dB_range';

    Function snd_ctl_convert_to_dB( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; volume: Long; Var db_gain: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_convert_to_dB';

    Function snd_ctl_convert_from_dB( ctl: Psnd_ctl_t; id: Psnd_ctl_elem_id_t; db_gain: Long; Var value: Long; xdir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_ctl_convert_from_dB';

    Function snd_hctl_compare_fast( c1, c2: Psnd_hctl_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_compare_fast';

    Function snd_hctl_open( Var hctl: Psnd_hctl_t; _name: PChar; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_open';

    Function snd_hctl_open_ctl( Var hctlp: Psnd_hctl_t; ctl: Psnd_ctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_open_ctl';

    Function snd_hctl_close( hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_close';

    Function snd_hctl_nonblock( hctl: Psnd_hctl_t; nonblock: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_nonblock';

    Function snd_hctl_abort( hctl: PSnd_HCtl_T ): LongInt;
      Begin
        Snd_HCtl_Abort := Snd_HCtl_NonBlock( HCtl, 2 );
      End;

    Function Snd_HCtl_Poll_descriptors_Count( HCtl: PSnd_HCtl_T ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_Library name 'snd_hctl_poll_descriptors_count';

    Function snd_hctl_poll_descriptors( hctl: Psnd_hctl_t; pfds: Ppollfd; space: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_poll_descriptors';

    Function snd_hctl_poll_descriptors_revents( ctl: Psnd_hctl_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_poll_descriptors_revents';

    Function snd_hctl_get_count( hctl: Psnd_hctl_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_get_count';

    Function snd_hctl_set_compare( hctl: Psnd_hctl_t; hsort: snd_hctl_compare_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_set_compare';

    Function snd_hctl_first_elem( hctl: Psnd_hctl_t ): Psnd_hctl_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_first_elem';

    Function snd_hctl_last_elem( hctl: Psnd_hctl_t ): Psnd_hctl_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_last_elem';

    Function snd_hctl_find_elem( hctl: Psnd_hctl_t; id: Psnd_ctl_elem_id_t ): Psnd_hctl_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_find_elem';

    Procedure snd_hctl_set_callback( hctl: Psnd_hctl_t; callback: snd_hctl_callback_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_set_callback';

    Procedure snd_hctl_set_callback_private( hctl: Psnd_hctl_t; data: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_set_callback_private';

    Function snd_hctl_get_callback_private( hctl: Psnd_hctl_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_get_callback_private';

    Function snd_hctl_load( hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_load';

    Function snd_hctl_free( hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_free';

    Function snd_hctl_handle_events( hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_handle_events';

    Function snd_hctl_name( hctl: Psnd_hctl_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_name';

    Function snd_hctl_wait( hctl: Psnd_hctl_t; timeout: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_wait';

    Function snd_hctl_ctl( hctl: Psnd_hctl_t ): Psnd_ctl_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_ctl';

    Function snd_hctl_elem_next( elem: Psnd_hctl_elem_t ): Psnd_hctl_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_next';

    Function snd_hctl_elem_prev( elem: Psnd_hctl_elem_t ): Psnd_hctl_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_prev';

    Function snd_hctl_elem_info( elem: Psnd_hctl_elem_t; info: Psnd_ctl_elem_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_info';

    Function snd_hctl_elem_read( elem: Psnd_hctl_elem_t; value: Psnd_ctl_elem_value_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_read';

    Function snd_hctl_elem_write( elem: Psnd_hctl_elem_t; value: Psnd_ctl_elem_value_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_write';

    Function snd_hctl_elem_tlv_read( elem: Psnd_hctl_elem_t; Var tlv: DWord; tlv_size: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_tlv_read';

    Function snd_hctl_elem_tlv_write( elem: Psnd_hctl_elem_t; Var tlv: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_tlv_write';

    Function snd_hctl_elem_tlv_command( elem: Psnd_hctl_elem_t; Var tlv: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_tlv_command';

    Function snd_hctl_elem_get_hctl( elem: Psnd_hctl_elem_t ): Psnd_hctl_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_hctl';

    Procedure snd_hctl_elem_get_id( obj: Psnd_hctl_elem_t; ptr: Psnd_ctl_elem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_id';

    Function snd_hctl_elem_get_numid( obj: Psnd_hctl_elem_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_numid';

    Function snd_hctl_elem_get_interface( obj: Psnd_hctl_elem_t ): snd_ctl_elem_iface_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_interface';

    Function snd_hctl_elem_get_device( obj: Psnd_hctl_elem_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_device';

    Function snd_hctl_elem_get_subdevice( obj: Psnd_hctl_elem_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_subdevice';

    Function snd_hctl_elem_get_name( obj: Psnd_hctl_elem_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_name';

    Function snd_hctl_elem_get_index( obj: Psnd_hctl_elem_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_index';

    Procedure snd_hctl_elem_set_callback( obj: Psnd_hctl_elem_t; val: snd_hctl_elem_callback_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_set_callback';

    Function snd_hctl_elem_get_callback_private( obj: Psnd_hctl_elem_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_get_callback_private';

    Procedure snd_hctl_elem_set_callback_private( obj: Psnd_hctl_elem_t; val: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_hctl_elem_set_callback_private';

    Function snd_sctl_build( Var ctl: Psnd_sctl_t; handle: Psnd_ctl_t; config: Psnd_config_t; private_data: Psnd_config_t; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_sctl_build';

    Function snd_sctl_free( handle: Psnd_sctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_sctl_free';

    Function snd_sctl_install( handle: Psnd_sctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_sctl_install';

    Function snd_sctl_remove( handle: Psnd_sctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_sctl_remove';

(**************************************

    mixer.h

**************************************)

    Function snd_mixer_open( Var mixer: Psnd_mixer_t; mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_open';

    Function snd_mixer_close( mixer: Psnd_mixer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_close';

    Function snd_mixer_first_elem( mixer: Psnd_mixer_t ): Psnd_mixer_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_first_elem';

    Function snd_mixer_last_elem( mixer: Psnd_mixer_t ): Psnd_mixer_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_last_elem';

    Function snd_mixer_handle_events( mixer: Psnd_mixer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_handle_events';

    Function snd_mixer_attach( mixer: Psnd_mixer_t; _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_attach';

    Function snd_mixer_attach_hctl( mixer: Psnd_mixer_t; hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_attach_hctl';

    Function snd_mixer_detach( mixer: Psnd_mixer_t; _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_detach';

    Function snd_mixer_detach_hctl( mixer: Psnd_mixer_t; hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_detach_hctl';

    Function snd_mixer_get_hctl( mixer: Psnd_mixer_t; _name: PChar; Var hctl: Psnd_hctl_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_get_hctl';

    Function snd_mixer_poll_descriptors_count( mixer: Psnd_mixer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_poll_descriptors_count';

    Function snd_mixer_poll_descriptors( mixer: Psnd_mixer_t; pfds: Ppollfd; space: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_poll_descriptors';

    Function snd_mixer_poll_descriptors_revents( mixer: Psnd_mixer_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_poll_descriptors_revents';

    Function snd_mixer_load( mixer: Psnd_mixer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_load';

    Procedure snd_mixer_free( mixer: Psnd_mixer_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_free';

    Function snd_mixer_wait( mixer: Psnd_mixer_t; timeout: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_wait';

    Function snd_mixer_set_compare( mixer: Psnd_mixer_t; msort: snd_mixer_compare_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_set_compare';

    Procedure snd_mixer_set_callback( obj: Psnd_mixer_t; val: snd_mixer_callback_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_set_callback';

    Function snd_mixer_get_callback_private( obj: Psnd_mixer_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_get_callback_private';

    Procedure snd_mixer_set_callback_private( obj: Psnd_mixer_t; val: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_set_callback_private';

    Function snd_mixer_get_count( obj: Psnd_mixer_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_get_count';

    Function snd_mixer_class_unregister( clss: Psnd_mixer_class_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_unregister';

    Function snd_mixer_elem_next( elem: Psnd_mixer_elem_t ): Psnd_mixer_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_next';

    Function snd_mixer_elem_prev( elem: Psnd_mixer_elem_t ): Psnd_mixer_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_prev';

    Procedure snd_mixer_elem_set_callback( obj: Psnd_mixer_elem_t; val: snd_mixer_elem_callback_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_set_callback';

    Function snd_mixer_elem_get_callback_private( obj: Psnd_mixer_elem_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_get_callback_private';

    Procedure snd_mixer_elem_set_callback_private( obj: Psnd_mixer_elem_t; val: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_set_callback_private';

    Function snd_mixer_elem_get_type( obj: Psnd_mixer_elem_t ): snd_mixer_elem_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_get_type';

    Function snd_mixer_class_register( class_: Psnd_mixer_class_t; mixer: Psnd_mixer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_register';

    Function snd_mixer_elem_new( Var elem: Psnd_mixer_elem_t; _type: snd_mixer_elem_type_t; compare_weight: LongInt; private_data: Pointer; private_free: Elem_New_Procedure_Type ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_new';

    Function snd_mixer_elem_add( elem: Psnd_mixer_elem_t; class_: Psnd_mixer_class_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_add';

    Function snd_mixer_elem_remove( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_remove';

    Procedure snd_mixer_elem_free( elem: Psnd_mixer_elem_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_free';

    Function snd_mixer_elem_info( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_info';

    Function snd_mixer_elem_value( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_value';

    Function snd_mixer_elem_attach( melem: Psnd_mixer_elem_t; helem: Psnd_hctl_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_attach';

    Function snd_mixer_elem_detach( melem: Psnd_mixer_elem_t; helem: Psnd_hctl_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_detach';

    Function snd_mixer_elem_empty( melem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_empty';

    Function snd_mixer_elem_get_private( melem: Psnd_mixer_elem_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_elem_get_private';

    Function snd_mixer_class_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_sizeof';

    Function snd_mixer_class_alloca( Var ptr: PSnd_Mixer_Class_T ): LongInt;
      Begin
        Snd_Mixer_Class_Alloca := Snd_Mixer_Class_MAlloc( Ptr );
      End;

    Function snd_mixer_class_malloc( Var ptr: Psnd_mixer_class_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_malloc';

    Procedure snd_mixer_class_free( obj: Psnd_mixer_class_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_free';

    Procedure snd_mixer_class_copy( dst, src: Psnd_mixer_class_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_copy';

    Function snd_mixer_class_get_mixer( class_: Psnd_mixer_class_t ): Psnd_mixer_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_get_mixer';

    Function snd_mixer_class_get_event( class_: Psnd_mixer_class_t ): snd_mixer_event_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_get_event';

    Function snd_mixer_class_get_private( class_: Psnd_mixer_class_t ): Pointer;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_get_private';

    Function snd_mixer_class_get_compare( class_: Psnd_mixer_class_t ): snd_mixer_compare_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_get_compare';

    Function snd_mixer_class_set_event( class_: Psnd_mixer_class_t; event: snd_mixer_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_set_event';

    Function snd_mixer_class_set_private( class_: Psnd_mixer_class_t; private_data: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_set_private';

    Function snd_mixer_class_set_private_free( class_: Psnd_mixer_class_t; private_free: Private_Free_Procedure_Type ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_set_private_free';

    Function snd_mixer_class_set_compare( class_: Psnd_mixer_class_t; compare: snd_mixer_compare_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_class_set_compare';

    Function snd_mixer_selem_channel_name( channel: snd_mixer_selem_channel_id_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_channel_name';

    Function snd_mixer_selem_register( mixer: Psnd_mixer_t; options: Psnd_mixer_selem_regopt; Var classp: Psnd_mixer_class_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_register';

    Procedure snd_mixer_selem_get_id( element: Psnd_mixer_elem_t; id: Psnd_mixer_selem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_id';

    Function snd_mixer_selem_get_name( elem: Psnd_mixer_elem_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_name';

    Function snd_mixer_selem_get_index( elem: Psnd_mixer_elem_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_index';

    Function snd_mixer_find_selem( mixer: Psnd_mixer_t; id: Psnd_mixer_selem_id_t ): Psnd_mixer_elem_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_find_selem';

    Function snd_mixer_selem_is_active( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_is_active';

    Function snd_mixer_selem_is_playback_mono( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_is_playback_mono';

    Function snd_mixer_selem_has_playback_channel( obj: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_playback_channel';

    Function snd_mixer_selem_is_capture_mono( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_is_capture_mono';

    Function snd_mixer_selem_has_capture_channel( obj: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_capture_channel';

    Function snd_mixer_selem_get_capture_group( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_capture_group';

    Function snd_mixer_selem_has_common_volume( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_common_volume';

    Function snd_mixer_selem_has_playback_volume( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_playback_volume';

    Function snd_mixer_selem_has_playback_volume_joined( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_playback_volume_joined';

    Function snd_mixer_selem_has_capture_volume( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_capture_volume';

    Function snd_mixer_selem_has_capture_volume_joined( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_capture_volume_joined';

    Function snd_mixer_selem_has_common_switch( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_common_switch';

    Function snd_mixer_selem_has_playback_switch( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_playback_switch';

    Function snd_mixer_selem_has_playback_switch_joined( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_playback_switch_joined';

    Function snd_mixer_selem_has_capture_switch( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_capture_switch';

    Function snd_mixer_selem_has_capture_switch_joined( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_capture_switch_joined';

    Function snd_mixer_selem_has_capture_switch_exclusive( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_has_capture_switch_exclusive';

    Function snd_mixer_selem_ask_playback_vol_dB( elem: Psnd_mixer_elem_t; value: Long; Var dBvalue: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_ask_playback_vol_dB';

    Function snd_mixer_selem_ask_capture_vol_dB( elem: Psnd_mixer_elem_t; value: Long; Var dBvalue: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_ask_capture_vol_dB';

    Function snd_mixer_selem_ask_playback_dB_vol( elem: Psnd_mixer_elem_t; dBvalue: Long; dir: LongInt; Var value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_ask_playback_dB_vol';

    Function snd_mixer_selem_ask_capture_dB_vol( elem: Psnd_mixer_elem_t; dBvalue: Long; dir: LongInt; Var value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_ask_capture_dB_vol';

    Function snd_mixer_selem_get_playback_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_playback_volume';

    Function snd_mixer_selem_get_capture_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_capture_volume';

    Function snd_mixer_selem_get_playback_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_playback_dB';

    Function snd_mixer_selem_get_capture_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_capture_dB';

    Function snd_mixer_selem_get_playback_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_playback_switch';

    Function snd_mixer_selem_get_capture_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_capture_switch';

    Function snd_mixer_selem_set_playback_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_volume';

    Function snd_mixer_selem_set_capture_volume( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_volume';

    Function snd_mixer_selem_set_playback_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_dB';

    Function snd_mixer_selem_set_capture_dB( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: Long; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_dB';

    Function snd_mixer_selem_set_playback_volume_all( elem: Psnd_mixer_elem_t; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_volume_all';

    Function snd_mixer_selem_set_capture_volume_all( elem: Psnd_mixer_elem_t; value: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_volume_all';

    Function snd_mixer_selem_set_playback_dB_all( elem: Psnd_mixer_elem_t; value: Long; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_dB_all';

    Function snd_mixer_selem_set_capture_dB_all( elem: Psnd_mixer_elem_t; value: Long; dir: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_dB_all';

    Function snd_mixer_selem_set_playback_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_switch';

    Function snd_mixer_selem_set_capture_switch( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_switch';

    Function snd_mixer_selem_set_playback_switch_all( elem: Psnd_mixer_elem_t; value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_switch_all';

    Function snd_mixer_selem_set_capture_switch_all( elem: Psnd_mixer_elem_t; value: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_switch_all';

    Function snd_mixer_selem_get_playback_volume_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_playback_volume_range';

    Function snd_mixer_selem_get_playback_dB_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_playback_dB_range';

    Function snd_mixer_selem_set_playback_volume_range( elem: Psnd_mixer_elem_t; min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_playback_volume_range';

    Function snd_mixer_selem_get_capture_volume_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_capture_volume_range';

    Function snd_mixer_selem_get_capture_dB_range( elem: Psnd_mixer_elem_t; Var min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_capture_dB_range';

    Function snd_mixer_selem_set_capture_volume_range( elem: Psnd_mixer_elem_t; min, max: Long ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_capture_volume_range';

    Function snd_mixer_selem_is_enumerated( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_is_enumerated';

    Function snd_mixer_selem_is_enum_playback( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_is_enum_playback';

    Function snd_mixer_selem_is_enum_capture( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_is_enum_capture';

    Function snd_mixer_selem_get_enum_items( elem: Psnd_mixer_elem_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_enum_items';

    Function snd_mixer_selem_get_enum_item_name( elem: Psnd_mixer_elem_t; idx: DWord; maxlen: size_t; str: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_enum_item_name';

    Function snd_mixer_selem_get_enum_item( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; Var idxp: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_get_enum_item';

    Function snd_mixer_selem_set_enum_item( elem: Psnd_mixer_elem_t; channel: snd_mixer_selem_channel_id_t; idx: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_set_enum_item';

    Function snd_mixer_selem_id_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_sizeof';

    Function snd_mixer_selem_id_alloca( Var ptr: PSnd_Mixer_SElem_ID_T ): LongInt;
      Begin
        Snd_Mixer_SElem_ID_Alloca := Snd_Mixer_SElem_ID_MAlloc( Ptr );
      End;

    Function snd_mixer_selem_id_malloc( Var ptr: Psnd_mixer_selem_id_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_malloc';

    Procedure snd_mixer_selem_id_free( obj: Psnd_mixer_selem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_free';

    Procedure snd_mixer_selem_id_copy( dst, src: Psnd_mixer_selem_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_copy';

    Function snd_mixer_selem_id_get_name( obj: Psnd_mixer_selem_id_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_get_name';

    Function snd_mixer_selem_id_get_index( obj: Psnd_mixer_selem_id_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_get_index';

    Procedure snd_mixer_selem_id_set_name( obj: Psnd_mixer_selem_id_t; val: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_set_name';

    Procedure snd_mixer_selem_id_set_index( obj: Psnd_mixer_selem_id_t; val: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_mixer_selem_id_set_index';

(**************************************

    seq.h

**************************************)

    Function snd_seq_open( Var handle: Psnd_seq_t; _name: PChar; streams, mode: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_open';

    Function snd_seq_open_lconf( Var handle: Psnd_seq_t; _name: PChar; streams, mode: LongInt; lconf: Psnd_config_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_open_lconf';

    Function snd_seq_name( seq: Psnd_seq_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_name';

    Function snd_seq_type( seq: Psnd_seq_t ): snd_seq_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_type';

    Function snd_seq_close( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_close';

    Function snd_seq_poll_descriptors_count( handle: Psnd_seq_t; events: SmallInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_poll_descriptors_count';

    Function snd_seq_poll_descriptors( handle: Psnd_seq_t; pfds: Ppollfd; space: DWord; events: SmallInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_poll_descriptors';

    Function snd_seq_poll_descriptors_revents( seq: Psnd_seq_t; pfds: Ppollfd; nfds: DWord; Var revents: Word ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_poll_descriptors_revents';

    Function _snd_seq_nonblock( handle: Psnd_seq_t; nonblock: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_nonblock';

    Function snd_seq_client_id( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_id';

    Function snd_seq_get_output_buffer_size( handle: Psnd_seq_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_output_buffer_size';

    Function snd_seq_get_input_buffer_size( handle: Psnd_seq_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_input_buffer_size';

    Function snd_seq_set_output_buffer_size( handle: Psnd_seq_t; size: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_output_buffer_size';

    Function snd_seq_set_input_buffer_size( handle: Psnd_seq_t; size: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_input_buffer_size';

    Function snd_seq_system_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_sizeof';

    Function snd_seq_system_info_alloca( Var ptr: PSnd_Seq_System_Info_T ): LongInt;
      Begin
        Snd_Seq_System_Info_Alloca := Snd_Seq_System_Info_MAlloc( Ptr );
      End;

    Function snd_seq_system_info_malloc( Var ptr: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_malloc';

    Procedure snd_seq_system_info_free( ptr: Psnd_seq_system_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_free';

    Procedure snd_seq_system_info_copy( dst, src: Psnd_seq_system_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_copy';

    Function snd_seq_system_info_get_queues( info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_get_queues';

    Function snd_seq_system_info_get_clients( info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_get_clients';

    Function snd_seq_system_info_get_ports( info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_get_ports';

    Function snd_seq_system_info_get_channels( info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_get_channels';

    Function snd_seq_system_info_get_cur_clients( info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_get_cur_clients';

    Function snd_seq_system_info_get_cur_queues( info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info_get_cur_queues';

    Function snd_seq_system_info( handle: Psnd_seq_t; info: Psnd_seq_system_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_system_info';

    Function snd_seq_client_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_sizeof';

    Function snd_seq_client_info_alloca( Var ptr: PSnd_Seq_Client_Info_T ): LongInt;
      Begin
        Snd_Seq_Client_Info_Alloca := Snd_Seq_Client_Info_MAlloc( Ptr );
      End;

    Function snd_seq_client_info_malloc( Var ptr: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_malloc';

    Procedure snd_seq_client_info_free( ptr: Psnd_seq_client_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_free';

    Procedure snd_seq_client_info_copy( dst: Psnd_seq_client_info_t; src: Psnd_seq_client_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_copy';

    Function snd_seq_client_info_get_client( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_client';

    Function snd_seq_client_info_get_type( info: Psnd_seq_client_info_t ): snd_seq_client_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_type';

    Function snd_seq_client_info_get_name( info: Psnd_seq_client_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_name';

    Function snd_seq_client_info_get_broadcast_filter( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_broadcast_filter';

    Function snd_seq_client_info_get_error_bounce( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_error_bounce';

{$IfDef New}

    Function snd_seq_client_info_get_card( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_card';

    Function snd_seq_client_info_get_pid( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_pid';

{$EndIf}

    Function snd_seq_client_info_get_event_filter( info: Psnd_seq_client_info_t ): Pbyte;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_event_filter';

    Function snd_seq_client_info_get_num_ports( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_num_ports';

    Function snd_seq_client_info_get_event_lost( info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_get_event_lost';

    Procedure snd_seq_client_info_set_client( info: Psnd_seq_client_info_t; client: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_set_client';

    Procedure snd_seq_client_info_set_name( info: Psnd_seq_client_info_t; _name: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_set_name';

    Procedure snd_seq_client_info_set_broadcast_filter( info: Psnd_seq_client_info_t; val: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_set_broadcast_filter';

    Procedure snd_seq_client_info_set_error_bounce( info: Psnd_seq_client_info_t; val: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_set_error_bounce';

    Procedure snd_seq_client_info_set_event_filter( info: Psnd_seq_client_info_t; Var filter: Byte );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_set_event_filter';

    Procedure snd_seq_client_info_event_filter_clear( info: Psnd_seq_client_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_event_filter_clear';

    Procedure snd_seq_client_info_event_filter_add( info: Psnd_seq_client_info_t; event_type: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_event_filter_add';

    Procedure snd_seq_client_info_event_filter_del( info: Psnd_seq_client_info_t; event_type: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_event_filter_del';

    Function snd_seq_client_info_event_filter_check( info: Psnd_seq_client_info_t; event_type: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_info_event_filter_check';

    Function snd_seq_get_client_info( handle: Psnd_seq_t; info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_client_info';

    Function snd_seq_get_any_client_info( handle: Psnd_seq_t; client: LongInt; info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_any_client_info';

    Function snd_seq_set_client_info( handle: Psnd_seq_t; info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_info';

    Function snd_seq_query_next_client( handle: Psnd_seq_t; info: Psnd_seq_client_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_next_client';

    Function snd_seq_client_pool_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_sizeof';

    Function snd_seq_client_pool_alloca( Var ptr: PSnd_Seq_Client_Pool_T ): LongInt;
      Begin
        Snd_Seq_Client_Pool_Alloca := Snd_Seq_Client_Pool_MAlloc( Ptr );
      End;

    Function snd_seq_client_pool_malloc( Var ptr: Psnd_seq_client_pool_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_malloc';

    Procedure snd_seq_client_pool_free( ptr: Psnd_seq_client_pool_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_free';

    Procedure snd_seq_client_pool_copy( dst, src: Psnd_seq_client_pool_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_copy';

    Function snd_seq_client_pool_get_client( info: Psnd_seq_client_pool_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_get_client';

    Function snd_seq_client_pool_get_output_pool( info: Psnd_seq_client_pool_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_get_output_pool';

    Function snd_seq_client_pool_get_input_pool( info: Psnd_seq_client_pool_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_get_input_pool';

    Function snd_seq_client_pool_get_output_room( info: Psnd_seq_client_pool_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_get_output_room';

    Function snd_seq_client_pool_get_output_free( info: Psnd_seq_client_pool_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_get_output_free';

    Function snd_seq_client_pool_get_input_free( info: Psnd_seq_client_pool_t ): size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_get_input_free';

    Procedure snd_seq_client_pool_set_output_pool( info: Psnd_seq_client_pool_t; size: size_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_set_output_pool';

    Procedure snd_seq_client_pool_set_input_pool( info: Psnd_seq_client_pool_t; size: size_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_set_input_pool';

    Procedure snd_seq_client_pool_set_output_room( info: Psnd_seq_client_pool_t; size: size_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_client_pool_set_output_room';

    Function snd_seq_get_client_pool( handle: Psnd_seq_t; info: Psnd_seq_client_pool_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_client_pool';

    Function snd_seq_set_client_pool( handle: Psnd_seq_t; info: Psnd_seq_client_pool_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_pool';

    Function snd_seq_port_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_sizeof';

    Function snd_seq_port_info_alloca( Var ptr: PSnd_Seq_Port_Info_T ): LongInt;
      Begin
        Snd_Seq_Port_Info_Alloca := Snd_Seq_Port_Info_MAlloc( Ptr );
      End;

    Function snd_seq_port_info_malloc( Var ptr: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_malloc';

    Procedure snd_seq_port_info_free( ptr: Psnd_seq_port_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_free';

    Procedure snd_seq_port_info_copy( dst, src: Psnd_seq_port_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_copy';

    Function snd_seq_port_info_get_client( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_client';

    Function snd_seq_port_info_get_port( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_port';

    Function snd_seq_port_info_get_addr( info: Psnd_seq_port_info_t ): Psnd_seq_addr_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_addr';

    Function snd_seq_port_info_get_name( info: Psnd_seq_port_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_name';

    Function snd_seq_port_info_get_capability( info: Psnd_seq_port_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_capability';

    Function snd_seq_port_info_get_type( info: Psnd_seq_port_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_type';

    Function snd_seq_port_info_get_midi_channels( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_midi_channels';

    Function snd_seq_port_info_get_midi_voices( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_midi_voices';

    Function snd_seq_port_info_get_synth_voices( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_synth_voices';

    Function snd_seq_port_info_get_read_use( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_read_use';

    Function snd_seq_port_info_get_write_use( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_write_use';

    Function snd_seq_port_info_get_port_specified( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_port_specified';

    Function snd_seq_port_info_get_timestamping( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_timestamping';

    Function snd_seq_port_info_get_timestamp_real( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_timestamp_real';

    Function snd_seq_port_info_get_timestamp_queue( info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_get_timestamp_queue';

    Procedure snd_seq_port_info_set_client( info: Psnd_seq_port_info_t; client: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_client';

    Procedure snd_seq_port_info_set_port( info: Psnd_seq_port_info_t; port: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_port';

    Procedure snd_seq_port_info_set_addr( info:Psnd_seq_port_info_t; addr: Psnd_seq_addr_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_addr';

    Procedure snd_seq_port_info_set_name( info: Psnd_seq_port_info_t; _name: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_name';

    Procedure snd_seq_port_info_set_capability( info: Psnd_seq_port_info_t; capability: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_capability';

    Procedure snd_seq_port_info_set_type( info: Psnd_seq_port_info_t; _type: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_type';

    Procedure snd_seq_port_info_set_midi_channels( info: Psnd_seq_port_info_t; channels: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_midi_channels';

    Procedure snd_seq_port_info_set_midi_voices( info: Psnd_seq_port_info_t; voices: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_midi_voices';

    Procedure snd_seq_port_info_set_synth_voices( info: Psnd_seq_port_info_t; voices: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_synth_voices';

    Procedure snd_seq_port_info_set_port_specified( info: Psnd_seq_port_info_t; val: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_port_specified';

    Procedure snd_seq_port_info_set_timestamping( info: Psnd_seq_port_info_t; enable: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_timestamping';

    Procedure snd_seq_port_info_set_timestamp_real( info: Psnd_seq_port_info_t; realtime: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_timestamp_real';

    Procedure snd_seq_port_info_set_timestamp_queue( info: Psnd_seq_port_info_t; queue: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_info_set_timestamp_queue';

    Function snd_seq_create_port( handle: Psnd_seq_t; info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_create_port';

    Function snd_seq_delete_port( handle: Psnd_seq_t; port: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_delete_port';

    Function snd_seq_get_port_info( handle: Psnd_seq_t; port: LongInt; info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_port_info';

    Function snd_seq_get_any_port_info( handle: Psnd_seq_t; client, port: LongInt; info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_any_port_info';

    Function snd_seq_set_port_info( handle: Psnd_seq_t; port: LongInt; info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_port_info';

    Function snd_seq_query_next_port( handle: Psnd_seq_t; info: Psnd_seq_port_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_next_port';

    Function snd_seq_port_subscribe_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_sizeof';

    Function snd_seq_port_subscribe_alloca( Var ptr: PSnd_Seq_Port_Subscribe_T ): LongInt;
      Begin
        Snd_Seq_Port_Subscribe_Alloca := Snd_Seq_Port_Subscribe_MAlloc( Ptr );
      End;

    Function snd_seq_port_subscribe_malloc( Var ptr: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_malloc';

    Procedure snd_seq_port_subscribe_free( ptr: Psnd_seq_port_subscribe_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_free';

    Procedure snd_seq_port_subscribe_copy( dst, src: Psnd_seq_port_subscribe_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_copy';

    Function snd_seq_port_subscribe_get_sender( info: Psnd_seq_port_subscribe_t ): Psnd_seq_addr_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_get_sender';

    Function snd_seq_port_subscribe_get_dest( info: Psnd_seq_port_subscribe_t ): Psnd_seq_addr_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_get_dest';

    Function snd_seq_port_subscribe_get_queue( info: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_get_queue';

    Function snd_seq_port_subscribe_get_exclusive( info: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_get_exclusive';

    Function snd_seq_port_subscribe_get_time_update( info: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_get_time_update';

    Function snd_seq_port_subscribe_get_time_real( info: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_get_time_real';

    Procedure snd_seq_port_subscribe_set_sender( info: Psnd_seq_port_subscribe_t; addr: Psnd_seq_addr_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_set_sender';

    Procedure snd_seq_port_subscribe_set_dest( info: Psnd_seq_port_subscribe_t; addr: Psnd_seq_addr_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_set_dest';

    Procedure snd_seq_port_subscribe_set_queue( info: Psnd_seq_port_subscribe_t; q: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_set_queue';

    Procedure snd_seq_port_subscribe_set_exclusive( info: Psnd_seq_port_subscribe_t; val: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_set_exclusive';

    Procedure snd_seq_port_subscribe_set_time_update( info: Psnd_seq_port_subscribe_t; val: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_set_time_update';

    Procedure snd_seq_port_subscribe_set_time_real( info: Psnd_seq_port_subscribe_t; val: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_port_subscribe_set_time_real';

    Function snd_seq_get_port_subscription( handle: Psnd_seq_t; sub: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_port_subscription';

    Function snd_seq_subscribe_port( handle:Psnd_seq_t; sub: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_subscribe_port';

    Function snd_seq_unsubscribe_port( handle: Psnd_seq_t; sub: Psnd_seq_port_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_unsubscribe_port';

    Function snd_seq_query_subscribe_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_sizeof';

    Function snd_seq_query_subscribe_alloca( Var ptr: PSnd_Seq_Query_Subscribe_T ): LongInt;
      Begin
        Snd_Seq_Query_Subscribe_Alloca := Snd_Seq_Query_Subscribe_MAlloc( Ptr );
      End;

    Function snd_seq_query_subscribe_malloc( Var ptr: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_malloc';

    Procedure snd_seq_query_subscribe_free( ptr: Psnd_seq_query_subscribe_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_free';

    Procedure snd_seq_query_subscribe_copy( dst, src: Psnd_seq_query_subscribe_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_copy';

    Function snd_seq_query_subscribe_get_client( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_client';

    Function snd_seq_query_subscribe_get_port( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_port';

    Function snd_seq_query_subscribe_get_root( info: Psnd_seq_query_subscribe_t ): Psnd_seq_addr_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_root';

    Function snd_seq_query_subscribe_get_type( info: Psnd_seq_query_subscribe_t ): snd_seq_query_subs_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_type';

    Function snd_seq_query_subscribe_get_index( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_index';

    Function snd_seq_query_subscribe_get_num_subs( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_num_subs';

    Function snd_seq_query_subscribe_get_addr( info: Psnd_seq_query_subscribe_t ): Psnd_seq_addr_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_addr';

    Function snd_seq_query_subscribe_get_queue( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_queue';

    Function snd_seq_query_subscribe_get_exclusive( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_exclusive';

    Function snd_seq_query_subscribe_get_time_update( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_time_update';

    Function snd_seq_query_subscribe_get_time_real( info: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_get_time_real';

    Procedure snd_seq_query_subscribe_set_client( info: Psnd_seq_query_subscribe_t; client: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_set_client';

    Procedure snd_seq_query_subscribe_set_port( info: Psnd_seq_query_subscribe_t; port: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_set_port';

    Procedure snd_seq_query_subscribe_set_root( info: Psnd_seq_query_subscribe_t; addr: Psnd_seq_addr_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_set_root';

    Procedure snd_seq_query_subscribe_set_type( info: Psnd_seq_query_subscribe_t; _type: snd_seq_query_subs_type_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_set_type';

    Procedure snd_seq_query_subscribe_set_index( info: Psnd_seq_query_subscribe_t; _index: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_subscribe_set_index';

    Function snd_seq_query_port_subscribers( seq: Psnd_seq_t; subs: Psnd_seq_query_subscribe_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_port_subscribers';

    Function snd_seq_queue_info_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_sizeof';

    Function snd_seq_queue_info_alloca( Var ptr: PSnd_Seq_Queue_Info_T ): LongInt;
      Begin
        Snd_Seq_Queue_Info_Alloca := Snd_Seq_Queue_Info_MAlloc( Ptr );
      End;

    Function snd_seq_queue_info_malloc( Var ptr: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_malloc';

    Procedure snd_seq_queue_info_free( ptr: Psnd_seq_queue_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_free';

    Procedure snd_seq_queue_info_copy( dst, src: Psnd_seq_queue_info_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_copy';

    Function snd_seq_queue_info_get_queue( info: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_get_queue';

    Function snd_seq_queue_info_get_name( info: Psnd_seq_queue_info_t ): PChar;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_get_name';

    Function snd_seq_queue_info_get_owner( info: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_get_owner';

    Function snd_seq_queue_info_get_locked( info: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_get_locked';

    Function snd_seq_queue_info_get_flags( info: Psnd_seq_queue_info_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_get_flags';

    Procedure snd_seq_queue_info_set_name( info: Psnd_seq_queue_info_t; _name: PChar );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_set_name';

    Procedure snd_seq_queue_info_set_owner( info: Psnd_seq_queue_info_t; owner: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_set_owner';

    Procedure snd_seq_queue_info_set_locked( info: Psnd_seq_queue_info_t; locked: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_set_locked';

    Procedure snd_seq_queue_info_set_flags( info: Psnd_seq_queue_info_t; flags: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_info_set_flags';

    Function snd_seq_create_queue( seq: Psnd_seq_t; info: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_create_queue';

    Function snd_seq_alloc_named_queue( seq: Psnd_seq_t; _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_alloc_named_queue';

    Function snd_seq_alloc_queue( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_alloc_queue';

    Function snd_seq_free_queue( handle: Psnd_seq_t; q: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_free_queue';

    Function snd_seq_get_queue_info( seq: Psnd_seq_t; q: LongInt; info: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_queue_info';

    Function snd_seq_set_queue_info( seq: Psnd_seq_t; q: LongInt; info: Psnd_seq_queue_info_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_queue_info';

    Function snd_seq_query_named_queue( seq: Psnd_seq_t; _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_query_named_queue';

    Function snd_seq_get_queue_usage( handle: Psnd_seq_t; q: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_queue_usage';

    Function snd_seq_set_queue_usage( handle: Psnd_seq_t; q, used: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_queue_usage';

    Function snd_seq_queue_status_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_sizeof';

    Function snd_seq_queue_status_alloca( Var ptr: PSnd_Seq_Queue_Status_T ): LongInt;
      Begin
        Snd_Seq_Queue_Status_Alloca := Snd_Seq_Queue_Status_MAlloc( Ptr );
      End;

    Function snd_seq_queue_status_malloc( Var ptr: Psnd_seq_queue_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_malloc';

    Procedure snd_seq_queue_status_free( ptr: Psnd_seq_queue_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_free';

    Procedure snd_seq_queue_status_copy( dst, src: Psnd_seq_queue_status_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_copy';

    Function snd_seq_queue_status_get_queue( info: Psnd_seq_queue_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_get_queue';

    Function snd_seq_queue_status_get_events( info: Psnd_seq_queue_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_get_events';

    Function snd_seq_queue_status_get_tick_time( info: Psnd_seq_queue_status_t ): snd_seq_tick_time_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_get_tick_time';

    Function snd_seq_queue_status_get_real_time( info: Psnd_seq_queue_status_t ): Psnd_seq_real_time_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_get_real_time';

    Function snd_seq_queue_status_get_status( info: Psnd_seq_queue_status_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_status_get_status';

    Function snd_seq_get_queue_status( handle: Psnd_seq_t; q: LongInt; status: Psnd_seq_queue_status_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_queue_status';

    Function snd_seq_queue_tempo_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_sizeof';

    Function snd_seq_queue_tempo_alloca( Var ptr: PSnd_Seq_Queue_Tempo_T ): LongInt;
      Begin
        Snd_Seq_Queue_Tempo_Alloca := Snd_Seq_Queue_Tempo_MAlloc( Ptr );
      End;

    Function snd_seq_queue_tempo_malloc( Var ptr: Psnd_seq_queue_tempo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_malloc';

    Procedure snd_seq_queue_tempo_free( ptr: Psnd_seq_queue_tempo_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_free';

    Procedure snd_seq_queue_tempo_copy( dst, src: Psnd_seq_queue_tempo_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_copy';

    Function snd_seq_queue_tempo_get_queue( info: Psnd_seq_queue_tempo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_get_queue';

    Function snd_seq_queue_tempo_get_tempo( info: Psnd_seq_queue_tempo_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_get_tempo';

    Function snd_seq_queue_tempo_get_ppq( info: Psnd_seq_queue_tempo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_get_ppq';

    Function snd_seq_queue_tempo_get_skew( info: Psnd_seq_queue_tempo_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_get_skew';

    Function snd_seq_queue_tempo_get_skew_base( info: Psnd_seq_queue_tempo_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_get_skew_base';

    Procedure snd_seq_queue_tempo_set_tempo( info: Psnd_seq_queue_tempo_t; tempo: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_set_tempo';

    Procedure snd_seq_queue_tempo_set_ppq( info: Psnd_seq_queue_tempo_t; ppq: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_set_ppq';

    Procedure snd_seq_queue_tempo_set_skew( info: Psnd_seq_queue_tempo_t; skew: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_set_skew';

    Procedure snd_seq_queue_tempo_set_skew_base( info: Psnd_seq_queue_tempo_t; base: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_tempo_set_skew_base';

    Function snd_seq_get_queue_tempo( handle: Psnd_seq_t; q: LongInt; tempo: Psnd_seq_queue_tempo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_queue_tempo';

    Function snd_seq_set_queue_tempo( handle: Psnd_seq_t; q: LongInt; tempo: Psnd_seq_queue_tempo_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_queue_tempo';

    Function snd_seq_queue_timer_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_sizeof';

    Function snd_seq_queue_timer_alloca( Var ptr: PSnd_Seq_Queue_Timer_T ): LongInt;
      Begin
        Snd_Seq_Queue_Timer_Alloca := Snd_Seq_Queue_Timer_MAlloc( Ptr );
      End;

    Function snd_seq_queue_timer_malloc( Var ptr: Psnd_seq_queue_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_malloc';

    Procedure snd_seq_queue_timer_free( ptr: Psnd_seq_queue_timer_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_free';

    Procedure snd_seq_queue_timer_copy( dst, src: Psnd_seq_queue_timer_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_copy';

    Function snd_seq_queue_timer_get_queue( info: Psnd_seq_queue_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_get_queue';

    Function snd_seq_queue_timer_get_type( info: Psnd_seq_queue_timer_t ): snd_seq_queue_timer_type_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_get_type';

    Function snd_seq_queue_timer_get_id( info: Psnd_seq_queue_timer_t ): Psnd_timer_id_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_get_id';

    Function snd_seq_queue_timer_get_resolution( info: Psnd_seq_queue_timer_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_get_resolution';

    Procedure snd_seq_queue_timer_set_type( info: Psnd_seq_queue_timer_t; _type: snd_seq_queue_timer_type_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_set_type';

    Procedure snd_seq_queue_timer_set_id( info: Psnd_seq_queue_timer_t; id: Psnd_timer_id_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_set_id';

    Procedure snd_seq_queue_timer_set_resolution( info: Psnd_seq_queue_timer_t; resolution: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_queue_timer_set_resolution';

    Function snd_seq_get_queue_timer( handle: Psnd_seq_t; q: LongInt; timer: Psnd_seq_queue_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_queue_timer';

    Function snd_seq_set_queue_timer( handle: Psnd_seq_t; q: LongInt; timer: Psnd_seq_queue_timer_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_queue_timer';

    Function snd_seq_free_event( ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_free_event';

    Function snd_seq_event_length( ev: Psnd_seq_event_t ) :ssize_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_length';

    Function snd_seq_event_output( handle: Psnd_seq_t; ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_output';

    Function snd_seq_event_output_buffer( handle: Psnd_seq_t; ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_output_buffer';

    Function snd_seq_event_output_direct( handle: Psnd_seq_t; ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_output_direct';

    Function snd_seq_event_input( handle: Psnd_seq_t; Var ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_input';

    Function snd_seq_event_input_pending( seq: Psnd_seq_t; fetch_sequencer: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_input_pending';

    Function snd_seq_drain_output( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_drain_output';

    Function snd_seq_event_output_pending( seq: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_event_output_pending';

    Function snd_seq_extract_output( handle: Psnd_seq_t; Var ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_extract_output';

    Function snd_seq_drop_output( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_drop_output';

    Function snd_seq_drop_output_buffer( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_drop_output_buffer';

    Function snd_seq_drop_input( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_drop_input';

    Function snd_seq_drop_input_buffer( handle: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_drop_input_buffer';

    Function snd_seq_remove_events_sizeof: size_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_sizeof';

    Function snd_seq_remove_events_alloca( Var ptr: PSnd_Seq_Remove_Events_T ): LongInt;
      Begin
        Snd_Seq_Remove_Events_Alloca := Snd_Seq_Remove_Events_MAlloc( Ptr );
      End;

    Function snd_seq_remove_events_malloc( Var ptr: Psnd_seq_remove_events_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_malloc';

    Procedure snd_seq_remove_events_free( ptr: Psnd_seq_remove_events_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_free';

    Procedure snd_seq_remove_events_copy( dst, src: Psnd_seq_remove_events_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_copy';

    Function snd_seq_remove_events_get_condition( info: Psnd_seq_remove_events_t ): DWord;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_condition';

    Function snd_seq_remove_events_get_queue( info: Psnd_seq_remove_events_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_queue';

    Function snd_seq_remove_events_get_time( info: Psnd_seq_remove_events_t ): Psnd_seq_timestamp_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_time';

    Function snd_seq_remove_events_get_dest( info: Psnd_seq_remove_events_t ): Psnd_seq_addr_t;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_dest';

    Function snd_seq_remove_events_get_channel( info: Psnd_seq_remove_events_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_channel';

    Function snd_seq_remove_events_get_event_type( info: Psnd_seq_remove_events_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_event_type';

    Function snd_seq_remove_events_get_tag( info: Psnd_seq_remove_events_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_get_tag';

    Procedure snd_seq_remove_events_set_condition( info: Psnd_seq_remove_events_t; flags: DWord );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_condition';

    Procedure snd_seq_remove_events_set_queue( info: Psnd_seq_remove_events_t; queue: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_queue';

    Procedure snd_seq_remove_events_set_time( info: Psnd_seq_remove_events_t; time: Psnd_seq_timestamp_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_time';

    Procedure snd_seq_remove_events_set_dest( info: Psnd_seq_remove_events_t; addr: Psnd_seq_addr_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_dest';

    Procedure snd_seq_remove_events_set_channel( info: Psnd_seq_remove_events_t; channel: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_channel';

    Procedure snd_seq_remove_events_set_event_type( info: Psnd_seq_remove_events_t; _type: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_event_type';

    Procedure snd_seq_remove_events_set_tag( info: Psnd_seq_remove_events_t; tag: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events_set_tag';

    Function snd_seq_remove_events( handle: Psnd_seq_t; info: Psnd_seq_remove_events_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_remove_events';

    Procedure snd_seq_set_bit( nr: LongInt; _array: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_bit';

    Procedure snd_seq_unset_bit( nr: LongInt; _array: Pointer );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_unset_bit';

    Function snd_seq_change_bit( nr: LongInt; _array: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_change_bit';

    Function snd_seq_get_bit( nr: LongInt; _array: Pointer ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_get_bit';

(**************************************

    seqmid.h

**************************************)

    Procedure snd_seq_ev_clear( Var Ev: Snd_Seq_Event_T );
      Begin
        FillChar( Ev, SizeOf( Snd_Seq_Event_T ), #0 );
      End;

    Procedure snd_seq_ev_set_tag( Var Ev: Snd_Seq_Event_T; t: LongInt );
      Begin
        Ev.Tag := T;
      End;

    Procedure Snd_Seq_Ev_Set_Dest( Var Ev: Snd_Seq_Event_T; c, p: LongInt );
      Begin
        Ev.Dest.Client := c;
        Ev.Dest.Port := p;
      End;

    Procedure Snd_Seq_Ev_Set_Subs( Var Ev: Snd_Seq_Event_T );
      Begin
        Ev.Dest.Client := Snd_Seq_Address_Subscribers;
        EV.Dest.Port := Snd_Seq_Address_Unknown;
      End;

    Procedure Snd_Seq_Ev_Set_Broadcast( Var Ev: Snd_Seq_Event_T );
      Begin
        EV.Dest.Client := Snd_Seq_Address_Broadcast;
        EV.Dest.Port := Snd_Seq_Address_Broadcast;
      End;

    Procedure snd_seq_ev_set_source( Var ev: Snd_Seq_Event_T; p: LongInt );
      Begin
        Ev.Source.Port := P;
      End;

    Procedure snd_seq_ev_set_direct( Var ev: Snd_Seq_Event_T );
      Begin
        Ev.Queue := Snd_Seq_Queue_Direct;
      End;

    Procedure Snd_Seq_Ev_Schedule_Tick( Var Ev: Snd_Seq_Event_T; Q: LongInt; Relative: Boolean; TTick: LongInt );
      Begin
        Ev.Flags := Ev.Flags and not( Snd_Seq_Time_Stamp_Mask or Snd_Seq_Time_Mode_Mask );
        Ev.Flags := Ev.Flags or Snd_Seq_Time_Stamp_Tick;
        Case Relative of
          True:
            Ev.Flags := Ev.Flags or Snd_Seq_Time_Mode_Rel;
          False:
            Ev.Flags := Ev.Flags or Snd_Seq_Time_Mode_Abs;
        End; {case}
        Ev.Time.Tick := TTick;
        Ev.Queue := Q;
      End;

    Procedure Snd_Seq_Ev_Schedule_Real( Var Ev: Snd_Seq_Event_T; Q: LongInt; Relative: Boolean; RTime: Snd_Seq_Real_Time_T );
      Begin
        Ev.Flags := Ev.Flags and not( Snd_Seq_Time_Stamp_Mask or Snd_Seq_Time_Mode_Mask );
        Ev.Flags := Ev.Flags or Snd_Seq_Time_Stamp_Real;
        Case Relative of
          True:
            Ev.Flags := Ev.Flags or Snd_Seq_Time_Mode_Rel;
          False:
            Ev.Flags := Ev.Flags or Snd_Seq_Time_Mode_Abs;
        End; {case}
        Ev.Time.Time := RTime;
        Ev.Queue := Q;
      End;

    Procedure Snd_Seq_Ev_Set_Priority( Var Ev: Snd_Seq_Event_T; High_Prior: Boolean );
      Begin
        Ev.Flags := Ev.Flags and ( not Snd_Seq_Priority_Mask );
        Case High_Prior of
          True:
            Ev.Flags := Ev.Flags or Snd_Seq_Priority_High;
          False:
            Ev.Flags := Ev.Flags or Snd_Seq_Priority_Normal;
        End; {case}
      End;

    Procedure Snd_Seq_Ev_Set_Fixed( Var Ev: Snd_Seq_Event_T );
      Begin
        Ev.Flags := Ev.Flags and ( not Snd_Seq_Event_Length_Mask );
        Ev.Flags := Ev.Flags or Snd_Seq_Event_Length_Fixed;
      End;

    Procedure Snd_Seq_Ev_Set_Variable( Var Ev: Snd_Seq_Event_T; DataLen: LongInt; DataPtr: Pointer );
      Begin
        Ev.Flags := EV.Flags and ( not Snd_Seq_Event_Length_Mask );
        Ev.Flags := Ev.Flags or Snd_Seq_Event_Length_Variable;
        Ev.Data.Ext.Len := DataLen;
        Ev.Data.Ext.Ptr := DataPtr;
      End;

    Procedure Snd_Seq_Ev_Set_VarUsr( Var Ev: Snd_Seq_Event_T; DataLen: LongInt; DataPtr: Pointer );
      Begin
        Ev.Flags := EV.Flags and ( not Snd_Seq_Event_Length_Mask );
        Ev.Flags := Ev.Flags or Snd_Seq_Event_Length_VarUsr;
        Ev.Data.Ext.Len := DataLen;
        Ev.Data.Ext.Ptr := DataPtr;
      End;

    Procedure Snd_Seq_Ev_Set_Queue_Control( Var Ev: Snd_Seq_Event_T; Typ, Q, Val: LongInt );
      Begin
        Ev._Type := Typ;
        Snd_Seq_Ev_Set_Dest( Ev, Snd_Seq_Client_System, Snd_Seq_Port_System_Timer );
        Ev.Data.Queue.queue := Q;
        Ev.Data.Queue.Param.Value := Val;
      End;

    Procedure Snd_Seq_Ev_Set_Queue_Pos_Real( Var Ev: Snd_Seq_Event_T; Q: LongInt; RTime: Snd_Seq_Real_Time_T );
      Begin
        Ev._Type := Snd_Seq_Event_SetPos_Time;
        Snd_Seq_Ev_Set_Dest( Ev, Snd_Seq_Client_System, Snd_Seq_Port_System_Timer );
        Ev.Data.Queue.Queue := Q;
        Ev.Data.Queue.Param.Time.Time := RTime;
      End;

    Procedure Snd_Seq_Ev_Set_Queue_Pos_Tick( Var Ev: Snd_Seq_Event_T; Q: LongInt; TTime: Snd_Seq_Tick_Time_T );
      Begin
        Ev._Type := Snd_Seq_Event_SetPos_Tick;
        Snd_Seq_Ev_Set_Dest( Ev, Snd_Seq_Client_System, Snd_Seq_Port_System_Timer );
        Ev.Data.Queue.Queue := Q;
        Ev.Data.Queue.Param.Time.Tick := TTime;
      End;

    Function snd_seq_control_queue( Var seq: snd_seq_t; q, _type, value: LongInt; ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_control_queue';

    Function snd_seq_create_simple_port( seq: Psnd_seq_t; _name: PChar; caps, _type: DWord ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_create_simple_port';

    Function snd_seq_delete_simple_port( seq: Psnd_seq_t; port: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_delete_simple_port';

    Function snd_seq_connect_from( seq: Psnd_seq_t; my_port, src_client, src_port: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_connect_from';

    Function snd_seq_connect_to( seq: Psnd_seq_t; my_port, dest_client, dest_port: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_connect_to';

    Function snd_seq_disconnect_from( seq: Psnd_seq_t; my_port, src_client, src_port: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_disconnect_from';

    Function snd_seq_disconnect_to( seq: Psnd_seq_t; my_port, dest_client, dest_port: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_disconnect_to';

    Function snd_seq_set_client_name( seq: Psnd_seq_t; _name: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_name';

    Function snd_seq_set_client_event_filter( seq: Psnd_seq_t; event_type: LongInt ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_event_filter';

    Function snd_seq_set_client_pool_output( seq: Psnd_seq_t; size: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_pool_output';

    Function snd_seq_set_client_pool_output_room( seq: Psnd_seq_t; size: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_pool_output_room';

    Function snd_seq_set_client_pool_input( seq: Psnd_seq_t; size: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_set_client_pool_input';

    Function snd_seq_sync_output_queue( seq: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_sync_output_queue';

    Function snd_seq_parse_address( seq: Psnd_seq_t; addr: Psnd_seq_addr_t; str: PChar ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_parse_address';

    Function snd_seq_reset_pool_output( seq: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_reset_pool_output';

    Function snd_seq_reset_pool_input( seq: Psnd_seq_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_seq_reset_pool_input';

    Procedure Snd_Seq_Ev_Set_Note( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel, Dur: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_Note;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Note.Channel := Ch;
        Ev.Data.Note.Note := Key;
        Ev.Data.Note.Velocity := Vel;
        Ev.Data.Note.Duration := Dur;
      End;

    Procedure Snd_Seq_Ev_Set_NoteOn( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_NoteOn;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Note.Channel := Ch;
        Ev.Data.Note.Note := Key;
        Ev.Data.Note.Velocity := Vel;
      End;

    Procedure Snd_Seq_Ev_Set_NoteOff( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_NoteOff;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Note.Channel := Ch;
        Ev.Data.Note.Note := Key;
        Ev.Data.Note.Velocity := Vel;
      End;

    Procedure Snd_Seq_Ev_Set_KeyPress( Var Ev: Snd_Seq_Event_T; Ch, Key, Vel: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_KeyPRess;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Note.Channel := Ch;
        Ev.Data.Note.Note := Key;
        Ev.Data.Note.Velocity := Vel;
      End;

    Procedure Snd_Seq_Ev_Set_Controller( Var Ev: Snd_Seq_Event_T; Ch, Cc, Val: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_Controller;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Control.Channel := Ch;
        Ev.Data.Control.Param := Cc;
        Ev.Data.Control.Value := Val;
      End;

    Procedure Snd_Seq_Ev_Set_PgmChange( Var Ev: Snd_Seq_Event_T; Ch, Val: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_PgmChange;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Control.Channel := Ch;
        Ev.Data.Control.Value := Val;
      End;

    Procedure Snd_Seq_Ev_Set_PitchBend( Var Ev: Snd_Seq_Event_T; Ch, Val: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_PitchBend;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Control.Channel := Ch;
        Ev.Data.Control.Value := Val;
      End;

    Procedure Snd_Seq_Ev_Set_ChanPress( Var Ev: Snd_Seq_Event_T; Ch, Val: LongInt );
      Begin
        Ev._Type := Snd_Seq_Event_ChanPress;
        Snd_Seq_Ev_Set_Fixed( Ev );
        Ev.Data.Control.Channel := Ch;
        Ev.Data.Control.Value := Val;
      End;

    Procedure Snd_Seq_Ev_Set_SysEx( Var Ev: Snd_Seq_Event_T; DataLen: LongInt; DataPtr: Pointer );
      Begin
        Ev._Type := Snd_Seq_Event_SysEx;
        Snd_Seq_Ev_Set_Variable( Ev, DataLen, DataPtr );
      End;

(**************************************

    seq_midi_event.h

**************************************)

    Function snd_midi_event_new( bufsize: size_t; Var rdev: Psnd_midi_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_new';

    Function snd_midi_event_resize_buffer( dev: Psnd_midi_event_t; bufsize: size_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_resize_buffer';

    Procedure snd_midi_event_free( dev: Psnd_midi_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_free';

    Procedure snd_midi_event_init( dev: Psnd_midi_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_init';

    Procedure snd_midi_event_reset_encode( dev: Psnd_midi_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_reset_encode';

    Procedure snd_midi_event_reset_decode( dev: Psnd_midi_event_t );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_reset_decode';

    Procedure snd_midi_event_no_status( dev: Psnd_midi_event_t; _on: LongInt );
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_no_status';

   { encode from byte stream - return number of written bytes if success }
    Function snd_midi_event_encode( dev: Psnd_midi_event_t; buf: Pbyte; Count: Long; ev: Psnd_seq_event_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_encode';

    Function snd_midi_event_encode_byte( dev: Psnd_midi_event_t; c: LongInt; ev: Psnd_seq_event_t ): LongInt;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_encode_byte';

   { decode from event to bytes - return number of written bytes if success }
    Function snd_midi_event_decode( dev: Psnd_midi_event_t; buf: Pbyte; count: Long; ev: Psnd_seq_event_t ): Long;
     {$IfDef FreePascal} cdecl; {$EndIf}
      external External_library name 'snd_midi_event_decode';

    Function _SND_SEQ_TYPE( x: LongInt ): LongInt;
      Begin
        _SND_SEQ_TYPE := 1 shl x;
      End;

    Function _SND_SEQ_TYPE_OPT( x: LongInt ): LongInt;
      Begin
        _SND_SEQ_TYPE_OPT := x shl 24;
      End;

    Function snd_seq_type_check( Var Ev: Snd_Seq_Event_T; x: LongInt ): LongInt;
      Begin
        snd_seq_type_check := ( ev._type ) and ( _SND_SEQ_TYPE( x ) );
      End;

    Function snd_seq_ev_is_result_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_result_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_RESULT );
      End;

    Function snd_seq_ev_is_note_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_note_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_NOTE );
      End;

    Function snd_seq_ev_is_control_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_control_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_CONTROL );
      End;

    Function snd_seq_ev_is_channel_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_channel_type := ev._type and ( ( _SND_SEQ_TYPE( SND_SEQ_EVFLG_NOTE ) ) or
                                                     ( _SND_SEQ_TYPE(SND_SEQ_EVFLG_CONTROL ) ) );
      End;

    Function snd_seq_ev_is_queue_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_queue_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_QUEUE );
      End;

    Function snd_seq_ev_is_message_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_message_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_MESSAGE );
      End;

    Function snd_seq_ev_is_subscribe_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_subscribe_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_CONNECTION );
      End;

    Function snd_seq_ev_is_sample_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_sample_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_SAMPLE );
      End;

    Function snd_seq_ev_is_user_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_user_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_USERS );
      End;

    Function snd_seq_ev_is_instr_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_instr_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_INSTR );
      End;

    Function snd_seq_ev_is_fixed_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_fixed_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_FIXED );
      End;

    Function snd_seq_ev_is_variable_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_variable_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_VARIABLE );
      End;

    Function snd_seq_ev_is_varusr_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_varusr_type := snd_seq_type_check( ev, SND_SEQ_EVFLG_VARUSR );
      End;

    Function snd_seq_ev_is_reserved( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_is_reserved := not ( ev._type );
      End;

    Function snd_seq_ev_is_prior( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_prior := ( ev.flags and SND_SEQ_PRIORITY_MASK ) = SND_SEQ_PRIORITY_HIGH;
      End;

    Function snd_seq_ev_length_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_length_type := ev.flags and SND_SEQ_EVENT_LENGTH_MASK;
      End;

    Function snd_seq_ev_is_fixed( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_fixed := snd_seq_ev_length_type( ev ) = SND_SEQ_EVENT_LENGTH_FIXED;
      End;

    Function snd_seq_ev_is_variable( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_variable := snd_seq_ev_length_type( ev ) = SND_SEQ_EVENT_LENGTH_VARIABLE;
      End;

    Function snd_seq_ev_is_varusr( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_varusr := snd_seq_ev_length_type( ev ) = SND_SEQ_EVENT_LENGTH_VARUSR;
      End;

    Function snd_seq_ev_timestamp_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_timestamp_type := ev.flags and SND_SEQ_TIME_STAMP_MASK;
      End;

    Function snd_seq_ev_is_tick( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_tick := snd_seq_ev_timestamp_type( ev ) = SND_SEQ_TIME_STAMP_TICK;
      End;

    Function snd_seq_ev_is_real( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_real := snd_seq_ev_timestamp_type( ev ) = SND_SEQ_TIME_STAMP_REAL;
      End;

    Function snd_seq_ev_timemode_type( Var ev: Snd_Seq_Event_T ): LongInt;
      Begin
        snd_seq_ev_timemode_type := ev.flags and SND_SEQ_TIME_MODE_MASK;
      End;

    Function snd_seq_ev_is_abstime( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_abstime := snd_seq_ev_timemode_type( ev ) = SND_SEQ_TIME_MODE_ABS;
      End;

    Function snd_seq_ev_is_reltime( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_reltime := snd_seq_ev_timemode_type( ev ) = SND_SEQ_TIME_MODE_REL;
      End;

    Function snd_seq_ev_is_direct( Var ev: Snd_Seq_Event_T ): Boolean;
      Begin
        snd_seq_ev_is_direct := ev.queue = SND_SEQ_QUEUE_DIRECT;
      End;

    Procedure snd_seq_ev_set_queue_start( Var Ev: Snd_Seq_Event_T; q: LongInt );
      Begin
        snd_seq_ev_set_queue_control( ev, SND_SEQ_EVENT_START, q, 0 );
      End;

    Procedure snd_seq_ev_set_queue_stop( Var ev: Snd_Seq_Event_T; q: LongInt );
      Begin
        snd_seq_ev_set_queue_control( ev, SND_SEQ_EVENT_STOP, q, 0 );
      End;

    Procedure snd_seq_ev_set_queue_continue( Var ev: Snd_Seq_Event_T; q: LongInt );
      Begin
        snd_seq_ev_set_queue_control( ev, SND_SEQ_EVENT_CONTINUE, q, 0 );
      End;

    Procedure snd_seq_ev_set_queue_tempo( Var ev: Snd_Seq_Event_T; q, val: LongInt );
      Begin
        snd_seq_ev_set_queue_control( ev, SND_SEQ_EVENT_TEMPO, q, val );
      End;

    Function snd_seq_start_queue( Var Seq: snd_seq_t; q: LongInt; Ev: Psnd_seq_event_t ): LongInt;
      Begin
        snd_seq_start_queue := snd_seq_control_queue( seq, q, SND_SEQ_EVENT_START, 0, ev );
      End;

    Function snd_seq_stop_queue( Var seq: snd_seq_t; q: LongInt; ev: Psnd_seq_event_t ): LongInt;
      Begin
        snd_seq_stop_queue := snd_seq_control_queue( seq, q, SND_SEQ_EVENT_STOP, 0, ev );
      End;

    Function snd_seq_continue_queue( Var seq: snd_seq_t; q: LongInt; ev: Psnd_seq_event_t ): LongInt;
      Begin
        snd_seq_continue_queue := snd_seq_control_queue( seq, q, SND_SEQ_EVENT_CONTINUE, 0, ev );
      End;

    Function snd_seq_change_queue_tempo( Var seq: snd_seq_t; q, tempo: LongInt; ev: Psnd_seq_event_t ): LongInt;
      Begin
        snd_seq_change_queue_tempo := snd_seq_control_queue( seq, q, SND_SEQ_EVENT_TEMPO, tempo, ev );
      End;

{----------------------------------------------------------------------------}

  End.




