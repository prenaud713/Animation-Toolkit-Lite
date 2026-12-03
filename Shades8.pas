(*****************************************************************************

  Shades 8
    Unit version 1.33

  This unit holds special routines designed to rapidly draw images on a
    Z_buffered image plane.

  Features:
    Contains special tables that contain shading information to speed up
      rendering
    Uses special dimensions that make it easy to build fast look-ups that use
      shifting instead of multiplying to index the array.

  Limitations:
    Since other units are depending on these values, they must not be altered.

  Versions:
    1.00 - Original version.
    1.10 - Updated unit to prevent unnecessary re-building of the shade table.
    1.20 - Updated code to support Free Pascal compiler.
    1.21 - Updated code to use Trace unit and fixed other bugs.
    1.30 - Updated code for Delphi and Windows64.
    1.31 - Updated code for tracing.
    1.32 - Added Arm 32-bit assembler code.
    1.33 - Added Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2015-2024

  Dedication:
    To the memory of St. Lawrence.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS PC-DOS
    Windows(32/64).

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

Unit Shades8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set unit up for overlays }
   {$EndIf}

    Uses
      Images8,
      ImgCore8,
      Semaphor;

(***************************************

  Caution!

    Do not alter these array sizes as
    the succeeding units depend on them
    exactly as they are defined here.

***************************************)

    Const
     { Defines the amount of intensity value stored in the internal shade
       table.  I picked 15 because it doesn't tax the MS-DOS 64k barrier
       and memory limits too much.  PLEASE DO NOT CHANGE! }
      Max_Intensity = $F;

     { Defines the size of the depth mapping system in terms of bits used.
       A larger amount results in better shading, while a smaller amount
       gives better performance. }
      Max_Depth_Bits = 4;

     { This value is defined as a function of max depth bits. }
      Max_Depth = Pred( 1 shl Max_Depth_Bits );

     { This value defined how much to shift for the depth mapping array. }
      Shift_Amount = 16 - Max_Depth_Bits;

    Type
     { This type defines a level of shading and holds one value for each color. }
      Shade_Level_Type = packed Array[ 0 .. 255 ] of Byte;

     { This type defines a shading level and holds one value for each shade depth. }
      Depth_Level_Type = packed Array[ 0 .. Max_Depth ] of Byte;

     { This defines the basic color semaphore type }
      Color_Semaphore_Type = Object( Semaphore_Object_Type )
                               Last_Color: Integer;
                             End;

    Var
     { This is the color table locking semaphore for these structures. }
      Color_Semaphore: Color_Semaphore_Type;

     { This variable holds the current color level for
       drawing a single color (solid) color panel. }
      Color_Level: Depth_Level_Type;

     { This variable holds the main coloring-shading structure - DO NOT CHANGE! }
      Color_Table: packed Array[ 0 .. 255 ] of Depth_Level_Type;

     { This variable holds the current shading level for texture mapping. }
      Shade_Level: Shade_Level_Type;

     { This variable holds the current shading structure
       while shading a multiple colored texture map. - DO NOT CHANGE! }
      Shade_Table: packed Array[ 0 .. Max_Intensity ] of Shade_Level_Type;

(*************************************************

  Procedure:  Internal generate shade table.

    This procedure generates the shade table
    that's used by the panel-sphere system for
    depth coloring.  This allows for the illusion
    of depth and fogging effects.

*************************************************)

    Procedure Internal_Generate_Shade_Table( Far_Color: Integer );

(***************************************

  Function:  Get color.

    This function returns the color
    needed for the supplied depth out of
    the Color level data structure.

***************************************)

    Function Get_Color( Depth: Integer ): Integer;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This generates faster code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional code for speedier processing }
    {$UnDef Faster}
    {$Define Faster}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ECodes;

    Var
     { Holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Internal generate shade table.

    As previously defined.

*************************************************)

    Procedure Internal_Generate_Shade_Table( Far_Color: Integer );
      Const
        Title = 'Internal_Generate_Shade_Table';
      Var
        My_Result: Integer_Type;
        Shade,
        New_Red,
        New_Blue,
        New_Green,
        New_Shade,
        Color_Range: Integer;
        Red,
        Blue,
        Green,
        Far_Red,
        Far_Blue,
        Far_Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Shades8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Determine if the color has changed }
        If Far_Color <> Color_Semaphore.Last_Color
          then
            Begin
             { Change the color }
              Color_Semaphore.Last_Color := Far_Color;
             { If the new far color isn't clear... }
              If Far_Color <> Clear
                then
                  Begin
                   { Lock the palette }
                    My_Result := Palette_Reserve;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Palette_Reserve error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Shades8.' + Title + ': Palette_Reserve error', My_Result );
                         {$EndIf}
                        End;
                   { Break down the color to it's components }
                    Seperate_Color( Far_Color, Far_Red, Far_Blue, Far_Green );
                   { Generate a new color table }
                    For Color_Range := 0 to 255 do
                      Begin
                        Seperate_Color( Color_Range, Red, Blue, Green );
                        For Shade := 0 to Max_Depth do
                          Begin
                            New_Shade := Max_Depth - Shade;
                            New_Red := ( ( Red * New_Shade ) + ( Far_Red * Shade ) ) div Max_Depth;
                            New_Blue := ( ( Blue * New_Shade ) + ( Far_Blue * Shade ) ) div Max_Depth;
                            New_Green := ( ( Green * New_Shade ) + ( Far_Green * Shade ) ) div Max_Depth;
                            Color_Table[ Color_Range, Shade ] := Internal_Map_Color( New_Red, New_Blue, New_Green );
                          End;
                      End;
                   { Release the palette }
                    My_Result := Palette_Release;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Palette_Release error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Shades8.' + Title + ': Palette_Release error', My_Result );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                   { Generate a new color table for a clear far color }
                    For Color_Range := 0 to 255 do
                      For Shade := 0 to Max_Depth do
                        Color_Table[ Color_Range, Shade ] := Color_Range;
                  End;
             { Generate the shade table }
              For Shade := 0 to Max_Intensity do
                For Color_Range := 0 to 255 do
                  Begin
                    Seperate_Color( Color_Range, Red, Blue, Green );
                    Red := ( Red * Shade ) div Max_Intensity;
                    Blue := ( Blue * Shade ) div Max_Intensity;
                    Green := ( Green * Shade ) div Max_Intensity;
                    Shade_Table[ Shade, Color_Range ] := Map_Color( Red, Blue, Green );
                  End;
            End;
       { Release the structure }
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Shades8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get color.

    As previously defined.

***************************************)

    Function Get_Color( Depth: Integer ): Integer;
     {$IfNDef Optimize}
      Var
        Shade: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color starting' );
       {$EndIf}
        Shade := ( Depth shr Shift_Amount ) and Max_Depth;
        Get_Color := Color_Level[ Shade ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        MovZX EAx, word ptr Depth
        ShR EAx, Shift_Amount
        And EAx, Max_Depth
        MovZX EAx, byte ptr Shades8.Color_Level[ EAx ]
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          MovZX EAx, word ptr Depth
          ShR EAx, Shift_Amount
          LEA ESi, Shades8.Color_Level
          And EAx, Max_Depth
          MovZX Ax, byte ptr [ ESi + EAx ]
          Mov @Result, Ax
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Bx, Depth
        Mov Cl, Shift_Amount
        XOr Dx, Dx
        ShR Bx, Cl
        LEA Si, Color_Level
        And Bx, Max_Depth
        XOr Ah, Ah
        Mov Al, [ Ds: Si + Bx ]
      End;
     {$Else}
      Var
        Color_Pointer: Pointer;
        Shade: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color starting' );
       {$EndIf}
        Color_Pointer := @Color_Level;
       {$IfDef AMD64}
        Asm
          MovSX RAx, Depth
          SAR RAx, Shift_Amount
          Mov RSi, Color_Pointer
          And RAx, Max_Depth
          MovZX EAx, byte ptr [ RSi + RAx ]
          Mov @Result, Ax
        End [ 'RAx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdRSH R0, Depth
          ASR R1, R0, Shift_Amount
          And R0, R1, Max_Depth
          LdR R1, Color_Pointer
          LdRB R0, [ R0, R1 ]
          StRH R0, __Result
        End [ 'R0', 'R1' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdRSH X0, Depth
          LdR X2, Color_Pointer
          ASR X1, X0, Shift_Amount
          And X0, X1, Max_Depth
          LdRB W0, [ X2, X0 ]
          StRH W0, __Result
        End [ 'X0', 'X1', 'X2' ];
       {$Else}
        Shade := ( Depth shr Shift_Amount ) and Max_Depth;
        Get_Color := Color_Level[ Shade ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure disposes of the unit
    color semaphore.

***************************************)

    Procedure Exit_Procedure; Far;
      Var
        My_Result: Integer_Type;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'Shades8.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}
       { Dispose of the color semaphore }
       {$IfDef FreePascal}
        Color_Semaphore.Finish;
        My_Result := Color_Semaphore.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Color_Semaphore.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: Color_Semaphore.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Exit_Procedure finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Shades8.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the unit
    color semaphore.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Start the semaphore }
        Color_Semaphore.Initialize( My_Result );
       { Set the last color }
        If My_Result = 0
          then
            Color_Semaphore.Last_Color := -1
          else
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Color_Semaphore.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'Shades8.Initialize: Color_Semaphore.Initialize error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set the new exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Shades8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Shades8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Shades8 started' );
   {$EndIf}
  End.


