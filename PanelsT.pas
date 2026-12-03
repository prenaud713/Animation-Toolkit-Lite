(*****************************************************************************

  Panels TrueColor
    Unit version 7.3

  This unit holds special routines designed to rapidly draw perspective
  corrected 3D-panels on Truecolor Z_buffered image planes.

  Purpose:
    3D graphics require very fast rendering routines to quickly produce
      images.
    This unit attempts to render the given 3D panels as quickly as possible.

  How it works:
    This unit draws panels on the given image plane by rendering them from top
      to bottom.  The panels are produced as quickly as possible to avoid any
      unnecessary delay caused by having to re-draw points already rendered.
    To increase speed, the routines are as completely self contained as
      possible.

  Features:
    As normal, image locking and unlocking is supported for multi-threading.
    Uses preinitialized variables to increase speed.
    Makes use of floating point variables and fixed point variables for the
      best compromise of speed and accuracy.
    Uses perspective correction for the best compromise of imaging accuracy
      versus speed.
    Depth shading and light-source shading supported.
    Full support for transparency in texture maps.

  Versions:
    1.00 - original version derived from Panels.
    1.10 - Altered code to use heap space for blocks.
    1.20 - Altered code to combine seperate units together.
    2.10 - Further altered code for greater stability and versitility.
    3.00 - Updated code for alpha channels and to be more self contained.
    4.00 - Updated code to take background color as parameter and removed
           unnecessary procedure.
    4.10 - Updated code to support Free Pascal compiler.
    4.20 - Updated code to use Threads unit.
    4.30 - Updated code to use Trace unit and other enhancements.
    5.00 - Updated code to use XThread system.
    5.10 - Updated code for Delphi and Windows64.
    6.00 - Updated code with additional routines to support Floating Point Z
           Values.
    6.10 - Updated code to fix elusive Multi-thread memory allocation problem.
    6.11 - updated code to eliminate internal error freezing the exit chain.
    7.00 - Eliminated unneeded routines to reduce code complexity.
    7.10 - Updated code for memory recycling to improve speed.
    7.20 - Discovered thread code now offers no speed advantage, removed
           seperate thread code.
    7.21 - Updated code for tracing.
    7.22 - Minor code changes for consistancy.
    7.30 - Updated code for consolidated sub-units.

  Authors:
    Paul Renaud - 2015-2021, 2003-1999.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    Windows (32/64)

  This software is free; you can redistribute it and/or modifyit under the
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

Unit PanelsT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
     {$IfNDef SpeedPascal}
      ImgCoreT,
     {$EndIf}
      ImagesT;

(***************************************

  Function:  Draw color outline 3-D.

    This function draws the outline of
    the given polygon on the supplied
    Z-buffered image plane using the
    given color.  It's tremendously
    useful for wireframes and such.  It
    returns zero if successful, other-
    wise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision
        floating points.

***************************************)

    Function Draw_Color_Outline_3D( Image: Pointer; Var X, Y, Z; Points: Word; Color: LongInt ): LongInt;

(***************************************

  Function:  Draw color panel 3-D.

    This function draws a color panel on
    the supplied Z-buffered image plane
    using the given color.  It doesn't
    perform depth shading which makes it
    faster then the counter-part.  It
    will be especially useful for
    objects emmiting light such as
    distant stars, fires, or windows at
    night.  It returns zero if success-
    ful, otherwise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision
        floating points.

***************************************)

    Function Draw_Color_Panel_3D( Image: Pointer; Var X, Y, Z; Points: Word; Color: LongInt ): LongInt;

(***************************************

  Function:  Draw color panel 3-D depth.

    This function draws a color panel on
    the supplied Z-buffered image plane
    using the given color taking depth
    shading into account.  The further
    away the object is, the more it will
    blend into the Shade_Table's far
    color. It returns zero if success-
    ful, otherwise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision
        floating points.

***************************************)

    Function Draw_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z; Points: Word;
                                        Color, Background_Color: LongInt ): LongInt;

(***************************************

  Function:  Draw gouraud panel 3-D.

    This function draws a gouraud shaded
    color panel on the supplied
    Z-buffered image plane using the
    given color.  It doesn't perform
    depth shading which is faster then
    it's counter-part.  It will be
    especially useful for objects
    emmiting light such as distant
    stars, fires, or windows at night.
    It returns zero if successful,
    otherwise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision
        floating points.
      Shades is an array of bytes.

***********************************************************)

    Function Draw_Gouraud_Panel_3D( Image: Pointer; Var X, Y, Z, Shades; Points: Word; Color: LongInt ): LongInt;

(*************************************************

  Function:  Draw gouraud panel 3-D depth.

    This function draws a gouraud shaded color
    panel on the supplied Z-buffered image plane
    using the given color while taking depth
    shading into account.  It returns zero if
    successful, otherwise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision floating
        points.
      Shades is an array of bytes.

*************************************************)

    Function Draw_Gouraud_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Shades; Points: Word;
                                          Color, Background_Color: LongInt ): LongInt;

(*************************************************

  Function:  Draw gouraud colored panel 3-D.

    This function draws a gouraud color panel on
    the supplied Z-buffered image plane using the
    given colors while taking depth shading into
    account. It returns zero if successful, other-
    wise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision floating
        points.
      Red, Blue and Green are arrays of bytes.

*************************************************)

    Function Draw_Gouraud_Color_Panel_3D( Image: Pointer; Var X, Y, Z, Red, Blue, Green; Points: Word ): LongInt;

(*************************************************

  Function:  Draw gouraud colored panel 3-D depth.

    This function draws a gouraud color panel on
    the supplied Z-buffered image plane using the
    given colors while taking depth shading into
    account.  It returns zero if successful,
    otherwise an error code.
      X, Y are arrays of long integers.
      Z is an array of single precision floating
        points.
      Red, Blue and Green are arrays of bytes.

*************************************************)

    Function Draw_Gouraud_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Red, Blue, Green;
                                                Points: Word; Background_Color: LongInt ): LongInt;

(*************************************************

  Function:  Draw gouraud full colored panel 3-D.

    This function draws a gouraud color panel on
    the supplied Z-buffered image plane using the
    given colors while taking depth shading into
    account.  It returns zero if successful,
    otherwise an error code.
      X, Y and Colors are arrays of long integers.
      Z is an array of single precision floating
        points.

*************************************************)

    Function Draw_Gouraud_Full_Color_Panel_3D( Image: Pointer; Var X, Y, Z, Colors; Points: Word ): LongInt;

(***********************************************************

  Function:  Draw gouraud full colored panel 3-D depth.

    This function draws a gouraud color panel on
    the supplied Z-buffered image plane using the given
    colors while taking depth shading into account.  It
    returns zero if successful, otherwise an error code.
      X, Y and Colors are arrays of long integers.
      Z is an array of single precision floating points.

***********************************************************)

    Function Draw_Gouraud_Full_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Colors; Points: Word;
                                                     Background_Color: LongInt ): LongInt;

(***************************************

  Function:  Draw texture panel 3-D.

    This function draws a texture mapped
    panel on the supplied Z-buffered
    image plane using the given texture
    map.  It doesn't perform depth
    shading and will be faster then it's
    counter-part.  It will be especially
    useful for light emmiting objects
    such as distant stars, fires, or
    windows at night.  It also can be
    used for object very close to the
    front for quicker rendering. It
    returns zero if successful, other-
    wise an error code.
      X, Y, I and J are arrays of long
        integers.
      Z is an array of single precision
        floating points.

***************************************)

    Function Draw_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, I, J; Points: Word ): LongInt;

(*************************************************

  Function:  Draw textured panel 3-D depth.

    This function draws a texture mapped panel on
    the supplied Z-buffered image plane using the
    given texture map while taking depth shading
    into account.  The further away the object is,
    the more it will blend into the Shade_Table's
    far color.  It returns zero if successful,
    otherwise an error code.
      X, Y, I and J are arrays of long integers.
      Z is an array of single precision floating
        points.

*************************************************)

    Function Draw_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, I, J;
                                          Points: Word; Background_Color: LongInt ): LongInt;

(*************************************************

  Function:  Draw shaded textured panel 3-D.

    This function draws a shaded texture mapped
    panel on the Z-buffered image plane using the
    given texture map.  It returns zero if
    successful, otherwise an error code.
      X, Y, I and J are arrays of long integers.
      Z is an array of single precision floating
        points.
      Shades is an array of bytes.

*************************************************)

    Function Draw_Shaded_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J; Points: Word ): LongInt;

(*************************************************

  Function:  Draw shaded textured panel 3-D depth.

    This function draws a shaded texture mapped
    panel on the Z-buffered image plane using the
    given texture map also taking the depth into
    consideration for shading.  It returns zero if
    successful, otherwise an error code.
      X, Y, I and J are arrays of long integers.
      Z is an array of single precision floating
        points.
      Shades is an array of bytes.

*************************************************)

    Function Draw_Shaded_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J;
                                                 Points: Word; Background_Color: LongInt ): LongInt;

(*************************************************

  Function:  Draw colored texture panel 3-D.

    This function draws a colored texture mapped
    panel on the Z-buffered image plane using the
    supplid texture map.  It returns zero if
    successful, otherwise an error code.
      X, Y, I and J are arrays of long integers.
      Z is an array of single precision floating
        points.
      Red, Blue and Green are arrays of bytes.

*************************************************)

    Function Draw_Colored_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Red,
                                            Blue, Green, I, J; Points: Word ): LongInt;

(*************************************************

  Function:  Draw colored texture panel 3-D depth.

    This function draws a colored texture mapped
    panel on the Z-buffered image plane using the
    supplid texture map and taking depth into
    consideration for shading.  It returns zero if
    successful, otherwise an error code.
      X, Y, I and J are arrays of long integers.
      Z is an array of single precision floating
        points.
      Red, Blue and Green are arrays of bytes.

*************************************************)

    Function Draw_Colored_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, Red, Blue, Green,
                                                  I, J; Points: Word; Background_Color: LongInt ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ColorBse,
      ECodes,
      ImgBaseT,
      ImgSprtT,
      PnlSort,
      PPTCrt,
      ShadesT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      TPnlTxtT;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw color outline 3-D.

    As previously defined.

***************************************)

    Function Draw_Color_Outline_3D( Image: Pointer; Var X, Y, Z; Points: Word; Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Color_Outline_3D';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        Color2: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for unnecessary color }
        If Color2.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Color_Outline_3D := 0;
              Exit;
            End;
       { Check for invalid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Color_Outline_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the outline }
        With Image_Base^ do
          Draw_Color_Outline_3D := Outline( X_Array, Y_Array, Z_Array, Points, Color2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw color Panel 3-D.

    As previously defined.

***************************************)

    Function Draw_Color_Panel_3D( Image: Pointer; Var X, Y, Z; Points: Word; Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Color_Panel_3D';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        Color2: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for unnecessary use }
        If Color2.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Color_Panel_3D := 0;
              Exit;
            End;
       { Check for invalid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Color_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Color_Panel_3D := ColorPanel( X_Array, Y_Array, Z_Array, Points, Color2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw color panel 3-D depth.

    As previously defined.

***************************************)

    Function Draw_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z; Points: Word;
                                        Color, Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Color_Panel_3D_Depth';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        Color2: Image_Element absolute Color;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Leave if rendering unnecessary }
        If Color2.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Color_Panel_3D_Depth := 0;
              Exit;
            End;
       { Check for invalid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Color_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Color_Panel_3D_Depth := ColorPanelDepth( X_Array, Y_Array, Z_Array, Points, Color2, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw Gouraud panel 3-D.

    As previously defined.

***************************************)

    Function Draw_Gouraud_Panel_3D( Image: Pointer; Var X, Y, Z, Shades; Points: Word; Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Gouraud_Panel_3D';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        S_Array: Pass_Byte_Type absolute Shades;
        Color2: Image_Element absolute Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if unnecessary }
        If Color2.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Panel_3D := 0;
              Exit;
            End;
       { Check for invalid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Gouraud_Panel_3D := GouraudPanel( X_Array, Y_Array, Z_Array, S_Array, Points, Color2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Draw Gouraud shaded panel 3-D with depth.

    As previously defined.

***********************************************************)

    Function Draw_Gouraud_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Shades; Points: Word;
                                          Color, Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Gouraud_Panel_3D_Depth';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        S_Array: Pass_Byte_Type absolute Shades;
        Color2: Image_Element absolute Color;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Exit if not necessary }
        If Color2.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Panel_3D_Depth := 0;
              Exit;
            End;
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Gouraud_Panel_3D_Depth := GouraudPanelDepth( X_Array, Y_Array, Z_Array, S_Array, Points, Color2, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Draw Gouraud colored panel 3-D.

    As previously defined.

*************************************************)

    Function Draw_Gouraud_Color_Panel_3D( Image: Pointer; Var X, Y, Z, Red, Blue, Green; Points: Word ): LongInt;
      Const
        Title = 'Draw_Gouraud_Color_Panel_3D';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Color_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Gouraud_Color_Panel_3D := GouraudColorPanel( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Draw Gouraud colored panel 3-D with depth.

    As previously defined.

***********************************************************)

    Function Draw_Gouraud_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Red, Blue, Green;
                                                Points: Word; Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Gouraud_Color_Panel_3D_Depth';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Color_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Gouraud_Color_Panel_3D_Depth := GouraudColorPanelDepth( X_Array, Y_Array, Z_Array, R_Array,
                                                                       B_Array, G_Array, Points, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Draw Gouraud full colored panel 3-D.

    As previously defined.

*************************************************)

    Function Draw_Gouraud_Full_Color_Panel_3D( Image: Pointer; Var X, Y, Z, Colors; Points: Word ): LongInt;
      Const
        Title = 'Draw_Gouraud_Full_Color_Panel_3D';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        C_Array: Pass_Integer_Type absolute Colors;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Full_Color_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Gouraud_Full_Color_Panel_3D := FullGouraudPanel( X_Array, Y_Array, C_Array, Z_Array, Points );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Draw Gouraud colored panel 3-D with depth.

    As previously defined.

***********************************************************)

    Function Draw_Gouraud_Full_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Colors; Points: Word;
                                                     Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Gouraud_Full_Color_Panel_3D_Depth';
      Var
        Image_Base: Texture_Panel_Pointer_Type absolute Image;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        C_Array: Pass_Integer_Type absolute Colors;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for invalid parameters }
        If not Valid_3D_Image( Image_Base ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Gouraud_Full_Color_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Image_Base^ do
          Draw_Gouraud_Full_Color_Panel_3D_Depth := FullGouraudPanelDepth( X_Array, Y_Array, C_Array, Z_Array, Points, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw texture panel 3-D.

    As previously defined.

***************************************)

    Function Draw_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, I, J; Points: Word ): LongInt;
      Const
        Title = 'Draw_Texture_Panel_3D';
      Var
        Base_Image: Texture_Panel_Pointer_Type absolute Image;
        Texture_Image: Image_Pointer_Type absolute Texture;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for invalid parameters }
        If not ( Valid_3D_Image( Base_Image ) and Valid_Image( Texture_Image ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Texture_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Base_Image^ do
          Draw_Texture_Panel_3D := TexturePanel( X_Array, Y_Array, I_Array, J_Array, Z_Array, Points, Texture_Image^ );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw texture panel 3-D depth.

    As previously defined.

***************************************)

    Function Draw_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, I, J;
                                          Points: Word; Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Texture_Panel_3D_Depth';
      Var
        Base_Image: Texture_Panel_Pointer_Type absolute Image;
        Texture_Image: Image_Pointer_Type absolute Texture;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameters }
        If not ( Valid_3D_Image( Base_Image ) and Valid_Image( Texture_Image ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Texture_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
       { Draw the image }
        With Base_Image^ do
          Draw_Texture_Panel_3D_Depth := TexturePanelDepth( X_Array, Y_Array, I_Array, J_Array,
                                                            Z_Array, Points, Texture_Image^, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Draw shaded texture panel 3-D.

    As previously defined.

*************************************************)

    Function Draw_Shaded_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J; Points: Word ): LongInt;
      Const
        Title = 'Draw_Shaded_Texture_Panel_3D';
      Var
        Base_Image: Texture_Panel_Pointer_Type absolute Image;
        Texture_Image: Image_Pointer_Type absolute Texture;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        S_Array: Pass_Byte_Type absolute Shades;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameters }
        If not ( Valid_3D_Image( Base_Image ) and Valid_Image( Texture_Image ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Shaded_Texture_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Base_Image^ do
          Draw_Shaded_Texture_Panel_3D := ShadedTexturePanel( X_Array, Y_Array, I_Array, J_Array,
                                                              Z_Array, S_Array, Points, Texture_Image^ );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Draw shaded texture panel 3-D depth.

    As previously defined.

*************************************************)

    Function Draw_Shaded_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J;
                                                 Points: Word; Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Shaded_Texture_Panel_3D_Depth';
      Var
        Base_Image: Texture_Panel_Pointer_Type absolute Image;
        Texture_Image: Image_Pointer_Type absolute Texture;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        S_Array: Pass_Byte_Type absolute Shades;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for invalid parameters }
        If not ( Valid_3D_Image( Base_Image ) and Valid_Image( Texture_Image ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Shaded_Texture_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Base_Image^ do
          Draw_Shaded_Texture_Panel_3D_Depth := ShadedTexturePanelDepth( X_Array, Y_Array, I_Array, J_Array, Z_Array,
                                                                         S_Array, Points, Texture_Image^, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Draw colored texture panel 3-D.

    As previously defined.

*************************************************)

    Function Draw_Colored_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Red,
                                            Blue, Green, I, J; Points: Word ): LongInt;
      Const
        Title = 'Draw_Colored_Texture_Panel_3D';
      Var
        Base_Image: Texture_Panel_Pointer_Type absolute Image;
        Texture_Image: Image_Pointer_Type absolute Texture;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for invalid parameters }
        If not ( Valid_3D_Image( Base_Image ) and Valid_Image( Texture_Image ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Colored_Texture_Panel_3D := Invalid_Parameter;
              Exit;
            End;
       { Draw the panel }
        With Base_Image^ do
          Draw_Colored_Texture_Panel_3D := ColoredTexturePanel( X_Array, Y_Array, I_Array, J_Array, Z_Array,
                                                                R_Array, B_Array, G_Array, Points, Texture_Image^ );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Draw colored texture panel 3-D depth.

    As previously defined.

*************************************************)

    Function Draw_Colored_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, Red, Blue, Green,
                                                  I, J; Points: Word; Background_Color: LongInt ): LongInt;
      Const
        Title = 'Draw_Colored_Texture_Panel_3D_Depth';
      Var
        Base_Image: Texture_Panel_Pointer_Type absolute Image;
        Texture_Image: Image_Pointer_Type absolute Texture;
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Real_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
        BGC2: Image_Element absolute Background_Color;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameters }
        If not ( Valid_3D_Image( Base_Image ) and Valid_Image( Texture_Image ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Draw_Colored_Texture_Panel_3D_Depth := Invalid_Parameter;
              Exit;
            End;
        With Base_Image^ do
          Draw_Colored_Texture_Panel_3D_Depth := ColoredTexturePanelDepth( X_Array, Y_Array, I_Array, J_Array,
                                                                           Z_Array, R_Array, B_Array, G_Array,
                                                                           Points, Texture_Image^, BGC2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit variables.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PanelsT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PanelsT initialized' );
   {$EndIf}
  End.



