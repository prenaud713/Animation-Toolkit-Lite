(*****************************************************************************

  Picture TGA Core
    Unit version 2.22

  This unit contains core elements for reading and writing a TGA image.

  Features:
    - Contains common routines for decoding TGA image files.
    - Contains common routines for encoding TGA image files.

  Limitations:
    - Doesn't yet have support for type 3 or 11 type files.

  Versions
    1.00 - Original version derived from the PcRdTga8, PcRdTgaT, PcWtTga8 and
           PcWtTgaT units.
    1.01 - Updated code for tracing.
    2.00 - Consolidated code.
    2.01 - Minor updates.
    2.02 - Minor change to reduce code size.
    2.10 - Consolidation for more uniform code.
    2.20 - Alterations to eliminate memory access error.
    2.21 - Minor code changes to increase speed.
    2.22 - Minor alterations for faster performance.

  Authors:
    Paul Renaud - 2020-2024, 2015-2018, 1996-1999, 2001-2003.

  Dedication:
    In the memory of my great aunt Joe. RIP.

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

Unit PicTgaCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlay }
   {$EndIf}

   Uses
     MiscBase,
     PicRdCrC;

    Type
     { Defines the TGA file header - DO NOT CHANGE! }
      TGA_Header = packed Record
                     Identifier_Size,
                     Color_Map,
                     Image_Encoding_Type: Byte;
                     Color_Map_Start,
                     Color_Map_Length: Word;
                     Color_Map_Bits: Byte;
                     XOffset,
                     YOffset,
                     Width,
                     Height: Word;
                     PixelDepth,
                     Descriptor: Byte;
                   End;

     { Defines the TGA file 3 byte color element - DO NOT CHANGE! }
      Three_Data_Type = packed Record
                          Blue,
                          Green,
                          Red: Byte;
                        End;

     { Defines the TGA file 4 byte color element - DO NOT CHANGE! }
      Four_Data_Type = packed Record
                         Blue,
                         Green,
                         Red,
                         Attribute: Byte;
                       End;

     { Defines array of three byte elements - DO NOT CHANGE! }
      Triplet_Array_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Three_Data_Type ) ) ] of Three_Data_Type;

     { Defines array of four byte elements - DO NOT CHANGE! }
      Quad_Array_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Four_Data_Type ) ) ] of Four_Data_Type;

     { Defines a memory array of bytes }
      Memory_Byte_Pointer = ^Memory_Byte_Type;

      Read_Data_Type = Function( Var Infile: File; Image, Data, Destination: Pointer; Y, Read_Size, Width: Word;
                                 Size: Byte; Var My_Index, My_Buffer_Size: Word_Type;
                                 Var My_Buffer: Memory_Byte_Pointer; Var Palette ): Integer_Type;

     { Defines the Decrypter structure }
      TGA_Decoder_Type = Object( Decoder_Base_Type )
                           My_Buffer: Memory_Byte_Pointer;
                           Color_Array: Pointer;
                           Do_Read: Read_Data_Type;
                           Header: TGA_Header;
                           My_Buffer_Size,
                           Buff_Element_Size: Word_Type;
                           Color_Array_Size: Word;
                           Origin,
                           Reverse,
                           Interleave,
                           Attribute_Bits: Byte;
                           Information: packed Array[ 1 .. 255 ] of Byte;
                           Function  Read_Header( Var Infile: File ): Integer_Type;
                           Function  Read_Image( Var Infile: File; Image: Pointer; Var The_Color_Array;
                                                 Var Progress: Word ): Integer_Type;
                           Procedure SetUp( Buffer_Element_Size: Word_Type );
                          { These functions must be overridden }
                           Function  Get_2_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                           Function  Get_3_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                           Function  Get_4_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type; virtual;
                          Private
                           Function  Get_Palette( Var Infile: File ): Integer_Type;
                         End;

(***************************************

  Procedure:  Uncompress TGA word.

    This procedure takes the data word
    and breaks it down into it's
    components.

***************************************)

    Procedure Uncompress_TGA_Word( Data: Word; Var Red, Blue, Green, Attribute: Byte );

(***************************************

  Function:  TGA read buffer.

    This function attempts to read in a
    few lines of information into a
    buffer as it decodes it since the
    TGA format doesn't have line
    boundaries.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function TGA_Read_Buffer( Var Infile: File; Data: Pointer; Read_Size: Word_Type; Size: Byte; Var My_Index,
                              My_Buffer_Size: Word_Type; Var My_Buffer: Memory_Byte_Pointer ): Integer_Type;

(***************************************

  Function:  Encode byte to word.

    This function takes the given values
    and puts them into a word.

***************************************)

    Function Encode_Byte_To_Word( Red, Blue, Green: Byte ): Word;

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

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
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss,
      MemLock;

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

(***************************************

  Procedure:  Uncompress TGA word.

    As previously defined.

***************************************)

    Procedure Uncompress_TGA_Word( Data: Word; Var Red, Blue, Green, Attribute: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uncompress_TGA_Word starting' );
       {$EndIf}
        Blue := byte( ( Data and $1F ) shl 3 );
        Green := byte( ( Data and $3E0 ) shr 2 );
        Red := byte( ( Data and $7C00 ) shr 7 );
        Attribute := byte( ( Data and $8000 ) shr 15 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uncompress_TGA_Word finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  TGA read buffer.

    As previously defined.

***************************************)

    Function TGA_Read_Buffer( Var Infile: File; Data: Pointer; Read_Size: Word_Type; Size: Byte; Var My_Index,
                              My_Buffer_Size: Word_Type; Var My_Buffer: Memory_Byte_Pointer ): Integer_Type;
      Const
        Title = 'TGA_Read_Buffer';
      Var
        My_Result: Integer_Type;
        Do_Length: Word;
        Code,
        Amount: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If My_Buffer_Size = 0
          then
            Begin
             { Determine buffer size }
              My_Buffer_Size := Read_Size * 3;
             { Attempt block allocation }
              If My_Buffer_Size <= BlockAvail
                then
                  GetMem_Lock( My_Buffer, My_Buffer_Size )
                else
                  My_Buffer := Nil;
             { Check allocation }
              If My_Buffer = Nil
                then
                  My_Result := Out_Of_Memory;
              My_Index := 1;
            End;
        While ( My_Index <= Read_Size ) and ( My_Result = 0 ) do
          Begin
           { Read the code }
            My_Result := File_Read( Infile, Code, SizeOf( Code ) );
            If My_Result = 0
              then
                Begin
                 { Amount is in lower 7 bits of the code }
                  Amount := Succ( Code and $7F );
                 { Calculate the Adjustment length }
                  Do_Length := Amount * Size;
                 { Determine if the high bit is set }
                  If ( Code and $80 ) <> 0
                    then
                      Begin
                       { Run length packet }
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Repeat byte packet' );
                       {$EndIf}
                       { Read in the value }
                        My_Result := File_Read( Infile, My_Buffer^[ My_Index ], Size );
                       { Copy the value }
                        Fast_Duplicate( My_Buffer^[ My_Index ], My_Buffer^[ My_Index + Size ], Do_Length );
                      End
                    else
                      Begin
                       { Raw packet }
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Raw byte packet' );
                       {$EndIf}
                       { Read in the raw packet }
                        My_Result := File_Read( Infile, My_Buffer^[ My_Index ], Do_Length );
                      End;
                 { Adjust indexer for next packet }
                  Inc( My_Index, Do_Length );
                End;
          End;
       { Copy from buffer into result data }
        If My_Result = 0
          then
            Begin
              Move( My_Buffer^, Data^, Read_Size );
              Dec( My_Index, Read_Size );
              Move( My_Buffer^[ Succ( Read_Size ) ], My_Buffer^, My_Index );
            End;
       { Set the return code }
        TGA_Read_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Encode byte to word.

    As previously defined.

***************************************)

    Function Encode_Byte_To_Word( Red, Blue, Green: Byte ): Word;
      Var
        Word1,
        Word2,
        Word3: Word;
      Begin
        Word1 := Red shr 3;
        Word2 := Blue shr 3;
        Word3 := Green shr 3;
        Word1 := Word1 shl 10;
        Word3 := Word3 shl 5;
       { Set the return value }
        Encode_Byte_To_Word := Word1 or Word2 or Word3;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  TGA Decoder Type - Setup.

    This function sets up the decoder
    object for use.

***************************************)

    Procedure TGA_Decoder_Type.Setup( Buffer_Element_Size: Word_Type );
      Const
        Title = 'TGA_Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Do_Read := Nil;
       {$EndIf}
        FillChar( Header, SizeOf( Header ), #0 );
        My_Buffer := Nil;
        My_Buffer_Size := 0;
        Origin := 0;
        Reverse := 0;
        Interleave := 0;
        Attribute_Bits := 0;
        Color_Array := Nil;
        Color_Array_Size := 0;
        Buff_Element_Size := Buffer_Element_Size;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  TGA Decoder Type - Read Header.

    This function attempts to read in the header
    and checks for validity.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function TGA_Decoder_Type.Read_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'TGA_Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := File_Read( Infile, Header, SizeOf( TGA_Header ) );
       { Check header }
        If My_Result = 0
          then
            With Header do
              If ( Image_Encoding_Type in [ 1..3, 9..11, 32, 33 ] ) and
                 ( Color_Map_Bits in [ 0, 15..16, 24, 32 ] ) and
                 ( PixelDepth in [ 1, 8, 15, 16, 24, 32 ] )
                then
                  Begin
                   { Seperate the bits }
                    Attribute_Bits := Descriptor and $F;
                    Origin := Descriptor and $20; { <> 0 means upside down }
                    Reverse := Descriptor and $10; { <> 0 means reversed }
                    Interleave := ( Descriptor and $C0 ) shr 6; { 0 - none, 1 - even/odd, 2 - 4 way }
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Image_Encoding_Type is', Image_Encoding_Type );
                    TWriteLnInt( Trace_File, Title + ': Color_Map_Bits is', Color_Map_Bits );
                    TWriteLnInt( Trace_File, Title + ': Pixel Depth is', PixelDepth );
                    TWriteLnInt( Trace_File, Title + ': Attribute_Bits is', Attribute_Bits );
                    TWriteLnInt( Trace_File, Title + ': Origin is', Origin );
                    TWriteLnInt( Trace_File, Title + ': Reverse is', Reverse );
                    TWriteLnInt( Trace_File, Title + ': Interleave is', Interleave );
                   {$EndIf}
                  End
                else
                  My_Result := Unsupported_Format;
       { Read header identifier if necessary }
        If ( My_Result = 0 ) and ( Header.Identifier_Size > 0 )
          then
            My_Result := File_Read( Infile, Information, Header.Identifier_Size );
       { Read palette if any }
        If ( My_Result = 0 ) and ( Header.Color_Map = 1 )
          then
            My_Result := Get_Palette( Infile );
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TGA Decoder Type - Read image.

    This function attempts to read in the TGA
    image.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function TGA_Decoder_Type.Read_Image( Var Infile: File; Image: Pointer; Var The_Color_Array;
                                          Var Progress: Word ): Integer_Type;
      Const
        Title = 'TGA_Decoder_Type.Read_Image';
      Var
        Data,
        Destination: Pointer;
        Y,
        My_Result: Integer_Type;
        My_Index,
        Read_Size,
        Block_Size,
        Out_Buff_Size: Word_Type;
        Progress_Adjustment: Word;
        Size: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine buffer size }
        Size := Header.PixelDepth div 8;
        Read_Size := Size * Header.Width;
        Block_Size := Read_Size { * Buff_Element_Size };
       { Attempt buffer allocation }
        If Block_Size <= BlockAvail
          then
            GetMem_Lock( Data, Block_Size )
          else
            Data := Nil;
       { Check allocation }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_Image := Out_Of_Memory;
              Exit;
            End;
       {$IfDef Debug}
       { Clear the buffer }
        FillChar( Data^, Block_Size, #0 );
       {$EndIf}
        Out_Buff_Size := Header.Width * Buff_Element_Size;
       { Attempt output buffer allocation }
        If Out_Buff_Size <= BlockAvail
          then
            GetMem_Lock( Destination, Out_Buff_Size )
          else
            Destination := Nil;
       { Check allocation }
        If Destination <> Nil
          then
            Begin
             { Initialize values }
              My_Result := 0;
              Progress_Adjustment := $FFFF div Header.Height;
             {$IfDef Debug}
              FillChar( Destination^, Out_Buff_Size, #0 );
             {$EndIf}
             { Read in the image }
              If Origin = 0
                then
                  Begin
                   { Read from bottom to top }
                    Y := Header.Height;
                    While ( Y > 0 ) and ( My_Result = 0 ) do
                      Begin
                       { Read the line }
                        My_Result := Do_Read( Infile, Image, Data, Destination, Y, Read_Size, Header.Width,
                                              Size, My_Index, My_Buffer_Size, My_Buffer, The_Color_Array );
                       { Update the progres }
                        Update_Progress( Progress, Progress_Adjustment );
                       { Set up for next line }
                        Dec( Y );
                      End;
                  End
                else
                  Begin
                   { Read from top down }
                    Y := 1;
                    While ( Y <= Header.Height ) and ( My_Result = 0 ) do
                      Begin
                       { Read the line }
                        My_Result := Do_Read( Infile, Image, Data, Destination, Y, Read_Size, Header.Width,
                                              Size, My_Index, My_Buffer_Size, My_Buffer, The_Color_Array );
                       { Update the progress }
                        Update_Progress( Progress, Progress_Adjustment );
                       { Set up for next line }
                        Inc( Y );
                      End;
                  End;
             { Dispose of the destination buffer }
              FreeMem_Lock( Destination, Out_Buff_Size );
            End
          else
            My_Result := Out_Of_Memory;
       { Dispose of the read buffer }
        FreeMem_Lock( Data, Block_Size );
       { Set the return code }
        Read_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TGA Decoder Type - Get 2 byte palette.

    This function must be overridden.

*************************************************)


    Function TGA_Decoder_Type.Get_2_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'TGA_Decoder_Type.Get_2_Byte_Palette';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' called' );
       {$EndIf}
        Get_2_Byte_Palette := Invalid_Function;
      End;

(*************************************************

  Function:  TGA Decoder Type - Get 3 byte palette.

    This function must be overridden.

*************************************************)


    Function TGA_Decoder_Type.Get_3_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'TGA_Decoder_Type.Get_3_Byte_Palette';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' called' );
       {$EndIf}
        Get_3_Byte_Palette := Invalid_Function;
      End;

(*************************************************

  Function:  TGA Decoder Type - Get 4 byte TGA palette.

    This function must be overridden.

*************************************************)


    Function TGA_Decoder_Type.Get_4_Byte_Palette( Var Infile: File; Start, Length: Word ): Integer_Type;
      Const
        Title = 'TGA_Decoder_Type.Get_4_Byte_Palette';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' called' );
       {$EndIf}
        Get_4_Byte_Palette := Invalid_Function;
      End;

(*************************************************

  Function:  TGA Decoder Type - Get Palette.

    This function attempts to read in the TGA
    color Palette.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function TGA_Decoder_Type.Get_Palette( Var Infile: File ): Integer_Type;
      Const
        Title = 'TGA_Decoder_Type.Get_Palette';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the palette depending on the bits }
        Case Header.Color_Map_Bits of
          0 .. 16:
            My_Result := Get_2_Byte_Palette( Infile, Header.Color_Map_Start, Header.Color_Map_Length );
          17 .. 24:
            My_Result := Get_3_Byte_Palette( Infile, Header.Color_Map_Start, Header.Color_Map_Length );
          25 .. 32:
            My_Result := Get_4_Byte_Palette( Infile, Header.Color_Map_Start, Header.Color_Map_Length );
          else
            My_Result := Internal_Error;
        End; { case }
       { Set the return code }
        Get_Palette := My_Result;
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
    WriteOut( 'PicTgaCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicTgaCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( TGA_Header ) <> 18
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'TGA_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'TGA_Header size error', SizeOf( TGA_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTgaCr: TGA_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Three_Data_Type ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Three_Date_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Three_Data_Type size error', SizeOf( Three_Data_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTgaCr: Three_Data_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Four_Data_Type ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Four_Date_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Four_Data_Type size error', SizeOf( Four_Data_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTgaCr: Four_Data_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicTgaCr started' );
   {$EndIf}
  End.



