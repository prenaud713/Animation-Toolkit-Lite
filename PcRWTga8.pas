(*****************************************************************************

  Picture Read/Write TGA 8
    Unit version 1.21

  This unit contains TGA image reading and writing procedures for the Image
  unit.

  Features:
    - Reads images in the TGA image format.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Writes images in the TGA image format.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - Original version combines the PcRdTga8 and PcWtTga8 units.
    1.01 - Minor code improvements.
    1.02 - Updated code for tracing.
    1.10 - Updated code for updated PicTgaCr unit.
    1.11 - Minor code changes.
    1.12 - Tweaks for code size.
    1.20 - Updated code to support types 3 & 11.
    1.21 - Update to support updated PicTGACr unit.

  Authors:
    Paul Renaud - 2020-2022, 2015-2018, 1996-1999, 2001-2003.

  Dedication
    To my great aunt Edith. RIP.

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

Unit PcRWTga8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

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

    Function Internal_Read_TGA_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Internal write TGA image.

    This function attempts to write out
    a TGA image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Internal_Write_TGA_Image( Var Outfile: File; Image: Pointer; Compression: Boolean;
                                       Var Progress: Word ): Integer_Type;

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
      Images8,
      ImgBase,
      ImgBase8,
      ImgSprt8,
      MemLock,
      PicRdCr8,
      PicRdCrC,
      PicWrCr8,
      PicTgaCr,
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
     { This defines the maximum size of a run block }
      Block_Max = 125;  { Must be no greater than 127 }

    Type
     { This defines the base decoder }
      Decoder_Type = Object( TGA_Decoder_Type )
                       Constructor Initialize;
                       Destructor Uninitialize;
                      { These are overrides }
                       Function Get_2_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                       Function Get_3_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                       Function Get_4_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                     End;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Decoder Type - Initialize.

    This constructor sets up the object.

***************************************)

    Constructor Decoder_Type.Initialize;
      Const
        Title = 'Decoder_Type.Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Setup( 1 );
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
       { Dispose of Palette if allocated }
        If Color_Array <> Nil
          then
            Begin
              FreeMem_Lock( Color_Array, Color_Array_Size );
              Color_Array := Nil;
              Color_Array_Size := 0;
            End;
       { Dispose of readbuffer if allocated }
        If My_Buffer_Size <> 0
          then
            Begin
              FreeMem_Lock( My_Buffer, My_Buffer_Size );
              My_Buffer := Nil;
              My_Buffer_Size := 0;
            End;
       {$IfNDef MSDOS}
        Do_Read := Nil;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Get 2 byte Palette.

    This function attempts to read in the 2 byte
    TGA color palette.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Get_2_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Get_2_Byte_Palette';
      Var
        Palette: ^Long_Color_Array_Type;
        My_Result: Integer_Type;
        Data: Word;
        Indexer: Word_Type;
        Red,
        Blue,
        Green,
        Attribute: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Color_Array_Size := Succ( Start + Length );
       { Allocate the buffer }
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
                  Palette^[ Start + Indexer ] := Map_Color( Red, Blue, Green );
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

  Function:  Decoder type - Get 3 byte Palette.

    This function attempts to read in the 3 byte
    TGA color Palette.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Get_3_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Get_3_Byte_Palette';
      Var
        Palette: ^Long_Color_Array_Type;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Data: Three_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Color_Array_Size := Succ( Start + Length );
       { Allocate the buffer }
        If Color_Array_Size <= BlockAvail
          then
            GetMem_Lock( Color_Array, Color_Array_Size )
          else
            Color_Array := Nil;
       { Check the allocation }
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
                Palette^[ Start + Indexer ] := Map_Color( Data.Red, Data.Blue, Data.Green );
            Inc( Indexer );
          End;
       { Set the return code }
        Get_3_Byte_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder Type - Get 4 byte Palette.

    This function attempts to read in the 4 byte
    TGA color Palette.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Decoder_Type.Get_4_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'Decoder_Type.Get_4_Byte_Palette';
      Var
        Palette: ^Long_Color_Array_Type;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Data: Four_Data_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Color_Array_Size := Succ( Start + Length );
       { Attempt buffer allocation }
        If Color_Array_Size <= BlockAvail
          then
            GetMem_Lock( Color_Array, Color_Array_Size )
          else
            Color_Array := Nil;
       { Check the allocation }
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
                Palette^[ Start + Indexer ] := Map_Color( Data.Red, Data.Blue, Data.Green );
            Inc( Indexer );
          End;
       { Set the return code }
        Get_4_Byte_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map bytes to line.

    This procedure puts the given byte
    line of the TGA image into the
    Image.

***************************************)

    Procedure Map_Bytes_To_Line( Var Source, Destination; Width: Word_Type; Var Color_Array: Long_Color_Array_Type );
      Var
        Source_Line: Memory_Byte_Type absolute Source;
        Destination_Line: Memory_Byte_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Bytes_To_Line starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Destination_Line[ Indexer ] := Color_Array[ Source_Line[ Indexer ] ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Bytes_To_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map words to line.

    This procedure puts the given word
    line of the TGA image into the
    image.

***************************************)

    Procedure Map_Words_To_Line( Var Source, Destination; Width: Word_Type; Var Color_Array: Long_Color_Array_Type );
      Var
        Source_Line: Memory_Word_Type absolute Source;
        Destination_Line: Memory_Byte_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Words_To_Line starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Destination_Line[ Indexer ] := Color_Array[ Succ( Source_Line[ Indexer ] ) ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Words_To_Line finished' );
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
        Destination_Line: Memory_Byte_Type absolute Destination;
        Indexer: Word_Type;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Begin
           { Determine the value }
            Value := Source_Line[ Indexer ];
           { Set the value }
            Destination_Line[ Indexer ] := Map_Color( Value, Value, Value );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert words to bytes.

    This procedure puts the given word
    line of the TGA image into the
    Image.

***************************************)

    Procedure Convert_Words_To_Bytes( Var Source, Destination; Width: Word_Type );
      Var
        Source_Line: Memory_Word_Type absolute Source;
        Destination_Line: Memory_Byte_Type absolute Destination;
        Indexer: Word_Type;
        Red,
        Blue,
        Green,
        Attribute: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Words_To_Bytes starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          Begin
            Uncompress_TGA_Word( Source_Line[ Indexer ], Red, Blue, Green, Attribute );
            If Attribute <> 0
              then
                Destination_Line[ Indexer ] := Clear
              else
                Destination_Line[ Indexer ] := Map_Color( Red, Blue, Green );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Words_To_Bytes finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert three to bytes.

    This procedure puts the given three
    byte line of the TGA image into the
    Image.

***************************************)

    Procedure Convert_Three_To_Bytes( Var Source, Destination; Width: Word_Type );
      Var
        Source_Line: Triplet_Array_Type absolute Source;
        Destination_Line: Memory_Byte_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Three_To_Bytes starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          With Source_Line[ Indexer ] do
            Destination_Line[ Indexer ] := Map_Color( Red, Blue, Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Three_To_Bytes finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert four to bytes.

    This procedure puts the given four
    byte line of the TGA image into the
    Image.

***************************************)

    Procedure Convert_Four_To_Bytes( Var Source, Destination; Width: Word_Type );
      Var
        Source_Line: Quad_Array_Type absolute Source;
        Destination_Line: Memory_Byte_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Four_To_Bytes starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          With Source_Line[ Indexer ] do
            If Attribute > 128
              then
                Destination_Line[ Indexer ] := Clear
              else
                Destination_Line[ Indexer ] := Map_Color( Red, Blue, Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Four_To_Bytes finished' );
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
                          Width: Word; My_Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type; Far;
      Var
        Temp: Long_Color_Array_Type absolute Palette;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_1_Read starting' );
       {$EndIf}
       { Read in the data }
        My_Result := File_Read( Infile, Data^, Read_Size );
       { Convert the data }
        If My_Result = 0
          then
            Case My_Size of
              1:
                Map_Bytes_To_Line( Data^, Destination^, Width, Temp );
              2:
                Map_Words_To_Line( Data^, Destination^, Width, Temp );
              else
                My_Result := Internal_Error;
            End; { case }
        If My_Result = 0
          then
            Add_Line_To_Image( Destination^, Image, Y );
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
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type; Far;
      Var
        Where: Word_Type;
        My_Result: Integer_Type;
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
                    Convert_Words_To_Bytes( Data^, Image_Area^[ Where ], Width );
                  3:
                    Convert_Three_To_Bytes( Data^, Image_Area^[ Where ], Width );
                  4:
                    Convert_Four_To_Bytes( Data^, Image_Area^[ Where ], Width );
                  else
                    My_Result := Internal_Error;
                End; { Case }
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
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type; Far;
      Const
        Title = 'Type_3_Read';
      Var
        Where: Word_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the data }
        My_Result := File_Read( Infile, Data^, Read_Size );
       { Convert the data }
        If My_Result = 0
          then
            With Image_Type( Image^ ) do
              Case My_Size of
                1:
                  Begin
                    Where := Get_Offset( 1, Y );
                    Map_Grays_To_Line( Data^, Image_Area^[ Where ], Width );
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': My_Size is', My_Size );
                   {$EndIf}
                    My_Result := Out_Of_Range;
                  End;
              End; { Case }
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
                          Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type; Far;
      Var
        Temp: Long_Color_Array_Type absolute Palette;
        My_Result: Integer_Type;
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
                Map_Bytes_To_Line( Data^, Destination^, Width, Temp );
              2:
                Map_Words_To_Line( Data^, Destination^, Width, Temp );
              else
                My_Result := Internal_Error;
            End; { case }
       { Put the data in the image }
        If My_Result = 0
          then
            Add_Line_To_Image( Destination^, Image, Y );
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
                           Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type; Far;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_10_Read starting' );
       {$EndIf}
       { REad in the data }
        My_Result := TGA_Read_Buffer( Infile, Data, Read_Size, Size, My_Index, My_Buffer_Size, My_Buffer );
       { Convert the data }
        If My_Result = 0
          then
            Case Size of
              2:
                Convert_Words_To_Bytes( Data^, Destination^, Width );
              3:
                Convert_Three_To_Bytes( Data^, Destination^, Width );
              4:
                Convert_Four_To_Bytes( Data^, Destination^, Width );
              else
                My_Result := Internal_Error;
            End; { case }
       { Put the data in the image }
        If My_Result = 0
          then
            Add_Line_To_Image( Destination^, Image, Y );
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
                           Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type; Far;
      Const
        Title = 'Type_11_Read';
      Var
        My_Result: Integer_Type;
        Where: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { REad in the data }
        My_Result := TGA_Read_Buffer( Infile, Data, Read_Size, My_Size, My_Index, My_Buffer_Size, My_Buffer );
       { Convert the data }
        If My_Result = 0
          then
            With Image_Type( Image^ ) do
              Case My_Size of
                1:
                  Begin
                    Where := Get_Offset( 1, Y );
                    Map_Grays_To_Line( Data^, Image_Area^[ Where ], Width );
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': My_Size is', My_Size );
                   {$EndIf}
                    My_Result := Out_Of_Range;
                  End;
              End; { Case }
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

    Function Internal_Read_TGA_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_TGA_Image';
      Var
        Decoder: Decoder_Type;
        My_Result: Integer_Type;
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
       { Read & Check header }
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
             {$IfNDef MSDOS}
              Decoder.Do_Read := Nil;
             {$EndIf}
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
                    TWriteLn( Trace_File, Title + ' exiting, Unsupported format' );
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
       { Dispose of memory }
        Decoder.Uninitialize;
       { Set the return code }
        Internal_Read_TGA_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert bytes to words.

    This procedure takes the given line
    of words and puts it into the format
    for the TGA file.

***************************************)

    Procedure Convert_Bytes_To_Words( Var Destination, Source; Width: Word_Type );
      Var
        Source_Line: Memory_Byte_Type absolute Source;
        Destination_Line: Memory_Word_Type absolute Destination;
        Indexer: Word_Type;
        Red,
        Blue,
        Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Byte_To_Words starting' );
       {$EndIf}
        For Indexer := 1 to Width do
          If Source_Line[ Indexer ] = 0
            then
              Destination_Line[ Indexer ] := $8000
            else
              Begin
                Seperate_Color( Source_Line[ Indexer ], Red, Blue, Green );
                Destination_Line[ Indexer ] := Encode_Byte_To_Word( Red, Blue, Green );
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert_Byte_To_Words finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 2 write.

    This function attempts to write out
    a line of information from the
    Image.   It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Type_2_Write( Var Outfile: File; Data: Pointer; Y, Write_Size, Width: Word_Type; Image: Pointer ): Integer_Type;
      Var
        My_Image: ^Image_Type absolute Image;
        Where: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Type_2_Write starting' );
       {$EndIf}
        Where := My_Image^.Get_Offset( 1, Y );
        If Where = Biggest_Integer
          then
            My_Result := Out_Of_Range
          else
            Begin
              Convert_Bytes_To_Words( Data^, My_Image^.Image_Area^[ Where ], Width );
              My_Result := File_Write( Outfile, Data^, Write_Size );
            End;
       { Set the return code }
        Type_2_Write := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Type_2_Write finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Type 10 write.

    This function attempts to write out
    a line of information from the
    image.   It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Type_10_Write( Var Outfile: File; Data: Pointer; Y, Write_Size, Width: Word_Type; Image: Pointer ): Integer_Type;

     (* This sub-function converts the source information to the compressed formap *)
      Function Convert_To_Code( Var Source ): Integer_Type;
        Const
          Title = 'Type_10_Write.Convert_To_Code';
        Var
          Colors: Memory_Word_Type absolute Source;
          My_Result: Integer_Type;
          My_Index,
          Start_Index,
          Amount_To_Write: Word_Type;
          Last_Write,
          Output_Byte: Byte;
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
              Start_Index := My_Index;
              Inc( My_Index );
             { Let's start off checking for a run-length packet }
              While ( My_Index <= Width ) and ( Colors[ Start_Index ] = Colors[ My_Index ] ) and ( Last_Write < Block_Max ) do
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
                   { Write the run byte indicator }
                    Output_Byte := $80 or Last_Write;
                    My_Result := File_Write( OutFile, Output_Byte, 1 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Write(1) error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                   { Write the run color value }
                    My_Result := File_Write( OutFile, Colors[ Start_Index ], 2 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Write(2) error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                  End
                else
                  Begin { We're doing a raw packet }
                    While ( My_Index <= Width ) and ( Colors[ Pred( My_Index ) ] <> Colors[ My_Index ] ) and
                          ( Last_Write < Block_Max ) do
                      Begin
                        Inc( Last_Write );
                        Inc( My_Index );
                      End;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + '--- Writing a raw packet of length', Succ( Last_Write ) );
                   {$EndIf}
                   { Write the raw packet byte indicator }
                    Output_Byte := $7F and Last_Write;
                    My_Result := File_Write( Outfile, Output_Byte, 1 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Write(3) error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                   { Write the run color values }
                    Amount_To_Write := Succ( Last_Write ) * SizeOf( Word );
                    My_Result := File_Write( OutFile, Colors[ Start_Index ], Amount_To_Write );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, File_Write(4) error', My_Result );
                         {$EndIf}
                          Convert_To_Code := My_Result;
                          Exit;
                        End;
                  End;
             End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Type_10_Write';
      Var
        My_Image: ^Image_Type absolute Image;
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + '--- Line length is', Width );
       {$EndIf}
       { Set default return code }
        Type_10_Write := 0;
       { The row we're going to be saving }
        Where := My_Image^.Get_Offset( 1, Y );
        If Where = Biggest_Integer
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Where is out of range' );
             {$EndIf}
              Type_10_Write := Out_Of_Range;
            End
          else
            Begin
              Convert_Bytes_To_Words( Data^, My_Image^.Image_Area^[ Where ], Width );
              Type_10_Write := Convert_To_Code( Data^ );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;


{----------------------------------------------------------------------------}

(***************************************

  Function:  TGA write image.

    This function attempts to write out
    the TGA image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function TGA_Write_Image( Var Outfile: File; Image: Pointer; Width, Height: Word;
                              Compression: Boolean; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TGA_Write_Image';
      Var
        Data: Pointer;
        My_Result: Integer_Type;
        Write_Size: Word_Type;
        Y,
        Progress_Adjustment: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Write_Size := Width * 2;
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
              TGA_Write_Image := Out_Of_Memory;
              Exit;
            End;
       {$IfDef Debug}
        FillChar( Data^, Write_Size, #0 );
       {$EndIf}
       { Write  the data }
        My_Result := 0;
        Y := Height;
        Progress_Adjustment := $FFFF div Height;
        While ( My_Result = 0 ) and ( Y > 0 ) do
          Begin
            If Compression
              then
                My_Result := Type_10_Write( Outfile, Data, Y, Write_Size, Width, Image )
              else
                My_Result := Type_2_Write( Outfile, Data, Y, Write_Size, Width, Image );
            Update_Progress( Progress, Progress_Adjustment );
            Dec( Y );
          End;
       { Dispose of the buffer }
        FreeMem_Lock( Data, Write_Size );
       { Set the return code }
        TGA_Write_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal write TGA Image.

    As previously defined.

***************************************)

    Function Internal_Write_TGA_Image( Var Outfile: File; Image: Pointer; Compression: Boolean;
                                       Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Write_TGA_Image';
      Var
        My_Image: ^Image_Type absolute Image;
        My_Result: Integer_Type;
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
            PixelDepth := 16;
            Descriptor := 1;
          End;
       { Write the header }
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
        If My_Result = 0
          then
            With TGA_Heading do
              My_Result := TGA_Write_Image( Outfile, Image, Width, Height, Compression, Progress );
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
    Verify the structure sizes.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRWTga8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWTga8 initialized' );
   {$EndIf}
  End.



