(*****************************************************************************

  Picture PSD Core.
    Unit version 1.00 (unfinished)

  This unit contains the general decryptor object structure for building
  images from a PSD type graphic file.

  Features:
    Reads images in the PSD image format.
    Code recovers from most error conditions.

  Limitations:
    Some image types use lots of system memory to decode.
    Due to lack of test specimens, not all types are implemented.

  History:
    This image structure was designed by Adobe PhotoShop.

  Notes:
    Unfinished, due to lack of test samples.

  Versions
    1.00  - Original version.

  Author:
    Paul Renaud - 2022.

  Dedication:
    In the memory of St. Peter Chanel.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Delphi versions 4+
    Speed Pascal/2 versions 1.51+
    Turbo Pascal versions 6+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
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

Unit PicPsdCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Const
     { This defines the maximum colors in the palette. }
      Max_Colors = 255;

    Type
     { This defines the object used for decoding }
      PSD_Decoder = Object( Decoder_Base_Type )
                      Function SetUp( Var Infile: File ): Integer_Type;
                      Function Decode_File( Var Progress: Word ): Integer_Type;
                     { These methods must be overridden }
                      Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                      Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                     Private
                      File_Pointer: ^File;
                      Channels,
                      Color_Mode,
                      Compression,
                      Image_Width,
                      Image_Height,
                      Bits_Per_Channel: Word;
                      Palette: Color_Map_Type;
                      Function Read_Image( Var Progress: Word ): Integer_Type;
                      Function Read_Layer_And_Mask: Integer_Type;
                      Function Read_Mode0_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode0_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Mode1_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode1_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Mode2_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode2_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Mode3( Var Progress: Word ): Integer_Type;
                      Function Read_Mode4_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode4_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Mode7_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode7_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Mode8_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode8_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Mode9_Raw( Var Progress: Word ): Integer_Type;
                      Function Read_Mode9_RLE( Var Progress: Word ): Integer_Type;
                      Function Read_Palette: Integer_Type;
                      Function Read_Resource: Integer_Type;
                    End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define ErrorDialog}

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
    {$EndIf}

    Type
     { This defines the identifier type - DO NOT CHANGE! }
      Identifier_Type = packed Array[ 1 .. 4 ] of Byte;

     { This defines the PSD image header - DO NOT CHANGE! }
      Image_Header = packed Record
                       Identifier: Identifier_Type;
                       Version: Word;
                       Extra: packed Array[ 1 .. 6 ] of byte;
                       Color_Channels: Word;
                       Image_Height,
                       Image_Width: LongInt;
                       Bits_Per_Channel: Word;
                       Color_Mode: Word;
                     End;

    Const
     { This defines if the values need swapping }
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

      Raw = 0;
      PackBits = 1;
      Zip0 = 2;
      Zip1 = 3;

     { This defines the format identifier value }
      File_Identifier: Identifier_Type = ( Ord( '8' ), Ord( 'B' ), Ord( 'P' ), Ord( 'S' ) );

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  PSD decoder - Setup.

    This function sets up the values for
    the decoder.  It's defined so that
    you can use it if you want to use
    your own constructor instead of the
    one defined in this unit.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function PSD_Decoder.SetUp( Var Infile: File ): Integer_Type;
      Const
        Title = 'PSD_Decoder.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        File_Pointer := @Infile;
        Image_Width := 0;
        Image_Height := 0;
        FillChar( Palette, SizeOf( Palette ), #0 );
       { Set the return code }
        SetUp := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD decoder - Decode File.

    This function decodes the file.  It's the
    main decoding method.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PSD_Decoder.Decode_File( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Decode_File';
      Var
        My_Result: Integer_Type;
        Header: Image_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the header }
        My_Result := File_Read( File_Pointer^, Header, SizeOf( Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Decode_File := My_Result;
              Exit;
            End;
       { Check header }
        If LongInt( Header.Identifier ) <> LongInt( File_Identifier )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not an PSD file!' );
             {$EndIf}
              Decode_File := Unsupported_Format;
              Exit;
            End;
       { Start the image decoding }
        Progress := 0;
       { Swap these values if needed }
        SwapWord( Header.Version, NeedSwap );
        SwapWord( Header.Color_Channels, NeedSwap );
        SwapWord( Header.Bits_Per_Channel, NeedSwap );
        SwapWord( Header.Color_Mode, NeedSwap );
        SwapLongWord( Header.Image_Width, NeedSwap );
        SwapLongWord( Header.Image_Height, NeedSwap );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Color channels is', Header.Color_Channels );
        TWriteLnInt( Trace_File, Title + ': Bits per channel is', Header.Bits_Per_Channel );
        TWriteLnInt( Trace_File, Title + ': Color mode is', Header.Color_Mode );
        TWriteLnInt( Trace_File, Title + ': Width is', Header.Image_Width );
        TWriteLnInt( Trace_File, Title + ': Height is', Header.Image_Height );
       {$EndIf}
       { Make sure the version is right }
        If ( Header.Version <> 1 ) or ( Header.Color_Mode > 9 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Value out of range!' );
             {$EndIf}
              Decode_File := Out_Of_Range;
              Exit;
            End;
       { Check that the size is right }
        If ( Header.Image_Width < 1 ) or ( Header.Image_Width > 30000 ) or
           ( Header.Image_Height < 1 ) or ( Header.Image_Height > 30000 ) or
           ( not ( Header.Bits_Per_Channel in [ 1, 8, 16, 32 ] ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Value out of range!' );
             {$EndIf}
              Decode_File := Out_Of_Range;
              Exit;
            End;
       { Save other image elements }
        Channels := Header.Color_Channels;
        Color_Mode := Header.Color_Mode;
        Image_Width := Header.Image_Width;
        Image_Height := Header.Image_Height;
        Bits_Per_Channel := Header.Bits_Per_Channel;
       { Allocate the structure to hold the image }
        My_Result := Allocate_Image( Image_Width, Image_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Image error', My_Result );
             {$EndIf}
              Decode_File := My_Result;
              Exit;
            End;
       { Get the Color mode data block }
        My_Result := Read_Palette;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Palette error', My_Result );
             {$EndIf}
              Decode_File := My_Result;
              Exit;
            End;
       { Get the image resource }
        My_Result := Read_Resource;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Resource error', My_Result );
             {$EndIf}
              Decode_File := My_Result;
              Exit;
            End;
       { Get the layer and mask information }
        My_Result := Read_Layer_And_Mask;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Layer_And_Mask error', My_Result );
             {$EndIf}
              Decode_File := My_Result;
              Exit;
            End;
       { Finally attempt to read image }
        My_Result := Read_Image( Progress );
       { Set default return code }
        Decode_File := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Allocate image.

    This method must be overridden.

*************************************************)

    Function PSD_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Allocate_Image called' );
       {$EndIf}
        Allocate_Image := Invalid_Function;
      End;

(***************************************

  Procedure:  PSD Decoder - Write Pixel.

    This method must be overridden.

***************************************)

    Procedure PSD_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Write_Pixel called' );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read palette.

    This method attempts to read in the 256 entry
    color palette if used.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Palette: Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Palette';
      Var
        Block_Size: LongInt;
        My_Result: Integer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the block size }
        My_Result := File_Read( File_Pointer^, Block_Size, SizeOf( Block_Size ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Palette := My_Result;
              Exit;
            End;
       { adjust the block size }
        SwapLongWord( Block_Size, NeedSwap );
       { Check the mode data }
        Case Color_Mode of
          2: { Indexed color mode }
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Color mode is 2, Palette size is', Block_Size );
             {$EndIf}
              If Block_Size = 768
                then
                  Begin
                   { Read in the reds }
                    Indexer := 0;
                    While ( Indexer < 256 ) and ( My_Result = 0 ) do
                      Begin
                        My_Result := File_Read( File_Pointer^, Palette[ Indexer ].Red, 1 );
                        Inc( Indexer );
                      End;
                   { Read in the greens }
                    Indexer := 0;
                    While ( Indexer < 256 ) and ( My_Result = 0 ) do
                      Begin
                        My_Result := File_Read( File_Pointer^, Palette[ Indexer ].Green, 1 );
                        Inc( Indexer );
                      End;
                   { Read in the blues }
                    Indexer := 0;
                    While ( Indexer < 256 ) and ( My_Result = 0 ) do
                      Begin
                        My_Result := File_Read( File_Pointer^, Palette[ Indexer ].Blue, 1 );
                        Inc( Indexer );
                      End;
                  End
                else
                  My_Result := Unsupported_Format;
            End;
          6:
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Color mode is 6, Block_Size is', Block_Size );
             {$EndIf}
{Unfinished}
              My_Result := Unsupported_Format;
            End;
          else
            If Block_Size <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' Block_Size & Color_Mode mismatched', Color_Mode );
                 {$EndIf}
                  My_Result := Invalid_Format;
                End;
        End; {case}
       { Set the return code }
        Read_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Resource.

    This method attempts to read in the image
    resources.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Resource: Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Resource';
      Var
        Block_Size: LongInt;
        My_Result: Integer_Type;
Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the block size }
        My_Result := File_Read( File_Pointer^, Block_Size, SizeOf( Block_Size ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Resource := My_Result;
              Exit;
            End;
       { adjust the block size }
        SwapLongWord( Block_Size, NeedSwap );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' Block_Size is', Block_Size );
       {$EndIf}

{Temporary}

While ( Block_Size > 0 ) and ( My_Result = 0 ) do
  Begin
    My_Result := File_Read( File_Pointer^, Data, 1 );
    Dec( Block_Size );
  End;

       { Set the return code }
        Read_Resource := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Layer & Mask block.

    This method attempts to read in the image
    resources.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Layer_And_Mask: Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Layer_And_Mask';
      Var
        Block_Size: LongInt;
        My_Result: Integer_Type;
Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the block size }
        My_Result := File_Read( File_Pointer^, Block_Size, SizeOf( Block_Size ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_Layer_And_Mask := My_Result;
              Exit;
            End;
       { adjust the block size }
        SwapLongWord( Block_Size, NeedSwap );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' Block_Size is', Block_Size );
       {$EndIf}

{Temporary}

While ( Block_Size > 0 ) and ( My_Result = 0 ) do
  Begin
    My_Result := File_Read( File_Pointer^, Data, 1 );
    Dec( Block_Size );
  End;

       { Set the return code }
        Read_Layer_And_Mask := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Image.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the compression value }
        My_Result := File_Read( File_Pointer^, Compression, SizeOf( Compression ) );
        If My_Result <> 0
          then
            Begin
              Read_Image := My_Result;
              Exit;
            End;
        SwapWord( Compression, NeedSwap );
        Case Compression of
          Raw: { no compression }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Uncompressed' );
             {$EndIf}
              Case Color_Mode of
                0:
                  My_Result := Read_Mode0_Raw( Progress );
                1:
                  My_Result := Read_Mode1_Raw( Progress );
                2:
                  My_Result := Read_Mode2_Raw( Progress );
                3:
                  My_Result := Read_Mode3( Progress );
                4:
                  My_Result := Read_Mode4_Raw( Progress );
                7:
                  My_Result := Read_Mode7_Raw( Progress );
                8:
                  My_Result := Read_Mode8_Raw( Progress );
                9:
                  My_Result := Read_Mode9_Raw( Progress );
                else
                  My_Result := Unsupported_Format;
              End;
            End;
          PackBits: { RLE Compression }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': RLE compression' );
             {$EndIf}
              Case Color_Mode of
                0:
                  My_Result := Read_Mode0_RLE( Progress );
                1:
                  My_Result := Read_Mode1_RLE( Progress );
                2:
                  My_Result := Read_Mode2_RLE( Progress );
                3:
                  My_Result := Read_Mode3( Progress );
                4:
                  My_Result := Read_Mode4_RLE( Progress );
                7:
                  My_Result := Read_Mode7_RLE( Progress );
                8:
                  My_Result := Read_Mode8_RLE( Progress );
                9:
                  My_Result := Read_Mode9_RLE( Progress );
                else
                  My_Result := Unsupported_Format;
              End; {Case}
            End;
          Zip0:
            Begin
             { ZIP without prediction }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Unfinished format - Zip without prediction ' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
          Zip1:
            Begin
             { ZIP with prediction }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Unfinished format - Zip with prediction ' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Unknown compression format', Compression );
             {$EndIf}
              My_Result := Out_Of_Range;
            End;
        End; {Case}
       { Set the return code }
        Read_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 0 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode0_Raw( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode0_Raw called' );
       {$EndIf}
        Read_Mode0_Raw := Unsupported_Format; { Bitmap }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 0 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode0_RLE( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode0_RLE called' );
       {$EndIf}
        Read_Mode0_RLE := Unsupported_Format; { Bitmap }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 1 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode1_Raw( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Mode1_Raw';
      Var
        My_Result: Integer_Type;
        Current_Row,
        Current_Column: Word_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for supported values }
        If ( Bits_Per_Channel <> 8 ) or ( Channels <> 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, unsupported format' );
             {$EndIf}
              Read_Mode1_Raw := Unsupported_Format;
              Exit;
            End;
       { For each row of the image... }
        Current_Row := 1;
        Repeat
         { For each column of the image }
          Current_Column := 1;
          Repeat
           { Read in the value }
            My_Result := File_Read( File_Pointer^, Data, 1 );
           { If okay, then put the pixel in the image }
            If My_Result = 0
              then
                Write_Pixel( Current_Column, Current_Row, Data, Data, Data, $FF );
           { set up for next pixel }
            Inc( Current_Column );
          Until ( My_Result <> 0 ) or ( Current_Column > Image_Width );
         { Set up for next row }
          Inc( Current_Row );
         { Determine the progress }
          Progress := Calculate_Progress( Current_Row, Image_Height );
        Until ( My_Result <> 0 ) or ( Current_Row > Image_Height );
       { Set the return code }
        Read_Mode1_Raw := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 1 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode1_RLE( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Mode1_RLE';
      Var
        Line: Memory_Byte_Pointer_Type;
        My_Result: Integer_Type;
        Current_Row,
        Current_Column: Word_Type;
        Data_Length: Word;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Line := Nil;
        Data_Length := 0;
       { Check for supported values }
        If ( Bits_Per_Channel <> 8 ) or ( Channels <> 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, unsupported format' );
             {$EndIf}
              Read_Mode1_RLE := Unsupported_Format;
              Exit;
            End;
       { There is an array of line lengths preceeding the image data we're dumping }
        For Current_Row := 1 to Image_Height do
          Begin
            My_Result := File_Read( File_Pointer^, Data_Length, 2 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_Mode1_RLE := My_Result;
                  Exit;
                End;
          End;
       { Allocate the working memory }
        GetMem_Lock( Line, Image_Width );
        If Line = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              REad_Mode1_RLE := Out_Of_Memory;
              Exit;
            End;
       { Now for each row of the image... }
        Current_Row := 1;
        Repeat
         { Initialize the line }
          FillChar( Line^, Image_Width, #0 );
         { Decode the data }
          My_Result := Load_PackBits( File_Pointer^, Line^, Image_Width );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Load_PackBits error', My_Result);
               {$EndIf}
              End
            else
              Begin
               { For each column of the image }
                For Current_Column := 1 to Image_Width do
                  Begin
                   { Get the value }
                    Data := Line^[ Current_Column ];
                   { Write the pixel }
                    Write_Pixel( Current_Column, Current_Row, Data, Data, Data, $FF );
                  End;
              End;
         { Set up for next row }
          Inc( Current_Row );
         { Determine the progress }
          Progress := Calculate_Progress( Current_Row, Image_Height );
        Until ( My_Result <> 0 ) or ( Current_Row > Image_Height );
       { Set the return code }
        Read_Mode1_RLE := My_Result;
       { Release the memory }
        FreeMem_Lock( Line, Image_Width );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 2 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode2_Raw( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Mode2_Raw';
      Var
        My_Result: Integer_Type;
        Current_Row,
        Current_Column: Word_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Bits_Per_Channel <> 8 ) or ( Channels <> 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, unsupported format' );
             {$EndIf}
              Read_Mode2_Raw := Unsupported_Format;
              Exit;
            End;
       { For each row of the image... }
        Current_Row := 1;
        Repeat
         { For each column of the image }
          Current_Column := 1;
          Repeat
           { Read in the value }
            My_Result := File_Read( File_Pointer^, Data, 1 );
           { If okay, then put the pixel in the image }
            If My_Result = 0
              then
                With Palette[ Data ] do
                  Write_Pixel( Current_Column, Current_Row, Red, Blue, Green, $FF );
           { set up for next pixel }
            Inc( Current_Column );
          Until ( My_Result <> 0 ) or ( Current_Column > Image_Width );
         { Set up for next row }
          Inc( Current_Row );
         { Determine the progress }
          Progress := Calculate_Progress( Current_Row, Image_Height );
        Until ( My_Result <> 0 ) or ( Current_Row > Image_Height );
       { Set the return code }
        Read_Mode2_Raw := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 2 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode2_RLE( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Mode2_RLE';
      Var
        Line: Memory_Byte_Pointer_Type;
        My_Result: Integer_Type;
        Current_Row,
        Current_Column: Word_Type;
        Data_Length: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Line := Nil;
        Data_Length := 0;
       { Check for supported values }
        If ( Bits_Per_Channel <> 8 ) or ( Channels <> 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, unsupported format' );
             {$EndIf}
              Read_Mode2_RLE := Unsupported_Format;
              Exit;
            End;
       { There is an array of line lengths preceeding the image data we're dumping }
        For Current_Row := 1 to Image_Height do
          Begin
            My_Result := File_Read( File_Pointer^, Data_Length, 2 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_Mode2_RLE := My_Result;
                  Exit;
                End;
          End;
       { Allocate the working memory }
        GetMem_Lock( Line, Image_Width );
        If Line = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              REad_Mode2_RLE := Out_Of_Memory;
              Exit;
            End;
       { Now for each row of the image... }
        Current_Row := 1;
        Repeat
         { Initialize the line }
          FillChar( Line^, Image_Width, #0 );
         { Decode the data }
          My_Result := Load_PackBits( File_Pointer^, Line^, Image_Width );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Load_PackBits error', My_Result);
               {$EndIf}
              End
            else
              Begin
               { Map and write the pixels }
                For Current_Column := 1 to Image_Width do
                  With Palette[ Line^[ Current_Column ] ] do
                    Write_Pixel( Current_Column, Current_Row, Red, Blue, Green, $FF );
              End;
         { Set up for next row }
          Inc( Current_Row );
         { Determine the progress }
          Progress := Calculate_Progress( Current_Row, Image_Height );
        Until ( My_Result <> 0 ) or ( Current_Row > Image_Height );
       { Set the return code }
        Read_Mode2_RLE := My_Result;
       { Release the memory }
        FreeMem_Lock( Line, Image_Width );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 3.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode3( Var Progress: Word ): Integer_Type;
      Const
        Title = 'PSD_Decoder.Read_Mode3';
      Var
        Channel_Size: Word_Type;
        Reds,
        Blues,
        Greens: Memory_Byte_Pointer_Type;

     (* This sub-procedure dumps the memory blocks *)
      Procedure Dump_Blocks;
        Begin
          If Reds <> Nil
            then
              FreeMem_Lock( Reds, Channel_Size );
          If Blues <> Nil
            then
              FreeMem_Lock( Blues, Channel_Size );
          If Greens <> Nil
            then
              FreeMem_Lock( Greens, Channel_Size );
        End;

      Var
        My_Result: Integer_Type;
        Indexer,
        Current_Row,
        Current_Column: Word_Type;
        Data_Length: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Reds := Nil;
        Blues := Nil;
        Greens := Nil;
        Channel_Size := 0;
        Progress := 0;
        My_Result := 0;
       { Check for supported values }
        If ( Bits_Per_Channel <> 8 ) or ( Channels <> 3 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, unsupported format' );
             {$EndIf}
              Read_Mode3 := Unsupported_Format;
              Exit;
            End;
        Case compression of
          PackBits:
            Begin
             { There is an array of line lengths preceeding the image data we're dumping }
              For Current_Row := 1 to ( Image_Height * Channels ) do
                Begin
                  My_Result := File_Read( File_Pointer^, Data_Length, 2 );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        Read_Mode3 := My_Result;
                        Exit;
                      End;
                End;
            End;
        End; {case}
       { Determine necessary size }
        Channel_Size := Image_Width * Image_Height;
       { Allocate memory }
        GetMem_Lock( Reds, Channel_Size );
        GetMem_Lock( Blues, Channel_Size );
        GetMem_Lock( Greens, Channel_SIze );
       { Check memory allocation }
        If ( Reds = Nil ) or ( Blues = Nil ) or ( Greens = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
             {$EndIf}
              Read_Mode3 := Out_Of_Memory;
              Dump_Blocks;
              Exit;
            End;
       { Read in the layer data depending on compression method }
        Case Compression of
          Raw: { No compression }
            Begin
             { Read in the red values }
              My_Result := File_Read( File_Pointer^, Reds^, Channel_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Reds ) error', My_Result );
                   {$EndIf}
                    Read_Mode3 := My_Result;
                    Dump_Blocks;
                    Exit;
                  End;
              Progress := $3FFF;
             { Read in the green values }
              My_Result := File_Read( File_Pointer^, Greens^, Channel_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Greens ) error', My_Result );
                   {$EndIf}
                    Read_Mode3 := My_Result;
                    Dump_Blocks;
                    Exit;
                  End;
              Progress := $6FFF;
             { Read in the blue values }
              My_Result := File_Read( File_Pointer^, Blues^, Channel_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Blues ) error', My_Result );
                   {$EndIf}
                    Read_Mode3 := My_Result;
                    Dump_Blocks;
                    Exit;
                  End;
              Progress := $9FFF;
            End;
          PackBits: { RLE compression }
            Begin
             { Read in the red values }
              My_Result := Load_PackBits( File_Pointer^, Reds^, Channel_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_PackBits( Reds ) error', My_Result );
                   {$EndIf}
                    Read_Mode3 := My_Result;
                    Dump_Blocks;
                    Exit;
                  End;
              Progress := $3FFF;
             { Read in the green values }
              My_Result := Load_PackBits( File_Pointer^, Greens^, Channel_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_PackBits( Greens ) error', My_Result );
                   {$EndIf}
                    Read_Mode3 := My_Result;
                    Dump_Blocks;
                    Exit;
                  End;
              Progress := $6FFF;
             { Read in the blue values }
              My_Result := Load_PackBits( File_Pointer^, Blues^, Channel_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_PackBits( Blues ) error', My_Result );
                   {$EndIf}
                    Read_Mode3 := My_Result;
                    Dump_Blocks;
                    Exit;
                  End;
              Progress := $9FFF;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Compression mode currently unsupported!' );
             {$EndIf}
              FillChar( Reds^, Channel_Size, $FF );
              FillChar( Blues^, Channel_Size, $FF );
              FillChar( Greens^, Channel_Size, $FF );
            End;
        End; {case}
       { Now we combine the color planes together }
        Indexer := 1;
       { For each row of the image... }
        Current_Row := 1;
        Repeat
         { For each column of the image... }
          Current_Column := 1;
          Repeat
           { Write the pixel }
            Write_Pixel( Current_Column, Current_Row, Reds^[ Indexer ], Blues^[ Indexer ], Greens^[ Indexer ], $FF );
           { Set up for next pixel }
            Inc( Indexer );
            Inc( Current_Column );
          Until ( My_Result <> 0 ) or ( Current_Column > Image_Width );
         { Set up for next row }
          Inc( Current_Row );
          Inc( Progress );
        Until ( My_Result <> 0 ) or ( Current_Row > Image_Height );
        Progress := $FFFF;
       { Set the return code }
        Read_Mode3 := My_Result;
       { Dispose of the memory }
        Dump_Blocks;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 4 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode4_Raw( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode4_Raw called' );
       {$EndIf}
        Read_Mode4_Raw := Unsupported_Format; { CMYK }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 4 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode4_RLE( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode4_RLE called' );
       {$EndIf}
        Read_Mode4_RLE := Unsupported_Format; { CMYK }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 7 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode7_Raw( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode7_Raw called' );
       {$EndIf}
        Read_Mode7_Raw := Unsupported_Format; { Multichannel }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 7 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode7_RLE( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode7_RLE called' );
       {$EndIf}
        Read_Mode7_RLE := Unsupported_Format; { Multichannel }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 8 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode8_Raw( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode8_Raw called' );
       {$EndIf}
        Read_Mode8_Raw := Unsupported_Format; { Duotone }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 8 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode8_RLE( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode8_RLE called' );
       {$EndIf}
        Read_Mode8_RLE := Unsupported_Format; { Doutone }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 9 Raw.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode9_Raw( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode9_Raw called' );
       {$EndIf}
        Read_Mode9_Raw := Unsupported_Format; { Lab }
      End;

(*************************************************

  Function:  PSD Decoder - Read Mode 9 RLE.

    This method attempts to read in the image
    data.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PSD_Decoder.Read_Mode9_RLE( Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Decoder.Read_Mode9_RLE called' );
       {$EndIf}
        Read_Mode9_RLE := Unsupported_Format; { Lab }
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the structure sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicPsdCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicPsdCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Image_Header ) <> 26
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Image_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Image_Header size error', SizeOf( Image_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPsdCr: Image_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicPsdCr started' );
   {$EndIf}
  End.


