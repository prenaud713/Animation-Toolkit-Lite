(*****************************************************************************

  Picture Read TrueColor
    Unit version 3.00

  This unit contains various image reading and decoding procedures for the
    Image unit.  It will allow you to read in images in certain file formats.

  Features:
    - Reads images in ANM, BMP, CEL, DIB, FLC, FLI, GIF, IFF, IMG, JPEG,
      Mac, PCX, PIC, PNG, PSD, RAS, TGA & TIF formats.
    - Complete code recovers from almost every error circumstance.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Supported image types include...
        BMP1 (OS/2 bitmap) - working.
        BMP2 (Windows bitmap) - working.
        CEL - Working.
        IFF - Working. (animation unsupported)
        IMG - partially working - B/W & 4 color.
        JFIF - partially working - baseline only.
        JPEG - partially working - baseline only.
        MAC - partially working - B/W only.
        PBM - working.
        PCX - working
        PGM - working.
        Pic - not supported anymore.
        PNG - Working.
        PPM - working.
        PSD - partially working.
        RAS - partially working.
        SGI - partially working.
        TGA - working.
        TIF - partially working - Fax & CCITT unsupported.
      Supported animation types include...
        ANM - working.
        FLC - working.
        FLI - working.
        GIF - working.

  Limitations:
    - Some code may use a lot of stack space.
    - Some code may need a lot of heap space depending on the size of the
      image.
    - Some of the image formats are not finished.

  Versions
    1.00 - derived from PicRead.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Altered code to eliminate small several bugs.
    1.20 - Updated code to use Trace unit and other enhancements.
    1.30 - Updated code for Delphi and Windows64.
    2.00 - Updated code with new routines that return error codes.
    2.10 - Updated code to drop PIC support.
    2.20 - Minor updates to reduce code size.
    2.21 - Updated code for tracing.
    2.22 - Alterations to reduce code size.
    2.23 - Updated code for IFF, IMG & Mac format images.
    2.24 - Updated code for PBM, PGM & PPM format images.
    2.25 - Updated code for RAS, PSD & SGI format images.
    3.00 - Removed outdated routines.

  Authors:
    Paul Renaud - 2018-2022, 2015-2016, 2001-2003, 1996-1999.

  Dedication:
    To Saint Francis of Assisi.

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

Unit PicReadT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

(***************************************

  Function:  Image speed.

    This function returns the delay time
    between frames in an animation file.

***************************************)

    Function Image_Speed( Thread: Word ): LongInt;

(***************************************

  Function:  Thread Set Up.

    This function sets up the picture
    system and returns a thread handle
    for the picture reading system.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Thread_SetUp( Var Thread: Word ): LongInt;

(***************************************

  Function:  Thread Release.

    This function releases the resources
    for a particular thread.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Thread_Release( Thread: Word ): LongInt;

(***************************************

  Function:  GIF image Read.

    This function attempts to read in a
    GIF image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the upper
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  More indicates if there
    is another image in the file which
    may be read with the
    GIF_Image_Update routine. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function GIF_Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  GIF image update.

    This function attempts to update the
    GIF image from an animation GIF file
    and add it to the given Image.  The
    record size of the file is assumed
    to be one byte in length.  The size
    of the allocated space will be large
    enough to accomidate at least the
    upper portion of the image in the
    file.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function GIF_Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  BMP image Read.

    This function attempts to read in a
    BMP image from a file and put it in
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

    Function BMP_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  PCX image Read.

    This function attempts to read in a
    PCX image from a file and put it in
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

    Supports
      1, 2, 4, 8 bits per plain line and
        any number of planes, truncated
        to 8 bits of course.
      8 bits by 3 plains for 24 bit PCX
        files.
      improperly formated PCX files.

***************************************)

    Function PCX_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  TGA image Read.

    This function attempts to read in a
    TGA image from a file and put it in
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

      -  Currently it supports image
         format types 1, 2, 9  and 10.
      -  Does not yet support interlaced
         images.
      -  Not tested for all possible
         formats.

***************************************)

    Function TGA_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  TIF image Read.

    This function attempts to read in a
    TIF image from a file and put it in
     a new Image.  The record size of
    the file is assumed to be one byte
    in length, the size of the allocated
    space will be large enough to take
    at least the upport portion of the
    image.  Image must be initialized to
    nil or this function fails.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function TIF_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  FLI image Read.

    This function attempts to read in a
    FLI image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the upper
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function FLI_Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  FLI image Update.

    This function attempts to read in
    the changes to an FLI image from a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length.  Image is
    expected to hold the very last FLI
    image that was read in. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function FLI_Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  CEL image Read.

    This function attempts to read in a
    CEL image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function CEL_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  ANM image Read.

    This function attempts to read in a
    ANM image from a file and put it in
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

    Function ANM_Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  ANM image Update.

    This function attempts to read in
    the changes to an ANM image from a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length.  Image is
    expected to hold the very last ANM
    image that was read in.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function ANM_Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  PIC Image Read.

    Extinct file format, support has
    been dropped.

***************************************)

    Function PIC_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  JPEG Image Read.

    Currently unfinished.
    This function attempts to read in a
    JPEG image from a file and put it in
    a new Image.  The record size of
    the file is assumed to be one byte
    in length.  The size of the
    allocated space will be large enough
    to accomidate at least the lower
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function JPEG_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  PNG Image Read.

    This function attempts to read in a
    PNG image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the upper
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function PNG_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Image Read.

    This function attempts to determine
    the format and read in an unknown
    type of image from a file and put it
    in a new Image.  The record size of
    the file is assumed to be one byte
    in length.  The size of the
    allocated space will be large enough
    to accomidate at least the upper
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  If frames is returned
    with a non-zero value, the image is
    an animation file and the next frame
    can be read using the Image_Update
    routine.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer;
                         Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Image Update.

    This function attempts to read in
    the changes to an animation image
    from a file and add them to the
    image.  The record size of the file
    is assumed to be one byte in
    length.  Image is expected to hold
    the very last image that was read
    in. It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;


(***************************************

  Function:  IFF Image Read.

    This function attempts to read in a
    IFF image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough for at
    least the upper portion of the image
    in the file.  The value passed in
    Image must be initialized to nil or
    the function will fail.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function IFF_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Mac Image Read.

    This function attempts to read in a
    MAc image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough for at
    least the upper portion of the image
    in the file.  The value passed in
    Image must be initialized to nil or
    the function will fail.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Mac_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  Img/Gem Image Read.

    This function attempts to read in a
    Img/Gem image from a file and put it
    in a new Image.  The record size of
    the file is assumed to be one byte
    in length.  The size of the
    allocated space will be large enough
    for at least the upper portion of
    the image in the file.  The value
    passed in Image must be initialized
    to nil or the function will fail.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Img_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  PPM Image Read.

    This function attempts to read in a
    PBM, PGM or PPM image from a file
    and put it in a new Image.  The
    record size of the file is assumed
    to be one byte in length.  The size
    of the allocated space will be large
    enough for at least the upper
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or this function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function PPM_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  PSD Image Read.

    This function attempts to read in a
    PSD image from a file and put it in
    a new Image.  The record size of the
    file must be one byte in length.
    The size of the allocated space will
    be large enough for at least the
    upper portion of the image.  The
    value passed in Image must be
    initialized to nil or this function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function PSD_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  SGI Image Read.

    This function attempts to read in a
    SGI image from a file and put it in
    a new Image.  The record size of the
    file must be one byte in length.
    The size of the allocated space will
    be large enough for at least the
    upper portion of the image.  The
    value passed in Image must be
    initialized to nil or this function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function SGI_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

(***************************************

  Function:  RAS Image Read.

    This function attempts to read in a
    RAS image from a file and put it in
    a new Image.  The record size of the
    file must be one byte in length.
    The size of the allocated space will
    be large enough for at least the
    upper portion of the image.  The
    value passed in Image must be
    initialized to nil or this function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function RAS_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
      FileIO,
      ImgSprtT,
      PcRdAnmT,
      PcRWBmpT,
      PcRWCelT,
      PcRdFliT,
      PcRdGifT,
      PcRdIFFT,
      PcRdImgT,
      PcRdJpgT,
      PcRdMacT,
      PcRWPcxT,
      PcRdPpmT,
      PcRdPngT,
      PcRdPsdT,
      PcRdSgiT,
      PcRdRasT,
      PcRWTgaT,
      PcRdTifT,
      PicRdCrC,
     {$IfDef Trace}
      Time,
      Trace,
     {$EndIf}
      PicRdCrT;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image speed.

    As previously defined.

***************************************)

    Function Image_Speed( Thread: Word ): LongInt;
      Var
        Picture_Pointer: Picture_Pointer_Type;
        Speed_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Speed starting' );
       {$EndIf}
       { Initialize the speed }
        Speed_Result := 0;
       { Make sure the thread is valid }
        If Threads.Check_Thread( Thread ) = 0
          then
            Begin
             { Get the picture pointer }
              Picture_Pointer := Threads.Get_Picture_Pointer( Thread );
             { If the picture pointer is valid, get the image speed }
              If Picture_Pointer <> Nil
                then
                  Speed_Result := Picture_Pointer^.Image_Speed;
            End;
       { Set the return value }
        Image_Speed := Speed_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Speed finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  GIF Image Read.

    As previously defined.

***************************************)

    Function GIF_Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GIF_Image_Read starting' );
       {$EndIf}
       { Read the Gif image }
        My_Result := Internal_Read_GIF_Image( Infile, Image, Frames, Thread );
       { Set the return code }
        GIF_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'GIF_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  GIF image Update.

    As previously defined.

***************************************)

    Function GIF_Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GIF_Image_Update starting' );
       {$EndIf}
       { Update the Gif image }
        My_Result := Internal_Update_GIF_Image( Infile, Image, Frames, Thread );
       { Set the return code }
        GIF_Image_Update := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'GIF_Image_Update finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  BMP Image Read.

    As previously defined.

***************************************)

    Function BMP_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'BMP_Image_Read starting' );
       {$EndIf}
       { Read the Bmp image }
        My_Result := Internal_Read_BMP_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        BMP_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'BMP_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  PCX Image Read.

    As previously defined.

***************************************)

    Function PCX_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PCX_Image_Read starting' );
       {$EndIf}
       { Read the PCX image }
        My_Result := Internal_Read_PCX_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        PCX_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'PCX_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  TGA Image Read.

    As previously defined.

***************************************)

    Function TGA_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TGA_Image_Read starting' );
       {$EndIf}
       { Read the TGA image }
        My_Result := Internal_Read_TGA_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        TGA_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'TGA_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  FLI image Read.

    As previously defined.

***************************************)

    Function FLI_Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FLI_Image_Read starting' );
       {$EndIf}
       { Read the FLI image }
        My_Result := Internal_Read_FLI_Image( Infile, Image, Frames, Thread );
       { Set the return code }
        FLI_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'FLI_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  FLI image Update.

    As previously defined.

***************************************)

    Function FLI_Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FLI_Image_Update starting' );
       {$EndIf}
       { Update the FLi image }
        My_Result := Internal_Update_FLI_Image( Infile, Image, Frames, Thread );
       { Set the return code }
        FLI_Image_Update := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'FLI_Image_Update finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  CEL Image Read.

    As previously defined.

***************************************)

    Function CEL_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'CEL_Image_Read starting' );
       {$EndIf}
       { Read the Cel image }
        My_Result := Internal_Read_CEL_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        CEL_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'CEL_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANM image Read.

    As previously defined.

***************************************)

    Function ANM_Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANM_Image_Read starting' );
       {$EndIf}
       { Read the ANM image }
        My_Result := Internal_Read_ANM_Image( Infile, Image, Frames, Thread );
       { Set the return code }
        ANM_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'ANM_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANM image Update.

    As previously defined.

***************************************)

    Function ANM_Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANM_Image_Update starting' );
       {$EndIf}
       { Update the ANM image }
        My_Result := Internal_Update_ANM_Image( Infile, Image, Frames, Thread );
       { Set the return code }
        ANM_Image_Update := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'ANM_Image_Update finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  PIC Image Read.

    As previously defined.

***************************************)

    Function PIC_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PIC_Image_Read starting' );
       {$EndIf}
        PIC_Image_Read := Out_Of_Range;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PIC_Image_Read finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  TIF Image Read.

    As previously defined.

***************************************)

    Function TIF_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'TIF_Image_Read starting' );
       {$EndIf}
       { Read the TIF image }
        My_Result := Internal_Read_TIF_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        TIF_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'TIF_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  JPEG Image Read.

    As previously defined.

***************************************)

    Function JPEG_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'JPEG_Image_Read starting' );
       {$EndIf}
       { Read the Jpeg image }
        My_Result := Internal_Read_JPEG_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        JPEG_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'JPEG_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  PNG Image Read.

    Is previously defined.

***************************************)

    Function PNG_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PNG_Image_Read starting' );
       {$EndIf}
       { Read the Png image }
        My_Result := Internal_Read_PNG_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        PNG_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'PNG_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image Read.

    As previously defined.

***************************************)

    Function Image_Read( Var Infile: File; Var Image: Pointer; Var Frames: Integer;
                         Thread: Word; Var Progress: Word ): LongInt;
      Const
        Title = 'Image_Read';
      Var
       {$IfDef Trace}
        StartTime,
       {$EndIf}
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the frames }
        Frames := 0;
       { Check the thread }
        My_Result := Threads.Check_Thread( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TwriteLnInt( Trace_File, Title + ' exiting, Check_Thread error', My_Result );
             {$EndIf}
              Image_Read := My_Result;
              Exit;
            End;
       { Check the thread encoding }
        My_Result := Threads.Change_Thread_Encoding( Thread, Unknown );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TwriteLnInt( Trace_File, Title + ' exiting, Change_Thread_Encoding error', My_Result );
             {$EndIf}
              Image_Read := My_Result;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': - Attempting BMP image' );
        StartTime := Start_Timer;
       {$EndIf}
       { Try the first image type }
        My_Result := Internal_Read_BMP_Image( Infile, Image, Thread, Progress );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Internal_Read_BMP_Image result is', My_Result );
        TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
       {$EndIf}
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting GIF image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_GIF_Image( Infile, Image, Frames, Thread );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_GIF_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting PCX image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_PCX_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_PCX_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting FLI/FLC image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_FLI_Image( Infile, Image, Frames, Thread );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_FLI_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting TGA image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_TGA_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_TGA_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting CEL image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_CEL_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_CEL_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting ANM image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_ANM_Image( Infile, Image, Frames, Thread );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_ANM_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting JPEG image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_JPEG_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_JPEG_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting TIF image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_TIF_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_TIF_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting PNG image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_PNG_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_PNG_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting IFF image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_IFF_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_IFF_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting Mac image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_Mac_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_Mac_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting Img image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_Img_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_Img_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting PPM image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_PPM_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_PPM_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting PSD image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_PSD_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_PSD_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting SGI image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_SGI_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_SGI_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
        If ( Image = Nil ) and ( My_Result <> 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': - Attempting RAS image' );
              StartTime := Start_Timer;
             {$EndIf}
             { Reset the file for next try }
              My_Result := File_Reset( Infile, True );
              If My_Result = 0
                then
                  My_Result := Internal_Read_RAS_Image( Infile, Image, Thread, Progress );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Read_RAS_Image result is', My_Result );
              TWriteLnReal( Trace_File, Title + ': Time required is', End_Timer( StartTime ) );
             {$EndIf}
            End;
       { Set the return code }
        Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image Update.

    As previously defined.

***************************************)

    Function Image_Update( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Image_Update';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If not Valid_Image( Image )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Image_Update := Invalid_Pointer;
              Exit;
            End;
       { Check for valid thread }
        My_Result := Threads.Check_Thread( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Check_Thread error', My_Result );
             {$EndIf}
              Image_Update := My_Result;
              Exit;
            End;
       { Get the picture pointer }
        Picture_Pointer := Threads.Get_Picture_Pointer( Thread );
        If Picture_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Picture_Pointer is nil' );
             {$EndIf}
              Image_Update := Internal_Error;
              Exit;
            End;
       { Update the image }
        Case Picture_Pointer^.Image_Encoding_Style of
          FLI,
          FLC:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': starting Internal_Update_FLI_Image' );
             {$EndIf}
              My_Result := Internal_Update_FLI_Image( Infile, Image, Frames, Thread );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Update_FLI_Image result is', My_Result );
             {$EndIf}
            End;
          ANM:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': starting Internal_Update_ANM_Image' );
             {$EndIf}
              My_Result := Internal_Update_ANM_Image( Infile, Image, Frames, Thread );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Update_ANM_Image result is', My_Result );
             {$EndIf}
            End;
          GIF:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': starting Internal_Update_GIF_Image' );
             {$EndIf}
              My_Result := Internal_Update_GIF_Image( Infile, Image, Frames, Thread );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Update_GIF_Image result is', My_Result );
             {$EndIf}
            End;
          else
            Begin
              My_Result := Unsupported_Format;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Unsupported format!' );
             {$EndIf}
            End;
        End; {case}
       { Set the return code }
        Image_Update := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread set up.

    As previously defined.

***************************************)

    Function Thread_Setup( Var Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Thread_Setup starting' );
       {$EndIf}
       { Set up the thread }
        My_Result := Threads.Setup_Thread( Thread );
       { Set the return code }
        Thread_SetUp := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Thread_Setup finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread Release.

    As previously defined.

***************************************)

    Function Thread_Release( Thread: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Thread_Release starting' );
       {$EndIf}
       { Release the thread }
        My_Result := Threads.Release_Thread_Resources( Thread );
       { Set the return code }
        Thread_Release := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Thread_Release finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  IFF Image Read.

    Is previously defined.

***************************************)

    Function IFF_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'IFF_Image_Read starting' );
       {$EndIf}
       { Read the IFF image }
        My_Result := Internal_Read_IFF_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        IFF_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'IFF_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mac Image Read.

    Is previously defined.

***************************************)

    Function Mac_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Mac_Image_Read starting' );
       {$EndIf}
       { Read the Mac image }
        My_Result := Internal_Read_Mac_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        Mac_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Mac_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Img Image Read.

    Is previously defined.

***************************************)

    Function Img_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Img_Image_Read starting' );
       {$EndIf}
       { Read the Img image }
        My_Result := Internal_Read_Img_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        Img_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Img_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  PPM Image Read.

    Is previously defined.

***************************************)

    Function PPM_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PPM_Image_Read starting' );
       {$EndIf}
       { Read the PPM image }
        My_Result := Internal_Read_PPM_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        PPM_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'PPM_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  PSD Image Read.

    Is previously defined.

***************************************)

    Function PSD_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PSD_Image_Read starting' );
       {$EndIf}
       { Read the PSD image }
        My_Result := Internal_Read_PSD_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        PSD_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'PSD_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  SGI Image Read.

    Is previously defined.

***************************************)

    Function SGI_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'SGI_Image_Read starting' );
       {$EndIf}
       { Read the SGI image }
        My_Result := Internal_Read_SGI_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        SGI_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'SGI_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  RAS Image Read.

    Is previously defined.

***************************************)

    Function RAS_Image_Read( Var Infile: File; Var Image: Pointer; Thread: Word; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'RAS_Image_Read starting' );
       {$EndIf}
       { Read the RAS image }
        My_Result := Internal_Read_RAS_Image( Infile, Image, Thread, Progress );
       { Set the return code }
        RAS_Image_Read := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'RAS_Image_Read finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PicReadT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicReadT initialized' );
   {$EndIf}
  End.


