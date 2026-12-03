(*****************************************************************************

  Linux Blitzer
    Unit version 1.15

  The purpose of this unit is to provide routines that can quickly
    resize images since there's no X-Windows support for this.

  Features:
    -  Perform a simple service of resizing an image while also converting
       the palette from byte indexed to full color if applicable.
    -  Additional use of assembler where practical.

  Limitations:
    None.

  Notes:
    It makes no sense to me why X-Windows doesn't have stretch-blitz
      functions because such provisions would be very valuable in reducing
      necessary bandwidth between the X-Server and the client.

  Versions:
    1.00 - Original version.
    1.01 - Minor code improvements.
    1.02 - Additional speed improvements.
    1.10 - Reworked code to replace integer divisions with floating point
           addition for improved performance.
    1.11 - Updated code for Arm32 processors.
    1.12 - Revised AMD 64-bit code for speed.
    1.13 - Added Arm64 assembler code and other improvements.
    1.14 - Optimized Arm 64-bit assembler code.
    1.15 - More Optimizations for speed.

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 2+
    Delphi versions 4+

  Systems:
    Linux Arm(32/64), Intel(32/64)

  Authors:
    Paul Renaud - 2023-2025, 2021, 2018-2019.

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

Unit LnxBltz;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

(***************************************

  Procedure:  Self stretch blitz.

    These functions stretches an image
    quickly.

***************************************)

    Procedure Self_Stretch_Blitz8( Source_Pointer: Pointer; Source_Width, Source_Height: LongInt;
                                   Destination_Pointer: Pointer; Destination_Width,
                                   Destination_Height: LongInt; Palette: Pointer );

    Procedure Self_Stretch_Blitz32( Source_Pointer: Pointer; Source_Width, Source_Height: LongInt;
                                    Destination_Pointer: Pointer;
                                    Destination_Width, Destination_Height: LongInt );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates even faster performance code }
    {$UnDef Faster}
    {$Define Faster}

   { Turn off range checking for additional speed }
    {$R+}

   { Turn on optimizations for fastest speed }
    {$IfDef FreePascal}
     {$Optimization On}
    {$EndIf}

    Uses
      MiscBase;

    Const
      Memory_Block_Limit = $7FFFFFF;

    Type
     { This defines any memory location as a byte array - DO NOT CHANGE! }
      Byte_Memory_Array = packed Array[ 1 .. Memory_Block_Limit ] of Byte;

     { This defines any memory location as a LongInt array - DO NOT CHANGE! }
      LongInt_Memory_Array = packed Array[ 1 .. Memory_Block_Limit ] of LongInt;

     { This defines the array for the palette byte values - DO NOT CHANGE! }
      Palette_Array = packed Array[ 0 .. 256 ] of LongInt;

     { This defines a pointer for the byte array }
      Byte_Pointer = ^Byte_Memory_Array;

     { This defines a pointer for the LongInt array }
      LongInt_Pointer = ^LongInt_Memory_Array;

     { This defines the palette array pointer }
      Palette_Pointer = ^Palette_Array;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Copy Line.

    This procedure is called when it's a
    simple matter of just copying a
    line.  Do note there should never
    be any overlap here.

***************************************)

    Procedure Copy_Line( Working_Array: LongInt_Pointer; Source_Index, Destination_Index, Destination_Width: LongInt );
      Var
        Source,
        Destination: Pointer;
        My_Y: LongInt;
      Begin
        Source := @Working_Array^[ Source_Index ];
        Destination := @Working_Array^[ Destination_Index ];
       {$IfDef AMD64}
        Asm
          Mov ECx, Destination_Width
          Mov RSi, Source
          LEA RCx, [ ECx ]
          Mov RDi, Destination
          JRCxZ @Done
          ClD
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Skip
          MovSD
          @Skip:
          JRCxZ @Done
          Rep
            MovSQ
         {$Else}
          Rep
            MovSD
         {$EndIf}
          @Done:
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push ECx
          Push EDi
          Push ESi
          Mov ECx, Destination_Width
          Mov ESi, Source
          Mov EDi, Destination
          JECxZ @Done
          ClD
          Rep
            MovSD
          @Done:
          Pop ESi
          Pop EDi
          Pop ECx
        End;
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'LnxBltz-a ' );
        Asm
          LdR R0, Destination_Width
          LdR R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BLE .LQuit
          .LRepeat:
          LdR R3, [ R1 ], #4
          StR R3, [ R2 ], #4
          SubS R0, R0, #1
          BGt .LRepeat
          .LQuit:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
       {$IfDef Faster}
        Asm
          LdR W0, Destination_Width
          LdR X1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LQuit
          TBZ W0, #0, .LOver1
          LdR W3, [ X1 ], #4
          StR W3, [ X2 ], #4
          Sub W0, W0, #1
          .LOver1:
          TBZ W0, #1, .LOver2
          LdR X3, [ X1 ], #8
          StR X3, [ X2 ], #8
          Sub W0, W0, #2
          .LOver2:
          CBZ W0, .LQuit
          .Loop:
          LdP X3, X4, [ X1 ], #16
          StP X3, X4, [ X2 ], #16
          SubS W0, W0, #4
          B.Gt .Loop
          .LQuit:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        Asm
          LdR W0, Destination_Width
          LdR X1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LQuit
          .LRepeat:
          LdR W3, [ X1 ], #4
          StR W3, [ X2 ], #4
          SubS W0, W0, #1
          B.Gt .LRepeat
          .LQuit:
        End [ 'X0', 'X1', 'X2', 'X3' ];
       {$EndIf} {Faster}
       {$Else}
        For My_Y := 1 to Destination_Width do
          Begin
            Working_Array^[ Destination_Index ] := Working_Array^[ Source_Index ];
            Inc( Source_Index );
            Inc( Destination_Index );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Easy Way 8(bit).

    This procedure is called when there
    is no stretching necessary, just a
    simple translation.

***************************************)

    Procedure Easy_Way8( Source_Array: Byte_Pointer; Source_Index: LongInt; Destination_Array: LongInt_Pointer;
                         Destination_Index: LongInt; Use_Palette: Palette_Pointer; Destination_Width: LongInt );
      Var
        Source,
        Destination: Pointer;
        My_X,
        New_Color: LongInt;
        My_Index: Byte;
      Begin
        Source := @Source_Array^[ Source_Index ];
        Destination := @Destination_Array^[ Destination_Index ];
       {$IfDef AMD64}
        Asm
         { For My_X := 1 to Destination_Width do }
          MovSXD RCx, Destination_Width
          Mov RDx, Use_Palette
          Mov RSi, Source
          Dec RCx
          Mov RDi, Destination
          JRCxZ @Out
          ClD
          @My_Loop:
         { My_Index := Source_Array^[ Source_Index ] }
          MovZX RAx, byte ptr [ RSi ]
         { Inc( Source_Index ) }
          Inc RSi
         { New_Color := Use_Palette^[ My_Index ] }
          Mov EAx, [ RDx + RAx * 4 ]
         { Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) }
          StoSD
          Loop @My_Loop
          @Out:
        End [ 'RAx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          PushAD
         { For My_X := 1 to Destination_Width do }
          Mov ECx, Destination_Width
          Mov EDx, Use_Palette
          Mov ESi, Source
          Dec ECx
          Mov EDi, Destination
          JECxZ @Out
          ClD
          @My_Loop:
         { My_Index := Source_Array^[ Source_Index ] }
          MovZX EAx, byte ptr [ ESi ]
         { Inc( Source_Index ) }
          Inc ESi
         { New_Color := Use_Palette^[ My_Index ] }
          Mov EAx, [ EDx + EAx * 4 ]
         { Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) }
          StoSD
          Loop @My_Loop
          @Out:
          PopAD
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
         (* For My_X := 1 to Destination_Width do *)
          LdR R3, Destination_Width
          LdR R0, Use_Palette
          LdR R1, Source
          SubS R3, R3, #1
          BEq .LOut
          LdR R2, Destination
          .Loop:
         (* My_Index := Source_Array^[ Source_Index ]; Inc( Source_Index ) *)
          LdRB R4, [ R1 ], #1
         (* New_Color := Use_Palette^[ My_Index ] *)
          LdR R4, [ R0, R4, LSL #2 ]
         (* Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) *)
          StR R4, [ R2 ], #4
          SubS R3, R3, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* For My_X := 1 to Destination_Width do *)
          LdR W3, Destination_Width
          LdR X0, Use_Palette
          LdR X1, Source
          SubS W3, W3, #1
          B.Eq .LOut
          LdR X2, Destination
          .Loop:
         (* My_Index := Source_Array^[ Source_Index ]; Inc( Source_Index ) *)
          LdRB W4, [ X1 ], #1
         (* New_Color := Use_Palette^[ My_Index ] *)
          LdR W4, [ X0, X4, LSL #2 ]
         (* Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) *)
          StR W4, [ X2 ], #4
          SubS W3, W3, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'X1', 'X2', 'W3', 'X4' ];
       {$Else}
        For My_X := 1 to Destination_Width do
          Begin
            My_Index := Source_Array^[ Source_Index ];
            New_Color := Use_Palette^[ My_Index ];
            Destination_Array^[ Destination_Index ] := New_Color;
            Inc( Source_Index );
            Inc( Destination_Index );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Hard Way 8(bit).

    This procedure is called when the
    image line must be stretched.

***************************************)

    Procedure Hard_Way8( Source_Array: Byte_Pointer; Source_Index: LongInt; Destination_Array: LongInt_Pointer;
                         Destination_Index: LongInt; Use_Palette: Palette_Pointer; Source_Width, Destination_Width: LongInt );
      Var
        Destination: Pointer;
        Value,
        Delta: Single;
        My_X,
        New_Color,
        Last_Offset,
        My_Source_Offset: LongInt;
       {$IfDef Intel32}
        Temp: LongInt;
       {$EndIf}
        My_Index: Byte;
      Begin
        Delta := Pred( Source_Width ) / Pred( Destination_Width );
        Value := Delta;
       {$IfDef AMD64}
        Destination := @Destination_Array^[ Destination_Index ];
        Asm
         { Last_Offset := 0; For My_X := 1 to Destination_Width do }
          Mov RDx, Use_Palette
          Mov ECx, 1
          Mov RDi, Destination
          Mov RSi, Source_Array
          Cmp ECx, Destination_Width
          JG @Out1
          MovSXD R8, Source_Index
          XOr R9, R9
          MovSXD R10, Destination_Width
          MovSS Xmm0, Value
          MovSS Xmm1, Delta
          ClD
          @Loop1:
         { My_Source_Offset := Source_Index + Trunc( Value ) }
          CvtTSS2SI RBx, Xmm0
          Add RBx, R8
         { If My_Source_Offset <> Last_Offset then }
          Cmp RBx, R9
          JE @Over1
         { My_Index := Source_Array^[ My_Source_Offset ] }
          MovZX RBx, byte ptr [ RSi + RBx - 1 ]
         { New_Color := Use_Palette^[ My_Index ] }
          Mov EAx, [ RDx + RBx * 4 ]
          @Over1:
         { Last_Offset := My_Source_Offset }
          Mov R9, RBx
         { Destination_Array^[ Destination_Index ] := New_Color }
          StoSD
         { Inc( Destination_Index ) }
          Inc ECx
         { Value := Value + Delta }
          AddSS Xmm0, Xmm1
          Cmp ECx, R10d
          JLE @Loop1
          @Out1:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Destination := @Destination_Array^[ Destination_Index ];
        Asm
          FInit
          PushAD
         { Last_Offset := 0 }
          Mov Last_Offset, 0
         { For My_X := 1 to Destination_Width do }
          Mov ECx, 1
          Mov EDx, Use_Palette
          Cmp ECx, Destination_Width
          JG @Out1
          FLd Value
          Mov EDi, Destination
          Mov ESi, Source_Array
          ClD
          @Loop1:
         { My_Source_Offset := Source_Index + Trunc( Value ) }
          FISt Temp
          Mov EBx, Source_Index
          FWait
          Add EBx, Temp
         { If My_Source_Offset <> Last_Offset then }
          Cmp EBx, Last_Offset
          JE @Over1
         { My_Index := Source_Array^[ My_Source_Offset ] }
          MovZX EBx, byte ptr [ ESi + EBx - 1 ]
         { New_Color := Use_Palette^[ My_Index ] }
          Mov EAx, [ EDx + EBx * 4 ]
          @Over1:
         { Last_Offset := My_Source_Offset }
          Mov Last_Offset, EBx
         { Destination_Array^[ Destination_Index ] := New_Color }
          StoSD
         { Inc( Destination_Index ) }
          Inc ECx
         { Value := Value + Delta }
          FAdd Delta
          Cmp ECx, Destination_Width
          JLE @Loop1
          FStP Value
          @Out1:
          PopAD
        End;
       {$Else}
       {$IfDef Arm}
        Destination := @Destination_Array^[ Destination_Index ];
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* Last_Offset := 0 *)
          Mov R7, #0
         (* For My_X := 1 to Destination_Width do *)
          Mov R1, #1
          LdR R9, Destination_Width
          Cmp R1, R9
          BGT .LOut1
          LdR R2, Destination
          LdR R3, Source_Array
          LdR R5, Use_Palette
          LdR R8, Source_Index
          FLdS S0, Value
          FLdS S2, Delta
          .Loop1:
         (* My_Source_Offset := Source_Index + Trunc( Value ) *)
          FtoSIS S1, S0
          FMRS R4, S1
          Add R0, R8, R4
         (* If My_Source_Offset <> Last_Offset then *)
          Cmp R0, R7
          BEq .LOver1
         (* My_Index := Source_Array^[ My_Source_Offset ] *)
          Add R4, R0, R3
          LdRB R4, [ R4, #-1 ]
         (* New_Color := Use_Palette^[ My_Index ] *)
          LdR R6, [ R5, R4, LSL #2 ]
          .LOver1:
         (* Last_Offset := My_Source_Offset *)
          Mov R7, R0
         (* Destination_Array^[ Destination_Index ] := New_Color *)
          StR R6, [ R2 ], #4
         (* Inc( Destination_Index ) *)
          Add R1, R1, #1
         (* Value := Value + Delta *)
          FAddS S0, S0, S2
          Cmp R1, R9
          BLt .Loop1
          .LOut1:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'S0', 'S1', 'S2' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Last_Offset := 0 *)
         (* For My_X := 1 to Destination_Width do *)
          LdRSW X9, Destination_Width
          Mov X1, #1
          Mov X7, #0
          Cmp X1, X9
          B.Gt .LOut1
          LdR X2, Destination
          LdR X3, Source_Array
          LdR X5, Use_Palette
          LdR S0, Value
          LdR S1, Delta
          FCvTZS X4, S0
          LdRSW X8, Source_Index
          .Loop1:
         (* My_Source_Offset := Source_Index + Trunc( Value ) *)
          Add X0, X8, X4
         (* If My_Source_Offset <> Last_Offset then *)
          Cmp X0, X7
          B.Eq .LOver1
         (* My_Index := Source_Array^[ My_Source_Offset ] *)
          Sub X4, X3, #1
          LdRB W4, [ X0, X4 ]
         (* New_Color := Use_Palette^[ My_Index ] *)
          LdR W6, [ X5, X4, LSL #2 ]
          .LOver1:
         (* Last_Offset := My_Source_Offset *)
          Mov X7, X0
         (* Destination_Array^[ Destination_Index ] := New_Color *)
          StR W6, [ X2 ], #4
         (* Value := Value + Delta *)
          FAdd S0, S0, S1
         (* Inc( Destination_Index ) *)
          Add X1, X1, #1
          FCvTZS X4, S0
          Cmp X1, X9
          B.Lt .Loop1
          .LOut1:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'S0', 'S1' ];
       {$Else}
        Last_Offset := 0;
        For My_X := 1 to Destination_Width do
          Begin
            My_Source_Offset := Source_Index + Trunc( Value );
            If My_Source_Offset <> Last_Offset
              then
                Begin
                  My_Index := Source_Array^[ My_Source_Offset ];
                  New_Color := Use_Palette^[ My_Index ];
                End;
            Destination_Array^[ Destination_Index ] := New_Color;
            Inc( Destination_Index );
            Last_Offset := My_Source_Offset;
            Value := Value + Delta;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$Else}
        Last_Offset := 0;
        For My_X := 1 to Destination_Width do
          Begin
            My_Source_Offset := Source_Index + Trunc( Value );
            If My_Source_Offset <> Last_Offset
              then
                Begin
                  My_Index := Source_Array^[ My_Source_Offset ];
                  New_Color := Use_Palette^[ My_Index ];
                End;
            Destination_Array^[ Destination_Index ] := New_Color;
            Inc( Destination_Index );
            Last_Offset := My_Source_Offset;
            Value := Value + Delta;
          End;
       {$EndIf} {Arm}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Self stretch blitz 8(bits).

    As previously defined.

***************************************)

    Procedure Self_Stretch_Blitz8( Source_Pointer: Pointer; Source_Width, Source_Height: LongInt;
                                   Destination_Pointer: Pointer;
                                   Destination_Width, Destination_Height: LongInt; Palette: Pointer );
      Var
        Source_Array: Byte_Pointer absolute Source_Pointer;
        Destination_Array: LongInt_Pointer absolute Destination_Pointer;
        Use_Palette: Palette_Pointer absolute Palette;

     (* This procedure stretches the image *)
      Procedure Stretch_Image( Source_Index, Destination_Index: LongInt );
        Var
          Delta: Single;
          My_Y,
          Last_Source,
          My_Source_Row,
          My_Source_Offset,
          Last_Destination: LongInt;
        Begin
          Delta := Pred( Source_Height ) / Pred( Destination_Height );
          Last_Source := 0;
          Last_Destination := 1;
          For My_Y := 1 to Destination_Height do
            Begin
              My_Source_Row := Trunc( My_Y * Delta );
              My_Source_Offset := Source_Index + ( My_Source_Row * Source_Width );
              If My_Source_Offset <> Last_Source
                then
                  Begin
                   { Draw the image's vertical line }
                    If Source_Width = Destination_Width
                      then
                        Easy_Way8( Source_Array, My_Source_Offset, Destination_Array,
                                   Destination_Index, Use_Palette, Destination_Width )
                      else
                        Hard_Way8( Source_Array, My_Source_Offset, Destination_Array,
                                   Destination_Index, Use_Palette, Source_Width, Destination_Width );
                  End
                else
                  Copy_Line( Destination_Array, Last_Destination, Destination_Index, Destination_Width );
             { Get ready for next line }
              Last_Destination := Destination_Index;
              Destination_Index := Destination_Index + Destination_Width;
              Last_Source := My_Source_Offset;
            End;
        End;

      Begin
       { Check for proper sizes }
        If ( Source_Width <= 0 ) or ( Source_Height <= 0 ) or ( Destination_Width <= 0 ) or ( Destination_Height <= 0 )
          then
            Exit;
       { See if we can do this the easy way }
        If ( Source_Width = Destination_Width ) and ( Source_Height = Destination_Height )
          then
            Easy_Way8( Source_Array, 1, Destination_Array, 1, Use_Palette, ( Destination_Width * Destination_Height ) )
          else { The hard way! }
            Stretch_Image( 1, 1 );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Easy Way 32(bit).

    This procedure is called when there
    is no stretching necessary, just a
    simple translation.

***************************************)

    Procedure Easy_Way32( Source_Array: LongInt_Pointer; Source_Index: LongInt; Destination_Array: LongInt_Pointer;
                          Destination_Index: LongInt; Destination_Width: LongInt );
      Var
        Source,
        Destination: Pointer;
        My_X,
        New_Color: LongInt;
      Begin
        Source := @Source_Array^[ Source_Index ];
        Destination := @Destination_Array^[ Destination_Index ];
       {$IfDef AMD64}
        Asm
         { For My_X := 1 to Destination_Width do }
          Mov ECx, Destination_Width
          Mov RDi, Destination
          Mov RSi, Source
          LEA RCx, [ ECx - 1 ]
          ClD
          JRCxZ @Out
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Skip
          MovSD
          @Skip:
          JRCxZ @Out
          Rep
            MovSQ
         {$Else}
          @My_Loop:
         { New_Color := Source_Array^[ Source_Index ]; Inc( Source_Index ) }
          LodSD
         { Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) }
          StoSD
          Loop @My_Loop
         {$EndIf}
          @Out:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push ECx
          Push EDi
          Push ESi
         { For My_X := 1 to Destination_Width do }
          Mov EDi, Destination
          Mov ECx, Destination_Width
          Mov ESi, Source
          Dec ECx
          ClD
          JECxZ @Out
         {$IfDef Faster}
          Rep
            MovSD
         {$Else}
          @My_Loop:
         { New_Color := Source_Array^[ Source_Index ]; Inc( Source_Index ) }
          LodSD
         { Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) }
          StoSD
          Loop @My_Loop
         {$EndIf}
          @Out:
          Pop ESi
          Pop EDi
          Pop ECx
          Pop EAx
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
         (* For My_X := 1 to Destination_Width do *)
          LdR R0, Destination_Width
          LdR R1, Source
          LdR R2, Destination
          SubS R0, R0, #1
          BEq .LOut
          .Loop:
         (* New_Color := Source_Array^[ Source_Index ]; Inc( Source_Index ) *)
          LdR R3, [ R1 ], #4
         (* Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) *)
          StR R3, [ R2 ], #4
          SubS R0, R0, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
         (* For My_X := 1 to Destination_Width do *)
          LdR W0, Destination_Width
          LdR X1, Source
          LdR X2, Destination
          SubS W0, W0, #1
          B.Eq .LOut
          .Loop:
         (* New_Color := Source_Array^[ Source_Index ]; Inc( Source_Index ) *)
          LdR W3, [ X1 ], #4
         (* Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) *)
          StR W3, [ X2 ], #4
          SubS W0, W0, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3' ];
{$Else}
        Asm
         (* For My_X := 1 to Destination_Width do *)
          LdR W0, Destination_Width
          LdR X1, Source
          LdR X2, Destination
          SubS W0, W0, #1
          B.Eq .LOut
          TBZ W0, #0, .LOver1
          LdR W3, [ X1 ], #4
          StR W3, [ X2 ], #4
          Sub W0, W0, #1
          .LOver1:
          TBZ W0, #1, .LOver2
          LdR X3, [ X1 ], #8
          StR X3, [ X2 ], #8
          Sub W0, W0, #2
          .LOver2:
          CBZ W0, .LOut
          .Loop:
         (* New_Color := Source_Array^[ Source_Index ]; Inc( Source_Index ) *)
          LdP X3, X4, [ X1 ], #16
         (* Destination_Array^[ Destination_Index ] := New_Color; Inc( Destination_Index ) *)
          StP X3, X4, [ X2 ], #16
          SubS W0, W0, #4
          B.Gt .Loop
          .LOut:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
{$EndIf}
       {$Else}
        For My_X := 1 to Destination_Width do
          Begin
            New_Color := Source_Array^[ Source_Index ];
            Destination_Array^[ Destination_Index ] := New_Color;
            Inc( Source_Index );
            Inc( Destination_Index );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Hard Way 32(bit).

    This procedure is called when the
    image line must be stretched.

***************************************)

    Procedure Hard_Way32( Source_Array: LongInt_Pointer; Source_Index: LongInt; Destination_Array: LongInt_Pointer;
                          Destination_Index: LongInt; Source_Width, Destination_Width: LongInt );
      Var
        Destination: Pointer;
        Value,
        Delta: Single;
        My_X,
        New_Color,
        Last_Offset,
        My_Source_Offset: LongInt;
       {$IfDef Intel32}
        Temp: LongInt;
       {$EndIf}
      Begin
        Delta := Pred( Source_Width ) / Pred( Destination_Width );
        Value := Delta;
       {$IfDef AMD64}
        Destination := @Destination_Array^[ Destination_Index ];
        Asm
         { Last_Offset := 0; For My_X := 1 to Destination_Width do }
          Mov RCx, 1
          Mov RDi, Destination
          Mov RSi, Source_Array
          Cmp ECx, Destination_Width
          JG @Out1
          MovSXD R8, Source_Index
          XOr RDx, RDx
          MovSXD R9, Destination_Width
          MovSS Xmm0, Value
          MovSS Xmm1, Delta
          ClD
          @Loop1:
         { My_Source_Offset := Source_Index + Trunc( Value ) }
          CvtTSS2SI RBx, Xmm0
          Add RBx, R8
         { If My_Source_Offset <> Last_Offset then }
          Cmp RBx, RDx
          JE @Over1
         { New_Color := Source_Array^[ My_Source_Offset ] }
          Mov EAx, [ RSi + RBx * 4 - 4 ]
          @Over1:
         { Last_Offset := My_Source_Offset }
          Mov RDx, RBx
         { Destination_Array^[ Destination_Index ] := New_Color }
          StoSD
         { Inc( Destination_Index ) }
          Inc RCx
         { Value := Value + Delta }
          AddSS Xmm0, Xmm1
          Cmp ECx, R9d
          JLE @Loop1
          @Out1:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Destination := @Destination_Array^[ Destination_Index ];
        Asm
          FInit
          PushAD
          ClD
         { Last_Offset := 0 }
          XOr EDx, EDx
         { For My_X := 1 to Destination_Width do }
          Mov ECx, 1
          Cmp ECx, Destination_Width
          JG @Out1
          Mov EDi, Destination
          Mov ESi, Source_Array
          FLd Value
          @Loop1:
         { My_Source_Offset := Source_Index + Trunc( Value ) }
          FISt Temp
          Mov EBx, Source_Index
          FWait
          Add EBx, Temp
         { If My_Source_Offset <> Last_Offset then }
          Cmp EBx, EDx
          JE @Over1
         { New_Color := Source_Array^[ My_Source_Offset ] }
          Mov EAx, [ ESi + EBx * 4 - 4 ]
          @Over1:
         { Last_Offset := My_Source_Offset }
          Mov EDx, EBx
         { Destination_Array^[ Destination_Index ] := New_Color }
          StoSD
         { Inc( Destination_Index ) }
          Inc ECx
         { Value := Value + Delta }
          FAdd Delta
          Cmp ECx, Destination_Width
          JLE @Loop1
          FStP Value
          @Out1:
          PopAD
        End;
       {$Else}
       {$IfDef Arm}
        Destination := @Destination_Array^[ Destination_Index ];
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* Last_Offset := 0 *)
          Mov R7, #0
         (* For My_X := 1 to Destination_Width do *)
          Mov R1, #1
          LdR R5, Destination_Width
          Cmp R1, R5
          BGT .LOut1
          LdR R2, Destination
          LdR R3, Source_Array
          LdR R8, Source_Index
          FLdS S0, Value
          FLdS S2, Delta
          .Loop1:
         (* My_Source_Offset := Source_Index + Trunc( Value ) *)
          FtoSIS S1, S0
          FMRS R4, S1
          Add R0, R8, R4
         (* If My_Source_Offset <> Last_Offset then *)
          Cmp R0, R7
          BEq .LOver1
         (* New_Color := Source_Array^[ My_Source_Offset ] *)
          Sub R4, R0, #1
          LdR R6, [ R3, R4, LSL #2 ]
          .LOver1:
         (* Last_Offset := My_Source_Offset *)
          Mov R7, R0
         (* Destination_Array^[ Destination_Index ] := New_Color *)
          StR R6, [ R2 ], #4
         (* Inc( Destination_Index ) *)
          Add R1, R1, #1
         (* Value := Value + Delta *)
          FAddS S0, S0, S2
          Cmp R1, R5
          BLt .Loop1
          .LOut1:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'S0', 'S1', 'S2' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Last_Offset := 0 *)
         (* For My_X := 1 to Destination_Width do *)
          LdRSW X5, Destination_Width
          Mov X1, #1
          Mov X7, #0
          Cmp X1, X5
          B.Gt .LOut1
          LdR X2, Destination
          LdR X3, Source_Array
          LdR S0, Value
          LdR S1, Delta
          LdRSW X8, Source_Index
          FCvTZS X4, S0
          .Loop1:
         (* My_Source_Offset := Source_Index + Trunc( Value ) *)
          Add X0, X8, X4
         (* If My_Source_Offset <> Last_Offset then *)
          Cmp X0, X7
          B.Eq .LOver1
         (* New_Color := Source_Array^[ My_Source_Offset ] *)
          Sub X4, X0, #1
          LdR W6, [ X3, X4, LSL #2 ]
          .LOver1:
         (* Last_Offset := My_Source_Offset *)
          Mov X7, X0
         (* Destination_Array^[ Destination_Index ] := New_Color *)
          StR W6, [ X2 ], #4
         (* Value := Value + Delta *)
          FAdd S0, S0, S1
         (* Inc( Destination_Index ) *)
          Add X1, X1, #1
          FCvTZS X4, S0
          Cmp X1, X5
          B.Lt .Loop1
          .LOut1:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'S0', 'S1' ];
       {$Else}
        Unfinished.
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$Else}
        Last_Offset := 0;
        For My_X := 1 to Destination_Width do
          Begin
            My_Source_Offset := Source_Index + Trunc( Value );
            If My_Source_Offset <> Last_Offset
              then
                New_Color := Source_Array^[ My_Source_Offset ];
            Destination_Array^[ Destination_Index ] := New_Color;
            Inc( Destination_Index );
            Last_Offset := My_Source_Offset;
            Value := Value + Delta;
          End;
       {$EndIf} {Arm}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Self stretch blitz 32(bits).

    As previously defined.

***************************************)

    Procedure Self_Stretch_Blitz32( Source_Pointer: Pointer; Source_Width, Source_Height: LongInt;
                                    Destination_Pointer: Pointer; Destination_Width, Destination_Height: LongInt );
      Var
        Source_Array: LongInt_Pointer absolute Source_Pointer;
        Destination_Array: LongInt_Pointer absolute Destination_Pointer;

     (* This procedure stretches the image *)
      Procedure Stretch_Image( Source_Index, Destination_Index: LongInt );
        Var
          Delta: Single;
          My_Y,
          Last_Source,
          My_Source_Row,
          My_Source_Offset,
          Last_Destination: LongInt;
        Begin
          Delta := Pred( Source_Height ) / Pred( Destination_Height );
          Last_Source := 0;
          Last_Destination := 1;
          For My_Y := 1 to Destination_Height do
            Begin
              My_Source_Row := Trunc( My_Y * Delta );
              My_Source_Offset := Source_Index + ( My_Source_Row * Source_Width );
              If My_Source_Offset <> Last_Source
                then
                  Begin
                    If Source_Width = Destination_Width
                      then
                        Easy_Way32( Source_Array, My_Source_Offset, Destination_Array, Destination_Index, Destination_Width )
                      else
                        Hard_Way32( Source_Array, My_Source_Offset, Destination_Array,
                                    Destination_Index, Source_Width, Destination_Width )
                  End
                else
                  Copy_Line( Destination_Array, Last_Destination, Destination_Index, Destination_Width );
              Last_Destination := Destination_Index;
              Destination_Index := Destination_Index + Destination_Width;
              Last_Source := My_Source_Offset;
            End;
        End;

      Begin
       { Check for proper sizes }
        If ( Source_Width <= 0 ) or ( Source_Height <= 0 ) or ( Destination_Width <= 0 ) or ( Destination_Height <= 0 )
          then
            Exit;
       { See if this can be done the easy way }
        If ( Source_Width = Destination_Width ) and ( Source_Height = Destination_Height )
          then
            Easy_Way32( Source_Array, 1, Destination_Array, 1, ( Destination_Width * Destination_Height ) )
          else { The hard way }
            Stretch_Image( 1, 1 );
      End;

{----------------------------------------------------------------------------}

  End.


