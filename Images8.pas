(*****************************************************************************

  Images 8
    Unit version 5.65

  This unit is designed to allow creating and working with graphic screen
    sprites using direct hardware manipilation of large regions of the
    screen in a multi-tasking environment.  Used for Images, animation and
    other uses.  It features a fast but extensive library of routines
    optimized for drawing on the virtual screens.

  How it works:
    This unit is currently designed to work with low and one high resolution
      graphics mode.
    This unit holds the graphic image management routines that are used by
      the other units to hold data placed on the screen.
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired purpose.

  Features:
    Screen images are always stored as arrays of bytes, one byte devoted to
      one pixel regardless of the video mode.  Although this takes up more
      space and decreases memory efficiency with lower resolution displays,
      the advantage is quicker data manipulation and extensive support for
      many different colors at the same time.
    Up to 255 colors are supported in the images, reserving one color - 0,
      as the clear color.  (Clear doesn't show up on the screen like the
      other colors)
    Extensive use of assembly code for maximum speed.
    Works directly with graphic screen hardware for maximum speed.
    Use of Semaphores and various multi-tasking support is included for use
      in concurrent programming situations.

  Limitations:
    In 8086 DOS, there is a practical limit on the size of image to a
      maximum of 65,530 bytes of data each.  the other operating systems
      work in 32/64 bit flat mode which provides much larger regions.
    As normal pascal is somewhat limited, a great deal of this unit is
      written in assembly.
    For some unknown reasons, the filling routines don't operate completely
      reliably.  Sometimes they streak, depending on the compiler.
    For some strange reason, I found that certain code breaks with the
    various compilers. This is reflected in certain areas of my code.

  Warnings!
    Debugging and altering of this assembly code should only be attempted by
      experienced assembler programmers.
    The 64 bit version of older FreePascal compilers has problems with For-To
      loops where it loops fine, but the loop variable doesn't pass right.

  Versions
    1.00 - This unit was origionally developed to work with only VGA 256
           color mode, I felt that this wasn't enough, so I designed an
           alternate unit that would work with the CGA and intergrated
           them together.
    1.10 - Finally, the EGA unit was completed and tied in to this unit.
    1.10 - Imported Drawing features from the Graph unit.
    1.20 - Added support for longer horizontal widths.
    1.30 - Added support for longer vertical heights.
    1.40 - Combined Images unit and Animation unit together
    1.50 - Added partial support for OS/2.
    1.51 - Fixed allocate image to remove error in block sizes.
    1.60 - Added Pictures unit to read in images through other format.
    1.61 - Completed most support for OS/2.
    1.62 - Rewrote reduce image routine to eliminate use of real numbers.
    1.63 - Added code to support negative exchange which makes the exchange
           system work on clear maps.
    2.00 - Reworked most of the code for multi-tasking and expanded error
           Code system.
    2.01 - Made routine alterations to better support multi-tasking.
    2.10 - Added several new routines.
    2.11 - Updated several routines to assembler for improved speed.
    2.12 - Updated unit with faster code and several new routines.
    2.20 - intergrated rotation/twist unit routines.
    3.00 - Extended the system with 3-dimensiona Image routines.
    3.10 - Reoptimized the assembler routines for Pentium class processors.
    3.20 - Added additional code for Windows operating systems.
    3.30 - Added support for direct Pointer accessing.
    3.31 - Update code to reduce size.
    3.40 - Optimized several internal routines for additional speed.
    3.50 - Updated code to compiler with Virtual Pascal.
    4.00 - Major rewrite of code to object model and seperation into several
           seperate units.
    4.10 - Updated code to work with updated ScreenBuffer unit.  Included
           support for altering update mode.
    5.00 - Updated code to support DirectDraw under Windows.
    5.10 - Updated code to support Free Pascal compiler.
    5.20 - Updated code to use new Semaphore routines and Trace unit.
    5.30 - Updated code to support Delphi compiler and Windows64.
    5.31 - Updated code to fix elusive Multi-thread memory allocation problem.
    5.40 - Altered palette semaphore routines.
    5.50 - Added routine to name the program window.
    5.60 - Updated unit with additional routines.
    5.61 - Updated code for tracing.
    5.62 - Minor alterations for code reduction.
    5.63 - Added new procedures.
    5.64 - Minor change to handle updated mouse query.
    5.65 - Minor enhancements to increase speed.

  Authors:
    Paul Renaud - 2015-2024, 2003-1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EcomStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS PC-DOS
    Windows (32/64).

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the
  Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit Images8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set unit up for overlays & Use numeric coprocessor }
    {$R-,S-}     { Turn off range checking & stack checking }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Uses
      ColorBse,
      ImgBase8,
      ImgCore8,
      MiscBase,
      Pixels8,
      WrkCore8;

(***************************************

  Defines the range of colors for the
    animation system.
    Low_Colors -
        4 colors maximum, defined by the
        CGA graphical sub-system.
    Medium_Colors -
        16 colors maximum, defined by
        the EGA graphical sub-system.
    High_Colors -
        255 colors maximum, defined by
        the VGA graphical sub-system.
    VESA_Colors -
        255 colors maximum, but with
        higher screen resolutions.

***************************************)

    Type
      Graph_Colors_Range = ( No_Colors, Low_Colors, Medium_Colors, High_Colors, VESA_Colors );

(***************************************

  Filler type is defined for the
    routines that depend on it.  Use the
    appropiate system routines to set it
    up and use it.

***************************************)

      Filler_Type = Object( Fill_Type )
                      Old_Error_Code: Integer_Type;
                      Function Get_Error_Code: Integer_Type;
                    End;

     { Defines a set used for passing colors to specific routines. }
      Byte_Set = Set of Byte;

    Var
     { These define the available colors to be used in the system. }
      Red,
      Grey,
      Gray,
      Cyan,
      Blue,
      Clear,
      White,
      Black,
      Green,
      Brown,
      Violet,
      Yellow,
      Orange,
      Magenta,
      Dark_Grey,
      Dark_Gray,
      Light_Red,
      Light_Grey,
      Light_Gray,
      Light_Cyan,
      Light_Blue,
      Light_Green,
      Light_Magenta: Integer_Type;

     { These define the aspect ratio of the screen }
      X_Asp,
      Y_Asp: Word;

    Const
     { These define the dimension limitations of the screen.  Please note that
       these values will change depending on the current screen resolution. }
      Maximum_X: Word = 319;
      Maximum_Y: Word = 199;

     { These define certain error codes }
      Out_Of_Memory = 203;
      Invalid_Block = 204;
      Error_No_Items = 93;

     { These constants are used with the graphic mode setting routine to alter
       performance. }
      GraphicMode_UseDirectDraw = 1;  { Works only under Windows }
      GraphicMode_UseFullScreen = 2;  { works only under Windows and with DirectDraw - UNFINISHED }

(***************************************

  Function:  Graphic mode.

    This function attempts to change the
    graphic mode to one of the supported
    video modes.

***************************************)

    Function Graphic_Mode( Graph_Colors: Graph_Colors_Range; Extra: LongInt ): Boolean;

(***************************************

  Procedure:  Restore mode.

    This procedure returns the screen
    mode to whichever one was being used
    before it was altered by
    Graphic_Mode.  Please note that
    images should not be minipulated
    after this procedure is called
    because the palette will be
    modified.

***************************************)

     Procedure Restore_Mode;

(***************************************

  Procedure:  Reset palette

    This procedure allows you to reset
    the video palette mode either to
    normal or adaptive.

***************************************)

    Procedure Reset_Palette( Adaptive: Boolean );

(***************************************

  Function:  Map color.

    This function returns a color
    matching closest to the given
    values.

***************************************)

    Function Map_Color( Red, Blue, Green: Byte ): Word;

(***************************************

  Function:  Find color.

    This function returns a color from
    the color chart that matches up to
    the given color.

***************************************)

    Function Find_Color( Color: Word ): Word;

(***************************************

  Procedure:  Seperate color.

    This procedure returns the
    components matching the given color
    value.

***************************************)

    Procedure Seperate_Color( Color: LongInt; Var Red, Blue, Green: Byte );
     {$IfDef FreePascal} Pascal; {$EndIf}

(***************************************

  Procedure:  Seperate color 2.

    This procedure returns the
    components matching the given color
    value.

***************************************)

    Procedure Seperate_Color2( Color: LongInt; Var Colors: Color_Type );
     {$IfDef FreePascal} Pascal; {$EndIf}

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
    exception of the clear color being
    left alone.  Obviously, this
    procedure is indespensible for
    creating rapid screen animation.  It
    returns true if successful. other-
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
    screen will be determined by Left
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

    Procedure Screen_Plot_Pixel( Left, Top, Color: LongInt );

(***************************************

  Procedure:  Screen draw line.

    This procedure draws a line directly
    on the screen at the given
    coordinates.

***************************************)

    Procedure Screen_Draw_Line( X1, Y1, X2, Y2, Color: LongInt );

(***************************************

  Procedure:  Screen draw ellipse.

    This procedure draws a horizonially
    aligned ellipse directly on the
    screen.  The center is defined by CX
    and CY.  XRadius defines the width
    of the arc while YRadius defines
    it's height.

***************************************)

    Procedure Screen_Draw_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );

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

    Procedure Screen_Draw_Circle( X, Y: LongInt; Radius: Word; Color: LongInt );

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

    Procedure Screen_Draw_Elliptical_Arc( CX, CY: LongInt; Start_Angle, End_Angle, X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Screen draw arc.

    This procedure draws an arc on the
    screen centered at the given
    coordinates in CX, CY.  Radius is
    the number of pixels to the top or
    bottom of the arc, while the radius
    is adjusted to the left and right
    to compensate for the density of the
    screen.

***************************************)

    Procedure Screen_Draw_Arc( CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Screen draw bezier spline.

    This procedure draws a curvey line
    that extends around from the point
    defined by E1_X, E1_Y to the point
    defined by E2_X, E2_Y.  The points
    C1_X, C1_Y and C2_X, C2_Y define the
    centers of the curve and are used as
    the focal points upon which the
    lines curve.

***************************************)

    Procedure Screen_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color: LongInt );

(*************************************************

  Procedure:  Screen draw filled ellipse.

    This procedure draws a filled ellipse at the
    coordinates given by X and Y.  The height of
    the circle is defined by YRadius, while the
    width is defined by XRadius.

*************************************************)

    Procedure Screen_Draw_Filled_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Screen draw filled circle.

    This procedure draws a filled circle
    at the coordinates given by X and Y.
    The height of the circle is defined
    by Radius while the width is auto-
    matically adjusted to make the
    circle appear roundest.

***************************************)

    Procedure Screen_Draw_Filled_Circle( X, Y: LongInt; Radius: Word; Color: LongInt );

(*************************************************

  Procedure:  Screen draw filled rectangle.

    This procedure draws a vertical rectangle on
    the screen at the given coordinates.  X1
    defines the left coordinate of the box, Y1 the
    top coordinate, X2 the right coordinate and Y2
    the bottom.

*************************************************)

    Procedure Screen_Draw_Filled_Rectangle( X1, Y1, X2, Y2, Color: LongInt );

(***************************************

  Procedure:  Screen horizontal line.

    This procedure draws a horizontal
    line on the screen from Left, Top to
    Right, Top with the given color
    directly on the system hardware.

***************************************)

    Procedure Screen_Horizontal_Line( Left, Top, Right, Color: LongInt );

(***************************************

  Procedure:  Screen fill line.

    This procedure fills the line from
    Left, Top to Right, Top with the
    byte string passed to it in Data.

***************************************)

    Procedure Screen_Fill_Line( Left, Top, Right: LongInt; Var Data );

(***********************************************************

  Procedure:  Screen push exchange Image.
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

    Procedure Screen_Fade_To_Color( Time, Color: LongInt );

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

    Function Fill_Set_Color( Var Filling: Filler_Type; Color: LongInt ): Boolean;

(***************************************

  Function:  Fill set bitmap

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

    Function Fill_Get_Color( Var Filling: Filler_Type ): LongInt;

(***************************************

  Function:  Image Create.

    This function returns a pointer to a
    region of memory allocated to define
    an image of Width by Height pixels
    of 255 colors.  This is necessary
    before any work is done with the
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

    Procedure Image_Fill( Image: Pointer; Color: LongInt );

(***************************************

  Procedure:  Image plot pixel.

    This procedure sets a pixel in the
    memory image to the specified Color.
    Column and Row define the location
    of the pixel, but if they are beyond
    the boundaries, then this procedure
    will do nothing.

***************************************)

    Procedure Image_Plot_Pixel( Image: Pointer; Column, Row, Color: LongInt );

(***************************************

  Function:  Image get pixel.

    This procedure allows the program to
    read a pixel out of the image.  The
    location is defined by Column and
    Row.  A clear value ( 0 ) is
    returned if the coordinate is out of
    the boundaries.

***************************************)

    Function Image_Get_Pixel( Image: Pointer; Column, Row: LongInt ): LongInt;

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

    Procedure Image_Scroll_Up( Image: Pointer; New_Color: LongInt );

(***************************************

  Procedure:  Image scroll down.

    This procedure will move all the
    pixels in the image down one place
    and puts blank pixels in the top
    row.

***************************************)

    Procedure Image_Scroll_Down( Image: Pointer; New_Color: LongInt );

(***************************************

  Procedure:  Image scroll left.

    This procedure will move all the
    pixels in the image left one place
    and puts blank pixels in the right
    column.

***************************************)

    Procedure Image_Scroll_Left( Image: Pointer; New_Color: LongInt );

(***************************************

  Procedure:  Image scroll right.

    This procedure will move all the
    pixels in the image right one place
    and puts blank pixels in the left
    column.

***************************************)

    Procedure Image_Scroll_Right( Image: Pointer; New_Color: LongInt );

(***************************************

  Procedure:  Image draw line.

    This procedure draws a line in the
    image from the coordinates defined
    by X1, Y1 to the coordinates defined
    by X2, Y2 in the current drawing
    color.

***************************************)

    Procedure Image_Draw_Line( Image: Pointer; X1, Y1, X2, Y2, Color: LongInt );

(***************************************

  Procedure:  Image draw arc.

    This procedure draws an arc on the
    Image centered at the given
    coordinates in CX, CY.  Radius is
    the number of pixels to the top or
    bottom of the arc, while the radius
    is adjusted to the left and right to
    compensate for the density of the
    screen.

***************************************)

    Procedure Image_Draw_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: LongInt );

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
    C1_X, C1_Y and C2_X, C2_Y define
    the centers of the curve and are
    used as the focal points upon which
    the lines curve.

***************************************)

    Procedure Image_Draw_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color: LongInt );

(***************************************

  Procedure:  Image draw circle.

    This procedure draws a circle on the
    Image centered at the coordinates
    defined by X, Y.  Radious defines the
    radius of the circle measured from
    top to bottom.  The radius is
    adjusted widthwise to compensate for
    the density of the screen.

***************************************)

    Procedure Image_Draw_Circle( Image: Pointer; X, Y: LongInt; Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image draw elliptical arc.

    This procedure draws a horizonially
    aligned ellipical arc on the Image.
    The center is defined by CX and CY,
    The arc starts at Start_Angle and
    ends at End_Angle.  XRadius defines
    the width of the arc while YRadius
    defines it's height.

***************************************)

    Procedure Image_Draw_Elliptical_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle,
                                         End_Angle, X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image draw ellipse.

    This procedure draws a horizonially
    aligned ellipse on the Image.  The
    center is defined by CX and CY.
    XRadius defines the width of the arc
    while YRadius defines it's height.

***************************************)

    Procedure Image_Draw_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image draw polygon.

    This procedure draws a polygon in
    the same manner as the Turbo
    Pascal's graphical unit.  Amount is
    a word indicating how many points
    are in the data structure while Data
    is an array of points (X followed by
    Y as integers) which define the
    edges of the polygon in a linked
    fashion.  The last point should
    match the first to close the
    polygon.

***************************************)

    Procedure Image_Draw_Polygon( Image: Pointer; Amount: Word; Var Points; Color: LongInt );

(***************************************

  Procedure:  Image draw rectangle.

    This procedure draws a vertical
    rectangle outline on the Image at
    the given coordinates.  Left defines
    the left coordinate of the box, Top
    the top coordinate, Right the right
    coordinate and Bottom the bottom.

***************************************)

    Procedure Image_Draw_Rectangle( Image: Pointer; Left, Top, Right, Bottom, Color: LongInt );

(***************************************

  Procedure:  Image draw rounded box.

    This procedure draws the outline of
    a box on the Image with rounded
    edges at the given coordinates.  X1,
    Y1 define the center of the left top
    arc while X2, Y2 defines the center
    of the right bottom arc.

***************************************)

    Procedure Image_Draw_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image draw ellipse box.

    This procedure draws the outline of
    a box on the image with rounded
    edges at the given coordinates.  X1,
    Y1 define the center of the left top
    arc while X2, Y2 defines the center
    of the right bottom arc.

***************************************)

    Procedure Image_Draw_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image dither vertical.

    This procedure fills the given Image
    with color, graduated across the
    image.

***************************************)

    Procedure Image_Dither_Vertical( Image: Pointer; Top_Color, Bottom_Color: LongInt );

(***************************************

  Procedure:  Image dither horizontal.

    This procedure fills the given Image
    with color, graduated across the
    image.

***************************************)

    Procedure Image_Dither_Horizontal( Image: Pointer; Left_Color, Right_Color: LongInt );

(***************************************

  Procedure:  Image dither entirely.

    This procedure fills the given Image
    with the two specified colors
    blended proportionally to the given
    percentage.

***************************************)

    Procedure Image_Dither_Entirely( Image: Pointer; Top_Color, Bottom_Color: LongInt; Percentage: Byte );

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

    Procedure Image_Dither_Ellipse( Image: Pointer; Center_Color, Outer_Color, Background, Compression: LongInt );

(***************************************

  Procedure:  Image draw sphere.

    This procedure draws a dithered
    ellipse (Sphere) at the specified
    place in the given image.  The back-
    ground remains unaltered.
    Compression alters the dithering
    spacing toward the outer edge.

***************************************)

    Procedure Image_Draw_Sphere( Image: Pointer; Center_Color, Outer_Color, Center_X, Center_Y: LongInt;
                                 X_Radius, Y_Radius: Word; Compression: Byte );

(***************************************

  Procedure:  Image draw filled circle.

    This procedure draws a filled circle
    at the coordinates given by X and Y.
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
    X and Y.  The height of the circle
    is defined by YRadius, while the
    width is defined by XRadius.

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
    X1, Y1.  Y_Radius defines the
    height, while X_radius defines the
    width.

***************************************)

    Procedure Image_Draw_Sector( Image: Pointer; X, Y: LongInt; Start_Angle, End_Angle,
                                 X_Radius, Y_Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled ellipse box.

    This procedure draws a box on the image with
    rounded edges at the given coordinates.  X1,
    Y1 define the center of the left top arc
    while X2, Y2 defines the center of the right
    bottom arc.

*************************************************)

    Procedure Image_Draw_Filled_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius,
                                             Y_Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image push exchange Image.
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

    Function Image_Substitute_Color( Image: Pointer; Colors: Byte_Set; New_Color: LongInt ): Boolean;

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

    This procedure makes a copy of the
    given image in the given Image.  The
    image is started at the given
    coordinates, however it is rotated
    about that coordinate at the
    specified angle of rotation.  0 is
    normal, while 90 degrees will rotate
    the image clockwise 90 degrees. And
    180 degrees will rotate it clockwise
    until it's upside down and so on.

***************************************)

    Procedure Image_Rotate_Put_Image( Image: Pointer; X, Y: LongInt; New_Image: Pointer; Rotation: LongInt );

(***************************************

  Procedure: Image Skew put Image.

    This procedure gives more control
    over how an image is going to be put
    on the Image.  The top line of the
    image is placed across from X1, Y1
    to X2, Y2 and the left side of the
    image is placed from X1, Y1 to X3,
    Y3.  The code also can expand or
    shrink the image to fit in the
    specified area.

***************************************)

    Procedure Image_Skew_Put_Image( Image: Pointer; X1, Y1, X2, Y2, X3, Y3: LongInt; New_Image: Pointer );

(***************************************

  Procedure: Image translate put Image.

    This procedure translates the given
    image to the Image at the given
    coordinates.

***************************************)

    Procedure Image_Translate_Put_Image( Image: Pointer; X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt; New_Image: Pointer );

(*************************************************

  Procedure:  Image draw disjoint ellipse.

    This procedure draws a disjointed ellipse in
    the Image.  This means that the ellipse
    consists of disconnected quarters.

*************************************************)

    Procedure Image_Draw_Disjoint_Ellipse( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Function:  Image put character.

    This function puts a single
    character on the image defined by X
    & Y as the upper left hand corner.
    It returns true if it succeeds,
    otherwise false.

***************************************)

    Function Image_Put_Character( Image: Pointer; X, Y: LongInt; Character: Char; Color: LongInt ): Boolean;

(***************************************

  Function:  Image put string.

    This function puts a string of
    characters on the given image
    defined by X & Y as the upper left
    hand corner.  It returns true if it
    succeeds, otherwise false.

***************************************)

    Function Image_Put_String( Image: Pointer; X, Y: LongInt; Sentence: String; Color: LongInt ): Boolean;

(***************************************

  Function:  Image create 3-Dimensional.

    This function returns a pointer to a
    region of memory allocated to define
    an image of Width by Height pixels
    of 255 colors with a z-buffer
    extention.  This is necessary before
    any work is done with the images.
    It returns a nil pointer if it
    fails.  Image_Dispose will work
    properly to dispose of this image
    structure.

***************************************)

    Function Image_Create_3D( Width, Height: Word ): Pointer;

(***************************************

  Procedure:  Image plot 3-D pixel.

    This procedure sets a pixel in the
    memory image to the specified Color.
    Column, Row and Depth define the
    location of the pixel, but if they
    are beyond the boundaries, then this
    procedure will do nothing.

***************************************)

    Procedure Image_Plot_3D_Pixel( Image: Pointer; X, Y, Depth, Color: LongInt );

(***************************************

  Procedure:  Image draw 3-D line.
    This procedure draws a line in the
    image from the coordinates defined
    by X1, Y1, Z1 to the coordinates
    defined by X2, Y2, Z2 in the current
    drawing color.

***************************************)

    Procedure Image_Draw_3D_Line( Image: Pointer; X1, Y1, Z1, X2, Y2, Z2, Color: LongInt );

(***************************************

  Procedure:  Image draw 3-D ellipse.

    This procedure draws a horizonially
    aligned ellipse on the Image.  The
    center is defined by CX, CY and CZ.
    XRadius defines the width of the arc
    while YRadius defines it's height.

***************************************)

    Procedure Image_Draw_3D_Ellipse( Image: Pointer; CX, CY, CZ: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image draw 3-D circle.

    This procedure draws a circle on the
    image centered at the coordinates
    defined by X, Y and Z.  R defines
    the radius of the circle measured
    from top to bottom.  The radius is
    adjusted widthwise to compensate for
    the density of the screen.

***************************************)

    Procedure Image_Draw_3D_Circle( Image: Pointer; X, Y, Z: LongInt; Radius: Word; Color: LongInt );

(***************************************

  Function:  Image get 3-D pixel.

    This procedure allows the program to
    read a pixel out of the image.  The
    location is defined by Column and
    Row.  A clear value { 0 } will be
    returned if the coordinate is out of
    the image boundaries.

***************************************)

    Function Image_Get_3D_Pixel( Image: Pointer; X, Y: LongInt; Var Depth: Integer ): LongInt;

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

    Procedure Image_Draw_3D_Arc( Image: Pointer; CX, CY, CZ: LongInt; Start_Angle, End_Angle, Radius: Word; Color: LongInt );

(*************************************************

  Procedure:  Image draw 3-D bezier spline.

    This procedure draws a curvey line that
    extends around from the point defined by E1_X,
    E1_Y to the point defined by E2_X, E2_Y.  The
    points C1_X, C1_Y and C2_X, C2_Y define the
    centers of the curve and are used as the focal
    points upon which the lines curve.

*************************************************)

    Procedure Image_Draw_3D_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                           C2_X, C2_Y, Depth, Color: LongInt );

(*************************************************

  Procedure:  Image draw 3-D elliptical arc.

    This procedure draws a horizonially aligned
    ellipical arc on the Image.  The center is
    defined by CX and CY,  The arc starts at
    Start_Angle and ends at End_Angle.  XRadius
    defines the width of the arc while YRadius
    defines it's height.

*************************************************)

    Procedure Image_Draw_3D_Elliptical_Arc( Image: Pointer; CX, CY, CZ: LongInt; Start_Angle,
                                            End_Angle, X_Radius, Y_Radius: Word; Color: LongInt );

(***************************************

  Procedure:  Image put 3-D Image.

    This procedure inserts one graphic
    image into another.  The location is
    defined by Left, Top and Depth.

***************************************)

    Procedure Image_Put_3D_Image( Image: Pointer; Left, Top, Depth: LongInt; New_Image: Pointer );

(*************************************************

  Procedure:  Image draw filled 3-D ellipse.

    This procedure draws a filled 3-D ellipse at
    the coordinates given by X, Y and Z.  The
    height of the circle is defined by YRadius,
    while the width is defined by XRadius.

*************************************************)

    Procedure Image_Draw_Filled_3D_Ellipse( Image: Pointer; X, Y, Z: LongInt; X_Radius,
                                            Y_Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled 3-D circle.

    This procedure draws a filled circle at the
    coordinates given by X, Y and Z.  The height
    of the circle is defined by Radius while the
    width is automatically adjusted to make the
    circle appear roundest.

*************************************************)

    Procedure Image_Draw_Filled_3D_Circle( Image: Pointer; X, Y, Z: LongInt; Radius: Word; Var Filling: Filler_Type );

(*************************************************

  Procedure:  Image draw filled 3-D rectangle.

    This procedure draws a filled rectangle at the
    coordinates given by X1, Y1 and Z1 and through
    X2, Y2 and Z1.

*************************************************)

    Procedure Image_Draw_3D_Filled_Rectangle( Image: Pointer; X1, Y1, Z, X2, Y2: LongInt; Var Filling: Filler_Type );

(***************************************

  Procedure:  Direct update.

    This procedure alters the direct
    update system.  When set to true,
    the screen updates are immediate,
    when set to false, the updates are
    performed by the secondary thread
    itself which causes a more delayed
    update.
    Since DIVE is tied into the screen
    refresh rate, the immediate mode can
    potentially slow down the program
    while the delayed mode would not,
    at the expense of having dropped
    frames on the slower machines.

***************************************)

    Procedure Direct_Update( Value: Boolean );

{============================================================================}

(***************************************

  Procedure: Screen query pointer.

    This procedure gets the current
    pointer status from the system.

***************************************)

    Procedure Screen_Query_Pointer( Var X, Y: Word; Var Button1, Button2, Button3: Boolean );

(***************************************

  Function: Image get buffer.

    This function returns a pointer to
    the internal Image buffer. (For
    advanced use only)

***************************************)

    Function Image_Get_Buffer( Image: Pointer ): Pointer;

(***************************************

  Function: Image get z-buffer.

    This function returns a pointer to
    the internal Image z-buffer if any.
    (For advanced use only)

***************************************)

    Function Image_Get_zBuffer( Image: Pointer ): Pointer;

(***************************************

  Function:  Internal map color.

    This function returns the color
    value associated with the given
    concentrations of red, blue & green.
    (For advanced use only)

***************************************)

    Function Internal_Map_Color( Red, Blue, Green: Byte ): LongInt;
     {$IfDef FreePascal} Pascal; {$EndIf}

(***************************************

  Function:  Palette reserve.

    This function sets the palette
    semaphore. (For advanced use only)

***************************************)

    Function Palette_Reserve: Integer_Type;

(***************************************

  Function:  Palette release.

    This function releases the palette
    semaphore. (For advanced use only)
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Palette_Release: Integer_Type;

(***************************************

  Procedure:  Name Window.

    This routine names the program
    window for the operating sytem.  In
    order for it to properly work, it
    must be called before setting the
    graphic mode.

***************************************)

    Procedure Name_Window( New_Title, New_Name: String );

(***************************************

  Function:  Map color word.

    This function returns a color
    matching closest to the given
    values.

***************************************)

    Function Map_Color_Word( Red, Blue, Green: Word ): LongInt;

(***************************************

  Procedure:  Seperate color word.

    This procedure returns the
    components matching the given color
    value.

***************************************)

    Procedure Seperate_Color_Word( Color: LongInt; Var Red, Blue, Green: Word );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates Error dialogs for debugging purposes }
    {$Define ErrorDialog}

    Uses
      CGALow8,
     {$IfDef MSDOS}
      DOS,
     {$Else}
      ScrnBuf8,
      ScrnBufC,
     {$EndIf} {MSDOS}
      ECodes,
      EGALow8,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgDef8,
      ImgSprt8,
      MemLock,
      ScrnBse8,
      Semaphor,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      VESA8,
      VGALow8;

    Const
     { Defines the amount to dither. }
      Max_Dither_Range = 16;

    Var
     { Hold the old exit procedure }
      My_Old_Exit_Procedure: Pointer;

     { This semaphore controls the palette for the dithering routines }
      Palette_Semaphore: Semaphore_Object_Type;

     { This coordinates access to the screen stacking system }
      Screen_Stack: Quick_Stacking_Type;

     { This coordinates access to the image stacking system }
      Image_Stack: Image_Stack_Type;

     { Defined for watching graphic modes }
      In_Graphics_Mode,

     { Defines the update mode in OS/2 }
      Update_Immediate: Boolean;

     {$IfDef Trace}
     { Defines the tracing file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Sample color range.

    This function returns the amount of
    different colors between the start
    color and the finish color.

***************************************)

    Function Sample_Color_Range( Start_Color, Finish_Color: LongInt ): Word;
      Const
        Title = 'Sample_Color_Range';
      Var
        Red,
        Blue,
        Green,
        Red_Change,
        Blue_Change,
        Green_Change: Real_Type;
        New_Color,
        New_Result,
        Last_Color: LongInt;
        My_Result: Integer_Type;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Count := 0;
        My_Result := Get_Changes( Start_Color, Finish_Color, Red, Blue, Green, Red_Change, Blue_Change, Green_Change );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Changes error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Get_Changes error', My_Result );
             {$EndIf}
              Sample_Color_Range := 0;
              Exit;
            End;
        New_Result := 0;
        Last_Color := Start_Color;
        My_Result := Screen^.Reserve_Palette;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Reserve_Palette error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen^.Reserve_Palette error', My_Result );
             {$EndIf}
              Sample_Color_Range := 0;
              Exit;
            End;
        Repeat
          New_Color := Screen^.Internal_Map_Color( Clip( Red ), Clip( Blue ), Clip( Green ) );
          If New_Color <> Last_Color
            then
              Begin
                Inc( New_Result );
                Last_Color := New_Color;
              End;
          Red := Red + Red_Change;
          Blue := Blue + Blue_Change;
          Green := Green + Green_Change;
          Inc( Count );
        Until ( New_Color = Finish_Color ) or ( Count > 255 );
        My_Result := Screen^.Release_Palette;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Release_Palette error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen^.Release_Palette error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Sample_Color_Range := New_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get next color.

    This function returns the next color
    in the color progression to the
    finishing color.

***************************************)

    Function Get_Next_Color( Color, Finish_Color: LongInt ): LongInt;
      Const
        Title = 'Get_Next_Color';
      Var
        Red,
        Blue,
        Green,
        Red_Change,
        Blue_Change,
        Green_Change: Real_Type;
        Old_Color: LongInt;
        Count: Word_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Get_Changes( Color, Finish_Color, Red, Blue, Green, Red_Change, Blue_Change, Green_Change );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Get_Changes error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Get_Changes error', My_Result );
             {$EndIf}
              Get_Next_Color := Finish_Color;
              Exit;
            End;
       { Lock the palette }
        My_Result := Screen^.Reserve_Palette;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Reserve_Palette error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen^.Reserve_Palette error', My_Result );
             {$EndIf}
              Get_Next_Color := Finish_Color;
              Exit;
            End;
       { Search througth the colors }
        Count := 0;
        Repeat
          Old_Color := Color;
          Red := Red + Red_Change;
          Blue := Blue + Blue_Change;
          Green := Green + Green_Change;
          Color := Screen^.Internal_Map_Color( Round( Red ), Round( Blue ), Round( Green ) );
          Inc( Count );
        Until ( Color <> Old_Color ) or ( Count > 200 );
       { Release the palette }
        My_Result := Screen^.Release_Palette;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Release_Palette error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen^.Release_Palette error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Get_Next_Color := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up return code for error }
        Image_Create := Nil;
       { Attempt memory block allocation }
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
       { On allocation error, exit }
        If Where = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
             {$EndIf}
              Exit;
            End;
        Where^.Start( Width, Height, My_Result );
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

  Procedure:  Dispose Image.

    As previously defined.

****************************************)

    Procedure Image_Dispose( Var Image: Pointer );
      Const
        Title = 'Image_Dispose';
      Var
        My_Storage: Final_Pointer_Type absolute Image;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
             { Dispose of the image }
             {$IfDef FreePascal}
              My_Storage^.Finish;
              My_Result := My_Storage^.Get_Error_Code;
             {$Else}
              My_Storage^.Finish( My_Result );
             {$EndIf}
             { Dispose of the memory }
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

  Function:  Image create 3-Dimensional.

    As previously defined.

***************************************)

    Function Image_Create_3D( Width, Height: Word ): Pointer;
      Const
        Title = 'Image_Create_3D';
      Var
        Where: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Image_Create_3D := Nil;
       { Attempt to create the image }
        Where := Image_Create( Width, Height );
        If Where <> Nil
          then
            Begin
              If not Final_Type( Where^ ).Add_ZBuffer
                then
                  Begin
                    Image_Dispose( Where );
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
                   {$EndIf}
                    Exit;
                  End;
             { Set the new return value }
              Image_Create_3D := Where;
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

  Procedure:  Image fill.

    As previously defined.

***************************************)

    Procedure Image_Fill( Image: Pointer; Color: LongInt );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Fill starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Fill( Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Fill: Invalid image error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Fill finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image dither horizontal.

    As previously defined.

***************************************)

    Procedure Image_Dither_Horizontal( Image: Pointer; Left_Color, Right_Color: LongInt );

     (* This sub-procedure dithers a sub-block of the box, where it uses only two colors *)
      Procedure Dither_Box_Range( X1, Y1, X2, Y2: Integer; Start_Color, Finish_Color: LongInt; Parts: Word_Type );
        Var
          Left,
          Right,
          Range: Real_Type;
          Pattern: Dither_Type;
          My_Result: Integer_Type;
          Count: Word_Type;
        Begin
          Range := ( X2 - X1 ) / Succ( Parts );
          Left := X1;
          Right := X1 + Range;
         { 64 bit version of old FreePascal compilers has For-To passing bug }
         {$IfDef FreePascal}
          Count := 0;
          While Count <= Parts do
            Begin
              Set_Dither_Pattern( Count, Start_Color, Finish_Color, Pattern );
              If Count = Parts
                then
                  Right := X2;
              My_Result := Pixeled_Type( Image^ ).Dither_Fill_Box( Trunc( Left ), Y1, Trunc( Right ), Y2, Pattern );
              Left := Right;
              Right := Left + Range;
              Inc( Count );
            End;
         {$Else}
          For Count := 0 to Parts do
            Begin
              Set_Dither_Pattern( Count, Start_Color, Finish_Color, Pattern );
              If Count = Parts
                then
                  Right := X2;
              My_Result := Pixeled_Type( Image^ ).Dither_Fill_Box( Trunc( Left ), Y1, Trunc( Right ), Y2, Pattern );
              Left := Right;
              Right := Left + Range;
            End;
         {$EndIf}
        End;

     (* This sub-procedure dithers the entire block between the various colors in the range *)
      Procedure Dither_Range( Left, Top, Right, Bottom: Integer; Start_Color, Finish_Color: LongInt; Range: Word_Type );
        Var
          Color,
          New_Color: LongInt;
          List,
          Count: Word_Type;
          Amount,
          New_Right: Integer_Type;
        Begin
          Color := Start_Color;
          Amount := ( Right - Left ) div Range;
          New_Right := Left + Amount;
          List := Pred( Max_Dither_Range );
          For Count := 1 to Range do
            Begin
              New_Color := Get_Next_Color( Color, Finish_Color );
              Dither_Box_Range( Left, Top, Right, Bottom, Color, New_Color, List );
              Color := New_Color;
              Left := New_Right;
              Inc( New_Right, Amount );
              If New_Right > ( Right - Amount )
                then
                  Begin
                    List := Max_Dither_Range;
                    New_Right := Right;
                  End;
            End;
        End;

      Const
        Title = 'Image_Dither_Horizontal';
      Var
        My_Result: Integer_Type;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            With Pixeled_Type( Image^ ) do
              Begin
               { Lock the structures }
                My_Result := Reserve_With_Fast( Palette_Semaphore );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Get the left color }
                My_Result := Remap_Color( Left_Color );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remap_Color( Left_Color ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Remap_Color( Left_Color ) error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Get the right color }
                My_Result := Remap_Color( Right_Color );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remap_Color( Right_Color ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Remap_Color( Right_Color ) error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Get the color ranges }
                Count := Sample_Color_Range( Left_Color, Right_Color );
               { Make the color box }
                Case Count of
                  0:
                    My_Result := Dither_Box( 1, 1, X_Area, Y_Area, Left_Color, Left_Color, 0 );
                  1:
                    Dither_Box_Range( 1, 1, X_Area, Y_Area, Left_Color, Right_Color, Max_Dither_Range )
                  else
                    Dither_Range( 1, 1, X_Area, Y_Area, Left_Color, Right_Color, Count );
                End; {Case}
               { Release the structures }
                My_Result := Palette_Semaphore.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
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

  Procedure:  Image dither vertical.

    As previously defined.

***************************************)

    Procedure Image_Dither_Vertical( Image: Pointer; Top_Color, Bottom_Color: LongInt );

     (* This sub-procedure dithers a sub-block of the box, where it uses only two colors *)
      Procedure Dither_Box_Range( X1, Y1, X2, Y2: Integer; Start_Color, Finish_Color: LongInt; Parts: Word_Type );
        Const
          Title = 'Image_Dither_Vertical.Dither_Box_Range';
        Var
          Top,
          Range,
          Bottom: Real_Type;
          Pattern: Dither_Type;
          Count: Word_Type;
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Range := ( Y2 - Y1 ) / Succ( Parts );
          Top := Y1;
          Bottom := Y1 + Range;
         { 64 bit version of old FreePascal compilers has For-To passing bug }
          Count := 0;
          While Count <= Parts do
            Begin
              Set_Dither_Pattern( Count, Start_Color, Finish_Color, Pattern );
              If Count = Parts
                then
                  Bottom := Y2;
              My_Result := Pixeled_Type( Image^ ).Dither_Fill_Box( X1, Trunc( Top ), X2, Trunc( Bottom ), Pattern );
              Top := Bottom;
              Bottom := Top + Range;
              Inc( Count );
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure dithers the entire block between the various colors in the range *)
      Procedure Dither_Range( Left, Top, Right, Bottom: Integer; Start_Color, Finish_Color: LongInt; Range: Word_Type );
        Const
          Title = 'Image_Dither_Vertical.Dither_Range';
        Var
          Color,
          New_Color: LongInt;
          List,
          Count: Word_Type;
          Amount,
          New_Bottom: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Color := Start_Color;
          Amount := ( Bottom - Top ) div Range;
          New_Bottom := Top + Amount;
          List := Pred( Max_Dither_Range );
          For Count := 1 to Range do
            Begin
              New_Color := Get_Next_Color( Color, Finish_Color );
              Dither_Box_Range( Left, Top, Right, New_Bottom, Color, New_Color, List );
              Color := New_Color;
              Top := New_Bottom;
              Inc( New_Bottom, Amount );
              If New_Bottom > ( Bottom - Amount )
                then
                  Begin
                    List := Max_Dither_Range;
                    New_Bottom := Bottom;
                  End;
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Image_Dither_Vertical';
      Var
        My_Result: Integer_Type;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            With Pixeled_Type( Image^ ) do
              Begin
               { Lock the structures }
                My_Result := Reserve_With_Fast( Palette_Semaphore );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Remap the top color }
                My_Result := Remap_Color( Top_Color );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remap_Color( Top_Color ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Remap_Color( Top_Color ) error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Remap the bottom color }
                My_Result := Remap_Color( Bottom_Color );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Remap_Color( Bottom_Color ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Remap_Color( Bottom_Color ) error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Get the color ranges }
                Count := Sample_Color_Range( Top_Color, Bottom_Color );
               { Fill the box }
                Case Count of
                  0:
                    My_Result := Dither_Box( 1, 1, X_Area, Y_Area, Top_Color, Top_Color, 0 );
                  1:
                    Dither_Box_Range( 1, 1, X_Area, Y_Area, Top_Color, Bottom_Color, Max_Dither_Range )
                  else
                    Dither_Range( 1, 1, X_Area, Y_Area, Top_Color, Bottom_Color, Count );
                End; {Case}
               { Release the structures }
                My_Result := Palette_Semaphore.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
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

  Procedure:  Image dither entirely.

    As previously defined.

***************************************)

    Procedure Image_Dither_Entirely( Image: Pointer; Top_Color, Bottom_Color: LongInt; Percentage: Byte );
      Const
        Title = 'Image_Dither_Entirely';
      Var
        My_Result: Integer_Type;
        Actual_Value: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            With Pixeled_Type( Image^ ) do
              Begin
                If Percentage > 100
                  then
                    Percentage := 100;
                Actual_Value := Trunc( Percentage * ( Max_Dither_Range / 100 ) );
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Dither the box }
                My_Result := Dither_Box( 1, 1, X_Area, Y_Area, Top_Color, Bottom_Color, Actual_Value );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Dither_Box error', My_Result );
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
                      Error_Dialog( 'Images8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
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

  Procedure:  Image scroll left.

    As previously defined.

***************************************)

    Procedure Image_Scroll_Left( Image: Pointer; New_Color: LongInt );
      Const
        Title = 'Image_Scroll_Left';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Left( New_Color )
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

    Procedure Image_Scroll_Right( Image: Pointer; New_Color: LongInt );
      Const
        Title = 'Image_Scroll_Right';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Right( New_Color )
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

    Procedure Image_Scroll_Up( Image: Pointer; New_Color: LongInt );
      Const
        Title = 'Image_Scroll_Up';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Up( New_Color )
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

    Procedure Image_Scroll_Down( Image: Pointer; New_Color: LongInt );
      Const
        Title = 'Image_Scroll_Down';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Scroll_Down( New_Color )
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

    Function Image_Get_Pixel( Image: Pointer; Column, Row: LongInt ): LongInt;
      Const
        Title = 'Image_Get_Pixel';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Image_Get_Pixel := Final_Type( Image^ ).Get_Pixel( Column, Row )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Get_Pixel := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image plot pixel.

    As previously defined.

***************************************)

    Procedure Image_Plot_Pixel( Image: Pointer; Column, Row, Color: LongInt );
      Const
        Title = 'Image_Plot_Pixel';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Put_Pixel( Column, Row, Color )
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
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
                      Error_Dialog( 'Images8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Image_Get_Image := Nil;
                      Exit;
                    End;
               { Get the image }
                New_Image := Image_Create( Succ( Right - Left ), Succ( Bottom - Top ) );
                If Valid_Image( New_Image )
                  then
                    Internal_Copy_Image( Left, Top, Right, Bottom, Final_Type( New_Image^ ) )
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Image_Create error' );
                     {$EndIf}
                    End;
               { Set the return value }
                Image_Get_Image := New_Image;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Images8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Get_Image := Nil;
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen_Stack.Push( Image, Left, Top );
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen_Stack.Pop;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen_Stack.Pop_All;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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
                                         X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_Elliptical_Arc';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Elliptical_Arc( Cx, Cy, Start_Angle, End_Angle, X_Radius, Y_Radius, Color )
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

    Procedure Image_Draw_Arc( Image: Pointer; CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: LongInt );
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Arc starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Elliptical_Arc( Cx, Cy, Start_Angle, End_Angle, Radius, Y_Radius, Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Draw_Arc: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Arc finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw box.

    As previously defined.

***************************************)

    Procedure Image_Draw_Box( Image: Pointer; Left, Top, Right, Bottom: LongInt; Var Filling: Filler_Type );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Box starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Box( Left, Top, Right, Bottom, Filling )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Draw_Box: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Box finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw ellipse.

    As previously defined.

***************************************)

    Procedure Image_Draw_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Ellipse starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse( Cx, Cy, X_Radius, Y_Radius, Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Draw_Ellipse: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Ellipse finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw circle.

    As previously defined.

***************************************)

    Procedure Image_Draw_Circle( Image: Pointer; X, Y: LongInt; Radius: Word; Color: LongInt );
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Circle starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse( X, Y, Radius, Y_Radius, Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Draw_Circle: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Circle finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw filled ellipse.

    As previously defined.

***************************************)

    Procedure Image_Draw_Filled_Ellipse( Image: Pointer; CX, CY: LongInt; X_Radius, Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Ellipse';
      Var
        My_Result: Integer_Type;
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
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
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

    Procedure Image_Draw_Filled_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius,
                                             Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Ellipse_Box';
      Var
        My_Result: Integer_Type;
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

    Procedure Image_Draw_Filled_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_Rounded_Box';
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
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

    Procedure Image_Draw_Disjoint_Ellipse( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_Disjoint_Ellipse';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Disjoint_Ellipse( X1, Y1, X2, Y2, X_Radius, Y_Radius, Color )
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

    Procedure Image_Draw_Ellipse_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_Ellipse_Box';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse_Box( X1, Y1, X2, Y2, X_Radius, Y_Radius, Color )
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

    Procedure Image_Draw_Rounded_Box( Image: Pointer; X1, Y1, X2, Y2: LongInt; Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_Rounded_Box';
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Ellipse_Box( X1, Y1, X2, Y2, Radius, Y_Radius, Color )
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

    Procedure Image_Draw_Line( Image: Pointer; X1, Y1, X2, Y2, Color: LongInt );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Line starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Line( X1, Y1, X2, Y2, Color )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Image_Draw_Line: Invalid block error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Draw_Line finished' );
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
        My_Result: Integer_Type;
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

    Procedure Image_Draw_Polygon( Image: Pointer; Amount: Word; Var Points; Color: LongInt );
      Const
        Title = 'Image_Draw_Polygon';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Polygon( Points, Amount, Color )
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
        My_Result: Integer_Type;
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

    Procedure Image_Draw_Sphere( Image: Pointer; Center_Color, Outer_Color, Center_X, Center_Y: LongInt;
                                 X_Radius, Y_Radius: Word; Compression: Byte );

     (* This sub-procedure draws a dithered ellipse within the given range *)
      Procedure Dither_Ellipse_Range( X, Y: LongInt; X_Start_Radius, Y_Start_Radius, X_Finish_Radius,
                                      Y_Finish_Radius: Word_Type; Start_Color, Finish_Color: LongInt; Parts: Byte );
        Var
          X_Range,
          Y_Range,
          X_Radius,
          Y_Radius: Real_Type;
          Pattern: Dither_Type;
          Count: Integer_Type;
        Begin
          X_Radius := X_Start_Radius;
          Y_Radius := Y_Start_Radius;
          X_Range := ( X_Start_Radius - X_Finish_Radius ) / Succ( Parts );
          Y_Range := ( Y_Start_Radius - Y_Finish_Radius ) / Succ( Parts );
         { 64 bit version of old FreePascal compilers has For-To passing bug }
         {$IfDef FreePascal}
          Count := 0;
          While Count <= Parts do
            Begin
              Set_Dither_Pattern( Count, Start_Color, Finish_Color, Pattern );
              Dither_Fill_Ellipse( Image, X, Y, Trunc( X_Radius ), Trunc( Y_Radius ), Pattern );
              X_Radius := X_Radius - X_Range;
              Y_Radius := Y_Radius - Y_Range;
              Inc( Count );
            End;
         {$Else}
          For Count := 0 to Parts do
            Begin
              Set_Dither_Pattern( Count, Start_Color, Finish_Color, Pattern );
              Dither_Fill_Ellipse( Image, X, Y, Trunc( X_Radius ), Trunc( Y_Radius ), Pattern );
              X_Radius := X_Radius - X_Range;
              Y_Radius := Y_Radius - Y_Range;
            End;
         {$EndIf} {FP}
        End;

     (* This sub-function dithers the colors within the ellipse range *)
      Procedure Dither_Range( X, Y: LongInt; Start_Color, Finish_Color: LongInt; Range: Word_Type; Compression: Byte );
        Var
          Color,
          New_Color: LongInt;
          Count: Integer_Type;
          X_Amount,
          Y_Amount,
          X_Start_Radius,
          Y_Start_Radius,
          X_Finish_Radius,
          Y_Finish_Radius: Word_Type;
        Begin
          Color := Start_Color;
          X_Amount := ( X_Radius div Range ) div Succ( Compression );
          Y_Amount := ( Y_Radius div Range ) div Succ( Compression );
          X_Start_Radius := X_Radius;
          Y_Start_Radius := Y_Radius;
          For Count := 1 to Range do
            Begin
              X_Finish_Radius := X_Start_Radius - X_Amount;
              Y_Finish_Radius := Y_Start_Radius - Y_Amount;
              New_Color := Get_Next_Color( Color, Finish_Color );
              Dither_Ellipse_Range( X, Y, X_Start_Radius, Y_Start_Radius, X_Finish_Radius,
                                    Y_Finish_Radius, Color, New_Color, Max_Dither_Range );
              Color := New_Color;
              X_Start_Radius := X_Finish_Radius;
              Y_Start_Radius := Y_Finish_Radius;
            End;
        End;

      Const
        Title = 'Image_Draw_Sphere';
      Var
        My_Result: Integer_Type;
        Count: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            Begin
             { Lock the palette }
              My_Result := Palette_Semaphore.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Get the center color }
              My_Result := Remap_Color( Center_Color );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Remap_Color( Center_Color ) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Images8.' + Title + ': Remap_Color( Center_Color ) error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Get the outer color }
              My_Result := Remap_Color( Outer_Color );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Remap_Color( Outer_Color ) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Images8.' + Title + ': Remap_Color( Outer_Color ) error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Get the sample ranges }
              Count := Sample_Color_Range( Center_Color, Outer_Color );
             { Draw the ellipses }
              Case Count of
                0:
                  With Final_Type( Image^ ) do
                    Dither_Ellipse( Image, Center_X, Center_Y, X_Radius, Y_Radius, Center_Color );
                1:
                  With Final_Type( Image^ ) do
                    Dither_Ellipse_Range( Center_X, Center_Y, X_Radius, Y_Radius, 1, 1,
                                          Center_Color, Outer_Color, Max_Dither_Range );
                else
                  With Final_Type( Image^ ) do
                    Dither_Range( Center_X, Center_Y, Outer_Color, Center_Color, Count, Compression );
              End; {Case}
             { Release the palette }
              My_Result := Palette_Semaphore.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Release_Fast error', My_Result );
                   {$EndIf}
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

    Procedure Image_Dither_Ellipse( Image: Pointer; Center_Color, Outer_Color, Background, Compression: LongInt );
      Const
        Title = 'Image_Dither_Ellipse';
      Var
        Center_X,
        Center_Y: Integer_Type;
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
        My_Result: Integer_Type;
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
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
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

    Procedure Image_Draw_Rectangle( Image: Pointer; Left, Top, Right, Bottom, Color: LongInt );
      Const
        Title = 'Image_Draw_Rectangle';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Rectangle( Left, Top, Right, Bottom, Color )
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
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Start starting' );
       {$EndIf}
        Filling.Start( My_Result );
        Filling.Old_Error_Code := My_Result;
       { Set the return code }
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
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Finish starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Filling.Finish;
        My_Result := Filling.Get_Error_Code;
       {$Else}
        Filling.Finish( My_Result );
       {$EndIf} {FP}
        Filling.Old_Error_Code := My_Result;
       { Set the return code }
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

    Function Fill_Set_Color( Var Filling: Filler_Type; Color: LongInt ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Set_Color starting' );
       {$EndIf}
        Filling.Old_Error_Code := Filling.Set_Fill_Color( Color );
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

    Function Fill_Get_Color( Var Filling: Filler_Type ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Color: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Fill_Get_Color starting' );
       {$EndIf}
        Color := Filling.Get_Fill_Color;
       { Set the return value }
        Fill_Get_Color := Color;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Fill_Get_Color finished, result is', Color );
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

(**************************************

  Function:  Image copy.

    As previously defined.

***************************************)

    Function Image_Copy( Bitmap: Pointer ): Pointer;
      Const
        Title = 'Image_Copy';
      Var
        Data: Pointer;
        Amount: LongInt;
        My_Result: Integer_Type;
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
                  Error_Dialog( 'Images8.' + Title + ' Reserve_Fast error', My_Result );
                 {$EndIf}
                  Image_Copy := Nil;
                  Exit;
                End;
           { Create the new image }
            Data := Image_Create( X_Area, Y_Area );
           { Copy the image }
            Amount := X_Area * Y_Area;
            If Data <> Nil
              then
                Begin
                  Move( Image_Area^, Final_Type( Data^ ).Image_Area^, Amount );
                End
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
                  Error_Dialog( 'Images8.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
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
      Const
        Title = 'Image_Shrink';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Shrink( Width, Height )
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
        My_Result: Integer_Type;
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
              Error_Dialog( 'Images8.Screen_Clear: Screen.Clear_Screen error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Get_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Get_Image( Column, Row, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return value }
        Screen_Get_Image := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Get_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Screen exchange image.

    As previously defined.

***************************************)

    Function Screen_Exchange_Image( Image: Pointer; Left, Top: LongInt ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Exchange_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Exchange_Image( Left, Top, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return value }
        Screen_Exchange_Image := My_Result = 0;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Put_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Put_Image( Left, Top, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return value }
        Screen_Put_Image := My_Result = 0;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Set_Image starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Screen^.Set_Image( Left, Top, Final_Type( Image^ ) )
          else
            My_Result := Invalid_Block;
       { Set the return value }
        Screen_Set_Image := My_Result = 0;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Screen_Set_Image finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen plot pixel.

    As previously defined.

***************************************)

    Procedure Screen_Plot_Pixel( Left, Top, Color: LongInt );
      Const
        Title = 'Screen_Plot_Pixel';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Screen^.Plot_Pixel( Left, Top, Color );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Plot_Pixel error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Plot_Pixel error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw line.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Line( X1, Y1, X2, Y2, Color: LongInt );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Line starting' );
       {$EndIf}
        Screen^.Internal_Draw_Line( X1, Y1, X2, Y2, Color );
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen horizontal line.

    As previously defined.

***************************************)

    Procedure Screen_Horizontal_Line( Left, Top, Right, Color: LongInt );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Horizontal_Line starting' );
       {$EndIf}
        My_Result := Screen^.Draw_Horizontal_Line( Left, Top, Right, Color );
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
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
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Fill_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Graphic mode.

    As previously defined.

***************************************)

    Function Graphic_Mode( Graph_Colors: Graph_Colors_Range; Extra: LongInt ): Boolean;
      Const
        Title = 'Graphic_Mode';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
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
        Case Graph_Colors of
          Low_Colors:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Attempting Low_Colors mode' );
             {$EndIf}
              My_Result := CGA_Graphic_Mode;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': CGA_Graphic_Mode result is', My_Result );
             {$EndIf}
              In_Graphics_Mode := My_Result = 0;
              Red := Cga_Red;
              Grey := Cga_Grey;
              Gray := Cga_Grey;
              Cyan := Cga_Cyan;
              Blue := Cga_Blue;
              Clear := Cga_Clear;
              White := Cga_White;
              Black := Cga_Black;
              Green := Cga_Green;
              Brown := Cga_Brown;
              Violet := Cga_Magenta;
              Yellow := Cga_Yellow;
              Orange := Cga_Orange;
              Magenta := Cga_Magenta;
              Dark_Grey := Cga_Dark_Grey;
              Dark_Gray := Cga_Dark_Grey;
              Light_Red := Cga_Light_Red;
              Light_Grey := Cga_Light_Grey;
              Light_Gray := Cga_Light_Grey;
              Light_Cyan := Cga_Light_Cyan;
              Light_Blue := Cga_Light_Blue;
              Light_Green := Cga_Light_Green;
              Light_Magenta := Cga_Light_Magenta;
              X_Asp := CGA_XAsp;
              Y_Asp := CGA_YAsp;
              Maximum_X := Cga_Max_X;
              Maximum_Y := Cga_Max_Y;
             {$IfNDef FreePascal}
              Internal_Restore_Mode := CGA_Restore_Mode;
             {$Else}
              Internal_Restore_Mode := @CGA_Restore_Mode;
             {$EndIf}
              Dithering := True;
              My_Result := Dither_Chart.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Dither_Chart.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Images8.' + Title + ': Dither_Chart.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Graphic_Mode := False;
                    Exit;
                  End;
              Dither_Chart.Info[ Clear ] := CGA_Dither_Clear;
              Dither_Chart.Info[ White ] := CGA_Dither_White;
              Dither_Chart.Info[ Cyan ] := CGA_Dither_Cyan;
              Dither_Chart.Info[ Black ] := CGA_Dither_Black;
              Dither_Chart.Info[ Magenta ] := CGA_Dither_Magenta;
              Dither_Chart.Info[ Red ] := CGA_Dither_Red;
              Dither_Chart.Info[ Blue ] := CGA_Dither_Blue;
              Dither_Chart.Info[ Light_Cyan ] := CGA_Dither_Light_Cyan;
              Dither_Chart.Info[ Light_Grey ] := CGA_Dither_Light_Grey;
              Dither_Chart.Info[ Grey ] := CGA_Dither_Grey;
              Dither_Chart.Info[ Light_Magenta ] := CGA_Dither_Light_Magenta;
              Dither_Chart.Info[ Light_Red ] := CGA_Dither_Light_Red;
              Dither_Chart.Info[ Light_Blue ] := CGA_Dither_Cyan;
              Dither_Chart.Info[ Light_Green ] := CGA_Dither_Cyan;
              Dither_Chart.Info[ Green ] := CGA_Dither_Cyan;
              Dither_Chart.Info[ Light_Green ] := CGA_Dither_Light_Cyan;
              Dither_Chart.Info[ Brown ] := CGA_Dither_Brown;
              Dither_Chart.Info[ Yellow ] := CGA_Dither_White;
              Dither_Chart.Info[ Orange ] := CGA_Dither_White;
              My_Result := Dither_Chart.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Dither_Chart.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'Images8.' + Title + ': Dither_Chart.Release_Fast error', My_Result );
                   {$EndIf}
                  End;
            End;
          Medium_Colors:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Attempting Medium_Colors mode' );
             {$EndIf}
              My_Result := Ega_Graphic_Mode;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': EGA_Graphic_Mode result is', My_Result );
             {$EndIf}
              In_Graphics_Mode := My_Result = 0;
              Red := Ega_Red;
              Grey := Ega_Grey;
              Gray := Ega_Grey;
              Cyan := Ega_Cyan;
              Blue := Ega_Blue;
              Clear := Ega_Clear;
              White := Ega_White;
              Black := Ega_Black;
              Green := Ega_Green;
              Brown := Ega_Brown;
              Violet := Ega_Magenta;
              Yellow := Ega_Yellow;
              Orange := Ega_Orange;
              Magenta := Ega_Magenta;
              Dark_Grey := Ega_Dark_Grey;
              Dark_Gray := Ega_Dark_Grey;
              Light_Red := Ega_Light_Red;
              Light_Grey := Ega_Light_Grey;
              Light_Gray := Ega_Light_Grey;
              Light_Cyan := Ega_Light_Cyan;
              Light_Blue := Ega_Light_Blue;
              Light_Green := Ega_Light_Green;
              Light_Magenta := Ega_Light_Magenta;
              X_Asp := Ega_XAsp;
              Y_Asp := Ega_YAsp;
              Maximum_X := Ega_Max_X;
              Maximum_Y := Ega_Max_Y;
             {$IfNDef FreePascal}
              Internal_Restore_Mode := Ega_Restore_Mode;
             {$Else}
              Internal_Restore_Mode := @Ega_Restore_Mode;
             {$EndIf}
              Dithering := False;
            End;
          High_Colors:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Attempting High_Colors mode' );
             {$EndIf}
              My_Result := VGA_Graphic_Mode( False );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': VGA_Graphic_Mode result is', My_Result );
             {$EndIf}
              In_Graphics_Mode := My_Result = 0;
              Red := Vga_Red;
              Grey := Vga_Grey;
              Gray := Vga_Grey;
              Cyan := Vga_Cyan;
              Blue := Vga_Blue;
              Clear := Vga_Clear;
              White := Vga_White;
              Black := Vga_Black;
              Green := Vga_Green;
              Brown := Vga_Brown;
              Violet := Vga_Magenta;
              Yellow := Vga_Yellow;
              Orange := Vga_Orange;
              Magenta := Vga_Magenta;
              Dark_Grey := Vga_Dark_Grey;
              Dark_Gray := Vga_Dark_Grey;
              Light_Red := Vga_Light_Red;
              Light_Grey := Vga_Light_Grey;
              Light_Gray := Vga_Light_Grey;
              Light_Cyan := Vga_Light_Cyan;
              Light_Blue := Vga_Light_Blue;
              Light_Green := Vga_Light_Green;
              Light_Magenta := Vga_Light_Magenta;
              X_Asp := Vga_XAsp;
              Y_Asp := Vga_YAsp;
              Maximum_X := Vga_Max_X;
              Maximum_Y := Vga_Max_Y;
             {$IfNDef FreePascal}
              Internal_Restore_Mode := Vga_Restore_Mode;
             {$Else}
              Internal_Restore_Mode := @Vga_Restore_Mode;
             {$EndIf}
              Dithering := False;
            End;
          VESA_Colors:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Attempting VESA_Colors mode' );
             {$EndIf}
              My_Result := VESA_Graphic_Mode( False );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': VESA_Graphic_Mode result is', My_Result );
             {$EndIf}
              In_Graphics_Mode := My_Result = 0;
              Red := VESA_Red;
              Grey := VESA_Grey;
              Gray := VESA_Grey;
              Cyan := VESA_Cyan;
              Blue := VESA_Blue;
              Clear := VESA_Clear;
              White := VESA_White;
              Black := VESA_Black;
              Green := VESA_Green;
              Brown := VESA_Brown;
              Violet := VESA_Magenta;
              Yellow := VESA_Yellow;
              Orange := VESA_Orange;
              Magenta := VESA_Magenta;
              Dark_Grey := VESA_Dark_Grey;
              Dark_Gray := VESA_Dark_Grey;
              Light_Red := VESA_Light_Red;
              Light_Grey := VESA_Light_Grey;
              Light_Gray := VESA_Light_Grey;
              Light_Cyan := VESA_Light_Cyan;
              Light_Blue := VESA_Light_Blue;
              Light_Green := VESA_Light_Green;
              Light_Magenta := VESA_Light_Magenta;
              X_Asp := VESA_XAsp;
              Y_Asp := VESA_YAsp;
              Maximum_X := VESA_Max_X;
              Maximum_Y := VESA_Max_Y;
             {$IfNDef FreePascal}
              Internal_Restore_Mode := VESA_Restore_Mode;
             {$Else}
              Internal_Restore_Mode := @VESA_Restore_Mode;
             {$EndIf}
              Dithering := False;
            End;
          else
            In_Graphics_Mode := False;
        End; { Case }
        Graphic_Mode := In_Graphics_Mode;
       {$IfNDef MSDOS}
        If In_Graphics_Mode
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Attempting Update_Screen' );
             {$EndIf}
              Update_Screen( Update_Immediate );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Finished Update_Screen successfully' );
             {$EndIf}
            End;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', In_Graphics_Mode );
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
        My_Result := Internal_Restore_Mode(); { This is a FreePascal bug }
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

    Function Image_Substitute_Color( Image: Pointer; Colors: Byte_Set; New_Color: LongInt ): Boolean;
      Const
        Title = 'Image_Substitute_Color';
      Var
        Amount,
        Indexer: Word_Type;
        My_Result: Integer_Type;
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
                      Error_Dialog( 'Images8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Image_Substitute_Color := False;
                      Exit;
                    End;
               { Perform the color substitution }
                Amount := X_Area * Y_Area;
               { 64 bit version of old FreePascal compilers has For-To passing bug }
               {$IfDef FreePascal}
                Indexer := 0;
                While Indexer <= 255 do
                  Begin
                    If Indexer in Colors
                      then
                        Substitute( Image_Area^, Amount, Indexer, New_Color );
                    Inc( Indexer );
                  End;
               {$Else}
                For Indexer := 0 to 255 do
                  If Indexer in Colors
                    then
                      Substitute( Image_Area^, Amount, Indexer, New_Color );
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
                      Error_Dialog( 'Images8.' + Title + ': Release_Fast error', My_Result );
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
       { Set the return value }
        Image_Substitute_Color := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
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
        New_Image: Final_Pointer_Type;
        Old_Image: Final_Pointer_Type absolute Previous_Frame;
        Total_Size: Word_Type;
        My_Result: Integer_Type;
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
                    Error_Dialog( 'Images8.' + Title + ': Old_Image.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Image_Create_Matte := Nil;
                    Exit;
                  End;
             { Create the matte }
              If ( New_Image^.X_Area = Old_Image^.X_Area ) and ( New_Image^.Y_Area = Old_Image^.Y_Area )
                then
                  Begin
                    Total_Size := New_Image^.X_Area * New_Image^.Y_Area;
                    Matte8( New_Image^.Image_Area^, Old_Image^.Image_Area^, Total_Size, Clear );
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
                    Error_Dialog( 'Images8.' + Title + ': Old_Image.Release_Fast error', My_Result );
                   {$EndIf}
                  End;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
            End;
       { Set the return value }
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

    Procedure Screen_Draw_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Screen_Draw_Ellipse';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Draw the ellipse }
        Screen^.Internal_Draw_Ellipse( CX, CY, X_Radius, Y_Radius, Color );
       { Release the screen }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw circle.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Circle( X, Y: LongInt; Radius: Word; Color: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Circle starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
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

    Function Image_Put_Character( Image: Pointer; X, Y: LongInt; Character: Char; Color: LongInt ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Put_Character starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Put_Character( X, Y, Character, Color )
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

    Function Image_Put_String( Image: Pointer; X, Y: LongInt; Sentence: String; Color: LongInt ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Put_String starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Put_String( X, Y, Sentence, Color )
          else
            My_Result := Invalid_Block;
       { Set the return value }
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

    Procedure Image_Draw_Bezier_Spline( Image: Pointer; E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color: LongInt );
      Const
        Title = 'Image_Draw_Bezier_Spline';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color )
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

    Procedure Screen_Draw_Elliptical_Arc( CX, CY: LongInt; Start_Angle, End_Angle, X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Screen_Draw_Elliptical_Arc';
      Var
        My_Result: Integer_Type;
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
       { Lock the structure }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Draw the Arc }
        Screen^.Internal_Draw_Ellipical_Arc( CX, CY, Start_Angle, End_Angle, X_Radius, Y_Radius, Color );
       { Release the structure }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw bezier spline.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color: LongInt );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Bezier_Spline starting' );
       {$EndIf}
        Screen^.Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color );
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Bezier_Spline finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw arc.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Arc( CX, CY: LongInt; Start_Angle, End_Angle, Radius: Word; Color: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Arc starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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
        My_Result: Integer_Type;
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

    Procedure Image_Plot_3D_Pixel( Image: Pointer; X, Y, Depth, Color: LongInt );
      Const
        Title = 'Image_Plot_3D_Pixel';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Plot_3D_Pixel( X, Y, Depth, Color )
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

    Function Image_Get_3D_Pixel( Image: Pointer; X, Y: LongInt; Var Depth: Integer ): LongInt;
      Const
        Title = 'Image_Get_3D_Pixel';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            Image_Get_3D_Pixel := Final_Type( Image^ ).Get_3D_Pixel( X, Y, Depth )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid block error' );
             {$EndIf}
              Image_Get_3D_Pixel := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Image draw 3-D line.

    As previously defined.

***************************************)

    Procedure Image_Draw_3D_Line( Image: Pointer; X1, Y1, Z1, X2, Y2, Z2, Color: LongInt );
      Const
        Title = 'Image_Draw_3D_Line';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2, Color )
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

    Procedure Image_Draw_3D_Ellipse( Image: Pointer; CX, CY, CZ: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_3D_Ellipse';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Ellipse( Cx, Cy, Cz, X_Radius, Y_Radius, Color )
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

    Procedure Image_Draw_3D_Circle( Image: Pointer; X, Y, Z: LongInt; Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_3D_Circle';
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Ellipse( X, Y, Z, Radius, Y_Radius, Color )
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

    Procedure Image_Draw_3D_Elliptical_Arc( Image: Pointer; CX, CY, CZ: LongInt; Start_Angle,
                                            End_Angle, X_Radius, Y_Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_3D_Elliptical_Arc';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Elliptical_Arc( CX, CY, CZ, Start_Angle, End_Angle,
                                                                      X_Radius, Y_Radius, Color )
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

    Procedure Image_Draw_3D_Arc( Image: Pointer; CX, CY, CZ: LongInt; Start_Angle, End_Angle, Radius: Word; Color: LongInt );
      Const
        Title = 'Image_Draw_3D_Arc';
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Elliptical_Arc( CX, CY, CZ, Start_Angle, End_Angle,
                                                                      Radius, Y_Radius, Color )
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
                                           C2_X, C2_Y, Depth, Color: LongInt );
      Const
        Title = 'Image_Draw_3D_Bezier_Spline';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image )
          then
            My_Result := Final_Type( Image^ ).Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                                     C2_X, C2_Y, Depth, Color )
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

    Procedure Image_Put_3D_Image( Image: Pointer; Left, Top, Depth: LongInt; New_Image: Pointer );
      Const
        Title = 'Image_Put_3D_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, title + ' starting' );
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

    Procedure Screen_Draw_Filled_Ellipse( CX, CY: LongInt; X_Radius, Y_Radius: Word; Color: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Ellipse starting' );
       {$EndIf}
        Screen^.Draw_Filled_Ellipse( CX, CY, X_Radius, Y_Radius, Color );
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Ellipse finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen draw filled circle.

    As previously defined.

***************************************)

    Procedure Screen_Draw_Filled_Circle( X, Y: LongInt; Radius: Word; Color: LongInt );
      Var
        Y_Radius: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Circle starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
        Screen^.Draw_Filled_Ellipse( X, Y, Radius, Y_Radius, Color );
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Circle finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Screen draw filled Rectangle.

    As previously defined.

*************************************************)

    Procedure Screen_Draw_Filled_Rectangle( X1, Y1, X2, Y2, Color: LongInt );
      Var
        My_Y,
        Temporary: LongInt;
        My_Result: Integer_Type;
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
             { Swap the values }
              Temporary := X1;
              X1 := X2;
              X2 := Temporary;
            End;
       { 64 bit version of old FreePascal compilers has For-To passing bug }
       {$IfDef FreePascal}
        My_Y := Y1;
        While My_Y <= Y2 do
          Begin
            If My_Y > 0
              then
                My_Result := Screen^.Draw_Horizontal_Line( X1, My_Y, X2, Color );
            Inc( My_Y );
          End;
       {$Else}
        For My_Y := Y1 to Y2 do
          If My_Y > 0
            then
              My_Result := Screen^.Draw_Horizontal_Line( X1, My_Y, X2, Color );
       {$EndIf}
       {$IfNDef MSDOS}
        Update_Screen( Update_Immediate );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Draw_Filled_Rectangle finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Image draw filled 3-D ellipse.

    As previously defined.

*************************************************)

    Procedure Image_Draw_Filled_3D_Ellipse( Image: Pointer; X, Y, Z: LongInt;
                                            X_Radius, Y_Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_3D_Ellipse';
      Var
        My_Result: Integer_Type;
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

    Procedure Image_Draw_Filled_3D_Circle( Image: Pointer; X, Y, Z: LongInt; Radius: Word; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_Filled_3D_Circle';
      Var
        Y_Radius: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Y_Radius := Round( Radius * ( X_Asp / Y_Asp ) );
       {$Else}
        Y_Radius := ( Radius * X_Asp ) div Y_Asp;
       {$EndIf}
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

    Procedure Image_Draw_3D_Filled_Rectangle( Image: Pointer; X1, Y1, Z, X2, Y2: LongInt; Var Filling: Filler_Type );
      Const
        Title = 'Image_Draw_3D_Filled_Rectangle';
      Var
        My_Result: Integer_Type;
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
      Var
       {$IfDef MSDOS}
        The_Registers: Registers;
       {$Else}
        HWheel,
        VWheel: Integer;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Query_Pointer starting' );
       {$EndIf}
       {$IfDef MSDOS}
        The_Registers.AX := 3;
        Intr( $33, The_Registers );
        X := The_Registers.CX;
        Y := The_Registers.DX;
        Button1 := ( The_Registers.BX and 1 ) <> 0;
        Button2 := ( The_Registers.BX and 2 ) <> 0;
       {$Else}
        Get_Pointer_Information( X, Y, Button1, Button2, Button3, HWheel, VWheel );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Screen_Query_Pointer finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen fade to color.

    As previously defined.

***************************************)

    Procedure Screen_Fade_To_Color( Time, Color: LongInt );
      Const
        Title = 'Screen_Fade_To_Color';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the palette }
        My_Result := Palette_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Fade the screen }
        My_Result := Screen^.Fade_Screen_To_Color( Time, Color );
       { Release the palette }
        My_Result := Palette_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Screen reverse fade.

    As previously defined.

***************************************)

    Procedure Screen_Reverse_Fade( Time: LongInt );
      Const
        Title = 'Screen_Reverse_Fade';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the palette }
        My_Result := Palette_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Fade the screen }
        My_Result := Screen^.Reverse_Screen_Fade( Time );
       { Release the palette }
        My_Result := Palette_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Reset palette.

    As previously defined.

***************************************)

    Procedure Reset_Palette( Adaptive: Boolean );
      Const
        Title = 'Reset_Palette';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the palette }
        My_Result := Palette_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Change the palette }
        My_Result := Screen^.Set_The_Palette( Adaptive );
       { Release the palette }
        My_Result := Palette_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Seperate color.

    As previously defined.

***************************************)

    Procedure Seperate_Color( Color: LongInt; Var Red, Blue, Green: Byte );
     {$IfDef FreePascal} Pascal; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color starting' );
       {$EndIf}
        My_Result := Screen^.Seperate_Color( Color, Red, Blue, Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Seperate color 2.

    As previously defined.

***************************************)

    Procedure Seperate_Color2( Color: LongInt; Var Colors: Color_Type );
     {$IfDef FreePascal} Pascal; {$EndIf}
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color starting' );
       {$EndIf}
        My_Result := Screen^.Seperate_Color( Color, Colors.Red, Colors.Blue, Colors.Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal Map Color.

    As previously defined.

***************************************)

    Function Internal_Map_Color( Red, Blue, Green: Byte ): LongInt;
     {$IfDef FreePascal} Pascal; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Map_Color starting' );
       {$EndIf}
        Internal_Map_Color := Screen^.Internal_Map_Color( Red, Blue, Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Map_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map Color.

    As previously defined.

***************************************)

    Function Map_Color( Red, Blue, Green: Byte ): Word;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color starting' );
       {$EndIf}
        Map_Color := Screen^.Map_Color( Red, Blue, Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Find color.

    As previously defined.

***************************************)

    Function Find_Color( Color: Word ): Word;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Find_Color starting' );
       {$EndIf}
        Find_Color := Screen^.Find_Color( Color );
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

(*************************************************

  Function:  Filler type - Get error code.

    This method must be overwritten as most of the
    code no longer uses the old semaphore object
    routines and the errors won't be properly
    passed back if it isn't overwritten.

*************************************************)

    Function Filler_Type.Get_Error_Code: Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
        Get_Error_Code := Old_Error_Code;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Palette reserve.

    As previously defined.

***************************************)

    Function Palette_Reserve: Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Reserve starting' );
       {$EndIf}
        My_Result := Palette_Semaphore.Reserve_Fast;
       { Set the return code }
        Palette_Reserve := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Palette_Reserve finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Palette release.

    As previously defined.

***************************************)

    Function Palette_Release: Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Palette_Release starting' );
       {$EndIf}
        My_Result := Palette_Semaphore.Release_Fast;
       { Set the return code }
        Palette_Release := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Palette_Release finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Name Window.

    As previously defined.

***************************************)

    Procedure Name_Window( New_Title, New_Name: String );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Name_Window starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Internal_Name_Window( New_Title, New_Name );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Name_Window finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Map color word.

    As previously defined.

***************************************)

    Function Map_Color_Word( Red, Blue, Green: Word ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color_Word starting' );
       {$EndIf}
        Map_Color_Word := Screen^.Map_Color( Hi( Red ), Hi( Blue ), Hi( Green ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Color_Word finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Seperate color word.

    As previously defined.

***************************************)

    Procedure Seperate_Color_Word( Color: LongInt; Var Red, Blue, Green: Word );
      Var
        My_Result: LongInt;
        Start_Red,
        Start_Blue,
        Start_Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Seperate_Color_Word starting' );
       {$EndIf}
        My_Result := Screen^.Seperate_Color( Color, Start_Red, Start_Blue, Start_Green );
        Red := Start_Red shl 8;
        Blue := Start_Blue shl 8;
        Green := Start_Green shl 8;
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

    Procedure Exit_Procedure; Far;
      Const
        Title = 'Exit_Procedure';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef PTrace}
        WriteOut( 'Images8.' + Title + ' starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Restore the old exit procedure }
        ExitProc := My_Old_Exit_Procedure;
       { Shut down the image stack }
       {$IfDef FreePascal}
        Image_Stack.Finish;
        My_Result := Image_Stack.Get_Error_Code;
       {$Else}
        Image_Stack.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Stack.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Image_Stack.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       { Shut down the screen stack }
       {$IfDef FreePascal}
        Screen_Stack.Finish;
        My_Result := Screen_Stack.Get_Error_Code;
       {$Else}
        Screen_Stack.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen_Stack.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Screen_Stack.Finish error', My_Result );
             {$EndIf}
            End;
       { Shut down the palette semaphore }
       {$IfDef FreePascal}
        Palette_Semaphore.Finish;
        My_Result := Palette_Semaphore.Get_Error_Code;
       {$Else}
        Palette_Semaphore.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Semaphore.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Images8.' + Title + ': Palette_Semaphore.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Images8.' + Title + ' finished' );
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
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize unit variables }
        Red := 0;
        Grey := 0;
        Gray := 0;
        Cyan := 0;
        Blue := 0;
        Clear := 0;
        White := 0;
        Black := 0;
        Green := 0;
        Brown := 0;
        Violet := 0;
        Yellow := 0;
        Orange := 0;
        Magenta := 0;
        Dark_Grey := 0;
        Dark_Gray := 0;
        Light_Red := 0;
        Light_Grey := 0;
        Light_Gray := 0;
        Light_Cyan := 0;
        Light_Blue := 0;
        Light_Green := 0;
        Light_Magenta := 0;
        X_Asp := 0;
        Y_Asp := 1;
        In_Graphics_Mode := False;
        Update_Immediate := True;
        Image_Stack.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Image_Stack.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Images8.Initialize: Image_Stack.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Start the screen stack }
        Screen_Stack.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Screen_Stack.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Images8.Initialize: Screen_Stack.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Start the palette semaphore }
        Palette_Semaphore.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Palette_Semaphore.Start/Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Images8.Initialize: Palette_Semaphore.Start/Initialize error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Put the new exit procedure in the exit chain }
        My_Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Initialize finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up trace file if necessary.
    Initialize everything.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Images8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Images8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Images8 started' );
   {$EndIf}
  End.


