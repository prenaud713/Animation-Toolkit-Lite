(*****************************************************************************

  My Logo 8
    Unit version 1.92

  Purpose:
    This unit creates the logo on the screen

  Limitations:
    The system must be in graphics mode for this unit to operate properly.

  Versions
    1.00 - Original.
    1.10 - Added routine to draw background to window.
    1.20 - Added semaphore support for OS/2.
    1.30 - Added support for improved images unit.
    1.40 - Rewrote part for Virtual Pascal.
    1.50 - Altered code to support SMP under virtual pascal.
    1.60 - Added tracing code.
    1.70 - Updated code to support Free Pascal compiler.
    1.80 - Updated code to use threads unit
    1.81 - Updated code to use Trace unit and new Semaphore routines.
    1.90 - Updated code for Delphi and Windows64.
    1.91 - Updated code for tracing.
    1.92 - Minor updates.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

  Copyright 2019-2023, 2015-2017, 2003-2001, 1997, 1996, 1992 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and
  it's documentation for any purpose is hereby granted without fee, provided
  that the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
  THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
  IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit MyLogo8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
     {$IfDef Delphi}
      Windows,
     {$Else}
     {$IfNDef TurboPascal}
      DOS,
     {$EndIf} {TP}
     {$EndIf} {D}
      Images8,
      MiscBase,
      PPTCrt;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
      Maximum_Tries = 50;

     { Defines the time between image updates. }
      Instant_Delay = 0.1;

     { Low_Colors, Medium_Colors, High_Colors, VESA_Colors }
      Color_Value: Graph_Colors_Range = VESA_Colors;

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

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgSprt8,
      Pixels8,
      Semaphor,
      Time,
      Threads,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      WrkCore8;

    Const
      Map_Width = 16;

     { Defines the stack size }
      Stack_Size = 128000;

     { Defines the amount of points to use }
      Point_Amount = 60;

    Type
     { Structure used to hold the points - DO NOT CHANGE! }
      Point_Array = packed Array[ 1 .. Point_Amount ] of Point_Type;

   {$IfNDef MSDOS}
    Var
     { Defines a signaling semaphore }
      Fade_In_Thread_Done: Event_Semaphore_Type;
   {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw logo emblem.

    This procedure draws the symbol
    portion of the emblem.

***************************************)

    Procedure Draw_Logo_Emblem( Var Work_Space: Pointer; Left, Top, Right, Bottom: Integer; Var Filler: Filler_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Draw_Logo_Emblem';
      Var
        Width_Space,
        Height_Space: LongInt;
        My_Result: Integer_Type;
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
              Error_Dialog( 'MyLogo8.' + Title + ': Filler.Reserve_Fast error', My_Result );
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
                             270, 90, Width_Space * 2, Succ( Height_Space * 2 ) );
        Data.Elliptical_Arc( Work_Space, Left + ( 6 * Width_Space ), Top + ( 2 * Height_Space ),
                             270, 90, Width_Space, Height_Space );
       { Complete the drawing }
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
              Error_Dialog( 'MyLogo8.' + Title + ': Filler.Release_Fast error', My_Result );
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
                                Finish_Color: LongInt; Var Filler: Filler_Type ): Boolean;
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
        If Color_Value = Low_Colors
          then
            Create_Background := Fill_Set_Color( Filler, Finish_Color )
          else
            Begin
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
        My_Result: Integer_Type;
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
        If Work_Space = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Logo creation failed!' );
             {$EndIf}
              Exit;
            End;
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
        If Fill_Set_Color( Filler, Find_Color( Yellow ) )
          then
            Begin
              Image_Draw_Filled_Rounded_Box( Work_Space, Succ( Frame_Width ), Frame_Height, Width - Frame_Width,
                                             Height - Frame_Height, Frame_Height, Filler );
             {$IfDef Draw}
              Image_Draw_Rounded_Box( Work_Space, Succ( Frame_Width ), Frame_Height, Width - Frame_Width,
                                      Height - Frame_Height, Frame_Height, Find_Color( White ) );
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
                                             Frame_Height + Inner_Framing, ( Width - Frame_Width - Inner_Framing ),
                                             ( Height - Frame_Height - Inner_Framing ),
                                             Frame_Height - Inner_Logo_Space, Filler );
             {$IfDef Draw}
              Image_Draw_Rounded_Box( Work_Space, Succ( Frame_Width + Inner_Framing ),
                                      Frame_Height + Inner_Framing, ( Width - Frame_Width - Inner_Framing ),
                                      ( Height - Frame_Height - Inner_Framing ),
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
            Draw_Logo_Emblem( Work_Space, ( Frame_Width + Inner_Logo_Space ), ( Frame_Height + Inner_Logo_Space ),
                              ( Width - Frame_Width - Inner_Logo_Space ),
                              ( Height - Frame_Height - Inner_Logo_Space ), Filler )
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
        If My_Logo = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Logo creation failed!' );
             {$EndIf}
              Exit;
            End;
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
               { Put the image on the screen }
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
              KeyPressed();  { Free Pascal bug }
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
       { Get a random number }
        Value := Random( Range );
       { Set the return value }
        Generate_Offset := Value - ( Range div 2 );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Generate mountains.

    This procedure generates a window
    containing mountains to put on the
    screen for the identifying screen.

***************************************)

    Procedure Generate_Mountains( Var Mountains: Pointer; Width, Height: Word; Background: LongInt );
      Const
        Title = 'Generate_Mountains';
      Var
        My_Result: Integer_Type;
        Indexer,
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
       { Perform calculation }
        Point_Spacing := Height div 2;
       { Create and initialize the Image }
        Mountains := Image_Create( Succ( Width ), Height );
        If Mountains = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, mountains creation failed!' );
             {$EndIf}
              Exit;
            End;
       { Draw the background }
        Image_Fill( Mountains, Background );
       { Plot the first point }
        Points[ 1 ].X := 1;
        Points[ 1 ].Y := Height;
       { Generate the middle points }
        X := 1;
        Y := Random( Height div 2 );
        Indexer := 2;
        Repeat
          Points[ Indexer ].X := X;
          Points[ Indexer ].Y := Y;
          Change := Generate_Offset( Point_Spacing );
          If ( ( Y + Change ) > 0 ) and ( ( Y + Change ) < Height )
            then
              Inc( Y, Change )
            else
              Dec( Y, Change );
          Inc( X, Succ( Random( Point_Spacing ) ) );
          Inc( Indexer );
        Until ( Indexer = Point_Amount ) or ( X > ( Width + Point_Spacing ) );
       { Plot the last point }
        With Points[ Indexer ] do
          Begin
            X := Width;
            Y := Height;
          End;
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
       { Draw the image }
        If Create_Background( 4, Height, Map_Color( 100, 100, 0 ), Black, Filler )
          then
            Begin
             {$IfDef Outline}
              Image_Draw_Polygon( Mountains, Indexer, Points, White );
             {$Else}
              Image_Draw_Filled_Polygon( Mountains, Indexer, Points, Filler );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Create_Background failed' );
             {$EndIf}
            End;
       { Dispose of the filler }
        If not Fill_Finish( Filler )
          then
            Begin
              My_Result := Filler.Get_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Fill_Finish error', My_Result );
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
        If Sky = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Sky creation failed' );
             {$EndIf}
              Exit;
            End;
       { Make the sky }
        Image_Dither_Vertical( Sky, Black, Map_Color( 0, 155, 0 ) );
       { Make the forground }
        Ground := Image_Create( Map_Width, Height div 2 );
        If Ground <> Nil
          then
            Begin
              Image_Dither_Vertical( Ground, Black, Map_Color( 100, 30, 40 ) );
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
        If Mountains = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Generate_Mountains failed' );
             {$EndIf}
            End;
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
       {$EndIf} {Debug}
        Image := Image_Create( Width, Height );
        If Image = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Image_Create failure' );
             {$EndIf}
              Image_Background := Nil;
              Exit;
            End;

       { Clears the background }
        Image_Fill( Image, Black );
       { Allocate a work space window }
        Sky := Image_Create( Map_Width, Height div 2 );
        If Sky <> Nil
          then
            Begin
              Image_Dither_Vertical( Sky, Black, Map_Color( 0, 155, 0 ) );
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
              Image_Dither_Vertical( Ground, Black, Map_Color( 100, 30, 40 ) );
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
       { Set the return value }
        Image_Background := Image;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Thread animate logo.

    This function runs independently and
    merely does a fade in and exits.

***************************************)

    Function Thread_Animate_Logo( P: Pointer ): LongInt; Far;
      Const
        Title = 'Thread_Animate_Logo';
      Var
        My_Result: Integer_Type;
      Begin
        My_Result := Register_Thread_Name( 'AnimateLogo' );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Fade in from black }
        Screen_Reverse_Fade( 5 );
       {$IfDef MSDOS}
        My_Result := 0;
       {$Else}
        My_Result := Post_Signal_Semaphore( Fade_In_Thread_Done );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyLogo8.' + Title + ': Post_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {MSDOS}
       { Set the return code }
        Thread_Animate_Logo := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': finished' );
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
       {$IfDef FreePascal}
        Options = Commit_Entire_Stack;
       {$Else}
        Options = 0;
       {$EndIf}
      Var
        My_Logo: Pointer;
        My_Time: LongInt;
       {$IfNDef MSDOS}
        My_Result,
        Thread_Result: LongInt;
        Thread_Handle: Thread_Handle_Type;
       {$EndIf}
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
       { Make the colors black }
        Screen_Fade_To_Color( 0, Black );
       { Put the background on screen }
        If not Screen_Set_Image( Background, Screen_X, Screen_Y )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Screen_Set_Image failure' );
             {$EndIf}
            End;
       {$IfNDef MSDOS}
       { Start the semaphore }
        My_Result := Start_Signal_Semaphore( Fade_In_Thread_Done, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyLogo8.' + Title + ': Start_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the fade in thread }
        My_Result := Spawn_Thread( Thread_Handle,
                                  {$IfDef FreePascal}
                                   @Thread_Animate_Logo,
                                  {$Else}
                                   Thread_Animate_Logo,
                                  {$EndIf}
                                   Nil, Options, Stack_Size );
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, Title + ': Spawn_Thread( Thread_Animate_Logo ) error', My_Result );
       {$EndIf}
       {$Else}
       { Fade in from black }
        Screen_Reverse_Fade( 5 );
       {$EndIf} {MSDOS}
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
              KeyPressed();  { Free Pascal bug }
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
       {$IfNDef MSDOS}
       { Wait until the thread replies }
        My_Result := Wait_Signal_Semaphore( Fade_In_Thread_Done );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
            End;
       { Wait until the thread is done }
        My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': WaitThreadDone error', My_Result );
             {$EndIf}
            End;
       { Dispose of the semaphore }
        My_Result := End_Signal_Semaphore( Fade_In_Thread_Done );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyLogo8.' + Title + ': End_Signal_Semaphore( Fade_In_Thread_Done ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$EndIf} {MSDOS}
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
    TSetup( Trace_File, 'MyLogo8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MyLogo8 initialized' );
   {$EndIf}
  End.


