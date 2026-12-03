(*****************************************************************************

  Picture Read/Write CEL 8
    Unit version 1.12

  This unit contains CEL image reading and writing procedures for the
    PicRead 8 and PicWrt 8 units.

  Features:
    - Reads images in CEL image format.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Writes images in Cel image format.

  Limitations:
    Although extensive error checking is performed, to ensure proper output,
    there is no guarentee that the output will work for all file viewers.

  Versions
    1.00 - Original unit combined from PcRdCel8 and PcWrCel8 units.
    1.01 - Updated code for tracing.
    1.02 - Adjusted code for size.
    1.03 - Minor changes for speed.
    1.10 - Added support for 32 bit CEL images.
    1.11 - Updated code for updated base unit.
    1.12 - Altered code to bypass Delphi bug.

  Authors:
    Paul Renaud - 2025, 2015-2022, 1996-1999, 2001-2003.

  Dedication:
    To my nephew Ferris.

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

Unit PcRWCel8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up the unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Internal read CEL image.

    This function attempts to read in a
    CEL image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Internal_Read_CEL_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Internal write CEL image.

    This function attempts to write out
    a CEL image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Internal_Write_CEL_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ColorBse,
      ECodes,
      FileIO,
      Images8,
      ImgBase8,
      ImgSprt8,
      MemLock,
      PicCelCr,
      PicRdCr8,
      PicRdCrC,
      PicWrCr8,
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
     { This defines the decoder object type }
      My_Decoder_Type = Object( CEL_Decoder_Type )
                          Image: Pointer;
                          Color_Array: Color_Array_Type;
                          Constructor Start;
                          Function Read_CEL8_Data( Var Infile: File; Var Progress: Word ): Integer_Type; virtual;
                          Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                        End;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  My Decoder Type - Start.

    This method starts the decoder
    object.

***************************************)

    Constructor My_Decoder_Type.Start;
      Const
        Title = 'My_Decoder_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize internal structures }
        FillChar( Header, SizeOf( Header ), #0 );
        FillChar( Color_Array, SizeOf( Color_Array ), #0 );
        Image := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  My Decoder Type - Read CEL 8 bit data.

    This function reads in a byte per pixel image
    from the file.  The image is read from the
    top down.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function My_Decoder_Type.Read_CEL8_Data( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'My_Decoder_Type.Read_CEL8_Data';
      Var
       {$IfDef Delphi}
        Use_Image: ^Image_Type;
       {$Else}
        Use_Image: ^Image_Type absolute Image;
       {$EndIf}
        YCount,
        My_Result: Integer_Type;
        The_Size,
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
       { Read in the color map }
        My_Result := Read_Color_Map( Infile, Color_Array, 256, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Read_Color_Map error', My_Result );
             {$EndIf}
              Read_Cel8_Data := My_Result;
              Exit;
            End;
        The_Size := Double_Word_Alignment( Header.Width );
       { Read in the image one row at a time }
        YCount := 1;
        Progress_Adjustment := $FFFF div Header.Height;
        Repeat
         { Get a line of the image }
          With Use_Image^ do
            If YCount <= Y_Area
              then
                My_Result := File_Read( Infile, Image_Area^[ Get_Offset( 1, YCount ) ], The_Size );
         { Update the progress }
          Update_Progress( Progress, Progress_Adjustment );
         { Set up for the next row }
          Inc( YCount );
        Until ( YCount > Header.Height ) or ( My_Result <> 0 );
       { Map the byte to the color indexes }
        With Use_Image^ do
          Map_To_Color( Image_Area^, X_Area * Y_Area, Color_Array );
       { Set the return code }
        Read_CEL8_Data := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My Decoder Type - Write pixel.

    This function writes a pixel value of the
    supplied colors in the image.

*************************************************)

    Procedure My_Decoder_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Const
        Title = 'My_Decoder_Type.Write_Pixel';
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
        Internal_Put_Pixel( Image, X, Y, Map_Color( Red, Blue, Green ) );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, Map_Color( Red, Blue, Green ) );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read CEL image.

    As previously defined.

***************************************)

    Function Internal_Read_CEL_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_CEL_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        Decoder: My_Decoder_Type;
        My_Result: Integer_Type;
        Semaphore_Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Picture_Pointer := Nil;
        Semaphore_Okay := False;
       { Start the decoder object }
        Decoder.Start;
       { Check for valid thread }
        If Image = Nil
          then
            My_Result := Threads.Check_Thread( Thread )
          else
            My_Result := Invalid_Pointer;
        If My_Result = 0
          then
            Begin
             { Lock the structure }
              Progress := 0;
              Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
              Semaphore_Okay := Picture_Pointer <> Nil;
              If not Semaphore_Okay
                then
                  My_Result := Internal_Error;
            End;
       { Read header }
        If My_Result = 0
          then
            My_Result := Decoder.Read_Header( Infile );
       { Set up for the decoder }
        If My_Result = 0
          then
            Begin
              Picture_Pointer^.Image_Encoding_Style := CEL;
             { Allocate image }
              Image := Allocate_Biggest_Possible_Buffer( Decoder.Header.Width, Decoder.Header.Height );
              If Image = Nil
                then
                  My_Result := Out_Of_Memory;
             { Set up image for decoder }
              Decoder.Image := Image;
            End;
       { Decode the image }
        If My_Result = 0
          then
            My_Result := Decoder.Read_Image( Infile, Progress );
       { Set the return code }
        Internal_Read_CEL_Image := My_Result;
        If Semaphore_Okay and ( Picture_Pointer <> Nil )
          then
            Begin
             { Release the structure }
              My_Result := Picture_Pointer^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIf}
                    Internal_Read_CEL_Image := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write CEL data.

    This function writes out the byte
    per pixel image to the file.  The
    image is written from the top down.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Write_CEL_Data( Var Outfile: File; Image: Pointer; Height, Width: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Write_CEL_Data';
      Var
        Buffer: Pointer;
        YCount: LongInt;
        My_Result: Integer_Type;
        The_Size,
        Buffer_Size,
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        The_Size := Double_Word_Alignment( Width );
        Buffer_Size := The_Size + 255;
       { Attempt buffer allocation }
        If BlockAvail >= Buffer_Size
          then
            GetMem_Lock( Buffer, Buffer_Size )
          else
            Buffer := Nil;
       { Check allocation }
        If Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Write_CEL_Data := Out_Of_Memory;
              Exit;
            End;
       { Clear the buffer }
        FillChar( Buffer^, Buffer_Size, #0 );
       { Write out the image }
        YCount := 1;
        Progress_Adjustment := $FFFF div Height;
        Repeat
         { Convert image to buffer }
          Get_Line_From_Image( Buffer^, Image, YCount );
         { Write the buffer }
          My_Result := File_Write( Outfile, Buffer^, The_Size );
         {$IfDef Trace}
          If My_Result <> 0
            then
              TWriteLnInt( Trace_File, Title + ': File_Write error', My_Result );
         {$EndIf}
          Update_Progress( Progress, Progress_Adjustment );
          Inc( YCount );
        Until ( YCount > Height ) or ( My_Result <> 0 );
       { Get rid of buffer }
        FreeMem_Lock( Buffer, Buffer_Size );
       { Set the return code }
        Write_CEL_Data := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal Write CEL Image.

    As previously defined.

***************************************)

    Function Internal_Write_CEL_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Write_CEL_Image';
      Var
        My_Result: Integer_Type;
        CEL_Heading: CEL_Header;
        My_Image: ^Image_Type absolute Image;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If Image = Nil
          then
            My_Result := Invalid_Pointer
          else
            If Valid_Image( Image )
              then
                My_Result := 0
              else
                My_Result := Invalid_Structure;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_file, Title + ' exiting, Invalid structure error', My_Result );
             {$EndIf}
              Internal_Write_CEL_Image := My_Result;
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
              Internal_Write_CEL_Image := My_Result;
              Exit;
            End;
        Progress := 0;
       { Fill in the header }
        With CEL_Heading do
          Begin
            Identification := $9119;
            Width := My_Image^.X_Area;
            Height := My_Image^.Y_Area;
            X_Offset := 0;
            Y_Offset := 0;
            Bits_Per_Pixel := 8;
            Compression := 0;
          End;
       { Write the header }
        My_Result := File_Write( OutFile, CEL_Heading, SizeOf( CEL_HEader ) );
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, Title + ': File_Write error', My_Result );
       {$EndIf}
       { Write the color map }
        If My_Result = 0
          then
            My_Result := Write_Color_Map( Outfile, 256, False );
       { Write the image data }
        If My_Result = 0
          then
            With CEL_Heading do
              My_Result := Write_CEL_Data( Outfile, Image, Height, Width, Progress );
       { Set the return code }
        Internal_Write_CEL_Image := My_Result;
       { Release the image }
        My_Result := My_Image^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Write_CEL_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRWCel8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWCel8 initialized' );
   {$EndIf}
  End.


