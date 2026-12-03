(*****************************************************************************

  Images TrueColor
    Unit version 2.65

  This unit is designed to allow creating and working with graphic screen
    sprites using direct hardware manipilation of large regions of the
    screen in a multi-tasking environment.  Used for Images, animation and
    other uses.  It features a fast but extensive library of routines
    optimized for drawing on the virtual screens.

  How it works:
    This unit is currently designed to work in many high resolution graphics
      mode.
    This unit holds the graphic image management routines that are used by
      the other units to hold data placed on the screen.
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired purpose.

  Features:
    Screen images are always stored as arrays of image pixels the same size
      regardless of the video mode.  Although this takes up more space and
      decreases memory efficiency with lower resolution displays the
      advantage is better data manipulation and extensive support for
      many different colors at the same time.
    All possible colors are supported in the images, using an alpha channel
      to define transparency
    Extensive use of assembly code for maximum speed.
    Works directly with graphic screen hardware for maximum speed.
    Use of Semaphores and various multi-tasking support is included for use
      in concurrent programming situations.

  Limitations:
    As normal pascal is somewhat limited, a great deal of this unit is
      written in assembly.
    For some unknown reasons, the filling routines don't operate completely
      reliably.  Sometimes they streak depending on the compiler.
    For some strange reason, I found that certain code breaks in one compiler
      while working perfectly in another one.  This is reflected in certain
      areas of my code.

  Warning!
    Debugging and altering of this assembly code should only be attempted by
      experienced assembler programmers.

  Versions
    1.00 - dereived from the Images unit.
    1.10 - Updated code to work with updated ScreenBuffer unit.  Included
           support for altering update mode.
    2.00 - Updated code to support graphic-mode options.
    2.10 - Updated code to support Free Pascal compiler.
    2.20 - Updated code to use new Semaphore routines and other enhancements.
    2.30 - Updated code to use Image threads if more than one CPU available.
    2.40 - Updated code for Delphi and Windows64.
    2.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.50 - Added routine to name program windows.
    2.60 - Added new routines.
    2.61 - Updated code to reflect updated ImgBaseT.
    2.62 - Updated code to include higher resolutions.
    2.63 - Updated code for tracing.
    2.64 - Minor alteration for faster performance.
    2.65 - More tweaks for faster performance.
    2.66 - Minor change to handle updated mouse query.

  Authors:
    Paul Renaud - 2015-2024, 1996-2003, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    Windows (32/64)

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

Unit ImagesT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgBaseT,
      ImgCoreT,
      MiscBase,
      PixelsT,
      WrkCoreT;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

(***************************************

  Filler type

    This type is defined for the
    routines that depend on it.  Use the
    appropiate system routines to set it
    up and use it.

***************************************)

    Type
      Filler_Type = Object( Fill_Type )
                      Old_Error_Code: LongInt;
                      Function Get_Error_Code: LongInt;
                    End;

     { Defines the structure holding colors }
      Color_Type = LongInt;

    Const
     { These define some available colors to be used in the system. }
      Red: Color_Type = $FFAA0000;
      Grey: Color_Type = $FF808080;
      Gray: Color_Type = $FF808080;
      Cyan: Color_Type = $FF00AAAA;
      Blue: Color_Type = $FF0000AA;
      Clear: Color_Type = 0;
      White: Color_Type = $FFFFFFFF;
      Black: Color_Type = $FF000000;
      Green: Color_Type = $FF00AA00;
      Brown: Color_Type = $FFAA5500;
      Violet: Color_Type = $FFEE82EE;
      Yellow: Color_Type = $FFFFFF55;
      Orange: Color_Type = $FFAA5500;
      Magenta: Color_Type = $FFFF00FF;
      Fuchsia: Color_Type = $FFFF00FF;
      Dark_Grey: Color_Type = $FFAAAAAA;
      Dark_Gray: Color_Type = $FFAAAAAA;
      Light_Red: Color_Type = $FFFF5555;
      Light_Grey: Color_Type = $FFAAAAAA;
      Light_Gray: Color_Type = $FFAAAAAA;
      Light_Cyan: Color_Type = $FF55FFFF;
      Light_Blue: Color_Type = $FF5555FF;
      Light_Green: Color_Type = $FF55FF55;
      Light_Magenta: Color_Type = $FFFF55FF;

    Var
     { These define the aspect ratio of the screen }
      X_Asp,
      Y_Asp: Word;

    Const
     { These define the dimension limitations of the screen.  Please note that
       these values will change depending on the current screen resolution. }
      Maximum_X: Word = 319;
      Maximum_Y: Word = 199;

     { These define the dimension limitations of the screen }
      Resolution320x200 = 0;
      Resolution640x400 = 1;
      Resolution640x480 = 2;
      Resolution800x600 = 3;
      Resolution1024x768 = 4;
      Resolution1152x864 = 5;
      Resolution1280x1024 = 6;
      Resolution1600x1024 = 7;
      Resolution1600x1200 = 8;
      Resolution1680x1050 = 9;
      Resolution1920x1080 = 10; {1080p}
      Resolution2560x1440 = 11;
      Resolution3840x2160 = 12;
      Resolution5120x2880 = 13;
      Resolution7680x4320 = 14;

     { These define certain error codes }
      Out_Of_Memory = 203;
      Invalid_Block = 204;
      Error_No_Items = 93;

     { These constants are used with the graphic mode setting routine to
       alter performance. }
      GraphicMode_UseDirectDraw = 1;  { Works only under Windows }
      GraphicMode_UseFullScreen = 2;  { works only under Windows and with DirectDraw } { unfinished }

(***************************************

  Function:  Graphic mode.

    This function attempts to activate
    the graphic mode or enable the
    graphic window.  The supplied number
    defines one of a various amount of
    supported  resolutions.

***************************************)

    Function Graphic_Mode( Resolution: Byte; Extra: LongInt ): Boolean;

(***************************************

  Procedure:  Restore mode.

    This procedure returns the screen
    mode to whichever one was being used
    before it was altered by
    Graphic_Mode.

***************************************)

     Procedure Restore_Mode;

(***************************************

  Function:  Map color.

    This function returns a color
    matching closest to the given
    values.

***************************************)

    Function Map_Color( Red, Blue, Green, Alpha: Byte ): Color_Type;

(***************************************

  Function:  Find color.

    This function returns a color from
    the color chart that matches up to
    the given color.

***************************************)

    Function Find_Color( Color: Color_Type ): Color_Type;

(***************************************

  Procedure:  Seperate color.

    This procedure returns the
    components matching the given color
    value.

***************************************)

    Procedure Seperate_Color( Color: Color_Type; Var Red, Blue, Green, Alpha: Byte );

(***************************************

  Procedure:  Screen clear.

    This procedure clears the entire
    graphic screen to the background
    color.

***************************************)

    Procedure Screen_Clear;

(***************************************

  Function:  Screen get Image.

    This function takes a snapshot of a
    portion of the screen and returns it
    in the Image structure.  Image must
    have been allocated previously using
    the routine from Image.  Column and
    Row determine the top left corner of
    the screen snapshot.  Returns true
    if successful, otherwise false.

***************************************)

    Function Screen_Get_Image( Image: Pointer; Column, Row: Word ): Boolean;

(***************************************

  Function:  Screen exchange Image.

    This function exchanges a snapshot
    of the current video screen with the
    contents of the Image structure.
    Image must have been previously
    allocated.  The data in the
    structure is exchange with the data
    on the screen, with the one
    exception of the clear colors being
    left alone.  Obviously, this
    procedure is indespensible for
    creating rapid screen animation.  It
    returns true if successful, other-
    wise false.

***************************************)

    Function Screen_Exchange_Image( Image: Pointer; Left, Top: LongInt ): Boolean;

(***************************************

  Function:  Screen put Image.

    This function copies the information
    from a Image onto the screen.
    Again, Image should have been
    previously allocated.  The location
    on the screen will be determined by
    Left and Top.  Returns true if
    successful, otherwise false.

***************************************)

    Function Screen_Put_Image( Image: Pointer; Left, Top: LongInt ): Boolean;

(***************************************

  Function:  Screen Set Image.

    This function copies the information
    from a Image onto the screen
    bypassing the check for transparency.
    It's good for double buffering.
    Image should have been previously
    allocated.  The location on the
    screen  will be determined by Left
    and Top.  Returns true if success-
    ful, otherwise false.

***************************************)

    Function Screen_Set_Image( Image: Pointer; Left, Top: LongInt ): Boolean;

(***************************************

  Procedure:  Screen plot pixel.

    This procedure writes a single pixel
    to the screen at the given location
    directly on the system hardware.

***************************************)

    Procedure Screen_Plot_Pixel( Left, Top: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Screen draw line.

    This procedure draws a line directly
    on the screen at the given
    coordinates.

***************************************)

    Procedure Screen_Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Screen draw ellipse.

    This procedure draws a horizonially
    aligned ellipse directly on the
    screen.  The center is defined by CX
    and CY.  XRadius defines the width
    of the arc while YRadius defines
    it's height.

***************************************)

    Procedure Screen_Draw_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Screen draw circle.

    This procedure draws a circle
    directly on the screen centered at
    the coordinates defined by X, Y.
    Radius defines the radius of the
    circle measured from top to bottom.
    The radius is adjusted widthwise to
    compensate for the density of the
    screen.

***************************************)

    Procedure Screen_Draw_Circle( X, Y: LongInt; Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Screen draw elliptical arc.

    This procedure draws a horizonially
    aligned ellipical arc on the Image.
    The center is defined by CX and CY,
    The arc starts at Start_Angle and
    ends at End_Angle.  XRadius defines
    the width of the arc while YRadius
    defines it's height.

***************************************)

    Procedure Screen_Draw_Elliptical_Arc( CX, CY: LongInt; Start_Angle, End_Angle,
                                          X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Screen draw arc.

    This procedure draws an arc on the
    screen centered at the given
    coordinates CX & CY.  Radius is the
    number of pixels to the top or
    bottom of the arc, while the radius
    is adjusted to the left and right to
    compensate for the density of the
    screen.

***************************************)

    Procedure Screen_Draw_Arc( CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Screen draw bezier spline.

    This procedure draws a curvey line
    that extends around from the point
    defined by E1_X & E1_Y to the point
    defined by E2_X & E2_Y.  The points
    C1_X & C1_Y and C2_X & C2_Y define
    the centers of the curve and are
    used as the focal points upon which
    the lines curve.

***************************************)

    Procedure Screen_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y: LongInt; Color: Color_Type );

(************************************************

  Procedure:  Screen draw filled ellipse.

    This procedure draws a filled ellipse at the
    coordinates given by X & Y.  The height of the
    circle is defined by YRadius, while the width
    is defined by XRadius.

*************************************************)

    Procedure Screen_Draw_Filled_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Screen draw filled circle.

    This procedure draws a filled circle
    at the coordinates given by X & Y.
    The height of the circle is defined
    by Radius while the width is auto-
    matically adjusted to make the
    circle appear roundest.

***************************************)

    Procedure Screen_Draw_Filled_Circle( X, Y: LongInt; Radius: Word; Color: Color_Type );

(*************************************************

  Procedure:  Screen draw filled rectangle.

    This procedure draws a vertical rectangle on
    the screen at the given coordinates.  X1
    defines the left coordinate of the box, Y1 the
    top coordinate, X2 the right coordinate and Y2
    the bottom.

*************************************************)

    Procedure Screen_Draw_Filled_Rectangle( X1, Y1, X2, Y2: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Screen horizontal line.

    This procedure draws a horizontal
    line on the screen from Left, Top to
    Right, Top with the given color
    directly on the system hardware.

***************************************)

    Procedure Screen_Horizontal_Line( Left, Top, Right: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Screen fill line.

    This procedure fills the line from
    Left, Top to Right, Top with the
    byte string passed to it in Data.

***************************************)

    Procedure Screen_Fill_Line( Left, Top, Right: LongInt; Var Data );

(***********************************************************

  Procedures:  Screen push exchange Image.
               Screen pop exchange Image.

    These two procedures are included to support rapid
    animation on the screen.  Note that the information
    is pushed on a stack.  Therefore, you must not
    deallocate or alter any of the Images between the call
    from Push to Pop.  It's intention is for routines such
    as this.

      Screen_Push_Exchange_Image( ...
      ...
      Screen_Pop_Exchange_Image;

    Notes:
      There no limit to the amount of pushes and pops
        allowed so you can define an infinite amount of
        'sprites' between updates to the screen.
      All updates are performed in a stack setting to
        enable all animation to operate in a layered
        setting.
      Screen_Pop_Exchange_All removes all the Images in the
        screen stack.
      Video corruption is most likely the result of an
        unequal match of pushes and pops.

***********************************************************)

    Procedure Screen_Push_Exchange_Image( Image: Pointer; Left, Top: LongInt );
    Procedure Screen_Pop_Exchange_Image;
    Procedure Screen_Pop_Exchange_All;

(***************************************

  Procedure:  Screen fade to color.

    This procedure fades the screen
    palette colors to the given color
    value.

***************************************)

    Procedure Screen_Fade_To_Color( Time: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Screen reverse fade.

    This procedure takes the screen
    palette up to the original screen
    values.

***************************************)

    Procedure Screen_Reverse_Fade( Time: LongInt );

(***************************************

  Function:  Fill start.

    This function attempts to start the
    fill structure and returns true if
    it succeeds, otherwise false.

***************************************)

    Function Fill_Start( Var Filling: Filler_Type ): Boolean;

(***************************************

  Function:  Fill finish.

    This function attempts to end use of
    the fill structure and returns true
    if it succeeds, otherwise false.

***************************************)

    Function Fill_Finish( Var Filling: Filler_Type ): Boolean;

(***************************************

  Function:  Fill set color.

    This function requests to change the
    current filling color.  It returns
    true if possible, otherwise it
    returns false. The currently
    displayed color on all Images remain
    unaffected.

***************************************)

    Function Fill_Set_Color( Var Filling: Filler_Type; Color: Color_Type ): Boolean;

(***************************************

  Function:  Fill set bitmap.

    This function requests to change the
    filling style to use the supplied
    image instead of standard colors or
    dither patterns. It returns true if
    possible.

***************************************)

    Function Fill_Set_Bitmap( Var Filling: Filler_Type; Image: Pointer ): Boolean;

(***************************************

  Function:  Fill get color.

    This function returns the current
    fill color for the drawing routines.
    If the fill is a bitmap, it returns
    a color value from within the
    bitmap.

***************************************)

    Function Fill_Get_Color( Var Filling: Filler_Type ): Color_Type;

(***************************************

  Function:  Image Create.

    This function returns a pointer to a
    region of memory allocated to define
    an image of Width by Height pixels
    of 255 colors.  This is necessary
    before any work is  done with the
    images.  It returns a nil pointer if
    it fails.

***************************************)

    Function Image_Create( Width, Height: Word ): Pointer;

(***************************************

  Procedure:  Image dispose.

    This function disposes of the memory
    region allocated by Image_Create.
    Image is reassigned to Nil.

***************************************)

    Procedure Image_Dispose( Var Image: Pointer );

(***************************************

  Function:  Image copy.

    This function attempts to make an
    identical copy of a image.  It
    returns a nul pointer if it fails.

***************************************)

    Function Image_Copy( Bitmap: Pointer ): Pointer;

(***************************************

  Function:  Image get Image.

    This function gets a part of the
    graphic contained in the Image
    pointer.  The offsets are defined by
    Left, Top, Right & Bottom.  If the
    boundaries are off the real graphic,
    the empty space is undefined.  A new
    Image is allocated for the result
    and the address is returned by the
    function.  It returns nil if it
    fails and updates the error
    variable.

***************************************)

    Function Image_Get_Image( Image: Pointer; Left, Top, Right, Bottom: LongInt ): Pointer;

(***************************************

  Procedure:  Image put Image.

    This procedure inserts one graphic
    image into another.  The location is
    defined by Left and Top.

***************************************)

    Procedure Image_Put_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );

(***************************************

  Procedure:  Image dump Image.

    This procedure puts one graphic
    image into another.  The location is
    defined by Left and Top.

***************************************)

    Procedure Image_Dump_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );

(***************************************

  Procedure:  Image exchange Image.

    This procedure exchanges one graphic
    image from within another.  The
    location is defined by Left and Top.

***************************************)

    Procedure Image_Exchange_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );

(***************************************

  Procedure:  Image fill.

    This procedure fills the entire
    memory area contained in the Image
    pointer with the secified color or
    appropriate dither pattern.   With a
    3-D Image, it also reinitializes the
    z-buffer.

***************************************)

    Procedure Image_Fill( Image: Pointer; Color: Color_Type );

(***************************************

  Procedure:  Image plot pixel.

    This procedure sets a pixel in the
    memory image to the specified Color.
    Column and Row define the location
    of the pixel, but if they are beyond
    the boundaries, then this procedure
    will do nothing.

***************************************)

    Procedure Image_Plot_Pixel( Image: Pointer; Column, Row: LongInt; Color: Color_Type );

(***************************************

  Function:  Image get pixel.

    This procedure allows the program to
    read a pixel out of the image.  The
    location is defined by Column and
    Row.   A clear value ( 0 ) is
    returned if the coordinate is out of
    the boundaries.

***************************************)

    Function Image_Get_Pixel( Image: Pointer; Column, Row: LongInt ): Color_Type;

(***************************************

  Procedure:  Image flip.

    This procedure flips the image
    contained in Image so that it will
    appear upside down when displayed on
    the screen.

***************************************)

    Procedure Image_Flip( Image: Pointer );

(***************************************

  Procedure:  Image reverse.

    This procedure reverses the image
    contained in Image so that it will
    appear mirrored when displayed on
    the screen.

***************************************)

    Procedure Image_Reverse( Image: Pointer );

(***************************************

  Procedure:  Image scroll up.

    This procedure will move all the
    pixels in the image up one place and
    puts blank pixels in the bottom row.

***************************************)

    Procedure Image_Scroll_Up( Image: Pointer; New_Color: Color_Type );

(***************************************

  Procedure:  Image scroll down.

    This procedure will move all the
    pixels in the image down one place
    and puts blank pixels in the top
    row.

***************************************)

    Procedure Image_Scroll_Down( Image: Pointer; New_Color: Color_Type );

(***************************************

  Procedure:  Image scroll left.

    This procedure will move all the
    pixels in the image left one place
    and puts blank pixels in the right
    column.

***************************************)

    Procedure Image_Scroll_Left( Image: Pointer; New_Color: Color_Type );

(***************************************

  Procedure:  Image scroll right.

    This procedure will move all the
    pixels in the image right one place
    and puts blank pixels in the left
    column.

***************************************)

    Procedure Image_Scroll_Right( Image: Pointer; New_Color: Color_Type );

(***************************************

  Procedure:  Image draw line.

    This procedure draws a line in the
    image from the coordinates defined
    by X1 & Y1 to the coordinates
    defined by X2 & Y2 in the current
    drawing color.

***************************************)

    Procedure Image_Draw_Line( Image: Pointer; X1, Y1, X2, Y2: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Image draw arc.

    This procedure draws an arc on the
    Image centered at the given
    coordinates in CX & CY.  Radius is
    the number of pixels to the top or
    bottom of the arc, while the radius
    is adjusted to the left and right to
    compensate for the density of the
    screen.

***************************************)

    Procedure Image_Draw_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image draw box.

    This procedure draws a vertical
    rectangle on the Image at the given
    coordinates.  Left defines the left
    coordinate of the box, Top the top
    coordinate, Right the right
    coordinate and Bottom the bottom.

***************************************)

    Procedure Image_Draw_Box( Image: Pointer; Left, Top, Right, Bottom: LongInt; Var Filling: Filler_Type );

(***************************************

  Procedure:  Image draw bezier spline.

    This procedure draws a curvey line
    that extends around from the point
    defined by E1_X, E1_Y to the point
    defined by E2_X, E2_Y.  The points
    C1_X, C1_Y and C2_X, C2_Y define the
    centers of the curve and are used as
    the focal points upon which the
    lines curve.

***************************************)

    Procedure Image_Draw_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Image draw circle.

    This procedure draws a circle on the
    Image centered at the coordinates
    defined by X & Y.  Radius defines
    the radius of the circle measured
    from top to bottom.  The radius is
    adjusted widthwise to compensate for
    the density of the screen.

***************************************)

    Procedure Image_Draw_Circle( Image: Pointer; X, Y: LongInt; Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image draw elliptical arc.

    This procedure draws a horizonially
    aligned ellipical arc on the Image.
    The center is defined by CX and CY,
    The arc starts at Start_Angle and
    ends at End_Angle. XRadius defines
    the width of the arc while YRadius
    defines it's height.

***************************************)

    Procedure Image_Draw_Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle, X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image draw ellipse.

    This procedure draws a horizonially
    aligned ellipse on the Image.  The
    center is defined by CX & CY.
    XRadius defines the width of the arc
    while YRadius defines it's height.

***************************************)

    Procedure Image_Draw_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image draw polygon.

    This procedure draws a polygon in
    the same manner as Turbo Pascal's
    graphical unit.  Amount is a word
    indicating how many points are in
    the data structure while Data is an
    array of points (X followed by Y as
    integers) which define the edges of
    the polygon in a linked fashion.
    The last point should match the
    first to close the polygon.

***************************************)

    Procedure Image_Draw_Polygon( Image: Pointer; Amount: Word; Var Points; Color: Color_Type );

(***************************************

  Procedure:  Image draw rectangle.

    This procedure draws a vertical
    rectangle outline on the Image at
    the given coordinates.  Left defines
    the left coordinate of the box, Top
    the top coordinate, Right the right
    coordinate and Bottom the bottom.

***************************************)

    Procedure Image_Draw_Rectangle( Image: Pointer; Left, Top, Right, Bottom: LongInt; Color: Color_Type );

(***************************************

  Procedure:  Image draw rounded box.

    This procedure draws the outline of
    a box on the Image with rounded
    edges at the given coordinates.  X1,
    Y1 define the center of the left top
    arc while X2, Y2 defines the center
    of the right bottom arc.

***************************************)

    Procedure Image_Draw_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image draw ellipse box.

    This procedure draws the outline of
    a box on the image with rounded
    edges at the given coordinates.  X1
    & Y1 define the center of the left
    top arc while X2 & Y2 defines the
    center of the right bottom arc.

***************************************)

    Procedure Image_Draw_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image dither vertical.

    This procedure fills the given Image
    with color, graduated across the
    image.

***************************************)

    Procedure Image_Dither_Vertical( Image: Pointer; Top_Color, Bottom_Color: Color_Type );

(***************************************

  Procedure:  Image dither horizontal.

    This procedure fills the given Image
    with color, graduated across the
    image.

***************************************)

    Procedure Image_Dither_Horizontal( Image: Pointer; Left_Color, Right_Color: Color_Type );

(***************************************

  Procedure:  Image dither ellipse.

    This procedure fills the given Image
    with color, graduated across the
    colors from center to outer.
    Note that background defines what to
    do with the background.
       0 - clear the background
       1 - use outer edge color
       2 - don't alter the background
    Compression defines the size of the
    circles with 0 being normal and
    greater numbers moving the sizes
    toward the outer edge.

***************************************)

    Procedure Image_Dither_Ellipse( Image: Pointer; Center_Color, Outer_Color: Color_Type; Background, Compression: LongInt );

(***************************************

  Procedure:  Image draw sphere.

    This procedure draws a dithered
    ellipse (Sphere) at the specified
    place in the given image.  The back-
    ground remains unaltered.
    Compression alters the dithering
    spacing toward the outer edge.

***************************************)

    Procedure Image_Draw_Sphere( Image: Pointer; Center_Color, Outer_Color: Color_Type; Center_X, Center_Y: LongInt; X_Radius, Y_Radius: Word; Compression: Byte );

(***************************************

  Procedure:  Image draw filled circle.

    This procedure draws a filled circle
    at the coordinates given by X & Y.
    The height of the circle is defined
    by Radius while the width is auto-
    matically adjusted to make the
    circle appear roundest.

***************************************)

    Procedure Image_Draw_Filled_Circle( Image: Pointer; X, Y: LongInt; Radius: Word; Var Filling: Filler_Type );

(***************************************

  Procedure:  Image draw filled ellipse.

    This procedure draws a filled
    ellipse at the coordinates given by
    X & Y.  The height of the circle is
    defined by YRadius, while the width
    is defined by XRadius.

***************************************)

    Procedure Image_Draw_Filled_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word; Var Filling: Filler_Type );

(***************************************

  Procedure:  Image draw filled polygon.

    This procedure draws a filled
    polygon in the same mannor as Turbo
    Pascal's graphical unit.  Amount is
    a word indicating how many points
    are in the data structure while Data
    is an array of points (X followed by
    Y as integers) which define the
    edges of the polygon in a linked
    fashion.

***************************************)

    Procedure Image_Draw_Filled_Polygon( Image: Pointer; Amount: Word; Var Points; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled rectangle.

    This procedure draws a vertical rectangle on
    the image at the given coordinates.  Left
    defines the left coordinate of the box, Top
    the top coordinate, Right the right coordinate
    and Bottom the bottom.

*************************************************)

    Procedure Image_Draw_Filled_Rectangle( Image: Pointer; Left, Top, Right, Bottom: LongInt; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled rounded box.

    This procedure draws a box on the image with
    rounded edges at the given coordinates.  X1,
    Y1 define the center of the left top arc while
    X2, Y2 defines the center of the right bottom
    arc.

*************************************************)

    Procedure Image_Draw_Filled_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; Radius: Word; Var Filling: Filler_Type );

(***************************************

  Procedure:  Image draw pie slice.

    This procedure draws a segment of a
    circle, centered on the Image at the
    given coordinates X1, Y1.  Radius
    defines the height and the Width is
    automatically adjusted.

***************************************)

    Procedure Image_Draw_Pie_Slice( Image: Pointer; X, Y: LongInt; Start_Angle,
                                    End_Angle, Radius: Word; Var Filling: Filler_Type );

(***************************************

  Procedure:  Image draw sector.

    This procedure draws a segment of a
    filled ellipical arc, centered on
    the image at the given coordinates
    X1 & Y1.  Y_Radius defines the
    height, while X_radius defines the
    width.

***************************************)

    Procedure Image_Draw_Sector( Image: Pointer; X, Y: LongInt; Start_Angle, End_Angle,
                                 X_Radius, Y_Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled ellipse box.

    This procedure draws a box on the image with
    rounded edges at the given coordinates.  X1 &
    Y1 define the center of the left top arc while
    X2 & Y2 defines the center of the right bottom
    arc.

*************************************************)

    Procedure Image_Draw_Filled_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt;
                                             X_Radius, Y_Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedures:  Image push exchange Image.
               Image pop exchange Image.

    These two procedures are included to support
    rapid animation within a Image.  Note that the
    information is pushed on a stack.  Therefore,
    you must not deallocate or alter any of the
    Images between the call from Push to Pop.
    It's intention is for routines such as this.

      Image_Push_Exchange_Image( ...
      Screen_Put_Image( ...
      Image_Pop_Exchange_Image;

    Also note that there no limit to the amount of
    pushes and pops allowed so you can define many
    'sprites' between updates to the screen.
    Also note that all updates are performed in a
    stack setting to enable all animation to
    operate in a layered setting.  Note that
    access to the pushed Image is considered
    invalid until it is removed via
    Image_Pop_Exchange_Image and that the
    semaphore remains set after the push.

*************************************************)

    Procedure Image_Push_Exchange_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );
    Procedure Image_Pop_Exchange_Image;

(***************************************

  Procedure:  Image shrink.

    This function reduces the size of
    the internal image in Image to the
    specified size.  The Image size
    remains the same, but the excess is
    filled with the clear color.

***************************************)

    Procedure Image_Shrink( Image: Pointer; Width, Height: Word );

(***************************************

  Function:  Image reduce copy.

    This function makes a reduced copy
    of the image in a Image of the given
    size.  It returns nil if it fails.

***************************************)

    Function Image_Reduce_Copy( Image: Pointer; Width, Height: Word ): Pointer;

(***************************************

  Function:  Image substitute color.

    This function alters the given
    colors in the Image to the given new
    color.

***************************************)

    Function Image_Substitute_Color( Image: Pointer; Var Colors; Number: Word; New_Color: Color_Type ): Boolean;

(***************************************

  Function:  Image Adjust Alpha.

    This function changes the alpha
    channel in the given image.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Image_Adjust_Alpha( Image: Pointer; New_Alpha: Byte; Blend: Boolean ): LongInt;

(***************************************

  Function:  Image create matte.

    This function returns a Image
    containing the differences between
    the current Image and the previous
    Image.  Useful for generating
    animation files.

***************************************)

    Function Image_Create_Matte( Current_Frame, Previous_Frame: Pointer ): Pointer;

(***************************************

  Function:  Image get width.

    This function returns the current
    width of a Image.  It returns zero
    if the Image is invalid.

***************************************)

    Function Image_Get_Width( Image: Pointer ): Word;

(***************************************

  Function:  Image get height.

    This function returns the current
    height of a Image.  It returns zero
    if the Image is invalid.

***************************************)

    Function Image_Get_Height( Image: Pointer ): Word;

(***************************************

  Procedure:  Image rotate put Image.

    This procedure copies the given
    image into the destination Image.
    The image is started at the given
    coordinates, however it is rotated
    about that coordinate at the
    specified angle of rotation.  0 is
    normal, while 90 degrees will rotate
    the image clockwise 90 degrees.
    180 degrees will rotate it clockwise
    until it's upside down and so on.

***************************************)

    Procedure Image_Rotate_Put_Image( Image: Pointer; X, Y: LongInt; New_Image: Pointer; Rotation: LongInt );

(***************************************

  Procedure:  Image Skew put Image.

    This procedure gives even more
    control over how an image is going
    to be put on the Image.  The top
    line of the image is placed across
    from X1 & Y1 to X2 & Y2 and the left
    side of the image is placed from X1
    & Y1 to X3 & Y3.  The code also can
    expand or shrink the image to fit in
    the specified area.

***************************************)

    Procedure Image_Skew_Put_Image( Image: Pointer; X1, Y1, X2, Y2, X3, Y3: LongInt; New_Image: Pointer );

(***************************************

  Procedure:  Image translate put Image.

    This procedure translates the given
    image to the Image at the given
    coordinates.

***************************************)

    Procedure Image_Translate_Put_Image( Image: Pointer; X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt; New_Image: Pointer );

(*************************************************

  Procedure:  Image draw disjoint ellipse.

    This procedure draws a disjointed ellipse in
    the Image. This means that the ellipse
    consists of disconnected quarters.

*************************************************)

    Procedure Image_Draw_Disjoint_Ellipse( Image: Pointer; X1, Y1, X2, Y2: LongInt;
                                           X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Function:  Image put character.

    This function puts a single
    character on the image defined by X
    & Y as the upper left hand corner.
    It returns true if it succeeds,
    otherwise false.

***************************************)

    Function Image_Put_Character( Image: Pointer; X, Y: LongInt; Character: Char; Color: Color_Type ): Boolean;

(***************************************

  Function:  Image put string.

    This function puts a string of
    characters on the image defined by X
    & Y as the upper left hand corner.
    It returns true if it succeeds,
    otherwise false.

***************************************)

    Function Image_Put_String( Image: Pointer; X, Y: LongInt; Sentence: String; Color: Color_Type ): Boolean;

(***************************************

  Function:  Image create 3-Dimensional.

    This function returns a pointer to a
    region of memory allocated to define
    an image of Width by Height pixels
    with a z-buffer extention.  This is
    necessary before any work is done
    with the images.  It returns a nil
    pointer if it fails.  Image_Dispose
    will work properly to dispose of
    this image structure.

***************************************)

    Function Image_Create_3D( Width, Height: Word ): Pointer;

(***************************************

  Procedure:  Image plot 3-D pixel.

    This procedure sets a pixel in the
    memory image to the specified Color.
    Column, Row & Depth define the
    location of the pixel, but if they
    are beyond the boundaries, then this
    procedure will do nothing.

***************************************)

    Procedure Image_Plot_3D_Pixel( Image: Pointer; X, Y: LongInt; Z: Single; Color: Color_Type );

(***************************************

  Procedure:  Image draw 3-D line.

    This procedure draws a line in the
    image from the coordinates defined
    by X1, Y1 & Z1 to the coordinates
    defined by X2, Y2 & Z2 in the
    current drawing color.

***************************************)

    Procedure Image_Draw_3D_Line( Image: Pointer; X1, Y1: LongInt; Z1: Single;
                                  X2, Y2: LongInt; Z2: Single; Color: Color_Type );

(***************************************

  Procedure:  Image draw 3-D ellipse.

    This procedure draws a horizonially
    aligned ellipse on the Image.  The
    center is defined by CX, CY & CZ.
    XRadius defines the width of the arc
    while YRadius defines it's height.

***************************************)

    Procedure Image_Draw_3D_Ellipse( Image: Pointer; CX, CY: LongInt; CZ: Single;
                                     X_Radius, Y_Radius: Word; Color: Color_Type );

(***************************************

  Procedure:  Image draw 3-D circle.

    This procedure draws a circle on the
    image centered at the coordinates
    defined by X, Y & Z.  R defines the
    radius of the circle measured from
    top to bottom.  The radius is
    adjusted widthwise to compensate for
    the density of the screen.

***************************************)

    Procedure Image_Draw_3D_Circle( Image: Pointer; X, Y: LongInt; Z: Single; Radius: Word; Color: Color_Type );

(***************************************

  Function:  Image get 3-D pixel.

    This procedure allows the program to
    read a pixel out of the image.  The
    location is defined by Column & Row.
    A clear value ( 0 ) is returned if
    the coordinate is out of the
    boundaries.

***************************************)

    Function Image_Get_3D_Pixel( Image: Pointer; X, Y: LongInt; Var Depth: Single ): Color_Type;

(***************************************

  Procedure:  Image draw 3-D arc.

    This procedure draws an arc on the
    Image centered at the given
    coordinates in CX, CY and Cz.
    Radius is the number of pixels to
    the top or bottom of the arc, while
    the radius is adjusted to the left
    and right to compensate for the
    density of the screen.

***************************************)

    Procedure Image_Draw_3D_Arc( Image: Pointer; CX, CY: LongInt; CZ: Single;
                                 Start_Angle, End_Angle, Radius: Word; Color: Color_Type );

(*************************************************

  Procedure:  Image draw 3-D bezier spline.

    This procedure draws a curvey line that
    extends around from the point defined by E1_X
    & E1_Y to the point defined by E2_X & E2_Y.
    The points C1_X & C1_Y and C2_X & C2_Y define
    the centers of the curve and are used as the
    focal points upon which the lines curve.

*************************************************)

    Procedure Image_Draw_3D_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                           C2_X, C2_Y: LongInt; Const Depth: Single; Color: Color_Type );

(*************************************************

  Procedure:  Image draw 3-D elliptical arc.

    This procedure draws a horizonially aligned
    ellipical arc on the Image.  The center is
    defined by CX and CY,  The arc starts at
    Start_Angle and ends at End_Angle.  XRadius
    defines the width of the arc while YRadius
    defines it's height.

*************************************************)

    Procedure Image_Draw_3D_Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Const CZ: Single;
                                            Start_Angle, End_Angle, X_Radius, Y_Radius: Word; Color: Color_Type );

(*************************************************

  Procedure:  Image put 3-D Image.

    This procedure inserts one graphic image into
    another.  The location is defined by Left, Top
    and Depth.

*************************************************)

    Procedure Image_Put_3D_Image( Image: Pointer; Left, Top: LongInt; Const Depth: Single; New_Image: Pointer );

(*************************************************

  Procedure:  Image draw filled 3-D ellipse.

    This procedure draws a filled 3-D ellipse at
    the coordinates given by X, Y and Z.  The
    height of the circle is defined by YRadius,
    while the width is defined by XRadius.

*************************************************)

    Procedure Image_Draw_Filled_3D_Ellipse( Image: Pointer; X, Y: LongInt; Const Z: Single;
                                            X_Radius, Y_Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled 3-D circle.

    This procedure draws a filled circle at the
    coordinates given by X, Y and Z.  The height
    of the circle is defined by Radius while the
    width is automatically adjusted to make the
    circle appear roundest.

*************************************************)

    Procedure Image_Draw_Filled_3D_Circle( Image: Pointer; X, Y: LongInt; Const Z: Single;
                                           Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled 3-D rectangle.

    This procedure draws a filled rectangle at the
    coordinates given by X1, Y1 and Z1 and through
    X2, Y2 and Z1.

*************************************************)

    Procedure Image_Draw_3D_Filled_Rectangle( Image: Pointer; X1, Y1: LongInt; Const Z: Single;
                                              X2, Y2: LongInt; Var Filling: Filler_Type );

(***************************************

  Procedure:  Direct update.

    This procedure alters the direct
    update system.  When set to true,
    the screen updates are immediate,
    when set to false, the updates are
    performed by the secondary thread
    itself which causes a more delayed
    update.  Since DIVE is tied into the
    screen refresh rate, the immediate
    mode can potentially slow down the
    program while the delayed mode would
    not, at the expense of having
    dropped frames on the slower
    machines.

***************************************)

    Procedure Direct_Update( Value: Boolean );

{============================================================================}

(***************************************

  Procedure:  Screen query pointer.

    This procedure gets the current
    pointer status from the system.

***************************************)

    Procedure Screen_Query_Pointer( Var X, Y: Word; Var Button1, Button2, Button3: Boolean );

(***************************************

  Function:  Image get buffer.

    This function returns a pointer to
    the internal Image buffer. (For
    advanced use only)

***************************************)

    Function Image_Get_Buffer( Image: Pointer ): Pointer;

(***************************************

  Function:  Image get z-buffer.

    This function returns a pointer to
    the internal Image z-buffer if any.
    (For advanced use only)

***************************************)

    Function Image_Get_zBuffer( Image: Pointer ): Pointer;

(***************************************

  Function:  Palette get error code.

   This function is merely here to
   mirror Images8 and returns zero.

***************************************)

    Function Palette_Get_Error_Code: LongInt;

(***************************************

  Function:  Internal map color

    This function returns the color
    value associated with the given
    concentrations of red, blue and
    green. ( For advanced use only )

***************************************)

    Function Internal_Map_Color( Red, Blue, Green, Alpha: Byte ): Color_Type;

(***************************************

  Procedure:  Name Window.

    This routine names the program
    window.  In order for it to
    properly work, it must be called
    before setting the graphic mode
    otherwise the default names are
    used.

***************************************)

    Procedure Name_Window( New_Title, New_Name: String );

(***************************************

  Function:  Map color word.

    This function returns a color
    matching closest to the given
    values.

***************************************)

    Function Map_Color_Word( Red, Blue, Green, Alpha: Word ): Color_Type;

(***************************************

  Procedure:  Seperate color word.

    This procedure returns the
    components matching the given color
    value.

***************************************)

    Procedure Seperate_Color_Word( Color: Color_Type; Var Red, Blue, Green, Alpha: Word );

{----------------------------------------------------------------------------}

  Implementation

   { Generates more direct code for faster performance }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates Error dialogs for debugging purposes }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgDefT,
      ImgSprtT,
      MemLock,
      ScrnBseT,
      ScrnBufC,
      ScrnBufT,
      Semaphor,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      VESATrue;

    Const
     { Defines how the images are going to be started }
      Start_Flags = 0;

    Var
     { This holds the old exit procedure }
      My_Old_Exit_Procedure: Pointer;

     { This coordinates access to the screen stacking system }
      Screen_Stack: Quick_Stacking_Type;

     { This coordinates access to the image stacking system }
      Image_Stack: Image_Stack_Type;

     { Defined for watching graphic modes }
      In_Graphics_Mode,

     { Defines the update mode for OS/2 }
      Update_Immediate: Boolean;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Create Image.

    As previously defined.

***************************************)

    Function Image_Create( Width, Height: Word ): Pointer;
      Const
        Title = 'Image_Create';
      Var
        Where: Final_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up return code for error }
        Image_Create := Nil;
       { Attempt to allocation memory }
        If BlockAvail < SizeOf( Final_Type )
          then
            Where := Nil
          else
            Begin
             { Allocate the data block }
              Memory_Lock;
              New( Where );
              Memory_Unlock;
            End;
       { If something went wrong then exit }
        If Where = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
             {$EndIf}
              Exit;
            End;
       { Make the image }
        Where^.Start( Width, Height, Start_Flags, My_Result );
        If My_Result <> 0
          then
            Begin
              Memory_Lock;
              Dispose( Where );
              Memory_Unlock;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Image_Create Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Return the pointer }
        Image_Create := Where;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image create 3-Dimensional.

    As previously defined.

***************************************)

    Function Image_Create_3D( Width, Height: Word ): Pointer;
      Const
        Title = 'Image_Create_3D';
      Var
        Where: Final_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up return code for error }
        Image_Create_3D := Nil;
       { Attempt to allocate block }
        If BlockAvail < SizeOf( Final_Type )
          then
            Where := Nil
          else
            Begin
             { Allocate the data block }
              Memory_Lock;
              New( Where );
              Memory_Unlock;
            End;
       { If something went wrong then exit }
        If Where = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
             {$EndIf}
              Exit;
            End;
       { Make the image }
        Where^.Start( Width, Height, With_ZBuffer or Start_Flags, My_Result );
        If My_Result <> 0
          then
            Begin
              Memory_Lock;
              Dispose( Where );
              Memory_Unlock;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Image_Create Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Return the pointer }
        Image_Create_3D := Where;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dispose Image.

    As previously defined.

***************************************)

    Procedure Image_Dispose( Var Image: Pointer );
      Const
        Title = 'Image_Dispose';
      Var
        My_Storage: Final_Pointer_Type absolute Image;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If Valid_Image( Image )
          then
            Begin
             { Finish the image }
             {$IfDef FreePascal}
              My_Storage^.Finish;
              My_Result := My_Storage^.Get_Error_Code;
             {$Else}
              My_Storage^.Finish( My_Result );
             {$EndIf}
             { Release the memory }
              Memory_Lock;
              Dispose( My_Storage );
              Memory_Unlock;
              My_Storage := Nil;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Error invalid image' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image fill.

    As previously defined.

***************************************)

    Procedure Image_Fill( Image: Pointer; Color: Color_Type );
      Const
        Title = 'Image_Fill';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Fill( Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid image error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate delta.

    This function calculates the change
    value to alter the color element
    from the beginning to the end.

***************************************)

    Function Calculate_Delta( Start_Color, Finish_Color, Size: LongInt ): Single;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Hold: Single;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Delta starting' );
       {$EndIf}
       { Perform Calculation }
        Hold := ( Start_Color - Finish_Color ) / Size;
       { Set the return value }
        Calculate_Delta := Hold;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Delta finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image dither horizontal.

    As previously defined.

***************************************)

    Procedure Image_Dither_Horizontal( Image: Pointer; Left_Color, Right_Color: Color_Type );
      Const
        Title = 'Image_Dither_Horizontal';
      Var
        Use_Left_Color: Image_Element absolute Left_Color;
        Use_Right_Color: Image_Element absolute Right_Color;
        My_Result: LongInt;
        Count: Word_Type;
        Delta_Red,
        Delta_Blue,
        Delta_Green,
        Delta_Alpha,
        Current_Red,
        Current_Blue,
        Current_Green,
        Current_Alpha: Single;
        Current_Color: Image_Element;
       {$IfNDef Faster}
        Left_Red,
        Left_Blue,
        Right_Red,
        Left_Green,
        Right_Blue,
        Left_Alpha,
        Right_Green,
        Right_Alpha: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If Valid_Image( Image )
          then
            With Final_Type( Image^ ) do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ImagesT.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               {$IfDef Faster}
               { Calculate the gradual change amounts }
                Delta_Red := Calculate_Delta( Use_Right_Color.Red, Use_Left_Color.Red, X_Area );
                Delta_Blue := Calculate_Delta( Use_Right_Color.Blue, Use_Left_Color.Blue, X_Area );
                Delta_Green := Calculate_Delta( Use_Right_Color.Green, Use_Left_Color.Green, X_Area );
                Delta_Alpha := Calculate_Delta( Use_Right_Color.Alpha, Use_Left_Color.Alpha, X_Area );
                Current_Red := Use_Left_Color.Red;
                Current_Blue := Use_Left_Color.Blue;
                Current_Green := Use_Left_Color.Green;
                Current_Alpha := Use_Left_Color.Alpha;
               {$Else}
               { Get the two end colors }
                My_Result := Screen^.Seperate_Color( Use_Left_Color, Left_Red, Left_Blue, Left_Green, Left_Alpha );
               { Don't worry about results }
                My_Result := Screen^.Seperate_Color( Use_Right_Color, Right_Red, Right_Blue, Right_Green, Right_Alpha );
               { Don't worry about results }
               { Calculate the gradual change }
                Delta_Red := Calculate_Delta( Right_Red, Left_Red, X_Area );
                Delta_Blue := Calculate_Delta( Right_Blue, Left_Blue, X_Area );
                Delta_Green := Calculate_Delta( Right_Green, Left_Green, X_Area );
                Delta_Alpha := Calculate_Delta( Right_Alpha, Left_Alpha, X_Area );
                Current_Red := Left_Red;
                Current_Blue := Left_Blue;
                Current_Green := Left_Green;
                Current_Alpha := Left_Alpha;
               {$EndIf} {Faster}
               { Go through the image and write the colors }
                For Count := 1 to X_Area do
                  Begin
                   {$IfDef Faster}
                    Current_Color.Red := byte( Trunc( Current_Red ) );
                    Current_Color.Blue := byte( Trunc( Current_Blue ) );
                    Current_Color.Green := byte( Trunc( Current_Green ) );
                    Current_Color.Alpha := byte( Trunc( Current_Alpha ) );
                   {$Else}
                    Current_Color := Screen^.Map_Color( Trunc( Current_Red ), Trunc( Current_Blue ),
                                                        Trunc( Current_Green ), Trunc( Current_Alpha ) );
                   {$EndIf} {Faster}
                    Clear_Image_Column( Count, Current_Color );
                    Current_Red := Current_Red + Delta_Red;
                    Current_Blue := Current_Blue + Delta_Blue;
                    Current_Green := Current_Green + Delta_Green;
                    Current_Alpha := Current_Alpha + Delta_Alpha;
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
                      Error_Dialog( 'ImagesT.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Error invalid block' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image dither vertical.

    As previously defined.

***************************************)

    Procedure Image_Dither_Vertical( Image: Pointer; Top_Color, Bottom_Color: Color_Type );
      Const
        Title = 'Image_Dither_Vertical';
      Var
        Use_Top_Color: Image_Element absolute Top_Color;
        Use_Bottom_Color: Image_Element absolute Bottom_Color;
        My_Result: LongInt;
        Count: Word_Type;
        Delta_Red,
        Delta_Blue,
        Delta_Green,
        Delta_Alpha,
        Current_Red,
        Current_Blue,
        Current_Green,
        Current_Alpha: Single;
        Current_Color: Image_Element;
       {$IfNDef Faster}
        Top_Red,
        Top_Blue,
        Top_Green,
        Top_Alpha,
        Bottom_Red,
        Bottom_Blue,
        Bottom_Green,
        Bottom_Alpha: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If Valid_Image( Image )
          then
            With Final_Type( Image^ ) do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ImagesT.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               {$IfDef Faster}
                Delta_Red := Calculate_Delta( Use_Bottom_Color.Red, Use_Top_Color.Red, Y_Area );
                Delta_Blue := Calculate_Delta( Use_Bottom_Color.Blue, Use_Top_Color.Blue, Y_Area );
                Delta_Green := Calculate_Delta( Use_Bottom_Color.Green, Use_Top_Color.Green, Y_Area );
                Delta_Alpha := Calculate_Delta( Use_Bottom_Color.Alpha, Use_Top_Color.Alpha, Y_Area );
                Current_Red := Use_Top_Color.Red;
                Current_Blue := Use_Top_Color.Blue;
                Current_Green := Use_Top_Color.Green;
                Current_Alpha := Use_Top_Color.Alpha;
               {$Else}
               { Get the two end colors }
                My_Result := Screen^.Seperate_Color( Use_Top_Color, Top_Red, Top_Blue, Top_Green, Top_Alpha );
               { Don't worry about results }
                My_Result := Screen^.Seperate_Color( Use_Bottom_Color, Bottom_Red, Bottom_Blue, Bottom_Green, Bottom_Alpha );
               { Don't worry about results }
               { Calculate the gradual change }
                Delta_Red := Calculate_Delta( Bottom_Red, Top_Red, Y_Area );
                Delta_Blue := Calculate_Delta( Bottom_Blue, Top_Blue, Y_Area );
                Delta_Green := Calculate_Delta( Bottom_Green, Top_Green, Y_Area );
                Delta_Alpha := Calculate_Delta( Bottom_Alpha, Top_Alpha, Y_Area );
                Current_Red := Top_Red;
                Current_Blue := Top_Blue;
                Current_Green := Top_Green;
                Current_Alpha := Top_Alpha;
               {$EndIf} {Faster}
               { Go through the image and draw the colors }
                For Count := 1 to Y_Area do
                  Begin
                   {$IfDef Faster}
                    Current_Color.Red := byte( Trunc( Current_Red ) );
                    Current_Color.Blue := byte( Trunc( Current_Blue ) );
                    Current_Color.Green := byte( Trunc( Current_Green ) );
                    Current_Color.Alpha := byte( Trunc( Current_Alpha ) );
                   {$Else}
                    Current_Color := Screen^.Map_Color( Trunc( Current_Red ), Trunc( Current_Blue ),
                                                        Trunc( Current_Green ), Trunc( Current_Alpha ) );
                   {$EndIf} {Faster}
                    Clear_Image_Row( Count, Current_Color );
                    Current_Red := Current_Red + Delta_Red;
                    Current_Blue := Current_Blue + Delta_Blue;
                    Current_Green := Current_Green + Delta_Green;
                    Current_Alpha := Current_Alpha + Delta_Alpha;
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
                      Error_Dialog( 'ImagesT.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Error invalid block' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image scroll left.

    As previously defined.

***************************************)

    Procedure Image_Scroll_Left( Image: Pointer; New_Color: Color_Type );
      Const
        Title = 'Image_Scroll_Left';
      Var
        Use_Color: Image_Element absolute New_Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Left( Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image scroll right.

    As previously defined.

***************************************)

    Procedure Image_Scroll_Right( Image: Pointer; New_Color: Color_Type );
      Const
        Title = 'Image_Scroll_Right';
      Var
        Use_Color: Image_Element absolute New_Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Right( Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image scroll up.

    As previously defined.

***************************************)

    Procedure Image_Scroll_Up( Image: Pointer; New_Color: Color_Type );
      Const
        Title = 'Image_Scroll_Up';
      Var
        Use_Color: Image_Element absolute New_Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Up( Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image scroll down.

    As previously defined.

***************************************)

    Procedure Image_Scroll_Down( Image: Pointer; New_Color: Color_Type );
      Const
        Title = 'Image_Scroll_Down';
      Var
        Use_Color: Image_Element absolute New_Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Down( Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get pixel.

    As previously defined.

***************************************)

    Function Image_Get_Pixel( Image: Pointer; Column, Row: LongInt ): Color_Type;
      Const
        Title = 'Image_Get_Pixel';
      Var
        My_Result: Color_Type;
        Result_Color: Image_Element absolute My_Result;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Result_Color := Final_Type( Image^ ).Get_Pixel( Column, Row )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       { Set the return value }
        Image_Get_Pixel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image plot pixel.

    As previously defined.

***************************************)

    Procedure Image_Plot_Pixel( Image: Pointer; Column, Row: LongInt; Color: Color_Type );
      Const
        Title = 'Image_Plot_Pixel';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Put_Pixel( Column, Row, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get Image.

    As previously defined.

***************************************)

    Function Image_Get_Image( Image: Pointer; Left, Top, Right, Bottom: LongInt ): Pointer;
      Const
        Title = 'Image_Get_Image';
      Var
        New_Image: Pointer;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Image_Get_Image := Nil;
        If not Valid_Image( Image )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid block error' );
             {$EndIf}
              Exit;
            End;
        With Pixeled_Type( Image^ ) do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImagesT.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Exit;
                End;
           { Create the image structure }
            New_Image := Image_Create( Succ( Right - Left ), Succ( Bottom - Top ) );
           { Check for valid structure }
            If Valid_Image( New_Image )
              then
                Begin
                 { Copy the image }
                  Internal_Copy_Image( Left, Top, Right, Bottom, Final_Type( New_Image^ ) );
                 { Set the new result }
                  Image_Get_Image := New_Image;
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
                  Error_Dialog( 'ImagesT.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image put Image.

    As previously defined.

***************************************)

    Procedure Image_Put_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Put_Image';
      Var
        Base: Final_Pointer_Type absolute Image;
        Insert: Final_Pointer_Type absolute New_Image;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            Begin
              My_Result := Base^.Put_Image( Left, Top, Insert^ );
             {$IfDef Trace}
              If My_Result <> 0
                then
                  TWriteLnInt( Trace_File, Title + ': Put_Image error', My_Result );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image dump Image.

    As previously defined.

***************************************)

    Procedure Image_Dump_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Dump_Image';
      Var
        Base: Final_Pointer_Type absolute Image;
        Insert: Final_Pointer_Type absolute New_Image;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            Begin
              My_Result := Base^.Set_Image( Left, Top, Insert^ );
             {$IfDef Trace}
              If My_Result <> 0
                then
                  TWriteLnInt( Trace_File, Title + ': Base.Set_Image error', My_Result );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image exchange Image.

    As previously defined.

***************************************)

    Procedure Image_Exchange_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Exchange_Image';
      Var
        Base: Final_Pointer_Type absolute Image;
        Insert: Final_Pointer_Type absolute New_Image;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            Begin
              My_Result := Base^.Exchange_Image( Left, Top, Insert^ );
             {$IfDef Trace}
              If My_Result <> 0
                then
                  TWriteLnInt( Trace_File, Title + ': Exchange_Image error', My_Result );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image push exchange Image.

    As previously defined.

***************************************)

    Procedure Image_Push_Exchange_Image( Image: Pointer; Left, Top: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Push_Exchange_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Image_Stack.Push( Image, Left, Top, New_Image );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image pop exchange Image.

    As previously defined.

***************************************)

    Procedure Image_Pop_Exchange_Image;
      Const
        Title = 'Image_Pop_Exchange_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Image_Stack.Pop;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen push exchange Image.

    As previously defined.

***************************************)

    Procedure Screen_Push_Exchange_Image( Image: Pointer; Left, Top: LongInt );
      Const
        Title = 'Screen_Push_Exchange_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen_Stack.Push( Image, Left, Top );
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen pop exchange Image.

    As previously defined.

***************************************)

    Procedure Screen_Pop_Exchange_Image;
      Const
        Title = 'Screen_Pop_Exchange_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen_Stack.Pop;
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen pop exchange all.

    As previously defined.

***************************************)

    Procedure Screen_Pop_Exchange_All;
      Const
        Title = 'Screen_Pop_Exchange_All';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen_Stack.Pop_All;
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image flip.

    As previously defined.

***************************************)

    Procedure Image_Flip( Image: Pointer );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Flip starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Flip
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Flip: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Flip finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image reverse.

    As previously defined.

***************************************)

    Procedure Image_Reverse( Image: Pointer );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Reverse starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Reverse
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Reverse: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Reverse finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw elliptical arc.

    As previously defined.

***************************************)

    Procedure Image_Draw_Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle,
                                         X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Elliptical_Arc';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Elliptical_Arc( Cx, Cy, Start_Angle, End_Angle,
                                                                   X_Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw arc.

    As previously defined.

***************************************)

    Procedure Image_Draw_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Arc';
      Var
        Use_Color: Image_Element absolute Color;
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Elliptical_Arc( Cx, Cy, Start_Angle, End_Angle,
                                                                   Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw box.

    As previously defined.

***************************************)

    Procedure Image_Draw_Box( Image: Pointer; Left, Top, Right, Bottom: LongInt; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Box';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Box( Left, Top, Right, Bottom, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw ellipse.

    As previously defined.

***************************************)

    Procedure Image_Draw_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Ellipse';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse( Cx, Cy, X_Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw circle.

    As previously defined.

***************************************)

    Procedure Image_Draw_Circle( Image: Pointer; X, Y: LongInt; Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Circle';
      Var
        Use_Color: Image_Element absolute Color;
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse( X, Y, Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw filled ellipse.

    As previously defined.

***************************************)

    Procedure Image_Draw_Filled_Ellipse( Image: Pointer; CX, CY: LongInt;
                                         X_Radius, Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Ellipse';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_Ellipse( Cx, Cy, X_Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw filled circle.

    As previously defined.

***************************************)

    Procedure Image_Draw_Filled_Circle( Image: Pointer; X, Y: LongInt; Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Circle';
      Var
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_Ellipse( X, Y, Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw filled ellipse box.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Filled_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt;
                                             X_Radius, Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Ellipse_Box';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_Ellipse_Box( X1, Y1, X2, Y2, X_Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw filled rounded box.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Filled_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt;
                                             Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Rounded_Box';
      Var
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_Ellipse_Box( X1, Y1, X2, Y2, Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw disjoint ellipse.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Disjoint_Ellipse( Image: Pointer; X1, Y1, X2, Y2: LongInt;
                                           X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Disjoint_Ellipse';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Disjoint_Ellipse( X1, Y1, X2, Y2, X_Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw ellipse box.

    As previously defined.

***************************************)

    Procedure Image_Draw_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Ellipse_Box';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse_Box( X1, Y1, X2, Y2, X_Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw rounded box.

    As previously defined.

***************************************)

    Procedure Image_Draw_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_Rounded_Box';
      Var
        Use_Color: Image_Element absolute Color;
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse_Box( X1, Y1, X2, Y2, Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw line.

    As previously defined.

***************************************)

    Procedure Image_Draw_Line( Image: Pointer; X1, Y1, X2, Y2: LongInt; Color: Color_Type );
      Const
        Title = 'Image_Draw_Line';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Line( X1, Y1, X2, Y2, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw filled polygon.

    As previously defined.

***************************************)

    Procedure Image_Draw_Filled_Polygon( Image: Pointer; Amount: Word; Var Points; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Polygon';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_Polygon( Points, Amount, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw polygon.

    As previously defined.

***************************************)

    Procedure Image_Draw_Polygon( Image: Pointer; Amount: Word; Var Points; Color: Color_Type );
      Const
        Title = 'Image_Draw_Polygon';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Polygon( Points, Amount, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw filled rectangle.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Filled_Rectangle( Image: Pointer; Left, Top, Right, Bottom: LongInt; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Rectangle';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_Rectangle( Left, Top, Right, Bottom, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw sphere.

    As previously defined.

***************************************)

    Procedure Image_Draw_Sphere( Image: Pointer; Center_Color, Outer_Color: Color_Type;
                                 Center_X, Center_Y: LongInt; X_Radius, Y_Radius: Word; Compression: Byte );

     (* This function returns the largest of the two given values *)
      Function Largest( Value1, Value2: LongInt ): LongInt;
        Begin
          If Value1 > Value2
            then
              Largest := Value1
            else
              Largest := Value2;
        End;

      Const
        Title = 'Image_Draw_Sphere';
      Var
        Use_Outer_Color: Image_Element absolute Outer_Color;
        Use_Center_Color: Image_Element absolute Center_Color;
        My_Result: LongInt;
        Parts,
        Count: Word_Type;
        Delta_Red,
        Delta_Blue,
        Delta_Green,
        Delta_Alpha,
        Current_Red,
        Current_Blue,
        Current_Green,
        Current_Alpha: Single;
        Current_Color: Image_Element;
       {$IfNDef Faster}
        Out_Red,
        Out_Blue,
        Out_Green,
        Out_Alpha,
        Center_Red,
        Center_Blue,
        Center_Green,
        Center_Alpha: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            With Final_Type( Image^ ) do
              Begin
                Parts := Largest( X_Radius, Y_Radius ) div Succ( Compression );
               {$IfDef Faster}
                Delta_Red := Calculate_Delta( Use_Center_Color.Red, Use_Outer_Color.Red, Parts );
                Delta_Blue := Calculate_Delta( Use_Center_Color.Blue, Use_Outer_Color.Blue, Parts );
                Delta_Green := Calculate_Delta( Use_Center_Color.Green, Use_Outer_Color.Green, Parts );
                Delta_Alpha := Calculate_Delta( Use_Center_Color.Alpha, Use_Outer_Color.Alpha, Parts );
                Current_Red := Use_Outer_Color.Red;
                Current_Blue := Use_Outer_Color.Blue;
                Current_Green := Use_Outer_Color.Green;
                Current_Alpha := Use_Outer_Color.Alpha;
               {$Else}
               { Get the first color }
                My_Result := Screen^.Seperate_Color( Use_Outer_Color, Out_Red, Out_Blue, Out_Green, Out_Alpha );
               { Ignore this error }
               { Get the second color }
                My_Result := Screen^.Seperate_Color( Use_Center_Color, Center_Red, Center_Blue, Center_Green, Center_Alpha );
               { Ignore this error }
               { Calculate changes }
                Delta_Red := Calculate_Delta( Center_Red, Out_Red, Parts );
                Delta_Blue := Calculate_Delta( Center_Blue, Out_Blue, Parts );
                Delta_Green := Calculate_Delta( Center_Green, Out_Green, Parts );
                Delta_Alpha := Calculate_Delta( Center_Alpha, Out_Alpha, Parts );
                Current_Red := Out_Red;
                Current_Blue := Out_Blue;
                Current_Green := Out_Green;
                Current_Alpha := Out_Alpha;
               {$EndIf} {Faster}
                Count := 1;
               { For each color, draw the intenal ellipse }
                While ( Count <= Parts ) and ( X_Radius > 0 ) and ( Y_Radius > 0 ) do
                  Begin
                   {$IfDef Faster}
                    Current_Color.Red := byte( Trunc( Current_Red ) );
                    Current_Color.Blue := byte( Trunc( Current_Blue ) );
                    Current_Color.Green := byte( Trunc( Current_Green ) );
                    Current_Color.Alpha := byte( Trunc( Current_Alpha ) );
                   {$Else}
                    Current_Color := Screen^.Map_Color( Trunc( Current_Red ), Trunc( Current_Blue ),
                                                        Trunc( Current_Green ), Trunc( Current_Alpha ) );
                   {$EndIf} {Faster}
                    Dither_Fill_Ellipse( Image, Center_X, Center_Y, X_Radius, Y_Radius, Current_Color );
                    Current_Red := Current_Red + Delta_Red;
                    Current_Blue := Current_Blue + Delta_Blue;
                    Current_Green := Current_Green + Delta_Green;
                    Current_Alpha := Current_Alpha + Delta_Alpha;
                    Dec( X_Radius );
                    Dec( Y_Radius );
                    Inc( Count );
                  End;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image dither ellipse.

    As previously defined.

***************************************)

    Procedure Image_Dither_Ellipse( Image: Pointer; Center_Color, Outer_Color: Color_Type; Background, Compression: LongInt );
      Const
        Title = 'Image_Dither_Ellipse';
      Var
        Center_X,
        Center_Y: LongInt;
        X_Radius,
        Y_Radius: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
              Case Background of
                0:
                  Image_Fill( Image, Clear );
                1:
                  Image_Fill( Image, Outer_Color );
              End; {Case}
              With Final_Type( Image^ ) do
                Begin
                  Center_X := X_Area div 2;
                  Center_Y := Y_Area div 2;
                  X_Radius := Pred( Center_X );
                  Y_Radius := Pred( Center_Y );
                End;
              Image_Draw_Sphere( Image, Center_Color, Outer_Color, Center_X, Center_Y, X_Radius, Y_Radius, Compression );
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw sector.

    As previously defined.

***************************************)

    Procedure Image_Draw_Sector( Image: Pointer; X, Y: LongInt; Start_Angle, End_Angle,
                                 X_Radius, Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Sector';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Sector( X, Y, Start_Angle, End_Angle, X_Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw pie slice.

    As previously defined.

***************************************)

    Procedure Image_Draw_Pie_Slice( Image: Pointer; X, Y: LongInt; Start_Angle,
                                    End_Angle, Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Pie_Slice';
      Var
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Sector( X, Y, Start_Angle, End_Angle, Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw rectangle.

    As previously defined.

***************************************)

    Procedure Image_Draw_Rectangle( Image: Pointer; Left, Top, Right, Bottom: LongInt; Color: Color_Type );
      Const
        Title = 'Image_Draw_Rectangle';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Rectangle( Left, Top, Right, Bottom, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill start.

    As previously defined.

***************************************)

    Function Fill_Start( Var Filling: Filler_Type ): Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Start starting' );
       {$EndIf}
        Filling.Start( My_Result );
        Filling.Old_Error_Code := My_Result;
       { Set the return value }
        Fill_Start := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Fill_Start finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill finish.

    As previously defined.

***************************************)

    Function Fill_Finish( Var Filling: Filler_Type ): Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Finish starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Filling.Finish;
        My_Result := Filling.Get_Error_Code;
       {$Else}
        Filling.Finish( My_Result );
       {$EndIf}
        Filling.Old_Error_Code := My_Result;
       { Set the return value }
        Fill_Finish := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Fill_Finish finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill set color.

    As previously defined.

***************************************)

    Function Fill_Set_Color( Var Filling: Filler_Type; Color: Color_Type ): Boolean;
      Var
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Set_Color starting' );
       {$EndIf}
        Filling.Old_Error_Code := Filling.Set_Fill_Color( Use_Color );
       { Set the return value }
        Fill_Set_Color := Filling.Old_Error_Code = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Fill_Set_Color finished, result is', Filling.Old_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill get color.

    As previously defined.

***************************************)

    Function Fill_Get_Color( Var Filling: Filler_Type ): Color_Type;
      Var
        Color: Color_Type;
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Get_Color starting' );
       {$EndIf}
        Use_Color := Filling.Get_Fill_Color;
       { Set the return value }
        Fill_Get_Color := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Get_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill set bitmap.

    As previously defined.

***************************************)

    Function Fill_Set_Bitmap( Var Filling: Filler_Type; Image: Pointer ): Boolean;
      Const
        Title = 'Fill_Set_Bitmap';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
              Filling.Old_Error_Code := Filling.Set_Fill_Bitmap( Final_Type( Image^ ) );
              Fill_Set_Bitmap := Filling.Old_Error_Code = 0;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Fill_Set_Bitmap := False;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image copy.

    As previously defined.

***************************************)

    Function Image_Copy( Bitmap: Pointer ): Pointer;
      Const
        Title = 'Image_Copy';
      Var
        Data: Pointer;
        Amount,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If InValid_Image( Bitmap )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Copy := Nil;
              Exit;
            End;
        With Final_Type( Bitmap^ ) do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImagesT.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Image_Copy := Nil;
                  Exit;
                End;
           { Create the image }
            Data := Image_Create( X_Area, Y_Area );
           { Copy the image }
            Amount := ( X_Area * Y_Area ) * SizeOf( Color_Type );
            If Data <> Nil
              then
                Move( Image_Area^, Final_Type( Data^ ).Image_Area^, Amount )
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Image_Create error' );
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
                  Error_Dialog( 'ImagesT.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return value }
        Image_Copy := Data;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image shrink.

    As previously defined.

***************************************)

    Procedure Image_Shrink( Image: Pointer; Width, Height: Word );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Shrink starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Shrink( Width, Height )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Shrink: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Shrink finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image reduce copy.

    As previously defined.

***************************************)

    Function Image_Reduce_Copy( Image: Pointer; Width, Height: Word ): Pointer;
      Const
        Title = 'Image_Reduce_Copy';
      Var
        My_Image_Copy: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
              My_Image_Copy := Image_Copy( Image );
              Image_Shrink( My_Image_Copy, Width, Height );
              Image_Reduce_Copy := Image_Get_Image( My_Image_Copy, 1, 1, Width, Height );
              Image_Dispose( My_Image_Copy );
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Reduce_Copy := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen clear.

    As previously defined.

***************************************)

    Procedure Screen_Clear;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Clear starting' );
       {$EndIf}
        My_Result := Screen^.Clear_Screen;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Screen_Clear: Screen.Clear_Screen error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.Screen_Clear: Screen.Clear_Screen error', My_Result );
             {$EndIf}
              Exit;
            End;
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Clear finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Screen get image.

    As previously defined.

***************************************)

    Function Screen_Get_Image( Image: Pointer; Column, Row: Word ): Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Get_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Get_Image( Column, Row, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return code }
        Screen_Get_Image := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Get_Image finished result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Screen exchange image.

    As previously defined.

***************************************)

    Function Screen_Exchange_Image( Image: Pointer; Left, Top: LongInt ): Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Exchange_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Exchange_Image( Left, Top, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return code }
        Screen_Exchange_Image := My_Result = 0;
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Exchange_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

   Function:  Screen put Image.

    As previously defined.

***************************************)

    Function Screen_Put_Image( Image: Pointer; Left, Top: LongInt ): Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Put_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Put_Image( Left, Top, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return code }
        Screen_Put_Image := My_Result = 0;
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Put_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

   Function:  Screen set Image.

    As previously defined.

***************************************)

    Function Screen_Set_Image( Image: Pointer; Left, Top: LongInt ): Boolean;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Set_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Set_Image( Left, Top, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return code }
        Screen_Set_Image := My_Result = 0;
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Set_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen plot pixel.

    As previously defined.

***************************************)

    Procedure Screen_Plot_Pixel( Left, Top: LongInt; Color: Color_Type );
      Const
        Title = 'Screen_Plot_Pixel';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen^.Plot_Pixel( Left, Top, Use_Color );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Plot_Pixel error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Screen.Plot_Pixel error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw line.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Color_Type );
      Var
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Line starting' );
       {$EndIf}
        Screen^.Internal_Draw_Line( X1, Y1, X2, Y2, Use_Color );
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen horizontal line.

    As previously defined.

***************************************)

    Procedure Screen_Horizontal_Line( Left, Top, Right: LongInt; Color: Color_Type );
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Horizontal_Line starting' );
       {$EndIf}
        My_Result := Screen^.Draw_Horizontal_Line( Left, Top, Right, Use_Color );
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Horizontal_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen Fill line.

    As previously defined.

***************************************)

    Procedure Screen_Fill_Line( Left, Top, Right: LongInt; Var Data );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Fill_Line starting' );
       {$EndIf}
        Screen^.Fill_Horizontal_Line( Left, Top, Right, Data );
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Fill_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Graphic mode.

    As previously defined.

***************************************)

    Function Graphic_Mode( Resolution: Byte; Extra: LongInt ): Boolean;
      Var
        My_Width,
        My_Height,
        My_Result: LongInt;
        New_Width,
        New_Height: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Graphic_Mode starting' );
       {$EndIf}
       { If having previously been called, lets reset to text mode. }
        If In_Graphics_Mode
          then
            Restore_Mode;
       {$IfDef WindowsAll}
        Use_DirectDraw := ( Extra and GraphicMode_UseDirectDraw ) <> 0;
        DirectDraw_FullScreen := ( ( Extra and GraphicMode_UseFullScreen ) <> 0 ) and Use_DirectDraw;
       {$EndIf}
       { Now lets change the mode to graphic mode. }
        Case Resolution of
          Resolution320x200:
            Begin
              My_Width := 320;
              My_Height := 200;
            End;
          Resolution640x400:
            Begin
              My_Width := 640;
              My_Height := 400;
            End;
          Resolution640x480:
            Begin
              My_Width := 640;
              My_Height := 480;
            End;
          Resolution800x600:
            Begin
              My_Width := 800;
              My_Height := 600;
            End;
          Resolution1024x768:
            Begin
              My_Width := 1024;
              My_Height := 768;
            End;
          Resolution1152x864:
            Begin
              My_Width := 1152;
              My_Height := 864;
            End;
          Resolution1280x1024:
            Begin
              My_Width := 1280;
              My_Height := 1024;
            End;
          Resolution1600x1024:
            Begin
              My_Width := 1600;
              My_Height := 1024;
            End;
          Resolution1600x1200:
            Begin
              My_Width := 1600;
              My_Height := 1200;
            End;
          Resolution1680x1050:
            Begin
              My_Width := 1680;
              My_Height := 1050;
            End;
          Resolution1920x1080:
            Begin
              My_Width := 1920;
              My_Height := 1080;
            End;
          Resolution2560x1440:
            Begin
              My_Width := 2560;
              My_Height := 1440;
            End;
          Resolution3840x2160:
            Begin
              My_Width := 3840;
              My_Height := 2160;
            End;
          Resolution5120x2880:
            Begin
              My_Width := 5120;
              My_Height := 2880;
            End;
          Resolution7680x4320:
            Begin
              My_Width := 7680;
              My_Height := 3420;
            End;
          else
            Begin
              My_Width := 320;
              My_Height := 200;
            End;
        End; {case}
        My_Result := VESA_Graphic_Mode( My_Width, My_Height );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Graphic_Mode: VESA_Graphic_Mode result is', My_Result );
       {$EndIf}
        In_Graphics_Mode := My_Result = 0;
        Red := Color_Type( VESA_Red );
        Grey := Color_Type( VESA_Grey );
        Gray := Color_Type( VESA_Grey );
        Cyan := Color_Type( VESA_Cyan );
        Blue := Color_Type( VESA_Blue );
        Clear := Color_Type( VESA_Clear );
        White := Color_Type( VESA_White );
        Black := Color_Type( VESA_Black );
        Green := Color_Type( VESA_Green );
        Brown := Color_Type( VESA_Brown );
        Violet := Color_Type( VESA_Magenta );
        Yellow := Color_Type( VESA_Yellow );
        Orange := Color_Type( VESA_Orange );
        Magenta := Color_Type( VESA_Magenta );
        Dark_Grey := Color_Type( VESA_Dark_Grey );
        Dark_Gray := Color_Type( VESA_Dark_Grey );
        Light_Red := Color_Type( VESA_Light_Red );
        Light_Grey := Color_Type( VESA_Light_Grey );
        Light_Gray := Color_Type( VESA_Light_Grey );
        Light_Cyan := Color_Type( VESA_Light_Cyan );
        Light_Blue := Color_Type( VESA_Light_Blue );
        Light_Green := Color_Type( VESA_Light_Green );
        Light_Magenta := Color_Type( VESA_Light_Magenta );
        X_Asp := VESA_XAsp;
        Y_Asp := VESA_YAsp;
        VESA_Get_Resolution( New_Width, New_Height );
        Maximum_X := Pred( New_Width );
        Maximum_Y := Pred( New_Height );
       {$IfDef FreePascal}
        Internal_Restore_Mode := @VESA_Restore_Mode;
       {$Else}
        Internal_Restore_Mode := VESA_Restore_Mode;
       {$EndIf}
        Graphic_Mode := In_Graphics_Mode;
       { Update the screen }
        If In_Graphics_Mode
          then
            Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Graphic_Mode finished, result is', In_Graphics_Mode );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Restore mode.

    As previously defined.

***************************************)

    Procedure Restore_Mode;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Restore_Mode starting' );
       {$EndIf}
       {$IfDef FreePascal}
        My_Result := Internal_Restore_Mode(); { This is a FP bug }
       {$Else}
        My_Result := Internal_Restore_Mode;
       {$EndIf}
        In_Graphics_Mode := False;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Restore_Mode finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image substitute color.

    As previously defined.

***************************************)

    Function Image_Substitute_Color( Image: Pointer; Var Colors; Number: Word; New_Color: Color_Type ): Boolean;
      Const
        Title = 'Image_Substitute_Color';
      Var
        My_Color_Array: DImage_Type absolute Colors;
        Use_Color: Image_Element absolute New_Color;
        My_Result: LongInt;
        Count,
        Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            With Final_Type( Image^ ) do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ImagesT.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Image_Substitute_Color := False;
                      Exit;
                    End;
               { Substitute the color }
                Amount := X_Area * Y_Area;
                For Count := 1 to Number do
                  Substitute( Image_Area^, Amount, My_Color_Array[ Count ], Use_Color );
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ImagesT.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End
          else
            Begin
              My_Result := Invalid_Block;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       { Set the return code }
        Image_Substitute_Color := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image Adjust Alpha.

    As previously defined.

***************************************)

    Function Image_Adjust_Alpha( Image: Pointer; New_Alpha: Byte; Blend: Boolean ): LongInt;
      Const
        Title = 'Image_Adjust_Alpha';
      Var
        My_Result: LongInt;
        Amount,
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not Valid_Image( Image )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Invalid block error' );
             {$EndIf}
              Image_Adjust_Alpha := Invalid_Block;
              Exit;
            End;
        With Final_Type( Image^ ) do
          Begin
           { Lock the structure }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImagesT.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  Image_Adjust_Alpha := My_Result;
                  Exit;
                End;
           { Calculate the size of the image area }
            Amount := X_Area * Y_Area;
           { Go though the image and change the alphas }
            If Blend
              then
                Begin
                  For Indexer := 1 to Amount do
                    If Image_Area^[ Indexer ].Alpha > New_Alpha
                      then
                        Image_Area^[ Indexer ].Alpha := New_Alpha;
                End
              else
                For Indexer := 1 to Amount do
                  Image_Area^[ Indexer ].Alpha := New_Alpha;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImagesT.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        Image_Adjust_Alpha := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Matte T.

    This procedure alters the data in
    New_Mask using the data in Old_Mask
    so that New_Mask only had a pattern
    that represents the differences from
    Old_Mask.

***************************************)

    Procedure MatteT( Var New_Mask, Old_Mask; Size: Word_Type; Fill: Color_Type );
      Var
        SData: DImage_Type absolute Old_Mask;
        DData: DImage_Type absolute New_Mask;
        Use_Color: Image_Element absolute Fill;
        Count: Word_Type;
      Begin
        For Count := 1 to Size do
         {$IfDef SpeedPascal}
          If SData[ Count ] = DData[ Count ]
         {$Else}
         {$IfDef Faster}
          If LongInt( SData[ Count ] ) = LongInt( DData[ Count ] )
         {$Else}
          If ( SData[ Count ].Red = DData[ Count ].Red ) and
             ( SData[ Count ].Blue = DData[ Count ].Blue ) and
             ( SData[ Count ].Green = DData[ Count ].Green ) and
             ( SData[ Count ].Alpha = DData[ Count ].Alpha )
         {$EndIf} {Faster}
         {$EndIf} {SP}
            then
              DData[ Count ] := Use_Color;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image create matte.

    As previously defined.

***************************************)

    Function Image_Create_Matte( Current_Frame, Previous_Frame: Pointer ): Pointer;
      Const
        Title = 'Image_Create_Matte';
      Var
        Old_Image: Final_Pointer_Type absolute Previous_Frame;
        New_Image: Final_Pointer_Type;
        My_Result: LongInt;
        Total_Size: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        New_Image := Image_Copy( Current_Frame );
        If Valid_Image( New_Image ) and Valid_Image( Previous_Frame )
          then
            Begin
             { Lock the structure }
              My_Result := Old_Image^.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Old_Image.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImagesT.' + Title + ': Old_Image.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Image_Create_Matte := Nil;
                    Exit;
                  End;
             { Make the matte }
              If ( New_Image^.X_Area = Old_Image^.X_Area ) and ( New_Image^.Y_Area = Old_Image^.Y_Area )
                then
                  Begin
                    Total_Size := New_Image^.X_Area * New_Image^.Y_Area;
                    MatteT( New_Image^.Image_Area^, Old_Image^.Image_Area^, Total_Size, Clear );
                  End;
             { Release the structure }
              My_Result := Old_Image^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Old_Image.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImagesT.' + Title + ': Old_Image.Release_Fast error', My_Result );
                   {$EndIf}
                  End;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       { Set the return code }
        Image_Create_Matte := New_Image;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get width.

    As previously defined.

***************************************)

    Function Image_Get_Width( Image: Pointer ): Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Get_Width starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Image_Get_Width := Final_Type( Image^ ).X_Area
          else
            Image_Get_Width := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Get_Width finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get height.

    As previously defined.

***************************************)

    Function Image_Get_Height( Image: Pointer ): Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Get_Height starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Image_Get_Height := Final_Type( Image^ ).Y_Area
          else
            Image_Get_Height := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Get_Height finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw ellipse.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Screen_Draw_Ellipse';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Draw the ellipse }
        Screen^.Internal_Draw_Ellipse( CX, CY, X_Radius, Y_Radius, Use_Color );
       { Release the structure }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw circle.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Circle( X, Y: LongInt; Radius: Word; Color: Color_Type );
      Var
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Circle starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        Screen_Draw_Ellipse( X, Y, Radius, Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Circle finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image put character.

    As previously defined.

***************************************)

    Function Image_Put_Character( Image: Pointer; X, Y: LongInt; Character: Char; Color: Color_Type ): Boolean;
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Put_Character starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Put_Character( X, Y, Character, Use_Color )
          else
            My_Result := Invalid_Block;
       { Set the return code }
        Image_Put_Character := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Image_Put_Character finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image put string.

    As previously defined.

***************************************)

    Function Image_Put_String( Image: Pointer; X, Y: LongInt; Sentence: String; Color: Color_Type ): Boolean;
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Put_String starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Put_String( X, Y, Sentence, Use_Color )
          else
            My_Result := Invalid_Block;
       { Set the return code }
        Image_Put_String := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Image_Put_String finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw bezier spline.

    As previously defined.

***************************************)

    Procedure Image_Draw_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                        C2_X, C2_Y: LongInt; Color: Color_Type );
      Const
        Title = 'Image_Draw_Bezier_Spline';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw elliptical arc.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Elliptical_Arc( CX, CY: LongInt; Start_Angle, End_Angle,
                                          X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Screen_Draw_Elliptical_Arc';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Adjust the parameters }
        While Start_Angle > 360 do
          Dec( Start_Angle, 360 );
        While End_Angle > 360 do
          Dec( End_Angle, 360 );
        If End_Angle < Start_Angle
          then
            Inc( End_Angle, 360 );
       { Lock the screen }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Draw the arc }
        Screen^.Internal_Draw_Ellipical_Arc( CX, CY, Start_Angle, End_Angle, X_Radius, Y_Radius, Use_Color );
       { Release the screen }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw bezier spline.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y: LongInt; Color: Color_Type );
      Const
        Title = 'Screen_Draw_Bezier_Spline';
      Var
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Screen^.Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Use_Color );
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw arc.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Arc( CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: Color_Type );
      Var
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Arc starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        Screen_Draw_Elliptical_Arc( CX, CY, Start_Angle, End_Angle, Radius, Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Arc finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image translate put image.

    As previously defined.

***************************************)

    Procedure Image_Translate_Put_Image( Image: Pointer; X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Translate_Put_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            My_Result := Final_Type( Image^ ).Translate_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4, New_Image )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image rotate put Image.

    As previously defined.

***************************************)

    Procedure Image_Rotate_Put_Image( Image: Pointer; X, Y: LongInt; New_Image: Pointer; Rotation: LongInt );
      Const
        Title = 'Image_Rotate_Put_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            My_Result := Final_Type( Image^ ).Rotate_Put_Image( X, Y, New_Image, Rotation )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block starting' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image skew put Image.

    As previously defined.

***************************************)

    Procedure Image_Skew_Put_Image( Image: Pointer; X1, Y1, X2, Y2, X3, Y3: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Skew_Put_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image ) and Valid_Image( New_Image )
          then
            My_Result := Final_Type( Image^ ).Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3, New_Image )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get buffer.

    As previously defined.

***************************************)

    Function Image_Get_Buffer( Image: Pointer ): Pointer;
      Const
        Title = 'Image_Get_Buffer';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Image_Get_Buffer := Final_Type( Image^ ).Get_Buffer
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Get_Buffer := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get z-buffer.

    As previously defined.

***************************************)

    Function Image_Get_zBuffer( Image: Pointer ): Pointer;
      Const
        Title = 'Image_Get_zBuffer';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Image_Get_ZBuffer := Final_Type( Image^ ).Get_ZBuffer
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Get_zBuffer := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image plot 3-D pixel.

    As previously defined.

***************************************)

    Procedure Image_Plot_3D_Pixel( Image: Pointer; X, Y: LongInt; Z: Single; Color: Color_Type );
      Const
        Title = 'Image_Plot_3D_Pixel';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Plot_3D_Pixel( X, Y, Z, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image get 3-D pixel.

    As previously defined.

***************************************)

    Function Image_Get_3D_Pixel( Image: Pointer; X, Y: LongInt; Var Depth: Single ): Color_Type;
      Const
        Title = 'Image_Get_3D_Pixel';
      Var
        Depth_Hold: ZBuffer_Element;
        My_Result: Color_Type;
        Use_Color: Image_Element absolute My_Result;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            Use_Color := Final_Type( Image^ ).Get_3D_Pixel( X, Y, Depth_Hold )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Use_Color := Zero_Pixel;
            End;
       { Update the return value }
        Depth := Trunc( Depth_Hold );
       { Set the return code }
        Image_Get_3D_Pixel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw 3-D line.

    As previously defined.

***************************************)

    Procedure Image_Draw_3D_Line( Image: Pointer; X1, Y1: LongInt; Z1: Single;
                                  X2, Y2: LongInt; Z2: Single; Color: Color_Type );
      Const
        Title = 'Image_Draw_3D_Line';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw 3-D ellipse.

    As previously defined.

***************************************)

    Procedure Image_Draw_3D_Ellipse( Image: Pointer; CX, CY: LongInt; CZ: Single;
                                     X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_3D_Ellipse';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Ellipse( Cx, Cy, Cz, X_Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw 3-D circle.

    As previously defined.

***************************************)

    Procedure Image_Draw_3D_Circle( Image: Pointer; X, Y: LongInt; Z: Single; Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_3D_Circle';
      Var
        Use_Color: Image_Element absolute Color;
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Ellipse( X, Y, Z, Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw 3-D elliptical arc.

    As previously defined.

*************************************************)

    Procedure Image_Draw_3D_Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Const CZ: Single;
                                            Start_Angle, End_Angle, X_Radius, Y_Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_3D_Elliptical_Arc';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Elliptical_Arc( CX, CY, CZ, Start_Angle, End_Angle,
                                                                      X_Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw 3-D arc.

    As previously defined.

***************************************)

    Procedure Image_Draw_3D_Arc( Image: Pointer; CX, CY: LongInt; CZ: Single;
                                 Start_Angle, End_Angle, Radius: Word; Color: Color_Type );
      Const
        Title = 'Image_Draw_3D_Arc';
      Var
        Use_Color: Image_Element absolute Color;
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Elliptical_Arc( CX, CY, CZ, Start_Angle, End_Angle,
                                                                      Radius, Y_Radius, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw 3-D bezier spline.

    As previously defined.

*************************************************)

    Procedure Image_Draw_3D_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                           C2_X, C2_Y: LongInt; Const Depth: Single; Color: Color_Type );
      Const
        Title = 'Image_Draw_3D_Bezier_Spline';
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                                     C2_X, C2_Y, Depth, Use_Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image put 3-D Image.

    As previously defined.

***************************************)

    Procedure Image_Put_3D_Image( Image: Pointer; Left, Top: LongInt; Const Depth: Single; New_Image: Pointer );
      Const
        Title = 'Image_Put_3D_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image ) and Valid_Image( New_Image )
          then
            My_Result := Final_Type( Image^ ).Put_3D_Image( Left, Top, Depth, Final_Type( New_Image^ ) )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw filled ellipse.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Filled_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: Color_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Ellipse starting' );
       {$EndIf}
        Screen^.Draw_Filled_Ellipse( CX, CY, X_Radius, Y_Radius, Use_Color );
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Ellipse finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw filled circle.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Filled_Circle( X, Y: LongInt; Radius: Word; Color: Color_Type );
      Var
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Circle starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        Screen_Draw_Filled_Ellipse( X, Y, Radius, Y_Radius, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Circle finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Screen draw filled Rectangle.

    As previously defined.

*************************************************)

    Procedure Screen_Draw_Filled_Rectangle( X1, Y1, X2, Y2: LongInt; Color: Color_Type );
      Var
        Use_Color: Image_Element absolute Color;
        My_Y,
        Temporary,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Rectangle starting' );
       {$EndIf}
       { Adjust the parameters }
        If X1 < 0
          then
            X1 := 0;
        If X2 < 0
          then
            X2 := 0;
        If X1 > X2
          then
            Begin
              Temporary := X1;
              X1 := X2;
              X2 := Temporary;
            End;
       { Fill the rectangle }
        For My_Y := Y1 to Y2 do
          If My_Y > 0
            then
              My_Result := Screen^.Draw_Horizontal_Line( X1, My_Y, X2, Use_Color );
       { Update the screen }
        Update_Screen( Update_Immediate );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Rectangle finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw filled 3-D ellipse.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Filled_3D_Ellipse( Image: Pointer; X, Y: LongInt; Const Z: Single;
                                            X_Radius, Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_3D_Ellipse';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_3D_Ellipse( X, Y, Z, X_Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw filled 3-D circle.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Filled_3D_Circle( Image: Pointer; X, Y: LongInt; Const Z: Single;
                                           Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_3D_Circle';
      Var
        Y_Radius,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_3D_Ellipse( X, Y, Z, Radius, Y_Radius, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw 3-D filled Rectangle.

    As previously defined.

*************************************************)

    Procedure Image_Draw_3D_Filled_Rectangle( Image: Pointer; X1, Y1: LongInt; Const Z: Single;
                                              X2, Y2: LongInt; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_3D_Filled_Rectangle';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Filled_3D_Rectangle( X1, Y1, Z, X2, Y2, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen query pointer.

    As previously defined.

***************************************)

    Procedure Screen_Query_Pointer( Var X, Y: Word; Var Button1, Button2, Button3: Boolean );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        HWheel,
        VWheel: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Query_Pointer starting' );
       {$EndIf}
        Get_Pointer_Information( X, Y, Button1, Button2, Button3, HWheel, VWheel );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Query_Pointer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen fade to color.

    As previously defined.

***************************************)

    Procedure Screen_Fade_To_Color( Time: LongInt; Color: Color_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Fade_To_Color starting' );
       {$EndIf}
        My_Result := Screen^.Fade_Screen_To_Color( Time, Use_Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Fade_To_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen reverse fade.

    As previously defined.

***************************************)

    Procedure Screen_Reverse_Fade( Time: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Reverse_Fade starting' );
       {$EndIf}
        My_Result := Screen^.Reverse_Screen_Fade( Time );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Reverse_Fade finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Seperate color.

    As previously defined.

***************************************)

    Procedure Seperate_Color( Color: Color_Type; Var Red, Blue, Green, Alpha: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Use_Color: Image_Element absolute Color;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color starting' );
       {$EndIf}
       {$IfDef Faster}
        Red := Use_Color.Red;
        Blue := Use_Color.Blue;
        Green := Use_Color.Green;
        Alpha := Use_Color.Alpha;
       {$Else}
        My_Result := Screen^.Seperate_Color( Use_Color, Red, Blue, Green, Alpha );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal Map Color.

    As previously defined.

***************************************)

    Function Internal_Map_Color( Red, Blue, Green, Alpha: Byte ): Color_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Color: Color_Type;
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Map_Color starting' );
       {$EndIf}
       {$IfDef Faster}
        Use_Color.Red := Red;
        Use_Color.Blue := Blue;
        Use_Color.Green := Green;
        Use_Color.Alpha := Alpha;
       {$Else}
        Use_Color := Screen^.Internal_Map_Color( Red, Blue, Green, Alpha );
       {$EndIf}
       { Set the return value }
        Internal_Map_Color := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Map_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map Color.

    As previously defined.

***************************************)

    Function Map_Color( Red, Blue, Green, Alpha: Byte ): Color_Type;
      Var
        Color: Color_Type;
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color starting' );
       {$EndIf}
       {$IfDef Faster}
        Use_Color.Red := Red;
        Use_Color.Blue := Blue;
        Use_Color.Green := Green;
        Use_Color.Alpha := Alpha;
       {$Else}
        Use_Color := Screen^.Map_Color( Red, Blue, Green, Alpha );
       {$EndIf}
       { Set the return value }
        Map_Color := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Palette get error code.

    As previously defined.

***************************************)

    Function Palette_Get_Error_Code: LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Get_Error_Code starting' );
       {$EndIf}
       { Set the return code }
        Palette_Get_Error_Code := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Get_Error_Code finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Find color.

    As previously defined.

***************************************)

    Function Find_Color( Color: Color_Type ): Color_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Use_Color: Image_Element absolute Color;
        Return_Color: Color_Type;
        Got_Color: Image_Element absolute Return_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Find_Color starting' );
       {$EndIf}
        Got_Color := Screen^.Find_Color( Use_Color );
       { Set the return value }
        Find_Color := Return_Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Find_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Direct update.

    As previously defined.

***************************************)

    Procedure Direct_Update( Value: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Direct_Update starting' );
       {$EndIf}
        Update_Immediate := Value;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Direct_Update finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Filler type - Get error code.

    This method must be overwritten as
    most of the code no longer uses the
    old semaphore object routines and
    the errors won't be properly passed
    back if it isn't overwritten.

***************************************)

    Function Filler_Type.Get_Error_Code: LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       { Set the return value }
        Get_Error_Code := Old_Error_Code;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Name Window.

    As preveiously defined.

***************************************)

    Procedure Name_Window( New_Title, New_Name: String );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Name_Window starting' );
       {$EndIf}
        Internal_Name_Window( New_Title, New_Name );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Name_Window finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map color word.

    As previously defined.

***************************************)

    Function Map_Color_Word( Red, Blue, Green, Alpha: Word ): Color_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Color: Color_Type;
        Use_Color: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color_Word starting' );
       {$EndIf}
       {$IfDef Faster}
        Use_Color.Red := byte( Red shr 8 );
        Use_Color.Blue := byte( Blue shr 8 );
        Use_Color.Green := byte( Green shr 8 );
        Use_Color.Alpha := byte( Alpha shr 8 );
       {$Else}
        Use_Color := Screen^.Map_Color( Red shr 8, Blue shr 8, Green shr 8, Alpha shr 8 );
       {$EndIf} {Faster}
       { Set the return value }
        Map_Color_Word := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color_Word finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Seperate color word.

    As previously defined.

***************************************)

    Procedure Seperate_Color_Word( Color: Color_Type; Var Red, Blue, Green, Alpha: Word );
      Var
        Use_Color: Image_Element absolute Color;
       {$IfNDef Faster}
        My_Result: LongInt;
        My_Red,
        My_Blue,
        My_Green,
        My_Alpha: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color_Word starting' );
       {$EndIf}
       {$IfDef Faster}
        Red := Use_Color.Red shl 8;
        Blue := Use_Color.Blue shl 8;
        Green := Use_Color.Green shl 8;
        Alpha := Use_Color.Alpha shl 8;
       {$Else}
       { Get the color }
        My_Result := Screen^.Seperate_Color( Use_Color, My_Red, My_Blue, My_Green, My_Alpha );
       { Convert the color values }
        Red := My_Red shl 8;
        Blue := My_Blue shl 8;
        Green := My_Green shl 8;
        Alpha := My_Alpha shl 8;
       {$EndIf} {Faster}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color_Word finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure disposes of unit
    structures.

***************************************)

    Procedure Exit_Procedure;
      Const
        Title = 'Exit_Procedure';
      Var
        Store,
        My_Result: LongInt;
      Begin
       { Restore the old exit procedure }
        ExitProc := My_Old_Exit_Procedure;
        Store := ExitCode;
       {$IfDef PTrace}
        WriteOut( 'ImagesT.' + Title + ' starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Shut down the image stack }
       {$IfDef FreePascal}
        Image_Stack.Finish;
        My_Result := Image_Stack.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Image_Stack.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Stack.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Image_Stack.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       { Shut down the screen stack }
       {$IfDef FreePascal}
        Screen_Stack.Finish;
        My_Result := Screen_Stack.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Screen_Stack.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen_Stack.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImagesT.' + Title + ': Screen_Stack.Finish error', My_Result );
             {$EndIf}
            End;
        ExitCode := Store;
       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'ImagesT.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the unit
    structures.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
        X_Asp := 0;
        Y_Asp := 1;
        In_Graphics_Mode := False;
        Update_Immediate := True;
       { Set up the image stack }
        Image_Stack.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Image_Stack.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ImagesT.Initialize: Image_Stack.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the screen stack }
        Screen_Stack.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Screen_Stack.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ImagesT.Initialize: Screen_Stack.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Put new exit procedure in exit chain }
        My_Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize everything.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ImagesT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ImagesT.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImagesT started' );
   {$EndIf}
  End.


