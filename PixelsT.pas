(*****************************************************************************

  Pixels TrueColor
    Unit version 1.44

  This unit is maintains the dithering routines needed by the Images unit.

  Features:
    Most all of the dithering routines are included in here.
    Many of the image pixel handling routines are here also.

  Warning!
    Debugging and altering of the assembler code should only be attempted by
      experienced assembler programmers.

  Versions:
    1.0  - Derived from Pixels.
    1.1  - Updated for alpha channel support.
    1.2  - Updated code to handle errors better.
    1.3  - Updated code to support Free Pascal compiler.
    1.21 - Updated code to use Trace unit and new Semaphore routines.
    1.3  - Updated code for Delphi and Windows64.
    1.31 - Updated code in Set_Fill_Bitmap.
    1.32 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.33 - Updated code for faster performance.
    1.4  - Exported procedure & fixed errors.
    1.41 - Updated code for tracing.
    1.42 - Moved routine to MiscBase from this unit to reduce code size.
    1.43 - Additional tweaks for speed and size.
    1.44 - Minor tweaks.

  Authors:
    Paul Renaud - 2015-2023, 2000-2003, 1997, 1996, 1992.

  Dedication:
    To my college professor Dr. Garlick.

  Compilers:
    Speed Pascal/2 versions 1.5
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

  You should have received a copy of the GNU General Public License
  along with this program; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit PixelsT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgCoreT,
      ImgBaseT,
      ImgSprtT,
      MiscBase,
      Semaphor;

    Type
     { Defines the fill type }
      Fill_Type = Object( Semaphore_Object_Type )
                    Filling_Bitmap: Image_Pointer_Type;
                    Filling_Color: Image_Element;
                    Constructor Start( Var My_Result: LongInt );
                   {$IfDef FreePascal}
                    Destructor Finish;
                   {$Else}
                    Destructor Finish( Var My_Result: LongInt );
                   {$EndIf}
                    Function Get_Fill_Color: Image_Element;
                    Function Set_Fill_Bitmap( Var Bitmap: Image_Type ): LongInt;
                    Function Set_Fill_Color( Color: Image_Element ): LongInt;
                   Private
                    Procedure Unset_Bitmap( Var My_Result: LongInt );
                  End;

     { Defines the pixel draw type }
      Pixeled_Type = Object( Image_Type )
                       Function  Clear_Image_Column( X: Word_Type; Color: Image_Element ): LongInt;
                       Function  Clear_Image_Row( Y: Word_Type; Color: Image_Element ): LongInt;
                       Function  Dither( Row, X1, X2: LongInt; Color: Image_Element ): LongInt;
                       Function  Dither_3D( Row, X1, X2: LongInt; Const Z: Single; Color: Image_Element ): LongInt;
                       Procedure Fill_3D_Line( Left, Right, Row: LongInt; Const Depth: Single; Var Fill: Fill_Type );
                       Procedure Fill_Line( Left, Right, Row: LongInt; Var Fill: Fill_Type );
                       Procedure Get_Pixels( X, Y: LongInt; Var Colors; Length: LongInt );
                       Procedure Internal_Copy_Image( Left, Top, Right, Bottom: LongInt; Var New_Image: Image_Type );
                       Procedure Internal_Flip_Image;
                       Procedure Internal_Reverse_Image;
                       Procedure Scroll_Image_Column( Column, Row_Limit: Word_Type; Background: Image_Element );
                       Procedure Scroll_Image_Row( Row, Row_Limit: Word_Type; Background: Image_Element );
                       Procedure Set_Pixels( X, Y: LongInt; Var Colors; Length: LongInt );
                      Private
                       Function  Dither_Image_3D_Line( Row, X1, X2: LongInt; Const Z: Single; Color: Image_Element ): LongInt;
                       Function  Dither_Image_Line( Row, X1, X2: LongInt; Color: Image_Element ): LongInt;
                       Procedure Image_Fill_3D_Pixels( X, Y: LongInt; Const Z: Single;
                                                       Var Fill: Fill_Type; Length: Word_Type );
                       Procedure Image_Fill_Pixels( X, Y: LongInt; Var Fill: Fill_Type; Length: Word_Type );
                       Procedure Put_3D_Pixels( X, Y: LongInt; Const Depth: Single; Var Fill: Fill_Type; Length: LongInt );
                       Procedure Put_Pixels( X, Y: LongInt; Var Fill: Fill_Type; Length: LongInt );
                     End;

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

    Const
     { Defines extended error codes }
      Bad_Result = 1000;

    Type
     { Defines a temporary work area for dithering - DO NOT CHANGE! }
      Dither_Area_Type = packed Array[ 0 .. Maximum_Width ] of Image_Element;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Fill type - Start.

    This routine starts up the fill type
    structure and sets everything to
    it's initial value.

***************************************)

    Constructor Fill_Type.Start( Var My_Result: LongInt );
      Const
        Title = 'Fill_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the base structure }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PixelsT.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Filling_Color := Zero_Pixel;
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
        My_Result: LongInt;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the base structure }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PixelsT.' + Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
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
              Error_Dialog( 'PixelsT.' + Title + ': Unset_Bitmap error', My_Result );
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

    Procedure Fill_Type.Unset_Bitmap( Var My_Result: LongInt );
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
             { Dispose of the memory }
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

    Function Fill_Type.Set_Fill_Color( Color: Image_Element ): LongInt;
      Const
        Title = 'Fill_Type.Set_Fill_Color';
      Var
        My_Result: LongInt;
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
              Error_Dialog( 'PixelsT.' + Title + ': Reserve_Fast error', My_Result );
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
              Error_Dialog( 'PixelsT.' + Title + ': Release_Fast error', My_Result );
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
        My_Result: LongInt;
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
                    Error_Dialog( 'PixelsT.' + Title + ': Filling_Bitmap.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Get_Fill_Color := Zero_Pixel;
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
                    Error_Dialog( 'PixelsT.' + Title + ': Filling_Bitmap.Release_Fast error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Fill type - Set fill bitmap.

    This function attempts to make a copy of the
    supplied bitmap and set it up as the fill
    bitmap.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Fill_Type.Set_Fill_Bitmap( Var Bitmap: Image_Type ): LongInt;
      Const
        Title = 'Fill_Type.Set_Fill_Bitmap';
      Var
        Amount,
        My_Result: LongInt;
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
              Error_Dialog( 'PixelsT.' + Title + ': Reserve_With_Fast error', My_Result );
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
                   { Start the bitmap }
                    Filling_Bitmap^.Start( Bitmap.X_Area, Bitmap.Y_Area, 0, My_Result );
                    If My_Result = 0
                      then
                        Begin
                         { Fill the bitmap }
                          Amount := ( Bitmap.X_Area * Bitmap.Y_Area ) * SizeOf( Image_Element );
                          Move( Bitmap.Image_Area^, Filling_Bitmap^.Image_Area^, Amount )
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Filling_Bitmap.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'PixelsT.' + Title + ': Filling_Bitmap.Start error', My_Result );
                         {$EndIf}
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
                    Error_Dialog( 'PixelsT.' + Title + ': Memory allocation error', My_Result );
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
              Error_Dialog( 'PixelsT.' + Title + ': Release_Fast error', My_Result );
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
              Error_Dialog( 'PixelsT.' + Title + ': Bitmap.Release_Fast error', My_Result );
             {$EndIf}
              Set_Fill_Bitmap := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dither bitmap fill.

    This function fills the given work
    area with  the dither bitmap
    information.  It returns  zero if
    successful, otherwise an error code.

***************************************)

    Function Dither_Bitmap_Fill( Var Dither_Area: Dither_Area_Type; X: LongInt;
                                 Bitmap: Pointer; X_Limit: Word_Type ): LongInt;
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
       { Perform adjustments }
        With Image_Type( BitMap^ ) do
          Begin
            Row := Succ( X mod Y_Area );
            Amount := X_Area;
            Where := Get_Offset( 1, Row );
          End;
        If Where <> Biggest_Integer
          then
            Begin
             { Copy the bitmap }
              Move( Image_Type( Bitmap^ ).Image_Area^[ Where ], Dither_Area, Amount * SizeOf( Image_Element ) );
              Fast_Duplicate( Dither_Area, Dither_Area[ Amount ], ( X_Limit - Amount ) * SizeOf( Image_Element ) );
             { Set the return code }
              Dither_Bitmap_Fill := 0;
            End
          else
            Dither_Bitmap_Fill := Out_Of_Range;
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

    Procedure Copy_Pixels( Image1: Pointer; Column1, Row1: LongInt; Image2: Pointer; Column2, Row2, Amount: LongInt );
      Var
        Area1,
        Area2: DImage_Type_Pointer;
       {$IfDef Optimize}
        Hold,
       {$EndIf}
        Where1,
        Where2: LongInt;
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
                  Move( Area1^[ Where1 ], Area2^[ Where2 + Pred( Count ) ], Amount * SizeOf( Image_Element ) );
             {$EndIf} {Faster}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Copy_Pixels: Invalid images error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PixelsT.Copy_Pixels: Invalid images error', Invalid_Pointer );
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

    Procedure Internal_Scroll( Var Area: DImage_Type; Where, Amount, Row_Limit,
                               Line_Offset: Word_Type; Background: Image_Element );
      Var
        My_Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll starting' );
       {$EndIf}
        For My_Row := 1 to Row_Limit do
          Begin
            Move( Area[ Succ( Where ) ], Area[ Where ], Amount * SizeOf( Image_Element ) );
            Area[ Where + Amount ] := Background;
            Inc( Where, Line_Offset );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Scroll finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Reverse row.

    This procedure reverses a row of an
    image.

***************************************)

    Procedure Reverse_Row( Var Area: DImage_Type; Start: LongInt; Size: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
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

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Pixeled type - Get pixels.

    This procedure returns a string of
    pixels from the image area at the
    specified coordinates.

***************************************)

    Procedure Pixeled_Type.Get_Pixels( X, Y: LongInt; Var Colors; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Get_Pixels';
      Var
        Data: Dither_Area_Type absolute Colors;
       {$IfDef Optimize}
        Hold: LongInt;
       {$EndIf}
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( @Self )
          then
            Begin
              FillChar( Data, Length * SizeOf( Image_Element ), #0 );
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
                        Move( Image_Area^[ Get_Offset( X, Y ) ], Data[ Pred( Count ) ], Length * SizeOf( Image_Element ) );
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

    Procedure Pixeled_Type.Set_Pixels( X, Y: LongInt; Var Colors; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Set_Pixels';
      Var
        Data: Dither_Area_Type absolute Colors;
       {$IfDef Optimize}
        Hold: LongInt;
       {$EndIf}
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
                  Move( Data, Image_Area^[ Get_Offset( X, Y ) ], Length * SizeOf( Image_Element ) );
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

    Procedure Pixeled_Type.Fill_Line( Left, Right, Row: LongInt; Var Fill: Fill_Type );
      Const
        Title = 'Pixeled_Type.Fill_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Right < Left
          then
            SwapLongIntegers( Left, Right );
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

    Function Pixeled_Type.Dither( Row, X1, X2: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Pixeled_Type.Dither';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Out_Of_Range;
        If X1 > X2
          then
            SwapLongIntegers( X1, X2 );
        If ( X2 > 0 ) and ( X1 <= X_Area )
          then
            Begin
              If X1 < 1
                then
                  X1 := 1;
              If X1 > X_Area
                then
                  X1 := X_Area;
              My_Result := Dither_Image_Line( Row, X1, X2, Color );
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

    Function Pixeled_Type.Dither_3D( Row, X1, X2: LongInt; Const Z: Single; Color: Image_Element ): LongInt;
      Const
        Title = 'Pixeled_Type.Dither_3D';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Out_Of_Range;
        If X1 > X2
          then
            SwapLongIntegers( X1, X2 );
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
              My_Result := Dither_Image_3D_Line( Row, X1, X2, Z, Color );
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

    Function Pixeled_Type.Clear_Image_Column( X: Word_Type; Color: Image_Element ): LongInt;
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
    value.   It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Pixeled_Type.Clear_Image_Row( Y: Word_Type; Color: Image_Element ): LongInt;
      Const
        Title = 'Pixeled_Type.Clear_Image_Row';
      Var
        Where: LongInt;
        My_Row: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Get_Offset( 1, Y );
        If Where <> Biggest_Integer
          then
            Begin
              For My_Row := 1 to X_Area do
                Begin
                  Image_Area^[ Where ] := Color;
                  Inc( Where );
                End;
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
        My_Column: Word_Type;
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
                  Move( Image_Area^[ Where + X_Area ], Image_Area^[ Where ],
                        ( Row_Limit - Row ) * X_Area * SizeOf( Image_Element ) );
              Where := Get_Offset( 1, Row_Limit );
              If Where <> Biggest_Integer
                then
                  For My_Column := 1 to X_Area do
                    Begin
                      Image_Area^[ Where ] := Background;
                      Inc( Where );
                    End;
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

    Procedure Pixeled_Type.Fill_3D_Line( Left, Right, Row: LongInt; Const Depth: Single; Var Fill: Fill_Type );
      Const
        Title = 'Pixeled_Type.Fill_3D_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Right < Left
          then
            SwapLongIntegers( Right, Left );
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

    Function Pixeled_Type.Dither_Image_Line( Row, X1, X2: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Pixeled_Type.Dither_Image_Line';
      Var
        Where: LongInt;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Dither_Image_Line := Out_Of_Range;
        If ( Row > 0 ) and ( Row <= Y_Area )
          then
            Begin
              Where := Get_Offset( X1, Row );
              If Where <> Biggest_Integer
                then
                  Begin
                    For Count := 1 to Succ( X2 - X1 ) do
                      Begin
                        Image_Area^[ Where ] := Color;
                        Inc( Where );
                      End;
                   { Set return code }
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

    Function Pixeled_Type.Dither_Image_3D_Line( Row, X1, X2: LongInt; Const Z: Single; Color: Image_Element ): LongInt;
      Const
        Title = 'Pixeled_Type.Dither_Image_3D_Line';
      Var
        Column: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Row > 0 ) and ( Row <= Y_Area )
          then
            Begin
             { Attempt to do the columns }
              For Column := X1 to X2 do
                Internal_Put_3D_Pixel( Column, Row, Z, Color );
             { Set the return code }
              Dither_Image_3D_Line := 0;
            End
          else
            Dither_Image_3D_Line := Out_Of_Range;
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

    Procedure Pixeled_Type.Put_Pixels( X, Y: LongInt; Var Fill: Fill_Type; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Put_Pixels';
    {$IfDef Optimize}
      Var
        Hold: LongInt;
    {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Y > 0
          then
            Begin
             {$IfNDef Optimize}
              While X < 1 do
                Begin
                  Inc( X );
                  Dec( Length );
                End;
             {$Else}
              If X < 1
                then
                  Begin
                    Length := Pred( Length + X );
                    X := 1;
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
                            Internal_Draw_Horizontal_Line( X, Y, Length, Fill.Filling_Color )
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

    Procedure Pixeled_Type.Put_3D_Pixels( X, Y: LongInt; Const Depth: Single; Var Fill: Fill_Type; Length: LongInt );
      Const
        Title = 'Pixeled_Type.Put_3D_Pixels';
     {$IfDef Optimize}
      Var
        Hold: LongInt;
     {$EndIf}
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
             {Else}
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
                    If Fill.Filling_BitMap <> Nil
                      then
                        Image_Fill_3D_Pixels( X, Y, Depth, Fill, Length )
                      else
                        If Length > 0
                          then
                            Internal_Draw_3D_Line( X, Y, Depth, X + Pred( Length ), Y, Depth, Fill.Filling_Color );
                  End;
            End;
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

    Procedure Pixeled_Type.Image_Fill_Pixels( X, Y: LongInt; Var Fill: Fill_Type; Length: Word_Type );
      Const
        Title = 'Pixeled_Type.Image_Fill_Pixels';
      Var
        My_Result: LongInt;
        Work_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Dither_BitMap_Fill( Work_Area, Y, Fill.Filling_Bitmap, Succ( X_Area ) );
        Move( Work_Area[ X ], Image_Area^[ Get_Offset( X, Y ) ], Length * SizeOf( Image_Element ) );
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

    Procedure Pixeled_Type.Image_Fill_3D_Pixels( X, Y: LongInt; Const Z: Single; Var Fill: Fill_Type; Length: Word_Type );
      Const
        Title = 'Pixeled_Type.Image_Fill_3D_Pixels';
      Var
        My_Result: LongInt;
        Work_Area: Dither_Area_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Dither_BitMap_Fill( Work_Area, Y, Fill.Filling_Bitmap, Succ( X_Area ) );
        If My_Result = 0
          then
            Internal_3D_Horizontal_Fill_Line( X, Y, Z, Length, Work_Area[ X ] );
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
        My_Row: LongInt;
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
            Exchange( Image_Area^[ Start_Point ], Image_Area^[ Finish_Point ], X_Area * SizeOf( Image_Element ) );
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

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PixelsT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PixelsT initialized' );
   {$EndIf}
  End.


