(*****************************************************************************

  Frames True Color
    Unit version 1.31

  This unit contains a variety of simple frames drawn on a Image.

  Purpose:
    This unit uses the features of the Images unit to create frames on Images.
    It is simply a easy to use frame drawing unit of no  significant purpose.

  How it works:
    Each frame is draw by several supporting routines.  The inner workings
    of each routine is different, but several can work together for one
    frame or several frames may use the same routine.

  Features:
    Quick efficient code to speed the drawing process.

  Versions
    1.00 - Original version derived from Frames.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Trace unit.
    1.30 - Updated code for Delphi and Windows64.
    1.31 - Updated code for tracing.

  Authors:
    Paul Renaud - 2020, 2016, 2003, 2002, 1997, 1993.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    Windows (32/64).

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

Unit FramesT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
     {$IfNDef SpeedPascal}
      ImgCoreT,
     {$EndIf}
      ImagesT;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Const
     { Define the number of loops, lines or sections used to draw the frame. }
      Vertical_Iterations: Word = 10;
      Horizontal_Iterations: Word = 10;

(***************************************

  Procedure:  Draw frame 1.

    This procedure draws a single curly
    frame with the ends extended
    outward. (/)(\)  Left defines the
    left side, top the top, right the
    right side and bottom the bottom of
    the frame.  X_Size defines the
    width of the frame and Y_Size
    defines it's height.

***************************************)

    Procedure Draw_Frame1( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 2.

    This procedure draws a single curly
    frame with the ends extended inward.
    (\)(/)  Left defines the left side,
    top the top, right the right side
    and bottom the bottom of the frame.
    X_Size defines the width of the
    frame and Y_Size defines it's
    height.

***************************************)

    Procedure Draw_Frame2( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 3.

    This procedure draws a double curly
    frame with the ends extended
    outward. (/)(\)(/)(\)  Left defines
    the left side, top the top, right
    the right side and bottom the bottom
    of the frame.  X_Size defines the
    width of the frame and Y_Size
    defines it's height.

***************************************)

    Procedure Draw_Frame3( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 4.

    This procedure draws a double curly
    frame with the ends extended inward.
    (\)(/)(\)(/)  Left defines the left
    side, top the top, right the right
    side and bottom the bottom of the
    frame.  X_Size defines the width of
    the frame and Y_Size defines it's
    height.

***************************************)

    Procedure Draw_Frame4( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 5.

    This procedure draws a frame of
    curls looping inwards.  Left defines
    the left side, top the top, right
    the right side and bottom the bottom
    of the frame.  X_Space determines
    the width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame5( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 6.

    This procedure draws a frame of
    curls looping outwards.  Left
    defines the left side, top the top,
    right the right side and bottom the
    bottom of the frame.  X_Space
    determines the width of the frame
    and Y_Space defines the height.

***************************************)

    Procedure Draw_Frame6( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 7.

    This procedure draws a simple frame
    with lines rounding the corners.
    Left defines the left side, top the
    top, right the right side and bottom
    the bottom of the frame.  X_Space
    determines the width of the frame
    and Y_Space defines the height.

***************************************)

    Procedure Draw_Frame7( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 8.

    This procedure draws a simple frame
    with a point of lines tipping the
    corners.  Left defines the left
    side, top the top, right the right
    side and bottom the bottom of the
    frame.  X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame8( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 9.

    This procedure draws a simple frame
    with a point of lines on the left
    and right sides.  Left defines the
    left side, top the top, right the
    right side and bottom the bottom of
    the frame.  X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame9( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 10.

    This procedure draws a simple frame
    with a point of lines on the top and
    bottom sides.  Left defines the left
    side, top the top, right the right
    side and bottom the bottom of the
    frame.  X_Space determines the width
    of the frame and Y_Space defines the
    height.

***************************************)

    Procedure Draw_Frame10( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 11.

    This procedure draws a simple frame
    with two points of lines on the top
    and bottom sides.  Left defines the
    left side, top the top, right the
    right side and bottom the bottom of
    the frame.  X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame11( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 12.

    This procedure draws a double frame
    with boxed corners.  Left defines
    the left side, top the top, right
    the right side and bottom the
    bottom of the frame.  X_Space
    determines the width of the frame
    and Y_Space defines the height.

***************************************)

    Procedure Draw_Frame12( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 13.

    This procedure draws a double frame
    with crisscross lines between the
    inner and outer sides.  Left defines
    the left side, top the top, right
    the right side and bottom the bottom
    of the frame.  X_Space determines
    the width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame13( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 14.

    This procedure draws a double frame
    with crisscross curves between the
    inner and outer sides.  Left defines
    the left side, top the top, right
    the right side and bottom the bottom
    of the frame. X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame14( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 15.

    This procedure draws a frame of
    overlapping arcs.  Left defines the
    left side, top the top, right the
    right side and bottom the bottom of
    the frame.  X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame15( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 16.

    This procedure draws a frame of
    inward arcs.  Left defines the left
    side, top the top, right the right
    side and bottom the bottom of the
    frame.  X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame16( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 17.

    This procedure draws a rounded box
    frame.  Left defines the left side,
    top the top, right the right side
    and bottom the bottom of the frame.
    X_Space determines the width of the
    frame and Y_Space defines the
    height.

***************************************)

    Procedure Draw_Frame17( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 18.

    This procedure draws an inward
    rounded box frame.  Left defines the
    left side, top the top, right the
    right side and bottom the bottom of
    the frame.  X_Space determines the
    width of the frame and Y_Space
    defines the height.

***************************************)

    Procedure Draw_Frame18( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 19.

    This procedure draws an downward
    scroll frame.  Left defines the left
    side, top the top, right the right
    side and bottom the bottom of the
    frame.  X_Space determines the width
    of the frame and Y_Space defines the
    height.

***************************************)

    Procedure Draw_Frame19( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

(***************************************

  Procedure:  Draw frame 20.

    This procedure draws an upward
    scroll frame.  Left defines the left
    side, top the top, right the right
    side and bottom the bottom of the
    frame.  X_Space determines the width
    of the frame and Y_Space defines the
    height.

***************************************)

    Procedure Draw_Frame20( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ImgBaseT;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Curly horizontal.

    This procedure draws two single
    horizontal curlies for a frame, top
    and bottom.  Left defines the left
    edge of the curl while Right defines
    the right edge.  Stretch defines the
    curl's side radius  Height defines
    the curl's entire height. and Length
    defines the entire length.  Mid_Y1
    defines the center for the top curl
    and Mid_Y2 the center for the
    bottom.

***************************************)

    Procedure Curly_Horizontal( Image: Pointer; Left, Right, Stretch, Mid_Y1, Mid_Y2, Height, Length: LongInt; Color: Color_Type );
      Var
        Start_R,
        Third_R,
        Forth_R,
        Fifth_V,
        Second_R,
        Center_L,
        Center_R: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Curly_Horizontal starting' );
       {$EndIf}
        Start_R := Height div 2;
        Center_L := Left + Stretch;
        Center_R := Abs( Right - Stretch );
        Second_R := Abs( ( Length div 2 ) - Stretch );
        Image_Draw_Disjoint_Ellipse( Image, Center_L, Mid_Y1, Center_R, Mid_Y1, Stretch, Start_R, Color );
        Image_Draw_Disjoint_Ellipse( Image, Center_L, Mid_Y2, Center_R, Mid_Y2, Stretch, Start_R, Color );
        Third_R := Start_R div 2;
        Stretch := Stretch div 2;
        Image_Draw_Disjoint_Ellipse( Image, Center_L, Mid_Y1, Center_R, Mid_Y1, Stretch, Third_R, Color );
        Image_Draw_Disjoint_Ellipse( Image, Center_L, Mid_Y2, Center_R, Mid_Y2, Stretch, Third_R, Color );
        Forth_R := ( Third_R * 3 ) div 2;
        Stretch := ( Stretch * 3 ) div 2;
        Fifth_V := Third_R div 2;
        Image_Draw_Elliptical_Arc( Image, Center_L, Mid_Y1 + Fifth_V, 270, 90, Stretch, Forth_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_R, Mid_Y1 - Fifth_V, 90, 270, Stretch, Forth_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_L, Mid_Y2 - Fifth_V, 270, 90, Stretch, Forth_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_R, Mid_Y2 + Fifth_V, 90, 270, Stretch, Forth_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_L, Mid_Y1, 0, 90, Second_R, Start_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_R, Mid_Y1, 180, 270, Second_R, Start_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_L, Mid_Y2, 270, 360, Second_R, Start_R, Color );
        Image_Draw_Elliptical_Arc( Image, Center_R, Mid_Y2, 90, 180, Second_R, Start_R, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Curly_Horizontal finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Curly vertical.

    This procedure draws two single
    vertical curlies for a frame, Left
    and Right.  Top defines the top edge
    of the curl while Bottom defines the
    bottom edge.  Stretch defines the
    curl's side radius  Height defines
    the curl's entire height. and Length
    defines the entire length.  Mid_X1
    defines the center for the left curl
    and Mid_X2 the center for the right.

***************************************)

    Procedure Curly_Vertical( Image: Pointer; Top, Bottom, Stretch, Mid_X1, Mid_X2, Height, Length: LongInt; Color: Color_Type );
      Var
        Third_R,
        Forth_R,
        Fifth_V,
        Start_R,
        Center_T,
        Center_B,
        Second_R: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Curly_Vertical starting' );
       {$EndIf}
        Start_R := Length div 2;
        Center_T := Top + Stretch;
        Center_B := Bottom - Stretch;
        Second_R := Abs( ( Height div 2 ) - Stretch );
        Image_Draw_Disjoint_Ellipse( Image, Mid_X1, Center_T, Mid_X1, Center_B, Start_R, Stretch, Color );
        Image_Draw_Disjoint_Ellipse( Image, Mid_X2, Center_T, Mid_X2, Center_B, Start_R, Stretch, Color );
        Third_R := Start_R div 2;
        Stretch := Stretch div 2;
        Image_Draw_Disjoint_Ellipse( Image, Mid_X1, Center_T, Mid_X1, Center_B, Third_R, Stretch, Color );
        Image_Draw_Disjoint_Ellipse( Image, Mid_X2, Center_T, Mid_X2, Center_B, Third_R, Stretch, Color );
        Forth_R := ( Third_R * 3 ) div 2;
        Stretch := ( Stretch * 3 ) div 2;
        Fifth_V := Third_R div 2;
        Image_Draw_Elliptical_Arc( Image, Mid_X1 - Fifth_V, Center_T, 180, 360, Forth_R, Stretch, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X1 + Fifth_V, Center_B, 0, 180, Forth_R, Stretch, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X2 + Fifth_V, Center_T, 180, 360, Forth_R, Stretch, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X2 - Fifth_V, Center_B, 0, 180, Forth_R, Stretch, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X1, Center_T, 270, 360, Start_R, Second_R, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X1, Center_B, 90, 180, Start_R, Second_R, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X2, Center_T, 180, 270, Start_R, Second_R, Color );
        Image_Draw_Elliptical_Arc( Image, Mid_X2, Center_B, 0, 90, Start_R, Second_R, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Curly_Vertical finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal curlys.

    This procedure draws the horizontal
    sides of a curly frame.  The sides
    are determined by a combination of
    the given variables.  Left & Top1,
    Right & Bottom1 and Left & Top2,
    Right & Bottom2.  Stretch determines
    the radius of the curlies.

***************************************)

    Procedure Horizontal_Curlys( Image: Pointer; Left, Top1, Right, Bottom1, Top2, Bottom2, Stretch: LongInt; Color: Color_Type );
      Var
        Mid_X,
        Mid_Y1,
        Mid_Y2,
        Height,
        Length: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Curlys starting' );
       {$EndIf}
        Mid_Y1 := ( Top1 + Bottom1 ) div 2;
        Mid_Y2 := ( Top2 + Bottom2 ) div 2;
        Mid_X := ( Right + Left ) div 2;
        Height := Bottom1 - Top1;
        Length := Right - Mid_X;
        Curly_Horizontal( Image, Left, Mid_X, Stretch, Mid_Y1, Mid_Y2, Height, Length, Color );
        Curly_Horizontal( Image, Mid_X, Right, Stretch, Mid_Y2, Mid_Y1, Height, Length, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Curlys finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal two curlys.

    This procedure draws the horizontal
    sides of a double curly frame.  The
    sides are determined by a
    combination of the given variables.
    Left & Top1, Right & Bottom1 and
    Left & Top2, Right & Bottom2.
    Stretch determines the radius of the
    curlies.

***************************************)

    Procedure Horizontal_2_Curlys( Image: Pointer; Left, Top1, Right, Bottom1, Top2, Bottom2, Stretch: LongInt; Color: Color_Type );
      Var
        Mid_X,
        Mid_Y1,
        Mid_Y2,
        Height,
        Middle,
        Length: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_2_Curlys starting' );
       {$EndIf}
        Mid_Y1 := ( Top1 + Bottom1 ) div 2;
        Mid_Y2 := ( Top2 + Bottom2 ) div 2;
        Mid_X := ( Right + Left ) div 2;
        Height := Bottom1 - Top1;
        Middle := ( Mid_X + Left ) div 2;
        Length := Mid_X - Middle;
        Curly_Horizontal( Image, Middle, Mid_X, Stretch, Mid_Y1, Mid_Y2, Height, Length, Color );
        Curly_Horizontal( Image, Left, Middle, Stretch, Mid_Y2, Mid_Y1, Height, Length, Color );
        Middle := ( Mid_X + Right ) div 2;
        Curly_Horizontal( Image, Mid_X, Middle, Stretch, Mid_Y2, Mid_Y1, Height, Length, Color );
        Curly_Horizontal( Image, Middle, Right, Stretch, Mid_Y1, Mid_Y2, Height, Length, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_2_Curlys finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical curlys.

    This procedure draws the vertical
    sides of a curly frame.  The sides
    are determined by a combination of
    the given variables.  Left1 & Top,
    Right1 & Bottom and Left2 & Top,
    Right2 & Bottom.  Stretch determines
    the radius of the curlies.

***************************************)

    Procedure Vertical_Curlys( Image: Pointer; Left1, Top, Right1, Bottom, Left2, Right2, Stretch: LongInt; Color: Color_Type );
      Var
        Mid_Y,
        Mid_X1,
        Mid_X2,
        Height,
        Length: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Curlys starting' );
       {$EndIf}
        Mid_Y := ( Top + Bottom ) div 2;
        Mid_X1 := ( Right1 + Left1 ) div 2;
        Mid_X2 := ( Right2 + Left2 ) div 2;
        Height := Bottom - Mid_Y;
        Length := Right1 - Left1;
        Curly_Vertical( Image, Top, Mid_Y, Stretch, Mid_X1, Mid_X2, Height, Length, Color );
        Curly_Vertical( Image, Mid_Y, Bottom, Stretch, Mid_X2, Mid_X1, Height, Length, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Curlys finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical two curlys.

    This procedure draws the vertical
    sides of a double curly frame.  The
    sides are determined by a
    combination of the given variables:
    Left1 & Top, Right1 & Bottom and
    Left2 & Top, Right2 & Bottom.
    Stretch determines the radius of the
    curlies.

***************************************)

    Procedure Vertical_2_Curlys( Image: Pointer; Left1, Top, Right1, Bottom, Left2, Right2, Stretch: LongInt; Color: Color_Type );
      Var
        Mid_Y,
        Mid_X1,
        Mid_X2,
        Middle,
        Height,
        Length: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_2_Curlys starting' );
       {$EndIf}
        Mid_Y := ( Top + Bottom ) div 2;
        Mid_X1 := ( Right1 + Left1 ) div 2;
        Mid_X2 := ( Right2 + Left2 ) div 2;
        Length := Right1 - Left1;
        Middle := ( Mid_Y + Top ) div 2;
        Height := Mid_Y - Middle;
        Curly_Vertical( Image, Top, Middle, Stretch, Mid_X1, Mid_X2, Height, Length, Color );
        Curly_Vertical( Image, Middle, Mid_Y, Stretch, Mid_X2, Mid_X1, Height, Length, Color );
        Middle := ( Mid_Y + Bottom ) div 2;
        Curly_Vertical( Image, Mid_Y, Middle, Stretch, Mid_X1, Mid_X2, Height, Length, Color );
        Curly_Vertical( Image, Middle, Bottom, Stretch, Mid_X2, Mid_X1, Height, Length, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_2_Curlys finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Line corners.

    This procedure draws lines around
    the corners of a box in a rounded
    fashion.  The box is defined by Left
    & Top, Right & Bottom.  X_Space and
    Y_Space define how far apart the
    lines will be.

***************************************)

    Procedure Line_Corners( Image: Pointer; Left, Top, Right, Bottom, X_Space, Y_Space: LongInt; Color: Color_Type );
      Var
        X1,
        X2,
        Y1,
        Y2,
        Size: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Corners starting' );
       {$EndIf}
        Size := ( ( Bottom - Top ) div 2 ) div X_Space;
        X1 := Left + ( Size * X_Space );
        X2 := Right - ( Size * X_Space );
        Y1 := Top;
        Y2 := Bottom;
        Repeat
          Image_Draw_Line( Image, X1, Top, Left, Y1, Color );
          Image_Draw_Line( Image, X2, Top, Right, Y1, Color );
          Image_Draw_Line( Image, X1, Bottom, Left, Y2, Color );
          Image_Draw_Line( Image, X2, Bottom, Right, Y2, Color );
          Dec( X1, X_Space );
          Inc( X2, X_Space );
          Inc( Y1, Y_Space );
          Dec( Y2, Y_Space );
        Until X1 <= Left;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Line_Corners finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Double line corners.

    This procedure draws lines around
    the corners of a box in a pointed
    fashion.  The box is defined by Left
    & Top, Right & Bottom.  X_Space and
    Y_Space define how far apart the
    lines will be.

***************************************)

    Procedure Double_Line_Corners( Image: Pointer; Left, Top, Right, Bottom, X_Space, Y_Space: LongInt; Color: Color_Type );
      Var
        X1,
        X2,
        Y1,
        Y2,
        Y3,
        Y4,
        Size,
        Top1,
        Left1,
        Right1,
        Bottom1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Double_Line_Corners starting' );
       {$EndIf}
        Size := ( ( Bottom - Top ) div 2 ) div X_Space;
        X1 := Left + ( Size * X_Space );
        X2 := Right - ( Size * X_Space );
        Y1 := Top;
        Y2 := Bottom;
        Y3 := Top;
        Y4 := Bottom;
        Top1 := Top + ( Size * Y_Space );
        Bottom1 := Bottom - ( Size * Y_Space );
        Left1 := Left;
        Right1 := Right;
        Repeat
          Image_Draw_Line( Image, X1, Top, Left1, Y3, Color );
          Image_Draw_Line( Image, Left1, Y3, Left, Top1, Color );
          Image_Draw_Line( Image, X2, Top, Right1, Y3, Color );
          Image_Draw_Line( Image, Right1, Y3, Right, Top1, Color );
          Image_Draw_Line( Image, X1, Bottom, Left1, Y4, Color );
          Image_Draw_Line( Image, Left1, Y4, Left, Bottom1, Color );
          Image_Draw_Line( Image, X2, Bottom, Right1, Y4, Color );
          Image_Draw_Line( Image, Right1, Y4, Right, Bottom1, Color );
          Dec( X1, X_Space );
          Inc( X2, X_Space );
          Inc( Y1, Y_Space );
          Dec( Y2, Y_Space );
          Inc( Y3, Y_Space div 2 );
          Dec( Y4, Y_Space div 2 );
          Inc( Left1, X_Space div 2 );
          Dec( Right1, X_Space div 2 );
          Dec( Top1, Y_Space );
          Inc( Bottom1, Y_Space );
        Until X1 <= Left;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Double_Line_Corners finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical line center.

    This procedure draws a point in the
    center of the vertical lines of a
    frame.  Left & Middle defines the
    left point and Right & Middle
    defines the right point.  X_Space
    defines how far apart the lines are
    on the X-axis and Y_Space defines
    the vertical spacing.

***************************************)

    Procedure Vertical_Line_Center( Image: Pointer; Left, Middle, Right, X_Space, Y_Space: LongInt; Color: Color_Type );
      Var
        X1,
        X2,
        Y1,
        Y2: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Line_Center starting' );
       {$EndIf}
        X1 := Left + ( 5 * X_Space );
        X2 := Right - ( 5 * X_Space );
        Y1 := Middle;
        Y2 := Middle;
        Repeat
          Image_Draw_Line( Image, X1, Middle, Left, Y1, Color );
          Image_Draw_Line( Image, X1, Middle, Left, Y2, Color );
          Image_Draw_Line( Image, X2, Middle, Right, Y1, Color );
          Image_Draw_Line( Image, X2, Middle, Right, Y2, Color );
          Dec( Y1, Y_Space );
          Inc( Y2, Y_Space );
          Dec( X1, X_Space );
          Inc( X2, X_Space );
        Until X1 <= Left;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Line_Center finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal line center.

    This procedure draws a point in the
    center of the horizontal lines of a
    frame.  Middle & Top defines the
    upper point and Middle & Bottom
    defines the lower point.  X_Space
    defines the horizontal spaceing and
    Y_Space defines how far apart the
    lines are on the Y-axis.

***************************************)

    Procedure Horizontal_Line_Center( Image: Pointer; Top, Middle, Bottom, X_Space, Y_Space: LongInt; Color: Color_Type );
      Var
        X1,
        X2,
        Y1,
        Y2: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Line_Center starting' );
       {$EndIf}
        X1 := Middle;
        X2 := Middle;
        Y1 := Top + ( 5 * Y_Space );
        Y2 := Bottom - ( 5 * Y_Space );
        Repeat
          Image_Draw_Line( Image, Middle, Y1, X1, Top, Color );
          Image_Draw_Line( Image, Middle, Y1, X2, Top, Color );
          Image_Draw_Line( Image, Middle, Y2, X1, Bottom, Color );
          Image_Draw_Line( Image, Middle, Y2, X2, Bottom, Color );
          Dec( Y1, Y_Space );
          Inc( Y2, Y_Space );
          Dec( X1, X_Space );
          Inc( X2, X_Space );
        Until Y1 <= Top;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Line_Center finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal star.

    This procedure draws a horizontal
    star in the given box defined by
    Left & Top, Right & Bottom.  X_Lines
    determines the amount of lines used
    to make up the star.

***************************************)

    Procedure Horizontal_Star( Image: Pointer; Left, Top, Right, Bottom, X_Lines: LongInt; Color: Color_Type );
      Var
        X1,
        X2,
        Space: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Star starting' );
       {$EndIf}
        Space := ( Right - Left ) div X_Lines;
        X1 := Left;
        X2 := Right;
        Repeat
          Image_Draw_Line( Image, X1, Top, X2, Bottom, Color );
          Dec( X2, Space );
          Inc( X1, Space );
        Until X1 > Right;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Star finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal star boxes.

    This procedure draws a series of
    stars across the top and bottom
    sides of the frame.  The boxes are
    defined by Left & Top1, Right &
    Bottom1 and Left & Top2, Right &
    Bottom2.  The number of stars is
    defined by Spaces minus one.

***************************************)

    Procedure Horizontal_Star_Boxes( Image: Pointer; Left, Top1, Right, Bottom1, Top2, Bottom2, Spaces: LongInt; Color: Color_Type );
      Const
        Title = 'Horizontal_Star_Boxes';
      Var
        X,
        Space: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Spaces < 4
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        Space := Succ( ( Right - Left ) div Spaces );
        X := Left;
        Repeat
          Horizontal_Star( Image, X, Top1, X + ( Space * 4 ), Bottom1, 5, Color );
          Horizontal_Star( Image, X, Top2, X + ( Space * 4 ), Bottom2, 5, Color );
          Inc( X, Space );
        Until X >= ( Right - ( Space * 3 ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical star.

    This procedure draws a vertical star
    in the given box defined by Left &
    Top, Right & Bottom.  Y_Lines
    determines the amount of lines used
    to make up the star.

***************************************)

    Procedure Vertical_Star( Image: Pointer; Left, Top, Right, Bottom, Y_Lines: LongInt; Color: Color_Type );
      Var
        Y1,
        Y2,
        Space: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Star starting' );
       {$EndIf}
        Space := ( Bottom - Top ) div Y_Lines;
        Y1 := Top;
        Y2 := Bottom;
        Repeat
          Image_Draw_Line( Image, Left, Y1, Right, Y2, Color );
          Inc( Y1, Space );
          Dec( Y2, Space );
        Until Y1 > Bottom;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Star finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical star boxes.

    This procedure draws a series of
    stars down the sides defined by
    Left1 & Top, Right1 & Bottom and
    Left2 & Top, Right2 & Bottom.  The
    number of stars is defined by Spaces
    minus one.

***************************************)

    Procedure Vertical_Star_Boxes( Image: Pointer; Left1, Top, Right1, Bottom, Left2, Right2, Spaces: LongInt; Color: Color_Type );
      Const
        Title = 'Vertical_Star_Boxes';
      Var
        Y,
        Space: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Spaces < 4
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        Space := ( Bottom - Top ) div Spaces;
        Y := Top;
        Repeat
          Vertical_Star( Image, Left1, Y, Right1, Y + ( Space * 4 ), 5, Color );
          Vertical_Star( Image, Left2, Y, Right2, Y + ( Space * 4 ), 5, Color );
          Inc( Y, Space );
        Until Y >= ( Bottom - ( Space * 3 ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal arcs boxes.

    This procedure draws a series of
    arcs in two horizontal boxes define
    by Left & Top1, Right & Bottom1 and
    Left & Top2, Right & Bottom2.  The
    amount of arcs is determined from
    Spaces.

***************************************)

    Procedure Horizontal_Arcs_Boxes( Image: Pointer; Left, Top1, Right, Bottom1, Top2, Bottom2, Spaces: LongInt; Color: Color_Type );
      Const
        Title = 'Horizontal_Arcs_Boxes';
      Var
        X,
        Count,
        Space,
        X_Radius,
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Spaces < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        Y_Radius := Bottom1 - Top1;
        Space := Succ( ( Right - Left ) div Spaces );
        X_Radius := Space * 2;
        X := Left + X_Radius;
        For Count := 0 to ( Spaces - 4 ) do
          Begin
            Image_Draw_Disjoint_Ellipse( Image, X, Bottom1, X, Top1, X_Radius, Y_Radius, Color );
            Image_Draw_Disjoint_Ellipse( Image, X, Bottom2, X, Top2, X_Radius, Y_Radius, Color );
            Inc( X, Space );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical arcs boxes.

    This procedure draws a series of
    arcs in two vertical boxes define by
    Left1 & Top, Right1 & Bottom and
    Left2 & Top, Right2 & Bottom.  The
    amount of arcs is determined from
    Spaces.

***************************************)

    Procedure Vertical_Arcs_Boxes( Image: Pointer; Left1, Top, Right1, Bottom, Left2, Right2, Spaces: LongInt; Color: Color_Type );
      Const
        Title = 'Vertical_Arcs_Boxes';
      Var
        Y,
        Count,
        Space,
        X_Radius,
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Spaces < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        X_Radius := Right1 - Left1;
        Space := Succ( ( Bottom - Top ) div Spaces );
        Y_Radius := Space * 2;
        Y := Top + Y_Radius;
        For Count := 0 to ( Spaces - 4 ) do
          Begin
            Image_Draw_Disjoint_Ellipse( Image, Right1, Y, Left1, Y, X_Radius, Y_Radius, Color );
            Image_Draw_Disjoint_Ellipse( Image, Right2, Y, Left2, Y, X_Radius, Y_Radius, Color );
            Inc( Y, Space );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical arcs.

    This procedure draws a series of
    arcs to define the vertical sides of
    the frame.  The arcs are draw in the
    boxes defined by Left1 & Top,
    Right1 & Bottom and Left2 & Top,
    Right2 & Bottom.  The number of arcs
    is determined from Spaces.

***************************************)

    Procedure Vertical_Arcs( Image: Pointer; Left1, Top, Right1, Bottom, Left2, Right2, Spaces: LongInt; Color: Color_Type );
      Var
        Y,
        Count,
        Space,
        X_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Arcs starting' );
       {$EndIf}
        If Spaces < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Vertical_Arcs exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        X_Radius := Right1 - Left1;
        Space := Succ( ( Bottom - Top ) div Spaces );
        Y := Top + Space;
        For Count := 0 to ( Spaces - 2 ) do
          Begin
            Image_Draw_Disjoint_Ellipse( Image, Right2, Y, Left1, Y, X_Radius, Space, Color );
            Inc( Y, Space );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vertical_Arcs finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal arcs.

    This procedure draws a series of
    arcs to define the horizontal sides
    of the frame.  The arcs are draw in
    the boxes defined by Left & Top1,
    Right & Bottom1 and Left & Top2,
    Right & Bottom2.  The number of arcs
    is determined from Space.

***************************************)

    Procedure Horizontal_Arcs( Image: Pointer; Left, Top1, Right, Bottom1, Top2, Bottom2, Spaces: LongInt; Color: Color_Type );
      Var
        X,
        Count,
        Space,
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Arcs starting' );
       {$EndIf}
        If Spaces < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Horizontal_Arcs exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        Y_Radius := Bottom1 - Top1;
        Space := Succ( ( Right - Left ) div Spaces );
        X := Left + Space;
        For Count := 0 to ( Spaces - 2 ) do
          Begin
            Image_Draw_Disjoint_Ellipse( Image, X, Bottom2, X, Top1, Space, Y_Radius, Color );
            Inc( X, Space );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Horizontal_Arcs finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Horizontal loop boxes.

    This procedure draws looped lines
    horizontally across the boxes
    defined by Left & Top1, Right &
    Bottom1 and Left & Top2, Right &
    Bottom2.  Spaces define the amount
    of loops in the drawing.

***************************************)

    Procedure Horizontal_Loop_Boxes( Image: Pointer; Left, Top1, Right, Bottom1, Top2, Bottom2, Spaces: LongInt; Color: Color_Type );
      Const
        Title = 'Horizontal_Loop_Boxes';
      Var
        X,
        Y1,
        Y2,
        Count,
        Hold_X,
        X_Space,
        Y_Space,
        Big_X_Radius,
        Big_Y_Radius,
        Small_X_Radius,
        Small_Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Spaces < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        X_Space := Succ( ( Right - Left ) div Spaces );
        Y_Space := Bottom1 - Top1;
        X := Left;
        Small_Y_Radius := Y_Space div 3;
        Y1 := Bottom1 - Small_Y_Radius;
        Y2 := Top2 + Small_Y_Radius;
        Small_X_Radius := X_Space div 6;
        Big_X_Radius := ( X_Space div 2 ) + Small_X_Radius;
        Big_Y_Radius := Y_Space - Small_Y_Radius;
        Image_Draw_Disjoint_Ellipse( Image, Right, Y1, Left, Y2, Big_X_Radius, Big_Y_Radius, Color );
        For Count := 0 to Pred( Pred( Spaces ) ) do
          Begin
            Hold_X := X + ( X_Space div 2 );
            Image_Draw_Disjoint_Ellipse( Image, Hold_X, Y2, Hold_X, Y1, Small_X_Radius, Small_Y_Radius, Color );
            Inc( X, X_Space );
            Image_Draw_Disjoint_Ellipse( Image, X, Y1, X, Y2, Big_X_Radius, Big_Y_Radius, Color );
          End;
        Hold_X := X + ( X_Space div 2 );
        Image_Draw_Disjoint_Ellipse( Image, Hold_X, Y2, Hold_X, Y1, Small_X_Radius, Small_Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Vertical loop boxes.

    This procedure draws looped lines
    vertically down the boxes defined by
    Left1 & Top, Right1 & Bottom and
    Left2 & Top, Right2 & Bottom.
    Spaces define the amount of loops in
    the drawing.

***************************************)

    Procedure Vertical_Loop_Boxes( Image: Pointer; Left1, Top, Right1, Bottom, Left2, Right2, Spaces: LongInt; Color: Color_Type );
      Const
        Title = 'Vertical_Loop_Boxes';
      Var
        Y,
        X1,
        X2,
        Count,
        Hold_Y,
        X_Space,
        Y_Space,
        Big_X_Radius,
        Big_Y_Radius,
        Small_X_Radius,
        Small_Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Spaces < 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, range check error' );
             {$EndIf}
              Exit;
            End;
        Y_Space := Succ( ( Bottom - Top ) div Spaces );
        X_Space := Right1 - Left1;
        Y := Top;
        Small_X_Radius := X_Space div 3;
        X1 := Left2 + Small_X_Radius;
        X2 := Right1 - Small_X_Radius;
        Small_Y_Radius := Y_Space div 6;
        Big_Y_Radius := ( Y_Space div 2 ) + Small_Y_Radius;
        Big_X_Radius := X_Space - Small_X_Radius;
        Image_Draw_Disjoint_Ellipse( Image, X2, Bottom, X1, Top, Big_X_Radius, Big_Y_Radius, Color );
        For Count := 0 to Pred( Pred( Spaces ) ) do
          Begin
            Hold_Y := Y + ( Y_Space div 2 );
            Image_Draw_Disjoint_Ellipse( Image, X1, Hold_Y, X2, Hold_Y, Small_X_Radius, Small_Y_Radius, Color );
            Inc( Y, Y_Space );
            Image_Draw_Disjoint_Ellipse( Image, X2, Y, X1, Y, Big_X_Radius, Big_Y_Radius, Color );
          End;
        Hold_Y := Y + ( Y_Space div 2 );
        Image_Draw_Disjoint_Ellipse( Image, X1, Hold_Y, X2, Hold_Y, Small_X_Radius, Small_Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Frame box.

    This procedure draws a frame
    consisting of three boxes.  Left &
    Top, Right & Bottom defines the out-
    ward box while the two inward boxes
    are spaced apart by X_Space and
    Y_Space.

***************************************)

    Procedure Frame_Box( Image: Pointer; Left, Top, Right, Bottom, X_Space, Y_Space: LongInt; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Frame_Box starting' );
       {$EndIf}
        Image_Draw_Rectangle( Image, Left, Top + Y_Space, Right, Bottom - Y_Space, Color );
        Image_Draw_Rectangle( Image, Left + X_Space, Top, Right - X_Space, Bottom, Color );
        Image_Draw_Rectangle( Image, Left, Top, Right, Bottom, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Frame_Box finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Scroll corners up.

    This procedure draws a scroll corner
    on the screen with the ends up.

***************************************)

    Procedure Scroll_Corners_Up( Image: Pointer; Left, Top, Right, Bottom, X_Space, Y_Space: LongInt; Color: Color_Type );
      Var
        X,
        Y,
        X2,
        Y2,
        Left1,
        Right1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Scroll_Corners_Up starting' );
       {$EndIf}
        Y := Y_Space div 4;
        Y2 := Y_Space div 2;
        X := X_Space div 4;
        X2 := X_Space div 2;
        Left1 := Left + X + X2;
        Right1 := Right - X - X2;
        Image_Draw_Disjoint_Ellipse( Image, Right1, Top + Y, Left1, Top + Y, X, Y, Color );
        Image_Draw_Disjoint_Ellipse( Image, Left1, Top + Y + Y2, Right1, Top + Y + Y2, X, Y, Color );
        Image_Draw_Elliptical_Arc( Image, Left1, Bottom - Y2, 180, 270, X, Y, Color );
        Image_Draw_Elliptical_Arc( Image, Right1, Bottom - Y2, 270, 360, X, Y, Color );
        Image_Draw_Line( Image, Left, Top, Left1, Top, Color );
        Image_Draw_Line( Image, Right, Top, Right1, Top, Color );
        Image_Draw_Line( Image, Left + X2, Top + Y + Y2, Left + X2, Bottom - Y2, Color );
        Image_Draw_Line( Image, Right - X2, Top + Y + Y2, Right - X2, Bottom - Y2, Color );
        Image_Draw_Line( Image, Left, Bottom - Y_Space, Left + X2, Bottom - Y_Space, Color );
        Image_Draw_Line( Image, Right, Bottom - Y_Space, Right - X2, Bottom - Y_Space, Color );
        Image_Draw_Line( Image, Left1, Top + Y_Space, Right1, Top + Y_Space, Color );
        Image_Draw_Line( Image, Left1, Bottom - Y, Right1, Bottom - Y, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Scroll_Corners_Up finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Scroll corners down.

    This procedure draws a scroll corner
    on the screen with the ends down.

***************************************)

    Procedure Scroll_Corners_Down( Image: Pointer; Left, Top, Right, Bottom, X_Space, Y_Space: LongInt; Color: Color_Type );
      Var
        X,
        Y,
        X2,
        Y2,
        Left1,
        Right1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Scroll_Corners_Down starting' );
       {$EndIf}
        Y := Y_Space div 4;
        Y2 := Y_Space div 2;
        X := X_Space div 4;
        X2 := X_Space div 2;
        Left1 := Left + X + X2;
        Right1 := Right - X - X2;
        Image_Draw_Disjoint_Ellipse( Image, Right1, Bottom - Y, Left1, Bottom - Y, X, Y, Color );
        Image_Draw_Disjoint_Ellipse( Image, Left1, Bottom - Y - Y2, Right1, Bottom - Y - Y2, X, Y, Color );
        Image_Draw_Elliptical_Arc( Image, Left1, Top + Y2, 90, 180, X, Y, Color );
        Image_Draw_Elliptical_Arc( Image, Right1, Top + Y2, 0, 90, X, Y, Color );
        Image_Draw_Line( Image, Left, Bottom, Left1, Bottom, Color );
        Image_Draw_Line( Image, Right, Bottom, Right1, Bottom, Color );
        Image_Draw_Line( Image, Left + X2, Bottom - Y - Y2, Left + X2, Top + Y2, Color );
        Image_Draw_Line( Image, Right - X2, Bottom - Y - Y2, Right - X2, Top + Y2, Color );
        Image_Draw_Line( Image, Left, Top + Y_Space, Left + X2, Top + Y_Space, Color );
        Image_Draw_Line( Image, Right, Top + Y_Space, Right - X2, Top + Y_Space, Color );
        Image_Draw_Line( Image, Left1, Bottom - Y_Space, Right1, Bottom - Y_Space, Color );
        Image_Draw_Line( Image, Left1, Top + Y, Right1, Top + Y, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Scroll_Corners_Down finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 1.

    As previously defined.

***************************************)

    Procedure Draw_Frame1( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );
      Var
        Half_X,
        Half_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame1 starting' );
       {$EndIf}
        Top := Top + Y_Size;
        Left := Left + X_Size;
        Right := Right - X_Size;
        Bottom := Bottom - Y_Size;
        Half_X := X_Size div 3;
        Half_Y := Y_Size div 3;
        Horizontal_Curlys( Image, Left - Half_X, Bottom, Right + Half_X, Bottom + Y_Size, Top - Y_Size, Top, X_Size, Color );
        Vertical_Curlys( Image, Left - X_Size, Top - Half_Y, Left, Bottom + Half_Y, Right, Right + X_Size, Y_Size, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame1 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 2.

    As previously defined.

***************************************)

    Procedure Draw_Frame2( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );
      Var
        Half_X,
        Half_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame2 starting' );
       {$EndIf}
        Top := Top + Y_Size;
        Left := Left + X_Size;
        Right := Right - X_Size;
        Bottom := Bottom - Y_Size;
        Half_X := X_Size div 3;
        Half_Y := Y_Size div 3;
        Horizontal_Curlys( Image, Left - Half_X, Top - Y_Size, Right + Half_X, Top, Bottom, Bottom + Y_Size, X_Size, Color );
        Vertical_Curlys( Image, Right, Top - Half_Y, Right + X_Size, Bottom + Half_Y, Left - X_Size, Left, Y_Size, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame2 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 3.

    As previously defined.

***************************************)

    Procedure Draw_Frame3( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );
      Var
        Half_X,
        Half_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame3 starting' );
       {$EndIf}
        Top := Top + Y_Size;
        Left := Left + X_Size;
        Right := Right - X_Size;
        Bottom := Bottom - Y_Size;
        Half_X := X_Size div 3;
        Half_Y := Y_Size div 3;
        Horizontal_2_Curlys( Image, Left - Half_X, Top - Y_Size, Right + Half_X, Top, Bottom, Bottom + Y_Size, X_Size, Color );
        Vertical_2_Curlys( Image, Left - X_Size, Top - Half_Y, Left, Bottom + Half_Y, Right, Right + X_Size, Y_Size, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 4.

    As previously defined.

***************************************)

    Procedure Draw_Frame4( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Size, Y_Size: Byte; Color: Color_Type );
      Var
        Half_X,
        Half_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame4 starting' );
       {$EndIf}
        Top := Top + Y_Size;
        Left := Left + X_Size;
        Right := Right - X_Size;
        Bottom := Bottom - Y_Size;
        Half_X := X_Size div 3;
        Half_Y := Y_Size div 3;
        Horizontal_2_Curlys( Image, Left - Half_X, Bottom, Right + Half_X, Bottom + Y_Size, Top - Y_Size, Top, X_Size, Color );
        Vertical_2_Curlys( Image, Right, Top - Half_Y, Right + X_Size, Bottom + Half_Y, Left - X_Size, Left, Y_Size, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 5.

    As previously defined.

***************************************)

    Procedure Draw_Frame5( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame5 starting' );
       {$EndIf}
        Vertical_Loop_Boxes( Image, Left, Top, Left + X_Space, Bottom, Right - X_Space, Right, Vertical_Iterations, Color );
        Horizontal_Loop_Boxes( Image, Left, Top, Right, Top + Y_Space, Bottom - Y_Space, Bottom, Horizontal_Iterations, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame5 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 6.

    As previously defined.

***************************************)

    Procedure Draw_Frame6( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Var
        Top1,
        Left1,
        Right1,
        Bottom1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame6 starting' );
       {$EndIf}
        Top1 := Top + Y_Space;
        Left1 := Left + X_Space;
        Right1 := Right - X_Space;
        Bottom1 := Bottom - Y_Space;
        Vertical_Loop_Boxes( Image, Right1, Top1, Right, Bottom1, Left, Left1, Vertical_Iterations, Color );
        Horizontal_Loop_Boxes( Image, Left1, Bottom1, Right1, Bottom, Top, Top1, Horizontal_Iterations, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame6 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 7.

    As previously defined.

***************************************)

    Procedure Draw_Frame7( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame7 starting' );
       {$EndIf}
        Image_Draw_Rectangle( Image, Left, Top, Right, Bottom, Color );
        Line_Corners( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame7 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 8.

    As previously defined.

***************************************)

    Procedure Draw_Frame8( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame8 starting' );
       {$EndIf}
        Image_Draw_Rectangle( Image, Left, Top, Right, Bottom, Color );
        Double_Line_Corners( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame8 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 9.

    As previously defined.

***************************************)

    Procedure Draw_Frame9( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame9 starting' );
       {$EndIf}
        Image_Draw_Rectangle( Image, Left, Top, Right, Bottom, Color );
        Vertical_Line_Center( Image, Left, ( Bottom + Top ) div 2, Right, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame9 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 10.

    As previously defined.

***************************************)

    Procedure Draw_Frame10( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame10 starting' );
       {$EndIf}
        Image_Draw_Rectangle( Image, Left, Top, Right, Bottom, Color );
        Horizontal_Line_Center( Image, Top, ( Right + Left ) div 2, Bottom, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame10 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 11.

    As previously defined.

***************************************)

    Procedure Draw_Frame11( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Var
        Middle: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame11 starting' );
       {$EndIf}
        Image_Draw_Rectangle( Image, Left, Top, Right, Bottom, Color );
        Middle := ( Right - Left ) div 2;
        Horizontal_Line_Center( Image, Top, ( Right + Middle ) div 2, Bottom, X_Space, Y_Space, Color );
        Horizontal_Line_Center( Image, Top, ( Middle + Left ) div 2, Bottom, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame11 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 12.

    As previously defined.

***************************************)

    Procedure Draw_Frame12( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame12 starting' );
       {$EndIf}
        Frame_Box( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame12 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 13.

    As previously defined.

***************************************)

    Procedure Draw_Frame13( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Var
        Top1,
        Left1,
        Right1,
        Bottom1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame13 starting' );
       {$EndIf}
        Top1 := Top + Y_Space;
        Left1 := Left + X_Space;
        Right1 := Right - X_Space;
        Bottom1 := Bottom - Y_Space;
        Frame_Box( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
        Vertical_Star_Boxes( Image, Left, Top1, Left1, Bottom1, Right1, Right, Vertical_Iterations, Color );
        Horizontal_Star_Boxes( Image, Left1, Top, Right1, Top1, Bottom1, Bottom, Horizontal_Iterations, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame13 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 14.

    As previously defined.

***************************************)

    Procedure Draw_Frame14( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Var
        Top1,
        Left1,
        Right1,
        Bottom1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame14 starting' );
       {$EndIf}
        Top1 := Top + Y_Space;
        Left1 := Left + X_Space;
        Right1 := Right - X_Space;
        Bottom1 := Bottom - Y_Space;
        Frame_Box( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
        Vertical_Arcs_Boxes( Image, Left, Top1, Left1, Bottom1, Right1, Right, Vertical_Iterations, Color );
        Horizontal_Arcs_Boxes( Image, Left1, Top, Right1, Top1, Bottom1, Bottom, Horizontal_Iterations, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame14 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 15.

    As previously defined.

***************************************)

    Procedure Draw_Frame15( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Var
        Top1,
        Left1,
        Right1,
        Bottom1: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame15 starting' );
       {$EndIf}
        Top1 := Top + Y_Space;
        Left1 := Left + X_Space;
        Right1 := Right - X_Space;
        Bottom1 := Bottom - Y_Space;
        Vertical_Arcs( Image, Left, Top, Left1, Bottom, Right1, Right, Vertical_Iterations, Color );
        Horizontal_Arcs( Image, Left, Top, Right, Top1, Bottom1, Bottom, Horizontal_Iterations, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame15 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 16.

    As previously defined.

***************************************)

    Procedure Draw_Frame16( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Var
        X_Radius,
        Y_Radius,
        X_Center,
        Y_Center: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame16 starting' );
       {$EndIf}
        X_Center := ( Left + Right ) div 2;
        Y_Center := ( Top + Bottom ) div 2;
        X_Radius := ( Right - Left ) div 2;
        Y_Radius := ( Bottom - Top ) div 2;
        Image_Draw_Disjoint_Ellipse( Image, Right, Y_Center, Left, Y_Center, X_Space, Y_Radius, Color );
        Image_Draw_Disjoint_Ellipse( Image, X_Center, Bottom, X_Center, Top, X_Radius, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame16 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 17.

    As previously defined.

***************************************)

    Procedure Draw_Frame17( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame17 starting' );
       {$EndIf}
        Image_Draw_Ellipse_Box( Image, Left + X_Space, Top + Y_Space, Right - X_Space, Bottom - Y_Space, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame17 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 18.

    As previously defined.

***************************************)

    Procedure Draw_Frame18( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame18 starting' );
       {$EndIf}
        Image_Draw_Line( Image, Left + X_Space, Top, Right - X_Space, Top, Color );
        Image_Draw_Line( Image, Left + X_Space, Bottom, Right - X_Space, Bottom, Color );
        Image_Draw_Line( Image, Left, Top + Y_Space, Left, Bottom - Y_Space, Color );
        Image_Draw_Line( Image, Right, Top + Y_Space, Right, Bottom - Y_Space, Color );
        Image_Draw_Disjoint_Ellipse( Image, Right, Bottom, Left, Top, X_Space, Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame18 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 19.

    As previously defined.

***************************************)

    Procedure Draw_Frame19( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame19 starting' );
       {$EndIf}
        Scroll_Corners_Up( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
        Image_Draw_Line( Image, Left, Top, Left, Bottom - Y_Space, Color );
        Image_Draw_Line( Image, Right, Top, Right, Bottom - Y_Space, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame19 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw frame 20.

    As previously defined.

***************************************)

    Procedure Draw_Frame20( Image: Pointer; Left, Top, Right, Bottom: Integer; X_Space, Y_Space: Byte; Color: Color_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame20 starting' );
       {$EndIf}
        Scroll_Corners_Down( Image, Left, Top, Right, Bottom, X_Space, Y_Space, Color );
        Image_Draw_Line( Image, Left, Top + Y_Space, Left, Bottom, Color );
        Image_Draw_Line( Image, Right, Top + Y_Space, Right, Bottom, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Frame20 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Start trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'FramesT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'FramesT initialized' );
   {$EndIf}
  End.



