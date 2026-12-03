(*****************************************************************************

  Picture Write Core TrueColor
    Unit version 1.01

  This unit contains base image writing routines for the PicWrite unit.

  Features:
    Contains several core units to support the PicWrite units

  Limitations:
    Although extensive error checking is performed, to ensure proper output,
    there is no guarentee that the output will work for all file viewers.

  Versions
    0.10 - Original unit derived from PicWrCr8 unit.
    1.00 - Updated code for tracing.
    1.01 - Minor tweaks

  Authors:
    Paul Renaud - 2019-2023, 2015-2016, 2001-2003, 1996-1997.

  Dedication:
    To my great aunt Carmilla.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    Windows Intel(32/64)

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

Unit PicWrCrT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

    Const
     { Defines extended error codes }
      Internal_Error = 1000;
      Invalid_Format = 1001;
      Decode_Error = 1002;
      Unsupported_Format = 1003;
      Buffer_Overload = 1004;
      Compression_Error = 1006;

    Type
     { Defines common memory arrays }
      Memory_Byte_Type = Memory_Type;

     { This defines an array of words - PLEASE DO NOT CHANGE! }
      Memory_Word_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Word ) ) ] of Word;

(***************************************

  Procedure:  Get line from Image.

    This procedure reads the given data
    from the image at the given row.

***************************************)

    Procedure Get_Line_From_Image( Var Data; Image: Pointer; Row: Word );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
      ImgBaseT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ImgCoreT;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get line from Image.

    As previously defined.

***************************************)

    Procedure Get_Line_From_Image( Var Data; Image: Pointer; Row: Word );
      Const
        Title = 'Get_Line_From_Image';
      Var
        Copy_Amount: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Image_Type( Image^ ) do
          Begin
            Copy_Amount := X_Area * SizeOf( Image_Element );
            If Row <= Y_Area
              then
                Move( Image_Area^[ Get_Offset( 1, Row ) ], Data, Copy_Amount )
              else
                FillChar( Data, Copy_Amount, #0 );
          End;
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
   {$IfDef PTrace}
    WriteOut( 'PicWtCrT started' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicWtCrT.Txt', 'Unit started' );
   {$EndIf}
  End.


