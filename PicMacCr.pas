(*****************************************************************************

  Picture Mac (MacPaint) Core.
    Unit version 1.00

  This unit contains the general decoder for the Mac image format.

  Features:
    Handles compressed mac type image files.

  Limitations:
    - The object defined is not complete and some methods while defined,
      must be overridden by descended objects to operate properly.
    - Generally slow as it doesn't perform image access directly.

  History:
    I'm not sure, but I think this file format has something to do with the
      Macintosh computer.

  Notes:
    The PackBits compression scheme is exactly like in TIF files.  However,
      without a stream length value, the decoding is best performed out of
      the file insted of being pre-loaded.

  Versions
    1.00 - Original version.

  Author:
    Paul Renaud - 2022.

  Dedication:
    In the memory of St Joseph.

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

Unit PicMacCr;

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
     { This defines the object used for decoding }
      Mac_Decoder = Object( Decoder_Base_Type )
                      Valid_Image: Boolean;
                      Function SetUp( Var Infile: File ): Integer_Type;
                      Function Decode_Mac_File( Var Progress: Word ): Integer_Type;
                     { These methods must be overridden }
                      Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                      Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                      Procedure Write_Pixel_Byte( X, Y: LongInt; Value: Byte ); virtual;
                     Private
                      File_Pointer: ^File;
                      Bytes_Per_Line: Word_Type;
                      Image_Width,
                      Image_Height: Word;
                      Function Image_Constructor( Var Progress: Word ): Integer_Type;
                      Function Read_Header: Integer_Type;
                      Function Read_Image( Var Progress: Word ): Integer_Type;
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

    Type
     { This defines the Mac image file header - DO NOT CHANGE! }
      Header_Type = packed Record
                      Version: LongInt;
                      FillPatterns: packed Array[ 1 .. 38, 0 .. 7 ] of Byte;
                      Extra: packed Array[ 1 .. 204 ] of byte;
                    End;

    Const
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mac decoder - Setup.

    This function sets up the values for
    the decoder.  It's defined so that
    you can use it if you want to use
    your own constructor instead of the
    one defined in this unit.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Mac_Decoder.SetUp( Var Infile: File ): Integer_Type;
      Const
        Title = 'Mac_Decoder.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        File_Pointer := @Infile;
        Image_Width := 0;
        Image_Height := 0;
        Bytes_Per_Line := 0;
        Valid_Image := False;
       { Set the return code }
        SetUp := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Mac Decoder - Allocate image.

    This method must be overridden.

*************************************************)

    Function Mac_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Mac_Decoder.Allocate_Image called' );
       {$EndIf}
        Allocate_Image := Invalid_Function;
      End;

(***************************************

  Procedure:  Mac Decoder - Write Pixel.

    This method must be overridden.

***************************************)

    Procedure Mac_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Mac_Decoder.Write_Pixel called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Mac decoder type - Write pixel byte.

    This procedure is called to write the pixel in
    the final image.  It reverses the colors.

*************************************************)

    Procedure Mac_Decoder.Write_Pixel_Byte( X, Y: LongInt; Value: Byte );
      Begin
        If Value = 0
          then
            Write_Pixel( X, Y, $FF, $FF, $FF, $FF )
          else
            Write_Pixel( X, Y, $0, $0, $0, $FF );
      End;

(***************************************

  Function:  Mac decoder - Read Header.

    This function reads the image header
    and sets things up for the actual
    image decompression.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Mac_Decoder.Read_Header: Integer_Type;
      Const
        Title = 'Mac_Decoder.Read_Header';
      Var
        My_Result: Integer_Type;
        My_Header: Header_Type;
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
        SwapLongWord( My_Header.Version, NeedSwap );
       { Check the header }
       {$IfDef VirtualPascal}
        If ( My_Header.Version = 0 ) or ( My_Header.Version = 2 )
       {$Else}
        If My_Header.Version in [ 0, 2 ]
       {$EndIf}
          then
            Begin
             { Save image information }
              Image_Width := 576;
              Image_Height := 720;
              Valid_Image := True;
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

  Function:  Mac decoder - Image constructor.

    This function decodes the image with either
    compression type.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Mac_Decoder.Image_Constructor( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Mac_Decoder.Image_Constructor';
      Var
        Source_Bytes: ^Memory_Byte_Type;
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
       { Allocate memory block for use }
        Block_Size := Bytes_Per_Line + 10; { Add a little just to be sure }
       { Allocate the source buffer }
        Source_Bytes := Nil;
        GetMem_Lock( Source_Bytes, Block_Size );
        If Source_Bytes = Nil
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
           { Read & decode the block }
            My_Result := Load_PackBits( File_Pointer^, Source_Bytes^, Bytes_Per_Line );
           { Put the line in the image }
            If My_Result = 0
              then
                Convert_1Bit_Row( Source_Bytes^, Bytes_Per_Line, Row );
           { Set up for next row }
            Inc( Row );
           { Update progress status }
            Update_Progress( Progress, Update_Amount );
          End;
       { Dispose of source buffer }
        FreeMem_Lock( Source_Bytes, Block_Size );
       { Set return value }
        Image_Constructor := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Mac decoder - Read image.

    This is the main decoding method in
    this decrypter structure.  It will
    attempt to decrypt the image.  It
    returns zero if successful,
    otherwise an error code.

***************************************)

    Function Mac_Decoder.Read_Image( Var Progress: Word ): Integer_Type;
      Const
        Title = 'Mac_Decoder.Read_Image';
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
              Read_Image := Invalid_Format;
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
              Read_Image := Out_Of_Memory;
              Exit;
            End;
       { Attempt the image decompression }
        My_Result := Image_Constructor( Progress );
       { Set the return code }
        Read_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Mac decoder - Decode Mac File.

    This method is the main Mac image decoder. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Mac_Decoder.Decode_Mac_File( Var Progress: Word ): Integer_Type;
      Const
        Title = 'IFF_Decoder.Decode_Mac_File';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the header }
        My_Result := Read_Header;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Header error', My_Result );
             {$EndIf}
              Decode_Mac_File := My_Result;
              Exit;
            End;
       { Read in the image }
        My_Result := Read_Image( Progress );
       { Set the return value }
        Decode_Mac_FIle := My_Result;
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
    WriteOut( 'PicMacCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicMacCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Header_Type ) <> 512
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Header_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Header_Type size error', SizeOf( Identifier_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicMacCr: Header_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicMacCr started' );
   {$EndIf}
  End.


