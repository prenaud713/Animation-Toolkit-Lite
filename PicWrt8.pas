(*****************************************************************************

  Picture Write 8
    Unit version 2.10

  This unit contains various image writing and coding procedures for the
    Image unit.  It will allow you to write out images in certain file
    formats.

  Features:
    Currently supports CEL files.
    Currently supports BMP files.
         (OS/2 style for normal, Windows for compressed)
    Currently supports PCX files.
    Currently supports TGA files.
    Currently supports FLI files.

  Limitations:
    Although extensive error checking is performed, to ensure proper output,
    there is no guarentee that the output will work for all file viewers.

  Versions
    1.00 - Original unit.
    1.10 - Added support for Windos95.
    1.20 - Added support for Virtual Pascal compiler.
    1.30 - Altered code for VP delpho mode.
    1.40 - Updated code to support Free Pascal compiler.
    1.41 - Updated code to use Trace unit.
    1.50 - Updated code to use updated support units.
    1.60 - Updated code for Delphi and Windows64.
    2.00 - Updated routines to return codes and take progress variables.
    2.01 - Updated code for tracing.
    2.10 - Added compression option for bitmap type.

  Authors:
    Paul Renaud - 2018-2022, 1996-1997, 2001-2003, 2015-2016.

  Dedication:
    To my sister Bernadette.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Intel(32/64)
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

Unit PicWrt8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for Overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Write BMP image.

    This function attempts to write out
    in a BMP image into a file from the
    given Image.  The record size of the
    file is assumed to be one byte in
    length.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Write_BMP_Image( Var Outfile: File; Image: Pointer; Compress: Boolean; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Write CEL image.

    This function attempts to write out
    a CEL image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Write_CEL_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Write PCX image.

    This function attempts to write out
    a PCX image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Write_PCX_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Write TGA image.

    This function attempts to write out
    a TGA image to a file from the given
    Image.  The record size of the file
    is assumed to be one byte in length.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Write_TGA_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;

(***************************************

  Function:  Write FLI image.

    This function attempts to write out
    a FLI image from a file from the
    given Image.  The record size of the
    file is assumed to be one byte in
    length.  Data and Last_Data are
    required variable pointers,
    initilized to nil and will return
    data for the other calls.  Speed
    holds the speed for the image file.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Write_FLI_Image( Var Outfile: File; Image: Pointer; Var Data, Last_Data: Pointer; My_Speed: Word ): Integer_Type;

(***************************************

  Function:  Add FLI image.

    This function attempts to write out
    the changes to an FLI image to a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length. Image is
    expected to hold the very next FLI
    image that is to be written out.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Add_FLI_Image( Var Outfile: File; Image: Pointer; Var Data: Pointer ): Integer_Type;

(***************************************

  Function:  Finish FLI image.

    This function attempts to write out
    the end to the FLI image file.  The
    record size of the file is assumed
    to be one byte in length.  In
    addition, the file is closed.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Finish_FLI_Image( Var Outfile: File; Var Data, Last_Data: Pointer ): Integer_Type;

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
      PcRWBmp8,
      PcRWCel8,
      PcRWFli8,
      PcRWPcx8,
      PcRWTga8;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

   Const
    { Defines if use compression }
     Compression: Boolean = True;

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

    Function Write_BMP_Image( Var Outfile: File; Image: Pointer; Compress: Boolean; Var Progress: Word ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_BMP_Image starting' );
       {$EndIf}
       { Write the bitmap }
        If Compress
          then
            My_Result := Internal_Write_Windows_BMP_Image( OutFile, Image, Progress )
          else
            My_Result := Internal_Write_BMP_Image( Outfile, Image, Progress );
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

    Function Write_CEL_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_CEL_image starting' );
       {$EndIf}
       { Write the cel image }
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

    Function Write_PCX_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_PCX_Image starting' );
       {$EndIf}
       { Write the PCX image }
        My_Result := Internal_Write_PCX_Image( OutFile, Image, Progress );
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

    Function Write_TGA_Image( Var Outfile: File; Image: Pointer; Var Progress: Word ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_TGA_Image starting' );
       {$EndIf}
       { Write the TGA image }
        My_Result := Internal_Write_TGA_Image( Outfile, Image, Compression, Progress );
       { Set the return code }
        Write_TGA_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_TGA_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write FLI image.

    As previously defined.

***************************************)

    Function Write_FLI_Image( Var Outfile: File; Image: Pointer; Var Data, Last_Data: Pointer; My_Speed: Word ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_FLI_Image starting' );
       {$EndIf}
       { Write the initial FLi image }
        My_Result := Internal_Write_FLI_Image( OutFile, Image, Data, Last_Data, My_Speed );
       { Set the return code }
        Write_FLI_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_FLI_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add FLI image.

    As previously defined.

***************************************)

    Function Add_FLI_Image( Var Outfile: File; Image: Pointer; Var Data: Pointer ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_FLI_Image starting' );
       {$EndIf}
       { Add an FLI frame }
        My_Result := Internal_Add_FLI_Image( OutFile, Image, Data );
       { Set the return code }
        Add_FLI_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Add_FLI_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Finish FLI image.

    As previously defined.

***************************************)

    Function Finish_FLI_Image( Var Outfile: File; Var Data, Last_Data: Pointer ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Finish_FLI_Image starting' );
       {$EndIf}
       { Finish up the FLI animation }
        My_Result := Internal_Finish_FLI_Image( OutFile, Data, Last_Data );
       { Set the return code }
        Finish_FLI_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Finish_FLI_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PicWrt8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicWrt8 initialized' );
   {$EndIf}
  End.


