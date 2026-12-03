(*****************************************************************************

  Picture CEL Core
    Unit version 1.10

  This unit contains information needed for reading the Cel image type.

  Features:
    Defines the CEL decoder structure.

  Limitations:

  Versions
    1.00 - derived from the PcRdCel8 and PcRdCelT units.
    1.01 - Updated code for tracing.
    1.10 - Updated code to consolidate and reduce size.

  Authors:
    Paul Renaud - 2015-2022, 2001-2003, 1996-1999.

  Dedication:
    To my cousin Ronald Jr.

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

Unit PicCelCr;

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
     { This defines the CEL header structure }
      CEL_Header = packed Record
                     Identification,
                     Width,
                     Height,
                     X_Offset,
                     Y_Offset: Word;
                     Bits_Per_Pixel: Byte;
                     Compression: Byte;
                     Image_Size: LongInt;
                     Extra: packed Array[ 1 .. 16 ] of Byte;
                   End;

     { This defines the CEL decoder object }
      CEL_Decoder_Type = Object( Decoder_Base_Type )
                           Header: CEL_Header;
                           Function  Read_Header( Var Infile: File ): Integer_Type;
                           Function  Read_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
                          { These function must be overriden }
                           Function  Read_CEL8_Data( Var Infile: File; Var Progress: Word ): Integer_Type; virtual;
                           Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                          private
                           Function  Read_CEL32_Data( Var Infile: File; Var Progress: Word ): Integer_Type;
                         End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ColorBse,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Function:  CEL Decoder Type - Read Header.

    This method reads the header of a CEL image
    type and tests it.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function CEL_Decoder_Type.Read_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'CEL_Decoder_Type.Read_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Attempt to read in the header }
        My_Result := File_Read( Infile, Header, SizeOf( Header ) );
       { Check header }
        If ( My_Result = 0 ) and ( Header.Identification <> $9119 )
          then
            My_Result := Invalid_Format;
       { Set the return code }
        Read_Header := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  CEL Decoder Type - Read CEL 8 data.

    This method must be overridden to work
    properly.

*************************************************)

    Function CEL_Decoder_Type.Read_CEL8_Data( Var Infile: File; Var Progress: Word ): Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CEL_Decoder_Type.Read_CEL8_Data called' );
       {$EndIf}
        Read_CEL8_Data := Invalid_Function;
      End;

(*************************************************

  Function:  CEL Decoder Type - Read CEL 32 data.

    This method reads in a cel image of the 32-bit
    type.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function CEL_Decoder_Type.Read_CEL32_Data( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'CEL_Decoder_Type.Read_CEL32_Data';
      Var
        XCount,
        YCount,
        My_Result: Integer_Type;
        Progress_Adjustment: Word;
        Element: Color_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the image by row }
        YCount := 1;
        Progress_Adjustment := $FFFF div Header.Height;
        Repeat
         { Read in the row by column }
          XCount := 1;
          Repeat
           { Read in the element }
            My_Result := File_Read( Infile, Element, SizeOf( Element ) );
           { Put the element in the image }
            If My_Result = 0
              then
                Write_Pixel( XCount, YCount, Element.Red, Element.Blue, Element.Green, Element.Alpha );
           { Set up for next column }
            Inc( XCount );
          Until ( XCount > Header.Width ) or ( My_Result <> 0 );
         { Update the progress }
          Update_Progress( Progress, Progress_Adjustment );
         { Set up for next row }
          Inc( YCount );
        Until ( YCount > Header.Height ) or ( My_Result <> 0 );
       { Set the return code }
        Read_CEL32_Data := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  CEL Decoder Type - Read Image.

    This method attempts to read in the image.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function CEL_Decoder_Type.Read_Image( Var Infile: File; Var Progress: Word ): Integer_Type;
      Const
        Title = 'CEL_Decoder_Type.Read_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Header.Bits_Per_Pixel of
          8:  { Byte index values into palette }
            My_Result := Read_CEL8_Data( Infile, Progress );
          32: { 8 bits per color plus 8 bit alpha channel }
            My_Result := Read_CEL32_Data( Infile, Progress );
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Read_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  CEL Decoder Type - Write Pixel.

    This method must be overridden to work.

*************************************************)

    Procedure CEL_Decoder_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CEL_Decoder_Type.Write_Pixel called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the size of the structure.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicCelCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicCelCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( CEL_Header ) <> 32
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'CEL_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'CEL_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicCelCr: CEL_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicCelCr started' );
   {$EndIf}
  End.


