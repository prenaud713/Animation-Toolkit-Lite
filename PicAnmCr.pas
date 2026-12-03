(*****************************************************************************

  Picture ANM Core.
    Unit version 2.01

  This unit contains elements that are common to the ANM units.

  Features:
    - Contains routines to assist Reading images in ANM formats.
    - Complete code recovers from almost every error circumstance.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - Original version seperated from the PcRdAnm8 and PcRdAnmT units.
    1.01 - Updated code for tracing.
    2.00 - Rewrote the unit for consolidation.
    2.01 - Minor changes.

  Authors:
    Paul Renaud - 2015-2022, 1996-1999, 2001-2003.

  Dedication
    To my cousin Ricky.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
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

Unit PicAnmCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase,
      PicRdCrC;

    Type
     { This defines the large record type for holding information }
      Large_Array_Element_Type = packed Record
                                   Base_Record,
                                   Number_Of_Records,
                                   Number_Of_Bytes: Word;
                                 End;

     { This defines the larges array table }
      Large_Array_Table_Type = packed Array[ 0 .. 255 ] of Large_Array_Element_Type;

     { This defines the table map array }
      Table_Map_Type = packed Array[ 0 .. 255 ] of LongInt;

     { This defines the color data type used by ANM files }
      Color_Data_Type = packed Record
                          Blue,
                          Green,
                          Red,
                          Other: Byte;
                        End;

     { This defines the ANM range data type used by ANM files }
      ANM_Range = packed Record
                    Count,
                    Rate,
                    Flags: Word;
                    Low,
                    High: Byte;
                  End;

     { This defines the identifier type }
      Identifier_Type = packed Array[ 1 .. 4 ] of Char;

     { This defines the ANM header structure used by ANM files }
      ANM_Header = packed Record
                     Identification: Identifier_Type;
                     Max_Large_Pages,
                     Number_Large_Pages: Word;
                     Frame: LongInt;
                     Maximum_Records_Per_Large_Page: Word;
                     Table_Offset: Word;
                     Identifier2: Identifier_Type;
                     Width,
                     Height: Word;
                     Varient,
                     Version,
                     Has_Last_Delta,
                     Last_Delta_Value,
                     Pixel_Type,
                     Compression_Type,
                     Other_Records_Per_Frame,
                     Bitmap_Type: Byte;
                     Record_Types: packed Array[ 1 .. 32 ] of Byte;
                     New_Frames: LongInt;
                     Frames_Per_Second: Word;
                     Filler: packed Array[ 1 .. 58 ] of Byte;
                     Cycles: packed Array[ 1 .. 16 ] of ANM_Range;
                   End;

     { This defines the base decoder object }
      ANM_Decoder_Type = Object( Decoder_Base_Type )
                           Header: ANM_Header;
                           Large_Array_Table: Large_Array_Table_Type;
                           Table_Map: Table_Map_Type;
                           Page,
                           The_Length,
                           Record_Number: Word;
                           Procedure SetUp;
                           Function  ANM_Seek_To( Var Infile: File ): Integer_Type;
                           Function  Find_Image_Page( Image_Number, Page_Limit: Word ): Boolean;
                           Function  Map_ANM_Table( Var Infile: File; Amount: Word ): Integer_Type;
                           Function  Read_And_Verify_Header( Var Infile: File ): Integer_Type;
                           Function  Read_ANM_Table( Var Infile: File ): Integer_Type;
                         End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
      FileIO,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { This defines the identifier }
      Identifier = 148764;

     { These define animation identifiers }
      Identity1: Identifier_Type = 'LPF ';
      Identity2: Identifier_Type = 'ANIM';

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Base Decoder Type - SetUp.

    This method initializes all of the
    object's variables.

***************************************)

    Procedure ANM_Decoder_Type.Setup;
      Const
        Title = 'ANM_Decoder_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Page := 0;
        The_Length := 0;
        Record_Number := 0;
        FillChar( Header, SizeOf( Header ), #0 );
        FillChar( Large_Array_Table, SizeOf( Large_Array_Table ), #0 );
        FillChar( Table_Map, SizeOf( Table_Map ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Base Decoder Type - Read ANM table.

    This function reads the ANM record header
    table from the ANM file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function ANM_Decoder_Type.Read_ANM_Table( Var Infile: File ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'ANM_Decoder_Type.Read_ANM_Table';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the table }
        My_Result := File_Read( Infile, Large_Array_Table, SizeOf( Large_Array_Table ) );
       { Set the return code }
        Read_ANM_Table := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Base Decoder Type - Map ANM table.

    This function takes the ANM record header
    table and creates a ANM frame offset map from
    it to make finding a specific frame easy in
    the file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function ANM_Decoder_Type.Map_ANM_Table( Var Infile: File; Amount: Word ): Integer_Type;
      Const
        Title = 'ANM_Decoder_Type.Map_ANM_Table';
      Var
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Check_Heading: Large_Array_Element_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        Indexer := 0;
        While ( My_Result = 0 ) and ( Indexer < Amount ) do
          Begin
           { Move into position }
            My_Result := File_Position( Infile, Table_Map[ Indexer ] );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
                 {$EndIf}
                  Map_ANM_Table := My_Result;
                  Exit;
                End;
           { Check the result & Read the table heading }
            My_Result := File_Read( Infile, Check_Heading, SizeOf( Check_Heading ) );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                 {$EndIf}
                  Map_ANM_Table := My_Result;
                  Exit;
                End;
           { Check for errors }
            With Large_Array_Table[ Indexer ] do
              If ( Base_Record <> Check_Heading.Base_Record ) or
                 ( Number_Of_Records <> Check_Heading.Number_Of_Records ) or
                 ( Number_Of_Bytes <> Check_Heading.Number_Of_Bytes )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Structure error' );
                   {$EndIf}
                    Map_ANM_Table := Internal_Error;
                    Exit;
                  End;
           { Read the table }
            My_Result := File_Seek( Infile, Table_Map[ Indexer ] + 65536 );
            Inc( Indexer );
          End;
       { Set the return code }
        Map_ANM_Table := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Base Decoder Type - Find Image page.

    This function attempts to find the given Frame
    number from with-in the ANM frame table.  It
    returns true if successful, otherwise False.

    As previously defined.

*************************************************)

    Function ANM_Decoder_Type.Find_Image_Page( Image_Number, Page_Limit: Word ): Boolean;
      Const
        Title = 'ANM_Decoder_Type.Find_Image_Page';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Okay := False;
        Page := 0;
       { Scan the table for our image page }
        While ( Page < Page_Limit ) and ( not Okay ) do
          With Large_Array_Table[ Page ] do
            If Image_Number in [ Base_Record .. Pred( Base_Record + Number_Of_Records ) ]
              then
                Begin
                  Record_Number := Image_Number - Base_Record;
                  Okay := True;
                End
              else
                Inc( Page );
       { Set the return code }
        Find_Image_Page := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

(*************************************************

  Function:  Base Decoder Type - ANM seek to.

    This function attemtps to move the file
    pointer to the given large page location in
    the file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function ANM_Decoder_Type.ANM_Seek_To( Var Infile: File ): Integer_Type;
      Const
        Title = 'ANM_Decoder_Type.ANM_Seek_To';
      Var
        Holder: ^Memory_Word_Type;
        My_Position: LongInt;
        My_Result: Integer_Type;
        Count,
        Amount,
        Offset: Word_Type;
        Stuff: Word;
        Heading: Large_Array_Element_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Offset := 0;
       { Seek the page }
        My_Result := File_Seek( Infile, Table_Map[ Page ] );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              ANM_Seek_To := My_Result;
              Exit;
            End;
       { If no error, Read the header }
        My_Result := File_Read( Infile, Heading, SizeOf( Heading ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              ANM_Seek_To := My_Result;
              Exit;
            End;
       { If no error, Read in the offset }
        My_Result := File_Read( Infile, Stuff, 2 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              ANM_Seek_To := My_Result;
              Exit;
            End;
       { Calculate block size }
        Amount := Heading.Number_Of_Records * 2;
       { Attempt to allocate block }
        If Amount <= BlockAvail
          then
            GetMem_Lock( Holder, Amount )
          else
            Holder := Nil;
       { Check allocation }
        If Holder = Nil
          then
            Begin
             { Got to do this the hard way }
              Count := 0;
              While ( Count < Heading.Number_Of_Records ) do
                Begin
                  My_Result := File_Read( Infile, Stuff, 2 );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                       {$EndIf}
                        ANM_Seek_To := My_Result;
                        Exit;
                      End;
                  If Count < Record_Number
                    then
                      Inc( Offset, Stuff )
                    else
                      If Count = Record_Number
                        then
                          The_Length := Stuff;
                  Inc( Count );
                End;
            End
          else
            Begin
             { Read in the block the easy way }
              My_Result := File_Read( Infile, Holder^, Amount );
              If My_Result = 0
                then
                  Begin
                    For Count := 0 to Pred( Heading.Number_Of_Records ) do
                      If Count < Record_Number
                        then
                          Inc( Offset, Holder^[ Succ( Count ) ] )
                        else
                          If Count = Record_Number
                            then
                              The_Length := Holder^[ Succ( Count ) ];
                  End;
             { Dispose of the memory }
              FreeMem_Lock( Holder, Amount );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
                   {$EndIf}
                    ANM_Seek_To := My_Result;
                    Exit;
                  End;
            End;
       { Move to our image location }
        My_Result := File_Position( Infile, My_Position );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
             {$EndIf}
              ANM_Seek_To := My_Result;
              Exit;
            End;
        My_Result := File_Seek( Infile, My_Position + Offset );
       { Set the return code }
        ANM_Seek_To := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Base Decoder Type - Read & Verify Header.

    This function reads in the header and verifies that it's
    an ANM file.  It returns true if successful, otherwise
    an error code.

***********************************************************)

    Function ANM_Decoder_Type.Read_And_Verify_Header( Var Infile: File ): Integer_Type;
      Const
        Title = 'ANM_Decoder_Type.Read_And_Verify_Header';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Attempt to read in the data from the file }
        My_Result := File_Read( Infile, Header, SizeOf( Header ) );
       { Verify the header is valid }
        If My_Result = 0
          then
            With Header do
              If ( Identification <> Identity1 ) or ( Identifier2 <> Identity2 )
                then
                  My_Result := Invalid_Format;
        { Set the return code }
         Read_And_Verify_Header := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the size of the structures.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicAnmCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicAnmCr.Txt', 'Unit starting' );
   {$EndIf}
   { Check for proper element sizes }
    If SizeOf( Large_Array_Element_Type ) <> 6
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PicAnmCr: Large_Array_Element_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Large_Array_Element_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicAnmCr: Large_Array_Element_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Large_Array_Table_Type ) <> 1536
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PicAnmCr: Large_Array_Table_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Large_Array_Table_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicAnmCr: Large_Array_Table_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Table_Map_Type ) <> 1024
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PicAnmCr: Table_Map_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Table_Map_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicAnmCr: Table_Map_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Color_Data_Type ) <> 4
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PicAnmCr: Color_Data_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Color_Data_Type size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicAnmCr: Color_Data_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( ANM_Range ) <> 8
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PicAnmCr: ANM_Range size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'ANM_Range size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicAnmCr: ANM_Range size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( ANM_Header ) <> 256
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'PicAnmCr: ANM_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'ANM_Header size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicAnmCr: ANM_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicAnmCr started' );
   {$EndIf}
  End.


