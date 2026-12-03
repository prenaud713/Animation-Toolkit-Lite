(*****************************************************************************

  Picture Read TIF TrueColor
    Unit version 3.23

  This unit contains TIF image reading and decoding procedures for the image
    unit.

  Features:
    - Reads images in TIF formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.
    - Not all code has been tested due to a lack of available test images.

  Notes:
    This code is based on TIFF version 5.0 as details on the later versions
      are unavailable.
    Official documenation is ambiguous and difficult to decipher.

  Versions
    1.00 - original version derived from PicRead unit.
    1.10 - Updated code to support Free Pascal compiler.
    2.00 - Updated code to use Trace unit and other enhancements.
    2.10 - Updated code for Delphi and Windows64.
    2.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.20 - Updated code for Linux.
    3.00 - Updated code to include progress values.
    3.10 - Updated code to use PicTifCr unit.
    3.11 - Updated code for tracing.
    3.12 - Various updates.
    3.20 - Updates and many bug fixes.
    3.21 - Some code tweaks for code size.
    3.22 - Alterations for Delphi bug.
    3.23 - Minor change for speed.

  Authors:
    Paul Renaud - 2025-2026, 2020-2022, 2015-2018, 1996-1999, 2001-2003.

  Dedication:
    In the memory of St. John.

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

Unit PcRdTifT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

(***************************************

  Function:  Internal read TIF image.

    This function attempts to read in a
    TIF image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length, the size of the allocated
    space will be large enough to take
    at least the upport portion of the
    image.  Image must be initialized to
    nil or this function fails.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Internal_Read_TIF_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ColorBse,
      ECodes,
      FileIO,
      ImagesT,
      ImgBase,
      ImgBaseT,
      ImgCoreT,
      ImgSprtT,
      MemLock,
      MiscBase,
     {$IfDef OS2}
     {$IfDef VirtualPascal}
      OS2Supp,
     {$EndIf} {VP}
     {$EndIf} {OS2}
      Prgrss,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicRdCrT,
      PicRdCrC,
      PicTifCr;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { This defines the TIF decoder structure }
      My_Decoder_Type = Object( TIF_Decoder_Type )
                          Image: Pointer;
                          Colors: Color_Array_Type;
                          Constructor Initialize;
                         { These are overrides }
                          Procedure Convert_TIF_1Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type ); virtual;
                          Procedure Convert_TIF_2Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type ); virtual;
                          Function  Map_TIF_Data( Data: Pointer; Block_Size,
                                                  Red, Blue, Green: LongInt ): Integer_Type; virtual;
                          Function  Map_TIF_Data_Palette( Data: Pointer; Block_Size: Word_Type ): Integer_Type; virtual;
                          Function  SetUp_Palette_Type0: Integer_Type; virtual;
                          Function  SetUp_Palette_Type1: Integer_Type; virtual;
                          Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                          Procedure Write_Pixel_Byte( X, Y: LongInt; Value: Byte ); virtual;
                          Procedure Write_Row_Byte( Var Bytes; Size, Row: Word ); virtual;
                        End;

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

(*************************************************

  Constructor:  My Decoder Type - Initialize.

    This method initializes the decoder structure.

*************************************************)

    Constructor My_Decoder_Type.Initialize;
      Const
        Title = 'My_Decoder_Type.Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        SetUp;
        Image := Nil;
        FillChar( Colors, SizeOf( Colors ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  My Decoder Type - Setup palette type 0.

    This method sets up the palette for an image that uses
    palette type 0.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function My_Decoder_Type.Setup_Palette_Type0: Integer_Type;
      Const
        Title = 'My_Decoder_Type.Setup_Palette_Type0';
      Var
        Delta,
        Color1,
        Counter,
        My_Result,
        Color_Value: LongInt;
        Color2: Image_Element absolute Color1;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Set up the colors }
        Case Information.Bits_Per_Sample of
          1:
            Begin
              Color1 := Map_Color( 255, 255, 255, 255 );
              Colors[ 0 ] := Color2;
              Color1 := Map_Color( 0, 0, 0, 255 );
              Colors[ 1 ] := Color2;
            End;
          2 .. 8:
            Begin
              Delta := 510 shr Information.Bits_Per_Sample;
              For Counter := 0 to Pred( 1 shl Information.Bits_Per_Sample ) do
                Begin
                  Color_Value := Delta * Counter;
                  Color1 := Map_Color( Color_Value, Color_Value, Color_Value, 255 );
                  Colors[ Counter ] := Color2;
                End
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Setup_Palette_Type0 := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  My Decoder Type - Setup palette type 1.

    This method sets up the palette for an image that uses
    palette type 1.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function My_Decoder_Type.Setup_Palette_Type1: Integer_Type;
      Const
        Title = 'My_Decoder_Type.Setup_Palette_Type1';
      Var
        Delta,
        Color1,
        Counter,
        My_Result,
        Color_Value: LongInt;
        Color2: Image_Element absolute Color1;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Set up the colors }
        Case Information.Bits_Per_Sample of
          1:
            Begin
              Color1 := Map_Color( 0, 0, 0, 255 );
              Colors[ 0 ] := Color2;
              Color1 := Map_Color( 255, 255, 255, 255 );
              Colors[ 1 ] := Color2;
            End;
          2 .. 8:
            Begin
              Delta := 510 shr Information.Bits_Per_Sample;
              For Counter := 0 to Pred( 1 shl Information.Bits_Per_Sample ) do
                Begin
                  Color_Value := Delta * Counter;
                  Color1 := Map_Color( Color_Value, Color_Value, Color_Value, 255 );
                  Colors[ Counter ] := Color2;
                End
            End;
          else
            My_Result := Unsupported_Format;
        End; {case}
       { Set the return code }
        Setup_Palette_Type1 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My Decoder Type - Map TIF data.

    This function attempts to map the TIF color
    table information.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function My_Decoder_Type.Map_TIF_Data( Data: Pointer; Block_Size, Red, Blue, Green: LongInt ): Integer_Type;
      Const
        Title = 'My_Decoder_Type.Map_TIF_Data';
      Var
        Remap: ^Remap8_Type absolute Data;
        Location: LongInt;

     (* This sub-function translates the color by size *)
      Function Translate_Color( Size: LongInt; Var My_Result: Byte ): Boolean;
        Var
          Stuff: Pointer;
        Begin
         { Set default return code }
          Translate_Color := True;
         { Extract color by size }
          Case Size of
            1 .. 8:
              Begin
                My_Result := Remap^[ Location ];
                Inc( Location, 1 );
              End;
            9 .. 16:
              Begin
                Stuff := Addr( Remap^[ Location ] );
                SwapWord( word( Stuff^ ), Switch );
                My_Result := Remap^[ Location ];
                Inc( Location, 2 );
              End;
            17 .. 32:
              Begin
                Stuff := Addr( Remap^[ Location ] );
                SwapLongWord( longint( Stuff^ ), Switch );
                My_Result := Remap^[ Location ];
                Inc( Location, 4 );
              End;
            else
              Translate_Color := False;
          End; {case}
        End;

      Var
       {$IfDef Delphi}
        My_Image: ^Image_Type;
       {$Else}
        My_Image: ^Image_Type absolute Image;
       {$EndIf}
        Where,
        Color1,
        My_Result,
        Image_Limit: LongInt;
        Color2: Image_Element absolute Color1;
        My_Red,
        My_Blue,
        My_Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variable }
        Location := 0;
       {$IfDef Delphi}
        My_Image := Image;
       {$EndIf}
       { Get image location }
        Where := My_Image^.Get_Offset( 1, Information.Last_Drawn_Row );
        If Where <> Biggest_Integer
          then
            My_Result := 0
          else
            My_Result := Out_Of_Range;
       { Calculate image limit }
        Image_Limit := My_Image^.X_Area * My_Image^.Y_Area;
       { Start the loop }
        While ( My_Result = 0 ) and ( Location < Block_Size ) and ( Where < Image_Limit ) do
          Begin
           { Do the red value }
            If not Translate_Color( Red, My_Red )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Red out of range:', Red );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
           { Do the green value }
            If not Translate_Color( Green, My_Green )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Green out of range:', Red );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
           { Do the blue value }
            If not Translate_Color( Blue, My_Blue )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Blue out of range:', Red );
                 {$EndIf}
                  My_Result := Unsupported_Format;
                End;
           { Convert the color and put in image }
            Color1 := Map_Color( My_Red, My_Blue, My_Green, 255 );
            My_Image^.Image_Area^[ Where ] := Color2;
           { Adjust for next location }
            Inc( Where );
          End;
       { Setup for next row }
        If ( My_Result = 0 ) and ( Information.Rows_Per_Strip < 10000000 )
          then
            Inc( Information.Last_Drawn_Row, Information.Rows_Per_Strip );
       { Set the return code }
        Map_TIF_Data := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My Decoder Type - Map TIF data palette.

    This function attempts to read in the TIF
    palette information.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function My_Decoder_Type.Map_TIF_Data_Palette( Data: Pointer; Block_Size: Word_Type ): Integer_Type;
      Var
        Remap8: ^Remap8_Type absolute Data;
       {$IfDef Delphi}
        My_Image: ^Image_Type;
       {$Else}
        My_Image: ^Image_Type absolute Image;
       {$EndIf}

     (* This sub-function handles 1 bit palettes *)
      Function Process_1_Bit_Per_Sample: LongInt;
        Const
          Title = 'My_Decoder_Type.Map_TIF_Data_Palette.Process_1_Bit_Per_Sample';
        Var
          Value,
          Where,
          Indexer,
          My_Result,
          Line_Limit,
          Line_Amount,
          Block_Limit: LongInt;
          Shifter: Word_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize variables }
          Indexer := 0;
          My_Result := 0;
          Line_Amount := 0;
         { Determine which row we're starting at }
          Where := My_Image^.Get_Offset( 1, Information.Last_Drawn_Row );
          If Where = Biggest_Integer
            then
              My_Result := Out_Of_Range;
         { Calculate the limits }
          Line_Limit := My_Image^.X_Area;
          Block_Limit := My_Image^.Y_Area * Line_Limit;
         { start the loop }
          While ( My_Result = 0 ) and ( Indexer < Block_Size ) do
            Begin
             { Get the byte }
              Value := Remap8^[ Indexer ];
             { Split the byte into bits }
              For Shifter := 7 downto 1 do
                If Line_Amount < Line_Limit
                  then
                    Begin
                      My_Image^.Image_Area^[ Where ] := Colors[ ( Value shr Shifter ) and $1 ];
                      Inc( Where );
                      Inc( Line_Amount );
                    End;
              If Line_Amount < Line_Limit
                then
                  Begin
                    My_Image^.Image_Area^[ Where ] := Colors[ Value and $1 ];
                    Inc( Where );
                    Inc( Line_Amount );
                  End;
             { Check the limits }
              If Where >= Block_Limit
                then
                  My_Result := Out_Of_Range;
             { Check for next line }
              If Line_Amount >= Line_Limit
                then
                  Line_Amount := 0;
             { Increment for next value }
              Inc( Indexer );
            End;
         { Update the row }
          Inc( Information.Last_Drawn_Row, Information.Rows_Per_Strip );
          If Where = Biggest_Integer
            then
              My_Result := Out_Of_Range
            else
              My_Result := 0;
         { Set the return code }
          Process_1_Bit_Per_Sample := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

     (* This sub-function handles 4 bit palettes *)
      Function Process_4_Bits_Per_Sample: LongInt;
        Const
          Title = 'My_Decoder_Type.Map_TIF_Data_Palette.Process_4_Bits_Per_Sample';
        Var
          Value,
          Where,
          Indexer,
          My_Result,
          Line_Limit,
          Line_Amount,
          Block_Limit: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize variables }
          Indexer := 0;
          My_Result := 0;
          Line_Amount := 0;
         { Determine which row we start at }
          Where := My_Image^.Get_Offset( 1, Information.Last_Drawn_Row );
          If Where = Biggest_Integer
            then
              My_Result := Out_Of_Range;
         { Use local variables for speed }
          Line_Limit := My_Image^.X_Area;
          Block_Limit := My_Image^.Y_Area * Line_Limit;
         { Start the loop }
          While ( My_Result = 0 ) and ( Indexer < Block_Size ) do
            Begin
             { Get the byte }
              Value := Remap8^[ Indexer ];
             { Shift the value into the image }
              If Line_Amount < Line_Limit
                then
                  Begin
                    My_Image^.Image_Area^[ Where ] := Colors[ ( Value shr 4 ) and $F ];
                    Inc( Where );
                    Inc( Line_Amount );
                  End;
              If Line_Amount < Line_Limit
                then
                  Begin
                    My_Image^.Image_Area^[ Where ] := Colors[ Value and $F ];
                    Inc( Where );
                    Inc( Line_Amount );
                  End;
             { Check the limits }
              If Where >= Block_Limit
                then
                  My_Result := Out_Of_Range;
              If Line_Amount >= Line_Limit
                then
                  Line_Amount := 0;
             { Get ready for the next byte }
              Inc( Indexer );
            End;
         { Update the row }
          Inc( Information.Last_Drawn_Row, Information.Rows_Per_Strip );
          If Where = Biggest_Integer
            then
              My_Result := Out_Of_Range
            else
              My_Result := 0;
         { Set the return code }
          Process_4_Bits_Per_Sample := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

     (* This sub-function handles 8 bit palettes *)
      Function Process_8_Bits_Per_Sample: LongInt;
        Const
          Title = 'My_Decoder_Type.Map_TIF_Data_Palette.Process_8_Bits_Per_Sample';
        Var
          Value,
          Where,
          Indexer,
          My_Result,
          Line_Limit,
          Line_Amount,
          Block_Limit: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize variables }
          Indexer := 0;
          My_Result := 0;
          Line_Amount := 0;
         { Get the beginning offset of the row }
          Where := My_Image^.Get_Offset( 1, Information.Last_Drawn_Row );
          If Where = Biggest_Integer
            then
              My_Result := Out_Of_Range;
         { Use local variables for faster access }
          Line_Limit := My_Image^.X_Area;
          Block_Limit := My_Image^.Y_Area * Line_Limit;
         { Start the loop }
          While ( My_Result = 0 ) and ( Indexer < Block_Size ) do
            Begin
             { Get the data value }
              Value := Remap8^[ Indexer ];
             { If location is on the line... }
              If Line_Amount < Line_Limit
                then
                  Begin
                   { convert the color value and put in image }
                    My_Image^.Image_Area^[ Where ] := Colors[ Value ];
                    Inc( Where );
                    Inc( Line_Amount );
                  End;
             { Make sure location is in the image }
              If Where >= Block_Limit
                then
                  My_Result := Out_Of_Range;
             { Restart the line if we hit the end }
              If Line_Amount >= Line_Limit
                then
                  Line_Amount := 0;
             { Set up for next value }
              Inc( Indexer );
            End;
         { Update the row }
          Inc( Information.Last_Drawn_Row, Information.Rows_Per_Strip );
          If Where = Biggest_Integer
            then
              My_Result := Out_Of_Range
            else
              My_Result := 0;
         { Set the return value }
          Process_8_Bits_Per_Sample := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'My_Decoder_Type.Map_TIF_Data_Palette';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        My_Image := Image;
       {$EndIf}
       { Initialize the varibles }
        My_Result := 0;
       { Adjust values }
        If Information.Rows_Per_Strip > Information.Image_Height
          then
            Information.Rows_Per_Strip := Information.Image_Height;
       { Process the line }
        Case Information.Bits_Per_Sample of
          1:
            My_Result := Process_1_Bit_Per_Sample;
          4:
            My_Result := Process_4_Bits_Per_Sample;
          8:
            My_Result := Process_8_Bits_Per_Sample;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' - Unsupported bits per sample is', Information.Bits_Per_Sample );
             {$EndIf}
              My_Result := Unsupported_Format;
            End;
        End; {case}
       { Set the return code }
        Map_TIF_Data_Palette := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  My Decoder type - Convert TIF 1 byte colormap.

    This proceedure converts the color array to the color-
    map.

***********************************************************)

    Procedure My_Decoder_Type.Convert_TIF_1Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type );
      Const
        Title = 'My_Decoder_Type.Convert_TIF_1Byte_ColorMap';
      Var
        Reds_Colors: ^Remap8_Type absolute Reds;
        Blues_Colors: ^Remap8_Type absolute Blues;
        Greens_Colors: ^Remap8_Type absolute Greens;
        Color1,
        Indexer: LongInt;
        Color2: Image_Element absolute Color1;
        My_Red,
        My_Blue,
        My_Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Reds <> Nil ) and ( Blues <> Nil ) and ( Greens <> Nil )
          then
            For Indexer := 0 to Pred( Size ) do
              Begin
               {$IfDef Old}
                My_Red := Reds_Colors^[ Indexer ];
                My_Blue := Blues_Colors^[ Indexer ];
                My_Green := Greens_Colors^[ Indexer ];
                Color1 := Map_Color( My_Red, My_Blue, My_Green, 255 );
               {$Else}
                Color1 := Map_Color( Reds_Colors^[ Indexer ],
                                     Blues_Colors^[ Indexer ],
                                     Greens_Colors^[ Indexer ], 255 );
               {$EndIf}
                Colors[ Indexer ] := Color2;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  My Decoder type - Convert TIF 2 byte color map.

    This procedure converts the two byte colormap (words)
    into the colormap.

***********************************************************)

    Procedure My_Decoder_Type.Convert_TIF_2Byte_ColorMap( Reds, Blues, Greens: Pointer; Size: Word_Type );
      Const
        Title = 'My_Decoder_Type.Convert_TIF_2Byte_ColorMap';
      Var
        Reds_Colors: ^Remap16_Type absolute Reds;
        Blues_Colors: ^Remap16_Type absolute Blues;
        Greens_Colors: ^Remap16_Type absolute Greens;
        Color1,
        Indexer: LongInt;
        Color2: Image_Element absolute Color1;
        My_Red,
        My_Blue,
        My_Green: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Reds <> Nil ) and ( Blues <> Nil ) and ( Greens <> Nil )
          then
            For Indexer := 0 to Pred( Size ) do
              Begin
                My_Red := Reds_Colors^[ Indexer ];
                My_Blue := Blues_Colors^[ Indexer ];
                My_Green := Greens_Colors^[ Indexer ];
                SwapWord( My_Red, Switch );
                SwapWord( My_Blue, Switch );
                SwapWord( My_Green, Switch );
                Color1 := Map_Color( Hi( My_Red ), Hi( My_Blue ), Hi( My_Green ), 255 );
                Colors[ Indexer ] := Color2;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My Decoder type - Write pixel.

    This procedure puts a pixel in the image at
    the specified coordinates.

*************************************************)

    Procedure My_Decoder_Type.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Const
        Title = 'My_Decoder_Type.Write_Pixel';
      Var
       {$IfDef Delphi}
        Use_Image: Image_Pointer_Type;
       {$Else}
        Use_Image: Image_Pointer_Type absolute Image;
       {$EndIf}
        My_Color: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
        My_Color := Map_Color( Red, Blue, Green, $FF );
       {$IfDef Old}
        Internal_Put_Pixel( Image, X, Y, My_Color );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, Image_Element( My_Color ) );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My Decoder type - Write pixel byte.

    This procedure maps a pixel cooresponding to
    the value in the palette into the image at
    the specified coordinates.

*************************************************)

    Procedure My_Decoder_Type.Write_Pixel_Byte( X, Y: LongInt; Value: Byte );
      Const
        Title = 'My_Decoder_Type.Write_Pixel_Byte';
      Var
       {$IfDef Delphi}
        My_Image: ^Image_Type;
       {$Else}
        My_Image: ^Image_Type absolute Image;
       {$EndIf}
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        My_Image := Image;
       {$EndIf}
       { Get image location }
        Where := My_Image^.Get_Offset( X, Y );
        If Where <> Biggest_Integer
          then
            My_Image^.Image_Area^[ Where ] := Colors[ Value ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My Decoder type - Write Row byte.

    This procedure writes a row of bytes to the
    image.

*************************************************)

    Procedure My_Decoder_Type.Write_Row_Byte( Var Bytes; Size, Row: Word );
      Const
        Title = 'My_Decoder_Type.Write_Row_Byte';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Add_Line_To_Image_Bytes( Bytes, Image, Row, Colors );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read TIF Image.

    As previously defined.

***************************************)

    Function Internal_Read_TIF_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Read_TIF_Image';
      Var
        Decoder: My_Decoder_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Internal_Read_TIF_Image := 0;
       { Initialize values }
        Decoder.Initialize;
       { Check for invalid image }
        If Image <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Internal_Read_TIF_Image := Invalid_Pointer;
              Exit;
            End;
       { Check for invalid thread }
        My_Result := Threads.Check_Thread( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Check_Thread error', My_Result );
             {$EndIf}
              Internal_Read_TIF_Image := My_Result;
              Exit;
            End;
       { Initialize progress }
        Progress := 0;
       { Read in the header }
        My_Result := Decoder.Read_Header( Infile );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Header error', My_Result );
             {$EndIf}
              Internal_Read_TIF_Image := My_Result;
              Exit;
            End;
       { Set the encoding flag }
        My_Result := Threads.Change_Thread_Encoding( Thread, TIF );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Change_Thread_Encoding error', My_Result );
             {$EndIf}
              Internal_Read_TIF_Image := My_Result;
              Exit;
            End;
       { Read the frame data }
        My_Result := Decoder.Read_IFD( Infile );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Decoder.Read_IFD error', My_Result );
             {$EndIf}
              Internal_Read_TIF_Image := My_Result;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' - Image information' );
        With Decoder.Information do
          Begin
            TWriteLnInt( Trace_File, Title + ' -   Image Width =', Image_Width );
            TWriteLnInt( Trace_File, Title + ' -   Image Height =', Image_Height );
            TWriteLnInt( Trace_File, Title + ' -   Bits per sample =', Bits_Per_Sample );
            TWriteLnInt( Trace_File, Title + ' -   Compression =', Compression );
            TWriteLnInt( Trace_File, Title + ' -   Orientation =', Orientation );
            TWriteLnInt( Trace_File, Title + ' -   Samples per pixel =', Samples_Per_Pixel );
            TWriteLnInt( Trace_File, Title + ' -   Palette type =', Palette_Type );
            TWriteLnInt( Trace_File, Title + ' -   Rows per strip =', Rows_Per_Strip );
            TWriteLnInt( Trace_File, Title + ' -   Planer configuration =', Planar_Configuration );
          End;
       {$EndIf}
       { Allocate image Buffer }
        If ( Decoder.Information.Image_Width > 0 ) and ( Decoder.Information.Image_Height > 0 )
          then
            Begin
              Image := Allocate_Biggest_Possible_Buffer( Decoder.Information.Image_Width, Decoder.Information.Image_Height );
              If Image = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + 'exiting, Buffer allocation error' );
                   {$EndIf}
                    Internal_Read_TIF_Image := Out_Of_Memory;
                    Exit;
                  End;
             { Set up the image }
              Decoder.Image := Image;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image dimension error' );
              With Decoder.Information do
                Begin
                  TWriteLnInt( Trace_File, Title + ' - Information.Image_Width = ', Image_Width );
                  TWriteLnInt( Trace_File, Title + ' - Information.Image_Height = ', Image_Height );
                End;
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Internal_Read_TIF_Image := Invalid_Format;
              Exit;
            End;
       { Clear the image }
        Image_Fill( Image, Clear );
       { Attempt the image decoding }
        If Valid_Image( Image )
          then
            My_Result := Decoder.Decode_TIF_Image( Infile, Progress );
       { Make any necessary alterations }
        Case Decoder.Information.Orientation of
          1: { Really, do nothing }
            Internal_Read_TIF_Image := My_Result;
          2: { Image is reversed }
            Image_Reverse( Image );
          3: { Image is reversed and flipped }
            Begin
              Image_Reverse( Image );
              Image_Flip( Image );
            End;
          4: { Image is flipped }
            Image_Flip( Image );
          5 .. 8:
            My_Result := Unsupported_Format;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' - Orientation ', Decoder.Information.Orientation );
             {$EndIf}
            End;
        End; {case}
       { Set the return code }
        Internal_Read_TIF_Image := My_Result;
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
    TSetup( Trace_File, 'PcRdTifT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdTifT initialized' );
   {$EndIf}
  End.



