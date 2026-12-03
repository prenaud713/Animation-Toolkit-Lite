(*****************************************************************************

  Picture Read/Write BitMap TrueColor.
    Unit version 2.01

  This unit contains Bitmap image reading and writing procedures for the
    Image unit.

  Features:
    - Reads images in BMP and DIB formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Writes OS/2 style BMP files.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - Original version combines PcRdBmpT and PcWtBmpT units.
    1.01 - Updated code for tracing.
    1.02 - Adjusted code for size.
    1.03 - Minor changes for speed and size.
    2.00 - Major rewrite to use object decoder.
    2.01 - Alteration for Delphi bug.

  Authors:
    Paul Renaud - 2025, 2015-2022, 1996-1999, 2001-2003.

  Dedication:
    To my neice Annicka.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit PcRWBmpT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

(***************************************

  Function:  Internal read BMP image.

    This function attempts to read in a
    BMP image from a file and put it in
    a new image.  The record size of the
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

    Function Internal_Read_BMP_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Internal write BMP image.

    This function attempts to write out
    in a BMP image into a file from the
    given Image.  The record size of the
    file is assumed to be one byte in
    length.   Progress is updated as the
    file is written for feedback
    purposes. The file returns zero if
    successful, otherwise an error code.

***************************************)

    Function Internal_Write_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ColorBse,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      ImagesT,
      ImgCoreT,
      ImgBaseT,
      ImgSprtT,
      MemLock,
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss,
      PicBmpCr,
      PicRdCrT,
      PicRdCrC,
      PicWrCrT;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
      Image_Element_Size = SizeOf( Color_Type );

    Type
     { Defines BMP decryption structure }
      My_Decryptor = Object( BMP_Decryptor_Type )
                       Image: Pointer;
                       Color_Array: Color_Array_Type;
                       Constructor Start( Var Infile: File; Var My_Result: Integer_Type );
                       Destructor Finish;
                       Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                       Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                       Function  Do_Colors: Integer_Type; virtual;
                       Procedure Convert_Row( Var Data; Do_Row: Integer_Type ); virtual;
                       Procedure Write_Pixel_Byte( X, Y: LongInt; Index_Number: Byte ); virtual;
                     End;

    Type
     { Defines the BMP heading }
      My_Header = packed Record
                    Part1: BMP_Header;
                    Part2: OS2_BMP_Header;
                  End;

     { Defines the color data }
      Color_Data_Array = packed Array[ 1 .. Memory_Block_Limit div SizeOf( OS2_Color_Data_Type ) ] of OS2_Color_Data_Type;

     { Defines a pointer to the color data }
      Color_Data_Array_Pointer = ^Color_Data_Array;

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

    This method finishes up use of the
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
        My_Color := Map_Color( Red, Blue, Green, Alpha );
       {$IfDef Old}
        Internal_Put_Pixel( Image, X, Y, My_Color );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, Image_Element( My_Color ) );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  My Decryptor - Do Colors.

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
        Map_Colors( Color_Map, Color_Array, Number_Of_Colors, True );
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Add_Line_To_Image_Bytes( Data, Image, Do_Row, Color_Array );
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
        My_Color: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
        With Color_Array[ Index_Number ] do
          Begin
            My_Color := Map_Color( Red, Blue, Green, Alpha );
           {$IfDef Old}
            Internal_Put_Pixel( Image, X, Y, My_Color );
           {$Else}
            Use_Image^.Internal_Plot_Pixel( X, Y, Image_Element( My_Color ) );
           {$EndIf}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;


{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read BMP Image.

    As previously defined.

***************************************)

    Function Internal_Read_BMP_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Read_BMP_Image';
      Var
        My_Result: LongInt;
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

  Function:  Write 24 bitmap.

    This function writes out a 3 bytes
    per pixel bitmap to the file.  The
    image is created from the bottom up.
    Progress reflects how much of the
    file is finished.  The function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_24_BMP( Var Outfile: File; Image: Pointer; Height, Width: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Write_24_BMP';
      Var
        Input_Buffer,
        Output_Buffer: Pointer;
        Input_Array: ^DImage_Type absolute Input_Buffer;
        Output_Array: Color_Data_Array_Pointer absolute Output_Buffer;
        XCount,
        YCount,
        My_Result: LongInt;
        Input_Size,
        Output_Size: Word_Type;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { Determine block size }
        Input_Size := Width * SizeOf( Image_Element );
       { Attempt block allocation }
        If BlockAvail >= Input_Size
          then
            GetMem_Lock( Input_Buffer, Input_Size )
          else
            Input_Buffer := Nil;
       { Check allocation }
        If Input_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRWBmpT.' + Title + ': Memory allocation error 1', Out_Of_Memory );
             {$EndIf}
              Write_24_Bmp := Out_Of_Memory;
              Exit;
            End;
       { Determine block size }
        Output_Size := Double_Word_Alignment( Width * SizeOf( OS2_Color_Data_Type ) );
       { Attempt block allocation }
        If BlockAvail >= Output_Size + 255
          then
            GetMem_Lock( Output_Buffer, Output_Size + 255 )
          else
            Output_Buffer := Nil;
       { Check allocation }
        If Output_Buffer <> Nil
          then
            Begin
             { Clear the output line to ensure the padding is blank }
              FillChar( Output_Buffer^, Output_Size + 255, #0 );
             { Calculate the progress update amount }
              Progress_Adjustment := $FFFF div Height;
             { Start the image convertion and output }
              YCount := Height;
              Repeat
               { Get the line, going from bottom up }
                Get_Line_From_Image( Input_Buffer^, Image, YCount );
               { Convert the line from internal format to file format }
                For XCount := 1 to Width do
                  With Input_Array^[ XCount ] do
                    Begin
                      Output_Array^[ XCount ].Red := Red;
                      Output_Array^[ XCount ].Blue := Blue;
                      Output_Array^[ XCount ].Green := Green;
                    End;
               { Write out the line }
                My_Result := File_Write( Outfile, Output_Buffer^, Output_Size );
                Dec( YCount );
                Update_Progress( Progress, Progress_Adjustment );
              Until ( YCount <= 0 ) or ( My_Result <> 0 );
             { Dispose of the output buffer }
              FreeMem_Lock( Output_Buffer, Output_Size + 255 );
            End;
       { Dispose of the input buffer }
        FreeMem_Lock( Input_Buffer, Input_Size );
       { Set the return code }
        Write_24_BMP := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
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
        My_Image: ^Image_Type absolute Image;
        My_Result: Integer_Type;
        My_Heading: My_Header;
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRWBmpT.' + Title + ': Invalid Image', My_Result );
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
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRWBmpT.' + Title + ': My_Image.Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Write_BMP_Image := My_Result;
              Exit;
            End;
        Progress := 0;
       { Set up the heading }
        With My_Heading do
          Begin
            Part1.Signature := $4D42;
            Part1.Reserved[ 1 ] := 0;
            Part1.Reserved[ 2 ] := 0;
            Part1.Information_Size := 12;
            Part2.Bits := 24;
            Part2.BitPlanes := 1;
            Part2.Height := My_Image^.Y_Area;
            Part2.Width := My_Image^.X_Area;
            Part1.Header_Size := SizeOf( My_Header );
            Part1.File_Size := Part1.Header_Size + LongInt( SizeOf( OS2_Color_Data_Type ) * Part2.Height *
                                                            Double_Word_Alignment( Part2.Width ) );
          End;
       { Write the heading }
        My_Result := File_Write( Outfile, My_Heading, SizeOf( My_Heading ) );
       { Write the image data }
        If My_Result = 0
          then
            My_Result := Write_24_BMP( Outfile, Image, My_Heading.Part2.Height, My_Heading.Part2.Width, Progress );
       { Set the return code }
        Internal_Write_BMP_Image := My_Result;
       { Unlock the image }
        My_Result := My_Image^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRWBmpT.' + Title + ': My_Image.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Write_BMP_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRWBmpT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWBmpT initialized' );
   {$EndIf}
  End.



