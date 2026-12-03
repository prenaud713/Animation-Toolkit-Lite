(*****************************************************************************

  Picture IFF (Image file format) Core.
    Unit version 1.00

  This unit contains the general decryptor and assembler object structure for
  building images from a IFF type graphic file.

  Features:
    Handles both compressed and un-compressed image files.

  Limitations:
    - The object defined is not complete and some methods while defined,
      must be overridden by descended objects to operate properly.
    - Generally slow as it doesn't perform image access directly.
    - while the specification calls for some type of animation, this unit
      currently doesn't support it.

  History:
    I'm not sure, but I think this file format has something to do with the
      Commodore Amiga computer.

  Notes:
    The PackBits compression scheme is exactly like in TIF files.  However,
      without a stream length value, the decoding is best performed out of
      the file insted of being pre-loaded.

  Versions
    1.00  - Original version.

  Author:
    Paul Renaud - 2022.

  Dedication:
    In the memory of St. Patrick.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Delphi versions 4+
    Speed Pascal/2 versions 1.51+
    Turbo Pascal versions 6+

  Systems:
    BeOS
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

Unit PicIFFCr;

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
      Colors_Cluster_Type = packed Array[ 0 .. Max_Colors, 1 .. 3 ] of Byte;

     { This defines the object used for decoding }
      IFF_Decoder = Object( Decoder_Base_Type )
                      Encoding_Style: Encoding_Type;
                      Function SetUp( Var Infile: File ): Integer_Type;
                      Function Decode_IFF_File( Var Progress: Word ): Integer_Type;
                     { These methods must be overridden }
                      Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                      Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                     Private
                      File_Pointer: ^File;
                      Chunk_Size: LongInt;
                      Bytes_Per_Line: Word_Type;
                      Page_Width,
                      Page_Height,
                      Image_Width,
                      Image_Height,
                      Transparent_Color: Word;
                      UseMask,
                      BitPlanes,
                      Compression: Byte;
                      Color_Array: Colors_Cluster_Type;
                      Function Read_Bitmap_Header_Chunk: Integer_Type;
                      Function Read_ColorMap_Chunk: Integer_Type;
                      Function Read_ColorRange_Chunk: Integer_Type;
                      Function Read_ViewPortMode_Chunk: Integer_Type;
                      Function Read_Unknown_Chunk: Integer_Type;
                      Function Read_Body_Chunk( Var Progress: Word ): Integer_Type;
                      Function Convert_Block_For_LineN( Var Block; Block_Size, Row: Word_Type ): Integer_Type;
                      Function Convert_Block_For_Line24( Var Block; Block_Size, Row: Word_Type ): Integer_Type;
                      Function Image_Constructor( Var Progress: Word ): Integer_Type;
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
     { This defines the identifier structure }
      Identifier_Type = packed Array[ 1 .. 4 ] of Char;

     { This defines the chunk type - DO NOT CHANGE! }
      Chunk_Header = packed Record
                       Identifier: Identifier_Type;
                       Chunk_Length: LongInt;
                     End;

     { This defines the IFF header - DO NOT CHANGE! }
      IFF_Header = packed Record
                     Identifier: Identifier_Type;
                     File_Size: LongWord;
                     Identifier2: Identifier_Type;
                   End;

     { This defines the BitMap header chunk - DO NOT CHANGE! }
      BitMap_Chunk = packed Record
                       Image_Width,
                       Image_Height,
                       X_Offset,
                       Y_Offset: Word;
                       BitPlanes,
                       Mask,
                       Compression,
                       Unused: Byte;
                       Transparent_Color: Word;
                       X_Aspect,
                       Y_Aspect: Byte;
                       Page_Width,
                       Page_Height: Word;
                     End;

     { This defines the Color range chunk - DO NOT CHANGE! }
      Color_Range_Chunk = packed Record
                            Reserved,
                            Animation_Speed,
                            Active_Status: Word;
                            Lower_Color_Animation_Limit,
                            Upper_Color_Animation_Limit: Byte;
                          End;

     { This defines the Amiga viewport mode chunk - DO NOT CHANGE! }
      ViewPort_Chunk = packed Record
                         Mode_Bits: LongInt;
                       End;

    Const
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

     { These identify various chunk types }
      Body_Header: Identifier_Type = 'BODY';
      BitMap_Header: Identifier_Type = 'BMHD';
      File_Identifier: Identifier_Type = 'FORM';
      ColorMap_Header: Identifier_Type = 'CMAP';
      ColorRange_Header: Identifier_Type = 'CRNG';
      ViewPortMode_Header: Identifier_Type = 'CAMG';
      Interleave_Identifier: Identifier_Type = 'ILBM';

     { This is used for seperating the bits }
      BitMask: Array[ 0 .. 7 ] of Byte = ( 128, 64, 32, 16, 8, 4, 2, 1 );

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  IFF decoder - Setup.

    This function sets up the values for
    the decoder.  It's defined so that
    you can use it if you want to use
    your own constructor instead of the
    one defined in this unit.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function IFF_Decoder.SetUp( Var Infile: File ): Integer_Type;
      Const
        Title = 'IFF_Decoder.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        File_Pointer := @Infile;
        Image_Width := 0;
        Image_Height := 0;
        SetUp := 0;
        Chunk_Size := 0;
        Bytes_Per_Line := 0;
        Page_Width := 0;
        Page_Height := 0;
        Transparent_Color := 0;
        UseMask := 0;
        BitPlanes := 0;
        Compression := 0;
        FillChar( Color_Array, SizeOf( Color_Array ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  IFF decoder - Read BitMap Header Chunk.

    This function reads the image header and sets things up
    for the actual image decompression.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function IFF_Decoder.Read_BitMap_Header_Chunk: Integer_Type;
      Const
        Title = 'IFF_Decoder.Read_BitMap_Header_Chunk';
      Var
        My_Result: Integer_Type;
        My_Chunk: BitMap_Chunk;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid size }
        If Chunk_Size <> 20
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Chunk_Size error', Chunk_Size );
             {$EndIf}
              Read_BitMap_Header_Chunk := Invalid_Block;
              Exit;
            End;
       { Read in the rest of the chunk }
        My_Result := File_Read( File_Pointer^, My_Chunk, Chunk_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_BitMap_Header_Chunk := My_Result;
              Exit;
            End;
       { Convert to needed format }
        SwapWord( My_Chunk.Image_Width, NeedSwap );
        SwapWord( My_Chunk.Image_Height, NeedSwap );
        SwapWord( My_Chunk.X_Offset, NeedSwap );
        SwapWord( My_Chunk.Y_Offset, NeedSwap );
        SwapWord( My_Chunk.Transparent_Color, NeedSwap );
        SwapWord( My_Chunk.Page_Width, NeedSwap );
        SwapWord( My_Chunk.Page_Height, NeedSwap );
       { Save file information }
        Image_Width := My_Chunk.Image_Width;
        Image_Height := My_Chunk.Image_Height;
        BitPlanes := My_Chunk.BitPlanes;
        Page_Width := My_Chunk.Page_Width;
        Page_Height := My_Chunk.Page_Height;
        Transparent_Color := My_Chunk.Transparent_Color;
        UseMask := My_Chunk.Mask;
        Compression := My_Chunk.Compression;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' Image_Width is', Image_Width );
        TWriteLnInt( Trace_File, Title + ' Image_Height is', Image_Height );
        TWriteLnInt( Trace_File, Title + ' BitPlanes is', BitPlanes );
        TWriteLnInt( Trace_File, Title + ' Page_Width is', Page_Width );
        TWriteLnInt( Trace_File, Title + ' Page_Height is', Page_Height );
        TWriteLnInt( Trace_File, Title + ' Mask is ', UseMask );
        TWriteLnInt( Trace_File, Title + ' Compression is', Compression );
       {$EndIf}
       { Set the return code }
        Read_BitMap_Header_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF decoder - Read Color Map Chunk.

    This function reads in the image color map.
    It should exist for all images that have 8
    color planes or less.  If it doesn't exist,
    then the image will appear entirely black. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function IFF_Decoder.Read_ColorMap_Chunk: Integer_Type;
      Const
        Title = 'IFF_Decoder.Read_ColorMap_Chunk';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for cluster too big }
        If Chunk_Size > SizeOf( Colors_Cluster_Type )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Chunk_Size too big!' );
             {$EndIf}
              Read_ColorMap_Chunk := Bad_Length;
              Exit;
            End;
       { Attempt cluster read }
        My_Result := File_Read( File_Pointer^, Color_Array, Chunk_Size );
       { Set the return code }
        Read_ColorMap_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF decoder - Read Color Range Chunk.

    This function reads in the ColorRange chunk.
    I'm not sure what this actually is used for,
    but I think it has something to do with an
    animated image.  It returns zero if success-
    ful, otherwise an error code.

*************************************************)

    Function IFF_Decoder.Read_ColorRange_Chunk: Integer_Type;
      Const
        Title = 'IFF_Decoder.Read_ColorRange_Chunk';
      Var
        My_Result: Integer_Type;
        Chunk: Color_Range_Chunk;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify proper chunk size }
        If Chunk_Size <> SizeOf( Color_Range_Chunk )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Chunk_Size error', Chunk_Size );
             {$EndIf}
              Read_ColorRange_Chunk := Bad_Length;
              Exit;
            End;
       { Attempt cluster read }
        My_Result := File_Read( File_Pointer^, Chunk, Chunk_Size );
       { Adjust values if needed }
        SwapWord( Chunk.Animation_Speed, NeedSwap );
        SwapWord( Chunk.Active_Status, NeedSwap );
       { Set the return code }
        Read_ColorRange_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  IFF decoder - Read View Port Mode chunk.

    This function reads in the view port mode, which I have
    absolutely no idea what it's for.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function IFF_Decoder.Read_ViewPortMode_Chunk: Integer_Type;
      Const
        Title = 'IFF_Decoder.Read_ViewPortMode_Chunk';
      Var
        My_Result: Integer_Type;
        Chunk: ViewPort_Chunk;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify proper chunk size }
        If Chunk_Size <> SizeOf( ViewPort_Chunk )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Chunk_Size error', Chunk_Size );
             {$EndIf}
              Read_ViewPortMode_Chunk := Bad_Length;
              Exit;
            End;
       { Attempt cluster read }
        My_Result := File_Read( File_Pointer^, Chunk, Chunk_Size );
       { Adjust value if needed }
        SwapLongWord( Chunk.Mode_Bits, NeedSwap );
       { Set the return code }
        Read_ViewPortMode_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF decoder - Read body chunk.

    This is the main decoding method in this
    decrypter structure.  It will attempt to
    decrypt the image.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function IFF_Decoder.Read_Body_Chunk( Var Progress: Word ): Integer_Type;
      Const
        Title = 'IFF_Decoder.Read_Body_Chunk';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Make sure that the image data has been already read }
        If ( Image_Width = 0 ) or ( Image_Height = 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Chucks out of order!' );
             {$EndIf}
              Read_Body_Chunk := Invalid_Format;
              Exit;
            End;
       { Attempt to allocate the image now }
        My_Result := Allocate_Image( Image_Width, Image_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Image allocation error!' );
             {$EndIf}
              Read_Body_Chunk := Out_Of_Memory;
              Exit;
            End;
       { Attempt the image decompression }
        My_Result := Image_Constructor( Progress );
       { Set the return code }
        Read_Body_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF decoder - Read Unknown Chunk.

    This function reads in a chunk of unknown
    type.  Hopefully it's not necessary for the
    image decoding.   The only type I've seen so
    far is the DPI type which wasn't in my
    documentation and appears to be unnecessary.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function IFF_Decoder.Read_Unknown_Chunk: Integer_Type;
      Const
        Title = 'IFF_Decoder.Read_Unknown_Chunk';
      Var
        Counter: LongInt;
        My_Result: Integer_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + '--- Chunk size is', Chunk_Size );
       {$EndIf}
       { Initailze variables }
        Counter := 0;
        My_Result := 0;
       { Read in the block }
        While ( Counter < Chunk_Size ) and ( My_Result = 0 ) do
          Begin
            My_Result := File_Read( File_Pointer^, Data, 1 );
            Inc( Counter );
          End;
       { Set the return code }
        Read_Unknown_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF decoder - Decode IFF File.

    This function decodes the file.  It's the
    main decoding method.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function IFF_Decoder.Decode_IFF_File( Var Progress: Word ): Integer_Type;
      Const
        Title = 'IFF_Decoder.Decode_IFF_File';
      Var
        My_Result: Integer_Type;
        Header: IFF_Header;
        Chunk: Chunk_Header;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Decode_IFF_File := 0;
       { Read the header }
        My_Result := File_Read( File_Pointer^, Header, SizeOf( Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Decode_IFF_File := My_Result;
              Exit;
            End;
       { Check header }
        If ( Header.Identifier <> File_Identifier ) or ( Header.Identifier2 <> Interleave_Identifier )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not an IFF file!' );
             {$EndIf}
              Decode_IFF_File := Unsupported_Format;
              Exit;
            End;
        Encoding_Style := IFF;
       { Now we start looping to get the blocks }
        Done := False;
        Repeat
         { Update the progress }
          Update_Progress( Progress, 1 );
         { Get the block }
          My_Result := File_Read( File_Pointer^, Chunk, SizeOf( Chunk ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
               {$EndIf}
                Decode_IFF_File := My_Result;
                Exit;
              End;
         { Set the chunk size }
          SwapLongWord( Chunk.Chunk_Length, NeedSwap );
          Chunk_Size := Chunk.Chunk_Length;
         { Check the chunk type }
          If Chunk.Identifier = BitMap_Header
            then
              My_Result := Read_Bitmap_Header_Chunk
            else
              If Chunk.Identifier = ColorMap_Header
                then
                  My_Result := Read_ColorMap_Chunk
                else
                  If Chunk.Identifier = ViewPortMode_Header
                    then
                      My_Result := Read_ViewPortMode_Chunk
                    else
                      If Chunk.Identifier = ColorRange_Header
                        then
                          My_Result := Read_ColorRange_Chunk
                        else
                          If Chunk.Identifier = Body_Header
                            then
                              Begin
                                My_Result := Read_Body_Chunk( Progress );
                                Done := True;
                              End
                            else
                              My_Result := Read_Unknown_Chunk;
        Until Done or ( My_Result <> 0 );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  IFF decoder - Convert Block for Line 24 bit.

    This function takes the color planes, combines them
    together and plots out the appropriate TrueColor pixel.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function IFF_Decoder.Convert_Block_For_Line24( Var Block; Block_Size, Row: Word_Type ): Integer_Type;
      Const
        Title = 'IFF_Decoder.Convert_Block_For_Line24';
      Var
        Remap: Memory_Type absolute Block;
        Column,
        OffSet,
        Counter,
        OffSet2,
        OffSet3,
        OffSet4,  { Transparency Mask }
        Indexer,
        Red_Index,
        Red_OffSet,
        Blue_Index,
        Blue_OffSet,
        Green_Index,
        Green_OffSet,
        Byte_Indexer,
        Transparency_Index: Word_Type;
        New_Red,
        Base_Red,
        New_Blue,
        Base_Blue,
        New_Green,
        Base_Green,
        Transparent: Word;
        Shift_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting for line', Row );
       {$EndIf}
       { Set default return value }
        Convert_Block_For_Line24 := Out_Of_Range;
       { Initialize values }
        Column := 1;
        Transparent := 0;
        OffSet2 := Bytes_Per_Line * 8;
        OffSet3 := Bytes_Per_Line * 16;
        OffSet4 := Bytes_Per_Line * 24;
        For Indexer := 1 to Bytes_Per_Line do
          Begin
           { Calculate the index for each color }
            Red_Index := Indexer;
            Blue_Index := Indexer + Offset3;
            Green_Index := Indexer + OffSet2;
            Transparency_Index := Indexer + OffSet4;
           { Exit if out of range }
            If ( UseMask <> 0 ) and ( Transparency_Index > Block_Size )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Out of range!' );
                 {$EndIf}
                  Exit;
                End;
           { Split the byte into it's values }
            Shift_Value := 7;
            For Byte_Indexer := 0 to 7 do
              Begin
               { Initialize the color bytes }
                Base_Red := 0;
                Base_Blue := 0;
                Base_Green := 0;
               { Add the other planes }
                For Counter := 0 to 7 do
                  Begin
                   { Calculate the offsets }
                    OffSet := Counter * Bytes_Per_Line;
                    Red_OffSet := Red_Index + OffSet;
                    Blue_OffSet := Blue_Index + OffSet;
                    Green_OffSet := Green_Index + OffSet;
                   { Exit if out of range }
                    If ( Red_OffSet > Block_Size ) or ( Blue_OffSet > Block_Size ) or ( Green_OffSet > Block_Size )
                      then
                        Exit;
                   { Get the plane byte }
                    New_Red := ( Remap[ Red_OffSet ] and BitMask[ Byte_Indexer ] ) shr Shift_Value;
                    New_Blue := ( Remap[ Blue_OffSet ] and BitMask[ Byte_Indexer ] ) shr Shift_Value;
                    New_Green := ( Remap[ Green_OffSet ] and BitMask[ Byte_Indexer ] ) shr Shift_Value;
                   { Shift the bits byte into the color words }
                    Base_Red := Base_Red or ( New_Red shl Counter );
                    Base_Blue := Base_Blue or ( New_Blue shl Counter );
                    Base_Green := Base_Green or ( New_Green shl Counter );
                  End;
                If UseMask = 2
                  then
                    Transparent := ( Remap[ Transparency_Index ] and BitMask[ Byte_Indexer ] ) shr Shift_Value;
               { put the pixel into the image }
                Write_Pixel( Column, Row, Lo( Base_Red ), Lo( Base_Blue ), Lo( Base_Green ), Lo( Transparent ) );
               { Get ready for next pixel }
                Inc( Column );
                Dec( Shift_Value );
              End;
          End;
       { Set return value }
        Convert_Block_For_Line24 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  IFF decoder - Convert Block for Line N bit.

    This function takes the color planes, combines them
    together and plots out the appropriate color indexed
    pixel.   It works for 1 through 8 bit planes. It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function IFF_Decoder.Convert_Block_For_LineN( Var Block; Block_Size, Row: Word_Type ): Integer_Type;
      Const
        Title = 'IFF_Decoder.Convert_Block_For_LineN';
      Var
        Remap: Memory_Type absolute Block;
        Column,
        OffSet,
        Counter,
        OffSetTrans,  { Transparency Mask }
        Indexer,
        Byte_Indexer,
        Transparency_Index: Word_Type;
        New_Value,
        Base_Value,
        Transparent: Word;
        Use_Red,
        Use_Blue,
        Use_Green,
        Shift_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting for line', Row );
       {$EndIf}
       { Set default return value }
        Convert_Block_For_LineN := Out_Of_Range;
       { Initialize values }
        Column := 1;
        Transparent := 0;
        OffSetTrans := Bytes_Per_Line * BitPlanes;
        For Indexer := 1 to Bytes_Per_Line do
          Begin
           { Calculate the index for transparency mask }
            Transparency_Index := Indexer + OffSetTrans;
           { Exit if out of range }
            If ( UseMask <> 0 ) and ( Transparency_Index > Block_Size )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Out of range!' );
                 {$EndIf}
                  Exit;
                End;
           { Split the byte into it's values }
            Shift_Value := 7;
            For Byte_Indexer := 0 to 7 do
              Begin
               { Initialize the color bytes }
                Base_Value := 0;
               { Add the other planes }
                For Counter := 0 to Pred( BitPlanes ) do
                  Begin
                   { Calculate the offset }
                    OffSet := Indexer + ( Counter * Bytes_Per_Line );
                   { Exit if out of range }
                    If OffSet > Block_Size
                      then
                        Exit;
                   { Get the plane byte }
                    New_Value := ( Remap[ OffSet ] and BitMask[ Byte_Indexer ] ) shr Shift_Value;
                   { Shift the bits byte into the color words }
                    Base_Value := Base_Value or ( New_Value shl Counter );
                  End;
                If UseMask = 2
                  then
                    Transparent := ( Remap[ Transparency_Index ] and BitMask[ Byte_Indexer ] ) shr Shift_Value;
               { put the pixel into the image }
                Use_Red := Color_Array[ Base_Value, 1 ];
                Use_Blue := Color_Array[ Base_Value, 3 ];
                Use_Green := Color_Array[ Base_Value, 2 ];
                Write_Pixel( Column, Row, Use_Red, Use_Blue, Use_Green, Lo( Transparent ) );
               { Get ready for next pixel }
                Inc( Column );
                Dec( Shift_Value );
              End;
          End;
       { Set return value }
        Convert_Block_For_LineN := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF decoder - Image constructor.

    This function decodes the image with either
    compression type.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function IFF_Decoder.Image_Constructor( Var Progress: Word ): Integer_Type;
      Const
        Title = 'IFF_Decoder.Image_Constructor';
      Var
        My_Block: Pointer;
        Row,
        Block_Size: Word_Type;
        My_Result: Integer_Type;
        Update_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Determine how many bytes are used per line }
        Bytes_Per_Line := ( Image_Width + 7 ) div 8;
       { This wasn't in the documenation, but this must be an even number }
        If Odd( Bytes_Per_Line )
          then
            Inc( Bytes_Per_Line );
       { Determine if we need a line for the transparency mask }
        Case UseMask of
          0:
            Block_Size := Bytes_Per_Line * BitPlanes;
          else
            Block_Size := Bytes_Per_Line * Succ( BitPlanes );
        End; {case}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' Bytes_Per_Line is', Bytes_Per_Line );
        TWriteLnInt( Trace_File, Title + ' Block_Size is', Block_Size );
       {$EndIf}
       { Attempt working memory allocation }
        My_Block := Nil;
        GetMem_Lock( My_Block, Block_Size );
        If My_Block = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' Exiting memory allocation error!' );
             {$EndIf}
              Image_Constructor := Out_Of_Memory;
              Exit;
            End;
       { Calculate how much to update the progress value }
        Update_Amount := ( $FFFF - Progress ) div Image_Height;
       { For each row in the image }
        Row := 1;
        While ( Row <= Image_Height ) and ( My_Result = 0 ) do
          Begin
           { Read in the block }
            Case Compression of
              0:
                My_Result := File_Read( File_Pointer^, My_Block^, Block_Size );
              1:
                My_Result := Load_PackBits( File_Pointer^, My_Block^, Block_Size );
              else
                My_Result := Invalid_Parameter;
            End; {case}
            If My_Result = 0
              then
                Case BitPlanes of
                  1 .. 8:
                    My_Result := Convert_Block_For_LineN( My_Block^, Block_Size, Row );
                  24:
                    My_Result := Convert_Block_For_Line24( My_Block^, Block_Size, Row );
                  else
                    My_Result := Out_Of_Range;
                End; {case}
           { Set up for next row }
            Inc( Row );
           { Update progress status }
            Update_Progress( Progress, Update_Amount );
          End;
       { Dispose of memory }
        FreeMem_Lock( My_Block, Block_Size );
       { Set return value }
        Image_Constructor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  IFF Decoder - Allocate image.

    This method must be overridden.

*************************************************)

    Function IFF_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'IFF_Decoder.Allocate_Image called' );
       {$EndIf}
        Allocate_Image := Invalid_Function;
      End;

(*************************************************

  Procedure:  IFF Decoder - Write Pixel.

    This method must be overridden.

*************************************************)

    Procedure IFF_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'IFF_Decoder.Write_Pixel called' );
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
    WriteOut( 'PicIFFCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicIFFCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Identifier_Type ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Identifier_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Identifier_Type size error', SizeOf( Identifier_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicIFFCr: Identifier_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( IFF_Header ) <> 12
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'IFF_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'IFF_Header size error', SizeOf( IFF_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicIFFCr: IFF_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Chunk_Header ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Chunk_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Chunk_Header size error', SizeOf( Chunk_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicIFFCr: Chunk_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( BitMap_Chunk ) <> 20
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'BitMap_Chunk size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'BitMap_Chunk size error', SizeOf( BitMap_Chunk ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicIFFCr: BitMap_Chunk size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Color_Range_Chunk ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Color_Range_Chunk size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Color_Range_Chunk size error', SizeOf( Color_Range_Chunk ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicIFFCr: Color_Range_Chunk size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( ViewPort_Chunk ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'ViewPort_Chunk size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'ViewPort_Chunk size error', SizeOf( ViewPort_Chunk ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicIFFCr: ViewPort_Chunk size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicIFFCr started' );
   {$EndIf}
  End.


