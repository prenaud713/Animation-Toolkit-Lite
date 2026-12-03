(*****************************************************************************

  Picture Write Core 8
    Unit version 2.11

  This unit contains base image writing routines for the PicWrite unit.

  Features:
    Contains several core units to support the PicWrite units

  Limitations:
    Although extensive error checking is performed, to ensure proper output,
    there is no guarentee that the output will work for all file viewers.

  Versions
    1.00 - Original unit derived from PicWrite unit.
    1.10 - Updated code to support Free Pascal compiler.
    2.00 - Updated code to use Trace unit and enhanced code.
    2.10 - Updated code for Delphi and Windows64.
    2.11 - Various tweaks.

  Authors:
    Paul Renaud - 2019-2023, 2015-2016, 2001-2003, 1996-1997.

  Dedication:
    To my great aunt Carmilla.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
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

Unit PicWrCr8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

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
     {$IfDef Delphi}
      Regular_Integer = SmallInt;
     {$Else}
     {$IfDef FreePascal}
      Regular_Integer = SmallInt;
     {$Else}
      Regular_Integer = Integer;
     {$EndIf} {FP}
     {$EndIf} {D}

     { Defines the color element - DO NOT CHANGE! }
      Color_Element = packed Record
                        Red,
                        Green,
                        Blue: Byte;
                      End;

     { Defines a common palette }
      Write_Color_Map_Type = packed Array[ 0 .. 255 ] of Color_Element;

     { Defines commen memory arrays }
      Memory_Byte_Type = Memory_Type;

     { This defines a word array - DO NOT CHANGE! }
      Memory_Word_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Word ) ) ] of Word;

(***************************************

  Procedure:  Get line from Image.

    This procedure reads the given data
    from the image at the given row.

***************************************)

    Procedure Get_Line_From_Image( Var Data; Image: Pointer; Row: Word );

(***************************************

  Function:  Write color map.

    This function writes out the color
    palette to the outfile.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Write_Color_Map( Var Outfile: File; Amount: Word_Type; Normal: Boolean ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
      FileIO,
      ECodes,
      Images8,
      ImgBase8;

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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Image_Type( Image^ ) do
          If Row <= Y_Area
            then
              Move( Image_Area^[ Get_Offset( 1, Row ) ], Data, X_Area )
            else
              FillChar( Data, X_Area, Clear );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Unmap colors.

    This procedure unmaps the colors to
    the cooresponding colors to the
    color array.

***************************************)

    Procedure UnMap_Colors( Var Color_Map: Write_Color_Map_Type; Amount: Word_Type; Normal: Boolean );
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Unmap_Colors starting' );
       {$EndIf}
        Dec( Amount );
        If Normal
          then
            For Indexer := 0 to Amount do
              With Color_Map[ Indexer ] do
                Seperate_Color( Indexer, Red, Blue, Green )
          else
            For Indexer := 0 to Amount do
              With Color_Map[ Indexer ] do
                Begin
                  Seperate_Color( Indexer, Red, Blue, Green );
                  Red := Red div 4;
                  Blue := Blue div 4;
                  Green := Green div 4;
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Unmap_Colors finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write color map.

    As previously defined.

***************************************)

    Function Write_Color_Map( Var Outfile: File; Amount: Word_Type; Normal: Boolean ): Integer_Type;
      Const
        Title = 'Write_Color_Map';
      Var
        My_Result: Integer_Type;
        Number_To_Write: Word_Type;
        Color_Map: Write_Color_Map_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Unmap_Colors( Color_Map, Amount, Normal );
       { Calculate number to write }
        Number_To_Write := Amount * SizeOf( Color_Element );
       { Write the color map }
        My_Result := File_Write( Outfile, Color_Map, Number_To_Write );
       { Set return code }
        Write_Color_Map := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the structure sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicWrCr8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicWtCr8.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Regular_Integer ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Regular_Integer size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Regular_Integer size error', SizeOf( Regular_Integer ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Color_Element ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Color_Element size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Color_Element size error', SizeOf( Color_Element ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Write_Color_Map_Type ) <> 768
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Write_Color_Map_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Write_Color_Map_Type size error', SizeOf( Write_Color_Map_Type ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicWrCr8 started' );
   {$EndIf}
  End.



