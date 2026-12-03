(*****************************************************************************

  Picture Read JPEG TrueColor
    Unit version 1.03

  This unit contains image reading and decoding procedures for the JPEG image
    format.

  Features:
    - Reads images in the JPEG file formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read,
       even when it fails.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - Original first working version.
    1.01 - Updated code for tracing.
    1.02 - Fixed minor bug.
    1.03 - Alteration for Delphi bug.

  Author:
    Paul Renaud - 2025, 2015-2022, 1996-1999, 2001-2003.

  Dedication:
    To my father Ray.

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

Unit PcRdJpgT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

(***************************************

  Function:  Internal read JPEG Image.

    Currently unfinished.
    This function attempts to read in a
    JPEG image from a file and put it in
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

    Function Internal_Read_JPEG_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ColorBse,
      ECodes,
      ImagesT,
      ImgBaseT,
      ImgCoreT,
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss,
      PicJpgCr,
      PicRdCrT,
      PicRdCrC;

    Type
     { Defines the jpeg decoder object }
      My_JPEG_Decoder = Object( JPEG_Decoder )
                          Image: Pointer;
                          Constructor Start( Var Infile: File; Var My_Result: Integer_Type );
                          Destructor Finish;
                          Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                          Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                        End;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  My JPEG Decoder - Start.

    This method sets up the JPEG decoder
    system and sets up the image that
    the result will be written to.

***************************************)

    Constructor My_JPEG_Decoder.Start( Var Infile: File; Var My_Result: Integer_Type );
      Const
        Title = 'My_JPEG_Decoder.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the structure }
        JPEG_Decoder.Start( Infile, My_Result );
       { Initialize the internal variables }
        Image := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  My JPEG Decoder - Finish.

    This method finishes up the JPEG
    decoder system.

***************************************)

    Destructor My_JPEG_Decoder.Finish;
      Const
        Title = 'My_JPEG_Decoder.Finish';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish the structure }
        JPEG_Decoder.Finish;
       { Dispose of the internal variables }
        If Image <> Nil
          then
            Image_Dispose( Image );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  My JPEG Decoder - Allocate Image.

    This function attempts to allocate the memory
    for the actual image. It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function My_JPEG_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Const
        Title = 'My_JPEG_Decoder.Allocate_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Image := Allocate_Biggest_Possible_Buffer( Width, Height );
        If Image = Nil
          then
            My_Result := Out_Of_Memory
          else
            My_Result := 0;
       { Set return code }
        Allocate_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  My JPEG Decoder - Write Pixel.

    This procedure is called for each pixel that
    will be written out.  Pixels outside of the
    image must be ignored as the JPEG image format
    will uses blocks containing samples that may
    exceed the actual image dimensions.

*************************************************)

    Procedure My_JPEG_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Const
        Title = 'My_JPEG_Decoder.Write_Pixel';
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
       { Plot the pixel }
        My_Color := Map_Color( Red, Blue, Green, Alpha );
       {$IfDef Old}
        Internal_Put_Pixel( Image, X, Y, My_Color );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, Image_Element( My_Color ) );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  Internal read JPEG Image.

    As previously defined.

***************************************)

    Function Internal_Read_JPEG_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Internal_Read_JPEG_Image';
      Var
        My_Result: LongInt;
        My_JPEG: My_JPEG_Decoder;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for invalid image }
        If Image <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Internal_Read_JPEG_Image := Invalid_Pointer;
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
              Internal_Read_JPEG_Image := My_Result;
              Exit;
            End;
       { Initialize progress }
        Progress := 0;
       { Set up the decoder }
        My_JPEG.Start( Infile, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, My_JPEG.Start error', My_Result );
             {$EndIf}
              Internal_Read_JPEG_Image := My_Result;
              Exit;
            End;
       { Set default return code }
        Internal_Read_JPEG_Image := 0;
       { Decode the image }
        My_Result := My_JPEG.Decode_JPEG_File( Progress );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, My_JPEG.Decode_JPEG_File error', My_Result );
             {$EndIf}
              Internal_Read_JPEG_Image := My_Result;
            End;
       { Return the image type }
        If My_JPEG.Encoding_Style in [ JPEG, JFIF ]
          then
            Begin
             { Return the image or thumbnail }
              If My_JPEG.Image <> Nil
                then
                  Begin
                    Image := My_JPEG.Image;
                    My_JPEG.Image := Nil;
                  End;
              My_Result := Threads.Change_Thread_Encoding( Thread, My_JPEG.Encoding_Style );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Change_Thread_Encoding error', My_Result );
                   {$EndIf}
                    Internal_Read_JPEG_Image := My_Result;
                  End;
             {$IfDef Trace}
              TWriteLnReal( Trace_File, Title + 'Time required to complete phase one is', My_JPEG.Phase1 );
              TWriteLnReal( Trace_File, Title + 'Time required to complete phase two is', My_JPEG.Phase2 );
              TWriteLnReal( Trace_File, Title + 'Time required to complete phase three is', My_JPEG.Phase3 );
             {$EndIf}
            End;
       { Finish up }
        My_JPEG.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRdJpgT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdJpgT initialized' );
   {$EndIf}
  End.


