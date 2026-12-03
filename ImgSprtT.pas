(*****************************************************************************

  Image Support TrueColor
    Unit version 1.26

  This unit defines extra support routines for the image unit.

  Features:
    Some routines are optimized in assembler for optimal performance.

  Versions
    1.00 - derived from ImgSprt.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to use Trace unit.
    1.20 - Updated code for Delphi and Windows64.
    1.21 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.22 - Updated code for tracing.
    1.23 - Updated code for consolidation.
    1.24 - Minor tweaks for speed.
    1.25 - Added Arm 32-bit assembler code.
    1.26 - Added Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2019-2024, 2015-2017, 2003-1999, 1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linxu Arm(32/64), Intel(32/64)
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
  more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit ImgSprtT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgCoreT,
      MiscBase,
      Semaphor;

    Var
     { This procedure is defined to restore the video mode }
      Internal_Restore_Mode: Function: LongInt;

(***************************************

  Function:  Invalid image?

    This function determines if the
    supplied image is valid or not.  It
    returns true if it's invalid.

***************************************)

    Function Invalid_Image( Image: Pointer ): Boolean;

(***************************************

  Function:  Valid Image?

    This function determines if the
    supplied image is valid or not.  It
    returns true if it's valid.

***************************************)

    Function Valid_Image( Image: Pointer ): Boolean;

(***************************************

  Function:  Invalid 3-dimensional image?

    This function determines if the
    supplied 3-dimensional image is
    valid or not.  It returns true if
    it's invalid.

***************************************)

    Function Invalid_3d_Image( Image: Pointer ): Boolean;

(***************************************

  Function:  Valid 3-dimensional image?

    This function determines if the
    supplied 3-dimensional image is
    valid or not.  It returns true if
    it's valid.

***************************************)

    Function Valid_3D_Image( Image: Pointer ): Boolean;

(***************************************

  Procedure:  Substitute.

    This function substitutes the given
    color with the new color in the
    given Image array.

***************************************)

    Procedure Substitute( Var Image_Area: DImage_Type; Amount: Word_Type; Old_Color, New_Color: Image_Element );

{----------------------------------------------------------------------------}

  Implementation

   { Uses alternative assembler code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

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
      ImgBaseT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    Const
     { Defines the size of the image element }
      Image_Element_Size = SizeOf( Image_Element );

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Invalid image?

    As previously defined.

***************************************)

    Function Invalid_Image( Image: Pointer ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Invalid_Image starting' );
       {$EndIf}
       { Evaluate the image }
        Okay := ( Image = Nil ) or ( Image_Type( Image^ ).Identity <> Image_Identifier ) or
                ( Image_Type( Image^ ).Image_Area = Nil );
       { Set the return value }
        Invalid_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Invalid_Image finished, Result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Valid image?

    As previously defined.

***************************************)

    Function Valid_Image( Image: Pointer ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Valid_Image starting' );
       {$EndIf}
       { Evaluate the image }
        Okay := ( Image <> Nil ) and ( Image_Type( Image^ ).Identity = Image_Identifier ) and
                ( Image_Type( Image^ ).Image_Area <> Nil );
       { Set the return value }
        Valid_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Valid_Image finished, Result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Invalid 3-Dimensional image?

    As previously defined.

***************************************)

    Function Invalid_3D_Image( Image: Pointer ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Invalid_3D_Image starting' );
       {$EndIf}
       { Evaluate the image }
        Okay := ( Image = Nil ) or ( Image_Type( Image^ ).Identity <> Image_Identifier ) or
                ( Image_Type( Image^ ).Zbuffer = Nil ) or ( Image_Type( Image^ ).Image_Area = Nil );
       { Set the return value }
        Invalid_3D_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Invalid_3D_Image finished, Result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Valid 3-Dimensional image?

    As previously defined.

***************************************)

    Function Valid_3D_Image( Image: Pointer ): Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Valid_3D_Image starting' );
       {$EndIf}
       { Evaluate the image }
        Okay := ( Image <> Nil ) and ( Image_Type( Image^ ).Identity = Image_Identifier ) and
                ( Image_Type( Image^ ).ZBuffer <> Nil ) and ( Image_Type( Image^ ).Image_Area <> Nil );
       { Set the return value }
        Valid_3D_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Valid_3D_Image finished, Result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Substitute.

    As previously defined.

***************************************)

    Procedure Substitute( Var Image_Area: DImage_Type; Amount: Word_Type; Old_Color, New_Color: Image_Element );
     {$IFNDEF Optimize}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute starting' );
       {$EndIf}
        For Indexer := 1 to Amount do
          If ( Image_Area[ Indexer ].Red = Old_Color.Red ) and ( Image_Area[ Indexer ].Blue = Old_Color.Blue ) and ( Image_Area[ Indexer ].Green = Old_Color.Green )
            then
              Image_Area[ Indexer ] := New_Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Amount
        Mov ESi, New_Color
        JECxZ !Exit
        Mov EAx, [ ESi ]
        Mov ESi, Old_Color
        Mov EDi, Image_Area
        Mov EBx, [ ESi ]
        ClD
        !My_Repeat:
        Cmp EBx, [ EDi ]
        JNE !Skip
        StoSD
        Loop !My_Repeat
        Jmp !Exit
        !Skip:
        Add EDi, 4
        Loop !My_Repeat
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push EDi
          Mov ECx, Amount
          JECxZ @Exit
          Mov EAx, New_Color
          Mov EBx, Old_Color
          Mov EDi, Image_Area
          ClD
          @My_Repeat:
          Cmp EBx, [ EDi ]
          JNE @Skip
          StoSD
          Loop @My_Repeat
          Jmp @Exit
          @Skip:
          Add EDi, 4
          Loop @My_Repeat
          @Exit:
          Pop EDi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Amount
          Mov EAx, New_Color
          Mov EBx, Old_Color
          Mov RDi, Image_Area
          JRCxZ @Exit
          ClD
          @My_Repeat:
          Cmp [ RDi ], EBx
          JNE @Skip
          StoSD
          Loop @My_Repeat
          Jmp @Exit
          @Skip:
          Add RDi, 4
          Loop @My_Repeat
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Amount
          LdR R1, New_Color
          LdR R2, Old_Color
          LdR R3, Image_Area
          Cmp R0, #0
          BEq .LExit
          .LRepeat:
          LdR R4, [ R3 ]
          Cmp R2, R4
          StREq R1, [ R3 ]
          Add R3, R3, #4
          SubS R0, R0, #1
          BGt .LRepeat
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Amount
          LdR W1, New_Color
          LdR W2, Old_Color
          LdR X3, Image_Area
          CBZ W0, .LExit
          .LRepeat:
          LdR W4, [ X3 ]
          Cmp W2, W4
          B.NE .LOver
          StR W1, [ X3 ]
          .LOver:
          Add X3, X3, #4
          SubS W0, W0, #1
          B.Gt .LRepeat
          .LExit:
        End [ 'W0', 'W1', 'W2', 'X3', 'W4' ];
       {$Else}
        For Indexer := 1 to Amount do
          If ( Image_Area[ Indexer ].Red = Old_Color.Red ) and ( Image_Area[ Indexer ].Blue = Old_Color.Blue ) and ( Image_Area[ Indexer ].Green = Old_Color.Green )
            then
              Image_Area[ Indexer ] := New_Color;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dummy function.

    This function is used to initialize
    the restore mode pointer.

***************************************)

    Function Dummy_Function: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dummy_Function called' );
       {$EndIf}
       { Set the return code }
        Dummy_Function := 1000;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main

    Set up the trace file if neccessary.
    Verify the structure size.
    Initialize the variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ImgSprtT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgSprtT.Txt', 'Unit starting' );
   {$EndIf}
    If Image_Element_Size <> 4
      then
        Begin
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Image_Element size error!', SizeOf( Image_Element_Size ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'ImgSprtT: Image_Element size error!', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef FreePascal}
    Internal_Restore_Mode := @Dummy_Function;
   {$Else}
    Internal_Restore_Mode := Dummy_Function;
   {$EndIf}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgSprtT started' );
   {$EndIf}
  End.


