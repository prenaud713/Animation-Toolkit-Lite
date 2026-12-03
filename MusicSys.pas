(*****************************************************************************

  MusicSystem
    version 1.24

  This unit contains an easy to use background music playing system.

  Purpose:
    This unit allows a program to play music on the computer's built in sound
      system without worry about the type of soundsystem or feeding in the
      notes.

  How it works:
    The music is programmed into a circular queue so that it can continue
      playing until directed to stop.
    DOS:  The music playing is done in the background by utilizing the
          computer's timing interrupt.  This allows the music procedure to
          gain control 18.2 times per second.
    OS/2: the music is handled by MCI system or reverts to a simulated
          timer interupt system using a seperate thread.
    Windows:
          Simular to the OS/2 system except for where they're different.
    If a sound card is unavailable, the unit uses the system's default
      speaker to pipe music for voice 1 only.

  Features:
    The procedure does not effect the computer's timing mechanism and thus
      is fully compatible with all pop-up utilities and multitasking
      operating systems.
    Thread safe on a unit level.

  Limitations:
    Linux version unfinished due to limited availability of MIDI drivers.

  Versions:
    0.10 - Original beta unit.
    0.20 - Added support for Speed Pascal/2.
    0.30 - Added multiple queues for better music management.
    1.00 - Updated code for Windows with many other enhancements.
    1.10 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.20 - Updated code for Linux. (Unfinished)
    1.21 - Updated code for tracing.
    1.22 - Consolidated procedures to reduce code size.
    1.23 - Updated code to operate better under OS/2.
    1.24 - Minor change for Arm.

  Authors:
    Paul Renaud - 2023-2024, 2016-2021, 1996.

  Compilers:
    Turbo Pascal versions 4.0 to 6.0.
    Speed Pascal/2 version 1.5.
    Virtual Pascal version 2+
    Free Pascal versions 2.1+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(Untested), Intel(Untested)
    MS-DOS, MDOS, PC-DOS
    Windows (32/64)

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

Unit MusicSys;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   { Compiler Directive: Generate overlay code: Off - PLEASE DO NOT CHANGE! }
    {$O-}

    Uses
      MiscBase,
      NoteCore;

(*************************************************

  Procedure:  Add a note to the music queue.

    This procedure is one of the procedures for
    adding notes to the music system.  Notes must
    be one of the predefined values while Length
    is in ticks.

*************************************************)

    Procedure Add_Note_To_Music( Voice: Voice_Range; New_Note: Notes; New_Octave: Octave_Range; Length: Word );

(*************************************************

  Procedure:  Add quiet to the music queue.

    This procedure is one of the procedures for
    adding silence areas to the music system.
    Notes must be one of the predefined values
    while Length is in ticks.

*************************************************)

    Procedure Add_Quiet_To_Music( Voice: Voice_Range; Length: Word );

(*************************************************

  Procedure:  Add cease to the music queue.

    This procedure is adds the ceise command to
    the music system queue which halts the entire
    voice.

*************************************************)

    Procedure Add_Cease_To_Music( Voice: Voice_Range );

(*************************************************

  Procedure:  Add Alteration to the music queue.

    This procedure is adds a voice alteration to
    the music system queue which changes the given
    voice.

*************************************************)

    Procedure Add_Alteration_To_Music( Voice: Voice_Range; A_Something: Word );

(***************************************

  Procedure:  Clear the music.

    This procedure will stop any music
    playing and clear the music queue
    for new music to be added, or for
    memory reclaiming.

***************************************)

    Procedure Clear_Music;

(***************************************

  Procedure:  Start the music.

    This procedure begins the playing of
    the music in the music queue. It
    must be called to begin playing of
    music after the music tones is
    placed in the music queue.  Music
    begins where it was left off.

***************************************)

    Procedure Start_Music;

(***************************************

  Procedure:  Stop the music.

    This procedure stops the playing of
    the notes in the music queue.  The
    music will halt until Start_Music is
    executed.  The music queue will
    remain intact.

***************************************)

    Procedure Stop_Music;

(***************************************

  Function:  Playing music?

    This function returns true if any of
    the musical voices are background
    playing at the time, otherwise it
    returns false.

***************************************)

    Function Playing_Music: Boolean;

(***************************************

  Function:  Create Music Structure.

    This function creates a music
    structure that can be Updated with-
    out the worry about disrupting the
    playing music structure.  It returns
    zero if successful, otherwise, it
    returns an error code.

***************************************)

    Function Create_Music_Structure( Var Music_Structure: Pointer; Its_Name: String ): Integer_Type;

(***************************************

  Function:  Destroy Music Structure.

    This function destroys a music
    structure, returning it's memory to
    the heap.  It returns zero if
    successful, otherwise, it returns an
    error code.

***************************************)

    Function Destroy_Music_Structure( Var Music_Structure: Pointer ): Integer_Type;

(*************************************************

  Function:  Add a note to the music structure.

    This function adds a note to the music
    structure.  Notes must be one of the pre-
    defined values while Length is in ticks. It
    returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Add_Note_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range; New_Note: Notes;
                                          New_Octave: Octave_Range; Length: Word ): Integer_Type;

(*************************************************

  Function:  Add quiet to the music structure.

    This function adds a period of silence to the
    music structure.  Length is in ticks.  It
    returns zero if successful, otherwise it
    returns an error code.

*************************************************)

    Function Add_Quiet_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range; Length: Word ): Integer_Type;

(*************************************************

  Function:  Add cease to the music structure.

    This function adds the ceise command to the
    music structure which halts the entire voice.
    It returns zero if successful, otherwise it
    returns an error code.

*************************************************)

    Function Add_Cease_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range ): Integer_Type;

(***********************************************************

  Function:  Add voice alteration to the music structure.

    This function adds a voice alternation to the music
    structure which changes the specified voice.  It returns
    zero if successful, otherwise it returns an error code.

***********************************************************)

    Function Add_Alteration_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range;
                                                A_Something: Word ): Integer_Type;

(***************************************

  Function:  Swap music structure.

    This function swaps the music
    structure in the music queue to the
    supplied one.  The music system is
    stopped if it's playing before the
    swap occurs.  The music structure
    that was previously in the play
    structure will be returned in the
    music structure.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Swap_Music( Var Music_Structure: Pointer ): Integer_Type;

(***************************************

  Function:  Valid music structure?

    This function returns true if the
    pointer contains a valid music
    structure, otherwise it returns
    false.

***************************************)

    Function Valid_Music_Structure( Music_Structure: Pointer ): Boolean;

{----------------------------------------------------------------------------}

  Implementation

   { Add additional tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef MSDOS}
      DOS,
     {$Else}
      PPTCrt,
      Threads,
     {$IfDef Linux}
     {$IfDef FreePascal}
      BaseUnix,
     {$EndIf} {FP}
      LinuxAPI,
     {$IfNDef SpeedPascal}
      Linux,
     {$EndIf} {SP}
     {$EndIf} {Lnx}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      MMIO,  { Appears to be unfinished }
      BSEDos,
     {$Else}
     {$IfDef FreePascal}
      MCI,
      MMIO,
      DosCalls,
     {$EndIf} {FP}
     {$IfDef VirtualPascal}
      OS2MM,
      OS2Base,
     {$EndIf} {VP}
     {$EndIf} {SP}
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      MMSystem,
     {$IfDef SpeedPascal}
      WinBase,
     {$EndIf} {SP}
     {$EndIf} {Win}
     {$EndIf} {DOS}
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

    Const
     { This allows for overriding the regular sound system.  When false, it will use the fallback system speaker }
      No_OverRide = True;

     { These define the internal commands }
      Play_Command = 0;
      Cease_Command = 1;
      Quiet_Command = 2;
      Alter_Command = 3;

     { This defines the DOS interrupt time span }
      Adjustment = 18.2;

     { This is used to confirm valid data }
      Identifier = 49693944;

     { This determines the thread state }
     {$IfDef FreePascal}
      Thread_State = Commit_Entire_Stack;  { Free Pascal doesn't know how to deal with uncommited stacks }
     {$Else}
      Thread_State = 0;
     {$EndIf}

     { This determines the thread stack size }
     {$IfDef CPU64}
      Thread_Stack_Size = 128000;
     {$Else}
      Thread_Stack_Size = 32000;  { Must be at least 20000 for SpeedPascal/2 }
     {$EndIf}

     { These values are defined because SpeedPascal is incomplete }
     {$IfDef SpeedPascal}
     {$IfDef OS2}
      MCI_Open = 1;
      MCI_Close = 2;
      MCI_Play = 4;
      MCI_Seek = 5;
      MCI_Stop = 6;
      MCI_Status = 10;
      MCI_Set = 12;
      MCI_SysInfo = 15;
      MCI_Wait = $2;
      MCI_DevType_Sequencer_Name: PChar = 'Sequencer';
      MCI_DevType_Sequencer = 8;
      MCI_Open_Element = $100;
      MCI_Open_Shareable = $2000;
      MCI_ReadOnly = $8000;
      MCI_Set_Time_Format = $10000;
      MCI_To_Start = $100;
      MCI_Status_Mode = $3;
      MCI_Status_Item = $100;
      MCI_Mode_Play = $3;
      MCI_SysInfo_InstallName = $800;
      MCISendCommand_Name: CString = 'mciSendCommand';
      MMIORead_Name: CString = 'mmioRead';
      MCI_Format_MilliSeconds = $1;
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      MCI_Play = $806;
      MCI_Open = $803;
      MCI_Close = $804;
      MCI_Stop = $808;
      MCI_Set = $80D;
      MCI_Status = $814;
      MCI_Wait = $2;
      MCI_Open_Type = $2000;
      MCI_Open_Element = $200;
      MCI_Format_MilliSeconds = 0;
      MCI_Set_Time_Format = $400;
      MCI_Status_Mode = $4;
      MCI_Status_Item = $100;
      MCI_String_Offset = 512;
      MCI_Mode_Play = MCI_String_Offset + 14;
     {$EndIf} {Win}
     {$EndIf} {SP}

    Type
     { Defines the hold type }
      Hold_Type = Word;

     { This is the music queue structure. }
      Note_Node_Pointer = ^Note_Node_Record;
      Note_Node_Record = Record
                           Next,
                           Previous: Note_Node_Pointer;
                           Length: Hold_Type;
                           Command_Type: Byte;
                           Note: Notes;
                           Octave: Octave_Range;
                         End;
      Music_Pointer_Array = Array[ Low_Voice .. High_Voice ] of Note_Node_Pointer;
      Music_Structure = Record
                          Identity: LongInt;
                          Chain: Music_Pointer_Array;
                          Lock: Semaphore_Type;
                          FileName: String;
                        End;
      Music_Structure_Pointer = ^Music_Structure;
     {$IfDef MSDOS}
      LongWord = LongInt;
     {$EndIf}

     { These types are defined because SpeedPascal is incomplete - DO NOT CHANGE! }
     {$IfDef SpeedPascal}
     {$IfDef OS2}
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
      MCI_Play_Parms = packed Record
                         hwndCallback: hwnd;
                         ulFrom,
                         ulTo: ULong;
                       End;
      PMCI_Play_Parms = ^MCI_Play_Parms;
      MCI_Seq_Set_Parms = packed Record
                            hwndCallback: HWnd;
                            ulTimeFormat,
                            ulSpeedFormat,
                            ulAudio,
                            ulLevel,
                            ulOver,
                            ulItem,
                            ulValue,
                            ulTempo,
                            ulPort,
                            ulSlave,
                            ulMaster,
                            ulOffset: ULong;
                          End;
      PMCI_Seq_Set_Parms = ^MCI_Seq_Set_Parms;
      MCI_Status_Parms = packed Record
                           hwndCallback: Hwnd;
                           ulReturn,
                           ulItem,
                           ulValue: ULong;
                         End;
      PMCI_Status_Parms = ^MCI_Status_Parms;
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
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      PAnsiChar = CString;
      MCI_Play_Parms = packed Record
                         dwCallback,
                         dwFrom,
                         dwTo: DWord;
                       End;
      MCI_Open_Parms = packed Record
                         dwCallback: DWord;
                         wDeviceID: mciDeviceID;
                         lpstrDeviceType,
                         lpstrElementName,
                         lpstrAlias: PChar;
                       End;
      MCI_Seq_Set_Parms = packed Record
                            dwCallback,
                            dwTimeFormat,
                            dwAudio,
                            dwTempo,
                            dwPort,
                            dwSlave,
                            dwMaster,
                            dwOffset: DWord;
                          End;
      MCI_Generic_Parms = packed Record
                            dwCallback: DWord;
                          End;
      MCI_Status_Parms = packed Record
                           dwCallback,
                           dwReturn,
                           dwItem,
                           dwTrack: DWord;
                         End;
     {$EndIf} {Win}
     {$EndIf} {SP}

    Var
     { This holds the location of the old exit procedure. }
      Exit_Routine: Pointer;

     { This holds the currently playing music structure }
      Using: Music_Structure;

     { This points to the current note on the music queue. }
      Music_Pointer: Music_Pointer_Array;

     { This holds the current count of the music timer. }
      Music_Count: Array[ Low_Voice .. High_Voice ] of LongInt;

     {$IfDef MSDOS}
     { This holds the location of the old timer interrupt procedure. }
      Old_Interrupt: Pointer;
     {$Else}
     { This holds the thread Identification for the music handler. }
      Thread_Handle: Thread_Handle_Type;
     {$EndIf}

     { This semaphore signals the thread to end }
      Stop_Thread: Signal_Semaphore_Type;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     {$IfDef OS2}
      MIDI_Handle: LongInt;
      Sequencer_Name: packed Array[ 1 .. 256 ] of Char;
      Sound_System: Boolean;
     {$EndIf}

     {$IfDef WindowsAll}
      MIDI_Handle: LongInt;
      Sound_System: Boolean;
     {$EndIf}

   { These routines are defined because SpeedPascal is incomplete }
   {$IfDef SpeedPascal}
    Imports
     {$IfDef OS2}
      Function MCISendCommand( usDeviceId, usMessage, ulParam1: ULong; Var Param2; usUserParm: ULong ): ULong; Far;
        ApiEntry; MDM name 'mciSendCommand';

      Function mmioRead( mmIO: hmmio; pchBuffer: PChar; cBytes: LongInt ): LongInt; Far;
        ApiEntry; MMIO name 'mmioRead';

      Function MCIGetErrorString( ulError: ULong; pszBuffer: CString; usLength: UShort ): ULong;
        ApiEntry; MDM name 'mciGetErrorString';
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      Function MCISendCommand( mciId: mciDeviceID; uMessage: ULong; dwParam1, dwParam2: DWord ): MCIError;
        APIEntry; 'winmm' name 'mciSendCommandA';

      Function MidiOutGetNumDevs: DWord;
        APIEntry; 'winmm' name 'midiOutGetNumDevs'
     {$EndIf} {Win}
    End;
   {$EndIf} {SP}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert pchar.

    This function converts a pchar value
    into a string value.

***************************************)

    Function Convert_PChar( Var Data ): String;
      Var
        Stuff: packed Array[ 0 .. 256 ] of Char absolute Data;
        Indexer: Word_Type;
        Result_String: String;
      Begin
       { Initialize variables }
        Indexer := 0;
        Result_String := '';
       { Loop until we get to our limit or a nul character }
        While ( Indexer < 256 ) and ( Stuff[ Indexer ] <> #0 ) do
          Begin
           { Copy the value into our string }
            Result_String := Result_String + Stuff[ Indexer ];
            Inc( Indexer )
          End;
       { Set the return value }
        Convert_PChar := Result_String;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map error code.

    This function takes an error code
    and returns a string for it.

***************************************)

    Function Map_Error_Code( Error_Code: LongInt ): String;
      Var
        My_Result: LongInt;
       {$IfDef SpeedPascal}
        Error_String: CString;
       {$Else}
       {$IfDef VirtualPascal}
        Error_String: PChar;
       {$Else}
        Error_String: String;
       {$EndIf} {VP}
       {$EndIf} {SP}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Error_Code starting' );
       {$EndIf}
        Error_String := 'Unknown error                                                                                  ' + #0;
       {$IfDef OS2}
       {$IfDef FreePascal}
        My_Result := MCIGetErrorString( Error_Code, @Error_String[ 1 ], SizeOf( Error_String ) - 1 );
       {$Else}
        My_Result := MCIGetErrorString( Error_Code, Error_String, SizeOf( Error_String ) );
       {$EndIf} {FP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Map_Error_Code: MCIGetErrorString error ', My_Result );
             {$EndIf}
            End;
        Map_Error_Code := Convert_PChar( Error_String );
       {$Else}
       {$IfDef WindowsAll}
       {$IfDef SpeedPascal}
        If not MCIGetErrorString( Error_Code, Error_String, SizeOf( Error_String ) )
       {$Else}
       {$IfDef VirtualPascal}
        If not MCIGetErrorString( Error_Code, Error_String, SizeOf( Error_String ) )
       {$Else}
        If not MCIGetErrorString( Error_Code, @Error_String[ 1 ], SizeOf( Error_String ) - 1 )
       {$EndIf} {VP}
       {$EndIf} {SP}
          then
            Error_String := 'Unknown error';
        Map_Error_Code := Convert_PChar( Error_String );
       {$Else}
{Unfinished}
        My_Result := 0;
        Map_Error_Code := 'Unfinished';
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Error_Code finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add to chain.

    This procedure adds the note to a
    node on the circular music queue at
    the end of the music queue.

***************************************)

    Procedure Add_To_Chain( Var Music: Music_Structure; Voice, New_Command: Byte;
                            New_Note: Notes; New_Octave: Octave_Range; New_Length: Hold_Type );
      Var
        Temporary_Pointer: Note_Node_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Chain starting' );
       {$EndIf}
        If Music.Chain[ Voice ] = Nil
          then
            Begin
             { Allocate memory for the note }
              Memory_Lock;
              New( Music.Chain[ Voice ] );
              Memory_Unlock;
              If Music.Chain[ Voice ] = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Add_To_Chain exiting, Memory allocation error' );
                   {$EndIf}
                    Exit;
                  End
                else
                  With Music.Chain[ Voice ]^ Do
                    Begin
                     { Put the note in the structure }
                      Next := Music.Chain[ Voice ];
                      Previous := Music.Chain[ Voice ];
                      Command_Type := New_Command;
                      Note := New_Note;
                      Octave := New_Octave;
                      Length := New_Length;
                    End;
            End
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( Temporary_Pointer );
              Memory_Unlock;
              If Temporary_Pointer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Add_To_Chain exiting, Memory allocation error' );
                   {$EndIf}
                    Exit;
                  End
                else
                  With Temporary_Pointer^ Do
                    Begin
                     { Set up the note }
                      Command_Type := New_Command;
                      Note := New_Note;
                      Octave := New_Octave;
                      Length := New_Length;
                      Next := Music.Chain[ Voice ]^.Next;
                      Previous := Music.Chain[ Voice ]^.Next^.Previous;
                    End;
             { Put the new node note in the chain }
              Music.Chain[ Voice ]^.Next^.Previous := Temporary_Pointer;
              Music.Chain[ Voice ]^.Next := Temporary_Pointer;
              Music.Chain[ Voice ] := Temporary_Pointer;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Chain finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add Alteration to chain.

    This procedure adds the voice
    alteration to a node on the circular
    music queue at the end of the music
    queue.

***************************************)

    Procedure Add_Alteration_To_Chain( Var Music: Music_Structure; Voice: Byte; A_Something: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Alteration_To_Chain starting' );
       {$EndIf}
{Unfinished}
        { Put new command in the chain }
        Add_To_Chain( Music, Voice, Alter_Command, C, 0, 0 );
{Unfinished}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Alteration_To_Chain finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add note to chain.

    This procedure adds the note to a
    node on the circular music queue at
    the end of the music queue.

***************************************)

    Procedure Add_Note_To_Chain( Var Music: Music_Structure; Voice: Byte; New_Note: Notes;
                                 New_Octave: Octave_Range; New_Length: Hold_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Note_To_Chain starting' );
       {$EndIf}
        { Put new command in the chain }
        Add_To_Chain( Music, Voice, Play_Command, New_Note, New_Octave, New_Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Note_To_Chain finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add cease to chain.

    This procedure adds the given
    information to a node on the
    circular music queue at the end of
    the music queue.

***************************************)

    Procedure Add_Cease_To_Chain( Var Music: Music_Structure; Voice: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Cease_To_Chain starting' );
       {$EndIf}
        { Put new command in the chain }
        Add_To_Chain( Music, Voice, Cease_Command, C, 8, 0 );
       { Make effect immediate }
        Music.Chain[ Voice ] := Music.Chain[ Voice ]^.Next;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Cease_To_Chain finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add quiet to chain.

    This procedure adds the given
    information to a node on the
    circular music queue at the end of
    the music queue.

***************************************)

    Procedure Add_Quiet_To_Chain( Var Music: Music_Structure; Voice: Byte; New_Length: Hold_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Quiet_To_Chain starting' );
       {$EndIf}
        { Put new command in the chain }
        Add_To_Chain( Music, Voice, Quiet_Command, C, 8, New_Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Quiet_To_Chain finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove from chain.

    This procedure removes the current
    music data, the one on the top of
    the music queue, from the music note
    queue.

***************************************)

    Procedure Remove_From_Chain( Var Music: Music_Structure; Voice: Byte );
      Var
        Temporary_Pointer: Note_Node_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remove_From_Chain starting' );
       {$EndIf}
        If Music.Chain[ Voice ] <> Nil
          then
            If Music.Chain[ Voice ]^.Next <> Music.Chain[ Voice ]
              then
                Begin
                 { Remove the element from the structure }
                  Temporary_Pointer := Music.Chain[ Voice ];
                  Music.Chain[ Voice ] := Music.Chain[ Voice ]^.Previous;
                  Temporary_Pointer^.Next^.Previous := Music.Chain[ Voice ];
                  Music.Chain[ Voice ]^.Next := Temporary_Pointer^.Next;
                 { Release the memory to the system }
                  Memory_Lock;
                  Dispose( Temporary_Pointer );
                  Memory_Unlock;
                End
              else
                Begin
                 { Release the memory to the system }
                  Memory_Lock;
                  Dispose( Music.Chain[ Voice ] );
                  Memory_Unlock;
                 { Clean out the structure }
                  Music.Chain[ Voice ] := Nil;
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remove_From_Chain finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal start music.

    This procedure signals to the music
    system to start the music.

***************************************)

    Procedure Internal_Start_Music;
      Const
        Title = 'Internal_Start_Music';
      Var
        Indexer: Integer_Type;
       {$IfNDef MSDOS}
        My_Result,
        Send_Flags: LongInt;
       {$IfDef OS2}
        Play_Data: MCI_Play_Parms;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Play_Data: MCI_Play_Parms;
       {$EndIf} {Win}
       {$EndIf} {DOS}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
       {$IfDef OS2}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Play_Data, SizeOf( Play_Data ), #0 );
              Send_Flags := 0;
              My_Result := MCISendCommand( MIDI_Handle, MCI_Play, Send_Flags, Play_Data, 0 );
              If My_Result = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, successful' );
                   {$EndIf}
                    Exit;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( Play ) error', My_Result );
                    TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Play ) error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$Else}
       {$IfDef WindowsAll}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Play_Data, SizeOf( Play_Data ), #0 );
              Send_Flags := 0;
              My_Result := MCISendCommand( MIDI_Handle, MCI_Play, Send_Flags, LongInt( @Play_Data ) );
              If My_Result = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, successful' );
                   {$EndIf}
                    Exit;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( Play ) error', My_Result );
                    TWriteLn( Trace_File, Title + ' --- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Play ) error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$Else}
       {$IfDef Linux}
        Indexer := 0;
       {$Else}
        Not yet finished.
       {$EndIf} {Lnx}
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {DOS}
        For Indexer := Low_Voice to High_Voice do
          Music_Count[ Indexer ] := 0;
        Music_Pointer := Using.Chain;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start music.

    As previously defined.

***************************************)

    Procedure Start_Music;
      Const
        Title = 'Start_Music';
      Var
        My_Result: Integer_Type;
       {$IfNDef MSDOS}
        Send_Flags: LongInt;
        Hold_String: String;
       {$IfDef OS2}
        Open_Data: MCI_Open_Parms;
        Set_Data: MCI_Seq_Set_Parms;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Open_Data: MCI_Open_Parms;
        Set_Data: MCI_Seq_Set_Parms;
       {$EndIf} {Win}
        Continue: Boolean;
       {$EndIf} {DOS}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       {$IfDef OS2}
        If Sound_System and ( MIDI_Handle = 0 )
          then
            Begin
              If Using.FileName <> ''
                then
                  Begin
                    Continue := True;
                   { Open the device and set the filename }
                    Hold_String := Using.FileName + #0;
                    FillChar( Open_Data, SizeOf( Open_Data ), #0 );
                    Open_Data.pszDeviceType := MCI_DevType_Sequencer_Name;
                    Open_Data.pszElementName := @Hold_String[ 1 ];
                    Send_Flags := MCI_Wait or MCI_Open_Element or MCI_Open_Shareable or MCI_ReadOnly;
                    My_Result := MCISendCommand( 0, MCI_Open, Send_Flags, Open_Data, 0 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Open ) error', My_Result );
                          TWriteLn( Trace_File, Title +  '--- ' + Map_Error_Code( My_Result ) );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Open ) error', My_Result );
                         {$EndIf}
                          Continue := False;
                        End
                      else
                        MIDI_Handle := Open_Data.usDeviceID;
                    If Continue
                      then
                        Begin
                          FillChar( Set_Data, SizeOf( Set_Data ), #0 );
                          Set_Data.ulTimeFormat := MCI_Format_MilliSeconds;
                          Send_Flags := MCI_Wait or MCI_Set_Time_Format;
                          My_Result := MCISendCommand( MIDI_Handle, MCI_Set, Send_Flags, Set_Data, 0 );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Set ) error', My_Result );
                                TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Set ) error', My_Result );
                               {$EndIf}
                                Continue := False;
                              End;
                        End;
                    If Continue
                      then
                        Begin
                         { Rewind the music to the beginning }
                          Send_Flags := MCI_Wait or MCI_To_Start;
                          My_Result := MCISendCommand( MIDI_Handle, MCI_Seek, Send_Flags, Set_Data, 0 );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Seek ) error', My_Result );
                                TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Seek ) error', My_Result );
                               {$EndIf}
                                Continue := False;
                              End;
                        End;
                  End;
            End;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        If Sound_System and ( MIDI_Handle = 0 )
          then
            Begin
              If Using.FileName <> ''
                then
                  Begin
                    Continue := True;
                   { Open the device and set the filename }
                    Hold_String := Using.FileName + #0;
                    FillChar( Open_Data, SizeOf( Open_Data ), #0 );
                    Open_Data.LpStrDeviceType := 'Sequencer' + #0;
                    Open_Data.LPStrElementName := @Hold_String[ 1 ];
                    Send_Flags := MCI_Open_Type or MCI_Wait or MCI_Open_Element;
                    My_Result := MCISendCommand( 0, MCI_Open, Send_Flags, LongInt( @Open_Data ) );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Open ) error', My_Result );
                          TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Open ) error', My_Result );
                         {$EndIf}
                          Continue := False;
                        End
                      else
                        MIDI_Handle := Open_Data.wDeviceID;
                    If Continue
                      then
                        Begin
                          FillChar( Set_Data, SizeOf( Set_Data ), #0 );
                          Set_Data.dwTimeFormat := MCI_Format_MilliSeconds;
                          Send_Flags := MCI_Wait or MCI_Set_Time_Format;
                          My_Result := MCISendCommand( MIDI_Handle, MCI_Set, Send_Flags, LongInt( @Set_Data ) );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Set ) error', My_Result );
                                TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Set ) error', My_Result );
                               {$EndIf}
                                Continue := False;
                              End;
                        End;
                    If Continue
                      then
                        Begin
                        End;
                  End;
            End;
       {$EndIf} {Win}
       { Start the music }
        Internal_Start_Music;
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal stop music.

    This procedure signals to the music
    system to stop playing the music.

***************************************)

    Procedure Internal_Stop_Music;
      Const
        Title = 'Internal_Stop_Music';
      Var
       {$IfNDef MSDOS}
        My_Result: LongInt;
       {$IfDef OS2}
        Stop_Data: MCI_Generic_Parms;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Stop_Data: MCI_Generic_Parms;
       {$EndIf} {Win}
       {$EndIf} {DOS}
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef OS2}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Stop_Data, SizeOf( Stop_Data ), #0 );
              My_Result := MCISendCommand( MIDI_Handle, MCI_Stop, MCI_Wait, Stop_Data, 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Stop ) error', My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Stop ) error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              Time_Delay( 4 );
              For Indexer := Low_Voice to High_Voice do
                Music_Pointer[ Indexer ] := Nil;
              Stop_All_Voices;
            End;
       {$Else}
       {$IfDef WindowsAll}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Stop_Data, SizeOf( Stop_Data ), #0 );
              My_Result := MCISendCommand( MIDI_Handle, MCI_Stop, MCI_Wait, LongInt( @Stop_Data ) );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Stop ) error', My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
{}                  If My_Result <> 303
                      then
                        Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Stop ) error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              Time_Delay( 4 );
              For Indexer := Low_Voice to High_Voice do
                Music_Pointer[ Indexer ] := Nil;
              Stop_All_Voices;
            End;
       {$Else}
        Time_Delay( 4 );
       { Stop the structures }
        For Indexer := Low_Voice to High_Voice do
          Music_Pointer[ Indexer ] := Nil;
       { Stop the music }
        Stop_All_Voices;
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Stop music.

    As previously defined.

***************************************)

    Procedure Stop_Music;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Music starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Stop_Music: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Stop_Music: Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Stop the music }
        Internal_Stop_Music;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Stop_Music: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Stop_Music: Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Stop_Music finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Clear music.

    As previously defined.

***************************************)

    Procedure Clear_Music;
      Const
        Title = 'Clear_Music';
      Var
        My_Result: Integer_Type;
       {$IfDef OS2}
        Data: MCI_Generic_Parms;
       {$EndIf}
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Stop the music }
        Internal_Stop_Music;
       {$IfDef OS2}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Data, SizeOf( Data ), #0 );
              My_Result := MCISendCommand( MIDI_Handle, MCI_Close, 0, Data, 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Close ) error', My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Close ) error', My_Result );
                   {$EndIf}
                  End;
              MIDI_Handle := 0;
            End;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              My_Result := MCISendCommand( MIDI_Handle, MCI_Close, 0, 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Close ) error', My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Close ) error', My_Result );
                   {$EndIf}
                  End;
              MIDI_Handle := 0;
            End;
       {$EndIf} {Win}
        For Indexer := Low_Voice to High_Voice do
          While ( Using.Chain[ Indexer ] <> Nil ) Do
            Remove_From_Chain( Using, Indexer );
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Music playing?

    This function returns true if any of
    the music queues are playing.

***************************************)

    Function Music_Playing: Boolean;
      Const
        Title = 'Music_Playing';
      Var
       {$IfNDef MSDOS}
        My_Result,
        Send_Flags: LongInt;
       {$IfDef OS2}
        Status_Data: MCI_Status_Parms;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Status_Data: MCI_Status_Parms;
       {$EndIf} {Win}
       {$EndIf} {DOS}
        Indexer: Word_Type;
        Playing: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default value }
        Playing := False;
       {$IfDef OS2}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Status_Data, SizeOf( Status_Data ), #0 );
              Status_Data.ulItem := MCI_Status_Mode;
              Send_Flags := MCI_Wait or MCI_Status_Item;
              My_Result := MCISendCommand( MIDI_Handle, MCI_Status, Send_Flags, Status_Data, 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Status ) error' , My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Status ) error', My_Result );
                   {$EndIf}
                  End;
              Playing := Status_Data.ulReturn = MCI_Mode_Play;
            End
          else
            Begin
              Indexer := Low_Voice;
              Repeat
                Playing := Music_Pointer[ Indexer ] <> Nil;
                Inc( Indexer );
              Until ( Indexer > High_Voice ) or Playing;
            End;
       {$Else}
       {$IfDef WindowsAll}
        If Sound_System and ( MIDI_Handle <> 0 )
          then
            Begin
              FillChar( Status_Data, SizeOf( Status_Data ), #0 );
              Status_Data.dwItem := MCI_Status_Mode;
              Send_Flags := MCI_Wait or MCI_Status_Item;
              My_Result := MCISendCommand( MIDI_Handle, MCI_Status, Send_Flags, LongInt( @Status_Data ) );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MCISendCommand( MCI_Status ) error' , My_Result );
                    TWriteLn( Trace_File, Title + '--- ' + Map_Error_Code( My_Result ) );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': MCISendCommand( MCI_Status ) error', My_Result );
                   {$EndIf}
                  End;
              Playing := Status_Data.dwReturn = MCI_Mode_Play;
            End
          else
            Begin
              Indexer := Low_Voice;
              Repeat
                Playing := Music_Pointer[ Indexer ] <> Nil;
                Inc( Indexer );
              Until ( Indexer > High_Voice ) or Playing;
            End;
       {$Else}
        Indexer := Low_Voice;
        Repeat
          Playing := Music_Pointer[ Indexer ] <> Nil;
          Inc( Indexer );
        Until ( Indexer > High_Voice ) or Playing;
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       { Set the return value }
        Music_Playing := Playing;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add note to music.

    As previously defined.

***************************************)

    Procedure Add_Note_To_Music( Voice: Voice_Range; New_Note: Notes; New_Octave: Octave_Range; Length: Word );
      Const
        Title = 'Add_Note_To_Music';
      Var
        My_Result: Integer_Type;
        Music_On: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { If music playing, stop it }
        Music_On := Music_Playing;
        If Music_On
          then
            Internal_Stop_Music;
       { Add the note }
        Add_Note_To_Chain( Using, Voice, New_Note, New_Octave, Length );
       { If the music was playing, continue it }
        If Music_On
          then
            Internal_Start_Music;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add cease to music.

    As previously defined.

***************************************)

    Procedure Add_Cease_To_Music( Voice: Voice_Range );
      Const
        Title = 'Add_Cease_To_Music';
      Var
        My_Result: Integer_Type;
        Music_On: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { If music playing, stop it }
        Music_On := Music_Playing;
        If Music_On
          then
            Internal_Stop_Music;
       { Add to the chain }
        Add_Cease_To_Chain( Using, Voice );
       { If music was playing, continue it }
        If Music_On
          then
            Internal_Start_Music;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add quiet to music.

    As previously defined.

***************************************)

    Procedure Add_Quiet_To_Music( Voice: Voice_Range; Length: Word );
      Const
        Title = 'Add_Quiet_To_Music';
      Var
        My_Result: Integer_Type;
        Music_On: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { If music playing, stop it }
        Music_On := Music_Playing;
        If Music_On
          then
            Internal_Stop_Music;
       { Update the chain }
        Add_Quiet_To_Chain( Using, Voice, Length );
       { If music was playing, continue it }
        If Music_On
          then
            Internal_Start_Music;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add Alteration to music.

    As previously defined.

***************************************)

    Procedure Add_Alteration_To_Music( Voice: Voice_Range; A_Something: Word );
      Const
        Title = 'Add_Alteration_To_Music';
      Var
        My_Result: Integer_Type;
        Music_On: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { If Music playing, stop it }
        Music_On := Music_Playing;
        If Music_On
          then
            Internal_Stop_Music;
       { Update the chain }
        Add_Alteration_To_Chain( Using, Voice, A_Something );
       { If Music was playing, continue it }
        If Music_On
          then
            Internal_Start_Music;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Play tick notes.

    This procedure plays the notes for
    the current timer tick.  It then
    updates the pointers for the next
    tick if necessary.

***************************************)

    Procedure Play_Tick_Notes;
      Var
        Indexer: Word_Type;
        Done,
        Sound_Card_Exists: Boolean;

     (* This procedure is called when necessary to start the next note *)
      Procedure Start_Next_Note;
        Begin
         { Check for no value }
          If Music_Pointer[ Indexer ] <> Nil
            then
              With Music_Pointer[ Indexer ]^ do
                Case Command_Type of
                  Play_Command:
                    If Sound_Card_Exists
                      then
                        Start_Voice( Indexer, Note, Octave )
                      else
                       {$IfDef MSDOS}
                        Start_Voice( Indexer, Note, Octave );
                       {$Else}
                        Start_Voice_Time( Indexer, Note, Octave, Length );
                       {$EndIf} {DOS}
                  Quiet_Command,
                  Cease_Command:
                    Stop_Voice( Indexer );
                  Alter_Command:
                    Begin
{unfinished}
                    End;
                End; {case}
        End;

      Const
        Title = 'Play_Tick_Notes';
      Begin
       {$IfDef Trace}
       {$IfNDef MSDOS}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf} {DOS}
       {$EndIf} {Trace}
       { Check for sound card }
        Sound_Card_Exists := Sound_Card;
       { Go through the voice array }
        For Indexer := High_Voice downto Low_Voice do
          If Music_Pointer[ Indexer ] <> Nil
            then
              Begin
               { Increment the counter }
                Inc( Music_Count[ Indexer ] );
                Repeat
                 { Process the command }
                  Done := True;
                  If Music_Count[ Indexer ] >= Music_Pointer[ Indexer ]^.Length
                    then
                      Case Music_Pointer[ Indexer ]^.Command_Type of
                        Play_Command,
                        Quiet_Command,
                        Alter_Command:
                          Begin
                            Music_Count[ Indexer ] := 0;
                            Music_Pointer[ Indexer ] := Music_Pointer[ Indexer ]^.Next;
                            Start_Next_Note;
                            Done := Music_Pointer[ Indexer ] = Nil;
                          End;
                        Cease_Command:
                          Begin
                            Music_Pointer[ Indexer ] := Nil;
                            Done := True;
                          End;
                        else
                          Begin
                           {$IfDef Trace}
                           {$IfNDef MSDOS}
                            TWriteLnInt( Trace_File, Title + ': Error, invalid command ',
                                          Music_Pointer[ Indexer ]^.Command_Type );
                           {$EndIf} {DOS}
                           {$EndIf} {Trace}
                            Music_Pointer[ Indexer ] := Music_Pointer[ Indexer ]^.Next;
                            Done := True;
                          End;
                      End; {case}
                Until Done;
              End;
       {$IfDef Trace}
       {$IfNDef MSDOS}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf} {DOS}
       {$EndIf} {Trace}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Playing music?

    As previously defined.

***************************************)

    Function Playing_Music: Boolean;
      Const
        Title = 'Playing_Music';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Playing_Music := False;
              Exit;
            End;
       { Get music status }
        Playing_Music := Music_Playing;
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Create Music Structure.

    As previously defined.

***************************************)

    Function Create_Music_Structure( Var Music_Structure: Pointer; Its_Name: String ): Integer_Type;
      Const
        Title = 'Create_Music_Structure';
      Var
        Music: Music_Structure_Pointer;
        My_Result: Integer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := Out_Of_Memory;
        Music := Nil;
       { Alloate music structure from memory }
        Memory_Lock;
        New( Music );
        Memory_Unlock;
        If Music <> Nil
          then
            Begin
             { Initialize the new structure }
              For Indexer := Low_Voice to High_Voice do
                Music^.Chain[ Indexer ] := Nil;
             { Set the identity }
              Music^.Identity := Identifier;
             { Start the system semaphore }
              My_Result := Start_Mutex_Semaphore( Music^.Lock, False );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Start_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfNDef MSDOS}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MusicSys.' + Title + ': Start_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$EndIf} {DOS}
                  End;
             { Set the file name }
              Music^.FileName := Its_Name;
            End;
       { Set the structure }
        Music_Structure := Music;
       { Set the return code }
        Create_Music_Structure := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Destroy Music Structure.

    As previously defined.

***************************************)

    Function Destroy_Music_Structure( Var Music_Structure: Pointer ): Integer_Type;
      Const
        Title = 'Destroy_Music_Structure';
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        My_Result: Integer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        My_Result := 0;
       { Exit if structure invalid }
        If Music^.Identity <> Identifier
          then
            Begin
             { Not a valid structure }
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': exiting, parameter error' );
             {$EndIf}
              Destroy_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': parameter error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Lock the structure }
        My_Result := Request_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Destroy_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Remove all the elements from the chains }
        For Indexer := Low_Voice to High_Voice do
          While Music^.Chain[ Indexer ] <> Nil Do
            Remove_From_Chain( Music^, Indexer );
       { Release the structure }
        My_Result := Release_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       { Set the return code }
        Destroy_Music_Structure := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Add a note to the music structure.

    As previously defined.

*************************************************)

    Function Add_Note_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range; New_Note: Notes;
                                          New_Octave: Octave_Range; Length: Word ): Integer_Type;
      Const
        Title = 'Add_Note_To_Music_Structure';
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if structure invalid }
        If Music^.Identity <> Identifier
          then
            Begin
             { Not a valid structure }
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': exiting, parameter error' );
             {$EndIf}
              Add_Note_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': parameter error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Add_Note_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Update the structure }
        Add_Note_To_Chain( Music^, Voice, New_Note, New_Octave, Length );
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       { Set the return code }
        Add_Note_To_Music_Structure := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Add quiet to the music structure.

    As previously defined.

*************************************************)

    Function Add_Quiet_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range; Length: Word ): Integer_Type;
      Const
        Title = 'Add_Quiet_To_Music_Structure';
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the structure is invalid }
        If Music^.Identity <> Identifier
          then
            Begin
             { Not a valid structure }
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': exiting, parameter error' );
             {$EndIf}
              Add_Quiet_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': parameter error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Add_Quiet_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Update the chain }
        Add_Quiet_To_Chain( Music^, Voice, Length );
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       { Set the return code }
        Add_Quiet_To_Music_Structure := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Add cease to the music structure.

    As previously defined.

*************************************************)

    Function Add_Cease_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range ): Integer_Type;
      Const
        Title = 'Add_Cease_To_Music_Structure';
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the structure is invalid }
        If Music^.Identity <> Identifier
          then
            Begin
             { Not a valid structure }
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': exiting, parameter error' );
             {$EndIf}
              Add_Cease_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': parameter error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Add_Cease_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Update the system }
        Add_Cease_To_Chain( Music^, Voice );
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       { Set the return code }
        Add_Cease_To_Music_Structure := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Swap music.

    As previously defined.

***************************************)

    Function Swap_Music( Var Music_Structure: Pointer ): Integer_Type;
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        Hold: Note_Node_Pointer;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Name_Hold: String;
        Music_On: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Swap_Music starting' );
       {$EndIf}
       { Exit if the system is invalid }
        If Music^.Identity <> Identifier
          then
            Begin
             { Not a valid structure }
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Swap_Music: exiting, parameter error' );
             {$EndIf}
              Swap_Music := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Swap_Music: parameter error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Lock both structures }
        My_Result := Request_Mutex_Semaphores( Music^.Lock, Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Swap_Music: Request_Mutex_Semaphores error ', My_Result );
             {$EndIf}
              Swap_Music := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Swap_Music: Request_Mutex_Semaphores error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Stop playing music if necessary }
        Music_On := Music_Playing;
        If Music_On
          then
            Internal_Stop_Music;
       { Swap all the voices }
        For Indexer := Low_Voice to High_Voice do
          Begin
            Hold := Using.Chain[ Indexer ];
            Using.Chain[ Indexer ] := Music^.Chain[ Indexer ];
            Music^.Chain[ Indexer ] := Hold;
          End;
       { Swap the name }
        Name_Hold := Music^.FileName;
        Music^.FileName := Using.FileName;
        Using.FileName := Name_Hold;
       { Turn the music back on if it was playing }
        If Music_On
          then
            Internal_Start_Music;
       { Release the structures }
        My_Result := Release_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Swap_Music: Release_Mutex_Semaphore 1 error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Swap_Music: Release_Mutex_Semaphore 1 error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
        My_Result := Release_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Swap_Music: Release_Mutex_Semaphore 2 error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Swap_Music: Release_Mutex_Semaphore 2 error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       { Set the return code }
        Swap_Music := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Swap_Music finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Add Alteration to the music structure.

    As previously defined.

*************************************************)

    Function Add_Alteration_To_Music_Structure( Var Music_Structure: Pointer; Voice: Voice_Range;
                                                A_Something: Word ): Integer_Type;
      Const
        Title = 'Add_Alteration_To_Music_Structure';
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if the structure is invalid }
        If Music^.Identity <> Identifier
          then
            Begin
             { Not a valid structure }
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': exiting, parameter error' );
             {$EndIf}
              Add_Alteration_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': parameter error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Lock the system }
        My_Result := Request_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Add_Alteration_To_Music_Structure := My_Result;
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Request_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
              Exit;
            End;
       { Make the changes }
        Add_Alteration_To_Chain( Music^, Voice, A_Something );
       { Release the system }
        My_Result := Release_Mutex_Semaphore( Music^.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$IfDef MSDOS}
              Halt( My_Result );
             {$Else}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.' + Title + ': Release_Mutex_Semaphore error ', My_Result );
             {$EndIf}
             {$EndIf} {DOS}
            End;
       { Set the return code }
        Add_Alteration_To_Music_Structure := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Valid Music structure?

    As previously defined.

***************************************)

    Function Valid_Music_Structure( Music_Structure: Pointer ): Boolean;
      Var
        Music: Music_Structure_Pointer absolute Music_Structure;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Valid_Music_Structure starting' );
       {$EndIf}
       { Check for valid structure }
        Okay := Music_Structure <> Nil;
        If Okay
          then
            Okay := Music^.Identity = Identifier;
       { Set the return value }
        Valid_Music_Structure := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Valid_Music_Structure finished with ', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  New interrupt.

    This interrupt replaces the timer
    interrupt with the new one.  As it's
    called every timer tick, it passes
    control the the routine to play the
    notes.

***************************************)

    Procedure New_Interrupt; Interrupt;
      Begin
        Inline( $9C );
        Play_Tick_Notes;
        Inline( $9D/$A1/>Old_Interrupt+2/$8B/$1E/>Old_Interrupt/$87/$5E/$0E/
                $87/$46/$10/$8B/$E5/$5D/$07/$1F/$5F/$5E/$5A/$59/$CB );
      End;

{----------------------------------------------------------------------------}
{$Else}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Music Thread.

    This function runs in a thread that
    plays the note queue for OS/2.
    Since I can't implement an interrupt
    with OS/2, this thread acts like a
    timer interrupt routine.

***************************************)

    Function Music_Thread( P: Pointer ): LongInt; Far;
      Var
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'MusicThread' );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Music_Thread starting' );
       {$EndIf}
        Try
         { Repeat until told to stop }
          Repeat
           { Play a tick note }
            Play_Tick_Notes;
           { Give up the rest of the time slice }
            My_Result := Relinquish_Time;
            My_Result := Check_Signal_Semaphore( Stop_Thread );
          Until My_Result = 0;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, 'Music_Thread: Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'MusicSys.Music_Thread: Exception Occured!', Exception_Occured );
         {$EndIf}
          My_Result := Exception_Occured;
         {$IfNDef SpeedPascal}
          Raise;
         {$EndIf}
        End;
       { Set the return code }
        Music_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Music_Thread finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {DOS}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure replaces the old
    interrupts or stop the thread if
    something goes wrong.  That way, the
    interrupt will be kept current and
    the system will not crash or hang.

***************************************)

   {$F+}  { Generate far procedure calls: On } { Do not change! }
    Procedure Exit_Procedure;
     {$IfNDef MSDOS} Far; {$EndIf}
      Var
        My_Result,
        Thread_Result: Integer_Type;
       {$IfDef OS2}
        Data: MCI_Generic_Parms;
       {$EndIf} {OS/2}
      Begin
       { Restore previous exit procedure }
        ExitProc := Exit_Routine;
       {$IfDef PTrace}
        WriteOut( 'MusicSys.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}
       { Quiet the system }
        Stop_All_Voices;

       {$IfDef MSDOS}
       { Restore old interrupt vector }
        SetIntVec( $1C, Old_Interrupt );
       {$Else}
       { Signal the thread to stop }
        My_Result := Post_Signal_Semaphore( Stop_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: Post_Signal_Semaphore error ', My_Result );
             {$EndIf}
             End;
       { Wait until the tread ceases }
        My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: Wait_Thread_Done error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {DOS}

       { Dispose of the semaphores }
        My_Result := End_Mutex_Semaphore( Using.Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: End_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Stop_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: End_Signal_Semaphore error ', My_Result );
             {$EndIf}
            End;

       {$IfDef OS2}
        If MIDI_Handle <> 0
          then
            Begin
             { close the music system }
              FillChar( Data, SizeOf( Data ), #0 );
              My_Result := MCISendCommand( MIDI_Handle, MCI_Close, 0, Data, 0 );
             { End of program, disregard results }
              MIDI_Handle := 0;
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        If MIDI_Handle <> 0
          then
            Begin
             { Close the music system }
              My_Result := MCISendCommand( MIDI_Handle, MCI_Close, 0, 0 );
             { End of program, disregard results }
              MIDI_Handle := 0;
            End;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'MusicSys.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    Initialize the music queue.
    Replace the interrupt or start the
      thread depending on whic operating
      system it is.
    Replace the exit procedure.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
       {$IfDef OS2}
        Send_Flags,
        Structure_Size: LongWord;
        Info: MCI_SysInfo_Parms;
        Sequencer_Name: packed Array[ 1 .. 256 ] of Char;
       {$EndIf}
       {$IfDef WindowsAll}
        Size: LongWord;
        Number_Of_MIDI_Output_Devices: LongInt;
       {$EndIf}
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}

       {$IfDef OS2}
       { Verify sizes of structures: For sake of SpeedPascal mostly }
        Structure_Size := SizeOf( MCI_SysInfo_Parms );
        If Structure_Size <> 28
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_SysInfo_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Open_Parms );
        If Structure_Size <> 20
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Open_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Wave_Set_Parms );
        If Structure_Size <> 64
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Wave_Set_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Generic_Parms );
        If Structure_Size <> 4
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Generic_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( Wave_Header );
        If Structure_Size <> 16
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: Wave_Header: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( XWav_HeaderInfo );
        If Structure_Size <> 12
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: XWav_HeaderInfo: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( mmXWav_Header );
        If Structure_Size <> 28
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: mmXWav_Header: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( mmAudioHeader );
        If Structure_Size <> 40
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: mmAudioHeader: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Play_Parms );
        If Structure_Size <> 12
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Play_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Seq_Set_Parms );
        If Structure_Size <> 52
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Seq_Set_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Structure_Size := SizeOf( MCI_Status_Parms );
        If Structure_Size <> 16
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Status_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
       { Initialize the info structure }
        FillChar( Info, SizeOf( Info ), #0 );
        FillChar( Sequencer_Name, SizeOf( Sequencer_Name ), #0 );
        Info.pszReturn := @Sequencer_Name;
        Info.ulRetSize := SizeOf( Sequencer_Name );
        Info.usDeviceType := MCI_DevType_Sequencer;
        Info.ulNumber := 0;
        Send_Flags := MCI_Wait or MCI_SysInfo_InstallName;
       { Set up the music system }
        My_Result := MCISendCommand( 0, MCI_SysInfo, Send_Flags, Info, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize:  MCI_SendCommand( MCI_SysInfo ) error', My_Result );
              TWriteLn( Trace_File, '--- ' + Map_Error_Code( My_Result ) );
             {$EndIf}
            End;
        Sound_System := ( My_Result = 0 ) and No_Override;
        MIDI_Handle := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, '--- Sequencer_Name = ' + Convert_PChar( Sequencer_Name ) );
       {$EndIf}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       {$IfDef SpeedPascal}
       { Verify the structure sizes for SpeedPascal }
        Size := SizeOf( MCI_Play_Parms );
        If Size <> 12
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Play_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( MCI_Open_Parms );
        If Size <> 20
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Open_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( MCI_Seq_Set_Parms );
        If Size <> 32
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Seq_Set_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( MCI_Generic_Parms );
        If Size <> 4
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Generic_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
        Size := SizeOf( MCI_Status_Parms );
        If Size <> 16
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize stopping: MCI_Status_Parms: Invalid size' );
             {$EndIf}
              RunError( Invalid_Structure );
            End;
       {$EndIf} {SP}
        Number_Of_MIDI_Output_Devices := MidiOutGetNumDevs;
        Sound_System := ( Number_Of_MIDI_Output_Devices > 0 ) and No_Override;
        MIDI_Handle := 0;
       {$EndIf} {Win}

        My_Result := Start_Signal_Semaphore( Stop_Thread, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Start_Signal_Semaphore error' , My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MusicSys.Initialize: Start_Signal_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
        My_Result := Start_Mutex_Semaphore( Using.Lock, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error' , My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MusicSys.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Halt( My_Result );
            End;
       { Initialize the voice array }
        For Count := Low_Voice to High_Voice do
          Begin
            Using.Chain[ Count ] := Nil;
            Music_Pointer[ Count ] := Nil;
          End;

       {$IfDef MSDOS}
        GetIntVec( $1C, Old_Interrupt );  { Save "Old" interrupt }
        SetIntVec( $1C, @New_Interrupt ); { Install new interrupt }
       {$Else}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize: Starting thread...' );
       {$EndIf}
        My_Result := Spawn_Thread( Thread_Handle,
                                  {$IfDef FreePascal}
                                   @Music_Thread,
                                  {$Else}
                                   Music_Thread,
                                  {$EndIf}
                                   Nil, Thread_State, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Spawn_Thread error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MusicSys.Initialize: Spawn_Thread error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { The Music thread needs a high priority }
        My_Result := Change_Thread_Priority( Thread_Handle, High, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Change_Thread_Priority error', My_Result );
             {$EndIf}
             {$IfNDef CPU64}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MusicSys.Initialize: Change_Thread_Priority error', My_Result );
             {$EndIf}
             {$EndIf} {CPU64}
            End;
       {$EndIf} {DOS}

       { Insert new exit routine in the exit chain }
        Exit_Routine := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    If necessary, set up trace file.
    Initialize unit variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'MusicSys starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'MusicSys.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MusicSys started' );
   {$EndIf}
  End.


