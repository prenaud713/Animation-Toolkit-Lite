(*****************************************************************************

  MiscBase
    Unit version 1.65

  This unit contains shared information and routines.

  Features:
    Many routines are optimized in assembler for fastest performance.

  Limitations.
    Only supports Intel version of BeOS.
    The comp type doesn't always work right with Speed Pascal/2.

  Versions
    1.00 - Seperated from ImgBase.
    1.10 - Altered code to compile under Sibyl.
    1.20 - Altered code to support the Free Pascal compiler.
    1.21 - Updated code to support BeOS. (intel only)
    1.22 - Updated code to support tracing.
    1.23 - Updated code to support Linux.
    1.30 - Updated code to support Delphi and Windows64.
    1.40 - Reloated SwapWord and SwapLongWord routines to this unit.
    1.41 - Updated Fast_Duplicate for faster performance.
    1.42 - Updated code with ArcCos function
    1.43 - Added common type definitions and character data to unit.
    1.44 - Updated code for speed.
    1.45 - Added additional routines.
    1.50 - Added types and routines to support using 64 bit integers.
    1.51 - Updated code for better tracing.
    1.52 - Minor changes for speed.
    1.53 - Moved routine here from PixelsT & minor improvements.
    1.54 - More minor improvements.
    1.55 - Added Arm32 code.
    1.56 - Added Intel16 code.
    1.57 - Added new combined procedure for Sine & Cosine.
    1.58 - Moved procedure here from ScrnBufC.
    1.59 - Minor alterations for speed.
    1.60 - Removed Faster_Copy routine due to redundency.
    1.61 - Added the Clip function.
    1.62 - Added Arm 64 bit code.
    1.63 - Various optimizations for speed.
    1.64 - More optimizations.
    1.65 - Tweaks to AMD 64-bit code for additional speed.

  Authors:
    Paul Renaud - 2015-2025, 2003, 2002, 2000, 1999, 1996, 1992.

  Dedication:
    To my mother Maria C.

  Compilers:
    Turbo Pascal version 6.0+
    Speed Pascal/2 version 1.51+
    Virtual Pascal version 2.1
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS, Haiku Intel(32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
    Windows Intel(32/64).

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit MiscBase;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set unit up for overlays & numeric co-processor }
   {$EndIf}

    Const
     { These are defined for units }
      Float_Zero = 0.0;
      Float_One = 1.0;

     { Defines the largest size of a memory block }
     {$IfDef MSDOS}
      Memory_Block_Limit = 65535;
     {$Else}
      Memory_Block_Limit = 2147000000;
     {$EndIf}

     { This value determines which code to use }
      Small_Limit = 700;

    Type
     { Defines a common type }
     {$IfDef MSDOS}
      LongWord = LongInt;
     {$Else}
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
     {$Else}
     {$IfDef FreePascal}
      LongWord = Cardinal;
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {DOS}

     { Defines element types for certain operations }
     {$IfDef MSDOS}
      Real_Type = Single;
      Word_Type = Word;
      Integer_Type = Integer;
     {$Else}
     {$IfDef SpeedPascal}
      Real_Type = Single;
      Word_Type = LongWord;
      Integer_Type = LongInt;
     {$Else}
     {$IfDef VirtualPascal}
      Real_Type = Single;
      Word_Type = Cardinal;
      Integer_Type = LongInt;
     {$Else}
     {$IfDef FreePascal}
      Real_Type = Single;
      Word_Type = Cardinal;
      Integer_Type = LongInt;
     {$Else}
     {$IfDef Delphi}
      Real_Type = Single;
      Word_Type = LongWord;
      Integer_Type = LongInt;
      Integer = SmallInt;  { Redefine integer to 16 bits for delphi }
     {$Else}
      Real_Type = ?;
      Word_Type = ?;
      Integer_Type = ?;
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}
     {$EndIf} {DOS}

     { Define the 64 bit type }
     {$IfDef XLongInteger}
      XLongInt_Type = Int64;
     {$Else}
     {$IfDef SpeedPascal}
      XLongInt_Type = Double;  { Speed Pascal/2 doesn't support Comp }
     {$Else}
      XLongInt_Type = Comp;
     {$EndIf} {SP}
     {$EndIf} {XLongInteger}
      XLongInt = XLongInt_Type;

     { This defines the basic memory array }
      Memory_Type = packed Array[ 1 .. Memory_Block_Limit ] of Byte;

     { Data type used to hold values for circle plotting calcuations }
      DType = packed Array[ 1 .. 2 ] of LongInt;  { DO NOT CHANGE for assembler }
      TType = packed Array[ 1 .. 9 ] of LongInt;  { DO NOT CHANGE for assembler }

     { Data type used to hold values for circle plotting calcuations }
      DXType = Array[ 1 .. 2 ] of XLongInt;
      TXType = Array[ 1 .. 9 ] of XLongInt;

     { Object to hold the data of the arc coordinates. }
      Arc_Coordinates_Type = Object
                               Center_X_Coordinate,
                               Center_Y_Coordinate,
                               Start_X_Coordinate,
                               Start_Y_Coordinate,
                               Finish_X_Coordinate,
                               Finish_Y_Coordinate: Integer;
                               Constructor Start;
                               Destructor Finish;
                               Function Which_Quad( Start_Angle, Finish_Angle, Quad_Start, Quad_Finish: Word_Type;
                                                    Var Start_, Stop: Integer_Type ): Byte;
                             End;

     { Definition of the standard Integer point data structure. }
      Point_Type = packed Record
                     X,
                     Y: Integer;
                   End;

     { Definition of an array of standard Integer points. - DO NOT CHANGE! }
      Points_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Point_Type ) ) ] of Point_Type;

     { Defines a basic data structure for the character constants }
      My_Data_Type = packed Array[ 1 .. 8 ] of Byte;

    Const
     { This constant defines the information needed to draw basic bitmap characters }
      My_Data_Block: Array[ 0 .. 255 ] of My_Data_Type =
                     ( ( $00, $00, $00, $00, $00, $00, $00, $00 ),
                       ( $7E, $81, $A5, $81, $BD, $99, $81, $7E ),
                       ( $7E, $FF, $DB, $FF, $C3, $E7, $FF, $7E ),
                       ( $6C, $FE, $FE, $FE, $7C, $38, $10, $00 ),
                       ( $10, $38, $7C, $FE, $7C, $38, $10, $00 ),
                       ( $38, $7C, $38, $FE, $FE, $92, $10, $7C ),
                       ( $00, $10, $38, $7C, $FE, $7C, $38, $7C ),
                       ( $00, $00, $18, $3C, $3C, $18, $00, $00 ),
                       ( $FF, $FF, $E7, $C3, $C3, $E7, $FF, $FF ),
                       ( $00, $3C, $66, $42, $42, $66, $3C, $00 ),
                       ( $FF, $C3, $99, $BD, $BD, $99, $C3, $FF ),
                       ( $0F, $07, $0F, $7D, $CC, $CC, $CC, $78 ),
                       ( $3C, $66, $66, $66, $3C, $18, $7E, $18 ),
                       ( $3F, $33, $3F, $30, $30, $70, $F0, $E0 ),
                       ( $7F, $63, $7F, $63, $63, $67, $E6, $C0 ),
                       ( $99, $5A, $3C, $E7, $E7, $3C, $5A, $99 ),
                       ( $80, $E0, $F8, $FE, $F8, $E0, $80, $00 ),
                       ( $02, $0E, $3E, $FE, $3E, $0E, $02, $00 ),
                       ( $18, $3C, $7E, $18, $18, $7E, $3C, $18 ),
                       ( $66, $66, $66, $66, $66, $00, $66, $00 ),
                       ( $7F, $DB, $DB, $7B, $1B, $1B, $1B, $00 ),
                       ( $3E, $63, $38, $6C, $6C, $38, $86, $FC ),
                       ( $00, $00, $00, $00, $7E, $7E, $7E, $00 ),
                       ( $18, $3C, $7E, $18, $7E, $3C, $18, $FF ),
                       ( $18, $3C, $7E, $18, $18, $18, $18, $00 ),
                       ( $18, $18, $18, $18, $7E, $3C, $18, $00 ),
                       ( $00, $18, $0C, $FE, $0C, $18, $00, $00 ),
                       ( $00, $30, $60, $FE, $60, $30, $00, $00 ),
                       ( $00, $00, $C0, $C0, $C0, $FE, $00, $00 ),
                       ( $00, $24, $66, $FF, $66, $24, $00, $00 ),
                       ( $00, $18, $3C, $7E, $FF, $FF, $00, $00 ),
                       ( $00, $FF, $FF, $7E, $3C, $18, $00, $00 ),
                       ( $00, $00, $00, $00, $00, $00, $00, $00 ),
                       ( $18, $3C, $3C, $18, $18, $00, $18, $00 ),
                       ( $6C, $6C, $6C, $00, $00, $00, $00, $00 ),
                       ( $6C, $6C, $FE, $6C, $FE, $6C, $6C, $00 ),
                       ( $18, $7E, $C0, $7C, $06, $FC, $18, $00 ),
                       ( $00, $C6, $CC, $18, $30, $66, $C6, $00 ),
                       ( $38, $6C, $38, $76, $DC, $CC, $76, $00 ),
                       ( $30, $30, $60, $00, $00, $00, $00, $00 ),
                       ( $18, $30, $60, $60, $60, $30, $18, $00 ),
                       ( $60, $30, $18, $18, $18, $30, $60, $00 ),
                       ( $00, $66, $3C, $FF, $3C, $66, $00, $00 ),
                       ( $00, $18, $18, $7E, $18, $18, $00, $00 ),
                       ( $00, $00, $00, $00, $00, $18, $18, $30 ),
                       ( $00, $00, $00, $7E, $00, $00, $00, $00 ),
                       ( $00, $00, $00, $00, $00, $18, $18, $00 ),
                       ( $06, $0C, $18, $30, $60, $C0, $80, $00 ),
                       ( $7C, $CE, $DE, $F6, $E6, $C6, $7C, $00 ),
                       ( $30, $70, $30, $30, $30, $30, $FC, $00 ),
                       ( $78, $CC, $0C, $38, $60, $CC, $FC, $00 ),
                       ( $78, $CC, $0C, $38, $0C, $CC, $78, $00 ),
                       ( $1C, $3C, $6C, $CC, $FE, $0C, $1E, $00 ),
                       ( $FC, $C0, $F8, $0C, $0C, $CC, $78, $00 ),
                       ( $38, $60, $C0, $F8, $CC, $CC, $78, $00 ),
                       ( $FC, $CC, $0C, $18, $30, $30, $30, $00 ),
                       ( $78, $CC, $CC, $78, $CC, $CC, $78, $00 ),
                       ( $78, $CC, $CC, $7C, $0C, $18, $70, $00 ),
                       ( $00, $18, $18, $00, $00, $18, $18, $00 ),
                       ( $00, $18, $18, $00, $00, $18, $18, $30 ),
                       ( $18, $30, $60, $C0, $60, $30, $18, $00 ),
                       ( $00, $00, $7E, $00, $7E, $00, $00, $00 ),
                       ( $60, $30, $18, $0C, $18, $30, $60, $00 ),
                       ( $3C, $66, $0C, $18, $18, $00, $18, $00 ),
                       ( $7C, $C6, $DE, $DE, $DC, $C0, $7C, $00 ),
                       ( $30, $78, $CC, $CC, $FC, $CC, $CC, $00 ),
                       ( $FC, $66, $66, $7C, $66, $66, $FC, $00 ),
                       ( $3C, $66, $C0, $C0, $C0, $66, $3C, $00 ),
                       ( $F8, $6C, $66, $66, $66, $6C, $F8, $00 ),
                       ( $FE, $62, $68, $78, $68, $62, $FE, $00 ),
                       ( $FE, $62, $68, $78, $68, $60, $F0, $00 ),
                       ( $3C, $66, $C0, $C0, $CE, $66, $3A, $00 ),
                       ( $CC, $CC, $CC, $FC, $CC, $CC, $CC, $00 ),
                       ( $78, $30, $30, $30, $30, $30, $78, $00 ),
                       ( $1E, $0C, $0C, $0C, $CC, $CC, $78, $00 ),
                       ( $E6, $66, $6C, $78, $6C, $66, $E6, $00 ),
                       ( $F0, $60, $60, $60, $62, $66, $FE, $00 ),
                       ( $C6, $EE, $FE, $FE, $D6, $C6, $C6, $00 ),
                       ( $C6, $E6, $F6, $DE, $CE, $C6, $C6, $00 ),
                       ( $38, $6C, $C6, $C6, $C6, $6C, $38, $00 ),
                       ( $FC, $66, $66, $7C, $60, $60, $F0, $00 ),
                       ( $7C, $C6, $C6, $C6, $D6, $7C, $0E, $00 ),
                       ( $FC, $66, $66, $7C, $6C, $66, $E6, $00 ),
                       ( $7C, $C6, $E0, $78, $0E, $C6, $7C, $00 ),
                       ( $FC, $B4, $30, $30, $30, $30, $78, $00 ),
                       ( $CC, $CC, $CC, $CC, $CC, $CC, $FC, $00 ),
                       ( $CC, $CC, $CC, $CC, $CC, $78, $30, $00 ),
                       ( $C6, $C6, $C6, $C6, $D6, $FE, $6C, $00 ),
                       ( $C6, $C6, $6C, $38, $6C, $C6, $C6, $00 ),
                       ( $CC, $CC, $CC, $78, $30, $30, $78, $00 ),
                       ( $FE, $C6, $8C, $18, $32, $66, $FE, $00 ),
                       ( $78, $60, $60, $60, $60, $60, $78, $00 ),
                       ( $C0, $60, $30, $18, $0C, $06, $02, $00 ),
                       ( $78, $18, $18, $18, $18, $18, $78, $00 ),
                       ( $10, $38, $6C, $C6, $00, $00, $00, $00 ),
                       ( $00, $00, $00, $00, $00, $00, $00, $FF ),
                       ( $30, $30, $18, $00, $00, $00, $00, $00 ),
                       ( $00, $00, $78, $0C, $7C, $CC, $76, $00 ),
                       ( $E0, $60, $60, $7C, $66, $66, $DC, $00 ),
                       ( $00, $00, $78, $CC, $C0, $CC, $78, $00 ),
                       ( $1C, $0C, $0C, $7C, $CC, $CC, $76, $00 ),
                       ( $00, $00, $78, $CC, $FC, $C0, $78, $00 ),
                       ( $38, $6C, $64, $F0, $60, $60, $F0, $00 ),
                       ( $00, $00, $76, $CC, $CC, $7C, $0C, $F8 ),
                       ( $E0, $60, $6C, $76, $66, $66, $E6, $00 ),
                       ( $30, $00, $70, $30, $30, $30, $78, $00 ),
                       ( $0C, $00, $1C, $0C, $0C, $CC, $CC, $78 ),
                       ( $E0, $60, $66, $6C, $78, $6C, $E6, $00 ),
                       ( $70, $30, $30, $30, $30, $30, $78, $00 ),
                       ( $00, $00, $CC, $FE, $FE, $D6, $D6, $00 ),
                       ( $00, $00, $B8, $CC, $CC, $CC, $CC, $00 ),
                       ( $00, $00, $78, $CC, $CC, $CC, $78, $00 ),
                       ( $00, $00, $DC, $66, $66, $7C, $60, $F0 ),
                       ( $00, $00, $76, $CC, $CC, $7C, $0C, $1E ),
                       ( $00, $00, $DC, $76, $62, $60, $F0, $00 ),
                       ( $00, $00, $7C, $C0, $70, $1C, $F8, $00 ),
                       ( $10, $30, $FC, $30, $30, $34, $18, $00 ),
                       ( $00, $00, $CC, $CC, $CC, $CC, $76, $00 ),
                       ( $00, $00, $CC, $CC, $CC, $78, $30, $00 ),
                       ( $00, $00, $C6, $C6, $D6, $FE, $6C, $00 ),
                       ( $00, $00, $C6, $6C, $38, $6C, $C6, $00 ),
                       ( $00, $00, $CC, $CC, $CC, $7C, $0C, $F8 ),
                       ( $00, $00, $FC, $98, $30, $64, $FC, $00 ),
                       ( $1C, $30, $30, $E0, $30, $30, $1C, $00 ),
                       ( $18, $18, $18, $00, $18, $18, $18, $00 ),
                       ( $E0, $30, $30, $1C, $30, $30, $E0, $00 ),
                       ( $76, $DC, $00, $00, $00, $00, $00, $00 ),
                       ( $00, $10, $38, $6C, $C6, $C6, $FE, $00 ),
                       ( $7C, $C6, $C0, $C6, $7C, $0C, $06, $7C ),
                       ( $00, $CC, $00, $CC, $CC, $CC, $76, $00 ),
                       ( $1C, $00, $78, $CC, $FC, $C0, $78, $00 ),
                       ( $7E, $81, $3C, $06, $3E, $66, $3B, $00 ),
                       ( $CC, $00, $78, $0C, $7C, $CC, $76, $00 ),
                       ( $E0, $00, $78, $0C, $7C, $CC, $76, $00 ),
                       ( $30, $30, $78, $0C, $7C, $CC, $76, $00 ),
                       ( $00, $00, $7C, $C6, $C0, $78, $0C, $38 ),
                       ( $7E, $81, $3C, $66, $7E, $60, $3C, $00 ),
                       ( $CC, $00, $78, $CC, $FC, $C0, $78, $00 ),
                       ( $E0, $00, $78, $CC, $FC, $C0, $78, $00 ),
                       ( $CC, $00, $70, $30, $30, $30, $78, $00 ),
                       ( $7C, $82, $38, $18, $18, $18, $3C, $00 ),
                       ( $E0, $00, $70, $30, $30, $30, $78, $00 ),
                       ( $C6, $10, $7C, $C6, $FE, $C6, $C6, $00 ),
                       ( $30, $30, $00, $78, $CC, $FC, $CC, $00 ),
                       ( $1C, $00, $FC, $60, $78, $60, $FC, $00 ),
                       ( $00, $00, $7F, $0C, $7F, $CC, $7F, $00 ),
                       ( $3E, $6C, $CC, $FE, $CC, $CC, $CE, $00 ),
                       ( $78, $84, $00, $78, $CC, $CC, $78, $00 ),
                       ( $00, $CC, $00, $78, $CC, $CC, $78, $00 ),
                       ( $00, $E0, $00, $78, $CC, $CC, $78, $00 ),
                       ( $78, $84, $00, $CC, $CC, $CC, $76, $00 ),
                       ( $00, $E0, $00, $CC, $CC, $CC, $76, $00 ),
                       ( $00, $CC, $00, $CC, $CC, $7C, $0C, $F8 ),
                       ( $C3, $18, $3C, $66, $66, $3C, $18, $00 ),
                       ( $CC, $00, $CC, $CC, $CC, $CC, $78, $00 ),
                       ( $18, $18, $7E, $C0, $C0, $7E, $18, $18 ),
                       ( $38, $6C, $64, $F0, $60, $E6, $FC, $00 ),
                       ( $CC, $CC, $78, $30, $FC, $30, $FC, $30 ),
                       ( $F8, $CC, $CC, $FA, $C6, $CF, $C6, $C3 ),
                       ( $0E, $1B, $18, $3C, $18, $18, $D8, $70 ),
                       ( $1C, $00, $78, $0C, $7C, $CC, $76, $00 ),
                       ( $38, $00, $70, $30, $30, $30, $78, $00 ),
                       ( $00, $1C, $00, $78, $CC, $CC, $78, $00 ),
                       ( $00, $1C, $00, $CC, $CC, $CC, $76, $00 ),
                       ( $00, $F8, $00, $B8, $CC, $CC, $CC, $00 ),
                       ( $FC, $00, $CC, $EC, $FC, $DC, $CC, $00 ),
                       ( $3C, $6C, $6C, $3E, $00, $7E, $00, $00 ),
                       ( $38, $6C, $6C, $38, $00, $7C, $00, $00 ),
                       ( $18, $00, $18, $18, $30, $66, $3C, $00 ),
                       ( $00, $00, $00, $FC, $C0, $C0, $00, $00 ),
                       ( $00, $00, $00, $FC, $0C, $0C, $00, $00 ),
                       ( $C6, $CC, $D8, $36, $6B, $C2, $84, $0F ),
                       ( $C3, $C6, $CC, $DB, $37, $6D, $CF, $03 ),
                       ( $18, $00, $18, $18, $3C, $3C, $18, $00 ),
                       ( $00, $33, $66, $CC, $66, $33, $00, $00 ),
                       ( $00, $CC, $66, $33, $66, $CC, $00, $00 ),
                       ( $22, $88, $22, $88, $22, $88, $22, $88 ),
                       ( $55, $AA, $55, $AA, $55, $AA, $55, $AA ),
                       ( $DD, $77, $DD, $77, $DD, $77, $DD, $77 ),
                       ( $18, $18, $18, $18, $18, $18, $18, $18 ),
                       ( $18, $18, $18, $18, $F8, $18, $18, $18 ),
                       ( $18, $18, $F8, $18, $F8, $18, $18, $18 ),
                       ( $36, $36, $36, $36, $F6, $36, $36, $36 ),
                       ( $00, $00, $00, $00, $FE, $36, $36, $36 ),
                       ( $00, $00, $F8, $18, $F8, $18, $18, $18 ),
                       ( $36, $36, $F6, $06, $F6, $36, $36, $36 ),
                       ( $36, $36, $36, $36, $36, $36, $36, $36 ),
                       ( $00, $00, $FE, $06, $F6, $36, $36, $36 ),
                       ( $36, $36, $F6, $06, $FE, $00, $00, $00 ),
                       ( $36, $36, $36, $36, $FE, $00, $00, $00 ),
                       ( $18, $18, $F8, $18, $F8, $00, $00, $00 ),
                       ( $00, $00, $00, $00, $F8, $18, $18, $18 ),
                       ( $18, $18, $18, $18, $1F, $00, $00, $00 ),
                       ( $18, $18, $18, $18, $FF, $00, $00, $00 ),
                       ( $00, $00, $00, $00, $FF, $18, $18, $18 ),
                       ( $18, $18, $18, $18, $1F, $18, $18, $18 ),
                       ( $00, $00, $00, $00, $FF, $00, $00, $00 ),
                       ( $18, $18, $18, $18, $FF, $18, $18, $18 ),
                       ( $18, $18, $1F, $18, $1F, $18, $18, $18 ),
                       ( $36, $36, $36, $36, $37, $36, $36, $36 ),
                       ( $36, $36, $37, $30, $3F, $00, $00, $00 ),
                       ( $00, $00, $3F, $30, $37, $36, $36, $36 ),
                       ( $36, $36, $F7, $00, $FF, $00, $00, $00 ),
                       ( $00, $00, $FF, $00, $F7, $36, $36, $36 ),
                       ( $36, $36, $37, $30, $37, $36, $36, $36 ),
                       ( $00, $00, $FF, $00, $FF, $00, $00, $00 ),
                       ( $36, $36, $F7, $00, $F7, $36, $36, $36 ),
                       ( $18, $18, $FF, $00, $FF, $00, $00, $00 ),
                       ( $36, $36, $36, $36, $FF, $00, $00, $00 ),
                       ( $00, $00, $FF, $00, $FF, $18, $18, $18 ),
                       ( $00, $00, $00, $00, $FF, $36, $36, $36 ),
                       ( $36, $36, $36, $36, $3F, $00, $00, $00 ),
                       ( $18, $18, $1F, $18, $1F, $00, $00, $00 ),
                       ( $00, $00, $1F, $18, $1F, $18, $18, $18 ),
                       ( $00, $00, $00, $00, $3F, $36, $36, $36 ),
                       ( $36, $36, $36, $36, $FF, $36, $36, $36 ),
                       ( $18, $18, $FF, $18, $FF, $18, $18, $18 ),
                       ( $18, $18, $18, $18, $F8, $00, $00, $00 ),
                       ( $00, $00, $00, $00, $1F, $18, $18, $18 ),
                       ( $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF ),
                       ( $00, $00, $00, $00, $FF, $FF, $FF, $FF ),
                       ( $F0, $F0, $F0, $F0, $F0, $F0, $F0, $F0 ),
                       ( $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F ),
                       ( $FF, $FF, $FF, $FF, $00, $00, $00, $00 ),
                       ( $00, $00, $76, $DC, $C8, $DC, $76, $00 ),
                       ( $00, $78, $CC, $F8, $CC, $F8, $C0, $C0 ),
                       ( $00, $FC, $CC, $C0, $C0, $C0, $C0, $00 ),
                       ( $00, $00, $FE, $6C, $6C, $6C, $6C, $00 ),
                       ( $FC, $CC, $60, $30, $60, $CC, $FC, $00 ),
                       ( $00, $00, $7E, $D8, $D8, $D8, $70, $00 ),
                       ( $00, $66, $66, $66, $66, $7C, $60, $C0 ),
                       ( $00, $76, $DC, $18, $18, $18, $18, $00 ),
                       ( $FC, $30, $78, $CC, $CC, $78, $30, $FC ),
                       ( $38, $6C, $C6, $FE, $C6, $6C, $38, $00 ),
                       ( $38, $6C, $C6, $C6, $6C, $6C, $EE, $00 ),
                       ( $1C, $30, $18, $7C, $CC, $CC, $78, $00 ),
                       ( $00, $00, $7E, $DB, $DB, $7E, $00, $00 ),
                       ( $06, $0C, $7E, $DB, $DB, $7E, $60, $C0 ),
                       ( $38, $60, $C0, $F8, $C0, $60, $38, $00 ),
                       ( $78, $CC, $CC, $CC, $CC, $CC, $CC, $00 ),
                       ( $00, $7E, $00, $7E, $00, $7E, $00, $00 ),
                       ( $18, $18, $7E, $18, $18, $00, $7E, $00 ),
                       ( $60, $30, $18, $30, $60, $00, $FC, $00 ),
                       ( $18, $30, $60, $30, $18, $00, $FC, $00 ),
                       ( $0E, $1B, $1B, $18, $18, $18, $18, $18 ),
                       ( $18, $18, $18, $18, $18, $D8, $D8, $70 ),
                       ( $18, $18, $00, $7E, $00, $18, $18, $00 ),
                       ( $00, $76, $DC, $00, $76, $DC, $00, $00 ),
                       ( $38, $6C, $6C, $38, $00, $00, $00, $00 ),
                       ( $00, $00, $00, $18, $18, $00, $00, $00 ),
                       ( $00, $00, $00, $00, $18, $00, $00, $00 ),
                       ( $0F, $0C, $0C, $0C, $EC, $6C, $3C, $1C ),
                       ( $58, $6C, $6C, $6C, $6C, $00, $00, $00 ),
                       ( $70, $98, $30, $60, $F8, $00, $00, $00 ),
                       ( $00, $00, $3C, $3C, $3C, $3C, $00, $00 ),
                       ( $00, $00, $00, $00, $00, $00, $00, $00 ) );

(***************************************

  Procedure:  Fill word 2.

    This procedure fills the destination
    with the given word data in Source.
    Length is assumed to be the length
    in words, not bytes.

***************************************)

    Procedure FillWord2( Var Destination; Length: Word_Type; Source: Word );

(***************************************

  Procedure:  Roll Point.

    This routine rolls a point about the
    origin.  Amount is taken in degrees.

***************************************)

    Procedure Roll_Point( Var X, Y: LongInt; Amount: LongInt );

(***************************************

  Function:  Get Cosine.

    This function returns the cosine of
    the given angle.

***************************************)

    Function Get_Cosine( Degree: Integer_Type ): Real_Type;

(***************************************

  Function:  Get Sine.

    This function returns the Sine of
    the given angle.

***************************************)

    Function Get_Sine( Degree: Integer_Type ): Real_Type;

(***************************************

  Procedure:  Get Sine & Cosine.

    This procedure returns the Sine and
    Cosine of the given angle.

***************************************)

    Procedure Get_Sine_Cosine( Degree: Integer_Type; Var Sine_Result, Cosine_Result: Real_Type );

(***************************************

  Procedure:  Get Sine Cosine Real.

    This procedure returns the Sine and
    Cosine of the given angle.

***************************************)

    Procedure Get_Sine_Cosine_Real( Degree: Real_Type; Var Sine_Result, Cosine_Result: Real_Type );

(***************************************

  Procedure:  Exchange.

    This procedure exchanges the two
    given data structures.  Length is
    in bytes.

***************************************)

    Procedure Exchange( Var Source, Destination; Length: Word_Type );

(***************************************

  Function:  Equal?

    This function returns true if the
    given data varues are equal,
    otherwise it returns false.

***************************************)

    Function Equal( Var Data1, Data2; Size: Word_Type ): Boolean;

(***************************************

  Procedure:  Fast duplicate.

    This procedure makes a copy of the
    data in Source in Destination in a
    way to make duplication easier and
    faster.  This function makes sure
    to use the single byte copy if the
    memory locations overlap.

***************************************)

    Procedure Fast_Duplicate( Var Source, Destination; Amount: Word_Type );

(***************************************

  Function:  High Integer.

    This function gets the high part
    of the given long integer.

***************************************)

    Function HiInteger( Value: LongInt ): LongInt;

(***************************************

  Procedure:  Matte 8.

    This procedure alters the data in
    New_Mask using the data in Old_Mask
    so that New_Mask only had a pattern
    that represents the differences from
    Old_Mask.

***************************************)

    Procedure Matte8( Var New_Mask, Old_Mask; Size: Word_Type; Fill: Byte );

(***************************************

  Procedure:  Line calculate.

    This procedure does some of the
    calculations when drawing lines.

***************************************)

    Procedure Line_Calculate_Plus( Var X, D, A, T: LongInt );

    Procedure Line_Calculate_Minus( Var X, D, A, T: LongInt );

(***************************************

  Procedure:  Prepare for circle.

    This procedure sets up the data
    arrays with the initial calculations
    for plotting an ellipical arc.

***************************************)

    Procedure Prepare_For_Circle( Var X, Y: Integer_Type; XRadius, YRadius: Word_Type; Var T: TType; Var D: DType );

(***************************************

  Procedure:  Circle calculate 1.

    This procedure performs the first
    set of calculations for plotting
    an ellipical arc.

***************************************)

    Procedure Circle_Calculate1( Var X, Y: Integer_Type; Var T: TType; Var D: DType );

(***************************************

  Procedure:  Circle calculate 2.

    This procedure performs the second
    set of calculations for plotting
    an ellipical arc.

***************************************)

    Procedure Circle_Calculate2( Var X, Y: Integer_Type; Var T: TType; Var D: DType );

(***************************************

  Procedure:  Part circle 1.

    This procedure performs part of the
    calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Part_Circle1( Var X: Integer_Type; Var T: TType );

(***************************************

  Procedure:  Part circle 2.

    This procedure performs part of the
    calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Part_Circle2( Var Y: Integer_Type; Var T: TType; Var D: DType );

(***************************************

  Procedure:  Part circle 3.

    This procedure performs part of the
    calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Part_Circle3( Var T: TType; Var D: DType );

(***************************************

  Procedure:  Prepare for line.

    This procedure does some of the
    calculations for line drawing.

***************************************)

    Procedure Prepare_For_Line( Var T, D, A, B: LongInt );

(***************************************

  Function:  Calculate area.

    this function takes three 2-d points
    and calculates the signed area of
    them.  This is a trick used to
    determining if the third point lies
    to the right or left of the line
    formed by the other two.

***************************************)

    Function Calculate_Area( Point1_X, Point1_Y, Point2_X, Point2_Y, Point3_X, Point3_Y: LongInt ): LongInt;

(*************************************************

  Function:  Calculate area - floating point.

    this function takes three 2-dimensional points
    and calculates the signed area of them.  This
    is a trick used to determining if the third
    point lies to the right or left of the line
    formed by the other two.

*************************************************)

    Function Calculate_Area_Float( Point1_X, Point1_Y, Point2_X, Point2_Y, Point3_X, Point3_Y: Real_Type ): Real_Type;

(***************************************

  Function:  Between?

    This function returns true if the
    given value falls between Low_Limit
    and High_Limit.

***************************************)

    Function Between( Low_Limit, Value, High_Limit: Integer_Type ): Boolean;

(***************************************

  Procedure:  Swap word.

    This procedure swaps the parts of a
    word.

***************************************)

    Procedure SwapWord( Var Data: Word; Swap: Boolean );

(***************************************

  Procedure:  Swap long word.

    This procedure swaps the parts of a
    long word.

***************************************)

    Procedure SwapLongWord( Var Data: LongInt; Swap: Boolean );

(***************************************

  Function:  Arc Cosine.

    This function calculates the Arc
    cosine for the given value and
    returns it.

***************************************)

   {$IfNDef SpeedPascal}
    Function ArcCos( X: Real_Type ): Real_Type;
   {$EndIf}

(***************************************

  Procedure:  Prepare for circle X.

    This procedure sets up the data
    arrays with the initial calculations
    for plotting an ellipical arc.

***************************************)

    Procedure Prepare_For_CircleX( Var X, Y: LongInt; XRadius, YRadius: LongInt; Var T: TXType; Var D: DXType );

(***************************************

  Procedure:  Circle calculate 1 X.

    This procedure performs the first
    set of calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Circle_Calculate1X( Var X, Y: LongInt; Var T: TXType; Var D: DXType );

(***************************************

  Procedure:  Circle calculate 2 X.

    This procedure performs the second
    set of calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Circle_Calculate2X( Var X, Y: LongInt; Var T: TXType; Var D: DXType );

(***************************************

  Procedure:  Part circle 1 X.

    This procedure performs part of the
    calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Part_Circle1X( Var X: LongInt; Var T: TXType );

(***************************************

  Procedure:  Part circle 2 X.

    This procedure performs part of the
    calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Part_Circle2X( Var Y: LongInt; Var T: TXType; Var D: DXType );

(***************************************

  Procedure:  Part circle 3 X.

    This procedure performs part of the
    calculations for plotting an
    ellipical arc.

***************************************)

    Procedure Part_Circle3X( Var T: TXType; Var D: DXType );

(***************************************

  Procedure:  Swap Long Integers.

    This procedure merely swaps the two
    given values.

***************************************)

    Procedure SwapLongIntegers( Var Value1, Value2: LongInt );

(***************************************

  Function:  Clip.

    This function clips a real value to
    that of a byte.

***************************************)

    Function Clip( Data: Real_Type ): Byte;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { Uses alternative assembly code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional debugging code }
    {$Define ErrorDialog}

    {$IfDef BeOS}
     {$UnDef ErrorDialog}
    {$EndIf}

    Uses
     {$IfDef Arm}
      CheckCPU,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { Defines memory as an array of words - DO NOT CHANGE! }
      Word_Array = packed Array[ 1 .. ( Memory_Block_Limit div 2 ) ] of Word;

   {$IfDef Optimize}
    Var
     { Holds the lookup table if needed }
      Sine,
      Cosine: packed Array[ 0 .. 361 ] of Real_Type;
   {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Arc Cosine.

    As previously defined.

***************************************)

   {$IfNDef SpeedPascal}
    Function ArcCos( X: Real_Type ): Real_Type;
      Var
        R: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLnReal( Trace_File, 'ArcCos starting with', X );
       {$EndIf}
        If Abs( X ) < Float_One
          then
            If X = Float_Zero
              then
                R := PI / 2.0
              else
                Begin
                  R := ArcTan( Sqrt( Float_One - X * X ) / X );
                  If X < Float_Zero
                    then
                      R := PI + R;
                End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'ArcCos: Zero error' );
             {$EndIf}
              R := Float_Zero;
            End;
       { Set the return value }
        ArcCos := R;
       {$IfDef Trace}
        TWriteLnReal( Trace_File, 'ArcCos finished, returning', R );
       {$EndIf}
      End;
   {$EndIf} {SP}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Roll point.

    As previously defined.

***************************************)

    Procedure Roll_Point( Var X, Y: LongInt; Amount: LongInt );
      Var
        Si,
        Cs,
        Rx,
        Ry: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Roll_Point starting' );
       {$EndIf}
       { Clamp the coordinates }
        While Amount < 0 do
          Inc( Amount, 360 );
        While Amount > 360 do
          Dec( Amount, 360 );
       { Perform calculations }
       {$IfDef Optimize}
        Si := Sine[ Amount ];
        Cs := Cosine[ Amount ];
       {$Else}
        Si := Sin( Amount * Pi / 180.0 );
        Cs := Cos( Amount * Pi / 180.0 );
       {$EndIf}
        Rx := X * Cs - Y * Si;
        Ry := Y * Cs + X * Si;
       { Set result values }
        X := Trunc( Rx );
        Y := Trunc( Ry );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Roll_Point finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get cosine.

    As previously defined.

***************************************)

    Function Get_Cosine( Degree: Integer_Type ): Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Cosine starting' );
       {$EndIf}
       {$IfDef Optimize}
        While Degree < 0 do
          Inc( Degree, 360 );
        While Degree > 360 do
          Dec( Degree, 360 );
        Get_Cosine := Cosine[ Degree ];
       {$Else}
        Get_Cosine := Cos( Degree * Pi / 180.0 );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Cosine finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get sine.

    As previously defined.

***************************************)

    Function Get_Sine( Degree: Integer_Type ): Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine starting' );
       {$EndIf}
       {$IfDef Optimize}
        While Degree < 0 do
          Inc( Degree, 360 );
        While Degree > 360 do
          Dec( Degree, 360 );
        Get_Sine := Sine[ Degree ];
       {$Else}
        Get_Sine := Sin( Degree * ( Pi / 180.0 ) );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get Sine & Cosine.

    This procedure returns the Sine and
    Cosine of the given angle.

***************************************)

    Procedure Get_Sine_Cosine( Degree: Integer_Type; Var Sine_Result, Cosine_Result: Real_Type );
      Var
       {$IfDef MSDOS}
        Adjustment: Real_Type;
       {$Else}
        Adjustment: Extended;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine_Cosine starting' );
       {$EndIf}
       {$IfDef Optimize}
        While Degree < 0 do
          Inc( Degree, 360 );
        While Degree > 360 do
          Dec( Degree, 360 );
        Sine_Result := Sine[ Degree ];
        Cosine_Result := Cosine[ Degree ];
       {$Else}
        Adjustment := Degree * ( Pi / 180.0 );
        Sine_Result := Sin( Adjustment );
        Cosine_Result := Cos( Adjustment );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine_Cosine finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Optimize}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Generate table.

    This routine generates a sine and
    cosine table to increase speed.

***************************************)

    Procedure Generate_Tables;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Rad,
        My_Angle: Real_Type;
        My_Index: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Generate_Tables starting' );
       {$EndIf}
        For My_Index := 0 to 360 do
          Begin
            My_Angle := My_Index;
           {$R-} { Disable range checking }
            Rad := My_Angle * ( Pi / 180.0 );
           {$R+} { Enable range checking }
            Cosine[ My_Index ] := Cos( Rad );
            Sine[ My_Index ] := Sin( Rad );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Generate_Tables finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {Optimize}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Get cosine real.

    As previously defined.

***************************************)

    Function Get_Cosine_Real( Degree: Real_Type ): Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Cosine_Real starting' );
       {$EndIf}
        Get_Cosine_Real := Cos( Degree * ( Pi / 180.0 ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Cosine_Real finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get sine real.

    As previously defined.

***************************************)

    Function Get_Sine_Real( Degree: Real_Type ): Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine_Real starting' );
       {$EndIf}
        Get_Sine_Real := Sin( Degree * ( Pi / 180.0 ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine_Real finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get sine & cosine real.

    As previously defined.

***************************************)

    Procedure Get_Sine_Cosine_Real( Degree: Real_Type; Var Sine_Result, Cosine_Result: Real_Type );
      Var
       {$IfDef MSDOS}
        Translated_Degree: Real_Type;
       {$Else}
        Translated_Degree: Extended;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine_Cosine_Real starting' );
       {$EndIf}
        Translated_Degree := Degree * ( Pi / 180.0 );
        Sine_Result := Sin( Translated_Degree );
        Cosine_Result := Cos( Translated_Degree );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Sine_Cosine_Real finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Fill word.

    As previously defined.

***************************************)

    Procedure FillWord2( Var Destination; Length: Word_Type; Source: Word );
     {$IfNDef Optimize}
      Var
        Data: Word_Array absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FillWord2 starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          Data[ Indexer ] := Source;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FillWord2 finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        ClD
        Mov ECx, Length
        Mov EDi, Destination
        JECxZ !Done
        ShR ECx, 1
        Mov Ax, Source
        JNC !Start_Double_Words
        StoSW
        !Start_Double_Words:
        JECxZ !Done
        ShL EAx, 16
        Mov Ax, Source
        Rep
          StoSD
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FillWord2 starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push EDi
          ClD
          Mov ECx, Length
          Mov EDi, Destination
          JECxZ @Done
          ShR ECx, 1
          Mov Ax, Source
          JNC @Start_Double_Words
          StoSW
          @Start_Double_Words:
          JECxZ @Done
          ShL EAx, 16
          Mov Ax, Source
          Rep
            StoSD
          @Done:
          Pop EDi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FillWord2 finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        LEs Di, Destination
        Mov Cx, Length
        Mov Ax, Source
        Rep
          StoSW
      End;
     {$Else}
      Var
        Data: Word_Array absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FillWord2 starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RDi, Destination
          MovSXD RCx, Length
          ClD
          PrefetchW [ RDi ]
          JRCxZ @Done
          ShR RCx, 1
          Mov Ax, Source
          JNC @Start_DWords
          StoSW
          @Start_DWords:
          JRCxZ @Done
          ShL EAx, 16
          Or Ax, Source
          Rep
            StoSD
          @Done:
        End [ 'RAx', 'RCx', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdRH R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BLE .LQuit
          .LRepeat1:
          StRH R1, [ R2 ], #2
          SubS R0, R0, #1
          BGt .LRepeat1
          .LQuit:
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          LdRH W1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LQuit
          .LRepeat1:
          StRH W1, [ X2 ], #2
          SubS W0, W0, #1
          B.Gt .LRepeat1
          .LQuit:
        End [ 'X0', 'X1', 'X2' ];
       {$Else}
        For Indexer := 1 to Length do
          Data[ Indexer ] := Source;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FillWord2 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exchange.

    As previously defined.

***************************************)

    Procedure Exchange( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Data: Memory_Type absolute Source;
        Destination_Data: Memory_Type absolute Destination;
        Indexer: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          Begin
            Hold := Source_Data[ Indexer ];
            Source_Data[ Indexer ] := Destination_Data[ Indexer ];
            Destination_Data[ Indexer ] := Hold;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ECx, Length
        ClD
        JECxZ !Done
        Mov EDi, Destination
        ShR ECx, 1
        Mov ESi, Source
        JNC !Do_Words
        Mov Al, [ EDi ]
        XChg Al, [ ESi ]
        Inc ESi
        StoSB
        !Do_Words:
        ShR ECx, 1
        JNC !Start_Main
        Mov Ax, [ EDi ]
        XChg Ax, [ ESi ]
        Add ESi, 2
        StoSW
        !Start_Main:
        JECxZ !Done
        !Loop1:
        Mov EAx, [ EDi ]
        XChg EAx, [ ESi ]
        Add ESi, 4
        StoSD
        Loop !Loop1
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          Mov EDi, Destination
          Mov ESi, Source
          JECxZ @Done
          ClD
          ShR ECx, 1
          JNC @Do_Words
          Mov Al, [ EDi ]
          XChg Al, [ ESi ]
          Inc ESi
          StoSB
          @Do_Words:
          ShR ECx, 1
          JNC @Start_Main
          Mov Ax, [ EDi ]
          XChg Ax, [ ESi ]
          Add ESi, 2
          StoSW
          @Start_Main:
          JECxZ @Done
          @Loop1:
          Mov EAx, [ EDi ]
          XChg EAx, [ ESi ]
          Add ESi, 4
          StoSD
          Loop @Loop1
          @Done:
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Cx, Length
        ClD
        JCxZ @Done
        LEs Di, Destination
        LDs Si, Source
        ShR Cx, 1
        JNC @Start_Main
        Mov Al, [ Es: Di ]
        XChg Al, [ Ds: Si ]
        Inc Si
        StoSB
        @Start_Main:
        JCxZ @Done
        @Loop1:
        Mov Ax, [ Es: Di ]
        XChg Ax, [ Ds: Si ]
        Add Si, 2
        StoSW
        Loop @Loop1
        @Done:
        Pop Ds
      End;
     {$Else}
      Var
        Source_Data: Memory_Type absolute Source;
        Destination_Data: Memory_Type absolute Destination;
        Indexer: Word_Type;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RDi, Destination
          Mov RSi, Source
          MovSXD RCx, Length
          Prefetch [ RDi ]
          Prefetch [ RSi ]
          JRCxZ @Done
          ClD
          ShR RCx, 1
          JNC @Do_Words
          Mov Al, [ RDi ]
          XChg Al, [ RSi ]
          Inc RSi
          StoSB
          @Do_Words:
          ShR RCx, 1
          JNC @Do_DWords
          Mov Ax, [ RDi ]
          XChg Ax, [ RSi ]
          Add RSi, 2
          StoSW
          @Do_DWords:
          ShR RCx, 1
          JNC @Do_QWords
          Mov EAx, [ RDi ]
          XChg EAx, [ RSi ]
          Add RSi, 4
          StoSD
          @Do_QWords:
          JRCxZ @Done
          @Loop1:
          Mov RAx, [ RDi ]
          XChg RAx, [ RSi ]
          Add RSi, 8
          StoSQ
          Loop @Loop1
          @Done:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdR R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BLE .LQuit
          .LRepeat1:
          LdRB R3, [ R1 ]
          LdRB R4, [ R2 ]
          StRB R3, [ R2 ], #1
          StRB R4, [ R1 ], #1
          SubS R0, R0, #1
          BGt .LRepeat1
          .LQuit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
          LdR W0, Length
          LdR X1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LQuit
          .LRepeat1:
          LdRB W3, [ X1 ]
          LdRB W4, [ X2 ]
          StRB W3, [ X2 ], #1
          StRB W4, [ X1 ], #1
          SubS W0, W0, #1
          B.Gt .LRepeat1
          .LQuit:
        End [ 'W0', 'X1', 'X2', 'W3', 'W4' ];
{$Else}
        Asm
          LdR W0, Length
          LdR X1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LQuit
          TBZ W0, #0, .LSkip1
          LdRB W3, [ X1 ]
          LdRB W4, [ X2 ]
          StRB W3, [ X2 ], #1
          StRB W4, [ X1 ], #1
          Sub W0, W0, #1
          .LSkip1:
          TBZ W0, #1, .LSkip2
          LdRH W3, [ X1 ]
          LdRH W4, [ X2 ]
          StRH W3, [ X2 ], #2
          StRH W4, [ X1 ], #2
          Sub W0, W0, #2
          .LSkip2:
          TBZ W0, #2, .LSkip3
          LdR W3, [ X1 ]
          LdR W4, [ X2 ]
          StR W3, [ X2 ], #4
          StR W4, [ X1 ], #4
          Sub W0, W0, #4
          .LSkip3:
          CBZ W0, .LQuit
          .Loop:
          LdR X3, [ X1 ]
          LdR X4, [ X2 ]
          StR X3, [ X2 ], #8
          StR X4, [ X1 ], #8
          SubS W0, W0, #8
          B.Gt .Loop
          .LQuit:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
{$EndIf}
       {$Else}
        For Indexer := 1 to Length do
          Begin
            Hold := Source_Data[ Indexer ];
            Source_Data[ Indexer ] := Destination_Data[ Indexer ];
            Destination_Data[ Indexer ] := Hold;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Equal?

    As previously defined.

***************************************)

    Function Equal( Var Data1, Data2; Size: Word_Type ): Boolean;
     {$IfNDef Optimize}
      Var
        Area1: Memory_Type absolute Data1;
        Area2: Memory_Type absolute Data2;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Equal starting' );
       {$EndIf}
        Indexer := 1;
        While ( Indexer <= Size ) and ( Area1[ Indexer ] = Area2[ Indexer ] ) do
          Inc( Indexer );
        Equal := Indexer > Size;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Equal finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ECx, Size
        Mov ESi, Data1
        Mov EDi, Data2
        ClD
        JECxZ !Exit
        ShR ECx, 1
        JNC !Do_Words
        CmpSB
        JNE !Exit
        !Do_Words:
        ShR ECx, 1
        JNC !Do_Double_Words
        CmpSW
        JNE !Exit
        !Do_Double_Words:
        JECxZ !Exit
        RepE
          CmpSD
        !Exit:
        SetE Al
       {$IfDef Ver30}
        Mov Result, EAx
       {$EndIf}
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Equal starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Size
          Mov ESi, Data1
          Mov EDi, Data2
          ClD
          JECxZ @Exit
          ShR ECx, 1
          JNC @Do_Words
          CmpSB
          JNE @Exit
          @Do_Words:
          ShR ECx, 1
          JNC @Do_Double_Words
          CmpSW
          JNE @Exit
          @Do_Double_Words:
          JECxZ @Exit
          RepE
            CmpSD
          @Exit:
          SetE @Result
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Equal finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Cx, Size
        ClD
        JCxZ @Exit
        LDs Si, Data1
        LEs Di, Data2
        ShR Cx, 1
        JNC @Do_Words
        CmpSB
        JNE @Done
        @Do_Words:
        JCxZ @Exit
        RepE
          CmpSW
        @Done:
        JZ @Equal
        Mov Ax, 0
        Jmp @Exit
        @Equal:
        Mov Ax, 1
        @Exit:
        Pop Ds
      End;
     {$Else}
      Var
        Area1: Memory_Type absolute Data1;
        Area2: Memory_Type absolute Data2;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Equal starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          MovSXD RCx, Size
          Mov RSi, Data1
          Mov RDi, Data2
          ClD
          JRCxZ @Exit
          ShR RCx, 1
          JNC @Over1
          CmpSB
          JNE @Exit
          @Over1:
          ShR RCx, 1
          JNC @Over2
          CmpSW
          JNE @Exit
          @Over2:
          ShR RCx, 1
          JNC @Over3
          CmpSD
          JNE @Exit
          @Over3:
          JRCxZ @Exit
          RepE
            CmpSQ
          @Exit:
          SetE @Result
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Size
          LdR R1, Data1
          LdR R2, Data2
          Cmp R0, #0
          BLE .LOut
          .Loop:
          LdRB R3, [ R1 ], #1
          LdRB R4, [ R2 ], #1
          Cmp R3, R4
          BNE .LOut
          SubS R0, R0, #1
          BGt .Loop
          .LOut:
          MovEq R1, True
          MovNE R1, False
          StRB R1, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Size
          LdR X1, Data1
          LdR X2, Data2
          Cmp W0, WZR
          B.LE .LOut
          .Loop:
          LdRB W3, [ X1 ], #1
          LdRB W4, [ X2 ], #1
          Cmp W3, W4
          B.NE .LOut
          SubS W0, W0, #1
          B.Gt .Loop
          .LOut:
          CSet W1, Eq
          StRB W1, __Result
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        Indexer := 1;
        While ( Indexer <= Size ) and ( Area1[ Indexer ] = Area2[ Indexer ] ) do
          Inc( Indexer );
       { Determine return value }
        Equal := Indexer > Size;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Equal finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Fast duplicate.

    As previously defined.

***************************************)

    Procedure Fast_Duplicate( Var Source, Destination; Amount: Word_Type );
     {$IfNDef Optimize}
      Var
        Data1: Memory_Type absolute Source;
        Data2: Memory_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fast_Duplicate starting' );
       {$EndIf}
        For Indexer := 1 to Amount do
          Data2[ Indexer ] := Data1[ Indexer ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fast_Duplicate finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ECx, Amount
        Mov ESi, Source
        Mov EDi, Destination
        JECxZ !Done
        ClD
        Rep
          MovSB
        !Done:
      End;
     {$Else}
      Assembler;
     {$IfDef FreePascal} NoStackFrame; {$EndIf}
      Asm
        Push EAx
        Push ECx
        Push ESi
        Push EDi
       { Verify we have bytes to duplicate }
        Mov ECx, Amount
       { Set up the source and destination registers }
        Mov EDi, Destination
        Mov ESi, Source
        JECxZ @Done
        ClD
       { Are the source and destination far enough apart? }
        Mov EAx, EDi
        Sub EAx, ESi
        JNS @Over
        Neg EAx
        @Over:
        Cmp EAx, 7
        JG @FasterWay
       { No, do the slow way }
        Rep
          MovSB
        Jmp @Done
       { Yes, Do the faster way }
        @FasterWay:
        ShR ECx, 1
        JNC @SkipByte
        MovSB
        @SkipByte:
        ShR ECx, 1
        JNC @SkipWord
        MovSW
        @SkipWord:
        JECxZ @Done
        Rep
          MovSD
       { All done }
        @Done:
        Pop EDi
        Pop ESi
        Pop ECx
        Pop EAx
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Cx, Amount
        ClD
        JCxZ @Done
        Push Ds
        LEs Di, Destination
        LDs Si, Source
        Rep
          MovSB
        Pop Ds
        @Done:
      End;
     {$Else}
      Var
        Data1: Memory_Type absolute Source;
        Data2: Memory_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fast_Duplicate starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          ClD
          MovSXD RCx, Amount
          Mov RDi, Destination
          Mov RSi, Source
          JRCxZ @Done
          Mov RAx, RDi
          Sub RAx, RSi
          JNS @Over
          Neg RAx
          @Over:
          Cmp RAx, 15
          JG @FasterWay
          Rep
            MovSB
          Jmp @Done
          @FasterWay:
          ShR RCx, 1
          JNC @SkipByte
          MovSB
          @SkipByte:
          JRCxZ @Done
          ShR RCx, 1
          JNC @SkipWord
          MovSW
          @SkipWord:
          JRCxZ @Done
          ShR RCx, 1
          JNC @SkipQuad
          MovSD
          @SkipQuad:
          JRCxZ @Done
          Rep
            MovSQ
          @Done:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Amount
          LdR R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BLE .LOut
          .Loop:
          LdRB R3, [ R1 ], #1
          StRB R3, [ R2 ], #1
          SubS R0, R0, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Case Has_MOps of
          True:
            Begin
{Untested beta code}
Write( 'MiscBase-a ' );
              Asm
                LdR W0, Amount
                LdR X1, Source
                LdR X2, Destination
                CBZ W0, .LOut
               {$IfDef neon}
                CpyP [ X2 ]!, [ X1 ]!, X0!
                CpyM [ X2 ]!, [ X1 ]!, X0!
                CpyE [ X2 ]!, [ X1 ]!, X0!
               {$Else}
                .Long 0x1D010402  (* CpyP [X2]!,[X1]!,X0! *)
                .Long 0x1D410402  (* CpyM [X2]!,[X1]!,X0! *)
                .Long 0x1D810402  (* CpyE [X2]!,[X1]!,X0! *)
               {$EndIf}
                .LOut:
              End [ 'W0', 'X1', 'X2', 'X3' ];
            End;
          False:
            Begin
              Asm
                LdR W0, Amount
                LdR X1, Source
                LdR X2, Destination
                SubS X3, X2, X1
                CNeg X3, X3, Mi
                Cmp X3, #16
                B.Gt .LFasterWay
                .Loop1:
                LdRB W3, [ X1 ], #1
                StRB W3, [ X2 ], #1
                SubS W0, W0, #1
                B.Gt .Loop1
                B .LOut
                .LFasterWay:
                TBZ W0, #0, .LOver1
                LdRB W3, [ X1 ], #1
                StRB W3, [ X2 ], #1
                Sub W0, W0, #1
                .LOver1:
                TBZ W0, #1, .LOver2
                LdRH W3, [ X1 ], #2
                StRH W3, [ X2 ], #2
                Sub W0, W0, #2
                .LOver2:
                TBZ W0, #2, .LOver3
                LdR W3, [ X1 ], #4
                StR W3, [ X2 ], #4
                Sub W0, W0, #4
                .LOver3:
                TBZ W0, #3, .LOver4
                LdR X3, [ X1 ], #8
                StR X3, [ X2 ], #8
                Sub W0, W0, #8
                .LOver4:
                CBZ W0, .LOut
                .Loop2:
                LdP X3, X4, [ X1 ], #16
                StP X3, X4, [ X2 ], #16
                SubS W0, W0, #16
                B.Gt .Loop2
                .LOut:
              End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
            End;
        End; {case}
       {$Else}
        For Indexer := 1 to Amount do
          Data2[ Indexer ] := Data1[ Indexer ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fast_Duplicate finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  High Integer.

    As previously defined.

***************************************)

    Function HiInteger( Value: LongInt ): LongInt;
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'HiInteger starting' );
       {$EndIf}
        If Value < 0
          then
            HiInteger := -( -Value shr 16 )
          else
            HiInteger := Value shr 16;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'HiInteger finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef AMD64}
      Assembler; NoStackFrame;
      Asm
        MovSXD RAx, Value
        SAR RAx, 16
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov EAx, Value
        SAR EAx, 16
       {$IfDef Ver30}
        Mov Result, EAx
       {$EndIf}
      End;
     {$Else}
      Assembler;
     {$IfDef FreePascal} NoStackFrame; {$EndIf}
     {$IfDef VirtualPascal} {&Frame-} {$EndIf}
      Asm
       {$IfDef VirtualPascal}
        MovSX EAx, word ptr Value[ 2 ]
       {$Else}
        Mov EAx, Value
        SAR EAx, 16
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Ax, word ptr Value + 2;
        CWD
      End;
     {$Else}
     {$IfDef Arm32}
      Assembler; NoStackFrame;
      Asm
        ASR R0, R0, #16
      End;
     {$Else}
     {$IfDef Arm64}
      Assembler; NoStackFrame;
      Asm
        ASR W0, W0, #16
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'HiInteger starting' );
       {$EndIf}
        If Value < 0
          then
            HiInteger := -( -Value shr 16 )
          else
            HiInteger := Value shr 16;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'HiInteger finished' );
       {$EndIf}
      End;
     {$EndIf} {Arm64}
     {$EndIf} {Arm32}
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Matte 8.

    As previously defined.

***************************************)

    Procedure Matte8( Var New_Mask, Old_Mask; Size: Word_Type; Fill: Byte );
      Var
        SData: Memory_Type absolute Old_Mask;
        DData: Memory_Type absolute New_Mask;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matte8 starting' );
       {$EndIf}
        For Indexer := 1 to Size do
          If SData[ Indexer ] = DData[ Indexer ]
            then
              DData[ Indexer ] := Fill;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matte8 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Line calculate plus.

    As previously defined.

***************************************)

    Procedure Line_Calculate_Plus( Var X, D, A, T: LongInt );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Plus starting' );
       {$EndIf}
        If D < 0
          then
            Inc( D, A )
          else
            Begin
              Inc( X );
              Inc( D, T );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Plus finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ESi, D
        Cmp dword ptr [ ESi ], 0
        JGE !Over1
        Mov EDi, A
        Jmp !Over2
        !Over1:
        Mov EDi, X
        Inc dword ptr [ EDi ]
        Mov EDi, T
        !Over2:
        Mov EAx, [ EDi ]
        Add [ ESi ], EAx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Plus starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, D
          Cmp dword ptr [ ESi ], 0
          JGE @Over1
          Mov EDi, A
          Jmp @Over2
          @Over1:
          Mov EDi, X
          Inc dword ptr [ EDi ]
          Mov EDi, T
          @Over2:
          Mov EAx, [ EDi ]
          Add [ ESi ], EAx
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Plus finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
       { If D < 0 then }
        LDs Si, D
        Cmp word ptr [ Ds: Si + 2 ], 0
        JGE @Over1
       { D := D + A }
        LEs Di, A
        Jmp @Over2
       { else }
        @Over1:
       { Inc( X ) }
        LEs Di, X
        Add word ptr [ Es: Di ], 1
        AdC word ptr [ Es: Di + 2 ], 0
       { D := D + T }
        LEs Di, T
        @Over2:
        Mov Ax, [ Es: Di ]
        Mov Dx, [ Es: Di + 2 ]
        Add [ Ds: Si ], Ax
        AdC [ Ds: Si + 2 ], Dx
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Plus starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RSi, D
          Cmp dword ptr [ RSi ], 0
          JGE @Over1
          Mov RDx, A
          Jmp @Over2
          @Over1:
          Mov RDx, X
          Inc dword ptr [ RDx ]
          Mov RDx, T
          @Over2:
          Mov EAx, [ RDx ]
          Add [ RSi ], EAx
        End [ 'RAx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, D
          LdR R1, [ R0 ]
          Cmp R1, #0
          LdRGE R2, T
          LdRLt R2, A
          LdR R3, [ R2 ]
          Add R1, R1, R3
          StR R1, [ R0 ]
          LdRGE R2, X
          LdRGE R3, [ R2 ]
          AddGE R3, R3, #1
          StRGE R3, [ R2 ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, D
          LdR X2, A
          LdR W1, [ X0 ]
          Cmp W1, WZR
          B.Lt .LOver1
          LdR X2, X
          LdR W3, [ X2 ]
          Add W3, W3, #1
          StR W3, [ X2 ]
          LdR X2, T
          .LOver1:
          LdR W3, [ X2 ]
          Add W1, W1, W3
          StR W1, [ X0 ]
        End [ 'X0', 'W1', 'X2', 'W3' ];
       {$Else}
        If D < 0
          then
            Inc( D, A )
          else
            Begin
              Inc( X );
              Inc( D, T );
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Plus finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Line calculate minus.

    As previously defined.

***************************************)

    Procedure Line_Calculate_Minus( Var X, D, A, T: LongInt );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Minus starting' );
       {$EndIf}
        If D < 0
          then
            Inc( D, A )
          else
            Begin
              Dec( X );
              Inc( D, T );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Minus finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ESi, D
        Cmp dword ptr [ ESi ], 0
        JGE !Over1
        Mov EDi, A
        Jmp !Over2
        !Over1:
        Mov EDi, X
        Dec dword ptr [ EDi ]
        Mov EDi, T
        !Over2:
        Mov EAx, [ EDi ]
        Add [ ESi ], EAx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Minus starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, D
          Cmp dword ptr [ ESi ], 0
          JGE @Over1
          Mov EDi, A
          Jmp @Over2
          @Over1:
          Mov EDi, X
          Dec dword ptr [ EDi ]
          Mov EDi, T
          @Over2:
          Mov EAx, [ EDi ]
          Add [ ESi ], EAx
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Minus finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
       { If D < 0 then }
        LDs Si, D
        Cmp word ptr [ Ds: Si + 2 ], 0
        JGE @Over1
       { D := D + A }
        LEs Di, A
        Jmp @Over2
       { else }
        @Over1:
       { Dec( X ) }
        LEs Di, X
        Sub word ptr [ Es: Di ], 1
        SbB word ptr [ Es: Di + 2 ], 0
       { D := D + T }
        LEs Di, T
        @Over2:
        Mov Ax, [ Es: Di ]
        Mov Dx, [ Es: Di + 2 ]
        Add [ Ds: Si ], Ax
        AdC [ Ds: Si + 2 ], Dx
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Minus starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RSi, D
          Cmp dword ptr [ RSi ], 0
          JGE @Over1
          Mov RDx, A
          Jmp @Over2
          @Over1:
          Mov RDx, X
          Dec dword ptr [ RDx ]
          Mov RDx, T
          @Over2:
          Mov EAx, [ RDx ]
          Add [ RSi ], EAx
        End [ 'RAx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, D
          LdR R1, [ R0 ]
          Cmp R1, #0
          LdRGE R2, T
          LdRLt R2, A
          LdR R3, [ R2 ]
          Add R1, R1, R3
          StR R1, [ R0 ]
          LdRGE R2, X
          LdRGE R3, [ R2 ]
          SubGE R3, R3, #1
          StRGE R3, [ R2 ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, D
          LdR X2, A
          LdR W1, [ X0 ]
          Cmp W1, WZR
          B.Lt .LOver1
          LdR X2, X
          LdR W3, [ X2 ]
          Sub W3, W3, #1
          StR W3, [ X2 ]
          LdR X2, T
          .LOver1:
          LdR W3, [ X2 ]
          Add W1, W1, W3
          StR W1, [ X0 ]
          B.Lt .LDone
          .LDone:
        End [ 'X0', 'W1', 'X2', 'W3' ];
       {$Else}
        If D < 0
          then
            Inc( D, A )
          else
            Begin
              Dec( X );
              Inc( D, T );
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Calculate_Minus finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Prepare for line.

    As previously defined.

***************************************)

    Procedure Prepare_For_Line( Var T, D, A, B: LongInt );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Line starting' );
       {$EndIf}
        T := B - A;
        D := B - ( A div 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
       { T := B - A }
        Mov ESi, B
        Mov EDi, A
        Mov EBx, [ ESi ]
        Mov EAx, [ EDi ]
        Mov EDx, EBx
        Mov EDi, T
        Sub EDx, EAx
       { D := B - ( A div 2 ) }
        SAR EAx, 1
        Mov [ EDi ], EDx
        Mov EDi, D
        Sub EBx, EAx
        Mov [ EDi ], EBx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Line starting' );
       {$EndIf}
        Asm
          PushAD
         { T := B - A }
          Mov ESi, B
          Mov EDi, A
          Mov EBx, [ ESi ]
          Mov EAx, [ EDi ]
          Mov EDx, EBx
          Mov EDi, T
          Sub EDx, EAx
         { D := B - ( A div 2 ) }
          SAR EAx, 1
          Mov [ EDi ], EDx
          Mov EDi, D
          Sub EBx, EAx
          Mov [ EDi ], EBx
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
       { T := B - A }
        LEs Di, B
        Mov Ax, word ptr [ Es: Di ]
        Mov Dx, word ptr [ Es: Di + 2 ]
        LEs Di, A
        Sub Ax, word ptr [ Es: Di ]
        SbB Dx, word ptr [ Es: Di + 2 ]
        LEs Di, T
        Mov word ptr [ Es: Di ], Ax
        Mov word ptr [ Es: Di + 2 ], Dx
       { D := B - ( A div 2 ) }
        LEs Di, B
        Mov Ax, word ptr [ Es: Di ]
        Mov Dx, word ptr [ Es: Di + 2 ]
        LEs Di, A
        Mov Bx, word ptr [ Es: Di ]
        Mov Cx, word ptr [ Es: Di + 2 ]
        LEs Di, D
        SAR Cx, 1
        RCR Bx, 1
        Sub Ax, Bx
        SbB Dx, Cx
        Mov word ptr [ Es: Di ], Ax
        Mov word ptr [ Es: Di + 2 ], Dx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
         { T := B - A }
          Mov RSi, B
          Mov RCx, A
          Mov EBx, [ RSi ]
          Mov EAx, [ RCx ]
          Mov RDx, RBx
          Mov RCx, T
          Sub RDx, RAx
         { D := B - ( A div 2 ) }
          SAR RAx, 1
          Mov [ RCx ], EDx
          Mov RCx, D
          Sub RBx, RAx
          Mov [ RCx ], EBx
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* T := B - A *)
          LdR R3, B
          LdR R4, A
          LdR R1, [ R3 ]
          LdR R0, [ R4 ]
          LdR R4, T
          Sub R2, R1, R0
          StR R2, [ R4 ]
         (* D := B - ( A div 2 ) *)
          LdR R4, D
          Sub R2, R1, R0, ASR #1
          StR R2, [ R4 ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* T := B - A *)
          LdR X3, B
          LdR X4, A
          LdR W1, [ X3 ]
          LdR W0, [ X4 ]
          LdR X4, T
          Sub W2, W1, W0
          StR W2, [ X4 ]
         (* D := B - ( A div 2 ) *)
          LdR X4, D
          Sub W2, W1, W0, ASR #1
          StR W2, [ X4 ]
        End [ 'W0', 'W1', 'X2', 'X3', 'X4' ];
       {$Else}
        T := B - A;
        D := B - ( A div 2 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Prepare for circle.

    As previously defined.

***************************************)

    Procedure Prepare_For_Circle( Var X, Y: Integer_Type; XRadius, YRadius: Word_Type; Var T: TType; Var D: DType );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Circle starting' );
       {$EndIf}
        X := XRadius;
        Y := 0;
        T[ 1 ] := Sqr( XRadius );
        T[ 2 ] := T[ 1 ] * 2;
        T[ 3 ] := T[ 2 ] * 2;
        T[ 4 ] := Sqr( YRadius );
        T[ 5 ] := T[ 4 ] * 2;
        T[ 6 ] := T[ 5 ] * 2;
        T[ 7 ] := XRadius * T[ 5 ];
        T[ 8 ] := T[ 7 ] * 2;
        T[ 9 ] := 0;
        D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 );
        D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Circle finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        ClD
       { X := X_Radius }
        Mov EAx, XRadius
        Mov ESi, X
        Push EAx
       { Y := 0 }
        Mov EDi, Y
        Mov [ ESi ], EAx
        Mov dword ptr [ EDi ], 0
       { T[ 1 ] := Sqr( XRadius ) }
        Mov EDi, T
        Mul EAx
        StoSD
       { T[ 2 ] := T[ 1 ] * 2 }
        SAL EAx, 1
        StoSD
       { T[ 3 ] := T[ 2 ] * 2 }
        SAL EAx, 1
        StoSD
       { T[ 4 ] := Sqr( YRadius ) }
        Mov EAx, YRadius
        Mul EAx
        StoSD
       { T[ 5 ] := T[ 4 ] * 2 }
        SAL EAx, 1
        StoSD
        Push EAx
       { T[ 6 ] := T[ 5 ] * 2 }
        SAL EAx, 1
        StoSD
       { T[ 7 ] := XRadius * T[ 5 ] }
        Pop EAx
        Pop EBx
        Mul EBx
        StoSD
       { T[ 8 ] := T[ 7 ] * 2 }
        SAL EAx, 1
        StoSD
       { T[ 9 ] := 0 }
        Mov EAx, 0
        StoSD
       { D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 ) }
        Mov ESi, T
        Mov EDi, D
        Mov EAx, [ ESi + 4 ]
        Mov EBx, [ ESi + 12 ]
        Sub EAx, [ ESi + 24 ]
        SAR EBx, 1
        Add EAx, EBx
        StoSD
       { D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ] }
        Mov EAx, [ ESi ]
        SAR EAx, 1
        Sub EAx, [ ESi + 28 ]
        Add EAx, [ ESi + 16 ]
        StoSD
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Circle starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
         { X := X_Radius }
          Mov EAx, XRadius
          Mov ESi, X
          Push EAx
         { Y := 0 }
          Mov EDi, Y
          Mov [ ESi ], EAx
          Mov dword ptr [ EDi ], 0
         { T[ 1 ] := Sqr( XRadius ) }
          Mov EDi, T
          Mul EAx
          StoSD
         { T[ 2 ] := T[ 1 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 3 ] := T[ 2 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 4 ] := Sqr( YRadius ) }
          Mov EAx, YRadius
          Mul EAx
          StoSD
         { T[ 5 ] := T[ 4 ] * 2 }
          SAL EAx, 1
          StoSD
          Push EAx
         { T[ 6 ] := T[ 5 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 7 ] := XRadius * T[ 5 ] }
          Pop EAx
          Pop EBx
          Mul EBx
          StoSD
         { T[ 8 ] := T[ 7 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 9 ] := 0 }
          XOr EAx, EAx
          StoSD
         { D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 ) }
          Mov ESi, T
          Mov EDi, D
          Mov EAx, [ ESi + 4 ]
          Mov EBx, [ ESi + 12 ]
          Sub EAx, [ ESi + 24 ]
          SAR EBx, 1
          Add EAx, EBx
          StoSD
         { D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ] }
          Mov EAx, [ ESi ]
          SAR EAx, 1
          Sub EAx, [ ESi + 28 ]
          Add EAx, [ ESi + 16 ]
          StoSD
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Circle finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
       { X := X_Radius }
        Mov Ax, XRadius
        LDs Si, X
        Push Ax
       { Y := 0 }
        LEs Di, Y
        Mov [ Ds: Si ], Ax
        Mov word ptr [ Es: Di ], 0
       { T[ 1 ] := Sqr( XRadius ) }
        LEs Di, T
        Mul Ax
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 2 ] := T[ 1 ] * 2 }
        SAL Ax, 1
        RCL Dx, 1
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 3 ] := T[ 2 ] * 2 }
        SAL Ax, 1
        RCL Dx, 1
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 4 ] := Sqr( YRadius ) }
        Mov Ax, YRadius
        Mul Ax
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 5 ] := T[ 4 ] * 2 }
        SAL Ax, 1
        RCL Dx, 1
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
        Push Ax
        Push Dx
       { T[ 6 ] := T[ 5 ] * 2 }
        SAL Ax, 1
        RCL Dx, 1
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 7 ] := XRadius * T[ 5 ] }
        Pop Dx
        Pop Ax
        Pop Bx
        Mul Bx
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 8 ] := T[ 7 ] * 2 }
        SAL Ax, 1
        RCL Dx, 1
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { T[ 9 ] := 0 }
        XOr Ax, Ax
        StoSW
        StoSW
       { D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 ) }
        LEs Di, D
        LDs Si, T
        Mov Ax, [ Ds: Si + 4 ]
        Mov Dx, [ Ds: Si + 6 ]
        Sub Ax, [ Ds: Si + 24 ]
        Sbb Dx, [ Ds: Si + 26 ]
        Mov Bx, [ Ds: Si + 12 ]
        Mov Cx, [ Ds: Si + 14 ]
        SAR Cx, 1
        RCR Bx, 1
        Add Ax, Bx
        AdC Dx, Cx
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ] }
        Mov Ax, [ Ds: Si ]
        Mov Dx, [ Ds: Si + 2 ]
        SAR Dx, 1
        RCR Ax, 1
        Sub Ax, [ Ds: Si + 28 ]
        SbB Dx, [ Ds: Si + 30 ]
        Add Ax, [ Ds: Si + 16 ]
        AdC Dx, [ Ds: Si + 18 ]
        StoSW
        Mov [ Es: Di ], Dx
        Add Di, 2
       { End }
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Circle starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          ClD
         { X := X_Radius }
          Mov EAx, XRadius
          Mov RSi, X
          Mov R8, RAx
         { Y := 0 }
          Mov RDi, Y
          Mov [ RSi ], EAx
          Mov dword ptr [ RDi ], 0
         { T[ 1 ] := Sqr( XRadius ) }
          Mov RDi, T
          Mul EAx
          StoSD
         { T[ 2 ] := T[ 1 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 3 ] := T[ 2 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 4 ] := Sqr( YRadius ) }
          Mov EAx, YRadius
          Mul EAx
          StoSD
         { T[ 5 ] := T[ 4 ] * 2 }
          SAL EAx, 1
          StoSD
          Mov R9, RAx
         { T[ 6 ] := T[ 5 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 7 ] := XRadius * T[ 5 ] }
          Mov RAx, R9
          Mul R8d
          StoSD
         { T[ 8 ] := T[ 7 ] * 2 }
          SAL EAx, 1
          StoSD
         { T[ 9 ] := 0 }
          XOr RAx, RAx
          StoSD
         { D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 ) }
          Mov RSi, T
          Mov RDi, D
          Mov EAx, [ RSi + 4 ]
          Mov EBx, [ RSi + 12 ]
          Sub EAx, [ RSi + 24 ]
          SAR EBx, 1
          Add EAx, EBx
          StoSD
         { D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ] }
          Mov EAx, [ RSi ]
          SAR EAx, 1
          Sub EAx, [ RSi + 28 ]
          Add EAx, [ RSi + 16 ]
          StoSD
        End [ 'RAx', 'RBx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* X := X_Radius *)
          LdR R0, XRadius
          LdR R1, X
          StR R0, [ R1 ]
         (* Y := 0 *)
          LdR R2, Y
          EOr R1, R1, R1
          StR R1, [ R2 ]
         (* T[ 1 ] := Sqr( XRadius ) *)
          LdR R3, T
          Mul R0, R0, R0
          StR R0, [ R3 ], #4
         (* T[ 2 ] := T[ 1 ] * 2 *)
          Add R0, R0, R0
          StR R0, [ R3 ], #4
         (* T[ 3 ] := T[ 2 ] * 2 *)
          Add R0, R0, R0
          StR R0, [ R3 ], #4
         (* T[ 4 ] := Sqr( YRadius ) *)
          LdR R0, YRadius
          Mul R0, R0, R0
          StR R0, [ R3 ], #4
         (* T[ 5 ] := T[ 4 ] * 2 *)
          Add R0, R0, R0
          StR R0, [ R3 ], #4
          Mov R1, R0
         (* T[ 6 ] := T[ 5 ] * 2 *)
          Add R0, R0, R0
          StR R0, [ R3 ], #4
         (* T[ 7 ] := XRadius * T[ 5 ] *)
          LdR R0, XRadius
          Mul R0, R0, R1
          StR R0, [ R3 ], #4
         (* T[ 8 ] := T[ 7 ] * 2 *)
          Add R0, R0, R0
          StR R0, [ R3 ], #4
         (* T[ 9 ] := 0 *)
          EOr R0, R0, R0
          StR R0, [ R3 ], #4
         (* D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 ) *)
          LdR R3, T
          LdR R4, D
          LdR R0, [ R3, #4 ]   (* T[ 2 ] *)
          LdR R1, [ R3, #12 ]  (* T[ 4 ] *)
          LdR R2, [ R3, #24 ]  (* T[ 7 ] *)
          Sub R0, R0, R2
          Add R0, R0, R1, ASR #1
          StR R0, [ R4 ], #4
         (* D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ] *)
          LdR R0, [ R3 ]       (* T[ 1 ] *)
          LdR R1, [ R3, #28 ]  (* T[ 8 ] *)
          LdR R2, [ R3, #16 ]  (* T[ 5 ] *)
          Add R2, R2, R0, ASR #1
          Sub R2, R2, R1
          StR R2, [ R4 ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* X := X_Radius *)
          LdR W0, XRadius
          LdR X1, X
         (* Y := 0 *)
          LdR X2, Y
         (* T[ 1 ] := Sqr( XRadius ) *)
          LdR X3, T
          StR W0, [ X1 ]
          StR WZR, [ X2 ]
          Mul W0, W0, W0
          StR W0, [ X3 ], #4
         (* T[ 2 ] := T[ 1 ] * 2 *)
          Add W0, W0, W0
          StR W0, [ X3 ], #4
         (* T[ 3 ] := T[ 2 ] * 2 *)
          Add W0, W0, W0
          StR W0, [ X3 ], #4
         (* T[ 4 ] := Sqr( YRadius ) *)
          LdR W5, YRadius
          Mul W0, W5, W5
          StR W0, [ X3 ], #4
         (* T[ 5 ] := T[ 4 ] * 2 *)
          Add W0, W0, W0
          StR W0, [ X3 ], #4
          Mov X1, X0
         (* T[ 6 ] := T[ 5 ] * 2 *)
          Add W0, W0, W0
          StR W0, [ X3 ], #4
         (* T[ 7 ] := XRadius * T[ 5 ] *)
          LdR W5, XRadius
          Mul W0, W5, W1
          StR W0, [ X3 ], #4
         (* T[ 8 ] := T[ 7 ] * 2; T[ 9 ] := 0 *)
          Add W0, W0, W0
          StP W0, WZR, [ X3 ], #8
         (* D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 ) *)
          LdR X3, T
          LdR X4, D
          LdR W0, [ X3, #4 ]   (* T[ 2 ] *)
          LdR W1, [ X3, #12 ]  (* T[ 4 ] *)
          LdR W2, [ X3, #24 ]  (* T[ 7 ] *)
          Sub W0, W0, W2
          Add W5, W0, W1, ASR #1
         (* D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ] *)
          LdR W0, [ X3 ]       (* T[ 1 ] *)
          StR W5, [ X4 ], #4
          LdR W1, [ X3, #28 ]  (* T[ 8 ] *)
          LdR W2, [ X3, #16 ]  (* T[ 5 ] *)
          Add W2, W2, W0, ASR #1
          Sub W2, W2, W1
          StR W2, [ X4 ]
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'W5' ];
       {$Else}
        X := XRadius;
        Y := 0;
        T[ 1 ] := Sqr( XRadius );
        T[ 2 ] := T[ 1 ] * 2;
        T[ 3 ] := T[ 2 ] * 2;
        T[ 4 ] := Sqr( YRadius );
        T[ 5 ] := T[ 4 ] * 2;
        T[ 6 ] := T[ 5 ] * 2;
        T[ 7 ] := XRadius * T[ 5 ];
        T[ 8 ] := T[ 7 ] * 2;
        T[ 9 ] := 0;
        D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 );
        D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_Circle finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Circle calculate 1.

    As previously defined.

***************************************)

    Procedure Circle_Calculate1( Var X, Y: Integer_Type; Var T: TType; Var D: DType );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1 starting' );
       {$EndIf}
        Inc( Y );
        T[ 9 ] := T[ 9 ] + T[ 3 ];
        If D[ 1 ] < 0
          then
            Begin
              D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] + T[ 9 ];
            End
          else
            Begin
              Dec( X );
              T[ 8 ] := T[ 8 ] - T[ 6 ];
              D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1 finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
       { Inc( Y ) }
        Mov EDi, Y
       { T[ 9 ] := T[ 9 ] + T[ 3 ] }
        Mov ESi, T
        Inc dword ptr [ EDi ]
        Mov EAx, [ ESi + 8 ]
       { If D[ 1 ] < 0 then }
        Mov EDi, D
        Add [ ESi + 32 ], EAx
        Cmp dword ptr [ EDi ], 0
        JGE !Over1
       { D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ] }
        Mov EAx, [ ESi + 32 ]
       { D[ 2 ] := D[ 2 ] + T[ 9 ] }
        Add [ EDi + 4 ], EAx
        Add EAx, [ ESi + 4 ]
        Add [ EDi ], EAx
        Jmp !Over2
       { else }
        !Over1:
       { T[ 8 ] := T[ 8 ] - T[ 6 ] }
        Mov EBx, [ ESi + 20 ]
       { D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ] }
        Mov EAx, [ ESi + 32 ]
        Sub [ ESi + 28 ], EBx
        Add EAx, [ ESi + 4 ]
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ] }
        Mov EBx, [ ESi + 32 ]
        Sub EAx, [ ESi + 28 ]
        Add EBx, [ ESi + 16 ]
        Add [ EDi ], EAx
        Sub EBx, [ ESi + 28 ]
       { Dec( X ) }
        Mov ESi, X
        Add [ EDi + 4 ], EBx
        Dec dword ptr [ ESi ]
        !Over2:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1 starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ESi
          Push EDi
         { Inc( Y ) }
          Mov EDi, Y
         { T[ 9 ] := T[ 9 ] + T[ 3 ] }
          Mov ESi, T
          Inc dword ptr [ EDi ]
          Mov EAx, [ ESi + 8 ]
         { If D[ 1 ] < 0 then }
          Mov EDi, D
          Add [ ESi + 32 ], EAx
          Cmp dword ptr [ EDi ], 0
          JGE @Over1
         { D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ] }
          Mov EAx, [ ESi + 32 ]
         { D[ 2 ] := D[ 2 ] + T[ 9 ] }
          Add [ EDi + 4 ], EAx
          Add EAx, [ ESi + 4 ]
          Add [ EDi ], EAx
          Jmp @Over2
         { else }
          @Over1:
         { T[ 8 ] := T[ 8 ] - T[ 6 ] }
          Mov EBx, [ ESi + 20 ]
         { D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ] }
          Mov EAx, [ ESi + 32 ]
          Sub [ ESi + 28 ], EBx
          Add EAx, [ ESi + 4 ]
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ] }
          Mov EBx, [ ESi + 32 ]
          Sub EAx, [ ESi + 28 ]
          Add EBx, [ ESi + 16 ]
          Add [ EDi ], EAx
          Sub EBx, [ ESi + 28 ]
         { Dec( X ) }
          Mov ESi, X
          Add [ EDi + 4 ], EBx
          Dec dword ptr [ ESi ]
          @Over2:
          Pop EDi
          Pop ESi
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1 finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
       { Inc( Y ) }
        LDs Si, Y
        Inc word ptr [ Ds: Si ]
       { T[ 9 ] := T[ 9 ] + T[ 3 ] }
        LDs Si, T
        Mov Ax, [ Ds: Si + 8 ]
        Mov Dx, [ Ds: Si + 10 ]
        Add [ Ds: Si + 32 ], Ax
        AdC [ Ds: Si + 34 ], Dx
       { If D[ 1 ] < 0 then }
        LEs Di, D
        Mov Ax, [ Es: Di + 2 ]
        RCL Ax, 1
        JNC @Over1
       { D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ] }
        Mov Ax, [ Ds: Si + 32 ]
        Mov Dx, [ Ds: Si + 34 ]
        Mov Bx, Ax
        Mov Cx, Dx
        Add Ax, [ Ds: Si + 4 ]
        AdC Dx, [ Ds: Si + 6 ]
        Add [ Es: Di ], Ax
        AdC [ Es: Di + 2 ], Dx
       { D[ 2 ] := D[ 2 ] + T[ 9 ] }
        Add [ Es: Di + 4 ], Bx
        AdC [ Es: Di + 6 ], Cx
        Jmp @Over2
       { else }
        @Over1:
       { T[ 8 ] := T[ 8 ] - T[ 6 ]; }
        Mov Ax, [ Ds: Si + 20 ]
        Mov Dx, [ Ds: Si + 22 ]
        Sub [ Ds: Si + 28 ], Ax
        SbB [ Ds: Si + 30 ], Dx
       { D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ] }
        Mov Ax, [ Ds: Si + 32 ]
        Mov Dx, [ Ds: Si + 34 ]
        Add Ax, [ Ds: Si + 4 ]
        AdC Dx, [ Ds: Si + 6 ]
        Sub Ax, [ Ds: Si + 28 ]
        SbB Dx, [ Ds: Si + 30 ]
        Add [ Es: Di ], Ax
        AdC [ Es: Di + 2 ], Dx
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ] }
        Mov Ax, [ Ds: Si + 32 ]
        Mov Dx, [ Ds: Si + 34 ]
        Add Ax, [ Ds: Si + 16 ]
        AdC Dx, [ Ds: Si + 18 ]
        Sub Ax, [ Ds: Si + 28 ]
        SbB Dx, [ Ds: Si + 30 ]
        Add [ Es: Di + 4 ], Ax
        AdC [ Es: Di + 6 ], Dx
       { Dec( X ) }
        LDs Si, X
        Dec word ptr [ Ds: Si ]
        @Over2:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1 starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
         { Inc( Y ) }
          Mov RDx, Y
         { T[ 9 ] := T[ 9 ] + T[ 3 ] }
          Mov RSi, T
          Inc dword ptr [ RDx ]
          Mov EAx, [ RSi + 8 ]
         { If D[ 1 ] < 0 then }
          Mov RDx, D
          Add [ RSi + 32 ], EAx
          Cmp dword ptr [ RDx ], 0
          JGE @Over1
         { D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ] }
          Mov EAx, [ RSi + 32 ]
         { D[ 2 ] := D[ 2 ] + T[ 9 ] }
          Add [ RDx + 4 ], EAx
          Add EAx, [ RSi + 4 ]
          Add [ RDx ], EAx
          Jmp @Over2
         { else }
          @Over1:
         { T[ 8 ] := T[ 8 ] - T[ 6 ] }
          Mov EBx, [ RSi + 20 ]
         { D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ] }
          Mov EAx, [ RSi + 32 ]
          Sub [ RSi + 28 ], EBx
          Add EAx, [ RSi + 4 ]
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ] }
          Mov EBx, [ RSi + 32 ]
          Sub EAx, [ RSi + 28 ]
          Add EBx, [ RSi + 16 ]
          Add [ RDx ], EAx
          Sub EBx, [ RSi + 28 ]
         { Dec( X ) }
          Mov RSi, X
          Add [ RDx + 4 ], EBx
          Dec dword ptr [ RSi ]
          @Over2:
        End [ 'RAx', 'RBx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Inc( Y ) *)
          LdR R0, Y
          LdR R1, [ R0 ]
          Add R1, R1, #1
          StR R1, [ R0 ]
         (* T[ 9 ] := T[ 9 ] + T[ 3 ] *)
          LdR R1, T
          LdR R2, [ R1, #8 ]   (* T[ 3 ] *)
          LdR R3, [ R1, #32 ]  (* T[ 9 ] *)
          Add R2, R2, R3
          StR R2, [ R1, #32 ]
         (* If D[ 1 ] < 0 *)
          LdR R0, D
          LdR R2, [ R0 ]
          Cmp R2, #0
          BGE .LOver
         (* D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ] *)
          LdR R4, [ R1, #4 ]   (* T[ 2 ] *)
          Add R2, R2, R3
          Add R2, R2, R4
          StR R2, [ R0 ]
         (* D[ 2 ] := D[ 2 ] + T[ 9 ] *)
          LdR R4, [ R0, #4 ]   (* D[ 2 ] *)
          Add R4, R4, R3
          StR R4, [ R0, #4 ]
          B .LDone
          .LOver:
         (* T[ 8 ] := T[ 8 ] - T[ 6 ] *)
          LdR R3, [ R1, #28 ]
          LdR R4, [ R1, #20 ]
          Sub R3, R3, R4
          StR R3, [ R1, #28 ]
         (* D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ] *)
          LdR R5, [ R1, #32 ]
          LdR R4, [ R1, #4 ]
          Add R5, R5, R4
          LdR R4, [ R0 ]
          Sub R5, R5, R3
          Add R4, R4, R5
          StR R4, [ R0 ]
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ] *)
          LdR R4, [ R1, #32 ]
          LdR R5, [ R1, #16 ]
          Add R4, R4, R5
          LdR R5, [ R0, #4 ]
          Sub R4, R4, R3
          Add R5, R5, R4
          StR R5, [ R0, #4 ]
         (* Dec( X ) *)
          LdR R0, X
          LdR R1, [ R0 ]
          Sub R1, R1, #1
          StR R1, [ R0 ]
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Inc( Y ) *)
          LdR X0, Y
         (* T[ 9 ] := T[ 9 ] + T[ 3 ] *)
          LdR X1, T
          LdR W2, [ X0 ]
          LdR W3, [ X1, #8 ]   (* T[ 3 ] *)
          Add W2, W2, #1
          LdR W4, [ X1, #32 ]  (* T[ 9 ] *)
          StR W2, [ X0 ]
          Add W3, W3, W4
         (* If D[ 1 ] < 0 *)
          LdR X0, D
          StR W3, [ X1, #32 ]
          LdR W2, [ X0 ]
          Cmp W2, WZR
          B.GE .LOver
         (* D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ] *)
          LdR W4, [ X1, #4 ]   (* T[ 2 ] *)
          Add W2, W2, W3
          Add W2, W2, W4
          StR W2, [ X0 ]
         (* D[ 2 ] := D[ 2 ] + T[ 9 ] *)
          LdR W4, [ X0, #4 ]   (* D[ 2 ] *)
          Add W4, W4, W3
          StR W4, [ X0, #4 ]
          B .LDone
          .LOver:
         (* T[ 8 ] := T[ 8 ] - T[ 6 ] *)
          LdR W3, [ X1, #28 ]
          LdR W4, [ X1, #20 ]
          Sub W3, W3, W4
          StR W3, [ X1, #28 ]
         (* D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ] *)
          LdR W5, [ X1, #32 ]
          LdR W4, [ X1, #4 ]
          Add W5, W5, W4
          LdR W4, [ X0 ]
          Sub W5, W5, W3
          Add W4, W4, W5
          StR W4, [ X0 ]
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ] *)
          LdR W4, [ X1, #32 ]
          LdR W5, [ X1, #16 ]
          Add W4, W4, W5
          LdR W5, [ X0, #4 ]
          Sub W4, W4, W3
         (* Dec( X ) *)
          LdR X2, X
          Add W5, W5, W4
          LdR W1, [ X2 ]
          StR W5, [ X0, #4 ]
          Sub W1, W1, #1
          StR W1, [ X2 ]
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
       {$Else}
        Inc( Y );
        T[ 9 ] := T[ 9 ] + T[ 3 ];
        If D[ 1 ] < 0
          then
            Begin
              D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] + T[ 9 ];
            End
          else
            Begin
              Dec( X );
              T[ 8 ] := T[ 8 ] - T[ 6 ];
              D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Circle calculate 2.

    As previously defined.

***************************************)

    Procedure Circle_Calculate2( Var X, Y: Integer_Type; Var T: TType; Var D: DType );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2 starting' );
       {$EndIf}
        Dec( X );
        T[ 8 ] := T[ 8 ] - T[ 6 ];
        If D[ 2 ] < 0
          then
            Begin
              Inc( Y );
              T[ 9 ] := T[ 9 ] + T[ 3 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
            End
          else
            D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2 finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
       { Dec( X ) }
        Mov EDi, X
       { T[ 8 ] := T[ 8 ] - T[ 6 ] }
        Mov ESi, T
        Dec dword ptr [ EDi ]
        Mov EAx, [ ESi + 20 ]
       { If D[ 2 ] < 0 then }
        Mov EDi, D
        Sub [ ESi + 28 ], EAx
        Cmp dword ptr [ EDi + 4 ], 0
        JGE !Over1
       { T[ 9 ] := T[ 9 ] + T[ 3 ] }
        Mov EAx, [ ESi + 8 ]
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
        Mov EBx, [ ESi + 16 ]
        Add [ ESi + 32 ], EAx
        Sub EBx, [ ESi + 28 ]
        Add EBx, [ ESi + 32 ]
       { Inc( Y ) }
        Mov ESi, Y
        Add [ EDi + 4 ], EBx
        Inc dword ptr [ ESi ]
        Jmp !Over2
        !Over1:
       { else D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
        Mov EAx, [ ESi + 16 ]
        Sub EAx, [ ESi + 28 ]
        Add [ EDi + 4 ], EAx
        !Over2:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2 starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ESi
          Push EDi
         { Dec( X ) }
          Mov EDi, X
         { T[ 8 ] := T[ 8 ] - T[ 6 ] }
          Mov ESi, T
          Dec dword ptr [ EDi ]
          Mov EAx, [ ESi + 20 ]
         { If D[ 2 ] < 0 then }
          Mov EDi, D
          Sub [ ESi + 28 ], EAx
          Cmp dword ptr [ EDi + 4 ], 0
          JGE @Over1
         { T[ 9 ] := T[ 9 ] + T[ 3 ] }
          Mov EAx, [ ESi + 8 ]
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
          Mov EBx, [ ESi + 16 ]
          Add [ ESi + 32 ], EAx
          Sub EBx, [ ESi + 28 ]
          Add EBx, [ ESi + 32 ]
         { Inc( Y ) }
          Mov ESi, Y
          Add [ EDi + 4 ], EBx
          Inc dword ptr [ ESi ]
          Jmp @Over2
          @Over1:
         { else D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
          Mov EAx, [ ESi + 16 ]
          Sub EAx, [ ESi + 28 ]
          Add [ EDi + 4 ], EAx
          @Over2:
          Pop EDi
          Pop ESi
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2 finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
       { Dec( X ) }
        LDs Si, X
        Dec word ptr [ Ds: Si ]
       { T[ 8 ] := T[ 8 ] - T[ 6 ] }
        LDs Si, T
        Mov Ax, [ Ds: Si + 20 ]
        Mov Dx, [ Ds: Si + 22 ]
        Sub [ Ds: Si + 28 ], Ax
        SbB [ Ds: Si + 30 ], Dx
       { If D[ 2 ] < 0 then }
        LEs Di, D
        Mov Ax, [ Es: Di + 6 ]
        RCL Ax, 1
        JNC @Over1
       { T[ 9 ] := T[ 9 ] + T[ 3 ] }
        Mov Ax, [ Ds: Si + 8 ]
        Mov Dx, [ Ds: Si + 10 ]
        Add [ Ds: Si + 32 ], Ax
        AdC [ Ds: Si + 34 ], Dx
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
        Mov Ax, [ Ds: Si + 32 ]
        Mov Dx, [ Ds: Si + 34 ]
        Add Ax, [ Ds: Si + 16 ]
        AdC Dx, [ Ds: Si + 18 ]
        Sub Ax, [ Ds: Si + 28 ]
        SbB Dx, [ Ds: Si + 30 ]
        Add [ Es: Di + 4 ], Ax
        AdC [ Es: Di + 6 ], Dx
       { Inc( Y ) }
        LDs Si, Y
        Inc word ptr [ Ds: Si ]
        Jmp @Over2
        @Over1:
       { else D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
        Mov Ax, [ Ds: Si + 16 ]
        Mov Dx, [ Ds: Si + 18 ]
        Sub Ax, [ Ds: Si + 28 ]
        SbB Dx, [ Ds: Si + 30 ]
        Add [ Es: Di + 4 ], Ax
        AdC [ Es: Di + 6 ], Dx
        @Over2:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2 starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
         { Dec( X ) }
          Mov RDx, X
         { T[ 8 ] := T[ 8 ] - T[ 6 ] }
          Mov RSi, T
          Dec dword ptr [ RDx ]
          Mov EAx, [ RSi + 20 ]
         { If D[ 2 ] < 0 then }
          Mov RDx, D
          Sub [ RSi + 28 ], EAx
          Cmp dword ptr [ RDx + 4 ], 0
          JGE @Over1
         { T[ 9 ] := T[ 9 ] + T[ 3 ] }
          Mov EAx, [ RSi + 8 ]
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
          Mov EBx, [ RSi + 16 ]
          Add [ RSi + 32 ], EAx
          Sub EBx, [ RSi + 28 ]
          Add EBx, [ RSi + 32 ]
         { Inc( Y ) }
          Mov RSi, Y
          Add [ RDx + 4 ], EBx
          Inc dword ptr [ RSi ]
          Jmp @Over2
          @Over1:
         { else D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
          Mov EAx, [ RSi + 16 ]
          Sub EAx, [ RSi + 28 ]
          Add [ RDx + 4 ], EAx
          @Over2:
        End [ 'RAx', 'RBx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Dec( X ) *)
          LdR R0, X
          LdR R1, [ R0 ]
          Sub R1, R1, #1
          StR R1, [ R0 ]
         (* T[ 8 ] := T[ 8 ] - T[ 6 ] *)
          LdR R0, T
          LdR R1, [ R0, #20 ]
          LdR R2, [ R0, #28 ]
          Sub R2, R2, R1
          StR R2, [ R0, #28 ]
         (* If D[ 2 ] < 0 then *)
          LdR R1, D
          LdR R2, [ R1, #4 ]
          Cmp R2, #0
          BGE .LSkip
         (* T[ 9 ] := T[ 9 ] + T[ 3 ] *)
          LdR R2, [ R0, #8 ]
          LdR R3, [ R0, #32 ]
          Add R3, R2, R3
          StR R3, [ R0, #32 ]
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] *)
          LdR R2, [ R1, #4 ]
          LdR R3, [ R0, #28 ]
          Sub R2, R2, R3
          LdR R4, [ R0, #16 ]
          Add R2, R2, R4
          LdR R3, [ R0, #32 ]
          Add R2, R2, R3
          StR R2, [ R1, #4 ]
         (* Inc( Y ) *)
          LdR R0, Y
          LdR R1, [ R0 ]
          Add R1, R1, #1
          StR R1, [ R0 ]
          B .LDone
         (* Else *)
          .LSkip:
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] *)
          LdR R3, [ R0, #28 ]
          Sub R2, R2, R3
          LdR R4, [ R0, #16 ]
          Add R2, R2, R4
          StR R2, [ R1, #4 ]
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Dec( X ) *)
          LdR X5, X
         (* T[ 8 ] := T[ 8 ] - T[ 6 ] *)
          LdR X0, T
          LdR W3, [ X5 ]
          LdR W1, [ X0, #20 ]
          LdR W2, [ X0, #28 ]
          Sub W3, W3, #1
          Sub W2, W2, W1
          StR W3, [ X5 ]
          StR W2, [ X0, #28 ]
         (* If D[ 2 ] < 0 then *)
          LdR X1, D
          LdR W2, [ X1, #4 ]
          Cmp W2, WZR
          B.GE .LSkip
         (* T[ 9 ] := T[ 9 ] + T[ 3 ] *)
          LdR W2, [ X0, #8 ]
          LdR W3, [ X0, #32 ]
          Add W3, W2, W3
          StR W3, [ X0, #32 ]
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] *)
          LdR W2, [ X1, #4 ]
          LdR W3, [ X0, #28 ]
          Sub W2, W2, W3
          LdR W4, [ X0, #16 ]
          LdR W3, [ X0, #32 ]
          Add W2, W2, W4
          Add W2, W2, W3
          StR W2, [ X1, #4 ]
         (* Inc( Y ) *)
          LdR X0, Y
          LdR W1, [ X0 ]
          Add W1, W1, #1
          StR W1, [ X0 ]
          B .LDone
         (* Else *)
          .LSkip:
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] *)
          LdR W3, [ X0, #28 ]
          LdR W4, [ X0, #16 ]
          Sub W2, W2, W3
          Add W2, W2, W4
          StR W2, [ X1, #4 ]
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
       {$Else}
        Dec( X );
        T[ 8 ] := T[ 8 ] - T[ 6 ];
        If D[ 2 ] < 0
          then
            Begin
              Inc( Y );
              T[ 9 ] := T[ 9 ] + T[ 3 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
            End
          else
            D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Part circle 1.

    As previously defined.

***************************************)

    Procedure Part_Circle1( Var X: Integer_Type; Var T: TType );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1 starting' );
       {$EndIf}
        Dec( X );
        T[ 8 ] := T[ 8 ] - T[ 6 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1 finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
       { T[ 8 ] := T[ 8 ] - T[ 6 ] }
        Mov ESi, T
       { Dec( X ) }
        Mov EDi, X
        Mov EAx, [ ESi + 20 ]
        Dec dword ptr [ EDi ]
        Sub [ ESi + 28 ], EAx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1 starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
         { T[ 8 ] := T[ 8 ] - T[ 6 ] }
          Mov ESi, T
         { Dec( X ) }
          Mov EDi, X
          Mov EAx, [ ESi + 20 ]
          Dec dword ptr [ EDi ]
          Sub [ ESi + 28 ], EAx
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1 finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
       { Dec( X ) }
        LEs Si, X
        Dec word ptr [ Es: Si ]
       { T[ 8 ] := T[ 8 ] - T[ 6 ] }
        LEs Si, T
        Mov Ax, [ Es: Si + 20 ]
        Mov Dx, [ Es: Si + 22 ]
        Sub [ Es: Si + 28 ], Ax
        SbB [ Es: Si + 30 ], Dx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1 starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
         { T[ 8 ] := T[ 8 ] - T[ 6 ] }
          Mov RSi, T
         { Dec( X ) }
          Mov RDx, X
          Mov EAx, [ RSi + 20 ]
          Dec dword ptr [ RDx ]
          Sub [ RSi + 28 ], EAx
        End [ 'RAx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Dec( X ) *)
          LdR R0, X
          LdR R1, [ R0 ]
          Sub R1, R1, #1
          StR R1, [ R0 ]
         (* T[ 8 ] := T[ 8 ] - T[ 6 ] *)
          LdR R0, T
          LdR R1, [ R0, #28 ]
          LdR R2, [ R0, #20 ]
          Sub R1, R1, R2
          StR R1, [ R0, #28 ]
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Dec( X ) *)
          LdR X0, X
         (* T[ 8 ] := T[ 8 ] - T[ 6 ] *)
          LdR X3, T
          LdR W4, [ X0 ]
          LdR W1, [ X3, #28 ]
          LdR W2, [ X3, #20 ]
          Sub W4, W4, #1
          Sub W1, W1, W2
          StR W4, [ X0 ]
          StR W1, [ X3, #28 ]
        End [ 'X0', 'W1', 'W2', 'X3', 'W4' ];
       {$Else}
        Dec( X );
        T[ 8 ] := T[ 8 ] - T[ 6 ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Part circle 2.

    As previously defined.

***************************************)

    Procedure Part_Circle2( Var Y: Integer_Type; Var T: TType; Var D: DType );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2 starting' );
       {$EndIf}
        Inc( Y );
        T[ 9 ] := T[ 9 ] + T[ 3 ];
        D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2 finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ESi, T
        Mov EDi, D
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
        Mov EAx, [ ESi + 16 ]
       { T[ 9 ] := T[ 9 ] + T[ 3 ] }
        Mov EBx, [ ESi + 8 ]
        Sub EAx, [ ESi + 28 ]
        Add [ ESi + 32 ], EBx
        Add EAx, [ ESi + 32 ]
       { Inc( Y ) }
        Mov ESi, Y
        Add [ EDi + 4 ], EAx
        Inc dword ptr [ ESi ]
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2 starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ESi
          Push EDi
          Mov ESi, T
          Mov EDi, D
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
          Mov EAx, [ ESi + 16 ]
         { T[ 9 ] := T[ 9 ] + T[ 3 ] }
          Mov EBx, [ ESi + 8 ]
          Sub EAx, [ ESi + 28 ]
          Add [ ESi + 32 ], EBx
          Add EAx, [ ESi + 32 ]
         { Inc( Y ) }
          Mov ESi, Y
          Add [ EDi + 4 ], EAx
          Inc dword ptr [ ESi ]
          Pop EDi
          Pop ESi
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2 finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, T
       { T[ 9 ] := T[ 9 ] + T[ 3 ] }
        Mov Ax, [ Es: Di + 8 ]
        Mov Dx, [ Es: Di + 10 ]
        Add [ Es: Di + 32 ], Ax
        AdC [ Es: Di + 34 ], Dx
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
        Mov Ax, [ Es: Di + 32 ]
        Mov Dx, [ Es: Di + 34 ]
        Add Ax, [ Es: Di + 16 ]
        AdC Dx, [ Es: Di + 18 ]
        Sub Ax, [ Es: Di + 28 ]
        SbB Dx, [ Es: Di + 30 ]
        LEs Di, D
        Add [ Es: Di + 4 ], Ax
        AdC [ Es: Di + 6 ], Dx
       { Inc( Y ) }
        LEs Di, Y
        Inc word ptr [ Es: Di ]
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2 starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RSi, T
          Mov RDx, D
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] }
          Mov EAx, [ RSi + 16 ]
         { T[ 9 ] := T[ 9 ] + T[ 3 ] }
          Mov EBx, [ RSi + 8 ]
          Sub EAx, [ RSi + 28 ]
          Add [ RSi + 32 ], EBx
          Add EAx, [ RSi + 32 ]
         { Inc( Y ) }
          Mov RSi, Y
          Add [ RDx + 4 ], EAx
          Inc dword ptr [ RSi ]
        End [ 'RAx', 'RBx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Inc( Y ) *)
          LdR R0, Y
          LdR R1, [ R0 ]
          Add R1, R1, #1
          StR R1, [ R0 ]
         (* T[ 9 ] := T[ 9 ] + T[ 3 ] *)
          LdR R0, T
          LdR R1, [ R0, #32 ]
          LdR R2, [ R0, #8 ]
          Add R1, R1, R2
          StR R1, [ R0, #32 ]
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] *)
          LdR R2, D
          LdR R3, [ R2, #4 ]
          LdR R4, [ R0, #28 ]
          Sub R3, R3, R4
          LdR R4, [ R0, #16 ]
          Add R3, R3, R4
          Add R3, R3, R1
          StR R3, [ R2, #4 ]
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* T[ 9 ] := T[ 9 ] + T[ 3 ] *)
          LdR X0, T
         (* Inc( Y ) *)
          LdR X5, Y
          LdR W1, [ X0, #32 ]
          LdR W2, [ X0, #8 ]
          LdR W6, [ X5 ]
          Add W1, W1, W2
          Add W6, W6, #1
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ] *)
          LdR X2, D
          StR W1, [ X0, #32 ]
          StR W6, [ X5 ]
          LdR W3, [ X2, #4 ]
          LdR W4, [ X0, #28 ]
          Sub W3, W3, W4
          LdR W4, [ X0, #16 ]
          Add W3, W3, W4
          Add W3, W3, W1
          StR W3, [ X2, #4 ]
        End [ 'X0', 'W1', 'X2', 'W3', 'W4', 'X5', 'W6' ];
       {$Else}
        Inc( Y );
        T[ 9 ] := T[ 9 ] + T[ 3 ];
        D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Part circle 3.

    As previously defined.

***************************************)

    Procedure Part_Circle3( Var T: TType; Var D: DType );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle3 starting' );
       {$EndIf}
        D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle3 finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ESi, T
        Mov EDi, D
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
        Mov EAx, [ ESi + 16 ]
        Sub EAx, [ ESi + 28 ]
        Add [ EDi + 4 ], EAx
      End;
     {$Else}
      Assembler;
     {$IfDef FreePascal} NoStackFrame; {$EndIf}
     {$IfDef VirtualPascal} {&Frame-} {&Uses EAx,ESi,EDi} {$EndIf}
      Asm
       {$IfDef Delphi}
        Push ESi
        Push EDi
       {$EndIf}
        Mov ESi, T
        Mov EDi, D
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
        Mov EAx, [ ESi + 16 ]
        Sub EAx, [ ESi + 28 ]
        Add [ EDi + 4 ], EAx
       {$IfDef Delphi}
        Pop EDi
        Pop ESi
       {$EndIf}
      End {$IfDef FreePascal} [ 'EAx', 'ESi', 'EDi' ] {$EndIf};
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Si, T
       { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
        Mov Ax, [ Es: Si + 16 ]
        Mov Dx, [ Es: Si + 18 ]
        Sub Ax, [ Es: Si + 28 ]
        SbB Dx, [ Es: Si + 30 ]
        LEs Si, D
        Add [ Es: Si + 4 ], Ax
        AdC [ Es: Si + 6 ], Dx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle3 starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RSi, T
          Mov RDx, D
         { D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] }
          Mov EAx, [ RSi + 16 ]
          Sub EAx, [ RSi + 28 ]
          Add [ RDx + 4 ], EAx
        End [ 'RAx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] *)
          LdR R0, D
          LdR R1, T
          LdR R2, [ R0, #4 ]
          LdR R3, [ R1, #28 ]
          Sub R2, R2, R3
          LdR R3, [ R1, #16 ]
          Add R2, R2, R3
          StR R2, [ R0, #4 ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] *)
          LdR X0, D
          LdR X1, T
          LdR W2, [ X0, #4 ]
          LdR W3, [ X1, #28 ]
          LdR W4, [ X1, #16 ]
          Sub W2, W2, W3
          Add W2, W2, W4
          StR W2, [ X0, #4 ]
        End [ 'X0', 'X1', 'W2', 'W3', 'W4' ];
       {$Else}
        D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle3 finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate area.

    As previously defined.

***************************************)

    Function Calculate_Area( Point1_X, Point1_Y, Point2_X, Point2_Y, Point3_X, Point3_Y: LongInt ): LongInt;
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area starting' );
       {$EndIf}
        Calculate_Area := ( Point1_X * Point2_Y ) +
                          ( Point2_X * Point3_Y ) +
                          ( Point3_X * Point1_Y ) -
                          ( Point3_X * Point2_Y ) -
                          ( Point2_X * Point1_Y ) -
                          ( Point1_X * Point3_Y );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov EAx, Point1_X
        IMul dword ptr Point2_Y
        Mov EBx, EAx
        Mov ECx, EDx
        Mov EAx, Point2_X
        IMul dword ptr Point3_Y
        Add EBx, EAx
        AdC ECx, EDx
        Mov EAx, Point3_X
        IMul dword ptr Point1_Y
        Add EBx, EAx
        AdC ECx, EDx
        Mov EAx, Point3_X
        IMul dword ptr Point2_Y
        Sub EBx, EAx
        SbB ECx, EDx
        Mov EAx, Point2_X
        IMul dword ptr Point1_Y
        Sub EBx, EAx
        SbB ECx, EDx
        Mov EAx, Point1_X
        IMul dword ptr Point3_Y
        Sub EBx, EAx
        SbB ECx, EDx
       {$IfDef Ver30}
        Mov Result, EBx
       {$Else}
        Mov EAx, EBx
       {$EndIf}
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push EDx
          Mov EAx, Point1_X
          IMul Point2_Y
          Mov EBx, EAx
          Mov ECx, EDx
          Mov EAx, Point2_X
          IMul Point3_Y
          Add EBx, EAx
          AdC ECx, EDx
          Mov EAx, Point3_X
          IMul Point1_Y
          Add EBx, EAx
          AdC ECx, EDx
          Mov EAx, Point3_X
          IMul Point2_Y
          Sub EBx, EAx
          SbB ECx, EDx
          Mov EAx, Point2_X
          IMul Point1_Y
          Sub EBx, EAx
          SbB ECx, EDx
          Mov EAx, Point1_X
          IMul Point3_Y
          Sub EBx, EAx
          SbB ECx, EDx
         {$IfDef FreePascal}
          Mov @Result, EBx
         {$Else}
          Mov Result, EBx
         {$EndIf}
          Pop EDx
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Ax, word ptr Point1_X
        IMul word ptr Point2_Y
        Mov Bx, Ax
        Mov Cx, Dx
        Mov Ax, word ptr Point2_X
        IMul word ptr Point3_Y
        Add Bx, Ax
        AdC Cx, Dx
        Mov Ax, word ptr Point3_X
        IMul word ptr Point1_Y
        Add Bx, Ax
        AdC Cx, Dx
        Mov Ax, word ptr Point3_X
        IMul word ptr Point2_Y
        Sub Bx, Ax
        SbB Cx, Dx
        Mov Ax, word ptr Point2_X
        IMul word ptr Point1_Y
        Sub Bx, Ax
        SbB Cx, Dx
        Mov Ax, word ptr Point1_X
        IMul word ptr Point3_Y
        Sub Bx, Ax
        SbB Cx, Dx
        Mov Ax, Bx
        Mov Dx, Cx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          MovSXD R8, Point1_X
          MovSXD RAx, Point1_Y
          MovSXD R10, Point2_X
          MovSXD RBx, Point2_Y
          MovSXD R11, Point3_X
          MovSXD RDx, Point3_Y
          Mov R13, RAx
          Mov R9, RBx
          Mov R12, RDx
          IMul RBx, R8
          IMul RDx, R10
          IMul RAx, R11
          Add RBx, RDx
          IMul R9, R11
          IMul R13, R10
          Add RBx, RAx
          IMul R12, R8
          Sub RBx, R9
          Sub RBx, R13
          Sub RBx, R12
          Mov @Result, EBx
        End [ 'RAx', 'RBx', 'RDx', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Point1_X
          LdR R1, Point1_Y
          LdR R2, Point2_X
          LdR R3, Point2_Y
          LdR R4, Point3_X
          LdR R5, Point3_Y
          Mul R6, R0, R3
          MlA R6, R2, R5, R6
          MlA R6, R4, R1, R6
          Mul R7, R4, R3
          Sub R6, R6, R7
          Mul R7, R2, R1
          Sub R6, R6, R7
          Mul R7, R0, R5
          Sub R6, R6, R7
          StR R6, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Point1_X
          LdR W1, Point1_Y
          LdR W2, Point2_X
          LdR W3, Point2_Y
          LdR W4, Point3_X
          LdR W5, Point3_Y
          Mul W6, W0, W3
          MAdd W6, W2, W5, W6
          MAdd W6, W4, W1, W6
          MSub W6, W4, W3, W6
          MSub W6, W2, W1, W6
          MSub W6, W0, W5, W6
          StR W6, __Result
        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
       {$Else}
        Calculate_Area := ( Point1_X * Point2_Y ) +
                          ( Point2_X * Point3_Y ) +
                          ( Point3_X * Point1_Y ) -
                          ( Point3_X * Point2_Y ) -
                          ( Point2_X * Point1_Y ) -
                          ( Point1_X * Point3_Y );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate area Float.

    As previously defined.

***************************************)

    Function Calculate_Area_Float( Point1_X, Point1_Y, Point2_X, Point2_Y, Point3_X, Point3_Y: Real_Type ): Real_Type;
      Var
        My_Result: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area_Float starting' );
       {$EndIf}
       {$IfNDef Optimize}
        My_Result := ( Point1_X * Point2_Y ) +
                     ( Point2_X * Point3_Y ) +
                     ( Point3_X * Point1_Y ) -
                     ( Point3_X * Point2_Y ) -
                     ( Point2_X * Point1_Y ) -
                     ( Point1_X * Point3_Y );
       {$Else}
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Case SizeOf( Real_Type ) of
          4:
            Asm
              MovSS Xmm0, Point1_X
              MovSS Xmm1, Point1_Y
              MovSS Xmm2, Point2_X
              MovSS Xmm3, Point2_Y
              MovSS Xmm4, Point3_X
              MovSS Xmm5, Point3_Y
              VMulSS Xmm6, Xmm0, Xmm3
              VMulSS Xmm7, Xmm2, Xmm5
              VMulSS Xmm8, Xmm4, Xmm1
              AddSS Xmm6, Xmm7
              AddSS Xmm6, Xmm8
              VMulSS Xmm7, Xmm4, Xmm3
              VMulSS Xmm8, Xmm2, Xmm1
              VMulSS Xmm9, Xmm0, Xmm5
              SubSS Xmm6, Xmm7
              SubSS Xmm6, Xmm8
              SubSS Xmm6, Xmm9
              MovSS My_Result, Xmm6
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
          8:
            Asm
              MovSD Xmm0, Point1_X
              MovSD Xmm1, Point1_Y
              MovSD Xmm2, Point2_X
              MovSD Xmm3, Point2_Y
              MovSD Xmm4, Point3_X
              MovSD Xmm5, Point3_Y
              VMulSD Xmm6, Xmm0, Xmm3
              VMulSD Xmm7, Xmm2, Xmm5
              VMulSD Xmm8, Xmm4, Xmm1
              AddSD Xmm6, Xmm7
              AddSD Xmm6, Xmm8
              VMulSD Xmm7, Xmm4, Xmm3
              VMulSD Xmm8, Xmm2, Xmm1
              VMulSD Xmm9, Xmm0, Xmm5
              SubSD Xmm6, Xmm7
              SubSD Xmm6, Xmm8
              SubSD Xmm6, Xmm9
              MovSD My_Result, Xmm6
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
          else
            My_Result := ( Point1_X * Point2_Y ) +
                         ( Point2_X * Point3_Y ) +
                         ( Point3_X * Point1_Y ) -
                         ( Point3_X * Point2_Y ) -
                         ( Point2_X * Point1_Y ) -
                         ( Point1_X * Point3_Y );
        End; {case}
       {$Else}
       {$IfDef Intel32}
        Asm
          FInit
         {$IfDef SpeedPascal}
          FLd Point1_X
          FLd Point2_Y
          FMul
          FLd Point2_X
          FLd Point3_Y
          FMul
          FAdd
          FLd Point3_X
          FLd Point1_Y
          FMul
          FAdd
          FLd Point3_X
          FLd Point2_Y
          FMul
          FSub
          FLd Point2_X
          FLd Point1_Y
          FMul
          FSub
          FLd Point1_X
          FLd Point3_Y
          FMul
          FSub
          FStP My_Result
         {$Else}
          FLd Point1_X
          FMul Point2_Y
          FLd Point2_X
          FMul Point3_Y
          FAdd
          FLd Point3_X
          FMul Point1_Y
          FAdd
          FLd Point3_X
          FMul Point2_Y
          FSub
          FLd Point2_X
          FMul Point1_Y
          FSub
          FLd Point1_X
          FMul Point3_Y
          FSub
          FStP My_Result
         {$EndIf} {SP}
          FWait
        End;
       {$Else}
       {$IfDef Intel16}
        Asm
          FInit
          FLd Point1_X
          FMul Point2_Y
          FLd Point2_X
          FMul Point3_Y
          FAdd
          FLd Point3_X
          FMul Point1_Y
          FAdd
          FLd Point3_X
          FMul Point2_Y
          FSub
          FLd Point2_X
          FMul Point1_Y
          FSub
          FLd Point1_X
          FMul Point3_Y
          FSub
          FStP My_Result
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Case SizeOf( Real_Type ) of
          4:
            Asm
              FLdS S0, Point1_X
              FLdS S1, Point1_Y
              FLdS S2, Point2_X
              FLdS S3, Point2_Y
              FLdS S4, Point3_X
              FLdS S5, Point3_Y
              FMulS S6, S0, S3
              FMAcS S6, S2, S5
              FMAcS S6, S4, S1
              FNMAcS S6, S4, S3
              FNMAcS S6, S2, S1
              FNMAcS S6, S0, S5
              FStS S6, My_Result
            End [ 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6' ];
          8:
            Asm
              FLdD D0, Point1_X
              FLdD D1, Point1_Y
              FLdD D2, Point2_X
              FLdD D3, Point2_Y
              FLdD D4, Point3_X
              FLdD D5, Point3_Y
              FMulD D6, D0, D3
              FMAcD D6, D2, D5
              FMAcD D6, D4, D1
              FNMAcD D6, D4, D3
              FNMAcD D6, D2, D1
              FNMAcD D6, D0, D5
              FStD D6, My_Result
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6' ];
          else
            My_Result := ( Point1_X * Point2_Y ) +
                         ( Point2_X * Point3_Y ) +
                         ( Point3_X * Point1_Y ) -
                         ( Point3_X * Point2_Y ) -
                         ( Point2_X * Point1_Y ) -
                         ( Point1_X * Point3_Y );
        End; {case}
       {$Else}
        My_Result := ( Point1_X * Point2_Y ) +
                     ( Point2_X * Point3_Y ) +
                     ( Point3_X * Point1_Y ) -
                     ( Point3_X * Point2_Y ) -
                     ( Point2_X * Point1_Y ) -
                     ( Point1_X * Point3_Y );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Case SizeOf( Real_Type ) of
          4:
            Asm
              LdR S0, Point1_X
              LdR S1, Point1_Y
              LdR S2, Point2_X
              LdR S3, Point2_Y
              LdR S4, Point3_X
              LdR S5, Point3_Y
              FMul S6, S0, S3
              FMAdd S6, S2, S5, S6
              FMAdd S6, S4, S1, S6
              FMSub S6, S4, S3, S6
              FMSub S6, S2, S1, S6
              FMSub S6, S0, S5, S6
              StR S6, My_Result
            End [ 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6' ];
          8:
            Asm
              LdR D0, Point1_X
              LdR D1, Point1_Y
              LdR D2, Point2_X
              LdR D3, Point2_Y
              LdR D4, Point3_X
              LdR D5, Point3_Y
              FMul D6, D0, D3
              FMAdd D6, D2, D5, D6
              FMAdd D6, D4, D1, D6
              FMSub D6, D4, D3, D6
              FMSub D6, D2, D1, D6
              FMSub D6, D0, D5, D6
              StR D6, My_Result
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6' ];
          else
            My_Result := ( Point1_X * Point2_Y ) +
                         ( Point2_X * Point3_Y ) +
                         ( Point3_X * Point1_Y ) -
                         ( Point3_X * Point2_Y ) -
                         ( Point2_X * Point1_Y ) -
                         ( Point1_X * Point3_Y );
        End; {case}
       {$Else}
        My_Result := ( Point1_X * Point2_Y ) +
                     ( Point2_X * Point3_Y ) +
                     ( Point3_X * Point1_Y ) -
                     ( Point3_X * Point2_Y ) -
                     ( Point2_X * Point1_Y ) -
                     ( Point1_X * Point3_Y );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$EndIf} {Optimize}
        Calculate_Area_Float := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Area_Float finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Between?

    As previously defined.

***************************************)

    Function Between( Low_Limit, Value, High_Limit: Integer_Type ): Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Between starting' );
       {$EndIf}
        If Low_Limit < High_Limit
          then
            Between := ( Low_Limit <= Value ) and ( Value <= High_Limit )
          else
            Between := ( Low_Limit < Value ) or ( Value < High_Limit );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Between finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Arc coordinates type - Start.

    This method initializes the object and nothing
    more.

*************************************************)

    Constructor Arc_Coordinates_Type.Start;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Arc_Coordinates_Type.Start starting' );
       {$EndIf}
        Center_X_Coordinate := 0;
        Center_Y_Coordinate := 0;
        Start_X_Coordinate := 0;
        Start_Y_Coordinate := 0;
        Finish_X_Coordinate := 0;
        Finish_Y_Coordinate := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Arc_Coordinates_Type.Start finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Arc coordinates type - Finish.

    This method merely does nothing and is
    included for completeness.

*************************************************)

    Destructor Arc_Coordinates_Type.Finish;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Arc_Coordinates_Type.Finish called' );
       {$EndIf}
      End;

(*************************************************

  Function:  Arc coordinates type - Which quad.

    This function is used for determining if the
    scan between the Start_Angle and the
    Finish_Angle fall inside the given section of
    the circle.  A return value of 0 means no
    overlap, a value of 1 means it starts or stops
    in that sector, and a value of 2 means it
    passes entirely through.

*************************************************)

    Function Arc_Coordinates_Type.Which_Quad( Start_Angle, Finish_Angle, Quad_Start, Quad_Finish: Word_Type;
                                              Var Start_, Stop: Integer_Type ): Byte;
      Const
        Title = 'Arc_Coordinates_Type.Which_Quad';
      Var
        First,
        Second,
        Third,
        Ending,
        Beginning: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the angles }
        While Start_Angle > 360 do
          Dec( Start_Angle, 360 );
        While Finish_Angle > 360 do
          Dec( Finish_Angle, 360 );
       { Determine the arrangement }
        First := Start_Angle <= Quad_Start;
        Second := Finish_Angle >= Quad_Finish;
        Third := Start_Angle > Finish_Angle;
        If ( First and Second ) or
           ( ( Start_Angle >= Quad_Finish ) and Second and Third ) or
           ( First and ( Finish_Angle <= Quad_Start ) and Third )
          then
            Which_Quad := 2
          else
            Begin
              Beginning := ( Start_Angle > Quad_Start ) and ( Start_Angle < Quad_Finish );
              Ending := ( Finish_Angle > Quad_Start ) and ( Finish_Angle < Quad_Finish );
              If Beginning or Ending
                then
                  Begin
                    Which_Quad := 1;
                    If Beginning
                      then
                        Start_ := Start_Y_Coordinate;
                    If Ending
                      then
                        Stop := Finish_Y_Coordinate;
                  End
                else
                  Which_Quad := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Swap word.

    As previously defined.

***************************************)

    Procedure SwapWord( Var Data: Word; Swap: Boolean );
     {$IfDef AMD64}
      Assembler; NoStackFrame;
      Asm
        Cmp Swap, False
        JE @Skip
        Mov RSi, Data
        RoR word ptr [ RSi ], 8
        @Skip:
      End [ 'RSi' ];
     {$Else}
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Push ESi
        Cmp Swap, 0
        Mov ESi, Data
        JE !Skip
        Mov Ax, [ ESi ]
        XChg Al, Ah
        Mov [ ESi ], Ax
        !Skip:
        Pop ESi
      End;
     {$Else}
     {$IfDef FreePascal} NoStackFrame; {$EndIf}
     {$IfDef VirtualPascal} {&Frame-} {&Uses ESi} {$EndIf}
      Asm
       {$IfDef Delphi}
        Push ESi
       {$EndIf}
        Cmp Swap, 0
        JE @Skip
        Mov ESi, Data
        RoR word ptr [ ESi ], 8
        @Skip:
       {$IfDef Delphi}
        Pop ESi
       {$EndIf}
      End {$IfDef FreePascal} [ 'ESi' ] {$EndIf};
     {$EndIf} {SP}
     {$Else}
      Var
        Remap: packed Array[ 0 .. 1 ] of Byte absolute Data;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SwapWord starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdRB R0, Swap
          LdR R1, Data
          Cmp R0, False
          BEq .LSkip
          LdRB R2, [ R1 ]
          LdRB R3, [ R1, #1 ]
          StRB R2, [ R1, #1 ]
          StRB R3, [ R1 ]
          .LSkip:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdRB W0, Swap
          LdR X1, Data
          CBZ W0, .LSkip
          LdRB W2, [ X1 ]
          LdRB W3, [ X1, #1 ]
          StRB W2, [ X1, #1 ]
          StRB W3, [ X1 ]
          .LSkip:
        End [ 'W0', 'X1', 'W2', 'W3' ];
       {$Else}
        If Swap
          then
            Begin
              Hold := Remap[ 0 ];
              Remap[ 0 ] := Remap[ 1 ];
              Remap[ 1 ] := Hold;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SwapWord finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Swap long word.

    As previously defined.

***************************************)

    Procedure SwapLongWord( Var Data: LongInt; Swap: Boolean );
     {$IfDef AMD64}
      Assembler; NoStackFrame;
      Asm
        Cmp Swap, False
        JE @Over
        Mov RSi, Data
        Mov EAx, [ RSi ]
        BSwap EAx
        Mov [ RSi ], EAx
        @Over:
      End [ 'RAx', 'RSi' ];
     {$Else}
      Var
        Remap: packed Array[ 0 .. 3 ] of Byte absolute Data;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SwapLongWord starting' );
       {$EndIf}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Cmp Swap, 0
          JE !Over
          Mov ESi, Data
          Mov EAx, [ ESi ]
         { BSwap EAx // Some compilers don't support this opcode, so... }
          XChg Al, Ah
          ROL EAx, 16
          XChg Al, Ah
          Mov [ ESi ], EAx
          !Over:
        End;
       {$Else}
        Asm
          Cmp Swap, False
          JE @Over
          Push EAx
          Push ESi
          Mov ESi, Data
          Mov EAx, [ ESi ]
         { BSwap EAx // Some compilers don't support this opcode, so... }
          XChg Al, Ah
          ROL EAx, 16
          XChg Al, Ah
          Mov [ ESi ], EAx
          Pop ESi
          Pop EAx
          @Over:
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdRB W0, Swap
          LdR X1, Data
          CBZ W0, .LOut
          LdR W2, [ X1 ]
          Rev32 X2, X2
          StR W2, [ X1 ]
          .LOut:
        End [ 'W0', 'X1', 'W2' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRB R0, Swap
          Cmp R0, False
          BEq .LOut
          LdR R0, Data
          LdRB R1, [ R0 ]
          LdRB R2, [ R0, #1 ]
          LdRB R3, [ R0, #2 ]
          LdRB R4, [ R0, #3 ]
          StRB R4, [ R0 ]
          StRB R3, [ R0, #1 ]
          StRB R2, [ R0, #2 ]
          StRB R1, [ R0, #3 ]
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
        If Swap
          then
            Begin
             {$IfDef Intel16}
              Asm
                LEs Di, Data
                Mov Ax, [ Es: Di ]
                Mov Dx, [ Es: Di + 2 ]
                Mov [ Es: Di ], Dh
                Mov [ Es: Di + 1 ], Dl
                Mov [ Es: Di + 2 ], Ah
                Mov [ Es: Di + 3 ], Al
              End;
             {$Else}
              Hold := Remap[ 0 ];
              Remap[ 0 ] := Remap[ 3 ];
              Remap[ 3 ] := Hold;
              Hold := Remap[ 1 ];
              Remap[ 1 ] := Remap[ 2 ];
              Remap[ 2 ] := Hold;
             {$EndIf} {Intel16}
            End;
       {$EndIf} {Arm32}
       {$EndIf} {Arm64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SwapLongWord finished' );
       {$EndIf}
      End;
     {$EndIf} {AMD64}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Prepare for circle X.

    As previously defined.

***************************************)

    Procedure Prepare_For_CircleX( Var X, Y: LongInt; XRadius, YRadius: LongInt; Var T: TXType; Var D: DXType );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_CircleX starting' );
       {$EndIf}
        X := XRadius;
        Y := 0;
        T[ 1 ] := Sqr( XRadius );
        T[ 2 ] := T[ 1 ] * 2;
        T[ 3 ] := T[ 2 ] * 2;
        T[ 4 ] := Sqr( YRadius );
        T[ 5 ] := T[ 4 ] * 2;
        T[ 6 ] := T[ 5 ] * 2;
        T[ 7 ] := XRadius * T[ 5 ];
        T[ 8 ] := T[ 7 ] * 2;
        T[ 9 ] := 0;
       {$IfDef XLongInteger}
        D[ 1 ] := T[ 2 ] - T[ 7 ] + ( T[ 4 ] div 2 );
        D[ 2 ] := ( T[ 1 ] div 2 ) - T[ 8 ] + T[ 5 ];
       {$Else}
        D[ 1 ] := T[ 2 ] - T[ 7 ] + Trunc( T[ 4 ] / 2 );
        D[ 2 ] := Trunc( T[ 1 ] / 2 ) - T[ 8 ] + T[ 5 ];
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Prepare_For_CircleX finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Circle calculate 1 X.

    As previously defined.

***************************************)

    Procedure Circle_Calculate1X( Var X, Y: LongInt; Var T: TXType; Var D: DXType );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1X starting' );
       {$EndIf}
        Inc( Y );
       {$IfDef XLongInteger}
        Inc( T[ 9 ], T[ 3 ] );
        If D[ 1 ] < 0
          then
            Begin
              Inc( D[ 1 ], T[ 9 ] + T[ 2 ] );
              Inc( D[ 2 ], T[ 9 ] );
            End
          else
            Begin
              Dec( X );
              Dec( T[ 8 ], T[ 6 ] );
              D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
            End;
       {$Else}
        T[ 9 ] := T[ 9 ] + T[ 3 ];
        If D[ 1 ] < 0
          then
            Begin
              D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] + T[ 9 ];
            End
          else
            Begin
              Dec( X );
              T[ 8 ] := T[ 8 ] - T[ 6 ];
              D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
            End;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate1X finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Circle calculate 2 X.

    As previously defined.

***************************************)

    Procedure Circle_Calculate2X( Var X, Y: LongInt; Var T: TXType; Var D: DXType );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2X starting' );
       {$EndIf}
        Dec( X );
       {$IfDef XLongInteger}
        Dec( T[ 8 ], T[ 6 ] );
        If D[ 2 ] < 0
          then
            Begin
              Inc( Y );
              Inc( T[ 9 ], T[ 3 ] );
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
            End
          else
            D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$Else}
        T[ 8 ] := T[ 8 ] - T[ 6 ];
        If D[ 2 ] < 0
          then
            Begin
              Inc( Y );
              T[ 9 ] := T[ 9 ] + T[ 3 ];
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
            End
          else
            D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$EndIf} {XLongInteger}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Circle_Calculate2X finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Part circle 1 X.

    As previously defined.

***************************************)

    Procedure Part_Circle1X( Var X: LongInt; Var T: TXType );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1X starting' );
       {$EndIf}
        Dec( X );
       {$IfDef XLongInteger}
        Dec( T[ 8 ], T[ 6 ] );
       {$Else}
        T[ 8 ] := T[ 8 ] - T[ 6 ];
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle1X finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Part circle 2 X.

    As previously defined.

***************************************)

    Procedure Part_Circle2X( Var Y: LongInt; Var T: TXType; Var D: DXType );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2X starting' );
       {$EndIf}
        Inc( Y );
       {$IfDef XLongInteger}
        Inc( T[ 9 ], T[ 3 ] );
       {$Else}
        T[ 9 ] := T[ 9 ] + T[ 3 ];
       {$EndIf}
        D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle2X finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Part circle 3 X.

    As previously defined.

***************************************)

    Procedure Part_Circle3X( Var T: TXType; Var D: DXType );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle3X starting' );
       {$EndIf}
        D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Part_Circle3X finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Swap Long Integers.

    As previously defined.

***************************************)

    Procedure SwapLongIntegers( Var Value1, Value2: LongInt );
     {$IfDef Intel32}
      Assembler;
     {$IfDef FreePascal} NoStackFrame; {$EndIf}
     {$IfDef VirtualPascal} {&Frame-} {&Uses EAx,ESi,EDi} {$EndIf}
      Asm
       {$IfDef Delphi}
        Push ESi
        Push EDi
       {$EndIf}
        Mov EDi, Value2
        Mov ESi, Value1
        Mov EAx, [ EDi ]
        XChg EAx, [ ESi ]
        Mov [ EDi ], EAx
       {$IfDef Delphi}
        Pop EDi
        Pop ESi
       {$EndIf}
      End {$IfDef FreePascal} [ 'EAx', 'ESi', 'EDi' ] {$EndIf};
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, Value1
        LDs Si, Value2
        Mov Ax, [ Es: Di ]
        Mov Dx, [ Es: Di + 2 ]
        XChg Ax, [ Ds: Si ]
        XChg Dx, [ Ds: Si + 2 ]
        Mov [ Es: Di ], Ax
        Mov [ Es: Di + 2 ], Dx
        Pop Ds
      End;
     {$Else}
      Var
        Temporary: LongInt;
      Begin
       {$IfDef AMD64}
       { Linux version must have a stack frame to work properly }
        Asm
          Mov RDx, Value2
          Mov RSi, Value1
          Mov EAx, [ RDx ]
          XChg EAx, [ RSi ]
          Mov [ RDx ], EAx
        End [ 'RAx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Value1
          LdR R1, Value2
          LdR R2, [ R0 ]
          LdR R3, [ R1 ]
          StR R2, [ R1 ]
          StR R3, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Value1
          LdR X1, Value2
          LdR W2, [ X0 ]
          LdR W3, [ X1 ]
          StR W2, [ X1 ]
          StR W3, [ X0 ]
        End [ 'X0', 'X1', 'W2', 'W3' ];
       {$Else}
        Temporary := Value1;
        Value1 := Value2;
        Value2 := Temporary;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Clip.

    As previously defined.

***************************************)

    Function Clip( Data: Real_Type ): Byte;
      Var
        Hold: LongInt;
       {$IfDef SpeedPascal}
        Result_Value: Byte;
       {$EndIf}
      Begin
       {$IfDef AMD64}
        Asm
          CvtSS2SI EAx, Data
          Mov EBx, 255
          XOr ECx, ECx
          Cmp EAx, EBx
          CMovG EAx, EBx
          Cmp EAx, ECx
          CMovL EAx, ECx
          Mov @Result, Al
        End [ 'RAx', 'RBx', 'RCx' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          FLd Data
          FIStP Hold
          FWait
          Mov EAx, Hold
          Cmp EAx, 255
          JNG !Skip
          Mov EAx, 255
          Jmp !Done
          !Skip:
          Cmp EAx, 0
          JNL !Done
          XOR EAx, EAx
          !Done:
          Mov Result_Value, Al
        End;
        Clip := Result_Value;
       {$Else}
        Asm
          Push EAx
         { Hold := Round( Data ) }
          FLd Data
          FIStP Hold
          FWait
          Mov EAx, Hold
         { If Hold > 255 then }
          Cmp EAx, 255
          JNG @Skip
         { Clip := 255 else }
          Mov EAx, 255
          Jmp @Done
          @Skip:
         { If Hold < 0 then }
          Test EAx, EAx
          JNL @Done
         { Clip := 0 else }
          XOR EAx, EAx
         { Clip := Hold }
          @Done:
          Mov @Result, Al
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          FLdS S0, Data
          FtoSIS S0, S0
          FMRS R0, S0
          Cmp R0, #0
          MovLt R0, #0
          Cmp R0, #255
          MovGt R0, #255
          StR R0, __Result
        End [ 'R0', 'S0' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR S0, Data
          Mov W1, #255
          FCvTZS W0, S0
          Cmp W0, WZR
          CSel W0, W0, WZR, Gt
          Cmp W0, W1
          CSel W0, W0, W1, Lt
          StRB W0, __Result
        End [ 'W0', 'W1', 'S0' ];
       {$Else}
        Hold := Round( Data );
        If Hold > 255
          then
            Clip := 255
          else
            If Hold < 0
              then
                Clip := 0
              else
                Clip := Hold;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Generate the tables if optimized.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'MiscBase starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'MiscBase.Txt', 'Unit starting' );
   {$EndIf}
   {$IfNDef SpeedPascal}
   { Ensure the size is right }
    If SizeOf( XLongInt_Type ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'MiscBase: XLongInt_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Error: XLongInt_Type size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'MiscBase: XLongInt_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$EndIf} {SP}
   {$IfDef Optimize}
    Generate_Tables;
   {$EndIf}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MiscBase started' );
   {$EndIf}
  End.


