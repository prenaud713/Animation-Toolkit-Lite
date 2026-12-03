(*****************************************************************************

  Picture Read / Write BitMap 8.
    Unit version 2.02

  This unit contains Bitmap image reading and and writing procedures for the
    Image unit.

  Features:
    - Reads images in BMP and DIB formats.
    - Writes images in normal OS/2 style BMP format.
    - Complete code recovers from almost every error circumstance.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - Original version combined from PcRdBmp8 and PcWrBmp8 units.
    1.01 - Updated code for tracing.
    1.02 - Minor updates for speed.
    2.00 - Major rewrite to use enhanced object type.
    2.01 - Alteration to reduce code size.
    2.02 - Altered code to bypass Delphi bug.

  Authors:
    Paul Renaud - 2025, 2015-2022, 1996-1999, 2001-2003.

  Dedication:
    To my neice Annicka.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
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

Unit PcRWBmp8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up the unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Internal read BMP image.

    This function attempts to read in a
    BMP image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
     will fail.  It returns zero if
     successful, otherwise an error
     code.

***************************************)

    Function Internal_Read_BMP_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Internal write BMP image.

    This function attempts to write out
    in a BMP image into a file from the
    given Image.  The record size of the
    file is assumed to be one byte in
    length.  Progress is updated as the
    image is written and can be
    monitored by the calling code.  This
    function returns zero if successful,
    otherwise an error code.

***************************************)

    Function Internal_Write_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;

(*************************************************

  Function:  Internal write Windows BMP Image.

    This function attempts to write out the
    compressed windows type BMP image into a file
    from the given Image.  The record size of the
    file is assumed to be one byte in length.
    Progress is updated as the image is written
    and can be monitored by the calling code.
    This function returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Internal_Write_Windows_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates alternative calls }
    {$Define Direct}

    Uses
      ECodes,
      FileIO,
      Images8,
     {$IfNDef SpeedPascal}
      ImgCore8,
     {$EndIf}
      ImgSprt8,
      ImgBase8,
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss,
      PicBmpCr,
      PicRdCr8,
      PicRdCrC,
      PicWrCr8;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
      RLE8Compression = 1;

    Type
     { Defines BMP decryption structure }
      My_Decryptor = Object( BMP_Decryptor_Type )
                       Image: Pointer;
                       Color_Array: Color_Array_Type;
                       Constructor Start( Var Infile: File; Var My_Result: Integer_Type );
                       Destructor Finish;
                       Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                       Procedure Convert_Row( Var Data; Do_Row: Integer_Type ); virtual;
                       Function  Do_Colors: Integer_Type; virtual;
                       Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                       Procedure Write_Pixel_Byte( X, Y: LongInt; Index_Number: Byte ); virtual;
                     End;

     { Defines the standard bmp header }
      Normal_Header = packed Record
                        Part1: BMP_Header;
                        Part2: OS2_BMP_Header;
                      End;

     { Defines the Windows bmp header }
      Windows_Header = packed Record
                         Part1: BMP_Header;
                         Part2: Windows_BMP_Header;
                       End;

     { This is a structure used for decoding }
      Color_Mapping_Array = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Color_Mapping_Type ) ) ] of
                                Color_Mapping_Type;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  My decryptor - Start.

    This method sets up the object for
    use in image decoding.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Constructor My_Decryptor.Start( Var Infile: File; Var My_Result: Integer_Type );
      Const
        Title = 'My_Decryptor.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := SetUp( Infile );
        Image := Nil;
        FillChar( Color_Array, SizeOf( Color_Array ), #0 );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  My decryptor - Finish.

    This method finishes use of the
    image decoder.

***************************************)

    Destructor My_Decryptor.Finish;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Decryptor.Finish called' );
       {$EndIf}
      End;

(*************************************************

  Function:  My decryptor - Allocate image.

    This function attempts to allocate the memory
    for the actual image. It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function My_Decryptor.Allocate_Image( Width, Height: Word ): Integer_Type;
      Const
        Title = 'My_Decryptor.Allocate_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Allocate the image }
        Image := Allocate_Biggest_Possible_Buffer( Width, Height );
       { Set return code }
        If Image = Nil
          then
            Allocate_Image := Out_Of_Memory
          else
            Allocate_Image := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  My decryptor - Write Pixel.

    This procedure may be called for
    each pixel that will be written out.
    Pixels outside of the image must be
    ignored as the BMP image format has
    samples that may exceed the actual
    image dimensions.

***************************************)

    Procedure My_Decryptor.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Const
        Title = 'My_Decryptor.Write_Pixel';
      Var
       {$IfDef Delphi}
        Use_Image: Image_Pointer_Type;
       {$Else}
        Use_Image: Image_Pointer_Type absolute Image;
       {$EndIf}
        My_Color: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
       { Determine the color }
        If Alpha in [ 0 .. 125 ]
          then
            My_Color := Clear
          else
            My_Color := Map_Color( Red, Blue, Green );
       { Plot the pixel }
       {$IfDef Old}
        Internal_Put_Pixel( Image, X, Y, My_Color );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, My_Color );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My decryptor - Write pixel byte.

    This procedure is called for certain image
    types to speed up the process of converting
    and writing image pixels.

*************************************************)

    Procedure My_Decryptor.Write_Pixel_Byte( X, Y: LongInt; Index_Number: Byte );
      Const
        Title = 'My_Decryptor.Write_Pixel_Byte';
      Var
       {$IfDef Delphi}
        Use_Image: Image_Pointer_Type;
       {$Else}
        Use_Image: Image_Pointer_Type absolute Image;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
       {$IfDef Old}
        Internal_Put_Pixel( Image, X, Y, Color_Array[ Index_Number ] );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, Color_Array[ Index_Number ] );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  My decryptor - Do Colors.

    This function translates the colors
    from the standard array to the
    types used by the color system.

***************************************)

    Function My_Decryptor.Do_Colors: Integer_Type;
      Const
        Title = 'My_Decryptor.Do_Colors';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Map_Colors( Number_Of_Colors, Color_Map, Color_Array, True );
        Do_Colors := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  My Decryptor - Convert Row.

    This function converts a whole row
    of data into a whole row of pixels.

***************************************)

    Procedure My_Decryptor.Convert_Row( Var Data; Do_Row: Integer_Type );
      Const
        Title = 'My_Decryptor.Convert_Row';
      Var
       {$IfDef Delphi}
        Use_Image: Image_Pointer_Type;
       {$Else}
        Use_Image: Image_Pointer_Type absolute Image;
       {$EndIf}
        Remap: Memory_Byte_Type absolute Data;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
        For Indexer := 1 to Image_Width do
         {$IfDef Old}
          Internal_Put_Pixel( Image, Indexer, Do_Row, Color_Array[ Remap[ Indexer ] ] );
         {$Else}
          Use_Image^.Internal_Plot_Pixel( Indexer, Do_Row, Color_Array[ Remap[ Indexer ] ] );
         {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read BMP Image.

    As previously defined.

***************************************)

    Function Internal_Read_BMP_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_BMP_Image';
      Var
        My_Result: Integer_Type;
        Decompressor: My_Decryptor;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid thread }
        If Image <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Internal_Read_BMP_Image := Invalid_Pointer;
              Exit;
            End;
       { Check for invalid thread }
        My_Result := Threads.Check_Thread( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Check_Thread error', My_Result );
             {$EndIf}
              Internal_Read_BMP_Image := My_Result;
              Exit;
            End;
       { Initialize progress }
        Progress := 0;
       { Set up the decoder }
        Decompressor.Start( Infile, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Decompressor.Start error', My_Result );
             {$EndIf}
              Internal_Read_BMP_Image := My_Result;
              Exit;
            End;
       { Set default return code }
        Internal_Read_BMP_Image := 0;
       { Decode the image }
        My_Result := Decompressor.Decode_BMP_File( Progress );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Decompressor.Decode_BMP_File error', My_Result );
             {$EndIf}
              Internal_Read_BMP_Image := My_Result;
            End;
       { Return the image type }
        If Decompressor.Encoding_Style in [ BMP1, BMP2 ]
          then
            Begin
              My_Result := Threads.Change_Thread_Encoding( Thread, Decompressor.Encoding_Style );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Threads.Change_Thread_Encoding error', My_Result );
                   {$EndIf}
                    Internal_Read_BMP_Image := My_Result;
                  End;
            End;
       { Return the image or thumbnail }
        If Decompressor.Image <> Nil
          then
            Begin
             { Remove the image from the structure }
              Image := Decompressor.Image;
              Decompressor.Image := Nil;
            End;
       { Finish up }
        Decompressor.Finish;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write BMP color map.

    This function writes the color
    palette for the BMP outfile.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_BMP_Color_Map( Var Outfile: File; Amount: Word ): Integer_Type;
      Const
        Title = 'Write_BMP_Color_Map';
      Var
        My_Result: Integer_Type;
        Indexer: Word;
        Color_Data: OS2_Color_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 0;
        Repeat
          Seperate_Color( Indexer, Color_Data.Red, Color_Data.Blue, Color_Data.Green );
          My_Result := File_Write( Outfile, Color_Data, SizeOf( Color_Data ) );
          Inc( Indexer );
        Until ( My_Result <> 0 ) or ( Indexer >= Amount );
       { Set the return code }
        Write_BMP_Color_Map := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write 8 bitmap.

    This function writes out a byte per
    pixel bitmap to the file.  The image
    is created from the bottom up.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_8_BMP( Var Outfile: File; Image: Pointer; Height, Width: Word; Var Progress: Word ): Integer_Type;
      Var
        Buffer: Pointer;
        YCount: LongInt;
        Size: Word_Type;
        My_Result: Integer_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_8_BMP starting' );
       {$EndIf}
       { Determine block size }
        Size := Double_Word_Alignment( Width );
       { Attempt block allocation }
        If BlockAvail >= ( Size + 255 )
          then
            GetMem_Lock( Buffer, Size + 255 )
          else
            Buffer := Nil;
       { Check allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Write_8_BMP: Buffer allocation error' );
             {$EndIf}
              Write_8_BMP := Out_Of_Memory;
              Exit;
            End;
       { Attempt image read }
        Progress_Adjustment := $FFFF div Height;
        YCount := Height;
        Repeat
          Get_Line_From_Image( Buffer^, Image, Ycount );
          My_Result := File_Write( Outfile, Buffer^, Size );
          Update_Progress( Progress, Progress_Adjustment );
          Dec( YCount );
        Until ( YCount <= 0 ) or ( My_Result <> 0 );
       { Dispose of the buffer }
        FreeMem_Lock( Buffer, Size + 255 );
       { Set the return code }
        Write_8_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_8_BMP finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal write BMP Image.

    As previously defined.

***************************************)

    Function Internal_Write_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Write_BMP_Image';
      Var
        My_Result: Integer_Type;
        My_Header: Normal_Header;
        My_Image: ^Image_Type absolute Image;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If Image <> Nil
          then
            If Valid_Image( Image )
              then
                My_Result := 0
              else
                My_Result := Invalid_Structure
          else
            My_Result := Invalid_Pointer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Image' );
             {$EndIf}
              Internal_Write_BMP_Image := My_Result;
              Exit;
            End;
       { Lock the image }
        My_Result := My_Image^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image.Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Write_BMP_Image := My_Result;
              Exit;
            End;
       { Initialize header }
        FillChar( My_Header, SizeOf( My_Header ), #0 );
        Progress := 0;
       { Set up the heading }
        With My_Header do
          Begin
            Part1.Signature := $4D42;
            Part1.Reserved[ 1 ] := 0;
            Part1.Reserved[ 2 ] := 0;
            Part1.Information_Size := 12;
            Part2.Bits := 8;
            Part2.BitPlanes := 1;
            Part2.Height := My_Image^.Y_Area;
            Part2.Width := My_Image^.X_Area;
            Part1.Header_Size := SizeOf( My_Header ) + ( 3 * 256 );
            Part1.File_Size := Part1.Header_Size + LongInt( Part2.Height * Double_Word_Alignment( Part2.Width ) );
          End;
       { Write the heading }
        My_Result := File_Write( Outfile, My_Header, SizeOf( My_Header ) );
       { Write the palette }
        If My_Result = 0
          then
            My_Result := Write_BMP_Color_Map( Outfile, 256 );
       { Write the image }
        If My_Result = 0
          then
            My_Result := Write_8_BMP( Outfile, Image, My_Header.Part2.Height, My_Header.Part2.Width, Progress );
       { Set the return code }
        Internal_Write_BMP_Image := My_Result;
       { Release the image }
        My_Result := My_Image^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Write_BMP_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Write Windows BMP color map.

    This function writes the color palette for the
    Windwos type BMP outfile.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Write_Windows_BMP_Color_Map( Var Outfile: File; Amount: Word ): Integer_Type;
      Const
        Title = 'Write_Windows_BMP_Color_Map';
      Var
        My_Result: Integer_Type;
        Indexer: Word;
        Color_Data: Windows_Color_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        FillChar( Color_Data, SizeOf( Color_Data ), #0 );
        Indexer := 0;
        Repeat
          Seperate_Color( Indexer, Color_Data.Red, Color_Data.Blue, Color_Data.Green );
          My_Result := File_Write( Outfile, Color_Data, SizeOf( Color_Data ) );
          Inc( Indexer );
        Until ( My_Result <> 0 ) or ( Indexer >= Amount );
       { Set the return code }
        Write_Windows_BMP_Color_Map := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write compressed 8 bitmap.

    This function writes out a byte per
    pixel bitmap to the file.  The image
    is created from the bottom up.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_Compressed_8_BMP( Var Outfile: File; Image: Pointer; Height,
                                     Width: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Write_Compressed_8_BMP';
      Var
        Buffer: Pointer;
        YCount: LongInt;
        Size: Word_Type;
        My_Result: Integer_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine block size }
        Size := Double_Word_Alignment( Width );
       { Attempt block allocation }
        If BlockAvail >= ( Size + 255 )
          then
            GetMem_Lock( Buffer, Size + 255 )
          else
            Buffer := Nil;
       { Check allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Buffer allocation error' );
             {$EndIf}
              Write_Compressed_8_BMP := Out_Of_Memory;
              Exit;
            End;
       { Attempt image read }
        Progress_Adjustment := $FFFF div Height;
        YCount := Height;
        Repeat
          Get_Line_From_Image( Buffer^, Image, Ycount );
          My_Result := Compress_RLE8( Outfile, Buffer^, Size, YCount <= 0 );
          Update_Progress( Progress, Progress_Adjustment );
          Dec( YCount );
        Until ( YCount <= 0 ) or ( My_Result <> 0 );
       { Dispose of the buffer }
        FreeMem_Lock( Buffer, Size + 255 );
       { Set the return code }
        Write_Compressed_8_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal write Windows BMP Image.

    As previously defined.

*************************************************)

    Function Internal_Write_Windows_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Write_Windows_BMP_Image';
      Var
        My_Result: Integer_Type;
        My_Header: Windows_Header;
        My_Image: ^Image_Type absolute Image;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If Image <> Nil
          then
            If Valid_Image( Image )
              then
                My_Result := 0
              else
                My_Result := Invalid_Structure
          else
            My_Result := Invalid_Pointer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Image' );
             {$EndIf}
              Internal_Write_Windows_BMP_Image := My_Result;
              Exit;
            End;
       { Lock the image }
        My_Result := My_Image^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image.Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Write_Windows_BMP_Image := My_Result;
              Exit;
            End;
       { Initialize header }
        FillChar( My_Header, SizeOf( My_Header ), #0 );
        Progress := 0;
       { Set up the heading }
        With My_Header do
          Begin
            Part1.Signature := $4D42;
            Part1.Reserved[ 1 ] := 0;
            Part1.Reserved[ 2 ] := 0;
            Part1.Information_Size := 40;
            Part2.Bits := 8;
            Part2.Bit_Planes := 1;
            Part2.Height := My_Image^.Y_Area;
            Part2.Width := My_Image^.X_Area;
            Part1.Header_Size := SizeOf( My_Header ) + ( 4 * 256 );
            Part2.Compression := RLE8Compression;
            Part2.Colors_Used := $FF;
            Part2.Important_Colors := 0;
            Part2.Image_Size := Part2.Height * Part2.Width;
            Part1.File_Size := 0;
          End;
       { Write the heading }
        My_Result := File_Write( Outfile, My_Header, SizeOf( My_Header ) );
       { Write the palette }
        If My_Result = 0
          then
            My_Result := Write_Windows_BMP_Color_Map( Outfile, 256 );
       { Write the image }
        If My_Result = 0
          then
            My_Result := Write_Compressed_8_BMP( Outfile, Image, My_Header.Part2.Height, My_Header.Part2.Width, Progress );
{working}
        If My_Result = 0
          then
            Begin
             { Now we must update the header for those readers that rely on the header filesize value }
              My_Result := File_Position( OutFile, My_Header.Part1.File_Size );
              If My_Result = 0
                then
                  My_Result := File_Seek( OutFile, 0 );
              If My_Result = 0
                then
                  My_Result := File_Write( OutFile, My_Header, SizeOf( My_Header ) );
              If My_Result = 0
                then
                  My_Result := File_Seek( OutFIle, My_Header.Part1.File_Size );
            End;
{working}
       { Set the return code }
        Internal_Write_Windows_BMP_Image := My_Result;
       { Release the image }
        My_Result := My_Image^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Write_Windows_BMP_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRWBmp8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWBmp8 initialized' );
   {$EndIf}
  End.



