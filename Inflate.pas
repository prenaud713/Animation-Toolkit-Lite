(*****************************************************************************

  Unit Inflate.
    version 1.03

  This unit contains a Pascal code version of the Inflate algorithm.

  Features:
    - For the sake of DOS uses the minimal possible amount of memory.
    - This implementation makes use of input and output files instead of
      memory chunks.
    - No DLLs necessary!

  Limitations:
    Due to the use of files for input and output, the code is slower than,
    if it were to use system memory solely, especially the DOS version.

  Permission is granted to copy and distribute this document for any purpose
   and without charge, including translations into other languages and
   incorporation into compilations, provided that the copyright notice and
   this notice are preserved, and that any substantive changes or deletions
   from the original are clearly marked.

  Based on the works of
    L. Peter Deutsch who wrote the Inflate specifications. Copyright 1996.
    Joshua Davies who wrote an implmentation in C++.

  Translated and reworked
    by P. Renaud who claims no copyrights for this translation.

  Versions.
    1.00 - Original version.
    1.01 - Updated code for tracing.
    1.02 - Minor updates for speed.
    1.03 - Minor changes to reduce code size.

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
    MS-DOS, MDOS PC-DOS
    Windows (32/64).

*****************************************************************************)

Unit Inflate;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  File inflate.

    this function takes the source file
    and inflates it into the destination
    file.  The files must be already
    assigned, but not yet open.  This
    function returns zero if successful,
    otherwise an error code.

***************************************)

    Function File_Inflate( Var Source, Destination: File ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define noErrorDialog}

   { Generates additional code to verify data }
    {$UnDef Verify}
    {$Define Verify}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      IOStrm,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { Define extra error codes }
      CRC_Check_Error = 201;
      Invalid_Format = 1001;
      Decode_Error = 1002;

     { These define the possible block types }
      No_Compression = 0;
      Fixed_Huffman_Codes = 1;
      Dynamic_Huffman_Codes = 2;
      Is_Reserved = 3;

     { This defines the limits of our arrays }
      Max_Nodes = 1000;
      Max_Integers = 1000;

     { This defines the maximum huffman code size }
      MaxHuffmanCodeLength = 15;

     { These tables assist in decoding the data }
      Extra_Length_Addend: packed Array[ 0 .. 19 ] of Byte =
        ( 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227 );

      Extra_Dist_Addend: packed Array[ 0 .. 25 ] of Word =
        ( 4, 6, 8, 12, 16, 24, 32, 48, 64, 96, 128, 192, 256, 384, 512, 768,
          1024, 1536, 2048, 3072, 4096, 6144, 8192, 12288, 16384, 24576 );

      Code_Length_Offsets: packed Array[ 0 .. 18 ] of Byte =
        ( 16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15 );

    Type
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
     {$EndIf}
     {$IfDef TurboPascal}
      LongWord = LongInt;
     {$EndIf}

    { These structures are used for decoding }
      Huffman_Range = packed Record
                        _End,
                        Bit_Length: Integer_Type;
                      End;
      Huffman_Node_Pointer = ^Huffman_Node;
      Huffman_Node = packed Record
                       One,
                       Zero: Huffman_Node_Pointer;
                       Code: Integer_Type;
                     End;
      Tree_Node = packed Record
                    Len,
                    Code: LongWord;
                  End;
      Tree_Node_Pointer_Type = ^Tree_Node;
      Code_Length_Range_Array_Type = packed Array[ 0 .. 18 ] of Huffman_Range;
      LongInt_Array = packed Array[ 0 .. Max_Integers ] of LongInt;
      LongInt_Array_Pointer = ^LongInt_Array;
      Tree_Node_Array = packed Array[ 0 .. Max_Nodes ] of Tree_Node;
      Tree_Node_Array_Pointer = ^Tree_Node_Array;
      Huffman_Range_Array = packed Array[ 0 .. Max_Nodes ] of Huffman_Range;
      Huffman_Range_Array_Pointer = ^Huffman_Range_Array;

      Small_Array = packed Array[ 0 .. 3 ] of Huffman_Range;

    Const
      Range_Values: Small_Array = ( ( _End:143; Bit_Length:8 ),
                                    ( _End:255; Bit_Length:9 ),
                                    ( _End:279; Bit_Length:7 ),
                                    ( _End:287; Bit_Length:8 ) );

   {$IfDef Trace}
    Var
     { Used for tracing when needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Non compressed run.

    This function reads in a non-
    compressed run of data and puts it
    in the destination stream.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Non_Compressed_Run( Var Source: Input_Stream_Type; Var Destination: Output_Stream_Type ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Non_Compressed_Run';
      Var
        My_Result: Integer_Type;
        Run_Length,
        Run_Length2: Word;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the first length }
        My_Result := Source.Read_Word( Run_Length );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word(1) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Inflate.' + Title + ': Read_Word(1) error', My_Result );
             {$EndIf}
              Non_Compressed_Run := My_Result;
              Exit;
            End;
       { Read the second length }
        My_Result := Source.Read_Word( Run_Length2 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word(2) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Inflate.' + Title + ': Read_Word(2) error', My_Result );
             {$EndIf}
              Non_Compressed_Run := My_Result;
              Exit;
            End;
       { Verify the values are legit }
        If Run_Length <> ( not Run_Length2 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Run_Length check error' );
              TWriteLnInt( Trace_File, Title + ' --- Length1 is ', Run_Length );
              TWriteLnInt( Trace_File, Title + ' --- Length2 is ', Run_Length2 );
             {$EndIf}
              Non_Compressed_Run := Invalid_Format;
              Exit;
            End;
       { We're now going to read in the reported number of bytes and write them in the out buffer }
        While ( Run_Length > 0 ) and ( My_Result = 0 ) do
          Begin
           { Read the byte }
            My_Result := Source.Read_Byte( Hold );
           { Exit out of the loop if there's an error }
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Read_Byte error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Inflate.' + Title + ': Read_Byte error', My_Result );
                 {$EndIf}
                  Non_Compressed_Run := My_Result;
                  Exit;
                End;
           { Write the byte }
            My_Result := Destination.Write_Byte( Hold );
           { Decrement the counter }
            Dec( Run_Length );
          End;
       { Check for an error }
        If My_Result <> 0 { Most likely a file write error }
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Out of loop with error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Inflate.' + Title + ': Out of loop with error', My_Result );
             {$EndIf}
            End;
       { Set the error result }
        Non_Compressed_Run := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Build huffman tree.

    This routine builds the huffman tree
    from the supplied data structures.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Build_Huffman_Tree( Root: Huffman_Node_Pointer; RangeLength: LongInt; Var Ranges ): Integer_Type;
      Var
        Range: Huffman_Range_Array absolute Ranges;
        Tree: Tree_Node_Array_Pointer;
        BL_Count,
        Next_Code: LongInt_Array_Pointer;
        My_Index,
        Tree_Size,
        BL_Count_Size: LongWord;

     (* This sub-routine disposes of all the main-routine's data structures *)
      Procedure Dump_Memory;
        Const
          Title = 'Build_Huffman_Tree.Dump_Memory';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Tree <> Nil
            then
              Begin
                FreeMem_Lock( Tree, Tree_Size );
                Tree := Nil;
                Tree_Size := 0;
              End;
          If BL_Count <> Nil
            then
              Begin
                FreeMem_Lock( BL_Count, BL_Count_Size );
                BL_Count := Nil;
              End;
          If Next_Code <> Nil
            then
              Begin
                FreeMem_Lock( Next_Code, BL_Count_Size );
                Next_Code := Nil;
                BL_Count_Size := 0;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Build_Huffman_Tree';
      Var
        Node: Huffman_Node_Pointer;
        Bits,
        Code,
        Indexer,
        Adjustment,
        Active_Range,
        Max_Bit_Length: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Tree := Nil;
        BL_Count := Nil;
        Next_Code := Nil;
        Node := Nil;
       { Set default return code }
        Build_Huffman_Tree := 0;
        Code := 0;
       { Step1 - Figure out how long BL_Count, Next_Code, Tree, ... should be based on ranges provided }
       { Determine the maximum bit length }
        Max_Bit_Length := 0;
        For Indexer := 0 to Pred( RangeLength ) do
          If Range[ Indexer ].Bit_Length > Max_Bit_Length
            then
              Max_Bit_Length := Range[ Indexer ].Bit_Length;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- Max_Bit_Length is', Max_Bit_Length );
       {$EndIf}
       { Allocate spce for work areas }
        Bl_Count_Size := SizeOf( LongInt ) * Succ( Max_Bit_Length );
        GetMem_Lock( Bl_Count, BL_Count_Size );
        If Bl_Count = Nil
          then
            Begin
             {$IfDef Trace}
               TWriteLn( Trace_File, Title + ' exiting, out of memory' );
             {$EndIf}
              Build_Huffman_Tree := Out_Of_Memory;
              Dump_Memory;
              Exit;
            End;
        GetMem_Lock( Next_Code, BL_Count_Size );
        If Next_Code = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory' );
             {$EndIf}
              Build_Huffman_Tree := Out_Of_Memory;
              Dump_Memory;
              Exit;
            End;
        Tree_Size := SizeOf( Tree_Node ) * Succ( Range[ Pred( RangeLength ) ]._End );
        GetMem_Lock( Tree, Tree_Size );
        If Tree = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory' );
             {$EndIf}
              Build_Huffman_Tree := Out_Of_Memory;
              Dump_Memory;
              Exit;
            End;
       { Determine bit-length counts }
        FillChar( BL_Count^, BL_Count_Size, #0 );
        For Indexer := 0 to Pred( RangeLength ) do
          Begin
           { BL_Count^[ Range[ N ].Bit_Length ] += Range[ N ]._End - ( ( N > 0 ) ? Range[ N - 1 ]._End : -1 ) }
            If Indexer > 0
              then
                Adjustment := Range[ Pred( Indexer ) ]._End
              else
                Adjustment := -1;
            My_Index := Range[ Indexer ].Bit_Length;
            If My_Index > Max_Bit_Length
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, My_Index out of range!' );
                 {$EndIf}
                  Build_Huffman_Tree := Out_Of_Range;
                  Dump_Memory;
                  Exit;
                End;
            Inc( BL_Count^[ My_Index ], ( Range[ Indexer ]._End - Adjustment ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '---Step1 finished' );
       {$EndIf}
       { Step2 - Determine the first code of each bit length }
        FillChar( Next_Code^, BL_Count_Size, #0 );
        For Bits := 1 to Max_Bit_Length do
          Begin
            Code := ( Code + Bl_Count^[ Pred( Bits ) ] ) shl 1;
            If Bl_Count^[ Bits ] <> 0
              then
                Next_Code^[ Bits ] := Code;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '---Step2 finished' );
       {$EndIf}
       { Step3 - Build the code table }
        FillChar( Tree^, Tree_Size, #0 );
        Active_Range := 0;
        For Indexer := 0 to Range[ Pred( RangeLength ) ]._End do
          Begin
            If Indexer > Range[ Active_Range ]._End
              then
                Inc( Active_Range );
            If Range[ Active_Range ].Bit_Length <> 0
              then
                Begin
                  Tree^[ Indexer ].Len := Range[ Active_Range ].Bit_Length;
                  If Tree^[ Indexer ].Len <> 0
                    then
                      Begin
                        My_Index := Tree^[ Indexer ].Len;
                        If My_Index > Max_Bit_Length
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, My_Index out of range!' );
                             {$EndIf}
                              Build_Huffman_Tree := Out_Of_Range;
                              Dump_Memory;
                              Exit;
                            End;
                        Tree^[ Indexer ].Code := Next_Code^[ My_Index ];
                        Inc( Next_Code^[ My_Index ] );
                      End;
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '---Step3 finished' );
       {$EndIf}
       { Step4 - Build the tree }
        Root^.Code := -1;
        For Indexer := 0 to Range[ Pred( RangeLength ) ]._End do
          Begin
            Node := Root;
            If Tree^[ Indexer ].Len <> 0
              then
                Begin
                  Bits := Tree^[ Indexer ].Len;
                  While Bits <> 0 do
                    Begin
                      If ( Tree^[ Indexer ].Code and ( 1 shl Pred( Bits ) ) ) <> 0
                        then
                          Begin
                            If Node^.One = Nil
                              then
                                Begin
                                  Memory_Lock;
                                  New( Node^.One );
                                  Memory_Unlock;
                                  If Node^.One = Nil
                                    then
                                      Begin
                                       {$IfDef Trace}
                                        TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
                                       {$EndIf}
                                        Build_Huffman_Tree := Out_Of_Memory;
                                        Dump_Memory;
                                        Exit;
                                      End;
                                  FillChar( Node^.One^, SizeOf( Node^.One^ ), #0 );
                                  Node^.One^.Code := -1;
                                End;
                            Node := Node^.One;
                          End
                        else
                          Begin
                            If Node^.Zero = Nil
                              then
                                Begin
                                  Memory_Lock;
                                  New( Node^.Zero );
                                  Memory_Unlock;
                                  If Node^.Zero = Nil
                                    then
                                      Begin
                                       {$IfDef Trace}
                                        TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
                                       {$EndIf}
                                        Build_Huffman_Tree := Out_Of_Memory;
                                        Dump_Memory;
                                        Exit;
                                      End;
                                  FillChar( Node^.Zero^, SizeOf( Node^.Zero^ ), #0 );
                                  Node^.Zero^.Code := -1;
                                End;
                            Node := Node^.Zero;
                          End;
                      Dec( Bits );
                    End;
                  If Node^.Code <> -1
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' Invalid code error!' );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Severe_Error_Dialog( 'Inflate.' + Title + ': Invalid code error!', Out_Of_Range );
                       {$EndIf}
                        RunError( Out_Of_Range );
                      End;
                  Node^.Code := Indexer;
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title +  '---Step4 finished' );
       {$EndIf}
        Dump_Memory;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dump huffman tree.

    This procedure dumps the huffman
    tree using recursion.  Please note
    that the level parameter is only
    used for debugging purposes.

***************************************)

    Procedure Dump_Huffman_Tree( Root: Huffman_Node_Pointer; Level: Word );
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Dump_Huffman_Tree starting, Level:', Level );
       {$EndIf}
        If Root^.One <> Nil
          then
            Begin
              Dump_Huffman_Tree( Root^.One, Succ( Level ) );
              Memory_Lock;
              Dispose( Root^.One );
              Memory_Unlock;
              Root^.One := Nil;
            End;
        If Root^.Zero <> Nil
          then
            Begin
              Dump_Huffman_Tree( Root^.Zero, Succ( Level ) );
              Memory_Lock;
              Dispose( Root^.Zero );
              Memory_Unlock;
              Root^.Zero := Nil;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Dump_Huffman_Tree finished, Level:', Level );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Build fixed huffman tree.

    This function builds a fixed huffman
    tree so that the code can decode a
    fixed huffman run.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Build_Fixed_Huffman_Tree( Root: Huffman_Node_Pointer ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Build_Fixed_Huffman_Tree starting' );
       {$EndIf}
        Build_Fixed_Huffman_Tree := Build_Huffman_Tree( Root, 4, Range_Values );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Build_Fixed_Huffman_Tree finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read Huffman tree.

    This function attempts to read in
    the huffman tree from the input
    stream.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Read_Huffman_Tree( Var Source: Input_Stream_Type; Var Literals_Root, Distances_Root: Huffman_Node ): Integer_Type;
      Var
        Alphabet_Ranges: Huffman_Range_Array_Pointer;
        Alphabet: LongInt_Array_Pointer;
        Alphabet_Size,
        Alphabet_Ranges_Size: Word_Type;
        Code_Lengths_Root: Huffman_Node;

     (* This sub-procedure dumps the memory used by the function *)
      Procedure Dump_Memory;
        Const
          Title = 'Read_Huffman_Tree.Dump_Memory';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Alphabet <> Nil
            then
              Begin
                FreeMem_Lock( Alphabet, Alphabet_Size );
                Alphabet := Nil;
                Alphabet_Size := 0;
              End;
          If Alphabet_Ranges <> Nil
            then
              Begin
                FreeMem_Lock( Alphabet_Ranges, Alphabet_Ranges_Size );
                Alphabet_Ranges := Nil;
                Alphabet_Ranges_Size := 0;
              End;
          Dump_Huffman_Tree( @Code_Lengths_Root, 1 );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Read_Huffman_Tree';
      Var
        Code_Lengths_Node: Huffman_Node_Pointer;
        Look,
        HLit,
        HDist,
        HClen,
        Repeat_Length: LongInt;
        Code_Lengths: packed Array[ 0 .. 18 ] of LongInt;
        Code_Length_Ranges: Code_Length_Range_Array_Type;
        I,
        J,
        My_Result: Integer_Type;
        Offset: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_Huffman_Tree := 0;
       { Initialize variables }
        Alphabet := Nil;
        Alphabet_Size := 0;
        FillChar( Code_Lengths_Root, SizeOf( Code_Lengths_Root ), #0 );
        Alphabet_Ranges := Nil;
        Alphabet_Ranges_Size := 0;
       { Read the sizes }
        My_Result := Source.Read_Bits( HLit, 5 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits( HLit ) error', My_Result );
             {$EndIf}
              Read_Huffman_Tree := My_Result;
              Dump_Memory;
              Exit;
            End;
        My_Result := Source.Read_Bits( HDist, 5 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits( HDist ) error', My_Result );
             {$EndIf}
              Read_Huffman_Tree := My_Result;
              Dump_Memory;
              Exit;
            End;
        My_Result := Source.Read_Bits( HClen, 4 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits( HCLen ) error', My_Result );
             {$EndIf}
              Read_Huffman_Tree := My_Result;
              Dump_Memory;
              Exit;
            End;
       { Verify we won't exceed the CodeOrder array }
        If HClen > 15
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, HCLen out of range.' );
             {$EndIf}
              Read_Huffman_Tree := Out_Of_Range;
              Dump_Memory;
              Exit;
            End;
       { Initialize the structure }
        FillChar( Code_Lengths, SizeOf( Code_Lengths ), #0 );
       { Read in the lengths }
        For I := 0 to ( HClen + 3 ) do
          Begin
            Offset := Code_Length_Offsets[ I ];
            My_Result := Source.Read_Bits( Code_Lengths[ Offset ], 3 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                 {$EndIf}
                  Read_Huffman_Tree := My_Result;
                  Dump_Memory;
                  Exit;
                End;
          End;
       { Turn these into actionable ranges for the huffman tree routine }
        J := 0; { J becomes the length of the range array }
        For I := 0 to 18 do
          Begin
            If ( ( I > 0 ) and ( Code_Lengths[ I ] <> Code_Lengths[ Pred( I ) ] ) )
              then
                Inc( J );
            Code_Length_Ranges[ J ]._End := I;
            Code_Length_Ranges[ J ].Bit_Length := Code_Lengths[ I ];
          End;
        My_Result := Build_Huffman_Tree( @Code_Lengths_Root, Succ( J ), Code_Length_Ranges );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Build_Huffman_Tree error', My_Result );
             {$EndIf}
              Read_Huffman_Tree := My_Result;
              Dump_Memory;
              Exit;
            End;
       { Read the literal/length alphabet; this is encoded using the huffman tree from the previous step }
        I := 0;
        Alphabet_Size := ( Hlit + HDist + 258 ) * SizeOf( LongInt );
        GetMem_Lock( Alphabet, Alphabet_Size );
        If Alphabet = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Out Of Memory for Alphabet' );
             {$EndIf}
              Read_Huffman_Tree := Out_Of_Memory;
              Dump_Memory;
              Exit;
            End;
        Alphabet_Ranges_Size := ( HLit + HDist + 258 ) * SizeOf( Huffman_Range );
        GetMem_Lock( Alphabet_Ranges, Alphabet_Ranges_Size );
        If Alphabet_Ranges = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Out Of Memory for Alphabet_Ranges' );
             {$EndIf}
              Read_Huffman_Tree := Out_Of_Memory;
              Dump_Memory;
              Exit;
            End;
        Code_Lengths_Node := @Code_Lengths_Root;
        While I < ( HLit + HDist + 258 ) do
          Begin
            My_Result := Source.Read_Bits( Look, 1 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Read_Bits error', My_Result );
                 {$EndIf}
                  Read_Huffman_Tree := My_Result;
                  Dump_Memory;
                  Exit;
                End;
            If Look <> 0
              then
                Code_Lengths_Node := Code_Lengths_Node^.One
              else
                Code_Lengths_Node := Code_Lengths_Node^.Zero;
            If Code_Lengths_Node^.Code <> -1
              then
                Begin
                  If Code_Lengths_Node^.Code > 15
                    then
                      Begin
                        Repeat_Length := 0;
                        Case Code_Lengths_Node^.Code of
                          16:
                            Begin
                              My_Result := Source.Read_Bits( Repeat_Length, 2 );
                              Inc( Repeat_Length, 3 );
                            End;
                          17:
                            Begin
                              My_Result := Source.Read_Bits( Repeat_Length, 3 );
                              Inc( Repeat_Length, 3 );
                            End;
                          18:
                            Begin
                              My_Result := Source.Read_Bits( Repeat_Length, 7 );
                              Inc( Repeat_Length, 11 );
                            End;
                        End; {case}
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Read_Bits error', My_Result );
                             {$EndIf}
                              Read_Huffman_Tree := My_Result;
                              Dump_Memory;
                              Exit;
                            End;
                        While Repeat_Length <> 0 do
                          Begin
                            If Code_Lengths_Node^.Code = 16
                              then
                                Alphabet^[ I ] := Alphabet^[ Pred( I ) ]
                              else
                                Alphabet^[ I ] := 0;
                            Inc( I );
                            Dec( Repeat_Length );
                          End;
                      End
                    else
                      Begin
                        Alphabet^[ I ] := Code_Lengths_Node^.Code;
                        Inc( I );
                      End;
                  Code_Lengths_Node := @Code_Lengths_Root;
                End;
          End;
       { Okay, now the alphabet lengths have been read.  Turn these into a
         valid range declaration and build the final huffman code from it. }
        J := 0;
        I := 0;
        While I < ( HLit + 257 ) do
          Begin
            If ( I > 0 ) and ( Alphabet^[ I ] <> Alphabet^[ Pred( I ) ] )
              then
                Inc( J );
            Alphabet_Ranges^[ J ]._End := I;
            Alphabet_Ranges^[ J ].Bit_Length := Alphabet^[ I ];
            Inc( I );
          End;
        My_Result := Build_Huffman_Tree( @Literals_Root, Succ( J ), Alphabet_Ranges^ );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Build_Huffman_Tree error', My_Result );
             {$EndIf}
              Read_Huffman_Tree := My_Result;
              Dump_Memory;
              Exit;
            End;
        J := 0;
        I := HLit + 257;
        While I < ( HDist + HLit + 258 ) do
          Begin
            If ( ( I > ( 257 + HLit ) ) and ( Alphabet^[ I ] <> Alphabet^[ Pred( I ) ] ) )
              then
                Inc( J );
            Alphabet_Ranges^[ J ]._End := I - ( 257 + HLit );
            Alphabet_Ranges^[ J ].Bit_Length := Alphabet^[ I ];
            Inc( I );
          End;
        My_Result := Build_Huffman_Tree( @Distances_Root, Succ( J ), Alphabet_Ranges^ );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Build_Huffman_Tree error', My_Result );
             {$EndIf}
              Read_Huffman_Tree := My_Result;
            End;
        Dump_Memory;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Inflate Huffman Codes.

    This function attempts to read in
    the huffman codes from the input
    file an reassemble the original data
    stream.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Inflate_Huffman_Codes( Var Source: Input_Stream_Type; Var Destination: Output_Stream_Type;
                                    Literals_Root, Distances_Root: Huffman_Node_Pointer ): Integer_Type;
      Const
        Title = 'Inflate_Huffman_Codes';
      Var
        Node: Huffman_Node_Pointer;
        Look,
        Dist,
        Length,
        Extra_Bits,
        Extra_Dist: LongInt;
        My_Result: Integer_Type;
        Stop_Code: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Stop_Code := False;
        Node := Literals_Root;
        While not Stop_Code do
          Begin
            My_Result := Source.Read_Bits( Look, 1 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                 {$EndIf}
                  Inflate_Huffman_Codes := My_Result;
                  Exit;
                End;
            Case Look of
              0:
                Node := Node^.Zero;
              1:
                Node := Node^.One;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Look out of range' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Severe_Error_Dialog( 'Inflate.' + Title + ': Look out of range', Look );
                 {$EndIf}
                  RunError( Out_Of_Range );
                End;
            End; {case}
            If Node = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting: Something is wrong with the tree' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Severe_Error_Dialog( 'Inflate.' + Title + ': Invalid Tree', Invalid_Format );
                 {$EndIf}
                  RunError( Invalid_Pointer );
                End;
            If ( Node^.Code <> -1 )
              then
                Begin
                 { Found a leaf in the tree, decode a symbol }
                  If Node^.Code >= 286
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Code out of range', Node^.Code );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Severe_Error_Dialog( 'Inflate.' + Title + ': Code out of range!', Node^.Code );
                       {$EndIf}
                        RunError( Out_Of_Range );
                      End;
                 { Leaf node: output it }
                  If Node^.Code < 256
                    then
                      Begin
                        My_Result := Destination.Write_Byte( Node^.Code );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Write_Byte error', My_Result );
                             {$EndIf}
                              Inflate_Huffman_Codes := My_Result;
                              Exit;
                            End;
                      End;
                  If Node^.Code = 256
                    then
                      Stop_Code := True;
                  If Node^.Code > 256
                    then
                      Begin
                       { This is a back pointer to a position in the stream,
                         interpret the length here as specified in 3.2.5 }
                        If Node^.Code < 265
                          then
                            Length := Node^.Code - 254
                          else
                            Begin
                              If Node^.Code < 285
                                then
                                  Begin
                                    My_Result := Source.Read_Bits( Extra_Bits, ( Node^.Code - 261 ) shr 2 );
                                    If My_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                                         {$EndIf}
                                          Inflate_Huffman_Codes := My_Result;
                                          Exit;
                                        End;
                                    Length := Extra_Bits + Extra_Length_AddEnd[ Node^.Code - 265 ];
                                  end
                                else
                                  Length := 258;
                            End;
                       { Length is followed by the distance which is coded in 5 bits and may be followed by extra bits as
                         specified in 3.2.5 }
                        If Distances_Root = Nil
                          then
                            Begin
                             { Hard coded distances }
                              My_Result := Source.Read_Bits_Reverse( Dist, 5 );
                              If My_Result <> 0
                                then
                                  Begin
                                   {$IfDef Trace}
                                    TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                                   {$EndIf}
                                    Inflate_Huffman_Codes := My_Result;
                                    Exit;
                                  End;
                            End
                          else
                            Begin
                             { Dynamic distances }
                              Node := Distances_Root;
                              While Node^.Code = -1 do
                                Begin
                                  My_Result := Source.Read_Bits( Look, 1 );
                                  If My_Result <> 0
                                    then
                                      Begin
                                       {$IfDef Trace}
                                        TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                                       {$EndIf}
                                        Inflate_Huffman_Codes := My_Result;
                                        Exit;
                                      End;
                                  Case Look of
                                    1:
                                      Node := Node^.One;
                                    0:
                                      Node := Node^.Zero;
                                    else
                                      Begin
                                       {$IfDef Trace}
                                        TWriteLn( Trace_File, Title + ' exiting, Look(2) out or range!' );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Severe_Error_Dialog( 'Inflate.' + Title + ': Look(2) out of range!', Look );
                                       {$EndIf}
                                        RunError( Out_Of_Range );
                                      End;
                                  End; {case}
                                End;
                              Dist := Node^.Code;
                            End;
                        If Dist > 3
                          then
                            Begin
                              My_Result := Source.Read_Bits( Extra_Dist, ( Dist - 2 ) shr 1 );
                              If My_Result <> 0
                                then
                                  Begin
                                   {$IfDef Trace}
                                    TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                                   {$EndIf}
                                    Inflate_Huffman_Codes := My_Result;
                                    Exit;
                                  End;
                             { Enbed the logic in the table at the end of 3.2.5 }
                              Dist := Extra_Dist + Extra_Dist_AddEnd[ Dist - 4 ];
                            End;
                        My_Result := Destination.Back_Copy( Succ( Dist ), Length );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Back_Copy error', My_Result );
                             {$EndIf}
                              Inflate_Huffman_Codes := My_Result;
                              Exit;
                            End;
                      End;
                  Node := Literals_Root;
                End;
          End;
       { Set the return code }
        Inflate_Huffman_Codes := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' exiting' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dynamic Huffman run.

    This function takes care of a
    huffman run featuring a dynamic
    code.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Dynamic_Huffman_Run( Var Source: Input_Stream_Type; Var Destination: Output_Stream_Type ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Dynamic_Huffman_Run';
      Var
        Literals_Root,
        Distances_Root: Huffman_Node;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Dynamic_Huffman_Run := 0;
        FillChar( Literals_Root, SizeOf( Literals_Root ), #0 );
        FillChar( Distances_Root, SizeOf( Distances_Root ), #0 );
       { Read the huffman tree from the bit stream }
        My_Result := Read_Huffman_Tree( Source, Literals_Root, Distances_Root );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Huffman_Tree error', My_Result );
             {$EndIf}
              Dynamic_Huffman_Run := My_Result;
              Exit;
            End;
        My_Result := Inflate_Huffman_Codes( Source, Destination, @Literals_Root, @Distances_Root );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Inflate_Huffman_Tree error' , My_Result );
             {$EndIf}
              Dynamic_Huffman_Run := My_Result;
            End;
       { Don't forget to dispose of the Literals_Root & Distances_Root structures }
        Dump_Huffman_Tree( @Literals_Root, 1 );
        Dump_Huffman_Tree( @Distances_Root, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fixed Huffman run.

    This function takes care of a
    decoding a huffman run featuring a
    fixed code.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Fixed_Huffman_Run( Var Source: Input_Stream_Type; Var Destination: Output_Stream_Type ): Integer_Type;
      Const
        Title = 'Fixed_Huffman_Run';
      Var
        Literals_Root: Huffman_Node;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Fixed_Huffman_Run := 0;
        FillChar( Literals_Root, SizeOf( Literals_Root ), #0 );
       { Build the fixed huffman tree }
        My_Result := Build_Fixed_Huffman_Tree( @Literals_Root );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Build_Fixed_Huffman_Tree error' , My_Result );
             {$EndIf}
              Fixed_Huffman_Run := My_Result;
              Exit;
            End;
        My_Result := Inflate_Huffman_Codes( Source, Destination, @Literals_Root, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Inflate_Huffman_Tree error' , My_Result );
             {$EndIf}
              Fixed_Huffman_Run := My_Result;
            End;
       { Don't forget to dispose of the Literals_Root structures }
        Dump_Huffman_Tree( @Literals_Root, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Inflate level 1.

    This function reads in a block and
    attempts to decode it.  There are
    three types of blocks within the
    input format; Uncompressed, Fixed
    Huffman Codes and Dynamic Huffman
    Codes.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Inflate_Level1( Var Source: Input_Stream_Type; Var Destination: Output_Stream_Type;
                             Dictionary: LongInt ): Integer_Type;
      Const
        Title = 'Inflate_Level1';
      Var
        Last_Block,
        Block_Type: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Repeat
         { Read in the bits }
          My_Result := Source.Read_Bits( Last_Block, 1 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Read_Bits(Last_Block) error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'Inflate.' + Title + ': Read_Bits(Last_Block) error', My_Result );
               {$EndIf}
                Inflate_Level1 := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' --- Last_Block is', Last_Block );
         {$EndIf}
          My_Result := Source.Read_Bits( Block_Type, 2 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Read_Bits(Block_Type) error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'Inflate.' + Title + ': Read_Bits(Block_Type) error', My_Result );
               {$EndIf}
                Inflate_Level1 := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + '--- Block_Type is', Block_Type );
         {$EndIf}
          Case Block_Type of
            No_Compression:
              Begin
                My_Result := Source.Dump_Remaining_Bits;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Dump_Remaining_Bits error', My_Result );
                     {$EndIF}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Inflate.' + Title + ': Dump_Remaining_Bits error', My_Result );
                     {$EndIf}
                      Inflate_Level1 := My_Result;
                      Exit;
                    End;
                My_Result := Non_Compressed_Run( Source, Destination );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Non_Compressed_Run error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Inflate.' + Title + ': Non_Compressed_Run error', My_Result );
                     {$EndIf}
                      Inflate_Level1 := My_Result;
                      Exit;
                    End;
              End;
            Fixed_Huffman_Codes:
              Begin
                My_Result := Fixed_Huffman_Run( Source, Destination );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Fixed_Compressed_Run error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Inflate.' + Title + ': Fixed_Compressed_Run error', My_Result );
                     {$EndIf}
                      Inflate_Level1 := My_Result;
                      Exit;
                    End;
              End;
            Dynamic_Huffman_Codes:
              Begin
                My_Result := Dynamic_Huffman_Run( Source, Destination );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Dynamic_Compressed_Run error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Inflate.' + Title + ': Dynamic_Compressed_Run error', My_Result );
                     {$EndIf}
                      Inflate_Level1 := My_Result;
                      Exit;
                    End;
              End;
            Is_Reserved:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Block_Type is Reserved' );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'Inflate.' + Title + ': Block_Type = Reserved error', Decode_Error );
               {$EndIf}
                Inflate_Level1 := Decode_Error;
                Exit;
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Block_Type is out of range' );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'Inflate.' + Title + ': Block_Type out of range', Out_Of_Range );
               {$EndIf}
                Inflate_Level1 := Out_Of_Range;
                Exit;
              End;
          End; {Case Block_Type}
        Until ( Last_Block <> 0 ) or ( My_Result <> 0 );
       { Set the return code }
        Inflate_Level1 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  File inflate.

    As previously defined.

***************************************)

    Function File_Inflate( Var Source, Destination: File ): Integer_Type;
      Const
        Title = 'File_Inflate';
      Var
        CheckSum,
        Dictionary,
        Window_Size: LongInt;
        File_CheckSum: LongWord;
        My_Result: Integer_Type;
        Input_Stream: Input_Stream_Type;
        Output_Stream: Output_Stream_Type;
        Flags,
        FDict,
        FCheck,
        FLevel,
        Compression_Info,
        Compression_Method,
        Compression_Method_Flag: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the source }
        Input_Stream.Start_Up( Source, True, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Input_Stream.Start_Up error:', My_Result );
             {$EndIf}
              File_Inflate := My_Result;
              Exit;
            End;
       { Set up the destination }
        Output_Stream.Start_Up( Destination, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Output_Stream.Start_Up error:', My_Result );
             {$EndIf}
              File_Inflate := My_Result;
              Input_Stream.Finish_Up;
              Exit;
            End;
       { Read the ZLib header }
        My_Result := Input_Stream.Read_Byte( Compression_Method_Flag );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte(1) error', My_Result );
             {$EndIf}
              File_Inflate := My_Result;
              Input_Stream.Finish_Up;
              Output_Stream.Finish_Up;
              Exit;
            End;
       { Read in the flags }
        My_Result := Input_Stream.Read_Byte( Flags );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte(2) error', My_Result );
             {$EndIf}
              File_Inflate := My_Result;
              Input_Stream.Finish_Up;
              Output_Stream.Finish_Up;
              Exit;
            End;
       { Check for compliance }
        If ( ( ( Compression_Method_Flag shl 8 ) or Flags ) mod 31 ) <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Header is corrupted' );
             {$EndIf}
              File_Inflate := Invalid_Format;
              Input_Stream.Finish_Up;
              Output_Stream.Finish_Up;
              Exit;
            End;
       { Seperate the header info }
        Compression_Method := Compression_Method_Flag and $F;
        Compression_Info := Compression_Method_Flag shr 4;
        Case Compression_Method of
          8: {Deflate compression}
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '--- Compression_Method is 8: Deflate' );
             {$EndIf}
              Case Compression_Info of
                0 .. 7:
                  Begin
                   { Calculate the window size }
                    Window_Size := 1 shl ( Compression_Info + 8 );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Window size is', Window_Size );
                   {$EndIf}
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Compression_Info is out of range' );
                   {$EndIf}
                    File_Inflate := Out_Of_Range;
                    Output_Stream.Finish_Up;
                    Input_Stream.Finish_Up;
                    Exit;
                  End;
              End; {case}
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Unknown compression method:', Compression_Method );
             {$EndIf}
              File_Inflate := Out_Of_Range;
              Output_Stream.Finish_Up;
              Input_Stream.Finish_Up;
              Exit;
            End;
        End; {casE}
       { Decode the flags }
        FCheck := Flags and $1F;
        FDict := ( Flags shr 5 ) and 1;
        FLevel := ( Flags shr 6 ) and 3;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- FCheck is', FCheck );
        TWriteLnInt( Trace_File, Title + '--- FDict is', FDict );
        TWriteLnInt( Trace_File, Title + '--- FLevel is', FLevel );
       {$EndIf}
        If FDict <> 0
          then
            Begin
             { Read in the dictionary }
              My_Result := Input_Stream.Read_LongInt( Dictionary );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Read_LongInt error', My_Result );
                   {$EndIf}
                    File_Inflate := My_Result;
                    Output_Stream.Finish_Up;
                    Input_Stream.Finish_Up;
                    Exit;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + '--- Dictionary value is', Dictionary );
             {$EndIf}
            End;
        My_Result := Inflate_Level1( Input_Stream, Output_Stream, Dictionary );
        If My_Result = 0
          then
            Begin
             { Realign the data on the boundary }
              My_Result := Input_Stream.Dump_Remaining_Bits;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Dump_Remaining_Bits error', My_Result );
                   {$EndIf}
                    File_Inflate := My_Result;
                    Output_Stream.Finish_Up;
                    Input_Stream.Finish_Up;
                    Exit;
                  End;
             { Since this is near the end of file, we can get a Disk read error }
              My_Result := Input_Stream.Read_LongInt( CheckSum );
              Case My_Result of
                0,
                Disk_Read_Error:
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Final CheckSum is', CheckSum );
                   {$EndIf}
                   {$IfDef Verify}
                    File_CheckSum := 1;
                    My_Result := Output_Stream.Adler32( File_CheckSum );
                    If My_Result = 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + '--- Output_Stream CheckSum is', File_CheckSum );
                         {$EndIf}
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_file, Title + ': Adler32 error', My_Result );
                         {$EndIf}
                        End;
                    If LongInt( File_CheckSum ) = LongInt( CheckSum )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Equal checksums!' );
                         {$EndIf}
                          My_Result := 0;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Checksums are unequal!' );
                         {$EndIf}
                          My_Result := CRC_Check_Error;
                        End;
                   {$Else}
                    My_Result := 0;
                   {$EndIf} {Verify}
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Read_LongInt error', My_Result );
                   {$EndIf}
                    File_Inflate := My_Result;
                    Output_Stream.Finish_Up;
                    Input_Stream.Finish_Up;
                    Exit;
                  End;
              End; {Case}
            End;
       { Set the return code }
        File_Inflate := My_Result;
       { Clean up }
        Output_Stream.Finish_Up;
        Input_Stream.Finish_Up;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'Inflate.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Inflate initialized' );
   {$EndIf}
  End.



