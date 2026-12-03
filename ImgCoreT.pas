(*****************************************************************************

  Image Core TrueColor
    Unit version 1.39

  This unit is holds a certain core object type designed strictly to allow
    other objects to be derived from it

  How it works:
    Takes care of the internal working of locking and unlocking the
    semaphores.

  Features:
    Use of Semaphores and various multi-tasking support is included for use
      in concurrent programming situations.

  Limitations:
    Does not do any extensive error handling.

  Versions
    1.00 - Derived from the various Image support units.
    1.10 - Updated code to support alpha channels.
    1.20 - Updated code to support Free Pascal compiler.
    1.21 - Updated code for BeOS
    1.22 - Updated code for updated Semaphore unit and updated Trace unit.
    1.30 - Updated code to support Delphi and Windows64.
    1.31 - Updated code for tracing.
    1.32 - Minor updates for faster processing.
    1.33 - Revised assember code for improved performance.
    1.34 - Added Arm 32-bit assembler code.
    1.35 - Altered AMD-64 bit assembler for additional speed.
    1.36 - Added Arm 64-bit assembler code.
    1.37 - Optimized Arm 64-bit assembler code.
    1.38 - More optimizations for AMD/Intel code.
    1.39 - Optimizations for faster performance.

  Authors:
    Paul Renaud - 2019-2025, 2015-2017, 2003-1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    Windows (32/64).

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

Unit ImgCoreT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      MiscBase,
      Semaphor;

    Const
     { These are the offsets needed for Color_Type }
      Red_Byte = 9;
      Blue_Byte = 1;
      Green_Byte = 5;

    Type
     { This object is used for generating unique numbers to use for identifying records or objects }
      Element_Number_Type = Object( Semaphore_Object_Type )
                              Constructor Start( Var My_Result: LongInt );
                             {$IfDef FreePascal}
                              Destructor Finish;
                             {$Else}
                              Destructor Finish( Var My_Result: LongInt );
                             {$EndIf}
                              Function Get_New_Number: LongInt;
                             Private
                              Number: LongInt;
                            End;

     { Defines the basic internal pixel type }
      Image_Element = Color_Type;

     { Array used for easy access. - DO NOT CHANGE! }
      DImage_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Image_Element ) ) ] of Image_Element;

     { Defines the type used for the Z buffer }
      ZBuffer_Element = Single;

     { Defines a mapping for the z-buffer - DO NOT CHANGE! }
      ZBuffer_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( ZBuffer_Element ) ) ] of ZBuffer_Element;

(***************************************

  Procedure:  Blitz insert.

    This procedure quickly puts an image
    into the given image area.

***************************************)

    Procedure Blitz_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                            Top, Top_Limit: LongInt; Var Area1, Area2: DImage_Type );

(***************************************

  Procedure:  Blitz Exchange.

    This procedure takes the given image
    and exchanges it's contents with the
    given image area except for
    transparent areas.

***************************************)

    Procedure Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                              Top, Top_Limit: LongInt; Var Area1, Area2: DImage_Type );

(***************************************

  Procedure:  Dump insert.

    This procedure takes an image and
    puts it into the give image area
    without checking for transparency.

***************************************)

    Procedure Dump_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                           Top, Top_Limit: LongInt; Var Area1, Area2: DImage_Type );

(***************************************

  Procedure:  Blitz 3-dimensional Insert.

    This procedure quickly puts an image
    into the given Z-buffered image.

***************************************)

    Procedure Blitz_3D_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type; Top, Top_Limit: LongInt;
                               Var Area1, Area2: DImage_Type; Var ZBuffer: ZBuffer_Type; Const Depth: ZBuffer_Element );

(***************************************

  Procedure:  Internal blend color.

    This procedure attempts to blend the
    source pixel color into that of the
    destination.

***************************************)

    Procedure Internal_Blend_Color( Var Destination, Source: Image_Element );

{----------------------------------------------------------------------------}

  Implementation

   { Uses alternative assembler code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { This generates alternative faster AMD64 assembler code }
    {$UnDef Faster}
    {$Define Faster}

   { This generates alternative faster Arm64 assembler code }
    {$UnDef Faster2}
    {$Define Faster2}

   { Generates additional code that may improve performance with 64 bit processors }
    {$Define PreFetch}

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional code for debugging }
    {$Define ErrorDialog}

    Uses
      Ecodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ErrorBse;

    Const
     { Defines the size of the image element }
      Image_Element_Size = SizeOf( Image_Element );

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Element number type - Start.

    This constructor starts the element number
    type object.

*************************************************)

    Constructor Element_Number_Type.Start( Var My_Result: LongInt );
      Const
        Title = 'Element_Number_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base }
        Initialize( My_Result );
       { Initialize variables }
        Number := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Element number type - Finish.

    This method disposes of the element number
    type object.

*************************************************)

    Destructor Element_Number_Type.Finish;
      Const
        Title = 'Element_Number_Type.Finish';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        Number := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element number type - Get new number.

    This function returns the next number.

*************************************************)

    Function Element_Number_Type.Get_New_Number: LongInt;
      Const
        Title = 'Element_Number_Type.Get_New_Number';
      Var
        My_Result,
        New_Number: LongInt;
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
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IngCoreT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_New_Number := -My_Result;
              Exit;
            End;
       { Increment the number }
        Inc( Number );
       { Set the result to the number }
        New_Number := Number;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'IngCoreT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Get_New_Number := -My_Result;
              Exit;
            End;
       { Set the result }
        Get_New_Number := New_Number;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', New_Number );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal blend color.

    As previously defined.

***************************************)

    Procedure Internal_Blend_Color( Var Destination, Source: Image_Element );
     {$IfNDef Optimize}
      Var
        Calculate_Red,
        Calculate_Blue,
        Calculate_Green: LongInt;
        Blend_Source,
        Blend_Destination: Single;
      Begin
       { If the alpha is of transparency... }
        Case Source.Alpha of
          1..254:
            Begin
             { Calculate the blend }
              Destination.Alpha := Source.Alpha;
              Blend_Source := Source.Alpha / 255.0;
              Blend_Destination := 1.0 - Blend_Source;
              Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination );
              Destination.Red := byte( Calculate_Red );
              Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination );
              Destination.Blue := byte( Calculate_Blue );
              Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination );
              Destination.Green :=  byte( Calculate_Green );
            End;
          $FF: { Otherwise it's solid }
            Destination := Source;
        End; {case}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Source
        MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
        Test Al, Al
        JZ !Done
        Cmp Al, $FF
        Mov EDi, Destination
        JNE !Over
        MovSD
        Jmp !Done
        !Over:
        Mov Bx, $100
        Mov Cl, Al
        Sub Bx, Ax
        Mov [ EDi ].Image_Element.Alpha, Al
        Mov Ch, Bl
        Mov Al, [ ESi ].Image_Element.Red
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Red
        Mul Ch
        Add Bx, Ax
        Mov Al, [ ESi ].Image_Element.Blue
        Mov [ EDi ].Image_Element.Red, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Blue
        Mul Ch
        Add Bx, Ax
        Mov Al, [ ESi ].Image_Element.Green
        Mov [ EDi ].Image_Element.Blue, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Green
        Mul Ch
        Add Bx, Ax
        Mov [ EDi ].Image_Element.Green, Bh
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Blend_Color starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ESi, Source
          MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
          Test Al, Al
          JZ @Done
          Cmp Al, $FF
          Mov EDi, Destination
          JNE @Over
          MovSD
          Jmp @Done
          @Over:
         { Blend_Destination := $100 - Blend_Source }
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Cl
          MovZX EAx, [ ESi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, [ ESi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, [ ESi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Blend_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Blend_Source,
        Calculate_Red,
        Calculate_Blue,
        Calculate_Green,
        Blend_Destination: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Blend_Color starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Source
          MovZX RAx, byte ptr [ RSi ].Image_Element.Alpha
          Test Al, Al
          JZ @Done
          Cmp Al, $FF
          Mov RDi, Destination
          JNE @Over
          MovSD
          Jmp @Done
          @Over:
         {$IfDef Faster}
          Mov EBx, $100
          PMovZXBD Xmm0, [ RSi ]
          Sub EBx, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, EBx
          Db $66, $0F, $70, $C9, $0  { PShufD Xmm1,Xmm1,0 }
          Db $66, $0F, $70, $DB, $0  { PShufD Xmm3,Xmm3,0 }
          PMulLD Xmm0, Xmm1
          PMulLD Xmm2, Xmm3
          PAddD Xmm0, Xmm2
          Mov [ RDi ].Image_Element.Alpha, Al
          PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
          PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
          PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
         {$Else}
          Mov EBx, $100
          Mov ECx, EAx
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
          Mov [ RDi ].Image_Element.Alpha, Cl
          MovZX EAx, [ RSi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Blue
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, [ RSi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Green
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, [ RSi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {Faster}
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R1, Source
          LdR R2, Destination
          LdRB R4, [ R1, Image_Element.Alpha ]
          Cmp R4, #0
          BEq .LDone
          Cmp R4, #0xFF
          BNE .LOver
          LdR R0, [ R1 ]
          StR R0, [ R2 ]
          B .LDone
          .LOver:
         (* Blend_Destination := $100 - Blend_Source *)
          RSb R5, R4, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB R4, [ R2, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, [ R1, Image_Element.Red ]
          LdRB R6, [ R2, Image_Element.Red ]
          Mul R3, R0, R4
          MlA R3, R6, R5, R3
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, [ R1, Image_Element.Blue ]
          LdRB R6, [ R2, Image_Element.Blue ]
          Mul R3, R0, R4
          MlA R3, R6, R5, R3
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, [ R1, Image_Element.Green ]
          LdRB R6, [ R2, Image_Element.Green ]
          Mul R3, R0, R4
          MlA R3, R6, R5, R3
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Green ]
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X1, Source
          LdR X2, Destination
          LdRB W4, [ X1, Image_Element.Alpha ]
          CBZ W4, .LDone
          Cmp W4, #0xFF
          B.NE .LOver
          LdR W0, [ X1 ]
          StR W0, [ X2 ]
          B .LDone
          .LOver:
          Mov W5, #0x100
         {$IfDef Faster2}
          LdR S0, [ X1 ]             (* Source *)
          LdR S1, [ X2 ]             (* Destination *)
          Sub W5, W5, W4
         {$IfDef Neon}
          Dup V2.8B, W4              (* Blend_Source *)
          Dup V3.8B, W5              (* Blend_Destination *)
          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
         {$Else}
          .Long 0x0E010C82  (* Dup V2.8B,W4 *)
          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X2 ]
          StRB W4, [ X2, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Blend_Source *)
          Sub W5, W5, W4
         (* Destination.Alpha := Source.Alpha *)
          StRB W4, [ X2, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, [ X1, Image_Element.Red ]
          LdRB W6, [ X2, Image_Element.Red ]
          Mul W3, W0, W4
          MAdd W3, W6, W5, W3
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, [ X1, Image_Element.Blue ]
          LdRB W6, [ X2, Image_Element.Blue ]
          Mul W3, W0, W4
          MAdd W3, W6, W5, W3
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, [ X1, Image_Element.Green ]
          LdRB W6, [ X2, Image_Element.Green ]
          Mul W3, W0, W4
          MAdd W3, W6, W5, W3
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Green ]
         {$EndIf}
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
       { Check the alpha for transparency }
        Case Source.Alpha of
          $0:
            Begin
             { Do nothing }
            End;
          $FF: { It's a solid }
            Destination := Source;
          else
            Begin
             { We are going to blend the results }
             { Here I'm going to use what is called fixed point numbers instead of using
               floating point.  This make it easy to eliminate the division cause I'm just
               going to move the decimal point 8 bits to the left.  Normally, I would
               like a value between zero to one, instead of 0 to 255, but for the sake of
               speed, I'll cheat and let the value between 0 and 0.996. This introduces a
               slight error, but not a very significent one and the result is a big speed
               increase }
              Blend_Source := Source.Alpha;
              Destination.Alpha := Source.Alpha;
             { This part will subtract the blend source from 1 }
              Blend_Destination := $100 - Blend_Source;
             { Now the multiplication results in the results being fixed point also, but the
               addition does not,  This is perfect cause it intruduces very little error }
              Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination );
             { Now by shifting the values back, I'll eliminate the fixed point portion }
              Destination.Red := byte( Calculate_Red shr 8 );
              Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination );
              Destination.Blue := byte( Calculate_Blue shr 8 );
              Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination );
              Destination.Green := byte( Calculate_Green shr 8 );
            End;
        End; {case}
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Internal_Blend_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put line.

    This procedure gets the data from
    Source and puts it in the area
    defined by Destination.  Length
    represents the size of the source
    in elements.

***************************************)

    Procedure Put_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Length
        ClD
        Cmp ECx, 0
        Mov ESi, Source
        JLE !Done
        Over1:
        Mov EDi, Destination
        !My_Repeat:
        MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
        Test Al, Al
        JZ !Skip1
        Cmp Al, $FF
        JE !Skip2
        Push ECx
        Mov Bx, $100
        Mov Cl, Al
        Sub Bx, Ax
        Mov [ EDi ].Image_Element.Alpha, Al
        Mov Ch, Bl
        Mov Al, [ ESi ].Image_Element.Red
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Red
        Mul Ch
        Add Bx, Ax
        Mov Al, [ ESi ].Image_Element.Blue
        Mov [ EDi ].Image_Element.Red, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Blue
        Mul Ch
        Add Bx, Ax
        Mov Al, [ ESi ].Image_Element.Green
        Mov [ EDi ].Image_Element.Blue, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Green
        Mul Ch
        Add Bx, Ax
        Mov [ EDi ].Image_Element.Green, Bh
        Pop ECx
        !Skip1:
        Add ESi, 4
        Add EDi, 4
        !Back1:
        Loop !My_Repeat
        Jmp !Done
        !Skip2:
        MovSD
        Jmp !Back1 {Can't use loop because of range issue}
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
        Asm
          PushAD
         { For Indexer := 1 to Length do }
          Mov ECx, Length
          ClD
          Test ECx, ECx
          Mov ESi, Source
          JLE @Done
          Mov EDi, Destination
          @My_Repeat:
         { If Source_Array[ Indexer ].Alpha <> 0 then }
          MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
          Test Al, Al
          JZ @Skip1
          Cmp Al, $FF
          JE @Skip2
         { Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) }
          Push ECx
         { Blend_Destination := $100 - Blend_Source }
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Cl
          MovZX EAx, [ ESi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, [ ESi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, [ ESi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          Pop ECx
          @Skip1:
          Add ESi, 4
          Add EDi, 4
          Loop @My_Repeat
          Jmp @Done
          @Skip2:
          MovSD
          Loop @My_Repeat
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { For Indexer := 1 to Length do }
          Mov RSi, Source
          Mov RDi, Destination
          MovSXD RCx, Length
         {$IfDef Prefetch}
          Prefetch [ RSi ]
          Prefetch [ RDi ]
         {$EndIf}
          ClD
          Test ECx, ECx
          JLE @Done
          @My_Repeat:
         { If Source_Array[ Indexer ].Alpha <> 0 then }
          MovZX EAx, byte ptr [ RSi ].Image_Element.Alpha
          Test Al, Al
          JZ @Skip1
          Cmp Al, $FF
          JE @Skip2
         { Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) }
          Mov R9, RCx
         {$IfDef Faster}
          Mov R8D, $100
          PMovZXBD Xmm0, [ RSi ]
          Sub R8D, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, R8D
          Db $66, $0F, $70, $C9, $0  { PShufD Xmm1,Xmm1,0 }
          Db $66, $0F, $70, $DB, $0  { PShufD Xmm3,Xmm3,0 }
          PMulLD Xmm0, Xmm1
          PMulLD Xmm2, Xmm3
          PAddD Xmm0, Xmm2
          Mov [ RDi ].Image_Element.Alpha, Al
          PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
          PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
          PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
         {$Else}
          Mov EBx, $100
          Mov ECx, EAx
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
          Mov [ RDi ].Image_Element.Alpha, Cl
          MovZX EAx, [ RSi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Blue
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, [ RSi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Green
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, [ RSi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {Faster}
          Mov RCx, R9
          @Skip1:
          Add RSi, 4
          Add RDi, 4
          Loop @My_Repeat
          Jmp @Done
          @Skip2:
          MovSD
          Loop @My_Repeat
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* For Indexer := 1 to Length do *)
          LdR R3, Length
          LdR R5, Source
          LdR R6, Destination
          Cmp R3, #0
          BLE .LDone
          .LRepeat:
         (* If Source_Array[ Indexer ].Alpha <> 0 then *)
          LdRB R1, [ R5, Image_Element.Alpha ]
          Cmp R1, #0
          BEq .LSkip1
         (* Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) *)
          Cmp R1, #0xFF
          BNE .LSkip2
          LdR R0, [ R5 ], #4
          StR R0, [ R6 ], #4
          SubS R3, R3, #1
          BGt .LRepeat
          B .LDone
          .LSkip2:
         (* Blend_Destination := $100 - Source.Alpha *)
          RSb R2, R1, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB R1, [ R6, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Red ]
          LdRB R7, [ R6, Image_Element.Red ]
          Mul R4, R0, R1
          MlA R4, R7, R2, R4
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR R4, R4, #8
          StRB R4, [ R6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Blue ]
          LdRB R7, [ R6, Image_Element.Blue ]
          Mul R4, R0, R1
          MlA R4, R7, R2, R4
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R4, R4, #8
          StRB R4, [ R6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Green ]
          LdRB R7, [ R6, Image_Element.Green ]
          Mul R4, R0, R1
          MlA R4, R7, R2, R4
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR R4, R4, #8
          StRB R4, [ R6, Image_Element.Green ]
          .LSkip1:
          Add R5, R5, #4
          Add R6, R6, #4
          SubS R3, R3, #1
          BGt .LRepeat
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* For Indexer := 1 to Length do *)
          LdR W3, Length
          LdR X5, Source
          LdR X6, Destination
          CBZ W3, .LDone
          .LRepeat:
         (* If Source_Array[ Indexer ].Alpha <> 0 then *)
          LdRB W1, [ X5, Image_Element.Alpha ]
          CBZ W1, .LSkip1
         (* Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) *)
          Cmp W1, #0xFF
          B.NE .LSkip2
          LdR W0, [ X5 ], #4
          StR W0, [ X6 ], #4
          SubS W3, W3, #1
          B.Gt .LRepeat
          B .LDone
          .LSkip2:
          Mov W2, #0x100
         {$IfDef Faster2}
          LdR S0, [ X5 ]             (* Source *)
          LdR S1, [ X6 ]             (* Destination *)
          Sub W2, W2, W1
         {$IfDef Neon}
          Dup V2.8B, W1              (* Blend_Source *)
          Dup V3.8B, W2              (* Blend_Destination *)
          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
         {$Else}
          .Long 0x0E010C22           (* Dup V2.8B,W1 *)
          .Long 0x0E010C43           (* Dup V3.8B,W2 *)
          .Long 0x2E22C000           (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021           (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000           (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X6 ]
          StRB W1, [ X6, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Source.Alpha *)
          Sub W2, W2, W1
         (* Destination.Alpha := Source.Alpha *)
          StRB W1, [ X6, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Red ]
          LdRB W7, [ X6, Image_Element.Red ]
          Mul W4, W0, W1
          MAdd W4, W7, W2, W4
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W4, W4, #8
          StRB W4, [ X6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Blue ]
          LdRB W7, [ X6, Image_Element.Blue ]
          Mul W4, W0, W1
          MAdd W4, W7, W2, W4
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W4, W4, #8
          StRB W4, [ X6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Green ]
          LdRB W7, [ X6, Image_Element.Green ]
          Mul W4, W0, W1
          MAdd W4, W7, W2, W4
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W4, W4, #8
          StRB W4, [ X6, Image_Element.Green ]
         {$EndIf}
          .LSkip1:
          Add X5, X5, #4
          Add X6, X6, #4
          SubS W3, W3, #1
          B.Gt .LRepeat
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        For Indexer := 1 to Length do
          If Source_Array[ Indexer ].Alpha <> 0
            then
              Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exchange line.

    This procedure exchanges the data
    from the Source with that in
    Destination.  Length is the size of
    the source in elements.

***************************************)

    Procedure Exchange_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Indexer: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 )
            then
              Begin
                Temporary := Source_Array[ Indexer ];
                Source_Array[ Indexer ] := Destination_Array[ Indexer ];
                Destination_Array[ Indexer ] := Temporary;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Cmp dword ptr Length, 0
        JLE !Done
        Mov ESi, Source
        Mov EDi, Destination
        ClD
        !My_Repeat:
        Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
        JE !Skip
        Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
        JE !Skip
        Mov EAx, [ ESi ]
        XChg EAx, [ EDi ]
        Mov [ ESi ], EAx
        !Skip:
        Add EDi, 4
        Add ESi, 4
        Dec dword ptr Length
        JG !My_Repeat
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EDi
          Push ESi
         { For Indexer := 1 to Length do }
          Cmp Length, 0
          JLE @Done
          Mov ESi, Source
          Mov EDi, Destination
          ClD
          @My_Repeat:
         { If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then }
          Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
          JE @Skip
          Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
          JE @Skip
         { Swap( Source_Array[ Indexer ], Destination_Array[ Indexer ] ) }
          Mov EAx, [ ESi ]
          XChg EAx, [ EDi ]
          Mov [ ESi ], EAx
          @Skip:
          Add EDi, 4
          Add ESi, 4
          Dec Length
          JG @My_Repeat
          @Done:
          Pop ESi
          Pop EDi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Indexer: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { For Indexer := 1 to Length do }
          Mov RSi, Source
          Mov RDi, Destination
          MovSXD RCx, Length
         {$IfDef Prefetch}
          Prefetch [ RSi ]
          Prefetch [ RDi ]
         {$EndIf}
          Test ECx, ECx
          JLE @Done
          ClD
          @My_Repeat:
         { If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then }
          Cmp byte ptr [ RSi ].Image_Element.Alpha, 0
          JE @Skip
          Cmp byte ptr [ RDi ].Image_Element.Alpha, 0
          JE @Skip
         { Swap( Source_Array[ Indexer ], Destination_Array[ Indexer ] ) }
          Mov EAx, [ RSi ]
          XChg EAx, [ RDi ]
          Mov [ RSi ], EAx
          @Skip:
          Add RDi, 4
          Add RSi, 4
          Dec ECx
          JG @My_Repeat
          @Done:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* For Indexer := 1 to Length do *)
          LdR R2, Length
          LdR R3, Source
          LdR R4, Destination
          Cmp R2, #0
          BEq .LDone
          .Loop:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then *)
          LdRB R0, [ R3, Image_Element.Alpha ]
          LdRB R1, [ R4, Image_Element.Alpha ]
          Cmp R0, #0
          BEq .LSkip
          Cmp R1, #0
          BEq .LSkip
         (* Swap( Source_Array[ Indexer ], Destination_Array[ Indexer ] ) *)
          LdR R0, [ R3 ]
          LdR R1, [ R4 ]
          StR R0, [ R4 ]
          StR R1, [ R3 ]
          .LSkip:
          Add R3, R3, #4
          Add R4, R4, #4
          SubS R2, R2, #1
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* For Indexer := 1 to Length do *)
          LdR W2, Length
          LdR X3, Source
          LdR X4, Destination
          CBZ W2, .LDone
          .Loop:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then *)
          LdRB W0, [ X3, Image_Element.Alpha ]
          LdRB W1, [ X4, Image_Element.Alpha ]
          CBZ W0, .LSkip
          CBZ W1, .LSkip
         (* Swap( Source_Array[ Indexer ], Destination_Array[ Indexer ] ) *)
          LdR W0, [ X3 ]
          LdR W1, [ X4 ]
          StR W0, [ X4 ]
          StR W1, [ X3 ]
          .LSkip:
          Add X3, X3, #4
          Add X4, X4, #4
          SubS W2, W2, #1
          B.Gt .Loop
          .LDone:
        End [ 'W0', 'W1', 'W2', 'X3', 'X4' ];
       {$Else}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 )
            then
              Begin
                Temporary := Source_Array[ Indexer ];
                Source_Array[ Indexer ] := Destination_Array[ Indexer ];
                Destination_Array[ Indexer ] := Temporary;
              End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump line.

    This procedure gets the data from
    Source and puts it in the area
    defined by Destination.  Length
    represents the size of the source
    in elements.

***************************************)

    Procedure Dump_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Line starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          Destination_Array[ Indexer ] := Source_Array[ Indexer ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ECx, Length
        Mov ESi, Source
        Mov EDi, Destination
        JECxZ !Finished
        ClD
        Rep
          MovSD
        !Finished:
      End;
     {$Else}
      Asm
        Push ECx
        Push ESi
        Push EDi
        Mov ECx, Length
        Mov ESi, Source
        Mov EDi, Destination
        JECxZ @Finished
        ClD
        Rep
          MovSD
        @Finished:
        Pop EDi
        Pop ESi
        Pop ECx
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Length
          Mov RSi, Source
          Mov RDi, Destination
         {$IfDef PreFetch}
          PreFetch [ RSi ]
          PreFetchW [ RDi ]
         {$EndIf}
          JRCxZ @Finished
          ClD
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Skip
          MovSD
          @Skip:
          JRCxZ @Finished
          Rep
            MovSQ
         {$Else}
          Rep
            MovSD
         {$EndIf}
          @Finished:
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R3, Length
          LdR R1, Source
          LdR R2, Destination
          Cmp R3, #0
          BLE .LOut
          .Loop:
          LdR R0, [ R1 ], #4
          StR R0, [ R2 ], #4
          SubS R3, R3, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W3, Length
          LdR X1, Source
          LdR X2, Destination
          Cmp W3, WZR
          B.LE .LOut
          .Loop:
          LdR W0, [ X1 ], #4
          StR W0, [ X2 ], #4
          SubS W3, W3, #1
          B.Gt .Loop
          .LOut:
        End [ 'W0', 'X1', 'X2', 'W3' ];
       {$Else}
        For Indexer := 1 to Length do
          Destination_Array[ Indexer ] := Source_Array[ Indexer ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put 3-dimensional line.

    This procedure gets the data from
    Source and puts it in the area
    defined by Destination.  Length
    represents the size of the source in
    elements

***************************************)

    Procedure Put_3D_Line( Var Source, Destination, ZBuffer; Length: Word_Type; Depth: Single );
      Var
        Source_Array: DImage_Type absolute Source;
        Destination_Array: DImage_Type absolute Destination;
        Z_Buffer_Array: ZBuffer_Type absolute ZBuffer;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line starting' );
       {$EndIf}
       {$IfNDef Optimize}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth )
            then
              Begin
                Z_Buffer_Array[ Indexer ] := Depth;
                Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] );
              End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          ClD
          Mov Indexer, 1
          !Loop1:
          Mov EBx, Indexer
          Cmp EBx, Length
          JG !Done1
          Mov ESi, Source
          Dec EBx
          LEA ESi, [ ESi + EBx * 4 ]
          MovZX EDx, byte ptr [ ESi ].Image_Element.Alpha
          Test Dl, Dl
          JZ !Over1
          Mov EDi, ZBuffer
          FLd Depth
          FLd dword ptr [ EDi + EBx * 4 ]
          FCompP
          Fstsw Ax
          FWait
          SAHF
          JNAE !Over1
          FLd Depth
          FStP dword ptr [ EDi + EBx * 4 ]
          Mov EDi, Destination
          LEA EDi, [ EDi + EBx * 4 ]
          Cmp Dl, $FF
          JNE !Skip1
          MovSD
          Jmp !Over1
          !Skip1:
          Mov EAx, EDx
          Mov Bx, $100
          Mov Cl, Al
          Sub Bx, Ax
          Mov [ EDi ].Image_Element.Alpha, Al
          Mov Ch, Bl
          Mov Al, [ ESi ].Image_Element.Red
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Red
          Mul Ch
          Add Bx, Ax
          Mov Al, [ ESi ].Image_Element.Blue
          Mov [ EDi ].Image_Element.Red, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Blue
          Mul Ch
          Add Bx, Ax
          Mov Al, [ ESi ].Image_Element.Green
          Mov [ EDi ].Image_Element.Blue, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Green
          Mul Ch
          Add Bx, Ax
          Mov [ EDi ].Image_Element.Green, Bh
          !Over1:
          Inc dword ptr Indexer
          Jmp !Loop1
          !Done1:
        End;
       {$Else}
        Asm
          PushAD
          ClD
         { For Indexer := 1 to Length do }
          Mov Indexer, 1
          @Loop:
          Mov EBx, Indexer
          Cmp EBx, Length
          JG @Done
         { If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth ) then }
          Mov ESi, Source
          LEA ESi, [ ESi + EBx * 4 - 4 ]
          MovZX EDx, byte ptr [ ESi ].Image_Element.Alpha
          Test Dl, Dl
          JZ @Over
          Mov EDi, ZBuffer
          FLd Depth
          FLd dword ptr [ EDi + EBx * 4 - 4 ]
          FCompP
          Fnstsw Ax
          SAHF
          JNAE @Over
         { Z_Buffer_Array[ Indexer ] := Depth }
          FLd Depth
          FStP dword ptr [ EDi + EBx * 4 - 4 ]
         { Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) }
          Mov EDi, Destination
          LEA EDi, [ EDi + EBx * 4 - 4 ]
          Cmp Dl, $FF
          JNE @Skip
          MovSD
          Jmp @Over
          @Skip:
         { Blend_Destination := $100 - Blend_Source }
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EDx
          Sub EBx, EDx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Cl
          MovZX EAx, [ ESi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, [ ESi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, [ ESi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          @Over:
          Inc Indexer
          Jmp @Loop
          @Done:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          ClD
         { For Indexer := 1 to Length do }
          Mov R8, 1
          MovSS Xmm0, Depth
          @Loop:
          Cmp R8D, Length
          JG @Done
         { If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth ) then }
          Mov RSi, Source
          LEA RSi, [ RSi + R8 * 4 - 4 ]
          MovZX RDx, byte ptr [ RSi ].Image_Element.Alpha
          Test Dl, Dl
          JZ @Over
          Mov RDi, ZBuffer
         { If ZBuffer^[ Hold ] >= Depth }
          ComiSS Xmm0, [ RDi + R8 * 4 - 4 ]
          JNB @Over
         { ZBuffer^[ Hold ] := Depth }
          MovSS [ RDi + R8 * 4 - 4 ], Xmm0
         { Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) }
          Mov RDi, Destination
          LEA RDi, [ RDi + R8 * 4 - 4 ]
          Cmp Dl, $FF
          JNE @Skip
          MovSD
          Jmp @Over
          @Skip:
         {$IfDef Faster}
          Mov EBx, $100
          PMovZXBD Xmm0, [ RSi ]
          Sub EBx, EDx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EDx
          MovD Xmm3, EBx
          Db $66, $0F, $70, $C9, $0  { PShufD Xmm1,Xmm1,0 }
          Db $66, $0F, $70, $DB, $0  { PShufD Xmm3,Xmm3,0 }
          PMulLD Xmm0, Xmm1
          PMulLD Xmm2, Xmm3
          PAddD Xmm0, Xmm2
          Mov [ RDi ].Image_Element.Alpha, Dl
          PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
          PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
          PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
         {$Else}
          Mov EBx, $100
          Mov ECx, EDx
          Sub EBx, EDx
          MovZX EDx, [ RDi ].Image_Element.Red
          Mov [ RDi ].Image_Element.Alpha, Cl
          MovZX EAx, [ RSi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Blue
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, [ RSi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Green
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, [ RSi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {faster}
          @Over:
          Inc R8
          Jmp @Loop
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* For Indexer := 1 to Length do *)
          Mov R9, #1
          LdR R8, Length
          Cmp R9, R8
          BGt .LDone
          .Loop:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth ) then *)
          LdR R5, Source
          Sub R2, R9, #1
          Add R5, R5, R2, LSL #2
          LdRB R1, [ R5, Image_Element.Alpha ]
          Cmp R1, #0
          BEq .LOver
          LdR R6, ZBuffer
          FLdS S0, Depth
          Add R4, R6, R2, LSL #2
          FLdS S1, [ R4 ]
          FCmpS S0, S1
          FMStat
          BGE .LOver
         (* Z_Buffer_Array[ Indexer ] := Depth *)
          FStS S0, [ R4 ]
         (* Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) *)
          LdR R6, Destination
          Add R6, R6, R2, LSL #2
          Cmp R1, #0xFF
          BNE .LSkip
          LdR R0, [ R5 ], #4
          StR R0, [ R6 ], #4
          B .LOver
          .LSkip:
         (* Blend_Destination := $100 - Source.Alpha *)
          RSb R2, R1, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB R1, [ R6, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Red ]
          LdRB R7, [ R6, Image_Element.Red ]
          Mul R4, R0, R1
          MLA R4, R7, R2, R4
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR R4, R4, #8
          StRB R4, [ R6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Blue ]
          LdRB R7, [ R6, Image_Element.Blue ]
          Mul R4, R0, R1
          MLA R4, R7, R2, R4
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R4, R4, #8
          StRB R4, [ R6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Green ]
          LdRB R7, [ R6, Image_Element.Green ]
          Mul R4, R0, R1
          MLA R4, R7, R2, R4
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR R4, R4, #8
          StRB R4, [ R6, Image_Element.Green ]
          .LOver:
          Add R9, R9, #1
          Cmp R9, R8
          BLE .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'S0', 'S1' ];
       {$Else}
{Unoptimized}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth )
            then
              Begin
                Z_Buffer_Array[ Indexer ] := Depth;
                Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] );
              End;
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
         (* For Indexer := 1 to Length do *)
          Mov W9, #1
          LdR W8, Length
          Cmp W9, W8
          B.Gt .LDone
          LdR X3, Source
          LdR X10, ZBuffer
          LdR X11, Destination
          LdR S4, Depth
          .Loop:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth ) then *)
          Sub X2, X9, #1
          Add X5, X3, X2, LSL #2
          LdRB W1, [ X5, Image_Element.Alpha ]
          CBZ W1, .LOver
          Add X4, X10, X2, LSL #2
          LdR S1, [ X4 ]
          FCmp S4, S1
          B.GE .LOver
         (* Z_Buffer_Array[ Indexer ] := Depth *)
          StR S4, [ X4 ]
         (* Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] ) *)
          Add X6, X11, X2, LSL #2
          Cmp W1, #0xFF
          B.NE .LSkip
          LdR W0, [ X5 ], #4
          StR W0, [ X6 ], #4
          B .LOver
          .LSkip:
          Mov W2, #0x100
         {$IfDef Faster2}
          LdR S0, [ X5 ]             (* Source *)
          LdR S1, [ X6 ]             (* Destination *)
          Sub W2, W2, W1
         {$IfDef Neon}
          Dup V2.8B, W1              (* Blend_Source *)
          Dup V3.8B, W2              (* Blend_Destination *)
          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
         {$Else}
          .Long 0x0E010C22           (* Dup V2.8B,W1 *)
          .Long 0x0E010C43           (* Dup V3.8B,W2 *)
          .Long 0x2E22C000           (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021           (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000           (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X6 ]
          StRB W1, [ X6, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Source.Alpha *)
          Sub W2, W2, W1
         (* Destination.Alpha := Source.Alpha *)
          StRB W1, [ X6, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Red ]
          LdRB W7, [ X6, Image_Element.Red ]
          Mul W4, W0, W1
          MAdd W4, W7, W2, W4
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W4, W4, #8
          StRB W4, [ X6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Blue ]
          LdRB W7, [ X6, Image_Element.Blue ]
          Mul W4, W0, W1
          MAdd W4, W7, W2, W4
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W4, W4, #8
          StRB W4, [ X6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Green ]
          LdRB W7, [ X6, Image_Element.Green ]
          Mul W4, W0, W1
          MAdd W4, W7, W2, W4
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W4, W4, #8
          StRB W4, [ X6, Image_Element.Green ]
         {$EndIf}
          .LOver:
          Add W9, W9, #1
          Cmp W9, W8
          B.LE .Loop
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'W8', 'W9', 'X10', 'X11',
              'S0', 'S1', 'S4', 'Q0', 'Q1', 'Q2', 'Q3' ];
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth )
            then
              Begin
                Z_Buffer_Array[ Indexer ] := Depth;
                Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] );
              End;
       {$Else}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth )
            then
              Begin
                Z_Buffer_Array[ Indexer ] := Depth;
                Internal_Blend_Color( Destination_Array[ Indexer ], Source_Array[ Indexer ] );
              End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Blitz 3-Dimensional Insert.

    As previously defined.

***************************************)

    Procedure Blitz_3D_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type; Top, Top_Limit: LongInt;
                               Var Area1, Area2: DImage_Type; Var ZBuffer: ZBuffer_Type; Const Depth: ZBuffer_Element );
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_3D_Insert started' );
       {$EndIf}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Put_3D_Line( Area1[ Hold1 ], Area2[ Hold2 ], ZBuffer[ Hold2 ], Amount, Depth );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_3D_Insert finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Blitz insert.

    As previously defined.

***************************************)

    Procedure Blitz_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                            Top, Top_Limit: LongInt; Var Area1, Area2: DImage_Type );
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Insert starting' );
       {$EndIf}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Insert finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Blitz Exchange.

    As previously defined.

***************************************)

    Procedure Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                              Top, Top_Limit: LongInt; Var Area1, Area2: DImage_Type );
     {$IfNDef Optimize}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange starting' );
       {$EndIf}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Hold1_Precalculation,
        Hold2_Precalculation: LongInt;
        Indexer: Word_Type;
      Asm
        Cmp dword ptr Amount, 0
        JLE !Exit
        Mov EAx, Start
        ClD
        Inc EAx
        Mov EBx, Image_Element_Size
        Mov Indexer, EAx
        Mov EAx, Hold1_Add
        Mul EBx
        Mov Hold1_Precalculation, EAx
        Mov EAx, Hold2_Add
        Mul EBx
        Mov Hold2_Precalculation, EAx
        Mov ESi, Hold1
        Mov EBx, Area1
        Dec ESi
        LEA ECx, [ ESi * 4 + EBx ]
        Mov ESi, Hold2
        Mov EBx, Area2
        Dec ESi
        LEA EAx, [ ESi * 4 + EBx ]
        Mov EBx, ECx
        Mov EDx, EAx
        !Repeat1:
        Mov EAx, Finish
        Mov ECx, Top_Limit
        Cmp Indexer, EAx
        JG !Exit
        Cmp Top, ECx
        JGE !Exit
        Mov ECx, Amount
        Mov ESi, EBx
        Mov EDi, EDx
        ClD
        !Repeat2:
        Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
        JE !Skip2
        Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
        JE !Skip2
        Mov EAx, [ ESi ]
        XChg EAx, [ EDi ]
        Mov [ ESi ], EAx
        !Skip2:
        Add EDi, 4
        Add ESi, 4
        Loop !Repeat2
        Add EBx, Hold1_Precalculation
        Add EDx, Hold2_Precalculation
        Inc dword ptr Top
        Inc dword ptr Indexer
        Jmp !Repeat1
        !Exit:
      End;
     {$Else}
      Var
        Hold1_Precalculation,
        Hold2_Precalculation: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange starting' );
       {$EndIf}
        Asm
          PushAD
         { If Amount = 0 then Exit }
          Cmp Amount, 0
          JLE @Exit
         { Indexer := Succ( Start ) }
          Mov EAx, Start
          ClD
          Inc EAx
         { Hold1_Precalculation := Hold1_Add * Image_Element_Size }
          Mov EBx, Image_Element_Size
          Mov Indexer, EAx
          Mov EAx, Hold1_Add
          Mul EBx
          Mov Hold1_Precalculation, EAx
         { Hold2_Precalculation := Hold2_Add * Image_Element_Size }
          Mov EAx, Hold2_Add
          Mul EBx
          Mov Hold2_Precalculation, EAx
         { Area1_Pointer := Addr( Area1[ Hold1 ] ) }
          Mov ESi, Hold1
          Mov EBx, Area1
          Dec ESi
          LEA ECx, [ ESi * 4 + EBx ]
         { Area2_Pointer := Addr( Area2[ Hold2 ] ) }
          Mov ESi, Hold2
          Mov EBx, Area2
          Dec ESi
          LEA EAx, [ ESi * 4 + EBx ]
          Mov EBx, ECx
          Mov EDx, EAx
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Repeat1:
          Mov EAx, Finish
          Mov ECx, Top_Limit
          Cmp Indexer, EAx
          JG @Exit
          Cmp Top, ECx
          JGE @Exit
         { Exchange_Line( Area1_Pointer^, Area2_Pointer^, Amount ) }
          Mov ECx, Amount
          Mov ESi, EBx
          Mov EDi, EDx
          ClD
          @Repeat2:
         { If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then }
          Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
          JE @Skip2
          Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
          JE @Skip2
          Mov EAx, [ ESi ]
          XChg EAx, [ EDi ]
          Mov [ ESi ], EAx
          @Skip2:
          Add EDi, 4
          Add ESi, 4
          Loop @Repeat2
         { Inc( Area1_Pointer, Hold1_Precalculation ) }
          Add EBx, Hold1_Precalculation
         { Inc( Area2_Pointer, Hold2_Precalculation ) }
          Add EDx, Hold2_Precalculation
         { Inc( Top ) }
          Inc Top
         { Inc( Indexer ) }
          Inc Indexer
          Jmp @Repeat1
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Area1_Pointer,
        Area2_Pointer: Pointer;
        Indexer,
        Hold1_Precalculation,
        Hold2_Precalculation: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
         { If Amount = 0 then Exit }
          Cmp Amount, 0
          JLE @Exit
         { Indexer := Succ( Start ) }
          Mov R10d, Start
         { Hold1_Precalculation := Hold1_Add * Image_Element_Size }
          Mov R12, Image_Element_Size
          Inc R10d
          MovSXD R8, Hold1_Add
         { Hold2_Precalculation := Hold2_Add * Image_Element_Size }
          MovSXD R9, Hold2_Add
          IMul R8, R12
          IMul R9, R12
         { Area1_Pointer := Addr( Area1[ Hold1 ] ) }
          Mov RBx, Area1
         { Area2_Pointer := Addr( Area2[ Hold2 ] ) }
          Mov RAx, Area2
          MovSXD RSi, Hold1
          MovSXD RDi, Hold2
          LEA RBx, [ RBx + RSi * 4 - 4 ]
          LEA RDx, [ RAx + RDi * 4 - 4 ]
         {$IfDef PreFetch}
          PreFetch [ RBx ]
          PreFetch [ RDx ]
         {$EndIf}
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          Mov R11d, Top
          @Repeat1:
          Cmp R10d, Finish
          JG @Exit
          Cmp R11d, Top_Limit
          JGE @Exit
         { Exchange_Line( Area1_Pointer^, Area2_Pointer^, Amount ) }
          MovSXD RCx, Amount
          Mov RSi, RBx
          Mov RDi, RDx
          @Repeat2:
         {$IfDef PreFetch}
          PreFetch [ RSi + R12 ]
          PreFetch [ RDi + R12 ]
         {$EndIf}
         { If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then }
          Cmp byte ptr [ RSi ].Image_Element.Alpha, 0
          JE @Skip2
          Cmp byte ptr [ RDi ].Image_Element.Alpha, 0
          JE @Skip2
          Mov EAx, [ RDi ]
          XChg EAx, [ RSi ]
          StoSD
          Add RSi, R12
          Loop @Repeat2
         { Inc( Area1_Pointer, Hold1_Precalculation ) }
          Add RBx, R8
         { Inc( Area2_Pointer, Hold2_Precalculation ) }
          Add RDx, R9
         { Inc( Top ) }
          Inc R11D
         { Inc( Indexer ) }
          Inc R10D
          Jmp @Repeat1
          @Skip2:
          Add RDi, R12
          Add RSi, R12
          Loop @Repeat2
          Add RBx, R8
          Add RDx, R9
          Inc R11D
          Inc R10D
          Jmp @Repeat1
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If Amount = 0 then Exit *)
          LdR R0, Amount
          Cmp R0, #0
          BLE .LExit
         (* Indexer := Succ( Start ) *)
          LdR R8, Start
          Add R8, R8, #1
         (* Hold1_Precalculation := Hold1_Add * Image_Element_Size *)
          LdR R9, Hold1_Add
         (* Hold2_Precalculation := Hold2_Add * Image_Element_Size *)
          LdR R10, Hold2_Add
          LSL R9, R9, #2
          LSL R10, R10, #2
          StR R9, Hold1_Precalculation
          StR R10, Hold2_Precalculation
         (* Area1_Pointer := Addr( Area1[ Hold1 ] ) *)
          LdR R5, Hold1
          LdR R2, Area1
         (* Area2_Pointer := Addr( Area2[ Hold2 ] ) *)
          LdR R6, Hold2
          LdR R4, Area2
          Sub R5, R5, #1
          Sub R6, R6, #1
          Add R2, R2, R5, LSL #2
          Add R4, R4, R6, LSL #2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          LdR R7, Top
          .LRepeat1:
          LdR R0, Finish
          Cmp R8, R0
          BGt .LExit
          LdR R1, Top_Limit
          Cmp R7, R1
          BGE .LExit
         (* Exchange_Line( Area1_Pointer^, Area2_Pointer^, Amount ) *)
          LdR R3, Amount
          Mov R5, R2
          Mov R6, R4
          .LRepeat2:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then *)
          LdRB R0, [ R5, Image_Element.Alpha ]
          LdRB R1, [ R6, Image_Element.Alpha ]
          Cmp R0, #0
          BEq .LSkip2
          Cmp R1, #0
          BEq .LSkip2
          LdR R0, [ R5 ]
          LdR R1, [ R6 ]
          StR R1, [ R5 ]
          StR R0, [ R6 ]
          .LSkip2:
          Add R5, R5, #4
          Add R6, R6, #4
          SubS R3, R3, #1
          BGt .LRepeat2
         (* Inc( Area1_Pointer, Hold1_Precalculation ) *)
          Add R2, R2, R9
         (* Inc( Area2_Pointer, Hold2_Precalculation ) *)
          Add R4, R4, R10
         (* Inc( Top ) *)
          Add R7, R7, #1
         (* Inc( Indexer ) *)
          Add R8, R8, #1
          B .LRepeat1
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'R10' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
         (* If Amount = 0 then Exit *)
          LdR W0, Amount
          Cmp W0, WZR
          B.LE .LExit
         (* Indexer := Succ( Start ) *)
          LdR W8, Start
          Add X8, X8, #1
         (* Hold1_Precalculation := Hold1_Add * Image_Element_Size *)
          LdR W9, Hold1_Add
         (* Hold2_Precalculation := Hold2_Add * Image_Element_Size *)
          LdR W10, Hold2_Add
          LSL X9, X9, #2
          LSL X10, X10, #2
         (* Area1_Pointer := Addr( Area1[ Hold1 ] ) *)
          LdR W5, Hold1
          LdR X2, Area1
         (* Area2_Pointer := Addr( Area2[ Hold2 ] ) *)
          LdR W6, Hold2
          LdR X4, Area2
          Sub X5, X5, #1
          Sub X6, X6, #1
          Add X2, X2, X5, LSL #2
          Add X4, X4, X6, LSL #2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          LdRSW X7, Top
          .LRepeat1:
          LdR W0, Finish
          Cmp W8, W0
          B.Gt .LExit
          LdRSW X1, Top_Limit
          Cmp X7, X1
          B.GE .LExit
         (* Exchange_Line( Area1_Pointer^, Area2_Pointer^, Amount ) *)
          LdR W3, Amount
          Mov X5, X2
          Mov X6, X4
          .LRepeat2:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then *)
          LdRB W0, [ X5, Image_Element.Alpha ]
          LdRB W1, [ X6, Image_Element.Alpha ]
          CBZ W0, .LSkip2
          CBZ W1, .LSkip2
          LdR W0, [ X5 ]
          LdR W1, [ X6 ]
          StR W1, [ X5 ]
          StR W0, [ X6 ]
          .LSkip2:
          Add X5, X5, #4
          Add X6, X6, #4
          SubS W3, W3, #1
          B.Gt .LRepeat2
         (* Inc( Area1_Pointer, Hold1_Precalculation ) *)
          Add X2, X2, X9
         (* Inc( Area2_Pointer, Hold2_Precalculation ) *)
          Add X4, X4, X10
         (* Inc( Top ) *)
          Add X7, X7, #1
         (* Inc( Indexer ) *)
          Add X8, X8, #1
          B .LRepeat1
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10' ];
{$Else}
        Asm
         (* If Amount = 0 then Exit *)
          LdR W0, Amount
         (* Indexer := Succ( Start ) *)
          LdR W8, Start
         (* Hold1_Precalculation := Hold1_Add * Image_Element_Size *)
          LdR W9, Hold1_Add
         (* Hold2_Precalculation := Hold2_Add * Image_Element_Size *)
          LdR W10, Hold2_Add
          Cmp W0, WZR
          B.LE .LExit
          Add W8, W8, #1
          LSL X9, X9, #2
          LSL X10, X10, #2
         (* Area1_Pointer := Addr( Area1[ Hold1 ] ) *)
          LdR W5, Hold1
         (* Area2_Pointer := Addr( Area2[ Hold2 ] ) *)
          LdR W6, Hold2
          LdR X2, Area1
          LdR X4, Area2
          Sub X5, X5, #1
          Sub X6, X6, #1
          Add X2, X2, X5, LSL #2
          Add X4, X4, X6, LSL #2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          LdR W7, Top
          LdR W11, Top_Limit
          .LRepeat1:
          LdR W0, Finish
          Cmp W8, W0
          B.Gt .LExit
          Cmp W7, W11
          B.GE .LExit
         (* Exchange_Line( Area1_Pointer^, Area2_Pointer^, Amount ) *)
          LdR W3, Amount
          Mov X5, X2
          Mov X6, X4
          .LRepeat2:
         (* If ( Source_Array[ Indexer ].Alpha <> 0 ) and ( Destination_Array[ Indexer ].Alpha <> 0 ) then *)
          LdRB W0, [ X5, Image_Element.Alpha ]
          LdRB W1, [ X6, Image_Element.Alpha ]
          CBZ W0, .LSkip2
          CBZ W1, .LSkip2
          LdR W0, [ X5 ]
          LdR W1, [ X6 ]
          StR W1, [ X5 ]
          StR W0, [ X6 ]
          .LSkip2:
          Add X5, X5, #4
          Add X6, X6, #4
          SubS W3, W3, #1
          B.Gt .LRepeat2
         (* Inc( Area1_Pointer, Hold1_Precalculation ) *)
          Add X2, X2, X9
         (* Inc( Area2_Pointer, Hold2_Precalculation ) *)
          Add X4, X4, X10
         (* Inc( Top ) *)
          Add W7, W7, #1
         (* Inc( Indexer ) *)
          Add W8, W8, #1
          B .LRepeat1
          .LExit:
        End [ 'W0', 'W1', 'X2', 'W3', 'X4', 'X5', 'X6', 'W7', 'W8', 'X9', 'X10', 'W11' ];
{$EndIf}
       {$Else}
        Indexer := Succ( Start );
        Area1_Pointer := Addr( Area1[ Hold1 ] );
        Area2_Pointer := Addr( Area2[ Hold2 ] );
        Hold1_Precalculation := Hold1_Add * Image_Element_Size;
        Hold2_Precalculation := Hold2_Add * Image_Element_Size;
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Exchange_Line( Area1_Pointer^, Area2_Pointer^, Amount );
            Inc( Area1_Pointer, Hold1_Precalculation );
            Inc( Area2_Pointer, Hold2_Precalculation );
            Inc( Top );
            Inc( Indexer );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump insert.

    As previously defined.

***************************************)

    Procedure Dump_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                           Top, Top_Limit: LongInt; Var Area1, Area2: DImage_Type );
     {$IfNDef Optimize}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert starting' );
       {$EndIf}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Hold1_Precalculation,
        Hold2_Precalculation: LongInt;
        Indexer: Word_Type;
      Asm
        Cmp dword ptr Amount, 0
        JLE !Exit
        Mov EAx, Start
        ClD
        Inc EAx
        Mov EBx, Image_Element_Size
        Mov Indexer, EAx
        Mov EAx, Hold1_Add
        Mul EBx
        Mov Hold1_Precalculation, EAx
        Mov EAx, Hold2_Add
        Mul EBx
        Mov Hold2_Precalculation, EAx
        Mov ESi, Hold1
        Mov EBx, Area1
        Dec ESi
        LEA ECx, [ ESi * 4 + EBx ]
        Mov ESi, Hold2
        Mov EBx, Area2
        Dec ESi
        LEA EAx, [ ESi * 4 + EBx ]
        Mov EBx, ECx
        Mov EDx, EAx
        !Repeat1:
        Mov EAx, Finish
        Mov ECx, Top_Limit
        Cmp Indexer, EAx
        JG !Exit
        Cmp Top, ECx
        JGE !Exit
        Mov ECx, Amount
        Mov ESi, EBx
        Mov EDi, EDx
        Rep
          MovSD
        Add EBx, Hold1_Precalculation
        Add EDx, Hold2_Precalculation
        Inc dword ptr Top
        Inc dword ptr Indexer
        Jmp !Repeat1
        !Exit:
      End;
     {$Else}
      Var
        Hold1_Precalculation,
        Hold2_Precalculation: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert starting' );
       {$EndIf}
        Asm
          PushAD
         { If Amount = 0 then Exit }
          Cmp Amount, 0
          JLE @Exit
         { Indexer := Succ( Start ) }
          Mov EAx, Start
          ClD
          Inc EAx
         { Hold1_Precalculation := Hold1_Add * Image_Element_Size }
          Mov EBx, Image_Element_Size
          Mov Indexer, EAx
          Mov EAx, Hold1_Add
          Mul EBx
          Mov Hold1_Precalculation, EAx
         { Hold2_Precalculation := Hold2_Add * Image_Element_Size }
          Mov EAx, Hold2_Add
          Mul EBx
          Mov Hold2_Precalculation, EAx
         { Area1_Pointer := Addr( Area1[ Hold1 ] ) }
          Mov ESi, Hold1
          Mov EBx, Area1
          Dec ESi
          LEA ECx, [ ESi * 4 + EBx ]
         { Area2_Pointer := Addr( Area2[ Hold2 ] ) }
          Mov ESi, Hold2
          Mov EBx, Area2
          Dec ESi
          LEA EAx, [ ESi * 4 + EBx ]
          Mov EBx, ECx
          Mov EDx, EAx
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Repeat1:
          Mov EAx, Finish
          Mov ECx, Top_Limit
          Cmp Indexer, EAx
          JG @Exit
          Cmp Top, ECx
          JGE @Exit
         { Dump_Line( Area1_Pointer^, Area2_Pointer^, Amount ) }
          Mov ECx, Amount
          Mov ESi, EBx
          Mov EDi, EDx
          Rep
            MovSD
         { Inc( Area1_Pointer, Hold1_Precalculation ) }
          Add EBx, Hold1_Precalculation
         { Inc( Area2_Pointer, Hold2_Precalculation ) }
          Add EDx, Hold2_Precalculation
         { Inc( Top ) }
          Inc Top
         { Inc( Indexer ) }
          Inc Indexer
          Jmp @Repeat1
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
       {$IfDef Arm}
        Hold1_Precalculation,
        Hold2_Precalculation: LongInt;
       {$EndIf}
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { If Amount = 0 then Exit }
          Cmp Amount, 0
          JLE @Exit
         { Indexer := Succ( Start ) }
          Mov R11d, Start
         { Hold1_Precalculation := Hold1_Add * Image_Element_Size }
          Mov RBx, Image_Element_Size
          Inc R11d
          MovSXD R9, Hold1_Add
         { Hold2_Precalculation := Hold2_Add * Image_Element_Size }
          MovSXD R10, Hold2_Add
          IMul R9, RBx
          IMul R10, RBx
         { Area1_Pointer := Addr( Area1[ Hold1 ] ) }
          Mov RBx, Area1
         { Area2_Pointer := Addr( Area2[ Hold2 ] ) }
          Mov RAx, Area2
          MovSXD RSi, Hold1
          MovSXD RDi, Hold2
          LEA RBx, [ RBx + RSi * 4 - 4 ]
          LEA RDx, [ RAx + RDi * 4 - 4 ]
         {$IfDef PreFetch}
          PreFetch [ RBx ]
          PreFetchW [ RDx ]
         {$EndIf}
          Mov R8d, Top
          ClD
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Repeat1:
          Cmp R11d, Finish
          JG @Exit
          Cmp R8d, Top_Limit
          JGE @Exit
         {$IfDef PreFetch}
          PreFetch [ RBx + R9 ]
          PreFetchW [ RDx + R10 ]
         {$EndIf}
         { Dump_Line( Area1_Pointer^, Area2_Pointer^, Amount ) }
          MovSXD RCx, Amount
          Mov RSi, RBx
          Mov RDi, RDx
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Skip1
          MovSD
          @Skip1:
          JRCxZ @Skip2
          Rep
            MovSQ
          @Skip2:
         {$Else}
          Rep
            MovSD
         {$EndIf}
         { Inc( Area1_Pointer, Hold1_Precalculation ) }
          Add RBx, R9
         { Inc( Area2_Pointer, Hold2_Precalculation ) }
          Add RDx, R10
         { Inc( Top ) }
          Inc R8d
         { Inc( Indexer ) }
          Inc R11d
          Jmp @Repeat1
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If Amount = 0 then Exit *)
          LdR R9, Amount
          Cmp R9, #0
          BLE .LExit
         (* Indexer := Succ( Start ) *)
          LdR R7, Start
         (* Hold1_Precalculation := Hold1_Add * Image_Element_Size *)
          LdR R0, Hold1_Add
          Add R7, R7, #1
         (* Hold2_Precalculation := Hold2_Add * Image_Element_Size *)
          LdR R1, Hold2_Add
          LSL R0, R0, #2
          LSL R1, R1, #2
          StR R0, Hold1_Precalculation
          StR R1, Hold2_Precalculation
         (* Area1_Pointer := Addr( Area1[ Hold1 ] ) *)
          LdR R5, Hold1
          LdR R2, Area1
          Sub R5, R5, #1
          Add R3, R2, R5, LSL #2
         (* Area2_Pointer := Addr( Area2[ Hold2 ] ) *)
          LdR R5, Hold2
          LdR R2, Area2
          Sub R5, R5, #1
          Add R1, R2, R5, LSL #2
          Mov R2, R3
          Mov R4, R1
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          LdR R8, Top
          .LRepeat1:
          LdR R1, Finish
          LdR R3, Top_Limit
          Cmp R7, R1
          BGt .LExit
          Cmp R8, R3
          BGE .LExit
         (* Dump_Line( Area1_Pointer^, Area2_Pointer^, Amount ) *)
          Mov R3, R9
          Mov R5, R2
          Mov R6, R4
          .Loop:
          LdR R0, [ R5 ], #4
          StR R0, [ R6 ], #4
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Area1_Pointer, Hold1_Precalculation ) *)
          LdR R0, Hold1_Precalculation
         (* Inc( Area2_Pointer, Hold2_Precalculation ) *)
          LdR R1, Hold2_Precalculation
          Add R2, R2, R0
          Add R4, R4, R1
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R7, R7, #1
          B .LRepeat1
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If Amount = 0 then Exit *)
          LdR W9, Amount
         (* Indexer := Succ( Start ) *)
          LdR W7, Start
         (* Hold1_Precalculation := Hold1_Add * Image_Element_Size *)
          LdR W10, Hold1_Add
         (* Hold2_Precalculation := Hold2_Add * Image_Element_Size *)
          LdR W11, Hold2_Add
          Cmp W9, WZR
          B.LE .LExit
          Add W7, W7, #1
          LSL X10, X10, #2
          LSL X11, X11, #2
         (* Area1_Pointer := Addr( Area1[ Hold1 ] ) *)
          LdR W0, Hold1
         (* Area2_Pointer := Addr( Area2[ Hold2 ] ) *)
          LdR W1, Hold2
          LdR X2, Area1
          LdR X4, Area2
          Sub X0, X0, #1
          Sub X1, X1, #1
          Add X2, X2, X0, LSL #2
          Add X4, X4, X1, LSL #2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          LdR W8, Top
          LdR W12, Finish
          LdR W13, Top_Limit
          .LRepeat1:
          Cmp W7, W12
          B.Gt .LExit
          Cmp W8, W13
          B.GE .LExit
         (* Dump_Line( Area1_Pointer^, Area2_Pointer^, Amount ) *)
          Mov W3, W9
          Mov X5, X2
          Mov X6, X4
          TBZ W3, #0, .LOver1
          LdR W0, [ X5 ], #4
          StR W0, [ X6 ], #4
          Sub W3, W3, #1
          .LOver1:
          CBZ W3, .LOver2
          .Loop:
          LdR X0, [ X5 ], #8
          StR X0, [ X6 ], #8
          SubS W3, W3, #2
          B.Gt .Loop
          .LOver2:
         (* Inc( Area1_Pointer, Hold1_Precalculation ) *)
          Add X2, X2, X10
         (* Inc( Area2_Pointer, Hold2_Precalculation ) *)
          Add X4, X4, X11
         (* Inc( Top ) *)
          Add W8, W8, #1
         (* Inc( Indexer ) *)
          Add W7, W7, #1
          B .LRepeat1
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'W8', 'X9', 'X10', 'X11', 'W12', 'W13' ];
       {$Else}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the Trace file if needed.
    Verify the structure size.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ImgCoreT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgCoreT.Txt', 'Unit starting' );
   {$EndIf}
    If Image_Element_Size <> 4
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Error: Image_Element_Size error!' );
         {$EndIf}
          Severe_Error_Dialog( 'ImgCoreT: Image_Element_Size error', Invalid_Structure );
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgCoreT started' );
   {$EndIf}
  End.


