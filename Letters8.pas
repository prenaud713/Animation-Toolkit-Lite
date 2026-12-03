(*****************************************************************************

  Letters 8
    Unit version 3.42

    This unit hold a collection of multi-tasking enabled routines for drawing
    vector characters in a window.

  Purpose:
    This unit draws vector characters in a graphical window.  It's very useful
    way of drawing alterable vectored characters of any size.

  How it works:
    Each individual character is drawn in the window as a series of lines and
      curves or filled objects.  The unit includes a standard font, but
      support is also provided for alternative fonts using additional units.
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

  Versions
    1.00 - Original version.
    1.10 - Update the routines to make less complicated.
    2.00 - Updated code to allow multi-tasking.
    2.01 - Updated code to work with updated images unit.
    3.00 - Updated code to seperate units and decrease size.
    3.10 - Updated code to reflect update in circle drawing routines.
    3.20 - Updated code to support Free Pascal compiler.
    3.30 - Updated code to use new Trace unit and to deallocate the font on
           program ending.
    3.40 - Updated code for Delphi and Windows64.
    3.41 - Updated code for tracing.
    3.42 - Minor changes for speed.

  Authors:
    Paul Renaud - 2022, 2020, 2016, 2015, 2003-2001, 1997, 1996.

  Compiler:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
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

Unit Letters8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      FntCore8,
      Images8;

(***************************************

  Function:  Draw character.

    This function draws a single
    character in the given Image box
    defined by X1 & Y1 as the upper left
    hand corner and X2 & Y2 as the lower
    right hand corner.  It returns true
    if it succeeds, otherwise an error
    code.

***************************************)

    Function Draw_Character( Image: Pointer; X1, Y1, X2, Y2: Integer; Character: Char; Var Filling: Filler_Type ): Boolean;

(***************************************

  Function:  Draw string.

    This function draws a string of
    characters in the given Image box
    defined by X1 & Y1 as the upper left
    hand corner and X2 & Y2 as the lower
    right hand corner.  It returns true
    if it succeeds, otherwise an error
    code.

***************************************)

    Function Draw_String( Image: Pointer; X1, Y1, X2, Y2: Integer; Sentence: String; Var Filling: Filler_Type ): Boolean;

(*************************************************

  Procedure:  Initialize standard characters.

    This procedure redefines the character set to
    the default character set.  Additional
    character sets may be defined in other
    dependent units.

*************************************************)

    Procedure Initialize_Standard_Characters;

{=============================================================================

  These objects are defined for alternate character sets.

    The values used represent points on the individual character's matrix and
      not absolute screen values.

=============================================================================}

    Type
      Letter_Font_Type = Object( Font_Type )
                           Procedure Internal_Initialize; virtual;
                         End;

    Var
     { This holds the letter font }
      Font: Letter_Font_Type;

{----------------------------------------------------------------------------}

  Implementation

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
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

    Var
     { This variable holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Double dot.

    This procedure draws two filled
    ellipses in the character box.

***************************************)

    Procedure Double_Dot( Var Information: Font_Draw_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Double_Dot started' );
       {$EndIf}
        Information.Filled_Ellipse( 4, 6, 2, 2 );
        Information.Filled_Ellipse( 4, 14, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Double_Dot finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Up accent.

    This procedure draws an upward
    accent character.

***************************************)

    Procedure Up_Accent( Var Information: Font_Draw_Type; Var Filler: Filler_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Up_Accent started' );
       {$EndIf}
        Information.Filled_Line( 2, 12, 6, 6, Filler );
        Information.Filled_Line( 2, 13, 6, 7, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Up_Accent finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Down accent.

    This procedure draws a downward
    accent character.

***************************************)

    Procedure Down_Accent( Var Information: Font_Draw_Type; Var Filler: Filler_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Down_Accent started' );
       {$EndIf}
        Information.Filled_Line( 2, 6, 6, 12, Filler );
        Information.Filled_Line( 2, 7, 6, 13, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Down_Accent finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Halo.

    This procedure draws a circle above
    the character.

***************************************)

    Procedure Halo( Var Information: Font_Draw_Type; Row, Column: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Halo started' );
       {$EndIf}
        Information.Outline_Ellipse( Row, Column, 4, 2, 1, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Halo finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Carot.

    This procedure draws a carot over
    the character.

***************************************)

    Procedure Carot( Var Information: Font_Draw_Type; Var Filler: Filler_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Carot starting' );
       {$EndIf}
        Information.Filled_Line( 6, 2, 2, 10, Filler );
        Information.Filled_Line( 2, 10, 6, 18, Filler );
        Information.Filled_Line( 6, 17, 3, 10, Filler );
        Information.Filled_Line( 3, 10, 6, 3, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Carot finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Plot i.

    This procedure draws an 'i' without
    a dot

***************************************)

   (* Dotless i *)
    Procedure Plot_i( Var Information: Font_Draw_Type; Var Filler: Filler_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_i starting' );
       {$EndIf}
        Information.Filled_Line( 10, 9, 18, 9, Filler );
        Information.Filled_Line( 10, 11, 18, 11, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 8, 10, 11, Filler );
        Information.Filled_Line( 18, 8, 18, 12, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_i finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Plot A.

    This procedure draws an shortened
    'A' from the matrix.

***************************************)

    Procedure Plot_A( Var Information: Font_Draw_Type; Var Filler: Filler_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_A starting' );
       {$EndIf}
        Information.Filled_Line( 8, 10, 18, 3, Filler );
        Information.Filled_Line( 8, 10, 18, 17, Filler );
        Information.Filled_Line( 9, 10, 18, 4, Filler );
        Information.Filled_Line( 9, 10, 18, 16, Filler );
        Information.Filled_Line( 16, 5, 16, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_A finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  The following procedures are used for
  drawing the characters.  Each
  procedure cooresponds to each of the
  available characters.

***************************************)

   (* Blank *)
    Procedure Plot_Blank( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_Blank called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Drawn face *)
    Procedure Plot_1( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_1 starting' );
       {$EndIf}
        Information.Outline_Ellipse( 10, 10, 9, 9, 1, 1 );
        Information.Filled_Ellipse( 8, 6, 2, 2 );
        Information.Filled_Ellipse( 8, 14, 2, 2 );
        Information.Filled_Arc( 12, 10, 6, 4, 189, 351 );
        Information.Filled_Arc( 12, 10, 5, 3, 190, 350 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_1 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Negative face *)
    Procedure Plot_2( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_2 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 10, 10, 8, 8 );
        Information.Filled_Ellipse( 8, 6, 2, 2 );
        Information.Filled_Ellipse( 8, 14, 2, 2 );
        Information.Filled_Arc( 12, 10, 6, 3, 190, 350 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_2 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Heart *)
    Procedure Plot_3( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_3 starting' );
       {$EndIf}
        Information.Filled_Arc( 6, 6, 4, 5, 0, 180 );
        Information.Filled_Arc( 6, 14, 4, 5, 0, 179 );
        Information.Filled_Arc( 6, 14, 12, 12, 180, 250 );
        Information.Filled_Arc( 6, 6, 12, 12, 290, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Diamond *)
    Procedure Plot_4( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_4 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 10, 10, 2, Filler );
        Information.Filled_Line( 2, 10, 10, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 18, 10, Filler );
        Information.Filled_Line( 10, 18, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Clover *)
    Procedure Plot_5( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_5 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 6, 10, 4, 4 );
        Information.Filled_Arc( 10, 8, 2, 9, 270, 0 );
        Information.Filled_Arc( 10, 12, 2, 9, 180, 270 );
        Information.Draw( Filler );
        Information.Filled_Ellipse( 12, 6, 4, 4 );
        Information.Filled_Ellipse( 12, 14, 4, 4 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_5 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Spade *)
    Procedure Plot_6( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_6 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 10, 12, 2, Filler );
        Information.Filled_Line( 2, 10, 12, 18, Filler );
        Information.Filled_Arc( 10, 8, 2, 9, 270, 0 );
        Information.Filled_Arc( 10, 12, 2, 9, 180, 270 );
        Information.Draw( Filler );
        Information.Filled_Arc( 12, 6, 4, 4, 180, 360 );
        Information.Filled_Arc( 12, 14, 4, 4, 180, 360 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_6 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Dot *)
    Procedure Plot_7( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_7 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 10, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_7 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Hole *)
    Procedure Plot_8( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_8 starting' );
       {$EndIf}
        Information.Filled_Line( 1, 1, Max_Row_Size, 1, Filler );
        Information.Filled_Ellipse( 10, 10, 3, 3 );
        Information.Filled_Line( 1, Max_Column_Size, Max_Row_Size, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_8 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Circle *)
    Procedure Plot_9( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_9 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 7, 7 );
        Information.Outline_Ellipse( 10, 10, 7, 7, 1, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_9 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Negative circle *)
    Procedure Plot_10( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_10 starting' );
       {$EndIf}
        Information.Filled_Line( 1, 1, Max_Row_Size, 1, Filler );
        Information.Outline_Ellipse( 10, 10, 8, 8, 2, 2 );
        Information.Filled_Line( 1, Max_Column_Size, Max_Row_Size, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_10 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Male *)
    Procedure Plot_11( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_11 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 12, 10, 6, 6 );
        Information.Filled_Line( 5, 16, 8, 13, Filler );
        Information.Filled_Line( 5, 16, 6, 17, Filler );
        Information.Filled_Line( 6, 17, 9, 14, Filler );
        Information.Filled_Line( 8, 13, 9, 14, Filler );
        Information.Draw( Filler );
        Information.Outline_Ellipse( 12, 10, 6, 6, 1, 1 );
        Information.Filled_Line( 4, 15, 7, 18, Filler );
        Information.Filled_Line( 4, 18, 7, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_11 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Female *)
    Procedure Plot_12( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_12 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 8, 10, 6, 6 );
        Information.Outline_Ellipse( 8, 10, 6, 6, 1, 1 );
        Information.Filled_Line( 15, 8, 17, 8, Filler );
        Information.Filled_Line( 15, 12, 17, 12, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 14, 9, 18, 9, Filler );
        Information.Filled_Line( 14, 11, 18, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_12 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Note *)
    Procedure Plot_13( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_13 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 11, 15, 11, Filler );
        Information.Filled_Line( 2, 11, 10, 16, Filler );
        Information.Filled_Line( 10, 16, 8, 12, Filler );
        Information.Filled_Line( 8, 12, 16, 12, Filler );
        Information.Filled_Line( 15, 11, 16, 12, Filler );
        Information.Draw( Filler );
        Information.Filled_Ellipse( 16, 8, 4, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_13 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Double note *)
    Procedure Plot_14( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_14 starting' );
       {$EndIf}
        Information.Filled_Line( 1, 7, 7, 15, Filler );
        Information.Filled_Line( 2, 7, 7, 14, Filler );
        Information.Filled_Line( 4, 7, 10, 15, Filler );
        Information.Filled_Line( 5, 7, 11, 15, Filler );
        Information.Filled_Ellipse( 13, 5, 3, 2 );
        Information.Filled_Ellipse( 17, 12, 3, 2 );
        Information.Draw( Filler );
        Information.Filled_Line( 1, 7, 12, 7, Filler );
        Information.Filled_Line( 2, 8, 12, 8, Filler );
        Information.Filled_Line( 7, 14, 16, 14, Filler );
        Information.Filled_Line( 7, 15, 17, 15, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_14 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Star *)
    Procedure Plot_15( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_15 starting' );
       {$EndIf}
        Information.Outline_Ellipse( 10, 10, 7, 7, 1, 1 );
        Information.Filled_Line( 1, 10, 3, 9, Filler );
        Information.Filled_Line( 1, 10, 3, 11, Filler );
        Information.Filled_Line( 17, 9, 19, 10, Filler );
        Information.Filled_Line( 17, 11, 19, 10, Filler );
        Information.Draw( Filler );
        Information.Filled_Shape( 9, 3, 10, 1, 11, 3, Filler );     { Left }
        Information.Filled_Shape( 9, 17, 10, 19, 11, 17, Filler );  { Right }
        Information.Filled_Shape( 3, 3, 5, 7, 7, 5, Filler );       { Top-Left }
        Information.Filled_Shape( 13, 15, 17, 17, 15, 13, Filler ); { Bottom-Right }
        Information.Filled_Shape( 3, 17, 7, 15, 5, 13, Filler );    { Top-Right }
        Information.Filled_Shape( 17, 3, 15, 7, 13, 5, Filler );    { Bottom-Left }
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_15 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Right pointer *)
    Procedure Plot_16( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_16 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 10, 18, Filler );
        Information.Filled_Line( 2, 2, 10, 4, Filler );
        Information.Filled_Line( 10, 18, 18, 2, Filler );
        Information.Filled_Line( 10, 4, 18, 2, Filler );
        Information.Filled_Line( 10, 4, 10, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_16 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Left pointer *)
    Procedure Plot_17( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_17 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 18, 10, 2, Filler );
        Information.Filled_Line( 2, 18, 10, 16, Filler );
        Information.Filled_Line( 10, 2, 18, 18, Filler );
        Information.Filled_Line( 10, 16, 18, 18, Filler );
        Information.Filled_Line( 10, 2, 10, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_17 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Up-Down arrow *)
    Procedure Plot_18( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_18 starting' );
       {$EndIf}
        Information.Filled_Line( 1, 10, 5, 7, Filler );
        Information.Filled_Line( 1, 10, 5, 13, Filler );
        Information.Filled_Line( 5, 13, 4, 11, Filler );
        Information.Filled_Line( 4, 11, 15, 11, Filler );
        Information.Filled_Line( 15, 11, 14, 13, Filler );
        Information.Filled_Line( 14, 13, 18, 10, Filler );
        Information.Filled_Line( 18, 10, 14, 7, Filler );
        Information.Filled_Line( 14, 7, 15, 9, Filler );
        Information.Filled_Line( 15, 9, 4, 9, Filler );
        Information.Filled_Line( 4, 9, 5, 7, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_18 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Double exclamation *)
    Procedure Plot_19( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_19 starting' );
       {$EndIf}
        Information.Filled_Arc( 6, 6, 2, 4, 0, 179 );
        Information.Filled_Arc( 6, 14, 2, 4, 0, 179 );
        Information.Filled_Line( 6, 4, 14, 6, Filler );
        Information.Filled_Line( 14, 6, 6, 8, Filler );
        Information.Filled_Line( 6, 12, 14, 14, Filler );
        Information.Filled_Line( 14, 14, 6, 16, Filler );
        Information.Filled_Ellipse( 18, 6, 2, 2 );
        Information.Filled_Ellipse( 18, 14, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_19 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Pie *)
    Procedure Plot_20( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_20 starting' );
       {$EndIf}
        Information.Outline_Arc( 6, 6, 5, 4, 90, 270, 1, 1 );
        Information.Filled_Line( 2, 18, 3, 18, Filler );
        Information.Filled_Line( 3, 7, 18, 7, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 3, 6, 18, 6, Filler );
        Information.Filled_Line( 3, 7, 18, 7, Filler );
        Information.Filled_Line( 3, 14, 18, 14, Filler );
        Information.Filled_Line( 3, 15, 18, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_20 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Cirle/S *)
    Procedure Plot_21( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_21 starting' );
       {$EndIf}
        Information.Outline_Arc( 6, 10, 8, 4, 0, 240, 1, 1 );
        Information.Filled_Line( 8, 7, 9, 7, Filler );
        Information.Outline_Arc( 14, 10, 8, 4, 180, 60, 1, 1 );
        Information.Filled_Line( 11, 13, 12, 13, Filler );
        Information.Draw( Filler );
        Information.Outline_Ellipse( 10, 10, 4, 4, 1, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_21 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Bar *)
    Procedure Plot_22( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_22 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 18, 2, Filler );
        Information.Filled_Line( 10, 18, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_22 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Underlined up/down arrow *)
    Procedure Plot_23( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_23 starting' );
       {$EndIf}
        Information.Procedures^[ 18 ]( Information, Filler );
        Information.Filled_Line( 19, 2, 20, 2, Filler );
        Information.Filled_Line( 19, 18, 20, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_23 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Up arrow *)
    Procedure Plot_24( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_24 starting' );
       {$EndIf}
        Information.Filled_Line( 8, 6, 2, 10, Filler );
        Information.Filled_Line( 2, 10, 8, 14, Filler );
        Information.Filled_Line( 8, 14, 6, 11, Filler );
        Information.Filled_Line( 6, 11, 18, 11, Filler );
        Information.Filled_Line( 18, 9, 6, 9, Filler );
        Information.Filled_Line( 6, 9, 8, 6, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_24 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Down arrow *)
    Procedure Plot_25( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_25 starting' );
       {$EndIf}
        Information.Filled_Line( 12, 6, 18, 10, Filler );
        Information.Filled_Line( 18, 10, 12, 14, Filler );
        Information.Filled_Line( 12, 14, 14, 11, Filler );
        Information.Filled_Line( 14, 11, 2, 11, Filler );
        Information.Filled_Line( 2, 9, 14, 9, Filler );
        Information.Filled_Line( 14, 9, 12, 6, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_25 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

  (* Right arrow *)
    Procedure Plot_26( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_26 starting' );
       {$EndIf}
        Information.Filled_Line( 6, 12, 10, 18, Filler );
        Information.Filled_Line( 10, 18, 14, 12, Filler );
        Information.Filled_Line( 11, 13, 14, 12, Filler );
        Information.Filled_Line( 6, 12, 9, 13, Filler );
        Information.Filled_Line( 9, 2, 11, 2, Filler );
        Information.Filled_Point( 10, 18 );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_26 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Left arrow *)
    Procedure Plot_27( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_27 starting' );
       {$EndIf}
        Information.Filled_Line( 6, 8, 10, 2, Filler );
        Information.Filled_Line( 6, 8, 9, 6, Filler );
        Information.Filled_Line( 11, 6, 14, 8, Filler );
        Information.Filled_Line( 10, 2, 14, 8, Filler );
        Information.Filled_Line( 9, 18, 11, 18, Filler );
        Information.Filled_Point( 10, 2 );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_27 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Level bracket *)
    Procedure Plot_28( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_28 starting' );
       {$EndIf}
        Information.Filled_Line( 8, 1, 14, 1, Filler );
        Information.Filled_Line( 8, 2, 13, 2, Filler );
        Information.Filled_Line( 13, 18, 14, 18, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_28 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Left/right arrow *)
    Procedure Plot_29( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_29 starting' );
       {$EndIf}
        Information.Filled_Line( 12, 14, 10, 18, Filler );
        Information.Filled_Line( 10, 18, 8, 14, Filler );
        Information.Filled_Line( 8, 14, 9, 15, Filler );
        Information.Filled_Line( 9, 5, 8, 6, Filler );
        Information.Filled_Line( 8, 6, 10, 2, Filler );
        Information.Filled_Line( 10, 2, 12, 6, Filler );
        Information.Filled_Line( 12, 6, 11, 5, Filler );
        Information.Filled_Line( 11, 15, 12, 14, Filler );
        Information.Filled_Line( 10, 2, 10, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_29 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Up pointer *)
    Procedure Plot_30( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_30 starting' );
       {$EndIf}
        Information.Filled_Line( 18, 2, 2, 10, Filler );
        Information.Filled_Line( 2, 10, 18, 18, Filler );
        Information.Filled_Line( 18, 18, 16, 10, Filler );
        Information.Filled_Line( 16, 10, 18, 2, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_30 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Down pointer *)
    Procedure Plot_31( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_31 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 4, 10, Filler );
        Information.Filled_Line( 4, 10, 2, 18, Filler );
        Information.Filled_Line( 2, 18, 18, 10, Filler );
        Information.Filled_Line( 18, 10, 2, 2, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_31 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

  (* ! *)
    Procedure Plot_33( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_33 starting' );
       {$EndIf}
        Information.Filled_Arc( 6, 10, 4, 4, 0, 179 );
        Information.Filled_Line( 6, 6, 14, 10, Filler );
        Information.Filled_Line( 14, 10, 6, 14, Filler );
        Information.Filled_Ellipse( 18, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_33 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

  (* " *)
    Procedure Plot_34( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_34 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 7, 6, 8, Filler );
        Information.Filled_Line( 2, 9, 6, 9, Filler );
        Information.Filled_Line( 2, 12, 6, 12, Filler );
        Information.Filled_Line( 2, 14, 6, 13, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_34 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* # *)
    Procedure Plot_35( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_35 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 8, 18, 7, Filler );
        Information.Filled_Line( 2, 9, 18, 8, Filler );
        Information.Filled_Line( 2, 13, 18, 12, Filler );
        Information.Filled_Line( 2, 14, 18, 13, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 7, 2, 8, 2, Filler );
        Information.Filled_Line( 7, 18, 8, 18, Filler );
        Information.Filled_Line( 12, 2, 13, 2, Filler );
        Information.Filled_Line( 12, 18, 13, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_35 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* $ *)
    Procedure Plot_36( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_36 starting' );
       {$EndIf}
        Information.Plot_Arc( 7, 10, 6, 3, 40, 270 );
        Information.Plot_Arc( 13, 10, 7, 4, 220, 90 );
        Information.Outline_Arc( 7, 10, 6, 3, 40, 270, 1, 1 );
        Information.Outline_Arc( 13, 10, 7, 4, 220, 90, 1, 1 );
        Information.Filled_Line( 8, 10, 12, 10, Filler );
        Information.Filled_Line( 5, 15, 6, 14, Filler );
        Information.Filled_Line( 15, 6, 16, 5, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 7, 19, 7, Filler );
        Information.Filled_Line( 2, 8, 19, 8, Filler );
        Information.Filled_Line( 2, 12, 19, 12, Filler );
        Information.Filled_Line( 2, 13, 19, 13, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_36 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* % *)
    Procedure Plot_37( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_37 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 6, 6, 3, 3 );
        Information.Plot_Ellipse( 14, 13, 3, 3 );
        Information.Filled_Line( 2, 16, 18, 4, Filler );
        Information.Filled_Line( 2, 15, 18, 3, Filler );
        Information.Outline_Ellipse( 6, 6, 3, 3, 1, 1 );
        Information.Outline_Ellipse( 14, 13, 3, 3, 1, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_37 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* & *)
    Procedure Plot_38( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_38 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 6, 4, 4, 180, 270 );
        Information.Plot_Arc( 10, 10, 8, 8, 270, 0 );
        Information.Plot_Line( 18, 6, 18, 10 );
        Information.Outline_Arc( 6, 10, 4, 4, 270, 180, 1, 1 );
        Information.Outline_Arc( 14, 6, 4, 4, 180, 270, 1, 1 );
        Information.Outline_Arc( 10, 10, 8, 8, 270, 0, 1, 1 );
        Information.Filled_Line( 9, 10, 14, 2, Filler );
        Information.Filled_Line( 9, 12, 14, 4, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 6, 6, 18, 17, Filler );
        Information.Filled_Line( 18, 18, 6, 7, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_38 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ' *)
    Procedure Plot_39( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_39 starting' );
       {$EndIf}
        Information.Filled_Line( 4, 8, 2, 10, Filler );
        Information.Filled_Line( 2, 11, 4, 9, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_39 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ( *)
    Procedure Plot_40( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_40 starting' );
       {$EndIf}
        Information.Outline_Arc( 10, 11, 9, 10, 90, 270, 1, 1 );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_40 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ) *)
    Procedure Plot_41( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_41 starting' );
       {$EndIf}
        Information.Outline_Arc( 10, 11, 9, 10, 270, 90, 1, 1 );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_41 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* * *)
    Procedure Plot_42( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_42 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 7, 17, 16, Filler );
        Information.Filled_Line( 17, 15, 2, 6, Filler );
        Information.Filled_Line( 2, 16, 17, 7, Filler );
        Information.Filled_Line( 17, 6, 2, 15, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 9, 5, 10, 5, Filler );
        Information.Filled_Line( 9, 17, 10, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_42 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

  (* + *)
    Procedure Plot_43( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_43 starting' );
       {$EndIf}
        Information.Filled_Line( 3, 9, 8, 9, Filler );
        Information.Filled_Line( 3, 11, 8, 11, Filler );
        Information.Filled_Line( 10, 9, 15, 9, Filler );
        Information.Filled_Line( 10, 11, 15, 11, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 8, 4, 10, 4, Filler );
        Information.Filled_Line( 8, 16, 10, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_43 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* , *)
    Procedure Plot_44( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_44 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 18, 10, 2, 2 );
        Information.Draw( Filler );
        Information.Filled_Line( 19, 10, 21, 8, Filler );
        Information.Filled_Line( 19, 11, 21, 9, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_44 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* - *)
    Procedure Plot_45( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_45 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 4, 11, 4, Filler );
        Information.Filled_Line( 10, 16, 11, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_45 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* . *)
    Procedure Plot_46( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_46 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 18, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_46 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* / *)
    Procedure Plot_47( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_47 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 19, 18, 3, Filler );
        Information.Filled_Line( 18, 2, 2, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_47 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 0 *)
    Procedure Plot_48( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_48 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 8, 9 );
        Information.Outline_Ellipse( 10, 10, 8, 9, 1, 0 );
        Information.Filled_Line( 4, 16, 16, 4, Filler );
        Information.Filled_Line( 4, 16, 16, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_48 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 1 *)
    Procedure Plot_49( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_49 starting' );
       {$EndIf}
        Information.Filled_Arc( 2, 8, 3, 4, 270, 0 );
        Information.Filled_Line( 6, 10, 18, 10, Filler );
        Information.Filled_Line( 2, 11, 18, 11, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 18, 9, 18, 12, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_49 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 2 *)
    Procedure Plot_50( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_50 starting' );
       {$EndIf}
        Information.Plot_Arc( 8, 9, 8, 7, 270, 160 );
        Information.Plot_Arc( 18, 9, 7, 3, 90, 180 );
        Information.Outline_Arc( 8, 9, 8, 7, 270, 160, 1, 0 );
        Information.Outline_Arc( 18, 9, 7, 3, 90, 180, 1, 0 );
        Information.Filled_Line( 18, 3, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_50 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 3 *)
    Procedure Plot_51( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_51 starting' );
       {$EndIf}
        Information.Plot_Arc( 5, 10, 10, 4, 270, 180 );
        Information.Plot_Arc( 14, 10, 10, 5, 180, 90 );
        Information.Outline_Arc( 5, 10, 10, 4, 260, 180, 1, 0 );
        Information.Outline_Arc( 14, 10, 10, 5, 180, 100, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_51 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 4 *)
    Procedure Plot_52( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_52 starting' );
       {$EndIf}
        Information.Filled_Line( 14, 3, 14, 18, Filler );
        Information.Filled_Line( 18, 15, 18, 18, Filler );
        Information.Filled_Line( 2, 16, 14, 2, Filler );
        Information.Filled_Line( 2, 17, 14, 3, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 16, 18, 16, Filler );
        Information.Filled_Line( 2, 17, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_52 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 5 *)
    Procedure Plot_53( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_53 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 8, 5, 180, 90 );
        Information.Filled_Line( 2, 2, 9, 3, Filler );
        Information.Filled_Line( 9, 4, 2, 3, Filler );
        Information.Outline_Arc( 14, 10, 8, 5, 180, 90, 1, 0 );
        Information.Filled_Line( 2, 3, 2, 18, Filler );
        Information.Filled_Line( 9, 4, 9, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_53 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 6 *)
    Procedure Plot_54( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_54 starting' );
       {$EndIf}
        Information.Plot_Line( 9, 10, 10, 2 );
        Information.Plot_Arc( 10, 10, 8, 9, 60, 270 );
        Information.Plot_Arc( 14, 10, 8, 5, 270, 90 );
        Information.Outline_Arc( 10, 10, 8, 9, 60, 270, 1, 0 );
        Information.Outline_Arc( 14, 10, 8, 5, 270, 90, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_54 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 7 *)
    Procedure Plot_55( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_55 starting' );
       {$EndIf}
        Information.Filled_Line( 3, 2, 2, 2, Filler );
        Information.Filled_Line( 2, 3, 3, 3, Filler );
        Information.Filled_Line( 2, 17, 18, 9, Filler );
        Information.Filled_Line( 2, 18, 18, 10, Filler );
        Information.Filled_Line( 2, 3, 2, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 18, 8, 18, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_55 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 8 *)
    Procedure Plot_56( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_56 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 5, 10, 6, 4 );
        Information.Plot_Ellipse( 14, 10, 8, 5 );
        Information.Outline_Ellipse( 5, 10, 6, 4, 1, 0 );
        Information.Outline_Ellipse( 14, 10, 8, 5, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_56 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* 9 *)
    Procedure Plot_57( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_57 starting' );
       {$EndIf}
        Information.Plot_Line( 11, 10, 10, 18 );
        Information.Plot_Arc( 10, 10, 8, 9, 250, 90 );
        Information.Plot_Arc( 6, 10, 7, 5, 90, 270 );
        Information.Outline_Arc( 10, 10, 8, 9, 250, 90, 1, 0 );
        Information.Outline_Arc( 6, 10, 7, 5, 90, 270, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_57 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

  (* : *)
    Procedure Plot_58( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_58 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 12, 10, 2, 2 );
        Information.Filled_Ellipse( 18, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_58 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ; *)
    Procedure Plot_59( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_59 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 12, 10, 2, 2 );
        Information.Filled_Ellipse( 18, 10, 2, 2 );
        Information.Draw( Filler );
        Information.Filled_Line( 19, 10, 21, 8, Filler );
        Information.Filled_Line( 19, 11, 21, 9, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_59 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* < *)
    Procedure Plot_60( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_60 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 17, 10, 1, Filler );
        Information.Filled_Line( 10, 3, 2, 19, Filler );
        Information.Filled_Line( 10, 1, 18, 17, Filler );
        Information.Filled_Line( 18, 19, 10, 3, Filler );
        Information.Filled_Line( 10, 1, 10, 3, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_60 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* = *)
    Procedure Plot_61( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_61 starting' );
       {$EndIf}
        Information.Filled_Line( 8, 4, 9, 4, Filler );
        Information.Filled_Line( 8, 16, 9, 16, Filler );
        Information.Filled_Line( 12, 4, 13, 4, Filler );
        Information.Filled_Line( 12, 16, 13, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_61 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* > *)
    Procedure Plot_62( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_62 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 1, 10, 17, Filler );
        Information.Filled_Line( 2, 3, 10, 19, Filler );
        Information.Filled_Line( 10, 17, 10, 19, Filler );
        Information.Filled_Line( 10, 17, 18, 1, Filler );
        Information.Filled_Line( 10, 19, 18, 3, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_62 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ? *)
    Procedure Plot_63( Var Information: Font_Draw_Type; Var Filler: Filler_Type );  Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_63 starting' );
       {$EndIf}
        Information.Plot_Arc( 6, 10, 8, 5, 270, 170 );
        Information.Outline_Arc( 6, 10, 8, 5, 270, 170, 1, 0 );
        Information.Filled_Line( 11, 9, 14, 9, Filler );
        Information.Filled_Line( 11, 11, 14, 11, Filler );
        Information.Filled_Ellipse( 18, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_63 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* @ *)
    Procedure Plot_64( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_64 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 12, 4, 4 );
        Information.Plot_Arc( 10, 10, 7, 9, 325, 290 );
        Information.Outline_Ellipse( 10, 12, 4, 4, 1, 0 );
        Information.Outline_Arc( 10, 10, 8, 9, 325, 290, 1, 0 );
        Information.Filled_Line( 14, 16, 6, 16, Filler );
        Information.Filled_Line( 6, 16, 7, 17, Filler );
        Information.Filled_Line( 7, 17, 13, 17, Filler );
        Information.Filled_Line( 13, 17, 14, 16, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_64 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* A *)
    Procedure Plot_65( Var Information: Font_Draw_Type; Var Filler: Filler_Type );  Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_65 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 9, 18, 1, Filler );
        Information.Filled_Line( 2, 9, 18, 18, Filler );
        Information.Filled_Line( 4, 9, 18, 2, Filler );
        Information.Filled_Line( 4, 9, 18, 17, Filler );
        Information.Filled_Line( 14, 4, 14, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_65 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* B *)
    Procedure Plot_66( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_66 starting' );
       {$EndIf}
        Information.Plot_Arc( 6, 10, 4, 4, 270, 90 );
        Information.Plot_Arc( 14, 12, 4, 4, 270, 90 );
        Information.Filled_Line( 2, 2, 2, 10, Filler );
        Information.Filled_Line( 10, 4, 10, 12, Filler );
        Information.Filled_Line( 18, 2, 18, 12, Filler );
        Information.Outline_Arc( 6, 10, 4, 4, 265, 90, 1, 0 );
        Information.Outline_Arc( 14, 12, 4, 4, 270, 90, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_66 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* C *)
    Procedure Plot_67( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_67 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 9, 30, 330 );
        Information.Outline_Arc( 10, 10, 8, 9, 30, 330, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_67 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* D *)
    Procedure Plot_68( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_68 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 8, 270, 90 );
        Information.Filled_Line( 2, 2, 2, 10, Filler );
        Information.Filled_Line( 18, 2, 18, 10, Filler );
        Information.Outline_Arc( 10, 10, 8, 8, 270, 90, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_68 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* E *)
    Procedure Plot_69( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_69 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Arc( 4, 16, 2, 2, 0, 90 );
        Information.Filled_Line( 2, 18, 4, 18, Filler );
        Information.Filled_Arc( 8, 12, 2, 2, 270, 360 );
        Information.Filled_Arc( 12, 12, 2, 2, 0, 90 );
        Information.Filled_Line( 8, 14, 12, 14, Filler );
        Information.Filled_Arc( 16, 16, 2, 2, 270, 360 );
        Information.Filled_Line( 16, 18, 18, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 2, 18, Filler );
        Information.Filled_Line( 10, 4, 10, 14, Filler );
        Information.Filled_Line( 18, 2, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_69 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* F *)
    Procedure Plot_70( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_70 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Arc( 4, 16, 2, 2, 0, 90 );
        Information.Filled_Line( 2, 18, 4, 18, Filler );
        Information.Filled_Arc( 8, 12, 2, 2, 270, 0 );
        Information.Filled_Arc( 12, 12, 2, 2, 0, 90 );
        Information.Filled_Line( 8, 14, 12, 14, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 2, 18, Filler );
        Information.Filled_Line( 10, 4, 10, 14, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_70 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* G *)
    Procedure Plot_71( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_71 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 9, 60, 299 );
        Information.Outline_Arc( 10, 10, 8, 9, 60, 299, 1, 0 );
        Information.Filled_Line( 10, 13, 18, 13, Filler );
        Information.Filled_Line( 10, 14, 18, 14, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 10, 10, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_71 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* H *)
    Procedure Plot_72( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_72 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 4, 10, 16, Filler );
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Line( 18, 15, 18, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Line( 2, 16, 18, 16, Filler );
        Information.Filled_Line( 2, 17, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_72 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* I *)
    Procedure Plot_73( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_73 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 8, 2, 11, Filler );
        Information.Filled_Line( 18, 8, 18, 11, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 9, 18, 9, Filler );
        Information.Filled_Line( 2, 10, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_73 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* J *)
    Procedure Plot_74( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_74 starting' );
       {$EndIf}
        Information.Plot_Arc( 12, 10, 6, 6, 180, 360 );
        Information.Filled_Line( 2, 14, 2, 17, Filler );
        Information.Outline_Arc( 12, 10, 6, 6, 180, 360, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 15, 12, 15, Filler );
        Information.Filled_Line( 2, 16, 12, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_74 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* K *)
    Procedure Plot_75( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_75 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Line( 2, 14, 2, 17, Filler );
        Information.Filled_Line( 18, 14, 18, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 13, 4, Filler );
        Information.Filled_Line( 14, 4, 18, 4, Filler );
        Information.Filled_Line( 2, 15, 13, 4, Filler );
        Information.Filled_Line( 2, 16, 14, 4, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 7, 18, 15, Filler );
        Information.Filled_Line( 10, 8, 18, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_75 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* L *)
    Procedure Plot_76( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_76 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Arc( 16, 16, 2, 2, 270, 360 );
        Information.Filled_Line( 16, 18, 18, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 18, 2, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_76 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

  (* M *)
    Procedure Plot_77( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_77 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 2, 4, Filler );
        Information.Filled_Line( 2, 16, 2, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Line( 18, 15, 18, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 3, 4, 18, 4, Filler );
        Information.Filled_Line( 3, 16, 18, 16, Filler );
        Information.Filled_Line( 2, 17, 18, 17, Filler );
        Information.Filled_Line( 3, 4, 15, 10, Filler );
        Information.Filled_Line( 3, 16, 15, 10, Filler );
        Information.Filled_Line( 2, 4, 14, 10, Filler );
        Information.Filled_Line( 2, 16, 14, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_77 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* N *)
    Procedure Plot_78( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_78 starting' );
       {$EndIf}
        Information.Filled_Point( 2, 2 );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Point( 18, 18 );
        Information.Filled_Line( 2, 4, 18, 17, Filler );
        Information.Filled_Line( 2, 3, 18, 16, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Line( 2, 16, 18, 16, Filler );
        Information.Filled_Line( 2, 17, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_78 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* O *)
    Procedure Plot_79( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_79 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 8, 9 );
        Information.Outline_Ellipse( 10, 10, 8, 9, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_79 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* P *)
    Procedure Plot_80( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_80 starting' );
       {$EndIf}
        Information.Plot_Arc( 6, 10, 6, 4, 270, 90 );
        Information.Filled_Line( 2, 2, 2, 11, Filler );
        Information.Filled_Line( 10, 4, 10, 11, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Outline_Arc( 6, 10, 6, 4, 270, 90, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_80 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Q *)
    Procedure Plot_81( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_81 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 8, 9 );
        Information.Outline_Ellipse( 10, 10, 8, 9, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 14, 14, 18, 18, Filler );
        Information.Filled_Line( 14, 13, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_81 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* R *)
    Procedure Plot_82( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_82 starting' );
       {$EndIf}
        Information.Plot_Arc( 18, 10, 6, 8, 0, 90 );
        Information.Procedures^[ 80 ]( Information, Filler );
        Information.Outline_Arc( 18, 10, 6, 8, 0, 90, 1, 0 );
        Information.Filled_Line( 18, 14, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_82 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* S *)
    Procedure Plot_83( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_83 starting' );
       {$EndIf}
        Information.Plot_Arc( 5, 10, 9, 4, 0, 270 );
        Information.Plot_Arc( 14, 10, 10, 5, 180, 90 );
        Information.Outline_Arc( 5, 10, 9, 4, 0, 270, 1, 0 );
        Information.Outline_Arc( 14, 10, 10, 5, 180, 90, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_83 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* T *)
    Procedure Plot_84( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_84 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 4, 2, Filler );
        Information.Filled_Arc( 4, 4, 2, 2, 90, 180 );
        Information.Filled_Line( 2, 17, 4, 17, Filler );
        Information.Filled_Arc( 4, 15, 2, 2, 0, 90 );
        Information.Filled_Line( 2, 2, 2, 17, Filler );
        Information.Filled_Line( 18, 8, 18, 11, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 9, 18, 9, Filler );
        Information.Filled_Line( 2, 10, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_84 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* U *)
    Procedure Plot_85( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_85 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 7, 8, 180, 360 );
        Information.Outline_Arc( 10, 10, 7, 8, 180, 360, 1, 0 );
        Information.Filled_Line( 2, 3, 10, 3, Filler );
        Information.Filled_Line( 2, 4, 10, 4, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 16, 10, 16, Filler );
        Information.Filled_Line( 2, 17, 10, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_85 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* V *)
    Procedure Plot_86( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_86 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 10, Filler );
        Information.Filled_Line( 2, 4, 16, 10, Filler );
        Information.Filled_Line( 2, 16, 16, 10, Filler );
        Information.Filled_Line( 2, 17, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_86 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* W *)
    Procedure Plot_87( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_87 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 5, Filler );
        Information.Filled_Line( 2, 4, 17, 6, Filler );
        Information.Filled_Line( 2, 16, 17, 14, Filler );
        Information.Filled_Line( 2, 17, 18, 15, Filler );
        Information.Filled_Line( 17, 6, 6, 10, Filler );
        Information.Filled_Line( 17, 14, 6, 10, Filler );
        Information.Filled_Line( 18, 7, 9, 10, Filler );
        Information.Filled_Line( 18, 13, 9, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_87 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* X *)
    Procedure Plot_88( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_88 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 3, 10, 9, Filler );
        Information.Filled_Line( 2, 4, 10, 10, Filler );
        Information.Filled_Line( 10, 10, 18, 16, Filler );
        Information.Filled_Line( 10, 11, 18, 17, Filler );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 10, 18, 4, Filler );
        Information.Filled_Line( 10, 9, 18, 3, Filler );
        Information.Filled_Line( 2, 16, 10, 10, Filler );
        Information.Filled_Line( 2, 17, 10, 11, Filler );
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 18, 15, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_88 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Y *)
    Procedure Plot_89( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_89 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 16, 10, 10, Filler );
        Information.Filled_Line( 2, 17, 10, 11, Filler );
        Information.Filled_Line( 2, 3, 10, 9, Filler );
        Information.Filled_Line( 2, 4, 10, 10, Filler );
        Information.Filled_Line( 18, 8, 18, 12, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
        Information.Filled_Line( 10, 9, 18, 9, Filler );
        Information.Filled_Line( 10, 11, 18, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_89 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Z *)
    Procedure Plot_90( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_90 starting' );
       {$EndIf}
        Information.Filled_Line( 4, 2, 2, 2, Filler );
        Information.Filled_Arc( 4, 4, 2, 2, 90, 180 );
        Information.Filled_Line( 18, 18, 16, 18, Filler );
        Information.Filled_Arc( 16, 16, 2, 2, 270, 0 );
        Information.Filled_Line( 2, 17, 18, 2, Filler );
        Information.Filled_Line( 2, 18, 18, 3, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 4, 2, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_90 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* [ *)
    Procedure Plot_91( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_91 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 5, 20, 5, Filler );
        Information.Filled_Line( 2, 6, 20, 6, Filler );
        Information.Filled_Line( 2, 6, 2, 12, Filler );
        Information.Filled_Line( 20, 6, 20, 12, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_91 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* \ *)
    Procedure Plot_92( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_92 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 18, 17, Filler );
        Information.Filled_Line( 2, 3, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_92 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ] *)
    Procedure Plot_93( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_93 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 14, 20, 14, Filler );
        Information.Filled_Line( 2, 15, 20, 15, Filler );
        Information.Filled_Line( 2, 8, 2, 14, Filler );
        Information.Filled_Line( 20, 8, 20, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_93 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ^ *)
    Procedure Plot_94( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_94 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 10, 8, 2, Filler );
        Information.Filled_Line( 2, 10, 8, 18, Filler );
        Information.Filled_Line( 3, 10, 8, 3, Filler );
        Information.Filled_Line( 3, 10, 8, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_94 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* _ *)
    Procedure Plot_95( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_95 starting' );
       {$EndIf}
        Information.Filled_Line( 21, 2, 22, 2, Filler );
        Information.Filled_Line( 21, 18, 22, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_95 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ` *)
    Procedure Plot_96( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_96 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 6, 4, 8, Filler );
        Information.Filled_Line( 2, 5, 4, 7, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_96 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* a *)
    Procedure Plot_97( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_97 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 16, 8, 6, 3 );
        Information.Plot_Arc( 12, 8, 6, 3, 0, 125 );
        Information.Outline_Ellipse( 16, 8, 6, 3, 1, 0 );
        Information.Outline_Arc( 12, 8, 6, 3, 0, 125, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 12, 13, 18, 13, Filler );
        Information.Filled_Line( 12, 14, 18, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_97 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* b *)
    Procedure Plot_98( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_98 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 4, 4, 270, 90 );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Outline_Arc( 14, 10, 4, 4, 270, 90, 1, 0 );
        Information.Filled_Line( 10, 4, 10, 10, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 18, 2, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_98 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* c *)
    Procedure Plot_99( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_99 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 8, 5, 30, 330 );
        Information.Outline_Arc( 14, 10, 8, 5, 30, 330, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_99 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* d *)
    Procedure Plot_100( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_100 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 6, 4, 4, 90, 270 );
        Information.Outline_Arc( 14, 6, 4, 4, 90, 270, 1, 0 );
        Information.Filled_Line( 2, 16, 18, 16, Filler );
        Information.Filled_Line( 2, 17, 18, 17, Filler );
        Information.Filled_Line( 10, 6, 10, 16, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 18, 6, 18, 18, Filler );
        Information.Filled_Line( 2, 15, 2, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_100 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* e *)
    Procedure Plot_101( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_101 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 8, 5, 0, 310 );
        Information.Outline_Arc( 14, 10, 8, 5, 0, 310, 1, 0 );
        Information.Filled_Line( 14, 3, 14, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_101 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* f *)
    Procedure Plot_102( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_102 starting' );
       {$EndIf}
        Information.Plot_Arc( 8, 10, 6, 6, 45, 180 );
        Information.Outline_Arc( 8, 10, 6, 6, 45, 180, 1, 0 );
        Information.Filled_Line( 12, 3, 12, 10, Filler );
        Information.Filled_Line( 18, 3, 18, 6, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 8, 4, 18, 4, Filler );
        Information.Filled_Line( 8, 5, 18, 5, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_102 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* g *)
    Procedure Plot_103( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_103 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 14, 10, 8, 4 );
        Information.Plot_Arc( 17, 10, 8, 4, 220, 0 );
        Information.Outline_Ellipse( 14, 10, 8, 4, 1, 0 );
        Information.Outline_Arc( 17, 10, 8, 4, 220, 0, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 17, 17, 17, Filler );
        Information.Filled_Line( 10, 18, 17, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_103 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* h *)
    Procedure Plot_104( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_104 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 6, 4, 0, 180 );
        Information.Filled_Line( 2, 2, 2, 5, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Line( 18, 15, 18, 18, Filler );
        Information.Outline_Arc( 14, 10, 7, 4, 0, 180, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Line( 14, 16, 18, 16, Filler );
        Information.Filled_Line( 14, 17, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_104 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* i *)
    Procedure Plot_105( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_105 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 6, 10, 2, 2 );
        Plot_i( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_105 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* j *)
    Procedure Plot_106( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_106 starting' );
       {$EndIf}
        Information.Plot_Arc( 17, 9, 5, 4, 180, 360 );
        Information.Filled_Ellipse( 6, 14, 2, 2 );
        Information.Filled_Line( 10, 12, 10, 16, Filler );
        Information.Outline_Arc( 17, 9, 6, 4, 180, 360, 2, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 13, 17, 13, Filler );
        Information.Filled_Line( 10, 15, 17, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_106 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* k *)
    Procedure Plot_107( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_107 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 2, 4, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Line( 14, 4, 14, 8, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 14, 8, 10, 14, Filler );
        Information.Filled_Line( 14, 7, 10, 13, Filler );
        Information.Filled_Line( 14, 7, 18, 13, Filler );
        Information.Filled_Line( 14, 8, 18, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_107 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* l *)
    Procedure Plot_108( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_108 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 10, 18, 10, Filler );
        Information.Filled_Line( 2, 11, 18, 11, Filler );
        Information.Filled_Line( 2, 9, 2, 10, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 18, 9, 18, 12, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_108 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* m *)
    Procedure Plot_109( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_109 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 6, 4, 4, 0, 180 );
        Information.Plot_Arc( 14, 13, 4, 4, 0, 180 );
        Information.Outline_Arc( 14, 6, 4, 4, 0, 180, 1, 0 );
        Information.Filled_Line( 14, 9, 18, 9, Filler );
        Information.Filled_Line( 14, 10, 18, 10, Filler );
        Information.Draw( Filler );
        Information.Outline_Arc( 14, 13, 4, 4, 0, 180, 1, 0 );
        Information.Filled_Line( 10, 2, 18, 2, Filler );
        Information.Filled_Line( 10, 3, 18, 3, Filler );
        Information.Filled_Line( 14, 16, 18, 16, Filler );
        Information.Filled_Line( 14, 17, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_109 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* n *)
    Procedure Plot_110( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_110 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 6, 4, 0, 180 );
        Information.Outline_Arc( 14, 10, 7, 4, 0, 180, 1, 0 );
        Information.Filled_Line( 14, 16, 18, 16, Filler );
        Information.Filled_Line( 14, 17, 18, 17, Filler );
        Information.Filled_Line( 10, 2, 10, 4, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 18, 3, Filler );
        Information.Filled_Line( 10, 4, 18, 4, Filler );
        Information.Filled_Line( 18, 15, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_110 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* o *)
    Procedure Plot_111( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_111 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 14, 10, 8, 5 );
        Information.Outline_Ellipse( 14, 10, 8, 5, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_111 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* p *)
    Procedure Plot_112( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_112 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 13, 11, 8, 4 );
        Information.Outline_Ellipse( 13, 11, 8, 4, 1, 0 );
        Information.Filled_Line( 10, 2, 10, 3, Filler );
        Information.Filled_Line( 21, 2, 21, 5, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 21, 3, Filler );
        Information.Filled_Line( 10, 4, 21, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_112 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* q *)
    Procedure Plot_113( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_113 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 13, 10, 8, 4 );
        Information.Outline_Ellipse( 13, 10, 8, 4, 1, 0 );
        Information.Filled_Line( 10, 18, 10, 19, Filler );
        Information.Filled_Line( 21, 16, 21, 19, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 17, 21, 17, Filler );
        Information.Filled_Line( 10, 18, 21, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_113 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* r *)
    Procedure Plot_114( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_114 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 9, 6, 4, 0, 180 );
        Information.Outline_Arc( 14, 9, 6, 4, 0, 180, 1, 0 );
        Information.Filled_Line( 10, 2, 10, 5, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 18, 3, Filler );
        Information.Filled_Line( 10, 4, 18, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_114 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* s *)
    Procedure Plot_115( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_115 starting' );
       {$EndIf}
        Information.Plot_Arc( 11, 10, 5, 2, 0, 270 );
        Information.Plot_Arc( 16, 10, 6, 3, 180, 90 );
        Information.Outline_Arc( 11, 10, 5, 2, 0, 270, 1, 0 );
        Information.Outline_Arc( 16, 10, 6, 3, 180, 90, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_115 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* t *)
    Procedure Plot_116( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_116 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 12, 2, 5, 180, 350 );
        Information.Outline_Arc( 14, 12, 3, 5, 180, 350, 1, 0 );
        Information.Filled_Line( 14, 9, 6, 9, Filler );
        Information.Filled_Line( 14, 10, 6, 10, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 8, 6, 8, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_116 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* u *)
    Procedure Plot_117( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_117 starting' );
       {$EndIf}
        Information.Plot_Arc( 13, 10, 7, 6, 180, 0 );
        Information.Filled_Line( 10, 2, 10, 3, Filler );
        Information.Filled_Line( 10, 15, 10, 16, Filler );
        Information.Outline_Arc( 13, 10, 7, 6, 180, 0, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 14, 3, Filler );
        Information.Filled_Line( 10, 4, 14, 4, Filler );
        Information.Filled_Line( 10, 16, 18, 16, Filler );
        Information.Filled_Line( 10, 17, 18, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_117 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* v *)
    Procedure Plot_118( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_118 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 10, 5, Filler );
        Information.Filled_Line( 10, 15, 10, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 19, 10, Filler );
        Information.Filled_Line( 10, 4, 17, 10, Filler );
        Information.Filled_Line( 10, 16, 17, 10, Filler );
        Information.Filled_Line( 10, 17, 19, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_118 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* w *)
    Procedure Plot_119( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_119 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 10, 5, Filler );
        Information.Filled_Line( 10, 15, 10, 18, Filler );
        Information.Filled_Line( 18, 6, 12, 10, Filler );
        Information.Filled_Line( 18, 5, 11, 10, Filler );
        Information.Filled_Line( 18, 14, 12, 10, Filler );
        Information.Filled_Line( 18, 15, 11, 10, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 18, 5, Filler );
        Information.Filled_Line( 10, 4, 18, 6, Filler );
        Information.Filled_Line( 10, 16, 18, 14, Filler );
        Information.Filled_Line( 10, 17, 18, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_119 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* x *)
    Procedure Plot_120( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_120 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 10, 5, Filler );
        Information.Filled_Line( 18, 14, 18, 17, Filler );
        Information.Filled_Line( 10, 16, 18, 3, Filler );
        Information.Filled_Line( 10, 17, 18, 4, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 15, 10, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
        Information.Filled_Line( 10, 3, 18, 15, Filler );
        Information.Filled_Line( 10, 4, 18, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_120 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* y *)
    Procedure Plot_121( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_121 starting' );
       {$EndIf}
        Information.Plot_Arc( 11, 10, 6, 6, 180, 0 );
        Information.Plot_Arc( 17, 10, 6, 4, 220, 0 );
        Information.Filled_Line( 10, 3, 11, 3, Filler );
        Information.Filled_Line( 10, 4, 11, 4, Filler );
        Information.Filled_Line( 17, 16, 10, 16, Filler );
        Information.Filled_Line( 17, 17, 10, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 10, 4, Filler );
        Information.Filled_Line( 10, 16, 10, 18, Filler );
        Information.Outline_Arc( 11, 10, 7, 6, 180, 0, 1, 0 );
        Information.Outline_Arc( 17, 10, 7, 4, 220, 0, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_121 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* z *)
    Procedure Plot_122( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_122 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 10, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 11, 2, Filler );
        Information.Filled_Line( 10, 3, 11, 2, Filler );
        Information.Filled_Line( 17, 18, 18, 18, Filler );
        Information.Filled_Line( 17, 18, 18, 17, Filler );
        Information.Filled_Line( 10, 17, 18, 2, Filler );
        Information.Filled_Line( 10, 18, 18, 3, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_122 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* { *)
    Procedure Plot_123( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_123 starting' );
       {$EndIf}
        Information.Plot_Arc( 7, 10, 6, 6, 90, 180 );
        Information.Plot_Arc( 15, 10, 6, 6, 180, 270 );
        Information.Plot_Arc( 9, 2, 2, 2, 270, 360 );
        Information.Plot_Arc( 13, 2, 2, 2, 0, 90 );
        Information.Outline_Arc( 7, 10, 6, 6, 90, 180, 1, 1 );
        Information.Filled_Line( 1, 10, 2, 10, Filler );
        Information.Outline_Arc( 15, 10, 6, 6, 180, 270, 1, 1 );
        Information.Filled_Line( 20, 10, 21, 10, Filler );
        Information.Filled_Arc( 9, 2, 2, 2, 270, 360 );
        Information.Filled_Arc( 13, 2, 2, 2, 0, 90 );
        Information.Filled_Line( 7, 5, 15, 5, Filler );
        Information.Filled_Line( 13, 4, 15, 4, Filler );
        Information.Filled_Line( 7, 4, 9, 4, Filler );
        Information.Filled_Line( 11, 2, 11, 5, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_123 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* | *)
    Procedure Plot_124( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_124 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 10, 9, 10, Filler );
        Information.Filled_Line( 2, 11, 9, 11, Filler );
        Information.Filled_Line( 11, 10, 18, 10, Filler );
        Information.Filled_Line( 11, 11, 18, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_124 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* } *)
    Procedure Plot_125( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_125 starting' );
       {$EndIf}
        Information.Plot_Arc( 7, 10, 6, 6, 0, 90 );
        Information.Plot_Arc( 15, 10, 6, 6, 270, 0 );
        Information.Plot_Arc( 9, 18, 2, 2, 180, 270 );
        Information.Plot_Arc( 13, 18, 2, 2, 90, 180 );
        Information.Outline_Arc( 7, 10, 6, 6, 0, 90, 1, 1 );
        Information.Filled_Line( 1, 10, 2, 10, Filler );
        Information.Filled_Arc( 9, 18, 2, 2, 180, 270 );
        Information.Filled_Line( 13, 16, 15, 16, Filler );
        Information.Filled_Line( 7, 15, 15, 15, Filler );
        Information.Draw( Filler );
        Information.Outline_Arc( 15, 10, 6, 6, 270, 0, 1, 1 );
        Information.Filled_Line( 20, 10, 21, 10, Filler );
        Information.Filled_Arc( 13, 18, 2, 2, 90, 180 );
        Information.Filled_Line( 7, 16, 9, 16, Filler );
        Information.Filled_Line( 7, 15, 15, 15, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_125 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ~ *)
    Procedure Plot_126( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_126 starting' );
       {$EndIf}
        Information.Outline_Arc( 6, 6, 5, 2, 0, 180, 1, 1 );
        Information.Outline_Arc( 6, 15, 5, 2, 180, 0, 1, 1 );
        Information.Filled_Line( 6, 10, 6, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_126 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Triangle *)
    Procedure Plot_127( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_127 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 10, 14, 2, Filler );
        Information.Filled_Line( 3, 10, 13, 3, Filler );
        Information.Filled_Line( 2, 10, 14, 18, Filler );
        Information.Filled_Line( 3, 10, 13, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_127 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ä *)
    Procedure Plot_128( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_128 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 8, 30, 330 );
        Information.Outline_Arc( 10, 10, 8, 8, 30, 330, 1, 0 );
        Information.Filled_Line( 18, 10, 21, 14, Filler );
        Information.Filled_Line( 18, 9, 21, 13, Filler );
        Information.Filled_Line( 21, 4, 21, 13, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_128 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Å *)
    Procedure Plot_129( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_129 starting' );
       {$EndIf}
        Double_Dot( Information );
        Information.Procedures^[ 117 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_129 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ç *)
    Procedure Plot_130( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_130 starting' );
       {$EndIf}
        Up_Accent( Information, Filler );
        Information.Procedures^[ 101 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_130 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* É *)
    Procedure Plot_131( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_131 starting' );
       {$EndIf}
        Carot( Information, Filler );
        Information.Procedures^[ 97 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_131 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ñ *)
    Procedure Plot_132( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_132 starting' );
       {$EndIf}
        Double_Dot( Information );
        Information.Procedures^[ 97 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_132 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ö *)
    Procedure Plot_133( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_133 starting' );
       {$EndIf}
        Down_Accent( Information, Filler );
        Information.Procedures^[ 97 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_133 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ü *)
    Procedure Plot_134( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_134 starting' );
       {$EndIf}
        Halo( Information, 6, 8 );
        Information.Procedures^[ 97 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_134 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* á *)
    Procedure Plot_135( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_135 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 10, 8, 4, 30, 330 );
        Information.Outline_Arc( 14, 10, 8, 4, 30, 330, 1, 0 );
        Information.Filled_Line( 18, 9, 21, 13, Filler );
        Information.Filled_Line( 18, 10, 21, 14, Filler );
        Information.Filled_Line( 21, 4, 21, 13, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_135 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* à *)
    Procedure Plot_136( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_136 starting' );
       {$EndIf}
        Carot( Information, Filler );
        Information.Procedures^[ 101 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_136 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* â *)
    Procedure Plot_137( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_137 starting' );
       {$EndIf}
        Double_Dot( Information );
        Information.Procedures^[ 101 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_137 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ä *)
    Procedure Plot_138( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_138 starting' );
       {$EndIf}
        Down_Accent( Information, Filler );
        Information.Procedures^[ 101 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_138 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ã *)
    Procedure Plot_139( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_139 starting' );
       {$EndIf}
        Double_Dot( Information );
        Plot_i( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_139 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* å *)
    Procedure Plot_140( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_140 starting' );
       {$EndIf}
        Carot( Information, Filler );
        Plot_i( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_140 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ç *)
    Procedure Plot_141( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_141 starting' );
       {$EndIf}
        Down_Accent( Information, Filler );
        Plot_i( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_141 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* é *)
    Procedure Plot_142( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_142 starting' );
       {$EndIf}
        Double_Dot( Information );
        Plot_A( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_142 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* è *)
    Procedure Plot_143( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_143 starting' );
       {$EndIf}
        Halo( Information, 4, 10 );
        Plot_A( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_143 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ê *)
    Procedure Plot_144( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_144 starting' );
       {$EndIf}
        Up_Accent( Information, Filler );
        Information.Filled_Line( 10, 3, 18, 3, Filler );
        Information.Filled_Line( 14, 4, 14, 14, Filler );
        Information.Filled_Line( 10, 4, 18, 4, Filler );
        Information.Filled_Line( 10, 18, 11, 18, Filler );
        Information.Filled_Line( 10, 17, 11, 18, Filler );
        Information.Filled_Line( 17, 18, 18, 18, Filler );
        Information.Filled_Line( 17, 18, 18, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 10, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_144 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ë *)
    Procedure Plot_145( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_145 starting' );
       {$EndIf}
        Information.Plot_Arc( 12, 6, 4, 2, 0, 180 );
        Information.Plot_Ellipse( 16, 6, 4, 2 );
        Information.Plot_Arc( 14, 14, 4, 4, 0, 310 );
        Information.Outline_Arc( 12, 6, 4, 2, 0, 180, 1, 0 );
        Information.Outline_Ellipse( 16, 6, 4, 2, 1, 0 );
        Information.Outline_Arc( 14, 14, 4, 4, 0, 310, 1, 0 );
        Information.Filled_Line( 14, 11, 14, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 12, 9, 18, 9, Filler );
        Information.Filled_Line( 12, 10, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_145 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* í *)
    Procedure Plot_146( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_146 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 6, 18, 2, Filler );
        Information.Filled_Line( 4, 6, 18, 3, Filler );
        Information.Filled_Line( 2, 6, 18, 10, Filler );
        Information.Filled_Line( 4, 6, 18, 9, Filler );
        Information.Filled_Line( 2, 11, 18, 11, Filler );
        Information.Filled_Line( 2, 12, 18, 12, Filler );
        Information.Filled_Line( 2, 18, 3, 18, Filler );
        Information.Filled_Line( 2, 17, 3, 18, Filler );
        Information.Filled_Line( 17, 18, 18, 18, Filler );
        Information.Filled_Line( 17, 18, 18, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 4, 10, 8, Filler );
        Information.Filled_Line( 2, 10, 2, 18, Filler );
        Information.Filled_Line( 10, 12, 10, 17, Filler );
        Information.Filled_Line( 18, 10, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_146 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ì *)
    Procedure Plot_147( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_147 starting' );
       {$EndIf}
        Carot( Information, Filler );
        Information.Procedures^[ 111 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_147 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* î *)
    Procedure Plot_148( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_148 starting' );
       {$EndIf}
        Double_Dot( Information );
        Information.Procedures^[ 111 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_148 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ï *)
    Procedure Plot_149( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_149 starting' );
       {$EndIf}
        Down_Accent( Information, Filler );
        Information.Procedures^[ 111 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_149 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ñ *)
    Procedure Plot_150( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_150 starting' );
       {$EndIf}
        Carot( Information, Filler );
        Information.Procedures^[ 117 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_150 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ó *)
    Procedure Plot_151( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_151 starting' );
       {$EndIf}
        Down_Accent( Information, Filler );
        Information.Procedures^[ 117 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_151 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ò *)
    Procedure Plot_152( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_152 starting' );
       {$EndIf}
        Double_Dot( Information );
        Information.Procedures^[ 121 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_152 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ô *)
    Procedure Plot_153( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_153 starting' );
       {$EndIf}
        Double_Dot( Information );
        Information.Procedures^[ 111 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_153 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ö *)
    Procedure Plot_154( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_154 starting' );
       {$EndIf}
        Information.Plot_Arc( 12, 10, 6, 6, 180, 0 );
        Double_Dot( Information );
        Information.Filled_Line( 8, 4, 12, 4, Filler );
        Information.Filled_Line( 8, 5, 12, 5, Filler );
        Information.Filled_Line( 8, 15, 12, 15, Filler );
        Information.Filled_Line( 8, 16, 12, 16, Filler );
        Information.Draw( Filler );
        Information.Outline_Arc( 12, 10, 6, 6, 180, 0, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_154 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* õ *)
    Procedure Plot_155( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_155 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 4, 30, 330 );
        Information.Filled_Line( 2, 9, 6, 9, Filler );
        Information.Filled_Line( 14, 9, 18, 9, Filler );
        Information.Filled_Line( 2, 11, 6, 11, Filler );
        Information.Filled_Line( 14, 11, 18, 11, Filler );
        Information.Outline_Arc( 10, 10, 8, 4, 30, 330, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_155 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ú *)
    Procedure Plot_156( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_156 starting' );
       {$EndIf}
        Information.Plot_Arc( 8, 10, 6, 6, 60, 180 );
        Information.Plot_Arc( 16, 2, 2, 2, 270, 0 );
        Information.Plot_Arc( 14, 14, 4, 4, 270, 320 );
        Information.Outline_Arc( 8, 10, 7, 6, 60, 180, 1, 0 );
        Information.Outline_Arc( 16, 2, 2, 2, 270, 0, 1, 0 );
        Information.Outline_Arc( 14, 14, 4, 4, 270, 320, 1, 0 );
        Information.Filled_Line( 12, 2, 12, 14, Filler );
        Information.Filled_Line( 18, 2, 18, 14, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 8, 4, 16, 4, Filler );
        Information.Filled_Line( 8, 3, 16, 3, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_156 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ù *)
    Procedure Plot_157( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_157 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 2, 10, 9, Filler );
        Information.Filled_Line( 2, 3, 9, 10, Filler );
        Information.Filled_Line( 2, 18, 10, 11, Filler );
        Information.Filled_Line( 2, 17, 9, 10, Filler );
        Information.Filled_Line( 10, 9, 18, 9, Filler );
        Information.Filled_Line( 10, 11, 18, 11, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 10, 17, Filler );
        Information.Filled_Line( 14, 3, 14, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_157 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* û *)
    Procedure Plot_158( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_158 starting' );
       {$EndIf}
        Information.Procedures^[ 80 ]( Information, Filler );
        Information.Outline_Arc( 16, 16, 3, 2, 180, 300, 1, 0 );
        Information.Filled_Line( 16, 13, 12, 13, Filler );
        Information.Filled_Line( 16, 14, 12, 14, Filler );
        Information.Filled_Line( 14, 10, 14, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_158 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ü *)
    Procedure Plot_159( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_159 starting' );
       {$EndIf}
        Information.Plot_Arc( 7, 13, 4, 4, 45, 180 );
        Information.Plot_Arc( 17, 6, 4, 4, 225, 0 );
        Information.Outline_Arc( 7, 13, 4, 4, 45, 180, 1, 0 );
        Information.Outline_Arc( 17, 6, 4, 4, 225, 0, 1, 0 );
        Information.Filled_Line( 11, 4, 11, 15, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 7, 9, 17, 9, Filler );
        Information.Filled_Line( 7, 10, 17, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_159 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* † *)
    Procedure Plot_160( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_160 starting' );
       {$EndIf}
        Up_Accent( Information, Filler );
        Information.Procedures^[ 97 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_160 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ° *)
    Procedure Plot_161( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_161 starting' );
       {$EndIf}
        Up_Accent( Information, Filler );
        Plot_i( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_161 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¢ *)
    Procedure Plot_162( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_162 starting' );
       {$EndIf}
        Up_Accent( Information, Filler );
        Information.Procedures^[ 111 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_162 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* £ *)
    Procedure Plot_163( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_163 starting' );
       {$EndIf}
        Up_Accent( Information, Filler );
        Information.Procedures^[ 117 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_163 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* § *)
    Procedure Plot_164( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_164 starting' );
       {$EndIf}
        Information.Procedures^[ 126 ]( Information, Filler );
        Information.Procedures^[ 110 ]( Information, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_164 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* • *)
    Procedure Plot_165( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_165 starting' );
       {$EndIf}
        Information.Outline_Arc( 4, 6, 5, 2, 0, 180, 1, 1 );
        Information.Outline_Arc( 4, 15, 5, 2, 180, 0, 1, 1 );
        Information.Filled_Line( 4, 10, 4, 11, Filler );
        Information.Filled_Line( 8, 3, 18, 3, Filler );
        Information.Filled_Line( 9, 4, 18, 4, Filler );
        Information.Filled_Line( 8, 16, 17, 16, Filler );
        Information.Filled_Line( 8, 17, 18, 17, Filler );
        Information.Filled_Line( 8, 4, 17, 16, Filler );
        Information.Filled_Line( 9, 4, 18, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_165 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¶ *)
    Procedure Plot_166( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_166 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 8, 6, 3 );
        Information.Plot_Arc( 6, 8, 6, 3, 0, 125 );
        Information.Outline_Ellipse( 10, 8, 6, 3, 1, 0 );
        Information.Outline_Arc( 6, 8, 6, 3, 0, 125, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 6, 13, 12, 13, Filler );
        Information.Filled_Line( 6, 14, 12, 14, Filler );
        Information.Filled_Line( 16, 2, 16, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_166 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ß *)
    Procedure Plot_167( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_167 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 8, 10, 8, 4 );
        Information.Filled_Line( 16, 2, 16, 18, Filler );
        Information.Outline_Ellipse( 8, 10, 8, 4, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_167 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ® *)
    Procedure Plot_168( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_168 starting' );
       {$EndIf}
        Information.Plot_Arc( 16, 10, 8, 5, 90, 0 );
        Information.Outline_Arc( 16, 10, 8, 5, 90, 0, 1, 0 );
        Information.Filled_Line( 8, 9, 11, 9, Filler );
        Information.Filled_Line( 8, 11, 11, 11, Filler );
        Information.Filled_Ellipse( 4, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_168 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* © *)
    Procedure Plot_169( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_169 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 18, 11, 18, Filler );
        Information.Filled_Line( 10, 2, 18, 2, Filler );
        Information.Filled_Line( 11, 3, 18, 3, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_169 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ™ *)
    Procedure Plot_170( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_170 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 11, 2, Filler );
        Information.Filled_Line( 10, 18, 18, 18, Filler );
        Information.Filled_Line( 11, 17, 18, 17, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_170 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ´ *)
    Procedure Plot_171( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_171 starting' );
       {$EndIf}
        Information.Filled_Arc( 2, 2, 2, 2, 270, 0 );
        Information.Filled_Line( 4, 4, 10, 4, Filler );
        Information.Filled_Line( 2, 5, 10, 5, Filler );
        Information.Outline_Arc( 13, 13, 3, 3, 270, 160, 1, 0 );
        Information.Outline_Arc( 18, 14, 4, 2, 90, 180, 1, 0 );
        Information.Filled_Line( 18, 11, 18, 16, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 10, 6, Filler );
        Information.Filled_Line( 16, 3, 3, 15, Filler );
        Information.Filled_Line( 16, 4, 3, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_171 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¨ *)
    Procedure Plot_172( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_172 starting' );
       {$EndIf}
        Information.Filled_Arc( 2, 2, 2, 2, 270, 0 );
        Information.Filled_Line( 4, 4, 10, 4, Filler );
        Information.Filled_Line( 2, 5, 10, 5, Filler );
        Information.Filled_Line( 16, 3, 3, 15, Filler );
        Information.Filled_Line( 16, 4, 3, 16, Filler );
        Information.Filled_Line( 9, 15, 15, 10, Filler );
        Information.Filled_Line( 9, 16, 14, 12, Filler );
        Information.Filled_Line( 14, 17, 15, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 3, 10, 6, Filler );
        Information.Filled_Line( 9, 16, 17, 16, Filler );
        Information.Filled_Line( 9, 15, 17, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_172 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ≠ *)
    Procedure Plot_173( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_173 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 4, 10, 2, 2 );
        Information.Filled_Line( 16, 14, 8, 10, Filler );
        Information.Filled_Line( 16, 6, 8, 10, Filler );
        Information.Draw( Filler );
        Information.Filled_Ellipse( 16, 10, 4, 4 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_173 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Æ *)
    Procedure Plot_174( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_174 starting' );
       {$EndIf}
        Information.Filled_Line( 4, 10, 10, 2, Filler );
        Information.Filled_Line( 4, 11, 10, 3, Filler );
        Information.Filled_Line( 10, 10, 16, 18, Filler );
        Information.Filled_Line( 10, 9, 16, 17, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 16, 10, Filler );
        Information.Filled_Line( 10, 3, 16, 11, Filler );
        Information.Filled_Line( 4, 18, 10, 10, Filler );
        Information.Filled_Line( 4, 17, 10, 9, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_174 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ø *)
    Procedure Plot_175( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_175 starting' );
       {$EndIf}
        Information.Filled_Line( 4, 2, 10, 10, Filler );
        Information.Filled_Line( 4, 3, 10, 11, Filler );
        Information.Filled_Line( 10, 18, 16, 10, Filler );
        Information.Filled_Line( 10, 17, 16, 9, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 10, 16, 2, Filler );
        Information.Filled_Line( 10, 11, 16, 3, Filler );
        Information.Filled_Line( 4, 10, 10, 18, Filler );
        Information.Filled_Line( 4, 9, 10, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_175 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ∞ *)
    Procedure Plot_176( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Row,
        Column: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_176 starting' );
       {$EndIf}
        Row := 2;
        While Row < Max_Row_Size do
          Begin
            Column := 2;
            While Column < Max_Column_Size do
              Begin
                Information.Filled_Ellipse( Row, Column, 1, 1 );
                Inc( Column, 3 );
              End;
            Inc( Row, 3 );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_176 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ± *)
    Procedure Plot_177( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_177 starting' );
       {$EndIf}
        Indexer := 1;
        While Indexer < Max_Row_Size do
          Begin
            Information.Filled_Line( Indexer, 1, Succ( Indexer ), 1, Filler );
            Inc( Indexer, 2 );
          End;
        For Indexer := 2 to Max_Column_Size do
          Information.Filled_Line( 1, Indexer, Max_Row_Size, Indexer, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_177 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ≤ *)
    Procedure Plot_178( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Row,
        Column: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_178 starting' );
       {$EndIf}
        Information.Filled_Line( 1, 1, Max_Row_Size, 1, Filler );
        Row := 2;
        While Row < Max_Row_Size do
          Begin
            Column := 2;
            While Column < Max_Column_Size do
              Begin
                Information.Filled_Ellipse( Row, Column, 1, 1 );
                Inc( Column, 3 );
              End;
            Inc( Row, 3 );
          End;
        Information.Filled_Line( 1, Max_Column_Size, Max_Row_Size, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_178 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ≥ *)
    Procedure Plot_179( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_179 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 22, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_179 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¥ *)
    Procedure Plot_180( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_180 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 22, 12 );
        Information.Plot_Line( 12, 1, 12, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_180 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* µ *)
    Procedure Plot_181( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_181 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 22, 12 );
        Information.Plot_Line( 10, 1, 10, 12 );
        Information.Plot_Line( 14, 1, 14, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_181 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ∂ *)
    Procedure Plot_182( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_182 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 22, 10 );
        Information.Plot_Line( 1, 14, 22, 14 );
        Information.Plot_Line( 12, 1, 12, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_182 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ∑ *)
    Procedure Plot_183( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_183 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 14 );
        Information.Plot_Line( 22, 10, 12, 10 );
        Information.Plot_Line( 22, 14, 12, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_183 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ∏ *)
    Procedure Plot_184( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_184 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 12 );
        Information.Plot_Line( 14, 1, 14, 12 );
        Information.Plot_Line( 10, 12, 22, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_184 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* π *)
    Procedure Plot_185( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_185 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 10, 10 );
        Information.Plot_Line( 14, 10, 22, 10 );
        Information.Plot_Line( 1, 14, 22, 14 );
        Information.Plot_Line( 10, 1, 10, 10 );
        Information.Plot_Line( 14, 1, 14, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_185 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ∫ *)
    Procedure Plot_186( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_186 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 22, 10 );
        Information.Plot_Line( 1, 14, 22, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_186 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ª *)
    Procedure Plot_187( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_187 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 14 );
        Information.Plot_Line( 10, 14, 22, 14 );
        Information.Plot_Line( 14, 1, 14, 10 );
        Information.Plot_Line( 14, 10, 22, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_187 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* º *)
    Procedure Plot_188( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_188 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 10, 10 );
        Information.Plot_Line( 1, 14, 14, 14 );
        Information.Plot_Line( 10, 1, 10, 10 );
        Information.Plot_Line( 14, 1, 14, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_188 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ω *)
    Procedure Plot_189( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_189 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 14 );
        Information.Plot_Line( 1, 10, 12, 10 );
        Information.Plot_Line( 1, 14, 12, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_189 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* æ *)
    Procedure Plot_190( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_190 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 12 );
        Information.Plot_Line( 14, 1, 14, 12 );
        Information.Plot_Line( 1, 12, 14, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_190 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ø *)
    Procedure Plot_191( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_191 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 12 );
        Information.Plot_Line( 12, 12, 22, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_191 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¿ *)
    Procedure Plot_192( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_192 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 12, 12 );
        Information.Plot_Line( 12, 12, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_192 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¡ *)
    Procedure Plot_193( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_193 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 22 );
        Information.Plot_Line( 1, 12, 12, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_193 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¬ *)
    Procedure Plot_194( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_194 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 12, 22, 12 );
        Information.Plot_Line( 12, 1, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_194 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* √ *)
    Procedure Plot_195( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_195 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 22, 12 );
        Information.Plot_Line( 12, 12, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_195 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ƒ *)
    Procedure Plot_196( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_196 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_196 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ≈ *)
    Procedure Plot_197( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_197 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 22, 12 );
        Information.Plot_Line( 12, 1, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_197 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ∆ *)
    Procedure Plot_198( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_198 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 22, 12 );
        Information.Plot_Line( 10, 12, 10, 22 );
        Information.Plot_Line( 14, 12, 14, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_198 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* « *)
    Procedure Plot_199( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_199 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 22, 10 );
        Information.Plot_Line( 1, 14, 22, 14 );
        Information.Plot_Line( 12, 14, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_199 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* » *)
    Procedure Plot_200( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_200 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 14, 10 );
        Information.Plot_Line( 14, 10, 14, 22 );
        Information.Plot_Line( 1, 14, 10, 14 );
        Information.Plot_Line( 10, 14, 10, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_200 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* … *)
    Procedure Plot_201( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_201 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 10, 10, 22 );
        Information.Plot_Line( 10, 10, 22, 10 );
        Information.Plot_Line( 14, 14, 14, 22 );
        Information.Plot_Line( 14, 14, 22, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_201 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (*   *)
    Procedure Plot_202( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_202 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 10 );
        Information.Plot_Line( 1, 10, 10, 10 );
        Information.Plot_Line( 1, 14, 10, 14 );
        Information.Plot_Line( 10, 14, 10, 22 );
        Information.Plot_Line( 14, 1, 14, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_202 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* À *)
    Procedure Plot_203( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_203 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 22 );
        Information.Plot_Line( 14, 14, 14, 22 );
        Information.Plot_Line( 14, 14, 22, 14 );
        Information.Plot_Line( 14, 1, 14, 10 );
        Information.Plot_Line( 14, 10, 22, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_203 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ã *)
    Procedure Plot_204( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_204 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 22, 10 );
        Information.Plot_Line( 14, 14, 22, 14 );
        Information.Plot_Line( 14, 14, 14, 22 );
        Information.Plot_Line( 1, 14, 10, 14 );
        Information.Plot_Line( 10, 14, 10, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_204 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Õ *)
    Procedure Plot_205( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_205 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 22 );
        Information.Plot_Line( 14, 1, 14, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_205 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Œ *)
    Procedure Plot_206( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_206 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 10 );
        Information.Plot_Line( 10, 14, 10, 22 );
        Information.Plot_Line( 14, 1, 14, 10 );
        Information.Plot_Line( 14, 14, 14, 22 );
        Information.Plot_Line( 1, 10, 10, 10 );
        Information.Plot_Line( 14, 10, 22, 10 );
        Information.Plot_Line( 1, 14, 10, 14 );
        Information.Plot_Line( 14, 14, 22, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_206 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* œ *)
    Procedure Plot_207( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_207 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 22 );
        Information.Plot_Line( 14, 1, 14, 22 );
        Information.Plot_Line( 1, 12, 10, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_207 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* – *)
    Procedure Plot_208( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_208 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 22 );
        Information.Plot_Line( 1, 10, 12, 10 );
        Information.Plot_Line( 1, 14, 12, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_208 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* — *)
    Procedure Plot_209( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_209 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 1, 10, 22 );
        Information.Plot_Line( 14, 1, 14, 22 );
        Information.Plot_Line( 14, 12, 22, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_209 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* “ *)
    Procedure Plot_210( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_210 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 22 );
        Information.Plot_Line( 12, 10, 22, 10 );
        Information.Plot_Line( 12, 14, 22, 14 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_210 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ” *)
    Procedure Plot_211( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_211 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 12, 10 );
        Information.Plot_Line( 1, 14, 12, 14 );
        Information.Plot_Line( 12, 10, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_211 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ‘ *)
    Procedure Plot_212( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_212 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 12, 10, 22 );
        Information.Plot_Line( 14, 12, 14, 22 );
        Information.Plot_Line( 1, 12, 14, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_212 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ’ *)
    Procedure Plot_213( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_213 starting' );
       {$EndIf}
        Information.Plot_Line( 10, 12, 10, 22 );
        Information.Plot_Line( 14, 12, 14, 22 );
        Information.Plot_Line( 10, 12, 22, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_213 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ÷ *)
    Procedure Plot_214( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_214 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 10, 22, 10 );
        Information.Plot_Line( 12, 14, 22, 14 );
        Information.Plot_Line( 12, 10, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_214 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ◊ *)
    Procedure Plot_215( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_215 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 10, 22, 10 );
        Information.Plot_Line( 1, 14, 22, 14 );
        Information.Plot_Line( 12, 14, 12, 22 );
        Information.Plot_Line( 12, 1, 12, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_215 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ÿ *)
    Procedure Plot_216( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_216 starting' );
       {$EndIf}
        Information.Plot_Line( 1, 12, 10, 12 );
        Information.Plot_Line( 14, 12, 22, 12 );
        Information.Plot_Line( 10, 1, 10, 22 );
        Information.Plot_Line( 14, 1, 14, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_216 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ÿ *)
    Procedure Plot_217( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_217 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 1, 12, 12 );
        Information.Plot_Line( 1, 12, 12, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_217 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ⁄ *)
    Procedure Plot_218( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_218 starting' );
       {$EndIf}
        Information.Plot_Line( 12, 12, 22, 12 );
        Information.Plot_Line( 12, 12, 12, 22 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_218 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* € *)
    Procedure Plot_219( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_219 starting' );
       {$EndIf}
        Information.Filled_Line( 1, 1, Max_Row_Size, 1, Filler );
        Information.Filled_Line( 1, Max_Column_Size, Max_Row_Size, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_219 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ‹ *)
    Procedure Plot_220( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Row: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_220 starting' );
       {$EndIf}
        Row := Pred( Max_Row_Size div 2 );
        Information.Filled_Line( Row, 1, Max_Row_Size, 1, Filler );
        Information.Filled_Line( Row, Max_Column_Size, Max_Row_Size, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_220 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* › *)
    Procedure Plot_221( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Column: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_221 starting' );
       {$EndIf}
        Column := Succ( Max_Column_Size div 2 );
        Information.Filled_Line( 1, 1, Max_Row_Size, 1, Filler );
        Information.Filled_Line( 1, Column, Max_Row_Size, Column, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_221 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ﬁ *)
    Procedure Plot_222( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Column: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_222 starting' );
       {$EndIf}
        Column := Pred( Max_Column_Size div 2 );
        Information.Filled_Line( 1, Column, Max_Row_Size, Column, Filler );
        Information.Filled_Line( 1, Max_Column_Size, Max_Row_Size, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_222 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ﬂ *)
    Procedure Plot_223( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Var
        Row: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_223 starting' );
       {$EndIf}
        Row := Succ( Max_Row_Size div 2 );
        Information.Filled_Line( 1, 1, Row, 1, Filler );
        Information.Filled_Line( 1, Max_Column_Size, Row, Max_Column_Size, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_223 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ‡ *)
    Procedure Plot_224( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_224 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 14, 8, 6, 4 );
        Information.Plot_Arc( 14, 18, 4, 4, 90, 270 );
        Information.Outline_Ellipse( 14, 8, 6, 4, 1, 0 );
        Information.Outline_Arc( 14, 18, 4, 4, 90, 270, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_224 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* · *)
    Procedure Plot_225( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_225 starting' );
       {$EndIf}
        Information.Plot_Arc( 12, 10, 4, 2, 270, 90 );
        Information.Plot_Arc( 16, 12, 4, 2, 270, 90 );
        Information.Filled_Line( 10, 2, 10, 10, Filler );
        Information.Filled_Line( 14, 4, 14, 12, Filler );
        Information.Filled_Line( 18, 4, 18, 12, Filler );
        Information.Draw( Filler );
        Information.Outline_Arc( 12, 10, 4, 2, 270, 90, 1, 0 );
        Information.Outline_Arc( 16, 12, 4, 2, 270, 90, 1, 0 );
        Information.Filled_Line( 10, 3, 20, 3, Filler );
        Information.Filled_Line( 10, 4, 20, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_225 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ‚ *)
    Procedure Plot_226( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_226 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 3, 18, 3, Filler );
        Information.Filled_Line( 2, 4, 18, 4, Filler );
        Information.Filled_Line( 2, 17, 5, 17, Filler );
        Information.Filled_Line( 2, 18, 5, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 2, 18, Filler );
        Information.Filled_Line( 18, 2, 18, 5, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_226 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* „ *)
    Procedure Plot_227( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_227 starting' );
       {$EndIf}
        Information.Filled_Line( 10, 2, 10, 14, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 5, 18, 3, Filler );
        Information.Filled_Line( 10, 6, 18, 4, Filler );
        Information.Filled_Line( 10, 11, 18, 9, Filler );
        Information.Filled_Line( 10, 12, 18, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_227 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ‰ *)
    Procedure Plot_228( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_228 starting' );
       {$EndIf}
        Information.Filled_Arc( 16, 16, 2, 2, 270, 0 );
        Information.Filled_Arc( 4, 16, 2, 2, 0, 90 );
        Information.Filled_Line( 2, 18, 4, 18, Filler );
        Information.Filled_Line( 18, 18, 16, 18, Filler );
        Information.Filled_Line( 2, 3, 2, 16, Filler );
        Information.Filled_Line( 10, 10, 18, 2, Filler );
        Information.Filled_Line( 10, 11, 18, 3, Filler );
        Information.Filled_Line( 18, 3, 18, 16, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 2, 10, 10, Filler );
        Information.Filled_Line( 2, 3, 10, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_228 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Â *)
    Procedure Plot_229( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_229 starting' );
       {$EndIf}
        Information.Plot_Arc( 14, 8, 6, 4, 90, 0 );
        Information.Outline_Arc( 14, 8, 6, 4, 90, 0, 1, 0 );
        Information.Filled_Line( 10, 8, 10, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 13, 14, 13, Filler );
        Information.Filled_Line( 10, 14, 14, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_229 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ê *)
    Procedure Plot_230( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_230 starting' );
       {$EndIf}
        Information.Plot_Arc( 19, 2, 3, 2, 270, 0 );
        Information.Plot_Arc( 10, 10, 6, 8, 180, 0 );
        Information.Outline_Arc( 19, 2, 3, 2, 270, 0, 1, 0 );
        Information.Outline_Arc( 10, 10, 6, 8, 180, 0, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 11, 4, 19, 4, Filler );
        Information.Filled_Line( 11, 5, 19, 5, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_230 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Á *)
    Procedure Plot_231( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_231 starting' );
       {$EndIf}
        Information.Plot_Arc( 12, 6, 4, 4, 0, 180 );
        Information.Plot_Arc( 12, 13, 4, 4, 90, 180 );
        Information.Outline_Arc( 12, 6, 4, 4, 0, 180, 1, 0 );
        Information.Filled_Line( 12, 9, 18, 9, Filler );
        Information.Filled_Line( 12, 10, 18, 10, Filler );
        Information.Draw( Filler );
        Information.Outline_Arc( 12, 13, 4, 4, 90, 180, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_231 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ë *)
    Procedure Plot_232( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_232 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 8, 4 );
        Information.Outline_Ellipse( 10, 10, 8, 4, 1, 0 );
        Information.Filled_Line( 2, 8, 2, 12, Filler );
        Information.Filled_Line( 18, 8, 18, 12, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 2, 9, 18, 9, Filler );
        Information.Filled_Line( 2, 11, 18, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_232 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* È *)
    Procedure Plot_233( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_233 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 8, 8 );
        Information.Outline_Ellipse( 10, 10, 8, 8, 1, 0 );
        Information.Filled_Line( 10, 3, 10, 17, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_233 finished' );
       {$EndIf}
     End;

{----------------------------------------------------------------------------}

   (* Í *)
    Procedure Plot_234( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_234 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 8, 0, 180 );
        Information.Outline_Arc( 10, 10, 8, 8, 0, 180, 1, 0 );
        Information.Filled_Line( 18, 2, 18, 4, Filler );
        Information.Filled_Line( 18, 16, 18, 18, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 18, 4, Filler );
        Information.Filled_Line( 10, 3, 18, 5, Filler );
        Information.Filled_Line( 10, 18, 18, 16, Filler );
        Information.Filled_Line( 10, 17, 18, 15, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_234 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Î *)
    Procedure Plot_235( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_235 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 14, 10, 6, 4 );
        Information.Plot_Arc( 6, 10, 6, 4, 85, 180 );
        Information.Outline_Ellipse( 14, 10, 6, 4, 1, 0 );
        Information.Outline_Arc( 6, 10, 6, 4, 85, 180, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 10, 6, 4, Filler );
        Information.Filled_Line( 10, 11, 6, 5, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_235 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ï *)
    Procedure Plot_236( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_236 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 6, 4, 4 );
        Information.Plot_Ellipse( 10, 14, 4, 4 );
        Information.Outline_Ellipse( 10, 6, 4, 4, 1, 0 );
        Information.Outline_Ellipse( 10, 14, 4, 4, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_236 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ì *)
    Procedure Plot_237( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_237 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 10, 10, 6, 6 );
        Information.Outline_Ellipse( 10, 10, 6, 6, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 18, 6, 2, 12, Filler );
        Information.Filled_Line( 18, 7, 2, 13, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_237 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ó *)
    Procedure Plot_238( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_238 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 8, 90, 270 );
        Information.Outline_Arc( 10, 10, 8, 8, 90, 270, 1, 0 );
        Information.Filled_Line( 10, 3, 10, 12, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_238 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ô *)
    Procedure Plot_239( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_239 starting' );
       {$EndIf}
        Information.Plot_Arc( 10, 10, 8, 8, 0, 180 );
        Information.Outline_Arc( 10, 10, 8, 8, 0, 180, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 10, 2, 18, 2, Filler );
        Information.Filled_Line( 10, 3, 18, 3, Filler );
        Information.Filled_Line( 10, 17, 18, 17, Filler );
        Information.Filled_Line( 10, 18, 18, 18, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_239 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (*  *)
    Procedure Plot_240( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_240 starting' );
       {$EndIf}
        Information.Filled_Line( 5, 4, 6, 4, Filler );
        Information.Filled_Line( 5, 16, 6, 16, Filler );
        Information.Filled_Line( 10, 4, 11, 4, Filler );
        Information.Filled_Line( 10, 16, 11, 16, Filler );
        Information.Filled_Line( 15, 4, 16, 4, Filler );
        Information.Filled_Line( 15, 16, 16, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_240 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ò *)
    Procedure Plot_241( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_241 starting' );
       {$EndIf}
        Information.Filled_Line( 7, 4, 8, 4, Filler );
        Information.Filled_Line( 7, 15, 8, 15, Filler );
        Information.Filled_Line( 14, 4, 15, 4, Filler );
        Information.Filled_Line( 14, 15, 15, 15, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 4, 9, 11, 9, Filler );
        Information.Filled_Line( 4, 10, 11, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_241 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ú *)
    Procedure Plot_242( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_242 starting' );
       {$EndIf}
        Information.Filled_Line( 4, 4, 8, 15, Filler );
        Information.Filled_Line( 4, 5, 8, 16, Filler );
        Information.Filled_Line( 14, 4, 15, 4, Filler );
        Information.Filled_Line( 14, 16, 15, 16, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 8, 16, 12, 5, Filler );
        Information.Filled_Line( 8, 15, 12, 4, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_242 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Û *)
    Procedure Plot_243( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_243 starting' );
       {$EndIf}
        Information.Filled_Line( 4, 15, 8, 4, Filler );
        Information.Filled_Line( 4, 16, 8, 5, Filler );
        Information.Filled_Line( 14, 4, 15, 4, Filler );
        Information.Filled_Line( 14, 16, 15, 16, Filler );
        Information.Draw( Filler );
        Information.Filled_Line( 8, 4, 12, 15, Filler );
        Information.Filled_Line( 8, 5, 12, 16, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_243 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* Ù *)
    Procedure Plot_244( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_244 starting' );
       {$EndIf}
        Information.Plot_Arc( 6, 14, 4, 4, 0, 180 );
        Information.Outline_Arc( 6, 14, 4, 4, 0, 180, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 6, 10, 22, 10, Filler );
        Information.Filled_Line( 6, 11, 22, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_244 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ı *)
    Procedure Plot_245( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_245 starting' );
       {$EndIf}
        Information.Plot_Arc( 17, 7, 4, 4, 180, 0 );
        Information.Outline_Arc( 17, 7, 4, 4, 180, 0, 1, 0 );
        Information.Draw( Filler );
        Information.Filled_Line( 1, 10, 17, 10, Filler );
        Information.Filled_Line( 1, 11, 17, 11, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_245 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˆ *)
    Procedure Plot_246( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_246 starting' );
       {$EndIf}
        Information.Filled_Line( 9, 4, 10, 4, Filler );
        Information.Filled_Line( 9, 16, 10, 16, Filler );
        Information.Filled_Ellipse( 5, 10, 2, 2 );
        Information.Filled_Ellipse( 14, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_246 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˜ *)
    Procedure Plot_247( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_247 starting' );
       {$EndIf}
        Information.Plot_Arc( 8, 6, 4, 2, 0, 180 );
        Information.Plot_Arc( 12, 6, 4, 2, 0, 180 );
        Information.Plot_Arc( 8, 13, 4, 2, 180, 0 );
        Information.Plot_Arc( 12, 13, 4, 2, 180, 0 );
        Information.Outline_Arc( 8, 6, 4, 2, 0, 180, 1, 0 );
        Information.Outline_Arc( 12, 6, 4, 2, 0, 180, 1, 0 );
        Information.Outline_Arc( 8, 13, 4, 2, 180, 0, 1, 0 );
        Information.Outline_Arc( 12, 13, 4, 2, 180, 0, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_247 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¯ *)
    Procedure Plot_248( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_248 starting' );
       {$EndIf}
        Information.Plot_Ellipse( 4, 10, 4, 2 );
        Information.Outline_Ellipse( 4, 10, 4, 2, 1, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_248 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˘ *)
    Procedure Plot_249( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_249 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 10, 10, 4, 4 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_249 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˙ *)
    Procedure Plot_250( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_250 starting' );
       {$EndIf}
        Information.Filled_Ellipse( 10, 10, 2, 2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_250 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˚ *)
    Procedure Plot_251( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_251 starting' );
       {$EndIf}
        Information.Filled_Line( 2, 18, 3, 18, Filler );
        Information.Filled_Line( 2, 10, 16, 6, Filler );
        Information.Filled_Line( 3, 11, 18, 7, Filler );
        Information.Filled_Line( 10, 2, 18, 6, Filler );
        Information.Filled_Line( 10, 3, 16, 6, Filler );
        Information.Draw( Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_251 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ¸ *)
    Procedure Plot_252( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_252 starting' );
       {$EndIf}
        Information.Plot_Arc( 6, 10, 6, 4, 0, 170 );
        Information.Filled_Line( 2, 2, 5, 4, Filler );
        Information.Filled_Line( 2, 3, 5, 5, Filler );
        Information.Filled_Line( 5, 4, 10, 2, Filler );
        Information.Filled_Line( 5, 5, 10, 3, Filler );
        Information.Draw( Filler );
        Information.Outline_Arc( 6, 10, 6, 4, 0, 170, 1, 0 );
        Information.Filled_Line( 6, 15, 10, 13, Filler );
        Information.Filled_Line( 6, 16, 10, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_252 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˝ *)
    Procedure Plot_253( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_253 starting' );
       {$EndIf}
        Information.Plot_Arc( 5, 6, 4, 3, 270, 160 );
        Information.Plot_Arc( 10, 6, 4, 2, 90, 180 );
        Information.Outline_Arc( 5, 6, 4, 3, 270, 160, 1, 0 );
        Information.Outline_Arc( 10, 6, 4, 2, 90, 180, 1, 0 );
        Information.Filled_Line( 10, 3, 10, 10, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_253 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

   (* ˛ *)
    Procedure Plot_254( Var Information: Font_Draw_Type; Var Filler: Filler_Type ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_254 starting' );
       {$EndIf}
        Information.Filled_Line( 6, 6, 14, 6, Filler );
        Information.Filled_Line( 6, 14, 14, 14, Filler );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Plot_254 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw character.

    As previously defined.

***************************************)

    Function Draw_Character( Image: Pointer; X1, Y1, X2, Y2: Integer; Character: Char; Var Filling: Filler_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_Character starting' );
       {$EndIf}
       { Draw the character }
        My_Result := Font.Draw_Character( Image, X1, Y1, X2, Y2, Character, Filling );
       { Set the return value }
        Draw_Character := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Draw_Character finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Draw string.

    As previously defined.

***************************************)

    Function Draw_String( Image: Pointer; X1, Y1, X2, Y2: Integer; Sentence: String; Var Filling: Filler_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Draw_String starting with ' + Sentence );
       {$EndIf}
       { Draw the string }
        My_Result := Font.Draw_String( Image, X1, Y1, X2, Y2, Sentence, Filling );
       { Set the return value }
        Draw_String := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Draw_String finished with ' + Sentence + ' result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Initialize standard characters.

    As previously defined.

*************************************************)

    Procedure Initialize_Standard_Characters;
      Const
        Title = 'Initialize_Standard_Characters';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the font }
        My_Result := Font.Reinitialize;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Letter font type - Internal Initialize.

    This procedure initalizes all of the internal
    font procedures.

*************************************************)

    Procedure Letter_Font_Type.Internal_Initialize;
      Const
        Title = 'Letter_Font_Type.Internal_Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up the procedure array }
       {$IfDef FreePascal}
        Internal_Procedures[ 0 ] := @Plot_Blank;
        Internal_Procedures[ 1 ] := @Plot_1;
        Internal_Procedures[ 2 ] := @Plot_2;
        Internal_Procedures[ 3 ] := @Plot_3;
        Internal_Procedures[ 4 ] := @Plot_4;
        Internal_Procedures[ 5 ] := @Plot_5;
        Internal_Procedures[ 6 ] := @Plot_6;
        Internal_Procedures[ 7 ] := @Plot_7;
        Internal_Procedures[ 8 ] := @Plot_8;
        Internal_Procedures[ 9 ] := @Plot_9;
        Internal_Procedures[ 10 ] := @Plot_10;
        Internal_Procedures[ 11 ] := @Plot_11;
        Internal_Procedures[ 12 ] := @Plot_12;
        Internal_Procedures[ 13 ] := @Plot_13;
        Internal_Procedures[ 14 ] := @Plot_14;
        Internal_Procedures[ 15 ] := @Plot_15;
        Internal_Procedures[ 16 ] := @Plot_16;
        Internal_Procedures[ 17 ] := @Plot_17;
        Internal_Procedures[ 18 ] := @Plot_18;
        Internal_Procedures[ 19 ] := @Plot_19;
        Internal_Procedures[ 20 ] := @Plot_20;
        Internal_Procedures[ 21 ] := @Plot_21;
        Internal_Procedures[ 22 ] := @Plot_22;
        Internal_Procedures[ 23 ] := @Plot_23;
        Internal_Procedures[ 24 ] := @Plot_24;
        Internal_Procedures[ 25 ] := @Plot_25;
        Internal_Procedures[ 26 ] := @Plot_26;
        Internal_Procedures[ 27 ] := @Plot_27;
        Internal_Procedures[ 28 ] := @Plot_28;
        Internal_Procedures[ 29 ] := @Plot_29;
        Internal_Procedures[ 30 ] := @Plot_30;
        Internal_Procedures[ 31 ] := @Plot_31;
        Internal_Procedures[ 32 ] := @Plot_Blank;
        Internal_Procedures[ 33 ] := @Plot_33;
        Internal_Procedures[ 34 ] := @Plot_34;
        Internal_Procedures[ 35 ] := @Plot_35;
        Internal_Procedures[ 36 ] := @Plot_36;
        Internal_Procedures[ 37 ] := @Plot_37;
        Internal_Procedures[ 38 ] := @Plot_38;
        Internal_Procedures[ 39 ] := @Plot_39;
        Internal_Procedures[ 40 ] := @Plot_40;
        Internal_Procedures[ 41 ] := @Plot_41;
        Internal_Procedures[ 42 ] := @Plot_42;
        Internal_Procedures[ 43 ] := @Plot_43;
        Internal_Procedures[ 44 ] := @Plot_44;
        Internal_Procedures[ 45 ] := @Plot_45;
        Internal_Procedures[ 46 ] := @Plot_46;
        Internal_Procedures[ 47 ] := @Plot_47;
        Internal_Procedures[ 48 ] := @Plot_48;
        Internal_Procedures[ 49 ] := @Plot_49;
        Internal_Procedures[ 50 ] := @Plot_50;
        Internal_Procedures[ 51 ] := @Plot_51;
        Internal_Procedures[ 52 ] := @Plot_52;
        Internal_Procedures[ 53 ] := @Plot_53;
        Internal_Procedures[ 54 ] := @Plot_54;
        Internal_Procedures[ 55 ] := @Plot_55;
        Internal_Procedures[ 56 ] := @Plot_56;
        Internal_Procedures[ 57 ] := @Plot_57;
        Internal_Procedures[ 58 ] := @Plot_58;
        Internal_Procedures[ 59 ] := @Plot_59;
        Internal_Procedures[ 60 ] := @Plot_60;
        Internal_Procedures[ 61 ] := @Plot_61;
        Internal_Procedures[ 62 ] := @Plot_62;
        Internal_Procedures[ 63 ] := @Plot_63;
        Internal_Procedures[ 64 ] := @Plot_64;
        Internal_Procedures[ 65 ] := @Plot_65;
        Internal_Procedures[ 66 ] := @Plot_66;
        Internal_Procedures[ 67 ] := @Plot_67;
        Internal_Procedures[ 68 ] := @Plot_68;
        Internal_Procedures[ 69 ] := @Plot_69;
        Internal_Procedures[ 70 ] := @Plot_70;
        Internal_Procedures[ 71 ] := @Plot_71;
        Internal_Procedures[ 72 ] := @Plot_72;
        Internal_Procedures[ 73 ] := @Plot_73;
        Internal_Procedures[ 74 ] := @Plot_74;
        Internal_Procedures[ 75 ] := @Plot_75;
        Internal_Procedures[ 76 ] := @Plot_76;
        Internal_Procedures[ 77 ] := @Plot_77;
        Internal_Procedures[ 78 ] := @Plot_78;
        Internal_Procedures[ 79 ] := @Plot_79;
        Internal_Procedures[ 80 ] := @Plot_80;
        Internal_Procedures[ 81 ] := @Plot_81;
        Internal_Procedures[ 82 ] := @Plot_82;
        Internal_Procedures[ 83 ] := @Plot_83;
        Internal_Procedures[ 84 ] := @Plot_84;
        Internal_Procedures[ 85 ] := @Plot_85;
        Internal_Procedures[ 86 ] := @Plot_86;
        Internal_Procedures[ 87 ] := @Plot_87;
        Internal_Procedures[ 88 ] := @Plot_88;
        Internal_Procedures[ 89 ] := @Plot_89;
        Internal_Procedures[ 90 ] := @Plot_90;
        Internal_Procedures[ 91 ] := @Plot_91;
        Internal_Procedures[ 92 ] := @Plot_92;
        Internal_Procedures[ 93 ] := @Plot_93;
        Internal_Procedures[ 94 ] := @Plot_94;
        Internal_Procedures[ 95 ] := @Plot_95;
        Internal_Procedures[ 96 ] := @Plot_96;
        Internal_Procedures[ 97 ] := @Plot_97;
        Internal_Procedures[ 98 ] := @Plot_98;
        Internal_Procedures[ 99 ] := @Plot_99;
        Internal_Procedures[ 100 ] := @Plot_100;
        Internal_Procedures[ 101 ] := @Plot_101;
        Internal_Procedures[ 102 ] := @Plot_102;
        Internal_Procedures[ 103 ] := @Plot_103;
        Internal_Procedures[ 104 ] := @Plot_104;
        Internal_Procedures[ 105 ] := @Plot_105;
        Internal_Procedures[ 106 ] := @Plot_106;
        Internal_Procedures[ 107 ] := @Plot_107;
        Internal_Procedures[ 108 ] := @Plot_108;
        Internal_Procedures[ 109 ] := @Plot_109;
        Internal_Procedures[ 110 ] := @Plot_110;
        Internal_Procedures[ 111 ] := @Plot_111;
        Internal_Procedures[ 112 ] := @Plot_112;
        Internal_Procedures[ 113 ] := @Plot_113;
        Internal_Procedures[ 114 ] := @Plot_114;
        Internal_Procedures[ 115 ] := @Plot_115;
        Internal_Procedures[ 116 ] := @Plot_116;
        Internal_Procedures[ 117 ] := @Plot_117;
        Internal_Procedures[ 118 ] := @Plot_118;
        Internal_Procedures[ 119 ] := @Plot_119;
        Internal_Procedures[ 120 ] := @Plot_120;
        Internal_Procedures[ 121 ] := @Plot_121;
        Internal_Procedures[ 122 ] := @Plot_122;
        Internal_Procedures[ 123 ] := @Plot_123;
        Internal_Procedures[ 124 ] := @Plot_124;
        Internal_Procedures[ 125 ] := @Plot_125;
        Internal_Procedures[ 126 ] := @Plot_126;
        Internal_Procedures[ 127 ] := @Plot_127;
        Internal_Procedures[ 128 ] := @Plot_128;
        Internal_Procedures[ 129 ] := @Plot_129;
        Internal_Procedures[ 130 ] := @Plot_130;
        Internal_Procedures[ 131 ] := @Plot_131;
        Internal_Procedures[ 132 ] := @Plot_132;
        Internal_Procedures[ 133 ] := @Plot_133;
        Internal_Procedures[ 134 ] := @Plot_134;
        Internal_Procedures[ 135 ] := @Plot_135;
        Internal_Procedures[ 136 ] := @Plot_136;
        Internal_Procedures[ 137 ] := @Plot_137;
        Internal_Procedures[ 138 ] := @Plot_138;
        Internal_Procedures[ 139 ] := @Plot_139;
        Internal_Procedures[ 140 ] := @Plot_140;
        Internal_Procedures[ 141 ] := @Plot_141;
        Internal_Procedures[ 142 ] := @Plot_142;
        Internal_Procedures[ 143 ] := @Plot_143;
        Internal_Procedures[ 144 ] := @Plot_144;
        Internal_Procedures[ 145 ] := @Plot_145;
        Internal_Procedures[ 146 ] := @Plot_146;
        Internal_Procedures[ 147 ] := @Plot_147;
        Internal_Procedures[ 148 ] := @Plot_148;
        Internal_Procedures[ 149 ] := @Plot_149;
        Internal_Procedures[ 150 ] := @Plot_150;
        Internal_Procedures[ 151 ] := @Plot_151;
        Internal_Procedures[ 152 ] := @Plot_152;
        Internal_Procedures[ 153 ] := @Plot_153;
        Internal_Procedures[ 154 ] := @Plot_154;
        Internal_Procedures[ 155 ] := @Plot_155;
        Internal_Procedures[ 156 ] := @Plot_156;
        Internal_Procedures[ 157 ] := @Plot_157;
        Internal_Procedures[ 158 ] := @Plot_158;
        Internal_Procedures[ 159 ] := @Plot_159;
        Internal_Procedures[ 160 ] := @Plot_160;
        Internal_Procedures[ 161 ] := @Plot_161;
        Internal_Procedures[ 162 ] := @Plot_162;
        Internal_Procedures[ 163 ] := @Plot_163;
        Internal_Procedures[ 164 ] := @Plot_164;
        Internal_Procedures[ 165 ] := @Plot_165;
        Internal_Procedures[ 166 ] := @Plot_166;
        Internal_Procedures[ 167 ] := @Plot_167;
        Internal_Procedures[ 168 ] := @Plot_168;
        Internal_Procedures[ 169 ] := @Plot_169;
        Internal_Procedures[ 170 ] := @Plot_170;
        Internal_Procedures[ 171 ] := @Plot_171;
        Internal_Procedures[ 172 ] := @Plot_172;
        Internal_Procedures[ 173 ] := @Plot_173;
        Internal_Procedures[ 174 ] := @Plot_174;
        Internal_Procedures[ 175 ] := @Plot_175;
        Internal_Procedures[ 176 ] := @Plot_176;
        Internal_Procedures[ 177 ] := @Plot_177;
        Internal_Procedures[ 178 ] := @Plot_178;
        Internal_Procedures[ 179 ] := @Plot_179;
        Internal_Procedures[ 180 ] := @Plot_180;
        Internal_Procedures[ 181 ] := @Plot_181;
        Internal_Procedures[ 182 ] := @Plot_182;
        Internal_Procedures[ 183 ] := @Plot_183;
        Internal_Procedures[ 184 ] := @Plot_184;
        Internal_Procedures[ 185 ] := @Plot_185;
        Internal_Procedures[ 186 ] := @Plot_186;
        Internal_Procedures[ 187 ] := @Plot_187;
        Internal_Procedures[ 188 ] := @Plot_188;
        Internal_Procedures[ 189 ] := @Plot_189;
        Internal_Procedures[ 190 ] := @Plot_190;
        Internal_Procedures[ 191 ] := @Plot_191;
        Internal_Procedures[ 192 ] := @Plot_192;
        Internal_Procedures[ 193 ] := @Plot_193;
        Internal_Procedures[ 194 ] := @Plot_194;
        Internal_Procedures[ 195 ] := @Plot_195;
        Internal_Procedures[ 196 ] := @Plot_196;
        Internal_Procedures[ 197 ] := @Plot_197;
        Internal_Procedures[ 198 ] := @Plot_198;
        Internal_Procedures[ 199 ] := @Plot_199;
        Internal_Procedures[ 200 ] := @Plot_200;
        Internal_Procedures[ 201 ] := @Plot_201;
        Internal_Procedures[ 202 ] := @Plot_202;
        Internal_Procedures[ 203 ] := @Plot_203;
        Internal_Procedures[ 204 ] := @Plot_204;
        Internal_Procedures[ 205 ] := @Plot_205;
        Internal_Procedures[ 206 ] := @Plot_206;
        Internal_Procedures[ 207 ] := @Plot_207;
        Internal_Procedures[ 208 ] := @Plot_208;
        Internal_Procedures[ 209 ] := @Plot_209;
        Internal_Procedures[ 210 ] := @Plot_210;
        Internal_Procedures[ 211 ] := @Plot_211;
        Internal_Procedures[ 212 ] := @Plot_212;
        Internal_Procedures[ 213 ] := @Plot_213;
        Internal_Procedures[ 214 ] := @Plot_214;
        Internal_Procedures[ 215 ] := @Plot_215;
        Internal_Procedures[ 216 ] := @Plot_216;
        Internal_Procedures[ 217 ] := @Plot_217;
        Internal_Procedures[ 218 ] := @Plot_218;
        Internal_Procedures[ 219 ] := @Plot_219;
        Internal_Procedures[ 220 ] := @Plot_220;
        Internal_Procedures[ 221 ] := @Plot_221;
        Internal_Procedures[ 222 ] := @Plot_222;
        Internal_Procedures[ 223 ] := @Plot_223;
        Internal_Procedures[ 224 ] := @Plot_224;
        Internal_Procedures[ 225 ] := @Plot_225;
        Internal_Procedures[ 226 ] := @Plot_226;
        Internal_Procedures[ 227 ] := @Plot_227;
        Internal_Procedures[ 228 ] := @Plot_228;
        Internal_Procedures[ 229 ] := @Plot_229;
        Internal_Procedures[ 230 ] := @Plot_230;
        Internal_Procedures[ 231 ] := @Plot_231;
        Internal_Procedures[ 232 ] := @Plot_232;
        Internal_Procedures[ 233 ] := @Plot_233;
        Internal_Procedures[ 234 ] := @Plot_234;
        Internal_Procedures[ 235 ] := @Plot_235;
        Internal_Procedures[ 236 ] := @Plot_236;
        Internal_Procedures[ 237 ] := @Plot_237;
        Internal_Procedures[ 238 ] := @Plot_238;
        Internal_Procedures[ 239 ] := @Plot_239;
        Internal_Procedures[ 240 ] := @Plot_240;
        Internal_Procedures[ 241 ] := @Plot_241;
        Internal_Procedures[ 242 ] := @Plot_242;
        Internal_Procedures[ 243 ] := @Plot_243;
        Internal_Procedures[ 244 ] := @Plot_244;
        Internal_Procedures[ 245 ] := @Plot_245;
        Internal_Procedures[ 246 ] := @Plot_246;
        Internal_Procedures[ 247 ] := @Plot_247;
        Internal_Procedures[ 248 ] := @Plot_248;
        Internal_Procedures[ 249 ] := @Plot_249;
        Internal_Procedures[ 250 ] := @Plot_250;
        Internal_Procedures[ 251 ] := @Plot_251;
        Internal_Procedures[ 252 ] := @Plot_252;
        Internal_Procedures[ 253 ] := @Plot_253;
        Internal_Procedures[ 254 ] := @Plot_254;
        Internal_Procedures[ 255 ] := @Plot_Blank;
       {$Else}
        Internal_Procedures[ 0 ] := Plot_Blank;
        Internal_Procedures[ 1 ] := Plot_1;
        Internal_Procedures[ 2 ] := Plot_2;
        Internal_Procedures[ 3 ] := Plot_3;
        Internal_Procedures[ 4 ] := Plot_4;
        Internal_Procedures[ 5 ] := Plot_5;
        Internal_Procedures[ 6 ] := Plot_6;
        Internal_Procedures[ 7 ] := Plot_7;
        Internal_Procedures[ 8 ] := Plot_8;
        Internal_Procedures[ 9 ] := Plot_9;
        Internal_Procedures[ 10 ] := Plot_10;
        Internal_Procedures[ 11 ] := Plot_11;
        Internal_Procedures[ 12 ] := Plot_12;
        Internal_Procedures[ 13 ] := Plot_13;
        Internal_Procedures[ 14 ] := Plot_14;
        Internal_Procedures[ 15 ] := Plot_15;
        Internal_Procedures[ 16 ] := Plot_16;
        Internal_Procedures[ 17 ] := Plot_17;
        Internal_Procedures[ 18 ] := Plot_18;
        Internal_Procedures[ 19 ] := Plot_19;
        Internal_Procedures[ 20 ] := Plot_20;
        Internal_Procedures[ 21 ] := Plot_21;
        Internal_Procedures[ 22 ] := Plot_22;
        Internal_Procedures[ 23 ] := Plot_23;
        Internal_Procedures[ 24 ] := Plot_24;
        Internal_Procedures[ 25 ] := Plot_25;
        Internal_Procedures[ 26 ] := Plot_26;
        Internal_Procedures[ 27 ] := Plot_27;
        Internal_Procedures[ 28 ] := Plot_28;
        Internal_Procedures[ 29 ] := Plot_29;
        Internal_Procedures[ 30 ] := Plot_30;
        Internal_Procedures[ 31 ] := Plot_31;
        Internal_Procedures[ 32 ] := Plot_Blank;
        Internal_Procedures[ 33 ] := Plot_33;
        Internal_Procedures[ 34 ] := Plot_34;
        Internal_Procedures[ 35 ] := Plot_35;
        Internal_Procedures[ 36 ] := Plot_36;
        Internal_Procedures[ 37 ] := Plot_37;
        Internal_Procedures[ 38 ] := Plot_38;
        Internal_Procedures[ 39 ] := Plot_39;
        Internal_Procedures[ 40 ] := Plot_40;
        Internal_Procedures[ 41 ] := Plot_41;
        Internal_Procedures[ 42 ] := Plot_42;
        Internal_Procedures[ 43 ] := Plot_43;
        Internal_Procedures[ 44 ] := Plot_44;
        Internal_Procedures[ 45 ] := Plot_45;
        Internal_Procedures[ 46 ] := Plot_46;
        Internal_Procedures[ 47 ] := Plot_47;
        Internal_Procedures[ 48 ] := Plot_48;
        Internal_Procedures[ 49 ] := Plot_49;
        Internal_Procedures[ 50 ] := Plot_50;
        Internal_Procedures[ 51 ] := Plot_51;
        Internal_Procedures[ 52 ] := Plot_52;
        Internal_Procedures[ 53 ] := Plot_53;
        Internal_Procedures[ 54 ] := Plot_54;
        Internal_Procedures[ 55 ] := Plot_55;
        Internal_Procedures[ 56 ] := Plot_56;
        Internal_Procedures[ 57 ] := Plot_57;
        Internal_Procedures[ 58 ] := Plot_58;
        Internal_Procedures[ 59 ] := Plot_59;
        Internal_Procedures[ 60 ] := Plot_60;
        Internal_Procedures[ 61 ] := Plot_61;
        Internal_Procedures[ 62 ] := Plot_62;
        Internal_Procedures[ 63 ] := Plot_63;
        Internal_Procedures[ 64 ] := Plot_64;
        Internal_Procedures[ 65 ] := Plot_65;
        Internal_Procedures[ 66 ] := Plot_66;
        Internal_Procedures[ 67 ] := Plot_67;
        Internal_Procedures[ 68 ] := Plot_68;
        Internal_Procedures[ 69 ] := Plot_69;
        Internal_Procedures[ 70 ] := Plot_70;
        Internal_Procedures[ 71 ] := Plot_71;
        Internal_Procedures[ 72 ] := Plot_72;
        Internal_Procedures[ 73 ] := Plot_73;
        Internal_Procedures[ 74 ] := Plot_74;
        Internal_Procedures[ 75 ] := Plot_75;
        Internal_Procedures[ 76 ] := Plot_76;
        Internal_Procedures[ 77 ] := Plot_77;
        Internal_Procedures[ 78 ] := Plot_78;
        Internal_Procedures[ 79 ] := Plot_79;
        Internal_Procedures[ 80 ] := Plot_80;
        Internal_Procedures[ 81 ] := Plot_81;
        Internal_Procedures[ 82 ] := Plot_82;
        Internal_Procedures[ 83 ] := Plot_83;
        Internal_Procedures[ 84 ] := Plot_84;
        Internal_Procedures[ 85 ] := Plot_85;
        Internal_Procedures[ 86 ] := Plot_86;
        Internal_Procedures[ 87 ] := Plot_87;
        Internal_Procedures[ 88 ] := Plot_88;
        Internal_Procedures[ 89 ] := Plot_89;
        Internal_Procedures[ 90 ] := Plot_90;
        Internal_Procedures[ 91 ] := Plot_91;
        Internal_Procedures[ 92 ] := Plot_92;
        Internal_Procedures[ 93 ] := Plot_93;
        Internal_Procedures[ 94 ] := Plot_94;
        Internal_Procedures[ 95 ] := Plot_95;
        Internal_Procedures[ 96 ] := Plot_96;
        Internal_Procedures[ 97 ] := Plot_97;
        Internal_Procedures[ 98 ] := Plot_98;
        Internal_Procedures[ 99 ] := Plot_99;
        Internal_Procedures[ 100 ] := Plot_100;
        Internal_Procedures[ 101 ] := Plot_101;
        Internal_Procedures[ 102 ] := Plot_102;
        Internal_Procedures[ 103 ] := Plot_103;
        Internal_Procedures[ 104 ] := Plot_104;
        Internal_Procedures[ 105 ] := Plot_105;
        Internal_Procedures[ 106 ] := Plot_106;
        Internal_Procedures[ 107 ] := Plot_107;
        Internal_Procedures[ 108 ] := Plot_108;
        Internal_Procedures[ 109 ] := Plot_109;
        Internal_Procedures[ 110 ] := Plot_110;
        Internal_Procedures[ 111 ] := Plot_111;
        Internal_Procedures[ 112 ] := Plot_112;
        Internal_Procedures[ 113 ] := Plot_113;
        Internal_Procedures[ 114 ] := Plot_114;
        Internal_Procedures[ 115 ] := Plot_115;
        Internal_Procedures[ 116 ] := Plot_116;
        Internal_Procedures[ 117 ] := Plot_117;
        Internal_Procedures[ 118 ] := Plot_118;
        Internal_Procedures[ 119 ] := Plot_119;
        Internal_Procedures[ 120 ] := Plot_120;
        Internal_Procedures[ 121 ] := Plot_121;
        Internal_Procedures[ 122 ] := Plot_122;
        Internal_Procedures[ 123 ] := Plot_123;
        Internal_Procedures[ 124 ] := Plot_124;
        Internal_Procedures[ 125 ] := Plot_125;
        Internal_Procedures[ 126 ] := Plot_126;
        Internal_Procedures[ 127 ] := Plot_127;
        Internal_Procedures[ 128 ] := Plot_128;
        Internal_Procedures[ 129 ] := Plot_129;
        Internal_Procedures[ 130 ] := Plot_130;
        Internal_Procedures[ 131 ] := Plot_131;
        Internal_Procedures[ 132 ] := Plot_132;
        Internal_Procedures[ 133 ] := Plot_133;
        Internal_Procedures[ 134 ] := Plot_134;
        Internal_Procedures[ 135 ] := Plot_135;
        Internal_Procedures[ 136 ] := Plot_136;
        Internal_Procedures[ 137 ] := Plot_137;
        Internal_Procedures[ 138 ] := Plot_138;
        Internal_Procedures[ 139 ] := Plot_139;
        Internal_Procedures[ 140 ] := Plot_140;
        Internal_Procedures[ 141 ] := Plot_141;
        Internal_Procedures[ 142 ] := Plot_142;
        Internal_Procedures[ 143 ] := Plot_143;
        Internal_Procedures[ 144 ] := Plot_144;
        Internal_Procedures[ 145 ] := Plot_145;
        Internal_Procedures[ 146 ] := Plot_146;
        Internal_Procedures[ 147 ] := Plot_147;
        Internal_Procedures[ 148 ] := Plot_148;
        Internal_Procedures[ 149 ] := Plot_149;
        Internal_Procedures[ 150 ] := Plot_150;
        Internal_Procedures[ 151 ] := Plot_151;
        Internal_Procedures[ 152 ] := Plot_152;
        Internal_Procedures[ 153 ] := Plot_153;
        Internal_Procedures[ 154 ] := Plot_154;
        Internal_Procedures[ 155 ] := Plot_155;
        Internal_Procedures[ 156 ] := Plot_156;
        Internal_Procedures[ 157 ] := Plot_157;
        Internal_Procedures[ 158 ] := Plot_158;
        Internal_Procedures[ 159 ] := Plot_159;
        Internal_Procedures[ 160 ] := Plot_160;
        Internal_Procedures[ 161 ] := Plot_161;
        Internal_Procedures[ 162 ] := Plot_162;
        Internal_Procedures[ 163 ] := Plot_163;
        Internal_Procedures[ 164 ] := Plot_164;
        Internal_Procedures[ 165 ] := Plot_165;
        Internal_Procedures[ 166 ] := Plot_166;
        Internal_Procedures[ 167 ] := Plot_167;
        Internal_Procedures[ 168 ] := Plot_168;
        Internal_Procedures[ 169 ] := Plot_169;
        Internal_Procedures[ 170 ] := Plot_170;
        Internal_Procedures[ 171 ] := Plot_171;
        Internal_Procedures[ 172 ] := Plot_172;
        Internal_Procedures[ 173 ] := Plot_173;
        Internal_Procedures[ 174 ] := Plot_174;
        Internal_Procedures[ 175 ] := Plot_175;
        Internal_Procedures[ 176 ] := Plot_176;
        Internal_Procedures[ 177 ] := Plot_177;
        Internal_Procedures[ 178 ] := Plot_178;
        Internal_Procedures[ 179 ] := Plot_179;
        Internal_Procedures[ 180 ] := Plot_180;
        Internal_Procedures[ 181 ] := Plot_181;
        Internal_Procedures[ 182 ] := Plot_182;
        Internal_Procedures[ 183 ] := Plot_183;
        Internal_Procedures[ 184 ] := Plot_184;
        Internal_Procedures[ 185 ] := Plot_185;
        Internal_Procedures[ 186 ] := Plot_186;
        Internal_Procedures[ 187 ] := Plot_187;
        Internal_Procedures[ 188 ] := Plot_188;
        Internal_Procedures[ 189 ] := Plot_189;
        Internal_Procedures[ 190 ] := Plot_190;
        Internal_Procedures[ 191 ] := Plot_191;
        Internal_Procedures[ 192 ] := Plot_192;
        Internal_Procedures[ 193 ] := Plot_193;
        Internal_Procedures[ 194 ] := Plot_194;
        Internal_Procedures[ 195 ] := Plot_195;
        Internal_Procedures[ 196 ] := Plot_196;
        Internal_Procedures[ 197 ] := Plot_197;
        Internal_Procedures[ 198 ] := Plot_198;
        Internal_Procedures[ 199 ] := Plot_199;
        Internal_Procedures[ 200 ] := Plot_200;
        Internal_Procedures[ 201 ] := Plot_201;
        Internal_Procedures[ 202 ] := Plot_202;
        Internal_Procedures[ 203 ] := Plot_203;
        Internal_Procedures[ 204 ] := Plot_204;
        Internal_Procedures[ 205 ] := Plot_205;
        Internal_Procedures[ 206 ] := Plot_206;
        Internal_Procedures[ 207 ] := Plot_207;
        Internal_Procedures[ 208 ] := Plot_208;
        Internal_Procedures[ 209 ] := Plot_209;
        Internal_Procedures[ 210 ] := Plot_210;
        Internal_Procedures[ 211 ] := Plot_211;
        Internal_Procedures[ 212 ] := Plot_212;
        Internal_Procedures[ 213 ] := Plot_213;
        Internal_Procedures[ 214 ] := Plot_214;
        Internal_Procedures[ 215 ] := Plot_215;
        Internal_Procedures[ 216 ] := Plot_216;
        Internal_Procedures[ 217 ] := Plot_217;
        Internal_Procedures[ 218 ] := Plot_218;
        Internal_Procedures[ 219 ] := Plot_219;
        Internal_Procedures[ 220 ] := Plot_220;
        Internal_Procedures[ 221 ] := Plot_221;
        Internal_Procedures[ 222 ] := Plot_222;
        Internal_Procedures[ 223 ] := Plot_223;
        Internal_Procedures[ 224 ] := Plot_224;
        Internal_Procedures[ 225 ] := Plot_225;
        Internal_Procedures[ 226 ] := Plot_226;
        Internal_Procedures[ 227 ] := Plot_227;
        Internal_Procedures[ 228 ] := Plot_228;
        Internal_Procedures[ 229 ] := Plot_229;
        Internal_Procedures[ 230 ] := Plot_230;
        Internal_Procedures[ 231 ] := Plot_231;
        Internal_Procedures[ 232 ] := Plot_232;
        Internal_Procedures[ 233 ] := Plot_233;
        Internal_Procedures[ 234 ] := Plot_234;
        Internal_Procedures[ 235 ] := Plot_235;
        Internal_Procedures[ 236 ] := Plot_236;
        Internal_Procedures[ 237 ] := Plot_237;
        Internal_Procedures[ 238 ] := Plot_238;
        Internal_Procedures[ 239 ] := Plot_239;
        Internal_Procedures[ 240 ] := Plot_240;
        Internal_Procedures[ 241 ] := Plot_241;
        Internal_Procedures[ 242 ] := Plot_242;
        Internal_Procedures[ 243 ] := Plot_243;
        Internal_Procedures[ 244 ] := Plot_244;
        Internal_Procedures[ 245 ] := Plot_245;
        Internal_Procedures[ 246 ] := Plot_246;
        Internal_Procedures[ 247 ] := Plot_247;
        Internal_Procedures[ 248 ] := Plot_248;
        Internal_Procedures[ 249 ] := Plot_249;
        Internal_Procedures[ 250 ] := Plot_250;
        Internal_Procedures[ 251 ] := Plot_251;
        Internal_Procedures[ 252 ] := Plot_252;
        Internal_Procedures[ 253 ] := Plot_253;
        Internal_Procedures[ 254 ] := Plot_254;
        Internal_Procedures[ 255 ] := Plot_Blank;
       {$EndIf} {FP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This function releases unit
    resources back to the system.

***************************************)

    Procedure Exit_Procedure; Far;
      Var
        My_Result: Integer_Type;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'Letters8.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}

       { Clean up the system }
       {$IfDef FreePascal}
        Font.Finish;
        My_Result := Font.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Font.Finish( My_Result );
       {$EndIf} {FP}

       {$IfDef Trace}
        TDoneInt( Trace_File, 'Exit_Procedure finished, result is', My_Result );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Letters8.Exit_Procedure finished' );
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
       { Start the system font }
        Font.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Font.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Letters8.Initialize: Font.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the new exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the standard character
      set.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Letters8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Letters8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Letters8 started' );
   {$EndIf}
  End.


