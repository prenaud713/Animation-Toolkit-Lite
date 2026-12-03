(*****************************************************************************

  Picture RAS Core.
    Unit version 1.00

  This unit contains the base decoder for RAS image format files.

  Features:
    - Reads in as much of the image as possible.

  Limitations:
    - Unfinished due to the lack of working samples.

  Notes:
    - Uses yet another non-standard variation of RLE compression.

  Versions
    1.00 - Original version.

  Authors:
    Paul Renaud - 2022.

  Dedication
    In memory of St. John.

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
    Windows (32/64).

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

Unit PicRasCr;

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
     { This defines a pointer to byte arrays }
      Memory_Pointer_Type = ^Memory_Type;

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
                       Image_Type,
                       Data_Length,
                       Image_Width,
                       Image_Height,
                       Bits_Per_Pixel,
                       Color_Map_Type,
                       Color_Map_Length: LongInt;
                       Color_Map: Color_Map_Type;
                       Function Load_RLE( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
                       Function Read_Header: Integer_Type;
                       Function Read_ColorMap: Integer_Type;
                       Function Read_Image( Var Progress: Word ): Integer_Type;
                       Function Read_Raw_Image( Var Progress: Word ): Integer_Type;
                       Function Read_RGB_Image( Var Progress: Word ): Integer_Type;
                       Function Read_RLE_Image( Var Progress: Word ): Integer_Type;
                       Function Read_1Bit_Image( Var Buffer: Memory_Pointer_Type; Var Buffer_Length: Word_Type;
                                                 Var Progress: Word ): Integer_Type;
                       Function Read_8Bit_Image( Var Buffer: Memory_Pointer_Type; Var Buffer_Length: Word_Type;
                                                 Var Progress: Word ): Integer_Type;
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
      StrngUtl,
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

     { This identifies the RAS image format }
      Identification_Number = $59a66a95;

    Type
     { This defines the image header - DO NOT CHANGE! }
      File_Header = packed Record
                      Magic,
                      Width,
                      Height,
                      Depth,
                      Length,
                      FileType,
                      ColorMapType,
                      ColorMapLength: LongInt;
                    End;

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

  Function:  Decoder type - Load RLE.

    This function reads into the byte
    buffer from the file using the novel
    form of the RLE decompression
    stream.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Decoder_Type.Load_RLE( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
      Const
        Title = 'Decoder_Type.Load_RLE';
      Var
        Bytes: Memory_Type absolute Data;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Do_Run: Word;
        Run_Count,
        Run_Value,
        Flag_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 1;
        Repeat
         { Read in the flag value }
          My_Result := File_Read( Input, Flag_Value, 1 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Flag_Value ) error', My_Result );
               {$EndIf}
                Load_RLE := My_Result;
                Exit;
              End;
         { Check the flag value }
          If Flag_Value = 128
            then
              Begin
               { Read in the run count }
                My_Result := File_Read( Input, Run_Count, 1 );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Run_Count ) error', My_Result );
                     {$EndIf}
                      Load_RLE := My_Result;
                      Exit;
                    End;
               { Check the run count }
                If Run_Count = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Writing single byte of 128' );
                     {$EndIf}
                     { Write single value of $80 }
                      Bytes[ Indexer ] := 128;
                      Inc( Indexer );
                    End
                  else
                    Begin
                     { Convert the byte into a word }
                      Do_Run := Run_Count;
                      Inc( Do_Run );
                     { Read in the run value }
                      My_Result := File_Read( Input, Run_Value, 1 );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Run_Value ) error', My_Result );
                           {$EndIf}
                            Load_RLE := My_Result;
                            Exit;
                          End;
                     { Test to ensure we don't overrun the buffer }
                      If Pred( Indexer + Do_Run ) > Block_Size
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' exiting, Block_Size exceeded' );
                           {$EndIf}
                            Load_RLE := Access_Violation;
                            Exit;
                          End;
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Writing run of '+ ToStr( Do_Run ) + ' bytes', Run_Value );
                     {$EndIf}
                     { Copy the value into the buffer run times }
                      FillChar( Bytes[ Indexer ], Do_Run, Run_Value );
                      Inc( Indexer, Do_Run );
                    End;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Writing single byte of', Flag_Value );
               {$EndIf}
               { Write single value byte }
                Bytes[ Indexer ] := Flag_Value;
                Inc( Indexer );
              End;
        Until ( Indexer > Block_Size ) or ( My_Result <> 0 );
       { Set return value }
        Load_RLE := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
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
            SwapLongWord( Magic, NeedSwap );
            SwapLongWord( Width, NeedSwap );
            SwapLongWord( Height, NeedSwap );
            SwapLongWord( Depth, NeedSwap );
            SwapLongWord( Length, NeedSwap );
            SwapLongWord( FileType, NeedSwap );
            SwapLongWord( ColorMapType, NeedSwap );
            SwapLongWord( ColorMapLength, NeedSwap );
          End;
       { Check the header }
        If My_Header.Magic = Identification_Number
          then
            Begin
             { Save image information }
              Image_Width := My_Header.Width;
              Image_Height := My_Header.Height;
              Bits_Per_Pixel := My_Header.Depth;
              Data_Length := My_Header.Length;
              Image_Type := My_Header.FileType;
              Color_Map_Type := My_Header.ColorMapType;
              Color_Map_Length := My_Header.ColorMapLength;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Width is', Image_Width );
              TWriteLnInt( Trace_File, Title + ': Image_Height is', Image_Height );
              TWriteLnInt( Trace_File, Title + ': Bits_Per_Pixel is', Bits_Per_Pixel );
              TWriteLnInt( Trace_File, Title + ': Image_Type is', Image_Type );
              TWriteLnInt( Trace_File, Title + ': Color_Map_Type is', Color_Map_Type );
              TWriteLnInt( Trace_File, Title + ': Color_Map_Length is', Color_Map_Length );
              TWriteLnInt( Trace_File, Title + ': Data_Length is', Data_Length );
             {$EndIf}
             { Check for invalid file formats }
              If ( Color_Map_Type = 0 ) and ( Color_Map_Length <> 0 )
                then
                  My_Result := Invalid_Format;
              If ( Color_Map_Type <> 0 ) and ( Color_Map_Length = 0 )
                then
                  My_Result := Invalid_Format;
              If not ( Image_Type in [ 0 .. 5 ] )
                then
                  My_Result := Invalid_Format;
              If not ( Bits_Per_Pixel in [ 1, 8, 24, 32 ] )
                then
                  My_Result := Invalid_Format;
              If ( Image_Width < 1 ) or ( Image_Height < 1 )
                then
                  My_Result := Invalid_Format;
            End
          else
            My_Result := Invalid_Format;
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Read Color map.

    This function attempts to read in the image
    color map.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_ColorMap: Integer_Type;
      Const
        Title = 'Decoder_Type.Read_ColorMap';
      Type
        Pane_Type = packed Array[ 0 .. 255 ] of Byte;
      Var
        Indexer: LongInt;
        My_Result: Integer_Type;
        Pane_Size: Word;
        Reds,
        Blues,
        Greens: Pane_Type;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := Invalid_Structure;
       { Determine type... }
        Case Color_Map_Type of
          0: { none }
            My_Result := 0;
          1: { RGB }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': RGB colormap' );
             {$EndIf}
             { decode the pane size }
              Pane_Size := Color_Map_Length div 3;
              If Pane_Size <= 256
                then
                  Begin
                   { Read in the reds }
                    My_Result := File_Read( File_Pointer^, Reds, Pane_Size );
                   { Check the read }
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': File_Read( Reds ) error', My_Result );
                         {$EndIf}
                          Read_ColorMap := My_Result;
                          Exit;
                        End;
                   { Read in the greens }
                    My_Result := File_Read( File_Pointer^, Greens, Pane_Size );
                   { Check the read }
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': File_Read( Greens ) error', My_Result );
                         {$EndIf}
                          Read_ColorMap := My_Result;
                          Exit;
                        End;
                   { Read in the blues }
                    My_Result := File_Read( File_Pointer^, Blues, Pane_Size );
                   { Check the read }
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': File_Read( Blues ) error', My_Result );
                         {$EndIf}
                          Read_ColorMap := My_Result;
                          Exit;
                        End;
                   { Intergrate the color panes }
                    For Indexer := 0 to Pred( Pane_Size ) do
                      With Color_Map[ Indexer ] do
                        Begin
                          Red := Reds[ Indexer ];
                          Blue := Blues[ Indexer ];
                          Green := Greens[ Indexer ];
                        End;
                  End
                else
                  My_Result := Unsupported_Format;
            End;
          2: { Raw }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Raw colormap' );
             {$EndIf}
{Temporary}
              For Indexer := 1 to Color_Map_Length do
                My_Result := File_Read( File_Pointer^, Value, 1 );
{Temporary}
            End;
          else
            My_Result := Out_Of_Range;
        End; {case}
       { Set return code }
        Read_ColorMap := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read RLE image.

    This method attempts to read in a RLE
    compressed image from the file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_RLE_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_RLE_Image';
      Var
        Buffer: Memory_Pointer_Type;
        Row,
        Column,
        Use_Width,
        Buffer_Bit,
        Buffer_Index,
        Column_Index,
        Buffer_Length: Word_Type;
        My_Result: Integer_Type;
        Amount: Word;
        Value,
        Buffer_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize values }
        Buffer := Nil;
        Progress := 0;
        My_Result := Invalid_Structure;
        Buffer_Length := 0;
       { Determine how to proceed }
        Case Bits_Per_Pixel of
          1:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 1 bit per pixel' );
             {$EndIf}
             { Determine the width needed }
              Use_Width := Word_Alignment( ( Image_Width + 7 ) div 8 );
             { Determine size of buffer needed }
              Buffer_Length := Use_Width * Image_Height;
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_RLE_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Decode the image as a whole }
              My_Result := Load_RLE( File_Pointer^, Buffer^, Buffer_Length );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                   {$EndIf}
                  End;
             { Set the progress }
              Progress := $5FFF;
              Amount := $9FFF div Image_Height;
             { Convert the values depending on color map type }
              Case Color_Map_Type of
                0: { No color map }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Basic B/W image' );
                   {$EndIf}
                   { For each row in the image... }
                    Buffer_Index := 1;
                    For Row := 1 to Image_Height do
                      Begin
                        Column := 1;
                       { Decode the row }
                        For Column_Index := 1 to Use_Width do
                          Begin
                            Buffer_Value := Buffer^[ Buffer_Index ];
                           { Seperate the bits }
                            For Buffer_Bit := 0 to 7 do
                              Begin
                                If ( Buffer_Value and Bit1Mask[ Buffer_Bit ] ) = 0
                                  then
                                    Value := $FF
                                  else
                                    Value := 0;
                                Write_Pixel( Column, Row, Value, Value, Value, $FF );
                                Inc( Column );
                              End;
                            Inc( Buffer_Index );
                          End;
                       { Adjust progress }
                        Inc( Progress, Amount );
                      End;
                  End;
                1: { RGB color map }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Color mapped B/W image' );
                   {$EndIf}
                    Buffer_Index := 1;
                    For Row := 1 to Image_Height do
                      Begin
                        Column := 1;
                       { Decode the row }
                        For Column_Index := 1 to Use_Width do
                          Begin
                            Buffer_Value := Buffer^[ Buffer_Index ];
                           { Seperate the bits }
                            For Buffer_Bit := 0 to 7 do
                              Begin
                                If ( Buffer_Value and Bit1Mask[ Buffer_Bit ] ) = 0
                                  then
                                    Value := 0
                                  else
                                    Value := 1;
                               { Map the color }
                                With Color_Map[ Value ] do
                                  Write_Pixel( Column, Row, Red, Blue, Green, $FF );
                                Inc( Column );
                              End;
                            Inc( Buffer_Index );
                          End;
                       { Adjust progress }
                        Inc( Progress, Amount );
                      End;
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': No idea how to proceed' );
                   {$EndIf}
                  End;
              End; {case}
            End;
          8:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 8 bits per pixel' );
             {$EndIf}
             { Determine the width needed }
              Use_Width := Word_Alignment( Image_Width );
             { Determine size of buffer needed }
              Buffer_Length := Use_Width * Image_Height;
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_RLE_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Decode the image as a whole }
              My_Result := Load_RLE( File_Pointer^, Buffer^, Buffer_Length );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                   {$EndIf}
                  End;
             { Set the progress }
              Progress := $5FFF;
              Amount := $9FFF div Image_Height;
             { Convert the values depending on color map type }
              Case Color_Map_Type of
                0: { No color map }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Grayscaled image' );
                   {$EndIf}
                    Buffer_Index := 1;
                    For Row := 1 to Image_Height do
                      Begin
                       { Convert the row }
                        For Column := 1 to Use_Width do
                          Begin
                            Value := Buffer^[ Buffer_Index ];
                            Write_Pixel( Column, Row, Value, Value, Value, $FF );
                            Inc( Buffer_Index );
                          End;
                       { Adjust progress }
                        Inc( Progress, Amount );
                      End;
                  End;
                1: { RGB color map }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Color mapped image' );
                   {$EndIf}
                    Buffer_Index := 1;
                    For Row := 1 to Image_Height do
                      Begin
                       { Convert the row }
                        For Column := 1 to Use_Width do
                          Begin
                            Value := Buffer^[ Buffer_Index ];
                            With Color_Map[ Value ] do
                              Write_Pixel( Column, Row, Red, Blue, Green, $FF );
                            Inc( Buffer_Index );
                          End;
                       { Adjust progress }
                        Inc( Progress, Amount );
                      End;
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': No idea how to proceed' );
                   {$EndIf}
                  End;
              End; {case}
            End;
          24:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 24 bits per pixel' );
             {$EndIf}
             { Determine size of buffer needed }
              Use_Width := Word_Alignment( Image_Width * 3 );
              Buffer_Length := Use_Width * Image_Height;
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_RLE_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Decode the image as a whole }
              My_Result := Load_RLE( File_Pointer^, Buffer^, Buffer_Length );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                   {$EndIf}
                  End;
             { Set the progress }
              Progress := $5FFF;
             { Put the pixels in the image }
              Amount := $9FFF div Image_Height;
              Buffer_Index := 1;
             { For each row }
              For Row := 1 to Image_Height do
                Begin
                  Column_Index := Buffer_Index;
                 { Convert line to image }
                  For Column := 1 to Image_Width do
                    Begin
                     { Write the pixel }
                      Write_Pixel( Column, Row, Buffer^[ Column_Index + 2 ],
                                   Buffer^[ Column_Index ], Buffer^[ Column_Index + 1 ], $FF );
                     { Set up for next column }
                      Inc( Column_Index, 3 );
                    End;
                 { Update the progess }
                  Inc( Progress, Amount );
                 { Set up for next row }
                  Inc( Buffer_Index, Use_Width );
                End;
            End;
          32:
            Begin
{ This is untested due to lack of test samples }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 32 bits per pixel' );
             {$EndIf}
             { Determine size of buffer needed }
              Use_Width := Word_Alignment( Image_Width * 4 );
              Buffer_Length := Use_Width * Image_Height;
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_RLE_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Decode the image as a whole }
              My_Result := Load_RLE( File_Pointer^, Buffer^, Buffer_Length );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Load_RLE error', My_Result );
                   {$EndIf}
                  End;
             { Set the progress }
              Progress := $5FFF;
             { Put the pixels in the image }
              Amount := $9FFF div Image_Height;
              Buffer_Index := 1;
             { For each row }
              For Row := 1 to Image_Height do
                Begin
                  Column_Index := Buffer_Index;
                 { Convert line to image }
                  For Column := 1 to Image_Width do
                    Begin
                     { Write the pixel }
                      Write_Pixel( Column, Row, Buffer^[ Column_Index + 2 ],
                                   Buffer^[ Column_Index ], Buffer^[ Column_Index + 1 ], $FF );
                     { Set up for next column }
                      Inc( Column_Index, 4 );
                    End;
                 { Update the progess }
                  Inc( Progress, Amount );
                 { Set up for next row }
                  Inc( Buffer_Index, Use_Width );
                End;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Dump the buffer }
        If Buffer <> Nil
          then
            FreeMem_Lock( Buffer, Buffer_Length );
       { Set the return value }
        Read_RLE_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read 1 bit image.

    This method attempts to read in a 1 bit
    uncompressed image from the file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_1Bit_Image( Var Buffer: Memory_Pointer_Type; Var Buffer_Length: Word_Type;
                                           Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_1Bit_Image';
      Var
        Row,
        Column,
        Buffer_Bit,
        Buffer_Index: Word_Type;
        My_Result: Integer_Type;
        Amount: Word;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Invalid_Structure;
       { Determine size of buffer needed }
        Buffer_Length := Word_Alignment( ( Image_Width + 7 ) div 8 );
       { Allocate the memory }
        GetMem_Lock( Buffer, Buffer_Length );
       { Check the allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
             {$EndIf}
              Read_1Bit_Image := Out_Of_Memory;
              Exit;
            End;
       { Determine the progress update amount }
        Amount := $FFFF div Image_Height;
       { For each row }
        For Row := 1 to Image_Height do
          Begin
           { Read the line }
            My_Result := File_Read( File_Pointer^, Buffer^, Buffer_Length );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_1Bit_Image := My_Result;
                  Exit;
                End;
           { Convert line to image }
            Case Color_Map_Type of
              0: { No color map }
                Begin
                 { This is a basic B/W image }
                  For Column := 1 to Image_Width do
                    Begin
                      Buffer_Index := ( Column + 7 ) div 8;
                      Buffer_Bit := ( Column + 7 ) mod 8;
                      If ( Buffer^[ Buffer_Index ] and Bit1Mask[ Buffer_Bit ] ) <> 0
                        then
                          Value := 0
                        else
                          Value := $FF;
                      Write_Pixel( Column, Row, Value, Value, Value, $FF );
                    End;
                End;
              1: { RGB color map }
                Begin
                 { This is a color mapped B/W image }
                  For Column := 1 to Image_Width do
                    Begin
                      Buffer_Index := ( Column + 7 ) div 8;
                      Buffer_Bit := ( Column + 7 ) mod 8;
                      If ( Buffer^[ Buffer_Index ] and Bit1Mask[ Buffer_Bit ] ) <> 0
                        then
                          Value := 0
                        else
                          Value := 1;
                      With Color_Map[ Value ] do
                        Write_Pixel( Column, Row, Red, Blue, Green, $FF );
                    End;
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': No idea how to proceed' );
                 {$EndIf}
                End;
            End; {case}
           { Update the progess }
            Inc( Progress, Amount );
          End;
       { Set the return value }
        Read_1Bit_Image := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read 8 bit image.

    This method attempts to read in a 8 bit
    uncompressed image from the file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_8Bit_Image( Var Buffer: Memory_Pointer_Type; Var Buffer_Length: Word_Type;
                                           Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_8Bit_Image';
      Var
        Row,
        Column: Word_Type;
        My_Result: Integer_Type;
        Amount: Word;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Invalid_Structure;
       { Determine size of buffer needed }
        Buffer_Length := Word_Alignment( Image_Width );
       { Allocate the memory }
        GetMem_Lock( Buffer, Buffer_Length );
       { Check the allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
             {$EndIf}
              Read_8Bit_Image := Out_Of_Memory;
              Exit;
            End;
       { Determine the progress update amount }
        Amount := $FFFF div Image_Height;
       { For each row }
        For Row := 1 to Image_Height do
          Begin
           { Read the line }
            My_Result := File_Read( File_Pointer^, Buffer^, Buffer_Length );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_8Bit_Image := My_Result;
                  Exit;
                End;
           { Convert line to image }
            Case Color_Map_Type of
              0: { No color map }
                Begin
                 { This is a grayscale image }
                  For Column := 1 to Image_Width do
                    Begin
                      Value := Buffer^[ Column ];
                      Write_Pixel( Column, Row, Value, Value, Value, $FF );
                    End;
                End;
              1: { RGB color map }
                Begin
                 { This is a color indexed image }
                  For Column := 1 to Image_Width do
                    Begin
                      Value := Buffer^[ Column ];
                      With Color_Map[ Value ] do
                        Write_Pixel( Column, Row, Red, Blue, Green, $FF );
                    End;
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': No idea how to proceed' );
                 {$EndIf}
                End;
            End; {case}
           { Update the progess }
            Inc( Progress, Amount );
          End;
       { Set the return value }
        Read_8Bit_Image := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read raw image.

    This method attempts to read in a raw/
    uncompressed image from the file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_Raw_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_Raw_Image';
      Var
        Buffer: Memory_Pointer_Type;
        Row,
        Column,
        Buffer_Index,
        Buffer_Length: Word_Type;
        My_Result: Integer_Type;
        Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize values }
        Buffer := Nil;
        Progress := 0;
        My_Result := 0;
        Buffer_Length := 0;
       { Determine how to proceed }
        Case Bits_Per_Pixel of
          1:
            My_Result := Read_1Bit_Image( Buffer, Buffer_Length, Progress );
          8:
            My_Result := Read_8Bit_Image( Buffer, Buffer_Length, Progress );
          24:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 24 bits per pixel' );
             {$EndIf}
             { Determine size of buffer needed }
              Buffer_Length := Word_Alignment( Image_Width * 3 );
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Raw_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Determine the progress update amount }
              Amount := $FFFF div Image_Height;
             { For each row }
              For Row := 1 to Image_Height do
                Begin
                 { Read the line }
                  My_Result := File_Read( File_Pointer^, Buffer^, Buffer_Length );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        Read_Raw_Image := My_Result;
                        FreeMem_Lock( Buffer, Buffer_Length );
                        Exit;
                      End;
                 { Convert line to image }
                  Buffer_Index := 1;
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Row, Buffer^[ Buffer_Index + 2 ],
                                   Buffer^[ Buffer_Index ], Buffer^[ Buffer_Index + 1 ], $FF );
                      Inc( Buffer_Index, 3 );
                    End;
                 { Update the progess }
                  Inc( Progress, Amount );
                End;
            End;
          32:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 32 bits per pixel' );
             {$EndIf}
{ This is untested due to lack of test samples }
             { Determine size of buffer needed }
              Buffer_Length := Word_Alignment( Image_Width * 4 );
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_Raw_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Determine the progress update amount }
              Amount := $FFFF div Image_Height;
             { For each row }
              For Row := 1 to Image_Height do
                Begin
                 { Read the line }
                  My_Result := File_Read( File_Pointer^, Buffer^, Buffer_Length );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        Read_Raw_Image := My_Result;
                        FreeMem_Lock( Buffer, Buffer_Length );
                        Exit;
                      End;
                 { Convert line to image }
                  Buffer_Index := 1;
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Row, Buffer^[ Buffer_Index + 2 ],
                                   Buffer^[ Buffer_Index ], Buffer^[ Buffer_Index + 1 ], $FF );
                      Inc( Buffer_Index, 4 );
                    End;
                 { Update the progess }
                  Inc( Progress, Amount );
                End;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Dump the buffer }
        If Buffer <> Nil
          then
            FreeMem_Lock( Buffer, Buffer_Length );
       { Set the return value }
        Read_Raw_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Read RGB image.

    This method attempts to read in a RGB/
    uncompressed image from the file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Read_RGB_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Read_RGB_Image';
      Var
        Buffer: Memory_Pointer_Type;
        Row,
        Column,
        Buffer_Index,
        Buffer_Length: Word_Type;
        My_Result: Integer_Type;
        Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize values }
        Buffer := Nil;
        Progress := 0;
        My_Result := 0;
        Buffer_Length := 0;
       { Determine how to proceed }
        Case Bits_Per_Pixel of
          1:
            My_Result := Read_1Bit_Image( Buffer, Buffer_Length, Progress );
          8:
            My_Result := Read_8Bit_Image( Buffer, Buffer_Length, Progress );
          24:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 24 bits per pixel' );
             {$EndIf}
             { Determine size of buffer needed }
              Buffer_Length := Word_Alignment( Image_Width * 3 );
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_RGB_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Determine the progress update amount }
              Amount := $FFFF div Image_Height;
             { For each row }
              For Row := 1 to Image_Height do
                Begin
                 { Read the line }
                  My_Result := File_Read( File_Pointer^, Buffer^, Buffer_Length );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        Read_RGB_Image := My_Result;
                        FreeMem_Lock( Buffer, Buffer_Length );
                        Exit;
                      End;
                 { Convert line to image }
                  Buffer_Index := 1;
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Row, Buffer^[ Buffer_Index ],
                                   Buffer^[ Buffer_Index + 2 ], Buffer^[ Buffer_Index + 1 ], $FF );
                      Inc( Buffer_Index, 3 );
                    End;
                 { Update the progess }
                  Inc( Progress, Amount );
                End;
            End;
          32:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': 32 bits per pixel' );
             {$EndIf}
{ This is untested due to lack of test samples }
             { Determine size of buffer needed }
              Buffer_Length := Word_Alignment( Image_Width * 4 );
             { Allocate the memory }
              GetMem_Lock( Buffer, Buffer_Length );
             { Check the allocation }
              If Buffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Read_RGB_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Determine the progress update amount }
              Amount := $FFFF div Image_Height;
             { For each row }
              For Row := 1 to Image_Height do
                Begin
                 { Read the line }
                  My_Result := File_Read( File_Pointer^, Buffer^, Buffer_Length );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        Read_RGB_Image := My_Result;
                        FreeMem_Lock( Buffer, Buffer_Length );
                        Exit;
                      End;
                 { Convert line to image }
                  Buffer_Index := 1;
                  For Column := 1 to Image_Width do
                    Begin
                      Write_Pixel( Column, Row, Buffer^[ Buffer_Index ],
                                   Buffer^[ Buffer_Index + 2 ], Buffer^[ Buffer_Index + 1 ], $FF );
                      Inc( Buffer_Index, 4 );
                    End;
                 { Update the progess }
                  Inc( Progress, Amount );
                End;
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Dump the buffer }
        If Buffer <> Nil
          then
            FreeMem_Lock( Buffer, Buffer_Length );
       { Set the return value }
        Read_RGB_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Decoder Type - Read Image.

    This function attempts to read in
    the image. It returns zero if
    successful, otherwise an error code.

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
        My_Result := Unsupported_Format;
        Case Image_Type of
          0 .. 1: {Raw}
            My_Result := Read_Raw_Image( Progress );
          2: { RLE encoded }
            My_Result := Read_RLE_Image( Progress );
          3: { RGB colors }
            My_Result := Read_RGB_Image( Progress );
          4: { TIFF format }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': TIFF format' );
             {$EndIf}
            End;
          5: { IFF format }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': IFF format' );
             {$EndIf}
            End;
        End; {case}
       { Set return code }
        Read_Image := My_Result;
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
        If ( My_Result = 0 ) and ( Color_Map_Type <> 0 )
          then
            My_Result := Read_ColorMap;
        If My_Result = 0
          then
            My_Result := Read_Image( Progress );
       { Set the return value }
        Decode_Image := My_Result;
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
    WriteOut( 'PicRasCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicRasCr.Txt', 'Unit starting' );
   {$EndIf}
   { Check for proper element sizes }
    If SizeOf( File_Header ) <> 32
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'File_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'File_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicRasCr: File_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicRasCr started' );
   {$EndIf}
  End.


