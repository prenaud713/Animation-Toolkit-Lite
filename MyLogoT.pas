(*****************************************************************************

  My Logo TrueColor
    Unit version 1.42

  Purpose:
    This unit creates my_logo on the screen

  Limitations:
    The system must be in graphics mode for this unit to operate properly.

  Versions
    1.00 - Original derived from My_Logo.
    1.10 - Updated code to add tracing support.
    1.20 - Updated code to support Free Pascal compiler.
    1.30 - Updated code to use Trace unit and new Semaphore routines.
    1.40 - Updated code for Delphi and Windows64.
    1.41 - Updated code for tracing.
    1.42 - Minor updates.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    Windows (32/64).

  Copyrights:
     2019-2023, 2015-2016, 2003-2001, 1997, 1996, 1992 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and its
  documentation for any purpose is hereby granted without fee, provided that
  the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
  AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
  AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit MyLogoT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ImagesT,
      MiscBase,
      PPTCrt;

    Const
      Maximum_Tries = 50;

     { Defines the time between image updates. }
      Instant_Delay = 0.1;

(***************************************

  Procedure:  Draw background.

    This procedure draws the background
    on the screen.  Width and height
    define the size of the screen area
    to work with.

***************************************)

    Procedure Draw_Background( Width, Height: Word );

(***************************************

  Procedure:  Animate logo.

    This procedure puts my logo on the
    screen in a sort of rapidly
    advancing fashion then stopping at
    full size.

***************************************)

    Procedure Animate_Logo( X, Y, Logo_Width, Logo_Height: Word );

(***************************************

  Function:  Image background.

    This function draws the background
    and returns the pointer to it.
    Width and height define the size of
    the image area to work with.

***************************************)

    Function Image_Background( Width, Height: Word ): Pointer;

(***************************************

  Procedure:  Image animate logo.

    This procedure puts my logo on the
    screen in a sort of rapidly
    advancing fashion then stopping at
    full size.

***************************************)

    Procedure Image_Animate_Logo( Background: Pointer; X, Y, Screen_X, Screen_Y: Word );

(***************************************

  Function:  Create logo.

    This function creates a drawing of
    my logo and returns it to the
    calling program.

***************************************)

    Function Create_Logo( Width, Height: Word_Type ): Pointer;

{----------------------------------------------------------------------------}

  Implementation

    { Adds additional tracing code }
     {$UnDef Trace}
     {$Define noTrace}

    { Adds additional code to fill out shapes }
     {$UnDef Draw}
     {$Define Draw}

    { Generates additional debugging code }
     {$UnDef Debug}
     {$Define Debug}

    { Generates alternative faster running code }
     {$UnDef Quicker}
     {$Define Quicker}

    { Generates additional debugging code }
     {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgCoreT,
      ImgSprtT,
      Semaphor,
      Time,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      WrkCoreT;

    Const
      Map_Width = 16;

     { Defines the amount of points to use }
      Point_Amount = 60;

    Type
     { Structure used to hold the points - DO NOT CHANGE! }
      Point_Array = packed Array[ 1 .. Point_Amount ] of Point_Type;

   {$IfDef Trace}
    Var
     { Define the trace file is needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw logo emblem.

    This procedure draws the symbol
    portion of my emblem.  I've been
    using this emblem ever since I
    programmed my first game way back
    in 1983 on the TI-90/4A, but back
    then it was much cruder.

***************************************)

    Procedure Draw_Logo_Emblem( Var Work_Space: Pointer; Left, Top, Right, Bottom: LongInt; Var Filler: Filler_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Draw_Logo_Emblem';
      Var
        My_Result,
        Width_Space,
        Height_Space: LongInt;
        Data: Work_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the filler }
        My_Result := Filler.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filler.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyLogoT.' + Title + ': Filler.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Perform Calculations }
        Width_Space := ( Right - Left ) div 8;
        Height_Space := ( Bottom - Top ) div 6;
       { Initialize system }
        Data.Start;
       { Line 1 }
        Data.Line( Work_Space, Left + Width_Space, Top, Left, Bottom, Filler );
        Data.Line( Work_Space, Left + ( 2 * Width_Space ), Top, Left + Width_Space, Bottom, Filler );
       { Line 2 }
        Data.Line( Work_Space, Left + ( 3 * Width_Space ), Top, Left + ( 2 * Width_Space ), Bottom, Filler );
        Data.Line( Work_Space, Left + ( 4 * Width_Space ), Top, Left + ( 3 * Width_Space ), Bottom, Filler );
       { Line 3 }
        Data.Line( Work_Space, Left + ( 4 * Width_Space ), Top, Left + ( 5 * Width_Space ), Bottom, Filler );
        Data.Line( Work_Space, Left + ( 5 * Width_Space ), Top, Left + ( 6 * Width_Space ), Bottom, Filler );
       { Draw lines 1, 2 & 3 }
        Data.Draw( Work_Space, Filler );
       { Line 4 }
        Data.Line( Work_Space, Left + Width_Space, Top, Left + Width_Space, Top + Height_Space, Filler );
       { Line 5 }
        Data.Line( Work_Space, Left + Width_Space, Top + ( 3 * Height_Space ),
                   Left + Width_Space, Top + ( 4 * Height_Space ), Filler );
       { Curve }
        Data.Elliptical_Arc( Work_Space, Left + ( 6 * Width_Space ), Top + ( 2 * Height_Space ),
                             270, 90, 2 * Width_Space, Succ( 2 * Height_Space ) );
        Data.Elliptical_Arc( Work_Space, Left + ( 6 * Width_Space ),
                             Top + ( 2 * Height_Space ), 270, 90, Width_Space, Height_Space );
       { Complet the drawing }
        Data.Draw( Work_Space, Filler );
       { Release the filler }
        My_Result := Filler.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filler.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyLogoT.' + Title + ': Filler.Release_Fast error', My_Result );
             {$EndIf}
            End;
        Data.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Create background.

    This function merely sets up a the
    background drawing Color/Bitmap.

***************************************)

    Function Create_Background( Width, Height: Word_Type; Start_Color,
                                Finish_Color: Color_Type; Var Filler: Filler_Type ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Create_Background';
      Var
        Back_Fill: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Create_Background := False;
       { Make the background image }
        Back_Fill := Image_Create( Width, Height );
        If Back_Fill <> Nil
          then
            Begin
             { Fill the background }
              Image_Dither_Vertical( Back_Fill, Start_Color, Finish_Color );
              Create_Background := Fill_Set_Bitmap( Filler, Back_Fill );
              Image_Dispose( Back_Fill );
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image_Create error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Create logo.

    As previously defined.

***************************************)

    Function Create_Logo( Width, Height: Word_Type ): Pointer;
      Const
        Title = 'Create_Logo';
      Var
        Work_Space: Pointer;
        My_Result: LongInt;
        Frame_Width,
        Frame_Height,
        Inner_Framing,
        Inner_Logo_Space: Word_Type;
        Filler: Filler_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Create_Logo := Nil;
       { Perform calculations }
        Frame_Width := Width div 7;
        Frame_Height := Height div 5;
        Inner_Framing := Frame_Height div 10;
        Inner_Logo_Space := Frame_Height div 4;
       { Allocate a work space window }
        Work_Space := Image_Create( Width, Height );
        If Work_Space <> Nil
          then
            Begin
             { Fill the background with clear color }
              Image_Fill( Work_Space, Clear );
             { setup the filler structure }
              If not Fill_Start( Filler )
                then
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Draw the outer logo frame }
              If Fill_Set_Color( Filler, Yellow )
                then
                  Begin
                    Image_Draw_Filled_Rounded_Box( Work_Space, Succ( Frame_Width ), Frame_Height, Width - Frame_Width,
                                                   Height - Frame_Height, Frame_Height, Filler );
                   {$IfDef Draw}
                    Image_Draw_Rounded_Box( Work_Space, Succ( Frame_Width ), Frame_Height,
                                            Width - Frame_Width, Height - Frame_Height, Frame_Height, White );
                   {$EndIf}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Fill_Set_Color error' );
                   {$EndIf}
                  End;
             { Draw the inner logo background }
              If Create_Background( 4, Height, Light_Magenta, Magenta, Filler )
                then
                  Begin
                    Image_Draw_Filled_Rounded_Box( Work_Space, Succ( Frame_Width + Inner_Framing ),
                                                   Frame_Height + Inner_Framing, Width - Frame_Width - Inner_Framing,
                                                   Height - Frame_Height - Inner_Framing,
                                                   Frame_Height - Inner_Logo_Space, Filler );
                   {$IfDef Draw}
                    Image_Draw_Rounded_Box( Work_Space, Succ( Frame_Width + Inner_Framing ), Frame_Height + Inner_Framing,
                                            Width - Frame_Width - Inner_Framing,
                                            Height - Frame_Height - Inner_Framing,
                                            Frame_Height - Inner_Logo_Space, Find_Color( Grey ) );
                   {$EndIf}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Create_Background inner error' );
                   {$EndIf}
                  End;
              If Create_Background( 4, Height, Light_Red, Red, Filler )
                then
                  Draw_Logo_Emblem( Work_Space, Frame_Width + Inner_Logo_Space,
                                    Frame_Height + Inner_Logo_Space, Width - Frame_Width - Inner_Logo_Space,
                                    Height - Frame_Height - Inner_Logo_Space, Filler )
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Create_Background outer error' );
                   {$EndIf}
                  End;
              If not Fill_Finish( Filler )
                then
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Fill_Finish( Filler ) error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image_Create error for workspace' );
             {$EndIf}
            End;
       { Set the return value }
        Create_Logo := Work_Space;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Animate logo.

    As previously defined.

***************************************)

    Procedure Animate_Logo( X, Y, Logo_Width, Logo_Height: Word );
      Const
        Title = 'Animate_Logo';
      Var
        My_Logo,
        Small_Picture: Pointer;
        My_Time: LongInt;
        Count,
        New_Logo_Width,
        New_Logo_Height: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Create the logo as big as possible }
        My_Logo := Create_Logo( Logo_Width, Logo_Height );
        While ( My_Logo = Nil ) and ( Logo_Width > 4 ) do
          Begin
            Dec( Logo_Width );
            Dec( Logo_Height );
            My_Logo := Create_Logo( Logo_Width, Logo_Height );
          End;
       { If no problem }
        If My_Logo <> Nil
          then
            Begin
              Count := 15;
             { Copy the logo to the image in increasing sizes }
              Repeat
               { Copy the logo to the image }
                My_Time := Start_Timer;
                New_Logo_Width := Logo_Width div Count;
                New_Logo_Height := Logo_Height div Count;
                Small_Picture := Image_Reduce_Copy( My_Logo, New_Logo_Width, New_Logo_Height );
                If Small_Picture <> Nil
                  then
                    Begin
                     { Put the imag on the screen }
                      If not Screen_Put_Image( Small_Picture, X - ( New_Logo_Width div 2 ), Y - ( New_Logo_Height div 2 ) )
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Screen_Put_Image( Small_Picture... failed' );
                           {$EndIf}
                          End;
                      Image_Dispose( Small_Picture );
                    End
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Image_Reduce_Copy failed' );
                     {$EndIf}
                    End;
                Dec( Count );
               { Wait for a moment }
                Wait_To( My_Time, Instant_Delay );
              Until ( Count = 0 ) or
                   {$IfDef FreePascal}
                    KeyPressed(); { Free Pascal bug }
                   {$Else}
                    KeyPressed;
                   {$EndIf}
             { Put the full size logo on the screen }
              If not Screen_Put_Image( My_Logo, X - ( Logo_Width div 2 ), Y - ( Logo_Height div 2 ) )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Screen_Put_Image( My_Logo... failed' );
                   {$EndIf}
                  End;
             { Dispose of the logo }
              Image_Dispose( My_Logo );
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Create_Logo failure' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Generate offset.

    This function generates an integer
    in the specified range.

***************************************)

    Function Generate_Offset( Range: Word ): Integer;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Value: Integer;
      Begin
       { Generate a random value }
        Value := Random( Range );
       { Calculate the return value }
        Generate_Offset := Value - ( Range div 2 );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Generate mountains.

    This procedure generates a window
    containing mountains to put on the
    screen for the identifying screen.

***************************************)

    Procedure Generate_Mountains( Var Mountains: Pointer; Width, Height: Word; Background: Color_Type );
      Const
        Title = 'Generate_Mountains';
      Var
        My_Result,
        Peak_Color: LongInt;
        Count,
        Point_Spacing: Word_Type;
        X,
        Y,
        Change: Integer;
        Points: Point_Array;
        Filler: Filler_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the filler }
        If not Fill_Start( Filler )
          then
            Begin
              My_Result := Filler.Get_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting; Fill_Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Perform calculation }
        Point_Spacing := Height div 2;
       { Create and initialize the Image }
        Mountains := Image_Create( Succ( Width ), Height );
        If Mountains <> Nil
          then
            Begin
              Image_Fill( Mountains, Background );
             { Plot the first point }
              With Points[ 1 ] do
                Begin
                  X := 1;
                  Y := Height;
                End;
             { Generate the middle points }
              X := 1;
              Y := Random( Height div 2 );
              Count := 2;
              Repeat
                Points[ Count ].X := X;
                Points[ Count ].Y := Y;
                Change := Generate_Offset( Point_Spacing );
                If ( ( Y + Change ) > 0 ) and ( ( Y + Change ) < Height )
                  then
                    Inc( Y, Change )
                  else
                    Dec( Y, Change );
                Inc( X, Succ( Random( Point_Spacing ) ) );
                Inc( Count );
              Until ( Count = Point_Amount ) or ( X > ( Width + Point_Spacing ) );
             { Plot the last point }
              With Points[ Count ] do
                Begin
                  X := Width;
                  Y := Height;
                End;
              If not Fill_Start( Filler )
                then
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting; Fill_Start 2 error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Determine the mountain top color }
              Peak_Color := Map_Color( 100, 100, 0, 255 );
             { Draw the image }
              If Create_Background( 4, Height, Peak_Color, Black, Filler )
                then
                  Begin
                   {$IfDef Outline}
                    Image_Draw_Polygon( Mountains, Count, Points, White );
                   {$Else}
                    Image_Draw_Filled_Polygon( Mountains, Count, Points, Filler );
                   {$EndIf}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Create_Background failed' );
                   {$EndIf}
                  End;
              If not Fill_Finish( Filler )
                then
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Fill_Finish error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image_Create Mountains failed' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw background.

    As previously defined.

***************************************)

    Procedure Draw_Background( Width, Height: Word );
      Const
        Title = 'Draw_Background';
      Var
        Sky,
        Ground,
        Mountains: Pointer;
        Size,
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Debug}
        RandSeed := 1;
       {$Else}
        Randomize;
       {$EndIf} {Debug}
       { Allocate a work space window }
        Sky := Image_Create( Map_Width, Height div 2 );
        If Sky <> Nil
          then
            Begin
             { Make the sky }
              Image_Dither_Vertical( Sky, Black, Map_Color( 0, 155, 0, 255 ) );
             { Make the forground }
              Ground := Image_Create( Map_Width, Height div 2 );
              If Ground <> Nil
                then
                  Begin
                    Image_Dither_Vertical( Ground, Black, Map_Color( 100, 30, 40, 255 ) );
                    For Count := 0 to ( Width div Map_Width ) do
                      Begin
                        If not Screen_Set_Image( Sky, Count * Map_Width, 0 )
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': Screen_Set_Image Sky failed' );
                             {$EndIf}
                            End;
                        If not Screen_Set_Image( Ground, Count * Map_Width, Height div 2 )
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': Screen_Set_Image Ground failed' );
                             {$EndIf}
                            End;
                      End;
                   { Dispose of the ground }
                    Image_Dispose( Ground );
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Image_Create Ground failed' );
                   {$EndIf}
                  End;
             { Dispose of the sky }
              Image_Dispose( Sky );
             { Make the background mountains }
              Count := 8;
              Repeat
                Size := Height div Count;
                Generate_Mountains( Mountains, Width, Size, Clear );
                Inc( Count );
              Until ( Mountains <> Nil ) or ( Count > 20 );
              If Mountains <> Nil
                then
                  Begin
                   { Put the mountains on the screen }
                    If not Screen_Put_Image( Mountains, 0, 3 * ( Height div 7 ) )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Screen_Put_Image Mountains failed' );
                         {$EndIf}
                        End;
                   { Dispose of the mountains }
                    Image_Dispose( Mountains );
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Generate_Mountains failed' );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image_Create Sky failed' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image background.

    As previously defined.

***************************************)

    Function Image_Background( Width, Height: Word ): Pointer;
      Const
        Title = 'Image_Background';
      Var
        Sky,
        Image,
        Ground,
        Mountains: Pointer;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the random number generator }
       {$IfDef Debug}
        RandSeed := 1;
       {$Else}
        Randomize;
       {$EndIf}
        Image := Image_Create( Width, Height );
        If Image <> Nil
          then
            Begin
             { Clears the background }
              Image_Fill( Image, Black );
             { Allocate a work space window }
              Sky := Image_Create( Map_Width, Height div 2 );
              If Sky <> Nil
                then
                  Begin
                    Image_Dither_Vertical( Sky, Black, Map_Color( 0, 155, 0, 255 ) );
                    For Count := 0 to ( Width div Map_Width ) do
                      Image_Put_Image( Image, Count * Map_Width, 0, Sky );
                    Image_Dispose( Sky );
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Image_Create: Sky failure' );
                   {$EndIf}
                  End;
             { Make the ground }
              Ground := Image_Create( Map_Width, Height div 2 );
              If Ground <> Nil
                then
                  Begin
                    Image_Dither_Vertical( Ground, Black, Map_Color( 100, 30, 40, 255 ) );
                    For Count := 0 to ( Width div Map_Width ) do
                      Image_Put_Image( Image, Count * Map_Width, Height div 2, Ground );
                    Image_Dispose( Ground );
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Image_Create: Ground failure' );
                   {$EndIf}
                  End;
             { Make the mountains }
              Generate_Mountains( Mountains, Width, Height div 8, Clear );
              If Mountains <> Nil
                then
                  Begin
                    Image_Put_Image( Image, 0, 3 * ( Height div 7 ), Mountains );
                    Image_Dispose( Mountains );
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Generate_Mountains failure' );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image_Create: Image failure' );
             {$EndIf}
            End;
       { Set the return value }
        Image_Background := Image;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image animate logo.

    As previously defined.

***************************************)

    Procedure Image_Animate_Logo( Background: Pointer; X, Y, Screen_X, Screen_Y: Word );
      Const
        Title = 'Image_Animate_Logo';
      Var
        My_Logo: Pointer;
        My_Time: LongInt;
       {$IfNDef Quicker}
        Small_Picture: Pointer;
       {$Else}
        X1,
        Y1,
        X2,
        Y2: Integer;
       {$EndIf}
        Count,
        Logo_Width,
        Logo_Height,
        New_Logo_Width,
        New_Logo_Height: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Logo_Width := X;
        Logo_Height := Y;
       { Put the background on the screen }
        If not Screen_Set_Image( Background, Screen_X, Screen_Y )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Screen_Set_Image failure' );
             {$EndIf}
            End;
       { Create the biggest logo possible }
        My_Logo := Create_Logo( Logo_Width, Logo_Height );
        While ( My_Logo = Nil ) and ( Logo_Width > 4 ) and ( Logo_Height > 4 ) do
          Begin
            Dec( Logo_Width );
            Dec( Logo_Height );
            My_Logo := Create_Logo( Logo_Width, Logo_Height );
          End;
       { Exit if failed to make logo }
        If My_Logo = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting; Create_Logo failure' );
             {$EndIf}
              Exit;
            End;
       { Repeatedly put larger logo on the screen }
        Count := 15;
        Repeat
          My_Time := Start_Timer;
          New_Logo_Width := Logo_Width div Count;
          New_Logo_Height := Logo_Height div Count;
         {$IfNDef Quicker}
          Small_Picture := Image_Reduce_Copy( My_Logo, New_Logo_Width, New_Logo_Height );
          If Small_Picture <> Nil
            then
              Begin
                Image_Put_Image( Background, X - ( New_Logo_Width div 2 ), Y - ( New_Logo_Height div 2 ), Small_Picture );
                If not Screen_Set_Image( Background, Screen_X, Screen_Y )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Screen_Set_Image failure' );
                     {$EndIf}
                    End;
                Image_Dispose( Small_Picture );
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Image_Reduce_Copy failure' );
               {$EndIf}
              End;
         {$Else}
          X1 := X - ( New_Logo_Width div 2 );
          Y1 := Y - ( New_Logo_Height div 2 );
          X2 := X + ( New_Logo_Width div 2 );
          Y2 := Y + ( New_Logo_Height div 2 );
          Image_Skew_Put_Image( Background, X1, Y1, X2, Y1, X1, Y2, My_Logo );
          If not Screen_Set_Image( Background, Screen_X, Screen_Y )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Screen_Set_Image failure' );
               {$EndIf}
              End;
         {$EndIf} {Quicker}
          Dec( Count );
          Wait_To( My_Time, Instant_Delay );
        Until ( Count = 0 ) or
             {$IfDef FreePascal}
              KeyPressed(); { Free Pascal bug }
             {$Else}
              KeyPressed;
             {$EndIf}
       { Put the logo on the image }
        Image_Put_Image( Background, X - ( Logo_Width div 2 ), Y - ( Logo_Height div 2 ), My_Logo );
       { Put the background on the screen }
        If not Screen_Set_Image( Background, Screen_X, Screen_Y )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Screen_Set_Image failure' );
             {$EndIf}
            End;
       { Dispose of the logo }
        Image_Dispose( My_Logo );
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
    TSetup( Trace_File, 'MyLogoT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MyLogoT initialized' );
   {$EndIf}
  End.


