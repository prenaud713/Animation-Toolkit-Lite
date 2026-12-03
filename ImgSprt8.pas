(*****************************************************************************

  Image Support 8
    Unit version 1.28

  This unit defines extra support routines for the image unit.

  Features:
    Some routines are optimized in assembler for optimal performance.

  Versions
    1.00 - derived from ImgSprt.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to use Trace unit.
    1.20 - Updated code for Delphi and Windows64
    1.21 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.22 - Updated code for Linux.
    1.23 - Updated code for tracing.
    1.24 - Updated code for consolidation.
    1.25 - Minor tweaks.
    1.26 - Code change for improved performance.
    1.27 - Added Arm 32-bit assembler code.
    1.28 - Added Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2015-2024, 2003-1999, 1996, 1992.

  Compilers:
    Turbo Pascal versions 6.0+
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
    Windows (32/64).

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

Unit ImgSprt8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set unit up for overlays & Numeric co-processor }
   {$EndIf}

    Uses
      ImgCore8,
      MiscBase,
      Semaphor;

    Const
     { Defines the area of a dither pattern }
      Dither_Range = 3;

    Type
     { Holds a dithering pattern }
      Dither_Type = packed Array[ 0 .. Dither_Range, 0 .. Dither_Range ] of Image_Element;

    Var
     { This procedure is defined to restore the video mode }
      Internal_Restore_Mode: Function: Integer_Type;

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

(*************************************************

  Function:  Invalid 3-dimensional Image?

    This function determines if the supplied
    3-dimensional image is valid or not.  It
    returns true if it's invalid.

*************************************************)

    Function Invalid_3D_Image( Image: Pointer ): Boolean;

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
    given image array.

***************************************)

    Procedure Substitute( Var Image_Area: BImage_Type; Amount: Word_Type; Old_Color, New_Color: Image_Element );

{----------------------------------------------------------------------------}

  Implementation

   { Uses alternative assembler code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      ECodes,
      ImgBase8,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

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
       { Set the return code }
        Invalid_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Invalid_Image finished, Result is ', Okay );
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
       { Set the return code }
        Valid_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Valid_Image finished, Result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Invalid 3-dimensional image?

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
       { Set the return code }
        Invalid_3D_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Invalid_3D_Image finished, Result is ', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Valid 3-dimensional image?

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
       { Set the return code }
        Valid_3D_Image := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Valid_3D_Image finished, Result is ', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Substitute.

    As previously defined.

***************************************)

    Procedure Substitute( Var Image_Area: BImage_Type; Amount: Word_Type; Old_Color, New_Color: Image_Element );
     {$IfNDef Optimize}
      Var
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute starting' );
       {$EndIf}
        For Counter := 1 to Amount do
          If Image_Area[ Counter ] = Old_Color
            then
              Image_Area[ Counter ] := New_Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ECx, Amount
        ClD
        JECxZ !Done1
        Mov EDi, Image_Area
        Mov Bl, Old_Color
        Mov Al, New_Color
        Mov Bh, Old_Color
        Mov Ah, New_Color
        ShR ECx, 1
        JNC !Do_Words
        Cmp [ EDi ], Bl
        JNE !Skip1
        StoSB
        Jmp !Do_Words
        !Skip1:
        Inc EDi
        !Do_Words:
        JECxZ !Done1
        !Repeat1:
        Mov Dx, [ EDi ]
        Cmp Dx, Bx
        JNE !Skip2
        StoSW
        Loop !Repeat1
        Jmp !Done1
        !Skip2:
        Cmp Dl, Bl
        JNE !Skip3
        StoSB
        Inc EDi
        Loop !Repeat1
        Jmp !Done1
        !Skip3:
        Inc EDi
        Cmp Dh, Bh
        JNE !Skip4
        StoSB
        Loop !Repeat1
        Jmp !Done1
        !Skip4:
        Inc EDi
        Loop !Repeat1
        !Done1:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ECx, Amount
          ClD
          JECxZ @Done1
          Mov EDi, Image_Area
          Mov Bl, Old_Color
          Mov Al, New_Color
          Mov Bh, Old_Color
          Mov Ah, New_Color
          ShR ECx, 1
          JNC @Do_Words
          Cmp [ EDi ], Bl
          JNE @Skip1
          StoSB
          Jmp @Do_Words
          @Skip1:
          Inc EDi
          @Do_Words:
          JECxZ @Done1
          @Repeat1:
          Mov Dx, [ EDi ]
          Cmp Dx, Bx
          JNE @Skip2
          StoSW
          Loop @Repeat1
          Jmp @Done1
          @Skip2:
          Cmp Dl, Bl
          JNE @Skip3
          StoSB
          Inc EDi
          Loop @Repeat1
          Jmp @Done1
          @Skip3:
          Inc EDi
          Cmp Dh, Bh
          JNE @Skip4
          StoSB
          Loop @Repeat1
          Jmp @Done1
          @Skip4:
          Inc EDi
          Loop @Repeat1
          @Done1:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Mov Cx, Amount
        JCxZ @Done1
        LEs Di, Image_Area
        Mov Al, New_Color
        Mov Bl, Old_Color
        Mov Ah, New_Color
        Mov Bh, Old_Color
        ShR Cx, 1
        JNC @Do_Words
        Cmp [ Es:Di ], Bl
        JNE @Skip1
        StoSB
        Jmp @Do_Words
        @Skip1:
        Inc Di
        @Do_Words:
        JCxZ @Done1
        @Repeat1:
        Mov Dx, [ Es:Di ]
        Cmp Dx, Bx
        JNE @Skip2
        StoSW
        Loop @Repeat1
        Jmp @Done1
        @Skip2:
        Cmp Dl, Bl
        JNE @Skip3
        StoSB
        Inc Di
        Loop @Repeat1
        Jmp @Done1
        @Skip3:
        Inc Di
        Cmp Dh, Bh
        JNE @Skip4
        StoSB
        Loop @Repeat1
        Jmp @Done1
        @Skip4:
        Inc Di
        Loop @Repeat1
        @Done1:
      End;
     {$Else}
      Var
        Image_Pointer: ^Image_Element;
        Counter: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Amount
          ClD
          JRCxZ @Done1
          Mov RDi, Image_Area
          Mov Bl, Old_Color
          Mov Al, New_Color
          Mov Bh, Old_Color
          Mov Ah, New_Color
          ShR RCx, 1
          JNC @Do_Words
          Cmp [ RDi ], Bl
          JNE @Skip1
          StoSB
          Jmp @Do_Words
          @Skip1:
          Inc RDi
          @Do_Words:
          JRCxZ @Done1
          @Repeat1:
          Mov Dx, [ RDi ]
          Cmp Dx, Bx
          JNE @Skip2
          StoSW
          Loop @Repeat1
          Jmp @Done1
          @Skip2:
          Cmp Dl, Bl
          JNE @Skip3
          StoSB
          Inc RDi
          Loop @Repeat1
          Jmp @Done1
          @Skip3:
          Inc RDi
          Cmp Dh, Bh
          JNE @Skip4
          StoSB
          Loop @Repeat1
          Jmp @Done1
          @Skip4:
          Inc RDi
          Loop @Repeat1
          @Done1:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Amount
          LdR R1, Image_Area
          LdRB R2, Old_Color
          LdRB R3, New_Color
          Cmp R0, #0
          BEq .LDone
          .LRepeat:
          LdRB R4, [ R1 ]
          Cmp R4, R2
          StREqB R3, [ R1 ]
          Add R1, R1, #1
          SubS R0, R0, #1
          BGt .LRepeat
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Amount
          LdR X1, Image_Area
          LdRB W2, Old_Color
          LdRB W3, New_Color
          CBZ W0, .LDone
          .LRepeat:
          LdRB W4, [ X1 ]
          Cmp W4, W2
          B.NE .LOver
          StRB W3, [ X1 ]
          .LOver:
          Add X1, X1, #1
          SubS W0, W0, #1
          B.Gt .LRepeat
          .LDone:
        End [ 'W0', 'X1', 'W2', 'W3', 'W4' ];
       {$Else}
        For Counter := 1 to Amount do
          Begin
            Image_Pointer := Addr( Image_Area[ Counter ] );
            If Image_Pointer^ = Old_Color
              then
                Image_Pointer^ := New_Color;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Substitute finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dummy function.

    This function is used to initialize
    the restore mode pointer.

***************************************)

    Function Dummy_Function: Integer_Type; Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dummy_Function called' );
       {$EndIf}
       { Set return code }
        Dummy_Function := 1000;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the variable funtion.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ImgSprt8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgSprt8.Txt', 'Unit starting' );
   {$EndIf}
   {$IfDef FreePascal}
    Internal_Restore_Mode := @Dummy_Function;
   {$Else}
    Internal_Restore_Mode := Dummy_Function;
   {$EndIf}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgSprt8 started' );
   {$EndIf}
  End.


