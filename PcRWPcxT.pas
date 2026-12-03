(*****************************************************************************

  Picture Read/Write PCX TrueColor
    Unit version 1.11

  This unit contains PCX image reading and writing procedures for the
    Image unit.

  Features:
    - Reads images in PCX formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Writes image in PCX format.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - derived from the PcRdPcxT and PcWrPcxT units.
    1.01 - Updated code for tracing.
    1.10 - Updated for revised PicPCXCr.
    1.11 - Minor changes to reduce code size.

  Authors:
    Paul Renaud - 2020-2022, 2015-2018, 1996-1999, 2001-2003.

  Dedication:
    To my great uncle Dave Reno RIP, the first programmer in the family.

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

Unit PcRWPcxT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

(***************************************

  Function:  Internal read PCX image.

    This function attempts to read in a
    PCX image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail. It returns zero if
    successful, otherwise an error code.

    Supports
      1, 2, 4, 8 bits per plain line and
        any number of planes, truncated
        to 8 bits of course.
      8 bits by 3 plains for 24 bit PCX
        files.
      improperly formated PCX files.

***************************************)

    Function Internal_Read_PCX_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Internal write PCX image.

    This function attempts to write out
    a PCX image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    If Include_ALpha is true, the file
    written will include the alpha
    channels as an 4th plane, otherwise
    it will include only 3 planes.
    Progress is updated while the file
    is written and can be monitored by
    the calling code.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Internal_Write_PCX_Image( Var Outfile: File; Image: Pointer;
                                       Include_Alpha: Boolean; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ColorBse,
      ECodes,
      FileIO,
      ImagesT,
      ImgBaseT,
      ImgCoreT,
      ImgSprtT,
      MemLock,
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss,
      PicPcxCr,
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
     { Defines the size of the color element }
      Image_Element_Size = SizeOf( Color_Type );

    Type
     { This defines the decoder object type }
      My_Decoder = Object( PCX_Decoder_Type )
                     Image: Pointer;
                     Color_Array: Color_Array_Type;
                     Constructor Start;
                     Procedure Add_New_Line_To_Image( Var Data: Memory_Byte_Type; YCount: LongInt ); virtual;
                     Function  Read_8_PCX( Var Infile: File; Var Progress: Word ): LongInt;
                     Function  Read_24_PCX( Var Infile: File; Var Progress: Word ): LongInt;
                     Function  Read_32_PCX( Var Infile: File; Var Progress: Word ): LongInt;
                     Procedure Convert_EGA_Palette( Var Data );
                     Function  Read_PCX_Palette( Var Infile: File ): LongInt;
                   End;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Translate 3 to DWords.

    This procedure takes an array of un-
    compressed 24 bit pixels and reduces
    it into image values.

***************************************)

    Procedure Translate_3_To_DWords( Var Source, Destination; Amount: Word_Type );
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: DImage_Type absolute Destination;
        Color1: LongInt;
        Color2: Image_Element absolute Color1;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Translate_3_to_DWords starting' );
       {$EndIf}
        For Indexer := 1 to Amount do
          Begin
            Color1 := Map_Color( Source_Map[ Indexer ], Source_Map[ Indexer + ( Amount * 2 ) ],
                                 Source_Map[ Indexer + Amount ], 255 );
            Destination_Map[ Indexer ] := Color2;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Translate_3_To_DWords finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Translate 4 to DWords.

    This procedure takes an array of un-
    compressed 24 bit pixels and reduces
    it into image values.

***************************************)

    Procedure Translate_4_To_DWords( Var Source, Destination; Amount: Word_Type );
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: DImage_Type absolute Destination;
        Color1: LongInt;
        Color2: Image_Element absolute Color1;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Translate_4_to_DWords starting' );
       {$EndIf}
        For Indexer := 1 to Amount do
          Begin
            Color1 := Map_Color( Source_Map[ Indexer ], Source_Map[ Indexer + ( Amount * 2 ) ],
                                 Source_Map[ Indexer + Amount ], Source_Map[ Indexer+ ( Amount * 3 ) ] );
            Destination_Map[ Indexer ] := Color2;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Translate_4_To_DWords finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  My Decoder - Start.

    This method starts the object
    structure.

***************************************)

    Constructor My_Decoder.Start;
      Const
        Title = 'My_Decoder.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        SetUp;
        Image := Nil;
        FillChar( Color_Array, SizeOf( Color_Array ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My Decoder - Add new line to image.

     This method writes the data to the image.

*************************************************)

    Procedure My_Decoder.Add_New_Line_To_Image( Var Data: Memory_Byte_Type; YCount: LongInt );
      Const
        Title = 'My_Decoder.Add_New_Line_To_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Add_Line_To_Image_Bytes( Data, Image, YCount, Color_Array );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  My Decoder - Read PCX Palette.

    This function attempts to read in the VGA
    palette from a 256 color PCX file.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function My_Decoder.Read_PCX_Palette( Var Infile: File ): LongInt;
      Const
        Title = 'My_Decoder.Read_PCX_Palette';
      Var
        Size,
        My_Result,
        Position_Holder: LongInt;
        Verify_Code: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Save the current file position }
        My_Result := File_Position( Infile, Position_Holder );
       { Get size of file }
        If My_Result = 0
          then
            My_Result := File_Size( Infile, Size );
       { Goto the beginning of where the palette is }
        If My_Result = 0
          then
            My_Result := File_Seek( Infile, Size - 769 );
       { Read in the verify code }
        If My_Result = 0
          then
            My_Result := File_Read( Infile, Verify_Code, 1 );
       { If code is valid, read in the palette }
        If ( My_Result = 0 ) and ( Verify_Code = 12 )
          then
            My_Result := Read_Color_Map( Infile, Color_Array, 256, True );
       { Return to the starting position in the file }
        If My_Result = 0
          then
            My_Result := File_Seek( Infile, Position_Holder );
       { Set the return code }
        Read_PCX_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My Decoder - Convert EGA palette.

    This procedure converts the given EGA palette
    to the system values needed for remapping.

*************************************************)

    Procedure My_Decoder.Convert_EGA_Palette( Var Data );
      Const
        Title = 'My_Decoder.Convert_EGA_Palette';
      Var
        Color_Map: Color_Map_Type absolute Data;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Map_Colors( Color_Map, Color_Array, 16, True );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  My Decoder - Read 8 PCX.

    This function reads in a 8 bit per
    pixel PCX image from the file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function My_Decoder.Read_8_PCX( Var Infile: File; Var Progress: Word ): LongInt;
      Const
        Title = 'My_Decoder.Read_8_PCX';
      Var
        Read_Buffer: Pointer;
        YCount,
        My_Result: LongInt;
        Read_Size,
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine block size }
        Read_Size := Header.Bytes_Per_Line + 256;
       { Attempt buffer allocation }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_8_PCX := Out_Of_Memory;
              Exit;
            End;
       { Decode image }
        YCount := 1;
        Progress_Adjustment := $FFFF div Height;
        Repeat
          My_Result := Decode_PCX_Read( Infile, Read_Buffer^, Header.Bytes_Per_Line );
          If My_Result = 0
            then
              Add_Line_To_Image_Bytes( Read_Buffer^, Image, YCount, Color_Array );
          Update_Progress( Progress, Progress_Adjustment );
          Inc( YCount );
        Until ( YCount > Height ) or ( My_Result <> 0 );
       { Dispose of the read buffer }
        FreeMem_Lock( Read_Buffer, Read_Size );
       { Set the return code }
        Read_8_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  My Decoder - Read 24 PCX.

    This function reads in a 24 bit per
    pixel PCX image from the file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function My_Decoder.Read_24_PCX( Var Infile: File; Var Progress: Word ): LongInt;
      Const
        Title = 'My_Decoder.Read_24_PCX';
      Var
        Read_Buffer,
        Translate_Buffer: Pointer;
        YCount,
        My_Result,
        Read_Size,
        Total_Pixels,
        Translate_Size: LongInt;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Calculate buffer sizes }
        Total_Pixels := Header.Bytes_Per_Line * 3;
        Read_Size := Total_Pixels + 256;
        Translate_Size := Succ( Header.Bytes_Per_Line * Image_Element_Size );
       { Attempt to allocate the read buffer }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Attempt to allocate the translate buffer }
        If Translate_Size <= BlockAvail
          then
            GetMem_Lock( Translate_Buffer, Translate_Size )
          else
            Translate_Buffer := Nil;
       { Check allocations }
        If ( Read_Buffer <> Nil ) and ( Translate_Buffer <> Nil )
          then
            Begin
             { Decode the image }
              YCount := 1;
              Progress_Adjustment := $FFFF div Height;
              Repeat
                My_Result := Decode_PCX_Read( Infile, Read_Buffer^, Total_Pixels );
                If My_Result = 0
                  then
                    Begin
                      Translate_3_To_DWords( Read_Buffer^, Translate_Buffer^, Header.Bytes_Per_Line );
                      Add_Line_To_Image_DWords( Translate_Buffer^, Image, YCount );
                    End;
                Update_Progress( Progress, Progress_Adjustment );
                Inc( YCount );
              Until ( YCount > Height ) or ( My_Result <> 0 );
            End
          else
            My_Result := Out_Of_Memory;
       { Dispose of the read buffer }
        If Read_Buffer <> Nil
          then
            FreeMem_Lock( Read_Buffer, Read_Size );
       { Dispose of the translate buffer }
        If Translate_Buffer <> Nil
          then
            FreeMem_Lock( Translate_Buffer, Translate_Size );
       { Set the return code }
        Read_24_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  My Decoder - Read 32 PCX.

    This function reads in a 24 bit per
    pixel PCX image from the file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function My_Decoder.Read_32_PCX( Var Infile: File; Var Progress: Word ): LongInt;
      Const
        Title = 'My_Decoder.Read_32_PCX';
      Var
        Read_Buffer,
        Translate_Buffer: Pointer;
        YCount,
        My_Result,
        Read_Size,
        Total_Pixels,
        Translate_Size: LongInt;
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Total_Pixels := Header.Bytes_Per_Line * 4;
        Read_Size := Total_Pixels + 256;
        Translate_Size := Succ( Header.Bytes_Per_Line * Image_Element_Size );
       { Attempt to allocate read buffer }
        If Read_Size <= BlockAvail
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Attempt to allocate translate buffer }
        If Translate_Size <= BlockAvail
          then
            GetMem_Lock( Translate_Buffer, Translate_Size )
          else
            Translate_Buffer := Nil;
       { Check allocations }
        If ( Read_Buffer <> Nil ) and ( Translate_Buffer <> Nil )
          then
            Begin
             { Decode the image }
              YCount := 1;
              Progress_Adjustment := $FFFF div Height;
              Repeat
                My_Result := Decode_PCX_Read( Infile, Read_Buffer^, Total_Pixels );
                If My_Result = 0
                  then
                    Begin
                      Translate_4_To_DWords( Read_Buffer^, Translate_Buffer^, Header.Bytes_Per_Line );
                      Add_Line_To_Image_DWords( Translate_Buffer^, Image, YCount );
                    End;
                Update_Progress( Progress, Progress_Adjustment );
                Inc( YCount );
              Until ( YCount > Height ) or ( My_Result <> 0 );
            End
          else
            My_Result := Out_Of_Memory;
       { Dispose of read buffer }
        If Read_Buffer <> Nil
          then
            FreeMem_Lock( Read_Buffer, Read_Size );
       { Dispose of translate buffer }
        If Translate_Buffer <> Nil
          then
            FreeMem_Lock( Translate_Buffer, Translate_Size );
       { Set the return code }
        Read_32_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read PCX Image.

    As previously defined.

***************************************)

    Function Internal_Read_PCX_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Read_PCX_Image';
      Var
        My_Result: LongInt;
        PCX_Decoder: My_Decoder;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid thread }
        If Image = Nil
          then
            My_Result := Threads.Check_Thread( Thread )
          else
            My_Result := Invalid_Pointer;
       { Exit if thread doesn't check out }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, thread check error', My_Result );
             {$EndIf}
              Internal_Read_PCX_Image := My_Result;
              Exit;
            End;
       { Start progress }
        Progress := 0;
       { Set up the decoder }
        PCX_Decoder.Start;
       { Read & Check header }
        My_Result := PCX_Decoder.Read_Header( Infile );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Header error', My_Result );
             {$EndIf}
              Internal_Read_PCX_Image := My_Result;
              Exit;
            End;
        My_Result := Threads.Change_Thread_Encoding( Thread, PCX );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Change_Thread_Encoding error', My_Result );
             {$EndIf}
              Internal_Read_PCX_Image := My_Result;
              Exit;
            End;
       { Get Palatte }
        Case PCX_Decoder.Total_Bits_Per_Pixel of
{Conjecture}
          1:
            Begin
              PCX_Decoder.Color_Array[ 0 ] := Image_Element( Black );
              PCX_Decoder.Color_Array[ 1 ] := Image_Element( White );
            End;
{Conjecture}
          8:
            My_Result := PCX_Decoder.Read_PCX_Palette( Infile );
          24, 32:
            My_Result := 0;
          else
            PCX_Decoder.Convert_EGA_Palette( PCX_Decoder.Header.EGA_Palette )
        End; {case}
        If My_Result = 0
          then
            Begin { Alocate Buffer }
              Image := Allocate_Biggest_Possible_Buffer( PCX_Decoder.Width, PCX_Decoder.Height );
              If Image = Nil
                then
                  My_Result := Out_Of_Memory;
             { Set up for the decoder }
              PCX_Decoder.Image := Image;
            End;
       { Decode the image }
        If My_Result = 0
          then
            Case PCX_Decoder.Header.Bits_Per_Pixel of
              1:
                My_Result := PCX_Decoder.Read_1_PCX( Infile, Progress );
              2:
                My_Result := PCX_Decoder.Read_2_PCX( Infile, Progress );
              4:
                My_Result := PCX_Decoder.Read_4_PCX( Infile, Progress );
              8:
                Case PCX_Decoder.Header.Color_Planes of
                  1:
                    My_Result := PCX_Decoder.Read_8_PCX( Infile, Progress );
                  3:
                    My_Result := PCX_Decoder.Read_24_PCX( Infile, Progress );
                  4:
                    My_Result := PCX_Decoder.Read_32_PCX( Infile, Progress );
                  else
                    My_Result := Unsupported_Format;
                End; {case}
              else
                My_Result := Unsupported_Format;
            End; { case}
       { Set the return code }
        Internal_Read_PCX_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Extract Red.

    This procedure removes only the red
    portion of the image line, and
    returns it in the output array.

***************************************)

    Procedure Extract_Red( Var Input; Var Output; Amount: Word_Type );
      Var
        Input_Array: DImage_Type absolute Input;
        Output_Array: Memory_Byte_Type absolute Output;
        My_Index: Word_Type;
      Begin
        For My_Index := 1 to Amount do
          Output_Array[ My_Index ] := Input_Array[ My_Index ].Red;
      End;

{----------------------------------------------------------------------------}


(***************************************

  Procedure:  Extract Blue.

    This procedure removes only the blue
    portion of the image line, and
    returns it in the output array.

***************************************)

    Procedure Extract_Blue( Var Input; Var Output; Amount: Word_Type );
      Var
        Input_Array: DImage_Type absolute Input;
        Output_Array: Memory_Byte_Type absolute Output;
        My_Index: Word_Type;
      Begin
        For My_Index := 1 to Amount do
          Output_Array[ My_Index ] := Input_Array[ My_Index ].Blue;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Extract Green.

    This procedure removes only the
    green portion of the image line, and
    returns it in the output array.

***************************************)

    Procedure Extract_Green( Var Input; Var Output; Amount: Word_Type );
      Var
        Input_Array: DImage_Type absolute Input;
        Output_Array: Memory_Byte_Type absolute Output;
        My_Index: Word_Type;
      Begin
        For My_Index := 1 to Amount do
          Output_Array[ My_Index ] := Input_Array[ My_Index ].Green;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Extract Alpha.

    This procedure removes only the
    alpha channel portion of the image
    line, and returns it in the output
    array.

***************************************)

    Procedure Extract_Alpha( Var Input; Var Output; Amount: Word_Type );
      Var
        Input_Array: DImage_Type absolute Input;
        Output_Array: Memory_Byte_Type absolute Output;
        My_Index: Word_Type;
      Begin
        For My_Index := 1 to Amount do
          Output_Array[ My_Index ] := Input_Array[ My_Index ].Alpha;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write 32 PCX.

    This function writes out a 32 bit
    per pixel PCX image to the file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_32_PCX( Var Outfile: File; Image: Pointer; Height,
                           Bytes_Per_Line: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Write_32_PCX';
      Var
        Read_Buffer,
        Write_Buffer: Pointer;
        Y_Count: LongInt;
        My_Result: Integer_Type;
        Read_Size,
        Write_Size,
        Progress_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Deterine buffer size }
        Read_Size := ( Bytes_Per_Line * SizeOf( Image_Element ) ) + 256;
       { Attempt to allocate the read buffer }
        If BlockAvail > Read_Size
          then
            GetMem_Lock( Read_Buffer, Read_Size )
          else
            Read_Buffer := Nil;
       { Check allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory error' );
             {$EndIf}
              Write_32_PCX := Out_Of_Memory;
              Exit;
            End;
       { Determine buffer size }
        Write_Size := Bytes_Per_Line + 256;
       { Attempt to allocate the write buffer }
        If BlockAvail <= Write_Size
          then
            Write_Buffer := Nil
          else
            GetMem_Lock( Write_Buffer, Write_Size );
       { Check allocation }
        If Write_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory error' );
             {$EndIf}
              Write_32_PCX := Out_Of_Memory;
              FreeMem_Lock( Read_Buffer, Read_Size );
              Exit;
            End;
       { Write the image }
        Y_Count := 1;
        Progress_Amount := $FFFF div Height;
        Repeat
         { Get the specified row from the image }
          Get_Line_From_Image( Read_Buffer^, Image, Y_Count );
         { Extract the Red elements from the read buffer }
          Extract_Red( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
         { Write the Red elements to the file }
          My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
          If My_Result = 0
            then
              Begin
               { Extract the Green elements from the read buffer }
                Extract_Green( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
               { Write the Green elements to the file }
                My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
              End;
          If My_Result = 0
            then
              Begin
               { Extract the Blue elements from the read buffer }
                Extract_Blue( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
               { Write the blue elements to the file }
                My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
              End;
          If My_Result = 0
            then
              Begin
               { Extract the Alpha elements from the read buffer }
                Extract_Alpha( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
               { Write the Alpha elements to the file }
                My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
              End;
          Update_Progress( Progress, Progress_Amount );
          Inc( Y_Count );
        Until ( Y_Count > Height ) or ( My_Result <> 0 );
       { Dispose of the buffers }
        FreeMem_Lock( Read_Buffer, Read_Size );
        FreeMem_Lock( Write_Buffer, Write_Size );
       { Set the return code }
        Write_32_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write 24 PCX.

    This function writes out a 24 bit
    per pixel PCX image to the file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_24_PCX( Var Outfile: File; Image: Pointer; Height,
                           Bytes_Per_Line: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Write_24_PCX';
      Var
        Read_Buffer,
        Write_Buffer: Pointer;
        Y_Count: LongInt;
        My_Result: Integer_Type;
        Read_Size,
        Write_Size,
        Progress_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Read_Size := ( Bytes_Per_Line * SizeOf( Image_Element ) ) + 256;
       { Attempt to allocate read buffer }
        If BlockAvail <= Read_Size
          then
            Read_Buffer := Nil
          else
            GetMem_Lock( Read_Buffer, Read_Size );
       { Check allocation }
        If Read_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory error' );
             {$EndIf}
              Write_24_PCX := Out_Of_Memory;
              Exit;
            End;
       { Determine buffer size }
        Write_Size := Bytes_Per_Line + 256;
       { Attempt to allocate write buffer }
        If BlockAvail <= Write_Size
          then
            Write_Buffer := Nil
          else
            GetMem_Lock( Write_Buffer, Write_Size );
       { Check allocation }
        If Write_Buffer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory error' );
             {$EndIf}
              Write_24_PCX := Out_Of_Memory;
              FreeMem_Lock( Read_Buffer, Read_Size );
              Exit;
            End;
       { Write the image }
        Y_Count := 1;
        Progress_Amount := $FFFF div Height;
        Repeat
         { Get the specified row from the image }
          Get_Line_From_Image( Read_Buffer^, Image, Y_Count );
         { Extract the Red elements from the read buffer }
          Extract_Red( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
         { Write the Red elements to the file }
          My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
          If My_Result = 0
            then
              Begin
               { Extract the Green elements from the read buffer }
                Extract_Green( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
               { Write the Green elements to the file }
                My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
              End;
          If My_Result = 0
            then
              Begin
               { Extract the Blue elements from the read buffer }
                Extract_Blue( Read_Buffer^, Write_Buffer^, Bytes_Per_Line );
               { Write the blue elements to the file }
                My_Result := Encode_PCX_Write( Outfile, Write_Buffer^, Bytes_Per_Line );
              End;
          Update_Progress( Progress, Progress_Amount );
          Inc( Y_Count );
        Until ( Y_Count > Height ) or ( My_Result <> 0 );
       { Dispose of the buffers }
        FreeMem_Lock( Read_Buffer, Read_Size );
        FreeMem_Lock( Write_Buffer, Write_Size );
       { Set the return code }
        Write_24_PCX := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal Write PCX Image.

    As previously defined.

***************************************)

    Function Internal_Write_PCX_Image( Var Outfile: File; Image: Pointer;
                                       Include_Alpha: Boolean; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Write_PCX_Image';
      Var
        My_Image: ^Image_Type absolute Image;
        My_Result: Integer_Type;
        PCX_Heading: PCX_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Test for a valid image }
        If Image <> Nil
          then
            If Valid_Image( Image )
              then
                My_Result := 0
              else
                My_Result := Invalid_Structure
          else
            My_Result := Invalid_Pointer;
       { Exit if image is invalid }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid image' );
             {$EndIf}
              Internal_Write_PCX_Image := My_Result;
              Exit;
            End;
       { Lock the image }
        My_Result := My_Image^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Write_PCX_Image := My_Result;
              Exit;
            End;
       { Set default return code }
        Internal_Write_PCX_Image := 0;
       { Initialize the progress amount }
        Progress := 0;
       { Initialize the header }
        FillChar( PCX_Heading, SizeOf( PCX_Header ), #0 );
       { Fill the header information }
        With PCX_Heading do
          Begin
            Signature := 10;
            Version := 5; { 0, 2, 3, 5 }
            Encoding := 1;
            X_Minimum := 0;
            Y_Minimum := 0;
            X_Maximum := Pred( My_Image^.X_Area );
            Y_Maximum := Pred( My_Image^.Y_Area );
            Bits_Per_Pixel := 8;
            If Include_Alpha
              then
                Color_Planes := 4
              else
                Color_Planes := 3;
            Bytes_Per_Line := Double_Word_Alignment( X_Maximum );
            Horizontal_Resolution := X_Maximum;
            Vertical_Resolution := Y_Maximum;
            Reserved := 0;
            Palette_Type := 1;
            Horizontal_Screen_Size := 1960;
            Vertical_Screen_Size := 1024;
          End;
       { Write out the header }
        My_Result := File_Write( Outfile, PCX_Heading, SizeOf( PCX_Heading ) );
       { Write out the image data }
        If My_Result = 0
          then
            If Include_Alpha
              then
                My_Result := Write_32_PCX( Outfile, Image, My_Image^.Y_Area, PCX_Heading.Bytes_Per_Line, Progress )
              else
                My_Result := Write_24_PCX( Outfile, Image, My_Image^.Y_Area, PCX_Heading.Bytes_Per_Line, Progress );
       { Release the image }
        My_Result := My_Image^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Internal_Write_PCX_Image := My_Result;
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
    TSetup( Trace_File, 'PcRWPcxT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWPcxT initialized' );
   {$EndIf}
  End.


