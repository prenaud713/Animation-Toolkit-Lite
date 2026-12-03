(*****************************************************************************

  Pixels 8
    Unit version 2.42

  This unit is maintains the dithering routines needed by the Images unit.

  Features:
    Most all of the dithering routines are included in here.
    Many of the image pixel handling routines are here also.

  Warning!
    Debugging and altering of the assembler code should only be attempted by
      experienced assembler programmers.

  Versions
    1.00 - These routines were seperated from the Image unit.
    1.10 - Added support for Multi-Tasking under OS/2.
    1.11 - Optimized several routines for maximum performance.
    1.20 - Added support for Windows95.
    1.21 - Optimized code for size.
    1.22 - Added code for Virtual Pascal.
    2.00 - Did a major code rewrite.
    2.10 - Updated code to work with major revision.
    2.20 - Updated code to include better error handling.
    2.21 - Updated code to support Free Pascal compiler.
    2.22 - Updated code to use Trace unit and new Semaphore routines.
    2.30 - Updated code for Delphi and Windows64.
    2.31 - Updated code in Set_Fill_Bitmap
    2.32 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.33 - Optimized code for speed.
    2.34 - Updated code for tracing.
    2.35 - Minor updates for speed.
    2.36 - Minor tweaks for added speed.
    2.37 - Minor tweaks to reduce code size.
    2.40 - Various revisions and added Arm 32-bit assembler code.
    2.41 - Minor alterations for speed.
    2.42 - Added Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2015-2024, 2000-2003, 1997, 1996, 1992.

  Dedication:
    To my college professor Dr Wo.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64-Untested), Intel(32/64)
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

Unit Pixels8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlay & Numeric coprocessor }
   {$EndIf}

    Uses
      ImgBase8,
      ImgCore8,
      ImgSprt8,
      MiscBase,
      Semaphor;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Type
     { Holds information for drawing dithered colors. }
      Dither_Chart_Type = Object( Semaphore_Object_Type )
                            Info: packed Array[ 0 .. 16 ] of Dither_Type;
                          End;

     { Defines the fill type }
      Fill_Type = Object( Semaphore_Object_Type )
                    Filling_Bitmap: Image_Pointer_Type;
                    Filling_Color: Image_Element;
                    Constructor Start( Var My_Result: Integer_Type );
                   {$IfDef FreePascal}
                    Destructor Finish;
                   {$Else}
                    Destructor Finish( Var My_Result: Integer_Type );
                   {$EndIf}
                    Function Get_Fill_Color: Image_Element;
                    Function Set_Fill_Bitmap( Var Bitmap: Image_Type ): Integer_Type;
                    Function Set_Fill_Color( Color: Image_Element ): Integer_Type;
                   Private
                    Procedure Unset_Bitmap( Var My_Result: Integer_Type );
                  End;

     { Defines the pixel draw type }
      Pixeled_Type = Object( Image_Type )
                       Function  Clear_Image_Column( X: Word_Type; Color: Image_Element ): Integer_Type;
                       Function  Clear_Image_Row( Y: Word_Type; Color: Image_Element ): Integer_Type;
                       Function  Dither( Row, X1, X2: Integer_Type; Value: Dither_Type ): Integer_Type;
                       Function  Dither_3D( Row, X1, X2, Z: Integer_Type; Value: Dither_Type ): Integer_Type;
                       Function  Dither_Box( Left, Top, Right, Bottom: Integer_Type;
                                             Color1, Color2, Amount: Byte ): Integer_Type;
                       Function  Dither_Fill_Box( X1, Y1, X2, Y2: Integer_Type; Value: Dither_Type ): Integer_Type;
                       Function  Dither_Fill_Image( Value: Byte ): Integer_Type;
                       Procedure Fill_3D_Line( Left, Right, Row: Integer_Type; Depth: Integer; Var Fill: Fill_Type );
                       Procedure Fill_Line( Left, Right, Row: Integer_Type; Var Fill: Fill_Type );
                       Procedure Get_Pixels( X, Y: Integer_Type; Var Colors; Length: LongInt );
                       Procedure Internal_Copy_Image( Left, Top, Right, Bottom: LongInt; Var New_Image: Image_Type );
                       Procedure Internal_Flip_Image;
                       Procedure Internal_Reverse_Image;
                       Procedure Scroll_Image_Column( Column, Row_Limit: Word_Type; Background: Image_Element );
                       Procedure Scroll_Image_Row( Row, Row_Limit: Word_Type; Background: Image_Element );
                       Procedure Set_Pixels( X, Y: Integer_Type; Var Colors; Length: LongInt );
                      Private
                       Function  Dither_Image_3D_Line( Row, X1, X2, Z: Integer_Type; Value: Dither_Type ): Integer_Type;
                       Function  Dither_Image_Line( Row, X1, X2: Integer_Type; Value: Dither_Type ): Integer_Type;
                       Procedure Dither_Put_3D_Pixels( X, Y: Integer_Type; Depth: Integer;
                                                       Var Fill: Fill_Type; Length: Word_Type );
                       Procedure Dither_Put_Pixels( X, Y: Integer_Type; Color: Image_Element; Length: Word_Type );
                       Procedure Image_Fill_3D_Pixels( X, Y, Z: Integer; Var Fill: Fill_Type; Length: Word );
                       Procedure Image_Fill_Pixels( X, Y: Integer; Var Fill: Fill_Type; Length: Word );
                       Procedure Put_Pixels( X, Y: Integer_Type; Var Fill: Fill_Type; Length: LongInt );
                       Procedure Put_3D_Pixels( X, Y: Integer_Type; Depth: Integer;
                                                Var Fill: Fill_Type; Length: Integer_Type );
                     End;

    Const
     { Flag defines current use of dithering information }
      Dithering: Boolean = False;

    Var
     { Holds a pointer to the old exit procedure }
      Old_Exit_Procedure: Pointer;

     { Holds the dithering information }
      Dither_Chart: Dither_Chart_Type;

(***************************************

  Procedure:  Set dither pattern.

    This procedure sets up a dithering
    pattern for the graduated color
    progression.

***************************************)

    Procedure Set_Dither_Pattern( Way: Byte; Start_Color, Finish_Color: Image_Element; Var Pattern: Dither_Type );

{----------------------------------------------------------------------------}

  Implementation

   { Generates alternate optimized code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates alternate faster code }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgBase,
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

    Type
     { Defines a temporary work area for dithering }
      Dither_Area_Type = packed Array[ 0 .. Maximum_Width ] of Byte;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Swap.

    This procedure merely exchanges the
    two given values.

***************************************)

    Procedure Swap( Var Value1, Value2: Integer_Type );
     {$IfDef Intel32}
      Assembler;
     {$IfDef FreePascal} NoStackFrame; {$EndIf}
     {$IfDef VirtualPascal} {&Frame-} {&Uses EAx,ESi,EDi} {$EndIf}
      Asm
        Mov ESi, Value1
        Mov EDi, Value2
        Mov EAx, [ ESi ]
        XChg EAx, [ EDi ]
        Mov [ ESi ], EAx
      End;
     {$Else}
      Var
        Temporary: Integer_Type;
      Begin
       { Linux versions must have a stack frame to work properly }
       {$IfDef AMD64}
        Asm
          Mov RSi, Value1
          Mov RDx, Value2
          Mov EAx, [ RSi ]
          XChg EAx, [ RDx ]
          Mov [ RSi ], EAx
        End [ 'RAx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Value1
          LdR R1, Value2
          LdR R2, [ R0 ]
          LdR R3, [ R1 ]
          StR R2, [ R1 ]
          StR R3, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Value1
          LdR X1, Value2
          LdR W2, [ X0 ]
          LdR W3, [ X1 ]
          StR W2, [ X1 ]
          StR W3, [ X0 ]
        End [ 'X0', 'X1', 'W2', 'W3' ];
       {$Else}
        Temporary := Value1;
        Value1 := Value2;
        Value2 := Temporary;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
      End;
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Fill type - Start.

    This routine starts up the fill type
    structure and sets everything to
    it's initial value.

***************************************)

    Constructor Fill_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Fill_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the core object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Filling_Color := 0;
        Filling_Bitmap := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Fill type - Finish.

    This routine finishes up the fill
    structure and disposes of the
    internal structure if necessary.

***************************************)

    Destructor Fill_Type.Finish;
      Const
        Title = 'Fill_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish the core object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        My_Result := 0;
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Finish/Uninitialze error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
              Exit;
            End;
        Unset_Bitmap( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Unset_Bitmap error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Unset_Bitmap error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Procedure:  Fill type - Unset bitmap.

    This procedure eliminates the
    filling bitmap and releases it's
    memory back to the system.

***************************************)

    Procedure Fill_Type.Unset_Bitmap( Var My_Result: Integer_Type );
      Const
        Title = 'Fill_Type.Unset_Bitmap';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If Filling_Bitmap <> Nil
          then
            Begin
             {$IfDef FreePascal}
              Filling_Bitmap^.Finish;
              My_Result := Filling_Bitmap^.Get_Error_Code;
             {$Else}
              Filling_Bitmap^.Finish( My_Result );
             {$EndIf}
             { Dispose of the bitmap }
              Memory_Lock;
              Dispose( Filling_Bitmap );
              Memory_Unlock;
              Filling_Bitmap := Nil;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Fill type - Set fill color.

    This function sets up the fill type
    to use a color instead of a bitmap.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Fill_Type.Set_Fill_Color( Color: Image_Element ): Integer_Type;
      Const
        Title = 'Fill_Type.Set_Fill_Color';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the object }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Fill_Color := My_Result;
              Exit;
            End;
       { Release the fill bit-map }
        Unset_Bitmap( My_Result );
       { Set the fill color }
        Filling_Color := Color;
       { Set return code }
        Set_Fill_Color := My_Result;
       { Release the object }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Fill_Color := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Fill type - Get Fill color.

    This function either returns the
    current fill color or the color from
    the left topmost part of the fill
    bitmap.

***************************************)

    Function Fill_Type.Get_Fill_Color: Image_Element;
      Const
        Title = 'Fill_Type.Get_Fill_Color';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Filling_Bitmap = Nil
          then
            Get_Fill_Color := Filling_Color
          else
            Begin
             { Reserve the object }
              My_Result := Filling_Bitmap^.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Filling_Bitmap.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Pixels8.' + Title + ': Filling_Bitmap.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Get_Fill_Color := 0;
                    Exit;
                  End;
             { Get the pixel }
              Get_Fill_Color := Filling_Bitmap^.Internal_Get_Pixel( 1, 1 );
             { Release the object }
              My_Result := Filling_Bitmap^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Filling_Bitmap.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Pixels8.' + Title + ': Filling_Bitmap.Release_Fast error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Fill type - Set fill bitmap.

    This function attempts to make a
    copy of the supplied bitmap and set
    it up as the fill bitmap.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Fill_Type.Set_Fill_Bitmap( Var Bitmap: Image_Type ): Integer_Type;
      Const
        Title = 'Fill_Type.Set_Fill_Bitmap';
      Var
        Amount: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the objects }
        My_Result := Reserve_With_Fast( Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Fill_Bitmap := My_Result;
              Exit;
            End;
        If Filling_Bitmap <> Nil
          then
            Unset_Bitmap( My_Result );
        If My_Result = 0
          then
            Begin
             { Check available memory }
              If BlockAvail < SizeOf( Image_Type )
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                   { Allocate memory }
                    Memory_Lock;
                    New( Filling_Bitmap );
                    Memory_Unlock;
                    If Filling_Bitmap = Nil
                      then
                        My_Result := Out_Of_Memory;
                  End;
              If My_Result = 0
                then
                  Begin
                   { Set up the filling bitmap }
                    Filling_Bitmap^.Start( Bitmap.X_Area, Bitmap.Y_Area, My_Result );
                    If My_Result = 0
                      then
                        Begin
                         { Copy data into the filling bitmap }
                          Amount := ( Bitmap.X_Area * Bitmap.Y_Area ) * SizeOf( Image_Element );
                          Move( Bitmap.Image_Area^, Filling_Bitmap^.Image_Area^, Amount )
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Filling_Bitmap.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Pixels8.' + Title + ': Filling_Bitmap.Start error', My_Result );
                         {$EndIf}
                         { Dispose of the bitmap }
                          Memory_Lock;
                          Dispose( Filling_Bitmap );
                          Memory_Unlock;
                          Filling_Bitmap := Nil;
                        End;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Memory allocation error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Pixels8.' + Title + ': Memory allocation error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Set_Fill_Bitmap := My_Result;
       { Release the objects }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Fill_Bitmap := My_Result;
            End;
       { Release the bitmap }
        My_Result := Bitmap.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
              Set_Fill_Bitmap := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dither fill.

    This procedure fills the given work
    area with the dither information.

***************************************)

    Procedure Dither_Fill( Var Dither_Area: Dither_Area_Type; X: Integer_Type; Value: Dither_Type; X_Limit: Word_Type );
      Var
        Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dither_Fill starting' );
       {$EndIf}
        Row := X mod Succ( Dither_Range );
        Move( Value[ Row ], Dither_Area, Succ( Dither_Range ) );
        Fast_Duplicate( Dither_Area, Dither_Area[ Succ( Dither_Range ) ], X_Limit - Succ( Dither_Range ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dither_Fill finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dither bitmap fill.

    This Function fills the given work
    area with the dither bitmap
    information.  It returns zero if
    succesful, otherwise an error code.

***************************************)

    Function Dither_Bitmap_Fill( Var Dither_Area: Dither_Area_Type; X: Integer_Type;
                                 Bitmap: Pointer; X_Limit: Word_Type ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Dither_Bitmap_Fill';
      Var
        Where: LongInt;
        Row,
        Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Dither_Bitmap_Fill := Out_Of_Range;
        With Image_Type( BitMap^ ) do
          Begin
            Row := Succ( X mod Y_Area );
            Amount := X_Area;
            Where := Get_Offset( 1, Row );
          End;
        If Where <> Biggest_Integer
          then
            Begin
             { Perform the fill }
              Move( Image_Type( Bitmap^ ).Image_Area^[ Where ], Dither_Area, Amount );
              Fast_Duplicate( Dither_Area, Dither_Area[ Amount ], X_Limit - Amount );
             { Set the return code }
              Dither_Bitmap_Fill := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set dither pattern.

    As previously defined.

***************************************)

    Procedure Set_Dither_Pattern( Way: Byte; Start_Color, Finish_Color: Image_Element; Var Pattern: Dither_Type );
      Const
        Title = 'Set_Dither_Pattern';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Fill with the pattern }
        Case Way of
          0:
            FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
          1:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 1, 1 ] := Finish_Color;
            End;
          2:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 2, 2 ] := Finish_Color;
            End;
          3:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 1, 2 ] := Finish_Color;
              Pattern[ 2, 0 ] := Finish_Color;
            End;
          4:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 0, 2 ] := Finish_Color;
              Pattern[ 2, 1 ] := Finish_Color;
              Pattern[ 2, 3 ] := Finish_Color;
            End;
          5:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 0, 2 ] := Finish_Color;
              Pattern[ 1, 1 ] := Finish_Color;
              Pattern[ 2, 0 ] := Finish_Color;
              Pattern[ 2, 2 ] := Finish_Color;
            End;
          6:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 0, 2 ] := Finish_Color;
              Pattern[ 1, 1 ] := Finish_Color;
              Pattern[ 1, 3 ] := Finish_Color;
              Pattern[ 2, 0 ] := Finish_Color;
              Pattern[ 2, 2 ] := Finish_Color;
            End;
          7:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 0, 2 ] := Finish_Color;
              Pattern[ 1, 1 ] := Finish_Color;
              Pattern[ 1, 3 ] := Finish_Color;
              Pattern[ 2, 0 ] := Finish_Color;
              Pattern[ 2, 2 ] := Finish_Color;
              Pattern[ 3, 1 ] := Finish_Color;
            End;
          8:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Start_Color );
              Pattern[ 0, 0 ] := Finish_Color;
              Pattern[ 0, 2 ] := Finish_Color;
              Pattern[ 1, 1 ] := Finish_Color;
              Pattern[ 1, 3 ] := Finish_Color;
              Pattern[ 2, 0 ] := Finish_Color;
              Pattern[ 2, 2 ] := Finish_Color;
              Pattern[ 3, 1 ] := Finish_Color;
              Pattern[ 3, 3 ] := Finish_Color;
            End;
          9:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 0, 0 ] := Start_Color;
              Pattern[ 0, 2 ] := Start_Color;
              Pattern[ 1, 1 ] := Start_Color;
              Pattern[ 2, 0 ] := Start_Color;
              Pattern[ 2, 2 ] := Start_Color;
              Pattern[ 3, 1 ] := Start_Color;
              Pattern[ 3, 3 ] := Start_Color;
            End;
          10:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 0, 0 ] := Start_Color;
              Pattern[ 0, 2 ] := Start_Color;
              Pattern[ 1, 1 ] := Start_Color;
              Pattern[ 2, 0 ] := Start_Color;
              Pattern[ 2, 2 ] := Start_Color;
              Pattern[ 3, 1 ] := Start_Color;
            End;
          11:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 0, 0 ] := Start_Color;
              Pattern[ 0, 2 ] := Start_Color;
              Pattern[ 1, 1 ] := Start_Color;
              Pattern[ 2, 0 ] := Start_Color;
              Pattern[ 2, 2 ] := Start_Color;
            End;
          12:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 0, 0 ] := Start_Color;
              Pattern[ 0, 2 ] := Start_Color;
              Pattern[ 2, 1 ] := Start_Color;
              Pattern[ 2, 3 ] := Start_Color;
            End;
          13:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 0, 0 ] := Start_Color;
              Pattern[ 1, 2 ] := Start_Color;
              Pattern[ 2, 0 ] := Start_Color;
            End;
          14:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 1, 1 ] := Start_Color;
              Pattern[ 3, 3 ] := Start_Color;
            End;
          15:
            Begin
              FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
              Pattern[ 2, 2 ] := Start_Color;
             End;
          else
            FillChar( Pattern, SizeOf( Dither_Type ), Finish_Color );
        End; {Case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Copy pixels.

    This procedure copies a line of
    pixels from one Image to another.

***************************************)

    Procedure Copy_Pixels( Image1: Pointer; Column1, Row1: Integer_Type; Image2: Pointer;
                           Column2, Row2: Integer_Type; Amount: LongInt );
      Var
        Area1,
        Area2: BImage_Type_Pointer;
        Where1,
        Where2: LongInt;
       {$IfDef Optimize}
        Hold: Integer_Type;
       {$EndIf}
       {$IfDef Faster}
        Count: Word_Type;
       {$Else}
        Data: Dither_Area_Type;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Copy_Pixels starting' );
       {$EndIf}
        If Valid_Image( Image1 ) and Valid_Image( Image2 )
          then
            Begin
             {$IfNDef Faster}
              Pixeled_Type( Image1^ ).Get_Pixels( Column1, Row1, Data, Amount );
              Pixeled_Type( Image2^ ).Set_Pixels( Column2, Row2, Data, Amount );
             {$Else}
              Count := 0;
              With Image_Type( Image1^ ) do
                Begin
                  If ( Row1 > 0 ) and ( Row1 <= Y_Area ) and ( Column1 < X_Area )
                    then
                      Begin
                       {$IfNDef Optimize}
                        Count := 1;
                        While Column1 < 1 do
                          Begin
                            Inc( Column1 );
                            Inc( Count );
                            Dec( Amount );
                          End;
                        While Pred( Count + Amount ) > X_Area do
                          Dec( Amount );
                       {$Else}
                        If Column1 < 1
                          then
                            Begin
                              Amount := Pred( Amount + Column1 );
                              Count := Succ( -Column1 );
                              Column1 := 1;
                            End
                          else
                            Count := 1;
                        Hold := Pred( Count + Amount );
                        If Hold > X_Area
                          then
                            Dec( Amount, ( Hold - X_Area ) );
                       {$EndIf}
                      End;
                  Area1 := Image_Area;
                  Where1 := Get_Offset( Column1, Row1 );
                End;
              With Image_Type( Image2^ ) do
                Begin
                  If ( Column2 > 0 ) and ( Column2 <= X_Area ) and ( Row2 > 0 ) and ( Row2 <= Y_Area )
                    then
                      Begin
                       {$IfNDef Optimize}
                        While Pred( Column2 + Amount ) > X_Area do
                          Dec( Amount );
                       {$Else}
                        Hold := Pred( Column2 + Amount );
                        If Hold > X_Area
                          then
                            Dec( Amount, ( Hold - X_Area ) );
                       {$EndIf}
                      End;
                  Area2 := Image_Area;
                  Where2 := Get_Offset( Column2, Row2 );
                End;
              If Amount > 0
                then
                  Move( Area1^[ Where1 ], Area2^[ Pred( Where2 + Count ) ], Amount );
             {$EndIf} {Faster}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Copy_Pixels: Invalid images error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.Copy_Pixels: Invalid images error', Invalid_Pointer );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Copy_Pixels finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal scroll.

    This procedure does an internal
    region scroll.

***************************************)

    Procedure Internal_Scroll( Var Area: BImage_Type; Where, Amount, Row_Limit,
                               Line_Offset: Word_Type; Background: Image_Element );
     {$IfNDef Optimize}
      Var
        Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll starting' );
       {$EndIf}
        For Row := 1 to Row_Limit do
          Begin
            Move( Area[ Succ( Where ) ], Area[ Where ], Amount );
            Area[ Where + Amount ] := Background;
            Inc( Where, Line_Offset );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
       { For Row := 1 to Row_Limit do }
        Cmp dword ptr Row_Limit, 0
        JLE !Done
        Mov Al, Background
        Mov EBx, Where
        ClD
        !BigLoop:
       { Move( Area[ Succ( Where ) ], Area[ Where ], Amount ) }
        Mov ECx, Amount
        Mov ESi, Area
        JECxZ !Done
        LEA EDi, [ ESi + EBx ]
        LEA ESi, [ EDi + 1 ]
        Rep
          MovSB
       { Area[ Where + Amount ] := Background }
        StoSB
       { Where := Where + Line_Offset }
        Add EBx, Line_Offset
        Dec dword ptr Row_Limit
        JNZ !BigLoop
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll starting' );
       {$EndIf}
        Asm
          PushAD
         { For Row := 1 to Row_Limit do }
          Cmp Row_Limit, 0
          JLE @Done
          Mov Al, Background
          Mov EBx, Where
          Mov EDx, Area
          ClD
          @BigLoop:
         { Move( Area[ Succ( Where ) ], Area[ Where ], Amount ) }
          Mov ECx, Amount
          LEA EDi, [ EDx + EBx ]
          LEA ESi, [ EDi + 1 ]
          JECxZ @Done
          Rep
            MovSB
         { Area[ Where + Amount ] := Background }
          StoSB
         { Where := Where + Line_Offset }
          Add EBx, Line_Offset
          Dec Row_Limit
          JG @BigLoop
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Mov Bx, Line_Offset
       { For Row := 1 to Row_Limit do }
        Cmp Row_Limit, 0
        JE @Done
        @BigLoop:
       { Move( Area[ Succ( Where ) ], Area[ Where ], Amount ) }
        Mov Cx, Amount
        LDs Si, Area
        JCxZ @Done
        Mov Ax, Where
        LEs Di, Area
        Add Si, Ax
        Add Di, Ax
        Inc Si
        Rep
          MovSB
       { Area[ Where + Amount ] := Background }
        Mov Al, Background
       { Where := Where + Line_Offset }
        StoSB
        Add Where, Bx
       { End of loop }
        Dec Row_Limit
        JNZ @BigLoop
        @Done:
        Pop Ds
      End;
     {$Else}
      Var
        Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { For Row := 1 to Row_Limit do }
          Cmp Row_Limit, 0
          JLE @Done
          Mov Al, Background
          MovSXD RBx, Where
          MovSXD R8, Line_Offset
          Mov R9, Area
          ClD
          @BigLoop:
         { Move( Area[ Succ( Where ) ], Area[ Where ], Amount ) }
          MovSXD RCx, Amount
          LEA RDi, [ R9 + RBx ]
          JRCxZ @Done
          LEA RSi, [ RDi + 1 ]
          Rep
            MovSB
         { Area[ Where + Amount ] := Background }
          StoSB
         { Where := Where + Line_Offset }
          Add RBx, R8
          Dec Row_Limit
          JG @BigLoop
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta code }
Write( 'Pixels8-a ' );
        Asm
          LdR R0, Where
          LdRB R8, Background
          LdR R4, Line_Offset
          LdR R3, Area
         (* For Row := 1 to Row_Limit do *)
          LdR R1, Row_Limit
          Cmp R1, #0
          BLE .LDone
          .LBigLoop:
         (* Move( Area[ Succ( Where ) ], Area[ Where ], Amount ) *)
          LdR R2, Amount
          Cmp R2, #0
          BEq .LDone
          Add R5, R3, R0
          Add R6, R5, #1
          .LRepeat:
          LdRB R7, [ R6 ], #1
          StRB R7, [ R5 ], #1
          SubS R2, R2, #1
          BGt .LRepeat
         (* Area[ Where + Amount ] := Background *)
          StRB R8, [ R5 ]
         (* Where := Where + Line_Offset *)
          Add R0, R0, R4
         (* End of loop *)
          SubS R1, R1, #1
          BGt .LBigLoop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* For Row := 1 to Row_Limit do *)
          LdR W0, Where
          LdR W1, Row_Limit
          LdR X3, Area
          LdR W4, Line_Offset
          LdRB W8, Background
          Cmp W1, WZR
          B.LE .LDone
          .LBigLoop:
         (* Move( Area[ Succ( Where ) ], Area[ Where ], Amount ) *)
          LdR W2, Amount
          Add X5, X3, X0
          CBZ W2, .LDone
          Add X6, X5, #1
          .LRepeat:
          LdRB W7, [ X6 ], #1
          StRB W7, [ X5 ], #1
          SubS W2, W2, #1
          B.Gt .LRepeat
         (* Area[ Where + Amount ] := Background *)
          StRB W8, [ X5 ]
         (* Where := Where + Line_Offset *)
          Add W0, W0, W4
         (* End of loop *)
          SubS W1, W1, #1
          B.Gt .LBigLoop
          .LDone:
        End [ 'X0', 'W1', 'W2', 'X3', 'W4', 'X5', 'X6', 'W7', 'W8' ];
       {$Else}
        For Row := 1 to Row_Limit do
          Begin
            Move( Area[ Succ( Where ) ], Area[ Where ], Amount );
            Area[ Where + Amount ] := Background;
            Inc( Where, Line_Offset );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Reverse row.

    This procedure reverses a row of an
    image.

***************************************)

    Procedure Reverse_Row( Var Area: BImage_Type; Start: Integer_Type; Size: Word );
     {$IfNDef Optimize}
      Var
        Finish: LongInt;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reverse_Row starting' );
       {$EndIf}
        Finish := Start + Pred( Size );
        While Start < Finish do
          Begin
            Temporary := Area[ Start ];
            Area[ Start ] := Area[ Finish ];
            Area[ Finish  ] := Temporary;
            Inc( Start );
            Dec( Finish );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reverse_Row finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Var
        Finish: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reverse_Row starting' );
       {$EndIf}
        Finish := Start + Pred( Size );
       {$IfDef SpeedPascal}
        Asm
          PushAD
          Mov EDi, Area
          Mov ESi, Area
          Add EDi, Start
          Add ESi, Finish
          !Loop1:
          Mov EAx, Start
          Cmp EAx, Finish
          JGE !Done
          Mov Al, [ EDi - 1 ]
          XChg Al, [ ESi - 1 ]
          Mov [ EDi - 1 ], Al
          Inc dword ptr Start
          Inc EDi
          Dec dword ptr Finish
          Dec ESi
          Jmp !Loop1
          !Done:
          PopAD
        End;
       {$Else}
        Asm
          PushAD
          Mov EAx, Area
          Mov EBx, Start
          Mov ECx, Finish
          LEA EDi, [ EAx + EBx - 1 ]
          LEA ESi, [ EAx + ECx - 1 ]
          ClD
         { While Start < Finish do }
          @Loop1:
          Cmp EBx, ECx
          JGE @Done
         { Temporary := Area[ Start ] }
          Mov Al, [ EDi ]
         { Area[ Start ] := Area[ Finish ] }
          XChg Al, [ ESi ]
         { Area[ Finish  ] := Temporary }
          StoSB
         { Inc( Start ) }
          Inc EBx
         { Dec( Finish ) }
          Dec ECx
          Dec ESi
          Jmp @Loop1
          @Done:
          PopAD
        End;
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reverse_Row finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Dx, Start
        Mov Ax, Size
        StD
        Dec Ax
        LDs Si, Area
        Add Ax, Dx
        Add Si, Dx
        LEs Di, Area
        Dec Si
        Add Di, Ax
        Dec Di
        Cmp Si, Di
        JGE @Quit
        @Loop1:
        Mov Al, [ Es:Di ]
        XChg Al, [ Ds:Si ]
        StoSB
        Inc Si
        Cmp Si, Di
        JNAE @Loop1
        @Quit:
        Pop Ds
      End;
     {$Else}
      Var
        Finish: LongInt;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reverse_Row starting' );
       {$EndIf}
       {$IfDef AMD64}
        Finish := Start + Pred( Size );
        Asm
          ClD
          Mov RAx, Area
          MovSXD RBx, Start
          MovSXD RCx, Finish
          LEA RDi, [ RAx + RBx - 1 ]
          LEA RSi, [ RAx + RCx - 1 ]
          Prefetch [ RDi ]
          Prefetch [ RSi ]
         { While Start < Finish do }
          @Loop1:
          Cmp EBx, ECx
          JGE @Done
         { Temporary := Area[ Start ] }
          Mov Al, [ RDi ]
         { Area[ Start ] := Area[ Finish ] }
          XChg Al, [ RSi ]
         { Area[ Finish  ] := Temporary }
          StoSB
         { Inc( Start ) }
          Inc RBx
         { Dec( Finish ) }
          Dec RCx
          Dec RSi
          Jmp @Loop1
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'Pixels8-c ' );
        Asm
          LdR R0, Area
          LdR R1, Start
          LdR R2, Finish
          Sub R0, R0, #1
          Add R3, R0, R1
          Add R4, R0, R2
         (* While Start < Finish do *)
          .Loop1:
          Cmp R2, R3
          BGE .LDone
         (* Temporary := Area[ Start ] *)
          LdRB R5, [ R3 ]
         (* Area[ Start ] := Area[ Finish ] *)
          LdRB R0, [ R4 ]
         (* Area[ Finish  ] := Temporary *)
          StRB R5, [ R4 ], #1
          StRB R0, [ R3 ], #1
         (* Inc( Start ) *)
          Add R1, R1, #1
         (* Dec( Finish ) *)
          Sub R2, R2, #1
          B .Loop1
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
{Untested beta code}
Write( 'Pixels8-d ' );
        Asm
          LdR X0, Area
          LdRSW X1, Start
          LdRSW X2, Finish
          Sub X0, X0, #1
          Add X3, X0, X1
          Add X4, X0, X2
         (* While Start < Finish do *)
          .Loop1:
          Cmp X2, X3
          B.GE .LDone
         (* Temporary := Area[ Start ] *)
          LdRB W5, [ X3 ]
         (* Area[ Start ] := Area[ Finish ] *)
          LdRB W0, [ X4 ]
         (* Area[ Finish  ] := Temporary *)
          StRB W5, [ X4 ], #1
          StRB W0, [ X3 ], #1
         (* Inc( Start ) *)
          Add X1, X1, #1
         (* Dec( Finish ) *)
          Sub X2, X2, #1
          B .Loop1
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'W5' ];
       {$Else}
        Finish := Start + Pred( Size );
        While Start < Finish do
          Begin
            Temporary := Area[ Start ];
            Area[ Start ] := Area[ Finish ];
            Area[ Finish  ] := Temporary;
            Inc( Start );
            Dec( Finish );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reverse_Row finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Pixeled type - Dither fill image.

    This function fills the entire image area with
    a dither pattern.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Pixeled_Type.Dither_Fill_Image( Value: Byte ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither_Fill_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Dither_Fill_Image := Out_Of_Range;
        If Value < 17
          then
            Begin
             { Lock the structure }
              My_Result := Dither_Chart.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Dither_Chart.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Pixels8.' + Title + ': Dither_Chart.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Dither_Fill_Image := My_Result;
                    Exit;
                  End;
             { Perform the fill }
              Dither_Fill_Image := Dither_Fill_Box( 1, 1, X_Area, Y_Area, Dither_Chart.Info[ Value ] );
             { Release the structure }
              My_Result := Dither_Chart.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Dither_Chart.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Pixels8.' + Title + ': Dither_Chart.Release_Fast error', My_Result );
                   {$EndIf}
                    Dither_Fill_Image := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Pixeled type - Dither fill box.

    This function fills the box inside the given
    image area with a dither pattern.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Pixeled_Type.Dither_Fill_Box( X1, Y1, X2, Y2: Integer_Type; Value: Dither_Type ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither_Fill_Box';
      Var
        Row,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the default return code }
        Dither_Fill_Box := Out_Of_Range;
        If X1 > X2
          then
            Swap( X1, X2 );
        If Y1 > Y2
          then
            Swap( Y1, Y2 );
        If ( X1 <= X_Area ) and ( X2 > 0 )
          then
            Begin
             { Perform the fill }
              If X2 > X_Area
                then
                  X2 := X_Area;
              If X1 < 1
                then
                  X1 := 1;
              Dither_Fill_Box := 0;
              For Row := Y1 to Y2 do
                Begin
                  My_Result := Dither_Image_Line( Row, X1, X2, Value );
                  If My_Result <> 0
                    then
                      Dither_Fill_Box := My_Result;
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Pixeled type - Dither Box.

    This function fills the specified
    box area of the image with a
    dithered pattern containing the two
    given colors and at the requested
    percentage amount.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Pixeled_Type.Dither_Box( Left, Top, Right, Bottom: Integer_Type;
                                      Color1, Color2: Image_Element; Amount: Byte ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither_Box';
      Var
        Pattern: Dither_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the pattern }
        Set_Dither_Pattern( Amount, Color1, Color2, Pattern );
       { Fill the box, set return code }
        Dither_Box := Dither_Fill_Box( Left, Top, Right, Bottom, Pattern );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Pixeled type - Get pixels.

    This procedure returns a string of
    pixels from the image area at the
    specified coordinates.

***************************************)

    Procedure Pixeled_Type.Get_Pixels( X, Y: Integer_Type; Var Colors; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Get_Pixels';
      Var
        Data: Dither_Area_Type absolute Colors;
       {$IfDef Optimize}
        Hold: Integer_Type;
       {$EndIf}
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( @Self )
          then
            Begin
              FillChar( Data, Length, #0 );
              If ( Y > 0 ) and ( Y <= Y_Area ) and ( X < X_Area )
                then
                  Begin
                   {$IfNDef Optimize}
                    Count := 1;
                    While X < 1 do
                      Begin
                        Inc( X );
                        Inc( Count );
                        Dec( Length );
                      End;
                    While Pred( Count + Length ) > X_Area do
                      Dec( Length );
                   {$Else}
                    If X < 1
                      then
                        Begin
                          Length := Pred( Length + X );
                          Count := Succ( -X );
                          X := 1;
                        End
                      else
                        Count := 1;
                    Hold := Pred( Count + Length );
                    If Hold > X_Area
                      then
                        Dec( Length, ( Hold - X_Area ) );
                   {$EndIf}
                    If Length > 0
                      then
                        Move( Image_Area^[ Get_Offset( X, Y ) ], Data[ Pred( Count ) ], Length );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Pixeled type - Set pixels.

    This procedure puts the given string
    of pixels into the image area at the
    specified area.

***************************************)

    Procedure Pixeled_Type.Set_Pixels( X, Y: Integer_Type; Var Colors; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Set_Pixels';
      Var
       {$IfDef Optimize}
        Hold: Integer_Type;
       {$EndIf}
        Data: Dither_Area_Type absolute Colors;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( @Self )
          then
            If ( X > 0 ) and ( X <= X_Area ) and ( Y > 0 ) and ( Y <= Y_Area )
              then
                Begin
                 {$IfNDef Optimize}
                  While Pred( X + Length ) > X_Area do
                    Dec( Length );
                 {$Else}
                  Hold := Pred( X + Length );
                  If Hold > X_Area
                    then
                      Dec( Length, ( Hold - X_Area ) );
                 {$EndIf}
                  Move( Data, Image_Area^[ Get_Offset( X, Y ) ], Length );
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Pixeled type - Fill line.

    This procedure fills the specified
    horizontal line with the string of
    pixel colors given.

***************************************)

    Procedure Pixeled_Type.Fill_Line( Left, Right, Row: Integer_Type; Var Fill: Fill_Type );
      Const
        Title = 'Pixeled_Type.Fill_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Right < Left
          then
            Swap( Left, Right );
       { Perform the fill }
        Put_Pixels( Left, Row, Fill, Succ( Right - Left ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Pixeled type - Dither.

    This function fills the specified
    row of the image with either a color
    or dither pattern.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Pixeled_Type.Dither( Row, X1, X2: Integer_Type; Value: Dither_Type ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Out_Of_Range;
        If X1 > X2
          then
            Swap( X1, X2 );
        If ( X2 > 0 ) and ( X1 <= X_Area )
          then
            Begin
              If X1 < 1
                then
                  X1 := 1;
              If X1 > X_Area
                then
                  X1 := X_Area;
             { Perform the dither }
              My_Result := Dither_Image_Line( Row, X1, X2, Value );
            End;
       { Set the return code }
        Dither := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Pixeled type - Dither 3-D.

    This function fills the specified
    row of the given 3-D image with
    either a color or dither pattern at
    the specified depth.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Pixeled_Type.Dither_3D( Row, X1, X2, Z: Integer_Type; Value: Dither_Type ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither_3D';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Out_Of_Range;
        If X1 > X2
          then
            Swap( X1, X2 );
        If ( X2 > 0 ) and ( X1 <= X_Area )
          then
            Begin
              If X1 < 1
                then
                  X1 := 1;
              If X1 > X_Area
                then
                  X1 := X_Area;
             { Perform the dither }
              My_Result := Dither_Image_3D_Line( Row, X1, X2, Z, Value );
            End;
       { Set the return code }
        Dither_3D := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Pixeled type - Clear image column.

    This function clears an entire column of the
    image area, setting the colors to the
    specified one.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Pixeled_Type.Clear_Image_Column( X: Word_Type; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Clear_Image_Column';
      Var
        Where: LongInt;
        My_Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Get_Offset( X, 1 );
        If Where <> Biggest_Integer
          then
            Begin
              For My_Row := 1 to Y_Area do
                Begin
                  Image_Area^[ Where ] := Color;
                  Inc( Where, X_Area );
                End;
             { Set return code }
              Clear_Image_Column := 0;
            End
          else
            Clear_Image_Column := Out_Of_Range;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Pixeled type - Clear image row.

    This function clears an entire row of the
    image area, setting the colors to the given
    value.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Pixeled_Type.Clear_Image_Row( Y: Word_Type; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Clear_Image_Row';
      Var
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Get_Offset( 1, Y );
        If Where <> Biggest_Integer
          then
            Begin
              FillChar( Image_Area^[ Where ], X_Area, Char( Color ) );
             { Set return code }
              Clear_Image_Row := 0;
            End
          else
            Clear_Image_Row := Out_Of_Range;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Scroll image column.

    This procedure scrolls the image at the
    specified column location, in effect
    eliminating that column from the image.

*************************************************)

    Procedure Pixeled_Type.Scroll_Image_Column( Column, Row_Limit: Word_Type; Background: Image_Element );
      Const
        Title = 'Pixeled_Type.Scroll_Image_Column';
      Var
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Column < X_Area
          then
            Begin
              Where := Get_Offset( Column, 1 );
              If Where <> Biggest_Integer
                then
                  Internal_Scroll( Image_Area^, Where, X_Area - Column, Row_Limit, X_Area, Background );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Scroll image row.

    This procedure scrolls the selected row of
    pixels out of the image, in effect eliminating
    the selected row of pixels.

*************************************************)

    Procedure Pixeled_Type.Scroll_Image_Row( Row, Row_Limit: Word_Type; Background: Image_Element );
      Const
        Title = 'Pixeled_Type.Scroll_Image_Row';
      Var
        Where: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Row < Y_Area
          then
            Begin
              Where := Get_Offset( 1, Row );
              If Where <> Biggest_Integer
                then
                  Move( Image_Area^[ Where + X_Area ], Image_Area^[ Where ], ( Row_Limit - Row ) * X_Area );
              Where := Get_Offset( 1, Row_Limit );
              If Where <> Biggest_Integer
                then
                  FillChar( Image_Area^[ Where ], X_Area, Char( Background ) );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Fill 3-D line.

    This procedure writes a series of pixels to
    the image horizontally at the given location
    and depth in the image area.

*************************************************)

    Procedure Pixeled_Type.Fill_3D_Line( Left, Right, Row: Integer_Type; Depth: Integer; Var Fill: Fill_Type );
      Const
        Title = 'Pixeled_Type.Fill_3D_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the parameters }
        If Right < Left
          then
            Swap( Right, Left );
       { Fill the line }
        Put_3D_Pixels( Left, Row, Depth, Fill, Succ( Right - Left ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Pixeled type - Dither image line.

    This function puts a row of the dithered
    pattern on the image at the specifed location.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Pixeled_Type.Dither_Image_Line( Row, X1, X2: Integer_Type; Value: Dither_Type ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither_Image_Line';
      Var
        Where: LongInt;
        Dither_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Dither_Image_Line := Out_Of_Range;
        If ( Row > 0 ) and ( Row <= Y_Area )
          then
            Begin
              Dither_Fill( Dither_Area, Row, Value, { Maximum_Width } Succ( X_Area ) );
              Where := Get_Offset( X1, Row );
              If Where <> Biggest_Integer
                then
                  Begin
                    Move( Dither_Area[ X1 ], Image_Area^[ Where ], Succ( X2 - X1 ) );
                   { Set the return value }
                    Dither_Image_Line := 0;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Pixeled type - Dither image 3-D line.

    This function puts a row of the dithered
    pattern on the image at the specifed location
    and depth.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Pixeled_Type.Dither_Image_3D_Line( Row, X1, X2, Z: Integer_Type; Value: Dither_Type ): Integer_Type;
      Const
        Title = 'Pixeled_Type.Dither_Image_3D_Line';
      Var
        Dither_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Dither_Image_3D_Line := Out_Of_Range;
        If ( Row > 0 ) and ( Row <= Y_Area )
          then
            Begin
             { Attempt to do the columns }
              Dither_Fill( Dither_Area, Row, Value, Succ( X_Area ) );
              Internal_3D_Horizontal_Fill_Line( X1, Row, Z, Succ( X2 - X1 ), Dither_Area[ X1 ] );
             { Set the return code }
              Dither_Image_3D_Line := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Pixeled type - Put pixels.

    This procedure either puts a single
    row of color on the image or a
    dither pattern depending on the
    supplied value and the dithering
    mode.

***************************************)

    Procedure Pixeled_Type.Put_Pixels( X, Y: Integer_Type; Var Fill: Fill_Type; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Put_Pixels';
     {$IfDef Optimize}
      Var
        Hold: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Y > 0
          then
            Begin
             {$IfDef Optimize}
              If X < 1
                then
                  Begin
                    Length := Pred( Length + X );
                    X := 1;
                  End;
             {$Else}
              While X < 1 do
                Begin
                  Inc( X );
                  Dec( Length );
                End;
             {$EndIf}
              If ( X <= X_Area ) and ( Y > 0 ) and ( Y <= Y_Area ) and ( Length > 0 )
                then
                  Begin
                   {$IfDef Optimize}
                    Hold := Pred( X + Length );
                    If Hold > X_Area
                      then
                        Dec( Length, ( Hold - X_Area ) );
                   {$Else}
                    While Pred( X + Length ) > X_Area do
                      Dec( Length );
                   {$EndIf}
                    If Length > 0
                      then
                        If Fill.Filling_BitMap = Nil
                          then
                            If ( not Dithering ) or ( Fill.Filling_Color > 16 )
                              then
                                FillChar( Image_Area^[ Get_Offset( X, Y ) ], Length, Fill.Filling_Color )
                              else
                                Dither_Put_Pixels( X, Y, Fill.Filling_Color, Length )
                          else
                            Image_Fill_Pixels( X, Y, Fill, Length );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Put 3-D pixels.

    This procedure either puts a single row of
    color on the image at the specified depth, or
    a dither pattern depending on the supplied
    value and the dithering mode.

*************************************************)

    Procedure Pixeled_Type.Put_3D_Pixels( X, Y: Integer_Type; Depth: Integer; Var Fill: Fill_Type; Length: Integer_Type );
      Const
        Title = 'Pixeled_Type.Put_3D_Pixels';
      Var
       {$IfDef Optimize}
        Hold: Integer_Type;
       {$EndIf}
        Indexer: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Y > 0 ) and ( Length > 0 )
          then
            Begin
             {$IfDef Optimize}
              If X < 1
                then
                  Begin
                    Length := Pred( Length + X );
                    X := 1;
                  End;
             {$Else}
              While X < 1 do
                Begin
                  Inc( X );
                  Dec( Length );
                End;
             {$EndIf}
              If ( X <= X_Area ) and ( Y > 0 ) and ( Y <= Y_Area )
                then
                  Begin
                   {$IfDef Optimize}
                    Hold := Pred( X + Length );
                    If Hold > X_Area
                      then
                        Dec( Length, ( Hold - X_Area ) );
                   {$Else}
                    While Pred( X + Length ) > X_Area do
                      Dec( Length );
                   {$EndIf}
                    If Fill.Filling_BitMap = Nil
                      then
                        If ( not Dithering ) or ( Fill.Filling_Color > 16 )
                          then
                            Begin
                              If Length > 0
                                then
                                 { 64 bit version of FreePascal has a compiler bug }
                                 {$IfDef FreePascal}
                                  Begin
                                    Indexer := 0;
                                    While Indexer < Length do
                                      Begin
                                        Internal_Put_3D_Pixel( X + Indexer, Y, Depth, Fill.Filling_Color );
                                        Inc( Indexer );
                                      End;
                                  End;
                                 {$Else}
                                  For Indexer := 0 to Pred( Length ) do
                                    Internal_Put_3D_Pixel( X + Indexer, Y, Depth, Fill.Filling_Color );
                                 {$EndIf}
                            End
                          else
                            Dither_Put_3D_Pixels( X, Y, Depth, Fill, Length )
                      else
                        Image_Fill_3D_Pixels( X, Y, Depth, Fill, Length );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Dither put pixels.

    This procedure puts a row of the specifed
    color or the corresponding dither pattern
    from the dither chart on the image.

*************************************************)

    Procedure Pixeled_Type.Dither_Put_Pixels( X, Y: Integer_Type; Color: Image_Element; Length: Word_Type );
      Const
        Title = 'Pixeled_Type.Dither_Put_Pixels';
      Var
        My_Result: Integer_Type;
        Work_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Dither_Chart.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Dither_Chart.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Dither_Chart.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Perform the fill }
        Dither_Fill( Work_Area, Y, Dither_Chart.Info[ Color ], { Maximum_Width } Succ( X_Area ) );
       { Release the structure }
        My_Result := Dither_Chart.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Dither_Chart.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Dither_Chart.Release_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
        Move( Work_Area[ X ], Image_Area^[ Get_Offset( X, Y ) ], Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Dither put 3-D pixels.

    This procedure puts a row of the specifed
    color or the corresponding dither pattern
    from the dither chart on the image at the
    specified depth.

*************************************************)

    Procedure Pixeled_Type.Dither_Put_3D_Pixels( X, Y: Integer_Type; Depth: Integer; Var Fill: Fill_Type; Length: Word_Type );
      Const
        Title = 'Pixeled_Type.Dither_Put_3D_Pixels';
      Var
        Counter: Word_Type;
        My_Result: Integer_Type;
        Work_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Dither_Chart.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Dither_Chart.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Dither_Chart.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
        Dither_Fill( Work_Area, Y, Dither_Chart.Info[ Fill.Filling_Color ], { Maximum_Width } Succ( X_Area ) );
        My_Result := Dither_Chart.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Dither_Chart.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.' + Title + ': Dither_Chart.Release_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { 64 bit version of FreePascal has a compiler bug }
       {$IfDef FreePascal}
        Counter := 0;
        While Counter < Length do
          Begin
            Internal_Plot_3D_Pixel( X + Counter, Y, Depth, Work_Area[ X + Counter ] );
            Inc( Counter );
          End;
       {$Else}
        For Counter := 0 to Pred( Length ) do
          Internal_Plot_3D_Pixel( X + Counter, Y, Depth, Work_Area[ X + Counter ] );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Image fill pixels.

    This procedure writes a line of the fill
    bitmap onto the image at the specifed
    coordinates.

*************************************************)

    Procedure Pixeled_Type.Image_Fill_Pixels( X, Y: Integer; Var Fill: Fill_Type; Length: Word );
      Const
        Title = 'Pixeled_Type.Image_Fill_Pixels';
      Var
        My_Result: Integer_Type;
        Work_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the fill pattern }
        My_Result := Dither_BitMap_Fill( Work_Area, Y, Fill.Filling_Bitmap, Succ( X_Area ) );
       { Fill the image }
        Move( Work_Area[ X ], Image_Area^[ Get_Offset( X, Y ) ], Length );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Image fill 3-D pixels.

    This procedure writes a line of the fill
    bitmap onto the image at the specifed
    coordinates and depth.

*************************************************)

    Procedure Pixeled_Type.Image_Fill_3D_Pixels( X, Y, Z: Integer; Var Fill: Fill_Type; Length: Word );
      Const
        Title = 'Pixeled_Type.Image_Fill_3D_Pixels';
      Var
        My_Result: Integer_Type;
        Work_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the fill pattern }
        My_Result := Dither_BitMap_Fill( Work_Area, Y, Fill.Filling_Bitmap, Succ( X_Area ) );
       { Fill the line }
        If My_Result = 0
          then
            Internal_3D_Horizontal_Fill_Line( X, Y, Z, Work_Area[ X ], Length );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Internal copy image.

    this procedure makes a copy of the first image
    onto the second at the origin, but has no
    error checking.

*************************************************)

    Procedure Pixeled_Type.Internal_Copy_Image( Left, Top, Right, Bottom: LongInt; Var New_Image: Image_Type );
      Const
        Title = 'Pixeled_Type.Internal_Copy_Image';
      Var
        My_Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For My_Row := 1 to Succ( Bottom - Top ) do
          Begin
            Copy_Pixels( @Self, Left, Top, @New_Image, 1, My_Row, Succ( Right - Left ) );
            Inc( Top );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Internal flip image.

    this procedure turns the image upside down
    with no error checking.

*************************************************)

    Procedure Pixeled_Type.Internal_Flip_Image;
      Const
        Title = 'Pixeled_Type.Internal_Flip_Image';
      Var
        Start_Point,
        Finish_Point: LongInt;
        Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Start_Point := Get_Offset( 1, 1 );
        Finish_Point := Get_Offset( 1, Y_Area );
        For Row := 1 to ( Y_Area div 2 ) do
          Begin
            Exchange( Image_Area^[ Start_Point ], Image_Area^[ Finish_Point ], X_Area );
            Inc( Start_Point, X_Area );
            Dec( Finish_Point, X_Area );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Pixeled type - Internal reverse image.

    This procedure reverses the image with no
    error checking.

*************************************************)

    Procedure Pixeled_Type.Internal_Reverse_Image;
      Const
        Title = 'Pixeled_Type.Internal_Reverse_Image';
      Var
        Where: LongInt;
        Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Get_Offset( 1, 1 );
        For Row := 1 to Y_Area do
          Begin
            Reverse_Row( Image_Area^, Where, X_Area );
            Inc( Where, X_Area );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure disposes of the unit
    structures.

***************************************)

    Procedure Uninitialize; Far;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef PTrace}
        WriteOut( 'Pixels8.Uninitialize starting' );
       {$EndIf}
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfNDef SpeedPascal}
        If ErrorAddr <> Nil
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'Pixels8.Uninitialize dropping through', ExitCode );
             {$EndIf}
              Exit;
            End;
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Dither_Chart.Finish;
        My_Result := Dither_Chart.Get_Error_Code;
       {$Else}
        Dither_Chart.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: Dither_Chart.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Pixels8.Uninitialize: Dither_Chart.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Pixels8.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure starts up the local
    global variables and structures.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Set up the dither chart for use }
        Dither_Chart.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'Pixels8.Initialize: Dither_Chart.Initialize error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Dither_Chart.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Pixels8.Main_Start: Dither_Chart.Initialize error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Pixels8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Pixels8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Pixels8 started' );
   {$EndIf}
  End.


