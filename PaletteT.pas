(*****************************************************************************

  Palette TrueColor
    Unit version 2.0

  This unit is designed to combine the palette routines together to remove
    redundant code.

  How it works:
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired result.

  Features:
    This unit mirrors the Palette8 unit.

  Limitations:
    None.

  Versions
    1.00 - version derived from Palette.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Trace unit and new Semaphore routines.
    1.30 - Updated code for Delphi and Windows64.
    1.31 - Updated code for tracing.
    2.00 - Removed irrelevant code.

  Authors:
    Paul Renaud - 2019-2022, 2015-2017, 2003-1999, 1997, 1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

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

Unit PaletteT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgCoreT,
      ScrnBseT,
      Semaphor;

    Type
     { This type defines the new screen type for palette use }
      Palette_Screen_Type = Object( Screen_Type )
                              Function Internal_Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element; virtual;
                              Function Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element; virtual;
                              Function Seperate_Color( Color: Image_Element; Var Red, Blue, Green, Alpha: Byte ): LongInt; virtual;
                              Function Set_The_Palette: LongInt; virtual;
                            End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MiscBase,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ScrnBufC,
      ScrnBufT;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
     {$W-}          { Eliminate stack frames where possible }
    {$EndIf}

   {$IfDef Trace}
    Var
     { Holds the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Palette screen type - Set the palette.

    This function sets up the screen palette.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Palette_Screen_Type.Set_The_Palette: LongInt;
      Const
        Title = 'Palette_Screen_Type.Set_The_Palette';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Set_The_Palette := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Seperate color.

    This function takes a color and returns it's
    seperate elements.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Palette_Screen_Type.Seperate_Color( Color: Image_Element; Var Red, Blue, Green, Alpha: Byte ): LongInt;
      Const
        Title = 'Palette_Screen_Type.Seperate_Color';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Red := Color.Red;
        Blue := Color.Blue;
        Green := Color.Green;
        Alpha := Color.Alpha;
       { Set the return value }
        Seperate_Color := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Palette screen type - Internal map color.

    This function sets the color.

***********************************************************)

    Function Palette_Screen_Type.Internal_Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element;
      Const
        Title = 'Palette_Screen_Type.Internal_Map_Color';
      Var
        Color: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Color.Red := Red;
        Color.Blue := Blue;
        Color.Green := Green;
        Color.Alpha := Alpha;
       { Set the return value }
        Internal_Map_Color := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Palette screen type - Map color.

    This function sets the color.

*************************************************)

    Function Palette_Screen_Type.Map_Color( Red, Blue, Green, Alpha: Byte ): Image_Element;
      Const
        Title = 'Palette_Screen_Type.Map_Color';
      Var
        Color: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Color.Red := Red;
        Color.Blue := Blue;
        Color.Green := Green;
        Color.Alpha := Alpha;
       { Set the return value }
        Map_Color := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{-----------------------------------------------------------------------------}

(***************************************

  Main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PaletteT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PaletteT initialized' );
   {$EndIf}
  End.


