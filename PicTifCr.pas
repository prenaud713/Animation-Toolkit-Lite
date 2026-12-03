(*****************************************************************************

  Picture TIF Core.
    Unit version 2.04

  This unit contains structures and routines used for reading TIF image files.

  Features:
    Use of objects to decrease discrepencies, but increases code size.
    Attempts to have complete error checking.

  Limitations:
    - Unfinshed due to great difficulty getting various test image files.
    - Extreamly complicated format with many different possible variations
      makes for bloated code.
    - Needs quite a bit of memory for decoding some image types.
    - Requires memory allocation and and deallocations during operation.

  Notes:
    - This code is based on TIFF version 5.0.
    - Official documenation is ambiguous and many times difficult to decipher.

  Versions
    1.00 - original version derived from PcRdTif8 and PcRdTifT units.
    1.01 - Updated code for tracing.
    2.00 - Restructured the decoder in object form to consolidate units.
    2.01 - Minor code tweeks to reduce size.
    2.02 - Added Arm 32-bit assembler code.
    2.03 - Added Arm 64-bit assembler code.
    2.04 - Minor alterations for performance improvement.

  Authors:
    Paul Renaud - 2015-2025, 1996-1999, 2001-2003.

  Dedication:
    To my great uncle clifford. RIP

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

Unit PicTifCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlays & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Const
     { These define various TIF compression type codes }
      None = 1;
      CCITT = 2;
      Facisimily3 = 3;
      Facisimily4 = 4;
      LZW = 5;
      PackBits = 32773;

    Type
     { Definition of various TIF data file structures - PLEASE DO NOT CHANGE! }
      Internal_TIF_Data = packed Record
                            Amount,
                            Offset: LongInt;
                            Sample_Size: Byte;
                          End;
      TIF_Header = packed Record
                     Byte_Order: Word;
                     Version: Word;
                     Offset: LongInt;
                   End;
      Remap_Element_Byte = packed Record
                             Red,
                             Green,
                             Blue: Byte;
                           End;
      Remap_Byte_Type = packed Array[ 0 .. ( Pred( Memory_Block_Limit ) div SizeOf( Remap_Element_Byte ) ) ]
                          of Remap_Element_Byte;
      Remap_Element_Word = packed Record
                             Red,
                             Green,
                             Blue: Word;
                           End;
      Remap_Word_Type = packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( Remap_Element_Word ) ) ]
                          of Remap_Element_Word;
      Remap8_Type = packed Array[ 0 .. Pred( Memory_Block_Limit ) ] of Byte;
      Remap16_Type = packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( Word ) ) ] of Word;
      Remap32_Type = packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( LongInt ) ) ] of LongInt;
      Long_String = packed Record
                      Length: Word;
                      Value: packed Array[ 1 .. 4096 ] of Byte;
                    End;
      My_Table_Type = Array[ 0 .. 4096, 0 .. 1 ] of Integer;
      Directory_Entry_Type = packed Record
                               Tag,
                               Data_Type: Word;
                               Length,
                               Value: LongInt;
                             End;

     { This structure holds various elements retrieved from the file }
      TIF_Info = Record
                   Image_Width,
                   Image_Height,
                   Rows_Per_Strip,
                   Last_Drawn_Row,
                   New_Subfile_Type: LongInt;
                   Predictor,
                   Compression,
                   Orientation,
                   Palette_Type,
                   Bits_Per_Sample,
                   Samples_Per_Pixel,
                   Gray_Response_Unit,
                   Bits_Per_Sample_Size,
                   Planar_Configuration,
                   Bits_Per_Sample_Amount: Word;
                   Color_Map: Internal_TIF_Data;
                   Image: Internal_TIF_Data;
                   Byte_Counts: Internal_TIF_Data;
                   Color_Response: Internal_TIF_Data;
                 End;

     { This defines the base decoder object type }
      TIF_Decoder_Type = Object( Decoder_Base_Type )
                           Information: TIF_Info;
                           TIF_Heading: TIF_Header;
                           My_Color_Map_Size,
                           Color_Map_Elements,
                           Red_Bits_Per_Sample,
                           Blue_Bits_Per_Sample,
                           Green_Bits_Per_Sample: LongInt;
                           Curve_Size: Word_Type;
                           Switch: Boolean;
                           Procedure SetUp;
                           Function  Read_Header( Var Infile: File ): Integer_Type;
                           Function  Read_IFD( Var Infile: File ): Integer_Type;
                           Function  Decode_TIF_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
                          { The following methods are to be overridden }
                           Procedure Convert_TIF_1Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type ); virtual;
                           Procedure Convert_TIF_2Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type ); virtual;
                           Function  Decode_Palette_Type4( Var Infile: File; Var Progress: Word ): Integer_Type; virtual;
                           Function  Map_TIF_Data( Data: Pointer; Block_Size,
                                                   Red, Blue, Green: LongInt ): Integer_Type; virtual;
                           Function  Map_TIF_Data_Palette( Data: Pointer; Block_Size: Word_Type ): Integer_Type; virtual;
                           Function  Setup_Palette_Type0: Integer_Type; virtual;
                           Function  Setup_Palette_Type1: Integer_Type; virtual;
                          Private
                           Function  Allocate_And_Read_Color_Maps( Var Infile: File; Var Red_Color_Map, Blue_Color_Map,
                                                                   Green_Color_Map: Pointer ): Integer_Type;
                           Function  Allocate_And_Read_TIF_Block( Var Infile: File; Which, Block_Size: LongInt;
                                                                  Var New_Pointer: Pointer ): Integer_Type;
                           Function  Allocate_Largest_Buffer( Var Buffer: Pointer; Var Buffer_Size: LongInt ): Integer_Type;
                           Function  Allocate_Largest_Buffer2( Var Buffer: Pointer; Var Buffer_Size: LongInt ): Integer_Type;
                           Procedure Convert_Block_1Bit( Var Data: Memory_Type; Length: Word_Type );
                           Procedure Convert_Block_1Byte( Var Data: Memory_Type; Length: Word_Type );
                           Function  Decode_No_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Decode_PackBits_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Decode_Palette_TypeN( Var Infile: File; Do_Palette: Word;
                                                           Var Progress: Word ): Integer_Type;
                           Function  Decode_Palette_Type2( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Decode_Palette_Type3( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Determine_Color_Map_Size: Integer_Type;
                           Function  Do_LZW( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Get_Curves( Var Infile: File; Var Red_Curve, Blue_Curve,
                                                 Green_Curve: Pointer ): Integer_Type;
                           Function  LZW_Decompression( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  LZW_Decompression2( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  No_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  PackBits_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
                           Function  Position_TIF_Block( Var Infile: File; Where: LongInt ): Integer_Type;
                           Function  Read_TIF_Block_Size( Var Infile: File; Which: Word_Type;
                                                          Var Data: LongInt ): Integer_Type;
                           Function  Read_TIF_IFDs( Var Infile: File ): Integer_Type;
                         End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      MemLock,
     {$IfDef OS2}
     {$IfDef VirtualPascal}
      OS2Supp,
     {$EndIf} {VP}
     {$EndIf} {OS2}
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
     { These define common TIF elements }
      NewSubFile_Type = 254;
      SubFile_Type = 255;
      Image_Width = 256;
      Image_Length = 257;
      Bits_Per_Sample = 258;
      Compression = 259;
      Photometric_Interpretation = 262;
      ThreshHolding = 263;
      Cell_Width = 264;
      Cell_Length = 265;
      Fill_Order = 266;
      Document_Name = 269;
      Image_Description = 270;
      Make = 271;
      Model = 272;
      Strip_Offset = 273;
      Orientation = 274;
      Samples_Per_Pixel = 277;
      Rows_Per_Strip = 278;
      Strip_Byte_Count = 279;
      Min_Sample_Value = 280;
      Max_Sample_Value = 281;
      X_Resolution = 282;
      Y_Resolution = 283;
      Planar_Configuation = 284;
      Page_Name = 285;
      X_Position = 286;
      Y_Position = 287;
      Free_Offsets = 288;
      Free_Byte_Count = 289;
      Gray_Response_Unit = 290;
      Gray_Response_Curve = 291;
      Group3_Options = 292;
      Group4_Options = 293;
      Resolution_Unit = 296;
      Page_Number = 297;
      Color_Response_Curves = 301;
      Software = 305;
      Date_Time = 306;
      Artist = 315;
      Host_Computer = 316;
      Predictor = 317;
      White_Point = 318;
      Primary_Chromaticities = 319;
      Color_Map = 320;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

  { The Speed Pascal/2 compiler has some kind of stack problem with this unit when checking is on }
   {$IfDef SpeedPascal}
    {$S-}
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read TIF IFD's.

    This section reads in the TIF image
    file directories.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Read_TIF_IFDs( Var Infile: File; Switch: Boolean; Var Information: TIF_Info ): Integer_Type;
      Const
        Title = 'Read_TIF_IFDs';
      Var
        NextOffset: LongInt;
        My_Result: Integer_Type;
        IFD_Number,
        Word_Value: Word;
        Directory_Entry: Directory_Entry_Type;
        Data_Size,
        Byte_Value: Byte;
        Continue: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Setup default values }
        Data_Size := 0;
        FillChar( Information, SizeOf( Information ), #0 );
        With Information do
          Begin
            Bits_Per_Sample := 1;
            Compression := 1;
            Last_Drawn_Row := 1;
            Gray_Response_Unit := 2;
            New_Subfile_Type := 0;
            Planar_Configuration := 1;
            Predictor := 1;
            Rows_Per_Strip := 2147483647;
            Samples_Per_Pixel := 1;
            Orientation := 1;
            Color_Response.Amount := 0;
          End;
       { Repeat reading until we hit the end }
        Repeat
          Continue := True;
         { Read the tag }
          My_Result := File_Read( Infile, IFD_Number, SizeOf( IFD_Number ) );
          If My_Result = 0
            then
              Begin
               { Swap the tag if necessary }
                SwapWord( IFD_Number, Switch );
               { Check the tag range }
                Continue := ( IFD_Number > 0 ) and ( IFD_Number < 100 );
                If not Continue
                  then
                    NextOffset := 0;
              End;
          If ( My_Result = 0 ) and Continue
            then
              Begin
                While ( My_Result = 0 ) and ( IFD_Number > 0 ) do
                  Begin
                   { Read directory entry }
                    My_Result := File_Read( Infile, Directory_Entry, SizeOf( Directory_Entry ) );
                    If My_Result = 0
                      then
                        With Directory_Entry do
                          Begin
                            SwapWord( Tag, Switch );
                            SwapWord( Data_Type, Switch );
                            SwapLongWord( Length, Switch );
                           { Check data type }
                            Case Data_Type of
                              1, 2:
                                Data_Size := 1;
                              3:
                                Data_Size := 2;
                              4, 5:
                                Data_Size := 4;
                            End; {case}
                           { Determine type by length }
                            Case Data_Size of
                              1:
                                Begin
                                  Case Length of
                                    1:
                                      Begin
                                        Byte_Value := Byte( Value );
                                        Value := Byte_Value;
                                      End;
                                    2, 3, 4:
                                      Value := Value;
                                    else
                                      SwapLongWord( Value, Switch );
                                  End; {case}
                                End;
                              2:
                                Begin
                                  Case Length of
                                    1:
                                      Begin
                                        Word_Value := Word( Value );
                                        SwapWord( Word_Value, Switch );
                                        Value := Word_Value;
                                      End;
                                    2:
                                      My_Result := Out_Of_Range;
                                    else
                                      SwapLongWord( Value, Switch );
                                  End; {case}
                                End;
                              4:
                                Begin
                                  SwapLongWord( Value, Switch );
                                End;
                              else
                                My_Result := Unsupported_Format;
                            End; {case}
                           { Determine what the value represents }
                            Case Tag of
                              SubFile_Type:
                                Information.New_Subfile_Type := Value;
                              Image_Width:
                                Information.Image_Width := Value;
                              Image_Length:
                                Information.Image_Height := Value;
                              Bits_Per_Sample:
                                Begin
                                  Information.Bits_Per_Sample := Word( Value );
                                  Information.Bits_Per_Sample_Amount := Word( Length );
                                  Information.Bits_Per_Sample_Size := Data_Size;
                                End;
                              Strip_Offset:
                                Begin
                                  Information.Image.Offset := Value;
                                  Information.Image.Amount := Length;
                                  Information.Image.Sample_Size := Byte( Data_Size );
                                End;
                              Compression:
                                Information.Compression := Word( Value );
                              Color_Map:
                                Begin
                                  Information.Color_Map.Sample_Size := Byte( Data_Size );
                                  Information.Color_Map.Amount := Length;
                                  Information.Color_Map.Offset := Value;
                                End;
                              Photometric_Interpretation:
                                Information.Palette_Type := Word( Value );
                              Orientation:
                                Information.Orientation := Word( Value );
                              Samples_Per_Pixel:
                                Information.Samples_Per_Pixel := Word( Value );
                              Rows_Per_Strip:
                                Information.Rows_Per_Strip := Value;
                              Strip_Byte_Count:
                                Begin
                                  Information.Byte_Counts.Sample_Size := Byte( Data_Size );
                                  Information.Byte_Counts.Amount := Length;
                                  Information.Byte_Counts.Offset := Value;
                                End;
                              Planar_Configuation:
                                Information.Planar_Configuration := Word( Value );
                              Gray_Response_Unit:
                                Information.Gray_Response_Unit := Word( Value );
                              Predictor:
                                Information.Predictor := Word( Value );
                              Color_Response_Curves:
                                Begin
                                  Information.Color_Response.Sample_Size := Byte( Data_Size );
                                  Information.Color_Response.Amount := Length;
                                  Information.Color_Response.Offset := Value;
                                End;
                              Make,
                              Model,
                              Artist,
                              Software,
                              Page_Name,
                              Date_Time,
                              X_Position,
                              Y_Position,
                              Cell_Width,
                              Fill_Order,
                              White_Point,
                              Page_Number,
                              Cell_Length,
                              X_Resolution,
                              Y_Resolution,
                              Free_Offsets,
                              ThreshHolding,
                              Host_Computer,
                              Document_Name,
                              Group3_Options,
                              Group4_Options,
                              NewSubFile_Type,
                              Resolution_Unit,
                              Free_Byte_Count,
                              Max_Sample_Value,
                              Min_Sample_Value,
                              Image_Description,
                              Gray_Response_Curve,
                              Primary_Chromaticities:
                                Begin
                                  My_Result := 0;
                                End;
                              else
                                Begin
                                 {$IfDef Trace}
                                  TWriteLn( Trace_File, Title + ': Internal error' );
                                 {$EndIf}
                                End;
                            End; {case}
                          End;
                    Dec( IFD_Number )
                  End;
               { Set up for next tag }
                If My_Result = 0
                  then
                    My_Result := File_Read( Infile, NextOffset, SizeOf( NextOffset ) );
                SwapLongWord( NextOffset, Switch );
                If ( My_Result = 0 ) and ( NextOffset <> 0 )
                  then
                    My_Result := File_Seek( Infile, NextOffset );
              End;
        Until ( My_Result <> 0 ) or ( NextOffset = 0 );
       { Set the return code }
        Read_TIF_IFDs := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get next code.

    This function reads in the next
    code.  If it fails, it returns an
    error code in My_Result.

***************************************)

    Function Get_Next_Code( Var Infile: File; Var Bit: Byte; Amount: Byte;
                            Var Last_Code: Byte; Var My_Result: Integer_Type ): Word;
      Var
        New_Code: Word;
        Carry,
        Counter: Byte;
      Begin
        New_Code := 0;
        Counter := Amount;
        While ( My_Result = 0 ) and ( Counter > 0 ) do
          Begin
            If Bit > 8
              then
                Begin
                  Bit := 1;
                  My_Result := File_Read( Infile, Last_Code, SizeOf( Last_Code ) );
                End;
           {$IfDef Optimize}
           {$IfDef Intel32}
           {$IfDef SpeedPascal}
            Asm
              Mov ESi, Last_Code
              Mov Al, [ ESi ]
              Mov Bx, New_Code
              ShL Al, 1
              RCL Bx, 1
              Mov [ ESi ], Al
              Mov New_Code, Bx
            End;
           {$Else}
            Asm
              Push ESi
              Mov ESi, Last_Code
              ShL byte ptr [ ESi ], 1
              RCL New_Code, 1
              Pop ESi
            End;
           {$EndIf} {SP}
           {$Else}
           {$IfDef Intel16}
            Asm
              LEs Di, Last_Code
              ShL byte ptr [ Es: Di ], 1
              RCL New_Code, 1
            End;
           {$Else}
           {$IfDef AMD64}
            Asm
              Mov RAx, Last_Code
              ShL byte ptr [ RAx ], 1
              RCL New_Code, 1
            End [ 'RAx' ];
           {$Else}
           {$IfDef Arm32}
{$IfDef Old}
            Asm
              LdR R0, Last_Code
              LdRB R1, [ R0 ]
              ASR R2, R1, #7
              LSL R1, R1, #1
              StRB R1, [ R0 ]
              LdRH R0, New_Code
              OrR R0, R2, R0, LSL #1
              StRH R0, New_Code
            End [ 'R0', 'R1', 'R2' ];
{$Else}
Write( 'PicTifCr-a ' );
            Asm
              LdR R0, Last_Code
              LdRH R3, New_Code
              LdRB R1, [ R0 ]
              ASR R2, R1, #7
              LSL R1, R1, #1
              OrR R3, R2, R3, LSL #1
              StRB R1, [ R0 ]
              StRH R3, New_Code
            End [ 'R0', 'R1', 'R2', 'R3' ];
{$EndIf}
           {$Else}
           {$IfDef Arm64}
            Asm
              LdR X0, Last_Code
              LdRH W3, New_Code
              LdRB W1, [ X0 ]
              ASR W2, W1, #7
              LSL W1, W1, #1
              OrR W3, W2, W3, LSL #1
              StRB W1, [ X0 ]
              StRH W3, New_Code
            End [ 'X0', 'W1', 'W2', 'W3' ];
           {$Else}
            Carry := Last_Code shr 7;
            Last_Code := Byte( Last_Code shl 1 );
            New_Code := ( New_Code shl 1 ) or Carry;
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
           {$EndIf} {AMD64}
           {$EndIf} {Intel16}
           {$EndIf} {Intel32}
           {$Else}
            Carry := Last_Code shr 7;
            Last_Code := Byte( Last_Code shl 1 );
            New_Code := ( New_Code shl 1 ) or Carry;
           {$EndIf} {Optimize}
            Inc( Bit );
            Dec( Counter );
          End;
       { Set the return value }
        Get_Next_Code := New_Code;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Build string.

    This funciton builds a string from
    the given code - recursively.  It
    returns zero if successful,
    otherwise an error code.

***************************************)

    Function Build_String( Code: Integer; Var Data: Long_String; Var Table: My_Table_Type;
                           Table_Limit: Word_Type ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
        My_Result := 0;
        If Code >= 0
          then
            If Code < 256
              then
                Begin
                  Inc( Data.Length );
                  Data.Value[ Data.Length ] := Code;
                End
              else
                If Code <= Table_Limit
                  then
                    Begin
                      My_Result := Build_String( Table[ Code, 0 ], Data, Table, Table_Limit );
                      If My_Result = 0
                        then
                          My_Result := Build_String( Table[ Code, 1 ], Data, Table, Table_Limit );
                    End
                  else
                    My_Result := Out_Of_Range;
       { Set the return code }
        Build_String := My_Result;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  String from code.

    This function builds a string from
    the code.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function String_From_Code( Code: Word; Var Table: My_Table_Type; Table_Limit: Word_Type;
                               Var My_Result: Long_String ): Integer_Type;
      Var
        My_Error_Code: Integer_Type;
      Begin
        If Code <= Table_Limit
          then
            If Table[ Code, 0 ] <> -1
              then
                Begin
                  My_Result.Length := 0;
                  My_Error_Code := Build_String( Code, My_Result, Table, Table_Limit );
                End
              else
                My_Error_Code := Out_Of_Range
          else
            My_Error_Code := Out_Of_Range;
       { Set the return code }
        String_From_Code := My_Error_Code;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add string to table.

   This function adds a string to the
   table.  It returns zero if
   successful, otherwise an error code.

***************************************)

    Function Add_String_To_Table( Code1, Code2: Integer; Var Table: My_Table_Type;
                                  Var Table_Limit: Word_Type; Var Code_Size: Byte ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
        If Table_Limit < 4096
          then
            Begin
              Inc( Table_Limit );
              Table[ Table_Limit, 0 ] := Code1;
              Table[ Table_Limit, 1 ] := Code2;
              Case Table_Limit of
                510:
                  Code_Size := 10;
                1022:
                  Code_Size := 11;
                2046:
                  Code_Size := 12;
              End; {case}
              My_Result := 0;
            End
          else
            My_Result := Out_Of_Range;
       { Set the return code }
        Add_String_To_Table := My_Result;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize table.

    This procedure initializes the
    table.

***************************************)

    Procedure Initialize_Table( Var Table: My_Table_Type; Var Table_Limit: Word_Type );
      Const
        Title = 'Decode_TIF_LZW.Initialize_Table';
      Var
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Counter := 0 to 255 do
          Begin
            Table[ Counter, 0 ] := Counter;
            Table[ Counter, 1 ] := -1;
          End;
        Table_Limit := 257;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  First Character.

    This procedure gets the first
    character.  It only alters My_Result
    if there is a problem.

***************************************)

    Function First_Character( Data: Long_String; Var My_Result: Integer_Type ): Byte;
      Begin
        If Data.Length > 0
          then
            First_Character := Data.Value[ 1 ]
          else
            Begin
              First_Character := 0;
              My_Result := Out_Of_Range;
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Write string.

    This procedure writes out the whole
    string.

***************************************)

    Procedure Write_String( Var Data: Long_String; Var Destination: Memory_Byte_Type; Var Destination_Index: Word_Type;
                            Destination_Size: Word_Type; Var My_Result: Integer_Type );
      Var
        Amount,
        Indexer: Word_Type;
      Begin
        Amount := Data.Length;
        If ( Destination_Index + Amount ) > Destination_Size
          then
            Begin
              Indexer := 1;
              While ( Amount > 0 ) and ( Destination_Index <= Destination_Size ) do
                Begin
                  Destination[ Destination_Index ] := Data.Value[ Indexer ];
                  Inc( Destination_Index );
                  Inc( Indexer );
                  Dec( Amount );
                End;
            End
          else
            If ( My_Result = 0 ) and ( Amount > 0 )
              then
                Begin
                  Move( Data.Value[ 1 ], Destination[ Destination_Index ], Amount );
                  Inc( Destination_Index, Amount );
                End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decode TIF LZW.

    This function decodes the TIF
    segment using the LZW compression
    which is almost the same as used by
    the GIF decoder, but has some minor
    differences.  This version uses much
    less memory space due to an
    optimization that can be taken by
    storing the strings not as them-
    selves but as pointers to their
    element components.  It's also
    faster.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Decode_TIF_LZW( Var Infile: File; Var Destination; Destination_Size: Word_Type ): Integer_Type;
      Const
        Title = 'Decode_TIF_LZW';
      Var
        My_Destination: Memory_Byte_Type absolute Destination;
        My_Table: ^My_Table_Type;
        Indexer,
        My_Table_Limit,
        My_Destination_Index: Word_Type;
        My_Result: Integer_Type;
        EOL_Code,
        Old_Code,
        Clear_Code,
        My_Current_Code: Word;
        Out_String: Long_String;
        Code_Size,
        Last_Code,
        My_Last_Source_Bit,
        Get_First_Character: Byte;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Old_Code := 0;
        Get_First_Character := 0;
       { Attempt to allocate memory for table }
        If SizeOf( My_Table ) < BlockAvail
          then
            Begin
              Memory_Lock;
              New( My_Table );
              Memory_Unlock;
            End
          else
            My_Table := Nil;
       { Check for good allocation }
        If My_Table = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + 'exiting, Table allocation error' );
             {$EndIf}
              Decode_TIF_LZW := Out_Of_Memory;
              Exit;
            End;
       { Initialize the table }
        For Indexer := 0 to 4096 do
          Begin
            My_Table^[ Indexer, 0 ] := -1;
            My_Table^[ Indexer, 1 ] := -1;
          End;
       { Initialize variables for the loop }
        Done := My_Table = Nil;
        My_Destination_Index := 1;
        My_Last_Source_Bit := 34;
        Last_Code := 0;
        Code_Size := 9;
        Clear_Code := 1 shl Pred( Code_Size );
        EOL_Code := Succ( Clear_Code );
        If ( My_Destination_Index <= Destination_Size ) and ( not Done )
          then
            Begin
              My_Result := 0;
             { Get initialize code }
              My_Current_Code := Get_Next_Code( Infile, My_Last_Source_Bit, Code_Size, Last_Code, My_Result );
              Done := My_Current_Code = EOL_Code;
             { Start the loop }
              While ( My_Result = 0 ) and ( not Done ) do
                Begin
                 { Check for the clear code }
                  If My_Current_Code = Clear_Code
                    then
                      Begin
                       { Clear the table }
                        Initialize_Table( My_Table^, My_Table_Limit );
                        Code_Size := 9;
                        My_Current_Code := Get_Next_Code( Infile, My_Last_Source_Bit, Code_Size, Last_Code, My_Result );
                        Done := My_Current_Code = EOL_Code;
                        If ( My_Result = 0 ) and ( not Done )
                          then
                            Begin
                             { Write the string }
                              My_Result := String_From_Code( My_Current_Code, My_Table^, My_Table_Limit, Out_String );
                              If My_Result = 0
                                then
                                  Write_String( Out_String, My_Destination, My_Destination_Index,
                                                Destination_Size, My_Result );
                              Old_Code := My_Current_Code;
                            End;
                      End
                    else
                      Begin
                        If My_Current_Code <= My_Table_Limit
                          then
                            Begin
                              My_Result := String_From_Code( My_Current_Code, My_Table^, My_Table_Limit, Out_String );
                              If My_Result = 0
                                then
                                  Write_String( Out_String, My_Destination, My_Destination_Index,
                                                Destination_Size, My_Result );
                              If My_Result = 0
                                then
                                  Get_First_Character := First_Character( Out_String, My_Result );
                              If My_Result = 0
                                then
                                  My_Result := Add_String_To_Table( Old_Code, Get_First_Character,
                                                                    My_Table^, My_Table_Limit, Code_Size );
                              Old_Code := My_Current_Code;
                            End
                          else
                            Begin
                              My_Result := String_From_Code( Old_Code, My_Table^, My_Table_Limit, Out_String );
                              If My_Result = 0
                                then
                                  Get_First_Character := First_Character( Out_String, My_Result );
                              If My_Result = 0
                                then
                                  Begin
                                    Inc( Out_String.Length );
                                    Out_String.Value[ Out_String.Length ] := Get_First_Character;
                                    Write_String( Out_String, My_Destination, My_Destination_Index,
                                                  Destination_Size, My_Result );
                                  End;
                              If My_Result = 0
                                then
                                  My_Result := Add_String_To_Table( Old_Code, Get_First_Character,
                                                                    My_Table^, My_Table_Limit, Code_Size );
                              Old_Code := My_Current_Code;
                            End;
                      End;
                 { Get the next code }
                  If ( My_Result = 0 ) and ( not Done )
                    then
                      Begin
                        My_Current_Code := Get_Next_Code( Infile, My_Last_Source_Bit, Code_Size, Last_Code, My_Result );
                        Done := My_Current_Code = EOL_Code;
                      End;
                End;
            End
          else
            My_Result := Internal_Error;
       { Dispose of the table }
        If My_Table <> Nil
          then
            Begin
              Memory_Lock;
              Dispose( My_Table );
              Memory_Unlock;
            End;
       { Set the return code }
        Decode_TIF_LZW := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Tif decoder type - Setup.

    This method initializes the entire
    decoder structure.

***************************************)

    Procedure TIF_Decoder_Type.SetUp;
      Const
        Title = 'TIF_Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        FillChar( Information, SizeOf( Information ), #0 );
        FillChar( TIF_Heading, SizeOf( TIF_Heading ), #0 );
        My_Color_Map_Size := 0;
        Color_Map_Elements := 0;
        Red_Bits_Per_Sample := 0;
        Blue_Bits_Per_Sample := 0;
        Green_Bits_Per_Sample := 0;
        Curve_Size := 0;
        Switch := False;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Read Header.

    This section reads in the TIF image file
    header.  It checks the format to see if it's
    supported.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function TIF_Decoder_Type.Read_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read header }
        My_Result := File_Read( Infile, TIF_Heading, SizeOf( TIF_Heading ) );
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
        With TIF_Heading do
          Case Byte_Order of
            $4949: {Little endian}
              Begin
               {$IfDef Little_Endian}
                Switch := False;
               {$Else}
                Switch := True; untested
               {$EndIf}
                If Version <> 42
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Unsupported format 4949' );
                     {$EndIf}
                      Read_Header := Unsupported_Format;
                      Exit;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' - Little Endian source, Switch is false' );
               {$EndIf}
              End;
            $4D4D: {Big endian}
              Begin
               {$IfDef Little_Endian}
                Switch := True;
               {$Else}
                Switch := False; untested
               {$EndIf}
                SwapWord( Version, Switch );
                If Version <> 42
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Unsupported format 4D4D' );
                     {$EndIf}
                      Read_Header := Unsupported_Format;
                      Exit;
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' - Big Endian source, Switch is True' );
               {$EndIf}
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Invalid format' );
               {$EndIf}
                My_Result := Invalid_Format;
              End;
          End; {case}
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Read IFD.

    This section reads in the TIF image file IFD.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function TIF_Decoder_Type.Read_IFD( Var Infile: File ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Read_IFD';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        SwapLongWord( TIF_Heading.Offset, Switch );
       { Goto the next offset }
        My_Result := File_Seek( Infile, TIF_Heading.Offset );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              Read_IFD := My_Result;
              Exit;
            End;
       { Read image information }
        My_Result := Read_TIF_IFDs( Infile );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_TIF_IFDs error', My_Result );
             {$EndIf}
              Read_IFD := My_Result;
              Exit;
            End;
        Read_IFD := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Allocate largest buffer.

    This function attempts to get the largest buffer size
    possible.

***********************************************************)

    Function TIF_Decoder_Type.Allocate_Largest_Buffer( Var Buffer: Pointer; Var Buffer_Size: LongInt ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Allocate_Largest_Buffer';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Repeat the loop until we get a buffer or fail }
        Repeat
         { Calculate a buffer size }
          Buffer_Size := ( Information.Image_Width * Information.Image_Height ) *
                         ( Information.Bits_Per_Sample shr 3 );
         { Attempt to allocate buffer }
          If Buffer_Size <= BlockAvail
            then
              GetMem_Lock( Buffer, Buffer_Size )
            else
              Buffer := Nil;
         { Check for success }
          If Buffer <> Nil
            then
              My_Result := 0
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': allocation error' );
               {$EndIf}
                My_Result := Out_Of_Memory;
                Dec( Information.Image_Height )
              End;
        Until ( My_Result = 0 ) or ( Information.Image_Height < 3 );
       { Set return code }
        Allocate_Largest_Buffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Allocate largest buffer 2.

    This function attempts to get the largest buffer size
    possible.

***********************************************************)

    Function TIF_Decoder_Type.Allocate_Largest_Buffer2( Var Buffer: Pointer; Var Buffer_Size: LongInt ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Allocate_Largest_Buffer2';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Repeat the loop until we get a buffer or fail }
        Repeat
         { Calculate a buffer size }
          Buffer_Size := ( Information.Image_Width * Information.Image_Height ) * My_Color_Map_Size;
         { Attempt to get the buffer }
          If Buffer_Size <= BlockAvail
            then
              GetMem_Lock( Buffer, Buffer_Size )
            else
              Buffer := Nil;
         { Check for success }
          If Buffer <> Nil
            then
              My_Result := 0
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': allocation error' );
               {$EndIf}
                My_Result := Out_Of_Memory;
                Dec( Information.Image_Height )
              End;
        Until ( My_Result = 0 ) or ( Information.Image_Height < 3 );
       { Set return code }
        Allocate_Largest_Buffer2 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  TIF Decoder Type - Convert block 1 bit.

    This procedure puts a block into the image.  A block may
    be only one row in length or several rows.

***********************************************************)

    Procedure TIF_Decoder_Type.Convert_Block_1Bit( Var Data: Memory_Type; Length: Word_Type );
      Const
        Title = 'TIF_Decoder_Type.Convert_Block_1Bit';
      Var
        Row,
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting at', Information.Last_Drawn_Row );
       {$EndIf}
       { Set the indexer to first line }
        Indexer := 1;
       { For each row of the block... }
        For Row := 1 to Information.Rows_Per_Strip do
          Begin
           { Convert the line }
            Convert_1Bit_Row( Data[ Indexer ], Length, Information.Last_Drawn_Row );
           { Get ready for next block }
            Inc( Indexer, Length );
            Inc( Information.Last_Drawn_Row );
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished at', Information.Last_Drawn_Row );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  TIF Decoder Type - Convert block 1 byte.

    This procedure puts a block into the image.  A block may
    be only one row in length or several rows.

***********************************************************)

    Procedure TIF_Decoder_Type.Convert_Block_1Byte( Var Data: Memory_Type; Length: Word_Type );
      Const
        Title = 'TIF_Decoder_Type.Convert_Block_1Byte';
      Var
        Row,
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting at', Information.Last_Drawn_Row );
       {$EndIf}
       { Set the indexer to first line }
        Indexer := 1;
       { For each row of the block... }
        For Row := 1 to Information.Rows_Per_Strip do
          Begin
           { Do the line }
            Write_Row_Byte( Data[ Indexer ], Length, Information.Last_Drawn_Row );
           { Get ready for next line }
            Inc( Indexer, Length );
            Inc( Information.Last_Drawn_Row );
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished at', Information.Last_Drawn_Row );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Decode PackBits compression.

    This function decodes an image that uses the packbits
    compression scheme.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.Decode_PackBits_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_PackBits_Compression';
      Var
        My_Block: Byte_Array_Pointer;
        My_Block_Size,
        Row_Byte_Size: LongInt;
        Code_Block_Size: LongInt;
        My_Result: Integer_Type;
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Block := Nil;
        My_Result := 0;
        My_Block_Size := 0;
       { Check for single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Data is in multiple blocks' );
             {$EndIf}
             { Determine block size needed }
              Row_Byte_Size := ( Information.Image_Width * Information.Samples_Per_Pixel *
                                 Information.Bits_Per_Sample + 7 ) div 8;
              My_Block_Size := Row_Byte_Size * Information.Rows_Per_Strip;
             {$IfDef Trace}
              TWriteLnInt( Trace_FIle, Title + ': Row_Byte_Size is', Row_Byte_Size );
              TWriteLnInt( Trace_File, Title + ': My_Block_Size is', My_Block_Size );
             {$EndIf}
             { Allocate working memory }
              GetMem_Lock( My_Block, My_Block_Size );
              If My_Block = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                   {$EndIf}
                    Decode_PackBIts_Compression := Out_Of_Memory;
                    Exit;
                  End;
             { Do the read for the new blocks }
              Counter := 1;
              Repeat
               { Get the code block size }
                My_Result := Read_TIF_Block_Size( Infile, Counter, Code_Block_Size );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Code block size is', Code_Block_Size );
               {$EndIf}
               { Position to start of block }
                If My_Result = 0
                  then
                    My_Result := Position_TIF_Block( Infile, Counter );
               { Attempt the data decoding }
                If My_Result = 0
                  then
                    My_Result := Load_PackBits( Infile, My_Block^, My_Block_Size );
               { Put the data in the image }
                If My_Result = 0
                  then
                    Case Information.Bits_Per_Sample of
                      1:
                        Convert_Block_1Bit( My_Block^, Row_Byte_Size );
                      8:
                        Convert_Block_1Byte( My_Block^, Row_Byte_Size );
                      else
                        My_Result := Unsupported_Format;
                    End; {case}
               { Update the progress }
                Progress := ( Counter * $FFFF ) div Information.Image.Amount;
                Inc( Counter );
              Until ( My_Result <> 0 ) or ( Counter > Information.Image.Amount );
            End
          else
            Begin
              Case Information.Image.Amount of
                1:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' - Data is in a single block' );
                   {$EndIf}
{ Untested - No file samples to test with }
{$IfDef ErrorDialog}
Error_Dialog( Title + ' Entering Untested code!', 1 );
{$EndIf}
                   { Determine block size needed }
                    Row_Byte_Size := ( Information.Image_Width * Information.Samples_Per_Pixel *
                                       Information.Bits_Per_Sample + 7 ) div 8;
                    My_Block_Size := Row_Byte_Size;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_FIle, Title + ': Row_Byte_Size is', Row_Byte_Size );
                    TWriteLnInt( Trace_File, Title + ': My_Block_Size is', My_Block_Size );
                   {$EndIf}
                   { Allocate working memory }
                    GetMem_Lock( My_Block, My_Block_Size );
                    If My_Block = Nil
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ' exiting, Memory allocation error!' );
                         {$EndIf}
                          Decode_PackBits_Compression := Out_Of_Memory;
                          Exit;
                        End;
                   { Move to the start of the block }
                    My_Result := Position_TIF_Block( Infile, 1 );
                   { Read in image one line at a time }
                    Counter := 1;
                    Repeat
                     { Attempt the data decoding }
                      If My_Result = 0
                        then
                          My_Result := Load_PackBits( Infile, My_Block^, Row_Byte_Size );
                     { Put the data in the image }
                      If My_Result = 0
                        then
                          Case Information.Bits_Per_Sample of
                            1:
                              Begin
                                Convert_1Bit_Row( My_Block^, Row_Byte_Size, Information.Last_Drawn_Row );
                                Inc( Information.Last_Drawn_Row );
                              End;
                            8:
                              Begin
                                Write_Row_Byte( My_Block^, Row_Byte_Size, Information.Last_Drawn_Row );
                                Inc( Information.Last_Drawn_Row );
                              End;
                            else
                              My_Result := Unsupported_Format;
                          End; {case}
                     { Update the progress }
                      Progress := ( Counter * $FFFF ) div Information.Image_Height;
                     { Get ready for next line }
                      Inc( Counter );
                    Until ( My_Result <> 0 ) or ( Counter > Information.Image_Height );
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Information.Image.Amount is', Information.Image.Amount );
                    TWriteLnInt( Trace_File, Title + ': Information.Byte_Counts.Amount =',
                                 Information.Byte_Counts.Amount );
                   {$EndIf}
                    My_Result := Unsupported_Format;
                  End;
              End; {Case}
            End;
       { Dispose of any allocated memory }
        IF My_Block <> Nil
          then
            Begin
              FreeMem_Lock( My_Block, My_Block_Size );
              My_Block := Nil;
            End;
       { Set the return code }
        Decode_PackBits_Compression := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - PackBits compression.

    This function decodes an image that uses the packbits
    compression scheme.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.PackBits_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.PackBits_Compression';
      Var
        My_Image_Information: Pointer;
        My_Block_Size: LongInt;
        My_Result: Integer_Type;
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Block_Size := 0;
        My_Image_Information := Nil;
       { Determine the bit sample size }
        My_Result := Determine_Color_Map_Size;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid sample size' );
             {$EndIf}
              PackBits_Compression := Unsupported_Format;
              Exit;
            End;
       { Check for single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Data is in multiple blocks' );
             {$EndIf}
             { Determine the block size needed }
              My_Block_Size := ( Information.Image_Width * Information.Rows_Per_Strip ) * My_Color_Map_Size;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Block_Size is', My_Block_Size );
             {$EndIf}
             { Allocate the block }
              If My_Block_Size <= BlockAvail
                then
                  GetMem_Lock( My_Image_Information, My_Block_Size )
                else
                  My_Image_Information := Nil;
             { Check for good allocation }
              If My_Image_Information = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' - My_Image_Information allication error1' );
                   {$EndIf}
                    PackBits_Compression := Out_Of_Memory;
                    Exit;
                  End;
             { Start getting the blocks }
              Counter := 1;
              Repeat
               { Clear the block }
                FillChar( My_Image_Information^, My_Block_Size, #0 );
               { Get the block location }
                My_Result := Position_TIF_Block( Infile, Counter );
               { Attempt the data decoding }
                If My_Result = 0
                  then
                    My_Result := Load_PackBits( Infile, My_Image_Information^, My_Block_Size );
               { Put the block into the image }
                If My_Result = 0
                  then
                    My_Result := Map_TIF_Data( My_Image_Information, My_Block_Size, Red_Bits_Per_Sample,
                                               Blue_Bits_Per_Sample, Green_Bits_Per_Sample );
               { Update the progress }
                Progress := ( Counter * $FFFF ) div Information.Image.Amount;
                Inc( Counter );
              Until ( My_Result <> 0 ) or ( Counter > Information.Image.Amount );
            End
          else
            Case Information.Byte_Counts.Amount of
              0:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Data is in a single block' );
                 {$EndIf}
{ Unfinished, due to lack of test image samples }
My_Result := Unsupported_Format;
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' - Information.Image_Amount =', Information.Image.Amount );
                  TWriteLnInt( Trace_File, Title + ' - Information.Byte_Counts.Amount =',
                               Information.Byte_Counts.Amount );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End; {case}
       { Dispose of the memory block }
        If My_Image_Information <> Nil
          then
            Begin
              FreeMem_Lock( My_Image_Information, My_Block_Size );
              My_Image_Information := Nil;
            End;
       { Set the return code }
        PackBits_Compression := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Decode no compression.

    This function decodes an image that has no compression
    scheme.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function TIF_Decoder_Type.Decode_No_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_No_Compression';
      Var
        Color_Map,
        Translate_Buffer,
        My_Image_Information: Pointer;
        Color_Remap: ^Memory_Type absolute Color_Map;
        My_Block_Size,
        Translate_Size,
        Color_Map_Size: LongInt;
        My_Result: Integer_Type;
        Counter,
        Source_Offset,
        Destination_Offset: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        My_Block_Size := 0;
        Translate_Size := 0;
        Color_Map_Size := 0;
        Color_Map := Nil;
        Translate_Buffer := Nil;
        My_Image_Information := Nil;
       { Check for single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin { Tested }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Data is in multiple blocks' );
             {$EndIf}
              Counter := 1;
              Repeat
               { Get the block size }
                My_Result := Read_TIF_Block_Size( Infile, Counter, My_Block_Size );
               { Allocate memory and read in the data }
                If My_Result = 0
                  then
                    My_Result := Allocate_And_Read_TIF_Block( Infile, Counter, My_Block_Size, My_Image_Information );
               { Translate the data to the image using the palette }
                If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                  then
                    My_Result := Map_TIF_Data_Palette( My_Image_Information, My_Block_Size );
               { Dispose of the buffer }
                If My_Image_Information <> Nil
                  then
                    Begin
                      FreeMem_Lock( My_Image_Information, My_Block_Size );
                      My_Image_Information := Nil;
                      My_Block_Size := 0;
                    End;
               { Update progress }
                Progress := ( Counter * $FFFF ) div Information.Image.Amount;
               { Get ready for next block }
                Inc( Counter );
              Until ( My_Result <> 0 ) or ( Counter > Information.Image.Amount );
            End
          else
            Case Information.Image.Amount of
              1:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Data is in a single block' );
                 {$EndIf}
                 { Attempt to get the largest block possible }
                  My_Result := Allocate_Largest_Buffer( Color_Map, Color_Map_Size );
                 { Move file to the image offset }
                  If My_Result = 0
                    then
                      My_Result := File_Seek( Infile, Information.Image.Offset );
                 { Read the data }
                  If ( My_Result = 0 ) and ( Color_Map <> Nil )
                    then
                      My_Result := File_Read( Infile, Color_Map^, Color_Map_Size );
                 { Allocate a translation buffer }
                  If My_Result = 0
                    then
                      Begin
                       { Determine block size }
                        Translate_Size := Information.Image_Width + 10;
                       { Attempt block allocation }
                        If Translate_Size <= BlockAvail
                          then
                            GetMem_Lock( Translate_Buffer, Translate_Size )
                          else
                            Translate_Buffer := Nil;
                       { Check for allocation }
                        If Translate_Buffer = Nil
                          then
                            My_Result := Out_Of_Memory;
                      End;
                 { Translate the data to the image }
                  If ( My_Result = 0 ) and ( Color_Map <> Nil ) and ( Translate_Buffer <> Nil )
                    then
                      Case Information.Bits_Per_Sample of
                        1:
                          Begin { Untested }
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' - Single bit per sample' );
                           {$EndIf}
{ Untested - No file samples to test with }
{$IfDef ErrorDialog}
Error_Dialog( Title + ' Entering Untested code!', 1 );
{$EndIf}
                            Source_Offset := 1;
                            Destination_Offset := 1;
                            Repeat
                              Decompress_1_Bits( Color_ReMap^[ Source_Offset ], Translate_Buffer^,
                                                 Information.Image_Width shr 3 );
                              Write_Row_Byte( Translate_Buffer^, Information.Image_Width, Destination_Offset );
                              Inc( Source_Offset, Information.Image_Width shr 3 );
                              Inc( Destination_Offset );
                              Update_Progress( Progress, 1 );
                              Inc( Information.Last_Drawn_Row );
                            Until Information.Last_Drawn_Row >= Information.Image_Height;
                          End;
                        8:
                          Begin { Tested }
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' - Single byte per sample' );
                           {$EndIf}
                            Source_Offset := 1;
                            Destination_Offset := 1;
                            Repeat
                              Write_Row_Byte( Color_Remap^[ Source_Offset ], Information.Image_Width, Destination_Offset );
                              Inc( Source_Offset, Information.Image_Width );
                              Inc( Destination_Offset );
                              Update_Progress( Progress, 1 );
                              Inc( Information.Last_Drawn_Row );
                            Until Information.Last_Drawn_Row >= Information.Image_Height;
                          End;
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' - Palette_Type = 1, Compression = None, Bits_Per_Sample = ',
                                         Information.Bits_Per_Sample );
                           {$EndIf}
                            My_Result := Unsupported_Format;
                          End;
                      End; {case}
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Palette_Type = 1, Compression = None' );
                  TWriteLnInt( Trace_File, Title + ' - Information.Image_Amount =', Information.Image.Amount );
                  TWriteLnInt( Trace_File, Title + ' - Information.Byte_Counts.Amount =',
                               Information.Byte_Counts.Amount );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End; {case}
       { Dispose of the translation buffer }
        If Translate_Buffer <> Nil
          then
            Begin
              FreeMem_Lock( Translate_Buffer, Translate_Size );
              Translate_Buffer := Nil;
              Translate_Size := 0;
            End;
       { Dispose of the color map }
        If Color_Map <> Nil
          then
            Begin
              FreeMem_Lock( Color_Map, Color_Map_Size );
              Color_Map := Nil;
            End;
       { Set return code }
        Decode_No_Compression := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - No compression.

    This function decodes an image that has no
    compression scheme.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function TIF_Decoder_Type.No_Compression( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.No_Compression';
      Var
        My_Image_Information: Pointer;
        My_Block_Size: LongInt;
        My_Result: Integer_Type;
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        My_Block_Size := 0;
        My_Image_Information := Nil;
       { Check to see if single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Data is in multiple blocks' );
             {$EndIf}
              Counter := 1;
              Repeat
               { Get the block size }
                My_Result := Read_TIF_Block_Size( Infile, Counter, My_Block_Size );
               { Allocate and read in the data }
                If My_Result = 0
                  then
                    My_Result := Allocate_And_Read_TIF_Block( Infile, Counter, My_Block_Size, My_Image_Information );
               { Put the data in the image }
                If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                  then
                    My_Result := Map_TIF_Data( My_Image_Information, My_Block_Size, Red_Bits_Per_Sample,
                                               Blue_Bits_Per_Sample, Green_Bits_Per_Sample );
               { Dispose of the block }
                If My_Image_Information <> Nil
                  then
                    Begin
                      FreeMem_Lock( My_Image_Information, My_Block_Size );
                      My_Image_Information := Nil;
                      My_Block_Size := 0;
                    End;
               { Update the progress }
                Progress := ( Counter * $FFFF ) div Information.Image.Amount;
                Inc( Counter );
              Until ( My_Result <> 0 ) or ( Counter > Information.Image.Amount );
            End
          else
            Case Information.Byte_Counts.Amount of
              0:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Data is in a single block' );
                 {$EndIf}
                 { Determine the size of the bit sample }
                  My_Result := Determine_Color_Map_Size;
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, invalid sample size!' );
                       {$EndIf}
                        No_Compression := Unsupported_Format;
                        Exit;
                      End;
                 { Get the largest buffer block possible }
                  My_Result := Allocate_Largest_Buffer2( My_Image_Information, My_Block_Size );
                 { Seek the block location }
                  If My_Result = 0
                    then
                      My_Result := File_Seek( Infile, Information.Image.Offset );
                 { Read in the block data }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      My_Result := File_Read( Infile, My_Image_Information^, My_Block_Size );
                 { Map the data to the image }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      My_Result := Map_TIF_Data( My_Image_Information, My_Block_Size, Red_Bits_Per_Sample,
                                                 Blue_Bits_Per_Sample, Green_Bits_Per_Sample );
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Palette_Type = 2, Compression = None' );
                  TWriteLnInt( Trace_File, Title + ' - Information.Image_Amount =', Information.Image.Amount );
                  TWriteLnInt( Trace_File, Title + ' - Information.Byte_Counts.Amount =', Information.Byte_Counts.Amount );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End;  {case}
       { Dispose of the block }
        If My_Image_Information <> Nil
          then
            Begin
              FreeMem_Lock( My_Image_Information, My_Block_Size );
              My_Image_Information := Nil;
              My_Block_Size := 0;
            End;
       { Set the return code }
        No_Compression := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - LZW decompression.

    This method decodes the image with LZW compression.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.LZW_Decompression( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.LZW_Decompression';
      Var
        My_Image_Information: Pointer;
        My_Block_Size: LongInt;
        Counter: Word_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        My_Block_Size := 0;
        My_Image_Information := Nil;
       { Determine if single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Data is in multiple blocks' );
             {$EndIf}
             { Determine the size of the buffer needed }
              My_Block_Size := ( Information.Image_Width * Information.Rows_Per_Strip );
             { Allocate block of the specified size }
              If My_Block_Size <= BlockAvail
                then
                  GetMem_Lock( My_Image_Information, My_Block_Size );
             { Check for good allocation }
              If My_Image_Information = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Buffer allocation error' );
                   {$EndIf}
                    LZW_Decompression := Out_Of_Memory;
                    Exit;
                  End;
             { Repeat this loop until the blocks are all processed }
              Counter := 1;
              Repeat
               { Clear the block }
                FillChar( My_Image_Information^, My_Block_Size, #0 );
               { Seek the beginning of the data block }
                My_Result := Position_TIF_Block( Infile, Counter );
               { Decode the block into the buffer }
                If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                  then
                    My_Result := Decode_TIF_LZW( Infile, My_Image_Information^, My_Block_Size );
               { Copy the buffer data into the image }
                If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                  then
                    My_Result := Map_TIF_Data_Palette( My_Image_Information, My_Block_Size );
               { Update the progress indicator }
                Progress := ( Counter * $FFFF ) div Information.Image.Amount;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': - finished decode for block ', Counter );
               {$EndIf}
                Inc( Counter );
              Until ( My_Result <> 0 ) or ( Counter > Information.Image.Amount );
            End
          else
            Case Information.Image.Amount of
              1:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Data is in a  single block' );
                 {$EndIf}
                 { Allocate largest possible memory block }
                  My_Result := Allocate_Largest_Buffer( My_Image_Information, My_Block_Size );
                 { Check results }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      Begin
                       { Initialize memory block }
                        FillChar( My_Image_Information^, My_Block_Size, #0 );
                       { Load the data }
                        My_Result := File_Seek( Infile, Information.Image.Offset );
                      End;
                 { Decode the data }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      Begin
                        Progress := $1000;
                        My_Result := Decode_TIF_LZW( Infile, My_Image_Information^, My_Block_Size );
                        Progress := $7000;
                      End;
                 { Translate the data to the palette colors }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      Begin
                        My_Result := Map_TIF_Data_Palette( My_Image_Information, My_Block_Size );
                        Progress := $A000;
                      End;
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Palette_Type = 1, Compression = LZW' );
                  TWriteLnInt( Trace_File, Title + ' - Information.Image.Amount =', Information.Image.Amount );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End; {case}
       { Dispose of the block }
        If My_Image_Information <> Nil
          then
            Begin
              FreeMem_Lock( My_Image_Information, My_Block_Size );
              My_Image_Information := Nil;
            End;
       { Sett eht return code }
        LZW_Decompression := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - LZW decompression 2.

    This method decodes the image with LZW compression.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.LZW_Decompression2( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.LZW_Decompression2';
      Var
        My_Image_Information: Pointer;
        My_Block_Size: LongInt;
        My_Result: Integer_Type;
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Block_Size := 0;
        My_Image_Information := Nil;
       { Determine the bit sample size }
        My_Result := Determine_Color_Map_Size;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid sample size' );
             {$EndIf}
              LZW_Decompression2 := Unsupported_Format;
              Exit;
            End;
       { Check for single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Data is in multiple blocks' );
             {$EndIf}
             { Determine the block size needed }
              My_Block_Size := ( Information.Image_Width * Information.Rows_Per_Strip ) * My_Color_Map_Size;
             { Allocate the block }
              If My_Block_Size <= BlockAvail
                then
                  GetMem_Lock( My_Image_Information, My_Block_Size )
                else
                  My_Image_Information := Nil;
             { Check for good allocation }
              If My_Image_Information = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' - My_Image_Information allication error1' );
                   {$EndIf}
                    LZW_Decompression2 := Out_Of_Memory;
                    Exit;
                  End;
             { Start getting the blocks }
              Counter := 1;
              Repeat
               { Clear the block }
                FillChar( My_Image_Information^, My_Block_Size, #0 );
               { Get the block location }
                My_Result := Position_TIF_Block( Infile, Counter );
               { Decode the block }
                If My_Result = 0
                  then
                    My_Result := Decode_TIF_LZW( Infile, My_Image_Information^, My_Block_Size );
               { Put the block into the image }
                If My_Result = 0
                  then
                    My_Result := Map_TIF_Data( My_Image_Information, My_Block_Size, Red_Bits_Per_Sample,
                                               Blue_Bits_Per_Sample, Green_Bits_Per_Sample );
               { Update the progress }
                Progress := ( Counter * $FFFF ) div Information.Image.Amount;
                Inc( Counter );
              Until ( My_Result <> 0 ) or ( Counter > Information.Image.Amount );
            End
          else
            Case Information.Byte_Counts.Amount of
              0:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Data is in a single block' );
                 {$EndIf}
                 { Attempt to allocate the largest block possible }
                  My_Result := Allocate_Largest_Buffer2( My_Image_Information, My_Block_Size );
                 { Check the results }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      Begin
                       { Clear the buffer }
                        FillChar( My_Image_Information^, My_Block_Size, #0 );
                       { Move to start of data block }
                        My_Result := File_Seek( Infile, Information.Image.Offset );
                      End;
                 { Read and decode the data }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      My_Result := Decode_TIF_LZW( Infile, My_Image_Information^, My_Block_Size );
                 { Put the data in the image }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      My_Result := Map_TIF_Data( My_Image_Information, My_Block_Size, Red_Bits_Per_Sample,
                                                 Blue_Bits_Per_Sample, Green_Bits_Per_Sample );
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Palette_Type = 2, Compression = LZW' );
                  TWriteLnInt( Trace_File, Title + ' - Information.Image_Amount =', Information.Image.Amount );
                  TWriteLnInt( Trace_File, Title + ' - Information.Byte_Counts.Amount =',
                               Information.Byte_Counts.Amount );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End; {case}
       { Dispose of the memory block }
        If My_Image_Information <> Nil
          then
            Begin
              FreeMem_Lock( My_Image_Information, My_Block_Size );
              My_Image_Information := Nil;
            End;
       { Set the return code }
        LZW_Decompression2 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  TIF Decoder Type - Do LZW.

    This method decodes the image with
    the LZW compression scheme.  It
    returns zero if successful,
    otherwise an error code.

***************************************)

    Function TIF_Decoder_Type.Do_LZW( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Do_LZW';
      Var
        My_Image_Information: Pointer;
        Indexer,
        My_Result,
        My_Block_Size: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Intialize variables }
        My_Result := 0;
        My_Block_Size := 0;
        My_Image_Information := Nil;
       { Determine size of bit samples }
        Case Information.Bits_Per_Sample of
          1 .. 8:
            My_Color_Map_Size := 1;
          9 .. 16:
            My_Color_Map_Size := 2;
          17 .. 32:
            My_Color_Map_Size := 4;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Bits per sample is unsupported', Information.Bits_Per_Sample );
             {$EndIf}
              Do_LZW := Unsupported_Format;
              Exit;
            End;
        End; {case}
       { Determine if single or multiple blocks }
        If Information.Image.Amount = Information.Byte_Counts.Amount
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Data is in multiple blocks' );
             {$EndIf}
             { Calculate the block size }
              My_Block_Size := ( Information.Image_Width * Information.Rows_Per_Strip ) *
                               My_Color_Map_Size;
             { Attempt to allocate the block }
              If My_Block_Size <= BlockAvail
                then
                  GetMem_Lock( My_Image_Information, My_Block_Size )
                else
                  My_Image_Information := Nil;
             { Check for good allocation }
              If My_Image_Information = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, My_Image_Information allocation error!' );
                   {$EndIf}
                    Do_LZW := Out_Of_Memory;
                    Exit;
                  End;
             { loop for each block }
              Indexer := 1;
              Repeat
                If My_Result = 0
                  then
                    Begin
                     { Clear the block }
                      FillChar( My_Image_Information^, My_Block_Size, #0 );
                     { Seek the block data in the file }
                      My_Result := Position_TIF_Block( Infile, Indexer );
                    End;
               { Decode the data to the buffer }
                If My_Result = 0
                  then
                    My_Result := Decode_TIF_LZW( Infile, My_Image_Information^, My_Block_Size );
               { Put the data in the image }
                If My_Result = 0
                  then
                    My_Result := Map_TIF_Data_Palette( My_Image_Information, My_Block_Size );
               { Update the progress }
                Progress := ( Indexer * $FFFF ) div Information.Image.Amount;
               { Get ready for next block }
                Inc( Indexer );
              Until ( My_Result <> 0 ) or ( Indexer > Information.Image.Amount );
            End
          else
            Case Information.Image.Amount of
              1:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Data is in a single block' );
                 {$EndIf}
                 { Allocate largest possible buffer }
                  My_Result := Allocate_Largest_Buffer2( My_Image_Information, My_Block_Size );
                 { Clear the block }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      FillChar( My_Image_Information^, My_Block_Size, #0 );
                 { Seek location of image data in the block }
                  If My_Result = 0
                    then
                      My_Result := File_Seek( Infile, Information.Image.Offset );
                 { Decode the data to the buffer }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      My_Result := Decode_TIF_LZW( Infile, My_Image_Information^, My_Block_Size );
                 { Convert the colors and put in image }
                  If ( My_Result = 0 ) and ( My_Image_Information <> Nil )
                    then
                      My_Result := Map_TIF_Data_Palette( My_Image_Information, My_Block_Size );
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Palette_Type = 3, Compression = LZW' );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End; {case}
       { Dispose of the block }
        If My_Image_Information <> Nil
          then
            Begin
              FreeMem_Lock( My_Image_Information, My_Block_Size );
              My_Image_Information := Nil;
              My_Block_Size := 0;
            End;
        Do_LZW := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Allocate and read color maps.

    This method decodes allocate memory for and reads in the
    color maps.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function TIF_Decoder_Type.Allocate_And_Read_Color_Maps( Var Infile: File; Var Red_Color_Map, Blue_Color_Map,
                                                            Green_Color_Map: Pointer ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Allocate_And_Read_Color_Maps';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If Information.Samples_Per_Pixel = 1
          then
            Begin
             { Calculate color samples }
              Color_Map_Elements := 1 shl Information.Bits_Per_Sample;
              My_Color_Map_Size := Color_Map_Elements * Information.Color_Map.Sample_Size;
             { Attempt to allocate Red color map }
              If My_Color_Map_Size <= BlockAvail
                then
                  GetMem_Lock( Red_Color_Map, My_Color_Map_Size )
                else
                  Red_Color_Map := Nil;
             { Check allocation }
              If Red_Color_Map = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Red_Color_Map allication error' );
                   {$EndIf}
                    Allocate_And_Read_Color_Maps := Out_Of_Memory;
                    Exit;
                  End;
             { Attempt to allocate Blue color map }
              If My_Color_Map_Size <= BlockAvail
                then
                  GetMem_Lock( Blue_Color_Map, My_Color_Map_Size )
                else
                  Blue_Color_Map := Nil;
             { Check allocation }
              If Blue_Color_Map = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Blue_Color_Map allication error' );
                   {$EndIf}
                    Allocate_And_Read_Color_Maps := Out_Of_Memory;
                    Exit;
                  End;
             { Attempt to allocate Green color map }
              If My_Color_Map_Size <= BlockAvail
                then
                  GetMem_Lock( Green_Color_Map, My_Color_Map_Size )
                else
                  Green_Color_Map := Nil;
             { Check allocation }
              If Green_Color_Map = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Green_Color_Map allication error' );
                   {$EndIf}
                    Allocate_And_Read_Color_Maps := Out_Of_Memory;
                    Exit;
                  End;
            End
          else
            My_Result := Unsupported_Format;
       { Move the file to the color map }
        If My_Result = 0
          then
            My_Result := File_Seek( Infile, Information.Color_Map.Offset );
       { Read in red color map }
        If ( My_Result = 0 ) and ( Red_Color_Map <> Nil )
          then
            My_Result := File_Read( Infile, Red_Color_Map^, My_Color_Map_Size );
       { Read in green color map }
        If ( My_Result = 0 ) and ( Green_Color_Map <> Nil )
          then
            My_Result := File_Read( Infile, Green_Color_Map^, My_Color_Map_Size );
       { Read in Blue color map }
        If ( My_Result = 0 ) and ( Blue_Color_Map <> Nil )
          then
            My_Result := File_Read( Infile, Blue_Color_Map^, My_Color_Map_Size );
       { Set the return code }
        Allocate_And_Read_Color_Maps := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Determine color map size.

    This method calculates the needed size of the color map.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.Determine_Color_Map_Size: Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Determine_Color_Map_Size';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize size }
        My_Color_Map_Size := 0;
       { Set default return code }
        Determine_Color_Map_Size := Unsupported_Format;
       { Check the red }
        Case Red_Bits_Per_Sample of
          1 .. 8:
            Inc( My_Color_Map_Size, 1 );
          9 .. 16:
            Inc( My_Color_Map_Size, 2 );
          17 .. 32:
            Inc( My_Color_Map_Size, 4 );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid red sample size' );
             {$EndIf}
              Exit;
            End;
        End; {case}
       { Check the blue }
        Case Blue_Bits_Per_Sample of
          1 .. 8:
            Inc( My_Color_Map_Size, 1 );
          9 .. 16:
            Inc( My_Color_Map_Size, 2 );
          17 .. 32:
            Inc( My_Color_Map_Size, 4 );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid blue sample size' );
             {$EndIf}
              Exit;
            End;
        End; {case}
       { Check the green }
        Case Green_Bits_Per_Sample of
          1 .. 8:
            Inc( My_Color_Map_Size, 1 );
          9 .. 16:
            Inc( My_Color_Map_Size, 2 );
          17 .. 32:
            Inc( My_Color_Map_Size, 4 );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid green sample size' );
             {$EndIf}
              Exit;
            End;
        End; {case}
       { Set function result }
        Determine_Color_Map_Size := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Get curves.

    This function attempts to read in the TIF
    curve information into the structure.  At the
    current time, I haven't any idea what to do
    with it.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function TIF_Decoder_Type.Get_Curves( Var Infile: File; Var Red_Curve, Blue_Curve, Green_Curve: Pointer ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Get_Curves';
      Var
        Red_Curve_Remap: ^Remap16_Type absolute Red_Curve;
        Blue_Curve_Remap: ^Remap16_Type absolute Blue_Curve;
        Green_Curve_Remap: ^Remap16_Type absolute Green_Curve;
        Indexer,
        Values_Per_Sample: LongInt;
        Read_Size,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize values }
        My_Result := Out_Of_Memory;
        Values_Per_Sample := 1 shl Information.Bits_Per_Sample;
        Curve_Size := Values_Per_Sample * SizeOf( Word );
       { Attempt to allocate memory for curves }
        If Curve_Size <= BlockAvail
          then
            GetMem_Lock( Red_Curve, Curve_Size )
          else
            Red_Curve := Nil;
        If Curve_Size <= BlockAvail
          then
            GetMem_Lock( Blue_Curve, Curve_Size )
          else
            Blue_Curve := Nil;
        If Curve_Size <= BlockAvail
          then
            GetMem_Lock( Green_Curve, Curve_Size )
          else
            Blue_Curve := Nil;
       { If no problem, read in the curves }
        If ( Red_Curve <> Nil ) and ( Blue_Curve <> Nil ) and ( Green_Curve <> Nil )
          then
            If Information.Color_Response.Amount = 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Using default curves' );
                 {$EndIf}
                  Red_Curve_Remap^[ 0 ] := 0;
                 {$R-} { Disable range checking for a moment }
                  For Indexer := 1 to Pred( Values_Per_Sample ) do
                    Red_Curve_Remap^[ Indexer ] := Trunc( ( Power( Indexer / Pred( Values_Per_Sample ), 2.2 ) *
                                                          65535 ) + 0.5 );
                 {$R+} { Renable range checking }
                  Move( Red_Curve_Remap^, Blue_Curve_Remap^, Curve_Size );
                  Move( Red_Curve_Remap^, Green_Curve_Remap^, Curve_Size );
                  My_Result := 0;
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Reading file curves' );
                 {$EndIf}
                  My_Result := File_Seek( Infile, Information.Color_Response.Offset );
                  If My_Result = 0
                    then
                      Begin
                        Read_Size := Information.Color_Response.Amount * Information.Color_Response.Sample_Size;
                        If Read_Size > Curve_Size
                          then
                            Read_Size := Curve_Size;
                        My_Result := File_Read( Infile, Red_Curve^, Read_Size );
                        If My_Result = 0
                          then
                            My_Result := File_Read( Infile, Green_Curve^, Read_Size );
                        If My_Result = 0
                          then
                            My_Result := File_Read( Infile, Blue_Curve^, Read_Size );
                      End;
                End;
       { Set the return code }
        Get_Curves := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Read TIF block size.

    This function attempts to read in the block size of the
    specified block number. It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.Read_TIF_Block_Size( Var Infile: File; Which: Word_Type; Var Data: LongInt ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Read_TIF_Block_Size';
      Var
        My_Result: Integer_Type;
        Counter: Word_Type;
        Short_Word: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Seek the tag location }
        My_Result := File_Seek( Infile, Information.Byte_Counts.Offset );
       { If okay, then read in the data }
        If ( My_Result = 0 ) and ( Information.Byte_Counts.Amount > 1 )
          then
            Begin
              Data := 0;
              Counter := 1;
              Repeat
                My_Result := File_Read( Infile, Data, Information.Byte_Counts.Sample_Size );
                Inc( Counter );
              Until ( Counter > Which ) or ( My_Result <> 0 );
            End
          else
            Data := Information.Byte_Counts.Offset;
       { If okay then adjust the data if necessary }
        If My_Result = 0
          then
            Case Information.Byte_Counts.Sample_Size of
              2:
                Begin
                  Short_Word := Word( Data );
                  SwapWord( Short_Word, Switch );
                  Data := Short_Word;
                End;
              4:
                SwapLongWord( Data, Switch );
            End; {case}
       { Set the return code }
        Read_TIF_Block_Size := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Allocate and Read TIF block.

    This function attempts to locate, position and read in
    the TIF block.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function TIF_Decoder_Type.Allocate_And_Read_TIF_Block( Var Infile: File; Which, Block_Size: LongInt;
                                                           Var New_Pointer: Pointer ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Allocate_And_Read_TIF_Block';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If New_Pointer = Nil
          then
            My_Result := Position_TIF_Block( Infile, Which )
          else
            My_Result := Invalid_Pointer;
        If My_Result = 0
          then
            Begin
             { Attempt to allocate memory }
              If Block_Size <= BlockAvail
                then
                  GetMem_Lock( New_Pointer, Block_Size )
                else
                  New_Pointer := Nil;
             { Check allocation }
              If New_Pointer = Nil
                then
                  My_Result := Out_Of_Memory;
            End;
       { Read in the block }
        If My_Result = 0
          then
            My_Result := File_Read( Infile, New_Pointer^, Block_Size );
       { Set the return code }
        Allocate_And_Read_TIF_Block := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Position TIF Block.

    This function attempts to position the current
    file at the given TIF block position.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function TIF_Decoder_Type.Position_TIF_Block( Var Infile: File; Where: LongInt ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Tye.Position_TIF_Block';
      Var
        Location: LongInt;
        My_Result: Integer_Type;
        Counter: Word_Type;
        Short_Word: Word;
        Short_Byte: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Seek location }
        My_Result := File_Seek( Infile, Information.Image.Offset );
        If ( My_Result = 0 ) and ( Information.Image.Amount > 1 )
          then
            Begin
             { Read in the data }
              Location := 0;
              Counter := 1;
              Repeat
                My_Result := File_Read( Infile, Location, Information.Image.Sample_Size );
                Inc( Counter );
              Until ( Counter > Where ) or ( My_Result <> 0 );
            End
          else
            Location := Information.Image.Offset;
       { Convert data if needed }
        If My_Result = 0
          then
            Case Information.Image.Sample_Size of
              1:
                Begin
                  Short_Byte := Byte( Location );
                  Location := Short_Byte;
                End;
              2:
                Begin
                  Short_Word := Word( Location );
                  SwapWord( Short_Word, Switch );
                  Location := Short_Word;
                End;
              4:
                SwapLongWord( Location, Switch );
              else
                My_Result := Unsupported_Format;
            End; {case}
       { Reposition the file }
        If My_Result = 0
          then
            My_Result := File_Seek( Infile, Location );
       { Set the return code }
        Position_TIF_Block := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Read TIF IFD's.

    This section reads in the TIF image file
    directories.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function TIF_Decoder_Type.Read_TIF_IFDs( Var Infile: File ): Integer_Type;
      Const
        Title = 'TIF_Decode_Type.Read_TIF_IFDs';
      Var
        NextOffset: LongInt;
        My_Result: Integer_Type;
        IFD_Number,
        Word_Value: Word;
        Directory_Entry: Directory_Entry_Type;
        Data_Size,
        Byte_Value: Byte;
        Continue: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Setup default values }
        Data_Size := 0;
        FillChar( Information, SizeOf( Information ), #0 );
        With Information do
          Begin
            Bits_Per_Sample := 1;
            Compression := 1;
            Last_Drawn_Row := 1;
            Gray_Response_Unit := 2;
            New_Subfile_Type := 0;
            Planar_Configuration := 1;
            Predictor := 1;
            Rows_Per_Strip := 2147483647;
            Samples_Per_Pixel := 1;
            Orientation := 1;
            Color_Response.Amount := 0;
          End;
       { Start the loop }
        Repeat
          Continue := True;
          My_Result := File_Read( Infile, IFD_Number, SizeOf( IFD_Number ) );
          If My_Result = 0
            then
              Begin
                SwapWord( IFD_Number, Switch );
                Continue := ( IFD_Number > 0 ) and ( IFD_Number < 100 );
                If not Continue
                  then
                    NextOffset := 0;
              End;
          If ( My_Result = 0 ) and Continue
            then
              Begin
               { continue reading until finished }
                While ( My_Result = 0 ) and ( IFD_Number > 0 ) do
                  Begin
                   { Read the entry }
                    My_Result := File_Read( Infile, Directory_Entry, SizeOf( Directory_Entry ) );
                    If My_Result = 0
                      then
                        With Directory_Entry do
                          Begin
                           { Swap if needed }
                            SwapWord( Tag, Switch );
                            SwapWord( Data_Type, Switch );
                            SwapLongWord( Length, Switch );
                           { Determine size }
                            Case Data_Type of
                              1, 2:
                                Data_Size := 1;
                              3:
                                Data_Size := 2;
                              4, 5:
                                Data_Size := 4;
                            End; {case}
                           { Convert the data }
                            Case Data_Size of
                              1:
                                Begin
                                  Case Length of
                                    1:
                                      Begin
                                        Byte_Value := Byte( Value );
                                        Value := Byte_Value;
                                      End;
                                    2, 3, 4:
                                      Value := Value;
                                    else
                                      SwapLongWord( Value, Switch );
                                  End; {case}
                                End;
                              2:
                                Begin
                                  Case Length of
                                    1:
                                      Begin
                                        Word_Value := Word( Value );
                                        SwapWord( Word_Value, Switch );
                                        Value := Word_Value;
                                      End;
                                    2:
                                      My_Result := Out_Of_Range;
                                    else
                                      SwapLongWord( Value, Switch );
                                  End; {case}
                                End;
                              4:
                                Begin
                                  SwapLongWord( Value, Switch );
                                End;
                              else
                                My_Result := Unsupported_Format;
                            End; {case}
                           { Determine the tag }
                            Case Tag of
                              SubFile_Type:
                                Information.New_Subfile_Type := Value;
                              Image_Width:
                                Information.Image_Width := Value;
                              Image_Length:
                                Information.Image_Height := Value;
                              Bits_Per_Sample:
                                Begin
                                  Information.Bits_Per_Sample := Word( Value );
                                  Information.Bits_Per_Sample_Amount := Word( Length );
                                  Information.Bits_Per_Sample_Size := Data_Size;
                                End;
                              Strip_Offset:
                                Begin
                                  Information.Image.Offset := Value;
                                  Information.Image.Amount := Length;
                                  Information.Image.Sample_Size := Byte( Data_Size );
                                End;
                              Compression:
                                Information.Compression := Word( Value );
                              Color_Map:
                                Begin
                                  Information.Color_Map.Sample_Size := Byte( Data_Size );
                                  Information.Color_Map.Amount := Length;
                                  Information.Color_Map.Offset := Value;
                                End;
                              Photometric_Interpretation:
                                Information.Palette_Type := Word( Value );
                              Orientation:
                                Information.Orientation := Word( Value );
                              Samples_Per_Pixel:
                                Information.Samples_Per_Pixel := Word( Value );
                              Rows_Per_Strip:
                                Information.Rows_Per_Strip := Value;
                              Strip_Byte_Count:
                                Begin
                                  Information.Byte_Counts.Sample_Size := Byte( Data_Size );
                                  Information.Byte_Counts.Amount := Length;
                                  Information.Byte_Counts.Offset := Value;
                                End;
                              Planar_Configuation:
                                Information.Planar_Configuration := Word( Value );
                              Gray_Response_Unit:
                                Information.Gray_Response_Unit := Word( Value );
                              Predictor:
                                Information.Predictor := Word( Value );
                              Color_Response_Curves:
                                Begin
                                  Information.Color_Response.Sample_Size := Byte( Data_Size );
                                  Information.Color_Response.Amount := Length;
                                  Information.Color_Response.Offset := Value;
                                End;
                              Make,
                              Model,
                              Artist,
                              Software,
                              Page_Name,
                              Date_Time,
                              X_Position,
                              Y_Position,
                              Cell_Width,
                              Fill_Order,
                              White_Point,
                              Page_Number,
                              Cell_Length,
                              X_Resolution,
                              Y_Resolution,
                              Free_Offsets,
                              ThreshHolding,
                              Host_Computer,
                              Document_Name,
                              Group3_Options,
                              Group4_Options,
                              NewSubFile_Type,
                              Resolution_Unit,
                              Free_Byte_Count,
                              Max_Sample_Value,
                              Min_Sample_Value,
                              Image_Description,
                              Gray_Response_Curve,
                              Primary_Chromaticities:
                                Begin
                                  My_Result := 0;
                                End;
                              else
                                Begin
                                 {$IfDef Trace}
                                  TWriteLn( Trace_File, Title + ': Internal error' );
                                 {$EndIf}
                                End;
                            End; {case}
                          End;
                    Dec( IFD_Number )
                  End;
               { Check the next offset }
                If My_Result = 0
                  then
                    My_Result := File_Read( Infile, NextOffset, SizeOf( NextOffset ) );
                SwapLongWord( NextOffset, Switch );
                If ( My_Result = 0 ) and ( NextOffset <> 0 )
                  then
                    My_Result := File_Seek( Infile, NextOffset );
              End;
        Until ( My_Result <> 0 ) or ( NextOffset = 0 );
       { Set the return code }
        Read_TIF_IFDs := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Map TIF data.

    This function must be overriden as it
    currently does nothing.

*************************************************)

    Function TIF_Decoder_Type.Map_TIF_Data( Data: Pointer; Block_Size, Red, Blue, Green: LongInt ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Decoder_Type.Map_TIF_Data called' );
       {$EndIf}
        Map_TIF_Data := Invalid_Function;
      End;

(***********************************************************

  Function:  TIF Decoder Type - Map TIF data palette.

    This function must be overriden as it currently does
    nothing.

***********************************************************)

    Function TIF_Decoder_Type.Map_TIF_Data_Palette( Data: Pointer; Block_Size: Word_Type ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Decoder_Type.Map_TIF_Data_Palette called' );
       {$EndIf}
        Map_TIF_Data_Palette := Invalid_Function;
      End;

(***********************************************************

  Procedure:  TIF Decoder Type - Convert TIF 1 byte Colormap.

    This function must be overriden as it currently does
    nothing.

***********************************************************)

    Procedure TIF_Decoder_Type.Convert_TIF_1Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Decoder_Type.Convert_TIF_1Byte_ColorMap called' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  TIF Decoder Type - Convert TIF 2 byte Colormap.

    This function must be overriden as it currently does
    nothing.

***********************************************************)

    Procedure TIF_Decoder_Type.Convert_TIF_2Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Decoder_Type.Convert_TIF_2Byte_ColorMap called' );
       {$EndIf}
      End;

(*************************************************

  Function:  TIF Decoder Type - Setup Palette type0.

    This function must be overriden as it
    currently does nothing.

*************************************************)

    Function TIF_Decoder_Type.Setup_Palette_Type0: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Decoder_Type.Setup_Palette_Type0 called' );
       {$EndIf}
        SetUp_Palette_Type0 := Invalid_Function;
      End;

(*************************************************

  Function:  TIF Decoder Type - Setup Palette type1.

    This function must be overriden as it
    currently does nothing.

*************************************************)

    Function TIF_Decoder_Type.Setup_Palette_Type1: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Decoder_Type.Setup_Palette_Type1 called' );
       {$EndIf}
        SetUp_Palette_Type1 := Invalid_Function;
      End;

(***********************************************************

  Function:  TIF Decoder Type - Decode palette type N.

    This function decodes an image of palette type N.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.Decode_Palette_TypeN( Var Infile: File; Do_Palette: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_Palette_TypeN';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Check if single or multiple blocks }
        If ( Information.Samples_Per_Pixel = 1 ) and ( Information.Color_Map.Amount = 0 )
          then
            Begin
             { Set up the color palette }
              Case Do_Palette of
                0:
                  My_Result := Setup_Palette_Type0;
                1:
                  My_Result := Setup_Palette_Type1;
                else
                  My_Result := Invalid_Parameter;
              End; {case}
             { Decode depending on the compression scheme }
              If My_Result = 0
                then
                  Case Information.Compression of
                    None:
                      My_Result := Decode_No_Compression( Infile, Progress );
                    LZW:
                      My_Result := LZW_Decompression( Infile, Progress );
                    PackBits:
                      My_Result := Decode_PackBits_Compression( Infile, Progress );
                    CCITT:
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Compression = CCITT' );
                       {$EndIf}
                        My_Result := Unsupported_Format;
                      End;
                    Facisimily3:
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Compression = Facisimily3' );
                       {$EndIf}
                        My_Result := Unsupported_Format;
                      End;
                    Facisimily4:
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Compression = Facisimily4' );
                       {$EndIf}
                        My_Result := Unsupported_Format;
                      End;
                    else
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Compression = unknown' );
                       {$EndIf}
                        My_Result := Unsupported_Format;
                      End;
                  End; {case}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Samples_Per_Pixel =', Information.Samples_Per_Pixel );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
       { Set the return code }
        Decode_Palette_TypeN := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Decode palette type 2.

    This function decodes an image that uses a palette of
    type 2.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function TIF_Decoder_Type.Decode_Palette_Type2( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_Palette_Type2';
      Var
        My_Result: Integer_Type;
        Red_Bits_Per_Sample_Word,
        Blue_Bits_Per_Sample_Word,
        Green_Bits_Per_Sample_Word: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        Case Information.Planar_Configuration of
          1:
            Case Information.Samples_Per_Pixel of
              3:
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' - Samples Per Pixel is 3' );
                 {$EndIf}
                 { Determine sample size }
                  If Information.Bits_Per_Sample_Amount = 3
                    then
                      My_Result := File_Seek( Infile, Information.Bits_Per_Sample )
                   else
                     My_Result := Unsupported_Format;
                  If My_Result = 0
                    then
                      Begin
                        Red_Bits_Per_Sample := 0;
                        My_Result := File_Read( Infile, Red_Bits_Per_Sample, Information.Bits_Per_Sample_Size );
                      End;
                  If My_Result = 0
                    then
                      Begin
                        Green_Bits_Per_Sample := 0;
                        My_Result := File_Read( Infile, Green_Bits_Per_Sample, Information.Bits_Per_Sample_Size );
                      End;
                  If My_Result = 0
                    then
                      Begin
                        Blue_Bits_Per_Sample := 0;
                        My_Result := File_Read( Infile, Blue_Bits_Per_Sample, Information.Bits_Per_Sample_Size );
                      End;
                 { Adjust the sample values }
                  If My_Result = 0
                    then
                      Case Information.Bits_Per_Sample_Size of
                        1:
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' - Bits_Per_Sample_Size is 1' );
                           {$EndIf}
                            Red_Bits_Per_Sample := byte( Red_Bits_Per_Sample );
                            Blue_Bits_Per_Sample := byte( Blue_Bits_Per_Sample );
                            Green_Bits_Per_Sample := byte( Green_Bits_Per_Sample );
                          End;
                        2:
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' - Bits_Per_Sample_Size is 2' );
                           {$EndIf}
Red_Bits_Per_Sample := 8;
Blue_Bits_Per_Sample := 8;
Green_Bits_Per_Sample := 8;
(* - Official documentation appears to be too ambiguous here
                            Red_Bits_Per_Sample_Word := word( Red_Bits_Per_Sample );
                            Blue_Bits_Per_Sample_Word := word( Blue_Bits_Per_Sample );
                            Green_Bits_Per_Sample_Word := word( Green_Bits_Per_Sample );
                            SwapWord( Red_Bits_Per_Sample_Word, Switch );
                            SwapWord( Blue_Bits_Per_Sample_Word, Switch );
                            SwapWord( Green_Bits_Per_Sample_Word, Switch );
                            Red_Bits_Per_Sample := Red_Bits_Per_Sample_Word;
                            Blue_Bits_Per_Sample := Blue_Bits_Per_Sample_Word;
                            Green_Bits_Per_Sample := Green_Bits_Per_Sample_Word;
*)
                          End;
                        4:
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ' - Bits_Per_Sample_Size is 4' );
                           {$EndIf}
Red_Bits_Per_Sample := 8;
Blue_Bits_Per_Sample := 8;
Green_Bits_Per_Sample := 8;
(* - Official documentation appears to be too ambiguous here
                            SwapLongWord( Red_Bits_Per_Sample, Switch );
                            SwapLongWord( Blue_Bits_Per_Sample, Switch );
                            SwapLongWord( Green_Bits_Per_Sample, Switch );
*)
                          End;
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' - Bits_Per_Sample_Size is',
                                         Information.Bits_Per_Sample_Size );
                           {$EndIf}
                            My_Result := Unsupported_Format;
                          End;
                      End; {case}
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' - Red_Bits_Per_Sample is', Red_Bits_Per_Sample );
                  TWriteLnInt( Trace_File, Title + ' - Blue_Bits_Per_Sample is', Blue_Bits_Per_Sample );
                  TWriteLnInt( Trace_File, Title + ' - Green_Bits_Per_Sample is', Green_Bits_Per_Sample );
                 {$EndIf}
                 { Decode depending on the compression scheme }
                  If My_Result = 0
                    then
                      Case Information.Compression of
                        None:
                          My_Result := No_Compression( Infile, Progress );
                        LZW:
                          My_Result := LZW_Decompression2( Infile, Progress );
                        PackBits:
                          My_Result := PackBits_Compression( Infile, Progress );
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ' - Palette_Type = 2, Compression =',
                                         Information.Compression );
                            TWriteLnInt( Trace_File, Title + ' - Information.Image_Amount =', Information.Image.Amount );
                            TWriteLnInt( Trace_File, Title + ' - Information.Byte_Counts.Amount =',
                                         Information.Byte_Counts.Amount );
                           {$EndIf}
                            My_Result := Unsupported_Format;
                          End;
                      End; {case}
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' Unsupported Samples_Per_Pixel format!' );
                  TWriteLnInt( Trace_File, Title + ' - Palette_Type =', Information.Palette_Type );
                  TWriteLnInt( Trace_File, Title + ' - Compression =', Information.Compression );
                  TWriteLnInt( Trace_File, Title + ' - Image_Amount =', Information.Image.Amount );
                  TWriteLnInt( Trace_File, Title + ' - Byte_Counts.Amount =', Information.Byte_Counts.Amount );
                  TWriteLnInt( Trace_File, Title + ' - Planer_Configuration =', Information.Planar_Configuration );
                  TWriteLnInt( Trace_File, Title + ' - Samples_Per_Pixel =', Information.Samples_Per_Pixel );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
            End; {case}
          2:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' Unsuported Planer configuration 2' );
              TWriteLnInt( Trace_File, Title + ' - Palette_Type =', Information.Palette_Type );
              TWriteLnInt( Trace_File, Title + ' - Compression =', Information.Compression );
              TWriteLnInt( Trace_File, Title + ' - Image_Amount =', Information.Image.Amount );
              TWriteLnInt( Trace_File, Title + ' - Byte_Counts.Amount =', Information.Byte_Counts.Amount );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Unsuported Planer configuration ', Information.Planar_Configuration );
              TWriteLnInt( Trace_File, Title + ' - Palette_Type =', Information.Palette_Type );
              TWriteLnInt( Trace_File, Title + ' - Compression =', Information.Compression );
              TWriteLnInt( Trace_File, Title + ' - Image_Amount =', Information.Image.Amount );
              TWriteLnInt( Trace_File, Title + ' - Byte_Counts.Amount =', Information.Byte_Counts.Amount );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {case}
       { Set the return code }
        Decode_Palette_Type2 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Decode palette type 3.

    This function decodes an image that has palette type 3.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function TIF_Decoder_Type.Decode_Palette_Type3( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_Palette_Type3';
      Var
        Red_Color_Map,
        Blue_Color_Map,
        Green_Color_Map: Pointer;

     (* This sub-procedure disposes of the color maps *)
      Procedure Dump_Color_Maps;
        Const
          Title = 'TIF_Decoder_Type.Decode_Palette_Type3.Dump_Color_Maps';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Red_Color_Map <> Nil
            then
              Begin
                FreeMem_Lock( Red_Color_Map, My_Color_Map_Size );
                Red_Color_Map := Nil;
              End;
          If Blue_Color_Map <> Nil
            then
              Begin
                FreeMem_Lock( Blue_Color_Map, My_Color_Map_Size );
                Blue_Color_Map := Nil;
              End;
          If Green_Color_Map <> Nil
            then
              Begin
                FreeMem_Lock( Green_Color_Map, My_Color_Map_Size );
                Green_Color_Map := Nil;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Var
        Red_Curve,
        Blue_Curve,
        Green_Curve: Pointer;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        Red_Curve := Nil;
        Blue_Curve := Nil;
        Green_Curve := Nil;
        Red_Color_Map := Nil;
        Blue_Color_Map := Nil;
        Green_Color_Map := Nil;
       { Get the color map }
        My_Result := Allocate_And_Read_Color_Maps( Infile, Red_Color_Map, Blue_Color_Map, Green_Color_Map );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_And_Read_Color_Maps error', My_Result );
             {$EndIf}
              Decode_Palette_Type3 := My_Result;
              Dump_Color_Maps;
              Exit;
            End;
       { Read in the color curves }
        My_Result := Get_Curves( Infile, Red_Curve, Blue_Curve, Green_Curve );
        If ( My_Result = 0 ) and ( Red_Color_Map <> Nil ) and ( Blue_Color_Map <> Nil ) and ( Green_Color_Map <> Nil )
          then
            Begin
             { Convert the colormaps }
              Case Information.Color_Map.Sample_Size of
                1:
                  Convert_TIF_1Byte_ColorMap( Red_Color_Map, Blue_Color_Map, Green_Color_Map, Color_Map_Elements );
                2:
                  Convert_TIF_2Byte_ColorMap( Red_Color_Map, Blue_Color_Map, Green_Color_Map, Color_Map_Elements );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' - Unsupported Sample_Size value' );
                   {$EndIf}
                    My_Result := Unsupported_Format;
                  End;
              End; {case}
             { Dispose of the color maps }
              Dump_Color_Maps;
              My_Color_Map_Size := 0;
            End;
       { Check for errors so far }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Error in Color_Map section', My_Result );
             {$EndIf}
            End;
       { Read in the image based on the compression scheme }
        Case Information.Compression of
          None:
            My_Result := Decode_No_Compression( Infile, Progress );
          LZW:
            My_Result := Do_LZW( Infile, Progress );
          PackBits:
            My_Result := Decode_PackBits_Compression( Infile, Progress );
          CCITT:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Palette_Type = 3, Compression = CCITT' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
          Facisimily3:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Palette_Type = 3, Compression = Facisimily3' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
          Facisimily4:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Palette_Type = 3, Compression = Facisimily4' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' - Palette_Type = 3, Compression = unknown' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {case}
       { Set the return code }
        Decode_Palette_Type3 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  TIF Decoder Type - Decode palette type 4.

    This function should be overriden.  This section of the
    image file denotes a transparency mask.

***********************************************************)

    Function TIF_Decoder_Type.Decode_Palette_Type4( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_Palette_Type4';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' callled' );
       {$EndIf}
        Decode_Palette_Type4 := Unsupported_Format;
      End;

(*************************************************

  Function:  TIF Decoder Type - Decode TIF image.

    The TIF image format is vastly complicated,
    so this function attemtps to try to identify
    which type the image is and will attempt to
    decode it.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function TIF_Decoder_Type.Decode_TIF_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'TIF_Decoder_Type.Decode_TIF_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Decode_TIF_Image := 0;
       { Decode the image }
        Case Information.Palette_Type of
          0:
            My_Result := Decode_Palette_TypeN( Infile, 0, Progress );
          1:
            My_Result := Decode_Palette_TypeN( Infile, 1, Progress );
          2:
            My_Result := Decode_Palette_Type2( Infile, Progress );
          3:
            My_Result := Decode_Palette_Type3( Infile, Progress );
          4:
            My_Result := Decode_Palette_Type4( Infile, Progress );
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' - Unsupported Palette_Type =', Information.Palette_Type );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {case}
       { Set the return code }
        Decode_TIF_Image := My_Result;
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
    WriteOut( 'PicTifCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicTifCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Internal_TIF_Data ) <> 9
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Internal_TIF_Data size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Internal_TIF_Data size error', SizeOf( Internal_TIF_Data ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTifCr: Internal_TIF_Data size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TIF_Header ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'TIF_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'TIF_Header size error', SizeOf( TIF_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTifCr: TIF_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Remap_Element_Byte ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Remap_Element_Byte size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Remap_Element_Byte size error', SizeOf( Remap_Element_Byte ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTifCr: Remap_Element_Byte size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Remap_Element_Word ) <> 6
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Remap_Element_Word size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Remap_Element_Word size error', SizeOf( Remap_Element_Word ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTifCr: Remap_Element_Word size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Directory_Entry_Type ) <> 12
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Directory_Entry_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Directory_Entry_Type size error', SizeOf( Directory_Entry_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicTifCr: Directory_Entry_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicTifCr started' );
   {$EndIf}
  End.



