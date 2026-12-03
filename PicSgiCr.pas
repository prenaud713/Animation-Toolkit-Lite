(*****************************************************************************

  Picture SGI Core.
    Unit version 1.01

  This unit contains the base decoder for SGI image format files.

  Features:
    - Reads in as much of the image as possible.

  Limitations:
    - Unfinished due to lack of test samples.
    - Uses a great deal of heap space to decode image.

  Notes:
    - Uses a novel form of the RLE compression scheme.

  Versions
    1.00 - Original version.
    1.01 - Minor changes.

  Authors:
    Paul Renaud - 2022-2023.

  Dedication
    In the memory of St. Matthias.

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

Unit PicSgiCr;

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
     { This defines the base decoder object }
      Decoder_Type = Object( Decoder_Base_Type )
                       Valid_Image: Boolean;
                       Function  Decode_Image( Var Progress: Word ): Integer_Type;
                       Function  SetUp( Var Infile: File ): Integer_Type;
                      { These must be overridden }
                       Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                       Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                      private
                       File_Pointer: ^File;
                       Color_Map,
                       Image_Type,
                       Image_Width,
                       Image_Height: Word;
                       Channels,
                       Compression,
                       Bytes_Per_Sample: Byte;
                       Function Load_Byte_RLE( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
                       Function Load_Word_RLE( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
                       Function Read_ColorMap0( Var Progress: Word ): Integer_Type;
                       Function Read_ColorMap1( Var Progress: Word ): Integer_Type;
                       Function Read_ColorMap2( Var Progress: Word ): Integer_Type;
                       Function Read_ColorMap3( Var Progress: Word ): Integer_Type;
                       Function Read_Header: Integer_Type;
                       Function Read_Image( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_AlphaColor( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_BnW( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_BnW_Raw( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_BnW_RLE( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_Color( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_Color_Raw( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_Color_RLE( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_AlphaColor_Raw( Var Progress: Word ): Integer_Type;
                       Function Read_Type3_AlphaColor_RLE( Var Progress: Word ): Integer_Type;
                     End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
      FileIO,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

     { This define the identifier value }
      Identification_Number = 474;

     { This defines the storage values }
      Raw = 0;
      RLE = 1;

    Type
     { This defines the image header - DO NOT CHANGE! }
      File_Header = packed Record
                      Magic: Word;
                      Storage,
                      Bytes_Per_Pixel: Byte;  { 1..2 }
                      Dimensions,             { 1..3 }
                      XSize,                  { Width }
                      YSize,                  { Height }
                      ZSize:     Word;        { BitPlanes 1..4 }
                      PixMin,
                      PixMax:    LongInt;
                      Dummy1:    packed Array[ 1 .. 4 ] of byte;
                      ImageName: packed Array[ 1 .. 80 ] of byte;
                      ColorMap:  LongInt;
                      Dummy2:    packed Array[ 1 .. 404 ] of Byte;
                    End;

     { This defines a pointer to byte arrays }
      Memory_Pointer_Type = ^Memory_Type;

     { This defines a structure holding offsets }
      Offset_Array_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( LongInt ) ) ] of LongInt;

     { This defines a pointer to the offset array }
      Offset_Array_Pointer_Type = ^Offset_Array_Type;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decoder Type - Setup.

    This function sets up the values for
    the decoder.  It's defined so that
    you can use it if you want to use
    your own constructor instead of the
    one defined in this unit.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Decoder_Type.SetUp( Var Infile: File ): Integer_Type;
      Const
        Title = 'Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        File_Pointer := @Infile;
        Valid_Image := False;
        Image_Type := 0;
        Image_Width := 0;
        Image_Height := 0;
        Channels := 0;
        Compression := 0;
        Bytes_Per_Sample := 0;
       { Set the return code }
        SetUp := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Allocate image.

    This method must be overridden.

*************************************************)

    Function Decoder_Type.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decoder_Type.Allocate_Image called' );
       {$EndIf}
        Allocate_Image := Invalid_Function;
      End;

(***************************************

  Procedure:  Decoder Type - Write Pixel.

    This method must be overridden.

***************************************)

    Procedure Decoder_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decoder_Type.Write_Pixel called' );
       {$EndIf}
      End;

(***************************************

  Function:  Decoder Type - Read header.

    This function attempts to read in
    the image header.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Decoder_Type.Read_Header: Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
        My_Header: File_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the header }
        My_Result := File_Read( File_Pointer^, My_Header, SizeOf( My_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Header := My_Result;
              Exit;
            End;
       { Convert to needed format }
        With My_Header do
          Begin
            SwapWord( Magic, NeedSwap );
            SwapWord( Dimensions, NeedSwap );
            SwapWord( XSize, NeedSwap );
            SwapWord( YSize, NeedSwap );
            SwapWord( ZSize, NeedSwap );
            SwapLongWord( PixMin, NeedSwap );
            SwapLongWord( PixMax, NeedSwap );
            SwapLongWord( ColorMap, NeedSwap );
          End;
       { Check the header }
        If ( My_Header.Magic = Identification_Number ) and ( My_Header.Storage in [ 0 .. 1 ] ) and
           ( My_Header.Bytes_Per_Pixel in [ 1 .. 2 ] ) and ( My_Header.ZSize in [ 1 .. 4 ] )
          then
            Begin
             { Save image information }
              Compression := My_Header.Storage;
              Bytes_Per_Sample := My_Header.Bytes_Per_Pixel;
              Image_Type := My_Header.Dimensions;
              Image_Width := My_Header.XSize;
              Image_Height := My_Header.YSize;
              Channels := My_Header.ZSize;
              Color_Map := My_Header.ColorMap;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Compression type is', Compression );
              TWriteLnInt( Trace_File, Title + ': Bytes_Per_Sample is', Bytes_Per_Sample );
              TWriteLnInt( Trace_File, Title + ': Image_Type is', Image_Type );
              TWriteLnInt( Trace_File, Title + ': Image_Width is', Image_Width );
              TWriteLnInt( Trace_File, Title + ': Image_Height is', Image_Height );
              TWriteLnInt( Trace_File, Title + ': Channels is', Channels );
              TWriteLnInt( Trace_File, Title + ': ColorMap is', Color_Map );
             {$EndIf}
            End
          else
            My_Result := Invalid_Format;
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Decoder Type - Decode image.

    This function attempts to read in
    the image.  It returns zero if it
    was successful, otherwise an error
    code.

***************************************)

    Function Decoder_Type.Decode_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Decode_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the header }
        My_Result := Read_Header;
       { If we're successful, allocate the image }
        If My_Result = 0
          then
            My_Result := Allocate_Image( Image_Width, Image_Height );
        If My_Result = 0
          then
            My_Result := Read_Image( Progress );
       { Set the return value }
        Decode_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Load Byte RLE.

    This function reads into the byte buffer from
    the file using the novel form of the RLE
    decompression stream.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Load_Byte_RLE( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
      Const
        Title = 'Decoder_Type.Load_Byte_RLE';
      Var
        Bytes: Memory_Type absolute Data;
        My_Result: Integer_Type;
        Indexer,
        Counter: Word_Type;
        Control_Byte: ShortInt;
        Flag,
        Copy_Byte: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 1;
        Repeat
         { Read in the control byte }
          My_Result := File_Read( Input, Control_Byte, 1 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
               {$EndIf}
                Load_Byte_RLE := My_Result;
                Exit;
              End;
         { Check the control byte }
          Flag := ( Control_Byte and $80 );
          Counter := ( Control_Byte and $7F );
         { Skip if the counter is zero }
          If Counter > 0
            then
              Case Flag of
                0:  { Repeat run }
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Repeat run:', Counter );
                   {$EndIf}
                   { Read in the repeated value }
                    My_Result := File_Read( Input, Copy_Byte, 1 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                         {$EndIf}
                          Load_Byte_RLE := My_Result;
                          Exit;
                        End;
                   { Copy the value into the index }
                    If Pred( Indexer + Counter ) > Block_Size
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' exiting, Block_Size exceeded' );
                         {$EndIf}
                          Load_Byte_RLE := Access_Violation;
                          Exit;
                        End;
                    FillChar( Bytes[ Indexer ], Counter, Copy_Byte );
                    Inc( Indexer, Counter );
                  End
                else  { Literal run }
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Literal run:', Counter );
                   {$EndIf}
                    If Pred( Indexer + Counter ) > Block_Size
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' exiting, Block_Size exceeded' );
                         {$EndIf}
                          Load_Byte_RLE := Access_Violation;
                          Exit;
                        End;
                   { Read in the run }
                    My_Result := File_Read( Input, Bytes[ Indexer ], Counter );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                         {$EndIf}
                          Load_Byte_RLE := My_Result;
                          Exit;
                        End;
                   { Adjust Index for next code }
                    Inc( Indexer, Counter );
                  End;
              End; {Case}
        Until ( Indexer > Block_Size ) or ( My_Result <> 0 );
       { Set return value }
        Load_Byte_RLE := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Load Word RLE.

unfinished.

*************************************************)

    Function Decoder_Type.Load_Word_RLE( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
      Const
        Title = 'Decoder_Type.Load_Word_RLE';
      Var
        Words: Memory_Word_Type absolute Data;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

{Unfinished}
My_Result :=  Unsupported_Format;

       { Set the return code }
        Load_Word_RLE := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}

      End;

(***************************************

  Function:  Decoder Type - Read image.

    This function attempts to read in
    the image structure.  It returns
    zero if it was successful, otherwise
    an error code.

***************************************)

    Function Decoder_Type.Read_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Valid_Image := True;
       { Initialize progress }
        Progress := 0;
       { Read image depending on the colormap }
        Case Color_Map of
          0:
            My_Result := Read_ColorMap0( Progress );
          1:
            My_Result := Read_ColorMap1( Progress );
          2:
            My_Result := Read_ColorMap2( Progress );
          3:
            My_Result := Read_ColorMap3( Progress );
          else
            My_Result := Unsupported_Format;
        End; {Case}
        Read_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Read Color Map 0.

    This function attempts to read in the image
    structure.

    In this mode, there's three types of images
    depending on the number of channels
      1 channel is B/W or grayscale.
      3 channels is color.
      4 channels is color with alpha.

    It returns zero if it was successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_ColorMap0( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_ColorMap0';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Unsupported_Format;
        Case Image_Type of
          3:
            Case Channels of
              1:
                My_Result := Read_Type3_BnW( Progress );
              3:
                My_Result := Read_Type3_Color( Progress );
              4:
                My_Result := Read_Type3_AlphaColor( Progress );
              else
                My_Result := Unsupported_Format;
            End; {Case}
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Type is', Image_Type );
             {$EndIf}
{Unfinished}
              My_Result:= Unsupported_Format;
            End;
        End; {case}
        Read_ColorMap0 := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Read Color Map 1.

    This function attempts to read in the image
    structure.

    In this mode, there's one type of image with
    only one channel.  However the channel holds
    a packed color value.
      Bits 0..2 hold the red values.
      Bits 3..5 hold the green values.
      Bits 6..7 hold the blue values.

    It returns zero if it was successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_ColorMap1( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_ColorMap1';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Unfinished}
Read_ColorMap1 := Unsupported_Format;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Read Color Map 2.

    This function attempts to read in the image
    structure.

    In this mode, there's one type of image with
    only one channel.  This channel holds index
    values into a palette.

    It returns zero if it was successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_ColorMap2( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_ColorMap2';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Unfinished}
Read_ColorMap2 := Unsupported_Format;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Read Color Map 3.

    This function attempts to read in the image
    structure.

    In this mode, there's no image data at all,
    only a palette.

    It returns zero if it was successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_ColorMap3( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_ColorMap3';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Unfinished}
Read_ColorMap3 := Unsupported_Format;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read Type 3 color.

    This method reads in the type 3 color image.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Decoder_Type.Read_Type3_Color( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_Color';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Compression of
          Raw:
            My_Result := Read_Type3_Color_Raw( Progress );
          RLE:
            My_Result := Read_Type3_Color_RLE( Progress );
          else
            My_Result := Unsupported_Format;
        End; {Case}
       { Set the return code }
        Read_Type3_Color := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read type 3 color raw.

    This function attempts to read in the raw
    color image.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_Type3_Color_Raw( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_Color_Raw';
      Var
        Reds,
        Blues,
        Greens: Memory_Pointer_Type;
        Buffer_Size: Word_Type;

     (* This sub-procedure dumps the buffers *)
      Procedure Dump;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump starting' );
         {$EndIf}
          If Reds <> Nil
            then
              FreeMem_Lock( Reds, Buffer_Size );
          Reds := Nil;
          If Blues <> Nil
            then
              FreeMem_Lock( Blues, Buffer_Size );
          Blues := Nil;
          If Greens <> Nil
            then
              FreeMem_Lock( Greens, Buffer_Size );
          Greens := Nil;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump finished' );
         {$EndIf}
        End;

      Var
        Indexer,
        My_Result: Integer_Type;
        Row,
        Column: Word_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the buffers }
        Reds := Nil;
        Blues := Nil;
        Greens := Nil;
       { Determine which code to use }
        Case Bytes_Per_Sample of
          1:  { Tested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 byte per pixel' );
             {$EndIf}
             { Calculate buffer size }
              Buffer_Size := Image_Width * Image_Height;
             { Allocate buffer memory }
              GetMem_Lock( Reds, Buffer_Size );
              GetMem_Lock( Blues, Buffer_Size );
              GetMem_Lock( Greens, Buffer_Size );
             { Check the allocations }
              If ( Reds = Nil ) or ( Blues = Nil ) or ( Greens = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Type3_Color_Raw := Out_Of_Memory;
                    Dump;
                    Exit;
                  End;
             { Read the Red Channel }
              My_Result := File_Read( File_Pointer^, Reds^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Reds ) error', My_Result );
                   {$EndIf}
                    Read_Type3_Color_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $0FFF;
             { Read the Green Channel }
              My_Result := File_Read( File_Pointer^, Greens^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Greens ) error', My_Result );
                   {$EndIf}
                    Read_Type3_Color_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $1FFF;
             { Read the Blue Channel }
              My_Result := File_Read( File_Pointer^, Blues^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Blues ) error', My_Result );
                   {$EndIf}
                    Read_Type3_Color_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $2FFF;
             { Calculate progress adjustment }
              Progress_Adjustment := $CFFF div Image_Height;
             { Converge the buffers into the image }
              Indexer := 1;
              For Row := Image_Height downto 1 do
                Begin
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Row, Reds^[ Indexer ], Blues^[ Indexer ], Greens^[ Indexer ], $FF );
                      Inc( Indexer );
                    End;
                  Inc( Progress, Progress_Adjustment );
                End;
             { Set final progress }
              Progress := $FFFF;
            End;
          2:  { Untested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 2 bytes per pixel' );
             {$EndIf}
{Unfinished}
              My_Result := Unsupported_Format;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Read_Type3_Color_Raw := My_Result;
       { Release the buffers }
        Dump;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read type 3 color RLE.

    This function attempts to read in the RLE
    encoded color image.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_Type3_Color_RLE( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_Color_RLE';
      Var
        Reds,
        Blues,
        Greens: Memory_Pointer_Type;
        Red_Size_List,
        Blue_Size_List,
        Green_Size_List,
        Red_Offset_List,
        Blue_Offset_List,
        Green_Offset_List: Offset_Array_Pointer_Type;
        Buffer_Size,
        Offset_Size,
        Compress_Size: Word_Type;

     (* This sub-procedure disposes of all the memory *)
      Procedure Dump;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump starting' );
         {$EndIf}
          If Red_Offset_List <> Nil
            then
              FreeMem_Lock( Red_Offset_List, Offset_Size );
          Red_Offset_List := Nil;
          If Blue_Offset_List <> Nil
            then
              FreeMem_Lock( Blue_Offset_List, Offset_Size );
          Blue_Offset_List := Nil;
          If Green_Offset_List <> Nil
            then
              FreeMem_Lock( Green_Offset_List, Offset_Size );
          Green_Offset_List := Nil;

          If Red_Size_List <> Nil
            then
              FreeMem_Lock( Red_Size_List, Compress_Size );
          Red_Size_List := Nil;
          If Blue_Size_List <> Nil
            then
              FreeMem_Lock( Blue_Size_List, Compress_Size );
          Blue_Size_List := Nil;
          If Green_Size_List <> Nil
            then
              FreeMem_Lock( Green_Size_List, Compress_Size );
          Green_Size_List := Nil;
          If Reds <> Nil
            then
              FreeMem_Lock( Reds, Buffer_Size );
          Reds := Nil;
          If Blues <> Nil
            then
              FreeMem_Lock( Blues, Buffer_Size );
          Blues := Nil;
          If Greens <> Nil
            then
              FreeMem_Lock( Greens, Buffer_Size );
          Greens := Nil;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump finished' );
         {$EndIf}
        End;

      Var
        Row,
        Column,
        Indexer,
        My_Result,
        Write_Row: Integer_Type;
        Progress_Adjust: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Reds := Nil;
        Blues := Nil;
        Greens := Nil;
        Buffer_Size := 0;
        Offset_Size := 0;
        Compress_Size := 0;
        Red_Size_List := Nil;
        Blue_Size_List := Nil;
        Green_Size_List := Nil;
        Red_Offset_List := Nil;
        Blue_Offset_List := Nil;
        Green_Offset_List := Nil;
       { Calculate size of offset tables }
        Offset_Size := 4 * Image_Height;
       { Allocate each color offset array }
        GetMem_Lock( Red_Offset_List, Offset_Size );
        GetMem_Lock( Blue_Offset_List, Offset_Size );
        GetMem_Lock( Green_Offset_List, Offset_Size );
        If ( Red_Offset_List = Nil ) or ( Blue_Offset_List = Nil ) or ( Green_Offset_List = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Type3_Color_RLE := Out_Of_Memory;
              Dump;
              Exit;
            End;
       { Calculate size of length tables }
        Compress_Size := 4 * Image_Height;
       { Allocate each color size list }
        GetMem_Lock( Red_Size_List, Compress_Size );
        GetMem_Lock( Blue_Size_List, Compress_Size );
        GetMem_Lock( Green_Size_List, Compress_Size );
        If ( Red_Size_List = Nil ) or ( Blue_Size_List = Nil ) or ( Green_Size_List = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Type3_Color_RLE := Out_Of_Memory;
              Dump;
              Exit;
            End;
       { Read the red offset array }
        My_Result := File_Read( File_Pointer^, Red_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Red_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_Color_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the green offset array }
        My_Result := File_Read( File_Pointer^, Green_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Green_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_Color_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the blue offset array }
        My_Result := File_Read( File_Pointer^, Blue_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Blue_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_Color_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the red size array }
        My_Result := File_Read( File_Pointer^, Red_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Red_Size_List ) error', My_Result );
             {$EndIf}
              Read_Type3_Color_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the green size array }
        My_Result := File_Read( File_Pointer^, Green_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Green_Size_Lis ) error', My_Result );
             {$EndIf}
              Read_Type3_Color_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the blue size array }
        My_Result := File_Read( File_Pointer^, Blue_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Blue_Size_List ) error', My_Result );
             {$EndIf}
              Read_Type3_Color_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Determine which code to use }
        Case Bytes_Per_Sample of
          1:  { Tested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 byte per pixel' );
             {$EndIf}
             { Calculate row buffer size }
              Buffer_Size := Image_Width;
             { Allocate the color row buffers }
              GetMem_Lock( Reds, Buffer_Size );
              GetMem_Lock( Blues, Buffer_Size );
              GetMem_Lock( Greens, Buffer_Size );
             { Check the allocations }
              If ( Reds = Nil ) or ( Blues = Nil ) or ( Greens = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Type3_Color_RLE := Out_Of_Memory;
                    Dump;
                    Exit;
                  End;
             { Calculate progress adjust }
              Progress_Adjust := $FFFF div Image_Height;
             { For each row of the image }
              Row := Image_Height;
              Write_Row := 1;
              While ( Row > 0 ) do
                Begin
                 { Adjust our values for our needs }
                  SwapLongWord( Red_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Blue_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Green_Offset_List^[ Row ], NeedSwap );
                 { Seek the red location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Red_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the red line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Reds^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the blue location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Blue_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the blue line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Blues^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the green location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Green_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the green line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Greens^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Combine the color elements together in the single line }
                  For Column := 1 to Image_Width do
                    Write_Pixel( Column, Write_Row, Reds^[ Column ], Blues^[ Column ], Greens^[ Column ], $FF );
                 { Set up for next row }
                  Dec( Row );
                  Inc( Write_Row );
                 { Update the progress }
                  Inc( Progress, Progress_Adjust );
                End;
            End;
          2:  { Untested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 2 bytes per pixel' );
             {$EndIf}
             { Calculate row buffer size }
              Buffer_Size := Image_Width * 2;
             { Allocate the color row buffers }
              GetMem_Lock( Reds, Buffer_Size );
              GetMem_Lock( Blues, Buffer_Size );
              GetMem_Lock( Greens, Buffer_Size );
             { Check the allocations }
              If ( Reds = Nil ) or ( Blues = Nil ) or ( Greens = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Type3_Color_RLE := Out_Of_Memory;
                    Dump;
                    Exit;
                  End;
             { Calculate progress adjust }
              Progress_Adjust := $FFFF div Image_Height;
             { For each row of the image }
              Row := Image_Height;
              Write_Row := 1;
              While ( Row > 0 ) do
                Begin
                 { Adjust our values for our needs }
                  SwapLongWord( Red_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Blue_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Green_Offset_List^[ Row ], NeedSwap );
                 { Seek the red location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Red_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the red line }
                  My_Result := Load_Word_RLE( File_Pointer^, Reds^, Buffer_Size );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the blue location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Blue_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the blue line }
                  My_Result := Load_Word_RLE( File_Pointer^, Blues^, Buffer_Size );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the green location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Green_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the green line }
                  My_Result := Load_Word_RLE( File_Pointer^, Greens^, Buffer_Size );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_Color_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Combine the color elements together in the single line }
                 { Assuming the first byte is the one we want. if not, start indexer at 2 }
                  Indexer := 1;
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Write_Row, Reds^[ Indexer ], Blues^[ Indexer ], Greens^[ Indexer ], $FF );
                      Inc( Indexer, 2 );
                    End;
                 { Set up for next row }
                  Dec( Row );
                  Inc( Write_Row );
                 { Update the progress }
                  Inc( Progress, Progress_Adjust );
                End;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Dispose of the memory }
        Dump;
       { Set the return code }
        Read_Type3_Color_RLE := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Decoder type - Read Type 3 Alpha color.

    This method reads in the type 3 color with alpah image.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function Decoder_Type.Read_Type3_AlphaColor( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_AlphaColor';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Compression of
          Raw:
            My_Result := Read_Type3_AlphaColor_Raw( Progress );
          RLE:
            My_Result := Read_Type3_AlphaColor_RLE( Progress );
          else
            My_Result := Unsupported_Format;
        End; {Case}
       { Set the return code }
        Read_Type3_AlphaColor := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Decoder type - Read Type 3 Alpha color Raw.

    This method reads in the type 3 color with alpah image.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function Decoder_Type.Read_Type3_AlphaColor_Raw( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_AlphaColor_Raw';
      Var
        Reds,
        Blues,
        Greens,
        Alphas: Memory_Pointer_Type;
        Buffer_Size: Word_Type;

     (* This sub-procedure dumps the buffers *)
      Procedure Dump;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump starting' );
         {$EndIf}
          If Reds <> Nil
            then
              FreeMem_Lock( Reds, Buffer_Size );
          Reds := Nil;
          If Blues <> Nil
            then
              FreeMem_Lock( Blues, Buffer_Size );
          Blues := Nil;
          If Greens <> Nil
            then
              FreeMem_Lock( Greens, Buffer_Size );
          Greens := Nil;
          If Alphas <> Nil
            then
              FreeMem_Lock( Alphas, Buffer_Size );
          Alphas := Nil;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump finished' );
         {$EndIf}
        End;

      Var
        Indexer,
        My_Result: Integer_Type;
        Row,
        Column: Word_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the buffers }
        Reds := Nil;
        Blues := Nil;
        Greens := Nil;
        Alphas := Nil;
        Buffer_Size := 0;
       { Determine which code to use }
        Case Bytes_Per_Sample of
          1:  { Tested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 byte per pixel' );
             {$EndIf}
             { Calculate buffer size }
              Buffer_Size := Image_Width * Image_Height;
             { Allocate buffer memory }
              GetMem_Lock( Reds, Buffer_Size );
              GetMem_Lock( Blues, Buffer_Size );
              GetMem_Lock( Greens, Buffer_Size );
              GetMem_Lock( Alphas, Buffer_Size );
             { Check the allocations }
              If ( Reds = Nil ) or ( Blues = Nil ) or ( Greens = Nil ) or ( Alphas = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Type3_AlphaColor_Raw := Out_Of_Memory;
                    Dump;
                    Exit;
                  End;
             { Read the Red Channel }
              My_Result := File_Read( File_Pointer^, Reds^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Reds ) error', My_Result );
                   {$EndIf}
                    Read_Type3_AlphaColor_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $0FFF;
             { Read the Green Channel }
              My_Result := File_Read( File_Pointer^, Greens^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Greens ) error', My_Result );
                   {$EndIf}
                    Read_Type3_AlphaColor_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $1FFF;
             { Read the Blue Channel }
              My_Result := File_Read( File_Pointer^, Blues^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Blues ) error', My_Result );
                   {$EndIf}
                    Read_Type3_AlphaColor_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $2FFF;
             { Read the Alpha Channel }
              My_Result := File_Read( File_Pointer^, Alphas^, Buffer_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Alphas ) error', My_Result );
                   {$EndIf}
                    Read_Type3_AlphaColor_Raw := My_Result;
                    Dump;
                    Exit;
                  End;
              Progress := $3FFF;
             { Calculate progress adjustment }
              Progress_Adjustment := $BFFF div Image_Height;
             { Converge the buffers into the image }
              Indexer := 1;
              For Row := Image_Height downto 1 do
                Begin
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Row, Reds^[ Indexer ], Blues^[ Indexer ],
                                   Greens^[ Indexer ], Alphas^[ Indexer ] );
                      Inc( Indexer );
                    End;
                  Inc( Progress, Progress_Adjustment );
                End;
             { Set final progress }
              Progress := $FFFF;
            End;
          2:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 2 bytes per pixel' );
             {$EndIf}
{Unfinshed}
              My_Result := Unsupported_Format;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Read_Type3_AlphaColor_Raw := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Decoder type - Read Type 3 Alpha color RLE.

    This method reads in the type 3 color with alpha image.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function Decoder_Type.Read_Type3_AlphaColor_RLE( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_AlphaColor_RLE';
      Var
        Reds,
        Blues,
        Greens,
        Alphas: Memory_Pointer_Type;
        Red_Size_List,
        Blue_Size_List,
        Green_Size_List,
        Alpha_Size_List,
        Red_Offset_List,
        Blue_Offset_List,
        Green_Offset_List,
        Alpha_Offset_List: Offset_Array_Pointer_Type;
        Buffer_Size,
        Offset_Size,
        Compress_Size: Word_Type;

     (* This sub-procedure disposes of all the memory *)
      Procedure Dump;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump starting' );
         {$EndIf}
          If Red_Offset_List <> Nil
            then
              FreeMem_Lock( Red_Offset_List, Offset_Size );
          Red_Offset_List := Nil;
          If Blue_Offset_List <> Nil
            then
              FreeMem_Lock( Blue_Offset_List, Offset_Size );
          Blue_Offset_List := Nil;
          If Green_Offset_List <> Nil
            then
              FreeMem_Lock( Green_Offset_List, Offset_Size );
          Green_Offset_List := Nil;
          If Alpha_Offset_List <> Nil
            then
              FreeMem_Lock( Alpha_Offset_List, Offset_Size );
          Alpha_Offset_List := Nil;
          If Red_Size_List <> Nil
            then
              FreeMem_Lock( Red_Size_List, Compress_Size );
          Red_Size_List := Nil;
          If Blue_Size_List <> Nil
            then
              FreeMem_Lock( Blue_Size_List, Compress_Size );
          Blue_Size_List := Nil;
          If Green_Size_List <> Nil
            then
              FreeMem_Lock( Green_Size_List, Compress_Size );
          Green_Size_List := Nil;
          If Alpha_Size_List <> Nil
            then
               FreeMem_Lock( Alpha_Size_List, Compress_Size );
          Alpha_Size_List := Nil;
          If Reds <> Nil
            then
              FreeMem_Lock( Reds, Buffer_Size );
          Reds := Nil;
          If Blues <> Nil
            then
              FreeMem_Lock( Blues, Buffer_Size );
          Blues := Nil;
          If Greens <> Nil
            then
              FreeMem_Lock( Greens, Buffer_Size );
          Greens := Nil;
          If Alphas <> Nil
            then
              FreeMem_Lock( Alphas, Buffer_Size );
          Alphas := Nil;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump finished' );
         {$EndIf}
        End;

      Var
        Row,
        Column,
        My_Result,
        Write_Row: Integer_Type;
        Progress_Adjust: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Reds := Nil;
        Blues := Nil;
        Greens := Nil;
        Alphas := Nil;
        Buffer_Size := 0;
        Offset_Size := 0;
        Compress_Size := 0;
        Red_Size_List := Nil;
        Blue_Size_List := Nil;
        Green_Size_List := Nil;
        Alpha_Size_List := Nil;
        Red_Offset_List := Nil;
        Blue_Offset_List := Nil;
        Green_Offset_List := Nil;
        Alpha_Offset_List := Nil;
       { Calculate size of offset tables }
        Offset_Size := 4 * Image_Height;
       { Allocate each color offset array }
        GetMem_Lock( Red_Offset_List, Offset_Size );
        GetMem_Lock( Blue_Offset_List, Offset_Size );
        GetMem_Lock( Green_Offset_List, Offset_Size );
        GetMem_Lock( Alpha_Offset_List, Offset_Size );
        If ( Red_Offset_List = Nil ) or ( Blue_Offset_List = Nil ) or ( Green_Offset_List = Nil ) or
           ( Alpha_Offset_List = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := Out_Of_Memory;
              Dump;
              Exit;
            End;
       { Calculate size of length tables }
        Compress_Size := 4 * Image_Height;
       { Allocate each color size list }
        GetMem_Lock( Red_Size_List, Compress_Size );
        GetMem_Lock( Blue_Size_List, Compress_Size );
        GetMem_Lock( Green_Size_List, Compress_Size );
        GetMem_Lock( Alpha_Size_List, Compress_Size );
        If ( Red_Size_List = Nil ) or ( Blue_Size_List = Nil ) or ( Green_Size_List = Nil ) or ( Alpha_Size_List = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := Out_Of_Memory;
              Dump;
              Exit;
            End;
       { Read the red offset array }
        My_Result := File_Read( File_Pointer^, Red_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Red_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the green offset array }
        My_Result := File_Read( File_Pointer^, Green_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Green_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the blue offset array }
        My_Result := File_Read( File_Pointer^, Blue_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Blue_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the alpha offset array }
        My_Result := File_Read( File_Pointer^, Alpha_Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Alpha_Offset_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the red size array }
        My_Result := File_Read( File_Pointer^, Red_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Red_Size_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the green size array }
        My_Result := File_Read( File_Pointer^, Green_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Green_Size_Lis ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the blue size array }
        My_Result := File_Read( File_Pointer^, Blue_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Blue_Size_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the alpha size array }
        My_Result := File_Read( File_Pointer^, Alpha_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Alpha_Size_List ) error', My_Result );
             {$EndIf}
              Read_Type3_AlphaColor_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Determine which code to use }
        Case Bytes_Per_Sample of
          1:  { Tested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 byte per pixel' );
             {$EndIf}
             { Calculate row buffer size }
              Buffer_Size := Image_Width;
             { Allocate the color row buffers }
              GetMem_Lock( Reds, Buffer_Size );
              GetMem_Lock( Blues, Buffer_Size );
              GetMem_Lock( Greens, Buffer_Size );
              GetMem_Lock( Alphas, Buffer_Size );
             { Check the allocations }
              If ( Reds = Nil ) or ( Blues = Nil ) or ( Greens = Nil ) or ( Alphas = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Type3_AlphaColor_RLE := Out_Of_Memory;
                    Dump;
                    Exit;
                  End;
             { Calculate progress adjust }
              Progress_Adjust := $FFFF div Image_Height;
             { For each row of the image }
              Row := Image_Height;
              Write_Row := 1;
              While ( Row > 0 ) do
                Begin
                 { Adjust our values for our needs }
                  SwapLongWord( Red_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Blue_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Green_Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Alpha_Offset_List^[ Row ], NeedSwap );
                 { Seek the red location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Red_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the red line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Reds^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the blue location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Blue_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the blue line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Blues^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the green location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Green_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the green line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Greens^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Seek the alpha location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Alpha_Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the alpha line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Alphas^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_AlphaColor_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Combine the color elements together in the single line }
                  For Column := 1 to Image_Width do
                    Write_Pixel( Column, Write_Row, Reds^[ Column ], Blues^[ Column ], Greens^[ Column ],
                                 Alphas^[ Column ] );
                 { Set up for next row }
                  Dec( Row );
                  Inc( Write_Row );
                 { Update the progress }
                  Inc( Progress, Progress_Adjust );
                End;
            End;
          2:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 2 bytes per pixel' );
             {$EndIf}
{Unfinshed}
              My_Result := Unsupported_Format;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Read_Type3_AlphaColor_RLE := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decode type - Read type 3 B/W.

    This method reads in the type 3 black and
    white image.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_Type3_BnW( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_BnW';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Compression of
          Raw:
            My_Result := Read_Type3_BnW_Raw( Progress );
          RLE:
            My_Result := Read_Type3_BnW_RLE( Progress );
          else
            My_Result := Unsupported_Format;
        End; {Case}
       { Set the return code }
        Read_Type3_BnW := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read type 3 b/w raw.

    This function attempts to read in a raw black
    and white image.  It returns zero if success-
    ful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_Type3_BnW_Raw( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_BnW_Raw';
      Var
        Data: Pointer;
        My_Result: Integer_Type;
        Row,
        Column: Word_Type;
        Value2,
        Progress_Adjust: Word;
        Value1: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Determine which code to use }
        Case Bytes_Per_Sample of
          1:  { Tested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 byte per pixel' );
             {$EndIf}
             { Calculate progress adjust }
              Progress_Adjust := $FFFF div Image_Height;
             { Allocate memory buffer }
              Data := Nil;
              GetMem_Lock( Data, Image_Width );
              If Data = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
                   {$EndIf}
                    Read_Type3_BnW_Raw := Out_Of_Memory;
                    Exit;
                  End;
             { For each row in the image }
              For Row := Image_Height downto 1 do
                Begin
                 { Read in the line }
                  My_Result := File_Read( File_Pointer^, Data^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        Read_Type3_BnW_Raw := My_Result;
                        FreeMem_Lock( Data, Image_Width );
                        Exit;
                      End;
                 { Write out the line to the image }
                  Write_Row_Byte( Data^, Image_Width, Row );
                 { Update the progress }
                  Inc( Progress, Progress_Adjust );
                End;
             { Release the buffer }
              FreeMem_Lock( Data, Image_Width );
            End;
          2:  { Untested }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 2 bytes per pixel' );
             {$EndIf}
             { Calculate progress adjust }
              Progress_Adjust := $FFFF div Image_Height;
             { For each row of the image }
              For Row := Image_Height downto 1 do
                Begin
                 { For each column of the image }
                  For Column := 1 to Image_Width do
                    Begin
                     { Read the value }
                      My_Result := File_Read( File_Pointer^, Value2, 2 );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                           {$EndIf}
                            Read_Type3_BnW_Raw := My_Result;
                            Exit;
                          End;
                     { Change the word if needed }
                      SwapWord( Value2, NeedSwap );
                     { Get the high byte of the value }
                      Value1 := Hi( Value2 );
                     { Write the value }
                      Write_Pixel( Column, Row, Value1, Value1, Value1, $FF );
                    End;
                 { Update the progress }
                  Inc( Progress, Progress_Adjust );
                End;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Read_Type3_BnW_Raw := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read type 3 b/w RLE.

    This function attempts to read in a RLE
    encoded black and white image.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_Type3_BnW_RLE( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Type3_BnW_RLE';
      Var
        Data: Pointer;
        Offset_List,
        Compress_Size_List: Offset_Array_Pointer_Type;
        Data_Size,
        Offset_Size,
        Compress_Size: Word_Type;

     (* This sub-procedure dumps all the allocated memory *)
      Procedure Dump;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump starting' );
         {$EndIf}
          If Data <> Nil
            then
              FreeMem_Lock( Data, Data_Size );
          Data := Nil;
          If Offset_List <> Nil
            then
              FreeMem_Lock( Offset_List, Offset_Size );
          Offset_List := Nil;
          If Compress_Size_List = Nil
            then
              FreeMem_Lock( Compress_Size_List, Compress_Size );
          Compress_Size_List := Nil;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dump finished' );
         {$EndIf}
        End;

      Var
        My_Result: Integer_Type;
        Row,
        Other_Row: Word_Type;
        Progress_Adjust: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        Data_Size := 0;
        Offset_Size := 0;
        Compress_Size := 0;
        Data := Nil;
        Offset_List := Nil;
        Compress_Size_List := Nil;
       { Calculate size of offset table }
        Offset_Size := 4 * Image_Height;
       { Allocate offset array }
        GetMem_Lock( Offset_List, Offset_Size );
        If Offset_List = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Type3_BnW_RLE := Out_Of_Memory;
              Dump;
              Exit;
            End;
       { Calculate size of length table }
        Compress_Size := 4 * Image_Height;
       { Allocate size array }
        GetMem_Lock( Compress_Size_List, Compress_Size );
        If Compress_Size_List = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Type3_BnW_RLE := Out_Of_Memory;
              Dump;
              Exit;
            End;
       { Read the offset array }
        My_Result := File_Read( File_Pointer^, Offset_List^, Offset_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Type3_BnW_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Read the compress size array }
        My_Result := File_Read( File_Pointer^, Compress_Size_List^, Compress_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Type3_BnW_RLE := My_Result;
              Dump;
              Exit;
            End;
       { Determine which code to use }
        Case Bytes_Per_Sample of
          1:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 byte per pixel' );
             {$EndIf}
              Data_Size := Image_Width;
             { Allocate memory buffer }
              GetMem_Lock( Data, Data_Size );
              If Data = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
                   {$EndIf}
                    Read_Type3_BnW_RLE := Out_Of_Memory;
                    Dump;
                    Exit;
                  End;
             { Calculate progress adjust }
              Progress_Adjust := $FFFF div Image_Height;
             { The rows are flipped, so this holds the row we're working on }
              Other_Row := 1;
             { For each row in the image }
              For Row := Image_Height downto 1 do
                Begin
                 { Adjust our values for our needs }
                  SwapLongWord( Offset_List^[ Row ], NeedSwap );
                  SwapLongWord( Compress_Size_List^[ Row ], NeedSwap );
                 { Seek the location in the file for the line }
                  My_Result := File_Seek( File_Pointer^, Offset_List^[ Row ] );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
                       {$EndIf}
                        Read_Type3_BnW_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Decode the line }
                  My_Result := Load_Byte_RLE( File_Pointer^, Data^, Image_Width );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                       {$EndIf}
                        Read_Type3_BnW_RLE := My_Result;
                        Dump;
                        Exit;
                      End;
                 { Write out the line to the image }
                  Write_Row_Byte( Data^, Image_Width, Other_Row );
                 { Update the row we're working on }
                  Inc( Other_Row );
                 { Update the progress }
                  Inc( Progress, Progress_Adjust );
                End;
            End;
          2:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 2 bytes per pixel' );
             {$EndIf}
{Unfinished}
              My_Result := Unsupported_Format;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Release the memory }
        Dump;
       { Set the return code }
        Read_Type3_BnW_RLE := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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
    WriteOut( 'PicSgiCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicSgiCr.Txt', 'Unit starting' );
   {$EndIf}
   { Check for proper element sizes }
    If SizeOf( File_Header ) <> 512
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'File_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'File_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicSgiCr: File_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicSgiCr started' );
   {$EndIf}
  End.



