(*****************************************************************************

  ColorBase
    Unit version 1.11

  This unit is defined to consolidate the color record defined in several
    units into one location.

  Purpose:
    Defines the basic types used for system.

  How it works:
    Basic enough, doesn't do anything in particular.

  Features:
    Now allows for color comparisons.

  Limitations:
    None.

  Versions
    1.0  - Original version.
    1.1  - Updated code with color comparison routines.
    1.11 - Updated code for tracing.

  Authors:
    Paul Renaud - 2015-2020.

  Compilers:
    Turbo Pascal versions 6+
    Virtual Pascal versions 2.1+
    Speed Pascal versions 1.5+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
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

Unit ColorBse;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    {$IfDef TurboPascal}
     {$O+,F+}  { Set unit up for overlays }
    {$EndIf}

    Type
     { This defines the color type used by various units:  PLEASE DON'T CHANGE! }
      Color_Type = packed Record
                     Blue,
                     Green,
                     Red,
                     Alpha: Byte;
                   End;

(***************************************

  Function:  Colors equal?

    This function returns true if the 2
    supplied colors (minus the alpha
    channels) are equal.

***************************************)

    Function Colors_Equal( Var Color1, Color2: Color_Type ): Boolean;

(***************************************

  Function:  Colors Unequal?

    This function returns true if the 2
    supplied colors (minus the alpha
    channels) are not equal

***************************************)

    Function Colors_UnEqual( Var Color1, Color2: Color_Type ): Boolean;

(***************************************

  Function:  Whole Colors equal?

    This function returns true if the 2
    supplied colors (including the alpha
    channels) are equal.

***************************************)

    Function Whole_Colors_Equal( Var Color1, Color2: Color_Type ): Boolean;

(***************************************

  Function:  Whole Colors Unequal?

    This function returns true if the 2
    supplied colors (including the
    alpha channels) are not equal

***************************************)

    Function Whole_Colors_UnEqual( Var Color1, Color2: Color_Type ): Boolean;

{----------------------------------------------------------------------------}

  Implementation

   { When set generates additional tracing code. }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define ErrorDialog}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ECodes;

   {$IfDef Trace}
    Var
     { Holds the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Colors equal?

    As previously defined.

***************************************)

    Function Colors_Equal( Var Color1, Color2: Color_Type ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Colors_Equal starting' );
       {$EndIf}
       { Compares the color elements of the two colors }
        My_Result := ( Color1.Red = Color2.Red ) and ( Color1.Blue = Color2.Blue ) and ( Color1.Green = Color2.Green );
       { Set the return code }
        Colors_Equal := My_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Colors_Equal finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Colors Unequal?

    As previously defined.

***************************************)

    Function Colors_UnEqual( Var Color1, Color2: Color_Type ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Colors_UnEqual starting' );
       {$EndIf}
       { Compare The color elements of the two colors }
        My_Result := ( Color1.Red <> Color2.Red ) or ( Color1.Blue <> Color2.Blue ) or ( Color1.Green <> Color2.Green );
       { Set the return code }
        Colors_UnEqual := My_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Colors_UnEqual finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Whole Colors equal?

    As previously defined.

***************************************)

    Function Whole_Colors_Equal( Var Color1, Color2: Color_Type ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Whole_Colors_Equal starting' );
       {$EndIf}
       { Compares all elements of the two colors }
        My_Result := ( Color1.Red = Color2.Red ) and ( Color1.Blue = Color2.Blue ) and
                     ( Color1.Green = Color2.Green ) and ( Color1.Alpha = Color2.Alpha );
       { Set the return code }
        Whole_Colors_Equal := My_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Whole_Colors_Equal finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Whole Colors Unequal?

    As previously defined.

***************************************)

    Function Whole_Colors_UnEqual( Var Color1, Color2: Color_Type ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Whole_Colors_UnEqual starting' );
       {$EndIf}
       { Compares all elements of the two colors }
        My_Result := ( Color1.Red <> Color2.Red ) or ( Color1.Blue <> Color2.Blue ) or
                     ( Color1.Green <> Color2.Green ) or ( Color1.Alpha <> Color2.Alpha );
       { Set the return code }
        Whole_Colors_UnEqual := My_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Whole_Colors_UnEqual finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Verify the structure size.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ColorBse starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'ColorBse.Txt', 'Unit starting' );
   {$EndIf}
   { Ensure the the color type is exactly the proper size }
    If SizeOf( Color_Type ) <> 4
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'ColorBse: Color_Type size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'ColorBse: Color_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWrite( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ColorBse started' );
   {$EndIf}
  End.



