(*****************************************************************************

  Screen Base TrueColor
    Unit version 1.52

  This unit contains shared information and defines the screen basic data
  structure.

  Features:
    Defines the rudementary data structure for the screen system.

  Versions
    1.00 - derived from ScrnBase.
    1.10 - Updated code for Alpha channel and better circles.
    1.11 - Minor update to sync with ScrnBseT.
    1.20 - Updated code to support Free Pascal compiler.
    1.30 - Updated code to use Trace unit, new semaphore routines and other
           enhancements.
    1.40 - Updated code for Delphi and Windows64.
    1.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.42 - Small updates to increase performance.
    1.50 - Updated code to handle larger ellipses/arcs.
    1.51 - Updated code for tracing.
    1.52 - Minor updates to reduce code size and consolidation.

  Authors:
    Paul Renaud - 2015-2022, 2002-2003, 1999-2000, 1996, 1992.

  Dedication
    To Mary: Queen of heaven.

  Compilers:
    Speed Pascal/2 versions 1.51+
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

Unit ScrnBseT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgBase,
      ImgBaseT,
      ImgCoreT,
      ImgSprtT;

    Type
     { Defines screen type pointer }
      Screen_Type_Pointer = ^Screen_Type;

     { Defines the screen type }
      Screen_Type = Object( Image_Type )
                      Background_Color: Image_Element;
                      Constructor Start( Width, Height: Word; Data: Pointer; Var My_Result: LongInt );
                     {$IfDef FreePascal}
                      Destructor Finish; virtual;
                     {$Else}
                      Destructor Finish( Var My_Result: LongInt ); virtual;
                     {$EndIf}
                      Function  Clear_Screen: LongInt;
                      Procedure Draw_Filled_Ellipse( CX, CY, X_Radius, Y_Radius: LongInt; Color: Image_Element );
                      Function  Draw_Horizontal_Line( Left, Top, Right: LongInt; Color: Image_Element ): LongInt; virtual;
                      Function  Exchange_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt; virtual;
                      Procedure Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data );
                      Function  Get_Image( Column, Row: Word; Var Image: Image_Type ): LongInt;
                      Procedure Internal_Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Image_Element ); virtual;
                      Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                         Var Data: Quick_Object ); virtual;
                      Procedure Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data ); virtual;
                      Function  Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): LongInt; virtual;
                      Function  Put_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt; virtual;
                      Function  Quick_Replace_Image( Var Last_Data: Quick_Object ): LongInt;
                      Function  Set_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt; virtual;
                     { These hold palette specific routines }
                      Function  Fade_Screen_To_Color( Time: LongInt; Color: Image_Element ): LongInt; virtual;
                      Function  Find_Color( Color: Image_Element ): Image_Element; virtual;
                      Function  Internal_Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element; virtual;
                      Function  Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element; virtual;
                      Function  Release_Palette: LongInt; virtual;
                      Function  Reserve_Palette: LongInt; virtual;
                      Function  Reverse_Screen_Fade( Time: LongInt ): LongInt; virtual;
                      Function  Seperate_Color( Color: Image_Element; Var Red, Blue, Green, Alpha: Byte ): LongInt; virtual;
                      Function  Set_The_Palette: LongInt; virtual;
                     Private
                      Function Line_Backward_Short( X, Y, A, B: LongInt; Color: Image_Element ): LongInt;
                      Function Line_Forward_Short( X, Y, A, B: LongInt; Color: Image_Element ): LongInt;
                    End;

     { Defines the extended quick stack structure }
      Quick_Stacking_Type = Object( Quick_Stack_Type )
                              Function Pop: LongInt;
                              Function Pop_All: LongInt;
                              Function Push( Image: Pointer; Left, Top: LongInt ): LongInt;
                            End;

    Var
     { Defines the screen structure }
      Screen: ^Screen_Type;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MemLock,
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Defines the internal image identifier }
      Identifier = 116;

     { extra error codes }
      Invalid_Call = 1001;
      Stack_Empty = 1002;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Screen type - Start.

    This method starts the screen type
    and sets everything to default
    values.

***************************************)

    Constructor Screen_Type.Start( Width, Height: Word; Data: Pointer; Var My_Result: LongInt );
      Const
        Title = 'Screen_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the base object }
        Image_Type.Start2( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Type.Start2 error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Image_Type.Start2 error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the variables }
        X_Area := Width;
        Y_Area := Height;
        Image_Area := Data;
        Identity := Identifier;
        Background_Color := Zero_Pixel;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Screen type - Finish.

    This method disposes of the screen
    structure and sets the screen to
    invalid.

***************************************)

    Destructor Screen_Type.Finish;
     {$IfDef FreePascal}
      Var
        My_Result: LongInt;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Finish starting' );
       {$EndIf}
       { Uninitialize the base object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf} {FP}
        If My_Result = 0
          then
            Identity := Succ( Identifier );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Type.Finish finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Screen type - Clear screen.

    This function clears the screen or
    fills it with the background color.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Screen_Type.Clear_Screen: LongInt;
      Const
        Title = 'Screen_Type.Clear_Screen';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Clear_Screen := My_Result;
              Exit;
            End;
        Try
         { Fill the screen with background color }
          Internal_Fill_Image( Background_Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Clear_Screen := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Screen type - Get image.

    This function attempts to get the
    image from the screen and return it.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Screen_Type.Get_Image( Column, Row: Word; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Screen_Type.Get_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Get_Image := My_Result;
              Exit;
            End;
        Try
         { Adjust the parameters }
          Inc( Column );
          If Column > X_Area
            then
              Column := X_Area;
          If Row > Y_Area
             then
               Row := Y_Area;
         { Capture the image }
          Internal_Get_Image( Column, Row, Image );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the screen structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Get_Image := My_Result;
       { Release the image structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Get_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Screen type - Put image.

    This function attempts to put a copy
    of the given image on the screen at
    the specified location.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Screen_Type.Put_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Screen_Type.Put_Image';
      Var
        Right,
        Bottom,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
              Exit;
            End;
        Try
         { Adjust parameters }
          Inc( Left );
          Right := Pred( Left + Image.X_Area );
          Bottom := Pred( Top + Image.Y_Area );
         { If inside, capture the image }
          If ( Right >= 0 ) and ( Left <= X_Area ) and ( Top <= Y_Area ) and ( Bottom >= 0 )
            then
              Internal_Put_Image( Left, Top, Image );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the screen structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Put_Image := My_Result;
       { Release the image structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Screen type - Set image.

    This function attempts to put a copy
    of the given image on the screen at
    the specified location.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Screen_Type.Set_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Screen_Type.Set_Image';
      Var
        Right,
        Bottom,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, ' starting' );
       {$EndIf}
       { Lock the strutures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
              Exit;
            End;
        Try
         { Adjust the parameters }
          Inc( Left );
          Right := Pred( Left + Image.X_Area );
          Bottom := Pred( Top + Image.Y_Area );
         { If Inside, set the new image }
          If ( Right >= 0 ) and ( Left <= X_Area ) and ( Top <= Y_Area ) and ( Bottom >= 0 )
            then
              Internal_Set_Image( Left, Top, Image );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the screen structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Image := My_Result;
       { Release the image structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Screen type - Exchange image.

    This function attempts to exchange the given
    image with the screen image for easy
    animation.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Screen_Type.Exchange_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Screen_Type.Exchange_Image';
      Var
        Right,
        Bottom,
        My_Result: LongInt;
        Data: Quick_Object;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
              Exit;
            End;
        Try
         { Adjust the parameters }
          Inc( Left );
          Right := Pred( Left + Image.X_Area );
          Bottom := Pred( Top + Image.Y_Area );
         { If inside, exchange the images }
          If ( Right >= 0 ) and ( Left <= X_Area ) and ( Top <= Y_Area ) and ( Bottom >= 0 )
            then
              Begin
                Data.Start;
                Internal_Exchange_Image( Left, Top, Image, Data );
                Data.Finish;
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the screen structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Exchange_Image := My_Result;
       { Release the image structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Screen type - Quick replace image.

    This function quickly replaces the image that
    was previously exchanged to eliminate the
    extra calculations that might be needed.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Screen_Type.Quick_Replace_Image( Var Last_Data: Quick_Object ): LongInt;
      Const
        Title = 'Screen_Type.Quick_Replace_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Last_Data.Visible and ( Last_Data.Height > 0 ) and ( Last_Data.Length > 0 )
          then
            Begin
             { Lock the structures }
              My_Result := Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
                   {$EndIf}
                    Quick_Replace_Image := My_Result;
                    Exit;
                  End;
              Try
               { Exchange the image }
                Quick_Replace_Image := Internal_Quick_Replace_Image( Last_Data );
              Except
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + 'Exception Occured!' );
               {$EndIf}
              End;
             { Release the structure }
              My_Result := Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                    Quick_Replace_Image := My_Result;
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Last_Data.Visible error' );
             {$EndIf}
              Quick_Replace_Image := Out_Of_Range;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Screen type - Draw horizontal line.

    This method is to be overridden.

*************************************************)

    Function Screen_Type.Draw_Horizontal_Line( Left, Top, Right: LongInt; Color: Image_Element ): LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Draw_Horizontal_Line called' );
       {$EndIf}
        Draw_Horizontal_Line := Invalid_Function;
      End;

(*************************************************

  Function:  Screen type - Line forward short.

    This method draws a colored line on the screen
    in the forward (left to right) direction.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Screen_Type.Line_Forward_Short( X, Y, A, B: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Screen_Type.Line_Forward_Short';
      Var
        I,
        T,
        D,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Line_Forward_Short := My_Result;
              Exit;
            End;
        Try
         { Draw the line }
          If A > B
            then
              Begin
                Prepare_For_Line( T, D, A, B );
                For I := 0 to A do
                  Begin
                    Internal_Put_Pixel( X, Y, Color );
                    Inc( X );
                    If D < 0
                      then
                        Inc( D, B )
                      else
                        Begin
                          Inc( Y );
                          Inc( D, T );
                        End;
                  End;
              End
            else
              Begin
                Prepare_For_Line( T, D, B, A );
                For I := 0 to B do
                  Begin
                    Internal_Put_Pixel( X, Y, Color );
                    Inc( Y );
                    If D < 0
                      then
                        Inc( D, A )
                      else
                        Begin
                          Inc( X );
                          Inc( D, T );
                        End;
                  End;
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Line_Forward_Short := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Screen type - Line backward short.

    This method draws a colored line on the screen
    in the backward (right to left) direction. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Screen_Type.Line_Backward_Short( X, Y, A, B: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Screen_Type.Line_Backward_Short';
      Var
        I,
        T,
        D,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Line_Backward_Short := My_Result;
              Exit;
            End;
        Try
         { Draw the line }
          If A > B
            then
              Begin
                Prepare_For_Line( T, D, A, B );
                For I := 0 to A do
                  Begin
                    Internal_Put_Pixel( X, Y, Color );
                    Inc( X );
                    If D < 0
                      then
                        Inc( D, B )
                      else
                        Begin
                          Dec( Y );
                          Inc( D, T );
                        End;
                  End;
              End
            else
              Begin
                Prepare_For_Line( T, D, B, A );
                For I := 0 to B do
                  Begin
                    Internal_Put_Pixel( X, Y, Color );
                    Dec( Y );
                    If D < 0
                      then
                        Inc( D, A )
                      else
                        Begin
                          Inc( X );
                          Inc( D, T );
                        End;
                  End;
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Line_Backward_Short := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Screen type - Internal draw line.

    This procedure draws a line on the screen
    from one point to the other with the supplied
    color.

*************************************************)

    Procedure Screen_Type.Internal_Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Image_Element );
      Const
        Title = 'Screen_Type.Internal_Draw_Line';
      Var
        A,
        B,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        A := X2 - X1;
        B := Y2 - Y1;
        If A > 0
          then
            If B > 0
              then
                My_Result := Line_Forward_Short( X1, Y1, A, B, Color )
              else
                If B < 0
                  then
                    My_Result := Line_Backward_Short( X1, Y1, A, -B, Color )
                  else
                    Begin
                      If X1 < 0
                        then
                          X1 := 0;
                      If X2 < 0
                        then
                          X2 := 0;
                      If Y1 > 0
                        then
                          My_Result := Draw_Horizontal_Line( X1, Y1, X2, Color )
                    End
          else
            If B > 0
              then
                My_Result := Line_Backward_Short( X2, Y2, -A, B, Color )
              else
                If B < 0
                  then
                    My_Result := Line_Forward_Short( X2, Y2, -A, -B, Color )
                  else
                    Begin
                      If X1 < 0
                        then
                          X1 := 0;
                      If X2 < 0
                        then
                          X2 := 0;
                      If Y1 > 0
                        then
                          My_Result := Draw_Horizontal_Line( X2, Y1, X1, Color );
                    End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Screen type - Draw filled ellipse.

    This method draws a color filled ellipse on
    the screen, centered at the specified point.

*************************************************)

    Procedure Screen_Type.Draw_Filled_Ellipse( CX, CY, X_Radius, Y_Radius: LongInt; Color: Image_Element );

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Screen_Type.Draw_Filled_Ellipse.Small';
        Var
          T: TType;
          D: DType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus,
          My_Result: LongInt;
          Draw_It: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := CX - X;
              CyPlus := CY + Y;
              CyMinus := CY - Y;
              If CxPlus < 0
                then
                  CxPlus := 0;
              If CxMinus < 0
                then
                  CxMinus := 0;
              If CyPlus > 0
                then
                  My_Result := Draw_Horizontal_Line( CxMinus, CyPlus, CxPlus, Color );
              If ( CyMinus > 0 ) and ( CyMinus <> CyPlus )
                then
                  My_Result := Draw_Horizontal_Line( CxMinus, CyMinus, CxPlus, Color );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_It := True;
          Repeat
            If Draw_It
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := CX - X;
                  CyPlus := CY + Y;
                  CyMinus := CY - Y;
                  If CxPlus < 0
                    then
                      CxPlus := 0;
                  If CxMinus < 0
                    then
                      CxMinus := 0;
                  If CyPlus > 0
                    then
                      My_Result := Draw_Horizontal_Line( CxMinus, CyPlus, CxPlus, Color );
                  If ( CyMinus > 0 ) and ( CyMinus <> CyPlus )
                    then
                      My_Result := Draw_Horizontal_Line( CxMinus, CyMinus, CxPlus, Color );
                  Draw_It := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_It := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a large ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Screen_Type.Draw_Filled_Ellipse.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus,
          My_Result: LongInt;
          Draw_It: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              If CxPlus < 0
                then
                  CxPlus := 0;
              If CxMinus < 0
                then
                  CxMinus := 0;
              If CyPlus > 0
                then
                  My_Result := Draw_Horizontal_Line( CxMinus, CyPlus, CxPlus, Color );
              If ( CyMinus > 0 ) and ( CyMinus <> CyPlus )
                then
                  My_Result := Draw_Horizontal_Line( CxMinus, CyMinus, CxPlus, Color );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_It := True;
          Repeat
            If Draw_It
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  If CxPlus < 0
                    then
                      CxPlus := 0;
                  If CxMinus < 0
                    then
                      CxMinus := 0;
                  If CyPlus > 0
                    then
                      My_Result := Draw_Horizontal_Line( CxMinus, CyPlus, CxPlus, Color );
                  If ( CyMinus > 0 ) and ( CyMinus <> CyPlus )
                    then
                      My_Result := Draw_Horizontal_Line( CxMinus, CyMinus, CxPlus, Color );
                  Draw_It := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_It := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Screen_Type.Draw_Filled_Ellipse';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Screen type - Fill horizontal line.

    This procedure draws a string of colors on the
    screen in the horizontal direction along the
    given coordinates.

*************************************************)

    Procedure Screen_Type.Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data );
      Const
        Title = 'Screen_Type.Fill_Horizontal_Line';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Row >= Y_Area ) or ( Left > X_Area ) or ( Left > Right )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        If Right >= X_Area
          then
            Right := Pred( X_Area );
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
        Try
         { Draw the line }
          Internal_Fill_Horizontal_Line( Left, Row, Right, Data );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Screen type - Internal fill horizontal line.

    This procedure is overridden to handle the internal fill
    line drawing.

***********************************************************)

    Procedure Screen_Type.Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Internal_Fill_Horizontal_Line called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Screen type - Internal exchange image.

    This method is overridden to handle the
    internal image exchanging.

*************************************************)

    Procedure Screen_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type; Var Data: Quick_Object );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Internal_Exchange_Image called' );
       {$EndIf}
      End;

(*************************************************

  Function:  Screen type - Fade screen to color.

    This function may be overridden for certain
    screen types that handle palette fading.

*************************************************)

    Function Screen_Type.Fade_Screen_To_Color( Time: LongInt; Color: Image_Element ): LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Fade_Screen_To_Color called' );
       {$EndIf}
        Fade_Screen_To_Color := Invalid_Call;
      End;

(*************************************************

  Function:  Screen type - Reverse screen fade.

    This function may be overridden for certain
    screen types that handle palette fading.

*************************************************)

    Function Screen_Type.Reverse_Screen_Fade( Time: LongInt ): LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Reverse_Screen_Fade called' );
       {$EndIf}
        Reverse_Screen_Fade := Invalid_Call;
      End;

(*************************************************

  Function:  Screen type - Set the palette.

    This function may be overridden for certain
    screen types that handle palettes.

*************************************************)

    Function Screen_Type.Set_The_Palette: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Set_The_Palette called' );
       {$EndIf}
        Set_The_Palette := Invalid_Call;
      End;

(*************************************************

  Function:  Screen type - Seperate color.

    This function is overridden by the various
    screen types to seperate the color value.

*************************************************)

    Function Screen_Type.Seperate_Color( Color: Image_Element; Var Red, Blue, Green, Alpha: Byte ): LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Seperate_Color called' );
       {$EndIf}
        Seperate_Color := Invalid_Call;
      End;

(*************************************************

  Function:  Screen type - Map color.

    This function returns a screen color value
    that cooresponds to the given color values

*************************************************)

    Function Screen_Type.Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Map_Color starting' );
       {$EndIf}
        Map_Color := Internal_Map_Color( Red, Blue, Green, Alpha );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Map_Color finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Screen type - Internal map color.

    This function is over-ridden by the various
    screen types to map the screen color value
    that cooresponds to the given color values.

*************************************************)

    Function Screen_Type.Internal_Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Internal_Map_Color called' );
       {$EndIf}
        Internal_Map_Color := Zero_Pixel;
      End;

(*************************************************

  Function:  Screen type - Reserve palette.

    This function is over-ridden by the descendent
    types to reserve the palette.

*************************************************)

    Function Screen_Type.Reserve_Palette: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Reserve_Palette called' );
       {$EndIf}
        Reserve_Palette := 0;
      End;

(*************************************************

  Function:  Screen type - Release palette.

    This function is over-ridden by the descendent
    type to released the previously reserved
    palette.

*************************************************)

    Function Screen_Type.Release_Palette: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Release_Palette called' );
       {$EndIf}
        Release_Palette := 0;
      End;

(***************************************

  Function:  Screen type - Find color.

    This function is over-ridden by the
    descendent types to find a color
    that cooresponds to the supplied
    color.

***************************************)

    Function Screen_Type.Find_Color( Color: Image_Element ): Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Find_Color called' );
       {$EndIf}
        Find_Color := Color;
      End;

(***********************************************************

  Function:  Screen type - Internal quick replace image.

    This function is over-ridden by the descendent types to
    quickly replace the image from the screen.

***********************************************************)

    Function Screen_Type.Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Type.Internal_Quick_Replace_Image called' );
       {$EndIf}
        Internal_Quick_Replace_Image := Invalid_Call;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Quick stacking type - Push.

    This routine takes the image and
    pushes it on the screen.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Quick_Stacking_Type.Push( Image: Pointer; Left, Top: LongInt ): LongInt;
      Const
        Title = 'Quick_Stacking_Type.Push';
      Var
        Base: ^Image_Type absolute Image;
        Hold: Quick_Exchange_Pointer;
        Right,
        Bottom,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify valid image }
        If not Valid_Image( Image )
          then
            Begin
              My_Result := Invalid_Block;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Image error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Image error', My_Result );
             {$EndIf}
              Push := My_Result;
              Exit;
            End;
       { Lock the stack structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Push := My_Result;
              Exit;
            End;
       { Attempt to allocate memory }
        If BlockAvail > SizeOf( Quick_Exchange_Record )
          then
            Begin
              Memory_Lock;
              New( Hold );
              Memory_Unlock;
            End
          else
            Hold := Nil;
       { Check allocation }
        If Hold = Nil
          then
            Begin
              My_Result := Out_Of_Memory;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Memory allocation error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Memory allocation error', My_Result );
             {$EndIf}
              Push := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Put memory on the stack }
        Hold^.Data.Start;
        Hold^.Next := List;
        My_Result := 0;
       { Lock the screen and structure }
        My_Result := Screen^.Reserve_With_Fast( Base^ );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              Push := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
        Try
         { Exchange the image with screen }
          Inc( Left );
          Right := Pred( Left + Base^.X_Area );
          Bottom := Pred( Top + Base^.Y_Area );
          If ( Right >= 0 ) and ( Left <= Screen^.X_Area ) and ( Top <= Screen^.Y_Area ) and ( Bottom >= 0 )
            then
              Screen^.Internal_Exchange_Image( Left, Top, Base^, Hold^.Data );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Release the structure }
        My_Result := Base^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Base.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Base.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Push := My_Result;
       { Release the screen }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
              Push := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
        List := Hold;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Push := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Quick stacking type - Pop.

    This function removes the last image
    that was put on the screen stack.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Quick_Stacking_Type.Pop: LongInt;
      Const
        Title = 'Quick_Stacking_Type.Pop';
      Var
        Hold: Quick_Exchange_Pointer;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Pop := My_Result;
              Exit;
            End;
       { Update the screen }
        If List <> Nil
          then
            Try
             { Get the element at the top of the stack }
              Hold := List;
              List := List^.Next;
             { Update the screen }
              My_Result := Screen^.Quick_Replace_Image( Hold^.Data );
             { Dispose of the element }
              Hold^.Data.Finish;
             { Release the memory }
              Memory_Lock;
              Dispose( Hold );
              Memory_Unlock;
              Pop := 0;
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + 'Exception Occured!' );
             {$EndIf}
            End
          else
            Pop := Stack_Empty;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Pop := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Quick stacking type - Pop all.

    This function removes all the images that
    were put on the screen stack.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Quick_Stacking_Type.Pop_All: LongInt;
      Const
        Title = 'Quick_Stacking_Type.Pop_All';
      Var
        Hold: Quick_Exchange_Pointer;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Reserve error', My_Result );
             {$EndIf}
              Pop_All := My_Result;
              Exit;
            End;
        Try
         { Repeat until the stack is empty...}
          My_Result := Stack_Empty;
          While List <> Nil do
            Begin
             { Get the element at the top of the stack }
              Hold := List;
              List := List^.Next;
             { Replace the image }
              My_Result := Screen^.Quick_Replace_Image( Hold^.Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Screen^.Quick_Replace_Image error', My_Result );
                   {$EndIf}
                  End;
             { Dispose of the element }
              Hold^.Data.Finish;
             { Release the memory }
              Memory_Lock;
              Dispose( Hold );
              Memory_Unlock;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception Occured!' );
         {$EndIf}
        End;
       { Set the return code }
        Pop_All := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBseT.' + Title + ': Release error', My_Result );
             {$EndIf}
              Pop_All := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure setups and starts the
    default screen element.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Allocate memory }
        Memory_Lock;
        New( Screen );
        Memory_Unlock;
        If Screen = Nil
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: New( Screen ) Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBseT.Initialize: New( Screen ) error', Out_Of_Memory );
             {$EndIf}
              RunError( Out_Of_Memory );
            End;
       { Start the screen }
        Screen^.Start( 0, 0, Nil, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Screen^.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBseT.Initialize: Screen^.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ScrnBseT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ScrnBseT.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ScrnBseT started' );
   {$EndIf}
  End.



