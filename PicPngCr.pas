(*****************************************************************************

  Picture Png Core
    Unit version 2.12

  This unit contains common definitions and some base procedures for the
    Picture Read PNG units.

  Features:
    - Has extensive error detection and recovery.
    - Designed to also work with 16 bit memory limitations but this slows
      down the decoding a bit.

  Limitations:
    - The object defined is not complete and some methods while defined,
      must be overridden.

  Versions
    1.00 - Original version.
    1.01 - Updated code for tracing.
    2.00 - Updated unit to consolidate both versions into one single version.
    2.01 - Various code improvements.
    2.02 - Added Intel16 and Arm32 assembler code.
    2.03 - Minor changes for faster performance.
    2.10 - Added Arm 64-bit assembler code.
    2.11 - Various optimizations.
    2.12 - Altered code to use faster inline routines.

  Author:
    Paul Renaud - 2018-2026.

  Dedication:
    To my cousin Michael.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Delphi versions 4+
    Speed Pascal/2 versions 1.51+
    Turbo Pascal versions 6+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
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

Unit PicPngCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Const
     { These define the PNG image types }
      GrayScale_Type = 0;
      TrueColor_Type = 2;
      Indexed_Type = 3;
      GrayScale_Alpha_Type = 4;
      TrueColor_Alpha_Type = 6;

     { These define the interlace methods }
      No_Interlace = 0;
      Adam7 = 1;

     { These are the chunk identifier types }
      IHDR = Ord( 'I' ) or ( Ord( 'H' ) shl 8 ) or ( Ord( 'D' ) shl 16 ) or ( Ord( 'R' ) shl 24 );
      PLTE = Ord( 'P' ) or ( Ord( 'L' ) shl 8 ) or ( Ord( 'T' ) shl 16 ) or ( Ord( 'E' ) shl 24 );
      IDAT = Ord( 'I' ) or ( Ord( 'D' ) shl 8 ) or ( Ord( 'A' ) shl 16 ) or ( Ord( 'T' ) shl 24 );
      IEND = Ord( 'I' ) or ( Ord( 'E' ) shl 8 ) or ( Ord( 'N' ) shl 16 ) or ( Ord( 'D' ) shl 24 );
      bKGD = Ord( 'b' ) or ( Ord( 'K' ) shl 8 ) or ( Ord( 'G' ) shl 16 ) or ( Ord( 'D' ) shl 24 );
      tRNS = Ord( 't' ) or ( Ord( 'R' ) shl 8 ) or ( Ord( 'N' ) shl 16 ) or ( Ord( 'S' ) shl 24 );

     { These define the possible filter types for filter method 0 }
      Filter_None = 0;    { Recon( X ) := Filt( x ) No filter was applied }
      Filter_Sub = 1;     { Recon( X ) := Filt( X ) + Recon( a ) }
      Filter_Up = 2;      { Recon( X ) := Filt( X ) + Recon( B ) }
      Filter_Average = 3; { Recon( X ) := Filt( X ) + Floor( Recon( A ) + Recon( B ) ) / 2 }
      Filter_Paeth = 4;   { Recon( X ) := Filg( X ) + PaethPredictor( Recon( A ), Recon( B ), Recon( C ) ) }

    Type
     { These define parts of the PNG file - DO NOT CHANGE! }
      PNG_Header = packed Array[ 1 .. 8 ] of Byte;

     { This defines a chunk header - DO NOT CHANGE! }
      Chunk_Header = packed Record
                       Length,
                       Chunk_Type: LongInt;
                     End;

     { This defines a chunk ender }
      Chunk_Ender = LongInt;

     { This defines the IHDR chunk data - DO NOT CHANGE! }
      IHDR_Chunk_Type = packed Record
                          Width,
                          Height: LongInt;
                          Bit_Depth,
                          Color_Type,
                          Compression_Method,
                          Filter_Method,
                          Interlace_Method: Byte;
                        End;

     { These define various color structures - DO NOT CHANGE! }
      Two_Byte_Scale = packed Record
                         Scale,
                         Alpha: Byte;
                       End;

      Two_Word_Scale = packed Record
                         Scale,
                         Alpha: Word;
                       End;

      Three_Byte_Color = packed Record
                           Red,
                           Green,
                           Blue: Byte;
                         End;

      Three_Word_Color = packed Record
                           Red,
                           Green,
                           Blue: Word;
                         End;

      Four_Byte_Color = packed Record
                          Red,
                          Green,
                          Blue,
                          Alpha: Byte;
                        End;

      Four_Word_Color = packed Record
                          Red,
                          Green,
                          Blue,
                          Alpha: Word;
                        End;

     { These define arrays of common structures - DO NOT CHANGE! }
      PLTE_Chunk_Type = packed Array[ 0 .. 255 ] of Three_Byte_Color;

      Two_Byte_Scale_Array =
          packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( Two_Byte_Scale ) ) ] of Two_Byte_Scale;

      Two_Word_Scale_Array =
          packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( Two_Word_Scale ) ) ] of Two_Word_Scale;

      Three_Byte_Color_Array =
          packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( Three_Byte_Color ) ) ] of Three_Byte_Color;

      Three_Word_Color_Array =
          packed Array[ 0 .. Pred( Memory_Block_Limit div SizeOf( Three_Word_Color ) ) ] of Three_Word_Color;

      Four_Byte_Color_Array =
          packed Array[ 0 .. Pred ( Memory_Block_Limit div SizeOf( Four_Byte_Color ) ) ] of Four_Byte_Color;

      Four_Word_Color_Array =
          packed Array[ 0 .. Pred ( Memory_Block_Limit div SizeOf( Four_Word_Color ) ) ] of Four_Word_Color;

      Byte_Scale_Array = packed Array[ 0 .. Pred( Memory_Block_Limit ) ] of Byte;

      Word_Scale_Array = packed Array[ 0 .. Pred( Memory_Block_Limit div 2 ) ] of Word;

      Transparency_Chunk_Type = packed Array[ 0 .. 255 ] of Byte;

     { This defines the object used for decoding }
      PNG_Decode_Type = Object( Decoder_Base_Type )
                          Info: IHDR_Chunk_Type;
                          Transparent: Three_Word_Color;
                          Compressed: File;
                          Where_Row,
                          Row_Adjust,
                          Image_Height,
                          Where_Column,
                          Column_Adjust,
                          Number_Of_Rows,
                          Number_Of_Columns: Word;
                          Pass,
                          Palette_Size: Byte;
                          Use_Transparent: Boolean;
                          Function  Calculate_For_Pass: LongInt;
                          Function  Read_Unknown( Var Infile: File; Amount: LongInt ): Integer_Type;
                          Function  Read_IHDR( Var Infile: File; Amount: LongInt; Var Data: IHDR_Chunk_Type ): Integer_Type;
                          Function  Read_IDAT( Var Infile: File; Amount: LongInt; Var Progress: Word ): Integer_Type;
                          Function  Read_PLTE( Var Infile: File; Amount: LongInt ): Integer_Type;
                          Function  Read_TRNS( Var Infile: File; Amount: LongInt ): Integer_Type;
                          Function  Calculate_Bytes( Width, Bits_Per_Sample: Word ): Word;
                          Function  Pass_Calculate: Integer_Type;
                         { These methods may be overridden }
                          Function  Indexed_Read( Image: Pointer; Var Progress: Word ): Integer_Type; virtual;
                          Function  TrueColor_Alpha_Read( Image: Pointer; Var Progress: Word ): Integer_Type; virtual;
                          Function  TrueColor_Read( Image: Pointer; Var Progress: Word ): Integer_Type; virtual;
                          Function  GrayScale_Read( Image: Pointer; Var Progress: Word ): Integer_Type; virtual;
                          Function  GrayScale_Alpha_Read( Image: Pointer; Var Progress: Word ): Integer_Type; virtual;
                         { These methods must be overridden }
                          Procedure TrueColor_Alpha_Line8( Var Data: Four_Byte_Color_Array; Image: Pointer ); virtual;
                          Procedure TrueColor_Alpha_Line16( Var Data: Four_Word_Color_Array; Image: Pointer ); virtual;
                          Procedure TrueColor_Line8( Var Data: Three_Byte_Color_Array; Image: Pointer ); virtual;
                          Procedure TrueColor_Line16( Var Data: Three_Word_Color_Array; Image: Pointer ); virtual;
                          Function  GrayScale_Line8( Var Data: Byte_Scale_Array; Bytes_Per_Row: Word;
                                                     Image: Pointer ): Integer_Type; virtual;
                          Procedure GrayScale_Line16( Var Data: Word_Scale_Array; Image: Pointer ); virtual;
                          Procedure GrayScale_Alpha_Line8( Var Data: Two_Byte_Scale_Array; Image: Pointer ); virtual;
                          Procedure GrayScale_Alpha_Line16( Var Data: Two_Word_Scale_Array; Image: Pointer ); virtual;
                          Function  Indexed_Line8( Var Data: Byte_Scale_Array; Bytes_Per_Row: Word;
                                                   Image: Pointer ): Integer_Type; virtual;
                          Function  Read_BKGD( Var Infile: File; Amount: LongInt ): Integer_Type; virtual;
                          Procedure Palette_Convert( Var PLTE_Palette: PLTE_Chunk_Type ); virtual;
                          Procedure Set_Alphas( Var Alphas: Transparency_Chunk_Type; Amount: Word ); virtual;
                        End;

    Const
     { This defines the default PNG header }
      Default_Header: PNG_Header = ( $89, $50, $4E, $47, $0D, $0A, $1A, $0A );

(***************************************

  Function:  Translate data.

    This function sets things up for
    translating the data from the source
    data file to the destination file.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Translate_Data( Var Source, Destination: File ): Integer_Type;

(***************************************

  Function:  Paeth Predictor.

    This function returns one of the
    supplied bytes depending on
    proximity.

***************************************)

   Function PaethPredictor( a, b, c: Byte ): Byte;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define noErrorDialog}

   { Generates alternative Arm64 assembler code }
    {$UnDef Faster}
    {$Define Faster}

   { Turn off optimization to bypass error C1555 under Delphi }
    {$IfDef Delphi}
     {$Optimization Off}
    {$EndIf}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      Generate,
      Inflate,
      MemLock,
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
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

    Type
      WordArray8 = Array[ 1 .. 8 ] of Word;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Translate Data.

    As previously defined.

***************************************)

    Function Translate_Data( Var Source, Destination: File ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Translate_Data started' );
       {$EndIf}
        Translate_Data := File_Inflate( Source, Destination );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Translate_Data finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Paeth Predictor.

    As previously defined.

***************************************)

    Function PaethPredictor( a, b, c: Byte ): Byte;
      Var
        P,
        PA,
        PB,
        PC: Integer;
       {$IfDef SpeedPascal}
        My_Result: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PaethPredictor starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { p := ( A + b - c ) }
          MovZX RDx, A
          MovZX RBx, B
          MovZX RCx, C
          Add RDx, RBx
          Sub RDx, RCx
         { pa := abs( p - a ) }
          Mov RAx, RDx
          MovZX RBx, A
          Sub RAx, RBx
          JGE @Over1
          Neg RAx
          @Over1:
          Mov PA, Ax
         { pb := abs( p - b ) }
          Mov RAx, RDx
          MovZX RBx, B
          Sub RAx, RBx
          JGE @Over2
          Neg RAx
          @Over2:
          Mov PB, Ax
         { pc := abs( p - c ) }
          Mov RAx, RDx
          MovZX RBx, C
          Sub RAx, RBx
          JGE @Over3
          Neg RAx
          @Over3:
          Mov PC, Ax
         { if ( pa <= pb ) and ( pa <= pc ) then }
          Mov Ax, PA
          Cmp Ax, PB
          JG @Over4
          Cmp Ax, PC
          JG @Over4
         { PaethPredictor := a }
          Mov Al, A
          Jmp @Done
         { else if pb <= pc then }
          @Over4:
          Mov Ax, PB
          Cmp Ax, PC
          JG @Over5
         { PaethPredictor := b }
          Mov Al, B
          Jmp @Done
         { else PaethPredictor := c }
          @Over5:
          Mov Al, C
          @Done:
          Mov @Result, Al
        End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { p := ( A + b - c ) }
          MovZX EDx, byte ptr A
          MovZX EBx, byte ptr B
          MovZX ECx, byte ptr C
          Add EDx, EBx
          Sub EDx, ECx
         { pa := abs( p - a ) }
          Mov EAx, EDx
          MovZX EBx, byte ptr A
          Sub EAx, EBx
          JGE !Over1
          Neg EAx
          !Over1:
          Mov PA, Ax
         { pb := abs( p - b ) }
          Mov EAx, EDx
          MovZX EBx, byte ptr B
          Sub EAx, EBx
          JGE !Over2
          Neg EAx
          !Over2:
          Mov PB, Ax
         { pc := abs( p - c ) }
          Mov EAx, EDx
          MovZX EBx, byte ptr C
          Sub EAx, EBx
          JGE !Over3
          Neg EAx
          !Over3:
          Mov PC, Ax
         { if ( pa <= pb ) and ( pa <= pc ) then }
          Mov Ax, PA
          Cmp Ax, PB
          JG !Over4
          Cmp Ax, PC
          JG !Over4
         { PaethPredictor := a }
          Mov Al, A
          Jmp !Done
         { else if pb <= pc then }
          !Over4:
          Mov Ax, PB
          Cmp Ax, PC
          JG !Over5
         { PaethPredictor := b }
          Mov Al, B
          Jmp !Done
         { else PaethPredictor := c }
          !Over5:
          Mov Al, C
          !Done:
          Mov My_Result, Al
        End;
        PaethPredictor := My_Result;
       {$Else}
        Asm
          PushAD
         { p := ( A + b - c ) }
          MovZX EDx, A
          MovZX EBx, B
          MovZX ECx, C
          Add EDx, EBx
          Sub EDx, ECx
         { pa := abs( p - a ) }
          MovZX EBx, A
          Mov EAx, EDx
          Sub EAx, EBx
          JGE @Over1
          Neg EAx
          @Over1:
          Mov PA, Ax
         { pb := abs( p - b ) }
          MovZX EBx, B
          Mov EAx, EDx
          Sub EAx, EBx
          JGE @Over2
          Neg EAx
          @Over2:
          Mov PB, Ax
         { pc := abs( p - c ) }
          MovZX EBx, C
          Mov EAx, EDx
          Sub EAx, EBx
          JGE @Over3
          Neg EAx
          @Over3:
          Mov PC, Ax
         { if ( pa <= pb ) and ( pa <= pc ) then }
          Mov Ax, PA
          Mov Bx, PB
          Mov Cx, PC
          Cmp Ax, Bx
          JG @Over4
          Cmp Ax, Cx
          JG @Over4
         { PaethPredictor := a }
          Mov Al, A
          Jmp @Done
         { else if pb <= pc then }
          @Over4:
          Cmp Bx, Cx
          JG @Over5
         { PaethPredictor := b }
          Mov Al, B
          Jmp @Done
         { else PaethPredictor := c }
          @Over5:
          Mov Al, C
          @Done:
          Mov @Result, Al
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* p := ( A + b - c ) *)
          LdRB R0, A
          LdRB R1, B
          LdRB R2, C
          Add R3, R0, R1
          Sub R3, R3, R2
         (* pa := abs( p - a ) *)
          SubS R4, R3, R0
          RSbMi R4, R4, #0
         (* pb := abs( p - b ) *)
          SubS R5, R3, R1
          RSbMi R5, R5, #0
         (* pc := abs( p - c ) *)
          SubS R6, R3, R2
          RSbMi R6, R6, #0
         (* if ( pa <= pb ) and ( pa <= pc ) then *)
          Cmp R4, R5
          BGt .LOver
          Cmp R4, R6
          BGt .LOver
         (* PaethPredictor := a *)
          StRB R0, __Result
          B .LDone
         (* else if pb <= pc then *)
          .LOver:
          Cmp R5, R6
          StRLEB R1, __Result
          StRGtB R2, __Result
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
         (* p := ( A + b - c ) *)
          LdRB W0, A
          LdRB W1, B
          LdRB W2, C
          Add W3, W0, W1
          Sub W3, W3, W2
         (* pa := abs( p - a ) *)
          SubS W4, W3, W0
          CNeg W4, W4, Mi
         (* pb := abs( p - b ) *)
          SubS W5, W3, W1
          CNeg W5, W5, Mi
         (* pc := abs( p - c ) *)
          SubS W6, W3, W2
          CNeg W6, W6, Mi
         (* if ( pa <= pb ) and ( pa <= pc ) then *)
          Cmp W4, W5
          B.Gt .LOver4
          Cmp W4, W6
          B.Gt .LOver4
         (* PaethPredictor := a *)
          StRB W0, __Result
          B .LDone
         (* else if pb <= pc then *)
          .LOver4:
          Cmp W5, W6
          B.Gt .LOver5
          StRB W1, __Result
          B .LDone
          .LOver5:
          StRB W2, __Result
          .LDone:
        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
{$Else}
        Asm
         (* p := ( A + b - c ) *)
          LdRB W0, A
          LdRB W1, B
          LdRB W2, C
          Add W3, W0, W1
          Sub W3, W3, W2
         (* pa := abs( p - a ) *)
          SubS W4, W3, W0
          CNeg W4, W4, Mi
         (* pb := abs( p - b ) *)
          SubS W5, W3, W1
          CNeg W5, W5, Mi
         (* pc := abs( p - c ) *)
          SubS W6, W3, W2
          CNeg W6, W6, Mi
         (* if ( pa <= pb ) and ( pa <= pc ) then *)
          Cmp W4, W5
          B.Gt .LOver4
          Cmp W4, W6
         (* PaethPredictor := a *)
          B.LE .LDone
         (* else if pb <= pc then *)
          .LOver4:
          Cmp W5, W6
          B.Gt .LOver5
         (* PaethPredictor := b *)
          Mov W0, W1
          B .LDone
         (* else PaethPredictor := c *)
          .LOver5:
          Mov W0, W2
          .LDone:
          StRB W0, __Result
        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
{$EndIf}
       {$Else}
       {$IfDef Intel16}
        Asm
         { p := ( A + b - c ) }
          Mov Dl, A
          Mov Bl, B
          Mov Cl, C
          XOr Dh, Dh
          XOr Bh, Bh
          XOr Ch, Ch
          Add Dx, Bx
          Sub Dx, Cx
         { pa := abs( p - a ) }
          Mov Bl, A
          XOr Bh, Bh
          Mov Ax, Dx
          Sub Ax, Bx
          JGE @Over1
          Neg Ax
          @Over1:
          Mov PA, Ax
         { pb := abs( p - b ) }
          Mov Bl, B
          XOr Bh, Bh
          Mov Ax, Dx
          Sub Ax, Bx
          JGE @Over2
          Neg Ax
          @Over2:
          Mov PB, Ax
         { pc := abs( p - c ) }
          Mov Bl, C
          XOr Bh, Bh
          Mov Ax, Dx
          Sub Ax, Bx
          JGE @Over3
          Neg Ax
          @Over3:
          Mov PC, Ax
         { if ( pa <= pb ) and ( pa <= pc ) then }
          Mov Ax, PA
          Mov Bx, PB
          Mov Cx, PC
          Cmp Ax, Bx
          JG @Over4
          Cmp Ax, Cx
          JG @Over4
         { PaethPredictor := a }
          Mov Al, A
          Jmp @Done
         { else if pb <= pc then }
          @Over4:
          Cmp Bx, Cx
          JG @Over5
         { PaethPredictor := b }
          Mov Al, B
          Jmp @Done
         { else PaethPredictor := c }
          @Over5:
          Mov Al, C
          @Done:
          Mov @Result, Al
        End;
       {$Else}
       { a = left, b = above, c = upper leftshift }
        p := ( A + b - c ); { initial estimate }
        pa := abs( p - a ); { distances to a, b, c }
        pb := abs( p - b );
        pc := abs( p - c );
       { return nearest of a,b,c,
         breaking ties in order a,b,c. }
        if ( pa <= pb ) and ( pa <= pc )
          then
            PaethPredictor := a
          else
            if pb <= pc
              then
                PaethPredictor := b
              else
                PaethPredictor := c;
       {$EndIf} {Intel16}
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PaethPredictor finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add Bytes 4.

    This procedure adds elements of two
    colors.

***************************************)

    Procedure Add_Bytes4( A, B: Four_Byte_Color; Var Result: Four_Byte_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Bytes4 starting' );
       {$EndIf}
       {$IfDef Intel32}
        Asm
         {$IfDef SpeedPascal}
          Mov Al, A.Four_Byte_Color.Red
          Mov Cl, A.Four_Byte_Color.Blue
          Mov Bl, A.Four_Byte_Color.Green
          Mov Dl, A.Four_Byte_Color.Alpha
          Mov EDi, Result
          Add Al, B.Four_Byte_Color.Red
          Add Cl, B.Four_Byte_Color.Blue
          Add Bl, B.Four_Byte_Color.Green
          Add Dl, B.Four_Byte_Color.Alpha
          Mov [ EDi ].Four_Byte_Color.Red, Al
          Mov [ EDi ].Four_Byte_Color.Blue, Cl
          Mov [ EDi ].Four_Byte_Color.Green, Bl
          Mov [ EDi ].Four_Byte_Color.Alpha, Dl
         {$Else}
          PushAD
          Mov Al, A.Red
          Mov Cl, A.Blue
          Mov Bl, A.Green
          Mov Dl, A.Alpha
          Mov EDi, Result
          Add Al, B.Red
          Add Cl, B.Blue
          Add Bl, B.Green
          Add Dl, B.Alpha
          Mov [ EDi ].Four_Byte_Color.Red, Al
          Mov [ EDi ].Four_Byte_Color.Blue, Cl
          Mov [ EDi ].Four_Byte_Color.Green, Bl
          Mov [ EDi ].Four_Byte_Color.Alpha, Dl
          PopAD
         {$EndIf} {SP}
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          MovD Xmm0, A
          MovD Xmm1, B
          Mov RAx, Result
          PAddB Xmm0, Xmm1
          MovD dword ptr [ RAx ], Xmm0
        End [ 'RAx', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel16}
        Asm
          LEs Di, Result
          Mov Al, A.Red
          Mov Cl, A.Blue
          Mov Bl, A.Green
          Mov Dl, A.Alpha
          Add Al, B.Red
          Add Cl, B.Blue
          Add Bl, B.Green
          Add Dl, B.Alpha
          Mov [ Es:Di ].Four_Byte_Color.Red, Al
          Mov [ Es:Di ].Four_Byte_Color.Blue, Cl
          Mov [ Es:Di ].Four_Byte_Color.Green, Bl
          Mov [ Es:Di ].Four_Byte_Color.Alpha, Dl
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRB R1, A.Red
          LdRB R2, B.Red
          LdRB R3, A.Blue
          LdRB R4, B.Blue
          LdRB R5, A.Green
          LdRB R6, B.Green
          LdRB R7, A.Alpha
          LdRB R8, B.Alpha
          LdR R0, Result
          Add R1, R1, R2
          Add R3, R3, R4
          Add R5, R5, R6
          Add R7, R7, R8
          StRB R1, [ R0, Four_Byte_Color.Red ]
          StRB R3, [ R0, Four_Byte_Color.Blue ]
          StRB R5, [ R0, Four_Byte_Color.Green ]
          StRB R7, [ R0, Four_Byte_Color.Alpha ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef Faster}
        Asm
          LdR S0, A
          LdR S1, B
          LdR X0, Result
         {$IfDef Neon}
          Add V0.8B, V0.8B, V1.8B
         {$Else}
          .Long 0x0E218400  (* Add V0.8B,V0.8B,V1.8B *)
         {$EndIf}
          StR S0, [ X0 ]
        End [ 'X0', 'S0', 'S1', 'Q0', 'Q1' ];
       {$Else}
        Asm
          LdRB W1, A.Red
          LdRB W2, B.Red
          LdRB W3, A.Blue
          LdRB W4, B.Blue
          LdRB W5, A.Green
          LdRB W6, B.Green
          LdRB W7, A.Alpha
          LdRB W8, B.Alpha
          LdR X0, Result
          Add W1, W1, W2
          Add W3, W3, W4
          Add W5, W5, W6
          Add W7, W7, W8
          StRB W1, [ X0, Four_Byte_Color.Red ]
          StRB W3, [ X0, Four_Byte_Color.Blue ]
          StRB W5, [ X0, Four_Byte_Color.Green ]
          StRB W7, [ X0, Four_Byte_Color.Alpha ]
        End [ 'X0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Byte( A.Red + B.Red );
            Blue := Byte( A.Blue + B.Blue );
            Green := Byte( A.Green + B.Green );
            Alpha := Byte( A.Alpha + B.Alpha );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Bytes4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Average Bytes 4.

    This procedure averages the elements
    of three colors.

***************************************)

    Procedure Average_Bytes4( I, A, B: Four_Byte_Color; Var Result: Four_Byte_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Bytes4 starting' );
       {$EndIf}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EDi, Result
         { Red }
          Mov Al, A.Four_Byte_Color.Red
          Add Al, B.Four_Byte_Color.Red
          RCR Al, 1
          Add Al, I.Four_Byte_Color.Red
          Mov [ EDi ].Four_Byte_Color.Red, Al
         { Blue }
          Mov Al, A.Four_Byte_Color.Blue
          Add Al, B.Four_Byte_Color.Blue
          RCR Al, 1
          Add Al, I.Four_Byte_Color.Blue
          Mov [ EDi ].Four_Byte_Color.Blue, Al
         { Green }
          Mov Al, A.Four_Byte_Color.Green
          Add Al, B.Four_Byte_Color.Green
          RCR Al, 1
          Add Al, I.Four_Byte_Color.Green
          Mov [ EDi ].Four_Byte_Color.Green, Al
         { Alpha }
          Mov Al, A.Four_Byte_Color.Alpha
          Add Al, B.Four_Byte_Color.Alpha
          RCR Al, 1
          Add Al, I.Four_Byte_Color.Alpha
          Mov [ EDi ].Four_Byte_Color.Alpha, Al
        End;
       {$Else}
        Asm
          Push EDi
          Push EAx
          Push EBx
          Mov Al, A.Red
          Mov Ah, A.Blue
          Mov Bl, A.Green
          Mov Bh, A.Alpha
          Mov EDi, Result
          Add Al, B.Red
          RCR Al, 1
          Add Ah, B.Blue
          RCR Ah, 1
          Add Bl, B.Green
          RCR Bl, 1
          Add Bh, B.Alpha
          RCR Bh, 1
          Add Al, I.Red
          Add Ah, I.Blue
          Add Bl, I.Green
          Add Bh, I.Alpha
          Mov [ EDi ].Four_Byte_Color.Red, Al
          Mov [ EDi ].Four_Byte_Color.Blue, Ah
          Mov [ EDi ].Four_Byte_Color.Green, Bl
          Mov [ EDi ].Four_Byte_Color.Alpha, Bh
          Pop EBx
          Pop EAx
          Pop EDi
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov Al, A.Red
          Mov Ah, A.Blue
          Mov Bl, A.Green
          Mov Bh, A.Alpha
          Mov RCx, Result
          Add Al, B.Red
          RCR Al, 1
          Add Ah, B.Blue
          RCR Ah, 1
          Add Bl, B.Green
          RCR Bl, 1
          Add Bh, B.Alpha
          RCR Bh, 1
          Add Al, I.Red
          Add Ah, I.Blue
          Add Bl, I.Green
          Add Bh, I.Alpha
          Mov [ RCx ].Four_Byte_Color.Red, Al
          Mov [ RCx ].Four_Byte_Color.Blue, Ah
          Mov [ RCx ].Four_Byte_Color.Green, Bl
          Mov [ RCx ].Four_Byte_Color.Alpha, Bh
        End [ 'RAx', 'RBx', 'RCx' ];
(*
 works but is slower
        Asm
          PMovZXBD Xmm0, A
          PMovZXBD Xmm1, B
          PMovZXBD Xmm2, I
          Mov RCx, Result
          PAddD Xmm0, Xmm1
          PSRAD Xmm0, 1
          PAddD Xmm0, Xmm2
          PExtrB [ RCx ].Four_Byte_Color.Red, Xmm0, 0
          PExtrB [ RCx ].Four_Byte_Color.Green, Xmm0, 4
          PExtrB [ RCx ].Four_Byte_Color.Blue, Xmm0, 8
          PExtrB [ RCx ].Four_Byte_Color.Alpha, Xmm0, 12
        End [ 'RCx', 'Xmm0', 'Xmm1', 'Xmm2' ];
doesn't work right
        Asm
          MovD Xmm0, A
          MovD Xmm1, B
          MovD Xmm2, I
          Mov RCx, Result
          PAvgB Xmm0, Xmm1
          PAddB Xmm0, Xmm2
          MovD [ RCx ], Xmm0
        End [ 'RCx', 'Xmm0', 'Xmm1', 'Xmm2' ];
*)
       {$Else}
       {$IfDef Intel16}
        Asm
          LEs Di, Result
         { Red }
          Mov Al, A.Red
          Add Al, B.Red
          RCR Al, 1
          Add Al, I.Red
          Mov [ Es:Di ].Four_Byte_Color.Red, Al
         { Blue }
          Mov Al, A.Blue
          Add Al, B.Blue
          RCR Al, 1
          Add Al, I.Blue
          Mov [ Es:Di ].Four_Byte_Color.Blue, Al
         { Green }
          Mov Al, A.Green
          Add Al, B.Green
          RCR Al, 1
          Add Al, I.Green
          Mov [ Es:Di ].Four_Byte_Color.Green, Al
         { Alpha }
          Mov Al, A.Alpha
          Add Al, B.Alpha
          RCR Al, 1
          Add Al, I.Alpha
          Mov [ Es:Di ].Four_Byte_Color.Alpha, Al
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Result
         (* Red *)
          LdRB R1, A.Red
          LdRB R2, B.Red
          LdRB R3, I.Red
          Add R1, R1, R2
          Add R2, R3, R1, ASR #1
          StRB R2, [ R0, Four_Byte_Color.Red ]
         (* Blue *)
          LdRB R1, A.Blue
          LdRB R2, B.Blue
          LdRB R3, I.Blue
          Add R1, R1, R2
          Add R2, R3, R1, ASR #1
          StRB R2, [ R0, Four_Byte_Color.Blue ]
         (* Green *)
          LdRB R1, A.Green
          LdRB R2, B.Green
          LdRB R3, I.Green
          Add R1, R1, R2
          Add R2, R3, R1, ASR #1
          StRB R2, [ R0, Four_Byte_Color.Green ]
         (* Alpha *)
          LdRB R1, A.Alpha
          LdRB R2, B.Alpha
          LdRB R3, I.Alpha
          Add R1, R1, R2
          Add R2, R3, R1, ASR #1
          StRB R2, [ R0, Four_Byte_Color.Alpha ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef Faster}
        Asm
          LdR S0, A
          LdR S1, B
          LdR S2, I
          LdR X0, Result
         {$IfDef Neon}
          UHAdd V0.8B V0.8B, V1.8B
          Add V0.8B, V0.8B, V2.8B
         {$Else}
          .Long 0x2E210400  (* UHAdd V0.8B,V0.8B,V1.8B *)
          .Long 0x0E228400  (* Add V0.8B,V0.8B,V2.8B *)
         {$EndIf}
          StR S0, [ X0 ]
        End [ 'X0', 'S0', 'S1', 'S2', 'Q0', 'Q1', 'Q2' ];
       {$Else}
        Asm
         (* Red *)
          LdRB W1, A.Red
          LdRB W2, B.Red
          LdRB W3, I.Red
          LdR X0, Result
          Add W1, W1, W2
          Add W2, W3, W1, ASR #1
          StRB W2, [ X0, Four_Byte_Color.Red ]
         (* Blue *)
          LdRB W1, A.Blue
          LdRB W2, B.Blue
          LdRB W3, I.Blue
          Add W1, W1, W2
          Add W2, W3, W1, ASR #1
          StRB W2, [ X0, Four_Byte_Color.Blue ]
         (* Green *)
          LdRB W1, A.Green
          LdRB W2, B.Green
          LdRB W3, I.Green
          Add W1, W1, W2
          Add W2, W3, W1, ASR #1
          StRB W2, [ X0, Four_Byte_Color.Green ]
         (* Alpha *)
          LdRB W1, A.Alpha
          LdRB W2, B.Alpha
          LdRB W3, I.Alpha
          Add W1, W1, W2
          Add W2, W3, W1, ASR #1
          StRB W2, [ X0, Four_Byte_Color.Alpha ]
        End [ 'X0', 'W1', 'W2', 'W3' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Byte( I.Red + ( ( A.Red + B.Red ) shr 1 ) );
            Blue := Byte( I.Blue + ( ( A.Blue + B.Blue ) shr 1 ) );
            Green := Byte( I.Green + ( ( A.Green + B.Green ) shr 1 ) );
            Alpha := Byte( I.Alpha + ( ( A.Alpha + B.Alpha ) shr 1 ) );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Bytes4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Paeth Bytes 4.

    This procedure predicts the elements
    using four colors.

***************************************)

    Procedure Paeth_Bytes4( I, A, B, C: Four_Byte_Color; Var Result: Four_Byte_Color );
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Bytes4 starting' );
       {$EndIf}
        With Result do
          Begin
            Red := Byte( I.Red + PaethPredictor( A.Red, B.Red, C.Red ) );
            Blue := Byte( I.Blue + PaethPredictor( A.Blue, B.Blue, C.Blue ) );
            Green := Byte( I.Green + PaethPredictor( A.Green, B.Green, C.Green ) );
            Alpha := Byte( I.Alpha + PaethPredictor( A.Alpha, B.Alpha, C.Alpha ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Bytes4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add Words 4.

    This procedure adds the elements of
    two colors.

***************************************)

    Procedure Add_Words4( A, B: Four_Word_Color; Var Result: Four_Word_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Words4 starting' );
       {$EndIf}
       {$IfDef Intel32}
        Asm
         {$IfDef SpeedPascal}
          Mov Ax, A.Four_Word_Color.Red
          Mov Bx, A.Four_Word_Color.Blue
          Mov Cx, A.Four_Word_Color.Green
          Mov Dx, A.Four_Word_Color.Alpha
          Mov EDi, Result
          Add Ax, B.Four_Word_Color.Red
          Add Bx, B.Four_Word_Color.Blue
          Add Cx, B.Four_Word_Color.Green
          Add Dx, B.Four_Word_Color.Alpha
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          XOr Dl, Dl
          Mov [ EDi ].Four_Word_Color.Red, Ax
          Mov [ EDi ].Four_Word_Color.Blue, Bx
          Mov [ EDi ].Four_Word_Color.Green, Cx
          Mov [ EDi ].Four_Word_Color.Alpha, Dx
         {$Else}
          PushAD
          Mov Ax, A.Red
          Mov Bx, A.Blue
          Mov Cx, A.Green
          Mov Dx, A.Alpha
          Mov EDi, Result
          Add Ax, B.Red
          Add Bx, B.Blue
          Add Cx, B.Green
          Add Dx, B.Alpha
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          XOr Dl, Dl
          Mov [ EDi ].Four_Word_Color.Red, Ax
          Mov [ EDi ].Four_Word_Color.Blue, Bx
          Mov [ EDi ].Four_Word_Color.Green, Cx
          Mov [ EDi ].Four_Word_Color.Alpha, Dx
          PopAD
         {$EndIf} {SP}
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov RAx, $FF00FF00FF00FF00
          MovQ Xmm0, A
          MovQ Xmm1, B
          MovQ Xmm2, RAx
          PAddW Xmm0, Xmm1
          Mov RCx, Result
          PAnd Xmm0, Xmm2
          MovQ [ RCx ], Xmm0
        End [ 'RAx', 'RCx', 'Xmm0', 'Xmm1', 'Xmm2' ];
       {$Else}
       {$IfDef Intel16}
        Asm
          Mov Ax, A.Red
          Mov Bx, A.Blue
          Mov Cx, A.Green
          Mov Dx, A.Alpha
          Add Ax, B.Red
          Add Bx, B.Blue
          Add Cx, B.Green
          Add Dx, B.Alpha
          LEs Di, Result
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          XOr Dl, Dl
          Mov [ Es:Di ].Four_Word_Color.Red, Ax
          Mov [ Es:Di ].Four_Word_Color.Blue, Bx
          Mov [ Es:Di ].Four_Word_Color.Green, Cx
          Mov [ Es:Di ].Four_Word_Color.Alpha, Dx
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Result
         (* Red *)
          LdRH R1, A.Red
          LdRH R2, B.Red
          Add R3, R1, R2
          And R3, R3, #0xFF00
          StRH R3, [ R0, Four_Word_Color.Red ]
         (* Blue *)
          LdRH R1, A.Blue
          LdRH R2, B.Blue
          Add R3, R1, R2
          And R3, R3, #0xFF00
          StRH R3, [ R0, Four_Word_Color.Blue ]
         (* Green *)
          LdRH R1, A.Green
          LdRH R2, B.Green
          Add R3, R1, R2
          And R3, R3, #0xFF00
          StRH R3, [ R0, Four_Word_Color.Green ]
         (* Alpha *)
          LdRH R1, A.Alpha
          LdRH R2, B.Alpha
          Add R3, R1, R2
          And R3, R3, #0xFF00
          StRH R3, [ R0, Four_Word_Color.Alpha ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef Faster}
        Asm
          LdR D0, A
          LdR D1, B
          LdR X0, Result
         {$IfDef Neon}
          Add V0.4H, V0.4H, V1.4H
          Bic V0.4H, #0x00FF
         {$Else}
          .Long 0x0E618400  (* Add V0.4H,V0.4H,V1.4H *)
          .Long 0x2F0797E0  (* Bic V0.4H,#0x00FF *)
         {$EndIf}
          StR D0, [ X0 ]
        End [ 'X0', 'Q0', 'Q1' ];
       {$Else}
        Asm
          LdR X0, Result
         (* Red *)
          LdRH W1, A.Red
          LdRH W2, B.Red
         (* Blue *)
          LdRH W3, A.Blue
          LdRH W4, B.Blue
         (* Green *)
          LdRH W5, A.Green
          LdRH W6, B.Green
         (* Alpha *)
          LdRH W7, A.Alpha
          LdRH W8, B.Alpha
          Add W1, W1, W2
          Add W3, W3, W4
          Add W5, W5, W6
          Add W7, W7, W8
          And W1, W1, #0xFF00
          And W3, W3, #0xFF00
          And W5, W5, #0xFF00
          And W7, W7, #0xFF00
          StRH W1, [ X0, Four_Word_Color.Red ]
          StRH W3, [ X0, Four_Word_Color.Blue ]
          StRH W5, [ X0, Four_Word_Color.Green ]
          StRH W7, [ X0, Four_Word_Color.Alpha ]
        End [ 'X0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Word( ( Hi( A.Red ) + Hi( B.Red ) ) shl 8 );
            Blue := Word( ( Hi( A.Blue ) + Hi( B.Blue ) ) shl 8 );
            Green := Word( ( Hi( A.Green ) + Hi( B.Green ) ) shl 8 );
            Alpha := Word( ( Hi( A.Alpha ) + Hi( B.Alpha ) ) shl 8 );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Words4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Average Words 4.

    This procedure averages the elements
    of three colors.

***************************************)

    Procedure Average_Words4( I, A, B: Four_Word_Color; Var Result: Four_Word_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Words4 starting' );
       {$EndIf}
       {$IfDef Intel32}
        Asm
         {$IfDef SpeedPascal}
          Mov EDi, Result
         { Do Red }
          Mov Ax, A.Four_Word_Color.Red
          Mov Bx, B.Four_Word_Color.Red
          Mov Cx, I.Four_Word_Color.Red
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Red, Ax
         { Do Blue }
          Mov Ax, A.Four_Word_Color.Blue
          Mov Bx, B.Four_Word_Color.Blue
          Mov Cx, I.Four_Word_Color.Blue
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Blue, Ax
         { Do Green }
          Mov Ax, A.Four_Word_Color.Green
          Mov Bx, B.Four_Word_Color.Green
          Mov Cx, I.Four_Word_Color.Green
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Green, Ax
         { Do Alpha }
          Mov Ax, A.Four_Word_Color.Alpha
          Mov Bx, B.Four_Word_Color.Alpha
          Mov Cx, I.Four_Word_Color.Alpha
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Alpha, Ax
         {$Else}
          Push EAx
          Push EBx
          Push ECx
          Push EDi
          Mov EDi, Result
         { Do Red }
          Mov Ax, A.Red
          Mov Bx, B.Red
          Mov Cx, I.Red
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Red, Ax
         { Do Blue }
          Mov Ax, A.Blue
          Mov Bx, B.Blue
          Mov Cx, I.Blue
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Blue, Ax
         { Do Green }
          Mov Ax, A.Green
          Mov Bx, B.Green
          Mov Cx, I.Green
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Green, Ax
         { Do Alpha }
          Mov Ax, A.Alpha
          Mov Bx, B.Alpha
          Mov Cx, I.Alpha
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ EDi ].Four_Word_Color.Alpha, Ax
          Pop EDi
          Pop ECx
          Pop EBx
          Pop EAx
         {$EndIf} {SP}
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov RDx, Result
          MovQ Xmm0, A
          MovQ Xmm1, B
          MovQ Xmm2, I
          PSRLW Xmm0, 8
          PSRLW Xmm1, 8
          PSRLW Xmm2, 8
          PAddW Xmm0, Xmm1
          PSRLW Xmm0, 1
          PAddW Xmm0, Xmm2
          PSLLW Xmm0, 8
          MovQ [ RDx ], Xmm0
        End [ 'RDx', 'Xmm0', 'Xmm1', 'Xmm2' ];
       {$Else}
       {$IfDef Intel16}
        Asm
          LEs Di, Result
          Mov Cx, 8
         { Do Red }
          Mov Ax, A.Red
          Mov Bx, B.Red
          Mov Cx, I.Red
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ Es:Di ].Four_Word_Color.Red, Ax
         { Do Blue }
          Mov Ax, A.Blue
          Mov Bx, B.Blue
          Mov Cx, I.Blue
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ Es:Di ].Four_Word_Color.Blue, Ax
         { Do Green }
          Mov Ax, A.Green
          Mov Bx, B.Green
          Mov Cx, I.Green
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ Es:Di ].Four_Word_Color.Green, Ax
         { Do Alpha }
          Mov Ax, A.Alpha
          Mov Bx, B.Alpha
          Mov Cx, I.Alpha
          Add Ah, Bh
          RCR Ah, 1
          Add Ah, Ch
          XOr Al, Al
          Mov [ Es:Di ].Four_Word_Color.Alpha, Ax
        End;
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'PicPngCr-b ' );
        Asm
          LdR R0, Result
         (* Red *)
          LdRH R1, A.Red
          LdRH R2, B.Red
          LdRH R3, I.Red
          LSR R1, R1, #8
          LSR R3, R3, #8
          Add R1, R1, R2, LSR #8
          Add R1, R3, R1, LSR #1
          LSL R1, R1, #8
          StRH R1, [ R0, Four_Word_Color.Red ]
         (* Blue *)
          LdRH R1, A.Blue
          LdRH R2, B.Blue
          LdRH R3, I.Blue
          LSR R1, R1, #8
          LSR R3, R3, #8
          Add R1, R1, R2, LSR #8
          Add R1, R3, R1, LSR #1
          LSL R1, R1, #8
          StRH R1, [ R0, Four_Word_Color.Blue ]
         (* Green *)
          LdRH R1, A.Green
          LdRH R2, B.Green
          LdRH R3, I.Green
          LSR R1, R1, #8
          LSR R3, R3, #8
          Add R1, R1, R2, LSR #8
          Add R1, R3, R1, LSR #1
          LSL R1, R1, #8
          StRH R1, [ R0, Four_Word_Color.Green ]
         (* Alpha *)
          LdRH R1, A.Alpha
          LdRH R2, B.Alpha
          LdRH R3, I.Alpha
          LSR R1, R1, #8
          LSR R3, R3, #8
          Add R1, R1, R2, LSR #8
          Add R1, R3, R1, LSR #1
          LSL R1, R1, #8
          StRH R1, [ R0, Four_Word_Color.Alpha ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef Faster}
        Asm
          LdR D0, A
          LdR D1, B
          LdR D2, I
         {$IfDef Neon}
          BiC V0.4H, #0x00FF
          BiC V1.4H, #0x00FF
          BiC V2.4H, #0x00FF
          UHAdd V0.4H, V0.4H, V1.4H
          LdR X0, Result
          Add V0.4H, V0.4H, V2.4H
         {$Else}
          .Long 0x2F0797E0  (* BiC V0.4H,#0x00FF *)
          .Long 0x2F0797E1  (* BiC V1.4H,#0x00FF *)
          .Long 0x2F0797E2  (* BiC V2.4H,#0x00FF *)
          .Long 0x2E610400  (* UHAdd V0.4H,V0.4H,V1.4H *)
          LdR X0, Result
          .Long 0x0E628400  (* Add V0.4H,V0.4H,V2.4H *)
         {$EndIf}
          StR D0, [ X0 ]
        End [ 'X0', 'Q0', 'Q1', 'Q2' ];
       {$Else}
        Asm
          LdR X0, Result
         (* Red *)
          LdRH W1, A.Red
          LdRH W2, B.Red
          LdRH W3, I.Red
          And W1, W1, #0xFF00
          And W2, W2, #0xFF00
          And W3, W3, #0xFF00
          Add W1, W1, W2
          Add W1, W3, W1, LSR #1
          StRH W1, [ X0, Four_Word_Color.Red ]
         (* Blue *)
          LdRH W1, A.Blue
          LdRH W2, B.Blue
          LdRH W3, I.Blue
          And W1, W1, #0xFF00
          And W2, W2, #0xFF00
          And W3, W3, #0xFF00
          Add W1, W1, W2
          Add W1, W3, W1, LSR #1
          StRH W1, [ X0, Four_Word_Color.Blue ]
         (* Green *)
          LdRH W1, A.Green
          LdRH W2, B.Green
          LdRH W3, I.Green
          And W1, W1, #0xFF00
          And W2, W2, #0xFF00
          And W3, W3, #0xFF00
          Add W1, W1, W2
          Add W1, W3, W1, LSR #1
          StRH W1, [ X0, Four_Word_Color.Green ]
         (* Alpha *)
          LdRH W1, A.Alpha
          LdRH W2, B.Alpha
          LdRH W3, I.Alpha
          And W1, W1, #0xFF00
          And W2, W2, #0xFF00
          And W3, W3, #0xFF00
          Add W1, W1, W2
          Add W1, W3, W1, LSR #1
          StRH W1, [ X0, Four_Word_Color.Alpha ]
        End [ 'X0', 'W1', 'W2', 'W3' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Word( ( Hi( I.Red ) + ( ( Hi( A.Red ) + Hi( B.Red ) ) shr 1 ) ) shl 8 );
            Blue := Word( ( Hi( I.Blue ) + ( ( Hi( A.Blue ) + Hi( B.Blue ) ) shr 1 ) ) shl 8 );
            Green := Word( ( Hi( I.Green ) + ( ( Hi( A.Green ) + Hi( B.Green ) ) shr 1 ) ) shl 8 );
            Alpha := Word( ( Hi( I.Alpha ) + ( ( Hi( A.Alpha ) + Hi( B.Alpha ) ) shr 1 ) ) shl 8 );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Words4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Paeth Words 4.

    This procedure predicts the elements
    using four colors.

***************************************)

    Procedure Paeth_Words4( I, A, B, C: Four_Word_Color; Var Result: Four_Word_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Words4 starting' );
       {$EndIf}
        With Result do
          Begin
            Red := Word( ( Hi( I.Red ) + PaethPredictor( Hi( A.Red ), Hi( B.Red ), Hi( C.Red ) ) ) shl 8 );
            Blue := Word( ( Hi( I.Blue ) + PaethPredictor( Hi( A.Blue ), Hi( B.Blue ), Hi( C.Blue ) ) ) shl 8 );
            Green := Word( ( Hi( I.Green ) + PaethPredictor( Hi( A.Green ), Hi( B.Green ), Hi( C.Green ) ) ) shl 8 );
            Alpha := Word( ( Hi( I.Alpha ) + PaethPredictor( Hi( A.Alpha ), Hi( B.Alpha ), Hi( C.Alpha ) ) ) shl 8 );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Words4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add Bytes 3.

    This procedure adds the elements of
    two colors.

***************************************)

    Procedure Add_Bytes3( A, B: Three_Byte_Color; Var Result: Three_Byte_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Bytes3 starting' );
       {$EndIf}
       {$IfDef Intel32}
        Asm
         {$IfDef SpeedPascal}
          Mov Al, A.Three_Byte_Color.Red
          Mov Cl, A.Three_Byte_Color.Blue
          Mov Bl, A.Three_Byte_Color.Green
          Mov EDi, Result
          Add Al, B.Three_Byte_Color.Red
          Add Cl, B.Three_Byte_Color.Blue
          Add Bl, B.Three_Byte_Color.Green
          Mov [ EDi ].Three_Byte_Color.Red, Al
          Mov [ EDi ].Three_Byte_Color.Blue, Cl
          Mov [ EDi ].Three_Byte_Color.Green, Bl
         {$Else}
          Push EAx
          Push EBx
          Push ECx
          Push EDi
          Mov Al, A.Red
          Mov Cl, A.Blue
          Mov Bl, A.Green
          Mov EDi, Result
          Add Al, B.Red
          Add Cl, B.Blue
          Add Bl, B.Green
          Mov [ EDi ].Three_Byte_Color.Red, Al
          Mov [ EDi ].Three_Byte_Color.Blue, Cl
          Mov [ EDi ].Three_Byte_Color.Green, Bl
          Pop EDi
          Pop ECx
          Pop EBx
          Pop EAx
         {$EndIf} {SP}
        End;
       {$Else}
       {$IfDef AMD64}
         Asm
          Mov Al, A.Red
          Mov Cl, A.Blue
          Mov Bl, A.Green
          Mov RDx, Result
          Add Al, B.Red
          Add Cl, B.Blue
          Add Bl, B.Green
          Mov [ RDx ].Three_Byte_Color.Red, Al
          Mov [ RDx ].Three_Byte_Color.Blue, Cl
          Mov [ RDx ].Three_Byte_Color.Green, Bl
        End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
       {$Else}
       {$IfDef Intel16}
        Asm
          LEs Di, Result
          Mov Al, A.Red
          Mov Bl, A.Blue
          Mov Cl, A.Green
          Add Al, B.Red
          Add Bl, B.Blue
          Add Cl, B.Green
          Mov [ Es:Di ].Three_Byte_Color.Red, Al
          Mov [ Es:Di ].Three_Byte_Color.Blue, Bl
          Mov [ Es:Di ].Three_Byte_Color.Green, Cl
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRB R1, A.Red
          LdRB R2, B.Red
          LdRB R3, A.Blue
          LdRB R4, B.Blue
          LdRB R5, A.Green
          LdRB R6, B.Green
          LdR R0, Result
          Add R1, R1, R2
          Add R3, R3, R4
          Add R5, R5, R6
          StRB R1, [ R0, Three_Byte_Color.Red ]
          StRB R3, [ R0, Three_Byte_Color.Blue ]
          StRB R5, [ R0, Three_Byte_Color.Green ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef nFaster}
{Untested alpha code}
Write( 'PicPngCr-b ' );
        Asm
          Ld3R { V0.8B, V1.8B, V2.8B }, A
          Ld3R { V3.8B, V4.8B, V5.8B }, B
          LdR X0, Result
          Add V0.8B, V0.8B, V3.8B
          Add V1.8B, V1.8B, V4.8B
          Add V2.8B, V2.8B, V5.8B
          St3 { V1.B, V2.B, V3.B }[0], [ X0 ]
        End [ 'X0', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5' ];
       {$Else}
        Asm
          LdRB W1, A.Red
          LdRB W2, B.Red
          LdRB W3, A.Blue
          LdRB W4, B.Blue
          LdRB W5, A.Green
          LdRB W6, B.Green
          LdR X0, Result
          Add W1, W1, W2
          Add W3, W3, W4
          Add W5, W5, W6
          StRB W1, [ X0, Three_Byte_Color.Red ]
          StRB W3, [ X0, Three_Byte_Color.Blue ]
          StRB W5, [ X0, Three_Byte_Color.Green ]
        End [ 'X0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Byte( A.Red + B.Red );
            Blue := Byte( A.Blue + B.Blue );
            Green := Byte( A.Green + B.Green );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Bytes3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Average Bytes 3.

    This procedure averages the elements
    of three colors.

***************************************)

    Procedure Average_Bytes3( I, A, B: Three_Byte_Color; Var Result: Three_Byte_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Bytes3 starting' );
       {$EndIf}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EDi, Result
         { Red }
          Mov Al, A.Three_Byte_Color.Red
          Add Al, B.Three_Byte_Color.Red
          RCR Al, 1
          Add Al, I.Three_Byte_Color.Red
          Mov [ EDi ].Three_Byte_Color.Red, Al
         { Blue }
          Mov Al, A.Three_Byte_Color.Blue
          Add Al, B.Three_Byte_Color.Blue
          RCR Al, 1
          Add Al, I.Three_Byte_Color.Blue
          Mov [ EDi ].Three_Byte_Color.Blue, Al
         { Green }
          Mov Al, A.Three_Byte_Color.Green
          Add Al, B.Three_Byte_Color.Green
          RCR Al, 1
          Add Al, I.Three_Byte_Color.Green
          Mov [ EDi ].Three_Byte_Color.Green, Al
        End;
       {$Else}
        Asm
          PushAD
          Mov Al, A.Red
          Mov Bl, A.Blue
          Mov Cl, A.Green
          Add Al, B.Red
          RCR Al, 1
          Add Bl, B.Blue
          RCR Bl, 1
          Add Cl, B.Green
          RCR Cl, 1
          Mov EDi, Result
          Add Al, I.Red
          Add Bl, I.Blue
          Add Cl, I.Green
          Mov [ EDi ].Three_Byte_Color.Red, Al
          Mov [ EDi ].Three_Byte_Color.Blue, Bl
          Mov [ EDi ].Three_Byte_Color.Green, Cl
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov Al, A.Red
          Mov Bl, A.Blue
          Mov Cl, A.Green
          Add Al, B.Red
          RCR Al, 1
          Add Bl, B.Blue
          RCR Bl, 1
          Add Cl, B.Green
          RCR Cl, 1
          Mov RDx, Result
          Add Al, I.Red
          Add Bl, I.Blue
          Add Cl, I.Green
          Mov [ RDx ].Three_Byte_Color.Red, Al
          Mov [ RDx ].Three_Byte_Color.Blue, Bl
          Mov [ RDx ].Three_Byte_Color.Green, Cl
        End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
       {$Else}
       {$IfDef Intel16}
        Asm
          LEs Di, Result
         { Red }
          Mov Al, A.Red
          Add Al, B.Red
          RCR Al, 1
          Add Al, I.Red
          Mov [ Es:Di ].Three_Byte_Color.Red, Al
         { Blue }
          Mov Al, A.Blue
          Add Al, B.Blue
          RCR Al, 1
          Add Al, I.Blue
          Mov [ Es:Di ].Three_Byte_Color.Blue, Al
         { Green }
          Mov Al, A.Green
          Add Al, B.Green
          RCR Al, 1
          Add Al, I.Green
          Mov [ Es:Di ].Three_Byte_Color.Green, Al
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Result
         (* Red *)
          LdRB R1, A.Red
          LdRB R2, B.Red
          LdRB R3, I.Red
          Add R1, R1, R2
          Add R3, R3, R1, LSR #1
          StRB R3, [ R0, Three_Byte_Color.Red ]
         (* Blue *)
          LdRB R1, A.Blue
          LdRB R2, B.Blue
          LdRB R3, I.Blue
          Add R1, R1, R2
          Add R3, R3, R1, LSR #1
          StRB R3, [ R0, Three_Byte_Color.Blue ]
         (* Green *)
          LdRB R1, A.Green
          LdRB R2, B.Green
          LdRB R3, I.Green
          Add R1, R1, R2
          Add R3, R3, R1, LSR #1
          StRB R3, [ R0, Three_Byte_Color.Green ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef nFaster}
{Untested alpha code}
Write( 'PicPngCr-c ' );
        Asm
          Ld3R { V0.8B, V1.8B, V2.8B }, A
          Ld3R { V3.8B, V4.8B, V5.8B }, B
          Ld3R { V6.8B, V7.8B, V8.8B }, I
          LdR X0, Result
          UHAdd V0.8B, V0.8B, V3.8B
          UHAdd V1.8B, V1.8B, V4.8B
          UHAdd V2.8B, V2.8B, V5.8B
          Add V0.8B, V0.8B, V6.8B
          Add V1.8B, V1.8B, V7.8B
          Add V2.8B, V2.8B, V8.8B
          St3 { V1.B, V2.B, V3.B }[0], [ X0 ]
        End [ 'X0', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7', 'Q8' ];
       {$Else}
        Asm
          LdR X0, Result
         (* Red *)
          LdRB W1, A.Red
          LdRB W2, B.Red
          LdRB W3, I.Red
          Add W1, W1, W2
          Add W3, W3, W1, LSR #1
          StRB W3, [ X0, Three_Byte_Color.Red ]
         (* Blue *)
          LdRB W1, A.Blue
          LdRB W2, B.Blue
          LdRB W3, I.Blue
          Add W1, W1, W2
          Add W3, W3, W1, LSR #1
          StRB W3, [ X0, Three_Byte_Color.Blue ]
         (* Green *)
          LdRB W1, A.Green
          LdRB W2, B.Green
          LdRB W3, I.Green
          Add W1, W1, W2
          Add W3, W3, W1, LSR #1
          StRB W3, [ X0, Three_Byte_Color.Green ]
        End [ 'X0', 'W1', 'W2', 'W3' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Byte( I.Red + ( ( A.Red + B.Red ) shr 1 ) );
            Blue := Byte( I.Blue + ( ( A.Blue + B.Blue ) shr 1 ) );
            Green := Byte( I.Green + ( ( A.Green + B.Green ) shr 1 ) );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Bytes3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Paeth bytes 3.

    This procedure predicts the elements
    using four colors.

***************************************)

    Procedure Paeth_Bytes3( I, A, B, C: Three_Byte_Color; Var Result: Three_Byte_Color );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Bytes3 starting' );
       {$EndIf}
        With Result do
          Begin
            Red := Byte( I.Red + PaethPredictor( A.Red, B.Red, C.Red ) );
            Blue := Byte( I.Blue + PaethPredictor( A.Blue, B.Blue, C.Blue ) );
            Green := Byte( I.Green + PaethPredictor( A.Green, B.Green, C.Green ) );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Bytes3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add words 3.

    This procedure adds the elements of
    two colors.

***************************************)

    Procedure Add_Words3( A, B: Three_Word_Color; Var Result: Three_Word_Color; Transparent: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Words3 starting' );
       {$EndIf}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov Ax, A.Three_Word_Color.Red
          Mov Bx, A.Three_Word_Color.Blue;
          Mov Cx, A.Three_Word_Color.Green
          Add Ax, B.Three_Word_Color.Red
          Add Bx, B.Three_Word_Color.Blue
          Add Cx, B.Three_Word_Color.Green
          Mov EDi, Result
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          Mov [ EDi ].Three_Word_Color.Red, Ax
          Mov [ EDi ].Three_Word_Color.Blue, Bx
          Mov [ EDi ].Three_Word_Color.Green, Cx
        End;
       {$Else}
        Asm
          PushAD
          Mov Ax, A.Red
          Mov Bx, A.Blue;
          Mov Cx, A.Green
          Add Ax, B.Red
          Add Bx, B.Blue
          Add Cx, B.Green
          Mov EDi, Result
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          Mov [ EDi ].Three_Word_Color.Red, Ax
          Mov [ EDi ].Three_Word_Color.Blue, Bx
          Mov [ EDi ].Three_Word_Color.Green, Cx
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov Ax, A.Red
          Mov Bx, A.Blue;
          Mov Cx, A.Green
          Add Ax, B.Red
          Add Bx, B.Blue
          Add Cx, B.Green
          Mov RDx, Result
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          Mov [ RDx ].Three_Word_Color.Red, Ax
          Mov [ RDx ].Three_Word_Color.Blue, Bx
          Mov [ RDx ].Three_Word_Color.Green, Cx
        End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
       {$Else}
       {$IfDef Intel16}
        Asm
          Mov Ax, A.Red
          Mov Bx, A.Blue;
          Mov Cx, A.Green
          Add Ax, B.Red
          Add Bx, B.Blue
          Add Cx, B.Green
          LEs Di, Result
          XOr Al, Al
          XOr Bl, Bl
          XOr Cl, Cl
          Mov [ Es:Di ].Three_Word_Color.Red, Ax
          Mov [ Es:Di ].Three_Word_Color.Blue, Bx
          Mov [ Es:Di ].Three_Word_Color.Green, Cx
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRH R1, A.Red
          LdRH R2, B.Red
          LdRH R3, A.Blue
          LdRH R4, B.Blue
          LdRH R5, A.Green
          LdRH R6, B.Green
          Add R1, R1, R2
          Add R3, R3, R4
          Add R5, R5, R6
          LdR R0, Result
          And R1, R1, #0xFF00
          And R3, R3, #0xFF00
          And R5, R5, #0xFF00
          StRH R1, [ R0, Three_Word_Color.Red ]
          StRH R3, [ R0, Three_Word_Color.Blue ]
          StRH R5, [ R0, Three_Word_Color.Green ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef nFaster}
        Asm
          Ld3R { V0.4H, V1.4H, V2.4H }, A
          Ld3R { V3.4H, V4.4H, V5.4H }, B
          LdR X0, Result
          Add V0.4H, V0.4H, V3.4H
          Add V1.4H, V1.4H, V4.4H
          Add V2.4H, V2.4H, V5.4H
          BiC V0.4H, #0x00FF
          BiC V1.4H, #0x00FF
          BiC V2.4H, #0x00FF
          St3 { V1.H, V2.H, V3.H }[0], [ X0 ]
        End [ 'X0', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5' ];
       {$Else}
        Asm
          LdRH W1, A.Red
          LdRH W2, B.Red
          LdRH W3, A.Blue
          LdRH W4, B.Blue
          LdRH W5, A.Green
          LdRH W6, B.Green
          LdR X0, Result
          Add W1, W1, W2
          Add W3, W3, W4
          Add W5, W5, W6
          And W1, W1, #0xFF00
          And W3, W3, #0xFF00
          And W5, W5, #0xFF00
          StRH W1, [ X0, Three_Word_Color.Red ]
          StRH W3, [ X0, Three_Word_Color.Blue ]
          StRH W5, [ X0, Three_Word_Color.Green ]
        End [ 'X0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
       {$EndIf} {Faster}
       {$Else}
        With Result do
          Begin
            Red := Word( ( Hi( A.Red ) + Hi( B.Red ) ) shl 8 );
            Blue := Word( ( Hi( A.Blue ) + Hi( B.Blue ) ) shl 8 );
            Green := Word( ( Hi( A.Green ) + Hi( B.Green ) ) shl 8 );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
        If Transparent
          then
            With Result do
              Begin
                Red := Red or Byte( Lo( A.Red ) + Lo( B.Red ) );
                Blue := Blue or Byte( Lo( A.Blue ) + Lo( B.Blue ) );
                Green := Green or Byte( Lo( A.Green ) + Lo( B.Green ) );
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Words3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Average Words 3.

    This procedure averages the elements
    of three colors.

***************************************)

    Procedure Average_Words3( I, A, B: Three_Word_Color; Var Result: Three_Word_Color; Transparent: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Words3 starting' );
       {$EndIf}
        With Result do
          Begin
            Red := Word( ( Hi( I.Red ) + ( ( Hi( A.Red ) + Hi( B.Red ) ) shr 1 ) ) shl 8 );
            Blue := Word( ( Hi( I.Blue ) + ( ( Hi( A.Blue ) + Hi( B.Blue ) ) shr 1 ) ) shl 8 );
            Green := Word( ( Hi( I.Green ) + ( ( Hi( A.Green ) + Hi( B.Green ) ) shr 1 ) ) shl 8 );
            If Transparent
              then
                Begin
                  Red := Red or Byte( Lo( I.Red ) + ( ( Lo( A.Red ) + Lo( B.Red ) ) shr 1 ) );
                  Blue := Blue or Byte( Lo( I.Blue ) + ( ( Lo( A.Blue ) + Lo( B.Blue ) ) shr 1 ) );
                  Green := Green or Byte( Lo( I.Green ) + ( ( Lo( A.Green ) + Lo( B.Green ) ) shr 1 ) );
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Words3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Paeth words 3.

    This procedure predicts the elements
    using four colors.

***************************************)

    Procedure Paeth_Words3( I, A, B, C: Three_Word_Color; Var Result: Three_Word_Color; Transparent: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Words3 starting' );
       {$EndIf}
        With Result do
          Begin
            Red := Word( ( Hi( I.Red ) + PaethPredictor( Hi( A.Red ), Hi( B.Red ), Hi( C.Red ) ) ) shl 8 );
            Blue := Word( ( Hi( I.Blue ) + PaethPredictor( Hi( A.Blue ), Hi( B.Blue ), Hi( C.Blue ) ) ) shl 8 );
            Green := Word( ( Hi( I.Green ) + PaethPredictor( Hi( A.Green ), Hi( B.Green ), Hi( C.Green ) ) ) shl 8 );
            If Transparent
              then
                Begin
                  Red := Red or Byte( Lo( I.Red ) + PaethPredictor( Lo( A.Red ), Lo( B.Red ), Lo( C.Red ) ) );
                  Blue := Blue or Byte( Lo( I.Blue ) + PaethPredictor( Lo( A.Blue ), Lo( B.Blue ), Lo( C.Blue ) ) );
                  Green := Green or
                           Byte( Lo( I.Green ) + PaethPredictor( Lo( A.Green ), Lo( B.Green ), Lo( C.Green ) ) );
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Words3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add Elements.

    This function returns the sum of
    the two elements.

***************************************)

    Function Add_Elements( I, A: Word; Transparent: Boolean ): Word;
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        My_Result: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Elements starting' );
       {$EndIf}
        My_Result := Word( ( Hi( I ) + Hi( A ) ) shl 8 );
        If Transparent
          then
            My_Result := My_Result or Byte( Lo( I ) + Lo( A ) );
       { Set return value }
        Add_Elements := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Elements finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Average Elements.

    This method averages the two
    elements together and returns
    the result.

***************************************)

    Function Average_Elements( I, A, B: Word; Transparent: Boolean ): Word;
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        My_Result: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Elements starting' );
       {$EndIf}
        My_Result := Word( ( Hi( I ) + ( ( Hi( A ) + Hi( B ) ) shr 1 ) ) shl 8 );
        If Transparent
          then
            My_Result := My_Result or Byte( Lo( I ) + ( ( Lo( A ) + Lo( B ) ) shr 1 ) );
       { Set the return value }
        Average_Elements := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Average_Elements finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Paeth Elements.

   This method finds the peath of the
   three elements and returns the
   results.

***************************************)

    Function Paeth_Elements( I, A, B, C: Word; Transparent: Boolean ): Word;
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        My_Result: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Elements starting' );
       {$EndIf}
        My_Result := Word( ( Hi( I ) + PaethPredictor( Hi( A ), Hi( B ), Hi( C ) ) ) shl 8 );
        If Transparent
          then
            My_Result := My_Result or Byte( Lo( I ) + PaethPredictor( Lo( A ), Lo( B ), Lo( C ) ) );
       { Set the return value }
        Paeth_Elements := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Paeth_Elements finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  PNG Decode Type - Calculate bytes.

    This function returns the number of bytes that
    are used for a data line that's compressed.
    Note that the bits per sample must be in the
    range of 1 to 8 or the function will return 0.

*************************************************)

    Function PNG_Decode_Type.Calculate_Bytes( Width, Bits_Per_Sample: Word ): Word;
      Const
        Title = 'PNG_Decode_Type.Calculate_Bytes';
      Var
        Bytes_Per_Row,
        Samples_Per_Byte: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ' --- Width is', Width );
        TWriteLnInt( Trace_File, Title + ' --- Bits_Per_Sample is ', Bits_Per_Sample );
       {$EndIf}
        Case Bits_Per_Sample of
          1 .. 7:
            Begin
              Samples_Per_Byte := 8 div Bits_Per_Sample;
              Bytes_Per_Row := ( Width + Pred( Samples_Per_Byte ) ) div Samples_Per_Byte;
            End;
          8:
            Bytes_Per_Row := Width;
          else
            Bytes_Per_Row := 0;
        End; {case}
       { Set the return value }
        Calculate_Bytes := Bytes_Per_Row;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', Bytes_Per_Row );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - Pass calculate.

    This function calculates some more of the
    necessary information for doing a pass with
    the Adam7 interlace scheme.  It returns zero
    if successful, otherwise an error code.

    Note:  If pass is 8, then the values returned
           are for a normal (non interlaced) pass.

*************************************************)

    Function PNG_Decode_Type.Pass_Calculate: Integer_Type;
      Const
        Title = 'PNG_Decode_Type.Pass_Calculate';
        Where_Data: WordArray8 = ( 1, 5, 1, 3, 1, 2, 1, 1 );
        Column_Data: WordArray8 = ( 8, 8, 4, 4, 2, 2, 1, 1 );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Pass in [ 1 .. 8 ]
          then
            Begin
              Where_Column := Where_Data[ Pass ];
              Column_Adjust := Column_Data[ Pass ];
             { Set the return code }
              Pass_Calculate := 0;
            End
          else
            Pass_Calculate := Out_Of_Range;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - Calculate for pass.

    This function calculates some of the necessary
    info for doing a pass with the Adam7 interlace
    scheme.  It returns zero if successful, other-
    wise an error code.

    Note:  If Pass is 8, then the values returned
           are for a normal (non interlaced) pass.

*************************************************)

    Function PNG_Decode_Type.Calculate_For_Pass: LongInt;
      Const
        Title = 'PNG_Decode_Type.Calculate_for_Pass';
        Row_Data: WordArray8 = ( 1, 1, 5, 1, 3, 1, 2, 1 );
        Adjust_Data: WordArray8 = ( 8, 8, 8, 4, 4, 2, 2, 1 );
        Row_Split: WordArray8 = ( 7, 7, 7, 3, 3, 1, 1, 0 );
        Column_Split: WordArray8 = ( 7, 7, 3, 3, 1, 1, 0, 0 );
      Var
        Hold: Word;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting for pass', Pass );
       {$EndIf}
        If Pass in [ 1 .. 8 ]
          then
            Begin
              Where_Row := Row_Data[ Pass ];
              Row_Adjust := Adjust_Data[ Pass ];
              Hold := Row_Split[ Pass ];
              Number_Of_Rows := ( Info.Height + Hold ) div Succ( Hold );
              Hold := Column_Split[ Pass ];
              Number_Of_Columns := ( Info.Width + Hold ) div Succ( Hold );
             { Set the return code }
              Calculate_For_Pass := 0;
            End
          else
            Calculate_For_Pass := Out_Of_Range;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(**********************************************************

  Procedure:  PNG Decode Type - TrueColor Alpha Line 8.

    This procedure must be overridden.

**********************************************************)

    Procedure PNG_Decode_Type.TrueColor_Alpha_Line8( Var Data: Four_Byte_Color_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.TrueColor_Alpha_Line8 called' );
       {$EndIf}
      End;

(**********************************************************

  Procedure:  PNG Decode Type - TrueColor Alpha Line 16.

    This procedure must be overridden.

**********************************************************)

    Procedure PNG_Decode_Type.TrueColor_Alpha_Line16( Var Data: Four_Word_Color_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.TrueColor_Alpha_Line16 called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - TrueColor Line 8.

    This procedure must be overridden.

*************************************************)

    Procedure PNG_Decode_Type.TrueColor_Line8( Var Data: Three_Byte_Color_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.TrueColor_Line8 called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - TrueColor Line 16.

    This procedure must be overridden.

*************************************************)

    Procedure PNG_Decode_Type.TrueColor_Line16( Var Data: Three_Word_Color_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.TrueColor_Line16 called' );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - GrayScale Line 8.

    This function must be overridden.

*************************************************)

    Function PNG_Decode_Type.GrayScale_Line8( Var Data: Byte_Scale_Array; Bytes_Per_Row: Word; Image: Pointer ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.GrayScale_Line8 called' );
       {$EndIf}
        GrayScale_Line8 := Invalid_Function;
      End;

(*************************************************

  Procedure:  PNG Decode Type - GrayScale Line 16.

    This procedure must be overridden.

*************************************************)

    Procedure PNG_Decode_Type.GrayScale_Line16( Var Data: Word_Scale_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.GrayScale_Line16 called' );
       {$EndIf}
      End;

(**********************************************************

  Procedure:  PNG Decode Type - GrayScale alpha Line 8.

    This procedure must be overridden.

**********************************************************)

    Procedure PNG_Decode_Type.GrayScale_Alpha_Line8( Var Data: Two_Byte_Scale_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.GrayScale_Alpha_Line8 called' );
       {$EndIf}
      End;

(**********************************************************

  Procedure:  PNG Decode Type - GrayScale alpha Line 16.

    This procedure must be overridden.

**********************************************************)

    Procedure PNG_Decode_Type.GrayScale_Alpha_Line16( Var Data: Two_Word_Scale_Array; Image: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.GrayScale_Alpha_Line16 called' );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - Indexed Line 8.

    This function must be overridden.

*************************************************)

    Function PNG_Decode_Type.Indexed_Line8( Var Data: Byte_Scale_Array; Bytes_Per_Row: Word; Image: Pointer ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.Indexed_Line8 called' );
       {$EndIf}
        Indexed_Line8 := Invalid_Function;
      End;

(**********************************************************

  Function:  PNG Decode Type - True color alpha read.

    This function attempts to read in a truecolor image
    type with alpha channel.  It returns zero if
    successful, otherwise an error code.

**********************************************************)

    Function PNG_Decode_Type.TrueColor_Alpha_Read( Image: Pointer; Var Progress: Word ): Integer_Type;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type8i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Four_Byte_Color_Array;
          X,
          Y,
          Line_Length: LongInt;
          My_Result: Integer_Type;
          Image_Element: Four_Byte_Color;
          Filter_Element: Byte;
          Out_Early: Boolean;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.TrueColor_Alpha_Read.Type8i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.TrueColor_Alpha_Read.Type8i';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type8i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type8i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type8i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type8i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type8i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type8i := My_Result;
                    Exit;
                  End;
             { Apply the filter }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Add_Bytes4( Image_Element, Hold_Current^[ X ], Hold_Current^[ Succ( X ) ] );
                Filter_Up:
                  Add_Bytes4( Image_Element, Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ] );
                Filter_Average:
                  Average_Bytes4( Image_Element, Hold_Current^[ X ],
                                  Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ] );
                Filter_Paeth:
                  Paeth_Bytes4( Image_Element, Hold_Current^[ X ], Hold_Previous^[ Succ( X ) ],
                                Hold_Previous^[ X ], Hold_Current^[ Succ( X ) ] );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type8i := Out_Of_Range;
                    Exit;
                  End;
              End; {Case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type8i := My_Result;
                          Exit;
                        End;
                   { Write the data to the image }
                    TrueColor_Alpha_Line8( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the new filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type8i := 0;
            else
              Type8i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type16i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Four_Word_Color_Array;
          X,
          Y,
          Line_Length: LongInt;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.TrueColor_Alpha_Read.Type16i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.TrueColor_Alpha_Read.Type16i';
        Var
          Image_Element: Four_Word_Color;
          My_Result: Integer_Type;
          Filter_Element: Byte;
          Out_Early: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type16i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type16i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type16i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type16i := My_Result;
                    Exit;
                  End;
             { Swap the values if needed }
              SwapWord( Image_Element.Red, NeedSwap );
              SwapWord( Image_Element.Blue, NeedSwap );
              SwapWord( Image_Element.Green, NeedSwap );
              SwapWord( Image_Element.Alpha, NeedSwap );
             { Apply the filter, but to save time we only need worry about the high byte }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Add_Words4( Image_Element, Hold_Current^[ X ], Hold_Current^[ Succ( X ) ] );
                Filter_Up:
                  Add_Words4( Image_Element, Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ] );
                Filter_Average:
                  Average_Words4( Image_Element, Hold_Current^[ X ],
                                  Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ] );
                Filter_Paeth:
                  Paeth_Words4( Image_Element, Hold_Current^[ X ], Hold_Previous^[ Succ( X ) ],
                                Hold_Previous^[ X ], Hold_Current^[ Succ( X ) ] );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type16i := Out_Of_Range;
                    Exit;
                  End;
              End; {Case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type16i := My_Result;
                          Exit;
                        End;
                   { Write the line of data to the image here }
                    TrueColor_Alpha_Line16( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the next filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type16i := 0;
            else
              Type16i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'PNG_Decode_Type.TrueColor_Alpha_Read';
      Var
        My_Result: Integer_Type;
        Destination_File: File;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        TrueColor_Alpha_Read := 0;
       { Generate a temp file for the decompressed data }
        Assign( Destination_File, Generate_Unique_FileName_And_Reserve );
       { Decompress the data }
        My_Result := Translate_Data( Compressed, Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Translate_Data error', My_Result );
             {$EndIf}
              TrueColor_Alpha_Read := My_Result;
            End;
       { Here we must reopen the destination data file and translate it to the image }
        My_Result := File_Reset( Destination_File, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Reset error', My_Result );
             {$EndIf}
              TrueColor_Alpha_Read := My_Result;
              Exit;
            End;
        Case Info.Bit_Depth of
          8:
            My_Result := Type8i( Destination_File );
          16:
            My_Result := Type16i( Destination_File );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_file, Title + ': Unsupported Bit depth' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {case Bit_Depth }
       { Close the destination file now that we're done }
        My_Result := File_Close( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Close error', My_Result );
             {$EndIf}
              TrueColor_Alpha_Read := My_Result;
            End;
       { Erase the destination file since we're done }
        My_Result := File_Erase( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Erase error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              TrueColor_Alpha_Read := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - True color read.

    This function attempts to read in a truecolor
    image type.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PNG_Decode_Type.TrueColor_Read( Image: Pointer; Var Progress: Word ): Integer_Type;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type8i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Three_Byte_Color_Array;
          X,
          Y,
          Line_Length: LongInt;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.TrueColor_Read.Type8i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.TrueColor_Read.Type8i';
        Var
          My_Result: Integer_Type;
          Image_Element: Three_Byte_Color;
          Filter_Element: Byte;
          Out_Early: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type8i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type8i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type8i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type8i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type8i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type8i := My_Result;
                    Exit;
                  End;
             { Apply the filter }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Add_Bytes3( Image_Element, Hold_Current^[ X ], Hold_Current^[ Succ( X ) ] );
                Filter_Up:
                  Add_Bytes3( Image_Element,Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ] );
                Filter_Average:
                  Average_Bytes3( Image_Element, Hold_Current^[ X ],
                                  Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ] );
                Filter_Paeth:
                  Paeth_Bytes3( Image_Element, Hold_Current^[ X ], Hold_Previous^[ Succ( X ) ],
                                Hold_Previous^[ X ], Hold_Current^[ Succ( X ) ] );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type8i := Out_Of_Range;
                    Exit;
                  End;
              End; { Case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type8i := My_Result;
                          Exit;
                        End;
                   { Write the line of data to the image here }
                    TrueColor_Line8( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the new filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type8i := 0;
            else
              Type8i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type16i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Three_Word_Color_Array;
          X,
          Y,
          Line_Length: LongInt;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.TrueColor_Read.Type16i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.TrueColor_Read.Type16i';
        Var
          My_Result: Integer_Type;
          Image_Element: Three_Word_Color;
          Filter_Element: Byte;
          Out_Early,
          Using_Transparency: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type16i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type16i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Using_Transparency := Use_Transparent;
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type16i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type16i := My_Result;
                    Exit;
                  End;
             { Swap the values if needed }
              SwapWord( Image_Element.Red, NeedSwap );
              SwapWord( Image_Element.Blue, NeedSwap );
              SwapWord( Image_Element.Green, NeedSwap );
             { Apply the filter, but to save time we only need worry about the high byte }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Add_Words3( Image_Element, Hold_Current^[ X ], Hold_Current^[ Succ( X ) ], Using_Transparency );
                Filter_Up:
                  Add_Words3( Image_Element, Hold_Previous^[ Succ( X ) ], Hold_Current^[ Succ( X ) ], Using_Transparency );
                Filter_Average:
                  Average_Words3( Image_Element, Hold_Current^[ X ], Hold_Previous^[ Succ( X ) ],
                                  Hold_Current^[ Succ( X ) ], Using_Transparency );
                Filter_Paeth:
                  Paeth_Words3( Image_Element, Hold_Current^[ X ], Hold_Previous^[ Succ( X ) ],
                                Hold_Previous^[ X ], Hold_Current^[ Succ( X ) ], Using_Transparency );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type16i := Out_Of_Range;
                    Exit;
                  End;
              End; {Case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type16i := My_Result;
                          Exit;
                        End;
                   { Write the line of data to the image here }
                    TrueColor_Line16( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the next filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type16i := 0;
            else
              Type16i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'PNG_Decode_Type.TrueColor_Read';
      Var
        My_Result: Integer_Type;
        Destination_File: File;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        TrueColor_Read := 0;
       { Generate a temp file for the decompressed data }
        Assign( Destination_File, Generate_Unique_FileName_And_Reserve );
       { Decompress the data }
        My_Result := Translate_Data( Compressed, Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Translate_Data error', My_Result );
             {$EndIf}
              TrueColor_Read := My_Result;
            End;
       { Here we must reopen the destination data file and translate it to the image }
        My_Result := File_Reset( Destination_File, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Reset error', My_Result );
             {$EndIf}
              TrueColor_Read := My_Result;
              Exit;
            End;
        Case Info.Bit_Depth of
          8:
            My_Result := Type8i( Destination_File );
          16:
            My_Result := Type16i( Destination_File );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_file, Title + ': Unsupported Bit depth' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {Case Bit_Depth }
       { Close the destination file now that we're done }
        My_Result := File_Close( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Close error', My_Result );
             {$EndIf}
              TrueColor_Read := My_Result;
            End;
       { Erase the destination file since we're done }
        My_Result := File_Erase( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Erase error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              TrueColor_Read := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG decode type - Gray scale read.

    This function attempts to read in a gray scale
    image type.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PNG_Decode_Type.GrayScale_Read( Image: Pointer; Var Progress: Word ): Integer_Type;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function TypeXi( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Byte_Scale_Array;
          X,
          Y,
          Line_Length: LongInt;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.GrayScale_Read.TypeXi.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.GrayScale_Read.TypeXi';
        Var
          My_Result: Integer_Type;
          Bytes_Per_Row: Word;
          A_Element,
          B_Element,
          C_Element,
          Image_Element,
          Filter_Element: Byte;
          Out_Early: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                TypeXi := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                TypeXi := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                TypeXi := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                TypeXi := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  TypeXi := My_Result;
                  Exit;
                End;
           { Calculate how many bytes are used per row }
            Bytes_Per_Row := Calculate_Bytes( Number_Of_Columns, Info.Bit_Depth );
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    TypeXi := My_Result;
                    Exit;
                  End;
             { Apply the filter }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + A_Element );
                  End;
                Filter_Up:
                  Begin
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + B_Element );
                  End;
                Filter_Average:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + ( ( A_Element + B_Element ) shr 1 ) );
                  End;
                Filter_Paeth:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    C_Element := Hold_Previous^[ X ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + PaethPredictor( A_Element, B_Element, C_Element ) );
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    TypeXi := Out_Of_Range;
                    Exit;
                  End;
              End; {case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Bytes_Per_Row
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          TypeXi := My_Result;
                          Exit;
                        End;
                   { Put the data in the image }
                    My_Result := GrayScale_Line8( Hold_Current^, Bytes_Per_Row, Image );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, GrayScale_Line8 error', My_Result );
                         {$EndIf}
                          Toss;
                          TypeXi := My_Result;
                          Exit;
                        End;
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the new filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              TypeXi := 0;
            else
              TypeXi := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type16i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Word_Scale_Array;
          X,
          Y,
          Line_Length: LongInt;
          My_Result: Integer_Type;
          Image_Element: Word;
          Filter_Element: Byte;
          Out_Early,
          Using_Transparency: Boolean;


       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.GrayScale_Read.Type16i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.GrayScale_Read.Type16i';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type16i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type16i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Using_Transparency := Use_Transparent;
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type16i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type16i := My_Result;
                    Exit;
                  End;
             { Swap the value if needed }
              SwapWord( Image_Element, NeedSwap );
             { Apply the filter, but to save time we only need worry about the high byte }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Hold_Current^[ Succ( X ) ] := Add_Elements( Image_Element, Hold_Current^[ X ], Using_Transparency );
                Filter_Up:
                  Hold_Current^[ Succ( X ) ] := Add_Elements( Image_Element, Hold_Previous^[ Succ( X ) ],
                                                              Using_Transparency );
                Filter_Average:
                  Hold_Current^[ Succ( X ) ] := Average_Elements( Image_Element, Hold_Current^[ X ],
                                                                  Hold_Previous^[ Succ( X ) ], Using_Transparency );
                Filter_Paeth:
                  Hold_Current^[ Succ( X ) ] := Paeth_Elements( Image_Element, Hold_Current^[ X ],
                                                                Hold_Previous^[ Succ( X ) ], Hold_Previous^[ X ],
                                                                Using_Transparency );
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type16i := Out_Of_Range;
                    Exit;
                  End;
              End; {Case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type16i := My_Result;
                          Exit;
                        End;
                   { Put the data in the image }
                    GrayScale_Line16( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the next filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type16i := 0;
            else
              Type16i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'PNG_Decode_Type.GrayScale_Read';
      Var
        My_Result: Integer_Type;
        Destination_File: File;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        GrayScale_Read := 0;
       { Generate a temp file for the decompressed data }
        Assign( Destination_File, Generate_Unique_FileName_And_Reserve );
       { Decompress the data }
        My_Result := Translate_Data( Compressed, Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Translate_Data error', My_Result );
             {$EndIf}
              GrayScale_Read := My_Result;
            End;
       { Here we must reopen the destination data file and translate it to the image }
        My_Result := File_Reset( Destination_File, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Reset error', My_Result );
             {$EndIf}
              GrayScale_Read := My_Result;
              Exit;
            End;
        Case Info.Bit_Depth of
          1, 2, 4, 8:
            My_Result := TypeXi( Destination_File );
          16:
            My_Result := Type16i( Destination_File );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_file, Title + ': Unsupported Bit depth' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {Case Bit_Depth}
       { Close the destination file now that we're done }
        My_Result := File_Close( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Close error', My_Result );
             {$EndIf}
              GrayScale_Read := My_Result;
            End;
       { Erase the destination file since we're done }
        My_Result := File_Erase( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Erase error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              GrayScale_Read := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - GrayScale alpha read.

    This function attempts to read in a GrayScale
    image type with alpha channel.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function PNG_Decode_Type.GrayScale_Alpha_Read( Image: Pointer; Var Progress: Word ): Integer_Type;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type8i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Two_Byte_Scale_Array;
          X,
          Y,
          Line_Length: LongInt;
          My_Result: Integer_Type;
          A_Element,
          B_Element,
          C_Element,
          Image_Element: Two_Byte_Scale;
          Filter_Element: Byte;
          Out_Early: Boolean;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.GrayScale_Alpha_Read.Type8i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.GrayScale_Alpha_Read.Type8i';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type8i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type8i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type8i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type8i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type8i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type8i := My_Result;
                    Exit;
                  End;
             { Apply the filter }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Byte( Image_Element.Scale + A_Element.Scale );
                        Alpha := Byte( Image_Element.Alpha + A_Element.Alpha );
                      End;
                  End;
                Filter_Up:
                  Begin
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Byte( Image_Element.Scale + B_Element.Scale );
                        Alpha := Byte( Image_Element.Alpha + B_Element.Alpha );
                      End;
                  End;
                Filter_Average:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Byte( Image_Element.Scale + ( ( A_Element.Scale + B_Element.Scale ) shr 1 ) );
                        Alpha := Byte( Image_Element.Alpha + ( ( A_Element.Alpha + B_Element.Alpha ) shr 1 ) );
                      End;
                  End;
                Filter_Paeth:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    C_Element := Hold_Previous^[ X ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Byte( Image_Element.Scale +
                                       PaethPredictor( A_Element.Scale, B_Element.Scale, C_Element.Scale ) );
                        Alpha := Byte( Image_Element.Alpha +
                                       PaethPredictor( A_Element.Alpha, B_Element.Alpha, C_Element.Alpha ) );
                      End;
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type8i := Out_Of_Range;
                    Exit;
                  End;
              End; {case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type8i := My_Result;
                          Exit;
                        End;
                   { Write the line of data to the image here }
                    GrayScale_Alpha_Line8( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the new filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type8i := 0;
            else
              Type8i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function Type16i( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Two_Word_Scale_Array;
          X,
          Y,
          Line_Length: LongInt;
          My_Result: Integer_Type;
          A_Element,
          B_Element,
          C_Element,
          Image_Element: Two_Word_Scale;
          Filter_Element: Byte;
          Out_Early: Boolean;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.GrayScale_Alpha_Read.Type16i.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.GrayScale_Alpha_Read.Type16i';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                Type16i := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                Type16i := My_Result;
                Exit;
              End;
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                Type16i := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  Type16i := My_Result;
                  Exit;
                End;
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    Type16i := My_Result;
                    Exit;
                  End;
             { Swap the values if needed }
              SwapWord( Image_Element.Scale, NeedSwap );
              SwapWord( Image_Element.Alpha, NeedSwap );
             { Apply the filter, but to save time we only need worry about the high byte }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Word( ( Hi( Image_Element.Scale ) + Hi( A_Element.Scale ) ) shl 8 );
                        Alpha := Word( ( Hi( Image_Element.Alpha ) + Hi( A_Element.Alpha ) ) shl 8 );
                      End;
                  End;
                Filter_Up:
                  Begin
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Word( ( Hi( Image_Element.Scale ) + Hi( B_Element.Scale ) ) shl 8 );
                        Alpha := Word( ( Hi( Image_Element.Alpha ) + Hi( B_Element.Alpha ) ) shl 8 );
                      End;
                  End;
                Filter_Average:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Word( ( Hi( Image_Element.Scale ) +
                                         ( ( Hi( A_Element.Scale ) + Hi( B_Element.Scale ) ) shr 1 ) ) shl 8 );
                        Alpha := Word( ( Hi( Image_Element.Alpha ) +
                                         ( ( Hi( A_Element.Alpha ) + Hi( B_Element.Alpha ) ) shr 1 ) ) shl 8 );
                      End;
                  End;
                Filter_Paeth:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    C_Element := Hold_Previous^[ X ];
                    With Hold_Current^[ Succ( X ) ] do
                      Begin
                        Scale := Word( ( Hi( Image_Element.Scale ) +
                                         PaethPredictor( Hi( A_Element.Scale ), Hi( B_Element.Scale ),
                                                         Hi( C_Element.Scale ) ) ) shl 8 );
                        Alpha := Word( ( Hi( Image_Element.Alpha ) +
                                         PaethPredictor( Hi( A_Element.Alpha ), Hi( B_Element.Alpha ),
                                                         Hi( C_Element.Alpha ) ) ) shl 8 );
                      End;
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    Type16i := Out_Of_Range;
                    Exit;
                  End;
              End; {case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Number_Of_Columns
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          Type16i := My_Result;
                          Exit;
                        End;
                   { Write the line of data to the image here }
                    GrayScale_Alpha_Line16( Hold_Current^, Image );
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the next filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              Type16i := 0;
            else
              Type16i := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'PNG_Decode_Type.GrayScale_Alpha_Read';
      Var
        My_Result: Integer_Type;
        Destination_File: File;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        GrayScale_Alpha_Read := 0;
       { Generate a temp file for the decompressed data }
        Assign( Destination_File, Generate_Unique_FileName_And_Reserve );
       { Decompress the data }
        My_Result := Translate_Data( Compressed, Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Translate_Data error', My_Result );
             {$EndIf}
              GrayScale_Alpha_Read := My_Result;
            End;
       { Here we must reopen the destination data file and translate it to the image }
        My_Result := File_Reset( Destination_File, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Reset error', My_Result );
             {$EndIf}
              GrayScale_Alpha_Read := My_Result;
              Exit;
            End;
        Case Info.Bit_Depth of
          8:
            My_Result := Type8i( Destination_File );
          16:
            My_Result := Type16i( Destination_File );
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_file, Title + ': Unsupported Bit depth' );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {Case Bit_Depth}
       { Close the destination file now that we're done }
        My_Result := File_Close( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Close error', My_Result );
             {$EndIf}
              GrayScale_Alpha_Read := My_Result;
            End;
       { Erase the destination file since we're done }
        My_Result := File_Erase( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Erase error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              GrayScale_Alpha_Read := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - Indexed Read.

    This function attempts to read in an index
    image that relies on a color palette.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function PNG_Decode_Type.Indexed_Read( Image: Pointer; Var Progress: Word ): Integer_Type;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function TypeXi( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Byte_Scale_Array;
          X,
          Y,
          Line_Length: LongInt;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'PNG_Decode_Type.Indexed_Read.TypeXi.Toss';
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' starting' );
           {$EndIf}
            If Hold_Current <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Current, Line_Length );
                  Hold_Current := Nil;
                End;
            If Hold_Previous <> Nil
              then
                Begin
                  FreeMem_Lock( Hold_Previous, Line_Length );
                  Hold_Previous := Nil;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' finished' );
           {$EndIf}
          End;

        Const
          Title = 'PNG_Decode_Type.Indexed_Read.TypeXi';
        Var
          My_Result: Integer_Type;
          Bytes_Per_Row: Word;
          A_Element,
          B_Element,
          C_Element,
          Image_Element,
          Filter_Element: Byte;
          Out_Early: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Out_Early := False;
          Hold_Current := Nil;
          Hold_Previous := Nil;
          Line_Length := ( Info.Width + 2 ) * SizeOf( Image_Element );
          GetMem_Lock( Hold_Current, Line_Length );
          If Hold_Current = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                TypeXi := Memory_Allocation_Error;
                Exit;
              End;
          GetMem_Lock( Hold_Previous, Line_Length );
          If Hold_Previous = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Toss;
                TypeXi := Memory_Allocation_Error;
                Exit;
              End;
         { Read in the first filter element }
          My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting File_Read(1) error', My_Result );
               {$EndIf}
                Toss;
                TypeXi := My_Result;
                Exit;
              End;
         { Set up the interlace method }
          Case Info.Interlace_Method of
            No_Interlace:
              Pass := 8; { Set up for normal }
            Adam7:
              Pass := 1; { Set up for interlace; 7 passes }
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting Data.Info.Interlace_Method out of range' );
               {$EndIf}
                Toss;
                TypeXi := Out_Of_Range;
                Exit;
              End;
          End; {case}
          Repeat
           { Initialize variables }
            X := 0;
            Y := 0;
            FillChar( Hold_Current^, Line_Length, #0 );
            FillChar( Hold_Previous^, Line_Length, #0 );
           { Set up for the pass }
            My_Result := Calculate_For_Pass;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Calculate_For_Pass error', My_Result );
                 {$EndIf}
                  Toss;
                  TypeXi := My_Result;
                  Exit;
                End;
           { Calculate how many bytes are used per row }
            Bytes_Per_Row := Calculate_Bytes( Number_Of_Columns, Info.Bit_Depth );
           { Start the code }
            Repeat
             { Read in the image element }
              My_Result := File_Read( Source, Image_Element, SizeOf( Image_Element ) );
             { Check for read error }
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Toss;
                    TypeXi := My_Result;
                    Exit;
                  End;
             { Apply the filter }
              Case Filter_Element of
                Filter_None:
                  Hold_Current^[ Succ( X ) ] := Image_Element;
                Filter_Sub:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + A_Element );
                  End;
                Filter_Up:
                  Begin
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + B_Element );
                  End;
                Filter_Average:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + ( ( A_Element + B_Element ) shr 1 ) );
                  End;
                Filter_Paeth:
                  Begin
                    A_Element := Hold_Current^[ X ];
                    B_Element := Hold_Previous^[ Succ( X ) ];
                    C_Element := Hold_Previous^[ X ];
                    Hold_Current^[ Succ( X ) ] := Byte( Image_Element + PaethPredictor( A_Element, B_Element, C_Element ) );
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Filter error' );
                   {$EndIf}
                    Toss;
                    TypeXi := Out_Of_Range;
                    Exit;
                  End;
              End; {Case Filter_Element}
              Update_Progress( Progress, 1 );
              Inc( X );
              If X = Bytes_Per_Row
                then
                  Begin
                    My_Result := Pass_Calculate;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Pass_Calculate error', My_Result );
                         {$EndIf}
                          Toss;
                          TypeXi := My_Result;
                          Exit;
                        End;
                   { Write the line to the image here }
                    My_Result := Indexed_Line8( Hold_Current^, Bytes_Per_Row, Image );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Indexed_Line8 error', My_Result );
                         {$EndIf}
                          Toss;
                          TypeXi := My_Result;
                          Exit;
                        End;
                   { Copy the current scanline to the prevous place}
                    Fast_Duplicate( Hold_Current^, Hold_Previous^, Line_Length );
                   { Set up for next line }
                    X := 0;
                    Inc( Y );
                    Inc( Where_Row, Row_Adjust );
                   { Read in the new filter element }
                    My_Result := File_Read( Source, Filter_Element, SizeOf( Filter_Element ) );
                  End;
             {$IfDef MSDOS}
             { No need to continue processing if we exceed the image height }
              Out_Early := ( Pass > 6 ) and ( Y > Image_Height );
             {$EndIf}
            Until ( Y >= Number_Of_Rows ) or ( My_Result <> 0 ) or Out_Early;
            Inc( Pass );
          Until ( Pass > 7 ) or ( My_Result <> 0 ) or Out_Early;
         { Dispose of memory }
          Toss;
         { Set error code unless it's just from reading past the end of file }
          Case My_Result of
            100:
              TypeXi := 0;
            else
              TypeXi := My_Result;
          End; {case}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'PNG_Decode_Type.Indexed_Read';
      Var
        My_Result: Integer_Type;
        Destination_File: File;
       Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Indexed_Read := 0;
       { Generate a temp file for the decompressed data }
        Assign( Destination_File, Generate_Unique_FileName_And_Reserve );
       { Decompress the data }
        My_Result := Translate_Data( Compressed, Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Translate_Data error', My_Result );
             {$EndIf}
              Indexed_Read := My_Result;
            End;
       { Here we must reopen the destination data file and translate it to the image }
        My_Result := File_Reset( Destination_File, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Reset error', My_Result );
             {$EndIf}
              Indexed_Read := My_Result;
              Exit;
            End;
        Case Info.Bit_Depth of
          1, 2, 4, 8:
            My_Result := TypeXi( Destination_File );
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Unsupported bit depth:', Info.Bit_Depth );
             {$EndIf}
              Indexed_Read := Unsupported_Format;
            End;
        End; {Case}
       { Close the destination file now that we're done }
        My_Result := File_Close( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Close error', My_Result );
             {$EndIf}
              Indexed_Read := My_Result;
            End;
       { Erase the destination file since we're done }
        My_Result := File_Erase( Destination_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Erase error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              Indexed_Read := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
       End;

(*************************************************

  Function:  PNG Decode Type - Read unknown.

    This function reads an unknown kind of chunk,
    and ignores the data.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PNG_Decode_Type.Read_Unknown( Var Infile: File; Amount: LongInt ): Integer_Type;
      Const
        Title = 'PNG_Decode_Type.Read_Unknown';
      Var
        My_Result: Integer_Type;
        Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        While ( My_Result = 0 ) and ( Amount > 0 ) do
          Begin
            My_Result := File_Read( Infile, Data, 1 );
            Dec( Amount );
          End;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Read error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicPngCr.' + Title + ': File_Read error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Read_Unknown := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, amount is', Amount );
       {$EndIf}
      End;

(*************************************************

  Function:  PNG Decode Type - Read IHDR.

    This function reads in the IHDR chunk which is
    the PNG chunk that holds the image
    information.  This chunk is manditory and
    holds all the image size and style
    information.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function PNG_Decode_Type.Read_IHDR( Var Infile: File; Amount: LongInt; Var Data: IHDR_Chunk_Type ): Integer_Type;
      Const
        Title = 'PNG_Decode_Type.Read_IHDR';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_IHDR := 0;
       { Exit if the length is wrong }
        If Amount > SizeOf( Data )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, IHDR chunk size is too big!' );
             {$EndIf}
              Read_IHDR := Invalid_Structure;
              Exit;
            End;
       { Read in information }
        My_Result := File_Read( InFile, Data, Amount );
       { Check for errors }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: File_Read error', My_Result );
             {$EndIf}
              Read_IHDR := My_Result;
              Exit;
            End;
        With Data do
          Begin
           { Swap the values if needed }
            SwapLongWord( Width, NeedSwap );
            SwapLongWord( Height, NeedSwap );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' --- IHDR read successful' );
            TWriteLnInt( Trace_File, Title + ' --- Width is ', Width );
            TWriteLnInt( Trace_File, Title + ' --- Height is ', Height );
            TWriteLnInt( Trace_File, Title + ' --- Bit depth is', Bit_Depth );
            TWriteLnInt( Trace_File, Title + ' --- Color type is', Color_Type );
            TWriteLnInt( Trace_File, Title + ' --- Compression method is', Compression_Method );
            TWriteLnInt( Trace_File, Title + ' --- Filter method is', Filter_Method );
            TWriteLnInt( Trace_File, Title + ' --- Interlace method is', Interlace_Method );
           {$EndIf}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  PNG Decode Type - Read IDAT

    This function reads in the IDAT
    chunk which is the PNG chunk that
    holds the compressed image data. The
    data is then stored in the
    compressed file for later use.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function PNG_Decode_Type.Read_IDAT( Var Infile: File; Amount: LongInt; Var Progress: Word ): Integer_Type;
      Const
        Title = 'PNG_Decode_Type.Read_IDAT';
      Var
        My_Result: Integer_Type;
        Byte_Data: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { For all the bytes in the chunk... }
        While ( My_Result = 0 ) and ( Amount > 0 ) do
          Begin
           { Read in the byte }
            My_Result := File_Read( Infile, Byte_Data, 1 );
           { Check for error }
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Read_IDAT := My_Result;
                  Exit;
                End;
           { Write the byte in the compressed file }
            My_Result := File_Write( Compressed, Byte_Data, 1 );
           { Check for error }
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Write error', My_Result );
                 {$EndIf}
                  Read_IDAT := My_Result;
                  Exit;
                End;
           { Update the progress and the index }
            Update_Progress( Progress, 1 );
            Dec( Amount );
          End;
       {$I+} { Resume I/O error checking }
       { Set the return code }
        Read_IDAT := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - Read PLTE.

    This function reads in a PNG palette chunk and
    update the palette array.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PNG_Decode_Type.Read_PLTE( Var Infile: File; Amount: LongInt ): Integer_Type;
      Const
        Title = 'PNG_Decode_Type.Read_PLTE';
      Var
        My_Result: LongInt;
        PLTE_Palette: PLTE_Chunk_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Read_PLTE := 0;
       { Exit if the block size is zero }
        If Amount <= 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, 0 length' );
             {$EndIf}
              Exit;
            End;
       { Exit if the blocksize is too big }
        If Amount > SizeOf( PLTE_Palette )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Chunk size too big!' );
             {$EndIf}
              Read_PLTE := Invalid_Structure;
              Exit;
            End;
       { Read the palette }
        My_Result := File_Read( Infile, PLTE_Palette, Amount );
       { Exit if the read failed }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_PLTE := My_Result;
              Exit;
            End;
       { Determine the amount of entries in the palette }
        Palette_Size := Pred( Amount div 3 );
       { Convert from PLTE data to my palette }
        Palette_Convert( PLTE_Palette );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, size is', Amount );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - Read TRNS.

    This function reads in a PNG transparenncy
    chunk and update the palette array.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function PNG_Decode_Type.Read_TRNS( Var Infile: File; Amount: LongInt ): Integer_Type;
      Const
        Title = 'PNG_Decode_Type.Read_TRNS';
      Var
        My_Result: LongInt;
        Alphas: Transparency_Chunk_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Info.Color_Type of
          0: { this should only have 2 bytes }
            Begin
              If Amount <> SizeOf( Transparent.Red )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Size' );
                   {$EndIf}
                    Read_TRNS := Invalid_Format;
                    Exit;
                  End;
              My_Result := File_Read( Infile, Transparent.Red, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(1) error', My_Result );
                   {$EndIf}
                    Read_TRNS := My_Result;
                    Exit;
                  End;
              With Transparent do
                Begin
                  SwapWord( Red, NeedSwap );
                  Blue := Red;
                  Green := Red;
                End;
              Use_Transparent := True;
            End;
          2: { This should only have 6 bytes }
            Begin
              If Amount <> SizeOf( Transparent )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Size' );
                   {$EndIf}
                    Read_TRNS := Invalid_Format;
                    Exit;
                  End;
              My_Result := File_Read( Infile, Transparent, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Read_TRNS := My_Result;
                    Exit;
                  End;
              With Transparent do
                Begin
                  SwapWord( Red, NeedSwap );
                  SwapWord( Blue, NeedSwap );
                  SwapWord( Green, NeedSwap );
                End;
              Use_Transparent := True;
            End;
          3: { This should only have at most 256 bytes }
            Begin
              If Amount > SizeOf( Alphas )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Invalid Size' );
                   {$EndIf}
                    Read_TRNS := Invalid_Format;
                    Exit;
                  End;
              My_Result := File_Read( Infile, Alphas, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(3) error', My_Result );
                   {$EndIf}
                    Read_TRNS := My_Result;
                    Exit;
                  End;
             { Go through the whole array and remap the colors with the new alphas }
              Set_Alphas( Alphas, Amount );
            End;
          else { This shouldn't happen, but we'll ignore it }
            Begin
             {$IfDef Trace}
              TWRiteLn( Trace_File, Title + ': Invalid Color_Type' );
             {$EndIf}
            End;
        End; {case}
       { Read the amount & Set return code }
        Read_TRNS := Read_Unknown( Infile, Amount );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, size is', Amount );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - Read BKGD.

    This procedure must be overridden.

*************************************************)

    Function PNG_Decode_Type.Read_BKGD( Var Infile: File; Amount: LongInt ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.Read_BKGD called' );
       {$EndIf}
        Read_BKGD := Invalid_Function;
      End;

(*************************************************

  Procedure:  PNG Decode Type - Palette Convert.

    This procedure must be overridden.

*************************************************)

    Procedure PNG_Decode_Type.Palette_Convert( Var PLTE_Palette: PLTE_Chunk_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.Palette_Convert called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  PNG Decode Type - Set Alphas.

    This procedure must be overridden.

*************************************************)

    Procedure PNG_Decode_Type.Set_Alphas( Var Alphas: Transparency_Chunk_Type; Amount: Word );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Decode_Type.Set_Alphas called' );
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
    WriteOut( 'PicPngCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicPngCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( PNG_Header ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PNG_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'PNG_Header size error', SizeOf( PNG_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPngCr: PNG_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Chunk_Header ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Chunk_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Chunk_Header size error', SizeOf( Chunk_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPngCr: Chunk_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Chunk_Ender ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Chunk_Ender size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Chunk_Ender size error', SizeOf( Chunk_Ender ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPngCr: Chunk_Ender size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( IHDR_Chunk_Type ) <> 13
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'IHDR_Chunk_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'IHDR_Chunk_Type size error', SizeOf( IHDR_Chunk_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPngCr: IHDR_Chunk_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Three_Byte_Color ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Three_Byte_Color size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Three_Byte_Color size error', SizeOf( Three_Byte_Color ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPngCr: Three_Byte_Color size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Three_Word_Color ) <> 6
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Three_Word_Color size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Three_Word_Color size error', SizeOf( Three_Word_Color ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicPngCr: Three_Word_Color size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicPngCr started' );
   {$EndIf}
  End.


