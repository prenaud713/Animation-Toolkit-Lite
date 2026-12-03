(*****************************************************************************

  Music Read
    version 1.32

  This unit is designed to compliment the MusicSys unit by enabling the
    program to read in a wide variety of music formats into the music playing
    system.

  Purpose:
    This unit is a complement to the Music System unit so that various files
      can be read and converted to the internal music format.

  How it works:
    The unit takes a file name and attempts to read the format placing it
      into the program music structure.

  Features:
    Has error checking so that the unit can recover from various errors.
      Thread safe, can be used by more than one thread at the same time.

  Versions:
    0.10 - Original code to read in MID files.
    0.20 - Adding code to read in CMF files.
    1.00 - Updated code for to handle updated units.
    1.10 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.20 - Updated unit to eliminate redundant routine.
    1.30 - Optimized code for faster performance.
    1.31 - Updated code for tracing.
    1.32 - Minor improvements.

  Authors:
    Paul Renaud - 2016-2021, 1999-2003.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 4+,
    Free Pascal versions 2.1+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux ARM(Untested), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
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

Unit MusicRd;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

    Function:  Read supported Music.

      This function attempts to read in
      supported music from the opened
      infile and save it in the
      supported music structure. If
      Music pointer is nil, a new music
      structure is allocated, otherwise
      the music is appended to the
      current structure.  It returns
      zero if successful, otherwise an
      error code.

***************************************)

    Function Read_Supported_Music( Var Music: Pointer; Var Infile: File ): Integer_Type;

(***************************************

    Function:  Read music.

      This function attempts to read in
      a supported music format from
      named file and save it in the
      music structure.  If Music pointer
      is nil, a new music structure is
      allocated,  otherwise the music is
      appended to the current structure.
      It returns zero if successful,
      otherwise an error code.

***************************************)

    Function Read_Music( Var Music: Pointer; FileName: String ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { When activated, generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    {$UnDef ErrorDialog}
    {$Define ErrorDialog}

   { When activated, generates code to play while decoding }
    {$UnDef PlayWhileDecoding}
    {$Define noPlayWhileDecoding}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      MemLock,
      MusicSys,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      NoteCore;

    Const
     { These define my operation commands }
      Play = 0;
      Stop = 1;

     { Used to adjust milliseconds to timer ticks }
      Time_Adjustment = ( 290.0 / 18.2 );

     { Defines the maximum size of any structure }
     {$IfDef MSDOS}
      Max_Block_Size = 65535;
     {$Else}
      Max_Block_Size = 1000000;
     {$EndIf}

     { Defines the maximum number of voices }
      Voice_List_Maximum_Voice = 16;

     { Defines internal error codes }
      Code_Error = 1001;
      Format_Error = 1002;

    Type
     { This defines a single note used in translating music }
      Map_Notes_Value_Type = Record
                               Note: Notes;
                               Octave: Octave_Range;
                             End;

     { This defines an array of notes used in translating music }
      Map_Notes_Array_Type = Array[ 0 .. 95 ] of Map_Notes_Value_Type;

     { This defines a block of memory in bytes - DO NOT CHANGE! }
      Block_Type = packed Array[ 1 .. Max_Block_Size ] of Byte;

     { This holds a pointer to the note information }
      Voice_Information_Pointer_Type = ^Voice_Information_Type;

     { This holds the information for a single note }
      Voice_Information_Type = Record
                                 Next: Voice_Information_Pointer_Type;
                                 Time: LongInt;
                                 Command: Byte;
                                 Note: Notes;
                                 Octave: Octave_Range;
                               End;

     { This type holds the internal voice structure }
      Voice_List = Array[ 1 .. Voice_List_Maximum_Voice ] of Voice_Information_Pointer_Type;

     { This defines the standard file heading in a MIDI file - DO NOT CHANGE! }
      MID_Header = packed Record
                     Identificator: packed Array[ 1 .. 4 ] of Char;
                     Header_Size: LongInt;
                     File_Format,
                     Number_Of_Tracks,
                     Ticks_Per_Quarter: Word;
                   End;

     { This defines the standard track heading in a MIDI file - DO NOT CHANGE! }
      Track_Header = packed Record
                       Identifier: packed Array[ 1 .. 4 ] of Char;
                       Track_Length: LongInt;
                     End;

     { This defines the standard CMF header - DO NOT CHANGE! }
      CMF_Header = packed Record
                     Identificator: packed Array[ 1 .. 4 ] of Char;
                     Version,
                     Instrument_Offset,
                     Music_Offset,
                     Ticks_Per_Quarter,
                     Ticks_Per_Second,
                     Title_Offset,         { 0 = none }
                     Composer_Offset,      { 0 = none }
                     Remark_Offset: Word;  { 0 = none }
                     Channel_Table: packed Array[ 1 .. 16 ] of Byte;
                     Instrument_Number,
                     Basic_Temp: Word;
                   End;

    Const
     { This array is used to convert notes to useable form }
      MID_Note_Map: Map_Notes_Array_Type =
                    ( ( Note: C; Octave: 0 ),
                      ( Note: C_S; Octave: 0 ),
                      ( Note: D; Octave: 0 ),
                      ( Note: D_S; Octave: 0 ),
                      ( Note: E; Octave: 0 ),
                      ( Note: F; Octave: 0 ),
                      ( Note: F_S; Octave: 0 ),
                      ( Note: G; Octave: 0 ),
                      ( Note: G_S; Octave: 0 ),
                      ( Note: A; Octave: 0 ),
                      ( Note: A_S; Octave: 0 ),
                      ( Note: B; Octave: 0 ),
                      ( Note: C; Octave: 1 ),
                      ( Note: C_S; Octave: 1 ),
                      ( Note: D; Octave: 1 ),
                      ( Note: D_S; Octave: 1 ),
                      ( Note: E; Octave: 1 ),
                      ( Note: F; Octave: 1 ),
                      ( Note: F_S; Octave: 1 ),
                      ( Note: G; Octave: 1 ),
                      ( Note: G_S; Octave: 1 ),
                      ( Note: A; Octave: 1 ),
                      ( Note: A_S; Octave: 1 ),
                      ( Note: B; Octave: 1 ),
                      ( Note: C; Octave: 2 ),
                      ( Note: C_S; Octave: 2 ),
                      ( Note: D; Octave: 2 ),
                      ( Note: D_S; Octave: 2 ),
                      ( Note: E; Octave: 2 ),
                      ( Note: F; Octave: 2 ),
                      ( Note: F_S; Octave: 2 ),
                      ( Note: G; Octave: 2 ),
                      ( Note: G_S; Octave: 2 ),
                      ( Note: A; Octave: 2 ),
                      ( Note: A_S; Octave: 2 ),
                      ( Note: B; Octave: 2 ),
                      ( Note: C; Octave: 3 ),
                      ( Note: C_S; Octave: 3 ),
                      ( Note: D; Octave: 3 ),
                      ( Note: D_S; Octave: 3 ),
                      ( Note: E; Octave: 3 ),
                      ( Note: F; Octave: 3 ),
                      ( Note: F_S; Octave: 3 ),
                      ( Note: G; Octave: 3 ),
                      ( Note: G_S; Octave: 3 ),
                      ( Note: A; Octave: 3 ),
                      ( Note: A_S; Octave: 3 ),
                      ( Note: B; Octave: 3 ),
                      ( Note: C; Octave: 4 ),
                      ( Note: C_S; Octave: 4 ),
                      ( Note: D; Octave: 4 ),
                      ( Note: D_S; Octave: 4 ),
                      ( Note: E; Octave: 4 ),
                      ( Note: F; Octave: 4 ),
                      ( Note: F_S; Octave: 4 ),
                      ( Note: G; Octave: 4 ),
                      ( Note: G_S; Octave: 4 ),
                      ( Note: A; Octave: 4 ),
                      ( Note: A_S; Octave: 4 ),
                      ( Note: B; Octave: 4 ),
                      ( Note: C; Octave: 5 ),
                      ( Note: C_S; Octave: 5 ),
                      ( Note: D; Octave: 5 ),
                      ( Note: D_S; Octave: 5 ),
                      ( Note: E; Octave: 5 ),
                      ( Note: F; Octave: 5 ),
                      ( Note: F_S; Octave: 5 ),
                      ( Note: G; Octave: 5 ),
                      ( Note: G_S; Octave: 5 ),
                      ( Note: A; Octave: 5 ),
                      ( Note: A_S; Octave: 5 ),
                      ( Note: B; Octave: 5 ),
                      ( Note: C; Octave: 6 ),
                      ( Note: C_S; Octave: 6 ),
                      ( Note: D; Octave: 6 ),
                      ( Note: D_S; Octave: 6 ),
                      ( Note: E; Octave: 6 ),
                      ( Note: F; Octave: 6 ),
                      ( Note: F_S; Octave: 6 ),
                      ( Note: G; Octave: 6 ),
                      ( Note: G_S; Octave: 6 ),
                      ( Note: A; Octave: 6 ),
                      ( Note: A_S; Octave: 6 ),
                      ( Note: B; Octave: 6 ),
                      ( Note: C; Octave: 7 ),
                      ( Note: C_S; Octave: 7 ),
                      ( Note: D; Octave: 7 ),
                      ( Note: D_S; Octave: 7 ),
                      ( Note: E; Octave: 7 ),
                      ( Note: F; Octave: 7 ),
                      ( Note: F_S; Octave: 7 ),
                      ( Note: G; Octave: 7 ),
                      ( Note: G_S; Octave: 7 ),
                      ( Note: A; Octave: 7 ),
                      ( Note: A_S; Octave: 7 ),
                      ( Note: B; Octave: 7 ) );

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Number.

    This funcion gets a byte number from
    the data block while ignoring the
    highest bit as the MIDI
    specifications call for.  It returns
    true if successful, otherwise false.

***************************************)

    Function Get_Number( Var Number: LongInt; Var Data: Block_Type; Var Where, Limit: LongInt ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Error_Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Number starting' );
       {$EndIf}
        Error_Count := 0;
        Number := 0;
        Repeat
          Inc( Where );
          Inc( Error_Count );
          Number := ( Number * 128 ) + ( Data[ Where ] and $7F );
        Until ( Data[ Where ] < 128 ) or ( Where >= Limit ) or ( Error_Count > 4 );
       { Set the return code }
        Get_Number := ( Where <= Limit ) and ( Error_Count < 5 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Number finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Byte.

    This function returns a byte value
    from the data block as by the MIDI
    specifications.  It returns true if
    successful, otherwise false.

***************************************)

    Function Get_Byte( Var My_Byte: Byte; Var Data: Block_Type; Var Where, Limit: LongInt  ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Byte starting' );
       {$EndIf}
        Inc( Where );
        My_Byte := Data[ Where ];
       { Set the return code }
        Get_Byte := Where <= Limit;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Byte finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read Text.

    This function returns a text string
    from the data block. It returns true
    if successful, otherwise false.

***************************************)

    Function Read_Text( Var Data: String; Var Block: Block_Type; Var Where, Limit: LongInt  ): Boolean;
      Var
        Length,
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Text starting' );
       {$EndIf}
        Inc( Where );
       {$IfDef Old}
        Data[ 0 ] := Char( Block[ Where ] );
        For Indexer := 1 to Byte( Data[ 0 ] ) do
          Begin
            Inc( Where );
            Data[ Indexer ] := Char( Block[ Where ] );
          End;
       {$Else} { This method is more compatible with Delphi }
        Data := '';
        Length := Block[ Where ];
        For Indexer := 1 to Length do
          Begin
            Inc( Where );
            Data := Data + Char( Block[ Where ] );
          End;
       {$EndIf}
       { Set the return code }
        Read_Text := Where <= Limit;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Text finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert String To Number.

    This procedure takes a bunch of
    bytes from the data block and
    converts them into a long integer
    via the MIDI file specifications.

***************************************)

    Procedure Convert_String_To_Number( Var Data: String; Var Number: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Convert_String_To_Number';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Number := 0;
        Indexer := 0;
        Repeat
          Inc( Indexer );
          Number := ( Number * 128 ) + ( Byte( Data[ Indexer ] ) and $7F );
        Until ( Indexer >= Length( Data ) ) or ( Byte( Data[ Indexer ] ) >= 128 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get command from list.

    This function gets the time number
    from the memory block then gets a
    byte command from the memory block.
    It returns true if successful,
    otherwise false.

***************************************)

    Function Get_Command_From_List( Var Command: Byte; Var Time: LongInt; Var Data: Block_Type;
                                    Var Where, Limit: LongInt ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Get_Command_From_List';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Okay := Get_Number( Time, Data, Where, Limit );
        If Okay
          then
            Okay := Get_Byte( Command, Data, Where, Limit );
       { Set the return code }
        Get_Command_From_List := Okay;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize list.

    This procedure initialize the voice
    list structure.

***************************************)

    Procedure Initialize_List( Var List: Voice_List );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Initialize_List';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Fill the list array }
        For Indexer := 1 to Voice_List_Maximum_Voice do
          List[ Indexer ] := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dispose of list.

    This procedure disposes of the voice
    list structure.

***************************************)

    Procedure Dispose_Of_List( Var List: Voice_List );
      Const
        Title = 'Dispose_Of_List';
      Var
        Hold: Voice_Information_Pointer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Voice_List_Maximum_Voice do
          While List[ Indexer ] <> Nil do
            Begin
             { Get the top of the list }
              Hold := List[ Indexer ];
             { Set the list to the next node }
              List[ Indexer ] := Hold^.Next;
             { Release the memory }
              Memory_Lock;
              Dispose( Hold );
              Memory_Unlock;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add voice to list.

    This function adds a note to the
    specified voice list structure.  It
    returns true if successful, other-
    wise false.

***************************************)

    Function Add_Voice_To_List( Var List: Voice_List; Current_Time: LongInt; Channel: Byte; Current_Note: Notes;
                                Current_Octave: Octave_Range; New_Command: Byte ): Boolean;
      Const
        Title = 'Add_Voice_To_List';
      Var
        New_Data,
        Last_Pointer,
        Next_Pointer: Voice_Information_Pointer_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        New_Data := Nil;
       { Check to see if channel in supported array }
        Okay := Channel in [ 1 .. Voice_List_Maximum_Voice ];
        If Okay
          then
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Data );
              Memory_Unlock;
             { See if okay }
              Okay := New_Data <> Nil;
            End;
        If Okay
          then
            Begin
             { Set up the node }
              With New_Data^ do
                Begin
                  Time := Current_Time;
                  Octave := Current_Octave;
                  Note := Current_Note;
                  Command := New_Command;
                  Next := Nil;
                End;
              If List[ Channel ] = Nil
                then
                  List[ Channel ] := New_Data
                else
                  If Current_Time < List[ Channel ]^.Time
                    then
                      Begin
                        New_Data^.Next := List[ Channel ];
                        List[ Channel ] := New_Data;
                      End
                    else
                      Begin
                        Last_Pointer := List[ Channel ];
                        Next_Pointer := List[ Channel ]^.Next;
                        While ( Next_Pointer <> Nil ) and ( Next_Pointer^.Time <= Current_Time ) do
                          Begin
                            Last_Pointer := Next_Pointer;
                            Next_Pointer := Next_Pointer^.Next;
                          End;
                        New_Data^.Next := Next_Pointer;
                        Last_Pointer^.Next := New_Data;
                      End;
            End;
       { Set the return code }
        Add_Voice_To_List := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished with ', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert to music.

    This function converts the voice
    data from the memory block to the
    internal form that will later be
    used in the music system.

***************************************)

    Function Convert_To_Music( Var List: Voice_List; Var Data; Size: LongInt; Ticks_Per_Quarter: LongInt ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Music_Data: Block_Type absolute Data;
        Time,
        Tempo,
        Where,
        Time_Change,
        Skip_Length,
        Current_Time,
        MicroSecondsPerTick: LongInt;
        Information: String;
        Top,
        Note,
        Bottom,
        Command,
        Channel,
        Velocity,
        New_Value,
        Controller,
        Previous_Command: Byte;

     (* This Sub-function processes a key release *)
      Function Process_Key_Release: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Key_Release';
        Var
          Okay: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Channel := ( Command and $F );
          Okay := Get_Byte( Note, Music_Data, Where, Size );
          If Okay
            then
              Okay := Get_Byte( Velocity, Music_Data, Where, Size );
          Previous_Command := Command;
          Process_Key_Release := Add_Voice_To_List( List, Current_Time, Channel, MID_Note_Map[ Note ].Note,
                                                    MID_Note_Map[ Note ].Octave, Stop );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a key press *)
      Function Process_Key_Press: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Key_Press';
        Var
          Okay: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Channel := ( Command and $F );
          Okay := Get_Byte( Note, Music_Data, Where, Size );
          If Okay
            then
              Okay := Get_Byte( Velocity, Music_Data, Where, Size );
          Previous_Command := Command;
          Process_Key_Press := Add_Voice_To_List( List, Current_Time, Channel, MID_Note_Map[ Note ].Note,
                                                  MID_Note_Map[ Note ].Octave, Play );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes control changes *)
      Function Process_Control_Change: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Control_Change';
        Var
          Indexer: Word_Type;
          Okay: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Channel := ( Command and $F );
          Okay := Get_Byte( Controller, Music_Data, Where, Size );
          If Okay
            then
              Okay := Get_Byte( New_Value, Music_Data, Where, Size );
          If Okay
            then
              Case Controller of
                7,
                10: {unknown}
                  Begin
                  End;
                123: {All voices off}
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- All voices off' );
                   {$EndIf}
                    For Indexer := Low_Voice to High_Voice do
                      Okay := Add_Voice_To_List( List, Current_Time, Indexer, MID_Note_Map[ Note ].Note,
                                                 MID_Note_Map[ Note ].Octave, Stop );
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- Unknown command' );
                   {$EndIf}
                  End;
              End; {case}
          Previous_Command := Command;
         { Set return value }
          Process_Control_Change := Okay;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes program changes *)
      Function Process_Program_Change: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Program_Change';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Channel := ( Command and $F );
          Process_Program_Change := Get_Byte( New_Value, Music_Data, Where, Size );
          Previous_Command := Command;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a Channel after touch *)
      Function Process_Channel_After_Touch: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Channel_After_Touch';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Channel := ( Command and $F );
          Process_Channel_After_Touch := Get_Byte( Channel, Music_Data, Where, Size );
          Previous_Command := Command;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a pitch wheel change *)
      Function Process_Pitch_Wheel_Change: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Pitch_Wheel_Change';
        Var
          Okay: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Channel := ( Command and $F );
          Okay := Get_Byte( Bottom, Music_Data, Where, Size );
          If Okay
            then
              Okay := Get_Byte( Top, Music_Data, Where, Size );
          Previous_Command := Command;
         { Set return value }
          Process_Pitch_Wheel_Change := Okay;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the extended commands *)
      Function Process_Extended_Commands: Boolean;
        Const
          Title = 'Convert_To_Music.Process_Extended_Commands';
        Var
          Indexer: Integer_Type;
          Okay: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Okay := False;
          Case Command of
            $F8:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' --- Timing clock synchronization' );
               {$EndIf}
              End;
            $FA:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' --- Start current sequence' );
               {$EndIf}
              End;
            $FB:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' --- Continue stopped sequence' );
               {$EndIf}
              End;
            $FC:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' --- Stop a sequence' );
               {$EndIf}
              End;
            $FF:
              Begin
                Okay := Get_Byte( Command, Music_Data, Where, Size );
                If Okay
                  then
                    Case Command of
                      0: {set tracks sequence number}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Set tracks sequence number: ' + Information );
                         {$EndIf}
                        End;
                      1: {Text}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Text: ' + Information );
                         {$EndIf}
                        End;
                      2: {Copyright text}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- CopyRight: ' + Information );
                         {$EndIf}
                        End;
                      3: {Sequence or track name}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Track name: ' + Information );
                         {$EndIf}
                        End;
                      4: {Track instrument name}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Instrument: ' + Information );
                         {$EndIf}
                        End;
                      5: {Lyric}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Lyric: ' + Information );
                         {$EndIf}
                        End;
                      6: {Marker}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Marker: ' + Information );
                         {$EndIf}
                        End;
                      7: {Cue point}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Cue Point: ' + Information );
                         {$EndIf}
                        End;
                      $2F: {Track end event}
                        Begin
                          Okay := Get_Byte( Command, Music_Data, Where, Size );
                          If Okay
                            then
                              Okay := ( Command = 0 );
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' --- Track end event: ', Command );
                         {$EndIf}
                        End;
                      $51: {set tempo}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Set Tempo: ' + Information );
                         {$EndIf}
                          Convert_String_To_Number( Information, Tempo );
                          MicroSecondsPerTick := ( Tempo div Ticks_Per_Quarter );
                        End;
                      $54: {SMPTE start time}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- SMPTE start time: ' + Information );
                         {$EndIf}
                        End;
                      $58: {time signature}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Time signature: ' + Information );
                         {$EndIf}
                        End;
                      $59: {key signature}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Key signature: ' + Information );
                         {$EndIf}
                          Okay := ( Length( Information ) > 1 );
                          If Okay
                            then
                              Begin
                               { If Information[ 1 ] of -7, 7 flats }
                               { If Information[ 1 ] of -1, 1 flat }
                               { If Information[ 1 ] of 0, K of C }
                               { If Information[ 1 ] of 1, 1 sharp }
                               { If Information[ 1 ] of 7, 7 sharps }
                               { If Information[ 2 ] of 0, Major key }
                               { If Information[ 2 ] of 1, Minor key }
                              End;
                        End;
                      $7F: {Sequence information}
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Sequence information: ' + Information );
                         {$EndIf}
                        End;
                      else
                        Begin
                          Okay := Read_Text( Information, Music_Data, Where, Size );
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' --- Other: ' + Information );
                         {$EndIf}
                        End;
                    End; {case}
              End;
            $F0,
            $F7: {Patch dump}
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' --- Patch Dump' );
               {$EndIf}
                Okay := Get_Number( Skip_Length, Music_Data, Where, Size );
                For Indexer := 1 to Skip_Length do
                  If Okay
                    then
                      Okay := Get_Byte( New_Value, Music_Data, Where, Size );
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' --- Invalid command' );
               {$EndIf}
                Okay := False;
              End;
          End; {case}
         { Set return value }
          Process_Extended_Commands := Okay;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Convert_To_Music';
      Var
        Out,
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Okay := True;
        Tempo := 200;
        MicroSecondsPerTick := 1;
        Where := 0;
        Current_Time := 0;
        Repeat
         { Read in the command }
          Okay := Get_Command_From_List( Command, Time, Music_Data, Where, Size );
          Repeat
           { Convert the command }
            Out := True;
            Time_Change := Round( ( MicroSecondsPerTick * Time ) / Time_Adjustment );
            Current_Time := ( Current_Time + Time_Change );
            Case ( Command and $F0 ) of
              $80: { Key released }
                Okay := Process_Key_Release;
              $90: { Key pressed }
                Okay := Process_Key_Press;
              $A0: { Key after touch }
                Okay := Process_Key_Press;
              $B0: { Control change }
                Okay := Process_Control_Change;
              $C0: { Program change }
                Okay := Process_Program_Change;
              $D0: { Channel after touch }
                Okay := Process_Channel_After_Touch;
              $E0: { Pitch wheel change }
                Okay := Process_Pitch_Wheel_Change;
              $F0:
                Okay := Process_Extended_Commands;
              else { Running mode }
                Begin
                  Dec( Where );                 { to restore last parameter }
                  Command := Previous_Command;  { to use last command }
                  Out := False;                 { to restart the command }
                End;
            End; {case}
          Until Out;
        Until ( Where >= Size ) or ( not Okay );
        Convert_To_Music := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is ', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read MIDI track.

    This function reads a MIDI track
    from the data file and converts it
    into an internal form.   It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Read_MID_Track( Var Infile: File; Var List: Voice_List; Ticks_Per_Quarter: LongInt ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Read_MID_Track';
      Var
        Data: Pointer;
        Track_Heading: Track_Header;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the heading }
        My_Result := File_Read( Infile, Track_Heading, SizeOf( Track_Heading ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, BlockRead error ', My_Result );
             {$EndIf}
              Read_MID_Track := My_Result;
              Exit;
            End;
       { Check identity }
        If Track_Heading.Identifier <> 'MTrk'
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Identifier error' );
             {$EndIf}
              Read_MID_Track := Format_Error;
              Exit;
            End;
       { Fix if necessary }
        With Track_Heading do
          SwapLongWord( Track_Length, True );
       { Allocate block }
        GetMem_Lock( Data, Track_Heading.Track_Length );
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, GetMem error' );
             {$EndIf}
              Read_MID_Track := Out_Of_Memory;
              Exit;
            End;
       { Read in the track }
        My_Result := File_Read( Infile, Data^, Track_Heading.Track_Length );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, BlockRead2 error ', My_Result );
             {$EndIf}
              Read_MID_Track := My_Result;
              Exit;
            End;
       { Convert track to our format }
        If not Convert_To_Music( List, Data^, Track_Heading.Track_Length, Ticks_Per_Quarter )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Convert_To_Music returned false' );
             {$EndIf}
            End;
       { Dispose of the block }
        FreeMem_Lock( Data, Track_Heading.Track_Length );
       { Set the return code }
        Read_MID_Track := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  All done?

    This function checks the voice list
    to see if it's completely empty.  If
    not, it returns false, otherwise it
    returns true.

***************************************)

    Function All_Done( Var List: Voice_List ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'All_Done starting' );
       {$EndIf}
        All_Done := True;
        For Indexer := 1 to Voice_List_Maximum_Voice do
          If List[ Indexer ] <> Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, 'All_Done finished, result is false' );
               {$EndIf}
                All_Done := False;
                Exit;  { for speed }
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'All_Done finished, result is true' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Program Music.

    This function takes a note from the
    internal note structure and converts
    it into the form used by the music
    system.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Program_Music( Var Music: Pointer; Var Information: Voice_Information_Type;
                            Channel: Byte; Current_Time: LongInt ): Integer_Type;
      Var
        Time: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Program_Music starting' );
       {$EndIf}
       { Initialize variables }
        Time := ( Current_Time - Information.Time );
       { Decipher command }
        Case Information.Command of
          Play:
            My_Result := Add_Note_To_Music_Structure( Music, Channel, Information.Note, Information.Octave, Time );
          Stop:
            My_Result := Add_Quiet_To_Music_Structure( Music, Channel, Time );
          else
            My_Result := 1000;
        End; {case}
       { Set the return code }
        Program_Music := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Program_Music finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Parallel convert music.

    This procedure converts a parallel
    stream of music from MIDI format to
    the music system.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Parallel_Convert_Music( Var List: Voice_List; Var Music: Pointer ): Integer_Type;
      Const
        Title = 'Parallel_Convert_Music';
      Var
        Where: Voice_List;
        Last: Array[ 1 .. Voice_List_Maximum_Voice ] of Voice_Information_Type;
        Current_Time: LongInt;
        My_Result: Integer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Parallel_Convert_Music := 0;
       { Initialize variables }
        My_Result := 0;
        Where := List;
        Current_Time := 0;
        For Indexer := 1 to Voice_List_Maximum_Voice do
          With Last[ Indexer ] do
            Begin
              Time := 0;
              Command := Stop;
              Note := C;
              Octave := 0;
            End;
        Repeat
          For Indexer := 1 to Voice_List_Maximum_Voice do
            While ( Where[ Indexer ] <> Nil ) and ( Where[ Indexer ]^.Time <= Current_Time ) do
              With Where[ Indexer ]^ do
                Begin
                 { Decipher command }
                  Case Command of
                    Play:
                      Begin
                       {$IfDef PlayWhileDecoding}
                        Start_Voice( Indexer, Note, Octave );
                       {$EndIf}
                        My_Result := Program_Music( Music, Last[ Indexer ], Indexer, Current_Time );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting: Program_Music - Play error ', My_Result );
                             {$EndIf}
                              Parallel_Convert_Music := My_Result;
                              Exit;
                            End;
                        Last[ Indexer ].Command := Play;
                        Last[ Indexer ].Time := Current_Time;
                        Last[ Indexer ].Note := Note;
                        Last[ Indexer ].Octave := Octave;
                      End;
                    Stop:
                      Begin
                       {$IfDef PlayWhileDecoding}
                        Stop_Voice( Indexer );
                       {$EndIf}
                        My_Result := Program_Music( Music, Last[ Indexer ], Indexer, Current_Time );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting: Program_Music - Stop error ', My_Result );
                             {$EndIf}
                              Parallel_Convert_Music := My_Result;
                              Exit;
                            End;
                        Last[ Indexer ].Command := Stop;
                        Last[ Indexer ].Time := Current_Time;
                        Last[ Indexer ].Note := Note;
                        Last[ Indexer ].Octave := 8;
                      End;
                  End; {case}
                 { Go to next command }
                  Where[ Indexer ] := Where[ Indexer ]^.Next;
                End;
          Inc( Current_Time );
         {$IfDef PlayWhileDecoding}
          Time_Delay( 1 );
         {$EndIf}
        Until All_Done( Where );
       { Stop all music }
        For Indexer := Low_Voice to High_Voice do
          Begin
            My_Result := Add_Cease_To_Music_Structure( Music, Indexer );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting: Add_Cease_To_Music_Structure error ', My_Result );
                 {$EndIf}
                  Parallel_Convert_Music := My_Result;
                  Exit;
                End;
          End;
       { Set the return code }
        Parallel_Convert_Music := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read MIDI music.

    This function reads in the MIDI
    music from the file and converts it
    into the format used by the music
    system.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Read_MID_Music( Var Music: Pointer; Var Infile: File ): Integer_Type;
      Const
        Title = 'Read_MID_Music';
      Var
        MID_Heading: MID_Header;
        List: Voice_List;
        My_Result: Integer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the heading }
        My_Result := File_Read( Infile, MID_Heading, SizeOf( MID_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, BlockRead error ', My_Result );
             {$EndIf}
              Read_MID_Music := My_Result;
              Exit;
            End;
       { Verify format }
        If MID_Heading.Identificator <> 'MThd'
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Identifier error' );
             {$EndIf}
              Read_MID_Music := Format_Error;
              Exit;
            End;
       { Convert to our format }
        With MID_Heading do
          Begin
            SwapLongWord( Header_Size, True );
            SwapWord( File_Format, True );
            SwapWord( Number_Of_Tracks, True );
            SwapWord( Ticks_Per_Quarter, True );
          End;
       { Clear out list }
        Initialize_List( List );
       { Read in the tracks }
        For Indexer := 1 to MID_Heading.Number_Of_Tracks do
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' --- Reading Track: ', Indexer );
           {$EndIf}
            My_Result := Read_MID_Track( Infile, List, MID_Heading.Ticks_Per_Quarter );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_MID_Track error ', My_Result );
                 {$EndIf}
                  Dispose_Of_List( List );
                  Read_MID_Music := My_Result;
                  Exit;
                End;
          End;
       { Convert the music }
        Case MID_Heading.File_Format of
          0:
            My_Result := Parallel_Convert_Music( List, Music );
          1:
            My_Result := Parallel_Convert_Music( List, Music );
          2:
            Begin
              { Serial convert music }
            End;
          else
            My_Result := Code_Error;
        End; {case}
       { Dispose of the list }
        Dispose_Of_List( List );
       { Set the return code }
        Read_MID_Music := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read CMF Music.

    This function reads the CMF music
    from the file and stores it in the
    format used by the music system.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Read_CMF_Music( Var Music: Pointer; Var Infile: File ): Integer_Type;
      Const
        Title = 'Read_CMF_Music';
      Var
        CMF_Heading: CMF_Header;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the header }
        My_Result := File_Read( Infile, CMF_Heading, SizeOf( CMF_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: BlockRead error ', My_Result );
             {$EndIf}
              Read_CMF_Music := My_Result;
              Exit;
            End;
       { Verify the format }
        If CMF_Heading.Identificator <> 'CTMF'
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Identifier error' );
             {$EndIf}
              Read_CMF_Music := Format_Error;
              Exit;
            End;
{Unfinished}
       { Set the return code }
        Read_CMF_Music := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read supported music.

    As previously defined.

***************************************)

    Function Read_Supported_Music( Var Music: Pointer; Var Infile: File ): Integer_Type;
      Const
        Title = 'Read_Supported_Music';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Music = Nil
          then
            Begin
              My_Result := Create_Music_Structure( Music, '' );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, structure creation error ', My_Result );
                   {$EndIf}
                    Read_Supported_Music := My_Result;
                    Exit;
                  End;
            End
          else
            If not Valid_Music_Structure( Music )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid music structure error' );
                 {$EndIf}
                  Read_Supported_Music := Invalid_Structure;
                  Exit;
                End;
        My_Result := File_Reset( Infile, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Reset 1 error ', My_Result );
             {$EndIf}
              Read_Supported_Music := My_Result;
              Exit;
            End;
        My_Result := Read_MID_Music( Music, Infile );
        If My_Result <> 0
          then
            Begin
              My_Result := File_Reset( Infile, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting: File_Reset 2 error ', My_Result );
                   {$EndIf}
                    Read_Supported_Music := My_Result;
                    Exit;
                  End;
              My_Result := Read_CMF_Music( Music, Infile );
            End;
       { Set the return code }
        Read_Supported_Music := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read (supported) music.

    As previously defined.

***************************************)

    Function Read_Music( Var Music: Pointer; FileName: String ): Integer_Type;
      Var
        My_Result: Integer_Type;
        Infile: File;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Music starting' );
       {$EndIf}
        If Music = Nil
          then
            Begin
             { Create a structure to hold the music }
              My_Result := Create_Music_Structure( Music, FileName );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Read_Music exiting, structure creation error ', My_Result );
                   {$EndIf}
                    Read_Music := My_Result;
                    Exit;
                  End;
            End
          else
            If not Valid_Music_Structure( Music )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'Read_Music exiting, Invalid music structure error' );
                 {$EndIf}
                  Read_Music := Invalid_Structure;
                  Exit;
                End;
       { Open the file }
        Assign( Infile, FileName );
        My_Result := File_Reset( Infile, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Read_Music exiting: File_Reset 1 error ', My_Result );
             {$EndIf}
              Read_Music := My_Result;
              Exit;
            End;
       { Attempt to read in MID file }
        My_Result := Read_MID_Music( Music, Infile );
        If My_Result <> 0
          then
            Begin
             { Not a MID file, Reset the file }
              My_Result := File_Reset( Infile, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Read_Music exiting: File_Reset 2 error ', My_Result );
                   {$EndIf}
                    Read_Music := My_Result;
                    Exit;
                  End;
             { Attempt to read in other format }
              My_Result := Read_CMF_Music( Music, Infile );
            End;
       { Set the return value }
        Read_Music := My_Result;
       { Close the file }
        My_Result := File_Close( Infile );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Music finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Verifies the structure sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'MusicRd starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'MusicRd.Txt', 'Unit starting' );
   {$EndIf}
   { Check for invalid structure sizes }
    If SizeOf( MID_Header ) <> 14
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'MID_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TWriteLn( Trace_File, ' - MID_Header size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'MusicRd: MID_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Track_Header ) <> 8
      Then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Track_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TWriteLn( Trace_File, ' - Track_Header size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'MusicRd: Track_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( CMF_Header ) <> 40
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'CMF_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TWriteLn( Trace_File, ' - CMF_Header size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'MusicRd: CMF_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MusicRd started' );
   {$EndIf}
  End.



