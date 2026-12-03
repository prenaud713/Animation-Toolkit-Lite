(*****************************************************************************

  Picture Read PPM 8-bit
    Unit version 1.01

  This unit contains image reading and decoding procedures for PBM/PGM/PPM
    type image formats, both ASCII & Binary.

  Features:
    - Reads images in the PBM, PGM & PPM file formats.
    - Complete code recovers from most errors.
    - Automatically allocates the Image to accomidate as much as possible.
    - Code will return what ever portion of the image it could read, even
      after it fails.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - None yet.

  Versions
    1.00 - Original first working version.
    1.01 - Alterations for Delphi bug.

  Author:
    Paul Renaud - 2025, 2022.

  Dedication:
    In the memory of St. John.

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

Unit PcRdPpm8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlaying }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Internal read PPM Image.

    Currently unfinished.

***************************************)

    Function Internal_Read_PPM_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
      Images8,
      ImgBase8,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicPpmCr,
      PicRdCr8,
      PicRdCrC;

    Type
     { Defines the PPM decoder object }
      PPM_Decoder = Object( PPM_Decoder_Type )
                      Image: Pointer;
                      Constructor Start( Var My_Result: Integer_Type );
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

  Constructor:  PPM Decoder - Start.

    This method sets up the PPM decoder
    system and sets up the image that
    the result will be written to.

***************************************)

    Constructor PPM_Decoder.Start( Var My_Result: Integer_Type );
      Const
        Title = 'PPM_Decoder.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base structure }
        SetUp;
       { Initialize the internal variables }
        Image := Nil;
       { Set return value }
        My_Result := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  PPM Decoder - Finish.

    This method finishes up the PPM
    decoder system.

***************************************)

    Destructor PPM_Decoder.Finish;
      Const
        Title = 'PPM_Decoder.Finish';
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

  Function:  PPM Decoder - Allocate Image.

    This function attempts to allocate the memory
    for the actual image. It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function PPM_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Const
        Title = 'PPM_Decoder.Allocate_Image';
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

  Procedure:  PPM Decoder - Write Pixel.

    This procedure will be called for each pixel
    that will be written out.

*************************************************)

    Procedure PPM_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Const
        Title = 'PPM_Decoder.Write_Pixel';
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

  Function:  Internal read PPM Image.

    As previously defined.

***************************************)

    Function Internal_Read_PPM_Image( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_PPM_Image';
      Var
        My_Result: Integer_Type;
        Decoder: PPM_Decoder;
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
              Internal_Read_PPM_Image := Invalid_Pointer;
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
              Internal_Read_PPM_Image := My_Result;
              Exit;
            End;
       { Initialize progress }
        Progress := 0;
       { Set up the decoder }
        Decoder.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Decoder.Start error', My_Result );
             {$EndIf}
              Internal_Read_PPM_Image := My_Result;
              Exit;
            End;
       { Set default return code }
        Internal_Read_PPM_Image := 0;
       { Decode the image }
        My_Result := Decoder.Decode_Image( Infile, Progress );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Decoder.Decode_Image error', My_Result );
             {$EndIf}
              Internal_Read_PPM_Image := My_Result;
            End;
       { Return the image type }
        If Decoder.Encoding_Style in [ PBM, PGM, PPM ]
          then
            Begin
              My_Result := Threads.Change_Thread_Encoding( Thread, Decoder.Encoding_Style );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Threads.Change_Thread_Encoding error', My_Result );
                   {$EndIf}
                    Internal_Read_PPM_Image := My_Result;
                  End;
            End;
       { Return the image or thumbnail }
        If Decoder.Image <> Nil
          then
            Begin
             { Remove image from the structure }
              Image := Decoder.Image;
              Decoder.Image := Nil;
            End;
       { Finish up }
        Decoder.Finish;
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
    TSetup( Trace_File, 'PcRdPpm8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdPpm8 initialized' );
   {$EndIf}
  End.


