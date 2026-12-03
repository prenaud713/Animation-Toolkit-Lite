(*****************************************************************************

  Picture Read Core Common
    Unit version 1.46

  This unit contains various supporting procedure for reading in and decoding
    images that were common to both PicRdCr8 and PicRdCrT.

  Features:
    Use of assembler where possible for maximum speed and efficiency.

  Limitations:
    None.

  Versions
    1.00 - original version derived from PicRdCr8.
    1.10 - Relocated SwapWord and SwapLongWord out of this unit to MiscBase.
    1.20 - Added additional file routines to this unit.
    1.30 - Move File code to new unit.
    1.31 - Updated code for tracing.
    1.40 - Updated code with Decoder Base Type.
    1.41 - Added more image types.
    1.42 - Updated code to reduce size.
    1.43 - Various changes and added Arm 32-bit assembler code.
    1.44 - Added Arm 64-bit assembler code.
    1.45 - Fixed Speedpascal problem.
    1.46 - Various improvements.

  Author:
    Paul Renaud - 2015-2025, 2001-2003, 1996-1999.

  Dedication:
    To my nephew Jason.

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

  You should have received a copy of the GNU General Public License
  along with this program; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit PicRdCrC;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlaying & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase,
      Semaphor;

    Const
     { Defines the maximum amount of images that can be processed
       simultaneously }
      Maximum_Threads = 255;

     { Define extra error codes }
      Internal_Error = 1000;
      Invalid_Format = 1001;
      Decode_Error = 1002;
      Unsupported_Format = 1003;
      Buffer_Overload = 1004;

     { These are used for decompressing bits into bytes }
      Bit1Mask: Array[ 0 .. 7 ] of Byte = ( 128, 64, 32, 16, 8, 4, 2, 1 );
      Bit2Mask: Array[ 0 .. 3 ] of Byte = ( 192, 48, 12, 3 );
      Bit4Mask: Array[ 0 .. 1 ] of Byte = ( 240, 15 );

    Type
     { Holds the normal 2 byte integer }
     {$IfDef Delphi}
      Regular_Integer = SmallInt;
     {$Else}
     {$IfDef FreePascal}
      Regular_Integer = SmallInt;
     {$Else}
      Regular_Integer = Integer;
     {$EndIF} {FP}
     {$EndIf} {D}

     { Defines an array of bytes in memory }
      Memory_Byte_Type = Memory_Type;

     { Defines an array of words in memory - DO NOT CHANGE! }
      Memory_Word_Type = packed Array[ 1 .. ( Memory_Block_Limit div 2 ) ] of Word;

     { Defines the different types of supported image types }
      Encoding_Type = ( ANM, BMP1, BMP2, CEL, FLI, FLC, GIF, IFF, Img,
                        JFIF, JPEG, Mac, PBM, PCX, PGM, PIC, PNG, PPM,
                        PSD, RAS, SGI, TGA, TIF, Unknown );

     { This record defines a single element of color - DO NOT CHANGE! }
      Color_Element = packed Record
                        Red,
                        Green,
                        Blue: Byte;
                      End;

     { This array defines a color palette - DO NOT CHANGE! }
      Color_Map_Type = packed Array[ 0 .. 255 ] of Color_Element;

     { This defines a pointer to memory byte type }
      Byte_Array_Pointer = ^Memory_Type;
      Memory_Byte_Pointer_Type = ^Memory_Type;

     { This defines the base of the picture core structue }
      Picture_Core_Type = Object( Semaphore_Object_Type )
                            Last_Image: Pointer;
                            The_Large_Page: ^Memory_Byte_Type;
                            Image_Speed,
                            Current_Offset,
                            Restart_Offset,
                            The_Large_Page_Size: LongInt;
                            Restart_Total: Integer;
                            Last_Width,
                            Last_Height,
                            Total_Colors,
                            Current_Frame,
                            Total_Page_Number: Word;
                            Bits_Per_Pixel,
                            Disposal_Method,
                            Background_Color,
                            Transparent_Color: Byte;
                           { Defines if there is a transparent color in the GIF89a file. }
                            Transparent: Boolean;
                            Image_Encoding_Style: Encoding_Type;
                            Function Change_Encoding( New_Encoding_Style: Encoding_Type ): Integer_Type;
                          End;

     { This defines the decoder base object }
      Decoder_Base_Type = Object
                            Procedure Convert_1Bit_Row( Var Bytes; Size, Row: Word );
                            Procedure Flip_Bit_Line( Var Bytes: Memory_Type; Size: Word );
                            Function  Load_PackBits( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
                            Function  Read_Row_Of_Bits( Var Infile: File; Row_Bytes, Row: Word ): Integer_Type;
                            Function  Read_Row_Of_Bits_Inverse( Var Infile: File; Row_Bytes, Row: Word ): Integer_Type;
                           { These must be overridden }
                            Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                            Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                           { These may be overridden }
                            Procedure Write_Pixel_Byte( X, Y: LongInt; Value: Byte ); virtual;
                            Procedure Write_Row_Byte( Var Bytes; Size, Row: Word ); virtual;
                          End;

(***************************************

  Procedure:  Shift bit byte.

    This procedure shifts the bit from
    the byte to the word.

***************************************)

    Procedure Shift_Bit_Byte( Var Word_Low: Word; Var Byte_High: Byte );

(***************************************

  Procedure:  Shift bit word.

    This procedure shifts the bit from
    the word to the byte.

***************************************)

    Procedure Shift_Bit_Word( Var Byte_Low: Byte; Var Word_High: Word );

(***************************************

  Procedure:  Decompress 1 bits.

    This procedure takes an array of
    compressed bits and extends it to
    bytes.

    Note:
      Used by 1 bit Bitmaps.
      Used by 1 bit PCX.

***************************************)

    Procedure Decompress_1_Bits( Var Source, Destination; Source_Size: Word_Type );

(***************************************

  Procedure:  Decompress 2 bits.

    This procedure takes an array of
    compressed bits and extends it to
    bytes.

    Note:
      Used by 2 bit PCX.

***************************************)

    Procedure Decompress_2_Bits( Var Source, Destination; Source_Size: Word_Type );

(***************************************

  Procedure:  Decompress 4 bits.

    This procedure takes an array of
    compressed bits and extends it to
    bytes.

    Note:
      Used by 4 bit PCX.

***************************************)

    Procedure Decompress_4_Bits( Var Source, Destination; Source_Size: Word_Type );

(***************************************

  Procedure:  Decompress 1 bit add.

    This procedure takes an array of
    compressed bits and appends it to to
    bytes.  The slow routine is
    destructive while the assembler one
    isn't.

    Note:
      Used by 4 bit PCX.

***************************************)

    Procedure Decompress_1_Bit_Add( Var Source, Destination; Source_Size: Word_Type );

(***************************************

  Procedure:  Decompress 2 bit add.

    This procedure takes an array of
    compressed bits and extends it to
    bytes.  The slow routine is
    destructive while the assembler one
    isn't.

    Note:
      Used by 2 bit PCX.

***************************************)

    Procedure Decompress_2_Bit_Add( Var Source, Destination; Source_Size: Word_Type );

(***************************************

  Procedure:  Decompress 4 bit add.

    This procedure takes an array of
    compressed bits and extends it to
    bytes.  The slow routine is
    destructive while the assembler one
    isn't.

    Note:
      Used by 4 bit PCX.

***************************************)

    Procedure Decompress_4_Bit_Add( Var Source, Destination; Source_Size: Word_Type );

(***************************************

  Function:  Get word.

    This function returns the word from
    the array. The function is not to be
    confused with Word() which merely
    will convert a byte into a word
    value.

***************************************)

    Function Get_Word( Var Data ): Word;

(***************************************

  Function:  Get integer.

    This function gets an integer from
    the array. This function should not
    to be confused with Integer() which
    merely will convert a byte into an
    integer value.

***************************************)

    Function Get_Integer( Var Data ): Regular_Integer;

(***************************************

  Function:  Power.

    This function returns the first
    value raised to the power of the
    second value.

***************************************)

    Function Power( Value1, Value2: Real_Type ): Real_Type;

(***************************************

  Function:  Word alignment.

    This function returns the next
    largest size needed based on the
    fact that the value must be aligned
    to a word.

***************************************)

    Function Word_Alignment( Starting: LongInt ): LongInt;

(***************************************

  Function:  Double word alignment.

    This function returns the next
    largest size needed based on the
    fact that the value must be aligned
    to a double word.

***************************************)

    Function Double_Word_Alignment( Starting: LongInt ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates alternate code that uses words instead of bytes }
    {$UnDef Faster}
    {$Define Faster}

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
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PPTCrt;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { These are used for expanding the bit arrays to bytes - DO NOT CHANGE! }
      Single_Bit_Map = packed Array[ 1 .. ( Memory_Block_Limit div 8 ), 1 .. 8 ] of Byte;
      Double_Bit_Map = packed Array[ 1 .. ( Memory_Block_Limit div 4 ), 1 .. 4 ] of Byte;
      Quad_Bit_Map = packed Array[ 1 .. ( Memory_Block_Limit div 2 ), 1 .. 2 ] of Byte;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Shift bit byte.

    As previously defined.

***************************************)

    Procedure Shift_Bit_Byte( Var Word_Low: Word; Var Byte_High: Byte );
     {$IfNDef Optimize}
      Var
        Carry: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Byte starting' );
       {$EndIf}
        Carry := Byte_High and 1;
        Byte_High := Byte_High shr 1;
        Word_Low := ( Word_Low shr 1 ) or ( Carry shl 15 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Byte finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Byte_High
        Mov EDi, Word_Low
       {$IfDef NonStupidCompiler }
        ShR byte ptr [ ESi ], 1
        RCR word ptr [ EDi ], 1
       {$Else}
        Db $D0, $2E
        Db $66, $D1, $1F
       {$EndIf}
      End;
     {$Else}
      Begin
        Asm
          Push ESi
          Push EDi
          Mov ESi, Byte_High
          Mov EDi, Word_Low
          ShR byte ptr [ ESi ], 1
          RCR word ptr [ EDi ], 1
          Pop EDi
          Pop ESi
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Byte_High
        ShR byte ptr [ Es:Di ], 1
        LEs Di, Word_Low
        RCR word ptr [ Es:Di ], 1
      End;
     {$Else}
      Var
        Carry: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Byte starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Byte_High
          Mov RBx, Word_Low
          ShR byte ptr [ RAx ], 1
          RCR word ptr [ RBx ], 1
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
{$IfDef Old}
        Asm
         (* Carry := Byte_High and 1 *)
          LdR R0, Byte_High
          LdRB R1, [ R0 ]
          And R2, R1, #1
         (* Byte_High := Byte_High shr 1 *)
          ASR R1, R1, #1
          StRB R1, [ R0 ]
         (* Word_Low := ( Word_Low shr 1 ) or ( Carry shl 15 ) *)
          LdR R0, Word_Low
          LdRH R1, [ R0 ]
          LSR R1, R1, #1
          OrR R2, R1, R2, LSL #15
          StRH R2, [ R0 ]
        End [ 'R0', 'R1', 'R2' ];
{$Else}
{Untested alpha code}
Write( 'PicRdCrC-a ' );
        Asm
         (* Carry := Byte_High and 1; Byte_High := Byte_High shr 1 *)
          LdR R0, Byte_High
         (* Word_Low := ( Word_Low shr 1 ) or ( Carry shl 15 ) *)
          LdR R3, Word_Low
          LdRB R1, [ R0 ]
          LdRH R4, [ R3 ]
          And R2, R1, #1
          LSR R4, R4, #1
          ASR R1, R1, #1
          OrR R2, R4, R2, LSL #15
          StRB R1, [ R0 ]
          StRH R2, [ R3 ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
{$EndIf}
       {$Else}
       {$IfDef Arm64}
Write( 'PicRdCrC-b ' );
        Asm
         (* Carry := Byte_High and 1; Byte_High := Byte_High shr 1 *)
          LdR X0, Byte_High
         (* Word_Low := ( Word_Low shr 1 ) or ( Carry shl 15 ) *)
          LdR X3, Word_Low
          LdRB W1, [ X0 ]
          LdRH W4, [ X3 ]
          And W2, W1, #1
          LSR W4, W4, #1
          ASR W1, W1, #1
          OrR W2, W4, W2, LSL #15
          StRB W1, [ X0 ]
          StRH W2, [ X3 ]
        End [ 'X0', 'W1', 'W2', 'X3', 'W4' ];
       {$Else}
        Carry := Byte_High and 1;
        Byte_High := Byte_High shr 1;
        Word_Low := ( Word_Low shr 1 ) or ( Carry shl 15 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Byte finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Shift bit word.

    As previously defined.

***************************************)

    Procedure Shift_Bit_Word( Var Byte_Low: Byte; Var Word_High: Word );
     {$IfNDef Optimize}
      Var
        Carry: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Word starting' );
       {$EndIf}
        Carry := Word_High and 1;
        Word_High := Word_High shr 1;
        Byte_Low := ( Byte_Low shr 1 ) or ( Carry shl 7 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Word finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Word_High
        Mov EDi, Byte_Low
       {$IfDef nonStupidCompiler}
        ShR word ptr [ ESi ], 1
        RCR byte ptr [ EDi ], 1
       {$Else}
        Db $66, $D1, $2E
        Db $D0, $1F
       {$EndIf}
      End;
     {$Else}
      Begin
        Asm
          Push ESi
          Push EDi
          Mov ESi, Word_High
          Mov EDi, Byte_Low
          ShR word ptr [ ESi ], 1
          RCR byte ptr [ EDi ], 1
          Pop EDi
          Pop ESi
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Word_High
        ShR word ptr [ Es:Di ], 1
        LEs Di, Byte_Low
        RCR byte ptr [ Es:Di ], 1
      End;
     {$Else}
      Var
        Carry: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Word starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Word_High
          Mov RBx, Byte_Low
          ShR word ptr [ RAx ], 1
          RCR byte ptr [ RBx ], 1
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta Code}
Write( 'PicRdCrC-c ' );
        Asm
         (* Carry := Word_High and 1; Word_High := Word_High shr 1 *)
          LdR R0, Word_High
         (* Byte_Low := ( Byte_Low shr 1 ) or ( Carry shl 7 ) *)
          LdR R3, Byte_Low
          LdRH R1, [ R0 ]
          LdRB R4, [ R3 ]
          And R2, R1, #1
          LSR R4, R4, #1
          ASR R1, R1, #1
          OrR R4, R4, R2, LSL #7
          StRH R1, [ R0 ]
          StRB R4, [ R3 ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
{Untested beta Code}
Write( 'PicRdCrC-d ' );
        Asm
         (* Carry := Word_High and 1; Word_High := Word_High shr 1 *)
          LdR X0, Word_High
         (* Byte_Low := ( Byte_Low shr 1 ) or ( Carry shl 7 ) *)
          LdR X3, Byte_Low
          LdRH W1, [ X0 ]
          LdRB W4, [ X3 ]
          And W2, W1, #1
          LSR W4, W4, #1
          ASR W1, W1, #1
          OrR W4, W4, W2, LSL #7
          StRH W1, [ X0 ]
          StRB W4, [ X3 ]
        End [ 'X0', 'W1', 'W2', 'X3', 'W4' ];
       {$Else}
        Carry := Word_High and 1;
        Word_High := Word_High shr 1;
        Byte_Low := ( Byte_Low shr 1 ) or ( Carry shl 7 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Shift_Bit_Word finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress 1 bits.

    As previously defined.

***************************************)

    Procedure Decompress_1_Bits( Var Source, Destination; Source_Size: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Single_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bits starting' );
       {$EndIf}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 8 downto 1 do
              Begin
                If Odd( Hold )
                  then
                    Destination_Map[ Indexer1, Indexer2 ] := 1
                  else
                    Destination_Map[ Indexer1, Indexer2 ] := 0;
                Hold := Hold shr 1;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bits finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Source
        Mov EDi, Destination
        Mov EBx, Source_Size
        ClD
        !Repeat0:
        Mov Ah, [ ESi ]
        Mov ECx, 8
        !Repeat1:
        XOr Al, Al
        RoL Ax, 1
        StoSB
        Loop !Repeat1
        Inc ESi
        Dec EBx
        JNZ !Repeat0
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bits starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          Mov ESi, Source
          Mov EDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ ESi ]
          Mov ECx, 8
          @Repeat1:
          XOr Al, Al
          RoL Ax, 1
          StoSB
          Loop @Repeat1
          Inc ESi
          Dec EBx
          JNZ @Repeat0
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bits finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Source
        LEs Di, Destination
        Mov Bx, Source_Size
        ClD
        @Repeat0:
        Mov Ah, [ Ds:Si ]
        Mov Cx, 8
        @Repeat1:
        XOr Al, Al
        RoL Ax, 1
        StoSB
        Loop @Repeat1
        Inc Si
        Dec Bx
        JNZ @Repeat0
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Single_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bits starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Source
          Mov RDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ RSi ]
          Mov RCx, 8
          @Repeat1:
          XOr Al, Al
          RoL Ax, 1
          StoSB
          Loop @Repeat1
          Inc RSi
          Dec EBx
          JNZ @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
{Untested alpha code}
Write( 'PicRdCrC-e ' );
        Asm
          LdR R1, Source
          LdR R2, Destination
          LdR R0, Source_Size
          .Loop1:
          LdRB R3, [ R1 ], #1
          Mov R4, #8
          .Loop2:
          Tst R3, #128
          MovNE R5, #1
          MovEq R5, #0
          LSL R3, R3, #1
          StRB R5, [ R2 ], #1
          SubS R4, R4, #1
          BGt .Loop2
          SubS R0, R0, #1
          BGt .Loop1
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X1, Source
          LdR X2, Destination
          LdR W0, Source_Size
          .Loop1:
          LdRB W3, [ X1 ], #1
          Mov W4, #8
          .Loop2:
          Tst W3, #128
          CSet W5, NE
          LSL W3, W3, #1
          StRB W5, [ X2 ], #1
          SubS W4, W4, #1
          B.Gt .Loop2
          SubS W0, W0, #1
          B.Gt .Loop1
        End [ 'W0', 'X1', 'X2', 'W3', 'W4', 'W5' ];
       {$Else}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 8 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := Hold and 1;
                Hold := Hold shr 1;
              End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bits finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress 2 bits.

    As previously defined.

***************************************)

    Procedure Decompress_2_Bits( Var Source, Destination; Source_Size: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Double_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bits starting' );
       {$EndIf}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 4 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := Hold and $3;
                Hold := Hold shr 2;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bits finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Source
        Mov EDi, Destination
        Mov EBx, Source_Size
        ClD
        !Repeat0:
        Mov Ah, [ ESi ]
        Mov ECx, 4
        !Repeat1:
        XOr Al, Al
        RoL Ax, 2
        StoSB
        Loop !Repeat1
        Inc ESi
        Dec EBx
        JNZ !Repeat0
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bits starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          Mov ESi, Source
          Mov EDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ ESi ]
          Mov ECx, 4
          @Repeat1:
          XOr Al, Al
          RoL Ax, 2
          StoSB
          Loop @Repeat1
          Inc ESi
          Dec EBx
          JNZ @Repeat0
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bits finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Source_Size
        LDs Si, Source
        LEs Di, Destination
        @Repeat0:
        Mov Ah, [ Ds:Si ]
        Mov Cx, 4
        @Repeat1:
        Xor Al, Al
        RoL Ax, 1
        RoL Ax, 1
        StoSB
        Loop @Repeat1
        Inc Si
        Dec Bx
        JNZ @Repeat0
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Double_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bits starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Source
          Mov RDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ RSi ]
          Mov RCx, 4
          @Repeat1:
          XOr Al, Al
          RoL Ax, 2
          StoSB
          Loop @Repeat1
          Inc RSi
          Dec EBx
          JNZ @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'PicRdCrC-g ' );
        Asm
          LdR R1, Source
          LdR R2, Destination
          LdR R0, Source_Size
          .Loop1:
          LdRB R3, [ R1 ], #1
          Mov R4, #4
          .Loop2:
          And R5, R3, #192
          LSL R3, R3, #2
          LSR R5, R5, #6
          StRB R5, [ R2 ], #1
          SubS R4, R4, #1
          BGt .Loop2
          SubS R0, R0, #1
          BGt .Loop1
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
{Untested beta code}
Write( 'PicRdCrC-h ' );
        Asm
          LdR X1, Source
          LdR X2, Destination
          LdR W0, Source_Size
          .Loop1:
          LdRB W3, [ X1 ], #1
          Mov W4, #4
          .Loop2:
          And W5, W3, #192
          LSL W3, W3, #2
          LSR W5, W5, #6
          StRB W5, [ X2 ], #1
          SubS W4, W4, #1
          B.Gt .Loop2
          SubS W0, W0, #1
          B.Gt .Loop1
        End [ 'W0', 'X1', 'X2', 'W3', 'W4', 'W5' ];
       {$Else}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 4 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := Hold and $3;
                Hold := Hold shr 2;
              End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bits finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress 4 bits.

    As previously defined.

***************************************)

    Procedure Decompress_4_Bits( Var Source, Destination; Source_Size: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Quad_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bits starting' );
       {$EndIf}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ]
            For Indexer2 := 2 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := Hold and $F;
                Hold := Hold shr 4;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bits finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Source
        Mov EDi, Destination
        Mov EBx, Source_Size
        ClD
        !Repeat0:
        Mov Ah, [ ESi ]
        Mov ECx, 2
        !Repeat1:
        XOr Al, Al
        RoL Ax, 4
        StoSB
        Loop !Repeat1
        Inc ESi
        Dec EBx
        JNZ !Repeat0
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bits starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          Mov ESi, Source
          Mov EDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ ESi ]
          Mov ECx, 2
          @Repeat1:
          XOr Al, Al
          RoL Ax, 4
          StoSB
          Loop @Repeat1
          Inc ESi
          Dec EBx
          JNZ @Repeat0
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bits finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Bx, Source_Size
        LDs Si, Source
        LEs Di, Destination
        ClD
        @Repeat0:
        Mov Ah, [ Ds:Si ]
        Mov Cx, 2
        @Repeat1:
        Xor Al, Al
        RoL Ax, 1
        RoL Ax, 1
        RoL Ax, 1
        RoL Ax, 1
        StoSB
        Loop @Repeat1
        Inc Si
        Dec Bx
        JNZ @Repeat0
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Quad_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bits starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Source
          Mov RDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ RSi ]
          Mov RCx, 2
          @Repeat1:
          XOr Al, Al
          RoL Ax, 4
          StoSB
          Loop @Repeat1
          Inc RSi
          Dec EBx
          JNZ @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'PicRdCrC-i ' );
        Asm
          LdR R1, Source
          LdR R2, Destination
          LdR R0, Source_Size
          .Loop1:
          LdRB R3, [ R1 ], #1
          Mov R4, #2
          .Loop2:
          And R5, R3, #240
          LSL R3, R3, #4
          LSR R5, R5, #4
          StRB R5, [ R2 ], #1
          SubS R4, R4, #1
          BGt .Loop2
          SubS R0, R0, #1
          BGt .Loop1
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
{Untested beta code}
Write( 'PicRdCrC-j ' );
        Asm
          LdR X1, Source
          LdR X2, Destination
          LdR W0, Source_Size
          .Loop1:
          LdRB W3, [ X1 ], #1
          Mov W4, #2
          .Loop2:
          And W5, W3, #240
          LSL W3, W3, #4
          LSR W5, W5, #4
          StRB W5, [ X2 ], #1
          SubS W4, W4, #1
          B.Gt .Loop2
          SubS W0, W0, #1
          B.Gt .Loop1
        End [ 'W0', 'X1', 'X2', 'W3', 'W4', 'X5' ];
       {$Else}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 2 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := Hold and $F;
                Hold := Hold shr 4;
              End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bits finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress 1 bit add.

    As previously defined.

***************************************)

    Procedure Decompress_1_Bit_Add( Var Source, Destination; Source_Size: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Single_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bit_Add starting' );
       {$EndIf}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 8 downto 1 do
              Begin
                If Odd( Hold )
                  then
                    Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 1 ) or 1
                  else
                    Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 1 ) and $FE;
                Hold := Hold shr 1;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bit_Add finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Source
        Mov EDi, Destination
        Mov EBx, Source_Size
        ClD
        !Repeat0:
        Mov Ah, [ ESi ]
        Mov ECx, 8
        !Repeat1:
        Mov Al, [ EDi ]
        RoL Ax, 1
        StoSB
        Loop !Repeat1
        Inc ESi
        Dec EBx
        JNZ !Repeat0
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bit_Add starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov ESi, Source
          Mov EDi, Destination
          Mov EBx, Source_Size
          @Repeat0:
          Mov Ah, [ ESi ]
          Mov ECx, 8
          @Repeat1:
          Mov Al, [ EDi ]
          RoL Ax, 1
          StoSB
          Loop @Repeat1
          Inc ESi
          Dec EBx
          JNZ @Repeat0
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bit_Add finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Source
        LEs Di, Destination
        Mov Bx, Source_Size
        ClD
        @Repeat0:
        Mov Ah, [ Ds:Si ]
        Mov Cx, 8
        @Repeat1:
        Mov Al, [ Es:Di ]
        RoL Ax, 1
        StoSB
        Loop @Repeat1
        Inc Si
        Dec Bx
        JNZ @Repeat0
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Single_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bit_Add starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Source
          Mov RDi, Destination
          Mov EBx, Source_Size
          ClD
          @Repeat0:
          Mov Ah, [ RSi ]
          Mov RCx, 8
          @Repeat1:
          Mov Al, [ RDi ]
          RoL Ax, 1
          StoSB
          Loop @Repeat1
          Inc RSi
          Dec EBx
          JNZ @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
Write( 'PicRdCrC-k ' );
        Asm
          LdR R0, Source_Size
          LdR R1, Source
          LdR R2, Destination
          .Loop1:
          LdRB R3, [ R1 ], #1
          Mov R4, #8
          .Loop2:
          Tst R3, #128
          MovNE R5, #1
          MovEq R5, #0
          LdRB R6, [ R2 ]
          OrR R5, R5, R6, LSL #1
          LSL R3, R3, #1
          StRB R5, [ R2 ], #1
          SubS R4, R4, #1
          BGt .Loop2
          SubS R0, R0, #1
          BGt .Loop1
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Source_Size
          LdR X1, Source
          LdR X2, Destination
          .Loop1:
          LdRB W3, [ X1 ], #1
          Mov W4, #8
          .Loop2:
          Tst W3, #128
          CSet W5, NE
          LdRB W6, [ X2 ]
          OrR W5, W5, W6, LSL #1
          LSL W3, W3, #1
          StRB W5, [ X2 ], #1
          SubS W4, W4, #1
          B.Gt .Loop2
          SubS W0, W0, #1
          B.Gt .Loop1
        End [ 'W0', 'X1', 'X2', 'W3', 'W4', 'W5', 'W6' ];
       {$Else}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 8 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 1 ) or ( Hold and $1 );
                Hold := Hold shr 1;
              End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_1_Bit_Add finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress 2 bit add.

    As previously defined.

***************************************)

    Procedure Decompress_2_Bit_Add( Var Source, Destination; Source_Size: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Double_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bit_Add starting' );
       {$EndIf}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 4 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 2 ) or ( Hold and $3 );
                Hold := Hold shr 2;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bit_Add finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EBx, Source_Size
        Mov ESi, Source
        Mov EDi, Destination
        !Repeat0:
        Mov Ah, [ ESi ]
        Mov ECx, 4
        !Repeat1:
        Mov Al, [ EDi ]
        RoL Ax, 2
        StoSB
        Loop !Repeat1
        Inc ESi
        Dec EBx
        JNZ !Repeat0
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bit_Add starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov EBx, Source_Size
          Mov ESi, Source
          Mov EDi, Destination
          @Repeat0:
          Mov Ah, [ ESi ]
          Mov ECx, 4
          @Repeat1:
          Mov Al, [ EDi ]
          RoL Ax, 2
          StoSB
          Loop @Repeat1
          Inc ESi
          Dec EBx
          JNZ @Repeat0
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bit_Add finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Source_Size
        LDs Si, Source
        LEs Di, Destination
        @Repeat0:
        Mov Ah, [ Ds:Si ]
        Mov Cx, 4
        @Repeat1:
        Mov Al, [ Es:Di ]
        RoL Ax, 1
        RoL Ax, 1
        StoSB
        Loop @Repeat1
        Inc Si
        Dec Bx
        JNZ @Repeat0
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Double_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bit_Add starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov EBx, Source_Size
          Mov RSi, Source
          Mov RDi, Destination
          @Repeat0:
          Mov Ah, [ RSi ]
          Mov RCx, 4
          @Repeat1:
          Mov Al, [ RDi ]
          RoL Ax, 2
          StoSB
          Loop @Repeat1
          Inc RSi
          Dec EBx
          JNZ @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 4 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 2 ) or ( Hold and $3 );
                Hold := Hold shr 2;
              End;
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_2_Bit_Add finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress 4 bit add.

    As previously defined.

***************************************)

    Procedure Decompress_4_Bit_Add( Var Source, Destination; Source_Size: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Quad_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bit_Add starting' );
       {$EndIf}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 2 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 4 ) or ( Hold and $F );
                Hold := Hold shr 4;
              End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bit_Add finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EBx, Source_Size
        Mov ESi, Source
        Mov EDi, Destination
        !Repeat0:
        Mov Ah, [ ESi ]
       {$IfNDef Faster}
        Mov ECx, 2
        !Repeat1:
        Mov Al, [ EDi ]
        RoL Ax, 4
        StoSB
        Loop !Repeat1
       {$Else}
        Mov Al, [ EDi ]
        RoL Ax, 4
        StoSB
        Mov Al, [ EDi ]
        RoL Ax, 4
        StoSB
       {$EndIf} {Faster}
        Inc ESi
        Dec EBx
        JNZ !Repeat0
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bit_Add starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov EBx, Source_Size
          Mov ESi, Source
          Mov EDi, Destination
          @Repeat0:
          Mov Ah, [ ESi ]
         {$IfNDef Faster}
          Mov ECx, 2
          @Repeat1:
          Mov Al, [ EDi ]
          RoL Ax, 4
          StoSB
          Loop @Repeat1
         {$Else}
          Mov Al, [ EDi ]
          RoL Ax, 4
          StoSB
          Mov Al, [ EDi ]
          RoL Ax, 4
          StoSB
         {$EndIf} {Faster}
          Inc ESi
          Dec EBx
          JNZ @Repeat0
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bit_Add finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Source_Size
        LDs Si, Source
        LEs Di, Destination
        @Repeat0:
        Mov Ah, [ Ds:Si ]
        Mov Cx, 2
        @Repeat1:
        Mov Al, [ Es:Di ]
        RoL Ax, 1
        RoL Ax, 1
        RoL Ax, 1
        RoL Ax, 1
        StoSB
        Loop @Repeat1
        Inc Si
        Dec Bx
        JNZ @Repeat0
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Destination_Map: Quad_Bit_Map absolute Destination;
        Indexer1,
        Indexer2: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bit_Add starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov EBx, Source_Size
          Mov RSi, Source
          Mov RDi, Destination
          @Repeat0:
          Mov Ah, [ RSi ]
         {$IfNDef Faster}
          Mov RCx, 2
          @Repeat1:
          Mov Al, [ RDi ]
          RoL Ax, 4
          StoSB
          Loop @Repeat1
         {$Else}
          Mov Al, [ RDi ]
          RoL Ax, 4
          StoSB
          Mov Al, [ RDi ]
          Rol Ax, 4
          StoSB
         {$EndIf}
          Inc RSi
          Dec EBx
          JNZ @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
        For Indexer1 := 1 to Source_Size do
          Begin
            Hold := Source_Map[ Indexer1 ];
            For Indexer2 := 2 downto 1 do
              Begin
                Destination_Map[ Indexer1, Indexer2 ] := ( Destination_Map[ Indexer1, Indexer2 ] shl 4 ) or ( Hold and $F );
                Hold := Hold shr 4;
              End;
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_4_Bit_Add finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get word.

    As previously defined.

***************************************)

    Function Get_Word( Var Data ): Word;
     {$IfNDef Optimize}
      Var
        WhatEver: Word absolute Data;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Word starting' );
       {$EndIf}
        Get_Word := WhatEver;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Word finished, result is', WhatEver );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Data
        MovZX EAx, word ptr [ ESi ]
      End;
     {$Else}
      Begin
        Asm
          Push EAx
          Mov EAx, Data
          Mov Ax, [ EAx ]
          Mov @Result, Ax
          Pop EAx
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Si, Data
        Mov Dx, 0
        Mov Ax, [ Es:Si ]
      End;
     {$Else}
      Var
        WhatEver: Word absolute Data;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Word starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Data
          Mov Ax, [ RAx ]
          Mov @Result, Ax
        End [ 'RAx' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Data
          LdRH R0, [ R0 ]
          StRH R0, __Result
        End [ 'R0' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
          LdRH W0, [ X0 ]
          StRH W0, __Result
        End [ 'X0' ];
       {$Else}
        Get_Word := WhatEver;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Word finished, result is', WhatEver );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get integer.

    As previously defined.

***************************************)

    Function Get_Integer( Var Data ): Regular_Integer;
     {$IfNDef Optimize}
      Var
        WhatEver: Regular_Integer absolute Data;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Integer starting' );
       {$EndIf}
        Get_Integer := WhatEver;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Integer finished, result is', WhatEver );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Data
        MovSX EAx, word ptr [ ESi ]
      End;
     {$Else}
      Begin
        Asm
          Push EAx
          Mov EAx, Data
          Mov Ax, [ EAx ]
          Mov @Result, Ax
          Pop EAx
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Si, Data
        Mov Ax, [ Es:Si ]
        CWD
      End;
     {$Else}
      Var
        WhatEver: Regular_Integer absolute Data;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Integer starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Data
          Mov Ax, [ RAx ]
          Mov @Result, Ax
        End [ 'RAx' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Data
          LdRSH R0, [ R0 ]
          StRH R0, __Result
        End [ 'R0' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Data
          LdRH W0, [ X0 ]
          StRH W0, __Result
        End [ 'X0' ];
       {$Else}
        Get_Integer := WhatEver;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Get_Integer finished, result is ', WhatEver );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Power.

    As previously defined.

***************************************)

    Function Power( Value1, Value2: Real_Type ): Real_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Power starting' );
       {$EndIf}
        Power := Exp( Ln( Value1 ) * Ln( Value2 ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Power finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Word alignment.

    As previously defined.

***************************************)

    Function Word_Alignment( Starting: LongInt ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Word_Alignment starting' );
       {$EndIf}
        Starting := Succ( Starting ) and $FFFFFFFE;
       { Set the return value }
        Word_Alignment := Starting;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Word_Alignment finished, result is', Starting );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Double word alignment.

    As previously defined.

***************************************)

    Function Double_Word_Alignment( Starting: LongInt ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Double_Word_Alignment starting' );
       {$EndIf}
        Starting := ( Starting + 3 ) and $FFFFFFFC;
       { Set the return value }
        Double_Word_Alignment := Starting;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Double_Word_Alignment finished, result is', Starting );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Picture core type - Change encoding.

    This function takes care of altering the
    encoding style of the object.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function Picture_Core_Type.Change_Encoding( New_Encoding_Style: Encoding_Type ): Integer_Type;
      Const
        Title = 'Picture_Core_Type.Change_Encoding';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCrC.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Change_Encoding := My_Result;
              Exit;
            End;
       { Change the encodeing }
        Image_Encoding_Style := New_Encoding_Style;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCrC.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Change_Encoding := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Decoder base type - Allocate Image.

    This function is called to allocate the image
    memory.  It MUST be overridden by descendent
    objects that call it.

*************************************************)

    Function Decoder_Base_Type.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decoder_Base_Type.Allocate_Image called!' );
       {$EndIf}
       { Set the return code }
        Allocate_Image := Invalid_Function;
      End;

(*************************************************

  Procedure:  Decoder base type - Write pixel.

    This procedure is called to write the pixel in
    the final image.  It may be overriden by the
    descendent objects as this routine does
    nothing.

*************************************************)

    Procedure Decoder_Base_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decoder_Base_Type.Write_Pixel called!' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Decoder base type - Write pixel byte.

    This procedure is called to write the pixel in
    the final image.  It may need to be overriden
    by descendent objects as it currently will
    only put out a gray scaled pixel.

*************************************************)

    Procedure Decoder_Base_Type.Write_Pixel_Byte( X, Y: LongInt; Value: Byte );
      Const
        Title = 'Decoder_Base_Type.Write_Pixel_Byte';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Write_Pixel( X, Y, Value, Value, Value, $FF );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Decoder base type - Write Row byte.

    This method puts a row into the image consisting of
    bytes values.

***********************************************************)

    Procedure Decoder_Base_Type.Write_Row_Byte( Var Bytes; Size, Row: Word );
      Const
        Title = 'Decoder_Base_Type.Write_Row_Byte';
      Var
        Byte_Array: Memory_Type absolute Bytes;
        Column: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting for row', Row );
       {$EndIf}
        Column := 1;
        For Column := 1 to Size do
          Write_Pixel_Byte( Column, Row, Byte_Array[ Column ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Decoder base type - Convert 1 bit Row.

    This method reads in a string of bytes and converts the
    bits into the image, one bit at a time.

***********************************************************)

    Procedure Decoder_Base_Type.Convert_1Bit_Row( Var Bytes; Size, Row: Word );
      Const
        Title = 'Decoder_Base_Type.Convert_1Bit_Row';
      Var
        Byte_Array: Memory_Type absolute Bytes;
        Column,
        Row_Indexer: Word_Type;
        Bit_Indexer: Word;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting for row', Row );
       {$EndIf}
        Column := 1;
        For Row_Indexer := 1 to Size do
          For Bit_Indexer := 0 to 7 do
            Begin
              If Byte_Array[ Row_Indexer ] and Bit1Mask[ Bit_Indexer ] = 0
                then
                  Value := 0
                else
                  Value := $FF;
              Write_Pixel_Byte( Column, Row, Value );
              Inc( Column );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Decoder base type - Flip bit line.

    This method reads takes in a line of bytes and
    inverses the bits.

*************************************************)

    Procedure Decoder_Base_Type.Flip_Bit_Line( Var Bytes: Memory_Type; Size: Word );
      Const
        Title = 'Decoder_Base_Type.Flip_Bit_Line';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Size do
          Bytes[ Indexer ] := not Bytes[ Indexer ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder base type - Load PackBits.

    This function reads into the buffer from the
    file using the packbits decompression stream.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Decoder_Base_Type.Load_PackBits( Var Input: File; Var Data; Block_Size: Word_Type ): Integer_Type;
      Const
        Title = 'Decoder_Base_Type.Load_PackBits';
      Var
        Bytes: Memory_Type absolute Data;
        My_Result: Integer_Type;
        Indexer,
        Counter: Word_Type;
        Control_Byte: ShortInt;
        Copy_Byte: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 1;
        Repeat
         { Read in the control byte }
          My_Result := File_Read( Input, Control_Byte, 1 );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
               {$EndIf}
                Load_PackBits := My_Result;
                Exit;
              End;
         { Check the control byte }
          Case Control_Byte of
            0 .. 127: { Positive value is a literal run }
              Begin
               { Convert short integer to a word }
                Counter := Control_Byte;
                Inc( Counter );
               { Check the range }
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Literal run:', Counter );
               {$EndIf}
                If Pred( Indexer + Counter ) > Block_Size
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Block_Size exceeded' );
                     {$EndIf}
                      Load_PackBits := Access_Violation;
                      Exit;
                    End;
               { Read in the run }
                My_Result := File_Read( Input, Bytes[ Indexer ], Counter );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                     {$EndIf}
                      Load_PackBits := My_Result;
                      Exit;
                    End;
               { Adjust Index for next code }
                Inc( Indexer, Counter );
              End;
            -127 .. -1: { Negative value is a repeating value }
              Begin
               { Convert short integer to a word }
                Counter := -Control_Byte;
                Inc( Counter );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Repeat run:', Counter );
               {$EndIf}
               { Read in the repeated value }
                My_Result := File_Read( Input, Copy_Byte, 1 );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                     {$EndIf}
                      Load_PackBits := My_Result;
                      Exit;
                    End;
               { Copy the value into the index }
               {$IfDef Old}
                While ( Counter > 0 ) and ( Indexer <= Block_Size ) do
                  Begin
                    Bytes[ Indexer ] := Copy_Byte;
                    Inc( Indexer );
                    Dec( Counter );
                  End;
               {$Else}
                If Pred( Indexer + Counter ) > Block_Size
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Block_Size exceeded' );
                     {$EndIf}
                      Load_PackBits := Access_Violation;
                      Exit;
                    End;
                FillChar( Bytes[ Indexer ], Counter, Copy_Byte );
                Inc( Indexer, Counter );
               {$EndIf}
              End;
            -128:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': No operation code encountered!' );
               {$EndIf}
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Invalid code!' );
               {$EndIf}
              End;
          End; {Case}
        Until ( Indexer > Block_Size ) or ( My_Result <> 0 );
       { Set return value }
        Load_PackBits := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Decoder base type - Read row of bits.

    This function reads the bits directly from the
    file and puts them in the image.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Decoder_Base_Type.Read_Row_Of_Bits( Var Infile: File; Row_Bytes, Row: Word ): Integer_Type;
      Const
        Title = 'Decoder_Base_Type.Read_Row_Of_Bits';
      Var
        Column,
        Indexer,
        Byte_Indexer: Word_Type;
        My_Result: Integer_Type;
        Value,
        Level: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up for the column }
        Column := 1;
       { For each column byte.. }
        For Indexer := 1 to Row_Bytes do
          Begin
           { Read in the byte }
            My_Result := File_Read( Infile, Value, 1 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_Row_Of_Bits := My_Result;
                  Exit;
                End;
           { For each bit of the byte... }
            For Byte_Indexer := 0 to 7 do
              Begin
               { Isolute the bit & Write appropriate value }
                If Value and Bit1Mask[ Byte_Indexer ] = 0
                  then
                    Level := 0
                  else
                    Level := $FF;
                Write_Pixel( Column, Row, Level, Level, Level, $FF );
               { Set up for the next column }
                Inc( Column );
              End;
          End;
       { Set the return code }
        Read_Row_Of_Bits := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Decoder base type - Read row of bits Inverse.

    This function reads the bits directly from the file and
    puts them in the image.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Decoder_Base_Type.Read_Row_Of_Bits_Inverse( Var Infile: File; Row_Bytes, Row: Word ): Integer_Type;
      Const
        Title = 'Decoder_Base_Type.Read_Row_Of_Bits_Inverse';
      Var
        Column,
        Indexer,
        Byte_Indexer: Word_Type;
        My_Result: Integer_Type;
        Value,
        Level: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up for the column }
        Column := 1;
       { For each column byte.. }
        For Indexer := 1 to Row_Bytes do
          Begin
           { Read in the byte }
            My_Result := File_Read( Infile, Value, 1 );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_Row_Of_Bits_Inverse := My_Result;
                  Exit;
                End;
           { For each bit of the byte... }
            For Byte_Indexer := 0 to 7 do
              Begin
               { Isolute the bit & Write appropriate value }
                If Value and Bit1Mask[ Byte_Indexer ] = 0
                  then
                    Level := $FF
                  else
                    Level := 0;
                Write_Pixel( Column, Row, Level, Level, Level, $FF );
               { Set up for the next column }
                Inc( Column );
              End;
          End;
       { Set the return code }
        Read_Row_Of_Bits_Inverse := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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
    WriteOut( 'PicRdCrC starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicRdCrC.Txt', 'Unit starting' );
   {$EndIf}
   { The unit depends on these sizes being consistant }
    If SizeOf( Byte ) <> 1
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Byte size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Byte size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicRdCrC: Byte size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Regular_Integer ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Regular_Integer size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Regular_Integer size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicRdCrC: Integer size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Word ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Word size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Word size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicRdCrC: Word size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( LongInt ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'LongInt size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'LongInt size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicRdCrC: LongInt size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicRdCrC started' );
   {$EndIf}
  End.


