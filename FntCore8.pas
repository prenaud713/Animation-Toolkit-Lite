(*****************************************************************************

  Font Core 8
    Unit version 1.44

  This unit hold a collection of objects designed to make creating a font
    easier.

  Purpose:
    This unit holds the core function needed to draw vector font characters in
    an image window.

  How it works:
    Each individual character is drawn in the window as a series of lines and
      curves or filled objects.  The unit includes the core functions needed
      to work the vector font system.
    Each character is represented by a procedure on a list of variable
    procedures.
    Each filled character uses the currently defined fill bitmap or color from
      the Images unit.  Therefore, it's best to keep the fill locked during
      use of these routines or there may be color/fill changes within the
      string.

  Features:
    All coordinates are taken in pixels from the upper left hand corner and
      proceeding downwards and rightwards as the values increase.  The X
      values represent the pixels to the right of the left side of the
      screen, while the Y values represent the pixels to the bottom of the
      top side of the window.
    Letter system is protected from font changes during use.

  Notes:
    For some reason, Free Pascal must have the Font_Draw in the heap instead
      of on the stack for the code to work in seperate threads while the
      other compilers don't have this problem.

  Versions
    1.00 - Original version derived from FontCore.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use new Semaphore routines and new Trace unit.
    1.30 - Updated code to fix SMP problem under Free Pascal.
    1.40 - Updated code for Delphi and Windows64.
    1.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.42 - Updated code for tracing.
    1.43 - Minor code changes.
    1.44 - Alteration for updated WorkCore unit.

  Authors:
    Paul Renaud - 2019-2023, 2017, 2015, 2003-2001, 1997, 1996.

  Dedication:
    To my great nephew Kreigen.

  Compiler:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal Versions 5+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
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

Unit FntCore8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef MSDOS}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      Images8,
      ImgCore8,
      ImgSprt8,
      MiscBase,
      Semaphor,
      WrkCore8;

    Const
     { Defines the maximum amount of rows }
      Max_Row_Size = 22;

     { Defines the maximum amount of columns }
      Max_Column_Size = 22;

     { Defines the range of radius allowed }
      Max_Radius_Size = 12;

    Type
     { Defines the standard system integer point type. }
      Point_Type  = packed Record
                      X_Coordinate,
                      Y_Coordinate: Integer;
                    End;

     { Defines the matrix to hold the points of the individual character. }
      Matrix_Type = packed Array[ 1 .. Max_Row_Size, 1 .. Max_Column_Size ] of Point_Type;

     { Defines the matrix to hold the radius lengths of the individual characters. }
      Radius_List = packed Array[ 1 .. Max_Radius_Size ] of Word;

     { Defines a pointer to array of procedures }
      Procedures_Pointer_Type = ^Procedures_Array_Type;

     { Defines Font draw needed to draw the characters }
      Font_Draw_Type = Object
                         Procedures: Procedures_Pointer_Type;
                         Image: Pointer;
                         Tx,
                         Ty: Radius_List;
                         Point_Matrix: Matrix_Type;
                         Data: Work_Type;
                         Color: Byte;
                         Constructor Start( Var My_Result: Integer_Type );
                         Destructor Finish;
                         Procedure Draw( Var Filler: Filler_Type );
                         Procedure Draw_Matrix_Outline;
                         Procedure Filled_Arc( Row, Column, Width, Height: Byte; Start_Degree, Finish_Degree: Word );
                         Procedure Filled_Ellipse( Row, Column, Width, Height: Byte );
                         Procedure Filled_Line( X1, Y1, X2, Y2: Byte; Var Filler: Filler_Type );
                         Procedure Filled_Point( X, Y: Byte );
                         Procedure Filled_Shape( X1, Y1, X2, Y2, X3, Y3: Byte; Var Filler: Filler_Type );
                         Procedure Initialize_Radius_And_Matrix( Var X, Y: Integer; Var X_Size, Y_Size: Word );
                         Procedure Outline_Arc( Row, Column, Width, Height: Byte; Start_Degree,
                                                Finish_Degree: Word;  Width_Thickness, Height_Thickness: Byte );
                         Procedure Outline_Ellipse( Row, Column, Width, Height, Width_Thickness, Height_Thickness: Byte );
                         Procedure Plot_Arc( X1, Y1, RX, RY: Byte; Start_Degree, Finish_Degree: Word );
                         Procedure Plot_Ellipse( X1, Y1, RX, RY: Byte );
                         Procedure Plot_Line( X1, Y1, X2, Y2: Byte );
                         Procedure Plot_Point( X, Y: Byte );
                         Procedure Update_Matrix( Var X_Size: Word );
                       End;

     { This data structure will holds the array of routines.  One routine for each defined character. }
      Procedures_Array_Type = Array[ 0 .. 255 ] of Procedure( Var Font_Draw: Font_Draw_Type; Var Filler: Filler_Type );

     { This method holds the font system }
      Font_Type = Object( Semaphore_Object_Type )
                    Internal_Procedures: Procedures_Array_Type;
                    Constructor Start( Var My_Result: Integer_Type );
                   {$IfDef FreePascal}
                    Destructor Finish;
                   {$Else}
                    Destructor Finish( Var My_Result: Integer_Type );
                   {$EndIf}
                    Function  Draw_Character( Image: Pointer; X1, Y1, X2, Y2: Integer; Character: Char;
                                              Var Filler: Filler_Type ): Integer_Type;
                    Function  Draw_String( Image: Pointer; X1, Y1, X2, Y2: Integer; Sentence: String;
                                           Var Filler: Filler_Type ): Integer_Type;
                    Procedure Internal_Initialize; virtual;
                    Function  Reinitialize: Integer_Type;
                  End;

{----------------------------------------------------------------------------}

  Implementation

   { This sets up for drawing extra Font draw. }
    {$UnDef Debug}
    {$Define noDebug}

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
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PPTCrt;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Default.

    This is the default procedure used
    to initialize the font structure in
    order to prevent an error.

***************************************)

    Procedure Default( Var Font_Draw: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Font draw type - Start.

    This method starts the font type and
    initializes the structure.

***************************************)

    Constructor Font_Draw_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Font_Draw_Type.Start';
      Var
        Row,
        Column,
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        Color := 0;
        Procedures := Nil;
        Image := Nil;
       { Initialize the values }
        For Indexer := 1 to Max_Radius_Size do
          Begin
            Tx[ Indexer ] := 0;
            Ty[ Indexer ] := 0;
          End;
       { Initialize the matrix }
        For Row := 1 to Max_Row_Size do
          For Column := 1 to Max_Column_Size do
            With Point_Matrix[ Row, Column ] do
              Begin
                X_Coordinate := 0;
                Y_Coordinate := 0;
              End;
       { Start the object }
        Data.Start;
       { Allocate the memory }
        If PPT_MaxAvail >= SizeOf( Procedures_Array_Type )
          then
            Begin
              Memory_Lock;
              New( Procedures );
              Memory_Unlock;
            End;
        If Procedures = Nil
          then
            My_Result := Out_Of_Memory;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  Font draw type - Finish.

    This method ends the font type.

***************************************)

    Destructor Font_Draw_Type.Finish;
      Const
        Title = 'Font_Draw_Type.Finish';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of the memory }
        Memory_Lock;
        Dispose( Procedures );
        Memory_Unlock;
        Procedures := Nil;
       { Finish the structure }
        Data.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Font draw type - Plot point.

    This procedure plots a single point
    in the area at X, Y.

***************************************)

    Procedure Font_Draw_Type.Plot_Point( X, Y: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Plot_Point';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Image_Plot_Pixel( Image, Point_Matrix[ X, Y ].X_Coordinate, Point_Matrix[ X, Y ].Y_Coordinate, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Font draw type - Plot line.

    This procedure plots a line from the
    coordinates defined by X1, Y1 to the
    point defined by X2, Y2.

***************************************)

    Procedure Font_Draw_Type.Plot_Line( X1, Y1, X2, Y2: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Plot_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Image_Draw_Line( Image, Point_Matrix[ X1, Y1 ].X_Coordinate, Point_Matrix[ X1, Y1 ].Y_Coordinate,
                         Point_Matrix[ X2, Y2 ].X_Coordinate, Point_Matrix[ X2, Y2 ].Y_Coordinate, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Font draw type - Plot Arc.

    This procedure plots an arc around
    the coordinate defined by X1, Y1.
    RX, RY defines the respective X
    radius and Y radius of the arc.
    Start and Finish are taken as
    degrees.

***************************************)

    Procedure Font_Draw_Type.Plot_Arc( X1, Y1, RX, RY: Byte; Start_Degree, Finish_Degree: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Plot_Arc';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Image_Draw_Elliptical_Arc( Image, Point_Matrix[ X1, Y1 ].X_Coordinate, Point_Matrix[ X1, Y1 ].Y_Coordinate,
                                   Start_Degree, Finish_Degree, TX[ RX ], TY[ RY ], Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Plot ellipse.

    This procedure draws an ellipse centered at
    the coordinate defined by X1, Y1.  RX, RY
    define the respective X radius and Y radius
    of the arc.

*************************************************)

    Procedure Font_Draw_Type.Plot_Ellipse( X1, Y1, RX, RY: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Plot_Ellipse';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Image_Draw_Ellipse( Image, Point_Matrix[ X1, Y1 ].X_Coordinate,
                            Point_Matrix[ X1, Y1 ].Y_Coordinate, TX[ RX ], TY[ RY ], Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Font draw_ type - Initialize radius and matrix.

    This procedure takes the screen coordinates X and Y and
    fills the character matrix of points using standard
    distance approximations defined by X_Size and Y_Size.

***********************************************************)

    Procedure Font_Draw_Type.Initialize_Radius_And_Matrix( Var X, Y: Integer; Var X_Size, Y_Size: Word );
      Const
        Title = 'Font_Draw_Type.Initialize_Radius_And_Matrix';
      Var
        My_X,
        My_Y,
        Delta_X,
        Delta_Y: Real;
        Row,
        Column,
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Delta_Y := Y_Size / Pred( Max_Row_Size );
        Delta_X := X_Size / Pred( Max_Column_Size );
       { Generate the radius values }
        For Indexer := 1 to Max_Radius_Size do
          TX[ Indexer ] := Round( Delta_X * Indexer );
        For Indexer := 1 to Max_Radius_Size do
          TY[ Indexer ] := Round( Delta_Y * Indexer );
       { Generate the Matrix values }
        My_Y := Y;
        For Row := 1 to Max_Row_Size do
          Begin
            My_X := X;
            For Column := 1 to Max_Column_Size do
              Begin
                With Point_Matrix[ Row, Column ] do
                  Begin
                    X_Coordinate := Round( My_X );
                    Y_Coordinate := Round( My_Y );
                  End;
                My_X := My_X + Delta_X;
              End;
            My_Y := My_Y + Delta_Y;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Update matrix.

    This procedure updates the values in the
    matrix for the drawing of the next character.

*************************************************)

    Procedure Font_Draw_Type.Update_Matrix( Var X_Size: Word );
      Const
        Title = 'Font_Draw_Type.Update_Matrix';
      Var
        Row,
        Column: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Row := 1 to Max_Row_Size do
          For Column := 1 to Max_Column_Size do
            Inc( Point_Matrix[ Row, Column ].X_Coordinate, X_Size );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Draw matrix outline.

    This procedure draws the matrix outline so
    that it's visible on the screen/window.

*************************************************)

    Procedure Font_Draw_Type.Draw_Matrix_Outline;
      Const
        Title = 'Font_Draw_Type.Draw_Matrix_Outline';
      Var
        Row,
        Column: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Row := 1 to Max_Row_Size do
           For Column := 1 to Max_Column_Size do
             Plot_Point( Row, Column );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Filled point.

    This routine fills a point internally.

*************************************************)

    Procedure Font_Draw_Type.Filled_Point( X, Y: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Filled_Point';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Pixel( Point_Matrix[ X, Y ].X_Coordinate, Point_Matrix[ X, Y ].Y_Coordinate );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Filled shape.

    This procedure draws a outline of a shape on
    the screen.  The coordinates are defined by
    X1, Y1 and Ect.  It only holds three points.

*************************************************)

    Procedure Font_Draw_Type.Filled_Shape( X1, Y1, X2, Y2, X3, Y3: Byte; Var Filler: Filler_Type );
      Const
        Title = 'Font_Draw_Type.Filled_Shape';
      Var
        New_Data: packed Array[ 1 .. 3 ] of Point_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        New_Data[ 1 ] := Point_Matrix[ X1, Y1 ];
        New_Data[ 2 ] := Point_Matrix[ X2, Y2 ];
        New_Data[ 3 ] := Point_Matrix[ X3, Y3 ];
        Image_Draw_Filled_Polygon( Image, 3, New_Data, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Filled line.

    This procedure plots a line from the
    coordinates defined by X1, Y1 to the point
    defined by X2, Y2.  Later the data will be
    filled.

*************************************************)

    Procedure Font_Draw_Type.Filled_Line( X1, Y1, X2, Y2: Byte; Var Filler: Filler_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Filled_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Line( Image, Point_Matrix[ X1, Y1 ].X_Coordinate, Point_Matrix[ X1, Y1 ].Y_Coordinate,
                   Point_Matrix[ X2, Y2 ].X_Coordinate, Point_Matrix[ X2, Y2 ].Y_Coordinate, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Filled arc.

    This procedure plots an arc around the
    coordinate defined by Row, Column.  Width,
    Height define the respective Y radius and X
    radius of the arc.  Start and Finish are taken
    as degrees.  Later the data will be filled.

*************************************************)

    Procedure Font_Draw_Type.Filled_Arc( Row, Column, Width, Height: Byte; Start_Degree, Finish_Degree: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Filled_Arc';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Elliptical_Arc( Image, Point_Matrix[ Row, Column ].X_Coordinate, Point_Matrix[ Row, Column ].Y_Coordinate,
                             Start_Degree, Finish_Degree, TX[ Width ], TY[ Height ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Filled Ellipse.

    This procedure draws a filled ellipse around
    the coordinates defined by Row & Column.
    Width & Height define the respective Y radius
    and X radius of the ellipse.

*************************************************)

    Procedure Font_Draw_Type.Filled_Ellipse( Row, Column, Width, Height: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Filled_Ellipse';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Ellipse( Point_Matrix[ Row, Column ].X_Coordinate,
                      Point_Matrix[ Row, Column ].Y_Coordinate, TX[ Width ], TY[ Height ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Outline ellipse.

    This procedure draws an ellipse of the given
    size.

*************************************************)

    Procedure Font_Draw_Type.Outline_Ellipse( Row, Column, Width, Height, Width_Thickness, Height_Thickness: Byte );
      Const
        Title = 'Font_Draw_Type.Outline_Ellipse';
      Var
        Hold_Width,
        Hold_Height: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Ellipse( Point_Matrix[ Row, Column ].X_Coordinate,
                      Point_Matrix[ Row, Column ].Y_Coordinate, TX[ Width ], TY[ Height ] );
        Hold_Width := Width - Width_Thickness;
        Hold_Height := Height - Height_Thickness;
        If ( Hold_Width in [ 1.. Max_Radius_Size ] ) and ( Hold_Height in [ 1 .. Max_Radius_Size ] )
          then
            Data.Ellipse( Point_Matrix[ Row, Column ].X_Coordinate,
                          Point_Matrix[ Row, Column ].Y_Coordinate, TX[ Hold_Width ], TY[ Hold_Height ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Font draw type - Outline arc.

    This procedure draws an arc of the given size.

*************************************************)

    Procedure Font_Draw_Type.Outline_Arc( Row, Column, Width, Height: Byte; Start_Degree, Finish_Degree: Word;
                                          Width_Thickness, Height_Thickness: Byte );
      Const
        Title = 'Font_Draw_Type.Outline_Arc';
      Var
        Hold_Width,
        Hold_Height: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Elliptical_Arc( Image, Point_Matrix[ Row, Column ].X_Coordinate, Point_Matrix[ Row, Column ].Y_Coordinate,
                             Start_Degree, Finish_Degree, TX[ Width ], TY[ Height ] );
        Hold_Width := Width - Width_Thickness;
        Hold_Height := Height - Height_Thickness;
        If ( Hold_Width in [ 1 .. Max_Radius_Size ] ) and ( Hold_Height in [ 1 .. Max_Radius_Size ] )
          then
            Data.Elliptical_Arc( Image, Point_Matrix[ Row, Column ].X_Coordinate, Point_Matrix[ Row, Column ].Y_Coordinate,
                                 Start_Degree, Finish_Degree, TX[ Hold_Width ], TY[ Hold_Height ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Font draw type - Draw.

    This procedure commits the outline
    to the image

***************************************)

    Procedure Font_Draw_Type.Draw( Var Filler: Filler_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Font_Draw_Type.Draw';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data.Draw( Image, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Font type - Start.

    This method starts the font type
    structure.

***************************************)

    Constructor Font_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Font_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'FntCore8.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Reinitialize;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  Font type - Finish.

    This method ends use of the font
    type structure.

***************************************)

    Destructor Font_Type.Finish;
      Const
        Title = 'Font_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        My_Result := 0;
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'FntCore8.' + Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure: Font type - Internal Initialize.

    This procedure initalizes all of the internal
    font procedures to the default.

*************************************************)

    Procedure Font_Type.Internal_Initialize;
      Const
        Title = 'Font_Type.Internal_Initialize';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the procedures list }
        For Indexer := 0 to 255 do
          Begin
           {$IfDef FreePascal}
            Internal_Procedures[ Indexer ] := @Default;
           {$Else}
            Internal_Procedures[ Indexer ] := Default;
           {$EndIf}
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Font type - Reinitialize.

    This method resets the font to the
    default font defined by the
    derivitive object type.  It returns
    zero if successful.

***************************************)

    Function Font_Type.Reinitialize: Integer_Type;
      Const
        Title = 'Font_Type.Reinitialize';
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
              Error_Dialog( 'FntCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Reinitialize := My_Result;
              Exit;
            End;
       { Initialize the structure }
        Internal_Initialize;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'FntCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Reinitialize := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Font type - Draw character.

    This function draws a single
    character in the given screen box
    defined by X1, Y1 as the upper left
    hand corner and X2, Y2 as the lower
    right hand corner.  It returns zero
    if it succeeds, otherwise an error
    code.

***************************************)

    Function Font_Type.Draw_Character( Image: Pointer; X1, Y1, X2, Y2: Integer; Character: Char;
                                       Var Filler: Filler_Type ): Integer_Type;
      Const
        Title = 'Font_Type.Draw_Character';
      Var
        Font_Draw: ^Font_Draw_Type;
       {$IfDef Delphi}
        Indexer: LongInt;
       {$EndIf}
        My_Result: Integer_Type;
        X_Size,
        Y_Size: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for available memory }
        If PPT_MaxAvail < SizeOf( Font_Draw_Type )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory check error' );
             {$EndIf}
              Draw_Character := Out_Of_Memory;
              Exit;
            End;
       { Allocate the memory }
        Font_Draw := Nil;
        Memory_Lock;
        New( Font_Draw );
        Memory_Unlock;
        If Font_Draw = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Font_Draw allocation error' );
             {$EndIf}
              Draw_Character := Out_Of_Memory;
              Exit;
            End;
       { Start the object }
        Font_Draw^.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Font_Draw.Start error', My_Result );
             {$EndIf}
              Draw_Character := My_Result;
              Exit;
            End;
       { Perform calculations }
        Y_Size := Y2 - Y1;
        X_Size := X2 - X1;
       { Set up the object }
        Font_Draw^.Color := Fill_Get_Color( Filler );
        Font_Draw^.Image := Image;
        Font_Draw^.Initialize_Radius_And_Matrix( X1, Y1, X_Size, Y_Size );
       {$IfDef Debug}
        If ( X_Size > 50 ) and ( Y_Size > 50 )
          then
            Font_Draw^.Draw_Matrix_Outline;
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
              Error_Dialog( 'FntCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Character := My_Result;
              Exit;
            End;
       { Initialize the structure }
       { Source of occasional/unfixable delphi bug }
       {$IfDef Delphi}
        For Indexer := 0 to 255 do
          Font_Draw^.Procedures^[ Indexer ] := Internal_Procedures[ Indexer ];
       {$Else}
        Font_Draw^.Procedures^ := Internal_Procedures;
       {$EndIf}
        Font_Draw^.Procedures^[ Byte( Character ) ]( Font_Draw^, Filler );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'FntCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_Character := My_Result;
              Exit;
            End;
       { Draw the character }
        Font_Draw^.Draw( Filler );
       { Finish the structure }
        Font_Draw^.Finish;
       { Release memory }
        Memory_Lock;
        Dispose( Font_Draw );
        Memory_Unlock;
       { Set the return code }
        Draw_Character := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Font type - Draw string.

    This function draws a string of
    characters in the given screen box
    defined by X1, Y1 as the upper left
    hand corner and X2, Y2 as the lower
    right hand corner.  It returns zero
    if it succeeds, otherwise an error
    code.

***************************************)

    Function Font_Type.Draw_String( Image: Pointer; X1, Y1, X2, Y2: Integer; Sentence: String;
                                    Var Filler: Filler_Type ): Integer_Type;
      Const
        Title = 'Font_Type.Draw_String';
      Var
        Font_Draw: ^Font_Draw_Type;
        Indexer,
        My_Result: Integer_Type;
        X_Size,
        Y_Size: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting with ' + Sentence );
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
              Error_Dialog( 'FntCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_String := My_Result;
              Exit;
            End;
       { Check available memory }
        If PPT_MaxAvail < SizeOf( Font_Draw_Type )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Font_Draw memory check error' );
             {$EndIf}
              Draw_String := Out_Of_Memory;
              Exit;
            End;
       { Allocate memory }
        Font_Draw := Nil;
        Memory_Lock;
        New( Font_Draw );
        Memory_Unlock;
       { Check allocation }
        If Font_Draw = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Font_Draw allocation error' );
             {$EndIf}
              Draw_String := Out_Of_Memory;
              Exit;
            End;
       { Start the object }
        Font_Draw^.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Font_Draw.Start error', My_Result );
             {$EndIf}
              Draw_String := My_Result;
              Exit;
            End;
       { Perform calculations }
        Y_Size := Y2 - Y1;
        X_Size := ( X2 - X1 ) div Length( Sentence );
       { Set up the font }
        Font_Draw^.Color := Fill_Get_Color( Filler );
        Font_Draw^.Image := Image;
        Font_Draw^.Initialize_Radius_And_Matrix( X1, Y1, X_Size, Y_Size );
       { Source of occasional/unfixable delphi only bug }
       {$IfDef Delphi}
        For Indexer := 0 to 255 do
          Font_Draw^.Procedures^[ Indexer ] := Internal_Procedures[ Indexer ];
       {$Else}
        Font_Draw^.Procedures^ := Internal_Procedures;
       {$EndIf}
        For Indexer := 1 to Length( Sentence ) do
          Begin
            Font_Draw^.Procedures^[ Byte( Sentence[ Indexer ] ) ]( Font_Draw^, Filler );
            Font_Draw^.Update_Matrix( X_Size );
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
              Error_Dialog( 'FntCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Draw_String := My_Result;
              Exit;
            End;
        With Font_Draw^ do
          Begin
           { Draw the string }
            Draw( Filler );
           { Finish the object }
            Finish;
          End;
       { Release the memory }
        Memory_Lock;
        Dispose( Font_Draw );
        Memory_Unlock;
       { Set return code }
        Draw_String := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Start the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'FntCore8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'FntCore8 initialized' );
   {$EndIf}
  End.


