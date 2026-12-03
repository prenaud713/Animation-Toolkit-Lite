(*****************************************************************************

  Ship 8.
    Program version 1.21

  Purpose:
    To display an animated image for testing purposes.

  Features:
    Uses various image drawing routines.

  Limitations:
    Needs minimum of CGA capable video subsystem to operate.

  Versions
    1.00 - origional version
    1.10- Altered program to support Free Pascal compiler.
    1.11 - Updated code to use Trace unit.
    1.20 - Updated code for Delphi compiler and Windows64.
    1.21 - Alteration for updated Work Core unit.

  Authors:
    Paul Renaud - 2023, 2019-2020, 2015, 2001-2003, 1997.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4.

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

Program Ship_8( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { Generates alternative code creating clouds in the sky }
  {$UnDef Clouds }
  {$Define Clouds}

 { Generates additional tracing code }
  {$UnDef Trace}
  {$Define noTrace}

 { Generates additional debugging code }
  {$UnDef Debug}
  {$Define Debug}

 { These compilers have no equivilent to GUI, so it must be emulated }
  {$IfDef VirtualPascal}
   {$UnDef GUI}
   {$Define noGUI}  { Change this line only for Virtual Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf}
   {$IfDef GUI}
    {&PMType PM}
   {$Else}
    {&PMType NoVIO}
   {$EndIf} {GUI}
   {$UnDef Debug}  { Virtual Pascal has internal memory leaks }
   {$M 128000 }
   {$J+}           { Make constants writeable }
  {$EndIf} {VP}
  {$IfDef FreePascal}
   {$UnDef GUI}
   {$Define GUI}   { Change this line only for Free Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf}
   {$IfDef GUI}
    {$AppType GUI}
   {$Else}
    {$AppType Console}
   {$EndIf} {GUI}
   {$UnDef Debug}  { Free Pascal has memory issues }
  {$EndIf} {FP}
  {$IfDef Delphi}
   {$Define GUI}
   {$AppType GUI}
  {$EndIf} {D}
  {$IfDef GUI}
   {$Define SkipWrite}
  {$EndIf} {GUI}

  {$IfDef WindowsAll}
   {$UnDef Debug}  { Windows triggers phantom memory leak errors }
  {$EndIf}

  {$IfDef TurboPascal}
   {$Define Overlay}         { For PC-DOS, we can use overlays }
    {$F+,N+,E+}              { Force far calls & Use Emulation if needed }
    {$M 65000,65000,650000}  { Set up the stack and heap }
  {$EndIf} {TP}

  Uses
   {$IfDef Overlay}
    Over,  { This unit must be loaded first or program will crash }
   {$EndIf}
    ECodes,
    ErrorBse,
    Images8,
    MiscBase,
    PPTCrt,
    Time,
   {$IfDef Trace}
    Trace,
   {$EndIf}
    WrkCore8;

 { For Turbo Pascal, put the following units into overlays }
  {$IfDef OverLay}
   {$O CGALow8}
   {$O EGALow8}
   {$O ErrorBse}
   {$O Images8}
   {$O ImgBase}
   {$O ImgBase8}
   {$O ImgCore8}
   {$O ImgDef8}
   {$O ImgSprt8}
   {$O MemLock}
   {$O MiscBase}
   {$O Palette8}
   {$O Pixels8}
   {$O PPTCrt}
   {$O ScrnBse8}
   {$O ScrnHld8}
   {$O Semaphor}
   {$O Time}
   {$O VESA8}
   {$O VGALow8}
   {$O WrkCore8}
  {$EndIf} {OverLay}

  Const
   { Low_Colors, Medium_Colors, High_Colors, VESA_Colors }
    Color_Value: Graph_Colors_Range = VESA_Colors;

   { Defines the amount of time to wait to slow down faster systems. }
    Delay_Wait_Time = 0.05;

   { Defines how many clouds to create }
    Cloud_Amount = 8;

   { Defines how many wave lines to create }
    Water_Lines = 20;

  Type
   { This defines a cloud object }
    Cloud_Type = Object
                   Delta_X,
                   Image_X,
                   Image_Y: Real_Type;
                   Image: Pointer;
                   Constructor Create( X, Y: Word; Top_Color, Bottom_Color: LongInt );
                   Constructor Initialize;
                   Destructor Destroy;
                 End;

   { This defines a sky full of clouds }
    Clouds_Type = Object
                    Clouds: Array[ 1 .. Cloud_Amount ] of Cloud_Type;
                    Constructor Create( X, Y: Word );
                    Destructor Destroy;
                    Procedure Sort;
                    Procedure Move( X: Integer );
                    Procedure Put( Var Buffer: Pointer );
                  End;

   { This defines a wave }
    Wave_Type = Object
                  Image: Pointer;
                  Constructor Create( X, Y: Word; Top_Color, Bottom_Color: LongInt );
                  Destructor Destroy;
                  Procedure Put( Var Buffer: Pointer; X, Y: Integer );
                End;

   { This defines a row of waves }
    Wave_Row_Type = Object
                      Image: Pointer;
                      Constructor Create( X, Y, Number: Word; Top_Color, Bottom_Color: LongInt );
                      Destructor Destroy;
                      Procedure Put( Var Buffer: Pointer; X, Y: Integer );
                    End;

   { This defines the water }
    Water_Object_Type = Object( Wave_Row_Type )
                          Image_X,
                          Image_Y,
                          X_Reset: Integer;
                        End;

   { This defines the ocean }
    Ocean_Type = Object
                   Water: Array[ 0 .. Water_Lines ] of Water_Object_Type;
                   Constructor Create( X, Y: Word );
                   Destructor Destroy;
                   Procedure Move;
                   Procedure Put( Var Buffer: Pointer; X, Y: Integer );
                 End;

   { This defines the ship }
    Ship_Type = Object
                  X,
                  Y,
                  Rotation,
                  Ship_Width: Integer;
                  Movement: Word;
                  Image: Pointer;
                  Constructor Create( Width, Height: Word; New_X, New_Y: Integer );
                  Destructor Destroy;
                  Procedure Move( Screen_X: Word );
                  Procedure Put( Var Buffer: Pointer );
                End;

 {$IfDef Trace}
  Var
   { Defines the trace file if needed }
    Trace_File: Trace_File_Type;
 {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set graphics mode.

    This function attempts to set the
    graphic mode to the highest possible
    value.  Note that Color value must
    be set to the highest color value at
    the beginning of this function.  It
    returns true if successful, other-
    wise false.

***************************************)

  Function Set_Graphics_Mode: Boolean;
    Var
      Options: LongInt;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Set_Graphics_Mode starting' );
     {$EndIf}
      Options := 0;
     {$IfDef WindowsAll}
      Options := GraphicMode_UseDirectDraw { or GraphicMode_UseFullScreen };
     {$EndIf}
     { Attempt to get the highest color screen }
      Repeat
        Okay := Graphic_Mode( Color_Value, Options );
        If not Okay
          then
            Dec( Color_Value );
      Until Okay or ( Color_Value < Low_Colors );
     { Set the return code }
      Set_Graphics_Mode := Okay;
     {$IfDef Trace}
      TWriteLnBoolean( Trace_File, 'Set_Graphics_Mode finished, result is', Okay );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make starry sky.

    This function creates and draws the
    starlit background.  It returns the
    image pointer.

***************************************)

  Function Make_Starry_Sky( X, Y: Word ): Pointer;
    Const
      Title = 'Make_Starry_Sky';
    Var
      My_Image: Pointer;
      Counter: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Create the background image }
      My_Image := Image_Create( X, Y );
      If My_Image = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Image_Create error' );
           {$EndIf}
            Severe_Error_Dialog( 'Ship8.' + Title + ': Image_Create error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     { Color the background }
      Image_Dither_Vertical( My_Image, Black, Blue );
      For Counter := 1 to 200 do
        Image_Plot_Pixel( My_Image, Random( X ), Random( Y div 2 ), Gray );
     { Set return value }
      Make_Starry_Sky := My_Image;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Cloud type - Initialize.

    This routine initializes the cloud
    structure.

***************************************)

  Constructor Cloud_Type.Initialize;
    Const
      Title = 'Cloud_Type.Initialize';
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      Image := Nil;
      Delta_X := 0;
      Image_X := 0;
      Image_Y := 0;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Constructor:  Cloud type - Create.

    This routine draws a single cloud.

***************************************)

  Constructor Cloud_Type.Create( X, Y: Word; Top_Color, Bottom_Color: LongInt );
    Const
      Title = 'Cloud_Type.Create';
    Var
      My_Error_Code: LongInt;
      Filler: Filler_Type;
      Counter: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
     { Initialize variables }
      Image := Nil;
      Delta_X := 0;
      Image_X := 0;
      Image_Y := 0;
     { Set up the filler }
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'Ship8.' + Title + ': Fill_Start error', My_Error_Code );
            Exit;
          End;
     { Create the image }
      Image := Image_Create( X, Y );
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Image_Create error' );
           {$EndIf}
            Severe_Error_Dialog( 'Ship8.' + Title + ': Image_Create error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     { Make a cloud }
      Image_Dither_Vertical( Image, Top_Color, Bottom_Color );
     { Set the fill to bitmap }
      If Fill_Set_Bitmap( Filler, Image )
        then
          Begin
           { Fill the image background }
            Image_Fill( Image, Clear );
           { Draw cluster of clouds }
            For Counter := 1 to 4 do
              Image_Draw_Filled_Ellipse( Image, ( X div 4 ) * Succ( Random( 2 ) ),
                                         ( Y div 4 ) * Succ( Random( 2 ) ), X div 4, Y div 4, Filler );
          End
        else
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': Fill_Set_Bitmap error', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'Ship8.' + Title + ': Fill_Set_Bitmap error', My_Error_Code );
          End;
     { Finish the fill }
      If not Fill_Finish( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': Fill_Finish error', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'Ship8.' + Title + ': Fill_Finish error', My_Error_Code );
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Destructor:  Cloud type - Destroy.

    This routine disposes of the cloud
    element.

***************************************)

  Destructor Cloud_Type.Destroy;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Cloud_Type.Destroy starting' );
     {$EndIf}
     { Dispose of the image }
      If Image <> Nil
        then
          Image_Dispose( Image );
      Image := Nil;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Cloud_Type.Destroy finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Clouds type - Create.

    This routine generates the clouds
    for the animated sky sequence.

***************************************)

  Constructor Clouds_Type.Create( X, Y: Word );
    Const
      Title = 'Clouds_Type.Create';
    Var
      My_Value: Integer;
      My_X,
      My_Y: Word;
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
     { Create a variety of clouds }
      My_Value := Y div 4;
      For Indexer := 1 to Cloud_Amount do
        With Clouds[ Indexer ] do
          Begin
            My_X := Random( X div 2 ) + 1;
            My_Y := Random( Y div 4 ) + 1;
            Create( My_X, My_Y, Light_Gray, Black );
            Image_X := Random( X );
            Image_Y := My_Value;
            Delta_X := Succ( Random( 5 ) ) / 100.0;
          End;
      Sort;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Destructor:  Clouds type - Destroy.

    This method disposes of the entire
    clouds structure.

***************************************)

  Destructor Clouds_Type.Destroy;
    Var
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Clouds_Type.Destroy starting' );
     {$EndIf}
     { Dispose of the clouds }
      For Indexer := 1 to Cloud_Amount do
        Clouds[ Indexer ].Destroy;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Clouds_Type.Destroy finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Clouds type - Sort.

    This procedure sorts all the clouds
    in the clouds structure by image
    size.

***************************************)

  Procedure Clouds_Type.Sort;
    Var
      Indexer: Word_Type;
      Hold: Cloud_Type;
      Exchange: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Clouds_Type.Sort starting' );
     {$EndIf}
     { sort clouds from furthest to closest }
      Hold.Initialize;
      Repeat
        Exchange := False;
        For Indexer := 1 to Pred( Cloud_Amount ) do
          If Clouds[ Indexer ].Image_Y < Clouds[ Succ( Indexer ) ].Image_Y
            then
              Begin
                Hold := Clouds[ Indexer ];
                Clouds[ Indexer ] := Clouds[ Succ( Indexer ) ];
                Clouds[ Succ( Indexer ) ] := Hold;
                Exchange := True;
              End;
      Until not Exchange;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Clouds_Type.Sort finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Clouds type - Move.

    This procedure moves the clouds in
    the structure by a given amount and
    recircles them if they reach the
    end.

***************************************)

  Procedure Clouds_Type.Move( X: Integer );
    Const
      Title = 'Clouds_Type.Move';
    Var
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
     {$EndIf}
     { Move the clouds }
      For Indexer := 1 to Cloud_Amount do
        With Clouds[ Indexer ] do
          Begin
            Image_X := Image_X + Delta_X;
            If Image_X > X
              then
                Image_X := -Image_X;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Clouds type - Put.

    This procedure puts the clouds on
    the sky buffer in their respective
    location.

***************************************)

  Procedure Clouds_Type.Put( Var Buffer: Pointer );
    Var
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Clouds_Type.Put starting' );
     {$EndIf}
     { Put the clouds on the sky }
      For Indexer := 1 to Cloud_Amount do
        With Clouds[ Indexer ] do
          Image_Put_Image( Buffer, Round( Image_X ), Round( Image_Y ), Image );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Clouds_Type.Put finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Wave type - Create.

    This method generates a single wave.

***************************************)

  Constructor Wave_Type.Create( X, Y: Word; Top_Color, Bottom_Color: LongInt );
    Const
      Title = 'Wave_Type.Create';
    Var
      My_Error_Code: LongInt;
      Work: Work_Type;
      Filler: Filler_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
     { Start the filler }
      Image := Nil;
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Fill_Start error', My_Error_Code );
           {$EndIf}
            Severe_Error_Dialog( 'Ship8.' + Title + ': Fill_Start error', My_Error_Code );
            RunError( My_Error_Code );
          End;
     { Create the image }
      Image := Image_Create( X, Y );
      If Image <> Nil
        then
          Begin
           { color the bitmap }
            Image_Dither_Vertical( Image, Top_Color, Bottom_Color );
           { Set the fill to the colors }
            If Fill_Set_Bitmap( Filler, Image )
              then
                Begin
                 { Make the wave }
                  Work.Start;
                  Image_Fill( Image, Clear );
                  Work.Elliptical_Arc( Image, X div 4, Y div 2, 0, 180, X div 4, Y div 5 );
                  Work.Draw( Image, Filler );
                  Work.Elliptical_Arc( Image, 3 * ( X div 4 ), Y div 2, 180, 360, X div 4, Y div 5 );
                  Work.Pixel( X div 2, Y div 2 );
                  Work.Line( Image, 1, Y div 2, 1, Y, Filler );
                  Work.Line( Image, X, Y div 2, X, Y, Filler );
                  Work.Draw( Image, Filler );
                End
              else
                Begin
                  My_Error_Code := Filler.Get_Error_Code;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Fill_Set_Bitmap error', My_Error_Code );
                 {$EndIf}
                  Error_Dialog( 'Ship8.' + Title + ': Fill_Set_Bitmap error', My_Error_Code );
                End;
          End
        else
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Image_Create error' );
           {$EndIf}
            Error_Dialog( 'Ship8.' + Title + ': Image_Create error', Out_Of_Memory );
          End;
     { Dispose of the filler }
      If not Fill_Finish( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Fill_Finish error', My_Error_Code );
           {$EndIf}
            Severe_Error_Dialog( 'Ship8.' + Title + ': Fill_Finish error', My_Error_Code );
            RunError( My_Error_Code );
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Destructor:  Wave type - Destroy.

    This method disposes of the wave
    type element.

***************************************)

  Destructor Wave_Type.Destroy;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Wave_Type.Destroy starting' );
     {$EndIf}
     { Dispose of the wave }
      Image_Dispose( Image );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Wave_Type.Destroy finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Wave type - Put.

    This procedure puts the wave type
    element on the buffer at the given
    location.

***************************************)

  Procedure Wave_Type.Put( Var Buffer: Pointer; X, Y: Integer );
     {$IfDef FreePascal} Inline; {$EndIf}
    Const
      Title = 'Wave_Type.Put';
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
     { Draw the wave }
      Image_Put_Image( Buffer, X, Y, Image );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Wave row type - Create.

    This method generates an image of a
    row of waves.

***************************************)

  Constructor Wave_Row_Type.Create( X, Y, Number: Word; Top_Color, Bottom_Color: LongInt );
    Const
      Title = 'Wave_Row_Type.Create';
    Var
      My_Wave_Pattern: Wave_Type;
      Offset: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
      Image := Nil;
      My_Wave_Pattern.Create( X div Number, Y, Top_Color, Bottom_Color );
      If My_Wave_Pattern.Image <> Nil
        then
          Begin
            Image := Image_Create( X, Y );
            If Image = Nil
              then
                Begin
                 {$IfDef Trace}
                  TDone( Trace_File, Title + ': Image_Create error' );
                 {$EndIf}
                  Severe_Error_Dialog( 'Ship8.' + Title + ': Image_Create error', Out_Of_Memory );
                  RunError( Out_Of_Memory );
                End;
            Image_Fill( Image, Clear );
            Offset := 1;
            Repeat
              My_Wave_Pattern.Put( Image, Offset, 1 );
              Inc( Offset, X div Number );
            Until Offset > X;
            My_Wave_Pattern.Destroy;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Destructor:  Wave row type - Destroy.

    This method disposes of the wave row
    type image.

***************************************)

  Destructor Wave_Row_Type.Destroy;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Wave_Row_Type.Destroy starting' );
     {$EndIf}
      Image_Dispose( Image );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Wave_Row_Type.Destroy finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Wave row type - Put.

    This method copies the wave row to
    the image buffer at the given
    location.

***************************************)

  Procedure Wave_Row_Type.Put( Var Buffer: Pointer; X, Y: Integer );
     {$IfDef FreePascal} Inline; {$EndIf}
    Const
      Title = 'Wave_Row_Type.Put';
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
      Image_Put_Image( Buffer, X, Y, Image );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Ocean type - Create.

    This method creates a row of waves
    to make up the ocean.

***************************************)

  Constructor Ocean_Type.Create( X, Y: Word );
    Const
      Title = 'Ocean_Type.Create';
    Var
      Start,
      Indexer: Integer_Type;
      Wave_Amount: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
     { Create rows of waves }
      Start := Y div 14;
      For Indexer := 0 to Water_Lines do
        With Water[ Indexer ] do
          Begin
            Wave_Amount := Indexer + 5;
            Create( X, Y div Succ( Indexer ), Wave_Amount, Light_Blue, Blue );
            Image_X := 1;
            X_Reset := X div Wave_Amount;
            Image_Y := Start + Water_Lines - Indexer;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Destructor:  Ocean type - destroy.

    This method disposes of all the
    water elements in the ocean type.

***************************************)

  Destructor Ocean_Type.Destroy;
    Var
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ocean_Type.Destroy starting' );
     {$EndIf}
      For Indexer := 0 to Water_Lines do
        Water[ Indexer ].Destroy;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ocean_Type.Destroy finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Ocean type - Move.

    This method moves the elements of
    the ocean (waves) by a random amount
    depending on how far away they're
    susposed to be.

***************************************)

  Procedure Ocean_Type.Move;
    Var
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ocean_Type.Move starting' );
     {$EndIf}
      For Indexer := 0 to Succ( Random( Water_Lines ) ) do
        With Water[ Indexer ] do
          If Odd( Indexer )
            then
              Begin
                Inc( Image_X );
                If Image_X > 0
                  then
                    Image_X := -X_Reset;
              End
            else
              Begin
                Dec( Image_X );
                If Image_X < -X_Reset
                  then
                    Image_X := 0;
              End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ocean_Type.Move finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Ocean type - Put.

    This method draws the elements of
    the ocean in the buffer.

***************************************)

  Procedure Ocean_Type.Put( Var Buffer: Pointer; X, Y: Integer );
    Const
      Title = 'Ocean_Type.Put';
    Var
      Indexer: Word_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': X is', X );
      TWriteLnInt( Trace_File, Title + ': Y is', Y );
     {$EndIf}
      For Indexer := Water_Lines downto 0 do
        With Water[ Indexer ] do
          Put( Buffer, Image_X + X, Image_Y + Y );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Ship type - Create.

    This method draws the ship.

***************************************)

  Constructor Ship_Type.Create( Width, Height: Word; New_X, New_Y: Integer );
    Var
      My_Error_Code: LongInt;
      My_Sail,
      My_Ship,
      My_Fill_Pattern: Pointer;
      Work: Work_Type;
      Aft_X,
      Aft_Y,
      Fore_X,
      Fore_Y,
      Center_X,
      Center_Y: Integer;
      Filler: Filler_Type;

     (* This procedure draws the sail in the front *)
      Procedure Draw_Fore_Sail( Sail_Left, Sail_Top, Sail_Right, Sail_Bottom: Integer; Var Filler: Filler_Type );
        Const
          Title = 'Ship_Type.Create.Draw_Fore_Sail';
        Var
          Sail_Middle,
          Sail_X_Radius,
          Sail_Y_Radius: Integer;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Sail_Middle := ( Sail_Bottom + Sail_Top ) div 2;
          Sail_X_Radius := ( Sail_Right - Sail_Left ) div 8;
          Sail_Y_Radius := ( Sail_Bottom - Sail_Top ) div 2;
          Work.Clear;
          Work.Elliptical_Arc( My_Sail, Sail_Left, Sail_Middle, 270, 90, Sail_X_Radius, Sail_Y_Radius );
          Work.Line( My_Sail, Sail_Left, Sail_Top, Sail_Right, Sail_Bottom, Filler );
          Sail_Middle := ( Sail_Right + Sail_Left ) div 2;
          Sail_X_Radius := ( Sail_Right - Sail_Left ) div 2;
          Sail_Y_Radius := ( Sail_Bottom - Sail_Top ) div 10;
          Work.Elliptical_Arc( My_Sail, Sail_Middle, Succ( Sail_Bottom ), 0, 180, Sail_X_Radius, Sail_Y_Radius );
          Work.Draw( My_Sail, Filler );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure draws the sail in the back *)
      Procedure Draw_Aft_Sail( Sail_Left, Sail_Top, Sail_Right, Sail_Bottom: Integer; Var Filler: Filler_Type );
        Const
          Title = 'Ship_Type.Create.Draw_Aft_Sail';
        Var
          Sail_Middle,
          Sail_X_Radius,
          Sail_Y_Radius: Integer;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Sail_Middle := ( Sail_Bottom + Sail_Top ) div 2;
          Sail_X_Radius := ( Sail_Right - Sail_Left ) div 8;
          Sail_Y_Radius := ( Sail_Bottom - Sail_Top ) div 2;
          Work.Clear;
          Work.Elliptical_Arc( My_Sail, Sail_Right, Sail_Middle, 90, 270, Sail_X_Radius, Sail_Y_Radius );
          Work.Line( My_Sail, Sail_Right, Sail_Top, Sail_Left, Sail_Bottom, Filler );
          Sail_Middle := ( Sail_Right + Sail_Left ) div 2;
          Sail_X_Radius := ( Sail_Right - Sail_Left ) div 2;
          Sail_Y_Radius := ( Sail_Bottom - Sail_Top ) div 10;
          Work.Elliptical_Arc( My_Sail, Sail_Middle, Succ( Sail_Bottom ), 0, 180, Sail_X_Radius, Sail_Y_Radius );
          Work.Draw( My_Sail, Filler );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This procedure draws a middle sail *)
      Procedure Draw_Square_Sail( Sail_Left, Sail_Top, Sail_Right, Sail_Bottom: Integer; Var Filler: Filler_Type );
        Const
          Title = 'Ship_Type.Create.Draw_Square_Sail';
        Var
          Sail_Middle,
          Sail_X_Radius,
          Sail_Y_Radius: Integer;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Sail_Middle := ( Sail_Bottom + Sail_Top ) div 2;
          Sail_X_Radius := ( Sail_Right - Sail_Left ) div 8;
          Sail_Y_Radius := ( Sail_Bottom - Sail_Top ) div 2;
          Work.Clear;
          Work.Elliptical_Arc( My_Sail, Sail_Left, Sail_Middle, 270, 90, Sail_X_Radius, Sail_Y_Radius );
          Work.Elliptical_Arc( My_Sail, Sail_Right, Sail_Middle, 270, 90, Sail_X_Radius, Sail_Y_Radius );
          Work.Draw( My_Sail, Filler );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

    Const
      Title = 'Ship_Type.Create';
    Var
      Rope: Byte;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Fill_Start error', My_Error_Code );
           {$EndIf}
            Severe_Error_Dialog( 'Ship8.' + Title + ': Fill_Start error', My_Error_Code );
            RunError( My_Error_Code );
          End;
      Work.Start;
      Rope := Black;
      Ship_Width := Width;
      My_Ship := Image_Create( Width, Height );
      If My_Ship <> Nil
        then
          Begin
            Image_Fill( My_Ship, Clear );
           { Set Ship pattern }
            My_Fill_Pattern := Image_Create( Width, Height );
            If My_Fill_Pattern <> Nil
              then
                Begin
                  Image_Dither_Vertical( My_Fill_Pattern, Brown, Black );
                  Okay := Fill_Set_Bitmap( Filler, My_Fill_Pattern );
                  Image_Dispose( My_Fill_Pattern );
                End
              else
                Okay := Fill_Set_Color( Filler, Brown );
           { Draw Ship }
            If Okay
              then
                Begin
                  Center_X := Round( Width * 0.4 );
                  Center_Y := Round( Height * 0.8 );
                 { Hull }
                  Work.Elliptical_Arc( My_Ship, Round( Width * 0.45 ), Center_Y,
                                       180, 360, Center_X, Round( Height * 0.2 ) );
                  Work.Draw( My_Ship, Filler );
                 { Main Mast }
                  Center_X := Round( Width * 0.45 );
                  Work.Line( My_Ship, Center_X, 1, Pred( Center_X ), Center_Y, Filler );
                  Work.Line( My_Ship, Center_X, 1, Succ( Center_X ), Center_Y, Filler );
                 { Fore Mast }
                  Fore_Y := Round( Height * 0.1 );
                  Fore_X := Round( Width * 0.7 );
                  Work.Line( My_Ship, Fore_X, Fore_Y, Pred( Fore_X ), Center_Y, Filler );
                  Work.Line( My_Ship, Fore_X, Fore_Y, Succ( Fore_X ), Center_Y, Filler );
                 { Aft Mast }
                  Aft_Y := Round( Height * 0.1 );
                  Aft_X := Round( Width * 0.2 );
                  Work.Line( My_Ship, Aft_X, Aft_Y, Pred( Aft_X ), Center_Y, Filler );
                  Work.Line( My_Ship, Aft_X, Aft_Y, Succ( Aft_X ), Center_Y, Filler );
                 { Draw Masts }
                  Work.Draw( My_Ship, Filler );
                 { Draw riggings }
                 { Main riggings }
                  Image_Draw_Line( My_Ship, Center_X, Round( Width * 0.2 ), Center_X - 4, Center_Y, Rope );
                  Image_Draw_Line( My_Ship, Center_X, Round( Width * 0.2 ), Center_X, Center_Y, Rope );
                  Image_Draw_Line( My_Ship, Center_X, Round( Width * 0.2 ), Center_X + 4, Center_Y, Rope );
                 { Fore Riggings}
                  Image_Draw_Line( My_Ship, Fore_X, Round( Width * 0.25 ), Fore_X - 4, Center_Y, Rope );
                  Image_Draw_Line( My_Ship, Fore_X, Round( Width * 0.25 ), Fore_X, Center_Y, Rope );
                  Image_Draw_Line( My_Ship, Fore_X, Round( Width * 0.25 ), Fore_X + 4, Center_Y, Rope );
                 { Aft Riggings}
                  Image_Draw_Line( My_Ship, Aft_X, Round( Width * 0.25 ), Aft_X - 4, Center_Y, Rope );
                  Image_Draw_Line( My_Ship, Aft_X, Round( Width * 0.25 ), Aft_X, Center_Y, Rope );
                  Image_Draw_Line( My_Ship, Aft_X, Round( Width * 0.25 ), Aft_X + 4, Center_Y, Rope );
                 { Draw Aft }
                  Work.Line( My_Ship, 1, Round( Height * 0.7 ), Round( Width * 0.03 ) , Center_Y, Filler );
                  Work.Line( My_Ship, Round( Width * 0.2 ), Round( Height * 0.7 ), Round( Width * 0.25 ), Center_Y, Filler );
                 { Draw Fore }
                  Work.Line( My_Ship, Round( Width * 0.81 ), Center_Y, Width, Round( Height * 0.7 ), Filler );
                  Work.Line( My_Ship, Round( Width * 0.86 ), Center_Y, Width, Round( Height * 0.7 ), Filler );
                  Work.Draw( My_Ship, Filler );
                End;
           { Draw Sails }
            My_Sail := Image_Create( Width, Height );
            If My_Sail <> Nil
              then
                Begin
                 { Set Sail Pattern }
                  My_Fill_Pattern := Image_Create( Width div 2, Height );
                  If My_Fill_Pattern <> Nil
                    then
                      Begin
                        Image_Dither_Vertical( My_Fill_Pattern, White, Dark_Gray );
                        Okay := Fill_Set_Bitmap( Filler, My_Fill_Pattern );
                        Image_Dispose( My_Fill_Pattern );
                      End
                    else
                      Okay := Fill_Set_Color( Filler, Light_Gray );
                 { Draw Aft Sail }
                  If Okay
                    then
                      Begin
                        Image_Fill( My_Sail, Clear );
                        Draw_Aft_Sail( 0, Round( Height * 0.2 ), Round( Width * 0.2 ), Round( Height * 0.6 ), Filler );
                        Image_Put_Image( My_Ship, 1, 1, My_Sail );
                      End;
                 { Set Sail Pattern }
                  My_Fill_Pattern := Image_Create( Width div 2, Height div 2 );
                  If My_Fill_Pattern <> Nil
                    then
                      Begin
                        Image_Dither_Vertical( My_Fill_Pattern, Light_Gray, Dark_Gray );
                        Okay := Fill_Set_Bitmap( Filler, My_Fill_Pattern );
                        Image_Dispose( My_Fill_Pattern );
                      End
                    else
                      Okay := Fill_Set_Color( Filler, Light_Gray );
                 { Draw Square Sails }
                  If Okay
                    then
                      Begin
                        Image_Fill( My_Sail, Clear );
                        Draw_Square_Sail( 1, 1, Round( Width * 0.2 ), Round( Height * 0.2 ), Filler );
                        Image_Put_Image( My_Ship, Round( Width * 0.1 ), Round( Height * 0.2 ), My_Sail );
                        Image_Put_Image( My_Ship, Round( Width * 0.35 ), Round( Height * 0.1 ), My_Sail );
                        Image_Put_Image( My_Ship, Round( Width * 0.35 ), Round( Height * 0.3 ), My_Sail );
                        Image_Put_Image( My_Ship, Round( Width * 0.6 ), Round( Height * 0.2 ), My_Sail );
                        Image_Fill( My_Sail, Clear );
                        Draw_Square_Sail( 1, 1, Round( Width * 0.3 ), Round( Height * 0.3 ), Filler );
                        Image_Put_Image( My_Ship, Round( Width * 0.05 ), Round( Height * 0.4 ), My_Sail );
                        Image_Put_Image( My_Ship, Round( Width * 0.3 ), Round( Height * 0.5 ), My_Sail );
                        Image_Put_Image( My_Ship, Round( Width * 0.55 ), Round( Height * 0.4 ), My_Sail );
                      End;
                 { Set Sail Pattern }
                  My_Fill_Pattern := Image_Create( Width div 2, Height );
                  If My_Fill_Pattern <> Nil
                    then
                      Begin
                        Image_Dither_Vertical( My_Fill_Pattern, White, Dark_Gray );
                        Okay := Fill_Set_Bitmap( Filler, My_Fill_Pattern );
                        Image_Dispose( My_Fill_Pattern );
                      End
                    else
                      Okay := Fill_Set_Color( Filler, Light_Gray );
                 { Draw Fore Sail }
                  If Okay
                    then
                      Begin
                        Image_Fill( My_Sail, Clear );
                        Draw_Fore_Sail( Round( Width * 0.7 ), Round( Height * 0.2 ), Width, Round( Height * 0.7 ), Filler );
                        Image_Put_Image( My_Ship, 1, 1, My_Sail );
                      End;
                  Image_Dispose( My_Sail );
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Image_Create error 1' );
                 {$EndIf}
                  Error_Dialog( 'Ship8.' + Title + ': Image_Create error', Out_Of_Memory );
                End;
          End
        else
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Image_Create error 2' );
           {$EndIf}
            Error_Dialog( 'Ship8.' + Title + ': Image_Create error', Out_Of_Memory );
          End;
      Image := My_Ship;
      X := New_X;
      Y := New_Y;
      Movement := 0;
      Rotation := 360;
      Work.Finish;
      If not Fill_Finish( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': Fill_Finish error', My_Error_Code );
           {$EndIf}
            Error_Dialog( 'Ship8.' + Title + ': Fill_Finish error', My_Error_Code );
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Destructor:  Ship type - Destroy.

    This method disposes of the ship
    image.

***************************************)

  Destructor Ship_Type.Destroy;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ship_Type.Destroy starting' );
     {$EndIf}
      Image_Dispose( Image );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ship_Type.Destroy finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Ship type - Move.

    This method moves the ship in a
    waterwards direction.

***************************************)

  Procedure Ship_Type.Move( Screen_X: Word );
    Const
      Title = 'Ship_Type.Move';
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
      TWriteLnInt( Trace_File, Title + ': Screen_X is', Screen_X );
     {$EndIf}
      Inc( Movement );
      Case Movement of
        2:
          Dec( Y );
        12:
          Dec( Rotation );
        22:
          Inc( X );
        32:
          Inc( Rotation );
        42:
          Inc( Y );
        52:
          Inc( Rotation );
        62:
          Inc( X );
        72:
          Dec( Rotation );
        82:
          Begin
            Movement := 0;
            If X > Screen_X
              then
                X := -Ship_Width
          End;
      End; {case}
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

(***************************************

  Procedure:  Ship type - Put.

    This procedure puts the image of the
    ship on the background buffer.

***************************************)

  Procedure Ship_Type.Put( Var Buffer: Pointer );
     {$IfDef FreePascal} Inline; {$EndIf}
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ship_Type.Put starting' );
     {$EndIf}
      Image_Rotate_Put_Image( Buffer, X, Y, Image, Rotation );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Ship_Type.Put finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Demonstration.

    This procedure draws the
    demonstration of my graphics system
    on the screen.

***************************************)

  Procedure Demonstration;
    Var
      My_Time,
      Start_Memory,
      Finish_Memory: LongInt;
      Ocean,
      Buffer,
      Background: Pointer;
      My_X,
      My_Y,
      Screen_X,
      Screen_Y: Word;
      Water: Ocean_Type;
     {$IfDef Clouds}
      Clouds: Clouds_Type;
     {$EndIf}
      Ship: Ship_Type;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Demonstration starting' );
     {$EndIf}
     { Set the window name }
      Name_Window( 'Ship Demonstration 8bit', 'Ship Demonstration Program' );
     { Set up the graphic mode. }
      If Set_Graphics_Mode
        then
          Begin
           { Delay for windows operating system }
           {$IfDef WindowsAll}
            Delay( 2000 );
           {$EndIf}
           {$IfDef Debug}
            Start_Memory := MemAvail;
           {$EndIf}
            My_X := Maximum_X;
            My_Y := Maximum_Y;
           { Create the dark sky background. }
            Background := Make_Starry_Sky( My_X, My_Y );
            While Background = Nil do
              Begin
                Dec( My_X );
                Dec( My_Y );
                Background := Make_Starry_Sky( My_X, My_Y );
              End;
           { Draw the static ocean }
            Ocean := Image_Create( My_X, Round( My_Y * 0.54 ) );
            If Ocean <> Nil
              then
                Begin
                  Image_Dither_Vertical( Ocean, Light_Blue, Blue );
                  Image_Put_Image( Background, 1, Round( My_Y * 0.54 ), Ocean );
                  Image_Dispose( Ocean );
                End;
            Screen_X := Succ( ( Maximum_X - My_X ) div 2 );
            Screen_Y := Succ( ( Maximum_Y - My_Y ) div 2 );
           { Create the ocean background }
            Water.Create( Round( My_X * 1.4 ), My_Y div 2 );
           { Create the ship }
            Ship.Create( My_X div 3, My_Y div 3, My_X div 3, My_Y div 4 );
           { Create the clouds }
           {$IfDef Clouds}
            Clouds.Create( My_X, My_Y );
           {$EndIf}
           { Create the buffer }
            Buffer := Image_Create( My_X, My_Y );
            If Buffer = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'Demonstration exiting, Image_Create error' );
                 {$EndIf}
                  Exit;
                End;
           { Start the main loop }
            Repeat
              My_Time := Start_Timer;
             { Draw the background }
              Image_Put_Image( Buffer, 0, 0, Background );
             { Draw the clouds }
             {$IfDef Clouds}
              Clouds.Put( Buffer );
             {$EndIf}
             { Draw the ship }
              Ship.Put( Buffer );
             { Generate the ocean }
              Water.Put( Buffer, -40, My_Y div 2 );
             { Display the screen }
              Okay := Screen_Set_Image( Buffer, Screen_X, Screen_Y );
             { Move the objects }
              Water.Move;
             {$IfDef Clouds}
              Clouds.Move( My_X );
             {$EndIf}
              Ship.Move( My_X );
              Wait_To( My_Time, Delay_Wait_Time );
           {$IfDef FreePascal}
            Until KeyPressed(); {FreePascal bug}
           {$Else}
            Until KeyPressed;
           {$EndIf}
           { Dispose of the elements }
            Image_Dispose( Buffer );
           {$IfDef Clouds}
            Clouds.Destroy;
           {$EndIf}
            Ship.Destroy;
            Water.Destroy;
            Image_Dispose( Background );
           {$IfDef FreePascal}
            Okay := ReadKey() = #0; { Free Pascal bug }
           {$Else}
            Okay := ReadKey = #0;
           {$EndIf}
           {$IfDef Debug}
            Finish_Memory := MemAvail;
           {$EndIf}
            Restore_Mode;
           {$IfDef Debug}
            If Start_Memory <> Finish_Memory
              then
                Begin
                 {$IfDef Trace}
                  TDone( Trace_File, 'Demonstration: Memory check error' );
                 {$EndIf}
                  Severe_Error_Dialog( 'Ship8.Demonstration: Memory check error', Out_Of_Memory );
                  RunError( Out_Of_Memory );
                End;
           {$EndIf}
          End
        else
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Demonstration: Unsupported graphic mode' );
           {$EndIf}
           {$IfNDef SkipWrite}
            WriteLn( 'Graphic mode unsupported' );
           {$EndIf}
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Demonstration finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Program Main.

    Set up the trace file if necessary.
    do the demonstration.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Ship8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Ship8.txt', 'Program starting' );
   {$EndIf}
   {$IfDef MSDOS}
    Color_Value := High_Colors;
   {$EndIf}
    Demonstration;
   {$IfNDef SkipWrite}
   {$IfDef Linux}
    WriteLn( 'Portions CopyRight 1998, The Open Group.' );
   {$EndIf}
    WriteLn( 'Goodbye' );
   {$EndIf}
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Ship8 finished' );
   {$EndIf}
  End.


