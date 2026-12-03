(*****************************************************************************

  Picture Write TrueColor.
    Unit version 1.01

  This unit contains various image writing and coding procedures for the
    Image unit.  It will allow you to write out images in certain file
    formats.

  Features:
    Currently this is a stub unit to be finished later.

  Limitations:
    Unfinished.

  Versions
    1.00 - Original unit.
    1.01 - Updated code for tracing.

  Authors:
    Paul Renaud - 2018-2022, 2015-2016

  Dedication:
    To my sister Bernadette.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32), Intel(32/64)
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

Unit PicWrtT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

(***************************************

  Function:  Write BMP image.

    This function attempts to write out
    in a BMP image into a file from the
    given Image.  The record size of the
    file is assumed to be one byte in
    length.  Progress is updated to
    reflect how much of the file is
    written and can be monitored while
    the function is working. This
    function returns zero if successful,
    otherwise an error code.

***************************************)

    Function Write_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;

(***************************************

  Function:  Write CEL image.

    This function attempts to write out
    a CEL image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    Progress is updated to reflect how
    much of the file is written and may
    be monitored while the funcion is
    working.  This function returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Write_CEL_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;

(***************************************

  Function:  Write PCX image.

    This function attempts to write out
    a PCX image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    Progress is updated to reflect how
    much of the file is written and may
    be monitored while the function is
    working.  This function returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Write_PCX_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;

(***************************************

  Function:  Write TGA image.

    This function attempts to write out
    a TGA image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    Progress is updated to reflect on
    how much of the file is written and
    can be monitored while the function
    is working.  This function returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Write_TGA_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PcRWBmpT,
      PcRWCelT,
      PcRWPcxT,
      PcRWTgaT;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { This switch allows alpha channel to be written to formats that support them }
      Include_Alpha_Channel: Boolean = True;

     { This switch allows the use of compression in formats that support it }
      Use_Compression: Boolean = True;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write BMP Image.

    As previously defined.

***************************************)

    Function Write_BMP_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_BMP_Image starting' );
       {$EndIf}
       { Write the Bmp image }
        My_Result := Internal_Write_BMP_Image( OutFile, Image, Progress );
       { Set the return code }
        Write_BMP_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_BMP_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write CEL Image.

    As previously defined.

***************************************)

    Function Write_CEL_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_CEL_image starting' );
       {$EndIf}
       { Write the Cel image }
        My_Result := Internal_Write_CEL_Image( OutFile, Image, Progress );
       { Set the return code }
        Write_CEL_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_CEL_image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write PCX Image.

    As previously defined.

***************************************)

    Function Write_PCX_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_PCX_Image starting' );
       {$EndIf}
       { Write the PCX image }
        My_Result := Internal_Write_PCx_Image( OutFile, Image, Include_Alpha_Channel, Progress );
       { Set the return code }
        Write_PCX_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_PCX_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write TGA Image.

    As previously defined.

***************************************)

    Function Write_TGA_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_TGA_Image starting' );
       {$EndIf}
       { Write the TGA image }
        My_Result := Internal_Write_TGA_Image( Outfile, Image, Include_Alpha_Channel, Use_Compression, Progress );
       { Set the return code }
        Write_TGA_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_TGA_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PicWrtT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicWrtT initialized' );
   {$EndIf}
  End.


