(*****************************************************************************

  Picture Img/GEM Core.
    Unit version 1.00

  This unit contains structures and routines used for reading IMG/GEM type
    image files or what usually has the Img extention.

  Features:
    Use of objects decrease discrepencies, but increases code size.
    Currently only supports b/w and 16 color image files.

  Limitations:
    Currently, I have only access to 1 bit & 4 bit images, so currently this
    unit can only decode those types.

  Notes:
    Finding info about this format is difficult, so this unit is unfinished.

  Versions
    1.00 - original version.

  Authors:
    Paul Renaud - 2022.

  Dedication:
    In the memory of St. Peter.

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

Unit PicImgCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlays & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Type
     { This defines the base decoder object type }
      IMG_Decoder_Type = Object( Decoder_Base_Type )
                           Planes,
                           My_Width,
                           My_Height,
                           Palette_Size,
                           Bit_Image_Flag: Word;
                           Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                           Function  Decode_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Read_Header( Var Infile: File ): Integer_Type;
                           Procedure SetUp;
                           Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                           Procedure Write_Pixel_Byte( X, Y: LongInt; Value: Byte ); virtual;
                          private
                           Row: Integer_Type;
                           Buffer_Index: Word_Type;
                           PLength,
                           Line_Width,
                           Update_Amount: Word;
                           Scanline_Repeat_Value: Byte;
                           Procedure Buffer_Dump( Var Buffer: Memory_Type; Var Progress: Word );
                           Procedure Convert_4Bit_Line( Var Bytes1, Bytes2, Bytes3, Bytes4; Size: Word );
                           Function  Pattern_Or_ScanLine_Run( Var Infile: File; Var Buffer: Memory_Type ): Integer_Type;
                           Function  Pattern_Run( Var Infile: File; Amount: Word_Type; Var Buffer: Memory_Type ): Integer_Type;
                           Function  Read_Palette( Var Infile: File ): Integer_Type;
                           Function  Read_1bit_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Read_4bit_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  ScanLine_Run( Var Infile: File; Var Buffer: Memory_Type ): Integer_Type;
                           Function  Solid_Run( Var Infile: File; Code: Byte; Var Buffer: Memory_Type ): Integer_Type;
                           Function  Uncompressed_Run( Var Infile: File; Var Buffer: Memory_Type ): Integer_Type;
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

    Const
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

    Type
     { This defines the standard GEM/IMG image header - DO NOT CHANGE! }
      IMG_Header = packed Record
                     Version,
                     Header_Size,
                     Number_Of_Planes,
                     Pattern_Length,
                     Pixel_Width,
                     Pixel_Height,
                     Image_Width,
                     Image_Height: Word;
                   End;

    Const
     { This defines the palette for the colored images }
      Palette16: Array[ 0 .. 15 ] of Color_Element =
         ( ( Red:$FF; Green:$FF; Blue:$FF ), { White }
           ( Red:$7F; Green:$7F; Blue:$7F ), { Gray }
           ( Red:$00; Green:$00; Blue:$FF ), { Blue }
           ( Red:$00; Green:$00; Blue:$AC ), { Dark Blue }
           ( Red:$00; Green:$FF; Blue:$00 ), { Green }
           ( Red:$00; Green:$AC; Blue:$00 ), { Dark Green }
           ( Red:$00; Green:$FF; Blue:$FF ), { Cyan }
           ( Red:$00; Green:$AC; Blue:$AC ), { Dark Cyan }
           ( Red:$FF; Green:$00; Blue:$00 ), { Red }
           ( Red:$AC; Green:$00; Blue:$00 ), { Dark Red }
           ( Red:$FF; Green:$00; BLue:$FF ), { Magenta }
           ( Red:$AC; Green:$00; Blue:$AC ), { Dark Magenta }
           ( Red:$FF; Green:$FF; Blue:$00 ), { Yellow }
           ( Red:$AC; Green:$AC; Blue:$00 ), { Dark Yellow }
           ( Red:$C0; Green:$C0; Blue:$C0 ), { Light Gray }
           ( Red:$00; Green:$00; Blue:$00 ) ); { Black }

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Img decoder type - Setup.

    This procedure sets up the Img decoder.

*************************************************)

    Procedure Img_Decoder_Type.SetUp;
      Const
        Title = 'Img_Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Width := 0;
        My_Height := 0;
        Palette_Size := 0;
        Line_Width := 0;
        Bit_Image_Flag := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Allocate Image.

    This function is called to allocate the image
    memory.  It MUST be overridden by descendent
    objests!

*************************************************)

    Function Img_Decoder_Type.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Img_Decoder_Type.Allocate_Image called!' );
       {$EndIf}
       { Set the return code }
        Allocate_Image := Invalid_Function;
      End;

(*************************************************

  Procedure:  Img decoder type - Write pixel.

    This procedure is called to write the pixel in
    the final image in color mode.  It MUST be
    overriden by descendent objects!

*************************************************)

    Procedure Img_Decoder_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Img_Decoder_Type.Write_Pixel called!' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Img decoder type - Write pixel byte.

    This procedure is called to write the pixel in
    the final image in B/W mode.  It reverses the
    color values.

*************************************************)

    Procedure Img_Decoder_Type.Write_Pixel_Byte( X, Y: LongInt; Value: Byte );
      Begin
        If Value = 0
          then
            Write_Pixel( X, Y, $FF, $FF, $FF, $FF )
          else
            Write_Pixel( X, Y, $0, $0, $0, $FF );
      End;

(*************************************************

  Function:  Img decoder type - Read Header.

    This section reads in the Img image file
    header.  It checks the format to see if it's
    supported.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Img_Decoder_Type.Read_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
        Header: Img_Header;
        BitImageFlag: Word;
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
        With Header do
          Begin
            SwapWord( Version, NeedSwap );
            SwapWord( Header_Size, NeedSwap );
            SwapWord( Number_Of_Planes, NeedSwap );
            SwapWord( Pattern_Length, NeedSwap );
            SwapWord( Pixel_Width, NeedSwap );
            SwapWord( Pixel_Height, NeedSwap );
            SwapWord( Image_Width, NeedSwap );
            SwapWord( Image_Height, NeedSwap );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': Version is', Version );
            TWriteLnInt( Trace_FIle, Title + ': Header size is', Header_Size );
            TWriteLnInt( Trace_File, Title + ': Number of Planes is', Number_Of_Planes );
            TWriteLnInt( Trace_FIle, Title + ': Pattern is', Pattern_Length );
            TWriteLnInt( Trace_FIle, Title + ': Pixel width is', Pixel_WIdth );
            TWriteLnInt( Trace_FIle, Title + ': Pixel height is', Pixel_Height );
            TWriteLnInt( Trace_FIle, Title + ': Image width is', Image_Width );
            TWriteLnInt( Trace_File, Title + ': Image height is', Image_Height );
           {$EndIf}
{            If ( Version = 1 ) or ( Pattern_Length in [ 1 .. 8 ] ) }
            If ( Version = 1 ) or ( ( Pattern_Length > 0 ) and ( Pattern_Length < 9 ) )
              then
                Begin
                  My_Width := Image_Width;
                  My_Height := Image_Height;
                  Planes := Number_Of_Planes;
                  PLength := Pattern_Length;
                  Case Header_Size of
                    0 .. 7:
                      My_Result := Invalid_Structure;
                    8:
                      My_Result := 0;
                    9:
                      Begin
                        My_Result := File_Read( Infile, BitImageFlag, 2 );
                        SwapWord( BitImageFlag, NeedSwap );
                        Bit_Image_Flag := BitImageFlag;
                       {$IfDef Trace}
                        TWriteLnInt( Trace_FIle, Title + ': Bit Image Flag is', Bit_Image_Flag );
                       {$EndIf}
                        If Number_Of_Planes > 1
                          then
                            Case BitImageFlag of
                              0:
                                Begin
                                 {$IfDef Trace}
                                  TWriteLn( Trace_File, Title + ': Color image data...' );
                                 {$EndIf}
                                End;
                              1:
                                Begin
                                 {$IfDef Trace}
                                  TWriteLn( Trace_File, Title + ': Gray scale image data...' );
                                 {$EndIf}
                                End;
                            End; {Case}
                      End;
                    else
                      Begin
                        Palette_Size := ( Header_Size - 9 ) * 2;
                      End;
                  End; {Case}
                  Line_Width := ( Image_Width + 7 ) div 8;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Palette size is', Palette_Size );
                  TWriteLnInt( Trace_File, TItle + ': Line width is', Line_Width );
                 {$EndIf}
                End
              else
                My_Result := Invalid_Structure;
          End;

       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Read palette.

    This function attempts to read the palette or
    other elements in the file.  I don't have any
    more knowledge of what may be here at the time
    I wrote this, so this will currently be
    ignored.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Img_Decoder_Type.Read_Palette( Var Infile: File ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Read_Palette';
      Var
        My_Result: Integer_Type;
        Counter: Word_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        For Counter := 1 to Palette_Size do
          Begin
            My_Result := File_Read( Infile, Data, 1 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_Palette := My_Result;
                  Exit;
                End;
          End;
       { Set the return code }
        Read_Palette := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Decode image.

    This function attemtps to try to identify
    which type the image is and will attempt to
    decode it.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Img_Decoder_Type.Decode_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Decode_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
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
       { Read the image palette if needed }
        If Palette_Size > 0
          then
            Begin
              My_Result := Read_Palette( Infile );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Read_Palette error', My_Result );
                   {$EndIf}
                    Decode_Image := My_Result;
                    Exit;
                  End;
            End;
       { Read the image }
        Case Planes of
          1:
            My_Result := Read_1bit_Image( Infile, Progress );
          4:
            My_Result := Read_4Bit_Image( Infile, Progress );
          else
            My_Result := Unsupported_Format;
        End; {Case}
       { Set the return value }
        Decode_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:   Img decoder type - Uncompressed run.

   This function handles a run of uncompressed
   data.  It returns zero if succesful, otherwise
   an error code.

*************************************************)

    Function Img_Decoder_Type.Uncompressed_Run( Var Infile: File; Var Buffer: Memory_Type ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Uncompressed_Run';
      Var
        My_Result: Integer_Type;
        Run_Length: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the length of the run }
        My_Result := File_Read( Infile, Run_Length, 1 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Run_Length ) error', My_Result );
             {$EndIf}
              Uncompressed_Run := My_Result;
              Exit;
            End;
       { Make sure that we won't exceed the buffer size }
        If Pred( Buffer_Index + Run_Length ) > Line_Width
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_FIle, Title + ' exiting, Read would exceed buffer!' );
             {$EndIf}
              Uncompressed_Run := Out_Of_Range;
              Exit;
            End;
       { Read in the uncompressed run data }
        My_Result := File_Read( Infile, Buffer[ Buffer_Index ], Run_Length );
       { Check for error }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_FIle, Title + ' exiting, File_Read( Buffer ) error', My_Result );
             {$EndIf}
              Uncompressed_Run := My_Result;
              Exit;
            End;
       { Update the index }
        Inc( Buffer_Index, Run_Length );
       { Set the return value }
        Uncompressed_Run := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Pattern run.

    This function handles the pattern type runs.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Img_Decoder_Type.Pattern_Run( Var Infile: File; Amount: Word_Type; Var Buffer: Memory_Type ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Pattern_Run';
      Var
        My_Result: Integer_Type;
        Counter,
        Pattern_Count: Word_Type;
        Pattern_Buffer: Packed array[ 1 .. 9 ] of Byte;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, copies =', Amount );
       {$EndIf}
       { This should never happen, but just in case }
        If PLength > 8
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_FIle, Title + ' exiting, PLength size error!' );
             {$EndIf}
              Pattern_Run := Out_Of_Range;
              Exit;
            End;
       { Read in the pattern, this is no larger than 8 bytes }
        My_Result := File_Read( Infile, Pattern_Buffer, PLength );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_FIle, Title + ' exiting, File_Read( pattern ) error', My_Result );
             {$EndIf}
              Pattern_Run := My_Result;
              Exit;
            End;
       { Now we copy the pattern into the line buffer }
        Counter := 0;
        While ( Counter < Amount ) and ( My_Result = 0 ) do
          Begin
           { Make sure that we won't exceed the buffer size }
            If Pred( Buffer_Index + PLength ) > Line_Width
              then
                My_Result := Out_Of_Range
              else
                For Pattern_Count := 1 to PLength do
                  Begin
                    Buffer[ Buffer_Index ] := Pattern_Buffer[ Pattern_Count ];
                    Inc( Buffer_Index );
                  End;
           { Set up for next value }
            Inc( Counter );
          End;
       { Set the return code }
        Pattern_Run := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Solid run.

    This function handles a solid bit run. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    FUnction Img_Decoder_Type.Solid_Run( Var Infile: File; Code: Byte; Var Buffer: Memory_Type ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Solid_Run';
      Var
        Fill,
        Run_Length: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Run_Length := Code and $7F;
       { Make sure that we won't exceed the buffer size }
        If Pred( Buffer_Index + Run_Length ) > Line_Width
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_FIle, Title + ' exiting, Run would exceed buffer!' );
             {$EndIf}
              Solid_Run := Out_Of_Range;
              Exit;
            End;
       { determine the run bits }
        Case Code and $80 of
          0:
            Fill := $0;
          else
            Fill := $FF;
        End; {case}
       { Fill the buffer }
        FillChar( Buffer[ Buffer_Index ], Run_Length, Fill );
       { Update the index }
        Inc( Buffer_Index, Run_Length );
       { Set the return code }
        Solid_Run := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Fill was', Fill );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Scanline run.

    This function handles the ScanLine run.  It
    returns zero if successful, otherwise an error
    Code.

*************************************************)

    Function Img_Decoder_Type.ScanLine_Run( Var Infile: File; Var Buffer: Memory_Type ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.ScanLine_Run';
      Var
        My_Result: Integer_Type;
        Code: packed array[ 1 .. 2 ] of byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := File_Read( Infile, Code, 2 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              ScanLine_Run := My_Result;
              Exit;
            End;
       { Check the confirmation value }
        If Code[ 1 ] <> $FF
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid value!' );
             {$EndIf}
              ScanLine_Run := Out_Of_Range;
              Exit;
            End;
       { Get the repeat value }
        ScanLine_Repeat_Value := Code[ 2 ];
       { Set the return code }
        ScanLine_Run := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, value is', ScanLine_Repeat_Value );
       {$EndIf}
      End;

(***********************************************************

  Function:  Img decoder type - Pattern or scanline run.

    This function handles the pattern or scanline run.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Img_Decoder_Type.Pattern_Or_ScanLine_Run( Var Infile: File; Var Buffer: Memory_Type ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Pattern_Or_ScanLine_Run';
      Var
        My_Result: Integer_Type;
        Code: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the code }
        My_Result := File_Read( Infile, Code, 1 );
       { Check for error }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_FIle, Title + ' exiting, File_Read( Code ) error', My_Result );
             {$EndIf}
              Pattern_Or_ScanLine_Run := My_Result;
              Exit;
            End;
       { Determine which type it is and finish the read }
        If Code = 0
          then
            My_Result := ScanLine_Run( Infile, Buffer )
          else
            My_Result := Pattern_Run( Infile, Code, Buffer );
       { Set the return value }
        Pattern_Or_ScanLine_Run := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Img decoder type - Buffer dump.

    This procedure writes out the buffer with a
    one bit per pixel image.

*************************************************)

    Procedure Img_Decoder_Type.Buffer_Dump( Var Buffer: Memory_Type; Var Progress: Word );
      Const
        Title = 'Img_Decoder_Type.Buffer_Dump';
      Var
        Repeater: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Write the data }
        For Repeater := 1 to ScanLine_Repeat_Value do
          Begin
           { Put the line in the image }
            Convert_1Bit_Row( Buffer, Line_Width, Row );
           { Set for next line }
            Inc( Row );
           { Update the progress indicator }
            Update_Progress( Progress, Update_Amount );
          End;
       { Flush out the buffer }
        FillChar( Buffer, Line_Width, #0 );
        Buffer_Index := 1;
        ScanLine_Repeat_Value := 1;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Read 1 bit image.

    This function attempts to read in a 1 bit per
    pixel image.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Img_Decoder_Type.Read_1bit_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Img_Decoder_Type.Read_1bit_Image';
      Var
        Line_Buffer: Memory_Byte_Pointer_Type;
        My_Result: Integer_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Progress := 0;
       { First we have to allocate an image }
        My_Result := Allocate_Image( My_Width, My_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Image error', My_Result );
             {$EndIf}
              Read_1bit_Image := Out_Of_Memory;
              Exit;
            End;
       { Allocate a line buffer }
        Line_Buffer := Nil;
        GetMem_Lock( Line_Buffer, Line_Width + 5 );  { just in case }
        If Line_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Line_Buffer allocation error' );
             {$EndIf}
              Read_1bit_Image := Out_Of_Memory;
              Exit;
            End;
       { Initialize the memory buffer }
        FillChar( Line_Buffer^, Line_Width + 5, #0 );
       { Calculate how much to update the progress value }
        Update_Amount := ( $FFFF - Progress ) div My_Height;
       { Initialize values }
        Row := 1;
        Buffer_Index := 1;
        ScanLine_Repeat_Value := 1;
        Repeat
         { Read in the byte value }
          My_Result := File_Read( Infile, Data, 1 );
         { Determine which type to do }
          If My_Result = 0
            then
              Case Data of
                0:
                  My_Result := Pattern_Or_ScanLine_Run( Infile, Line_Buffer^ );
                $80:
                  My_Result := Uncompressed_Run( Infile, Line_Buffer^ );
                else
                  My_Result := Solid_Run( Infile, Data, Line_Buffer^ );
              End; {Case}
         { If it's time to write out the buffer line, do it! }
          If ( My_Result = 0 ) and ( Buffer_Index > Line_Width )
            then
              Buffer_Dump( Line_Buffer^, Progress );
        Until ( Row > My_Height ) or ( My_Result <> 0 );
       { Dispose of the line buffer }
        FreeMem_Lock( Line_BUffer, Line_WIdth + 5 );
       { Set the return code }
        Read_1bit_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Convert 4-bit line.


*************************************************)

    Procedure Img_Decoder_Type.Convert_4Bit_Line( Var Bytes1, Bytes2, Bytes3, Bytes4; Size: Word );
      Const
        Title = 'Img_Decoder_Type.Convert_4Bit_Line';
      Var
        Byte_Array1: Memory_Type absolute Bytes1;
        Byte_Array2: Memory_Type absolute Bytes2;
        Byte_Array3: Memory_Type absolute Bytes3;
        Byte_Array4: Memory_Type absolute Bytes4;
        Column,
        Row_Indexer,
        Bit_Indexer: Word_Type;
        Value: Word;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting for row', Row );
       {$EndIf}
       { Intialize to beginning of column }
        Column := 1;
       { For each bit for each byte in the buffer do }
        For Row_Indexer := 1 to Size do
          For Bit_Indexer := 0 to 7 do
            Begin
             { Initialize the byte }
              Value := 0;
             { Get base value }
              If Byte_Array1[ Row_Indexer ] and Bit1Mask[ Bit_Indexer ] <> 0
                then
                  Value := Value or $8;
             { Add next value }
              If Byte_Array2[ Row_Indexer ] and Bit1Mask[ Bit_Indexer ] <> 0
                then
                  Value := Value or $4;
             { Add third value }
              If Byte_Array3[ Row_Indexer ] and Bit1Mask[ Bit_Indexer ] <> 0
                then
                  Value := Value or $2;
             { Add forth value }
              If Byte_Array4[ Row_Indexer ] and Bit1Mask[ Bit_Indexer ] <> 0
                then
                  Value := Value or $1;
             { Write the pixel using value from the 16 color palette }
              With Palette16[ Value and $F ] do
                Write_Pixel( Column, Row, Red, Blue, Green, $FF );
             { Set up for next pixel }
              Inc( Column );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Img decoder type - Read 4 bit image.

    This function attempts to read in a 4 bit per
    pixel image.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Img_Decoder_Type.Read_4bit_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
      Var
        Line_Buffer: Array[ 1 .. 4 ] of Memory_Byte_Pointer_Type;
        Plane_Counter: Word_Type;

     (* This sub-procedure disposes of all the buffers *)
      Procedure Dump_All_Buffers;
        Const
          Title = 'Img_Decoder_Type.Read_4bit_Image.Dump_All_Buffers';
        Var
          Indexer: Word_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          For Indexer := 1 to 4 do
            If Line_Buffer[ Indexer ] <> Nil
              then
                FreeMem_Lock( Line_Buffer[ Indexer ], Line_Width + 5 );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles a scan line change *)
      Procedure Scan_Line_Change;
        Const
          Title = 'Img_Decoder_Type.Read_4bit_Image.Scan_Line_Change';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Check if it's time to put the scan line to the image }
          If Plane_Counter > 3
            then
              Begin
               { Put the line in the image }
               { Line_Buffer[ 1 ] holds the red values
                 Line_Buffer[ 2 ] holds the green values
                 Line_Buffer[ 3 ] holds the blue values
                 Line_Buffer[ 4 ] holds intensity values }
                Convert_4Bit_Line( Line_Buffer[ 1 ]^, Line_Buffer[ 2 ]^,
                                   Line_Buffer[ 3 ]^, Line_Buffer[ 4 ]^, Line_Width );
               { Set for next line }
                Inc( Row );
               { Update the progress indicator }
                Update_Progress( Progress, Update_Amount );
                Plane_Counter := 1;
              End
            else
              Inc( Plane_Counter );
         { Flush out the buffer for the next scan line }
          FillChar( Line_Buffer[ Plane_Counter ]^, Line_Width, #0 );
         { Reset to the beginning of the buffer }
          Buffer_Index := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Img_Decoder_Type.Read_4bit_Image';
      Var
        My_Result: Integer_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize progress value }
        Progress := 0;
       { First we have to allocate an image }
        My_Result := Allocate_Image( My_Width, My_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Image error', My_Result );
             {$EndIf}
              Read_4bit_Image := Out_Of_Memory;
              Exit;
            End;
       { Initialize all buffer pointers }
        For Plane_Counter := 1 to 4 do
          Line_Buffer[ Plane_Counter ] := Nil;
       { Allocate a line buffer for each plane }
        For Plane_Counter := 1 to 4 do
          Begin
           { Allocate the buffer }
            GetMem_Lock( Line_Buffer[ Plane_Counter ], Line_Width + 5 ); {just in case}
            If Line_Buffer[ Plane_Counter ] = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Line_Buffer allocation error' );
                 {$EndIf}
                  Read_4bit_Image := Out_Of_Memory;
                  Dump_All_Buffers;
                  Exit;
                End;
           { Clear the buffer }
            FillChar( Line_Buffer[ Plane_Counter ]^, Line_Width + 5, #0 );
          End;
       { Calculate how much to update the progress value }
        Update_Amount := ( $FFFF - Progress ) div My_Height;
       { Initialize values }
        Row := 1;
        Buffer_Index := 1;
        ScanLine_Repeat_Value := 0;
        Plane_Counter := 1;
        Repeat
         { Read in the byte value }
          My_Result := File_Read( Infile, Data, 1 );
         { Determine which type to do }
          If My_Result = 0
            then
              Case Data of
                0:
                  My_Result := Pattern_Or_ScanLine_Run( Infile, Line_Buffer[ Plane_Counter ]^ );
                $80:
                  My_Result := Uncompressed_Run( Infile, Line_Buffer[ Plane_Counter ]^ );
                else
                  My_Result := Solid_Run( Infile, Data, Line_Buffer[ Plane_Counter ]^ );
              End; {Case}
         { See if we reached the end of the scan line }
          If ( My_Result = 0 ) and ( Buffer_Index > Line_Width )
            then
              Scan_Line_Change;
        Until ( Row > My_Height ) or ( My_Result <> 0 ) or ( ScanLine_Repeat_Value <> 0 );
       { Dispose of the line buffer }
        Dump_All_Buffers;
       { Set the return code }
        Read_4bit_Image := My_Result;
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
    WriteOut( 'PicImgCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicImgCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Img_Header ) <> 16
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Img_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Img_Header size error', SizeOf( Img_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicImgCr: Img_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicImgCr started' );
   {$EndIf}
  End.



