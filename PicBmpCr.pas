(*****************************************************************************

  Picture BitMap Core
    Unit version 2.03

  This unit contains the Bitmap image reading and decoding object that's
  shared with the the bitmap reading units.

  Features:
    - provides routines needed to read images in BMP and DIB formats.
    - Complete code recovers from almost every error circumstance.
    - Includes my own version of RLE8 compression code.

  Limitations:
    - Currently I haven't found any complete information on the RLE4 &
      RLE8 decompression delta instructions should operate in the event
      of invalid input.  Nor what should happen should the codes extend
      beyond the end of the line.

  Notes:
    -  RLE4 & RLE8 work against themselves with the addition of a bloat
       byte that must be added to pad the output to even word boundaries,
       What was Micro$oft thinking?  or maybe just being stupid.

  Versions
    1.00 - Original version derived from PcRdBmp8 and PcRdBmpT units.
    1.01 - Updated code for tracing.
    1.10 - Updated decompression code due to documentation errors.
    2.00 - Revamped unit into object structure and additional upgrades to
           support compression formats.
    2.01 - Updated code to reduce code size.
    2.02 - Minor changes.
    2.03 - Minor alteration to increase speed.

  Authors:
    Paul Renaud - 2026, 2015-2023, 2001-2003, 1996-1999.

  Dedication:
    To my cousin Crissy.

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
    Linux Arm(32/64), Intel(32/64),
    MDOS, MS-DOS, PC-DOS
    Windows(32/64).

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

Unit PicBmpCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Type
     { Defines the color mapping structure }
      Color_Mapping_Type = packed Record
                             Blue,
                             Green,
                             Red: Byte;
                           End;

     { Defines the color data structure used by OS/2 BMP files }
      OS2_Color_Data_Type = Color_Mapping_Type;

     { Defines the color data structure used by MS-Windows BMP files }
      Windows_Color_Data_Type = packed Record
                                  Blue,
                                  Green,
                                  Red,
                                  Bloat: Byte;
                                End;

     { Defines the common bitmap header structure used by BMP files }
      BMP_Header = packed Record
                     Signature: Word;
                     File_Size: LongInt;
                     Reserved: packed Array[ 1 .. 2 ] of Word;
                     Header_Size,
                     Information_Size: LongInt;
                   End;

     { Defines the bitmap header structure used by OS/2 BMP files }
      OS2_BMP_Header = packed Record
                         Width,
                         Height,
                         BitPlanes,
                         Bits: Word;
                       End;

     { Defines the bitmap header structure used by MS-Windows BMP files }
      Windows_BMP_Header = packed Record
                             Width,
                             Height: LongInt;
                             Bit_Planes,       { always 1? }
                             Bits: Word;       { 1, 4, 8, 16, 24, 32 }
                             Compression,      { 0=none, 1=rle8, 2=rle4, 3=bitfields }
                             Image_Size,
                             X_Pels_Per_Meter,
                             Y_Pels_Per_Meter,
                             Colors_Used,
                             Important_Colors: LongInt;
                           End;

     { This object defines the base BMP decryptor object }
      BMP_Decryptor_Type = Object( Decoder_Base_Type )
                             Number_Of_Colors: LongInt;
                             Image_Width,
                             Image_Height: Word;
                             Encoding_Style: Encoding_Type;
                             Color_Map: Color_Map_Type;
                            { Note: All constructors should call SetUP }
                             Function  SetUp( Var Infile: File ): Integer_Type;
                             Function  Decode_BMP_File( Var Progress: Word ): Integer_Type;
                            { These methods must be overridden }
                             Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                             Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                            { These methods may be overridden by descendent objects to improve performance }
                             Function  Do_Colors: Integer_Type; virtual;
                             Procedure Convert_Row( Var Data; Do_Row: Integer_Type ); virtual;
                             Procedure Write_Pixel_Byte( X, Y: LongInt; Index_Number: Byte ); virtual;
                            private
                             File_Pointer: ^File;
                             Row,
                             Column: LongInt;
                             Bits: Word;
                             Compression: Byte;
                             Function  Read_OS2_BMP( Var Progress: Word ): Integer_type;
                             Function  Read_OS2_BMP_Color_Map( Var Progress: Word ): Integer_Type;
                             Function  Read_Windows_BMP( Var Progress: Word ): Integer_Type;
                             Function  Read_Windows_BMP_Color_Map( Var Progress: Word ): Integer_Type;
                             Function  Read_2_BMP( Var Progress: Word ): Integer_Type;
                             Function  Read_24_BMP( Var Progress: Word ): Integer_Type;
                             Function  Read_4_BMP( Var Progress: Word ): Integer_Type;
                             Function  Read_8_BMP( Var Progress: Word ): Integer_Type;
                           End;

(***************************************

  Function:  Compress RLE8.

    This function takes a line of 8 bit
    indexes and compresses it using the
    RLE8 format as it writes it to the
    file.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Compress_RLE8( Var Outfile: File; Var Buffer; Bytes_Per_Line: Word; Last_Row: Boolean ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      MemLock,
     {$IfDef Trace}
      StrngUtl,
      Trace,
     {$EndIf}
      Prgrss;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
     {$J+}          { Make constants writeable }
    {$EndIf}

    Const
     { These must be set for the computer's architecture }
     {$IfDef Little_Endian}
      NeedSwap = False;
     {$Else}
      NeedSwap = True;
     {$EndIf}

     { These define compression types }
      NoCompression = 0;
      RLE8Compression = 1;
      RLE4Compression = 2;
      BitFldCompression = 3;

     { These define flags }
      End_Of_Line = 0;
      End_Of_Bitmap = 1;
      Delta = 2;

    Type
     { Defines the color array structure }
      Color_Array_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Color_Mapping_Type ) ) ] of Color_Mapping_Type;

      Array2 = packed Array[ 1 .. 2 ] of Byte;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Bmp decryptor type - Setup.

    This function sets up the internal
    object for decryption of an image
    file.  It is designed to be called
    by the constructor.  It will return
    zero if successful, otherwise an
    error code.

***************************************)

    Function BMP_Decryptor_Type.SetUp( Var Infile: File ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        File_Pointer := @Infile;
        Bits := 0;
        Compression := 0;
        Number_Of_Colors := 0;
        Image_Width := 0;
        Image_Height := 0;
        Encoding_Style := Unknown;
       { Set return code }
        SetUp := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  BMP Decryptor type - Read OS/2 Bitmap color map.

    This function reads the color palette from the BMP
    infile and converts the information to the cooresponding
    colors in the color array.  It returns zero if success-
    ful, otherwise an error code.

***********************************************************)

    Function BMP_Decryptor_Type.Read_OS2_BMP_Color_Map( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_OS2_BMP_Color_Map';
      Var
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Progress_Adjustment: Word;
        Color_Data: OS2_Color_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Indexer := 0;
        Progress_Adjustment := $7FF div Number_Of_Colors;
        Repeat
         { Read the color }
          My_Result := File_Read( File_Pointer^, Color_Data, SizeOf( Color_Data ) );
         { Remap the color }
          With Color_Map[ Indexer ] do
            Begin
              Red := Color_Data.Red;
              Blue := Color_Data.Blue;
              Green := Color_Data.Green;
            End;
         { Update the progress }
          Update_Progress( Progress, Progress_Adjustment );
          Inc( Indexer );
        Until ( My_Result <> 0 ) or ( Indexer >= Number_Of_Colors );
       { Convert the colors if using faster method }
        If My_Result = 0
          then
            My_Result := Do_Colors;
       { Set the return code }
        Read_OS2_BMP_Color_Map := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  BMP Decryptor Type - Read windows Bitmap color map.

    This procedure read the color palette from the BMP
    infile and converts the information to the cooresponding
    colors in the color array.  It returns zero if success-
    ful, otherwise an error code.

***********************************************************)

    Function BMP_Decryptor_Type.Read_Windows_BMP_Color_Map( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_Windows_BMP_Color_Map';
      Var
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Progress_Adjustment: Word;
        Color_Data: Windows_Color_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Indexer := 0;
        Progress_Adjustment := $7FF div Number_Of_Colors;
        Repeat
         { Read in the color }
          My_Result := File_Read( File_Pointer^, Color_Data, SizeOf( Color_Data ) );
         { Remap the color }
          With Color_Map[ Indexer ] do
            Begin
              Red := Color_Data.Red;
              Blue := Color_Data.Blue;
              Green := Color_Data.Green;
            End;
         { Update the progress }
          Update_Progress( Progress, Progress_Adjustment );
          Inc( Indexer );
        Until ( My_Result <> 0 ) or ( Indexer >= Number_Of_Colors );
       { Convert the colors if using faster method }
        If My_Result = 0
          then
            My_Result := Do_Colors;
       { Set the return code }
        Read_Windows_BMP_Color_Map := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  BMP decryptor type - Read OS/2 Bitmap.

    This function attempts to read in an OS/2 type
    bitmap file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function BMP_Decryptor_Type.Read_OS2_BMP( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_OS2_BMP';
      Var
        My_Result: Integer_Type;
        Header: OS2_BMP_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the header }
        My_Result := File_Read( File_Pointer^, Header, SizeOf( Header ) );
       { adjust element }
        SwapWord( Header.Bits, NeedSwap );
       { Check for supported type }
        If My_Result = 0
          then
            If not ( Header.Bits in [ 1, 4, 8, 24 ] )
              then
                My_Result := Unsupported_Format;
        If My_Result = 0
          then
            Begin
             { Adjust information if needed }
              SwapWord( Header.Width, NeedSwap );
              SwapWord( Header.Height, NeedSwap );
              SwapWord( Header.BitPlanes, NeedSwap );
             { Gather information from the header }
              Number_Of_Colors := 1 shl Header.Bits;
              Image_Width := Header.Width;
              Image_Height := Header.Height;
              Bits := Header.Bits;
              Compression := 0;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' --- Image_Width is', Image_Width );
              TWriteLnInt( Trace_File, Title + ' --- Image_Height is', Image_Height );
              TWriteLnInt( Trace_FIle, Title + ' --- Bits is', Bits );
              TWriteLnInt( Trace_File, Title + ' --- Number_Of_Colors is', Number_Of_Colors );
             {$EndIf}
             { Allocate the image buffer }
              My_Result := Allocate_Image( Image_Width, Image_Height );
            End;
       { If used, get the color map }
        If ( My_Result = 0 ) and ( Bits in [ 1, 4, 8 ] )
          then
            My_Result := Read_OS2_BMP_Color_Map( Progress );
       { Set the return code }
        Read_OS2_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  BMP decryptor type - Read Windows Bitmap.

    This function attempts to read in a Windows type of
    bitmap file.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function BMP_Decryptor_Type.Read_Windows_BMP( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_Windows_BMP';
      Var
        My_Result: Integer_Type;
        Header: Windows_BMP_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the header }
        My_Result := File_Read( File_Pointer^, Header, SizeOf( Header ) );
       { adjust element }
        SwapWord( Header.Bits, NeedSwap );
       { Check the header }
        If My_Result = 0
          then
            If not ( Lo( Header.Bits ) in [ 1, 4, 8, 24 ] )
              then
                My_Result := Unsupported_Format;
        If My_Result = 0
          then
            Begin
             { Adjust information if needed }
              SwapLongWord( Header.Width, NeedSwap );
              SwapLongWord( Header.Height, NeedSwap );
              SwapWord( Header.Bit_Planes, NeedSwap );
              SwapLongWord( Header.Compression, NeedSwap );
              SwapLongWord( Header.Image_Size, NeedSwap );
              SwapLongWord( Header.X_Pels_Per_Meter, NeedSwap );
              SwapLongWord( Header.Y_Pels_Per_Meter, NeedSwap );
              SwapLongWord( Header.Colors_Used, NeedSwap );
              SwapLongWord( Header.Important_Colors, NeedSwap );
             { Gather info from the header }
              Number_Of_Colors := 1 shl Header.Bits;
              Image_Width := Header.Width;
              Image_Height := Header.Height;
              Bits := Header.Bits;
              Compression := Header.Compression;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' --- Image_Width is', Image_Width );
              TWriteLnInt( Trace_File, Title + ' --- Image_Height is', Image_Height );
              TWriteLnInt( Trace_FIle, Title + ' --- Bits is', Bits );
              TWriteLnInt( Trace_File, Title + ' --- Number_Of_Colors is', Number_Of_Colors );
              TWriteLnInt( Trace_File, Title + ' --- Cmpression is', Compression );
             {$EndIf}
             { Allocate the image buffer }
              My_Result := Allocate_Image( Image_Width, Image_Height );
            End;
       { If needed, read in the color map }
        If ( My_Result = 0 ) and ( Header.Bits in [ 1, 4, 8 ] )
          then
            My_Result := Read_Windows_BMP_Color_Map( Progress );
       { Set the return code }
        Read_Windows_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Bmp decryptor type - Read 2 bitmap.

    This function reads in a type 2 bitmap which
    holds eight pixels per byte.  It returns zero
    if successful, otherwords an error code.

*************************************************)

    Function BMP_Decryptor_Type.Read_2_BMP( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_2_BMP';
      Var
        Read_Buffer,
        Decompressed_Buffer: Pointer;
        My_Result: Integer_Type;
        Read_Size,
        Decompressed_Size: Word_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine block size }
        Read_Size := Double_Word_Alignment( ( Image_Width + 7 ) div 8 );
       { Attempt block allocation }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check allocation result }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_2_BMP := Out_Of_Memory;
              Exit;
            End;
       { Determine block size }
        Decompressed_Size := Read_Size * 8;
       { Attempt block allocation }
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
             { Attempt image read, row by row }
              Progress_Adjustment := $FFFF div Image_Height;
              Row := Image_Height;
              Repeat
               { Read in the data as bytes }
                My_Result := File_Read( File_Pointer^, Read_Buffer^, Read_Size );
                If My_Result = 0
                  then
                    Begin
                     { Convert bits into bytes }
                      Decompress_1_Bits( Read_Buffer^, Decompressed_Buffer^, Read_Size );
                     { Put data in image }
                      Convert_Row( Decompressed_Buffer^, Row );
                    End;
               { Update the progress }
                Update_Progress( Progress, Progress_Adjustment );
               { Set up for next row }
                Dec( Row );
              Until ( Row <= 0 ) or ( My_Result <> 0 );
             { Release the memory }
              FreeMem_Lock( Decompressed_Buffer, Decompressed_Size );
            End;
       { Release memory }
        FreeMem_Lock( Read_Buffer, Read_Size );
       { Set the return code }
        Read_2_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  BMP Decryptor Type - Read 4(bit) bitmap.

    This function reads in a byte per pixel bitmap from the
    file.  The image is read from the bottom up.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function BMP_Decryptor_Type.Read_4_BMP( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_4_BMP';
      Var
        Buffer: ^Memory_Type;
        My_Result: Integer_Type;
        Size: Word_Type;
        Progress_Adjustment: Word;

     (* This sub-procedure adds an uncompressed line to the image *)
      Procedure Do_Uncompressed_Add;
        Const
          Title = 'BMP_Decryptor_Type.Read_4_BMP.Do_Uncompressed_Add';
        Var
          Counter: Word_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          For Counter := 1 to Size do
            Begin
             { Put high nibble pixel in image }
              Write_Pixel_Byte( Column, Row, ( Buffer^[ Counter ] shr 4 ) and $F );
             { Set for next pixel }
              Inc( Column );
             { Put Low nibble pixel in image }
              Write_Pixel_Byte( Column, Row, Buffer^[ Counter ] and $F );
             { Set for next pixel }
              Inc( Column );
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure adds a compressed line to the image *)
      Function RLE4Decompression( Use_Row, Size: Integer_Type ): Integer_Type;
        Const
          Title = 'BMP_Decryptor_Type.Read_4_BMP.RLE4Decompression';
        Var
          My_Result: Integer_Type;
          Counter,
          Do_Amount,
          Byte_Read: Word_Type;
          Up,
          Right: Word;
          Code: Array2;
          Value,
          Value1,
          Value2: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Repeat
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': --- Row is', Use_Row );
            TWriteLnInt( Trace_File, Title + ': --- Column is', Column );
           {$EndIf}
           { Read the code }
            My_Result := File_Read( File_Pointer^, Code, SizeOf( Code ) );
           { Decode the code }
            If My_Result = 0
              then
                If Code[ 1 ] = 0
                  then
                    Case Code[ 2 ] of
                      End_Of_Line:
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' exiting, hit end of line' );
                         {$EndIf}
                          RLE4Decompression := 0;
                          Exit;
                        End;
                      End_Of_Bitmap:
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' exiting, hit end of bitmap' );
                         {$EndIf}
                          RLE4Decompression := 0;
                          Exit;
                        End;
                      Delta:
                        Begin
                         { Do delta }
                          My_Result := File_Read( File_Pointer^, Code, SizeOf( Code ) );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Delta ) error', My_Result );
                               {$EndIf}
                                RLE4Decompression := My_Result;
                                Exit;
                              End;
                         { Get the adjustments }
                          Right := Code[ 1 ];
                          Up := Code[ 2 ];
                         { Update the image location }
                          Inc( Column, Right );
                          Dec( Use_Row, Up );
                        End;
                      else
                        Begin
                         { Do absolute code - a run of various pixels }
                          Do_Amount := Code[ 2 ];
                          Byte_Read := 0;
                          For Counter := 1 to Do_Amount do
                            Begin
                              If Odd( Counter )
                                then
                                  Begin
                                   { Read the byte }
                                    My_Result := File_Read( File_Pointer^, Value, 1 );
                                   { Exit if problem with reading the value }
                                    If My_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title +
                                                       ' exiting, File_Read( absolute ) error', My_Result );
                                         {$EndIf}
                                          RLE4Decompression := My_Result;
                                          Exit;
                                        End;
                                   { Keep track of how many bytes read in }
                                    Inc( Byte_Read );
                                   { Put high nibble in image }
                                    Write_Pixel_Byte( Column, Use_Row, ( Value shr 4 ) and $F );
                                  End
                                else { Put low nibble in image }
                                  Write_Pixel_Byte( Column, Use_Row, Value and $F );
                             { Set up for next pixel }
                              Inc( Column );
                            End;
                         { Adjust the read to take in the bloat byte }
                          If Odd( Byte_Read )
                            then
                              Begin
                                My_Result := File_Read( File_Pointer^, Value, 1 );
                                If My_Result <> 0
                                  then
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLnInt( Trace_File, Title +
                                                   ' exiting, File_Read( Bloat byte ) error', My_Result );
                                     {$EndIf}
                                      RLE4Decompression := My_Result;
                                      Exit;
                                    End;
                              End;
                        End;
                    End {Case}
                  else
                    Begin
                     { Do encode Mode - a run of identical pixels }
                     {$IfDef Old}
                      Do_Amount := Code[ 1 ];
                      For Counter := 1 to Do_Amount do
                        Begin
                          If Odd( Counter )
                            then
                              Value := ( Code[ 2 ] shr 4 ) and $F
                            else
                              Value := Code[ 2 ] and $F;
                          Write_Pixel_Byte( Column, Use_Row, Value );
                         { Set up for next pixel }
                          Inc( Column );
                        End;
                     {$Else}
                      Do_Amount := Code[ 1 ];
                      Value1 := ( Code[ 2 ] shr 4 ) and $F;
                      Value2 := Code[ 2 ] and $F;
                      For Counter := 1 to Do_Amount do
                        Begin
                          If Odd( Counter )
                            then
                              Value := Value1
                            else
                              Value := Value2;
                          Write_Pixel_Byte( Column, Use_Row, Value );
                         { Set up for next pixel }
                          Inc( Column );
                        End;
                     {$EndIf}
                    End;
         { Exit if error occured }
          Until My_Result <> 0;
         { Set the return value }
          RLE4Decompression := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine block size }
        Size := Double_Word_Alignment( Succ( Image_Width ) div 2 );
       { Attempt memory allocation }
        If Size <= BlockAvail
          then
            GetMem_Lock( Buffer, Size )
          else
            Buffer := Nil;
       { Check the allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_4_BMP := Out_Of_Memory;
              Exit;
            End;
       { Attempt block read row by row }
        Row := Image_Height;
        Progress_Adjustment := $FFFF div Image_Height;
        Repeat
         { Set up for the row }
          Column := 1;
         { Do the read depending on what kind of compression is there }
          Case Compression of
            NoCompression:
              Begin
               { Read the line }
                My_Result := File_Read( File_Pointer^, Buffer^, Size );
               { Put the line in the image }
                If My_Result = 0
                  then
                    Do_Uncompressed_Add;
              End;
            RLE4Compression:
              My_Result := RLE4Decompression( Row, Size );
            else
              My_Result := Unsupported_Format;
          End; {case}
         { Update the progress }
          Update_Progress( Progress, Progress_Adjustment );
         { Get ready for next row }
          Dec( Row );
        Until ( Row <= 0 ) or ( My_Result <> 0 );
       { Release memory }
        FreeMem_Lock( Buffer, Size );
       { Set the return code }
        Read_4_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  BMP Decryptor Type - Read 8(bit) bitmap.

    This function reads in a byte per pixel bitmap from the
    file.  The image is read from the bottom up.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function BMP_Decryptor_Type.Read_8_BMP( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_8_BMP';

     (* This sub-function handles compressed data *)
      Function RLE8Decompression( Use_Row, Size: Integer_Type ): Integer_Type;
        Const
          Title = 'BMP_Decryptor_Type.Read_8_BMP.RLE8Decompression';
        Var
          My_Result: Integer_Type;
          Counter,
          Do_Amount: Word_Type;
          Up,
          Right: Word_Type;
          Code: Array2;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Repeat
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': --- Row is', Use_Row );
            TWriteLnInt( Trace_File, Title + ': --- Column is', Column );
           {$EndIf}
           { Read the code }
            My_Result := File_Read( File_Pointer^, Code, SizeOf( Code ) );
           { Decode the code }
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read( code ) error', My_Result );
                 {$EndIf}
                  RLE8Decompression := My_Result;
                  Exit;
                End;
           { Determine what to do depending on the code value }
            If Code[ 1 ] = 0
              then
                Case Code[ 2 ] of
                  End_Of_Line:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, hit end of line' );
                     {$EndIf}
                      RLE8Decompression := 0;
                      Exit;
                    End;
                  End_Of_Bitmap:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, hit end of bitmap' );
                     {$EndIf}
                      RLE8Decompression := 0;
                      Exit;
                    End;
                  Delta:
                    Begin
                     { Do delta }
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Delta occured!' );
                     {$EndIf}
                      My_Result := File_Read( File_Pointer^, Code, SizeOf( Code ) );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Delta ) error', My_Result );
                           {$EndIf}
                            RLE8Decompression := My_Result;
                            Exit;
                          End;
                     { Get the adjustment values }
                      Right := Code[ 1 ];
                      Up := Code[ 2 ];
                     { Move to the new pixel location }
                      Inc( Column, Right );
                      Dec( Use_Row, Up );
                    End;
                  else
                    Begin
                     { Do absolute code - a run of various pixels }
                      Do_Amount := Code[ 2 ];
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Various pixel Run!  Number is', Do_Amount );
                     {$EndIf}
                      For Counter := 1 to Do_Amount do
                        Begin
                         { Read the value }
                          My_Result := File_Read( File_Pointer^, Code[ 1 ], 1 );
                         { Exit if read error }
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, File_Read( absolute ) error', My_Result );
                               {$EndIf}
                                RLE8Decompression := My_Result;
                                Exit;
                              End;
                         { Put the value in the image }
                          Write_Pixel_Byte( Column, Use_Row, Code[ 1 ] );
                         { Get ready for next location }
                          Inc( Column );
                        End;
                     { For some stupid reason, we have to even this run to a word value
                       - This bloat undermines the reason for data compression in the first place! }
                      If Odd( Do_Amount )
                        then
                          Begin
                            My_Result := File_Read( File_Pointer^, Code[ 1 ], 1 );
                            If My_Result <> 0
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Bloat byte ) error', My_Result );
                                 {$EndIf}
                                  RLE8Decompression := My_Result;
                                  Exit;
                                End;
                          End;
                    End;
                End {Case}
              else
                Begin
                 { Do encoded Mode - a run of identical pixels }
                  Do_Amount := Code[ 1 ];
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Repeat pixel Run!  Number is', Do_Amount );
                 {$EndIf}
                  For Counter := 1 to Do_Amount do
                    Begin
                      Write_Pixel_Byte( Column, Use_Row, Code[ 2 ] );
                      Inc( Column );
                    End;
                End;
         { Exit if error occured }
          Until My_Result <> 0;
         { Set the return value }
          RLE8Decompression := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Var
        Buffer: ^Memory_Type;
        My_Result: Integer_Type;
        Size: Word_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine block size }
        Size := Double_Word_Alignment( Image_Width );
       { Attempt block allocation }
        If Size <= BlockAvail
          then
            GetMem_Lock( Buffer, Size )
          else
            Buffer := Nil;
       { Check for good allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Out of memory!' );
             {$EndIf}
              Read_8_BMP := Out_Of_Memory;
              Exit;
            End;
       { Attempt the image read row by row }
        Row := Succ( Image_Height );
        Progress_Adjustment := $FFFF div Image_Height;
        Repeat
         { Set up for the row }
          Column := 1;
          Case Compression of
            NoCompression:
              Begin
                My_Result := File_Read( File_Pointer^, Buffer^, Size );
                If My_Result = 0
                  then
                    Convert_Row( Buffer^, Row );
              End;
            RLE8Compression:
              My_Result := RLE8Decompression( Row, Size );
            else
              My_Result := Unsupported_Format;
          End; {Case}
         { Update the progress }
          Update_Progress( Progress, Progress_Adjustment );
         { Set up for next row }
          Dec( Row );
        Until ( Row <= 0 ) or ( My_Result <> 0 );
       { Release memory block }
        FreeMem_Lock( Buffer, Size );
       { Set the return code }
        Read_8_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Bmp decryptor type - Read 24(bit) bitmap.

    This method decodes a 24 bit bitmap.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function BMP_Decryptor_Type.Read_24_BMP( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Read_24_BMP';
      Var
        Read_Buffer: ^Color_Array_Type;
        Read_Size,
        My_Result,
        My_Column: Integer_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' started' );
       {$EndIf}
        Read_Size := Double_Word_Alignment( Image_Width * 3 );
       { Attempt block allocation }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory!' );
             {$EndIf}
              Read_24_BMP := Out_Of_Memory;
              Exit;
            End;
       { Attempt image read }
        Row := Image_Height;
        Progress_Adjustment := $FFFF div Image_Height;
        Repeat
         { Read in the image line }
          My_Result := File_Read( File_Pointer^, Read_Buffer^, Read_Size );
          If My_Result = 0
            then
              Begin
               { Convert the image line }
                For My_Column := 1 to Image_Width do
                  With Read_Buffer^[ My_Column ] do
                    Write_Pixel( My_Column, Row, Red, Blue, Green, $FF );
                Update_Progress( Progress, Progress_Adjustment );
              End;
         { Get ready for next row }
          Dec( Row );
        Until ( Row <= 0 ) or ( My_Result <> 0 );
       { Return  the borrowed memory }
        FreeMem_Lock( Read_Buffer, Read_Size );
       { Set the return value }
        Read_24_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  BMP decryptor type - Do Colors.

    This function may be overridden by descendent
    objects especially if the descendent objects
    override the normal palette functions.

*************************************************)

    Function BMP_Decryptor_Type.Do_Colors: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'BMP_Decryptor_Type.Do_Colors called' );
       {$EndIf}
        Do_Colors := 0;
      End;

(*************************************************

  Procedure:  BMP decryptor type - Convert Row.

    This procedure may be overriden by the
    descendent objects if the descendent objects
    wishes to override the normal palette
    functions for the sake of additional speed.

*************************************************)

    Procedure BMP_Decryptor_Type.Convert_Row( Var Data; Do_Row: Integer_Type );
      Const
        Title = 'BMP_Decryptor_Type.Convert_Row';
      Var
        Remap: Memory_Byte_Type absolute Data;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Image_Width do
          Write_Pixel_Byte( Indexer, Do_Row, ReMap[ Indexer ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Bmp Decryptor type - Decode BMP file.

    This function is the main image decoder
    method.  It attempts to read in the file and
    determine if it's a bitmap file.  Then it
    decodes it.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function BMP_Decryptor_Type.Decode_BMP_File( Var Progress: Word ): Integer_Type;
      Const
        Title = 'BMP_Decryptor_Type.Decode_BMP_File';
      Var
        My_Result: Integer_Type;
        Header: BMP_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Decode_BMP_File := 0;
       { Read the header }
        My_Result := File_Read( File_Pointer^, Header, SizeOf( Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( header ) error', My_Result );
             {$EndIf}
              Decode_BMP_File := My_Result;
              Exit;
            End;
       { Check for valid header }
        If Header.Signature <> $4D42
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not an BMP file!' );
             {$EndIf}
              Decode_BMP_File := Invalid_Format;
              Exit;
            End;
       { Adjust elements if needed }
        SwapLongWord( Header.File_Size, NeedSwap );
        SwapLongWord( Header.Header_Size, NeedSwap );
        SwapLongWord( Header.Information_SIze, NeedSwap );
       { Determine file type }
        Case Header.Information_Size of
          12:
            Begin
              My_Result := Read_OS2_Bmp( Progress );
              If My_Result = 0
                then
                  Encoding_Style := Bmp1;
            End;
          else {40, 64}
            Begin
              My_Result := Read_Windows_BMP( Progress );
              If My_Result = 0
                then
                  Encoding_Style := Bmp2;
            End;
        End; {Case}
        If My_Result = 07
          then
            My_Result := File_Seek( File_Pointer^, Header.Header_Size );
       { Read in the image }
        If My_Result = 0
          then
            Case Bits of
              1:
                My_Result := Read_2_BMP( Progress );
              4:
                My_Result := Read_4_BMP( Progress );
              8:
                My_Result := Read_8_BMP( Progress );
              24:
                My_Result := Read_24_BMP( Progress );
              else
                My_Result := Unsupported_Format;
            End; {Case}
       { Set the return code }
        Decode_BMP_File := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Bmp Decryptor type - Write pixel byte.

    This procedure is called to write an indexed value to
    the image.  It may be overridden if the descendent
    object perfers to perform the conversions ahead of time
    to increase speed.

***********************************************************)

    Procedure BMP_Decryptor_Type.Write_Pixel_Byte( X, Y: LongInt; Index_Number: Byte );
      Const
        Title = 'BMP_Decryptor_Type.Write_Pixel_Byte';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Color_Map[ Index_Number ] do
          Write_Pixel( X, Y, Red, Blue, Green, $FF );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Bmp Decryptor type - Allocate image.

    This method must be overridden.

*************************************************)

    Function BMP_Decryptor_Type.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'BMP_Decryptor_Type.Allocate_Image called' );
       {$EndIf}
         Allocate_Image := Invalid_Function;
      End;

(*************************************************

  Procedure:  Bmp Decryptor type - Write Pixel.

    This method must be overridden.

*************************************************)

    Procedure BMP_Decryptor_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'BMP_Decryptor_Type.Write_Pixel called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Compress RLE8.

    As previously defined.

***************************************)

    Function Compress_RLE8( Var Outfile: File; Var Buffer; Bytes_Per_Line: Word; Last_Row: Boolean ): Integer_Type;
      Const
        Title = 'Compress_RLE8';
        End_Of_Line: Array2 = ( 0, 0 );
        End_Of_Bitmap: Array2 = ( 0, 1 );
      Var
        Data: Memory_Byte_Type absolute Buffer;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Code: Array2;
        Write_Buffer: packed Array[ 1 .. 255 ] of Byte;
        Counter: Byte;
        Same: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize values for the loop }
        Indexer := 1;
        My_Result := 0;
        FillChar( Write_Buffer, SizeOf( Write_Buffer ), #0 );
        Repeat
         { Check for two successive identical values }
          Same := Data[ Indexer ] = Data[ Succ( Indexer ) ];
          If Same
            then
              Begin
               { Set the repeat value }
                Code[ 2 ] := Data[ Indexer ];
               { Determine length of the run }
                Counter := 2;
                While ( Indexer < Bytes_Per_Line ) and Same and ( Counter < 255 ) do
                  Begin
                    Inc( Indexer );
                    Inc( Counter );
                    Same := Data[ Indexer ] = Data[ Succ( Indexer ) ];
                  End;
               { finish up the code }
                Code[ 1 ] := Pred( Counter );
               { Write out the data }
                My_Result := File_Write( Outfile, Code, 2 );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, File_Write( Repeat code ) error', My_Result );
                     {$EndIf}
                      Compress_RLE8 := My_Result;
                      Exit;
                    End;
              End
            else
              Begin
               { Compose a variable byte string }
                Counter := 1;
                Repeat
                  Write_Buffer[ Counter ] := Data[ Indexer ];
                  Inc( Indexer );
                  Inc( Counter );
                  Same := Data[ Indexer ] = Data[ Succ( Indexer ) ];
                Until Same or ( Indexer > Bytes_Per_Line ) or ( Counter > 250 );
                Dec( Counter );
                Dec( Indexer );
               { Determine how many are in the string }
                Case Counter of
                  0:
                    Begin
                     { Likely to never happen, but just in case }
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + 'exiting, Counter - range check error!' );
                     {$EndIf}
                      Compress_RLE8 := Out_Of_Range;
                      Exit;
                    End;
                  1:
                    Begin
                     { Just one value! let's do a single repeat }
                      Code[ 1 ] := 1;
                      Code[ 2 ] := Write_Buffer[ 1 ];
                      My_Result := File_Write( Outfile, Code, 2 );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Write( repeat code 1 ) error', My_Result );
                           {$EndIf}
                            Compress_RLE8 := My_Result;
                            Exit;
                          End;
                    End;
                  2:
                    Begin
                     { Two values!  Best we can do is two repeat codes }
                      Code[ 1 ] := 1;
                      Code[ 2 ] := Write_Buffer[ 1 ];
                      My_Result := File_Write( Outfile, Code, 2 );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Write( repeat code 2 ) error', My_Result );
                           {$EndIf}
                            Compress_RLE8 := My_Result;
                            Exit;
                          End;
                      Code[ 1 ] := 1;
                      Code[ 2 ] := Write_Buffer[ 2 ];
                      My_Result := File_Write( Outfile, Code, 2 );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Write( repeat code 3 ) error', My_Result );
                           {$EndIf}
                            Compress_RLE8 := My_Result;
                            Exit;
                          End;
                    End;
                  else
                    Begin
                     { This is a normal - various value run }
                      Code[ 1 ] := 0;
                      Code[ 2 ] := Counter;
                     { Let's add a bloat byte because the specification demands it }
                      If Odd( Counter )
                        then
                          Inc( Counter );
                     { Write out the code }
                      My_Result := File_Write( Outfile, Code, 2 );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Write( absolute code ) error', My_Result );
                           {$EndIf}
                            Compress_RLE8 := My_Result;
                            Exit;
                          End;
                     { And flush out the buffer }
                      My_Result := File_Write( Outfile, Write_Buffer, Counter );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Write( absolute buffer ) error', My_Result );
                           {$EndIf}
                            Compress_RLE8 := My_Result;
                            Exit;
                          End;
                     { Clear the buffer for the next run }
                      FillChar( Write_Buffer, SizeOf( Write_Buffer ), #0 );
                    End;
                End; {case}
              End;
         { Move the indexer for the next values }
          Inc( Indexer );
        Until ( Indexer > Bytes_Per_Line ) or ( My_Result <> 0 );
       { Write the end of line or end of image code }
        If Last_Row
          then
            My_Result := File_Write( Outfile, End_Of_Bitmap, 2 )
          else
            My_Result := File_Write( Outfile, End_Of_Line, 2 );
       { Set the return code }
        Compress_RLE8 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the size of the structures.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicBmpCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicBmpCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( OS2_Color_Data_Type ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'OS2_Color_Date_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'OS2_Color_Date_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicBmpCr: OS2_Color_Data_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Windows_Color_Data_Type ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Windows_Color_Date_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Windows_Color_Date_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicBmpCr: Windows_Color_Date_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( BMP_Header ) <> 18
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'BMP_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'BMP_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicBmpCr: BMP_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( OS2_BMP_Header ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'OS2_BMP_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'OS2_BMP_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicBmpCr: OS2_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Windows_BMP_Header ) <> 36
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Windows_BMP_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Windows_BMP_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicBmpCr: Windows_BMP_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Color_Mapping_Type ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Color_Mapping_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Color_Mapping_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicBmpCr: Color_Mapping_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicBmpCr started' );
   {$EndIf}
  End.



