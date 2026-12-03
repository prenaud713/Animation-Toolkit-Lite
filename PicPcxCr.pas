(*****************************************************************************

  Picture PCX Core
    Unit version 2.00

  This unit contains PCX image reading and writing procedures and structures.

  Features:
    - code recovers from almost every error circumstance.

  Limitations:
    - Van use a lot of heap and stack space.

  Versions
    1.00 - derived from the PcRdPcx8, PcRdPcxT, PcWtPcx8 and PcWtPcxT units.
    2.00 - Updated code to consolidate units.

  Authors:
    Paul Renaud - 2015-2022, 1996-1999, 2001-2003.

  Dedication:
    To my cousin Anthony.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit PicPcxCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal }
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      PicRdCrC,
      MiscBase;

    Const
     { This value represents the cutoff value necessary to consider the pixel transparent }
      Alpha_Cutoff = 100;

    Type
     { This defines the header used in PCX image files - DO NOT CHANGE! }
      PCX_Header = packed Record
                     Signature, { $10 }
                     Version,   { 0, 2, 3, 5 }
                     Encoding,  { 1 }
                     Bits_Per_Pixel: Byte;
                     X_Minimum,
                     Y_Minimum,
                     X_Maximum,
                     Y_Maximum,
                     Horizontal_Resolution,
                     Vertical_Resolution: Word{Regular_Integer};
                     EGA_Palette: packed Array[ 1 .. 16, 1 .. 3 ] of Byte;
                     Reserved,
                     Color_Planes: Byte;
                     Bytes_Per_Line,
                     Palette_Type,
                     Horizontal_Screen_Size,
                     Vertical_Screen_Size: Word;
                     Filler: packed Array[ 1 .. 54 ] of Byte;
                   End;

   { This defines the PCX decoder object }
    PCX_Decoder_Type = Object( Decoder_Base_Type )
                         Width,
                         Height: Word;
                         Header: PCX_Header;
                         Total_Bits_Per_Pixel: Byte;
                         Procedure SetUp;
                         Function  Read_Header( Var Infile: File ): Integer_Type;
                         Function  Decode_PCX_Read( Var Infile: File; Var Buffer; Bytes_Per_Line: Word ): Integer_Type;
                         Function  Read_1_PCX( Var Infile: File; Var Progress: Word ): Integer_Type;
                         Function  Read_2_PCX( Var Infile: File; Var Progress: Word ): Integer_Type;
                         Function  Read_4_PCX( Var Infile: File; Var Progress: Word ): Integer_Type;
                        { These methods must be overriden }
                         Procedure Add_New_Line_To_Image( Var Data: Memory_Byte_Type; YCount: LongInt ); virtual;
                       End;

(***************************************

  Function:  Encode PCX write.

    This function writes out the data to
    the PCX image file in the encoded
    format.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Encode_PCX_Write( Var Outfile: File; Var Buffer; Bytes_Per_Line: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debuggging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock,
      Prgrss;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { Defines a pointer }
      Memory_Pointer = ^Memory_Byte_Type;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  PCX Decoder Type - Setup.

    This method sets up the object for
    use.  It should be used in the
    constructor for setting up the
    variables.

***************************************)

    Procedure PCX_Decoder_Type.SetUp;
      Const
        Title = 'PCX_Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Width := 0;
        Height := 0;
        FillChar( Header, SizeOf( Header ), #0 );
        Total_Bits_Per_Pixel := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PCX Decoder Type - Read 1 PCX.

    This function reads in a single bit per plane
    PCX image from the file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PCX_Decoder_Type.Read_1_PCX( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'PCX_Decoder_Type.Read_1_PCX';
      Var
        Hold: Pointer;
        Read_Buffer,
        Decompressed_Buffer: Memory_Pointer;
        YCount: LongInt;
        My_Result: Integer_Type;
        Read_Size,
        Total_Pixels,
        Decompressed_Size: Word_Type;
        Progress_Adjustment: Word;
        Plane_Count: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Total_Pixels := Header.Bytes_Per_Line * Header.Color_Planes;
        Read_Size := Total_Pixels + 256;
       { Attempt to allocate the read buffer }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check the allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_1_PCX := Out_Of_Memory;
              Exit;
            End;
       { Determine buffer size }
        Decompressed_Size := Read_Size * 8;
       { Attempt to allocate work buffer }
        If Decompressed_Size <= BlockAvail
          then
            GetMem_Lock( Decompressed_Buffer, Decompressed_Size )
          else
            Decompressed_Buffer := Nil;
       { Decode the image }
        If Decompressed_Buffer = Nil
          then
            My_Result := Out_Of_Memory
          else
            Begin
             { Prepare for loop }
              YCount := 1;
             { Determine adjustment amount }
              Progress_Adjustment := $FFFF div Height;
              Repeat
               { Decode a line of data }
                My_Result := Decode_PCX_Read( Infile, Read_Buffer^, Total_Pixels );
                If My_Result = 0
                  then
                    Begin
                     { Decompress first plane of bits }
                      Decompress_1_Bits( Read_Buffer^, Decompressed_Buffer^, Header.Bytes_Per_Line );
                     { Add multiple planes if using them }
                      For Plane_Count := 1 to Pred( Header.Color_Planes ) do
                        Begin
                          Hold := Addr( Read_Buffer^[ Succ( Plane_Count * Header.Bytes_Per_Line ) ] );
                          Decompress_1_Bit_Add( Hold^, Decompressed_Buffer^, Header.Bytes_Per_Line );
                        End;
                     { Add the line to the image }
                      Add_New_Line_To_Image( Decompressed_Buffer^, YCount );
                    End;
               { Update the progress indicator }
                Update_Progress( Progress, Progress_Adjustment );
               { Set up for the next line }
                Inc( YCount );
              Until ( YCount > Height ) or ( My_Result <> 0 );
             { Dispose of work buffer }
              FreeMem_Lock( Decompressed_Buffer, Decompressed_Size );
            End;
       { Dispose of the buffer }
        FreeMem_Lock( Read_Buffer, Read_Size );
       { Set the return code }
        Read_1_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PCX Decoder Type - Read 2 PCX.

    This function reads in a double bit per pixel
    PCX image from the file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PCX_Decoder_Type.Read_2_PCX( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'PCX_Decoder_Type.Read_2_PCX';
      Var
        Hold: Pointer;
        Read_Buffer,
        Decompressed_Buffer: Memory_Pointer;
        YCount: LongInt;
        My_Result: Integer_Type;
        Read_Size,
        Total_Pixels,
        Decompressed_Size: Word_Type;
        Progress_Adjustment: Word;
        Plane_Count: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Total_Pixels := Header.Bytes_Per_Line * Header.Color_Planes;
        Read_Size := Total_Pixels + 256;
       { Attempt to allocate read buffer }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check the allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_2_PCX := Out_Of_Memory;
              Exit;
            End;
       { Determine buffer size }
        Decompressed_Size := Read_Size * 4;
       { Attempt to allocate work buffer }
        If Decompressed_Size <= BlockAvail
          then
            GetMem_Lock( Decompressed_Buffer, Decompressed_Size )
          else
            Decompressed_Buffer := Nil;
       { Decode the image }
        If Decompressed_Buffer = Nil
          then
            My_Result := Out_Of_Memory
          else
            Begin
             { Set up for the loop }
              YCount := 1;
             { Determine adjustment abount }
              Progress_Adjustment := $FFFF div Height;
             { For each row do... }
              Repeat
               { Decode a line of data }
                My_Result := Decode_PCX_Read( Infile, Read_Buffer^, Total_Pixels );
                If My_Result = 0
                  then
                    Begin
                     { Decompress first plane of bits }
                      Decompress_2_Bits( Read_Buffer^, Decompressed_Buffer^, Header.Bytes_Per_Line );
                     { If multiple planes add the bits }
                      For Plane_Count := 1 to Pred( Header.Color_Planes ) do
                        Begin
                          Hold := Addr( Read_Buffer^[ Succ( Plane_Count * Header.Bytes_Per_Line ) ] );
                          Decompress_2_Bit_Add( Hold^, Decompressed_Buffer^, Header.Bytes_Per_Line );
                        End;
                     { Add line to the image }
                      Add_New_Line_To_Image( Decompressed_Buffer^, YCount );
                    End;
               { Update the progress indicator }
                Update_Progress( Progress, Progress_Adjustment );
               { Set up for next row }
                Inc( YCount );
              Until ( YCount > Height ) or ( My_Result <> 0 );
             { Dispose of work buffer }
              FreeMem_Lock( Decompressed_Buffer, Decompressed_Size );
            End;
       { Dispose of the buffer }
        FreeMem_Lock( Read_Buffer, Read_Size );
       { Set the return code }
        Read_2_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PCX Decoder Type - Read 4 PCX.

    This function reads in a 4 bit per pixel PCX
    image from the file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PCX_Decoder_Type.Read_4_PCX( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'PCX_Decoder_Type.Read_4_PCX';
      Var
        Hold: Pointer;
        Read_Buffer,
        Decompressed_Buffer: Memory_Pointer;
        YCount: LongInt;
        My_Result: Integer_Type;
        Read_Size,
        Total_Pixels,
        Decompressed_Size: Word_Type;
        Progress_Adjustment: Word;
        Plane_Count: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Total_Pixels := Header.Bytes_Per_Line * Header.Color_Planes;
        Read_Size := Total_Pixels + 256;
       { Attempt buffer allocation }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check Allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_4_PCX := Out_Of_Memory;
              Exit;
            End;
       { Determine buffer size }
        Decompressed_Size := Read_Size * 2;
       { Allocate work buffer }
        If Decompressed_Size <= BlockAvail
          then
            GetMem_Lock( Decompressed_Buffer, Decompressed_Size )
          else
            Decompressed_Buffer := Nil;
       { Check allocation }
        If Decompressed_Buffer = Nil
          then
            My_Result := Out_Of_Memory
          else
            Begin
             { Set up for the loop }
              YCount := 1;
              Progress_Adjustment := $FFFF div Height;
             { For each row of the image }
              Repeat
               { Decode the line of data }
                My_Result := Decode_PCX_Read( Infile, Read_Buffer^, Total_Pixels );
                If My_Result = 0
                  then
                    Begin
                     { Decompress first plane of bits }
                      Decompress_4_Bits( Read_Buffer^, Decompressed_Buffer^, Header.Bytes_Per_Line );
                     { If more than one plane, decode additional }
                      For Plane_Count := 1 to Pred( Header.Color_Planes ) do
                        Begin
                          Hold := Addr( Read_Buffer^[ Succ( Plane_Count * Header.Bytes_Per_Line ) ] );
                          Decompress_4_Bit_Add( Hold^, Decompressed_Buffer^, Header.Bytes_Per_Line );
                        End;
                     { Put data in the image }
                      Add_New_Line_To_Image( Decompressed_Buffer^, YCount );
                    End;
               { Update the progress }
                Update_Progress( Progress, Progress_Adjustment );
               { Set up for next line }
                Inc( YCount );
              Until ( YCount > Height ) or ( My_Result <> 0 );
             { Dispose of work buffer }
              FreeMem_Lock( Decompressed_Buffer, Decompressed_Size );
            End;
       { Dispose of read buffer }
        FreeMem_Lock( Read_Buffer, Read_Size );
       { Set the return code }
        Read_4_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PCX Decoder Type - Decode PCX read.

    This function reads in the decoded data from
    a PCX image file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PCX_Decoder_Type.Decode_PCX_Read( Var Infile: File; Var Buffer; Bytes_Per_Line: Word ): Integer_Type;
      Const
        Title = 'PCX_Decoder_Type.Decode_PCX_Read';
      Var
        Data: Memory_Byte_Type absolute Buffer;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Code,
        Amount: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 1;
       { Repeat until we hit the buffer limit }
        Repeat
         { Read in the code }
          My_Result := File_Read( Infile, Code, 1 );
         { Check for an error }
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
               {$EndIf}
                Decode_PCX_Read := My_Result;
                Exit;
              End;
         { Check the code }
          If ( Code and $C0 ) = $C0
            then
              Begin
               { Read in the byte run }
                Amount := Code and $3F;
                My_Result := File_Read( Infile, Code, 1 );
                If My_Result = 0
                  then
                    Begin
                      FillChar( Data[ Indexer ], Amount, Code );
                      Inc( Indexer, Amount );
                    End;
              End
            else
              Begin
               { Put the code in the run }
                Data[ Indexer ] := Code;
                Inc( Indexer );
              End;
        Until ( Indexer > Bytes_Per_Line ) or ( My_Result <> 0 );
       { Set the return code }
        Decode_PCX_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PCX Decoder Type - Add new line to image.

    This method must be overridden.

*************************************************)

    Procedure PCX_Decoder_Type.Add_New_Line_To_Image( Var Data: Memory_Byte_Type; YCount: LongInt );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PCX_Decoder_Type.Add_New_Line_To_Image called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PCX Decoder Type - Read Header.

    This method is responsible for reading in the
    image header and checking to be sure that it's
    a valid PCX type image file.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function PCX_Decoder_Type.Read_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'PCX_Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the header }
        My_Result := File_Read( Infile, Header, SizeOf( Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Header := My_Result;
              Exit;
            End;
       { Check the header }
        With Header do
          If ( Signature = 10 ) and ( Version in [ 0, 2, 3, 4, 5 ] ) and ( Encoding = 1 )
            then
              Begin
               { Get information from header }
                Width := Succ( X_Maximum - X_Minimum );
                Height := Succ( Y_Maximum - Y_Minimum );
                Total_Bits_Per_Pixel := Bits_Per_Pixel * Color_Planes;
              End
            else
              My_Result := Invalid_Format;
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Encode PCX write.

    As previously defined.

***************************************)

    Function Encode_PCX_Write( Var Outfile: File; Var Buffer; Bytes_Per_Line: Word ): Integer_Type;
      Const
        Title = 'Encode_PCX_Write';
      Var
        Data: Memory_Byte_Type absolute Buffer;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Code,
        Repeat_Count: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize values for the loop }
        Indexer := 1;
        My_Result := 0;
        Repeat
         { Check for two successive identical values }
          If Data[ Indexer ] = Data[ Succ( Indexer ) ]
            then
              Begin
               { Determine length of the run }
                Repeat_Count := 1;
                Repeat
                  Inc( Indexer );
                  Inc( Repeat_Count );
                Until ( Indexer >= Bytes_Per_Line ) or
                      ( Data[ Indexer ] <> Data[ Succ( Indexer ) ] ) or ( Repeat_Count > 62 );
                Code := Repeat_Count or $C0;
               { Write out the data }
                My_Result := File_Write( Outfile, Code, 1 );
                If My_Result = 0
                  then
                    My_Result := File_Write( Outfile, Data[ Indexer ], 1 );
              End
            else
              If ( Data[ Indexer ] and $C0 ) = $C0
                then
                  Begin
                   { Copy the data to the file }
                    Code := $C1;
                    My_Result := File_Write( Outfile, Code, 1 );
                    If My_Result = 0
                      then
                        My_Result := File_Write( Outfile, Data[ Indexer ], 1 );
                  End
                else
                  My_Result := File_Write( Outfile, Data[ Indexer ], 1 );
          Inc( Indexer );
        Until ( Indexer > Bytes_Per_Line ) or ( My_Result <> 0 );
       { Set the return code }
        Encode_PCX_Write := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the structure sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicPcxCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicPcxCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( PCX_Header ) <> 128
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PCX_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'PCX_Header size error', SizeOf( PCX_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPcxCr: PCX_Header is invalid size!', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicPcxCr started' );
   {$EndIf}
  End.



