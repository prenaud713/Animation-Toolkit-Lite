(*****************************************************************************

  Picture Read Mac 8-bits
    Unit version 1.01

  This unit contains image reading and decoding procedures for the Mac image
    format.

  Features:
    - Reads images in the Mac file formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it fails.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Currently only supports 1 bit mac images.

  Versions
    1.00 - Original first working version.
    1.01 - Alteration for Delphi bug.

  Author:
    Paul Renaud - 2025, 2022.

  Dedication:
    In the memory of St. Stephen.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+
    Turbo Pascal versions 6+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, PC-DOS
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

Unit PcRdMac8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Internal read Mac Image.

    This function attempts to read in
    the image from the file.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Internal_Read_Mac_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
      Images8,
      ImgBase8,
      PicMacCr,
      PicRdCr8,
      PicRdCrC,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Prgrss;

    Type
     { Defines the Mac decoder object }
      My_Mac_Decoder = Object( Mac_Decoder )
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

  Constructor:  My Mac Decoder - Start.

    This method sets up the Mac decoder
    system and sets up the image that
    the result will be written to.

***************************************)

    Constructor My_Mac_Decoder.Start( Var Infile: File; Var My_Result: Integer_Type );
      Const
        Title = 'My_Mac_Decoder.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base structure }
        My_Result := SetUp( Infile );
       { Initialize the internal variables }
        Image := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  My Mac Decoder - Finish.

    This method finishes up the Mac
    decoder system.

***************************************)

    Destructor My_Mac_Decoder.Finish;
      Const
        Title = 'My_Mac_Decoder.Finish';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of the internal variables }
        If Image <> Nil
          then
            Image_Dispose( Image );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  My Mac Decoder - Allocate Image.

    This function attempts to allocate the memory
    for the actual image. It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function My_Mac_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Const
        Title = 'My_Mac_Decoder.Allocate_Image';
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

  Procedure:  My Mac Decoder - Write Pixel.

    This procedure will be called for each pixel
    that will be written out.  Pixels outside of
    the image must be ignored as the Mac image
    format will uses blocks containing samples
    that can exceed the actual image dimensions.

*************************************************)

    Procedure My_Mac_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Const
        Title = 'My_Mac_Decoder.Write_Pixel';
      Var
       {$IfDef Delphi}
        Use_Image: Image_Pointer_Type;
       {$Else}
        Use_Image: Image_Pointer_Type absolute Image;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Delphi}
        Use_Image := Image;
       {$EndIf}
       { Plot the pixel }
       {$IfDef Old}
        Internal_Put_Pixel( Image, X, Y, Map_Color( Red, Blue, Green ) );
       {$Else}
        Use_Image^.Internal_Plot_Pixel( X, Y, Map_Color( Red, Blue, Green ) );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  Internal read Mac Image.

    As previously defined.

***************************************)

    Function Internal_Read_Mac_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_Mac_Image';
      Var
        My_Result: Integer_Type;
        My_Mac: My_Mac_Decoder;
        Encoding_Style: Encoding_Type;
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
              Internal_Read_Mac_Image := Invalid_Pointer;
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
              Internal_Read_Mac_Image := My_Result;
              Exit;
            End;
       { Initialize progress }
        Progress := 0;
       { Set up the decoder }
        My_Mac.Start( Infile, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, My_Mac.Start error', My_Result );
             {$EndIf}
              Internal_Read_Mac_Image := My_Result;
              Exit;
            End;
       { Set default return code }
        Internal_Read_Mac_Image := 0;
       { Decode the image }
        My_Result := My_Mac.Decode_Mac_File( Progress );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': My_Mac.Decode_Mac_File error', My_Result );
             {$EndIf}
              Internal_Read_Mac_Image := My_Result;
            End;
       { Return the image type }
        If My_Mac.Valid_Image
          then
            Begin
             { Set the image type }
              Encoding_Style := Mac;
              My_Result := Threads.Change_Thread_Encoding( Thread, Encoding_Style );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Threads.Change_Thread_Encoding error', My_Result );
                   {$EndIf}
                    Internal_Read_Mac_Image := My_Result;
                  End;
            End;
       { Return the image or thumbnail }
        If My_Mac.Image <> Nil
          then
            Begin
             { Remove image from the structure }
              Image := My_Mac.Image;
              My_Mac.Image := Nil;
            End;
       { Finish up }
        My_Mac.Finish;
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
    TSetup( Trace_File, 'PcRdMac8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdMac8 initialized' );
   {$EndIf}
  End.


