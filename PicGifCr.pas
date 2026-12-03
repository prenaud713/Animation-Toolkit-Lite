(*****************************************************************************

  Picture GIF Core
    Unit version 1.02

  This unit contains routines and types common to the GIF file format.

  Features:
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Notes:
    In Free Pascal, constructors can't be written as assembler routines.

  Versions
    1.00 - Original version derived from the PcRdGif8 and PcRdGifT units.
    1.01 - Updated code for tracing.
    1.02 - Various updates.

  Authors:
    Paul Renaud - 2015-2021, 1996-1999, 2001-2003.

  Dedication:
    To my cousin Dawn.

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

Unit PicGifCr;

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
     { Defines the GIF image heading structure for GIF files - DO NOT CHANGE! }
      GIF_Header = packed Record
                     Signature: packed Array[ 1 .. 6 ] of Char;
                     Screen_Width,
                     Screen_Depth: Word;
                     Flags,
                     Background,
                     Aspect: Byte;
                   End;

     { Defines the image header structure per image - DO NOT CHANGE! }
      GIF_Image_Header = packed Record
                           Left,
                           Top,
                           Width,
                           Height: Word;
                           Flags: Byte;
                         End;

     { Defines the GIF block structure - DO NOT CHANGE! }
      GIF_Block_Type = packed Record
                         Size: Byte;
                         Data: packed Array[ 1 .. 255 ] of Byte;
                       End;

     { Defines my internal code buffer structure }
      Code_Buffer_Type = Record
                           Where: Word;
                           Block: GIF_Block_Type;
                         End;

     { Defines my internal bit string object type }
      Bits_Stream_Type = Object
                           Code,
                           Bits_Left: Byte;
                           Code_Buffer: Code_Buffer_Type;
                           Constructor Start;
                         End;

     { This is the base for the output object }
      Output_Core_Type = Object
                           Image_Height,
                           Internal_Row,
                           Internal_Limit,
                           Internal_Column,
                           Internal_Location: Word_Type;
                           Pass: Byte;
                         End;

(***************************************

  Function:  Read code block.

    This function attempts to read in a
    block of code from the GIF file.  If
    returns zero if successful. other-
    wise an error code.

***************************************)

    Function Read_Code_Block( Var Infile: File; Var Block: GIF_Block_Type; Var Done: Boolean ): Integer_Type;

(****************************************

  Function:  Read remaining blocks.

    This function keeps reading the
    remaining blocks until it's done
    which is defined to be signaled by a
    block of zero length.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Read_Remaining_Blocks( Var Infile: File; Var Block: GIF_Block_Type ): Integer_Type;

(***************************************

  Function:  Get next code.

    This function attempts to get the
    next code byte from the GIF file
    code block.  If returns zero if
    successful, otherwise an error code.

***************************************)

    Function Get_Next_Code( Var Infile: File; Var Code_Buffer: Code_Buffer_Type;
                            Var Code: Byte; Var Done: Boolean ): Integer_Type;

(***************************************

  Function:  Get stream bits.

    This function seperates the next
    block of bits from the bit stream
    and returns them in a Word value.
    If it zero if successful, otherwise
    an error code..

***************************************)

    Function Get_Stream_Bits( Var Infile: File; Var Bits_Stream: Bits_Stream_Type;
                              Amount: Byte; Var Bits: Word; Var Done: Boolean ): Integer_Type;

(***************************************

  Function:  Dump decode image.

    This function dumps the code out of
    the buffer.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Dump_Decode_Image( Var Infile: File ): Integer_Type;

(***************************************

  Function:  Decode extention.

    This function decodes extended
    infomation of the GIF file format,
    especially the GIF89a files.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Decode_Extention( Var Infile: File; Var Picture: Picture_Core_Type ): Integer_Type;

(***************************************

  Function:  Read GIF Header.

    This function reads in the gif
    header and verifies that it's
    authentic.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Read_GIF_Header( Var Infile: File; Var Header: GIF_Header ): Integer_Type;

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
     {$IfDef Trace}
      Trace,
     {$EndIf}
      FileIO;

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

  Function:  Read code block.

    As previously defined.

***************************************)

    Function Read_Code_Block( Var Infile: File; Var Block: GIF_Block_Type; Var Done: Boolean ): Integer_Type;
      Const
        Title = 'Read_Code_Block';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read block size from the buffer }
        My_Result := File_Read( Infile, Block.Size, SizeOf( Block.Size ) );
        If My_Result = 0
          then
            Begin
             { Set the flag }
              Done := Block.Size = 0;
             { If not done, read the block from the buffer }
              If not Done
                then
                  My_Result := File_Read( Infile, Block.Data, Block.Size );
            End;
       { Set the return code }
        Read_Code_Block := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read remaining blocks.

    As previously defined.

***************************************)

    Function Read_Remaining_Blocks( Var Infile: File; Var Block: GIF_Block_Type ): Integer_Type;
      Const
        Title = 'Read_Remaining_Blocks';
      Var
        My_Result: Integer_Type;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        Done := False;
       { Repeat reading blocks until done }
        While ( My_Result = 0 ) and ( not Done ) do
          My_Result := Read_Code_Block( Infile, Block, Done );
       { Set the return code }
        Read_Remaining_Blocks := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get next code.

    As previously defined.

***************************************)

    Function Get_Next_Code( Var Infile: File; Var Code_Buffer: Code_Buffer_Type;
                            Var Code: Byte; Var Done: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Next_Code starting' );
       {$EndIf}
        My_Result := 0;
        If ( Code_Buffer.Where = 0 ) or ( Code_Buffer.Where > Code_Buffer.Block.Size )
          then
            Begin
              Code_Buffer.Where := 1;
              My_Result := Read_Code_Block( Infile, Code_Buffer.Block, Done );
            End;
        If My_Result = 0
          then
            Begin
              Code := Code_Buffer.Block.Data[ Code_Buffer.Where ];
              Inc( Code_Buffer.Where );
            End;
       { Set the return code }
        Get_Next_Code := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Next_Code finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get stream bits.

    As previously defined.

***************************************)

    Function Get_Stream_Bits( Var Infile: File; Var Bits_Stream: Bits_Stream_Type;
                              Amount: Byte; Var Bits: Word; Var Done: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
        Counter: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Bits_Stream starting' );
       {$EndIf}
       { Initialize variables }
        Bits := 0;
        Counter := 0;
        Repeat
          If Bits_Stream.Bits_Left <> 0
            then
              My_Result := 0
            else
              Begin
                My_Result := Get_Next_Code( Infile, Bits_Stream.Code_Buffer, Bits_Stream.Code, Done );
                Bits_Stream.Bits_Left := 8;
              End;
          If My_Result = 0
            then
              While ( Counter < Amount ) and ( Bits_Stream.Bits_Left > 0 ) do
                Begin
                  Shift_Bit_Byte( Bits, Bits_Stream.Code );
                  Dec( Bits_Stream.Bits_Left );
                  Inc( Counter );
                End;
        Until ( My_Result <> 0 ) or ( Counter = Amount ) or Done;
        Bits := Bits shr ( 16 - Amount );
       { Set the return code }
        Get_Stream_Bits := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Bits_Stream finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Bits stream type - Start.

    This method initializes the bit stream for the
    GIF file decoder.

*************************************************)

    Constructor Bits_Stream_Type.Start;
      Const
        Title = 'Bits_Stream_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize everything }
        Code := 0;
        Bits_Left := 0;
        FillChar( Code_Buffer, SizeOf( Code_Buffer ), #0 );
        Code_Buffer.Where := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dump decode image.

    As previously defined.

***************************************)

    Function Dump_Decode_Image( Var Infile: File ): Integer_Type;
      Const
        Title = 'Dump_Decode_Image';
      Var
        Block: GIF_Block_Type;
        My_Result: Integer_Type;
        Initial_Code_Size: Byte;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the variables }
        FillChar( Block, SizeOf( Block ), #0 );
        Initial_Code_Size := 0;
       { Read from the buffer }
        My_Result := File_Read( Infile, Initial_Code_Size, SizeOf( Initial_Code_Size ) );
       { Check the result }
        If ( My_Result = 0 ) and ( not ( Initial_Code_Size in [ 2 .. 8 ] ) )
          then
            My_Result := Out_Of_Range;
        If My_Result = 0
          then
            Begin
             { Read the block until done }
              Done := False;
              Repeat
                My_Result := Read_Code_Block( Infile, Block, Done );
              Until Done or ( My_Result <> 0 );
            End;
       { Set the return code }
        Dump_Decode_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decode extention.

    As previously defined.

***************************************)

    Function Decode_Extention( Var Infile: File; Var Picture: Picture_Core_Type ): Integer_Type;
      Const
        Title = 'Decode_Extention';
      Var
        My_Result: Integer_Type;
        Hold: Word;
        Block: GIF_Block_Type;
        Function_Code: Byte;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the data }
        My_Result := File_Read( Infile, Function_Code, SizeOf( Function_Code ) );
       { Decode the data }
        If My_Result = 0
          then
            Case Function_Code of
              $F9:
                Begin
                 { Decode the block }
                  My_Result := Read_Code_Block( Infile, Block, Done );
                  If My_Result = 0
                    then
                      Begin
                        If Block.Size = 4
                          then
                            Begin
                              Picture.Transparent := ( Block.Data[ 1 ] and 1 ) <> 0;
                              Hold := ( Block.Data[ 1 ] shr 2 ) and $7;
                              Picture.Disposal_Method := Hold;
                              Hold := Block.Data[ 3 ];
                              Picture.Image_Speed := ( ( Hold shl 8 ) + Block.Data[ 2 ] ) * 10;
                              Picture.Transparent_Color := Block.Data[ 4 ];
                            End;
                        My_Result := Read_Remaining_Blocks( Infile, Block );
                      End;
                End;
              else
                My_Result := Read_Remaining_Blocks( Infile, Block );
            End; {case}
       { Set the return code }
        Decode_Extention := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read GIF header.

    As previously defined.

***************************************)

    Function Read_GIF_Header( Var Infile: File; Var Header: GIF_Header ): Integer_Type;
      Const
        Title = 'Read_GIF_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the block }
        My_Result := File_Read( Infile, Header, SizeOf( Header ) );
       { Check for valid header }
        If My_Result = 0
          then
            If ( Header.Signature[ 1 ] <> 'G' ) or ( Header.Signature[ 2 ] <> 'I' ) or
               ( Header.Signature[ 3 ] <> 'F' )
              then
                My_Result := Unsupported_Format;
       { Set the return code }
        Read_GIF_Header := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    If necessary, set up the trace file.
    Verify sizes of the structures.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicGifCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicGifCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( GIF_Header ) <> 13
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'GIF_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'GIF_Header size error', SizeOf( GIF_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicGifCr: GIF_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( GIF_Image_Header ) <> 9
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'GIF_Image_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'GIF_Image_Header size error', SizeOf( GIF_Image_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicGifCr: GIF_Image_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( GIF_Block_Type ) <> 256
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'GIF_Block_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'GIF_Block_Type size error', SizeOf( GIF_Block_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicGifCr: GIF_Block_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicGifCr started' );
   {$EndIf}
  End.


