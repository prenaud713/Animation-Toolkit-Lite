(*****************************************************************************

  Picture Read Png 8
    Unit version 2.02

  This unit contains image reading and decoding procedures for the
    PNG Image type.

  Features:
    - Reads images in PNG format.
    - Attempts to minimize memory usage despite the hungry memory
      requirements of the PNG image format.

  Limitations:
    Uses a lot of heap space due to the nature of the PNG encoding scheme.
    Slow due to the complexity of the PNG format having several layers of
      compression going for it.
    Image in DOS is limited to 64k size.
    Code is very slow in DOS.

  Versions
    1.00 - Original version.
    1.01 - Updated code for tracking.
    1.02 - Updated code to eliminate bugs.
    2.00 - Overhauled to consolidate code.
    2.01 - Minor updates to decrease code size.
    2.02 - Fixed minor error.

  Author
    Paul Renaud - 2026, 2020-2023, 2018.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+
    Speed Pascal/2 versions 1.51+
    Turbo Pascal versions 6+

  Systems:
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

Unit PcRdPng8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Internal read Png Image.

    This function attempts to read in a
    PNG image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Internal_Read_PNG_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates alternate code for debugging }
    {$UnDef Debug}
    {$Define noDebug}

   { Generates alternative faster code for certain circumstances }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional debugging code }
    {$Define ErrorDialog}

   { Turn off optimization to bypass error C1555 under Delphi }
    {$IfDef Delphi}
     {$Optimization Off}
    {$EndIf}

    Uses
      ECodes,
      ErrorBse,
      FileIO,
      Generate,
      Images8,
      ImgBase8,
      MemLock,
      PicPngCr,
      Prgrss,
      PicRdCr8,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicRdCrC;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { This defines the alpha value at which below, the color will be considered completely transparent }
      Alpha_Clip = 30;

    Type
     { Defines the PNG color element - DO NOT CHANGE!}
      My_Color_Type = packed Record
                        Red,
                        Blue,
                        Green,
                        Alpha: Byte;
                      End;

     { Defines the PNG palette - DO NOT CHANGE!}
      My_Palette_Type = packed Array[ 0 .. 255 ] of My_Color_Type;

     { structure for passing data }
      Work_Type = Object( PNG_Decode_Type )
                    Palette: My_Palette_Type;
                    Background: Byte;
                    Constructor Start;
                    Function  Read_PNG_Image( Var Infile: File; Var Image: Pointer;
                                              Thread: Word; Var Progress: Word ): Integer_Type;
                   { These are overrides }
                    Function  Indexed_Read( Image: Pointer; Var Progress: Word ): Integer_Type; virtual;
                    Procedure TrueColor_Alpha_Line8( Var Data: Four_Byte_Color_Array; Image: Pointer ); virtual;
                    Procedure TrueColor_Alpha_Line16( Var Data: Four_Word_Color_Array; Image: Pointer ); virtual;
                    Procedure TrueColor_Line8( Var Data: Three_Byte_Color_Array; Image: Pointer ); virtual;
                    Procedure TrueColor_Line16( Var Data: Three_Word_Color_Array; Image: Pointer ); virtual;
                    Function  GrayScale_Line8( Var Data: Byte_Scale_Array; Bytes_Per_Row: Word;
                                               Image: Pointer ): Integer_Type; virtual;
                    Procedure GrayScale_Line16( Var Data: Word_Scale_Array; Image: Pointer ); virtual;
                    Procedure GrayScale_Alpha_Line8( Var Data: Two_Byte_Scale_Array; Image: Pointer ); virtual;
                    Procedure GrayScale_Alpha_Line16( Var Data: Two_Word_Scale_Array; Image: Pointer ); virtual;
                    Procedure Palette_Convert( Var PLTE_Palette: PLTE_Chunk_Type ); virtual;
                    Procedure Set_Alphas( Var Alphas: Transparency_Chunk_Type; Amount: Word ); virtual;
                    Function  Read_BKGD( Var Infile: File; Amount: LongInt ): Integer_Type; virtual;
                  End;

     { Defines a small array }
      Array5 = Array[ 1 .. 5 ] of Byte;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  My Map Color.

    This function returns the color
    value considering the alpha channel
    too.

***************************************)

    Function My_Map_Color( Red, Blue, Green, Alpha: Byte ): Byte;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
        If Alpha < Alpha_Clip
          then
            My_Map_Color := byte( Clear )
          else
            My_Map_Color := byte( Internal_Map_Color( Red, Blue, Green ) );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Adam7 plot.

    This procedure plots the pixel for
    the Adam7 interlace scheme so that
    if the image in not completed, a
    good aproximation of the full image
    is returned.

***************************************)

    Procedure Adam7_Plot( Image: Pointer; X, Y: LongInt; Color: Byte; Pass: Byte );
      Var
        Image_Remap: ^Image_Type absolute Image;

     (* This sub-procedure draws a block of the given dimensions *)
      Procedure Internal_Fill_Rectangle( X1, Y1, X2, Y2: LongInt );
        Var
          Row,
          Column: LongInt;
        Begin
          For Row := Y1 to Y2 do
            For Column := X1 to X2 do
             {$IfDef Old}
              Internal_Put_Pixel( Image, Column, Row, Color );
             {$Else}
              Image_Remap^.Internal_Plot_Pixel( Column, Row, Color );
             {$EndIf}
        End;

      Const
        AList: Array5 = ( 7, 3, 3, 1, 1 );
        BList: Array5 = ( 7, 7, 3, 3, 1 );
      Begin
       {$IfDef Debug}
        Internal_Put_Pixel( Image, X, Y, Color );
       {$Else}
        Case Pass of
          1 .. 5:
            Internal_Fill_Rectangle( X, Y, X + AList[ Pass ], Y + BList[ Pass ] );
          else
           {$IfDef Old}
            Internal_Put_Pixel( Image, X, Y, Color );
           {$Else}
            Image_Remap^.Internal_Plot_Pixel( X, Y, Color );
           {$EndIf}
        End; {case}
       {$EndIf} {Debug}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Word type - Start.

    This method sets up the object
    structure for work.

***************************************)

    Constructor Work_Type.Start;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Work_Type.Start starting' );
       {$EndIf}
        FillChar( Palette, SizeOf( Palette ), #0 );
        Use_Transparent := False;
        Palette_Size := 0;
        Background := 0;
        Row_Adjust := 0;
        Column_Adjust := 0;
        Number_Of_Rows := 0;
        Number_Of_Columns := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Work_Type.Start finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work type - TrueColor alpha line 8.

    This method outputs the four byte data
    array to the image.

************************************************)

    Procedure Work_Type.TrueColor_Alpha_Line8( Var Data: Four_Byte_Color_Array; Image: Pointer );
      Const
        Title = 'Work_Type.TrueColor_Alpha_Line8';
      Var
        Indexer: Word_Type;
        My_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Succ( Number_Of_Columns ) do
          Begin
           { Extract the color }
            With Data[ Indexer ] do
              My_Color := My_Map_Color( Red, Blue, Green, Alpha );
           { Put color in the image }
            Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
           { Set up for the next pixel }
            Inc( Where_Column, Column_Adjust );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work type - TrueColor alpha line 16.

    This method outputs the four word data
    array to the image.

************************************************)

    Procedure Work_Type.TrueColor_Alpha_Line16( Var Data: Four_Word_Color_Array; Image: Pointer );
      Const
        Title = 'Work_Type.TrueColor_Alpha_Line16';
      Var
        Indexer: Word_Type;
        My_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Succ( Number_Of_Columns ) do
          Begin
           { Extract the color }
            With Data[ Indexer ] do
              My_Color := My_Map_Color( Hi( Red ), Hi( Blue ), Hi( Green ), Hi( Alpha ) );
           { Put color in the image }
            Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
           { Set up for the next pixel }
            Inc( Where_Column, Column_Adjust );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work type - TrueColor line 8.

    This method outputs the three byte data array
    to the image.

************************************************)

    Procedure Work_Type.TrueColor_Line8( Var Data: Three_Byte_Color_Array; Image: Pointer );
      Const
        Title = 'Work_Type.TrueColor_Line8';
      Var
        Indexer: Word_Type;
        My_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Use_Transparent
          then
            Begin
              For Indexer := 1 to Succ( Number_Of_Columns ) do
                Begin
                 { Extract the color }
                  With Data[ Indexer ] do
                    My_Color := Internal_Map_Color( Red, Blue, Green );
                 { Put color in the image }
                  Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                 { Set up for the next pixel }
                  Inc( Where_Column, Column_Adjust );
                End;
            End
          else
            For Indexer := 1 to Succ( Number_Of_Columns ) do
              Begin
               { Extract the color }
                With Data[ Indexer ] do
                  If ( Red = Transparent.Red ) and ( Blue = Transparent.Blue ) and ( Green = Transparent.Green )
                    then
                      My_Color := Clear
                    else
                      My_Color := Internal_Map_Color( Red, Blue, Green );
               { Put color in the image }
                Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
               { Set up for the next pixel }
                Inc( Where_Column, Column_Adjust );
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work type - TrueColor line 16.

    This method outputs the three word data array
    to the image.

************************************************)

    Procedure Work_Type.TrueColor_Line16( Var Data: Three_Word_Color_Array; Image: Pointer );
      Const
        Title = 'Work_Type.TrueColor_Line16';
      Var
        Indexer: Word_Type;
        My_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Use_Transparent
          then
            Begin
             { Write the line of data to the image here }
              For Indexer := 1 to Succ( Number_Of_Columns ) do
                Begin
                 { Extract the color }
                  With Data[ Indexer ] do
                    If ( Red = Transparent.Red ) and ( Blue = Transparent.Blue ) and ( Green = Transparent.Green )
                      then
                        My_Color := Clear
                      else
                        My_Color := Internal_Map_Color( Hi( Red ), Hi( Blue ), Hi( Green ) );
                 { Put color in the image }
                  Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                 { Set up for the next pixel }
                  Inc( Where_Column, Column_Adjust );
                End;
            End
          else { Write the line of data to the image here }
            For Indexer := 1 to Succ( Number_Of_Columns ) do
              Begin
               { Extract the color }
                With Data[ Indexer ] do
                  My_Color := Internal_Map_Color( Hi( Red ), Hi( Blue ), Hi( Green ) );
               { Put color in the image }
                Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
               { Set up for the next pixel }
                Inc( Where_Column, Column_Adjust );
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Work type - gray scale line 8.

    This method outputs a single byte data array
    to the image.  It returns zero if successful,
    otherwise an error code.

************************************************)

    Function Work_Type.GrayScale_Line8( Var Data: Byte_Scale_Array; Bytes_Per_Row: Word; Image: Pointer ): Integer_Type;
      Const
        Title = 'Work_Type.GrayScale_Line8';

     (* This sub-procedure performs part of the processing *)
      Procedure PartA( Shift1, Count, Mask, Shift2: Byte );
        Var
          Indexer,
          Bits_Swing: Word_Type;
          My_Color,
          Bits_Look,
          Image_Element,
          Transparent_Check: Byte;
        Begin
          Transparent_Check := Byte( Transparent.Red shl Shift1 );
          For Indexer := 1 to Succ( Bytes_Per_Row ) do
            Begin
             { Get the line element }
              Image_Element := Data[ Indexer ];
              For Bits_Swing := 1 to Count do
                Begin
                  Bits_Look := Image_Element and Mask;
                  If Bits_Look = Transparent_Check
                    then
                      My_Color := Clear
                    else
                      My_Color := Internal_Map_Color( Bits_Look, Bits_Look, Bits_Look );
                 { Put color in the image }
                  Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                  Inc( Where_Column, Column_Adjust );
                 { Update for next round }
                  Image_Element := byte( Image_Element shl Shift2 );
                End;
            End;
        End;

     (* This sub-procedure puts the appropriate color in the image structure *)
      Procedure PartB( Image_Element, Transparent_Check: Byte );
        Var
          My_Color: Byte;
        Begin
         { Determine if we should use color or transparency }
          If Image_Element = Transparent_Check
            then
              My_Color := Clear
            else
              My_Color := Internal_Map_Color( Image_Element, Image_Element, Image_Element );
         { Put color in the image }
          Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
          Inc( Where_Column, Column_Adjust );
        End;

      Var
        Indexer,
        Bits_Swing: Word_Type;
        My_Color,
        Bits_Look,
        Image_Element,
        Transparent_Check: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        GrayScale_Line8 := 0;
        Case Info.Bit_Depth of
          1:
            Begin
              If Use_Transparent
                then
                  PartA( 7, 8, $80, 1 )
                else
                  For Indexer := 1 to Succ( Bytes_Per_Row ) do
                    Begin
                     { Get the line element }
                      Image_Element := Data[ Indexer ];
                      For Bits_Swing := 1 to 8 do
                        Begin
                          Bits_Look := Image_Element and $80;
                          If Bits_Look = $80
                            then
                              Bits_Look := $FF;
                          My_Color := Internal_Map_Color( Bits_Look, Bits_Look, Bits_Look );
                         { Put color in the image }
                          Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                          Inc( Where_Column, Column_Adjust );
                         { Update for next round }
                          Image_Element := byte( Image_Element shl 1 );
                        End;
                    End;
            End;
          2:
            Begin
              If Use_Transparent
                then
                  PartA( 6, 4, $C0, 2 )
                else
                  For Indexer := 1 to Succ( Bytes_Per_Row ) do
                    Begin
                     { Get the line element }
                      Image_Element := Data[ Indexer ];
                      For Bits_Swing := 1 to 4 do
                        Begin
                          Bits_Look := Image_Element and $C0;
                          My_Color := Internal_Map_Color( Bits_Look, Bits_Look, Bits_Look );
                         { Put color in the image }
                          Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                          Inc( Where_Column, Column_Adjust );
                         { Update for next round }
                          Image_Element := byte( Image_Element shl 2 );
                        End;
                    End;
            End;
          4:
            Begin
              If Use_Transparent
                then
                  Begin
                    Transparent_Check := Byte( Transparent.Red shl 4 );
                    For Indexer := 1 to Succ( Bytes_Per_Row ) do
                      Begin
                       { Get the first color from the line }
                        PartB( Data[ Indexer ] and $F0, Transparent_Check );
                       { Get the second color from the line }
                        PartB( ( Data[ Indexer ] shl 4 ) and $F0, Transparent_Check );
                      End;
                  End
                else
                  For Indexer := 1 to Succ( Bytes_Per_Row ) do
                    Begin
                     { Get the color from the line }
                      Image_Element := Data[ Indexer ] and $F0;
                      My_Color := Internal_Map_Color( Image_Element, Image_Element, Image_Element );
                     { Put color in the image }
                      Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                      Inc( Where_Column, Column_Adjust );
                     { Get the color from the line }
                      Image_Element := ( Data[ Indexer ] shl 4 ) and $F0;
                      My_Color := Internal_Map_Color( Image_Element, Image_Element, Image_Element );
                     { Put color in the image }
                      Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                      Inc( Where_Column, Column_Adjust );
                    End;
            End;
          8:
            Begin
              If Use_Transparent
                then
                  Begin
                    Transparent_Check := Transparent.Red;
                    For Indexer := 1 to Succ( Bytes_Per_Row ) do
                      Begin
                       { Get the color from the line }
                        Image_Element := Data[ Indexer ];
                        PartB( Image_Element, Transparent_Check );
                      End;
                  End
                else
                  For Indexer := 1 to Succ( Bytes_Per_Row ) do
                    Begin
                     { Get the color from the line }
                      Image_Element := Data[ Indexer ];
                      My_Color := Internal_Map_Color( Image_Element, Image_Element, Image_Element );
                     { Put color in the image }
                      Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                      Inc( Where_Column, Column_Adjust );
                    End;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting Invalid Bit_Depth' );
             {$EndIf}
              GrayScale_Line8 := Out_Of_Range;
            End;
        End; {case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work Type - Grayscale line 16.

    This method outpus a single word data array
    to the image.

************************************************)

    Procedure Work_Type.GrayScale_Line16( Var Data: Word_Scale_Array; Image: Pointer );
      Const
        Title = 'Work_Type.GrayScale_Line16';
      Var
        Indexer: Word_Type;
        Image_Element: Word;
        Hold,
        My_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Use_Transparent
          then
            Begin
              For Indexer := 1 to Succ( Number_Of_Columns ) do
                Begin
                  Image_Element := Data[ Indexer ];
                 { Extract the color }
                  If Image_Element = Transparent.Red
                    then
                      My_Color := Clear
                    else
                      Begin
                        Hold := Hi( Image_Element );
                        My_Color := Internal_Map_Color( Hold, Hold, Hold );
                      End;
                 { Put color in the image }
                  Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                 { Set up for the next pixel }
                  Inc( Where_Column, Column_Adjust );
                End;
            End
          else
            For Indexer := 1 to Succ( Number_Of_Columns ) do
              Begin
                Image_Element := Data[ Indexer ];
               { Extract the color }
                Hold := Hi( Image_Element );
                My_Color := Internal_Map_Color( Hold, Hold, Hold );
               { Put color in the image }
                Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
               { Set up for the next pixel }
                Inc( Where_Column, Column_Adjust );
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work type - Grayscale alpha line 8.

    This method outpus a two byte data array to
    the image.

************************************************)

    Procedure Work_Type.GrayScale_Alpha_Line8( Var Data: Two_Byte_Scale_Array; Image: Pointer );
      Const
        Title = 'Work_Type.GrayScale_Alpha_Line8';
      Var
        Indexer: Word_Type;
        My_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Succ( Number_Of_Columns ) do
          Begin
           { Extract the color }
            With Data[ Indexer ] do
              My_Color := My_Map_Color( Scale, Scale, Scale, Alpha );
           { Put color in the image }
            Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
           { Set up for the next pixel }
            Inc( Where_Column, Column_Adjust );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Work type - Grayscale alpha line 16.

    This method outpus a two word data array to
    the image.

************************************************)

    Procedure Work_Type.GrayScale_Alpha_Line16( Var Data: Two_Word_Scale_Array; Image: Pointer );
      Const
        Title = 'Work_Type.GrayScale_Alpha_Line16';
      Var
        Indexer: Word_Type;
        My_Color: Word;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Succ( Number_Of_Columns ) do
          Begin
           { Extract the color }
            With Data[ Indexer ] do
              Begin
                Hold := Hi( Scale );
                My_Color := My_Map_Color( Hold, Hold, Hold, Hi( Alpha ) );
              End;
           { Put color in the image }
            Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
           { Set up for the next pixel }
            Inc( Where_Column, Column_Adjust );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Work Type - Indexed read.

    This function attempts to read in an
    index image that relies on a color
    palette.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Work_Type.Indexed_Read( Image: Pointer; Var Progress: Word ): Integer_Type;

     (* This sub-function decodes the data into the image, both normal and interlaced *)
      Function TypeXi( Var Source: File ): Integer_Type;
        Var
          Hold_Current,
          Hold_Previous: ^Byte_Scale_Array;
          X,
          Y,
          Line_Length: LongInt;
          Bytes_Per_Row: Word;
         {$IfDef Faster}
          Temp_Palette: packed Array[ 0 .. 255 ] of Byte;
         {$EndIf}

       (* This sub-procedure handles 1 & 2 bit elements *)
        Procedure PartA( Count, Mask, Shift1, Shift2: Byte );
          Var
            Indexer,
            Bits_Swing: Word_Type;
            My_Color,
            Bits_Look,
            Image_Element: Byte;
          Begin
            For Indexer := 1 to Succ( Bytes_Per_Row ) do
              Begin
               { Get the line element }
                Image_Element := Hold_Current^[ Indexer ];
                For Bits_Swing := 1 to Count do
                  Begin
                   { Extract the index from the byte }
                    Bits_Look := ( Image_Element and Mask ) shr Shift1;
                   { Get the color from the palette }
                   {$IfDef Faster}
                    My_Color := Temp_Palette[ Bits_Look ];
                   {$Else}
                    With Data.Palette[ Bits_Look ] do
                      My_Color := My_Map_Color( Red, Blue, Green, Alpha );
                   {$EndIf}
                   { Put color in the image }
                    Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                    Inc( Where_Column, Column_Adjust );
                   { Prepare for the next loop }
                    Image_Element := byte( Image_Element shl Shift2 );
                  End;
              End;
          End;

       (* This sub-procedure handles 4 bit elements *)
        Procedure PartB;
          Var
            Indexer: Word_Type;
            My_Color,
            Image_Element: Byte;
          Begin
            For Indexer := 1 to Succ( Bytes_Per_Row ) do
              Begin
               { Get the index from the byte }
                Image_Element := ( Hold_Current^[ Indexer ] shr 4 ) and $F;
               { Get the color from the palette }
               {$IfDef Faster}
                My_Color := Temp_Palette[ Image_Element ];
               {$Else}
                With Data.Palette[ Image_Element ] do
                  My_Color := My_Map_Color( Red, Blue, Green, Alpha );
               {$EndIf}
               { Put color in the image }
                Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                Inc( Where_Column, Column_Adjust );
               { Get the index from the byte }
                Image_Element := Hold_Current^[ Indexer ] and $F;
               { Get the color from the palette }
               {$IfDef Faster}
                My_Color := Temp_Palette[ Image_Element ];
               {$Else}
                With Data.Palette[ Image_Element ] do
                  My_Color := My_Map_Color( Red, Blue, Green, Alpha );
               {$EndIf}
               { Put color in the image }
                Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
                Inc( Where_Column, Column_Adjust );
              End;
          End;

       (* This sub-procedure handles 8 bit elements *)
        Procedure PartC;
          Var
            Indexer: Word_Type;
            My_Color,
            Image_Element: Byte;
          Begin
            For Indexer := 1 to Succ( Bytes_Per_Row ) do
              Begin
               { Get the line element }
                Image_Element := Hold_Current^[ Indexer ];
               { Extract the color }
               {$IfDef Faster}
                My_Color := Temp_Palette[ Image_Element ];
               {$Else}
                With Data.Palette[ Image_Element ] do
                  My_Color := My_Map_Color( Red, Blue, Green, Alpha );
               {$EndIf}
               { Put color in the image }
                Adam7_Plot( Image, Where_Column, Where_Row, My_Color, Pass );
               { Set up for the next pixel }
                Inc( Where_Column, Column_Adjust );
              End;
          End;

       (* This sub-function tosses the memory back to the system to prevent memory leakage *)
        Procedure Toss;
          Const
            Title = 'Work_Type.Indexed_Read.TypeXi.Toss';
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
          Title = 'Work_Type.Indexed_Read.TypeXi';
        Var
          My_Result: Integer_Type;
          Indexer: Word_Type;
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
         {$IfDef Faster}
         { Fill the temp palette }
          For Indexer := 0 to 255 do
            With Palette[ Indexer ] do
              Temp_Palette[ Indexer ] := My_Map_Color( Red, Blue, Green, Alpha );
         {$EndIf}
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
                    Case Info.Bit_Depth of
                      1:
                        PartA( 8, $80, 7, 1 );
                      2:
                        PartA( 4, $C0, 6, 2 );
                      4:
                        PartB;
                      8:
                        PartC;
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Bit_Depth error' );
                         {$EndIf}
                          TypeXi := Out_Of_Range;
                          Toss;
                          Exit;
                        End;
                    End; {case}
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
              Out_Early := ( Pass > 6 ) and ( Y > Image_Get_Height( Image ) );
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
        Title = 'Work_Type.Indexed_Read';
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
            Indexed_Read := TypeXi( Destination_File );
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
              Error_Dialog( 'PcRdPng8.' + Title + ': File_Close error', My_Result );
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
              Error_Dialog( 'PcRdPng8.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              Indexed_Read := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
       End;

(************************************************

  Function:  Work type - Palette convert.

    this method converts the palette from the PNG
    type palette to the local unit type.

************************************************)

    Procedure Work_Type.Palette_Convert( Var PLTE_Palette: PLTE_Chunk_Type );
      Const
        Title = 'Work_Type.Palette_Convert';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Convert from PLTE data to my data type }
        For Indexer := 0 to Palette_Size do
          With PLTE_Palette[ Indexer ] do
            Begin
              Palette[ Indexer ].Red := Red;
              Palette[ Indexer ].Blue := Blue;
              Palette[ Indexer ].Green := Green;
              Palette[ Indexer ].Alpha := $FF;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Work type - Set Alphas.

    this method converts the palette
    from the PNG type palette to the
    local unit type.

***************************************)

    Procedure Work_Type.Set_Alphas( Var Alphas: Transparency_Chunk_Type; Amount: Word );
      Const
        Title = 'Work_Type.Set_Alphas';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Go through the whole array and set the new alphas }
        For Indexer := 0 to Pred( Amount ) do
          Palette[ Indexer ].Alpha := Alphas[ Indexer ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Work Type - Read BKGD.

    This function reads in the BKGD
    chunk which is the PNG chunk that
    holds the background color. It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Work_Type.Read_BKGD( Var Infile: File; Amount: LongInt ): Integer_Type;
      Const
        Title = 'Work_Type.Read_BKGD';
      Var
        My_Result: Integer_Type;
        Data1: Word;
        Data2: Three_Word_Color;
        Data3: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_BKGD := 0;
       { Initialize the background }
        Background := 0;
        Case Info.Color_Type of
          0, 4:
            Begin
              If Amount <> SizeOf( Data1 )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Size error' );
                   {$EndIf}
                    Read_BKGD := Invalid_Structure;
                    Exit;
                  End;
              My_Result := File_Read( Infile, Data1, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(1) error', My_Result );
                   {$EndIf}
                    Read_BKGD := My_Result;
                    Exit;
                  End;
             {$IfDef Little_Endian}
              SwapWord( Data1, True );
             {$EndIf}
              Background := Map_Color( Data1, Data1, Data1 );
            End;
          2, 6:
            Begin
              If Amount <> SizeOf( Data2 )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Size error' );
                   {$EndIf}
                    Read_BKGD := Invalid_Structure;
                    Exit;
                  End;
              My_Result := File_Read( Infile, Data2, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
                   {$EndIf}
                    Read_BKGD := My_Result;
                    Exit;
                  End;
              With Data2 do
                Begin
                 {$IfDef Little_Endian}
                  SwapWord( Red, True );
                  SwapWord( Blue, True );
                  SwapWord( Green, True );
                 {$EndIF}
                  Background := Map_Color( Red, Blue, Green );
                End;
            End;
          3:
            Begin
              If Amount <> SizeOf( Data3 )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Size error' );
                   {$EndIf}
                    Read_BKGD := Invalid_Structure;
                    Exit;
                  End;
              My_Result := File_Read( Infile, Data3, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read(3) error', My_Result );
                   {$EndIf}
                    Read_BKGD := My_Result;
                    Exit;
                  End;
              If Data3 <= Palette_Size
                then
                  With Palette[ Data3 ] do
                    Background := Map_Color( Red, Blue, Green );
            End;
        End; {case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Work Type - Read PNG Image.

    This function does the bulk of the
    PNG image decoding. The infile must
    be opened before it' s handed to
    this function.  This function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Work_Type.Read_PNG_Image( Var Infile: File; Var Image: Pointer;
                                       Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Work_Type.Read_PNG_Image';
      Var
        Chunk_Ending: Chunk_Ender;
        My_Result: Integer_Type;
        PNG_Heading: PNG_Header;
        Chunk_Heading: Chunk_Header;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        FillChar( PNG_Heading, SizeOf( PNG_Header ), #0 );
        Done := False;
       { Read header }
        My_Result := File_Read( Infile, PNG_Heading, SizeOf( PNG_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read(1) error', My_Result );
             {$EndIf}
              Read_PNG_Image := My_Result;
              Exit;
            End;
       { Check header }
        If ( PNG_Heading[ 1 ] <> Default_Header[ 1 ] ) or ( PNG_Heading[ 2 ] <> Default_Header[ 2 ] ) or
           ( PNG_Heading[ 3 ] <> Default_Header[ 3 ] ) or ( PNG_Heading[ 4 ] <> Default_Header[ 4 ] ) or
           ( PNG_Heading[ 5 ] <> Default_Header[ 5 ] ) or ( PNG_Heading[ 6 ] <> Default_Header[ 6 ] ) or
           ( PNG_Heading[ 7 ] <> Default_Header[ 7 ] ) or ( PNG_Heading[ 8 ] <> Default_Header[ 8 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not a PNG file' );
             {$EndIf}
              Read_PNG_Image := Invalid_Format;
              Exit;
            End;
       { Set default result }
        Read_PNG_Image := 0;
        Update_Progress( Progress, 1 );
       { Set the image type }
       {$IfDef SpeedPascal}
        My_Result := Threads.Change_Thread_Encoding( Thread, PNG );
       {$Else}
        My_Result := Threads.Change_Thread_Encoding( Thread, PicRdCrC.PNG );
       {$EndIf} {SP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Change_Thread_Encoding error', My_Result );
             {$EndIf}
              Read_PNG_Image := My_Result;
              Exit;
            End;
       { Start the chunk reading loop }
        Repeat
          My_Result := File_Read( Infile, Chunk_Heading, SizeOf( Chunk_Header ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read(2) error', My_Result );
               {$EndIf}
                Read_PNG_Image := My_Result;
                Exit;
              End;
         {$IfDef Little_Endian}
          SwapLongWord( Chunk_Heading.Length, True );
         {$EndIf}
          If Chunk_Heading.Chunk_Type = IHDR { Image information }
            then
              Begin
                My_Result := Read_IHDR( Infile, Chunk_Heading.Length, Info );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Read_IHDR error', My_Result );
                     {$EndIf}
                      Read_PNG_Image := My_Result;
                      Exit;
                    End;
               { Verify that this chunk wasn't previously encounterd }
                If Image <> Nil
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, TWO IHDR chunks!' );
                     {$EndIf}
                      Read_PNG_Image := Invalid_Format;
                      Exit;
                    End;
               { Exit if these values are out of limits }
                Case
                  Info.Color_Type of
                    GrayScale_Type:
                      Begin
                        If not ( Info.Bit_Depth in [ 1, 2, 4, 8, 16 ] )
                          then
                            My_Result := Invalid_Format;
                      End;
                    TrueColor_Type,
                    GrayScale_Alpha_Type,
                    TrueColor_Alpha_Type:
                      Begin
                        If not ( Info.Bit_Depth in [ 8, 16 ] )
                          then
                            My_Result := Invalid_Format;
                      End;
                    Indexed_Type:
                      Begin
                        If not ( Info.Bit_Depth in [ 1, 2, 4, 8 ] )
                          then
                            My_Result := Invalid_Format;
                      End;
                    else
                      My_Result := Invalid_Format;
                End; {case}
                If ( My_Result <> 0 ) or ( Info.Compression_Method <> 0 )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, IHRD chunk has invalid Color_Type/Bit_Depth!' );
                     {$EndIf}
                      Read_PNG_Image := Invalid_Format;
                      Exit;
                    End;
                If ( Info.Width > $FFFF ) or ( Info.Height > $FFFF  )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Image too big for my code!' );
                     {$EndIf}
                      Read_PNG_Image := Out_Of_Range;
                      Exit;
                    End;
                Image := Allocate_Biggest_Possible_Buffer( Info.Width, Info.Height );
                If Image = Nil
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Buffer allocation error!' );
                     {$EndIf}
                      Read_PNG_Image := Out_Of_Memory;
                      Exit;
                    End;
                Image_Height := Image_Get_Height( Image );
                Update_Progress( Progress, 1 );
              End
          else If Chunk_Heading.Chunk_Type = PLTE
            then { Palette information }
              Begin
                My_Result := Read_PLTE( Infile, Chunk_Heading.Length );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Read_PLTE error', My_Result );
                     {$EndIf}
                      Read_PNG_Image := My_Result;
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PcRdPng8.' + Title + ': Read_PLTE error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
                Update_Progress( Progress, 1 );
              End
          else If Chunk_Heading.Chunk_Type = IDAT
            then { Image Data }
              Begin
                If Image = Nil
                  then
                    Begin
                     { We're missing something, so it's an invalid structure }
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Invalid structure' );
                     {$EndIF}
                      Read_PNG_Image := Invalid_Format;
                      Exit;
                    End;
               { Read in the IDAT chunk }
                My_Result := Read_IDAT( Infile, Chunk_Heading.Length, Progress );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Read_IDAT error', My_Result );
                     {$EndIf}
                      Read_PNG_Image := My_Result;
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PcRdPng8.' + Title + ': Read_IDAT error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
              End
          else If Chunk_Heading.Chunk_Type = bKGD
            then { Background color }
              Begin
                My_Result := Read_BKGD( Infile, Chunk_Heading.Length );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Read_BKGD error', My_Result );
                     {$EndIf}
                      Read_PNG_Image := My_Result;
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PcRdPng8.' + Title + ': Read_BKGD error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
                Image_Fill( Image, Background );
                Update_Progress( Progress, 1 );
              End
          else If Chunk_Heading.Chunk_Type = tRNS
            then { Transparency information }
              Begin
                My_Result := Read_TRNS( Infile, Chunk_Heading.Length );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Read_TRNS error', My_Result );
                     {$EndIf}
                      Read_PNG_Image := My_Result;
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PcRdPng8.' + Title + ': Read_TRNS error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
                Update_Progress( Progress, 1 );
              End
          else If Chunk_Heading.Chunk_Type = IEND
            then { End of file }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': EndOfFile chunk' );
               {$EndIf}
               { Most likely nothing to read, but attempt anyway }
                My_Result := Read_Unknown( Infile, Chunk_Heading.Length );
               { Now we are going to attempt to decode the data }
               { First close the compressed data file }
                My_Result := File_Close( Compressed );
               { Check for error }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
                     {$EndIf}
                      Read_PNG_Image := My_Result;
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PcRdPng8.' + Title + ': File_Close error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Next we'll leave it up to the other routines to decode the image }
                Case Info.Color_Type of
                  GrayScale_Type:
                    My_Result := GrayScale_Read( Image, Progress );
                  TrueColor_Type:
                    My_Result := TrueColor_Read( Image, Progress );
                  Indexed_Type:
                    My_Result := Indexed_Read( Image, Progress );
                  GrayScale_Alpha_Type:
                    My_Result := GrayScale_Alpha_Read( Image, Progress );
                  TrueColor_Alpha_Type:
                    My_Result := TrueColor_Alpha_Read( Image, Progress );
                  else
                    My_Result := Out_Of_Range;
                End; {case}
               { Signal the loop to exit }
                Done := True;
              End
          else
            Begin { Other chunk type }
              My_Result := Read_Unknown( Infile, Chunk_Heading.Length );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Read_Unknown error', My_Result );
                   {$EndIf}
                    Read_PNG_Image := My_Result;
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PcRdPng8.' + Title + ': Read_Unknown error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Update_Progress( Progress, 1 );
            End;
         { Read CRC data at end of chunk }
          My_Result := File_Read( Infile, Chunk_Ending, SizeOf( Chunk_Ending ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': File_Read(3) error', My_Result );
               {$EndIf}
                Read_PNG_Image := My_Result;
              End;
        Until ( My_Result <> 0 ) or Done;
       {$I+} { Reenable I/O checking }
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read PNG image.

    As previously defined.

***************************************)

    Function Internal_Read_PNG_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_PNG_Image';
      Var
        My_Data: ^Work_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Image = Nil
          then
            My_Result := Threads.Check_Thread( Thread )
          else
            My_Result := Invalid_Pointer;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
              Internal_Read_PNG_Image := My_Result;
              Exit;
            End;
       { Allocate the working area off the heap }
        My_Data := Nil;
        Memory_Lock;
        New( My_Data );
        Memory_Unlock;
        If My_Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIF}
              Internal_Read_PNG_Image := Memory_Allocation_Error;
              Exit;
            End;
       { Set default return type }
        Internal_Read_PNG_Image := 0;
       { Initialize variables }
        Progress := 0;
        My_Data^.Start;
       { Set up a temporary file to store all the compressed image information }
        Assign( My_Data^.Compressed, Generate_Unique_FileName_And_Reserve );
        My_Result := File_Rewrite( My_Data^.Compressed );
       { Check for errors }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Rewrite error', My_Result );
             {$EndIf}
              Internal_Read_PNG_Image := My_Result;
              Exit;
            End;
       { Goto the main function to perform the image building }
        My_Result := My_Data^.Read_PNG_Image( Infile, Image, Thread, Progress );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' returned:', My_Result );
             {$EndIf}
              Internal_Read_PNG_Image := My_Result;
            End;
       { Just in case the file was left open...}
        My_Result := File_Close( My_Data^.Compressed );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File was already closed', My_Result );
             {$EndIf}
            End;
       { Finally we dispose of the compressed data file }
        My_Result := File_Erase( My_Data^.Compressed );
       { Check for error }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Erase error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdPng8.' + Title + ': File_Erase error', My_Result );
             {$EndIf}
              Internal_Read_PNG_Image := My_Result;
            End;
       { Dispose of the allocated memory }
        Memory_Lock;
        Dispose( My_Data );
        Memory_Unlock;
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
    TSetup( Trace_File, 'PcRdPng8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdPng8 initialized' );
   {$EndIf}
  End.


