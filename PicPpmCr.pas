(*****************************************************************************

  Picture Ppm Core.
    Unit version 1.00

  This unit contains structures and routines used for reading of PBM, PGM &
    PPM type image files.

  Features:
    - Use of objects decrease discrepencies, but increases code size.

  Limitations:
    - Only extracts first image from the file as I understand there can be
      more than one.
    - Currently only supports maximum values up to 65535.

  Notes:
    - I'm not sure if I understood the image formats correctly, so I wrote
      my code to work with the file samples I had on hand.

  Versions
    1.00 - original version.

  Authors:
    Paul Renaud - 2022.

  Dedication:
    Dedicated To the memory of St. Isidore.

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

Unit PicPpmCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlays & Numerical co-processor }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Type
     { This defines the base image header - DO NOT CHANGE! }
      PPM_Header = packed Array[ 1 .. 2 ] of Char;

     { This defines the base decoder object type }
      PPM_Decoder_Type = Object( Decoder_Base_Type )
                           My_Width,
                           My_Height,
                           Maximum_Value: Word;
                           Encoding_Style: Encoding_Type;
                           Function  Decode_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Read_Header( Var Infile: File ): Integer_Type;
                           Procedure SetUp;
                          { These methods must be overridden }
                           Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                           Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                          private
                           Header: PPM_Header;
                           Function Read_PBM_Binary( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function Read_PBM_ASCII( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function Read_PGM_Binary( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function Read_PGM_ASCII( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function Read_PPM_Binary( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function Read_PPM_ASCII( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function Read_Value( Var Infile: File; Var Value: Word ): Integer_Type;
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
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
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

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  PPM decoder type - Setup.

    This procedure sets up the PPM decoder.

*************************************************)

    Procedure PPM_Decoder_Type.SetUp;
      Const
        Title = 'PPM_Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Width := 0;
        My_Height := 0;
        FillChar( Header, SizeOf( Header ), #0 );
        Maximum_Value := 1;
        Encoding_Style := Unknown;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Allocate Image.

    This function is called to allocate the image
    memory.  It MUST be overridden by descendent
    objests!

*************************************************)

    Function PPM_Decoder_Type.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PPM_Decoder_Type.Allocate_Image called!' );
       {$EndIf}
       { Set the return code }
        Allocate_Image := Invalid_Function;
      End;

(*************************************************

  Procedure:  PPM decoder type - Write pixel.

    This procedure is called to write the pixel in
    the final image in color mode.  It MUST be
    overriden by descendent objects!

*************************************************)

    Procedure PPM_Decoder_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PPM_Decoder_Type.Write_Pixel called!' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Read value.

  This function attempts to read in a word value
  from the file.  It returns zero if successful,
  otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Read_Value( Var Infile: File; Var Value: Word ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_Value';
      Var
        My_Result: Integer_Type;
       {$IfDef SpeedPascal}
        String_Result: Integer;
       {$Else}
        String_Result: Integer_Type;
       {$EndIf}
        My_String: String;
        Character,
        String_Length: Byte;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_Value := 0;
       { We're going to skip any whitespace }
        Done := False;
        Repeat
          My_Result := File_Read( Infile, Character, 1 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
               {$EndIf}
                Read_Value := My_Result;
                Exit;
              End;
          Case Character of
            8, 10, 13, 32:
              Begin
               { This is standard whitespace so we ignore it }
                Done := False;
              End;
            35:
              Begin
               { This starts a comment, we'll ignore everything else until we hit eol }
                Repeat
                 { Read in the next character }
                  My_Result := File_Read( Infile, Character, 1 );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                       {$EndIf}
                        Read_Value := My_Result;
                        Exit;
                      End;
                  { We'll keep reading until we reach the end of the line }
                Until Character in [ 10, 13 ]
              End;
            Ord( '0' ) .. Ord( '9' ):
              Begin
               { Hit the beginning of the number portion of the line }
                Done := True;
              End;
          End; {case}
        Until Done;
       { Now we finish the number string }
        My_String := Char( Character );
        String_Length := 1;
        Done := False;
        Repeat
         { Read in the next character }
          My_Result := File_Read( Infile, Character, 1 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
               {$EndIf}
                Read_Value := My_Result;
                Exit;
              End;
         { If it's a valid number character, add it to the string }
          Case Character of
            Ord( '0' ) .. Ord( '9' ):
              Begin
                My_String := My_String + Char( Character );
                Inc( String_Length );
              End;
            else
              Done := True;
          End; {case}
        Until Done or ( String_Length > 10 );
       { Convert the string into a integer value }
        Val( My_String, Value, String_Result );
       { Check for error }
        If String_Result <> 0
          then
            Read_Value := Invalid_Format;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Read Header.

    This section reads in the PPM image file
    header.  It checks the format to see if it's
    supported.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Read_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read header }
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
       { Check header }
        If Header[ 1 ] <> 'P'
          then
            My_Result := Invalid_Format
          else
            Case Header[ 2 ] of
              '1' .. '6':
                Begin
                 { Read in the width }
                  My_Result := Read_Value( Infile, My_Width );
                 { Read in the height }
                  If My_Result = 0
                    then
                      My_Result := Read_Value( Infile, My_Height );
                 { Read in the maximum value }
                  If ( My_Result = 0 ) and ( Header[ 2 ] in [ '2', '3', '5', '6' ] )
                    then
                      My_Result := Read_Value( Infile, Maximum_Value );
                End;
              else
                My_Result := Invalid_Format;
            End; {case}
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Read PBM Ascii.

    This function attempts to read in a Ascii
    version of the PBM image file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Read_PBM_ASCII( Var Infile: File; Var Progress: Word  ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_PBM_ASCII';
      Var
        Row,
        Column: Word_Type;
        My_Result: Integer_Type;
        Pixel_Value: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_PBM_ASCII := 0;
       { Set the style }
        Encoding_Style := PBM;
       { Read the rows }
        For Row := 1 to My_Height do
          Begin
           { Read in the columns }
            For Column := 1 to My_Width do
              Begin
               { Read in the pixel value }
                My_Result := Read_Value( Infile, Pixel_Value );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Read_Value error', My_Result );
                     {$EndIf}
                      Read_PBM_ASCII := My_Result;
                      Exit;
                    End;
               { Write the pixel value into the image }
                Case Pixel_Value of
                  0:
                    Write_Pixel( Column, Row, $FF, $FF, $FF, $FF );
                  1:
                    Write_Pixel( Column, Row, $0, $0, $0, $FF );
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Pixel value out of range' );
                     {$EndIf}
                      Read_PBM_ASCII := Out_Of_Range;
                      Exit;
                    End;
                End; {case}
              End;
           { Update progress amount }
            Update_Progress( Progress, Calculate_Progress( Row, My_Height ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Read PBM Binary.

    This function attempts to read in the binary
    version of the PBM image file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Read_PBM_Binary( Var Infile: File; Var Progress: Word  ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_PBM_Binary';
      Var
        Row: Word_Type;
        My_Result: Integer_Type;
        Line_Width: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_PBM_Binary := 0;
       { Determine the line width }
        Line_Width := ( My_Width + 7 ) div 8;
       { Set the style }
        Encoding_Style := PBM;
       { For each row... }
        For Row := 1 to My_Height do
          Begin
           { Read the row }
            My_Result := Read_Row_Of_Bits_Inverse( Infile, Line_Width, Row );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_Row_Of_Bits_Inverse error', My_Result );
                 {$EndIf}
                  Read_PBM_Binary := My_Result;
                  Exit;
                End;
           { Update progress amount }
            Update_Progress( Progress, Calculate_Progress( Row, My_Height ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Ppm decoder type - Read PGM Ascii.

    This function attempts to read in an image
    file type of pgm or a grayscale image.  It
    returns zero if successfull, otherwise an
    error code.

*************************************************)

    Function PPM_Decoder_Type.Read_PGM_ASCII( Var Infile: File; Var Progress: Word  ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_PGM_ASCII';
      Var
        Calculation_Holder: LongInt;
        Row,
        Column: Word_Type;
        My_Result: Integer_Type;
        Value: Word;
        Use_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the style }
        Encoding_Style := PGM;
       { Set default return value }
        Read_PGM_ASCII := 0;
       { Read in the rows }
        For Row := 1 to My_Height do
          Begin
           { Read in the columns }
            For Column := 1 to My_Width do
              Begin
               { Read the pixel value from the file }
                My_Result := Read_Value( Infile, Value );
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, Read_Value error', My_Result );
                     {$EndIf}
                      Read_PGM_ASCII := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PGM_ASCII := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Use_Value := Byte( Calculation_Holder );
               { Write the pixel }
                Write_Pixel( Column, Row, Use_Value, Use_Value, Use_Value, $FF );
              End;
           { Update progress amount }
            Update_Progress( Progress, Calculate_Progress( Row, My_Height ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Ppm decoder type - Read PGM Binary.

    This function attempts to read in an image
    file type of pgm or a grayscale image.  It
    returns zero if successfull, otherwise an
    error code.

*************************************************)

    Function PPM_Decoder_Type.Read_PGM_Binary( Var Infile: File; Var Progress: Word  ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_PGM_Binary';
      Var
        Calculation_Holder: LongInt;
        Row,
        Column: Word_Type;
        My_Result: Integer_Type;
        Value: Word;
        Use_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the style }
        Encoding_Style := PGM;
       { Set default return value }
        Read_PGM_Binary := 0;
       { Read in the rows }
        For Row := 1 to My_Height do
          Begin
           { Read in the columns }
            For Column := 1 to My_Width do
              Begin
               { Read the pixel value from the file }
                If Maximum_Value > 255
                  then
                    My_Result := File_Read( Infile, Value, 2 )
                  else
                    Begin
                      My_Result := File_Read( Infile, Use_Value, 1 );
                      Value := Use_Value;
                    End;
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, File_Read error', My_Result );
                     {$EndIf}
                      Read_PGM_Binary := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PGM_Binary := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Use_Value := Byte( Calculation_Holder );
               { Write the pixel }
                Write_Pixel( Column, Row, Use_Value, Use_Value, Use_Value, $FF );
              End;
           { Update progress amount }
            Update_Progress( Progress, Calculate_Progress( Row, My_Height ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Read PPM Ascii.

    This function attempts to read in a PPM image
    file into the image.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Read_PPM_ASCII( Var Infile: File; Var Progress: Word  ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_PPM_ASCII';
      Var
        Calculation_Holder: LongInt;
        Row,
        Column: Word_Type;
        My_Result: Integer_Type;
        Value: Word;
        Red_Value,
        Blue_Value,
        Green_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the style }
        Encoding_Style := PPM;
       { Set default return code }
        Read_PPM_ASCII := 0;
       { Read in the rows }
        For Row := 1 to My_Height do
          Begin
           { Read in the columns }
            For Column := 1 to My_Width do
              Begin
               { Read the red pixel value from the file }
                My_Result := Read_Value( Infile, Value );
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, Read_Value error', My_Result );
                     {$EndIf}
                      Read_PPM_ASCII := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PPM_ASCII := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Red_Value := Byte( Calculation_Holder );
               { Read the Green pixel value from the file }
                My_Result := Read_Value( Infile, Value );
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, Read_Value error', My_Result );
                     {$EndIf}
                      Read_PPM_ASCII := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PPM_ASCII := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Green_Value := Byte( Calculation_Holder );
               { Read the Blue pixel value from the file }
                My_Result := Read_Value( Infile, Value );
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, Read_Value error', My_Result );
                     {$EndIf}
                      Read_PPM_ASCII := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PPM_ASCII := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Blue_Value := Byte( Calculation_Holder );
               { Write the pixel }
                Write_Pixel( Column, Row, Red_Value, Blue_Value, Green_Value, $FF );
              End;
           { Update progress amount }
            Update_Progress( Progress, Calculate_Progress( Row, My_Height ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Read PPM Binary.

    This function attempts to read in a PPM image
    file into the image.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Read_PPM_Binary( Var Infile: File; Var Progress: Word  ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Read_PPM_Binary';
      Var
        Calculation_Holder: LongInt;
        Row,
        Column: Word_Type;
        My_Result: Integer_Type;
        Value: Word;
        Use_Value,
        Red_Value,
        Blue_Value,
        Green_Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the style }
        Encoding_Style := PPM;
       { Set default return code }
        Read_PPM_Binary := 0;
       { Read in the rows }
        For Row := 1 to My_Height do
          Begin
           { Read in the columns }
            For Column := 1 to My_Width do
              Begin
               { Read the red pixel value from the file }
                If Maximum_Value > 255
                  then
                    My_Result := File_Read( Infile, Value, 2 )
                  else
                    Begin
                      My_Result := File_Read( Infile, Use_Value, 1 );
                      Value := Use_Value;
                    End;
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, File_Read error', My_Result );
                     {$EndIf}
                      Read_PPM_Binary := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PPM_Binary := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the red value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Red_Value := Byte( Calculation_Holder );
               { Read the green pixel value from the file }
                If Maximum_Value > 255
                  then
                    My_Result := File_Read( Infile, Value, 2 )
                  else
                    Begin
                      My_Result := File_Read( Infile, Use_Value, 1 );
                      Value := Use_Value;
                    End;
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, File_Read error', My_Result );
                     {$EndIf}
                      Read_PPM_Binary := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PPM_Binary := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the green value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Green_Value := Byte( Calculation_Holder );
               { Read the blue pixel value from the file }
                If Maximum_Value > 255
                  then
                    My_Result := File_Read( Infile, Value, 2 )
                  else
                    Begin
                      My_Result := File_Read( Infile, Use_Value, 1 );
                      Value := Use_Value;
                    End;
               { Check for read error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' Exiting, File_Read error', My_Result );
                     {$EndIf}
                      Read_PPM_Binary := My_Result;
                      Exit;
                    End;
               { Check the value }
                If Value > Maximum_Value
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' Exiting, Pixel value exceeds Maximum!' );
                     {$EndIf}
                      Read_PPM_Binary := Out_Of_Range;
                      Exit;
                    End;
               { Calculate the blue value }
                Calculation_Holder := Value;
                Calculation_Holder := Calculation_Holder * 255 div Maximum_Value;
                Blue_Value := Byte( Calculation_Holder );
               { Write the pixel }
                Write_Pixel( Column, Row, Red_Value, Blue_Value, Green_Value, $FF );
              End;
           { Update progress amount }
            Update_Progress( Progress, Calculate_Progress( Row, My_Height ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PPM decoder type - Decode image.

    This function attemtps to try to identify
    which type the image is and will attempt to
    decode it.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PPM_Decoder_Type.Decode_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'PPM_Decoder_Type.Decode_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the progress }
        Progress := 0;
       { Read in the header }
        My_Result := Read_Header( Infile );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Header error', My_Result );
             {$EndIf}
              Decode_Image := My_Result;
              Exit;
            End;
       { Let's set up the image }
        My_Result := Allocate_Image( My_Width, My_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Image error', My_Result );
             {$EndIf}
              Decode_Image := My_Result;
              Exit;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Width is', My_Width );
              TWriteLnInt( Trace_File, Title + ' Height is', My_Height );
              TWriteLnInt( Trace_File, Title + ' Maximum is', Maximum_Value );
             {$EndIf}
             { Indicate the progress }
              Progress := 1;
            End;
       { Read the image }
        Case Header[ 2 ] of
          '1':
            My_Result := Read_PBM_ASCII( Infile, Progress );
          '2':
            My_Result := Read_PGM_ASCII( Infile, Progress );
          '3':
            My_Result := Read_PPM_ASCII( Infile, Progress );
          '4':
            My_Result := Read_PBM_Binary( Infile, Progress );
          '5':
            My_Result := Read_PGM_Binary( Infile, Progress );
          '6':
            My_Result := Read_PPM_Binary( Infile, Progress );
          else
            My_Result := Unsupported_Format;
        End; {Case}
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
    Verify the structure sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicPpmCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicPPMCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( PPM_Header ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PPM_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'PPM_Header size error', SizeOf( PPM_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPpmCr: PPM_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicPpmCr started' );
   {$EndIf}
  End.



