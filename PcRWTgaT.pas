(*****************************************************************************

  Picture Read/Write TGA TrueColor
    Unit version 1.22

  This unit contains TGA image reading and decoding procedures for the
    Image unit.

  Features:
    - Reads images in the TGA image format.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Writes images in the TGA image file format.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.
    - Some image types are yet untested.
    - Most compilers are fine with certain assignments, but SpeedPascal/2 is
      very picky about types even if they're the exact same thing.

  Versions
    1.00 - Original version created from PcRdTgaT and PcWtTgaT units.
    1.01 - Minor code improvments.
    1.02 - Updated code for tracing.
    1.10 - Updated code for updated PicTgaCr.
    1.11 - Minor code changes.
    1.12 - Code changes to reduce size.
    1.20 - Updated code to support types 3 & 11.
    1.21 - Update to support updated PicTGACr unit.
    1.22 - Minor tweak to improve speed.

  Authors:
    Paul Renaud - 2026, 2020-2022, 2015-2018, 1996-1999, 2001-2003.

  Dedication:
    To my great aunt Edith. RIP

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

Unit PcRWTgaT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

(***************************************

  Function:  Internal read TGA image.

    This function attempts to read in a
    TGA image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.
      -  Currently it supports image
         format types 1, 2, 9 and 10.
      -  Does not yet support interlaced
         images.
      -  Not tested for all possible
         formats.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Internal_Read_TGA_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Internal write TGA image.

    This function attempts to write out
    a TGA image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    Progress is updated as the function
    works and can be monitored with
    other code.  The function returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Internal_Write_TGA_Image( Var Outfile: File; Image: Pointer; Include_Alpha,
                                       Compression: Boolean; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Implements a few extra features for debugging purposes }
    {$UnDef Debug}
    {$Define noDebug}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
      FileIO,
      ImagesT,
      ImgBase,
      ImgBaseT,
      ImgCoreT,
      ImgSprtT,
      MemLock,
      MiscBase,
      PicRdCrT,
      PicRdCrC,
      PicTgaCr,
      PicWrCrT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss,
      ColorBse;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { This defines the maximum size of a run block }
      Block_Max = 120;  { must be no greater than 127 }

     { Holds the size of an image element }
      Image_Element_Size = SizeOf( Color_Type );

    Type
     { Define common TGA palettes }
      TGA_24Bit_Array = packed Array[ 1 .. 64000 ] of Three_Data_Type;
      TGA_32Bit_Array = packed Array[ 1 .. 64000 ] of Four_Data_Type;

     { Define the array type }
      Long_Color_Array_Type = packed Array[ 0 .. ( Memory_Block_Limit div Image_Element_Size ) ] of Color_Type;

     { This defines the base decoder }
      Decoder_Type = Object( TGA_Decoder_Type )
                       Constructor Initialize;
                       Destructor  Uninitialize;
                      { These are overrides }
                       Function Get_2_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                       Function Get_3_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                       Function Get_4_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                     End;

   {$IfDef Trace}
    Var
     { Define the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map bytes to line.

    This procedure puts the given byte
    line of the TGA image into the
    image.

***************************************)

    Procedure Map_Bytes_To_Line( Var Source, Destination; Width: Word_Type; Const Color_Array: Long_Color_Array_Type );
      Const
        Title = 'Map_Bytes_To_Line';
      Var
        Source_Line: Memory_Byte_Type absolute Source;
        Destination_Line: DImage_Type absolute Destination;
        Color1: Image_Element;
        Color2: Color_Type absolute Color1;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Begin
            Color2 := Color_Array[ Source_Line[ Indexer ] ];
            Destination_Line[ Indexer ] := Color1;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map words to line.

    This procedure puts the given word
    line of the TGA image into the
    image.

***************************************)

    Procedure Map_Words_To_Line( Var Source, Destination; Width: Word_Type; Const Color_Array: Long_Color_Array_Type );
      Const
        Title = 'Map_Words_To_Line';
      Var
        Source_Line: Memory_Word_Type absolute Source;
        Destination_Line: DImage_Type absolute Destination;
        Color1: Image_Element;
        Color2: Color_Type absolute Color1;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Begin
            Color2 := Color_Array[ Source_Line[ Indexer ] ];
            Destination_Line[ Indexer ] := Color1;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert words to dwords.

    This procedure puts the given word
    line of the TGA image into the
    image.

***************************************)

    Procedure Convert_Words_To_DWords( Var Source, Destination; Width: Word_Type );
      Const
        Title = 'Convert_Words_To_DWords';
      Var
        Source_Line: Memory_Word_Type absolute Source;
        Destination_Line: DImage_Type absolute Destination;
        Color1: LongInt;
        Color2: Image_Element absolute Color1;
        Indexer: Word_Type;
        Red,
        Blue,
        Green,
        Alpha,
        Attribute: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Begin
            Uncompress_TGA_Word( Source_Line[ Indexer ], Red, Blue, Green, Attribute );
            If Attribute <> 0
              then
                Alpha := 0
              else
                Alpha := 255;
            Color1 := Map_Color( Red, Blue, Green, Alpha );
            Destination_Line[ Indexer ] := Color2;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert three to dwords.

    This procedure puts the given three
    byte line of the TGA image into the
    image.

***************************************)

    Procedure Convert_Three_To_Dwords( Var Source, Destination; Width: Word_Type );
      Const
        Title = 'Convert_Three_To_Dwords';
      Var
        Source_Line: Triplet_Array_Type absolute Source;
        Destination_Line: DImage_Type absolute Destination;
        Color1: LongInt;
        Color2: Image_Element absolute Color1;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          With Source_Line[ Indexer ] do
            Begin
              Color1 := Map_Color( Red, Blue, Green, 255 );
              Destination_Line[ Indexer ] := Color2;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert four to DWords.

    This procedure puts the given four
    byte line of the TGA image into the
    image.

***************************************)

    Procedure Convert_Four_To_DWords( Var Source, Destination; Width: Word_Type );
      Const
        Title = 'Convert_Four_To_DWords';
      Var
        Source_Line: Quad_Array_Type absolute Source;
        Destination_Line: DImage_Type absolute Destination;
        Color1: LongInt;
        Color2: Image_Element absolute Color1;
        Indexer: Word_Type;
        Alpha: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          With Source_Line[ Indexer ] do
            Begin
              Alpha := 255 - Attribute;
              Color1 := Map_Color( Red, Blue, Green, Alpha );
              Destination_Line[ Indexer ] := Color2;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map grays to line.

    This procedure converts the given
    array of bytes to image elements.

***************************************)

    Procedure Map_Grays_To_Line( Var Source, Destination; Width: Word_Type );
      Const
        Title = 'Map_Grays_To_Line';
      Var
        Source_Line: Memory_Byte_Type absolute Source;
        Destination_Line: DImage_Type absolute Destination;
        Pixel: Image_Element;
        Indexer: Word_Type;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Pixel.Alpha := $FF;
        For Indexer := 1 to Width do
          Begin
           { Determine the value }
            Value := Source_Line[ Indexer ];
           { Map to color }
            Pixel.Red := Value;
            Pixel.Blue := Value;
            Pixel.Green := Value;
           { Set the value }
            Destination_Line[ Indexer ] := Pixel;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Decoder Type - Initialize.

    This constructor sets up the object.

*************************************************)

    Constructor Decoder_Type.Initialize;
      Const
        Title = 'Decoder_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        SetUp( SizeOf( Image_Element ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Decoder Type - Uninitialize.

    This method clears sets up the object.

*************************************************)

    Destructor Decoder_Type.Uninitialize;
      Const
        Title = 'Decoder_Type.Uninitialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of Palette }
        If Color_Array <> Nil
          then
            Begin
              FreeMem_Lock( Color_Array, Color_Array_Size );
              Color_Array := Nil;
              Color_Array_Size := 0;
            End;
       { Dispose of readbuffer, if it was used }
        If My_Buffer_Size <> 0
          then
            Begin
              FreeMem_Lock( My_Buffer, My_Buffer_Size );
              My_Buffer := Nil;
              My_Buffer_Size := 0;
            End;
        Do_Read := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Get 2 byte Palette.

    This function attempts to read in the 2 byte
    TGA color palette.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Get_2_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Get_2_Byte_Palette';
      Var
        Palette: ^Long_Color_Array_Type;
        Color1,
        My_Result: LongInt;
       {$IfDef SpeedPascal}
        Color2: Color_Type absolute Color1;
       {$Else}
        Color2: Image_Element absolute Color1;
       {$EndIf}
        Data: Word;
        Indexer: Word_Type;
        Red,
        Blue,
        Green,
        Alpha,
        Attribute: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Color_Array_Size := Succ( Start + Length ) * Image_Element_Size;
       { Attempt the allocation }
        If Color_Array_Size <= BlockAvail
          then
            GetMem_Lock( Color_Array, Color_Array_Size )
          else
            Color_Array := Nil;
       { Check allocation }
        If Color_Array = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' Exiting, Memory allocation error' );
             {$EndIf}
              Get_2_Byte_Palette := Out_Of_Memory;
              Exit;
            End;
       { Clear the buffer }
        FillChar( Color_Array^, Color_Array_Size, #0 );
       { Read in the palette }
        My_Result := 0;
        Palette := Color_Array;
        Indexer := 0;
        While ( My_Result = 0 ) and ( Indexer < Length ) do
          Begin
            My_Result := File_Read( Infile, Data, SizeOf( Data ) );
            If My_Result = 0
              then
                Begin
                  Uncompress_TGA_Word( Data, Red, Blue, Green, Attribute );
                  If Attribute <> 0
                    then
                      Alpha := 0
                    else
                      Alpha := 255;
                  Color1 := Map_Color( Red, Blue, Green, Alpha );
                  Palette^[ Start + Indexer ] := Color2;
                End;
            Inc( Indexer );
          End;
       { Set the return code }
        Get_2_Byte_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder type - Get 3 byte palette.

    This function attempts to read in the 3 byte
    TGA color palette.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Get_3_Byte_Palette( Var Infile: File; Start, Length: Word ): LongInt;
      Const
        Title = 'Decoder_Type.Get_3_Byte_Palette';
      Var
        Palette: ^Long_Color_Array_Type;
        Color1,
        My_Result: LongInt;
       {$IfDef SpeedPascal}
        Color2: Color_Type absolute Color1;
       {$Else}
        Color2: Image_Element absolute Color1;
       {$EndIf}
        Indexer: Word_Type;
        Data: Three_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Color_Array_Size := Succ( Start + Length ) * Image_Element_Size;
       { Attempt buffer allocation }
        If Color_Array_Size <= BlockAvail
          then
            GetMem_Lock( Color_Array, Color_Array_Size )
          else
            Color_Array := Nil;
       { Check allocation }
        If Color_Array = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Get_3_Byte_Palette := Out_Of_Memory;
              Exit;
            End;
       { Clear the buffer }
        FillChar( Color_Array^, Color_Array_Size, #0 );
       { Read in the palette }
        My_Result := 0;
        Palette := Color_Array;
        Indexer := 0;
        While ( My_Result = 0 ) and ( Indexer < Length ) do
          Begin
            My_Result := File_Read( Infile, Data, SizeOf( Data ) );
            If My_Result = 0
              then
                Begin
                  Color1 := Map_Color( Data.Red, Data.Blue, Data.Green, 255 );
                  Palette^[ Start + Indexer ] := Color2;
                End;
            Inc( Indexer );
          End;
       { Set the return code }
        Get_3_Byte_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Get 4 byte palette.

    This function attempts to read in the 4 byte
    TGA color palette.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Get_4_Byte_Palette( Var Infile: File; Start, Length: Word ): LongInt;
      Const
        Title = 'Decoder_Type.Get_4_Byte_Palette';
      Var
        Palette: ^Long_Color_Array_Type;
        Color1,
        My_Result: LongInt;
       {$IfDef SpeedPascal}
        Color2: Color_Type absolute Color1;
       {$Else}
        Color2: Image_Element absolute Color1;
       {$EndIf}
        Data: Four_Data_Type;
        Indexer: Word_Type;
        Alpha: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Color_Array_Size := Succ( Start + Length ) * Image_Element_Size;
       { Attempt buffer allocation }
        If Color_Array_Size <= BlockAvail
          then
            GetMem_Lock( Color_Array, Color_Array_Size )
          else
            Color_Array := Nil;
       { Check allocation }
        If Color_Array = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Get_4_Byte_Palette := Out_Of_Memory;
              Exit;
            End;
       { Clear the palette }
        FillChar( Color_Array^, Color_Array_Size, #0 );
       { Read in the palette }
        My_Result := 0;
        Palette := Color_Array;
        Indexer := 0;
        While ( My_Result = 0 ) and ( Indexer < Length ) do
          Begin
            My_Result := File_Read( Infile, Data, SizeOf( Data ) );
            If My_Result = 0
              then
                Begin
                  Alpha := 255 - Data.Attribute;
                  Color1 := Map_Color( Data.Red, Data.Blue, Data.Green, Alpha );
                  Palette^[ Start + Indexer ] := Color2;
                End;
            Inc( Indexer );
          End;
       { Set the return code }
        Get_4_Byte_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 1 read.

    This function attempts to read in a
    line of information and puts it in
    the Image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_1_Read( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size,
                          Width: Word; Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): LongInt;
      Var
        Hold: Long_Color_Array_Type absolute Palette;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_1_Read starting' );
       {$EndIf}
       { Read in the data }
        My_Result := File_Read( Infile, Data^, Read_Size );
       { Convert the data }
        If My_Result = 0
          then
            Case Size of
              1:
                Map_Bytes_To_Line( Data^, Destination^, Width, Hold );
              2:
                Map_Words_To_Line( Data^, Destination^, Width, Hold );
              else
                My_Result := Internal_Error;
            End; {case}
        If My_Result = 0
          then
            Add_Line_To_Image_DWords( Destination^, Image, Y );
       { Set the return code }
        Type_1_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_1_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 2 read.

    This function attempts to read in a
    line of information and puts it in
    the Image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_2_Read( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size,
                          Width: Word; My_Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): LongInt;
      Var
        Where,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_2_Read starting' );
       {$EndIf}
       { Read in the data }
        My_Result := File_Read( Infile, Data^, Read_Size );
       { Convert the data }
        If My_Result = 0
          then
            With Image_Type( Image^ ) do
              Begin
                Where := Get_Offset( 1, Y );
                Case My_Size of
                  2:
                    Convert_Words_To_DWords( Data^, Image_Area^[ Where ], Width );
                  3:
                    Convert_Three_To_DWords( Data^, Image_Area^[ Where ], Width );
                  4:
                    Convert_Four_To_DWords( Data^, Image_Area^[ Where ], Width );
                  else
                    My_Result := Internal_Error;
                End; {Case}
              End;
       { Set the return code }
        Type_2_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_2_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 3 read.

    This function attempts to read in a
    line of information and puts it in
    the Image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_3_Read( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size,
                          Width: Word; My_Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): LongInt;
      Const
        Title = 'Type_3_Read';
      Var
        Hold: Long_Color_Array_Type absolute Palette;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the data }
        My_Result := File_Read( Infile, Data^, Read_Size );
       { Convert the data }
        If My_Result = 0
          then
            Case My_Size of
              1:
                Map_Grays_To_Line( Data^, Destination^, Width );
              else
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': My_Size is', My_Size );
                 {$EndIf}
                  My_Result := Out_Of_Range;
                End;
            End; {case}
        If My_Result = 0
          then
            Add_Line_To_Image_DWords( Destination^, Image, Y );
       { Set the return code }
        Type_3_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 9 read.

    This function attempts to read in a
    line of information and puts it in
    the Image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_9_Read( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size,
                          Width: Word; Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): LongInt;
      Var
        Hold: Long_Color_Array_Type absolute Palette;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_9_Read starting' );
       {$EndIf}
       { Read in the data }
        My_Result := TGA_Read_Buffer( Infile, Data, Read_Size, Size, My_Index, My_Buffer_Size, My_Buffer );
       { Convert the data }
        If My_Result = 0
          then
            Case Size of
              1:
                Map_Bytes_To_Line( Data^, Destination^, Width, Hold );
              2:
                Map_Words_To_Line( Data^, Destination^, Width, Hold );
              else
                My_Result := Internal_Error;
            End; {case}
       { Put the data in the image }
        If My_Result = 0
          then
            Add_Line_To_Image_DWords( Destination^, Image, Y );
       { Set the return code }
        Type_9_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_9_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 10 read.

    This function attempts to read in a
    line of information and puts it in
    the Image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_10_Read( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size,
                           Width: Word; Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                           Var My_Buffer: Memory_Byte_Pointer; Var Palette ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_10_Read starting' );
       {$EndIf}
       { Read in the data }
        My_Result := TGA_Read_Buffer( Infile, Data, Read_Size, Size, My_Index, My_Buffer_Size, My_Buffer );
       { Convert the data }
        If My_Result = 0
          then
            Case Size of
              2:
                Convert_Words_To_DWords( Data^, Destination^, Width );
              3:
                Convert_Three_To_DWords( Data^, Destination^, Width );
              4:
                Convert_Four_To_DWords( Data^, Destination^, Width );
              else
                My_Result := Internal_Error;
            End; {case}
       { Put the data in the image }
        If My_Result = 0
          then
            Add_Line_To_Image_DWords( Destination^, Image, Y );
       { Set the return code }
        Type_10_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_10_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 11 read.

    This function attempts to read in a
    line of information and puts it in
    the Image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_11_Read( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size,
                           Width: Word; My_Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                           Var My_Buffer: Memory_Byte_Pointer; Var Palette ): LongInt;
      Const
        Title = 'Type_11_Read';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the data }
        My_Result := TGA_Read_Buffer( Infile, Data, Read_Size, My_Size, My_Index, My_Buffer_Size, My_Buffer );
       { Convert the data }
        If My_Result = 0
          then
            Case My_Size of
              1:
                Map_Grays_To_Line( Data^, Destination^, Width );
              else
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': My_Size is', My_Size );
                 {$EndIf}
                  My_Result := Out_Of_Range;
                End;
            End; {case}
       { Put the data in the image }
        If My_Result = 0
          then
            Add_Line_To_Image_DWords( Destination^, Image, Y );
       { Set the return code }
        Type_11_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read TGA image.

    As previously defined.

***************************************)

    Function Internal_Read_TGA_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Read_TGA_Image';
      Var
        My_Result: LongInt;
        Decoder: Decoder_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Decoder.Initialize;
       { Check for valid image & Thread }
        If Image = Nil
          then
            My_Result := Threads.Check_Thread( Thread )
          else
            My_Result := Invalid_Pointer;
       { Read & check header }
        If My_Result = 0
          then
            My_Result := Decoder.Read_Header( Infile );
        If My_Result = 0
          then
            Begin
             { Initialize progress }
              Progress := 0;
             { Alocate Buffer }
              Image := Allocate_Biggest_Possible_Buffer( Decoder.Header.Width, Decoder.Header.Height );
              If Image = Nil
                then
                  My_Result := Out_Of_Memory;
            End;
        If My_Result = 0
          then
            My_Result := Threads.Change_Thread_Encoding( Thread, TGA );
       { Read image & Decode }
        If My_Result = 0
          then
            Begin
              Decoder.Do_Read := Nil;
              Case Decoder.Header.Image_Encoding_Type of
                1:
                 {$IfDef FreePascal}
                  Decoder.Do_Read := @Type_1_Read;
                 {$Else}
                  Decoder.Do_Read := Type_1_Read;
                 {$EndIf}
                2:
                 {$IfDef FreePascal}
                  Decoder.Do_Read := @Type_2_Read;
                 {$Else}
                  Decoder.Do_Read := Type_2_Read;
                 {$EndIf}
                3:
                 {$IfDef FreePascal}
                  Decoder.Do_Read := @Type_3_Read;
                 {$Else}
                  Decoder.Do_Read := Type_3_Read;
                 {$EndIf}
                9:
                 {$IfDef FreePascal}
                  Decoder.Do_Read := @Type_9_Read;
                 {$Else}
                  Decoder.Do_Read := Type_9_Read;
                 {$EndIf}
                10:
                 {$IfDef FreePascal}
                  Decoder.Do_Read := @Type_10_Read;
                 {$Else}
                  Decoder.Do_Read := Type_10_Read;
                 {$EndIf}
                11:
                 {$IfDef FreePascal}
                  Decoder.Do_Read := @Type_11_Read;
                 {$Else}
                  Decoder.Do_Read := Type_11_Read;
                 {$EndIf}
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, unsupported format!' );
                   {$EndIf}
                    Internal_Read_TGA_Image := Unsupported_Format;
                    Decoder.Uninitialize;
                    Exit;
                  End;
              End; {case}
              My_Result := Decoder.Read_Image( Infile, Image, Decoder.Color_Array^, Progress );
              If Decoder.Reverse <> 0
                then
                  Image_Reverse( Image );
            End;
        Decoder.Uninitialize;
       { Set the return code }
        Internal_Read_TGA_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert Colors to 24 bits.

    This procedure takes the given line
    of colors and puts it into the
    format for the TGA file.

***************************************)

    Procedure Convert_Colors_To_24bits( Var Destination, Source; Width: Word_Type );
      Var
        Source_Line: DImage_Type absolute Source;
        Destination_Line: TGA_24Bit_Array absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Colors_To_24bits starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          With Source_Line[ Indexer ] do
            Begin
              Destination_Line[ Indexer ].Red := Red;
              Destination_Line[ Indexer ].Blue := Blue;
              Destination_Line[ Indexer ].Green := Green;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Colors_To_24bits finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert Colors to 32 bits.

    This procedure takes the given line
    of colors and puts it into the
    format for the TGA file.

***************************************)

    Procedure Convert_Colors_To_32bits( Var Destination, Source; Width: Word_Type );
      Var
        Source_Line: DImage_Type absolute Source;
        Destination_Line: TGA_32Bit_Array absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Colors_To_32bits starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          With Source_Line[ Indexer ] do
            Begin
              Destination_Line[ Indexer ].Red := Red;
              Destination_Line[ Indexer ].Blue := Blue;
              Destination_Line[ Indexer ].Green := Green;
              Destination_Line[ Indexer ].Attribute := Alpha;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Colors_To_32bits finished' );
       {$EndIf}
      End;


{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 2 write 24.

    This function attempts to write out
    a line of information from the
    image.   It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Type_2_Write24( Var Outfile: File; Data: Pointer; Y, Write_Size, Width: Word_Type; Image: Pointer ): LongInt;
      Var
        My_Image: ^Image_Type absolute Image;
        Where,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_2_Write24 starting' );
       {$EndIf}
        Where := My_Image^.Get_Offset( 1, Y );
        If Where = Biggest_Integer
          then
            My_Result := Out_Of_Range
          else
            Begin
              Convert_Colors_To_24bits( Data^, My_Image^.Image_Area^[ Where ], Width );
              My_Result := File_Write( OutFile, Data^, Write_Size );
            End;
       { Set the return code }
        Type_2_Write24 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_2_Write24 finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 2 write 32.

    This function attempts to write out
    a line of information from the
    image.   It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Type_2_Write32( Var Outfile: File; Data: Pointer; Y, Write_Size, Width: Word_Type; Image: Pointer ): LongInt;
      Var
        My_Image: ^Image_Type absolute Image;
        Where,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_2_Write32 starting' );
       {$EndIf}
        Where := My_Image^.Get_Offset( 1, Y );
        If Where = Biggest_Integer
          then
            My_Result := Out_Of_Range
          else
            Begin
              Convert_Colors_To_32bits( Data^, My_Image^.Image_Area^[ Where ], Width );
              My_Result := File_Write( OutFile, Data^, Write_Size );
            End;
       { Set the return code }
        Type_2_Write32 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_2_Write32 finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 10 write 24.

    This function attempts to write out
    a line of information from the
    image.   It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Type_10_Write24( Var OutFile: File; Data: Pointer; Y, Write_Size, Width: Word_Type; Image: Pointer ): LongInt;

     (* This sub-function converts the source information to the compressed format *)
      Function Convert_To_Code( Var Source, Destination ): LongInt;
        Const
          Title = 'Type_10_Write24.Convert_To_Code';
        Var
          Colors: DImage_Type absolute Source;
          Output_Array: Memory_Type absolute Destination;
          My_Index,
          My_Result,
          Output_Index: LongInt;
          Last_Write: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Convert_To_Code := 0;
          My_Index := 1;
          My_Result := 0;
          While ( My_Index <= Width ) do
            Begin
              Last_Write := 0;
              Output_Array[ 2 ] := Colors[ My_Index ].Blue;
              Output_Array[ 3 ] := Colors[ My_Index ].Green;
              Output_Array[ 4 ] := Colors[ My_Index ].Red;
              Inc( My_Index );
             { Let's start off checking for a Run-Length packet }
              While ( My_Index <= Width ) and Colors_Equal( Colors[ Pred( My_Index ) ], Colors[ My_Index ] ) and
                    ( Last_Write < Block_Max ) do
                Begin
                  Inc( Last_Write );
                  Inc( My_Index );
                End;
              If Last_Write > 0
                then
                  Begin { We now have all we need to finish a run-length packet }
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Writing a run-length packet of length', Succ( Last_Write ) );
                   {$EndIf}
                    Output_Array[ 1 ] := $80 or Last_Write;
                    My_Result := File_Write( OutFile, Output_Array, 4 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, BlockWrite 1 error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                  End
                else
                  Begin { We're doing a raw packet }
                    Output_Index := 5;
                    While ( My_Index <= Width ) and Colors_Unequal( Colors[ Pred( My_Index ) ], Colors[ My_Index ] ) and
                          ( Last_Write < Block_Max ) do
                      Begin
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Blue;
                        Inc( Output_Index );
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Green;
                        Inc( Output_Index );
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Red;
                        Inc( Output_Index );
                        Inc( Last_Write );
                        Inc( My_Index );
                      End;
                    Output_Array[ 1 ] := $7F and Last_Write;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Writing a raw packet of length', Succ( Last_Write ) );
                   {$EndIf}
                    My_Result := File_Write( OutFile, Output_Array, Pred( Output_Index ) );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, BlockWrite 2 error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                    Output_Index := 0;
                  End;
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Type_10_Write24';
      Var
        My_Image: ^Image_Type absolute Image;
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' staring' );
        TWriteLnInt( Trace_File, Title + '--- Line length is', Width );
       {$EndIf}
       { Set default return code }
        Type_10_Write24 := 0;
       { The row we're going to be saving }
        Where := My_Image^.Get_Offset( 1, Y );
       { Exit if the row is out of range }
        If Where = Biggest_Integer
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Where is out of range' );
             {$EndIf}
              Type_10_Write24 := Out_Of_Range;
            End
          else
            Type_10_Write24 := Convert_To_Code( My_Image^.Image_Area^[ Where ], Data^ );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 10 write 32.

    This function attempts to write out
    a line of information from the
    image.   It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Type_10_Write32( Var OutFile: File; Data: Pointer; Y, Write_Size, Width: Word_Type; Image: Pointer ): LongInt;

     (* This sub-function converts the source information to the compressed format *)
      Function Convert_To_Code( Var Source, Destination ): LongInt;
        Const
          Title = 'Type_10_Write32.Convert_To_Code';
        Var
          Colors: DImage_Type absolute Source;
          Output_Array: Memory_Type absolute Destination;
          My_Index,
          My_Result,
          Output_Index: LongInt;
          Last_Write: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Convert_To_Code := 0;
          My_Index := 1;
          My_Result := 0;
          While ( My_Index <= Width ) do
            Begin
              Last_Write := 0;
              Output_Array[ 2 ] := Colors[ My_Index ].Blue;
              Output_Array[ 3 ] := Colors[ My_Index ].Green;
              Output_Array[ 4 ] := Colors[ My_Index ].Red;
              Output_Array[ 5 ] := Colors[ My_Index ].Alpha;
              Inc( My_Index );
             { Let's start off checking for a Run-Length packet }
              While ( My_Index <= Width ) and Whole_Colors_Equal( Colors[ Pred( My_Index ) ], Colors[ My_Index ] ) and
                    ( Last_Write < Block_Max ) do
                Begin
                  Inc( Last_Write );
                  Inc( My_Index );
                End;
              If Last_Write > 0
                then
                  Begin { We now have all we need to finish a run-length packet }
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Writing a run-length packet of length', Succ( Last_Write ) );
                   {$EndIf}
                    Output_Array[ 1 ] := $80 or Last_Write;
                    My_Result := File_Write( OutFile, Output_Array, 5 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Write(1) error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                  End
                else { We're doing a raw packet }
                  Begin
                    Output_Index := 6;
                    While ( My_Index <= Width ) and Whole_Colors_Unequal( Colors[ Pred( My_Index ) ], Colors[ My_Index ] ) and
                          ( Last_Write < Block_Max ) do
                      Begin
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Blue;
                        Inc( Output_Index );
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Green;
                        Inc( Output_Index );
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Red;
                        Inc( Output_Index );
                        Output_Array[ Output_Index ] := Colors[ My_Index ].Alpha;
                        Inc( Output_Index );
                        Inc( Last_Write );
                        Inc( My_Index );
                      End;
                    Output_Array[ 1 ] := $7F and Last_Write;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Writing a raw packet of length', Succ( Last_Write ) );
                   {$EndIf}
                    My_Result := File_Write( OutFile, Output_Array, Pred( Output_Index ) );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Write(2) error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                    Output_Index := 0;
                  End;
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Type_10_Write32';
      Var
        My_Image: ^Image_Type absolute Image;
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' staring' );
        TWriteLnInt( Trace_File, Title + '--- Line length is', Width );
       {$EndIf}
       { Set default return code }
        Type_10_Write32 := 0;
       { The row we're going to be saving }
        Where := My_Image^.Get_Offset( 1, Y );
       { Exit if the row is out of range }
        If Where = Biggest_Integer
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Where is out of range' );
             {$EndIf}
              Type_10_Write32 := Out_Of_Range;
            End
          else
            Type_10_Write32 := Convert_To_Code( My_Image^.Image_Area^[ Where ], Data^ );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  TGA write image 24,

    This function attempts to write out
    a 24 bit TGA image.  That is a true-
    color image file with no alpha
    channel.  Progress is updated along
    the way to indicate how much is
    written.  This function returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function TGA_Write_Image24( Var Outfile: File; Image: Pointer; Width, Height: Word_Type;
                                Compression: Boolean; Var Progress: Word ): LongInt;
      Const
        Title = 'TGA_Write_Image24';
      Var
        Data: Pointer;
        My_Result,
        Write_Size: LongInt;
        Y,
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Write_Size := Width * 3;
       { Attempt to allocate buffer }
        If BlockAvail < Write_Size
          then
            Data := Nil
          else
            GetMem_Lock( Data, Write_Size );
       { Check allocation }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              TGA_Write_Image24 := Out_Of_Memory;
              Exit;
            End;
       {$IfDef Debug}
        FillChar( Data^, Write_Size, #0 );
       {$EndIf}
       { Write the data }
        My_Result := 0;
        Y := Height;
        Progress_Adjustment := $FFFF div Height;
        While ( My_Result = 0 ) and ( Y > 0 ) do
          Begin
            If Compression
              then
                My_Result := Type_10_Write24( Outfile, Data, Y, Write_Size, Width, Image )
              else
                My_Result := Type_2_Write24( Outfile, Data, Y, Write_Size, Width, Image );
            Update_Progress( Progress, Progress_Adjustment );
            Dec( Y );
          End;
       { Dispose of the buffer }
        FreeMem_Lock( Data, Write_Size );
       { Set the return code }
        TGA_Write_Image24 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  TGA write image 32.

    This function attempts to write out
    a 32 bit TGA image.  That is a true-
    color image file with an alpha
    channel.  Progress is updated along
    the way to indicate how much is
    written.  This function returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function TGA_Write_Image32( Var OutFile: File; Image: Pointer; Width, Height: Word_Type;
                                Compression: Boolean; Var Progress: Word ): LongInt;
      Const
        Title = 'TGA_Write_Image32';
      Var
        Data: Pointer;
        My_Result,
        Write_Size: LongInt;
        Y,
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Write_Size := Width * 4;
       { Attempt the allocation }
        If BlockAvail < Write_Size
          then
            Data := Nil
          else
            GetMem_Lock( Data, Write_Size );
       { Check allocation }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              TGA_Write_Image32 := Out_Of_Memory;
              Exit;
            End;
       {$IfDef Debug}
        FillChar( Data^, Write_Size, #0 );
       {$EndIf}
       { Code the image }
        My_Result := 0;
        Y := Height;
        Progress_Adjustment := $FFFF div Height;
        While ( My_Result = 0 ) and ( Y > 0 ) do
          Begin
            If Compression
              then
                My_Result := Type_10_Write32( Outfile, Data, Y, Write_Size, Width, Image )
              else
                My_Result := Type_2_Write32( Outfile, Data, Y, Write_Size, Width, Image );
            Update_Progress( Progress, Progress_Adjustment );
            Dec( Y );
          End;
       { Dispose of write buffer }
        FreeMem_Lock( Data, Write_Size );
       { Set the return code }
        TGA_Write_Image32 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal write TGA Image.

    As previously defined.

***************************************)

    Function Internal_Write_TGA_Image( Var OutFile: File; Image: Pointer; Include_Alpha,
                                       Compression: Boolean; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Write_TGA_Image';
      Var
        My_Image: ^Image_Type absolute Image;
        My_Result: LongInt;
        TGA_Heading: TGA_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid structure }
        If Image <> Nil
          then
            If Valid_Image( Image )
              then
                My_Result := 0
              else
                My_Result := Invalid_Structure
          else
            My_Result := Invalid_Pointer;
       { Exit if invalid }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Image' );
             {$EndIf}
              Internal_Write_TGA_Image := My_Result;
              Exit;
            End;
       { Lock the structure }
        My_Result := My_Image^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Write_TGA_Image := My_Result;
              Exit;
            End;
       { Set up the progress }
        Progress := 0;
       { Set default return code }
        Internal_Write_TGA_Image := 0;
       { Initialize the header }
        FillChar( TGA_Heading, SizeOf( TGA_Header ), #0 );
       { Set up the header }
        With TGA_Heading do
          Begin
            Identifier_Size := 0;
            Color_Map := 0;
            If Compression
              then
                Image_Encoding_Type := 10
              else
                Image_Encoding_Type := 2;
            Color_Map_Start := 0;
            Color_Map_Length := 0;
            Color_Map_Bits := 0;
            XOffSet := 0;
            YOffSet := 0;
            Width := My_Image^.X_Area;
            Height := My_Image^.Y_Area;
            If Include_Alpha
              then
                Begin
                  PixelDepth := 32;
                  Descriptor := 8;
                End
              else
                Begin
                  PixelDepth := 24;
                  Descriptor := 0;
                End;
          End;
       { Write the header}
        My_Result := File_Write( OutFile, TGA_Heading, SizeOf( TGA_Heading ) );
       { Exit if anything went wrong }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Write error', My_Result );
             {$EndIf}
              Internal_Write_TGA_Image := My_Result;
              Exit;
            End;
       { Write image part }
        With TGA_Heading do
          Case PixelDepth of
            24:
              My_Result := TGA_Write_Image24( Outfile, Image, Width, Height, Compression, Progress );
            32:
              My_Result := TGA_Write_Image32( Outfile, Image, Width, Height, Compression, Progress );
            else
              My_Result := Out_Of_Range;
          End; {case}
       { Set error code if needed }
        If My_Result <> 0
          then
            Internal_Write_TGA_Image := My_Result;
       { Release the structure }
        My_Result := My_Image^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Image^.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Write_TGA_Image := My_Result;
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
    TSetup( Trace_File, 'PcRWTgaT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWTgaT initialized' );
   {$EndIf}
  End.



