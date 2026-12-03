(*****************************************************************************

  Images Definition 8
    Unit version 1.47

  How it works:
    This unit defines several more advanced routines for the images unit as
    methods.

  Features:
    Has several seperate routines include here, including...
      Color fill - fills the image with a specified color.
      Scrolling - Pixel scrolls in all four directions.
      Image translation - Draws images on each other in various orientations
      Several support drawing routines.

  Limitations:

  Versions
    1.00 - original seperated from Images unit.
    1.10 - Updated code for better circle drawing.
    1.11 - Added Data.Finish to Draw_Box.
    1.20 - Updated code to support Free Pascal compiler.
    1.30 - Updated code to use Trace unit and other enhancements.
    1.40 - Updated code for Delphi and Windows64
    1.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.42 - Moved some definitions and data to MiscBase.
    1.43 - Altered code to provide for larger ellipses / higher resolutions.
    1.44 - Updated code for tracing.
    1.45 - Alteration for updated Work Core unit.
    1.46 - Minor revision to increase speed.
    1.47 - Added Arm assembler code.

  Authors:
    Paul Renaud - 2023-2024, 2015-2021, 2003-1996, 1992.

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
    Windows(32/64).

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit ImgDef8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlays & Numeric co-processor }
   {$EndIf}

    Uses
      ImgBase8,
      ImgCore8,
      MiscBase,
      Pixels8,
      Semaphor;

    Type
     { Defines the image stacking system }
      Image_Stack_Type = Object( Semaphore_Object_Type )
                           List: Blitz_Exchange_Pointer;
                           Constructor Start( Var My_Result: Integer_Type );
                           Function Pop: Integer_Type;
                           Function Push( Image: Pointer; Left, Top: LongInt; New_Image: Pointer ): Integer_Type;
                         End;

     { This defines a pointer to the final type }
      Final_Pointer_Type = ^Final_Type;

     { Defines the final image system as fully operational }
      Final_Type = Object( Pixeled_Type )
                     Constructor Start( Width, Height: Word; Var My_Result: Integer_Type );
                    { Structure altering routines }
                     Function Fill( Color: Image_Element ): Integer_Type;
                     Function Flip: Integer_Type;
                     Function Reverse: Integer_Type;
                     Function Rotate_Put_Image( X, Y: LongInt; New_Image: Pointer; Rotation: LongInt ): Integer_Type;
                     Function Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3: LongInt; New_Image: Pointer ): Integer_Type;
                     Function Scroll_Down( New_Color: Image_Element ): Integer_Type;
                     Function Scroll_Left( New_Color: Image_Element ): Integer_Type;
                     Function Scroll_Right( New_Color: Image_Element ): Integer_Type;
                     Function Scroll_Up( New_Color: Image_Element ): Integer_Type;
                     Function Shrink( Width, Height: Word ): Integer_Type;
                     Function Translate_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt;
                                                   New_Image: Pointer ): Integer_Type;
                    { Structure checking routines }
                     Function Get_3D_Pixel( X, Y: LongInt; Var Depth: Integer ): Image_Element;
                     Function Get_Pixel( X, Y: LongInt ): Image_Element;
                    { Special routines }
                     Function Get_Buffer: Pointer;
                     Function Get_ZBuffer: Pointer;
                    { Drawing routines }
                     Function Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y,
                                                     Depth: LongInt; Color: Image_Element ): Integer_Type;
                     Function Draw_3D_Ellipse( X, Y, Z: LongInt; X_Radius, Y_Radius: Word;
                                               Color: Image_Element ): Integer_Type;
                     Function Draw_3D_Elliptical_Arc( X, Y, Z: LongInt; Start_Angle, End_Angle, X_Radius,
                                                      Y_Radius: Word; Color: Image_Element ): Integer_Type;
                     Function Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2: LongInt; Color: Image_Element ): Integer_Type;
                     Function Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y: LongInt;
                                                  Color: Image_Element ): Integer_Type;
                     Function Draw_Disjoint_Ellipse( X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word;
                                                     Color: Image_Element ): Integer_Type;
                     Function Draw_Ellipse( X, Y: LongInt; X_Radius, Y_Radius: Word; Color: Image_Element ): Integer_Type;
                     Function Draw_Ellipse_Box( X1, Y1, X2, Y2: LongInt; X_Radius,
                                                Y_Radius: Word; Color: Image_Element ): Integer_Type;
                     Function Draw_Elliptical_Arc( X, Y: LongInt; Start_Angle, End_Angle, X_Radius,
                                                   Y_Radius: Word; Color: Image_Element ): Integer_Type;
                     Function Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Image_Element ): Integer_Type;
                     Function Draw_Polygon( Var Points; Amount: Word; Color: Image_Element ): Integer_Type;
                     Function Draw_Rectangle( Left, Top, Right, Bottom: LongInt; Color: Image_Element ): Integer_Type;
                     Function Plot_3D_Pixel( X, Y, Depth: LongInt; Color: Image_Element ): Integer_Type;
                     Function Put_Character( X, Y: LongInt; Character: Char; Color: Image_Element ): Integer_Type;
                     Function Put_Pixel( X, Y: LongInt; Color: Image_Element ): Integer_Type;
                     Function Put_String( X, Y: LongInt; Sentence: String; Color: Image_Element ): Integer_Type;
                    { Fill routines }
                     Function Draw_Box( Left, Top, Right, Bottom: LongInt; Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Filled_3D_Ellipse( CX, CY, Z: LongInt; X_Radius, Y_Radius: Word;
                                                      Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Filled_3D_Rectangle( X1, Y1, Z, X2, Y2: LongInt; Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Filled_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word;
                                                   Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Filled_Ellipse_Box( X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word;
                                                       Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Filled_Polygon( Var Points; Amount: Word; Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Filled_Rectangle( Left, Top, Right, Bottom: LongInt; Var Filling: Fill_Type ): Integer_Type;
                     Function Draw_Sector( X, Y: LongInt; Start_Angle, End_Angle, X_Radius,
                                           Y_Radius: Word; Var Filling: Fill_Type ): Integer_Type;
                    Private
                     Function  Squash( Row_Amount, Column_Amount: Word; Background: Image_Element ): Integer_Type;
                   End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional code for debugging }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgBase,
      ImgSprt8,
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      WrkCore8;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Final type - Start.

    This constructor starts the object.

***************************************)

    Constructor Final_Type.Start( Width, Height: Word; Var My_Result: Integer_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Final_Type.Start starting' );
       {$EndIf}
        Image_Type.Start( Width, Height, My_Result );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Final_Type.Start finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Fill.

    This function fills the window with
    the given color or dither-pattern if
    it's a low color mode.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Final_Type.Fill( Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Fill';
      Var
        My_Result: Integer_Type;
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
              TWriteLnInt( Trace_File, Title + ' Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Fill := My_Result;
              Exit;
            End;
       { Fill the image }
        If Dithering
          then
            My_Result := Dither_Fill_Image( Color )
          else
            Internal_Fill_Image( Color );
        If ZBuffer <> Nil
          then
            Internal_Clear_Zbuffer;
       { Set the return code }
        Fill := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Fill := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Scroll left.

    This function scolls the image left
    by one pixel  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Scroll_Left( New_Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Scroll_Left';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Scroll_Left := My_Result;
              Exit;
            End;
       { Scroll the area }
        Move( Image_Area^[ 2 ], Image_Area^[ 1 ], Pred( X_Area * Y_Area ) );
       { Clear the new column & Set return code }
        Scroll_Left := Clear_Image_Column( X_Area, New_Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Scroll_Left := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Scroll right.

    This function scolls the image right
    by one pixel.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Scroll_Right( New_Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Scroll_Right';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Scroll_Right := My_Result;
              Exit;
            End;
       { Scroll the area }
        Move( Image_Area^[ 1 ], Image_Area^[ 2 ], Pred( X_Area * Y_Area ) );
       { Clean new column & Set return code }
        Scroll_Right := Clear_Image_Column( 1, New_Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Scroll_Right := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Scroll up.

    This function scolls the image up by
    one pixel.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Scroll_Up( New_Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Scroll_Up';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Scroll_Up := My_Result;
              Exit;
            End;
       { Scroll the area }
        Move( Image_Area^[ Succ( X_Area ) ], Image_Area^[ 1 ], X_Area * Pred( Y_Area ) );
       { Clear new row & Set return code }
        Scroll_Up := Clear_Image_Row( Y_Area, New_Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Scroll_Up := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Scroll down.

    This function scolls the image up by
    one pixel.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Scroll_Down( New_Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Scroll_Down';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Scroll_Down := My_Result;
              Exit;
            End;
       { Scroll the area }
        Move( Image_Area^[ 1 ], Image_Area^[ Succ( X_Area ) ], X_Area * Pred( Y_Area ) );
       { Clear new row & Set return code }
        Scroll_Down := Clear_Image_Row( 1, New_Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Scroll_Down := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Get pixel.

    This function returns the color of
    the image pixel at the specified
    location.  It returns the value if
    successful, otherwise a blank pixel.

***************************************)

    Function Final_Type.Get_Pixel( X, Y: LongInt ): Image_Element;
      Const
        Title = 'Final_Type.Get_Pixel';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Pixel := 0;
              Exit;
            End;
       { Get the pixel & Set result }
        Get_Pixel := Internal_Get_Pixel( X, Y );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;


(***************************************

  Function:  Final type - Put pixel.

    This function changes the image
    pixel at the given coordinates to
    the supplied color.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Final_Type.Put_Pixel( X, Y: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Put_Pixel';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Put_Pixel := My_Result;
              Exit;
            End;
       { Plot the pixel }
        Internal_Plot_Pixel( X, Y, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Put_Pixel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Flip.

    This function takes the image and
    flips it over.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Flip: Integer_Type;
      Const
        Title = 'Final_Type.Flip';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Flip := My_Result;
              Exit;
            End;
       { Flip the image }
        Internal_Flip_Image;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Flip := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Reverse.

    This function takes the image and
    reverses it.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Reverse: Integer_Type;
      Const
        Title = 'Final_Type.Reverse';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Reverse := My_Result;
              Exit;
            End;
       { Reverse the image }
        Internal_Reverse_Image;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Reverse := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw elliptical arc.

    This function draws an elliptical arc on
    the image at the specified location.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Final_Type.Draw_Elliptical_Arc( X, Y: LongInt; Start_Angle, End_Angle, X_Radius,
                                             Y_Radius: Word; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Elliptical_Arc';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Elliptical_Arc := My_Result;
              Exit;
            End;
       { Draw the arc }
        Internal_Draw_Ellipical_Arc( X, Y, Start_Angle, End_Angle, X_Radius, Y_Radius, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Elliptical_Arc := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Draw box.

    This function draws a box in the
    image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Draw_Box( Left, Top, Right, Bottom: LongInt; Var Filling: Fill_Type ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Box';
      Var
        Temporary: LongInt;
        My_Result: Integer_Type;
        Data: Work_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the parameters }
        If Left > Right
          then
            Begin
              Temporary := Left;
              Left := Right;
              Right := Temporary;
            End;
        If Top < Bottom
          then
            Begin
              Temporary := Top;
              Top := Bottom;
              Bottom := Temporary;
            End;
       { Lock both structures }
        My_Result := Reserve_With_Fast( Filling );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Box := My_Result;
              Exit;
            End;
       { Draw the box }
        Data.Start;
        Filled_Line( Data, @Self, Left, Top, Left, Bottom, Filling );
        Filled_Line( Data, @Self, Right, Top, Right, Bottom, Filling );
        Data.Finish;
       { Release first structures }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Box := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Box := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Draw ellipse.

    This function draws an ellipse on
    the image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Draw_Ellipse( X, Y: LongInt; X_Radius, Y_Radius: Word; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Ellipse';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIF}
              Draw_Ellipse := My_Result;
              Exit;
            End;
       { Draw the ellipse }
        Internal_Draw_Ellipse( X, Y, X_Radius, Y_Radius, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Ellipse := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw filled ellipse.

    This function draws a filled ellipse at the
    given coordinates. It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Final_Type.Draw_Filled_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Var Filling: Fill_Type ): Integer_Type;

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Final_Type.Draw_Filled_Ellipse.Small';
        Var
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          T: TType;
          D: DType;
          X,
          Y: Integer_Type;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              Fill_Line( CxPlus, CxMinus, CyPlus, Filling );
              If CyPlus > CyMinus
                then
                  Fill_Line( CxPlus, CxMinus, CyMinus, Filling );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  Fill_Line( CxPlus, CxMinus, CyPlus, Filling );
                  Fill_Line( CxPlus, CxMinus, CyMinus, Filling );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a larger ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Final_Type.Draw_Filled_Ellipse.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          Draw_Pixels: Boolean;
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
              Fill_Line( CxPlus, CxMinus, CyPlus, Filling );
              If CyPlus > CyMinus
                then
                  Fill_Line( CxPlus, CxMinus, CyMinus, Filling );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  Fill_Line( CxPlus, CxMinus, CyPlus, Filling );
                  Fill_Line( CxPlus, CxMinus, CyMinus, Filling );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Final_Type.Draw_Filled_Ellipse';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Filling );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Ellipse := My_Result;
              Exit;
            End;
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       { Release first structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Filled_Ellipse := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Ellipse := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw filled ellipse box.

    This function draws a filled box with rounded
    corners. It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Final_Type.Draw_Filled_Ellipse_Box( X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word;
                                                 Var Filling: Fill_Type ): Integer_Type;

     (* This sub-procedure draws the small ellipse box *)
      Procedure Small;
        Const
          Title = 'Final_Type.Draw_Filled_Ellipse_Box.Small';
        Var
          X2Plus,
          Y2Plus,
          X1Minus,
          Y1Minus: LongInt;
          T: TType;
          D: DType;
          X,
          Y: Integer_Type;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              X2Plus := X2 + X;
              Y2Plus := Y2 + Y;
              X1Minus := X1 - X;
              Y1Minus := Y1 - Y;
              Fill_Line( X2Plus, X1Minus, Y2Plus, Filling );
              Fill_Line( X2Plus, X1Minus, Y1Minus, Filling );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  X2Plus := X2 + X;
                  Y2Plus := Y2 + Y;
                  X1Minus := X1 - X;
                  Y1Minus := Y1 - Y;
                  Fill_Line( X2Plus, X1Minus, Y2Plus, Filling );
                  Fill_Line( X2Plus, X1Minus, Y1Minus, Filling );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
          X1Minus := X1 - X_Radius;
          X2Plus := X2 + X_Radius;
          For Y := Y2 downto Y1 do
            Fill_Line( X1Minus, X2Plus, Y, Filling );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws the large ellipse box, but is slower *)
      Procedure Large;
        Const
          Title = 'Final_Type.Draw_Filled_Ellipse_Box.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          X2Plus,
          Y2Plus,
          X1Minus,
          Y1Minus: LongInt;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              X2Plus := X2 + X;
              Y2Plus := Y2 + Y;
              X1Minus := X1 - X;
              Y1Minus := Y1 - Y;
              Fill_Line( X2Plus, X1Minus, Y2Plus, Filling );
              Fill_Line( X2Plus, X1Minus, Y1Minus, Filling );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  X2Plus := X2 + X;
                  Y2Plus := Y2 + Y;
                  X1Minus := X1 - X;
                  Y1Minus := Y1 - Y;
                  Fill_Line( X2Plus, X1Minus, Y2Plus, Filling );
                  Fill_Line( X2Plus, X1Minus, Y1Minus, Filling );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
          X1Minus := X1 - X_Radius;
          X2Plus := X2 + X_Radius;
          For Y := Y2 downto Y1 do
            Fill_Line( X1Minus, X2Plus, Y, Filling );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Final_Type.Draw_Filled_Ellipse_Box';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Filling );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Ellipse_Box := My_Result;
              Exit;
            End;
       { Draw the box }
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       { Release first structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Filled_Ellipse_Box := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Ellipse_Box := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function: Final type - Draw disjoint ellipse.

    This function draws the corners of an ellipse
    putting them at seperated locations. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Final_Type.Draw_Disjoint_Ellipse( X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word;
                                               Color: Image_Element ): Integer_Type;

     (* This sub-procedure draws the small ellipse *)
      Procedure Small;
        Const
          Title = 'Final_Type.Draw_Disjoint_Ellipse.Small';
        Var
          X2Plus,
          Y2Plus,
          X1Minus,
          Y1Minus: LongInt;
          T: TType;
          D: DType;
          X,
          Y: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              X2Plus := X2 + X;
              Y2Plus := Y2 + Y;
              X1Minus := X1 - X;
              Y1Minus := Y1 - Y;
              Internal_Plot_Pixel( X2Plus, Y2Plus, Color );
              Internal_Plot_Pixel( X1Minus, Y2Plus, Color );
              Internal_Plot_Pixel( X2Plus, Y1Minus, Color );
              Internal_Plot_Pixel( X1Minus, Y1Minus, Color );
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            X2Plus := X2 + X;
            Y2Plus := Y2 + Y;
            X1Minus := X1 - X;
            Y1Minus := Y1 - Y;
            Internal_Plot_Pixel( X2Plus, Y2Plus, Color );
            Internal_Plot_Pixel( X1Minus, Y2Plus, Color );
            Internal_Plot_Pixel( X2Plus, Y1Minus, Color );
            Internal_Plot_Pixel( X1Minus, Y1Minus, Color );
            Circle_Calculate2( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws the large ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Final_Type.Draw_Disjoint_Ellipse.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          X2Plus,
          Y2Plus,
          X1Minus,
          Y1Minus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Draw the disjoint ellipse }
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              X2Plus := X2 + X;
              Y2Plus := Y2 + Y;
              X1Minus := X1 - X;
              Y1Minus := Y1 - Y;
              Internal_Plot_Pixel( X2Plus, Y2Plus, Color );
              Internal_Plot_Pixel( X1Minus, Y2Plus, Color );
              Internal_Plot_Pixel( X2Plus, Y1Minus, Color );
              Internal_Plot_Pixel( X1Minus, Y1Minus, Color );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            X2Plus := X2 + X;
            Y2Plus := Y2 + Y;
            X1Minus := X1 - X;
            Y1Minus := Y1 - Y;
            Internal_Plot_Pixel( X2Plus, Y2Plus, Color );
            Internal_Plot_Pixel( X1Minus, Y2Plus, Color );
            Internal_Plot_Pixel( X2Plus, Y1Minus, Color );
            Internal_Plot_Pixel( X1Minus, Y1Minus, Color );
            Circle_Calculate2X( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Final_Type.Draw_Disjoint_Ellipse';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Disjoint_Ellipse := My_Result;
              Exit;
            End;
       { Draw the disjoint ellipse }
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Disjoint_Ellipse := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Draw line.

    This function draws a line on the
    image. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Line';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Line := My_Result;
              Exit;
            End;
       { Draw the line }
        Internal_Draw_Line( X1, Y1, X2, Y2, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw ellipse box.

    This function draws an ellipse box which is
    a box with rounded corners on the image area.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Final_Type.Draw_Ellipse_Box( X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word;
                                          Color: Image_Element ): Integer_Type;
      Var
        Value: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Final_Type.Draw_Ellipse_Box starting' );
       {$EndIf}
        My_Result := Draw_Disjoint_Ellipse( X1, Y1, X2, Y2, X_Radius, Y_Radius, Color );
        If My_Result = 0
          then
            Begin
              Value := Y1 - Y_Radius;
              My_Result := Draw_Line( X1, Value, X2, Value, Color );
            End;
        If My_Result = 0
          then
            Begin
              Value := X1 - X_Radius;
              My_Result := Draw_Line( Value, Y1, Value, Y2, Color );
            End;
        If My_Result = 0
          then
            Begin
              Value := X2 + X_Radius;
              My_Result := Draw_Line( Value, Y1, Value, Y2, Color );
            End;
        If My_Result = 0
          then
            Begin
              Value := Y2 + Y_Radius;
              My_Result := Draw_Line( X1, Value, X2, Value, Color );
            End;
       { Set the return code }
        Draw_Ellipse_Box := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Final_Type.Draw_Ellipse_Box finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw filled polygon.

    This function draws a filled polygon.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Final_Type.Draw_Filled_Polygon( Var Points; Amount: Word; Var Filling: Fill_Type ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Filled_Polygon';
      Var
        Info: Points_Type absolute Points;
        My_Result: Integer_Type;
        Data: Work_Type;
        My_Index: Word_Type;
        New_Point,
        Old_Point,
        Previous_Point: Point_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Filling.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Polygon := My_Result;
              Exit;
            End;
       { Draw the polygon }
        Data.Start;
        Old_Point := Info[ Amount ];
        Previous_Point := Info[ 1 ];
        My_Index := 2;
        While My_Index <= Amount do
          Begin
            New_Point := Info[ My_Index ];
            If ( Old_Point.Y < Previous_Point.Y ) and ( Previous_Point.Y > New_Point.Y )
              then
                Data.Line( @Self, Old_Point.X, Old_Point.Y, Previous_Point.X, Previous_Point.Y, Filling )
              else
                If ( Old_Point.Y > Previous_Point.Y ) and ( Previous_Point.Y < New_Point.Y )
                  then
                    Data.Line( @Self, Old_Point.X, Old_Point.Y, Previous_Point.X, Previous_Point.Y, Filling )
                  else
                    If Old_Point.Y <> Previous_Point.Y
                      then
                        Begin
                          Data.Line( @Self, Old_Point.X, Old_Point.Y, Previous_Point.X, Previous_Point.Y, Filling );
                          Data.Pixel( Previous_Point.X, Previous_Point.Y )
                        End
                      else
                        Begin
                          If Previous_Point.Y < New_Point.Y
                            then
                              Data.Pixel( Previous_Point.X, Previous_Point.Y )
                        End;
            Old_Point := Previous_Point;
            Previous_Point := New_Point;
            Inc( My_Index );
          End;
        Data.Line( @Self, Old_Point.X, Old_Point.Y, Previous_Point.X, Previous_Point.Y, Filling );
        Data.Draw( @Self, Filling );
        Data.Finish;
       { Release the structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Filled_Polygon := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Draw polygon.

    This function draws a polygon on the
    image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Draw_Polygon( Var Points; Amount: Word; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Polygon';
      Var
        Info: Points_Type absolute Points;
        My_Result: Integer_Type;
        My_Index: Word_Type;
        Last_Point,
        First_Point: Point_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Polygon := My_Result;
              Exit;
            End;
       { Draw the polygon }
        First_Point := Info[ 1 ];
       {$IfDef FreePascal}
        My_Index := 2;
        While My_Index <= Amount do
          Begin
            Last_Point := Info[ My_Index ];
            Internal_Draw_Line( First_Point.X, First_Point.Y, Last_Point.X, Last_Point.Y, Color );
            First_Point := Last_Point;
            Inc( My_Index );
          End;
       {$Else}
        For My_Index := 2 to Amount do
          Begin
            Last_Point := Info[ My_Index ];
            Internal_Draw_Line( First_Point.X, First_Point.Y, Last_Point.X, Last_Point.Y, Color );
            First_Point := Last_Point;
          End;
       {$EndIf}
        First_Point := Info[ 1 ];
        Internal_Draw_Line( First_Point.X, First_Point.Y, Last_Point.X, Last_Point.Y, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Polygon := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw filled rectangle.

    This function draws a filled rectangle on the
    image. It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Final_Type.Draw_Filled_Rectangle( Left, Top, Right, Bottom: LongInt; Var Filling: Fill_Type ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Filled_Rectangle';
      Var
        Temporary: LongInt;
        My_Result: Integer_Type;
        Data: Work_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust parameters }
        If Left > Right
          then
            Begin
             { Swap the values }
              Temporary := Left;
              Left := Right;
              Right := Temporary;
            End;
        If Top < Bottom
          then
            Begin
             { Swap the values }
              Temporary := Top;
              Top := Bottom;
              Bottom := Temporary;
            End;
       { Lock both structures }
        My_Result := Reserve_With_Fast( Filling );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Rectangle := My_Result;
              Exit;
            End;
       { Draw the Rectangle }
        Data.Start;
        Filled_Line( Data, @Self, Left, Top, Left, Bottom, Filling );
        Filled_Line( Data, @Self, Right, Top, Right, Bottom, Filling );
        Data.Finish;
       { Release first structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Filled_Rectangle := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_Rectangle := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Draw sector.

    This function draws a portion of a
    circle in the image area as defined
    by the given parameters. It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Final_Type.Draw_Sector( X, Y: LongInt; Start_Angle, End_Angle, X_Radius,
                                     Y_Radius: Word; Var Filling: Fill_Type ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Sector';
      Var
        My_Result: Integer_Type;
        Arc_Coordinate: Arc_Coordinates_Type;
        Data: Work_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize object }
        Arc_Coordinate.Start;
       { Lock the structure }
        My_Result := Filling.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Sector := My_Result;
              Exit;
            End;
       { Draw the sector }
        Data.Start;
        Data.Internal_Elliptical_Arc( Arc_Coordinate, @Self, X, Y, Start_Angle, End_Angle, X_Radius, Y_Radius );
        Data.Line( @Self, Arc_Coordinate.Start_X_Coordinate, Arc_Coordinate.Start_Y_Coordinate, X, Y, Filling );
        Data.Line( @Self, Arc_Coordinate.Finish_X_Coordinate, Arc_Coordinate.Finish_Y_Coordinate, X, Y, Filling );
        Data.Draw( @Self, Filling );
        Data.Finish;
       { Release the structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { set the return code }
        Draw_Sector := My_Result;
       { Decommission object }
        Arc_Coordinate.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Draw rectangle.

    This function draws a horizontally
    or vertically aligned rectangle on
    the image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Draw_Rectangle( Left, Top, Right, Bottom: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Rectangle';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Rectangle := My_Result;
              Exit;
            End;
       { Draw the rectangle }
        Internal_Draw_Line( Left, Top, Left, Bottom, Color );
        Internal_Draw_Line( Left, Bottom, Right, Bottom, Color );
        Internal_Draw_Line( Right, Bottom, Right, Top, Color );
        Internal_Draw_Line( Right, Top, Left, Top, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Rectangle := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Squash.

    This function reduces the size of a
    Image. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Final_Type.Squash( Row_Amount, Column_Amount: Word; Background: Image_Element ): Integer_Type;
      Var
        Row,
        Width,
        Column: LongInt;
        My_Result: Integer_Type;
        Row_Limit: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Final_Type.Squash starting' );
       {$EndIf}
        If ( Row_Amount < Y_Area ) and ( Column_Amount < X_Area )
          then
            Begin
             { Reduce the rows }
              Row_Limit := Y_Area;
              If Row_Amount > 0
                then
                  Begin
                    Width := Y_Area;
                    Row := Width * Pred( Row_Amount );
                    Repeat
                      Scroll_Image_Row( Row div Row_Amount, Row_Limit, Background );
                      Dec( Row, Y_Area );
                      Dec( Row_Limit );
                    Until Row <= Row_Amount;
                  End;
             { Reduce the columns }
              If Column_Amount > 0
                then
                  Begin
                    Inc( Row_Limit );
                    Width := X_Area;
                    Column := Width * Pred( Column_Amount );
                    Repeat
                      Scroll_Image_Column( Column div Column_Amount, Row_Limit, Background );
                      Dec( Column, X_Area );
                    Until Column <= Column_Amount;
                  End;
              My_Result := 0;
            End
          else
            My_Result := Fill( Background );
       { Set the return code }
        Squash := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Final_Type.Squash finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Shrink.

    This function reduces the image size
    by eliminating rows and columns.  It
    returns zero if successful,
    otherwise an error code.

***************************************)

    Function Final_Type.Shrink( Width, Height: Word ): Integer_Type;
      Const
        Title = 'Final_Type.Shrink';
      Var
        My_Width,
        My_Height,
        Row_Reduction,
        Column_Reduction: LongInt;
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Shrink := My_Result;
              Exit;
            End;
       { Shrink the image }
        My_Height := Y_Area;
        My_Width := X_Area;
        Row_Reduction := My_Height - Height;
        Column_Reduction := My_Width - Width;
        If Row_Reduction < 1
          then
            Row_Reduction := 0;
        If Column_Reduction < 1
          then
            Column_Reduction := 0;
       { Squish the image & Set return code }
        Shrink := Squash( Row_Reduction, Column_Reduction, 0 );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Shrink := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function: Final type - Put character.

    This function puts a character in
    the Image using the given font. It
    returns zero if successful,
    otherwise an error code.

***************************************)

    Function Final_Type.Put_Character( X, Y: LongInt; Character: Char; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Put_Character';
      Var
        New_X,
        New_Y: LongInt;
        My_Result: Integer_Type;
        Row,
        Column: Word_Type;
        Data: Byte;
        Draw: Boolean;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Put_Character := My_Result;
              Exit;
            End;
       { Draw the character }
        Row := 1;
       { Some 64 bit versions of FreePascal had a compiler bug with FOR statements}
       {$IfDef FreePascal}
        New_Y := Y;
        While New_Y <= ( Y + 7 ) do
          Begin
            Column := 7;
            Data := My_Data_Block[ Byte( Character ), Row ];
            New_X := X;
            While New_X <= ( X + 7 ) do
              Begin
               {$IfDef AMD64}
                Asm
                  SAL Data, 1
                  SetC Draw
                End;
               {$Else}
               {$IfDef Intel32}
                Asm
                  SAL Data, 1
                  SetC Draw
                End;
               {$Else}
               {$IfDef Arm32}
                Asm
                  LdRB R0, Data
                  Cmp R0, #127
                  MovGt R1, True
                  MovLE R1, False
                  Mov R0, R0, LSL #1
                  StRB R1, Draw
                  StRB R0, Data
                End [ 'R0', 'R1' ];
               {$Else}
               {$IfDef Arm64}
                Asm
                  LdRB W0, Data
                  Cmp W0, #127
                  CSet W1, Gt
                  LSL W0, W0, #1
                  StRB W1, Draw
                  StRB W0, Data
                End [ 'X0', 'X1' ];
               {$Else}
               { Get hightest bit }
                Draw := ShortInt( Data ) < 0;
               { Shift out the highest bit for the next highest }
                Data := Byte( Data shl 1 );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
               { If the highest bit of data is one, draw a pixel }
                If Draw
                  then
                    Internal_Put_Pixel( New_X, New_Y, Color );
                Dec( Column );
                Inc( New_X );
              End;
            Inc( Row );
            Inc( New_Y );
          End;
       {$Else}
        For New_Y := Y to ( Y + 7 ) do
          Begin
            Column := 7;
            Data := My_Data_Block[ Byte( Character ), Row ];
            For New_X := X to ( X + 7 ) do
              Begin
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Draw := ShortInt( Data ) < 0;
                Data := Byte( Data shl 1 );
               {$Else}
                Asm
                  SAL Data, 1
                  SetC Draw
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Intel16}
                Asm
                  Mov Draw, False
                  SAL Data, 1
                  JNC @Over
                  Mov Draw, True
                  @Over:
                End;
               {$Else}
               { Get hightest bit }
                Draw := ShortInt( Data ) < 0;
               { Shift out the highest bit for the next highest }
                Data := Byte( Data shl 1 );
               {$EndIf} {Intel16}
               {$EndIf} {Intel32}
               { If the highest bit of data was set, draw a pixel }
                If Draw
                  then
                    Internal_Put_Pixel( New_X, New_Y, Color );
                Dec( Column );
              End;
            Inc( Row );
          End;
       {$EndIf}
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Put_Character := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Put string.

    This function puts a whole string in
    the Image using the given font.  It
    returns zero if successful,
    otherwise an error code.

***************************************)


    Function Final_Type.Put_String( X, Y: LongInt; Sentence: String; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Put_String';
      Var
        New_X,
        New_Y: LongInt;
        My_Result: Integer_Type;
        Row: Word_Type;
        Data,
        Count,
        Character: Byte;
        Draw: Boolean;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Put_String := My_Result;
              Exit;
            End;
       { Draw the string }
       { Some 64 bit versions of FreePascal had a compiler bug with FOR statements }
       {$IfDef FreePascal}
        Count := 1;
        While Count <= Length( Sentence ) do
          Begin
            Character := Byte( Sentence[ Count ] );
            Row := 1;
            New_Y := Y;
            While New_Y <= ( Y + 7 ) do
              Begin
                Data := My_Data_Block[ Character, Row ];
                New_X := X;
                While New_X <= ( X + 7 ) do
                  Begin
                   {$IfDef AMD64}
                    Asm
                      SAL Data, 1
                      SetC Draw
                    End;
                   {$Else}
                   {$IfDef Intel32}
                    Asm
                      SAL Data, 1
                      SetC Draw
                    End;
                   {$Else}
                   {$IfDef Arm32}
                    Asm
                      LdRB R0, Data
                      Cmp R0, #127
                      MovGt R1, True
                      MovLE R1, False
                      Mov R0, R0, LSL #1
                      StRB R1, Draw
                      StRB R0, Data
                    End [ 'R0', 'R1' ];
                   {$Else}
                   {$IfDef Arm64}
                    Asm
                      LdRB W0, Data
                      Cmp W0, #127
                      CSet W1, Gt
                      LSL W0, W0, #1
                      StRB W1, Draw
                      StRB W0, Data
                    End [ 'X0', 'X1' ];
                   {$Else}
                   { Get hightest bit }
                    Draw := ShortInt( Data ) < 0;
                   { Shift out the highest bit for the next highest }
                    Data := Byte( Data shl 1 );
                   {$EndIf} {Arm64}
                   {$EndIf} {Arm32}
                   {$EndIf} {Intel32}
                   {$EndIf} {AMD64}
                   { If the highest bit of data wase set, draw a pixel }
                    If Draw
                      then
                        Internal_Put_Pixel( New_X, New_Y, Color );
                    Inc( New_X );
                  End;
                Inc( Row );
                Inc( New_Y );
              End;
            Inc( X, 8 );
            Inc( Count );
          End;
       {$Else}
        For Count := 1 to Length( Sentence ) do
          Begin
            Character := Byte( Sentence[ Count ] );
            Row := 1;
            For New_Y := Y to ( Y + 7 ) do
              Begin
                Data := My_Data_Block[ Character, Row ];
                For New_X := X to ( X + 7 ) do
                  Begin
                   {$IfDef Intel32}
                   {$IfDef SpeedPascal}
                    Draw := ShortInt( Data ) < 0;
                    Data := Byte( Data shl 1 );
                   {$Else}
                    Asm
                      SAL Data, 1
                      SetC Draw
                    End;
                   {$EndIf} {SP}
                   {$Else}
                   {$IfDef Intel16}
                    Asm
                      Mov Draw, False
                      SAL Data, 1
                      JNC @Over
                      Mov Draw, True
                      @Over:
                    End;
                   {$Else}
                   { Get hightest bit }
                    Draw := ShortInt( Data ) < 0;
                   { Shift out the highest bit for the next highest }
                    Data := Byte( Data shl 1 );
                   {$EndIf} {Intel16}
                   {$EndIf} {Intel32}
                   { If the highest bit of data is one, draw a pixel }
                    If Draw
                      then
                        Internal_Put_Pixel( New_X, New_Y, Color );
                  End;
                Inc( Row );
              End;
            Inc( X, 8 );
          End;
       {$EndIf} {FP}
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Put_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw bezier spline.

    This function draws a bezier spline in the
    image.    It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Final_Type.Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X,
                                            C2_Y: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Bezier_Spline';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Bezier_Spline := My_Result;
              Exit;
            End;
       { Draw the Bezier spline }
        Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Bezier_Spline := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Translate put image.

    This function puts a copy of the new image
    in Image putting the corners at the specified
    coordinates.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Final_Type.Translate_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt; New_Image: Pointer ): Integer_Type;
      Const
        Title = 'Final_Type.Translate_Put_Image';
      Var
        Insert: ^Image_Type absolute New_Image;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Insert^ );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Translate_Put_Image := My_Result;
              Exit;
            End;
       { Put the image }
        Internal_Twist_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4, Insert^.Image_Area^, Insert^.X_Area, Insert^.Y_Area );
       { Release first structure }
        My_Result := Insert^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Insert.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Insert.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Translate_Put_Image := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Translate_Put_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Rotate put Image.

    This function puts the given image at the
    choosen coordinates but rotates it around
    that point by the specified value.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Final_Type.Rotate_Put_Image( X, Y: LongInt; New_Image: Pointer; Rotation: LongInt ): Integer_Type;
      Const
        Title = 'Final_Type.Rotate_Put_Image';
      Var
        Insert: ^Image_Type absolute New_Image;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Insert^ );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Rotate_Put_Image := My_Result;
              Exit;
            End;
       { Put the image }
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': X =', X );
        TWriteLnInt( Trace_File, Title + ': Y =', Y );
        TWriteLnInt( Trace_File, Title + ': Rotation =', Rotation );
       {$EndIf}
        Internal_Rotate_Put_Image( X, Y, Rotation, Insert^ );
       { Release first structure }
        My_Result := Insert^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Insert.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Insert.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Rotate_Put_Image := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Rotate_Put_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Skew put Image.

    This function puts the given image
    on the image but along the given
    coordinate lines.  It returns zero
    if successful, otherwise an  error
    code.

***************************************)

    Function Final_Type.Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3: LongInt; New_Image: Pointer ): Integer_Type;
      Const
        Title = 'Final_Type.Skew_Put_Image';
      Var
        Insert: ^Image_Type absolute New_Image;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Insert^ );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Skew_Put_Image := My_Result;
              Exit;
            End;
       { Put the image }
        Internal_Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3, Insert^ );
       { Release first structure }
        My_Result := Insert^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Insert.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Insert.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Skew_Put_Image := My_Result;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Skew_Put_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Final type - Get buffer.

    This function returns the pointer to
    the image buffer.  It returns the
    pointer if successful, otherwise an
    nul pointer.

***************************************)

    Function Final_Type.Get_Buffer: Pointer;
      Const
        Title = 'Final_Type.Get_Buffer';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Buffer := Nil;
              Exit;
            End;
       { Get the buffer address & Set return value }
        Get_Buffer := Image_Area;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function: Final type - Get z-buffer.

    This function returns the Z-buffer
    to the image.  It returns the
    pointer if successful, otherwise a
    null value.

***************************************)

    Function Final_Type.Get_zBuffer: Pointer;
      Const
        Title = 'Final_Type.Get_zBuffer';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_zBuffer := Nil;
              Exit;
            End;
       { Get the zbuffer pointer }
        Get_zBuffer := ZBuffer;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Plot 3-dimensional pixel.

    This function puts a 3-dimensional pixel in
    the image coordinate location.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Final_Type.Plot_3D_Pixel( X, Y, Depth: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Plot_3D_Pixel';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Plot_3D_Pixel := My_Result;
              Exit;
            End;
       { Draw the pixel }
        Internal_Plot_3D_Pixel( X, Y, Depth, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Plot_3D_Pixel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Get 3-dimensional pixel.

    This function attempts to get the pixel color
    and depth at the specified coordinates.  It
    returns the value if successful, otherwise a
    blank value.

*************************************************)

    Function Final_Type.Get_3D_Pixel( X, Y: LongInt; Var Depth: Integer ): Image_Element;
      Const
        Title = 'Final_Type.Get_3D_Pixel';
      Var
        Hold: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return values }
        Get_3D_Pixel := 0;
        Depth := 0;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the pixel }
        Hold := Get_Offset( X, Y );
        If Hold <> Biggest_Integer
          then
            Begin
              Get_3D_Pixel := Image_Area^[ Hold ];
              Depth := ZBuffer^[ Hold ];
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
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw 3-dimensional line.

    This function draws a 3-dimensional line
    across the image area. It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Final_Type.Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_3D_Line';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_3D_Line := My_Result;
              Exit;
            End;
       { Draw the line }
        Internal_Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_3D_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Final type - Draw 3-dimensional ellipse.

    This function draws a 3-dimensional ellipse in
    the image at the given depth plane. It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Final_Type.Draw_3D_Ellipse( X, Y, Z: LongInt; X_Radius, Y_Radius: Word; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_3D_Ellipse';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_3D_Ellipse := My_Result;
              Exit;
            End;
       { Draw the ellipse }
        Internal_Draw_3D_Ellipse( X, Y, Z, X_Radius, Y_Radius, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_3D_Ellipse := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Final type - Draw 3-dimensional elliptical arc.

    This function draws a 3-dimensional elliptical arc at
    the given coordinates and depth. It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Final_Type.Draw_3D_Elliptical_Arc( X, Y, Z: LongInt; Start_Angle, End_Angle, X_Radius,
                                                Y_Radius: Word; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_3D_Elliptical_Arc';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve error', My_Result );
             {$EndIf}
              Draw_3D_Elliptical_Arc := My_Result;
              Exit;
            End;
       { Draw the arc }
        Internal_Draw_3D_Elliptical_Arc( X, Y, Z, Start_Angle, End_Angle, X_Radius, Y_Radius, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_3D_Elliptical_Arc := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Final type - Draw 3-dimensional bezier spline.

    This function draws a 3-dimensional bezier spline on the
    given depth with the specified points. It returns zero
    if successful, otherwise an error code.

***********************************************************)

    Function Final_Type.Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y,
                                               Depth: LongInt; Color: Image_Element ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_3D_Bezier_Spline';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_3D_Bezier_Spline := My_Result;
              Exit;
            End;
       { Draw the Bezier spline }
        Internal_Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Depth, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_3D_Bezier_Spline := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Final type - Draw filled 3-dimensional ellipse.

    This function draws a filled 3-dimensional ellipse on
    the given depth plane in the image.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Final_Type.Draw_Filled_3D_Ellipse( CX, CY, Z: LongInt; X_Radius, Y_Radius: Word;
                                                Var Filling: Fill_Type ): Integer_Type;

     (* This sub-procedure draws the small ellipse *)
      Procedure Small;
        Const
          Title = 'Final_Type.Draw_Filled_3D_Ellipse.Small';
        Var
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          T: TType;
          D: DType;
          X,
          Y: Integer_Type;
          Draw_Pixels: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              Fill_3D_Line( CxPlus, CxMinus, CyPlus, Z, Filling );
              If CyPlus <> CyMinus
                then
                  Fill_3D_Line( CxPlus, CxMinus, CyMinus, Z, Filling );
              Circle_Calculate1( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  Fill_3D_Line( CxPlus, CxMinus, CyPlus, Z, Filling );
                  Fill_3D_Line( CxPlus, CxMinus, CyMinus, Z, Filling );
                  Draw_Pixels := False;
                End;
            Part_Circle1( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws the large ellipse, but is slower *)
      Procedure Large;
        Const
          Title = 'Final_Type.Draw_Filled_3D_Ellipse.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
          Draw_Pixels: Boolean;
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
              Fill_3D_Line( CxPlus, CxMinus, CyPlus, Z, Filling );
              If CyPlus <> CyMinus
                then
                  Fill_3D_Line( CxPlus, CxMinus, CyMinus, Z, Filling );
              Circle_Calculate1X( X, Y, T, D );
            End;
          Draw_Pixels := True;
          Repeat
            If Draw_Pixels
              then
                Begin
                  CxPlus := CX + X;
                  CxMinus := Cx - X;
                  CyPlus := Cy + Y;
                  CyMinus := Cy - Y;
                  Fill_3D_Line( CxPlus, CxMinus, CyPlus, Z, Filling );
                  Fill_3D_Line( CxPlus, CxMinus, CyMinus, Z, Filling );
                  Draw_Pixels := False;
                End;
            Part_Circle1X( X, T );
            If D[ 2 ] < 0
              then
                Begin
                  Part_Circle2X( Y, T, D );
                  Draw_Pixels := True;
                End
              else
                Part_Circle3X( T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Final_Type.Draw_Filled_3D_Ellipse';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Filling );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_3D_Ellipse := My_Result;
              Exit;
            End;
       { Draw the ellipse }
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       { Release fill structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Filled_3D_Ellipse := My_Result;
       { Release base structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIF}
              Draw_Filled_3D_Ellipse := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Final type - Draw filled 3-dimensional Rectangle.

    This function draws a filled rectangle in the image
    area. It returns zero if successful, otherwise an error
    code.

***********************************************************)

    Function Final_Type.Draw_Filled_3D_Rectangle( X1, Y1, Z, X2, Y2: LongInt; Var Filling: Fill_Type ): Integer_Type;
      Const
        Title = 'Final_Type.Draw_Filled_3D_Rectangle';
      Var
        My_Y,
        Swap_Holder: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Filling );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_3D_Rectangle := My_Result;
              Exit;
            End;
       { Draw the rectangle }
        If Y2 < Y1
          then
            Begin
              Swap_Holder := Y1;
              Y1 := Y2;
              Y2 := Swap_Holder;
            End;
       { 64 bit version of FreePascal has a compiler bug }
       {$IfDef FreePascal}
        My_Y := Y1;
        While My_Y <= Y2 do
          Begin
            Fill_3D_Line( X1, X2, My_Y, Z, Filling );
            Inc( My_Y );
          End;
       {$Else}
        For My_Y := Y1 to Y2 do
          Fill_3D_Line( X1, X2, My_Y, Z, Filling );
       {$EndIf}
       { Release fill structure }
        My_Result := Filling.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Filling.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Filled_3D_Rectangle := My_Result;
       { Release image structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Filled_3D_Rectangle := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Image stack type - Start.

    This method initializes the stack
    system type and gets it ready for
    use.

***************************************)

    Constructor Image_Stack_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Image_Stack_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start base object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variable }
        List := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Image stack type - Push.

    This function pushes an image on the
    image stack.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Image_Stack_Type.Push( Image: Pointer; Left, Top: LongInt; New_Image: Pointer ): Integer_Type;
      Const
        Title = 'Image_Stack_Type.Push';
      Var
        Base: ^Image_Type absolute Image;
        Insert: ^Image_Type absolute New_Image;
        Hold: Blitz_Exchange_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            Begin
             { Lock the structure }
              My_Result := Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Reserve error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImgDef8.' + Title + ': Reserve error', My_Result );
                   {$EndIf}
                    Push := My_Result;
                    Exit;
                  End;
             { Attempt to allocate memory }
              If BlockAvail < SizeOf( Blitz_Exchange_Record )
                then
                  Hold := Nil
                else
                  Begin
                    Memory_Lock;
                    New( Hold );
                    Memory_Unlock;
                  End;
             { Check allocation }
              If Hold <> Nil
                then
                  Begin
                   { Push on the stack }
                    Hold^.Next := List;
                    My_Result := Base^.Push_Image( Left, Top, Insert^, Hold^ );
                    Push := My_Result;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Base.Push_Image error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ImgDef8.' + Title + ': Base.Push_Image error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    List := Hold;
                  End
                else
                  Begin
                    My_Result := Out_Of_Memory;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Memory allocation error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImgDef8.' + Title + ': Memory allocation error', My_Result );
                   {$EndIf}
                    Push := My_Result;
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
                    Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                    Push := My_Result;
                  End;
            End
          else
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Invalid block error', My_Result );
             {$EndIf}
              Push := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Image stack type - Pop.

    This function removes the topmost
    image from the image stack and
    restore it to it's normal state.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Image_Stack_Type.Pop: Integer_Type;
      Const
        Title = 'Image_Stack_Type.Pop';
      Var
        Hold: Blitz_Exchange_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If List <> Nil
          then
            Begin
             { Lock the structure }
              My_Result := Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Reserve error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImgDef8.' + Title + ': Reserve error', My_Result );
                   {$EndIf}
                    Pop := My_Result;
                    Exit;
                  End;
             { Pop image off the stack }
              With List^ do
                If Valid_Image( New_Image_Pointer )
                  then
                    If Valid_Image( Image_Pointer )
                      then
                        My_Result := Image_Pointer^.Pop_Image( List^ )
                      else
                        My_Result := Invalid_Pointer
                  else
                    Begin
                      My_Result := Invalid_Pointer;
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Invalid block error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ImgDef8.' + Title + ': Invalid block error', My_Result );
                     {$EndIf}
                    End;
              Pop := My_Result;
              Hold := List;
              List := List^.Next;
             { Dispose of the memory }
              Memory_Lock;
              Dispose( Hold );
              Memory_Unlock;
             { Release the structure }
              My_Result := Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImgDef8.' + Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                    Pop := My_Result;
                  End;
            End
          else
            Begin
              My_Result := No_Items;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Empty stack error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgDef8.' + Title + ': Empty stack error', My_Result );
             {$EndIf}
              Pop := My_Result;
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
    TSetup( Trace_File, 'ImgDef8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgDef8 initialized' );
   {$EndIf}
  End.


