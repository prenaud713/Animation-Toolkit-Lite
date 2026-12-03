(*****************************************************************************

  Input / Output Streams
    Unit version 2.23

  This unit contains object types that handles input and output streams.

  Features:
    -  This code is thread safe on a unit basis.
    -  For the sake of DOS uses the minimal possible amount of memory.
    -  Extensive error checking.

  Limitations:
    - None noted yet.

  Notes:
    I/O error checking works differently in Speed Pascal/2.  Where as the
      switches $I- and $I+ usually change the compiler code generated in
      the other compilers, in Speed Pascal it toggles a switch turning error
      checking on and off and will leave it that way! (At least until it
      encounters another toggle)  Therefore care must be taken not to leave
      the swtich in an unintended state.

  Versions
    1.00 - Original version created for the PicJpgCr unit.
    2.00 - Combined with InStrm and OutStrm together.
    2.10 - Added Get_Stream_Size to structure.
    2.11 - Added more optimized code.
    2.12 - Updated code to work consistantly with Free Pascal.
    2.13 - Updated code to eliminate Delphi problem.
    2.14 - Updated code for tracing.
    2.15 - Minor update for speed.
    2.20 - Added two new functions.
    2.21 - Added Arm 32-bit assembler code.
    2.22 - Added Arm 64-bit assembler code.
    2.23 - Optimized Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2018-2024.

  Dedication:
    To my sister Maria.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Delphi versions 4+
    Speed Pascal/2 versions 1.51+
    Turbo Pascal versions 6+
    Sibyl versions 1.5+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit IOStrm;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      Semaphor,
      MiscBase;

    Type
     { This defines the update procedure type }
      Update_Routine_Type = Procedure( Var Block; Var Data );

(***************************************

  Object:  Input Stream type.

    This object handles input data as a
    stream of bytes or bits depending on
    what's needed at the time.

***************************************)

      Input_Stream_Type = Object( Semaphore_Object_Type )
                            File_Pointer: ^File;
                            Current_Byte,
                            Current_Bit_Pointer: Byte;
                            Swap_Around: Boolean;
                            Constructor Start_Up( Var Source: File; Big_Endian: Boolean; Var My_Result: Integer_Type );
                            Destructor Finish_Up;
                            Destructor Finish_No_Close;
                            Function  Dump_Remaining_Bits: Integer_Type; virtual;
                            Function  Get_Next_Byte: Integer_Type; virtual;
                            Procedure Initialize( Var Source: File; Big_Endian: Boolean; Var My_Result: Integer_Type );
                            Function  Read_Bits( Var Hold: LongInt; Bits_To_Read: Byte ): Integer_Type; virtual;
                            Function  Read_Bits_Reverse( Var Hold: LongInt; Bits_To_Read: Byte ): Integer_Type; virtual;
                            Function  Read_Block( Var Hold; Size: LongInt ): Integer_Type; virtual;
                            Function  Read_Byte( Var Hold: Byte ): Integer_Type; virtual;
                            Function  Read_LongInt( Var Hold: LongInt ): Integer_Type; virtual;
                            Function  Read_Word( Var Hold: Word ): Integer_Type; virtual;
                          End;

(***************************************

  Object:  Output Stream type.

    This object handles output data as a
    stream of bytes or bits depending on
    what's needed at the time.

***************************************)

      Output_Stream_Type = Object( Semaphore_Object_Type )
                             File_Pointer: ^File;
                             Constructor Start_Up( Var Destination: File; Var My_Result: Integer_Type );
                             Destructor Finish_Up;
                             Function  Adler32( Var Adler: LongWord ): Integer_Type; virtual;
                             Function  Back_Copy( Distance, Length: Word ): Integer_Type; virtual;
                             Function  Flush: Integer_Type;
                             Function  Get_Stream_Size( Var Size: LongInt ): Integer_Type; virtual;
                             Procedure Initialize( Var Destination: File; Var My_Result: Integer_Type );
                             Function  Reset: Integer_Type;
                             Function  Update_Block( Position: LongInt; Var Hold; Size: Word_Type;
                                                     Update_Routine: Update_Routine_Type; Var Data ): Integer_Type; virtual;
                             Function  Write_Block( Var Hold; Size: Word_Type ): Integer_Type; virtual;
                             Function  Write_Byte( Hold: Byte ): Integer_Type; virtual;
                            Private
                             Function Slow_Copy( Distance, Length: Word ): Integer_Type;
                             Function Last_Char_Copy( Length: Word ): Integer_Type;
                             Function Fast_Copy( Distance, Length: Word ): Integer_Type;
                           End;

(***************************************

  Object:  IO Stream Type.

    This object handles input and output
    to a file stream.

***************************************)

      IO_Stream_Type = Object( Output_Stream_Type )
                         Constructor Start_Up( Var Source: File; Var My_Result: Integer_Type );
                         Destructor Finish_Up;
                         Destructor Finish_No_Close;
                         Function  At_Stream_End: Boolean; virtual;
                         Function  Get_Position( Var Position: LongInt ): Integer_Type; virtual;
                         Function  Goto_Position( Position: LongInt ): Integer_Type; virtual;
                         Procedure Initialize( Var Source: File; Var My_Result: Integer_Type );
                         Function  Read_Block( Var Data; Size: Word_Type ): Integer_Type; virtual;
                       End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debug tracing code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    Const
     { Defines the buffer size used for file back copy - Be aware that the buffer uses stack memory, not heap memory }
      Buffer_Size = 32;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Input stream type - Start up.

    This constructor sets up the input stream and
    reads in the first byte.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Constructor Input_Stream_Type.Start_Up( Var Source: File; Big_Endian: Boolean; Var My_Result: Integer_Type );
      Const
        Title = 'Input_Stream_Type.Start_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Initialize( Source, Big_Endian, My_Result );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Input stream type - Finish up.

    This destructor closes the input file, and
    clears the object.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Destructor Input_Stream_Type.Finish_Up;
      Const
        Title = 'Input_Stream_Type.Finish_Up';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Semaphore_ObjecT_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {FP}
       { Set the variables to default }
        Current_Bit_Pointer := 0;
        Current_Byte := 0;
        My_Result := 0;
       { Exit if the file pointer is nil - either not initialized or already finished }
        If File_Pointer <> Nil
          then
            Begin
             { Close the file }
              My_Result := File_Close( File_Pointer^ );
             { Check for error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'IOStrm.' + Title + ': File_Close error', My_Result );
                   {$EndIf}
                  End;
             { Set the file pointer to nil to indicate the object is finished }
              File_Pointer := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Destructor:  Input stream type - Finish (no close).

    This destructor clears the object but doesn't close the
    input file.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Destructor Input_Stream_Type.Finish_No_Close;
      Const
        Title = 'Input_Stream_Type.Finish_No_Close';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       {$IfDef FreePascal}
        Semaphore_ObjecT_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {FP}
       { Set the variables to default }
        Current_Bit_Pointer := 0;
        Current_Byte := 0;
        File_Pointer := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Input stream type - Initialize.

    This method sets up the input stream and reads
    in the first byte.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Procedure Input_Stream_Type.Initialize( Var Source: File; Big_Endian: Boolean; Var My_Result: Integer_Type );
      Const
        Title = 'Input_Stream_Type.Initialize';
      Var
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        My_Result := 0;
       { Start up the semaphore }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore initialization error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'InStrm.' + Title + ': Initialization error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Current_Bit_Pointer := 0;
        Current_Byte := 0;
        File_Pointer := @Source;
        Swap_Around := Big_Endian;
       { Reset the file for reading }
        My_Error_Code := File_Reset( File_Pointer^, True );
       { Exit if the reset generated an error }
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Reset error', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Reset error', My_Error_Code );
             {$EndIf}
              My_Result := My_Error_Code;
              Exit;
            End;
       { Just for good measure, read in the first byte }
        My_Error_Code := Get_Next_Byte;
       { Exit if there was a problem }
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Get_Next_Byte error', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte error', My_Error_Code );
             {$EndIf}
              My_Result := My_Error_Code;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- Starting byte is ', Current_Byte );
       {$EndIf}
       { Finish the set up and set the return code }
        Current_Bit_Pointer := 8;
        My_Result := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Input stream type - Get next byte.

    This method is used internally to get the byte
    for the stream.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Input_Stream_Type.Get_Next_Byte: Integer_Type;
      Const
        Title = 'Input_Stream_Type.Get_Next_Byte';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := File_Read( File_Pointer^, Current_Byte, 1 );
       { Set the return code }
        Get_Next_Byte := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Input stream type - Read bits.

    This function inputs the requested amount of
    bits from the input stream, returning them in
    the lower part of the long integer.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Input_Stream_Type.Read_Bits( Var Hold: LongInt; Bits_To_Read: Byte ): Integer_Type;
      Const
        Title = 'Input_Stream_Type.Read_Bits';
      Var
        Get_The_Bit: LongInt;
        Count,
        My_Result: Integer_Type;
        Shift_Amount: ShortInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialze the result }
        Hold := 0;
       { Check that the parameter is in range }
        If Bits_To_Read > 32
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Bits_To_Read is out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Bits_To_Read out of range', Out_Of_Range );
             {$EndIf}
              Read_Bits := Out_Of_Range;
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Bits := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Bits := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { We're going to use a loop for the read }
        For Count := 1 to Bits_To_Read do
          Begin
           { If no bits left, we're going to have to read in a new byte }
            If Current_Bit_Pointer = 0
              then
                Begin
                 { Read in a new byte }
                  My_Result := Get_Next_Byte;
                 { Check for errors }
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Get_Next_Byte error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte error', My_Result );
                       {$EndIf}
                        Read_Bits := My_Result;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                 { Reset the bit pointer }
                  Current_Bit_Pointer := 8;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
                 {$EndIf}
                End;
           { Move the bit out of the buffer and into the result }
           {$IfDef AMD64}
            Asm
              Mov RSi, Self
              Mov R8, Hold
              ClC
              RCR [ RSi ].Input_Stream_Type.Current_Byte, 1
              RCR dword ptr [ R8 ], 1
              Dec [ RSi ].Input_Stream_Type.Current_Bit_Pointer
            End [ 'RSi', 'R8' ];
           {$Else}
           {$IfDef Intel32}
           {$IfDef SpeedPascal}
            Get_The_Bit := Current_Byte and 1;
            Current_Byte := Current_Byte shr 1;
            If Get_The_Bit = 0
              then
                Hold := Hold shr 1
              else
                Hold := ( Hold shr 1 ) or $80000000;
            Dec( Current_Bit_Pointer );
           {$Else}
            Asm
              Push ESi
              Push EDi
              ClC
              Mov ESi, Self
              Mov EDi, Hold
              RCR [ ESi ].Input_Stream_Type.Current_Byte, 1
              RCR dword ptr [ EDi ], 1
              Dec [ ESi ].Input_Stream_Type.Current_Bit_Pointer
              Pop EDi
              Pop ESi
            End;
           {$EndIf} {SP}
           {$Else}
           {$IfDef Intel16}
            Asm
              Push Es
              Push Ds
              LEs SI, Self
              LDs Di, Hold
              ClC
              RCR [ Es:Si ].Input_Stream_Type.Current_Byte, 1
              RCR word ptr [ Ds:Di + 2 ], 1
              RCR word ptr [ Ds:Di ], 1
              Dec [ Es:Si ].Input_Stream_Type.Current_Bit_Pointer
              Pop Ds
              Pop Es
            End;
           {$Else}
           {$IfDef Arm32}
            Asm
             (* Get_The_Bit := Current_Byte and 1 *)
              LdR R0, __Self
              LdRB R1, [ R0, Input_Stream_Type.Current_Byte ]
              And R2, R1, #1
             (* Current_Byte := Current_Byte shr 1 *)
              LSR R3, R1, #1
              StRB R3, [ R0, Input_Stream_Type.Current_Byte ]
             (* If Get_The_Bit = 0 then Hold := Hold shr 1 *)
              LdR R1, Hold
              LdR R3, [ R1 ]
              LSR R3, R3, #1
              Cmp R2, #0
             (* else Hold := ( Hold shr 1 ) or $80000000 *)
              OrRNE R3, R3, R2, LSL #31
              StR R3, [ R1 ]
             (* Dec( Current_Bit_Pointer ) *)
              LdRB R2, [ R0, Input_Stream_Type.Current_Bit_Pointer ]
              Sub R2, R2, #1
              StRB R2, [ R0, Input_Stream_Type.Current_Bit_Pointer ]
            End [ 'R0', 'R1', 'R2', 'R3' ];
           {$Else}
           {$IfDef Arm64}
            Asm
             (* Get_The_Bit := Current_Byte and 1 *)
              LdR X0, __Self
              LdR X5, Hold
              LdRB W1, [ X0, Input_Stream_Type.Current_Byte ]
             (* Dec( Current_Bit_Pointer ) *)
              LdRB W2, [ X0, Input_Stream_Type.Current_Bit_Pointer ]
             (* Current_Byte := Current_Byte shr 1 *)
              LSR W3, W1, #1
              And W1, W1, #1
             (* If Get_The_Bit = 0 then Hold := Hold shr 1 *)
              LdR W4, [ X5 ]
              StRB W3, [ X0, Input_Stream_Type.Current_Byte ]
              LSR W4, W4, #1
              CBZ W1, .LOver
             (* else Hold := ( Hold shr 1 ) or $80000000 *)
              OrR W4, W4, W1, LSL #31
              .LOver:
              Sub W2, W2, #1
              StR W4, [ X5 ]
              StRB W2, [ X0, Input_Stream_Type.Current_Bit_Pointer ]
            End [ 'X0', 'W1', 'W2', 'W3', 'W4', 'X5' ];
           {$Else}
            Get_The_Bit := Current_Byte and 1;
            Current_Byte := Current_Byte shr 1;
            If Get_The_Bit = 0
              then
                Hold := Hold shr 1
              else
                Hold := ( Hold shr 1 ) or $80000000;
           { Go around for the next bit }
            Dec( Current_Bit_Pointer );
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
           {$EndIf} {Intel16}
           {$EndIf} {Intel32}
           {$EndIf} {AMD64}
          End;
       { This shifts the result to the lower bits }
       {$IfDef Old}
        For Count := 32 downto Succ( Bits_To_Read ) do
          Hold := Hold shr 1;
       {$Else}
        Shift_Amount := 32 - Bits_To_Read;
        If Shift_Amount > 0
          then
            Hold := Hold shr Shift_Amount;
       {$EndIf}
       { Set the return code and unlock the structure }
        Read_Bits := Release_Fast;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', Hold );
       {$EndIf}
      End;

(*************************************************

  Function:  Input stream type - Read bits reverse.

    This function reads in the requested amount of
    bits from the input stream, but in reverse
    order.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Input_Stream_Type.Read_Bits_Reverse( Var Hold: LongInt; Bits_To_Read: Byte ): Integer_Type;
      Const
        Title = 'Input_Stream_Type.Read_Bits_Reverse';
      Var
        Get_The_Bit: LongInt;
        Count,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the result }
        Hold := 0;
       { Exit if the parameter is out of range }
        If Bits_To_Read > 32
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Bits_To_Read is out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Bits_To_Read out of range', Out_Of_Range );
             {$EndIf}
              Read_Bits_Reverse := Out_Of_Range;
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Bits_Reverse := My_Result;
              Exit;
            End;
       { Exit if this object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Bits_Reverse := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { We're going to loop for the bits }
        For Count := 1 to Bits_To_Read do
          Begin
           { If no bits left, let's refresh the buffer }
            If Current_Bit_Pointer = 0
              then
                Begin
                  My_Result := Get_Next_Byte;
                 { Exit if there's an input error }
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Get_Next_Byte error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte error', My_Result );
                       {$EndIf}
                        Read_Bits_Reverse := My_Result;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                 { Reset the bit pointer }
                  Current_Bit_Pointer := 8;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
                 {$EndIf}
                End;
           { Shift the bits out of the buffer and into the result }
           {$IfDef AMD64}
            Asm
              Mov RSi, Self
              Mov R8, Hold
              ClC
              RCR [ RSi ].Input_Stream_Type.Current_Byte, 1
              RCL dword ptr [ R8 ], 1
              Dec [ RSi ].Input_Stream_Type.Current_Bit_Pointer
            End [ 'RSi', 'R8' ];
           {$Else}
           {$IfDef Intel32}
           {$IfDef SpeedPascal}
            Get_The_Bit := Current_Byte and 1;
            Current_Byte := Current_Byte shr 1;
            If Get_The_Bit = 0
              then
                Hold := LongInt( Hold shl 1 )
              else
                Hold := LongInt( Hold shl 1 ) or 1;
            Dec( Current_Bit_Pointer );
           {$Else}
            Asm
              Push ESi
              Push EDi
              ClC
              Mov ESi, Self
              Mov EDi, Hold
              RCR [ ESi ].Input_Stream_Type.Current_Byte, 1
              RCL dword ptr [ EDi ], 1
              Dec [ ESi ].Input_Stream_Type.Current_Bit_Pointer
              Pop EDi
              Pop ESi
            End;
           {$EndIf} {SP}
           {$Else}
           {$IfDef Intel16}
            Asm
              Push Es
              Push Ds
              LEs SI, Self
              LDs Di, Hold
              ClC
              RCR [ Es: Si ].Input_Stream_Type.Current_Byte, 1
              RCL word ptr [ Ds: Di ], 1
              RCL word ptr [ Ds: Di + 2 ], 1
              Dec [ Es: Si ].Input_Stream_Type.Current_Bit_Pointer
              Pop Ds
              Pop Es
            End;
           {$Else}
           {$IfDef Arm32}
            Asm
             (* Get_The_Bit := Current_Byte and 1 *)
              LdR R0, __Self
              LdRB R1, [ R0, Input_Stream_Type.Current_Byte ]
              And R2, R1, #1
             (* Current_Byte := Current_Byte shr 1 *)
              LSR R3, R1, #1
              StRB R3, [ R0, Input_Stream_Type.Current_Byte ]
             (* If Get_The_Bit = 0 then Hold := Hold shl 1 *)
              LdR R1, Hold
              LdR R3, [ R1 ]
              LSL R3, R3, #1
              Cmp R2, #0
             (* else Hold := ( Hold shl 1 ) or $1 *)
              OrRNE R3, R3, R2
              StR R3, [ R1 ]
             (* Dec( Current_Bit_Pointer ) *)
              LdRB R2, [ R0, Input_Stream_Type.Current_Bit_Pointer ]
              Sub R2, R2, #1
              StRB R2, [ R0, Input_Stream_Type.Current_Bit_Pointer ]
            End [ 'R0', 'R1', 'R2', 'R3' ];
           {$Else}
           {$IfDef Arm64}
            Asm
             (* Get_The_Bit := Current_Byte and 1 *)
              LdR X0, __Self
              LdR X4, Hold
              LdRB W1, [ X0, Input_Stream_Type.Current_Byte ]
             (* Dec( Current_Bit_Pointer ) *)
              LdRB W2, [ X0, Input_Stream_Type.Current_Bit_Pointer ]
             (* Current_Byte := Current_Byte shr 1 *)
              LSR W3, W1, #1
              And W1, W1, #1
             (* If Get_The_Bit = 0 then Hold := Hold shl 1 *)
              LdR W5, [ X4 ]
              StRB W3, [ X0, Input_Stream_Type.Current_Byte ]
              LSL W5, W5, #1
              CBZ W1, .LOver
             (* else Hold := ( Hold shl 1 ) or $1 *)
              OrR W5, W5, W1
              .LOver:
              Sub W2, W2, #1
              StR W5, [ X4 ]
              StRB W2, [ X0, Input_Stream_Type.Current_Bit_Pointer ]
            End [ 'X0', 'W1', 'W2', 'W3', 'X4', 'W5' ];
           {$Else}
            Get_The_Bit := Current_Byte and 1;
            Current_Byte := Current_Byte shr 1;
            If Get_The_Bit = 0
              then
                Hold := LongInt( Hold shl 1 )
              else
                Hold := LongInt( Hold shl 1 ) or 1;
           { Go around for the next bits }
            Dec( Current_Bit_Pointer );
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
           {$EndIf} {Intel16}
           {$EndIf} {Intel32}
           {$EndIf} {AMD64}
          End;
       { Set the return code }
        Read_Bits_Reverse := Release_Fast;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', Hold );
       {$EndIf}
      End;

(**********************************************************

  Function:  Input stream type - Dump remaining bits.

    This functio dumps all the remaining bits in the stream
    and reads in the next byte.  It returns zero if
    successful, otherwise an error code.

    Note:  If the remaining bits are on a byte line, it
           does nothing.

**********************************************************)

    Function Input_Stream_Type.Dump_Remaining_Bits: Integer_Type;
      Const
        Title = 'Input_Stream_Type.Dump_Remaining_Bits';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Dump_Remaining_Bits := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Dump_Remaining_Bits := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Don't dump if already on the byte border }
        If Current_Bit_Pointer = 8
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, On boundary already!' );
             {$EndIf}
              Dump_Remaining_Bits := 0;
              My_Result := Release_Fast;
              Exit;
            End;
       { Set the bit pointer to empty }
        Current_Bit_Pointer := 0;
       { Read the next byte into the buffer }
        My_Result := Get_Next_Byte;
       { Check for errors }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Next_Byte error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte error', My_Result );
             {$EndIf}
              Dump_Remaining_Bits := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
       {$EndIf}
       { Set the bit pointer for the new byte }
        Current_Bit_Pointer := 8;
       { Set the return code and release the structure }
        Dump_Remaining_Bits := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Input stream type - Read Byte.

    This function reads a byte (8 bits) from the
    input stream.  It returns zero if successful,
    otherwise an error code.

      Note:  This must be on the byte boundary
             otherwise it will fail.

*************************************************)

    Function Input_Stream_Type.Read_Byte( Var Hold: Byte ): Integer_Type;
      Const
        Title = 'Input_Stream_Type.Read_Byte';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Byte := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Byte := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { If the buffer is empty... }
        If Current_Bit_Pointer = 0
          then
            Begin
             { Read a byte into the buffer }
              My_Result := Get_Next_Byte;
             { Check for errors }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                    Read_Byte := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Next byte is', Current_Byte );
             {$EndIf}
             { Set the bit pointer to show the bits left }
              Current_Bit_Pointer := 8;
            End;
       { If there are no bits available now, we have a problem }
        If Current_Bit_Pointer <> 8
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Not on boundary!' );
              TWriteLnInt( Trace_File, Title + ' --- Currently at bit', Current_Bit_Pointer );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Off Boundary error', Disk_Read_Error );
             {$EndIf}
              Read_Byte := Disk_Read_Error;
              My_Result := Release_Fast;
              Exit;
            End;
       { Set the result }
        Hold := Current_Byte;
       { And refill the buffer }
        My_Result := Get_Next_Byte;
       { Check for errors }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Get_Next_Byte(2) error', My_Result );
             {$EndIf}
              Current_Bit_Pointer := 0;
              Read_Byte := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- Next byte is', Current_Byte );
       {$EndIf}
       { Set the return code and release the structure }
        Read_Byte := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Input stream type - Read word.

    This function reads a word (16 bits) from the
    input stream.  It returns zero if successful,
    otherwise an error code.

    Note:  This must be on the byte boundary
           otherwise it will fail.

*************************************************)

    Function Input_Stream_Type.Read_Word( Var Hold: Word ): Integer_Type;
      Const
        Title = 'Input_Stream_Type.Read_Word';
      Var
        Count,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Hold := 0;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Word := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Word := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { If the buffer is empty... }
        If Current_Bit_Pointer = 0
          then
            Begin
             { Refill the buffer }
              My_Result := Get_Next_Byte;
             { Check for errors }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                    Read_Word := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Next byte is', Current_Byte );
             {$EndIf}
             { Set the bit pointer to show the bits left }
              Current_Bit_Pointer := 8;
            End;
       { If there are no bits left, we have a problem! }
        If Current_Bit_Pointer <> 8
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Not on boundary!' );
              TWriteLnInt( Trace_File, Title + ' --- Currently at bit', Current_Bit_Pointer );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Off Boundary error', Disk_Read_Error );
             {$EndIf}
              Read_Word := Disk_Read_Error;
              My_Result := Release_Fast;
              Exit;
            End;
       { We are going through this loop for each byte of the return value }
        Count := SizeOf( Hold );
        While ( Count > 0 ) and ( My_Result = 0 ) do
          Begin
           { Shift the buffer byte into the result }
            Hold := ( Hold shl 8 ) or Current_Byte;
           { Refill the buffer }
            My_Result := Get_Next_Byte;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
           {$EndIf}
            Dec( Count )
          End;
       { Check to see if an error forced us out }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(2) error', My_Result );
             {$EndIf}
              Current_Bit_Pointer := 0;
              Read_Word := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
        SwapWord( Hold, Swap_Around );
       { Set the return code and release the structure }
        Read_Word := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(**********************************************************

  Function:  Input stream type - Read Long Integer.

    This function reads a long integer (32 bits) from the
    input stream.  It returns zero if successful, otherwise
    an error code.

    Note:  This must be on the byte boundary otherwise it
    will fail.

**********************************************************)

    Function Input_Stream_Type.Read_LongInt( Var Hold: LongInt ): Integer_Type;
      Const
        Title = 'Input_Stream_Type.Read_LongInt';
      Var
        Count,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Hold := 0;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_LongInt := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_LongInt := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { If the buffer is empty... }
        If Current_Bit_Pointer = 0
          then
            Begin
              My_Result := Get_Next_Byte;
             { Check for errors }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                    Read_LongInt := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Next byte is', Current_Byte );
             {$EndIf}
             { Set the bit pointer to show the bits left }
              Current_Bit_Pointer := 8;
            End;
       { If there are no bits left, we have a problem! }
        If Current_Bit_Pointer <> 8
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Not on boundary!' );
              TWriteLnInt( Trace_File, Title + ' --- Currently at bit', Current_Bit_Pointer );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Off Boundary error', Disk_Read_Error );
             {$EndIf}
              Read_LongInt := Disk_Read_Error;
              My_Result := Release_Fast;
              Exit;
            End;
       { We are going through this loop for each byte of the return value }
        Count := SizeOf( Hold );
        While ( Count > 0 ) and ( My_Result = 0 ) do
          Begin
           { Shift the buffer byte into the result }
            Hold := ( Hold shl 8 ) or Current_Byte;
           { Refill the buffer }
            My_Result := Get_Next_Byte;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
           {$EndIf}
            Dec( Count )
          End;
       { Check to see if an error forced us out }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(2) error', My_Result );
             {$EndIf}
              Current_Bit_Pointer := 0;
              Read_LongInt := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Set the return code and release the structure }
        Read_LongInt := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Input stream type - Read Block.

    This function reads a block of data from the
    input stream of the given size.  It returns
    zero if successful, otherwise an error code.

    Note:  This must be on the byte boundary
           otherwise it will fail.

*************************************************)

    Function Input_Stream_Type.Read_Block( Var Hold; Size: LongInt ): Integer_Type;
      Const
        Title = 'Input_Stream_Type.Read_Block';
      Var
        Data: Memory_Type absolute Hold;
        Count: Word_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Block := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Block := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { If the buffer is empty... }
        If Current_Bit_Pointer = 0
          then
            Begin
             { Refill the buffer }
              My_Result := Get_Next_Byte;
             { Check for errors }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'IOStrm.' + Title + ': Get_Next_Byte(1) error', My_Result );
                   {$EndIf}
                    Read_Block := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Next byte is', Current_Byte );
             {$EndIf}
             { Set the bit pointer to show the bits left }
              Current_Bit_Pointer := 8;
            End;
       { If there are no bits left, we have a problem! }
        If Current_Bit_Pointer <> 8
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Not on boundary!' );
              TWriteLnInt( Trace_File, Title + ' --- Currently at bit', Current_Bit_Pointer );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Off Boundary error', Disk_Read_Error );
             {$EndIf}
              Read_Block := Disk_Read_Error;
              My_Result := Release_Fast;
              Exit;
            End;
       { We are going through this loop for each byte of the return value }
        Count := 1;
        While ( Count <= Size ) and ( My_Result = 0 ) do
          Begin
            Data[ Count ] := Current_Byte;
           { Refill the buffer }
            My_Result := Get_Next_Byte;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
           {$EndIf}
            Inc( Count )
          End;
       { Check to see if an error forced us out }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Next_Byte(2) error', My_Result );
             {$EndIf}
              Current_Bit_Pointer := 0;
              Read_Block := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Set the return code and release the structure }
        Read_Block := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Update Adler32.

    This function updates the Adler32
    checksum and returns it on the file.
    The file should be opened and the
    file pointer should be at the
    begining of the data.  Adler should
    be set to 1 to start.

***************************************)

   Function Update_Adler32( Var Adler: LongWord; Var DataFile: File; Length: LongInt ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
     Const
       Base = 65521; { Largest prime smaller than 65536 }
     Var
       S1,
       S2: LongWord;
       Read_Size: Word_Type;
       My_Result: Integer_Type;
       New_Byte: Byte;
     Begin
      {$IfDef Trace}
       TWriteLn( Trace_File, 'Update_Adler32 starting' );
      {$EndIf}
      { Initialize variables }
       My_Result := 0;
       Read_Size := 0;
       S1 := Adler and $FFFF;
       S2 := ( Adler shl 16 ) and $FFFF;
       While ( Length > 0 ) and ( My_Result = 0 ) do
         Begin
          {$IfDef Trace}
           New_Byte := 0;
          {$EndIf}
           My_Result := File_Read( DataFile, New_Byte, 1 );
           S1 := ( S1 + New_Byte ) mod Base;
           S2 := ( S2 + S1 ) mod Base;
           Dec( Length );
         End;
       Adler := ( S2 shl 16 ) + S1;
      { Set the return code }
       Update_Adler32 := My_Result;
      {$IfDef Trace}
       TWriteLnInt( Trace_File, 'Update_Adler32 finished, result is', My_Result );
      {$EndIf}
     End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Output stream type - Start up.

    This constructor sets up the output stream for
    writing. It returns zero if successful, other-
    wise an error code.

*************************************************)

    Constructor Output_Stream_Type.Start_Up( Var Destination: File; Var My_Result: Integer_Type );
      Const
        Title = 'Output_Stream_Type.Start_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Initialize( Destination, My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Output stream type - Finish up.

    This method finishes up the object and closes
    the output file.  It returns zero if success-
    ful, otherwise and error code.

*************************************************)

    Destructor Output_Stream_Type.Finish_Up;
      Const
        Title = 'Output_Stream_Type.Finish_Up';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Semaphore_ObjecT_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {FP}
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Exit;
            End;
       { Close the file }
        My_Result := File_Close( File_Pointer^ );
       { Check for errors }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Close error', My_Result );
             {$EndIf}
            End;
       { Clear the pointer to indicate the object is now invalid }
        File_Pointer := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Output stream type - Initialize.

    This method sets up the output stream for
    writing.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Procedure Output_Stream_Type.Initialize( Var Destination: File; Var My_Result: Integer_Type );
      Const
        Title = 'Output_Stream_Type.Initialize';
      Var
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set up the variables }
        File_Pointer := @Destination;
       { Open the file for output }
        My_Error_Code := File_ReWrite( File_Pointer^ );
       { Check the results }
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Rewrite error', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Rewrite error', My_Error_Code );
             {$EndIf}
            End;
       { Set the return code }
        My_Result := My_Error_Code;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Object stream type - Write byte.

    This method writes a byte to the output file.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Output_Stream_Type.Write_Byte( Hold: Byte ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Write_Byte';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Write_Byte := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Write the byte to the file }
        My_Result := File_Write( File_Pointer^, Hold, 1 );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '*** Byte written', Hold );
       {$EndIf}
       { Set the return code }
        Write_Byte := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Object stream type - Write block.

    This method writes the contents of memory out
    to the output file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Write_Block( Var Hold; Size: Word_Type ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Write_Block';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Write_Block := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Write the byte to the file }
        My_Result := File_Write( File_Pointer^, Hold, Size );
       { Set the return code }
        Write_Block := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Write_Block := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Object stream type - Slow copy.

    This sub-function does the backcopy but one
    byte at a time which is slow.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Slow_Copy( Distance, Length: Word ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Slow_Copy';
      Var
        Current_Location: LongInt;
        My_Result: Integer_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { We're going to loop until there are no more bytes }
        While ( Length > 0 ) and ( My_Result = 0 ) do
          Begin
           { Save current location at the end of the file }
            My_Result := File_Position( File_Pointer^, Current_Location );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
                 {$EndIf}
                  Slow_Copy := My_Result;
                  Exit;
                End;
           { Move backwards to the beginning of the copy location }
            My_Result := File_Seek( File_Pointer^, Current_Location - Distance );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                 {$EndIf}
                  Slow_Copy := My_Result;
                  Exit;
                End;
           { Read the byte at the copy location }
            My_Result := File_Read( File_Pointer^, Hold, 1 );
           { Check for error }
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Slow_Copy := My_Result;
                  Exit;
                End;
           { Move back to the end of the file }
            My_Result := File_Seek( File_Pointer^, Current_Location );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Seek(2) error', My_Result );
                 {$EndIf}
                  Slow_Copy := My_Result;
                  Exit;
                End;
           { Write the byte at the end of the file }
            My_Result := File_Write( File_Pointer^, Hold, 1 );
            Dec( Length );
          End;
       { Set the return code }
        Slow_Copy := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Object stream type - Last Character copy.

    This sub-function does a backcopy but only the last byte
    written.  It's only useful for special cases, but it's
    much faster.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function Output_Stream_Type.Last_Char_Copy( Length: Word ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Last_Char_Copy';
      Var
        Current_Location: LongInt;
        My_Result: Integer_Type;
        Last_Char: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Save current location at the end of the file }
        My_Result := File_Position( File_Pointer^, Current_Location );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
             {$EndIf}
              Last_Char_Copy := My_Result;
              Exit;
            End;
       { Move back one space }
        My_Result := File_Seek( File_Pointer^, Pred( Current_Location ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              Last_Char_Copy := My_Result;
              Exit;
            End;
       { Read the last byte written }
        My_Result := File_Read( File_Pointer^, Last_Char, 1 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Last_Char_Copy := My_Result;
              Exit;
            End;
       { Move back to the end of the file }
        My_Result := File_Seek( File_Pointer^, Current_Location );
       { Loop until all the bytes are written }
        While ( My_Result = 0 ) and ( Length > 0 ) do
          Begin
           { Write the byte at the end of the file }
            My_Result := File_Write( File_Pointer^, Last_Char, 1 );
            Dec( Length );
          End;
       { Set the result value }
        Last_Char_Copy := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Object stream type - Fast copy.

    This sub-function does the backcopy using
    several bytes at a time, the fastest way.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Output_Stream_Type.Fast_Copy( Distance, Length: Word ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Fast_Copy';
      Var
        Current_Location: LongInt;
        My_Result: Integer_Type;
        Copy_Amount: Word_Type;
        Hold: packed Array[ 0 .. Buffer_Size ] of Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$I-} { Disable I/O error checking }
       { Initialize variables }
        Copy_Amount := 0;
        My_Result := 0;
       { We're going to loop until all the bytes are copied }
        While ( Length > 0 ) and ( My_Result = 0 ) do
          Begin
           { Save the current position at the back of the file }
            My_Result := File_Position( File_Pointer^, Current_Location );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
                 {$EndIf}
                  Fast_Copy := My_Result;
                  Exit;
                End;
           { Move to the beginning of the copy location }
            My_Result := File_Seek( File_Pointer^, Current_Location - Distance );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                 {$EndIf}
                  Fast_Copy := My_Result;
                  Exit;
                End;
           { Determine how much we're going to copy... }
            If Length >= SizeOf( Hold )
              then
                Begin
                 { Get as much as will fit in the buffer }
                  Copy_Amount := SizeOf( Hold );
                  Dec( Length, SizeOf( Hold ) );
                End
              else
                Begin
                 { Get as much as is left to copy }
                  Copy_Amount := Length;
                  Length := 0;
                End;
           { Read the bytes to the buffer }
            My_Result := File_Read( File_Pointer^, Hold, Copy_Amount );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Fast_Copy := My_Result;
                  Exit;
                End;
           { Move back to the end of the file }
            My_Result := File_Seek( File_Pointer^, Current_Location );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Seek(2) error', My_Result );
                 {$EndIf}
                  Fast_Copy := My_Result;
                  Exit;
                End;
           { Dump out the buffer to the end of the file }
            My_Result := File_Write( File_Pointer^, Hold, Copy_Amount );
          End;
       { Set the return code }
        Fast_Copy := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Output stream type - Back copy.

    This function handles the task of copying
    lengths of data from previous parts of the
    output stream.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Back_Copy( Distance, Length: Word ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Back_Copy';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + '--- Length is', Length );
        TWriteLnInt( Trace_File, Title + '--- Distance is', Distance );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Back_Copy := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
        If ( Length < 1 ) or ( Distance < 1 )
          then
            My_Result := Out_Of_Range
          else
            If Distance = 1
              then
                My_Result := Last_Char_Copy( Length )
              else
                If Length > Distance { Check for overlap }
                  then
                    My_Result := Slow_Copy( Distance, Length )
                  else
                    Begin { No overlap, use faster method }
                      My_Result := Fast_Copy( Distance, Length );
                    End;
       { Set the return code }
        Back_Copy := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Output Stream Type - Adler 32.

    This function calculates the Adler checksum
    for the file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Adler32( Var Adler: LongWord ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Adler32';
      Var
        My_Length: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
            End;
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Adler32 := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Get the length }
        My_Result := File_Size( File_Pointer^, My_Length );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Size error', My_Result );
             {$EndIf}
              Adler32 := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Move to beginning of the file }
        My_Result := File_Seek( File_Pointer^, 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              Adler32 := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
        Adler := 1;
        My_Result := Update_Adler32( Adler, File_Pointer^, My_Length );
       { Set the return code }
        Adler32 := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Output Stream Type - Get Stream Size.

    This function returns the size of the stream
    structure at the time it's called.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Get_Stream_Size( Var Size: LongInt ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Get_Stream_Size';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Stream_Size := My_Result;
              Exit;
            End;
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Get_Stream_Size := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Get the size }
        My_Result := File_Size( File_Pointer^, Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Size error', My_Result );
             {$EndIf}
              Get_Stream_Size := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Release the structure and set the return code }
        Get_Stream_Size := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Output Stream Type - Update block.

    This function allows a stream block to be
    updated via the caller without fear of inter-
    ruption or file corruption.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Update_Block( Position: LongInt; Var Hold; Size: Word_Type;
                                              Update_Routine: Update_Routine_Type; Var Data ): Integer_Type;
      Const
        Title = 'Output_Stream_Type.Update_Block';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Update_Block := My_Result;
              Exit;
            End;
       { Check for invalid pointer }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, File_Pointer is invalid!' );
             {$EndIf}
              Update_Block := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Move to location }
        My_Result := File_Seek( File_Pointer^, Position );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              Update_Block := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Read the block }
        My_Result := File_Read( File_Pointer^, Hold, Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Update_Block := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Update the block }
        Update_Routine( Hold, Data );
       { Go back to the location }
        My_Result := File_Seek( File_Pointer^, Position );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              Update_Block := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Write the updated block }
        My_Result := File_Write( File_Pointer^, Hold, Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Write error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Update_Block := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release error', My_Result );
             {$EndIf}
              Update_Block := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Output stream type - Flush.

    This method flushes the file buffer.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Output_Stream_Type.Flush: Integer_Type;
      Const
        Title = 'Output_Stream_Type.Flush';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Flush := My_Result;
              Exit;
            End;
       { Flush the file }
        My_Result := File_Flush( File_Pointer^ );
       { Set the return code }
        Flush := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release error', My_Result );
             {$EndIf}
              Flush := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Output stream type - Reset.

    This method resets the file, back to the
    beginning.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Output_Stream_Type.Reset: Integer_Type;
      Const
        Title = 'Output_Stream_Type.Reset';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Reset := My_Result;
              Exit;
            End;
       { Flush the file }
        My_Result := File_Reset( File_Pointer^, False );
       { Set the return code }
        Reset := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release error', My_Result );
             {$EndIf}
              Reset := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  I/O stream type - Start up.

    This constructor sets up the I/O data stream
    for use.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Constructor IO_Stream_Type.Start_Up( Var Source: File; Var My_Result: Integer_Type );
      Const
        Title = 'IO_Stream_Type.Start_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Initialize( Source, My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  I/O stream type - finish up.

    This method closes the i/o file and finishes
    up everything.

*************************************************)

    Destructor IO_Stream_Type.Finish_Up;
      Const
        Title = 'IO_Stream_Type.Finish_Up';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       {$IfDef FreePascal}
        Semaphore_ObjecT_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
            End;
       { Exit if the file pointer is nil - either not initialized or already finished }
        If File_Pointer <> Nil
          then
            Begin
             { Close the file }
              My_Result := File_Close( File_Pointer^ );
             { Check for error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'IOStrm.' + Title + ': File_Close error', My_Result );
                   {$EndIf}
                  End;
             { Set the file pointer to nil to indicate the object is finished }
              File_Pointer := Nil;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  I/O stream type - Finish no close.

    This method finishes up the object but
    leaves the file open.

*************************************************)

    Destructor IO_Stream_Type.Finish_No_Close;
      Const
        Title = 'IO_Stream_Type.Finish_No_Close';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       {$IfDef FreePascal}
        Semaphore_ObjecT_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Semaphore Uninitialize error', My_Result );
             {$EndIf}
            End;
       { Set the file pointer to nil to indicate the object is finished }
        File_Pointer := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  I/O stream type - Initialize.

    This method sets up the I/O data stream for
    use.  It returns zero if successful, otherwise
    an error code.

*************************************************)

    Procedure IO_Stream_Type.Initialize( Var Source: File; Var My_Result: Integer_Type );
      Const
        Title = 'IO_Stream_Type.Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
        File_Pointer := @Source;
       { Open the File }
        My_Result := File_Reset( File_Pointer^, False );
       { Check for error }
        If My_Result = File_Not_Found
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- File was not found, creating the file!' );
             {$EndIf}
             { Open the file for writing }
              My_Result := File_Rewrite( File_Pointer^ );
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  I/O stream type - Get position.

    This function gets the current position of the
    file pointer in the file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function IO_Stream_Type.Get_Position( Var Position: LongInt ): Integer_Type;
      Const
        Title = 'IO_Stream_Type.Get_Position';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Position := My_Result;
              Exit;
            End;
       { Exit if the file pointer is nil - either not initialized or already finished }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Get_Position := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
        My_Result := File_Position( File_Pointer^, Position );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Position error', My_Result );
             {$EndIf}
              Get_Position := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Unlock the structure and set return code }
        Get_Position := Release_Fast;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  I/O stream type - Goto position.

    This function moves the current position of
    the file pointer in the file.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function IO_Stream_Type.Goto_Position( Position: LongInt ): Integer_Type;
      Const
        Title = 'IO_Stream_Type.Goto_Position';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Goto_Position := My_Result;
              Exit;
            End;
       { Exit if the file pointer is nil - either not initialized or already finished }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Goto_Position := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
        My_Result := File_Seek( File_Pointer^, Position );
       { Set the return code }
        Goto_Position := My_Result;
       { Unlock the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Goto_Position := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  I/O stream type - Read block.

    This function attempts to read in a block of
    data from the file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function IO_Stream_Type.Read_Block( Var Data; Size: Word_Type ): Integer_Type;
      Const
        Title = 'IO_Stream_Type.Read_Block';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Block := My_Result;
              Exit;
            End;
       { Exit if the file pointer is nil - either not initialized or already finished }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Block := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
        My_Result := File_Read( File_Pointer^, Data, Size );
       { Set error code }
        Read_Block := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Read_Block := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  I/O stream type - At stream end.

    This function will return false if the file
    pointer is not at the end of the file,
    otherwise it will return true.

*************************************************)

    Function IO_Stream_Type.At_Stream_End: Boolean;
      Const
        Title = 'IO_Stream_Type.At_Stream_End';
      Var
        The_File_Size,
        Current_File_Position: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        At_Stream_End := True;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Exit if the file pointer is nil - either not initialized or already finished }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              My_Result := Release_Fast;
              Exit;
            End;
        My_Result := File_Size( File_Pointer^, The_File_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Size error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Size error', My_Result );
             {$EndIf}
              My_Result := Release_Fast;
              Exit;
            End;
        My_Result := File_Position( File_Pointer^, Current_File_Position );
        If My_Result = 0
          then
            At_Stream_End := ( Current_File_Position = The_File_Size )
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': File_Position error', My_Result );
             {$EndIf}
            End;
       { Unlock the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IOStrm.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'IOStrm.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'IOStrm initialized' );
   {$EndIf}
  End.



