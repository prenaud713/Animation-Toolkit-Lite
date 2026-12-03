(*****************************************************************************

  Panel Sort
    Unit version 3.13

  This unit holds special support routines for the panel unit.

  Purpose:
    3d graphics require very fast rendering routines that can quickly produce
    the needed display.  This unit provides support routines optimized for
    speed.

  How it works:
    May use the bubble sort method or the quick sorting method to sort the
    lists.
    With experimentation, I've determined that due to procedure overhead,
    the bubble sort may be faster than quick sorting for very small lists.

  Features:
    Use of assembler code, speeds up the sort immensely.

  Versions:
    1.00 - original version.
    1.10 - converted fixed point variables to floating in color routines.
    1.20 - Added support for Windos95.
    1.21 - Fixed several bugs.
    1.22 - Expanded panel routine to use full 32-bit accuracy in 16-bit code.
    1.30 - Added additional optimizing code to skip pre-filling.
    1.40 - Added new routines for gouraud shading.
    1.50 - Corrected Z-buffer rendering errors.
    1.51 - Adjusted code for more speed.
    1.52 - Added code for Virtual Pascal.
    1.53 - renamed code to work with revised panel unit.
    1.60 - Updated code to support Free Pascal compiler.
    1.61 - Updated code to use Trace unit.
    1.70 - Updated unit for Delphi and Windows64.
    2.00 - Updated unit to support floating point numbers.
    2.01 - Updated code for tracing.
    2.10 - Added additional structures & Code.
    2.11 - Changed code for additional speed.
    3.00 - Altered unit to expose direct access to quick sort routines.
    3.01 - Minor alterations for faster performance.
    3.02 - Added Arm 32-bit assembler code.
    3.10 - expanded bubble sort code for alternative use.
    3.11 - Minor changes for faster performance.
    3.12 - Added Arm 64-bit assembler code.
    3.13 - Modified AMD-64 bit assembler for faster performance.

  Authors:
    Paul Renaud - 2019-2025, 2016-2017, 1999-2003.

  Dedication:
    To St. Michael.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0 +
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64-untested), Intel(32/64)
    MS-DOS, MDOS, PCDOS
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

Unit PnlSort;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlays & numeric co-processor }
    {$R-,S-}     { Turn off range checking & stack checking }
   {$EndIf}

    Uses
      FastMath,
      MiscBase;

    Const
     { Defines the maximum number of points allowed by the procedures }
      Max_Points = 32;  {100}

    Type
     { This defines the input byte type - DO NOT CHANGE! }
      Pass_Byte_Type = packed Array[ 0 .. Max_Points ] of Byte;

     { This defines the input integer type - DO NOT CHANGE! }
      Pass_Integer_Type = packed Array[ 0 .. Max_Points ] of LongInt;

     { This defines the input real type - DO NOT CHANGE! }
      Pass_Real_Type = packed Array[ 0 .. Max_Points ] of Single;

     { This defines the input points type - DO NOT CHANGE! }
      Pass_Points_Type = packed Array[ 0 .. Max_Points ] of Vector_3D_Type;

(***************************************

  Procedure:  Sort elements 1.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements1( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 2.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements2( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                              Var S_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 3.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements3( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                              Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 4.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements4( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 5.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements5( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type;
                              Var S_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 6.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements6( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type;
                              Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 7.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements7( Var X_Array, Y_Array, Z_Array, C_Array: Pass_Integer_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 1 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements1_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 2 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements2_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var S_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 3 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements3_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 4 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements4_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var I_Array, J_Array: Pass_Integer_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 5 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements5_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var I_Array, J_Array: Pass_Integer_Type; Var S_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 6 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements6_F( Var X_Array, Y_Array: Pass_Integer_Type;
                                Var Z_Array: Pass_Real_Type; Var I_Array, J_Array: Pass_Integer_Type;
                                Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );

(***************************************

  Procedure:  Sort elements 7 - Float.

    This function sorts the given arrays
    of points as perscribed by the Y
    element array.

***************************************)

    Procedure Sort_Elements7_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var C_Array: Pass_Integer_Type; Points: ShortInt );

(***************************************

  Procedure:  Quick sort 1 - Float.

    This procedure sorts the elements of
    the three arrays using the quick
    sort recursive routine by the values
    in the Y_Array;

***************************************)

    Procedure Quick_Sort1_F( Var X_Array, Y_Array: Pass_Integer_Type;
                             Var Z_Array: Pass_Real_Type; My_Low, My_High: Integer_Type );

(***************************************

  Procedure:  Quick sort 2 - Float.

    This procedure sorts the elements of
    the four arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort2_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var S_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );

(***************************************

  Procedure:  Quick Sort 3 - Float.

    This procedure sorts the elements of
    the six arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort3_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var R_Array, B_Array, G_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );

(***************************************

  Procedure:  Quick sort 4 - Float.

    This procedure sorts the elements of
    the five arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort4_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var I_Array, J_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );

(***************************************

  Procedure:  Quick sort 5 - Float.

    This procedure sorts the elements of
    the six arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort5_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var I_Array, J_Array: Pass_Integer_Type;
                             Var S_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );

(***************************************

  Procedure:  Quick sort 6 - Float.

    This procedure sorts the elements of
    the eight arrays using the quick
    sort recursive routine by the values
    in the Y_Array;

***************************************)

    Procedure Quick_Sort6_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var I_Array, J_Array: Pass_Integer_Type; Var R_Array, B_Array,
                             G_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );

(***************************************

  Procedure:  Quick sort 7 - Float.

    This procedure sorts the elements of
    the five arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort7_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var C_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );

{----------------------------------------------------------------------------}

  Implementation

   { This generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This generates faster code }
    {$UnDef Optimize}
    {$Define Optimize}

   { This uses alternate quick sort code }
    {$UnDef Quick}
    {$Define noQuick}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 1.

    This procedure sorts the elements of
    the three arrays using the quick
    sort recursive routine by the values
    in the Y_Array;

***************************************)

    Procedure Quick_Sort1( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort1 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov Cl, 2
          Mov Bx, New_Low
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov R8, X_Array
          Mov R9, Y_Array
          Mov R10, Z_Array
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          SAR RSi, 1
          Mov EAx, [ R9 + RSi * 4 ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ R9 + RSi * 4 ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ R9 + RSi * 4 ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov EAx, [ R9 + RBx * 4 ]
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ECx, [ R8 + RBx * 4 ]
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov EDx, [ R10 + RBx * 4 ]
          XChg EAx, [ R9 + RSi * 4 ]
          XChg ECx, [ R8 + RSi * 4 ]
          XChg EDx, [ R10 + RSi * 4 ]
          Mov [ R9 + RBx * 4 ], EAx
          Mov [ R8 + RBx * 4 ], ECx
          Mov [ R10 + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'R9', 'R10' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort1( X_Array, Y_Array, Z_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort1( X_Array, Y_Array, Z_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort1 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 2.

    This procedure sorts the elements of
    the four arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort2( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                           Var S_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort2 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Dl, [ ESi + EBx ]
          XChg Dl, [ ESi + ECx ]
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          LEs Di, S_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov R8, X_Array
          Mov R9, Y_Array
          Mov R10, Z_Array
          Mov R11, S_Array
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + R9 ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + R9 ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + R9 ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov Al, [ R11 + RBx ]
          XChg Al, [ R11 + RSi ]
          Mov [ R11 + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov EDx, [ R9 + RBx * 4 ]
          XChg EDx, [ R9 + RSi * 4 ]
          Mov [ R9 + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov EAx, [ R8 + RBx * 4 ]
          XChg EAx, [ R8 + RSi * 4 ]
          Mov [ R8 + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov EDx, [ R10 + RBx * 4 ]
          XChg EDx, [ R10 + RSi * 4 ]
          Mov [ R10 + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, S_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB R1, [ R8, R3 ]
          LdRB R0, [ R8, R4 ]
          StRB R1, [ R8, R4 ]
          StRB R0, [ R8, R3 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, S_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB W1, [ X8, X3 ]
          LdRB W0, [ X8, X4 ]
          StRB W1, [ X8, X4 ]
          StRB W0, [ X8, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort2( X_Array, Y_Array, Z_Array, S_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort2( X_Array, Y_Array, Z_Array, S_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort2 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 3.

    This procedure sorts the elements of
    the six arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort3( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                           Var R_Array, B_Array, G_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort3 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Dl, [ ESi + EBx ]
          XChg Dl, [ ESi + ECx ]
          Mov [ ESi + EBx ], Dl
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Dl, [ ESi + EBx ]
          XChg Dl, [ ESi + ECx ]
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          LEs Di, R_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          LEs Di, B_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          LEs Di, G_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov R8, X_Array
          Mov R9, Y_Array
          Mov R10, Z_Array
          Mov R11, R_Array
          Mov R12, B_Array
          Mov R13, G_Array
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + R9 ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + R9 ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + R9 ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov Al, [ R11 + RBx ]
          XChg Al, [ R11 + RSi ]
          Mov [ R11 + RBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov Dl, [ R12 + RBx ]
          XChg Dl, [ R12 + RSi ]
          Mov [ R12 + RBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov Al, [ R13 + RBx ]
          XChg Al, [ R13 + RSi ]
          Mov [ R13 + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov EDx, [ R9 + RBx * 4 ]
          XChg EDx, [ R9 + RSi * 4 ]
          Mov [ R9 + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov EAx, [ R8 + RBx * 4 ]
          XChg EAx, [ R8 + RSi * 4 ]
          Mov [ R8 + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov EDx, [ R10 + RBx * 4 ]
          XChg EDx, [ R10 + RSi * 4 ]
          Mov [ R10 + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R9, B_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          LdR R8, R_Array
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdRB R1, [ R8, R3 ]
          LdRB R0, [ R8, R4 ]
          StRB R1, [ R8, R4 ]
          StRB R0, [ R8, R3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdRB R1, [ R9, R3 ]
          LdRB R0, [ R9, R4 ]
          LdR R8, G_Array
          StRB R1, [ R9, R4 ]
          StRB R0, [ R9, R3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdRB R1, [ R8, R3 ]
          LdRB R0, [ R8, R4 ]
          StRB R1, [ R8, R4 ]
          StRB R0, [ R8, R3 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, R_Array
          LdR X9, B_Array
          LdR X10, G_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdRB W1, [ X8, X3 ]
          LdRB W0, [ X8, X4 ]
          StRB W1, [ X8, X4 ]
          StRB W0, [ X8, X3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdRB W1, [ X9, X3 ]
          LdRB W0, [ X9, X4 ]
          StRB W1, [ X9, X4 ]
          StRB W0, [ X9, X3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdRB W1, [ X10, X3 ]
          LdRB W0, [ X10, X4 ]
          StRB W1, [ X10, X4 ]
          StRB W0, [ X10, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort3( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort3( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 4.

    This procedure sorts the elements of
    the five arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort4( Var X_Array, Y_Array, Z_Array, I_Array,
                           J_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort4 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx ], EAx
          Mov [ ESi + EBx ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov Bx, New_Low
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          LEs Di, I_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          LEs Di, J_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov RSi, I_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov RSi, J_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR R1, [ R9, R3, LSL #2 ]
          LdR R0, [ R9, R4, LSL #2 ]
          StR R1, [ R9, R4, LSL #2 ]
          StR R0, [ R9, R3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR W1, [ X9, X3, LSL #2 ]
          LdR W0, [ X9, X4, LSL #2 ]
          StR W1, [ X9, X4, LSL #2 ]
          StR W0, [ X9, X3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort4( X_Array, Y_Array, Z_Array, I_Array, J_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort4( X_Array, Y_Array, Z_Array, I_Array, J_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 5.

    This procedure sorts the elements of
    the six arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort5( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type;
                           Var S_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort5 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          LEs Di, S_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          LEs Di, I_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          LEs Di, J_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov RSi, S_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov RSi, I_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov RSi, J_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR R1, [ R9, R3, LSL #2 ]
          LdR R0, [ R9, R4, LSL #2 ]
          LdR R2, S_Array
          StR R1, [ R9, R4, LSL #2 ]
          StR R0, [ R9, R3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
          LdR R2, Examine
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, S_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR W1, [ X9, X3, LSL #2 ]
          LdR W0, [ X9, X4, LSL #2 ]
          StR W1, [ X9, X4, LSL #2 ]
          StR W0, [ X9, X3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB W1, [ X10, X3 ]
          LdRB W0, [ X10, X4 ]
          StRB W1, [ X10, X4 ]
          StRB W0, [ X10, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort5( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort5( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort5 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 6.

    This procedure sorts the elements of
    the eight arrays using the quick
    sort recursive routine by the values
    in the Y_Array;

***************************************)

    Procedure Quick_Sort6( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type;
                           Var R_Array, B_Array, G_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort6 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Dl, [ ESi + EBx ]
          XChg Dl, [ ESi + ECx ]
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          LEs Di, R_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          LEs Di, B_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          LEs Di, G_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          LEs Di, I_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          LEs Di, J_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov RSi, R_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov RSi, B_Array
          Mov Dl, [ RSi + RBx ]
          XChg Dl, [ RSi + RCx ]
          Mov [ RSi + RBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov RSi, G_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov RSi, I_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov RSi, J_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR R1, [ R9, R3, LSL #2 ]
          LdR R0, [ R9, R4, LSL #2 ]
          StR R1, [ R9, R4, LSL #2 ]
          StR R0, [ R9, R3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdR R2, R_Array
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdR R2, B_Array
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdR R2, G_Array
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
          LdR R2, Examine
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, R_Array
          LdR X11, B_Array
          LdR X12, G_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR W1, [ X9, X3, LSL #2 ]
          LdR W0, [ X9, X4, LSL #2 ]
          StR W1, [ X9, X4, LSL #2 ]
          StR W0, [ X9, X3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdRB W1, [ X10, X3 ]
          LdRB W0, [ X10, X4 ]
          StRB W1, [ X10, X4 ]
          StRB W0, [ X10, X3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdRB W1, [ X11, X3 ]
          LdRB W0, [ X11, X4 ]
          StRB W1, [ X11, X4 ]
          StRB W0, [ X11, X3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdRB W1, [ X12, X3 ]
          LdRB W0, [ X12, X4 ]
          StRB W1, [ X12, X4 ]
          StRB W0, [ X12, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'X12' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort6( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort6( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort6 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 7.

    This procedure sorts the elements of
    the five arrays using the quick sort
    recursive routine by the values in
    the Y_Array;

***************************************)

    Procedure Quick_Sort7( Var X_Array, Y_Array, Z_Array, C_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );
      Var
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort7 starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := C_Array[ New_Low ];
                C_Array[ New_Low ] := C_Array[ New_High ];
                C_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          Mov ESi, C_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          Mov ESi, C_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov Bx, New_Low
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          LEs Di, C_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          Mov RSi, C_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, C_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap C_Array[ New_Low ] and C_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
{Untested beta code}
Write( 'PnlSort-G ' );
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, C_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap C_Array[ New_Low ] and C_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary;
                Temporary := C_Array[ New_Low ];
                C_Array[ New_Low ] := C_Array[ New_High ];
                C_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort7( X_Array, Y_Array, Z_Array, C_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort7( X_Array, Y_Array, Z_Array, C_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort7 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 1 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort1_F( Var X_Array, Y_Array: Pass_Integer_Type;
                             Var Z_Array: Pass_Real_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary1: Single;
        Examine,
        Temporary2: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort1_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary2 := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary2;
                Temporary2 := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary2;
                Temporary1 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary1;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov Cl, 2
          Mov Bx, New_Low
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary2 := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary2;
                Temporary2 := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary2;
                Temporary1 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary1;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort1_F( X_Array, Y_Array, Z_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort1_F( X_Array, Y_Array, Z_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort1_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 2 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort2_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var S_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary2: Single;
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort2_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          LEs Di, S_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov RSi, S_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, S_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB R1, [ R8, R3 ]
          LdRB R0, [ R8, R4 ]
          StRB R1, [ R8, R4 ]
          StRB R0, [ R8, R3 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, S_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB W1, [ X8, X3 ]
          LdRB W0, [ X8, X4 ]
          StRB W1, [ X8, X4 ]
          StRB W0, [ X8, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort2_F( X_Array, Y_Array, Z_Array, S_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort2_F( X_Array, Y_Array, Z_Array, S_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort2_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick Sort 3 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort3_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var R_Array, B_Array, G_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary2: Single;
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort3_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Dl, [ ESi + EBx ]
          XChg Dl, [ ESi + ECx ]
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EDx, [ ESi + EBx * 4 ]
          Xchg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          LEs Di, R_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          LEs Di, B_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          LEs Di, G_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov RSi, R_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov RSi, B_Array
          Mov Dl, [ RSi + RBx ]
          XChg Dl, [ RSi + RCx ]
          Mov [ RSi + RBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov RSi, G_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R9, B_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          LdR R8, R_Array
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdRB R1, [ R8, R3 ]
          LdRB R0, [ R8, R4 ]
          StRB R1, [ R8, R4 ]
          StRB R0, [ R8, R3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdRB R1, [ R9, R3 ]
          LdRB R0, [ R9, R4 ]
          LdR R8, G_Array
          StRB R1, [ R9, R4 ]
          StRB R0, [ R9, R3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdRB R1, [ R8, R3 ]
          LdRB R0, [ R8, R4 ]
          StRB R1, [ R8, R4 ]
          StRB R0, [ R8, R3 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, R_Array
          LdR X9, B_Array
          LdR X10, G_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdRB W1, [ X8, X3 ]
          LdRB W0, [ X8, X4 ]
          StRB W1, [ X8, X4 ]
          StRB W0, [ X8, X3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdRB W1, [ X9, X3 ]
          LdRB W0, [ X9, X4 ]
          StRB W1, [ X9, X4 ]
          StRB W0, [ X9, X3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdRB W1, [ X10, X3 ]
          LdRB W0, [ X10, X4 ]
          StRB W1, [ X10, X4 ]
          StRB W0, [ X10, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort3_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 4 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort4_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var I_Array, J_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary2: Single;
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort4_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov Bx, New_Low
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          LEs Di, I_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          LEs Di, J_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov RSi, I_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov RSi, J_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR R1, [ R9, R3, LSL #2 ]
          LdR R0, [ R9, R4, LSL #2 ]
          StR R1, [ R9, R4, LSL #2 ]
          StR R0, [ R9, R3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR W1, [ X9, X3, LSL #2 ]
          LdR W0, [ X9, X4, LSL #2 ]
          StR W1, [ X9, X4, LSL #2 ]
          StR W0, [ X9, X3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort4_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 5 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort5_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var I_Array, J_Array: Pass_Integer_Type;
                             Var S_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary2: Single;
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort5_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov ESi, S_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          LEs Di, S_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          LEs Di, I_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          LEs Di, J_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap S_Array[ New_Low ] and S_Array[ New_High ] }
          Mov RSi, S_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov RSi, I_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov RSi, J_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR R1, [ R9, R3, LSL #2 ]
          LdR R0, [ R9, R4, LSL #2 ]
          LdR R2, S_Array
          StR R1, [ R9, R4, LSL #2 ]
          StR R0, [ R9, R3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
          LdR R2, Examine
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, S_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR W1, [ X9, X3, LSL #2 ]
          LdR W0, [ X9, X4, LSL #2 ]
          StR W1, [ X9, X4, LSL #2 ]
          StR W0, [ X9, X3, LSL #2 ]
         (* Swap S_Array[ New_Low ] and S_Array[ New_High ] *)
          LdRB W1, [ X10, X3 ]
          LdRB W0, [ X10, X4 ]
          StRB W1, [ X10, X4 ]
          StRB W0, [ X10, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := S_Array[ New_Low ];
                S_Array[ New_Low ] := S_Array[ New_High ];
                S_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort5_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 6 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort6_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var I_Array, J_Array: Pass_Integer_Type;
                             Var R_Array, B_Array, G_Array: Pass_Byte_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary2: Single;
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort6_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          Mov Dl, [ ESi + ECx ]
          Mov [ ESi + ECx ], Al
          Mov [ ESi + EBx ], Dl
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov ESi, R_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov ESi, B_Array
          Mov Dl, [ ESi + EBx ]
          XChg Dl, [ ESi + ECx ]
          Mov [ ESi + EBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov ESi, G_Array
          Mov Al, [ ESi + EBx ]
          XChg Al, [ ESi + ECx ]
          Mov [ ESi + EBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov ESi, I_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov ESi, J_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          LEs Di, R_Array
          Mov Bx, New_Low
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          LEs Di, B_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          LEs Di, G_Array
          Mov Al, [ Es:Di + Bx ]
          Mov Bx, New_High
          XChg Al, [ Es:Di + Bx ]
          Mov Bx, New_Low
          Mov [ Es:Di + Bx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          LEs Di, I_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          LEs Di, J_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap R_Array[ New_Low ] and R_Array[ New_High ] }
          Mov RSi, R_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap B_Array[ New_Low ] and B_Array[ New_High ] }
          Mov RSi, B_Array
          Mov Dl, [ RSi + RBx ]
          XChg Dl, [ RSi + RCx ]
          Mov [ RSi + RBx ], Dl
         { Swap G_Array[ New_Low ] and G_Array[ New_High ] }
          Mov RSi, G_Array
          Mov Al, [ RSi + RBx ]
          XChg Al, [ RSi + RCx ]
          Mov [ RSi + RBx ], Al
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap I_Array[ New_Low ] and I_Array[ New_High ] }
          Mov RSi, I_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap J_Array[ New_Low ] and J_Array[ New_High ] }
          Mov RSi, J_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR R1, [ R9, R3, LSL #2 ]
          LdR R0, [ R9, R4, LSL #2 ]
          StR R1, [ R9, R4, LSL #2 ]
          StR R0, [ R9, R3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdR R2, R_Array
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdR R2, B_Array
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdR R2, G_Array
          LdRB R1, [ R2, R3 ]
          LdRB R0, [ R2, R4 ]
          StRB R1, [ R2, R4 ]
          StRB R0, [ R2, R3 ]
          LdR R2, Examine
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, R_Array
          LdR X11, B_Array
          LdR X12, G_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap I_Array[ New_Low ] and I_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Swap J_Array[ New_Low ] and J_Array[ New_High ] *)
          LdR W1, [ X9, X3, LSL #2 ]
          LdR W0, [ X9, X4, LSL #2 ]
          StR W1, [ X9, X4, LSL #2 ]
          StR W0, [ X9, X3, LSL #2 ]
         (* Swap R_Array[ New_Low ] and R_Array[ New_High ] *)
          LdRB W1, [ X10, X3 ]
          LdRB W0, [ X10, X4 ]
          StRB W1, [ X10, X4 ]
          StRB W0, [ X10, X3 ]
         (* Swap B_Array[ New_Low ] and B_Array[ New_High ] *)
          LdRB W1, [ X11, X3 ]
          LdRB W0, [ X11, X4 ]
          StRB W1, [ X11, X4 ]
          StRB W0, [ X11, X3 ]
         (* Swap G_Array[ New_Low ] and G_Array[ New_High ] *)
          LdRB W1, [ X12, X3 ]
          LdRB W0, [ X12, X4 ]
          StRB W1, [ X12, X4 ]
          StRB W0, [ X12, X3 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'X12' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := I_Array[ New_Low ];
                I_Array[ New_Low ] := I_Array[ New_High ];
                I_Array[ New_High ] := Temporary;
                Temporary := J_Array[ New_Low ];
                J_Array[ New_Low ] := J_Array[ New_High ];
                J_Array[ New_High ] := Temporary;
                Temporary := R_Array[ New_Low ];
                R_Array[ New_Low ] := R_Array[ New_High ];
                R_Array[ New_High ] := Temporary;
                Temporary := B_Array[ New_Low ];
                B_Array[ New_Low ] := B_Array[ New_High ];
                B_Array[ New_High ] := Temporary;
                Temporary := G_Array[ New_Low ];
                G_Array[ New_Low ] := G_Array[ New_High ];
                G_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort6_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick sort 7 - Float.

    As previously defined.

***************************************)

    Procedure Quick_Sort7_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                             Var C_Array: Pass_Integer_Type; My_Low, My_High: Integer_Type );
      Var
        Temporary2: Single;
        Examine,
        Temporary: LongInt;
        New_Low,
        New_High: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort7_F starting' );
       {$EndIf}
       {$IfNDef Optimize}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := C_Array[ New_Low ];
                C_Array[ New_Low ] := C_Array[ New_High ];
                C_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          !Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          !Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE !Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Repeat1
          !Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          !Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE !Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp !Repeat2
          !Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG !Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          Mov ESi, C_Array
          Mov EAx, [ ESi + EBx * 4 ]
          Mov EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + ECx * 4 ], EAx
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc dword ptr New_Low
         { Dec( New_High ) }
          Dec dword ptr New_High
         { End }
          !Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE !Repeat0
        End;
       {$Else}
        Asm
          PushAD
         { New_Low := My_Low }
          Mov EAx, My_Low
         { New_High := My_High }
          Mov ESi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add ESi, EAx
          Mov EBx, Y_Array
          SAR ESi, 1
          Mov EAx, [ ESi * 4 + EBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov EBx, Y_Array
          Mov ESi, New_Low
          @Repeat1:
          Cmp [ ESi * 4 + EBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          Mov ESi, New_High
          @Repeat2:
          Cmp EAx, [ ESi * 4 + EBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec ESi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          Mov EBx, New_Low
          Cmp EBx, ESi
          JG @Skip1
          Mov ECx, ESi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov ESi, Y_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov ESi, X_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov ESi, Z_Array
          Mov EAx, [ ESi + EBx * 4 ]
          XChg EAx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EAx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          Mov ESi, C_Array
          Mov EDx, [ ESi + EBx * 4 ]
          XChg EDx, [ ESi + ECx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { New_Low := My_Low }
          Mov Ax, My_Low
         { New_High := My_High }
          Mov Bx, My_High
          Mov New_Low, Ax
          Mov New_High, Bx
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add Bx, Ax
          LEs Di, Y_Array
          Mov Cl, 2
          SAR Bx, 1       { quick div 2 }
          ShL Bx, Cl      { Scale index to long integers }
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Mov word ptr Examine, Ax
          Mov word ptr Examine + 2, Dx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov Ax, word ptr Examine
          Mov Dx, word ptr Examine + 2
          Mov Bx, New_Low
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat1:
          Cmp [ Es:Di + Bx + 2 ], Dx
          JG @Out1
          JL @Not_Out1
          Cmp [ Es:Di + Bx ], Ax
          JAE @Out1
          @Not_Out1:
         { Inc( New_Low ) }
          Inc New_Low
          Add Bx, 4
          Jmp @Repeat1
          @Out1:
         { While Examine < Y_Array[ New_High ] do }
          { Mov Ax, word ptr Examine }
          { Mov Dx, word ptr Examine + 2 }
          Mov Bx, New_High
          Mov Cl, 2
          ShL Bx, Cl
          LEs Di, Y_Array
          @Repeat2:
          Cmp Dx, [ Es:Di + Bx + 2 ]
          JG @Out2
          JL @Not_Out2
          Cmp Ax, [ Es:Di + Bx ]
          JAE @Out2
          @Not_Out2:
         { Dec( New_High ) }
          Dec New_High
          Sub Bx, 4
          Jmp @Repeat2
          @Out2:
         { If New_Low <= New_High then Begin }
          Mov Bx, New_Low
          Mov Cx, New_High
          Cmp Bx, Cx
          JG @Skip1
          Mov Cl, 2
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov Bx, New_Low
          ShL Bx, Cl
          LEs Di, Y_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          LEs Di, X_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          LEs Di, Z_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          LEs Di, C_Array
          Mov Ax, [ Es:Di + Bx ]
          Mov Dx, [ Es:Di + Bx + 2 ]
          Push Bx
          Mov Bx, New_High
          ShL Bx, Cl
          XChg Ax, [ Es:Di + Bx ]
          XChg Dx, [ Es:Di + Bx + 2 ]
          Pop Bx
          Mov [ Es:Di + Bx ], Ax
          Mov [ Es:Di + Bx + 2 ], Dx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
          @Skip1:
         { Until New_Low > New_High }
          Mov Ax, New_Low
          Cmp Ax, New_High
          JLE @Repeat0
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { New_Low := My_Low }
          MovSXD RAx, My_Low
         { New_High := My_High }
          MovSXD RSi, My_High
          Mov New_Low, EAx
          Mov New_High, ESi
         { Examine := Y_Array[ ( My_Low + My_High ) div 2 ] }
          Add RSi, RAx
          Mov RBx, Y_Array
          SAR RSi, 1
          Mov EAx, [ RSi * 4 + RBx ]
          Mov Examine, EAx
         { Repeat }
          @Repeat0:
         { While Y_Array[ New_Low ] < Examine do }
          Mov EAx, Examine
          Mov RBx, Y_Array
          MovSXD RSi, New_Low
          @Repeat1:
          Cmp [ RSi * 4 + RBx ], EAx
          JGE @Out1
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Repeat1
          @Out1:
          Mov New_Low, ESi
         { While Examine < Y_Array[ New_High ] do }
          MovSXD RSi, New_High
          @Repeat2:
          Cmp EAx, [ RSi * 4 + RBx ]
          JGE @Out2
         { Dec( New_High ) }
          Dec RSi
          Jmp @Repeat2
          @Out2:
          Mov New_High, ESi
         { If New_Low <= New_High then Begin }
          MovSXD RBx, New_Low
          Cmp RBx, RSi
          JG @Skip1
          Mov RCx, RSi
         { Swap Y_Array[ New_Low ] and Y_Array[ New_High ] }
          Mov RSi, Y_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap X_Array[ New_Low ] and X_Array[ New_High ] }
          Mov RSi, X_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Swap Z_Array[ New_Low ] and Z_Array[ New_High ] }
          Mov RSi, Z_Array
          Mov EAx, [ RSi + RBx * 4 ]
          XChg EAx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EAx
         { Swap C_Array[ New_Low ] and C_Array[ New_High ] }
          Mov RSi, C_Array
          Mov EDx, [ RSi + RBx * 4 ]
          XChg EDx, [ RSi + RCx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Inc( New_Low ) }
          Inc New_Low
         { Dec( New_High ) }
          Dec New_High
         { End }
          @Skip1:
         { Until New_Low > New_High }
          Mov EAx, New_Low
          Cmp EAx, New_High
          JLE @Repeat0
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, X_Array
          LdR R6, Y_Array
          LdR R7, Z_Array
          LdR R8, C_Array
         (* New_Low := My_Low *)
          LdR R3, My_Low
         (* New_High := My_High *)
          LdR R4, My_High
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add R0, R3, R4
          ASR R0, R0, #1
          LdR R2, [ R6, R0, LSL #2 ]
          StR R2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR R0, [ R6, R3, LSL #2 ]
          Cmp R0, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R3, R3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR R0, [ R6, R4, LSL #2 ]
          Cmp R2, R0
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R4, R4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp R3, R4
          BGt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR R1, [ R6, R3, LSL #2 ]
          LdR R0, [ R6, R4, LSL #2 ]
          StR R1, [ R6, R4, LSL #2 ]
          StR R0, [ R6, R3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR R1, [ R5, R3, LSL #2 ]
          LdR R0, [ R5, R4, LSL #2 ]
          StR R1, [ R5, R4, LSL #2 ]
          StR R0, [ R5, R3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR R1, [ R7, R3, LSL #2 ]
          LdR R0, [ R7, R4, LSL #2 ]
          StR R1, [ R7, R4, LSL #2 ]
          StR R0, [ R7, R3, LSL #2 ]
         (* Swap C_Array[ New_Low ] and C_Array[ New_High ] *)
          LdR R1, [ R8, R3, LSL #2 ]
          LdR R0, [ R8, R4, LSL #2 ]
          StR R1, [ R8, R4, LSL #2 ]
          StR R0, [ R8, R3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R3, R3, #1
         (* Dec( New_High ) *)
          Sub R4, R4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp R3, R4
          BLE .LRepeat
          StR R3, New_Low
          StR R4, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* New_Low := My_Low *)
          LdRSW X3, My_Low
         (* New_High := My_High *)
          LdRSW X4, My_High
          LdR X5, X_Array
          LdR X6, Y_Array
          LdR X7, Z_Array
          LdR X8, C_Array
         (* Examine := Y_Array[ ( My_Low + My_High ) div 2 ] *)
          Add X0, X3, X4
          ASR X0, X0, #1
          LdR W2, [ X6, X0, LSL #2 ]
          StR W2, Examine
         (* Repeat *)
          .LRepeat:
         (* While Y_Array[ New_Low ] < Examine do *)
          .LWhile1:
          LdR W0, [ X6, X3, LSL #2 ]
          Cmp W0, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X3, X3, #1
          B .LWhile1
          .LOut1:
         (* While Examine < Y_Array[ New_High ] do *)
          .LWhile2:
          LdR W0, [ X6, X4, LSL #2 ]
          Cmp W2, W0
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub X4, X4, #1
          B .LWhile2
          .LOut2:
         (* If New_Low <= New_High then Begin *)
          Cmp X3, X4
          B.Gt .LSkip1
         (* Swap Y_Array[ New_Low ] and Y_Array[ New_High ] *)
          LdR W1, [ X6, X3, LSL #2 ]
          LdR W0, [ X6, X4, LSL #2 ]
          StR W1, [ X6, X4, LSL #2 ]
          StR W0, [ X6, X3, LSL #2 ]
         (* Swap X_Array[ New_Low ] and X_Array[ New_High ] *)
          LdR W1, [ X5, X3, LSL #2 ]
          LdR W0, [ X5, X4, LSL #2 ]
          StR W1, [ X5, X4, LSL #2 ]
          StR W0, [ X5, X3, LSL #2 ]
         (* Swap Z_Array[ New_Low ] and Z_Array[ New_High ] *)
          LdR W1, [ X7, X3, LSL #2 ]
          LdR W0, [ X7, X4, LSL #2 ]
          StR W1, [ X7, X4, LSL #2 ]
          StR W0, [ X7, X3, LSL #2 ]
         (* Swap C_Array[ New_Low ] and C_Array[ New_High ] *)
          LdR W1, [ X8, X3, LSL #2 ]
          LdR W0, [ X8, X4, LSL #2 ]
          StR W1, [ X8, X4, LSL #2 ]
          StR W0, [ X8, X3, LSL #2 ]
         (* Inc( New_Low ) *)
          Add X3, X3, #1
         (* Dec( New_High ) *)
          Sub X4, X4, #1
         (* End *)
          .LSkip1:
         (* Until New_Low > New_High *)
          Cmp X3, X4
          B.LE .LRepeat
          StR W3, New_Low
          StR W4, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Y_Array[ ( My_Low + My_High ) div 2 ];
        Repeat
          While Y_Array[ New_Low ] < Examine do
            Inc( New_Low );
          While Examine < Y_Array[ New_High ] do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Y_Array[ New_Low ];
                Y_Array[ New_Low ] := Y_Array[ New_High ];
                Y_Array[ New_High ] := Temporary;
                Temporary := X_Array[ New_Low ];
                X_Array[ New_Low ] := X_Array[ New_High ];
                X_Array[ New_High ] := Temporary;
                Temporary2 := Z_Array[ New_Low ];
                Z_Array[ New_Low ] := Z_Array[ New_High ];
                Z_Array[ New_High ] := Temporary2;
                Temporary := C_Array[ New_Low ];
                C_Array[ New_Low ] := C_Array[ New_High ];
                C_Array[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            Quick_Sort7_F( X_Array, Y_Array, Z_Array, C_Array, My_Low, New_High );
        If New_Low < My_High
          then
            Quick_Sort7_F( X_Array, Y_Array, Z_Array, C_Array, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Sort7_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 1.

    As previously defined.

***************************************)

    Procedure Sort_Elements1( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements1 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort1( X_Array, Y_Array, Z_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov RCx, Z_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R8d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R9d, [ RCx + RAx * 4 ]
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
          XChg R8d, [ RDi + RBx * 4 ]
          XChg R9d, [ RCx + RBx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
          Mov [ RDi + RAx * 4 ], R8d
          Mov [ RCx + RAx * 4 ], R9d
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR X2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add X2, X2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements1 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 2.

    As previously defined.

***************************************)

    Procedure Sort_Elements2( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                              Var S_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements2 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort2( X_Array, Y_Array, Z_Array, S_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov RCx, Z_Array
          Mov R8, S_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R9d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R10d, [ RCx + RAx * 4 ]
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov R11b, [ R8 + RAx ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R9d, [ RDi + RBx * 4 ]
          XChg R10d, [ RCx + RBx * 4 ]
          XChg R11b, [ R8 + RBx ]
          Mov [ RDi + RAx * 4 ], R9d
          Mov [ RCx + RAx * 4 ], R10d
          Mov [ R8 + RAx ], R11b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R8, S_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, S_Array
          .LRepeat:
         (* Finished := True *)
          Mov X0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB W3, [ X8, X1 ]
          LdRB W4, [ X8, X2 ]
          StRB W3, [ X8, X2 ]
          StRB W4, [ X8, X1 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add X2, X2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements2 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 3.

    As previously defined.

***************************************)

    Procedure Sort_Elements3( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type; Var R_Array,
                              B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements3 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort3( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov R8, X_Array
          Mov R9, Z_Array
          Mov R10, R_Array
          Mov RDi, B_Array
          Mov RCx, G_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R11d, [ R8 + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R12d, [ R9 + RAx * 4 ]
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov R13b, [ R10 + RAx ]
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov R14b, [ RDi + RAx ]
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov R15b, [ RCx + RAx ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R11d, [ R8 + RBx * 4 ]
          XChg R12d, [ R9 + RBx * 4 ]
          XChg R13b, [ R10 + RBx ]
          XChg R14b, [ RDi + RBx ]
          XChg R15b, [ RCx + RBx ]
          Mov [ R8 + RAx * 4 ], R11d
          Mov [ R9 + RAx * 4 ], R12d
          Mov [ R10 + RAx ], R13b
          Mov [ RDi + RAx ], R14b
          Mov [ RCx + RAx ], R15b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          LdR R8, R_Array
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          LdR R9, B_Array
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB R3, [ R9, R1 ]
          LdRB R4, [ R9, R2 ]
          LdR R8, G_Array
          StRB R3, [ R9, R2 ]
          StRB R4, [ R9, R1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, R_Array
          LdR X9, B_Array
          LdR X10, G_Array
          .LRepeat:
         (* Finished := True *)
          Mov X0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB W3, [ X8, X1 ]
          LdRB W4, [ X8, X2 ]
          StRB W3, [ X8, X2 ]
          StRB W4, [ X8, X1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB W3, [ X9, X1 ]
          LdRB W4, [ X9, X2 ]
          StRB W3, [ X9, X2 ]
          StRB W4, [ X9, X1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB W3, [ X10, X1 ]
          LdRB W4, [ X10, X2 ]
          StRB W3, [ X10, X2 ]
          StRB W4, [ X10, X1 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements3 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 4.

    As previously defined

***************************************)

    Procedure Sort_Elements4( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements4 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort4( X_Array, Y_Array, Z_Array, I_Array, J_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, I_Array
          Mov RCx, J_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R10d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R11d, [ R8 + RAx * 4 ]
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov R12d, [ R9 + RAx * 4 ]
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov R13d, [ RCx + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R10d, [ RDi + RBx * 4 ]
          XChg R11d, [ R8 + RBx * 4 ]
          XChg R12d, [ R9 + RBx * 4 ]
          XChg R13d, [ RCx + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R10d
          Mov [ R8 + RAx * 4 ], R11d
          Mov [ R9 + RAx * 4 ], R12d
          Mov [ RCx + RAx * 4 ], R13d
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR R3, [ R9, R1, LSL #2 ]
          LdR R4, [ R9, R2, LSL #2 ]
          StR R3, [ R9, R2, LSL #2 ]
          StR R4, [ R9, R1, LSL #2 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          .LRepeat:
         (* Finished := True *)
          Mov X0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR W3, [ X9, X1, LSL #2 ]
          LdR W4, [ X9, X2, LSL #2 ]
          StR W3, [ X9, X2, LSL #2 ]
          StR W4, [ X9, X1, LSL #2 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements4 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 5.

    As previously defined.

***************************************)

    Procedure Sort_Elements5( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type;
                              Var S_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements5 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort5( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, I_Array
          Mov R10, J_Array
          Mov RCx, S_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R11d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R12d, [ R8 + RAx * 4 ]
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov R13d, [ R9 + RAx * 4 ]
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov R14d, [ R10 + RAx * 4 ]
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov R15b, [ RCx + RAx ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R11d, [ RDi + RBx * 4 ]
          XChg R12d, [ R8 + RBx * 4 ]
          XChg R13d, [ R9 + RBx * 4 ]
          XChg R14d, [ R10 + RBx * 4 ]
          XChg R15b, [ RCx + RBx ]
          Mov [ RDi + RAx * 4 ], R11d
          Mov [ R8 + RAx * 4 ], R12d
          Mov [ R9 + RAx * 4 ], R13d
          Mov [ R10 + RAx * 4 ], R14d
          Mov [ RCx + RAx ], R15b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R9, J_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          LdR R8, I_Array
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR R3, [ R9, R1, LSL #2 ]
          LdR R4, [ R9, R2, LSL #2 ]
          LdR R8, S_Array
          StR R3, [ R9, R2, LSL #2 ]
          StR R4, [ R9, R1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, S_Array
          .LRepeat:
         (* Finished := True *)
          Mov X0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR W3, [ X9, X1, LSL #2 ]
          LdR W4, [ X9, X2, LSL #2 ]
          StR W3, [ X9, X2, LSL #2 ]
          StR W4, [ X9, X1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB W3, [ X10, X1 ]
          LdRB W4, [ X10, X2 ]
          StRB W3, [ X10, X2 ]
          StRB W4, [ X10, X1 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements5 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 6.

    As previously defined.

***************************************)

    Procedure Sort_Elements6( Var X_Array, Y_Array, Z_Array, I_Array, J_Array: Pass_Integer_Type;
                              Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements6 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort6( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, I_Array
          Mov R10, J_Array
          Mov R11, R_Array
          Mov R12, B_Array
          Mov RCx, G_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R13d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R14d, [ R8 + RAx * 4 ]
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov R15d, [ R9 + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R13d, [ RDi + RBx * 4 ]
          XChg R14d, [ R8 + RBx * 4 ]
          XChg R15d, [ R9 + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R13d
          Mov [ R8 + RAx * 4 ], R14d
          Mov [ R9 + RAx * 4 ], R15d
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDx, [ R10 + RAx * 4 ]
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov R13b, [ R11 + RAx ]
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov R14b, [ R12 + RAx ]
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov R15b, [ RCx + EAx ]
          XChg EDx, [ R10 + RBx * 4 ]
          XChg R13b, [ R11 + RBx ]
          XChg R14b, [ R12 + RBx ]
          XChg R15b, [ RCx + EBx ]
          Mov [ R10 + RAx * 4 ], EDx
          Mov [ R11 + RAx ], R13b
          Mov [ R12 + RAx ], R14b
          Mov [ RCx + EAx ], R15b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          LdR R8, I_Array
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          LdR R9, J_Array
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR R3, [ R9, R1, LSL #2 ]
          LdR R4, [ R9, R2, LSL #2 ]
          LdR R8, R_Array
          StR R3, [ R9, R2, LSL #2 ]
          StR R4, [ R9, R1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          LdR R9, B_Array
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB R3, [ R9, R1 ]
          LdRB R4, [ R9, R2 ]
          LdR R8, G_Array
          StRB R3, [ R9, R2 ]
          StRB R4, [ R9, R1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, R_Array
          LdR X11, B_Array
          LdR X12, G_Array
          .LRepeat:
         (* Finished := True *)
          Mov X0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR W3, [ X9, X1, LSL #2 ]
          LdR W4, [ X9, X2, LSL #2 ]
          StR W3, [ X9, X2, LSL #2 ]
          StR W4, [ X9, X1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB W3, [ X10, X1 ]
          LdRB W4, [ X10, X2 ]
          StRB W3, [ X10, X2 ]
          StRB W4, [ X10, X1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB W3, [ X11, X1 ]
          LdRB W4, [ X11, X2 ]
          StRB W3, [ X11, X2 ]
          StRB W4, [ X11, X1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB W3, [ X12, X1 ]
          LdRB W4, [ X12, X2 ]
          StRB W3, [ X12, X2 ]
          StRB W4, [ X12, X1 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'X12' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements6 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 7.

    As previously defined

***************************************)

    Procedure Sort_Elements7( Var X_Array, Y_Array, Z_Array, C_Array: Pass_Integer_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements7 starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort7( X_Array, Y_Array, Z_Array, C_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov RCx, C_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R9d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R10d, [ R8 + RAx * 4 ]
         { Exchange C_Array[ A_Index ] and C_Array[ B_Index ] }
          Mov R11d, [ RCx + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R9d, [ RDi + RBx * 4 ]
          XChg R10d, [ R8 + RBx * 4 ]
          XChg R11d, [ RCx + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R9d
          Mov [ R8 + RAx * 4 ], R10d
          Mov [ RCx + RAx * 4 ], R11d
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange C_Array[ A_Index ] and C_Array[ B_Index ] }
          Mov EDi, C_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange C_Array[ A_Index ] and C_Array[ B_Index ] }
          Mov EDi, C_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'PnlSort-O ' );
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R8, C_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange C_Array[ A_Index ] and C_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
{Untested beta code}
Write( 'PnlSort-P ' );
        Asm
         (* Amount := 1 *)
          Mov X2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, C_Array
          .LRepeat:
         (* Finished := True *)
          Mov X0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB X1, Points
          Sub X1, X1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp X1, X2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub X2, X1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange C_Array[ A_Index ] and C_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Finished := False *)
          Mov X0, False
          .LOver:
         (* End *)
          Sub X1, X1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp X0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := C_Array[ B_Index ];
                    C_Array[ B_Index ] := C_Array[ A_Index ];
                    C_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary;
                    Temporary := C_Array[ B_Index ];
                    C_Array[ B_Index ] := C_Array[ A_Index ];
                    C_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements7 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 1 - Float.

    As previously defined.

***************************************)

    Procedure Sort_Elements1_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements1_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort1_F( X_Array, Y_Array, Z_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov RCx, Z_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R8d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R9d, [ RCx + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R8d, [ RDi + RBx * 4 ]
          XChg R9d, [ RCx + RBx * 4 ]
          Mov [ RDi + EAx * 4 ], R8d
          Mov [ RCx + RAx * 4 ], R9d
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements1_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 2 - Float.

    As previously defined.

***************************************)

    Procedure Sort_Elements2_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var S_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements2_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort2_F( X_Array, Y_Array, Z_Array, S_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov RCx, S_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R9d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R10d, [ R8 + RAx * 4 ]
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov R11b, [ RCx + RAx ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R9d, [ RDi + RBx * 4 ]
          XChg R10d, [ R8 + RBx * 4 ]
          XChg R11b, [ RCx + RBx ]
          Mov [ RDi + RAx * 4 ], R9d
          Mov [ R8 + RAx * 4 ], R10d
          Mov [ RCx + RAx ], R11b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R8, S_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, S_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB W3, [ X8, X1 ]
          LdRB W4, [ X8, X2 ]
          StRB W3, [ X8, X2 ]
          StRB W4, [ X8, X1 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements2_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 3 - Float.

    As previously defined.

***************************************)

    Procedure Sort_Elements3_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements3_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, R_Array
          Mov R10, B_Array
          Mov RCx, G_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R11d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R12d, [ R8 + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R11d, [ RDi + RBx * 4 ]
          XChg R12d, [ R8 + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R11d
          Mov [ R8 + RAx * 4 ], R12d
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov Dl, [ R9 + RAx ]
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov R11b, [ R10 + RAx ]
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov R12b, [ RCx + RAx ]
          XChg Dl, [ R9 + RBx ]
          XChg R11b, [ R10 + RBx ]
          XChg R12b, [ RCx + RBx ]
          Mov [ R9 + RAx ], Dl
          Mov [ R10 + RAx ], R11b
          Mov [ RCx + RAx ], R12b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R9, B_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          LdR R8, R_Array
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB R3, [ R9, R1 ]
          LdRB R4, [ R9, R2 ]
          LdR R8, G_Array
          StRB R3, [ R9, R2 ]
          StRB R4, [ R9, R1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, R_Array
          LdR X9, B_Array
          LdR X10, G_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB W3, [ X8, X1 ]
          LdRB W4, [ X8, X2 ]
          StRB W3, [ X8, X2 ]
          StRB W4, [ X8, X1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB W3, [ X9, X1 ]
          LdRB W4, [ X9, X2 ]
          StRB W3, [ X9, X2 ]
          StRB W4, [ X9, X1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB W3, [ X10, X1 ]
          LdRB W4, [ X10, X2 ]
          StRB W3, [ X10, X2 ]
          StRB W4, [ X10, X1 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements3_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort Elements 4 - Float.

    As previously defined

***************************************)

    Procedure Sort_Elements4_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var I_Array, J_Array: Pass_Integer_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements4_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, I_Array
          Mov RCx, J_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R10d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R11d, [ R8 + RAx * 4 ]
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov R12d, [ R9 + RAx * 4 ]
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov R13d, [ RCx + RAx * 4 ]
          XChg R10d, [ RDi + RBx * 4 ]
          XChg R11d, [ R8 + RBx * 4 ]
          XChg R12d, [ R9 + RBx * 4 ]
          XChg R13d, [ RCx + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R10d
          Mov [ R8 + RAx * 4 ], R11d
          Mov [ R9 + RAx * 4 ], R12d
          Mov [ RCx + RAx * 4 ], R13d
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R8, I_Array
          LdR R9, J_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR R3, [ R9, R1, LSL #2 ]
          LdR R4, [ R9, R2, LSL #2 ]
          StR R3, [ R9, R2, LSL #2 ]
          StR R4, [ R9, R1, LSL #2 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR W3, [ X9, X1, LSL #2 ]
          LdR W4, [ X9, X2, LSL #2 ]
          StR W3, [ X9, X2, LSL #2 ]
          StR W4, [ X9, X1, LSL #2 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements4_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 5 - Float.

    As previously defined.

***************************************)

    Procedure Sort_Elements5_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var I_Array, J_Array: Pass_Integer_Type; Var S_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements5_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, I_Array
          Mov R10, J_Array
          Mov RCx, S_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R11d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R12d, [ R8 + RAx * 4 ]
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov R13d, [ R9 + RAx * 4 ]
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov R14d, [ R10 + RAx * 4 ]
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov R15b, [ RCx + RAx ]
          Mov [ RSi + RBx * 4 ], EDx
          XChg R11d, [ RDi + RBx * 4 ]
          XChg R12d, [ R8 + RBx * 4 ]
          XChg R13d, [ R9 + RBx * 4 ]
          XChg R14d, [ R10 + RBx * 4 ]
          XChg R15b, [ RCx + RBx ]
          Mov [ RDi + RAx * 4 ], R11d
          Mov [ R8 + RAx * 4 ], R12d
          Mov [ R9 + RAx * 4 ], R13d
          Mov [ R10 + RAx * 4 ], R14d
          Mov [ RCx + RAx ], R15b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange S_Array[ A_Index ] and S_Array[ B_Index ] }
          Mov EDi, S_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R9, J_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          LdR R8, I_Array
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR R3, [ R9, R1, LSL #2 ]
          LdR R4, [ R9, R2, LSL #2 ]
          LdR R8, S_Array
          StR R3, [ R9, R2, LSL #2 ]
          StR R4, [ R9, R1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, S_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR W3, [ X9, X1, LSL #2 ]
          LdR W4, [ X9, X2, LSL #2 ]
          StR W3, [ X9, X2, LSL #2 ]
          StR W4, [ X9, X1, LSL #2 ]
         (* Exchange S_Array[ A_Index ] and S_Array[ B_Index ] *)
          LdRB W3, [ X10, X1 ]
          LdRB W4, [ X10, X2 ]
          StRB W3, [ X10, X2 ]
          StRB W4, [ X10, X1 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := S_Array[ B_Index ];
                    S_Array[ B_Index ] := S_Array[ A_Index ];
                    S_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements5_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 6 - Float.

    As previously defined.

***************************************)

    Procedure Sort_Elements6_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var I_Array, J_Array: Pass_Integer_Type; Var R_Array, B_Array,
                                G_Array: Pass_Byte_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements6_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov R9, I_Array
          Mov R10, J_Array
          Mov R11, R_Array
          Mov R12, B_Array
          Mov RCx, G_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R13d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R14d, [ R8 + RAx * 4 ]
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov R15d, [ R9 + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDx, [ R10 + RAx * 4 ]
          XChg R13d, [ RDi + RBx * 4 ]
          XChg R14d, [ R8 + RBx * 4 ]
          XChg R15d, [ R9 + RBx * 4 ]
          XChg EDx, [ R10 + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R13d
          Mov [ R8 + RAx * 4 ], R14d
          Mov [ R9 + RAx * 4 ], R15d
          Mov [ R10 + RAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov R13b, [ R11 + RAx ]
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov R14b, [ R12 + RAx ]
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov R15b, [ RCx + RAx ]
          XChg R13b, [ R11 + RBx ]
          XChg R14b, [ R12 + RBx ]
          XChg R15b, [ RCx + RBx ]
          Mov [ R11 + RAx ], R13b
          Mov [ R12 + RAx ], R14b
          Mov [ RCx + RAx ], R15b
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange I_Array[ A_Index ] and I_Array[ B_Index ] }
          Mov EDi, I_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange J_Array[ A_Index ] and J_Array[ B_Index ] }
          Mov EDi, J_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange R_Array[ A_Index ] and R_Array[ B_Index ] }
          Mov EDi, R_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange B_Array[ A_Index ] and B_Array[ B_Index ] }
          Mov EDi, B_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Exchange G_Array[ A_Index ] and G_Array[ B_Index ] }
          Mov EDi, G_Array
          Mov Dl, [ EDi + EAx ]
          XChg Dl, [ EDi + EBx ]
          Mov [ EDi + EAx ], Dl
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          LdR R8, I_Array
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          LdR R9, J_Array
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR R3, [ R9, R1, LSL #2 ]
          LdR R4, [ R9, R2, LSL #2 ]
          LdR R8, R_Array
          StR R3, [ R9, R2, LSL #2 ]
          StR R4, [ R9, R1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          LdR R9, B_Array
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB R3, [ R9, R1 ]
          LdRB R4, [ R9, R2 ]
          LdR R8, G_Array
          StRB R3, [ R9, R2 ]
          StRB R4, [ R9, R1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB R3, [ R8, R1 ]
          LdRB R4, [ R8, R2 ]
          StRB R3, [ R8, R2 ]
          StRB R4, [ R8, R1 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, I_Array
          LdR X9, J_Array
          LdR X10, R_Array
          LdR X11, B_Array
          LdR X12, G_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange I_Array[ A_Index ] and I_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Exchange J_Array[ A_Index ] and J_Array[ B_Index ] *)
          LdR W3, [ X9, X1, LSL #2 ]
          LdR W4, [ X9, X2, LSL #2 ]
          StR W3, [ X9, X2, LSL #2 ]
          StR W4, [ X9, X1, LSL #2 ]
         (* Exchange R_Array[ A_Index ] and R_Array[ B_Index ] *)
          LdRB W3, [ X10, X1 ]
          LdRB W4, [ X10, X2 ]
          StRB W3, [ X10, X2 ]
          StRB W4, [ X10, X1 ]
         (* Exchange B_Array[ A_Index ] and B_Array[ B_Index ] *)
          LdRB W3, [ X11, X1 ]
          LdRB W4, [ X11, X2 ]
          StRB W3, [ X11, X2 ]
          StRB W4, [ X11, X1 ]
         (* Exchange G_Array[ A_Index ] and G_Array[ B_Index ] *)
          LdRB W3, [ X12, X1 ]
          LdRB W4, [ X12, X2 ]
          StRB W3, [ X12, X2 ]
          StRB W4, [ X12, X1 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'X12' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := I_Array[ B_Index ];
                    I_Array[ B_Index ] := I_Array[ A_Index ];
                    I_Array[ A_Index ] := Temporary;
                    Temporary := J_Array[ B_Index ];
                    J_Array[ B_Index ] := J_Array[ A_Index ];
                    J_Array[ A_Index ] := Temporary;
                    Temporary := R_Array[ B_Index ];
                    R_Array[ B_Index ] := R_Array[ A_Index ];
                    R_Array[ A_Index ] := Temporary;
                    Temporary := B_Array[ B_Index ];
                    B_Array[ B_Index ] := B_Array[ A_Index ];
                    B_Array[ A_Index ] := Temporary;
                    Temporary := G_Array[ B_Index ];
                    G_Array[ B_Index ] := G_Array[ A_Index ];
                    G_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements6_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort elements 7 - Float.

    As previously defined

***************************************)

    Procedure Sort_Elements7_F( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                Var C_Array: Pass_Integer_Type; Points: ShortInt );
     {$IfNDef Quick}
      Var
        Temporary2: Single;
        Temporary: LongInt;
        Amount,
        A_Index,
        B_Index: Word_Type;
        Finished: Boolean;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements7_F starting' );
       {$EndIf}
       {$IfDef Quick}
        Quick_Sort7_F( X_Array, Y_Array, Z_Array, C_Array, 0, Pred( Points ) );
       {$Else}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov RSi, Y_Array
          Mov RDi, X_Array
          Mov R8, Z_Array
          Mov RCx, C_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          MovSXD RAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA RBx, [ RAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ RSi + RBx * 4 ]
          Cmp [ RSi + RAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ RSi + RAx * 4 ]
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov R9d, [ RDi + RAx * 4 ]
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov R10d, [ R8 + RAx * 4 ]
          Mov [ RSi + RBx * 4 ], EDx
         { Exchange C_Array[ A_Index ] and C_Array[ B_Index ] }
          Mov R11d, [ RCx + RAx * 4 ]
          XChg R9d, [ RDi + RBx * 4 ]
          XChg R10d, [ R8 + RBx * 4 ]
          XChg R11d, [ RCx + RBx * 4 ]
          Mov [ RDi + RAx * 4 ], R9d
          Mov [ R8 + RAx * 4 ], R10d
          Mov [ RCx + RAx * 4 ], R11d
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          !Repeat:
         { Finished := True }
          Mov Finished, 1
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, byte ptr Points
          Dec EAx
          Mov A_Index, EAx
          !For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE !Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE !Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange C_Array[ A_Index ] and C_Array[ B_Index ] }
          Mov EDi, C_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, 0
          !Over:
         { End }
          Dec dword ptr A_Index
          Jmp !For1
          !Out:
         { Inc( Amount ) }
          Inc dword ptr Amount
         { Until Finished }
          Cmp Finished, 1
          JNE !Repeat
        End;
       {$Else}
        Asm
          PushAD
         { Amount := 1 }
          Mov Amount, 1
         { Repeat }
          Mov ESi, Y_Array
          @Repeat:
         { Finished := True }
          Mov Finished, True
         { For A_Index := Pred( Points ) downto Amount do }
          MovSX EAx, Points
          Dec EAx
          Mov A_Index, EAx
          @For1:
          Mov EAx, A_Index
          Cmp EAx, Amount
          JNGE @Out
         { B_Index := Pred( A_Index ) }
          LEA EBx, [ EAx - 1 ]
         { If Y_Array[ A_Index ] < Y_Array[ B_Index ] then }
          Mov EDx, [ ESi + EBx * 4 ]
          Cmp [ ESi + EAx * 4 ], EDx
          JGE @Over
         { Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] }
          XChg EDx, [ ESi + EAx * 4 ]
          Mov [ ESi + EBx * 4 ], EDx
         { Exchange X_Array[ A_Index ] and X_Array[ B_Index ] }
          Mov EDi, X_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] }
          Mov EDi, Z_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Exchange C_Array[ A_Index ] and C_Array[ B_Index ] }
          Mov EDi, C_Array
          Mov EDx, [ EDi + EAx * 4 ]
          XChg EDx, [ EDi + EBx * 4 ]
          Mov [ EDi + EAx * 4 ], EDx
         { Finished := False }
          Mov Finished, False
          @Over:
         { End }
          Dec A_Index
          Jmp @For1
          @Out:
         { Inc( Amount ) }
          Inc Amount
         { Until Finished }
          Cmp Finished, True
          JNE @Repeat
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Amount := 1 *)
          Mov R2, #1
          StR R2, Amount
         (* Repeat *)
          LdR R5, Y_Array
          LdR R6, X_Array
          LdR R7, Z_Array
          LdR R8, C_Array
          .LRepeat:
         (* Finished := True *)
          Mov R0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB R1, Points
          Sub R1, R1, #1
          StR R1, A_Index
          .LFor1:
          LdR R2, Amount
          Cmp R1, R2
          BLt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub R2, R1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR R3, [ R5, R1, LSL #2 ]
          LdR R4, [ R5, R2, LSL #2 ]
          Cmp R3, R4
          BGE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR R3, [ R5, R2, LSL #2 ]
          StR R4, [ R5, R1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR R3, [ R6, R1, LSL #2 ]
          LdR R4, [ R6, R2, LSL #2 ]
          StR R3, [ R6, R2, LSL #2 ]
          StR R4, [ R6, R1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR R3, [ R7, R1, LSL #2 ]
          LdR R4, [ R7, R2, LSL #2 ]
          StR R3, [ R7, R2, LSL #2 ]
          StR R4, [ R7, R1, LSL #2 ]
         (* Exchange C_Array[ A_Index ] and C_Array[ B_Index ] *)
          LdR R3, [ R8, R1, LSL #2 ]
          LdR R4, [ R8, R2, LSL #2 ]
          StR R3, [ R8, R2, LSL #2 ]
          StR R4, [ R8, R1, LSL #2 ]
         (* Finished := False *)
          Mov R0, False
          .LOver:
         (* End *)
          Sub R1, R1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR R2, Amount
          Add R2, R2, #1
          StR R2, Amount
         (* Until Finished *)
          Cmp R0, True
          BNE .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Amount := 1 *)
          Mov W2, #1
          StR W2, Amount
         (* Repeat *)
          LdR X5, Y_Array
          LdR X6, X_Array
          LdR X7, Z_Array
          LdR X8, C_Array
          .LRepeat:
         (* Finished := True *)
          Mov W0, True
         (* For A_Index := Pred( Points ) downto Amount do *)
          LdRSB W1, Points
          Sub W1, W1, #1
          StR W1, A_Index
          .LFor1:
          LdR W2, Amount
          Cmp W1, W2
          B.Lt .LOut
         (* B_Index := Pred( A_Index ) *)
          Sub W2, W1, #1
         (* If Y_Array[ A_Index ] < Y_Array[ B_Index ] then *)
          LdR W3, [ X5, X1, LSL #2 ]
          LdR W4, [ X5, X2, LSL #2 ]
          Cmp W3, W4
          B.GE .LOver
         (* Exchange Y_Array[ A_Index ] and Y_Array[ B_Index ] *)
          StR W3, [ X5, X2, LSL #2 ]
          StR W4, [ X5, X1, LSL #2 ]
         (* Exchange X_Array[ A_Index ] and X_Array[ B_Index ] *)
          LdR W3, [ X6, X1, LSL #2 ]
          LdR W4, [ X6, X2, LSL #2 ]
          StR W3, [ X6, X2, LSL #2 ]
          StR W4, [ X6, X1, LSL #2 ]
         (* Exchange Z_Array[ A_Index ] and Z_Array[ B_Index ] *)
          LdR W3, [ X7, X1, LSL #2 ]
          LdR W4, [ X7, X2, LSL #2 ]
          StR W3, [ X7, X2, LSL #2 ]
          StR W4, [ X7, X1, LSL #2 ]
         (* Exchange C_Array[ A_Index ] and C_Array[ B_Index ] *)
          LdR W3, [ X8, X1, LSL #2 ]
          LdR W4, [ X8, X2, LSL #2 ]
          StR W3, [ X8, X2, LSL #2 ]
          StR W4, [ X8, X1, LSL #2 ]
         (* Finished := False *)
          Mov W0, False
          .LOver:
         (* End *)
          Sub W1, W1, #1
          B .LFor1
          .LOut:
         (* Inc( Amount ) *)
          LdR W2, Amount
          Add W2, W2, #1
          StR W2, Amount
         (* Until Finished *)
          Cmp W0, True
          B.NE .LRepeat
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := C_Array[ B_Index ];
                    C_Array[ B_Index ] := C_Array[ A_Index ];
                    C_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        Amount := 1;
        Repeat
          Finished := True;
          For A_Index := Pred( Points ) downto Amount do
            Begin
              B_Index := Pred( A_Index );
              If Y_Array[ A_Index ] < Y_Array[ B_Index ]
                then
                  Begin
                    Temporary := X_Array[ B_Index ];
                    X_Array[ B_Index ] := X_Array[ A_Index ];
                    X_Array[ A_Index ] := Temporary;
                    Temporary := Y_Array[ B_Index ];
                    Y_Array[ B_Index ] := Y_Array[ A_Index ];
                    Y_Array[ A_Index ] := Temporary;
                    Temporary2 := Z_Array[ B_Index ];
                    Z_Array[ B_Index ] := Z_Array[ A_Index ];
                    Z_Array[ A_Index ] := Temporary2;
                    Temporary := C_Array[ B_Index ];
                    C_Array[ B_Index ] := C_Array[ A_Index ];
                    C_Array[ A_Index ] := Temporary;
                    Finished := False;
                  End;
            End;
          Inc( Amount );
        Until Finished;
       {$EndIf} {Optimize}
       {$EndIf} {Quick}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sort_Elements7_F finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PnlSort.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PnlSort initialized' );
   {$EndIf}
  End.


