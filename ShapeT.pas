(*****************************************************************************

  Shape TrueColor
    Unit version 2.0

  This unit is designed to assist in building objects.

  Purpose:
    Contains common shapes used in constructing objects.

  How it works:
    Various routines contain differing methods to make shapes.

  Features:
    Thread safe on a unit level.

  Limitations:
    Currently speed is the biggest limitation.

  Versions:
    1.00 - Original version.
    1.01 - Updated code for tracing.
    1.02 - Updated code to use new faster core routines.
    2.00 - Updated code for domes & bowls.

  Authors:
    Paul Renaud - 2018-2022.

  Dedication:
    To my father Ray.

  Compilers:
    Virtual Pascal versions 2.1
    Free Pascal versions 2+
    Delphi versions 4+
    Speed Pascal/2 versions 1.5+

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

Unit ShapeT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      Dim3DT,
      FastMath,
      MiscBase;

(***************************************

  Function:  Adjust Polygon.

    This function sets up the polygon
    for the texture.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Adjust_Polygon( Var Structure: Structure_Type; New_Polygon,
                             Texture: LongInt; Gouraud, Glow: Boolean ): LongInt;

(***************************************

  Function:  Adjust Polygon All.

    This function sets up the polygon
    for the texture.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Adjust_Polygon_All( Var Structure: Structure_Type; New_Polygon, Texture: LongInt;
                                 X1, Y1, X2, Y2, X3, Y3, X4, Y4: Word; Gouraud: Boolean ): LongInt;

(***************************************

  Function:  Make Dome.

    This function builds a dome type
    structure out of polygons around the
    center axis point.  If wrap is true,
    the texture will be wrapped all
    around the dome.  The function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Make_Dome( Var Structure: Structure_Type; Center: Point_3D_Type;
                        Width, Depth, Height: Real_Type; Attribute, Color, Texture: LongInt;
                        Rotation_Angle, TTop, TBottom: Word; Bottom, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make dome 2.

    This function builds a dome type
    structure out of polygons about the
    center axis point.  If Wrap is true,
    the texture will be wrapped all
    around the dome. This function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Make_Dome2( Var Structure: Structure_Type; X, Y, Z, Width, Depth, Height: Real_Type;
                         Attribute, Color, Texture: LongInt; Rotation_Angle, TTop, TBottom: Word;
                         Bottom, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make vertical cylinder.

    This function makes a vertical
    cylinder about the center axis line.
    If using textures, the texture is
    wrapped around the cylinder.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Make_Vertical_Cylinder( Var Structure: Structure_Type; Bottom_Width, Bottom_Depth, Top_Width, Top_Depth,
                                     Height: Real_Type; Rotation_Angle: Word; Make_Top, Make_Bottom: Boolean;
                                     Attribute, Color, Texture: LongInt ): LongInt;

(***************************************

  Function:  Make (Vertical) cylinder.

    This function makes a vertical
    cylinder about the given
    coordinates.  If using textures, the
    texture is wrapped around the
    cylinder.  This function returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Make_V_Cylinder( Var Structure: Structure_Type; X, Z, Bottom_Width, Bottom_Depth, Top_Width,
                              Top_Depth, Top, Bottom: Real_Type; Rotation_Angle: Word; Attribute, Color, Side_Texture,
                              End_Texture: LongInt; TTop, TBottom: Word; Make_Top, Make_Bottom, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make Horizontal cylinder.

    This function makes a horizontal
    cylinder about the given
    coordinates.  If using  textures,
    the texture is wrapped around the
    cylinder.  This function returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Make_H_Cylinder( Var Structure: Structure_Type; Y, Z, Left_Height, Left_Depth, Right_Height, Right_Depth,
                              Left, Right: Real_Type; Rotation_Angle, TLeft, TRight: Word; Attribute, Color, Side_Texture,
                              End_Texture: LongInt; Make_Left, Make_Right, Wrap: Boolean ): LongInt;

(*************************************************

  Function:  Make Half Horizontal cylinder.

    This function makes the top half of a
    horiziontal cylinder about the given
    coordinates.  If using textures, the texture
    is wrapped around the cylinder.  This function
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Make_Half_H_Cylinder( Var Structure: Structure_Type; Y, Z, Left_Height, Left_Depth, Right_Height, Right_Depth,
                                   Left, Right: Real_Type; Rotation_Angle: Word; Attribute, Color, Side_Texture,
                                   End_Texture: LongInt; Make_Left, Make_Right, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make vertical branches.

    This function makes branches about
    the origin vertical line.  If using
    textures, a texture is assigned to
    the branch.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Make_Vertical_Branches( Var Structure: Structure_Type; Bottom_Width, Top_Width, Bottom, Top: Real_Type;
                                     Rotation_Angle: Word; Color, Texture: LongInt; Constant: Boolean ): LongInt;

(***************************************

  Function:  Make Block.

    This function makes a block about
    the center origin point.  The
    texture is wrapped about the block.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Make_Block( Var Structure: Structure_Type; Bottom_Width, Bottom_Depth, Top_Width,
                         Top_Depth, Height: Real_Type; Make_Top, Make_Bottom: Boolean;
                         Attribute, Color, Side_Texture, Top_Texture, Bottom_Texture: LongInt ): LongInt;

(***************************************

  Function:  Make Brick.

    This function makes a brick with the
    given coordinates.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Make_Brick( Var Structure: Structure_Type; Left, Right, Top, Bottom, Front, Back: Real_Type;
                         Make_Top, Make_Bottom, Wrap: Boolean; Attribute, Color, Texture: LongInt ): LongInt;

(***************************************

  Function:  Make Cylinder Wall.

    This function makes a cylinder about
    the given vertical line.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Make_Cylinder_Wall( Var Structure: Structure_Type; X, Z, Top, Bottom, Outside_Top_Width, Outside_Top_Depth,
                                 Outside_Bottom_Width, Outside_Bottom_Depth, Inside_Top_Width, Inside_Top_Depth,
                                 Inside_Bottom_Width, Inside_Bottom_Depth: Real_Type; Attribute, Color,
                                 Inside_Texture, Outside_Texture, End_Texture: LongInt; Rotation_Angle: Word;
                                 Make_Top, Make_Bottom, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make Cube.

    This function makes a Cube with the
    given coordinates.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Make_Cube( Var Structure: Structure_Type; Left, Right, Top, Bottom, Front, Back: Real_Type;
                        Wrap: Boolean; Color, Texture, Attribute: LongInt; TTop, TBottom: Word ): LongInt;

(***************************************

  Function:  Make Bowl.

    This function builds a bowl type
    structure out of polygons around the
    center axis point.  The function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Make_Bowl( Var Structure: Structure_Type; X, Y, Z, Width, Depth, Height: Real_Type; Attribute,
                        Color, Texture: LongInt; Rotation_Angle, TTop, TBottom: Word; Top, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make Vertical Cylinder 2.

    This function makes a vertical
    cylinder about the given vertical
    line.  If using textures, the
    texture is wrapped around the
    cylinder.  This function returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Make_V_Cylinder2( Var Structure: Structure_Type; Top, Bottom: Point_3D_Type;
                               Top_Width, Top_Depth, Bottom_Width, Bottom_Depth: Real_Type;
                               Attribute, Color, Side_Texture, End_Texture: LongInt;
                               Rotation_Angle, TTop, TBottom: Word;
                               Make_Top, Make_Bottom, Wrap: Boolean ): LongInt;

(***************************************

  Function:  Make Sphere.

    This function builds a sphere type
    structure of polygons around the
    center axis point if a texture is
    supplied, it is wrapped around the
    sphere structure from the back.
    This function returns zero if
    successful, otherwise an error code.

***************************************)

    Function Make_Sphere( Var Structure: Structure_Type; X, Y, Z, Width, Depth, Height: Real_Type;
                          Attribute, Color, Texture: LongInt; Rotation_Angle: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      DimCore,
      DimPlygn,
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ImagesT;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Adjust Polygon.

    As previously defined.

***************************************)

    Function Adjust_Polygon( Var Structure: Structure_Type; New_Polygon,
                             Texture: LongInt; Gouraud, Glow: Boolean ): LongInt;
      Const
        Title = 'Adjust_Polygon';
      Var
        My_Result: LongInt;
        Style: Shade_Style_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Texture >= 0
          then
            Begin
             { Set the new texture }
              My_Result := Structure.Polygons.Set_Texture( New_Polygon, Texture );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Texture error', My_Result );
                   {$EndIf}
                    Adjust_Polygon := My_Result;
                    Exit;
                  End;
             { Set the shading style }
              If Glow
                then
                  Style := Constant_Mapping
                else
                  If Gouraud
                    then
                      Style := Gouraud_Mapping
                    else
                      Style := Flat_Mapping;
            End
          else
            Begin
             { Set the shading style }
              If Glow
                then
                  Style := Constant_Shading
                else
                  If Gouraud
                    then
                      Style := Gouraud_Shading
                    else
                      Style := Flat_Shading;
            End;
       { Set style }
        My_Result := Structure.Polygons.Set_Shading_Style( New_Polygon, Style );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Shading_Style error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Adjust_Polygon := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Adjust Polygon All.

    As previously defined.

***************************************)

    Function Adjust_Polygon_All( Var Structure: Structure_Type; New_Polygon, Texture: LongInt;
                                 X1, Y1, X2, Y2, X3, Y3, X4, Y4: Word; Gouraud: Boolean ): LongInt;
      Const
        Title = 'Adjust_Polygon_All';
      Var
        My_Result: LongInt;
        Style: Shade_Style_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Texture >= 0
          then
            Begin
             { Determine shading style }
              If Gouraud
                then
                  Style := Gouraud_Mapping
                else
                  Style := Flat_Mapping;
             { Make texture mapped }
              My_Result := Structure.Polygons.Set_Shading_Style( New_Polygon, Style );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Shading_Style error', My_Result );
                   {$EndIf}
                    Adjust_Polygon_All := My_Result;
                    Exit;
                  End;
             { Set the new texture }
              My_Result := Structure.Polygons.Set_Texture( New_Polygon, Texture );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Texture error', My_Result );
                   {$EndIf}
                    Adjust_Polygon_All := My_Result;
                    Exit;
                  End;
             { Set the vertex texture coordinates }
              My_Result := Structure.Polygons.Set_Texture_Coordinates_All( New_Polygon, X1, Y1, X2, Y2, X3, Y3, X4, Y4 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Texture_Coordinates_All error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
             { Determine shading style }
              If Gouraud
                then
                  Style := Gouraud_Shading
                else
                  Style := Flat_Shading;
             { Make shading style }
              My_Result := Structure.Polygons.Set_Shading_Style( New_Polygon, Style );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Shading_Style error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Adjust_Polygon_All := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Dome.

    As previously defined.

***************************************)

    Function Make_Dome( Var Structure: Structure_Type; Center: Point_3D_Type;
                        Width, Depth, Height: Real_Type; Attribute, Color, Texture: LongInt;
                        Rotation_Angle, TTop, TBottom: Word; Bottom, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_Dome';
      Var
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check values }
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Make the sphere using faster routine }
        Make_Dome := Structure.Make_Dome( Center, Width, Depth, Height, Style, Color, Texture,
                                          Rotation_Angle, TTop, TBottom, Is_Solid, Is_Traversable, Wrap, Bottom );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Dome 2.

    As previously defined.

***************************************)

    Function Make_Dome2( Var Structure: Structure_Type; X, Y, Z, Width, Depth, Height: Real_Type;
                         Attribute, Color, Texture: LongInt;
                         Rotation_Angle, TTop, TBottom: Word; Bottom, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_Dome2';
      Var
        Center: Point_3D_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the point }
        Center.X := X;
        Center.Y := Y;
        Center.Z := Z;
        Center.W := Float_Zero;
       { Check values }
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Make the sphere using faster routine }
        Make_Dome2 := Structure.Make_Dome( Center, Width, Depth, Height, Style, Color, Texture,
                                           Rotation_Angle, TTop, TBottom, Is_Solid, Is_Traversable, Wrap, Bottom );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  Make vertical cylinder.

    As previously defined.

***************************************)

    Function Make_Vertical_Cylinder( Var Structure: Structure_Type; Bottom_Width, Bottom_Depth, Top_Width,
                                     Top_Depth, Height: Real_Type; Rotation_Angle: Word;
                                     Make_Top, Make_Bottom: Boolean; Attribute, Color, Texture: LongInt ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Make_Vertical_Cylinder';
      Var
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Draw the cylinder using faster routine }
        Make_Vertical_Cylinder := Structure.Make_Vertical_Cylinder( Float_Zero, Float_Zero, Bottom_Width, Bottom_Depth,
                                                                    Top_Width, Top_Depth, Height, Float_Zero, Color, Texture,
                                                                    -1, $0, $FFFF, Rotation_Angle, Style, Is_Solid,
                                                                    Is_Traversable, Make_Top, Make_Bottom, True );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make vertical branches.

    As prevously defined.

***************************************)

    Function Make_Vertical_Branches( Var Structure: Structure_Type; Bottom_Width, Top_Width, Bottom, Top: Real_Type;
                                     Rotation_Angle: Word; Color, Texture: LongInt; Constant: Boolean ): LongInt;
      Const
        Title = 'Make_Vertical_Branches';
      Var
        X1,
        X2,
        Z1,
        Z2,
        Old_Sine,
        Old_Cosine,
        Cylinder_Top,
        Top_Half_Depth,
        Top_Half_Width,
        Cylinder_Bottom,
        Bottom_Half_Width: Real_Type;
        Sides,
        Modifier,
        My_Result,
        Identifier,
        New_Polygon: LongInt;
        Style: Shade_Style_Type;
        Use_Texture: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set variables }
        My_Result := 0;
       { Set up the style }
        Use_Texture := Texture >= 0;
        If Constant
          then
            Begin
              If Use_Texture
                then
                  Style := Constant_Mapping
                else
                  Style := Constant_Shading;
              Modifier := Not_Solid or Two_Sides or Constant_Shade;
            End
          else
            Begin
              If Use_Texture
                then
                  Style := Flat_Mapping
                else
                  Style := Flat_Shading;
              Modifier := Not_Solid or Two_Sides;
            End;
       { Get the identifier }
        Identifier := Structure.Identification;
       { Perform Calculations }
        Top_Half_Depth := Top_Width * 0.5;
        Top_Half_Width := Top_Width * 0.5;
        Bottom_Half_Width := Bottom_Width * 0.5;
        Cylinder_Top := Top;
        Cylinder_Bottom := Bottom;
       { Go around the cylinder and make the panels }
        Sides := 0;
        While ( Sides < 180 ) and ( My_Result = 0 ) do
          Begin
           { Do the polygon calculations }
            Get_Sine_Cosine_Real( Sides, Old_Sine, Old_Cosine );
           { Do calculations for Cylinder sides }
            X1 := Old_Sine * Top_Half_Width;
            Z1 := Old_Cosine * Top_Half_Depth;
            X2 := Old_Sine * Bottom_Half_Width;
            Z2 := Old_Cosine * Bottom_Half_Width;
            My_Result := Add_Object_Polygon( Structure, Identifier,
                                             -X1, Cylinder_Top, -Z1,
                                             X1, Cylinder_Top, Z1,
                                             X2, Cylinder_Bottom, Z2,
                                             -X2, Cylinder_Bottom, -Z2,
                                             Color, Modifier, New_Polygon );
            If My_Result = 0
              then
                Begin
                 { Make texture mapped }
                  My_Result := Structure.Polygons.Set_Shading_Style( New_Polygon, Style );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Set_Shading_Style error', My_Result );
                       {$EndIf}
                      End;
                 { Make texture mapped }
                  If Use_Texture and ( My_Result = 0 )
                    then
                      Begin
                       { Set the new texture }
                        My_Result := Structure.Polygons.Set_Texture( New_Polygon, Texture );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': Set_Texture error', My_Result );
                             {$EndIf}
                            End;
                      End;
                End;
           { Get ready for the next branch }
            Inc( Sides, Rotation_Angle );
          End;
       { Update Radius }
        X1 := Structure.Compute_Radius;
       { Set the return code }
        Make_Vertical_Branches := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Block.

    As previously defined.

***************************************)

    Function Make_Block( Var Structure: Structure_Type; Bottom_Width, Bottom_Depth,
                         Top_Width, Top_Depth, Height: Real_Type; Make_Top, Make_Bottom: Boolean;
                         Attribute, Color, Side_Texture, Top_Texture, Bottom_Texture: LongInt ): LongInt;
      Const
        Title = 'Make_Block';
      Var
        Top,
        Bottom,
        Top_Half_Depth,
        Top_Half_Width,
        Bottom_Half_Depth,
        Bottom_Half_Width: Real_Type;
        Modifier,
        My_Result,
        Identifier,
        New_Number: LongInt;
        Part1,
        Part2,
        Part3,
        Part4: Word;
        Glow: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the identifier }
        Identifier := Structure.Identification;
       { Perform Calculations }
        Top_Half_Depth := Top_Depth * 0.5;
        Top_Half_Width := Top_Width * 0.5;
        Bottom_Half_Depth := Bottom_Depth * 0.5;
        Bottom_Half_Width := Bottom_Width * 0.5;
        Top := Height;
        Bottom := 0.0;
        Modifier := Attribute or Single_Side;
        Glow := ( Constant_Shade and Attribute ) <> 0;
       { Calculate texture coordinates to wrap texture around cylinder }
        Part1 := $3FFF;
        Part2 := $7FFF;
        Part3 := $BFFF;
        Part4 := $FFFF;
       { Make Front }
        My_Result := Add_Object_Polygon( Structure, Identifier,
                                         -Top_Half_Width, Top, -Top_Half_Depth,
                                         Top_Half_Width, Top, -Top_Half_Depth,
                                         Bottom_Half_Width, Bottom, -Bottom_Half_Depth,
                                         -Bottom_Half_Width, Bottom, -Bottom_Half_Depth,
                                         Color, Modifier, New_Number );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
             {$EndIf}
              Make_Block := My_Result;
              Exit;
            End;
       { If adding a texture... }
        If Side_Texture >= 0
          then
            Begin
             { Make texture mapped }
              My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture,
                                               0, 0, 0, $FFFF, Part1, $FFFF, Part1, 0, False );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                   {$EndIf}
                    Make_Block := My_Result;
                    Exit;
                  End;
            End;
       { Make Right }
        My_Result := Add_Object_Polygon( Structure, Identifier,
                                         Top_Half_Width, Top, -Top_Half_Depth,
                                         Top_Half_Width, Top, Top_Half_Depth,
                                         Bottom_Half_Width, Bottom, Bottom_Half_Depth,
                                         Bottom_Half_Width, Bottom, -Bottom_Half_Depth,
                                         Color, Modifier, New_Number );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
             {$EndIf}
              Make_Block := My_Result;
              Exit;
            End;
       { If adding a texture... }
        If Side_Texture >= 0
          then
            Begin
             { Make texture mapped }
              My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture,
                                               Part1, 0, Part1, $FFFF, Part2, $FFFF, Part2, 0, False );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                   {$EndIf}
                    Make_Block := My_Result;
                    Exit;
                  End;
            End;
       { Make Back }
        My_Result := Add_Object_Polygon( Structure, Identifier,
                                         Top_Half_Width, Top, Top_Half_Depth,
                                         -Top_Half_Width, Top, Top_Half_Depth,
                                         -Bottom_Half_Width, Bottom, Bottom_Half_Depth,
                                         Bottom_Half_Width, Bottom, Bottom_Half_Depth,
                                         Color, Modifier, New_Number );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
             {$EndIf}
              Make_Block := My_Result;
              Exit;
            End;
       { If adding a texture... }
        If Side_Texture >= 0
          then
            Begin
             { Make texture mapped }
              My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture,
                                               Part2, 0, Part2, $FFFF, Part3, $FFFF, Part3, 0, False );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                   {$EndIf}
                    Make_Block := My_Result;
                    Exit;
                  End;
            End;
       { Make Left }
        My_Result := Add_Object_Polygon( Structure, Identifier,
                                         -Top_Half_Width, Top, Top_Half_Depth,
                                         -Top_Half_Width, Top, -Top_Half_Depth,
                                         -Bottom_Half_Width, Bottom, -Bottom_Half_Depth,
                                         -Bottom_Half_Width, Bottom, Bottom_Half_Depth,
                                         Color, Modifier, New_Number );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
             {$EndIf}
              Make_Block := My_Result;
              Exit;
            End;
       { If adding a texture... }
        If Side_Texture >= 0
          then
            Begin
             { Make texture mapped }
              My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture,
                                               Part3, 0, Part3, $FFFF, Part4, $FFFF, Part4, 0, False );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                   {$EndIf}
                    Make_Block := My_Result;
                    Exit;
                  End;
            End;
       { If making a top... }
        If Make_Top
          then
            Begin
             { Make top }
              My_Result := Add_Object_Polygon( Structure, Identifier,
                                               Top_Half_Width, Top, Top_Half_Depth,
                                               Top_Half_Width, Top, -Top_Half_Depth,
                                               -Top_Half_Width, Top, -Top_Half_Depth,
                                               -Top_Half_Width, Top, Top_Half_Depth,
                                               Color, Modifier, New_Number );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                   {$EndIf}
                    Make_Block := My_Result;
                    Exit;
                  End;
              If Top_Texture >= 0
                then
                  Begin
                    My_Result := Adjust_Polygon( Structure, New_Number, Top_Texture, False, Glow );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon error', My_Result );
                         {$EndIf}
                          Make_Block := My_Result;
                          Exit;
                        End;
                  End;
            End;
       { If making a bottom... }
        If Make_Bottom
          then
            Begin
             { Make bottom }
              My_Result := Add_Object_Polygon( Structure, Identifier,
                                               Bottom_Half_Width, Bottom, Bottom_Half_Depth,
                                               -Bottom_Half_Width, Bottom, Bottom_Half_Depth,
                                               -Bottom_Half_Width, Bottom, -Bottom_Half_Depth,
                                               Bottom_Half_Width, Bottom, -Bottom_Half_Depth,
                                               Color, Modifier, New_Number );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                   {$EndIf}
                    Make_Block := My_Result;
                    Exit;
                  End;
              If Bottom_Texture >= 0
                then
                  Begin
                    My_Result := Adjust_Polygon( Structure, New_Number, Bottom_Texture, False, Glow );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon error', My_Result );
                         {$EndIf}
                          Make_Block := My_Result;
                          Exit;
                        End;
                  End;
            End;
       { Update Radius }
        Top := Structure.Compute_Radius;
       { Set the result }
        Make_Block := Structure.Update_Normals;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Brick.

    As previously defined.

***************************************)

    Function Make_Brick( Var Structure: Structure_Type; Left, Right, Top, Bottom, Front, Back: Real_Type;
                         Make_Top, Make_Bottom, Wrap: Boolean; Attribute, Color, Texture: LongInt ): LongInt;
      Const
        Title = 'Make_Brick';
      Var
        My_Result: Integer_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check values }
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Make the brick using faster routine }
        My_Result := Structure.Make_Cube( Left, Right, Top, Bottom, Front, Back, Color, Texture,
                                          Style, Is_Solid, Is_Traversable, Make_Top, Make_Bottom, Wrap );
       { Set the return value }
        Make_Brick := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Cylinder wall.

    As previously defined.

***************************************)

    Function Make_Cylinder_Wall( Var Structure: Structure_Type; X, Z, Top, Bottom, Outside_Top_Width, Outside_Top_Depth,
                                 Outside_Bottom_Width, Outside_Bottom_Depth, Inside_Top_Width, Inside_Top_Depth,
                                 Inside_Bottom_Width, Inside_Bottom_Depth: Real_Type; Attribute, Color,
                                 Inside_Texture, Outside_Texture, End_Texture: LongInt; Rotation_Angle: Word;
                                 Make_Top, Make_Bottom, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_Cylinder_Wall';
      Var
        X1,
        X2,
        X3,
        X4,
        X5,
        X6,
        X7,
        X8,
        Z1,
        Z2,
        Z3,
        Z4,
        Z5,
        Z6,
        Z7,
        Z8,
        Old_Sine,
        Side_Sine,
        Old_Cosine,
        Side_Cosine,
        Inside_Top_Half_Depth,
        Inside_Top_Half_Width,
        Outside_Top_Half_Depth,
        Outside_Top_Half_Width,
        Inside_Bottom_Half_Depth,
        Inside_Bottom_Half_Width,
        Outside_Bottom_Half_Depth,
        Outside_Bottom_Half_Width: Real_Type;
        Sides,
        My_Result,
        Identifier,
        New_Polygon: LongInt;
        Text_X1,
        Text_X2,
        Text_Adjustment: Word;
        Glow,
        Smooth: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the identifier }
        Identifier := Structure.Identification;
       { Perform Calculations }
        Outside_Top_Half_Depth := Outside_Top_Depth * 0.5;
        Outside_Top_Half_Width := Outside_Top_Width * 0.5;
        Outside_Bottom_Half_Depth := Outside_Bottom_Depth * 0.5;
        Outside_Bottom_Half_Width := Outside_Bottom_Width * 0.5;
        Inside_Top_Half_Depth := Inside_Top_Depth * 0.5;
        Inside_Top_Half_Width := Inside_Top_Width * 0.5;
        Inside_Bottom_Half_Depth := Inside_Bottom_Depth * 0.5;
        Inside_Bottom_Half_Width := Inside_Bottom_Width * 0.5;
       { Calculate texture coordinates to wrap texture around cylinder }
        Text_X1 := $FFFF;
        Text_Adjustment := $FFFF div ( 360 div Rotation_Angle );
        Text_X2 := Word( $FFFF - Text_Adjustment );
       { Go around the cylinder and make the panels }
        Sides := 0;
        Smooth := ( Attribute and Gouraud_Shade ) <> 0;
        Glow := ( Constant_Shade and Attribute ) <> 0;
        Get_Sine_Cosine_Real( Sides, Old_Sine, Old_Cosine );
       { Do initial calculations }
        X1 := Old_Sine * Outside_Top_Half_Width;
        Z1 := Old_Cosine * Outside_Top_Half_Depth;
        X3 := Old_Sine * Outside_Bottom_Half_Width;
        Z3 := Old_Cosine * Outside_Bottom_Half_Depth;
        X5 := Old_Sine * Inside_Top_Half_Width;
        Z5 := Old_Cosine * Inside_Top_Half_Depth;
        X7 := Old_Sine * Inside_Bottom_Half_Width;
        Z7 := Old_Cosine * Inside_Bottom_Half_Depth;
       { Start the loop }
        While Sides < 360 do
          Begin
           { Do the polygon calculations }
            Inc( Sides, Rotation_Angle );
            Get_Sine_Cosine_Real( Sides, Side_Sine, Side_Cosine );
           { Do calculations for Cylinder outside }
            X2 := Side_Sine * Outside_Top_Half_Width;
            Z2 := Side_Cosine * Outside_Top_Half_Depth;
            X4 := Side_Sine * Outside_Bottom_Half_Width;
            Z4 := Side_Cosine * Outside_Bottom_Half_Depth;
           { Do calculations for Cylinder inside }
            X6 := Side_Sine * Inside_Top_Half_Width;
            Z6 := Side_Cosine * Inside_Top_Half_Depth;
            X8 := Side_Sine * Inside_Bottom_Half_Width;
            Z8 := Side_Cosine * Inside_Bottom_Half_Depth;
           { Outside polygons }
            My_Result := Add_Object_Polygon( Structure, Identifier,
                                             X + X1, Top, Z + Z1,
                                             X + X3, Bottom, Z + Z3,
                                             X + X4, Bottom, Z + Z4,
                                             X + X2, Top, Z + Z2,
                                             Color, Attribute, New_Polygon );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                 {$EndIf}
                  Make_Cylinder_Wall := My_Result;
                  Exit;
                End;
           { If adding a texture... }
            If Outside_Texture >= 0
              then
                Begin
                 { Make texture mapped }
                  If Wrap
                    then
                      My_Result := Adjust_Polygon_All( Structure, New_Polygon, Outside_Texture,
                                                       Text_X1, 0, Text_X2, 0, Text_X2, $FFFF, Text_X1, $FFFF, Smooth )
                    else
                      My_Result := Adjust_Polygon_All( Structure, New_Polygon, Outside_Texture,
                                                       $FFFF, 0, 0, 0, 0, $FFFF, $FFFF, $FFFF, Smooth );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                       {$EndIf}
                        Make_Cylinder_Wall := My_Result;
                        Exit;
                      End;
                End;

           { Can further modify the polygon here }

           { Inside Polygon }
            My_Result := Add_Object_Polygon( Structure, Identifier,
                                             X + X6, Top, Z + Z6,
                                             X + X8, Bottom, Z + Z8,
                                             X + X7, Bottom, Z + Z7,
                                             X + X5, Top, Z + Z5,
                                             Color, Attribute, New_Polygon );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                 {$EndIf}
                  Make_Cylinder_Wall := My_Result;
                  Exit;
                End;
           { If adding a texture... }
            If Inside_Texture >= 0
              then
                Begin
                 { Make texture mapped }
                  If Wrap
                    then
                      My_Result := Adjust_Polygon_All( Structure, New_Polygon, Inside_Texture,
                                                       Text_X2, 0, Text_X1, 0, Text_X1, $FFFF, Text_X2, $FFFF, Smooth )
                    else
                      My_Result := Adjust_Polygon_All( Structure, New_Polygon, Inside_Texture,
                                                       $FFFF, 0, 0, 0, 0, $FFFF, $FFFF, $FFFF, Smooth );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                       {$EndIf}
                        Make_Cylinder_Wall := My_Result;
                        Exit;
                      End;
                End;

           { Can further modify the polygon here }

           { Add top }
            If Make_Top
              then
                Begin
                  My_Result := Add_Object_Polygon( Structure, Identifier,
                                                   X + X1, Top, Z + Z1,
                                                   X + X2, Top, Z + Z2,
                                                   X + X6, Top, Z + Z6,
                                                   X + X5, Top, Z + Z5,
                                                   Color, Single_Side, New_Polygon );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                       {$EndIf}
                        Make_Cylinder_Wall := My_Result;
                        Exit;
                      End;
                  If End_Texture >= 0
                    then
                      Begin
                        My_Result := Adjust_Polygon( Structure, New_Polygon, End_Texture, False, Glow );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon error', My_Result );
                             {$EndIf}
                              Make_Cylinder_Wall := My_Result;
                              Exit;
                            End;
                      End;
                 { Can further modify the polygon here }
                End;
           { Add bottom }
            If Make_Bottom
              then
                Begin
                  My_Result := Add_Object_Polygon( Structure, Identifier,
                                                   X + X4, Bottom, Z + Z4,
                                                   X + X3, Bottom, Z + Z3,
                                                   X + X7, Bottom, Z + Z7,
                                                   X + X8, Bottom, Z + Z8,
                                                   Color, Single_Side, New_Polygon );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                       {$EndIf}
                        Make_Cylinder_Wall := My_Result;
                        Exit;
                      End;
                  If End_Texture >= 0
                    then
                      Begin
                        My_Result := Adjust_Polygon( Structure, New_Polygon, End_Texture, False, Glow );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon error', My_Result );
                             {$EndIf}
                              Make_Cylinder_Wall := My_Result;
                              Exit;
                            End;
                      End;
                 { Can further modify the polygon here }
                End;
           { Update the texture coordinates for next panel }
            Text_X1 := Text_X2;
            Text_X2 := Word( Text_X2 - Text_Adjustment );
           { Switch for next polygon }
            Old_Sine := Side_Sine;
            Old_Cosine := Side_Cosine;
           { Save for the next round }
            X1 := X2;
            Z1 := Z2;
            X3 := X4;
            Z3 := Z4;
            X5 := X6;
            Z5 := Z6;
            X7 := X8;
            Z7 := Z8;
          End;
       { Update Radius }
        X1 := Structure.Compute_Radius;
       { Set the result }
        Make_Cylinder_Wall := Structure.Update_Normals;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make vertical cylinder.

    As previously defined.

***************************************)

    Function Make_V_Cylinder( Var Structure: Structure_Type; X, Z, Bottom_Width, Bottom_Depth, Top_Width, Top_Depth,
                              Top, Bottom: Real_Type; Rotation_Angle: Word; Attribute, Color, Side_Texture,
                              End_Texture: LongInt; TTop, TBottom: Word; Make_Top, Make_Bottom, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_V_Cylinder';
      Var
        My_Result: Integer_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check values }
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        If Side_Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Draw the cylinder }
        My_Result := Structure.Make_Vertical_Cylinder( X, Z, Bottom_Width, Bottom_Depth, Top_Width, Top_Depth, Top, Bottom,
                                                       Color, Side_Texture, End_Texture, TTop, TBottom, Rotation_Angle,
                                                       Style, Is_Solid, Is_Traversable, Make_Top, Make_Bottom, True );
       { Set return code }
        Make_V_Cylinder := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Horizontal Cylinder.

    As previously defined.

***************************************)

    Function Make_H_Cylinder( Var Structure: Structure_Type; Y, Z, Left_Height, Left_Depth, Right_Height, Right_Depth,
                              Left, Right: Real_Type; Rotation_Angle, TLeft, TRight: Word; Attribute, Color,
                              Side_Texture, End_Texture: LongInt; Make_Left, Make_Right, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_H_Cylinder';
      Var
        Y1,
        Y2,
        Y3,
        Y4,
        Z1,
        Z2,
        Z3,
        Z4,
        Old_Sine,
        Side_Sine,
        Old_Cosine,
        Side_Cosine,
        Left_Half_Depth,
        Right_Half_Depth,
        Left_Half_Height,
        Right_Half_Height: Real_Type;
        Sides,
        My_Result,
        Identifier,
        New_Number,
        End_Attribute: LongInt;
        Text_X1,
        Text_X2,
        Text_Adjustment: Word;
        Smooth: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the identifier }
        Identifier := Structure.Identification;
       { Perform Calculations }
        Left_Half_Depth := Left_Depth * 0.5;
        Left_Half_Height := Left_Height * 0.5;
        Right_Half_Depth := Right_Depth * 0.5;
        Right_Half_Height := Right_Height * 0.5;
       { Calculate texture coordinates to wrap texture around cylinder }
        Text_X1 := $FFFF;
        Text_Adjustment := $FFFF div ( 360 div Rotation_Angle );
        Text_X2 := Word( $FFFF - Text_Adjustment );
       { Go around the cylinder and make the panels }
        Sides := 0;
        Smooth := ( Attribute and Gouraud_Shade ) <> 0;
        End_Attribute := Attribute and ( Not Gouraud_Shade );
        Get_Sine_Cosine_Real( Sides, Old_Sine, Old_Cosine );
       { Make the initial coordinates }
        Y1 := Old_Sine * Left_Half_Height;
        Z1 := Old_Cosine * Left_Half_Depth;
        Y3 := Old_Sine * Right_Half_Height;
        Z3 := Old_Cosine * Right_Half_Depth;
       { Start the loop }
        While Sides < 360 do
          Begin
           { Do the polygon calculations }
            Inc( Sides, Rotation_Angle );
            Get_Sine_Cosine_Real( Sides, Side_Sine, Side_Cosine );
           { Do calculations for Cylinder sides }
            Y2 := Side_Sine * Left_Half_Height;
            Z2 := Side_Cosine * Left_Half_Depth;
            Y4 := Side_Sine * Right_Half_Height;
            Z4 := Side_Cosine * Right_Half_Depth;
           { Side polygons }
            My_Result := Add_Object_Polygon( Structure, Identifier,
                                             Left, Y + Y1, Z + Z1,
                                             Right, Y + Y3, Z + Z3,
                                             Right, Y + Y4, Z + Z4,
                                             Left, Y+ Y2, Z + Z2,
                                             Color, Attribute, New_Number );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                 {$EndIf}
                  Make_H_Cylinder := My_Result;
                  Exit;
                End;
           { If adding a texture... }
            If Side_Texture >= 0
              then
                Begin
                 { Make texture mapped }
                  If Wrap
                    then
                      My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture, Text_X1, TLeft,
                                                       Text_X2, TLeft, Text_X2, TRight, Text_X1, TRight, Smooth )
                    else
                      My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture, $FFFF, TLeft,
                                                       $0, TLeft, $0, TRight, $FFFF, TRight, Smooth );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                       {$EndIf}
                        Make_H_Cylinder := My_Result;
                        Exit;
                      End;
                End;

           { Can further modify the polygon here }

           { Add Left }
            If Make_Left
              then
                Begin
                  My_Result := Add_Object_Triangle( Structure, Identifier,
                                                    Left, Y + Y1, Z + Z1,
                                                    Left, Y + Y2, Z + Z2,
                                                    Left, Y, Z,
                                                    Color, End_Attribute, New_Number );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Triangle error', My_Result );
                       {$EndIf}
                        Make_H_Cylinder := My_Result;
                        Exit;
                      End;
                  If End_Texture >= 0
                    then
                      Begin
                        My_Result := Adjust_Polygon_All( Structure, New_Number, End_Texture,
                                                         $FFFF, $FFFF, $7FFF, $0, $0, $FFFF, 0, 0, False );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                             {$EndIf}
                              Make_H_Cylinder := My_Result;
                              Exit;
                            End;
                      End;

                 { Can modify the triangle here }

                End;
           { Add Right }
            If Make_Right
              then
                Begin
                  My_Result := Add_Object_Triangle( Structure, Identifier,
                                                    Right, Y + Y4, Z + Z4,
                                                    Right, Y + Y3, Z + Z3,
                                                    Right, Y, Z,
                                                    Color, End_Attribute, New_Number );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Triangle error', My_Result );
                       {$EndIf}
                        Make_H_Cylinder := My_Result;
                        Exit;
                      End;
                  If End_Texture >= 0
                    then
                      Begin
                        My_Result := Adjust_Polygon_All( Structure, New_Number, End_Texture,
                                                         $FFFF, $FFFF, $7FFF, $0, $0, $FFFF, 0, 0, False );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                             {$EndIf}
                              Make_H_Cylinder := My_Result;
                              Exit;
                            End;
                      End;

                 { Can modify the triangle here }

                End;
           { Update the texture coordinates for next panel }
            Text_X1 := Text_X2;
            Text_X2 := Word( Text_X2 - Text_Adjustment );
           { Update coordinates for next panel }
            Y1 := Y2;
            Z1 := Z2;
            Y3 := Y4;
            Z3 := Z4;
           { Switch for next polygon }
            Old_Sine := Side_Sine;
            Old_Cosine := Side_Cosine;
          End;
       { Update Radius }
        Y1 := Structure.Compute_Radius;
       { Set the result }
        Make_H_Cylinder := Structure.Update_Normals;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Make Half Horizontal Cylinder.

    As previously defined.

*************************************************)

    Function Make_Half_H_Cylinder( Var Structure: Structure_Type; Y, Z, Left_Height, Left_Depth, Right_Height, Right_Depth,
                                   Left, Right: Real_Type; Rotation_Angle: Word; Attribute, Color, Side_Texture,
                                   End_Texture: LongInt; Make_Left, Make_Right, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_Half_H_Cylinder';
      Var
        Y1,
        Y2,
        Y3,
        Y4,
        Z1,
        Z2,
        Z3,
        Z4,
        Old_Sine,
        Side_Sine,
        Old_Cosine,
        Side_Cosine,
        Left_Half_Depth,
        Right_Half_Depth,
        Left_Half_Height,
        Right_Half_Height: Real_Type;
        Sides,
        My_Result,
        Identifier,
        New_Number,
        End_Attribute: LongInt;
        Text_X1,
        Text_X2,
        Text_Adjustment: Word;
        Smooth: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the identifier }
        Identifier := Structure.Identification;
       { Perform Calculations }
        Left_Half_Depth := Left_Depth * 0.5;
        Left_Half_Height := Left_Height * 0.5;
        Right_Half_Depth := Right_Depth * 0.5;
        Right_Half_Height := Right_Height * 0.5;
       { Calculate texture coordinates to wrap texture around cylinder }
        Text_X1 := $FFFF;
        Text_Adjustment := $FFFF div ( 180 div Rotation_Angle );
        Text_X2 := Word( $FFFF - Text_Adjustment );
       { Go around the cylinder and make the panels }
        Sides := 0;
        Smooth := ( Attribute and Gouraud_Shade ) <> 0;
        End_Attribute := Attribute and ( Not Gouraud_Shade );
        Get_Sine_Cosine_Real( Sides, Old_Sine, Old_Cosine );
       { Make the initial coordinates }
        Y1 := Old_Sine * Left_Half_Height;
        Z1 := Old_Cosine * Left_Half_Depth;
        Y3 := Old_Sine * Right_Half_Height;
        Z3 := Old_Cosine * Right_Half_Depth;
       { Start the loop }
        While Sides < 180 do
          Begin
           { Do the polygon calculations }
            Inc( Sides, Rotation_Angle );
            Get_Sine_Cosine_Real( Sides, Side_Sine, Side_Cosine );
           { Do calculations for Cylinder sides }
            Y2 := Side_Sine * Left_Half_Height;
            Z2 := Side_Cosine * Left_Half_Depth;
            Y4 := Side_Sine * Right_Half_Height;
            Z4 := Side_Cosine * Right_Half_Depth;
           { Side polygons }
            My_Result := Add_Object_Polygon( Structure, Identifier,
                                             Left, Y + Y1, Z + Z1,
                                             Right, Y + Y3, Z + Z3,
                                             Right, Y + Y4, Z + Z4,
                                             Left, Y+ Y2, Z + Z2,
                                             Color, Attribute, New_Number );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Polygon error', My_Result );
                 {$EndIf}
                  Make_Half_H_Cylinder := My_Result;
                  Exit;
                End;
           { If adding a texture... }
            If Side_Texture >= 0
              then
                Begin
                 { Make texture mapped }
                  If Wrap
                    then
                      My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture,
                                                       Text_X1, 0, Text_X2, 0, Text_X2, $FFFF, Text_X1, $FFFF, Smooth )
                    else
                      My_Result := Adjust_Polygon_All( Structure, New_Number, Side_Texture,
                                                       $FFFF, 0, 0, 0, 0, $FFFF, $FFFF, $FFFF, Smooth );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                       {$EndIf}
                        Make_Half_H_Cylinder := My_Result;
                        Exit;
                      End;
                End;

           { Can further modify the polygon here }

           { Add Left }
            If Make_Left
              then
                Begin
                  My_Result := Add_Object_Triangle( Structure, Identifier,
                                                    Left, Y + Y1, Z + Z1,
                                                    Left, Y + Y2, Z + Z2,
                                                    Left, Y, Z,
                                                    Color, End_Attribute, New_Number );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Triangle error', My_Result );
                       {$EndIf}
                        Make_Half_H_Cylinder := My_Result;
                        Exit;
                      End;
                  If End_Texture >= 0
                    then
                      Begin
                        My_Result := Adjust_Polygon_All( Structure, New_Number, End_Texture,
                                                         $FFFF, $FFFF, $7FFF, 0, 0, $FFFF, 0, 0, False );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                             {$EndIf}
                              Make_Half_H_Cylinder := My_Result;
                              Exit;
                            End;
                      End;

                 { Can modify the triangle here }

                End;
           { Add Right }
            If Make_Right
              then
                Begin
                  My_Result := Add_Object_Triangle( Structure, Identifier,
                                                    Right, Y + Y4, Z + Z4,
                                                    Right, Y + Y3, Z + Z3,
                                                    Right, Y, Z,
                                                    Color, End_Attribute, New_Number );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Add_Object_Triangle error', My_Result );
                       {$EndIf}
                        Make_Half_H_Cylinder := My_Result;
                        Exit;
                      End;
                  If End_Texture >= 0
                    then
                      Begin
                        My_Result := Adjust_Polygon_All( Structure, New_Number, End_Texture,
                                                         $FFFF, $FFFF, $7FFF, 0, 0, $FFFF, 0, 0, False );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Adjust_Polygon_All error', My_Result );
                             {$EndIf}
                              Make_Half_H_Cylinder := My_Result;
                              Exit;
                            End;
                      End;

                 { Can modify the triangle here }

                End;
           { Update the texture coordinates for next panel }
            Text_X1 := Text_X2;
            Text_X2 := Word( Text_X2 - Text_Adjustment );
           { Update coordinates for next panel }
            Y1 := Y2;
            Z1 := Z2;
            Y3 := Y4;
            Z3 := Z4;
           { Switch for next polygon }
            Old_Sine := Side_Sine;
            Old_Cosine := Side_Cosine;
          End;
       { Update Radius }
        Y1 := Structure.Compute_Radius;
       { Set the result }
        Make_Half_H_Cylinder := Structure.Update_Normals;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Function:  Make Cube.

    As previously defined.

***************************************)

    Function Make_Cube( Var Structure: Structure_Type; Left, Right, Top, Bottom, Front, Back: Real_Type;
                        Wrap: Boolean; Color, Texture, Attribute: LongInt; TTop, TBottom: Word ): LongInt;
      Const
        Title = 'Make_Cube';
      Var
        My_Result: Integer_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check values }
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Make the brick using faster routine }
        My_Result := Structure.Make_Cube( Left, Right, Top, Bottom, Front, Back, Color, Texture,
                                          Style, Is_Solid, Is_Traversable, True, True, Wrap );
       { Set the return value }
        Make_Cube := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Bowl.

    As previously defined.

***************************************)

    Function Make_Bowl( Var Structure: Structure_Type; X, Y, Z, Width, Depth, Height: Real_Type; Attribute,
                        Color, Texture: LongInt; Rotation_Angle, TTop, TBottom: Word; Top, Wrap: Boolean ): LongInt;
      Const
        Title = 'Make_Bowl';
      Var
        Center: Point_3D_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the point }
        Center.X := X;
        Center.Y := Y;
        Center.Z := Z;
        Center.W := Float_Zero;
       { Check values }
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Make the sphere using faster routine }
        Make_Bowl := Structure.Make_Bowl( Center, Width, Depth, Height, Style, Color, Texture,
                                          Rotation_Angle, TTop, TBottom, Is_Solid, Is_Traversable, Wrap, Top );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Vertical Cylinder 2.

    As previously defined.

***************************************)

    Function Make_V_Cylinder2( Var Structure: Structure_Type; Top, Bottom: Point_3D_Type;
                               Top_Width, Top_Depth, Bottom_Width, Bottom_Depth: Real_Type;
                               Attribute, Color, Side_Texture, End_Texture: LongInt;
                               Rotation_Angle, TTop, TBottom: Word;
                               Make_Top, Make_Bottom, Wrap: Boolean ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Make_V_Cylinder2';
      Var
        My_Result: Integer_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Side_Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Draw the cylinder }
        My_Result := Structure.Make_Vertical_Cylinder2( Top, Bottom, Top_Width, Top_Depth, Bottom_Width, Bottom_Depth,
                                                        Color, Side_Texture, End_Texture, TTop, TBottom, Rotation_Angle,
                                                        Style, Is_Solid, Is_Traversable, Make_Top, Make_Bottom, Wrap );
       { Set return code }
        Make_V_Cylinder2 := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Sphere.

    This function builds a sphere type
    structure of polygons around the
    center axis point if a texture is
    supplied, it is wrapped around the
    sphere structure from the back.
    This function returns zero if
    successful, otherwise an error code.

***************************************)

    Function Make_Sphere( Var Structure: Structure_Type; X, Y, Z, Width, Depth, Height: Real_Type;
                          Attribute, Color, Texture: LongInt; Rotation_Angle: Word ): LongInt;
      Const
        Title = 'Make_Sphere';
      Var
        Center: Point_3D_Type;
        My_Result: Integer_Type;
        Style: Shade_Style_Type;
        Is_Solid,
        Is_Traversable: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check values }
        Is_Traversable := ( Attribute and Traversable ) <> 0;
        Is_Solid := ( Attribute and Not_Solid ) = 0;
        If Texture < 0
          then
            Begin
              Style := Flat_Shading;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Shading;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Shading;
            End
          else
            Begin
              Style := Flat_Mapping;
              If ( Attribute and Constant_Shade ) <> 0
                then
                  Style := Constant_Mapping;
              If ( Attribute and Gouraud_Shade ) <> 0
                then
                  Style := Gouraud_Mapping;
            End;
       { Set up the center point }
        Center.X := X;
        Center.Y := Y;
        Center.Z := Z;
        Center.W := Float_Zero;
       { Make the sphere using faster routine }
        My_Result := Structure.Make_Polygon_Sphere( Center, Width, Depth, Height, Style, Color, Texture,
                                                    Rotation_Angle, Is_Solid, Is_Traversable, False );
       { Set the return value }
        Make_Sphere := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ShapeT.txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ShapeT initialized' );
   {$EndIf}
  End.



